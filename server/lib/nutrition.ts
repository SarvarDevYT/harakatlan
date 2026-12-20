import { db, GameError } from "./game";
import { dayKey } from "./rules";

/**
 * AI Food Nutrition & Calorie Estimation Service
 * Powered by Google Gemini 1.5 Flash Vision
 */

export interface Macronutrients {
  protein_g: number;
  carbs_g: number;
  fat_g: number;
}

export interface IngredientBreakdown {
  name: string;
  estimated_weight_g: number;
  calories: number;
  protein_g: number;
  carbs_g: number;
  fat_g: number;
}

export interface NutritionAnalysisResult {
  dish_name: string;
  confidence_score: number;
  total_calories: number;
  total_macronutrients: Macronutrients;
  ingredients: IngredientBreakdown[];
}

export class NutritionError extends Error {
  constructor(message: string, public statusCode: number = 400) {
    super(message);
    this.name = "NutritionError";
  }
}

const SYSTEM_PROMPT = `You are an expert nutritionist and visual food analyst.
Analyze the provided food image carefully:
1. Identify the dish name.
2. Segment the food into distinct ingredients/components.
3. Estimate realistic portion sizes (in grams), calories (kcal), and macronutrients (protein, carbs, fat) based on visual appearance.
4. If an ingredient is partially visible (e.g., cooking oil, sauce, dressing), include a reasonable estimate.
5. Return ONLY a valid JSON object matching the requested schema. No markdown wrapping, no explanatory text.
If the image clearly does not contain any food or edible item, return a JSON object with dish_name set to "not_food" and confidence_score set to 0.0.`;

const JSON_SCHEMA = {
  type: "object",
  properties: {
    dish_name: { type: "string" },
    confidence_score: { type: "number", minimum: 0, maximum: 1 },
    total_calories: { type: "number" },
    total_macronutrients: {
      type: "object",
      properties: {
        protein_g: { type: "number" },
        carbs_g: { type: "number" },
        fat_g: { type: "number" },
      },
      required: ["protein_g", "carbs_g", "fat_g"],
    },
    ingredients: {
      type: "array",
      items: {
        type: "object",
        properties: {
          name: { type: "string" },
          estimated_weight_g: { type: "number" },
          calories: { type: "number" },
          protein_g: { type: "number" },
          carbs_g: { type: "number" },
          fat_g: { type: "number" },
        },
        required: ["name", "estimated_weight_g", "calories", "protein_g", "carbs_g", "fat_g"],
      },
    },
  },
  required: ["dish_name", "confidence_score", "total_calories", "total_macronutrients", "ingredients"],
};

const ALLOWED_MIME_TYPES = ["image/jpeg", "image/png", "image/webp", "image/jpg"];
const MAX_IMAGE_SIZE_BYTES = 10 * 1024 * 1024; // 10 MB

/**
 * Validates base64 / mime type / size
 */
export function validateImage(base64Data: string, mimeType: string): { cleanBase64: string; validMime: string } {
  let cleanBase64 = base64Data.trim();
  let validMime = (mimeType || "").toLowerCase();

  // If data URI (e.g. "data:image/jpeg;base64,...")
  const dataUriMatch = cleanBase64.match(/^data:([a-zA-Z0-9]+\/[a-zA-Z0-9-+.]+);base64,(.+)$/s);
  if (dataUriMatch) {
    validMime = dataUriMatch[1].toLowerCase();
    cleanBase64 = dataUriMatch[2].trim();
  }

  if (!validMime || !ALLOWED_MIME_TYPES.includes(validMime)) {
    // Normalise jpg
    if (validMime === "image/jpg") validMime = "image/jpeg";
    else throw new NutritionError(`Faqat JPG, PNG yoki WEBP rasmlar qabul qilinadi. Kiritilgan format: ${validMime}`, 415);
  }

  // Estimate binary size in bytes: 3/4 of base64 length
  const estimatedSize = Math.round((cleanBase64.length * 3) / 4);
  if (estimatedSize > MAX_IMAGE_SIZE_BYTES) {
    throw new NutritionError("Rasm hajmi juda katta (maksimal 10 MB bo'lishi kerak)", 413);
  }

  if (cleanBase64.length < 50) {
    throw new NutritionError("Rasm ma'lumotlari yaroqsiz yoki bo'sh", 400);
  }

  return { cleanBase64, validMime };
}

/** One slow model must not eat the whole request (the app waits ~25 s). */
const PER_MODEL_TIMEOUT_MS = 9000;
const TOTAL_BUDGET_MS = 16000;
/** The model that worked last time on this warm instance; tried first. */
let workingModel = "";

/** Models tried in order; a model that is unknown to the key (404) is skipped. */
function candidateModels(): string[] {
  const own = (process.env.GEMINI_MODEL || "").trim();
  const list = [own, workingModel, "gemini-3.5-flash", "gemini-3.8-flash", "gemini-flash-latest", "gemini-3.5-flash-lite", "gemini-2.5-flash", "gemini-2.0-flash"];
  return list.filter((m, i) => m && list.indexOf(m) === i);
}

/** Asks Google which vision-capable flash models this key can really use, newest first. */
async function discoverModels(apiKey: string): Promise<string[]> {
  try {
    const res = await fetch("https://generativelanguage.googleapis.com/v1beta/models?pageSize=200", {
      headers: { "x-goog-api-key": apiKey },
    });
    if (!res.ok) return [];
    const data = (await res.json()) as { models?: { name?: string; supportedGenerationMethods?: string[] }[] };
    return (data.models ?? [])
      .filter((m) => m.supportedGenerationMethods?.includes("generateContent"))
      .map((m) => String(m.name || "").replace(/^models\//, ""))
      .filter((name) => /flash/i.test(name) && !/(image|tts|live|audio|thinking|exp|preview-\d)/i.test(name))
      .sort()
      .reverse();
  } catch {
    return [];
  }
}

async function callGemini(apiKey: string, payload: unknown): Promise<Response> {
  let lastStatus = 0;
  let lastMessage = "";
  const tried = new Set<string>();
  const startedAt = Date.now();
  const queue = candidateModels();
  let discovered = false;
  while (queue.length > 0) {
    const model = queue.shift() as string;
    if (tried.has(model)) continue;
    tried.add(model);
    const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;
    let response: Response;
    try {
      response = await fetch(endpoint, {
        method: "POST",
        headers: { "Content-Type": "application/json", "x-goog-api-key": apiKey },
        body: JSON.stringify(payload),
        signal: AbortSignal.timeout(PER_MODEL_TIMEOUT_MS),
      });
    } catch (err) {
      console.error("Gemini connection error:", model, err);
      lastStatus = 504;
      lastMessage = "timeout";
      if (Date.now() - startedAt > TOTAL_BUDGET_MS) break;
      continue;
    }
    if (response.ok) {
      workingModel = model;
      return response;
    }
    const text = await response.text();
    console.error("Gemini error:", model, response.status, text);
    lastStatus = response.status;
    try {
      lastMessage = String(JSON.parse(text)?.error?.message || "").slice(0, 80);
    } catch {
      lastMessage = "";
    }
    if (response.status === 401 || response.status === 403) break;
    if (Date.now() - startedAt > TOTAL_BUDGET_MS) break;
    if (queue.length === 0 && !discovered) {
      discovered = true;
      queue.push(...(await discoverModels(apiKey)).slice(0, 6));
    }
  }
  if (lastStatus === 503 || lastStatus === 504) throw new NutritionError("AI hozir band, birozdan keyin urining", 503);
  if (lastStatus === 429) throw new NutritionError("AI hozir band, birozdan keyin urining", 429);
  throw new NutritionError(`Gemini tahlilida xatolik (${lastStatus}) ${lastMessage}`.trim(), 502);
}

/**
 * Calls the Gemini vision API
 */
export async function analyzeFoodImageWithGemini(
  base64Data: string,
  mimeType: string
): Promise<NutritionAnalysisResult> {
  const { cleanBase64, validMime } = validateImage(base64Data, mimeType);

  const apiKey = process.env.GEMINI_API_KEY || process.env.GOOGLE_API_KEY;

  if (!apiKey) {
    // A made-up dish for a real photo would mislead the user, so say it plainly instead.
    throw new NutritionError("AI tahlil hozircha sozlanmagan", 503);
  }

  const payload = {
    contents: [
      {
        parts: [
          { text: SYSTEM_PROMPT },
          {
            inline_data: {
              mime_type: validMime,
              data: cleanBase64,
            },
          },
        ],
      },
    ],
    generationConfig: {
      response_mime_type: "application/json",
      response_schema: JSON_SCHEMA,
      temperature: 0.2,
      max_output_tokens: 2048,
    },
  };

  const response = await callGemini(apiKey, payload);

  const resultData = (await response.json()) as any;
  const rawJson = resultData?.candidates?.[0]?.content?.parts?.[0]?.text;

  if (!rawJson) {
    throw new NutritionError("AI modelidan javob olinmadi", 500);
  }

  let parsed: any;
  try {
    // Clean potential markdown backticks just in case
    const cleaned = rawJson.replace(/^```json\s*/i, "").replace(/\s*```$/i, "").trim();
    parsed = JSON.parse(cleaned);
  } catch (e) {
    console.error("Failed to parse Gemini output:", rawJson);
    throw new NutritionError("AI javobini o'qib bo'lmadi", 500);
  }

  return validateAndSanitizeResult(parsed);
}

/**
 * Validates result schema and checks if food was detected
 */
function validateAndSanitizeResult(data: any): NutritionAnalysisResult {
  if (!data || typeof data !== "object") {
    throw new NutritionError("Tahlil ma'lumotlari noto'g'ri", 500);
  }

  const dishName = String(data.dish_name || "").trim();
  const confidence = Number(data.confidence_score) || 0;

  // Food detection check
  if (
    dishName.toLowerCase() === "not_food" ||
    dishName.toLowerCase() === "unknown" ||
    confidence < 0.2 ||
    !Array.isArray(data.ingredients) ||
    data.ingredients.length === 0
  ) {
    throw new NutritionError(
      "Rasmda ovqat aniqlanmadi. Iltimos, taom yoki oziq-ovqat mahsulotining aniq rasmini yuklang.",
      422
    );
  }

  const rawIngredients: any[] = data.ingredients || [];
  const ingredients: IngredientBreakdown[] = rawIngredients.map((item) => ({
    name: String(item.name || "Noma'lum tarkib"),
    estimated_weight_g: Math.round(Number(item.estimated_weight_g) || 0),
    calories: Math.round(Number(item.calories) || 0),
    protein_g: Math.round((Number(item.protein_g) || 0) * 10) / 10,
    carbs_g: Math.round((Number(item.carbs_g) || 0) * 10) / 10,
    fat_g: Math.round((Number(item.fat_g) || 0) * 10) / 10,
  }));

  // Re-sum if not provided or to ensure strict consistency
  const totalCalories =
    Number(data.total_calories) ||
    ingredients.reduce((acc, i) => acc + i.calories, 0);

  const totalMacros: Macronutrients = {
    protein_g:
      Math.round((Number(data.total_macronutrients?.protein_g) ||
        ingredients.reduce((acc, i) => acc + i.protein_g, 0)) * 10) / 10,
    carbs_g:
      Math.round((Number(data.total_macronutrients?.carbs_g) ||
        ingredients.reduce((acc, i) => acc + i.carbs_g, 0)) * 10) / 10,
    fat_g:
      Math.round((Number(data.total_macronutrients?.fat_g) ||
        ingredients.reduce((acc, i) => acc + i.fat_g, 0)) * 10) / 10,
  };

  return {
    dish_name: dishName,
    confidence_score: Math.min(1, Math.max(0, confidence)),
    total_calories: totalCalories,
    total_macronutrients: totalMacros,
    ingredients,
  };
}

/** Photos one player may analyse per day: every analysis costs real money. */
export const DAILY_ANALYSES = 10;

/** Logged-in entry point: checks the daily allowance, then analyses the photo. */
export async function analyzeForUser(uid: string, data: Record<string, unknown>): Promise<NutritionAnalysisResult & { left: number }> {
  const image = String(data.image || data.base64 || "").trim();
  if (!image) throw new NutritionError("Rasm ma'lumotlari yuborilmadi (image yoki base64 maydoni bo'sh)", 400);
  const mime = String(data.mimeType || data.contentType || "image/jpeg").trim();
  validateImage(image, mime);

  const ref = db().collection("users").doc(uid);
  const today = dayKey();
  // Reserve the slot first so parallel requests cannot all slip through.
  const used = await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) throw new GameError("Profil topilmadi", 404);
    const prev = snap.data()?.nutritionDay;
    const n = prev?.day === today ? Number(prev.n) || 0 : 0;
    if (n >= DAILY_ANALYSES) throw new NutritionError("Bugungi tahlil limiti tugadi (kuniga 10 ta). Ertaga qaytib keling.", 429);
    tx.set(ref, { nutritionDay: { day: today, n: n + 1 } }, { merge: true });
    return n + 1;
  });
  try {
    const result = await analyzeFoodImageWithGemini(image, mime);
    return { ...result, left: DAILY_ANALYSES - used };
  } catch (e) {
    // The player got nothing, so give the slot back.
    await ref.set({ nutritionDay: { day: today, n: Math.max(0, used - 1) } }, { merge: true }).catch(() => undefined);
    throw e;
  }
}
