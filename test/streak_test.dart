import 'package:flutter_test/flutter_test.dart';
import 'package:harakatlan/game/game_state.dart';

String key(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  DateTime daysAgo(int n) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - n);
  }

  test('streak counts consecutive active days', () {
    final g = GameState();
    g.history = {key(daysAgo(0)): 2, key(daysAgo(1)): 1.5, key(daysAgo(2)): 3};
    expect(g.streak, 3);
  });

  test('empty today does not break the streak', () {
    final g = GameState();
    g.history = {key(daysAgo(1)): 2, key(daysAgo(2)): 2};
    expect(g.streak, 2);
  });

  test('a gap ends the streak', () {
    final g = GameState();
    g.history = {key(daysAgo(0)): 2, key(daysAgo(2)): 2};
    expect(g.streak, 1);
  });

  test('under 1 km does not count', () {
    final g = GameState();
    g.history = {key(daysAgo(0)): 0.4};
    expect(g.streak, 0);
  });
}
