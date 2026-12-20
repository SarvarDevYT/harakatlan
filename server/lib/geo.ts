// Pure geometry helpers for walked territories. The server computes the area
// itself and never trusts a client-supplied figure.

export interface GeoPoint {
  lat: number;
  lng: number;
}

const EARTH_RADIUS_KM = 6371.0088;
const toRad = (deg: number): number => (deg * Math.PI) / 180;

/** Largest gap between two consecutive GPS samples we accept (km). */
export const MAX_SEGMENT_KM = 2;
/** Territory sizes beyond this are not reachable on foot in one session (km²). */
export const MAX_TERRITORY_KM2 = 25;
export const MAX_TERRITORY_POINTS = 200;

export function isValidCoordinate(p: GeoPoint): boolean {
  return Number.isFinite(p.lat) && Number.isFinite(p.lng) && Math.abs(p.lat) <= 90 && Math.abs(p.lng) <= 180;
}

/** Great-circle distance between two points in kilometres (haversine). */
export function distanceKm(a: GeoPoint, b: GeoPoint): number {
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * EARTH_RADIUS_KM * Math.asin(Math.min(1, Math.sqrt(h)));
}

/**
 * Area of the closed polygon in km². Uses a local equirectangular projection
 * around the polygon's centre, which is accurate to well under 1% for city-sized
 * shapes. Self-intersecting walks give the absolute shoelace value.
 */
export function polygonAreaKm2(points: readonly GeoPoint[]): number {
  if (points.length < 3) return 0;
  const lat0 = points.reduce((s, p) => s + p.lat, 0) / points.length;
  const kmPerDegLat = (Math.PI / 180) * EARTH_RADIUS_KM;
  const kmPerDegLng = kmPerDegLat * Math.cos(toRad(lat0));
  let twiceArea = 0;
  for (let i = 0; i < points.length; i++) {
    const a = points[i];
    const b = points[(i + 1) % points.length];
    twiceArea += a.lng * kmPerDegLng * (b.lat * kmPerDegLat) - b.lng * kmPerDegLng * (a.lat * kmPerDegLat);
  }
  return Math.abs(twiceArea) / 2;
}

/** Largest distance between consecutive points (the closing edge is not counted). */
export function maxSegmentKm(points: readonly GeoPoint[]): number {
  let max = 0;
  for (let i = 1; i < points.length; i++) max = Math.max(max, distanceKm(points[i - 1], points[i]));
  return max;
}

/** Keeps at most `limit` points, evenly spread, always including first and last. */
export function downsample<T>(items: readonly T[], limit: number): T[] {
  if (items.length <= limit) return [...items];
  const out: T[] = [];
  for (let i = 0; i < limit; i++) out.push(items[Math.round((i * (items.length - 1)) / (limit - 1))]);
  return out;
}
