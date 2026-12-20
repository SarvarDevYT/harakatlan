// Treasure chests on the map. Every player has their own chests each day: a cell
// holds a chest when a fixed hash of (cell, day) says so, so nothing is stored
// and the phone can work out where the chests are by itself. Walking into the
// cell opens it. lib/game/chests.dart mirrors these formulas; keep them in step.

import { type Cell, cellKey } from "./grid";

/** About one cell in this many holds a chest. */
export const CHEST_ONE_IN = 70;
/** Chests a player can open per day. */
export const MAX_CHESTS_PER_DAY = 8;

/** Whole days since 1970 in Tashkent time (UTC+5), the same clock as the daily reset. */
export const dayNumber = (atMs: number = Date.now()): number => Math.floor((atMs + 5 * 3600 * 1000) / 86400000);

/** 32-bit integer mix of a cell and a day. Uses only operations that behave the same in Dart. */
export function chestHash(ix: number, iy: number, day: number): number {
  let h = (Math.imul(ix, 73856093) ^ Math.imul(iy, 19349663) ^ Math.imul(day, 83492791)) >>> 0;
  h = (h ^ (h >>> 13)) >>> 0;
  h = Math.imul(h, 1274126177) >>> 0;
  return (h ^ (h >>> 16)) >>> 0;
}

export const isChestCell = (cell: Cell, day: number): boolean => chestHash(cell.ix, cell.iy, day) % CHEST_ONE_IN === 0;

export interface ChestReward {
  kind: "infantry" | "cavalry" | "bombs";
  amount: number;
}

/** What is inside: mostly soldiers, now and then bombs. Decided by the same hash. */
export function chestReward(cell: Cell, day: number): ChestReward {
  const h = chestHash(cell.ix, cell.iy, day);
  const roll = (h >>> 8) % 100;
  const spread = (h >>> 16) % 20;
  if (roll < 55) return { kind: "infantry", amount: 20 + spread };
  if (roll < 85) return { kind: "cavalry", amount: 10 + (spread >> 1) };
  if (roll < 97) return { kind: "bombs", amount: 1 };
  return { kind: "bombs", amount: 3 };
}

export interface OpenedChest extends ChestReward {
  ix: number;
  iy: number;
}

/** Which of the cells just walked hold an unopened chest, up to the daily limit. */
export function openChests(walked: readonly Cell[], day: number, alreadyOpened: readonly string[]): OpenedChest[] {
  const opened = new Set(alreadyOpened);
  const result: OpenedChest[] = [];
  for (const cell of walked) {
    if (opened.size >= MAX_CHESTS_PER_DAY) break;
    const key = cellKey(cell);
    if (opened.has(key) || !isChestCell(cell, day)) continue;
    opened.add(key);
    result.push({ ix: cell.ix, iy: cell.iy, ...chestReward(cell, day) });
  }
  return result;
}
