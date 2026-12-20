// Live world map: walking claims land cell by cell, and everybody sees who is
// out walking right now. Called from api/[action].ts (claimCells, getMapView,
// setGhost). Cell ownership lives in `chunks/{cx_cy}`, presence on `users/{uid}`.

import { FieldValue, Timestamp } from "firebase-admin/firestore";

import { db, GameError } from "./game";
import { planClaims, type StoredCell } from "./claims";
import { type Cell, cellCenter, cellKey, chunkId, chunkIdsInBounds, isValidCell, parseCellKey } from "./grid";
import { distanceKm, isValidCoordinate } from "./geo";
import { dayKey } from "./rules";

type Data = Record<string, any>;

const MAX_CELLS_PER_CLAIM = 40;
const MAX_CELLS_PER_DAY = 1500;
/** Cells must be close to the position the phone reports. */
const CLAIM_RADIUS_KM = 0.25;
/** About 43 km/h: faster than that between two reports is not walking. */
const MAX_SPEED_MS = 12;
const SPEED_CHECK_MIN_M = 200;
const PRESENCE_WINDOW_MS = 5 * 60 * 1000;
const MAX_VIEW_SPAN_DEG = 0.04;
const MAX_VIEW_OWNERS = 60;
const MAX_VIEW_PLAYERS = 120;

const userRef = (uid: string) => db().collection("users").doc(uid);
const chunkRef = (id: string) => db().collection("chunks").doc(id);

function parseCells(raw: unknown, pos: { lat: number; lng: number }): Cell[] {
  const list: unknown[] = Array.isArray(raw) ? raw.slice(0, MAX_CELLS_PER_CLAIM) : [];
  const seen = new Set<string>();
  const cells: Cell[] = [];
  for (const item of list) {
    if (!Array.isArray(item)) continue;
    const cell: Cell = { ix: Number(item[0]), iy: Number(item[1]) };
    if (!isValidCell(cell)) continue;
    if (distanceKm(pos, cellCenter(cell)) > CLAIM_RADIUS_KM) continue;
    const key = cellKey(cell);
    if (seen.has(key)) continue;
    seen.add(key);
    cells.push(cell);
  }
  return cells;
}


/** Records where the player is and gives them every cell they just walked through. */
export async function claimCells(uid: string, data: Data) {
  const pos = { lat: Number(data.lat), lng: Number(data.lng) };
  if (!isValidCoordinate(pos)) throw new GameError("Joylashuv noto'g'ri");
  const cells = parseCells(data.cells, pos);
  const moving = data.moving === true;
  const now = Date.now();
  const today = dayKey();

  return db().runTransaction(async (tx) => {
    const meSnap = await tx.get(userRef(uid));
    if (!meSnap.exists) throw new GameError("Profil topilmadi", 404);
    const me = meSnap.data() as Data;

    const prevSeen = me.lastSeenAt instanceof Timestamp ? me.lastSeenAt.toMillis() : 0;
    const hasPrev = Number.isFinite(me.lastLat) && Number.isFinite(me.lastLng) && prevSeen > 0;
    let tooFast = false;
    if (hasPrev && now - prevSeen > 0 && now - prevSeen < 3600 * 1000) {
      const meters = distanceKm({ lat: me.lastLat, lng: me.lastLng }, pos) * 1000;
      tooFast = meters > SPEED_CHECK_MIN_M && meters / ((now - prevSeen) / 1000) > MAX_SPEED_MS;
    }

    const usedToday = me.cellsDay?.day === today ? Number(me.cellsDay.n) || 0 : 0;
    const room = Math.max(0, MAX_CELLS_PER_DAY - usedToday);

    const presence = { lastLat: pos.lat, lastLng: pos.lng, lastSeenAt: Timestamp.fromMillis(now), moving };
    if (tooFast || room === 0 || cells.length === 0) {
      tx.set(userRef(uid), presence, { merge: true });
      return {
        claimed: 0,
        stolen: 0,
        blocked: 0,
        total: Number(me.cellsClaimed) || 0,
        reason: tooFast ? "speed" : room === 0 ? "daily" : "none",
      };
    }

    const wanted = cells.slice(0, room);
    const chunkIds = [...new Set(wanted.map(chunkId))];
    const snaps = await tx.getAll(...chunkIds.map(chunkRef));
    const existing = new Map<string, Record<string, StoredCell>>();
    snaps.forEach((s, i) => existing.set(chunkIds[i], (s.data()?.cells ?? {}) as Record<string, StoredCell>));

    const { claimed, stolen, blocked, writes } = planClaims(wanted, existing, uid, now);

    for (const [id, changed] of writes) tx.set(chunkRef(id), { cells: changed }, { merge: true });

    const gained = claimed + stolen;
    tx.set(
      userRef(uid),
      {
        ...presence,
        cellsClaimed: FieldValue.increment(gained),
        cellsDay: { day: today, n: usedToday + gained },
      },
      { merge: true }
    );
    return { claimed, stolen, blocked, total: (Number(me.cellsClaimed) || 0) + gained, reason: "ok" };
  });
}

/** Hides (or shows again) the player's live position for everyone else. */
export async function setGhost(uid: string, data: Data) {
  const ghost = data.ghost === true;
  await userRef(uid).set({ ghost }, { merge: true });
  return { ghost };
}

/** Cells, owners and live players inside a lat/lng box (one screen of the map). */
export async function getMapView(uid: string, data: Data) {
  const minLat = Number(data.minLat);
  const maxLat = Number(data.maxLat);
  const minLng = Number(data.minLng);
  const maxLng = Number(data.maxLng);
  const corners = [
    { lat: minLat, lng: minLng },
    { lat: maxLat, lng: maxLng },
  ];
  if (!corners.every(isValidCoordinate) || maxLat < minLat || maxLng < minLng) {
    throw new GameError("Joylashuv noto'g'ri");
  }
  if (maxLat - minLat > MAX_VIEW_SPAN_DEG || maxLng - minLng > MAX_VIEW_SPAN_DEG) {
    throw new GameError("Xarita maydoni juda katta");
  }

  const chunkSnaps = await db().getAll(...chunkIdsInBounds(minLat, maxLat, minLng, maxLng).map(chunkRef));
  const ownerIndex = new Map<string, number>();
  const ownerIds: string[] = [];
  const cellRows: number[][] = [];
  for (const snap of chunkSnaps) {
    const stored = (snap.data()?.cells ?? {}) as Record<string, StoredCell>;
    for (const [key, value] of Object.entries(stored)) {
      const cell = parseCellKey(key);
      if (!cell) continue;
      const c = cellCenter(cell);
      if (c.lat < minLat || c.lat > maxLat || c.lng < minLng || c.lng > maxLng) continue;
      let idx = ownerIndex.get(value.o);
      if (idx === undefined) {
        if (ownerIds.length >= MAX_VIEW_OWNERS) continue;
        idx = ownerIds.length;
        ownerIndex.set(value.o, idx);
        ownerIds.push(value.o);
      }
      cellRows.push([cell.ix, cell.iy, idx, Math.max(0, Math.round((Date.now() - value.t) / 1000))]);
    }
  }

  const ownerSnaps = ownerIds.length ? await db().getAll(...ownerIds.map(userRef)) : [];
  const owners = ownerSnaps.map((s, i) => {
    const u = (s.data() ?? {}) as Data;
    return { id: ownerIds[i], name: String(u.name ?? "?"), castleLevel: Number(u.castleLevel ?? 1), mine: ownerIds[i] === uid };
  });

  const since = Timestamp.fromMillis(Date.now() - PRESENCE_WINDOW_MS);
  const presence = await db()
    .collection("users")
    .where("lastSeenAt", ">", since)
    .orderBy("lastSeenAt", "desc")
    .limit(MAX_VIEW_PLAYERS)
    .get();
  const players = presence.docs
    .filter((d) => d.id !== uid)
    .map((d) => ({ id: d.id, u: d.data() as Data }))
    .filter(({ u }) => u.ghost !== true && u.lastLat >= minLat && u.lastLat <= maxLat && u.lastLng >= minLng && u.lastLng <= maxLng)
    .map(({ id, u }) => ({
      id,
      name: String(u.name ?? "O'yinchi"),
      lat: Number(u.lastLat),
      lng: Number(u.lastLng),
      moving: u.moving === true,
      castleLevel: Number(u.castleLevel ?? 1),
      seenSecondsAgo: Math.max(0, Math.round((Date.now() - (u.lastSeenAt as Timestamp).toMillis()) / 1000)),
    }));

  const mine = ((await userRef(uid).get()).data() ?? {}) as Data;
  return {
    cells: cellRows,
    owners,
    players,
    me: { ghost: mine.ghost === true, total: Number(mine.cellsClaimed) || 0 },
    serverTime: Date.now(),
  };
}
