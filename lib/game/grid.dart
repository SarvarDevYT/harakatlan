import 'dart:math' as math;

/// The map is cut into small square cells (about 44 m x 33 m in Uzbekistan).
/// A player owns every cell they walk through. These formulas mirror
/// server/lib/grid.ts exactly; change both together.
const double cellDeg = 0.0004;

/// ix counts cells eastwards (longitude), iy northwards (latitude).
typedef Cell = ({int ix, int iy});

typedef CellBounds = ({double south, double west, double north, double east});

Cell cellOf(double lat, double lng) => (
      ix: (lng / cellDeg).floor(),
      iy: (lat / cellDeg).floor(),
    );

CellBounds cellBounds(Cell c) => (
      south: c.iy * cellDeg,
      west: c.ix * cellDeg,
      north: (c.iy + 1) * cellDeg,
      east: (c.ix + 1) * cellDeg,
    );

/// One int per cell, handy as a map key (valid for any place on Earth).
int cellId(Cell c) => (c.ix + 500000) * 1048576 + (c.iy + 262144);

Cell cellFromId(int id) => (ix: id ~/ 1048576 - 500000, iy: id % 1048576 - 262144);

/// Straight-line distance in metres; precise enough for walking distances.
double metersBetween(double lat1, double lng1, double lat2, double lng2) {
  const metresPerDegree = 111195.0;
  final dLat = (lat2 - lat1) * metresPerDegree;
  final dLng = (lng2 - lng1) * metresPerDegree * math.cos((lat1 + lat2) / 2 * math.pi / 180);
  return math.sqrt(dLat * dLat + dLng * dLng);
}

/// Every cell on the straight path from one GPS fix to the next, so that a
/// quick step across a cell corner is not skipped. Includes both end cells.
List<Cell> cellsAlong(double lat0, double lng0, double lat1, double lng1) {
  final steps = math.max(
    1,
    (math.max((lat1 - lat0).abs(), (lng1 - lng0).abs()) / (cellDeg / 2)).ceil(),
  );
  final seen = <int>{};
  final cells = <Cell>[];
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final c = cellOf(lat0 + (lat1 - lat0) * t, lng0 + (lng1 - lng0) * t);
    if (seen.add(cellId(c))) cells.add(c);
  }
  return cells;
}
