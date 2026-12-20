import 'package:flutter_test/flutter_test.dart';

import 'package:harakatlan/game/grid.dart';
import 'package:harakatlan/game/world_service.dart';

/// A fake server that records calls and answers like the real one would.
class _FakeServer {
  final calls = <(String, Map<String, dynamic>)>[];
  Map<String, dynamic>? claimReply = {'claimed': 0, 'stolen': 0, 'blocked': 0, 'total': 0, 'reason': 'ok'};
  Map<String, dynamic>? viewReply = {'cells': [], 'owners': [], 'players': []};
  bool offline = false;

  Future<Map<String, dynamic>?> call(String action, Map<String, dynamic> data) async {
    calls.add((action, data));
    if (offline) return null;
    return action == 'claimCells' ? claimReply : viewReply;
  }
}

void main() {
  group('grid', () {
    test('cell ids round-trip, including the southern and western hemispheres', () {
      for (final c in [(ix: 173101, iy: 103277), (ix: -1, iy: -17), (ix: 0, iy: 0), (ix: -450000, iy: 225000)]) {
        expect(cellFromId(cellId(c)), c);
      }
    });

    test('matches the server for a point in Tashkent', () {
      // server/lib/grid.ts gives {ix: 173101, iy: 103277} for these coordinates
      expect(cellOf(41.311081, 69.240562), (ix: 173101, iy: 103277));
    });

    test('cellsAlong fills every cell between two fixes without gaps', () {
      final cells = cellsAlong(41.3000, 69.2000, 41.3000, 69.2020); // ~170 m east
      for (var i = 1; i < cells.length; i++) {
        expect(cells[i].ix - cells[i - 1].ix, 1);
        expect(cells[i].iy, cells[0].iy);
      }
      expect(cells.length, greaterThanOrEqualTo(5));
    });

    test('metersBetween is close to the real distance', () {
      expect(metersBetween(41.3, 69.2, 41.301, 69.2), closeTo(111, 1));
    });
  });

  group('WorldService', () {
    test('walking claims the cells under the path and sends them in one batch', () async {
      final server = _FakeServer();
      final now = DateTime(2026, 12, 20, 12);
      final world = WorldService(server.call, clock: () => now);

      world.onPosition(41.3000, 69.2000, 8);
      world.onPosition(41.3000, 69.2012, 8);
      expect(world.pendingCount, greaterThanOrEqualTo(3));
      expect(world.myVisibleCells, world.pendingCount);

      server.claimReply = {'claimed': 4, 'stolen': 0, 'blocked': 0, 'total': 4, 'reason': 'ok'};
      await world.flush();

      final claim = server.calls.firstWhere((c) => c.$1 == 'claimCells').$2;
      expect((claim['cells'] as List).length, world.myVisibleCells);
      expect(world.pendingCount, 0);
      expect(world.sessionCells, 4);
      expect(world.totalClaimed, 4);
      expect(world.lastGain, 4);
    });

    test('a poor GPS fix claims nothing', () {
      final world = WorldService(_FakeServer().call);
      world.onPosition(41.3, 69.2, 120);
      expect(world.pendingCount, 0);
    });

    test('a GPS jump is not filled in with cells in between', () {
      var now = DateTime(2026, 12, 20, 12);
      final world = WorldService(_FakeServer().call, clock: () => now);
      world.onPosition(41.3000, 69.2000, 8);
      now = now.add(const Duration(seconds: 5));
      world.onPosition(41.3100, 69.2000, 8); // ~1.1 km north in 5 s
      expect(world.pendingCount, 2);
    });

    test('cells stay queued while offline and are sent later', () async {
      final server = _FakeServer()..offline = true;
      final world = WorldService(server.call);
      world.onPosition(41.3, 69.2, 8);
      await world.flush();
      expect(world.pendingCount, 1);

      server.offline = false;
      await world.flush();
      expect(world.pendingCount, 0);
    });

    test('a server answer of "too fast" is shown as a notice', () async {
      final server = _FakeServer()
        ..claimReply = {'claimed': 0, 'stolen': 0, 'blocked': 0, 'total': 5, 'reason': 'speed'};
      final world = WorldService(server.call);
      world.onPosition(41.3, 69.2, 8);
      await world.flush();
      expect(world.notice, WorldNotice.tooFast);
    });

    test('the map view shows owners, other players and keeps unsent cells', () async {
      final server = _FakeServer();
      final world = WorldService(server.call);
      world.setViewport(41.29, 41.31, 69.19, 69.21);
      await world.refresh();
      world.onPosition(41.3, 69.2, 8);

      final mine = cellId(cellOf(41.3, 69.2));
      final theirs = cellId((ix: cellOf(41.3, 69.2).ix + 5, iy: cellOf(41.3, 69.2).iy));
      server.viewReply = {
        'cells': [
          [cellFromId(theirs).ix, cellFromId(theirs).iy, 0, 600],
        ],
        'owners': [
          {'id': 'bob', 'name': 'Bob', 'castleLevel': 3, 'mine': false},
        ],
        'players': [
          {'id': 'bob', 'name': 'Bob', 'lat': 41.3, 'lng': 69.2, 'moving': true, 'castleLevel': 3, 'seenSecondsAgo': 4},
        ],
        'me': {'visibility': 'clan', 'total': 12},
      };
      await world.refresh(force: true);

      expect(world.isMine(world.cells[mine]!), isTrue, reason: 'unsent cell must survive a refresh');
      expect(world.ownerOf(world.cells[theirs]!)?.name, 'Bob');
      expect(world.players.single.moving, isTrue);
      expect(world.walkingPlayers, 1);
      expect(world.visibility, WorldVisibility.clan);
      expect(world.totalClaimed, 12);
    });

    test('a cell protected by another player is not taken optimistically', () async {
      final server = _FakeServer();
      final world = WorldService(server.call);
      world.setViewport(41.29, 41.31, 69.19, 69.21);
      final c = cellOf(41.3, 69.2);
      server.viewReply = {
        'cells': [
          [c.ix, c.iy, 0, 60], // taken one minute ago: protected for 30 minutes
        ],
        'owners': [
          {'id': 'bob', 'name': 'Bob', 'castleLevel': 1, 'mine': false},
        ],
        'players': [],
      };
      await world.refresh(force: true);

      world.onPosition(41.3, 69.2, 8);

      expect(world.pendingCount, 0);
      expect(world.isMine(world.cells[cellId(c)]!), isFalse);
    });

    test('the visibility choice is sent to the server and kept', () async {
      final server = _FakeServer();
      final world = WorldService(server.call);
      await world.setVisibility(WorldVisibility.hidden);
      expect(world.visibility, WorldVisibility.hidden);
      expect(server.calls.last.$1, 'setVisibility');
      expect(server.calls.last.$2['visibility'], 'hidden');
    });

    test('the visibility choice is rolled back when the server cannot be reached', () async {
      final server = _FakeServer()..offline = true;
      final world = WorldService(server.call);
      expect(world.visibility, WorldVisibility.clan); // the safe default
      await world.setVisibility(WorldVisibility.all);
      expect(world.visibility, WorldVisibility.clan);
    });

    test('players the server blurred are marked approximate', () async {
      final server = _FakeServer();
      final world = WorldService(server.call);
      world.setViewport(41.29, 41.31, 69.19, 69.21);
      server.viewReply = {
        'cells': [],
        'owners': [],
        'players': [
          {'id': 'a', 'name': 'A', 'lat': 41.3, 'lng': 69.2, 'approx': true, 'moving': false, 'castleLevel': 1, 'seenSecondsAgo': 5},
          {'id': 'b', 'name': 'B', 'lat': 41.3, 'lng': 69.2, 'moving': true, 'castleLevel': 1, 'seenSecondsAgo': 5},
        ],
      };
      await world.refresh(force: true);
      expect(world.players.map((p) => p.approx), [true, false]);
    });
  });
}
