import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../game/chests.dart';
import '../game/grid.dart';
import '../game/world_service.dart';
import '../theme.dart';

const _ownerPalette = [
  QC.blue,
  QC.orange,
  Color(0xFFB07FE0),
  Color(0xFFE07F9A),
  Color(0xFF3E9A8A),
  QC.gold,
  Color(0xFF7FE3D6),
];

/// A stable colour per player (FNV-1a over the id, so it never changes between launches).
Color worldOwnerColor(String id) {
  var h = 2166136261;
  for (final unit in id.codeUnits) {
    h ^= unit;
    h = (h * 16777619) & 0xFFFFFFFF;
  }
  return _ownerPalette[h % _ownerPalette.length];
}

/// Clanmates all share this colour on every map.
const allyColor = Color(0xFF4DD8E8);

/// Colour of a player on the map: lime for me, one shared colour for my clan,
/// otherwise the colour of their clan (so a clan reads as one block) or of themselves.
Color playerColor(WorldService world, {required String id, String? clanId, bool mine = false}) {
  if (mine) return QC.lime;
  if (clanId != null && clanId == world.myClanId) return allyColor;
  return worldOwnerColor(clanId ?? id);
}

/// Cells claimed within this long are drawn brighter, so live action stands out.
const _freshSeconds = 180;

/// Paints every claimed cell on screen. Neighbouring cells in a row that share
/// an owner are merged into one strip, which keeps the polygon count low.
class WorldCellsLayer extends StatelessWidget {
  const WorldCellsLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final world = context.watch<WorldService>();
    return PolygonLayer(polygons: buildCellPolygons(world));
  }
}

typedef _Row = ({int iy, int ix, String owner, bool mine, bool fresh, Color color});

List<Polygon> buildCellPolygons(WorldService world) {
  final rows = <_Row>[];
  world.cells.forEach((id, cell) {
    final c = cellFromId(id);
    final mine = world.isMine(cell);
    final who = world.ownerOf(cell);
    final color = playerColor(world, id: who?.id ?? '?', clanId: who?.clanId, mine: mine);
    // Cells that look the same (same colour, same freshness) merge into one strip.
    rows.add((iy: c.iy, ix: c.ix, owner: color.toARGB32().toString(), mine: mine, fresh: cell.ageSec < _freshSeconds, color: color));
  });
  rows.sort((a, b) => a.iy != b.iy ? a.iy.compareTo(b.iy) : a.ix.compareTo(b.ix));

  final polygons = <Polygon>[];
  var i = 0;
  while (i < rows.length) {
    final first = rows[i];
    var last = first;
    var j = i + 1;
    while (j < rows.length &&
        rows[j].iy == first.iy &&
        rows[j].ix == last.ix + 1 &&
        rows[j].owner == first.owner &&
        rows[j].fresh == first.fresh) {
      last = rows[j];
      j++;
    }
    final color = first.color;
    final south = first.iy * cellDeg;
    final north = (first.iy + 1) * cellDeg;
    final west = first.ix * cellDeg;
    final east = (last.ix + 1) * cellDeg;
    polygons.add(
      Polygon(
        points: [LatLng(south, west), LatLng(south, east), LatLng(north, east), LatLng(north, west)],
        color: color.withAlpha(first.fresh ? 105 : 62),
        borderColor: color.withAlpha(first.mine ? 190 : 140),
        borderStrokeWidth: 1.0,
      ),
    );
    i = j;
  }
  return polygons;
}

/// A soft disc over players whose position the server blurred, so nobody reads
/// the avatar as an exact address.
class WorldApproxAreasLayer extends StatelessWidget {
  const WorldApproxAreasLayer({super.key});

  /// Roughly the blur square (see BLUR_DEG on the server).
  static const radiusMeters = 75.0;

  @override
  Widget build(BuildContext context) {
    final world = context.watch<WorldService>();
    return CircleLayer(
      circles: [
        for (final p in world.players.where((p) => p.approx))
          CircleMarker(
            point: LatLng(p.lat, p.lng),
            radius: radiusMeters,
            useRadiusInMeter: true,
            color: playerColor(world, id: p.id, clanId: p.clanId).withAlpha(34),
            borderColor: playerColor(world, id: p.id, clanId: p.clanId).withAlpha(120),
            borderStrokeWidth: 1.2,
          ),
      ],
    );
  }
}

/// Everybody else who is out right now, as pulsing avatars.
class WorldPlayersLayer extends StatelessWidget {
  const WorldPlayersLayer({super.key, required this.pulse, required this.onTap});

  final Animation<double> pulse;
  final ValueChanged<WorldPlayer> onTap;

  @override
  Widget build(BuildContext context) {
    final world = context.watch<WorldService>();
    return MarkerLayer(
      markers: [
        for (final p in world.players)
          Marker(
            point: LatLng(p.lat, p.lng),
            width: 96,
            height: 76,
            child: GestureDetector(
              onTap: () => onTap(p),
              child: PlayerMarker(player: p, pulse: pulse, color: playerColor(world, id: p.id, clanId: p.clanId)),
            ),
          ),
      ],
    );
  }
}

class PlayerMarker extends StatelessWidget {
  const PlayerMarker({super.key, required this.player, required this.pulse, required this.color});

  final WorldPlayer player;
  final Animation<double> pulse;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final initial = player.name.isNotEmpty ? player.name.characters.first.toUpperCase() : '?';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 52,
          height: 46,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (player.moving)
                AnimatedBuilder(
                  animation: pulse,
                  builder: (context, _) => Container(
                    width: 34 + pulse.value * 16,
                    height: 34 + pulse.value * 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withAlpha((70 * (1 - pulse.value)).toInt()),
                      border: Border.all(color: color.withAlpha(160), width: 1.4),
                    ),
                  ),
                ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: QC.bg, width: 2.5),
                  boxShadow: [BoxShadow(color: color.withAlpha(150), blurRadius: 8)],
                ),
                alignment: Alignment.center,
                child: Text(initial, style: display(15, color: QC.bg)),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
          decoration: BoxDecoration(
            color: QC.bg.withAlpha(230),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withAlpha(180)),
          ),
          child: Text(
            player.clanTag == null ? player.name : '[${player.clanTag}] ${player.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: body(10, color: color, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// The player's own marker, always at the live GPS position.
class MeMarker extends StatelessWidget {
  const MeMarker({super.key, required this.pulse, required this.level, required this.label});

  final Animation<double> pulse;
  final int level;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedBuilder(
          animation: pulse,
          builder: (context, _) => Container(
            width: 60 + pulse.value * 24,
            height: 60 + pulse.value * 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: QC.lime.withAlpha((40 * (1 - pulse.value)).toInt()),
              border: Border.all(color: QC.lime, width: 1.5),
            ),
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: QC.lime,
            shape: BoxShape.circle,
            border: Border.all(color: QC.bg, width: 3),
            boxShadow: const [BoxShadow(color: QC.lime, blurRadius: 10)],
          ),
          child: const Icon(Icons.castle_rounded, color: QC.bg, size: 24),
        ),
        Positioned(
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: QC.bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: QC.lime),
            ),
            child: Text('$label · Lv $level', style: body(11, color: QC.lime, weight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}

/// Today's treasure chests inside the visible map. Each player has their own;
/// walking into one opens it. Hidden when zoomed far out.
class WorldChestsLayer extends StatelessWidget {
  const WorldChestsLayer({super.key});

  static const minZoom = 14.5;

  @override
  Widget build(BuildContext context) {
    final world = context.watch<WorldService>();
    final camera = MapCamera.of(context);
    if (camera.zoom < minZoom) return const SizedBox.shrink();
    final b = camera.visibleBounds;
    final chests = chestCellsIn(
      south: b.south,
      north: b.north,
      west: b.west,
      east: b.east,
      day: world.chestDay,
      opened: world.chestsOpened,
    );
    return MarkerLayer(
      markers: [
        for (final cell in chests)
          Marker(
            point: LatLng((cell.iy + 0.5) * cellDeg, (cell.ix + 0.5) * cellDeg),
            width: 38,
            height: 38,
            child: const _ChestIcon(),
          ),
      ],
    );
  }
}

class _ChestIcon extends StatelessWidget {
  const _ChestIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: QC.bg.withAlpha(235),
        shape: BoxShape.circle,
        border: Border.all(color: QC.gold, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x99F2C94C), blurRadius: 10)],
      ),
      child: const Icon(Icons.inventory_2_rounded, color: QC.gold, size: 20),
    );
  }
}
