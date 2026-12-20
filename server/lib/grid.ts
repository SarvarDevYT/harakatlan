// The world is cut into small square cells (about 44 m x 33 m in Uzbekistan).
// A player who walks through a cell owns it. Cells are grouped into 16 x 16
// chunks, and each chunk is one Firestore document, so reading a screenful of
// map costs a handful of reads and needs no index. The Dart client mirrors
// these formulas in lib/game/grid.dart; keep the two in step.

export const CELL_DEG = 0.0004;
export const CHUNK_CELLS = 16;

/** ix counts cells eastwards (longitude), iy northwards (latitude). */
export interface Cell {
  ix: number;
  iy: number;
}

export const MAX_ABS_IX = Math.ceil(180 / CELL_DEG);
export const MAX_ABS_IY = Math.ceil(90 / CELL_DEG);

export function cellOf(lat: number, lng: number): Cell {
  return { ix: Math.floor(lng / CELL_DEG), iy: Math.floor(lat / CELL_DEG) };
}

export function cellCenter(cell: Cell): { lat: number; lng: number } {
  return { lat: (cell.iy + 0.5) * CELL_DEG, lng: (cell.ix + 0.5) * CELL_DEG };
}

export function isValidCell(cell: Cell): boolean {
  return (
    Number.isInteger(cell.ix) &&
    Number.isInteger(cell.iy) &&
    Math.abs(cell.ix) <= MAX_ABS_IX &&
    Math.abs(cell.iy) <= MAX_ABS_IY
  );
}

export const cellKey = (cell: Cell): string => `${cell.ix}_${cell.iy}`;

export function parseCellKey(key: string): Cell | null {
  const m = /^(-?\d+)_(-?\d+)$/.exec(key);
  if (!m) return null;
  return { ix: Number(m[1]), iy: Number(m[2]) };
}

export const chunkId = (cell: Cell): string =>
  `${Math.floor(cell.ix / CHUNK_CELLS)}_${Math.floor(cell.iy / CHUNK_CELLS)}`;

/** Ids of every chunk that touches the given lat/lng box. */
export function chunkIdsInBounds(minLat: number, maxLat: number, minLng: number, maxLng: number): string[] {
  const lo = cellOf(minLat, minLng);
  const hi = cellOf(maxLat, maxLng);
  const cx0 = Math.floor(lo.ix / CHUNK_CELLS);
  const cx1 = Math.floor(hi.ix / CHUNK_CELLS);
  const cy0 = Math.floor(lo.iy / CHUNK_CELLS);
  const cy1 = Math.floor(hi.iy / CHUNK_CELLS);
  const ids: string[] = [];
  for (let cx = cx0; cx <= cx1; cx++) for (let cy = cy0; cy <= cy1; cy++) ids.push(`${cx}_${cy}`);
  return ids;
}
