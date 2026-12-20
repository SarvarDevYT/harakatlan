import 'dart:async';

import 'package:flutter/foundation.dart';

import 'grid.dart';

/// Calls a server action. Returns null when the app is offline.
typedef ServerCall = Future<Map<String, dynamic>?> Function(String action, Map<String, dynamic> data);

class WorldOwner {
  const WorldOwner({required this.id, required this.name, required this.castleLevel, required this.mine});

  factory WorldOwner.fromJson(Map<String, dynamic> j) => WorldOwner(
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '?',
        castleLevel: (j['castleLevel'] as num?)?.toInt() ?? 1,
        mine: j['mine'] as bool? ?? false,
      );

  final String id;
  final String name;
  final int castleLevel;
  final bool mine;
}

class WorldCell {
  const WorldCell({required this.ownerIndex, required this.ageSec});

  /// Index into [WorldService.owners]; [meIndex] for a cell claimed here, not yet confirmed.
  final int ownerIndex;
  final int ageSec;

  static const meIndex = -1;
}

class WorldPlayer {
  const WorldPlayer({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.moving,
    required this.castleLevel,
    required this.seenSecondsAgo,
    this.approx = false,
  });

  factory WorldPlayer.fromJson(Map<String, dynamic> j) => WorldPlayer(
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '?',
        lat: (j['lat'] as num?)?.toDouble() ?? 0,
        lng: (j['lng'] as num?)?.toDouble() ?? 0,
        moving: j['moving'] as bool? ?? false,
        castleLevel: (j['castleLevel'] as num?)?.toInt() ?? 1,
        seenSecondsAgo: (j['seenSecondsAgo'] as num?)?.toInt() ?? 0,
        approx: j['approx'] as bool? ?? false,
      );

  final String id;
  final String name;
  final double lat;
  final double lng;
  final bool moving;
  final int castleLevel;
  final int seenSecondsAgo;

  /// True when the server blurred this position (about 100 m).
  final bool approx;
}

/// Who may see this player's position (mirrors server/lib/privacy.ts).
enum WorldVisibility { all, clan, hidden }

enum WorldNotice { none, tooFast, dailyLimit, protectedCells }

/// Turns walking into land: collects the cells the player steps through, sends
/// them to the server in small batches, and keeps the picture of the map around
/// (cells, owners and other players who are out walking right now).
class WorldService extends ChangeNotifier {
  WorldService(this._call, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final ServerCall _call;
  final DateTime Function() _clock;

  /// Fixes less accurate than this are ignored, so a bad signal cannot paint the wrong street.
  static const maxAccuracyMeters = 50.0;
  static const _maxBatch = 40;
  static const _maxPending = 200;
  static const _movingWindow = Duration(seconds: 20);
  static const _tick = Duration(seconds: 6);
  static const _maxViewSpanDeg = 0.035;
  /// A cell taken from someone else stays theirs for this long (mirrors the server).
  static const protectSeconds = 30 * 60;
  static const _refreshOwnAfterSeconds = 10 * 60;

  Map<int, WorldCell> _cells = {};
  List<WorldOwner> _owners = const [];
  List<WorldPlayer> _players = const [];
  final Set<int> _pending = {};

  ({double lat, double lng, DateTime at})? _last;
  DateTime? _lastMoveAt;
  ({double minLat, double maxLat, double minLng, double maxLng})? _view;

  Timer? _timer;
  int _ticks = 0;
  bool _flushing = false;
  bool _refreshing = false;

  int sessionCells = 0;
  int totalClaimed = 0;
  int lastGain = 0;
  int gainCount = 0;
  WorldVisibility visibility = WorldVisibility.all;
  WorldNotice notice = WorldNotice.none;

  Map<int, WorldCell> get cells => _cells;
  List<WorldOwner> get owners => _owners;
  List<WorldPlayer> get players => _players;
  int get pendingCount => _pending.length;
  int get walkingPlayers => _players.where((p) => p.moving).length;

  bool isMine(WorldCell c) =>
      c.ownerIndex == WorldCell.meIndex || (c.ownerIndex >= 0 && c.ownerIndex < _owners.length && _owners[c.ownerIndex].mine);

  WorldOwner? ownerOf(WorldCell c) => c.ownerIndex >= 0 && c.ownerIndex < _owners.length ? _owners[c.ownerIndex] : null;

  int get myVisibleCells => _cells.values.where(isMine).length;

  bool get _isMoving {
    final at = _lastMoveAt;
    return at != null && _clock().difference(at) < _movingWindow;
  }

  void start() {
    _timer ??= Timer.periodic(_tick, (_) => _onTick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  void _onTick() {
    _ticks++;
    if (_pending.isNotEmpty || _ticks % 3 == 0) unawaited(flush());
    if (_ticks % 2 == 0) unawaited(refresh());
  }

  /// Feed every GPS fix here. Cells under the walked line become the player's.
  void onPosition(double lat, double lng, double accuracyMeters) {
    if (accuracyMeters > maxAccuracyMeters) return;
    final now = _clock();
    final prev = _last;
    _last = (lat: lat, lng: lng, at: now);

    var path = <Cell>[cellOf(lat, lng)];
    if (prev != null) {
      final gap = metersBetween(prev.lat, prev.lng, lat, lng);
      if (gap >= 3) _lastMoveAt = now;
      // Join the two fixes only when it looks like a real step, not a GPS jump.
      if (now.difference(prev.at) < const Duration(seconds: 30) && gap < 150) {
        path = cellsAlong(prev.lat, prev.lng, lat, lng);
      }
    }

    var changed = false;
    for (final cell in path) {
      final id = cellId(cell);
      final existing = _cells[id];
      if (existing == null || (!isMine(existing) && existing.ageSec >= protectSeconds)) {
        _cells[id] = const WorldCell(ownerIndex: WorldCell.meIndex, ageSec: 0);
        _pending.add(id);
        changed = true;
      } else if (isMine(existing) && existing.ageSec > _refreshOwnAfterSeconds) {
        _cells[id] = const WorldCell(ownerIndex: WorldCell.meIndex, ageSec: 0);
        _pending.add(id);
      }
    }
    while (_pending.length > _maxPending) {
      _pending.remove(_pending.first);
    }
    if (changed) notifyListeners();
  }

  /// The part of the map on screen. The server answers for this box only.
  void setViewport(double minLat, double maxLat, double minLng, double maxLng) {
    final cLat = (minLat + maxLat) / 2;
    final cLng = (minLng + maxLng) / 2;
    final halfLat = ((maxLat - minLat) / 2).clamp(0.0, _maxViewSpanDeg / 2);
    final halfLng = ((maxLng - minLng) / 2).clamp(0.0, _maxViewSpanDeg / 2);
    final firstTime = _view == null;
    _view = (minLat: cLat - halfLat, maxLat: cLat + halfLat, minLng: cLng - halfLng, maxLng: cLng + halfLng);
    if (firstTime) unawaited(refresh());
  }

  /// Sends the cells walked so far (and the player's position) to the server.
  Future<void> flush() async {
    final pos = _last;
    if (pos == null || _flushing) return;
    _flushing = true;
    final batch = _pending.take(_maxBatch).toList();
    try {
      final res = await _call('claimCells', {
        'lat': pos.lat,
        'lng': pos.lng,
        'moving': _isMoving,
        'cells': [
          for (final id in batch)
            () {
              final c = cellFromId(id);
              return [c.ix, c.iy];
            }(),
        ],
      });
      if (res == null) return; // offline: keep the cells and try again later
      _pending.removeAll(batch);
      final gained = ((res['claimed'] as num?)?.toInt() ?? 0) + ((res['stolen'] as num?)?.toInt() ?? 0);
      final blocked = (res['blocked'] as num?)?.toInt() ?? 0;
      totalClaimed = (res['total'] as num?)?.toInt() ?? totalClaimed;
      notice = switch (res['reason']) {
        'speed' => WorldNotice.tooFast,
        'daily' => WorldNotice.dailyLimit,
        _ => blocked > 0 ? WorldNotice.protectedCells : WorldNotice.none,
      };
      if (gained > 0) {
        sessionCells += gained;
        lastGain = gained;
        gainCount++;
      }
      notifyListeners();
      if (gained > 0 || blocked > 0 || notice != WorldNotice.none) await refresh(force: true);
    } catch (e) {
      debugPrint('claimCells failed: $e');
    } finally {
      _flushing = false;
    }
  }

  /// Loads the cells, owners and players inside the current viewport.
  Future<void> refresh({bool force = false}) async {
    final v = _view;
    if (v == null || (_refreshing && !force)) return;
    _refreshing = true;
    try {
      final res = await _call('getMapView', {
        'minLat': v.minLat,
        'maxLat': v.maxLat,
        'minLng': v.minLng,
        'maxLng': v.maxLng,
      });
      if (res == null) return;
      final owners = [
        for (final o in (res['owners'] as List? ?? const [])) WorldOwner.fromJson(Map<String, dynamic>.from(o as Map)),
      ];
      final next = <int, WorldCell>{};
      for (final row in (res['cells'] as List? ?? const [])) {
        final r = (row as List).cast<num>();
        next[cellId((ix: r[0].toInt(), iy: r[1].toInt()))] = WorldCell(ownerIndex: r[2].toInt(), ageSec: r[3].toInt());
      }
      for (final id in _pending) {
        next[id] = const WorldCell(ownerIndex: WorldCell.meIndex, ageSec: 0);
      }
      _owners = owners;
      _cells = next;
      _players = [
        for (final p in (res['players'] as List? ?? const [])) WorldPlayer.fromJson(Map<String, dynamic>.from(p as Map)),
      ];
      final me = res['me'];
      if (me is Map) {
        visibility = WorldVisibility.values.asNameMap()[me['visibility']] ?? visibility;
        totalClaimed = (me['total'] as num?)?.toInt() ?? totalClaimed;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('getMapView failed: $e');
    } finally {
      _refreshing = false;
    }
  }

  /// Chooses who may see this player's live position.
  Future<void> setVisibility(WorldVisibility value) async {
    final before = visibility;
    visibility = value;
    notifyListeners();
    try {
      final res = await _call('setVisibility', {'visibility': value.name});
      if (res == null) throw StateError('offline');
    } catch (e) {
      debugPrint('setVisibility failed: $e');
      visibility = before;
      notifyListeners();
    }
  }
}
