import type { VercelRequest, VercelResponse } from "@vercel/node";

import * as game from "../lib/game";
import { analyzeFoodImageWithGemini, NutritionError } from "../lib/nutrition";
import { localizeError, parseLang } from "../lib/errors_i18n";
import * as world from "../lib/world";

type Handler = (uid: string, data: Record<string, unknown>) => Promise<unknown>;

/** Actions that need a logged-in player. POST /api/<action> with a JSON body. */
const actions: Record<string, Handler> = {
  state: (uid) => game.state(uid),
  rename: game.rename,
  reportDistance: game.reportDistance,
  placeTiles: (uid) => game.placeTiles(uid),
  getNeighbors: (uid) => game.getNeighbors(uid),
  attack: game.attack,
  createClan: game.createClan,
  joinClan: game.joinClan,
  leaveClan: (uid) => game.leaveClan(uid),
  pushClanWar: (uid) => game.pushClanWar(uid),
  searchUsers: game.searchUsers,
  addMemberToClan: game.addMemberToClan,
  claimReward: game.claimReward,
  claimStreak: (uid) => game.claimStreak(uid),
  claimQuest: game.claimQuest,
  getReferral: (uid) => game.getReferral(uid),
  deleteAccount: (uid) => game.deleteAccount(uid),
  readInbox: (uid) => game.readInbox(uid),
  saveTerritory: game.saveTerritory,
  claimCells: world.claimCells,
  getMapView: world.getMapView,
  setGhost: world.setGhost,
  setVisibility: world.setVisibility,
  getLeaderboard: world.getLeaderboard,
  claimDailyGoal: world.claimDailyGoal,
  getMapTerritories: (uid) => game.getMapTerritories(uid),
  listClans: () => game.listClans(),
};

export default async function handler(req: VercelRequest, res: VercelResponse) {
  if (req.method === "OPTIONS") return res.status(204).end();
  const lang = parseLang(req.headers["x-lang"]);
  if (req.method !== "POST") return res.status(405).json({ error: localizeError("POST kerak", lang) });

  const action = String(req.query.action ?? "");
  const data = (typeof req.body === "object" && req.body) || {};
  try {
    if (action === "register") return res.status(200).json(await game.register(data));
    if (action === "login") return res.status(200).json(await game.login(data));
    if (action === "analyzeNutrition") {
      const base64Data = String(data.image || data.base64 || "").trim();
      const mimeType = String(data.mimeType || data.contentType || "image/jpeg").trim();
      return res.status(200).json(await analyzeFoodImageWithGemini(base64Data, mimeType));
    }
    const fn = actions[action];
    if (!fn) return res.status(404).json({ error: localizeError("Bunday amal yo'q", lang) });
    const uid = await game.authenticate(req.headers.authorization);
    return res.status(200).json(await fn(uid, data));
  } catch (e) {
    if (e instanceof NutritionError) return res.status(e.statusCode).json({ error: localizeError(e.message, lang) });
    if (e instanceof game.GameError) return res.status(e.status).json({ error: localizeError(e.message, lang) });
    console.error(action, e);
    return res.status(500).json({ error: localizeError("Serverda xatolik, birozdan keyin urining", lang) });
  }
}
