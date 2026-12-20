// Live world map: walking claims land cell by cell, and everybody sees who is
// out walking right now. Called from api/[action].ts (claimCells, getMapView,
// setVisibility). Cell ownership lives in `chunks/{cx_cy}`, presence on `users/{uid}`.

import { FieldValue, Timestamp } from "firebase-admin/firestore";

import { db, GameError, type InboxItem } from "./game";
import { addLandLost, planClaims, type StoredCell } from "./claims";
import { type Cell, cellCenter, cellKey, chunkId, chunkIdsInBounds, isValidCell, parseCellKey } from "./grid";
import { distanceKm, isValidCoordinate } from "./geo";
import { blurPosition, cellDelayMs, parseVisibility, positionAccess, visibilityOf, type Target, type Viewer } from "./privacy";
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

    const { claimed, stolen, blocked, victims, writes } = planClaims(wanted, existing, uid, now);

    // Everything is read before the first write: tell each player who lost land.
    const victimIds = [...victims.keys()];
    const victimSnaps = victimIds.length ? await tx.getAll(...victimIds.map(userRef)) : [];
    victimSnaps.forEach((snap, i) => {
      if (!snap.exists) return; // account was deleted
      const owner = snap.data() as { inbox?: InboxItem[] };
      const inbox = addLandLost(owner.inbox ?? [], String(me.name ?? "?"), victims.get(victimIds[i]) ?? 0, now, (n) => ({
        ...n,
        kind: "landLost",
        defenseLost: 0,
        soldiersLost: 0,
      }) as InboxItem);
      tx.update(userRef(victimIds[i]), { inbox });
    });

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

/** Chooses who may see this player: everybody (blurred), the clan only, or nobody. */
export async function setVisibility(uid: string, data: Data) {
  const visibility = parseVisibility(data.visibility);
  if (!visibility) throw new GameError("Ko'rinish rejimi noto'g'ri");
  await userRef(uid).set({ visibility, ghost: visibility === "hidden" }, { merge: true });
  return { visibility };
}

/** Older app versions only know the on/off switch. */
export async function setGhost(uid: string, data: Data) {
  return setVisibility(uid, { visibility: data.ghost === true ? "hidden" : "all" });
}

const targetOf = (id: string, u: Data): Target => ({
  id,
  clanId: typeof u.clanId === "string" && u.clanId ? u.clanId : null,
  visibility: visibilityOf(u),
});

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

  const now = Date.now();
  const mine = ((await userRef(uid).get()).data() ?? {}) as Data;
  const viewer: Viewer = { id: uid, clanId: targetOf(uid, mine).clanId };

  const chunkSnaps = await db().getAll(...chunkIdsInBounds(minLat, maxLat, minLng, maxLng).map(chunkRef));
  const ownerIndex = new Map<string, number>();
  const ownerIds: string[] = [];
  const rawRows: { ix: number; iy: number; idx: number; ageMs: number }[] = [];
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
      rawRows.push({ ix: cell.ix, iy: cell.iy, idx, ageMs: Math.max(0, now - value.t) });
    }
  }

  const ownerSnaps = ownerIds.length ? await db().getAll(...ownerIds.map(userRef)) : [];
  const ownerDocs = ownerSnaps.map((s) => (s.data() ?? {}) as Data);
  // Land of a deleted account is free again, so it is not drawn.
  const ownerExists = ownerSnaps.map((s) => s.exists);
  const owners = ownerDocs.map((u, i) => ({
    id: ownerIds[i],
    name: String(u.name ?? "?"),
    castleLevel: Number(u.castleLevel ?? 1),
    mine: ownerIds[i] === uid,
  }));
  // A stranger's fresh cells would show exactly where they are walking right now.
  const delays = ownerDocs.map((u, i) => cellDelayMs(viewer, targetOf(ownerIds[i], u)));
  const cellRows = rawRows
    .filter((r) => ownerExists[r.idx] && r.ageMs >= delays[r.idx])
    .map((r) => [r.ix, r.iy, r.idx, Math.round(r.ageMs / 1000)]);

  const since = Timestamp.fromMillis(now - PRESENCE_WINDOW_MS);
  const presence = await db()
    .collection("users")
    .where("lastSeenAt", ">", since)
    .orderBy("lastSeenAt", "desc")
    .limit(MAX_VIEW_PLAYERS)
    .get();
  const players = presence.docs
    .filter((d) => d.id !== uid)
    .flatMap((d) => {
      const u = d.data() as Data;
      const access = positionAccess(viewer, targetOf(d.id, u));
      if (!access || !Number.isFinite(u.lastLat) || !Number.isFinite(u.lastLng)) return [];
      const shown = access === "exact" ? { lat: Number(u.lastLat), lng: Number(u.lastLng) } : blurPosition(u.lastLat, u.lastLng);
      if (shown.lat < minLat || shown.lat > maxLat || shown.lng < minLng || shown.lng > maxLng) return [];
      return [
        {
          id: d.id,
          name: String(u.name ?? "O'yinchi"),
          lat: shown.lat,
          lng: shown.lng,
          approx: access === "blurred",
          moving: u.moving === true,
          castleLevel: Number(u.castleLevel ?? 1),
          seenSecondsAgo: Math.max(0, Math.round((now - (u.lastSeenAt as Timestamp).toMillis()) / 1000)),
        },
      ];
    });

  const visibility = visibilityOf(mine);
  return {
    cells: cellRows,
    owners,
    players,
    me: { visibility, ghost: visibility === "hidden", total: Number(mine.cellsClaimed) || 0 },
    serverTime: now,
  };
}

const LEADERBOARD_SIZE = 20;

interface LeaderRow {
  rank: number;
  id: string;
  name: string;
  castleLevel: number;
  cells: number;
  mine: boolean;
}

/** Players who have claimed the most cells so far, plus where the caller stands. */
export async function getLeaderboard(uid: string) {
  const top = await db().collection("users").orderBy("cellsClaimed", "desc").limit(LEADERBOARD_SIZE).get();
  const rows: LeaderRow[] = top.docs
    .map((d) => ({ id: d.id, u: d.data() as Data }))
    .filter(({ u }) => (Number(u.cellsClaimed) || 0) > 0)
    .map(({ id, u }, i) => ({
      rank: i + 1,
      id,
      name: String(u.name ?? "?"),
      castleLevel: Number(u.castleLevel ?? 1),
      cells: Number(u.cellsClaimed) || 0,
      mine: id === uid,
    }));

  let me: LeaderRow | null = rows.find((r) => r.mine) ?? null;
  if (!me) {
    const mine = ((await userRef(uid).get()).data() ?? {}) as Data;
    const cells = Number(mine.cellsClaimed) || 0;
    if (cells > 0) {
      const ahead = await db().collection("users").where("cellsClaimed", ">", cells).count().get();
      me = { rank: ahead.data().count + 1, id: uid, name: String(mine.name ?? "?"), castleLevel: Number(mine.castleLevel ?? 1), cells, mine: true };
    }
  }
  return { rows, me };
}
