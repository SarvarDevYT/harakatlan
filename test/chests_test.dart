import 'package:flutter_test/flutter_test.dart';
import 'package:harakatlan/game/chests.dart';

void main() {
  test('chestHash matches the server vectors', () {
    expect(chestHash(173101, 103277, 20442), 3294269597);
    expect(chestHash(0, 0, 0), 0);
    expect(chestHash(-1, -17, 20442), 2267429542);
    expect(chestHash(-450000, 225000, 20443), 3974516060);
    expect(chestHash(173102, 103277, 20442), 1026823043);
    expect(chestHash(5, 7, 3), 1534897022);
  });

  test('dayNumber rolls over at Tashkent midnight', () {
    expect(dayNumber(DateTime.utc(2026, 12, 20, 12)), 20807);
  });

  test('chestCellsIn skips opened chests and stays dense ~1/70', () {
    final all = chestCellsIn(south: 0, north: 0.02, west: 0, east: 0.02, day: 20442, opened: const {});
    expect(all.length, inInclusiveRange(15, 70)); // 2,500 cells
    final c = all.first;
    final left = chestCellsIn(
        south: 0, north: 0.02, west: 0, east: 0.02, day: 20442, opened: {cellKeyOf(c)});
    expect(left.length, all.length - 1);
  });
}
