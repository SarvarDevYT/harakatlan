import 'grid.dart';

/// Treasure chests on the map. Each player has their own chests every day: a
/// cell holds one when a fixed hash of (cell, day) says so, so the phone works
/// out where they are without asking the server. These formulas mirror
/// server/lib/chests.ts exactly; change both together.
const int chestOneIn = 70;

/// Whole days since 1970 in Tashkent time (UTC+5), the same clock as the daily reset.
int dayNumber([DateTime? at]) {
  final ms = (at ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
  return (ms + 5 * 3600 * 1000) ~/ 86400000;
}

const int _mask32 = 0xFFFFFFFF;

int chestHash(int ix, int iy, int day) {
  var h = ((ix * 73856093) ^ (iy * 19349663) ^ (day * 83492791)) & _mask32;
  h = (h ^ (h >> 13)) & _mask32;
  h = (h * 1274126177) & _mask32;
  return (h ^ (h >> 16)) & _mask32;
}

bool isChestCell(Cell c, int day) => chestHash(c.ix, c.iy, day) % chestOneIn == 0;

String cellKeyOf(Cell c) => '${c.ix}_${c.iy}';

enum ChestKind { infantry, cavalry, bombs }

class ChestReward {
  const ChestReward(this.kind, this.amount);

  final ChestKind kind;
  final int amount;
}

/// What is inside a chest: mostly soldiers, now and then bombs.
ChestReward chestReward(Cell c, int day) {
  final h = chestHash(c.ix, c.iy, day);
  final roll = (h >> 8) % 100;
  final spread = (h >> 16) % 20;
  if (roll < 55) return ChestReward(ChestKind.infantry, 20 + spread);
  if (roll < 85) return ChestReward(ChestKind.cavalry, 10 + (spread >> 1));
  if (roll < 97) return const ChestReward(ChestKind.bombs, 1);
  return const ChestReward(ChestKind.bombs, 3);
}

/// Chest cells inside a lat/lng box that this player has not opened today.
List<Cell> chestCellsIn({
  required double south,
  required double north,
  required double west,
  required double east,
  required int day,
  required Set<String> opened,
  int maxCells = 6000,
}) {
  final lo = cellOf(south, west);
  final hi = cellOf(north, east);
  if ((hi.ix - lo.ix + 1) * (hi.iy - lo.iy + 1) > maxCells) return const [];
  final result = <Cell>[];
  for (var ix = lo.ix; ix <= hi.ix; ix++) {
    for (var iy = lo.iy; iy <= hi.iy; iy++) {
      final cell = (ix: ix, iy: iy);
      if (isChestCell(cell, day) && !opened.contains(cellKeyOf(cell))) result.add(cell);
    }
  }
  return result;
}
