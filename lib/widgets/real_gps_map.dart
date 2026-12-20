import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../game/game_state.dart';
import '../game/grid.dart';
import '../game/world_service.dart';
import '../l10n/app_lang.dart';
import '../screens/attack_result_screen.dart';
import '../theme.dart';
import 'common.dart';
import 'leaderboard_sheet.dart';
import 'region_selector_sheet.dart';
import 'world_hud.dart';
import 'world_layers.dart';

/// Regional coordinate centers in Uzbekistan
const Map<String, LatLng> regionCoordinates = {
  'Toshkent shahri': LatLng(41.311081, 69.279737),
  'Toshkent viloyati': LatLng(41.2858, 69.3400),
  'Samarqand viloyati': LatLng(39.6542, 66.9597),
  'Buxoro viloyati': LatLng(39.7681, 64.4556),
  'Farg\'ona viloyati': LatLng(40.3842, 71.7843),
  'Andijon viloyati': LatLng(40.7821, 72.3442),
  'Namangan viloyati': LatLng(40.9983, 71.6726),
  'Qashqadaryo viloyati': LatLng(38.8606, 65.7891),
  'Surxondaryo viloyati': LatLng(37.2286, 67.2753),
  'Xorazm viloyati': LatLng(41.5545, 60.6313),
  'Jizzax viloyati': LatLng(40.1158, 67.8422),
  'Navoiy viloyati': LatLng(40.0844, 65.3792),
  'Sirdaryo viloyati': LatLng(40.8373, 68.6618),
  'Qoraqalpog\'iston Respublikasi': LatLng(42.4602, 59.6166),
};

const _defaultRegion = 'Toshkent shahri';
const _fallbackCenter = LatLng(41.311081, 69.240562);
const _maxTrailPoints = 150;
const _minTrailStepMeters = 4.0;

/// The live map: walk and the streets under your feet become yours, and other
/// players who are out walking show up as they move. The full-screen map also
/// feeds GPS fixes to [WorldService]; the compact one only displays.
class RealGpsMapWidget extends StatefulWidget {
  const RealGpsMapWidget({super.key, this.isCompact = false});

  final bool isCompact;

  @override
  State<RealGpsMapWidget> createState() => _RealGpsMapWidgetState();
}

class _RealGpsMapWidgetState extends State<RealGpsMapWidget> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final MapController _mapController = MapController();
  late final WorldService _world = context.read<WorldService>();
  LatLng? _currentPosition;
  StreamSubscription<Position>? _posSub;
  final List<LatLng> _trail = [];
  String? _selectedPlayerId;
  bool _hasRealGps = false;
  bool _didMoveToRealGps = false;
  bool _follow = true;
  int _mapTileStyle = 1; // 0: CARTO Dark, 1: Google Maps Normal, 2: Google Maps Satellite

  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initLocation();
    if (!widget.isCompact) _world.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!widget.isCompact) _world.stop();
    _posSub?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.isCompact) return;
    if (state == AppLifecycleState.resumed) {
      _world.start();
      unawaited(_world.flush());
    } else if (state == AppLifecycleState.paused) {
      _world.stop();
    }
  }

  void _applyRealPosition(LatLng newPos, {double? accuracy, bool moveCamera = false}) {
    if (!mounted) return;
    final firstFix = !_hasRealGps;
    setState(() {
      _currentPosition = newPos;
      _hasRealGps = true;
      if (_trail.isEmpty || const Distance().as(LengthUnit.Meter, _trail.last, newPos) >= _minTrailStepMeters) {
        _trail.add(newPos);
        if (_trail.length > _maxTrailPoints) _trail.removeAt(0);
      }
    });

    if (firstFix) {
      final g = context.read<GameState>();
      final closest = findClosestRegion(newPos.latitude, newPos.longitude);
      if (g.league == _defaultRegion && closest.name != _defaultRegion) g.changeLeague(closest.name);
    }
    if (accuracy != null && !widget.isCompact) {
      _world.onPosition(newPos.latitude, newPos.longitude, accuracy);
    }

    if (moveCamera && !_didMoveToRealGps) {
      _didMoveToRealGps = true;
      _moveCamera(newPos, 15.6);
    } else if (_follow && _didMoveToRealGps) {
      _moveCamera(newPos, null);
    }
  }

  void _moveCamera(LatLng pos, double? zoom) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _mapController.move(pos, zoom ?? _mapController.camera.zoom);
      } catch (_) {
        // The map is not on screen yet; the next fix will move it.
      }
    });
  }

  Future<void> _initLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (!mounted) return;
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;

      // A cached fix only places the camera quickly; it may be old, so it never claims land.
      final last = await Geolocator.getLastKnownPosition();
      if (!mounted) return;
      if (last != null) {
        _applyRealPosition(LatLng(last.latitude, last.longitude), moveCamera: true);
      }

      try {
        final current = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 8),
          ),
        );
        if (!mounted) return;
        _didMoveToRealGps = false; // center once on the first precise fix
        _applyRealPosition(
          LatLng(current.latitude, current.longitude),
          accuracy: current.accuracy,
          moveCamera: true,
        );
      } on TimeoutException {
        // No precise fix yet; the live stream below will deliver one.
      }

      if (!mounted) return;
      _posSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 3),
      ).listen(
        (p) => _applyRealPosition(LatLng(p.latitude, p.longitude), accuracy: p.accuracy, moveCamera: !_didMoveToRealGps),
        onError: (Object e) => debugPrint('GPS stream error: $e'),
      );
    } on Exception catch (e) {
      debugPrint('Location setup failed: $e');
    }
  }

  void _reportViewport(MapCamera camera) {
    if (widget.isCompact) return;
    final b = camera.visibleBounds;
    _world.setViewport(b.south, b.north, b.west, b.east);
  }

  void _recenter(LatLng pos) {
    setState(() => _follow = true);
    _mapController.move(pos, 16.2);
  }

  TileLayer _tileLayer() {
    const agent = 'uz.harakatlan.app';
    final retina = RetinaMode.isHighDensity(context);
    if (_mapTileStyle == 1) {
      return TileLayer(
        urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
        userAgentPackageName: agent,
        retinaMode: retina,
      );
    }
    if (_mapTileStyle == 2) {
      return TileLayer(
        urlTemplate: 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}',
        userAgentPackageName: agent,
        retinaMode: retina,
      );
    }
    if (kCartoApiKey.isNotEmpty) {
      return TileLayer(
        urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/dark_all/{z}/{x}/{y}{r}.png?key=$kCartoApiKey',
        subdomains: const ['a', 'b', 'c', 'd'],
        userAgentPackageName: agent,
        retinaMode: retina,
      );
    }
    return TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: agent,
      tileBuilder: (context, tileWidget, tile) => ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          -0.7, 0, 0, 0, 178,
          0, -0.7, 0, 0, 178,
          0, 0, -0.7, 0, 178,
          0, 0, 0, 1, 0,
        ]),
        child: tileWidget,
      ),
    );
  }

  VoidCallback? _attackCallback(WorldPlayer player) {
    final g = context.read<GameState>();
    final index = g.rivals.indexWhere((r) => r.id == player.id);
    if (index < 0) return null; // not in the same league: nothing to attack from here
    final rival = g.rivals[index];
    return () async {
      final err = g.attackBlockReason(rival);
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
        return;
      }
      final res = await runWithSpinner(context, () => g.attack(rival));
      if (res == null || !mounted) return;
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => AttackResultScreen(result: res)));
    };
  }

  void _toast(String key) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 1), content: Text(context.tr(key))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = context.select<GameState, int>((g) => g.castleLevel);
    final league = context.select<GameState, String>((g) => g.league);
    final me = _currentPosition ?? regionCoordinates[league] ?? _fallbackCenter;
    final padding = MediaQuery.paddingOf(context);

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: me,
                initialZoom: 15.4,
                minZoom: 10,
                maxZoom: 18.5,
                onMapReady: () => _reportViewport(_mapController.camera),
                onPositionChanged: (camera, hasGesture) {
                  if (hasGesture && _follow) setState(() => _follow = false);
                  _reportViewport(camera);
                },
                onTap: (_, _) {
                  if (_selectedPlayerId != null) setState(() => _selectedPlayerId = null);
                },
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.pinchZoom |
                      InteractiveFlag.drag |
                      InteractiveFlag.doubleTapZoom |
                      InteractiveFlag.scrollWheelZoom,
                ),
              ),
              children: [
                _tileLayer(),
                const WorldCellsLayer(),
                if (_trail.length > 1)
                  PolylineLayer(
                    polylines: [
                      Polyline(points: _trail, color: QC.lime.withAlpha(70), strokeWidth: 9),
                      Polyline(points: _trail, color: QC.lime, strokeWidth: 4),
                    ],
                  ),
                const WorldChestsLayer(),
                const WorldApproxAreasLayer(),
                WorldPlayersLayer(
                  pulse: _pulse,
                  onTap: (p) => setState(() => _selectedPlayerId = p.id),
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: me,
                      width: 90,
                      height: 90,
                      child: GestureDetector(
                        onTap: () => _recenter(me),
                        child: MeMarker(pulse: _pulse, level: level, label: context.t('world.you')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        if (!widget.isCompact) ...[
          Positioned(
            left: 16,
            right: 76,
            top: padding.top + 62,
            child: const Align(alignment: Alignment.centerLeft, child: LivePill()),
          ),
          Positioned(
            right: 16,
            top: 112,
            child: Column(
              children: [
                _MapActionBtn(
                  icon: _mapTileStyle == 1
                      ? Icons.map_rounded
                      : _mapTileStyle == 2
                          ? Icons.satellite_alt_rounded
                          : Icons.dark_mode_rounded,
                  tooltip: context.t('map.layer'),
                  onPressed: () {
                    setState(() => _mapTileStyle = (_mapTileStyle + 1) % 3);
                    _toast(
                      _mapTileStyle == 1
                          ? 'map.layerGoogle'
                          : _mapTileStyle == 2
                              ? 'map.layerSat'
                              : 'map.layerDark',
                    );
                  },
                ),
                const SizedBox(height: 10),
                _MapActionBtn(
                  icon: Icons.explore_rounded,
                  tooltip: context.t('map.north'),
                  onPressed: () {
                    _mapController.rotate(0);
                    _toast('map.northDone');
                  },
                ),
                const SizedBox(height: 10),
                _MapActionBtn(
                  icon: _follow ? Icons.my_location_rounded : Icons.location_searching_rounded,
                  iconColor: _follow ? QC.lime : Colors.white,
                  tooltip: context.t('world.follow'),
                  onPressed: () => _recenter(me),
                ),
                const SizedBox(height: 10),
                _MapActionBtn(
                  icon: Icons.emoji_events_rounded,
                  iconColor: QC.gold,
                  tooltip: context.t('lb.tip'),
                  onPressed: () => showLeaderboard(
                    context,
                    () => context.read<GameState>().serverCall('getLeaderboard', const {}),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 14 + padding.bottom,
            child: Builder(
              builder: (context) {
                final world = context.watch<WorldService>();
                final id = _selectedPlayerId;
                final selected = id == null ? null : world.players.where((p) => p.id == id).firstOrNull;
                if (selected == null) return const WalkPanel();
                final here = _currentPosition;
                return PlayerCard(
                  player: selected,
                  distanceMeters:
                      here == null ? null : metersBetween(here.latitude, here.longitude, selected.lat, selected.lng),
                  onClose: () => setState(() => _selectedPlayerId = null),
                  onAttack: _attackCallback(selected),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// Qorong'u fonli, oq va rangli xaritada aniq ko'rinadigan yumaloq tugma
class _MapActionBtn extends StatelessWidget {
  const _MapActionBtn({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xEB141414),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withAlpha(45), width: 1.2),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: iconColor, size: 22),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}
