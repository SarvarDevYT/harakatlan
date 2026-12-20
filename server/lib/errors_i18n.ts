// Server error messages are written in Uzbek at the throw site. This module
// translates them for clients that send `X-Lang: ru|en` (Uzbek is the default
// and is returned untouched). Unknown messages fall back to the Uzbek text.

export type Lang = "uz" | "ru" | "en";

type Pair = readonly [ru: string, en: string];

const EXACT: Record<string, Pair> = {
  "POST kerak": ["Нужен POST-запрос", "POST request required"],
  "Faqat POST so'rovi qabul qilinadi": ["Принимаются только POST-запросы", "Only POST requests are accepted"],
  "Bunday amal yo'q": ["Такого действия нет", "No such action"],
  "Serverda xatolik, birozdan keyin urining": ["Ошибка сервера, попробуйте позже", "Server error, please try again shortly"],
  "Kod yaratib bo'lmadi, qayta urining": ["Не удалось создать код, попробуйте ещё раз", "Could not create a code, please try again"],
  "Avval ro'yxatdan o'ting": ["Сначала зарегистрируйтесь", "Please sign up first"],
  "Akkaunt topilmadi": ["Аккаунт не найден", "Account not found"],
  "Profil topilmadi": ["Профиль не найден", "Profile not found"],
  "Parol kamida 4 ta belgidan iborat bo'lishi kerak": ["Пароль должен быть не короче 4 символов", "The password must be at least 4 characters"],
  "Bu ism band! Boshqa ism tanlang yoki Kirish bo'limidan kiring": ["Это имя занято! Выберите другое или войдите", "That name is taken! Pick another or sign in"],
  "Taklif kodi topilmadi. Tekshirib qayta kiriting": ["Код приглашения не найден. Проверьте и введите снова", "Invite code not found. Check it and try again"],
  "Parolni kiriting": ["Введите пароль", "Enter the password"],
  "Ism yoki parol noto'g'ri": ["Неверное имя или пароль", "Wrong name or password"],
  "Raqib noto'g'ri": ["Неверный соперник", "Invalid opponent"],
  "Bugungi hujumlar tugadi, ertaga qayting": ["Атаки на сегодня закончились, возвращайтесь завтра", "Today's attacks are used up, come back tomorrow"],
  "Qo'shiningiz yo'q: yuring, har km 10 piyoda va 2 otliq beradi": ["У вас нет войск: идите пешком, каждый км даёт 10 пехотинцев и 2 всадника", "You have no troops: walk, each km gives 10 infantry and 2 cavalry"],
  "Bu o'yinchi boshqa ligada": ["Этот игрок в другой лиге", "This player is in another league"],
  "Siz allaqachon klandasiz": ["Вы уже в клане", "You are already in a clan"],
  "Bunday taklif kodi yo'q": ["Такого кода приглашения нет", "No such invite code"],
  "Avval hozirgi klandan chiqing": ["Сначала выйдите из текущего клана", "Leave your current clan first"],
  "Klan to'la": ["Клан заполнен", "The clan is full"],
  "Siz klanda emassiz": ["Вы не в клане", "You are not in a clan"],
  "Klan topilmadi": ["Клан не найден", "Clan not found"],
  "Klan to'la (maksimum 30 a'zo)": ["Клан заполнен (максимум 30 участников)", "The clan is full (30 members max)"],
  "Foydalanuvchi topilmadi": ["Пользователь не найден", "User not found"],
  "Avval yuring": ["Сначала пройдитесь", "Walk first"],
  "Bugun klanga qo'shdingiz": ["Сегодня вы уже вносили вклад в клан", "You already contributed to the clan today"],
  "Bunday sovg'a yo'q": ["Такой награды нет", "No such reward"],
  "Bu sovg'a hali ochilmagan": ["Эта награда ещё не открыта", "This reward is not unlocked yet"],
  "Hozircha seriya sovg'asi yo'q": ["Пока нет награды за серию", "No streak reward yet"],
  "Bunday vazifa yo'q": ["Такого задания нет", "No such quest"],
  "Bu sovg'a allaqachon olingan": ["Эта награда уже получена", "This reward was already claimed"],
  "Vazifa hali bajarilmagan": ["Задание ещё не выполнено", "The quest is not completed yet"],
  "Hudud uchun kamida 3 ta nuqta kerak": ["Для территории нужно минимум 3 точки", "A territory needs at least 3 points"],
  "Yurish izi uzilib qolgan, hudud saqlanmadi": ["Маршрут прерван, территория не сохранена", "The walked route has a gap, the territory was not saved"],
  "Ko'rinish rejimi noto'g'ri": ["Некорректный режим видимости", "Invalid visibility mode"],
  "Bugungi tahlil limiti tugadi (kuniga 10 ta). Ertaga qaytib keling.": ["Лимит анализов на сегодня исчерпан (10 в день). Возвращайтесь завтра.", "Today's analysis limit is used up (10 per day). Come back tomorrow."],
  "AI hozir band, birozdan keyin urining": ["ИИ сейчас занят, попробуйте чуть позже", "The AI is busy right now, please try again shortly"],
  "AI tahlil hozircha sozlanmagan": ["ИИ-анализ пока не настроен", "AI analysis is not set up yet"],
  "Kunlik maqsad hali bajarilmagan": ["Дневная цель ещё не выполнена", "The daily goal is not completed yet"],
  "Joylashuv noto'g'ri": ["Некорректное местоположение", "Invalid location"],
  "Xarita maydoni juda katta": ["Слишком большая область карты", "The map area is too large"],
  "Hudud juda katta, hudud saqlanmadi": ["Территория слишком большая, она не сохранена", "The territory is too large and was not saved"],
  "AI serveri bilan bog'lanishda xatolik yuz berdi": ["Ошибка соединения с ИИ-сервером", "Could not reach the AI server"],
  "AI modelidan javob olinmadi": ["Нет ответа от ИИ-модели", "No response from the AI model"],
  "AI javobini o'qib bo'lmadi": ["Не удалось прочитать ответ ИИ", "Could not read the AI response"],
  "Tahlil ma'lumotlari noto'g'ri": ["Некорректные данные анализа", "The analysis data is invalid"],
  "Rasm hajmi juda katta (maksimal 10 MB bo'lishi kerak)": ["Фото слишком большое (максимум 10 МБ)", "The photo is too large (10 MB max)"],
  "Rasm ma'lumotlari yaroqsiz yoki bo'sh": ["Данные фото недействительны или пусты", "The photo data is invalid or empty"],
  "Rasm ma'lumotlari yuborilmadi (image yoki base64 maydoni bo'sh)": ["Данные фото не отправлены", "No photo data was sent"],
  "Rasmda ovqat aniqlanmadi. Iltimos, taom yoki oziq-ovqat mahsulotining aniq rasmini yuklang.": ["Еда на фото не распознана. Загрузите чёткое фото блюда или продукта.", "No food was recognised. Please upload a clear photo of a dish or food item."],
};

const FIELD: Record<string, Pair> = {
  Ism: ["Имя", "Name"],
  "Klan nomi": ["Название клана", "Clan name"],
  Teg: ["Тег", "Tag"],
};

type Rule = readonly [RegExp, (m: RegExpMatchArray) => Pair];

const field = (k: string): Pair => FIELD[k] ?? [k, k];

const RULES: Rule[] = [
  [/^(.+) kerak$/, (m) => [`${field(m[1])[0]} обязательно`, `${field(m[1])[1]} is required`]],
  [
    /^(.+) (\d+)–(\d+) belgidan iborat bo'lsin$/,
    (m) => [
      `${field(m[1])[0]}: от ${m[2]} до ${m[3]} символов`,
      `${field(m[1])[1]} must be ${m[2]}–${m[3]} characters`,
    ],
  ],
  [
    /^(.+) hozir bayroq ostida, keyinroq urining$/,
    (m) => [`${m[1]} сейчас под защитой флага, атакуйте позже`, `${m[1]} is under a flag right now, attack later`],
  ],
  [
    /^(.+) allaqachon boshqa klanda$/,
    (m) => [`${m[1]} уже состоит в другом клане`, `${m[1]} is already in another clan`],
  ],
  [
    /^Faqat JPG, PNG yoki WEBP rasmlar qabul qilinadi\. Kiritilgan format: (.+)$/,
    (m) => [`Принимаются только JPG, PNG или WEBP. Ваш формат: ${m[1]}`, `Only JPG, PNG or WEBP photos are accepted. Your format: ${m[1]}`],
  ],
  [
    /^Gemini tahlilida xatolik \((\d+)\)$/,
    (m) => [`Ошибка анализа ИИ (${m[1]})`, `AI analysis error (${m[1]})`],
  ],
];

export function parseLang(raw: unknown): Lang {
  const v = String(Array.isArray(raw) ? raw[0] : (raw ?? "")).toLowerCase();
  return v === "ru" || v === "en" ? v : "uz";
}

export function localizeError(message: string, lang: Lang): string {
  if (lang === "uz") return message;
  const idx = lang === "ru" ? 0 : 1;
  const exact = EXACT[message];
  if (exact) return exact[idx];
  for (const [re, build] of RULES) {
    const m = message.match(re);
    if (m) return build(m)[idx];
  }
  return message;
}
