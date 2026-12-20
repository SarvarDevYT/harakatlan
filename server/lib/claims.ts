// The rules for taking land cell by cell. Pure (no database), so they can be
// tested on their own; lib/world.ts applies the result inside a transaction.

import { type Cell, cellKey, chunkId } from "./grid";

/** A claimed cell cannot be taken by someone else for this long. */
export const PROTECT_MS = 30 * 60 * 1000;
/** Re-walking your own cell only rewrites it when it is older than this. */
export const REFRESH_OWN_MS = 10 * 60 * 1000;

export interface StoredCell {
  o: string;
  t: number;
}

export interface ClaimPlan {
  claimed: number;
  stolen: number;
  blocked: number;
  /** previous owner -> how many of their cells were taken */
  victims: Map<string, number>;
  /** chunk id -> cells to write */
  writes: Map<string, Record<string, StoredCell>>;
}

/** How the walker stands to the current owner of a cell. */
export type OwnerRelation = "ally" | "gone" | "other";

/** Every other player who owns one of the cells in `wanted`. */
export function ownersOf(
  wanted: readonly Cell[],
  existing: ReadonlyMap<string, Record<string, StoredCell>>,
  uid: string
): string[] {
  const owners = new Set<string>();
  for (const cell of wanted) {
    const owner = existing.get(chunkId(cell))?.[cellKey(cell)]?.o;
    if (owner && owner !== uid) owners.add(owner);
  }
  return [...owners];
}

/**
 * Decides, cell by cell, what walking through `wanted` changes. Pure, so it is
 * unit-testable. Land of a deleted account is free at once; land of a clanmate
 * is never taken.
 */
export function planClaims(
  wanted: readonly Cell[],
  existing: ReadonlyMap<string, Record<string, StoredCell>>,
  uid: string,
  now: number,
  relationOf: (owner: string) => OwnerRelation = () => "other"
): ClaimPlan {
  let claimed = 0;
  let stolen = 0;
  let blocked = 0;
  const writes = new Map<string, Record<string, StoredCell>>();
  const victims = new Map<string, number>();
  for (const cell of wanted) {
    const id = chunkId(cell);
    const key = cellKey(cell);
    const current = existing.get(id)?.[key];
    let take = false;
    if (!current) {
      claimed++;
      take = true;
    } else if (current.o === uid) {
      take = now - current.t > REFRESH_OWN_MS;
    } else if (relationOf(current.o) === "gone") {
      claimed++;
      take = true;
    } else if (relationOf(current.o) === "ally" || now - current.t < PROTECT_MS) {
      blocked++;
    } else {
      stolen++;
      victims.set(current.o, (victims.get(current.o) ?? 0) + 1);
      take = true;
    }
    if (take) writes.set(id, { ...(writes.get(id) ?? {}), [key]: { o: uid, t: now } });
  }
  return { claimed, stolen, blocked, victims, writes };
}

/** Walks from the same thief within this long are folded into one message. */
export const LAND_LOST_MERGE_MS = 10 * 60 * 1000;
const INBOX_LIMIT = 20;

export interface LandLostItem {
  id: string;
  kind: string;
  by: string;
  at: number;
  cells?: number;
  read: boolean;
}

/**
 * Adds "X took N of your cells" to an inbox. A thief walking across your land
 * would otherwise bury the inbox, so an unread message from the same person in
 * the last few minutes just gets its count raised.
 */
export function addLandLost<T extends LandLostItem>(inbox: readonly T[], by: string, cells: number, now: number, makeItem: (n: LandLostItem) => T): T[] {
  const last = inbox[inbox.length - 1];
  if (last && last.kind === "landLost" && last.by === by && !last.read && now - last.at < LAND_LOST_MERGE_MS) {
    return [...inbox.slice(0, -1), { ...last, cells: (last.cells ?? 0) + cells, at: now }];
  }
  const item = makeItem({ id: `${now}_land_${by.slice(0, 4)}`, kind: "landLost", by, at: now, cells, read: false });
  return [...inbox, item].slice(-INBOX_LIMIT);
}
