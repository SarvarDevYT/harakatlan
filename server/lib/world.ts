// Live world map: walking claims land cell by cell, and everybody sees who is
// out walking right now. Called from api/[action].ts (claimCells, getMapView,
// setVisibility). Cell ownership lives in `chunks/{cx_cy}`, presence on `users/{uid}`.

import { FieldValue, Timestamp } from "firebase-admin/firestore";

import { db, GameError, type InboxItem } from "./game";
import { addLandLost, ownersOf, planClaims, type OwnerRelation, type StoredCell } from "./claims";
import { dayNumber, openChests, type OpenedChest } from "./chests";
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

const DAILY_GOAL_CELLS = 40;
const DAILY_GOAL_BOMBS = 1;

function dailyInfo(me: Data, today: string, cellsToday: number) {
  return { n: cellsToday, goal: DAILY_GOAL_CELLS, bombs: DAILY_GOAL_BOMBS, claimed: me.dailyGoalClaimed === today };
}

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
        today: dailyInfo(me, today, usedToday),
        chests: [] as OpenedChest[],
      };
    }

    const wanted = cells.slice(0, room);
    const chunkIds = [...new Set(wanted.map(chunkId))];
    const snaps = await tx.getAll(...chunkIds.map(chunkRef));
    const existing = new Map<string, Record<string, StoredCell>>();
    snaps.forEach((s, i) => existing.set(chunkIds[i], (s.data()?.cells ?? {}) as Record<string, StoredCell>));

    // Everything is read before the first write. First: who owns the cells here?
    const otherOwners = ownersOf(wanted, existing, uid);
    const ownerSnaps = otherOwners.length ? await tx.getAll(...otherOwners.map(userRef)) : [];
    const ownerDocs = new Map(otherOwners.map((id, i) => [id, ownerSnaps[i]]));
    const myClan = typeof me.clanId === "string" && me.clanId ? me.clanId : null;
    const relationOf = (owner: string): OwnerRelation => {
      const snap = ownerDocs.get(owner);
      if (!snap || !snap.exists) return "gone";
      return myClan !== null && (snap.data() as Data).clanId === myClan ? "ally" : "other";
    };

    const { claimed, stolen, blocked, victims, writes } = planClaims(wanted, existing, uid, now, relationOf);

    // Tell each player who lost land.
    for (const [victim, count] of victims) {
      const snap = ownerDocs.get(victim);
      if (!snap || !snap.exists) continue; // account was deleted
      const owner = snap.data() as { inbox?: InboxItem[] };
      const inbox = addLandLost(owner.inbox ?? [], String(me.name ?? "?"), count, now, (n) => ({
        ...n,
        kind: "landLost",
        defenseLost: 0,
        soldiersLost: 0,
      }) as InboxItem);
      tx.update(userRef(victim), { inbox });
    }

    // Chests are opened by walking into their cell, whoever owns it.
    const dayNo = dayNumber(now);
    const openedBefore: string[] = me.chestsDay?.day === dayNo && Array.isArray(me.chestsDay.keys) ? me.chestsDay.keys : [];
    const chests = openChests(cells, dayNo, openedBefore);

    for (const [id, changed] of writes) tx.set(chunkRef(id), { cells: changed }, { merge: true });

    const gained = claimed + stolen;
    const sum = (kind: string) => chests.filter((c) => c.kind === kind).reduce((s, c) => s + c.amount, 0);
    tx.set(
      userRef(uid),
      {
        ...presence,
        cellsClaimed: FieldValue.increment(gained),
        cellsDay: { day: today, n: usedToday + gained },
        ...(chests.length
          ? {
              infantry: FieldValue.increment(sum("infantry")),
              cavalry: FieldValue.increment(sum("cavalry")),
              bombs: FieldValue.increment(sum("bombs")),
              chestsDay: { day: dayNo, keys: [...openedBefore, ...chests.map((c) => cellKey(c))] },
            }
          : {}),
      },
      { merge: true }
    );
    return {
      claimed,
      stolen,
      blocked,
      total: (Number(me.cellsClaimed) || 0) + gained,
      reason: "ok",
      today: dailyInfo(me, today, usedToday + gained),
      chests,
    };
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
          clanId: targetOf(d.id, u).clanId,
          lat: shown.lat,
          lng: shown.lng,
          approx: access === "blurred",
          moving: u.moving === true,
          castleLevel: Number(u.castleLevel ?? 1),
          seenSecondsAgo: Math.max(0, Math.round((now - (u.lastSeenAt as Timestamp).toMillis()) / 1000)),
        },
      ];
    });

  // Clan tags for everyone drawn on this screen.
  const ownerClanIds = ownerDocs.map((u, i) => targetOf(ownerIds[i], u).clanId);
  const clanIds = [...new Set([...ownerClanIds, ...players.map((p) => p.clanId)].filter((c): c is string => !!c))];
  const clanSnaps = clanIds.length ? await db().getAll(...clanIds.map((id) => db().collection("clans").doc(id))) : [];
  const tagOf = new Map(clanIds.map((id, i) => [id, String(clanSnaps[i].data()?.tag ?? "")]));
  const clanTag = (id: string | null) => (id ? tagOf.get(id) || null : null);

  const today = dayKey();
  const dayNo = dayNumber(now);
  const visibility = visibilityOf(mine);
  return {
    cells: cellRows,
    owners: owners.map((o, i) => ({ ...o, clanId: ownerClanIds[i], clanTag: clanTag(ownerClanIds[i]) })),
    players: players.map((p) => ({ ...p, clanTag: clanTag(p.clanId) })),
    me: {
      visibility,
      ghost: visibility === "hidden",
      total: Number(mine.cellsClaimed) || 0,
      clanId: viewer.clanId,
      clanTag: clanTag(viewer.clanId),
      today: dailyInfo(mine, today, mine.cellsDay?.day === today ? Number(mine.cellsDay.n) || 0 : 0),
      chestsOpened: mine.chestsDay?.day === dayNo && Array.isArray(mine.chestsDay.keys) ? mine.chestsDay.keys : [],
      dayNumber: dayNo,
    },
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

/** Pays the daily goal reward once per day. */
export async function claimDailyGoal(uid: string) {
  const today = dayKey();
  return db().runTransaction(async (tx) => {
    const snap = await tx.get(userRef(uid));
    if (!snap.exists) throw new GameError("Profil topilmadi", 404);
    const me = snap.data() as Data;
    const done = me.cellsDay?.day === today ? Number(me.cellsDay.n) || 0 : 0;
    if (me.dailyGoalClaimed === today) throw new GameError("Bu sovg'a allaqachon olingan");
    if (done < DAILY_GOAL_CELLS) throw new GameError("Kunlik maqsad hali bajarilmagan");
    tx.set(userRef(uid), { bombs: FieldValue.increment(DAILY_GOAL_BOMBS), dailyGoalClaimed: today }, { merge: true });
    return { bombs: DAILY_GOAL_BOMBS };
  });
}
