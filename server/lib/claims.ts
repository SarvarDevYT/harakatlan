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
  /** chunk id -> cells to write */
  writes: Map<string, Record<string, StoredCell>>;
}

/** Decides, cell by cell, what walking through `wanted` changes. Pure, so it is unit-testable. */
export function planClaims(
  wanted: readonly Cell[],
  existing: ReadonlyMap<string, Record<string, StoredCell>>,
  uid: string,
  now: number
): ClaimPlan {
  let claimed = 0;
  let stolen = 0;
  let blocked = 0;
  const writes = new Map<string, Record<string, StoredCell>>();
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
    } else if (now - current.t < PROTECT_MS) {
      blocked++;
    } else {
      stolen++;
      take = true;
    }
    if (take) writes.set(id, { ...(writes.get(id) ?? {}), [key]: { o: uid, t: now } });
  }
  return { claimed, stolen, blocked, writes };
}
