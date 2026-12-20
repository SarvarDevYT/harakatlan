// Who may see where a player is. Pure rules (no database) so they can be tested
// on their own; lib/world.ts applies them when it builds a map view.
//
//   all    - everybody sees a blurred position (~100 m), clanmates see it exactly
//   clan   - only clanmates see the player, exactly
//   hidden - nobody sees the player
//
// Cells a player has claimed are also a trail of where they walked, so for
// people outside the clan they only appear after a delay.

export type Visibility = "all" | "clan" | "hidden";

export const VISIBILITIES: readonly Visibility[] = ["all", "clan", "hidden"];

/** Blurred positions snap to the middle of a 0.001 degree square (about 111 m). */
export const BLUR_DEG = 0.001;

/** How long a stranger waits before a freshly claimed cell shows up on their map. */
export const STRANGER_CELL_DELAY_MS: Record<Visibility, number> = {
  all: 2 * 60 * 1000,
  clan: 15 * 60 * 1000,
  hidden: 15 * 60 * 1000,
};

export function parseVisibility(raw: unknown): Visibility | null {
  return typeof raw === "string" && (VISIBILITIES as readonly string[]).includes(raw) ? (raw as Visibility) : null;
}

/** Reads the setting from a user document; older accounts only have the `ghost` flag. */
export function visibilityOf(user: { visibility?: unknown; ghost?: unknown }): Visibility {
  return parseVisibility(user.visibility) ?? (user.ghost === true ? "hidden" : "clan");
}

/** Moves a position to the centre of its blur square. The same place always gives the same answer. */
export function blurPosition(lat: number, lng: number): { lat: number; lng: number } {
  const snap = (v: number) => (Math.floor(v / BLUR_DEG) + 0.5) * BLUR_DEG;
  return { lat: snap(lat), lng: snap(lng) };
}

export interface Viewer {
  id: string;
  clanId: string | null;
}

export interface Target {
  id: string;
  clanId: string | null;
  visibility: Visibility;
}

export const isClanmate = (viewer: Viewer, target: Target): boolean =>
  viewer.clanId !== null && target.clanId !== null && viewer.clanId === target.clanId;

/** What `viewer` gets to know about `target`'s position: exact, blurred, or nothing. */
export function positionAccess(viewer: Viewer, target: Target): "exact" | "blurred" | null {
  if (viewer.id === target.id) return "exact";
  if (target.visibility === "hidden") return null;
  if (isClanmate(viewer, target)) return "exact";
  return target.visibility === "all" ? "blurred" : null;
}

/** Age (ms) a claimed cell must have before `viewer` may see it. */
export function cellDelayMs(viewer: Viewer, owner: Target): number {
  if (viewer.id === owner.id || isClanmate(viewer, owner)) return 0;
  return STRANGER_CELL_DELAY_MS[owner.visibility];
}
