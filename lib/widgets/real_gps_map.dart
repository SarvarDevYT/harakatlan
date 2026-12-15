import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../game/game_state.dart';
import '../game/models.dart';
import '../screens/attack_result_screen.dart';
import '../theme.dart';
import 'common.dart';
import 'region_selector_sheet.dart';
import '../l10n/app_lang.dart';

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

class RealGpsMapWidget extends StatefulWidget {
  const RealGpsMapWidget({super.key, this.isCompact = false});

  final bool isCompact;

  @override
  State<RealGpsMapWidget> createState() => _RealGpsMapWidgetState();
}

class _RealGpsMapWidgetState extends State<RealGpsMapWidget> with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  LatLng? _currentPosition;
  StreamSubscription<Position>? _posSub;
  final List<LatLng> _walkTrack = [];
  final List<List<LatLng>> _capturedAreas = [];
  String _selectedTerritory = 'own'; // 'own', 'player', 'clan'
  MapTerritory? _selectedMapTerritory;
  bool _capturing = false;
  double _sessionMeters = 0;
  bool _hasRealGps = false;
  bool _didMoveToRealGps = false;
  bool _showCard = false;
  int _mapTileStyle = 1; // 0: CARTO Dark, 1: Google Maps Normal, 2: Google Maps Satellite

  late final AnimationController _pulseAnim =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _initLocation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<GameState>().refreshMapTerritories();
    });
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _pulseAnim.dispose();
    super.dispose();
  }

  void _applyRealPosition(LatLng newPos, {bool moveCamera = false}) {
    if (!mounted) return;
    setState(() {
      _currentPosition = newPos;
      if (!_hasRealGps) {
        _hasRealGps = true;
        _walkTrack.clear();

        final g = context.read<GameState>();
        final closest = findClosestRegion(newPos.latitude, newPos.longitude);
        if (g.league == 'Toshkent shahri' && closest.name != 'Toshkent shahri') {
          g.changeLeague(closest.name);
        }
      } else if (_capturing) {
        if (_walkTrack.isNotEmpty) {
          final dist = const Distance().as(LengthUnit.Meter, _walkTrack.last, newPos);
          if (dist > 500) {
            _walkTrack.clear();
          } else if (dist >= 4) {
            _sessionMeters += dist;
            _walkTrack.add(newPos);
          }
        } else {
          _walkTrack.add(newPos);
        }
      }
    });

    if (moveCamera && !_didMoveToRealGps) {
      _didMoveToRealGps = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _mapController.move(newPos, 15.6);
        } catch (_) {}
      });
    }
  }

  Future<void> _initLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;

      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        _applyRealPosition(LatLng(last.latitude, last.longitude), moveCamera: true);
      }

      // Jonli aniq GPS koordinatani olish va xaritani o'sha joyga ko'chirish
      try {
        final current = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 8),
          ),
        );
        _didMoveToRealGps = false; // aniq GPS kelganda kamerani markazlashtirish
        _applyRealPosition(LatLng(current.latitude, current.longitude), moveCamera: true);
      } catch (_) {}

      _posSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
        ),
      ).listen((p) {
        _applyRealPosition(LatLng(p.latitude, p.longitude), moveCamera: !_didMoveToRealGps);
      });
    } catch (_) {}
  }

  void _startCapture() {
    setState(() {
      _capturing = true;
      _showCard = false;
      _sessionMeters = 0;
      _walkTrack.clear();
      if (_currentPosition != null) {
        _walkTrack.add(_currentPosition!);
      }
    });
    if (_currentPosition != null) {
      _recenter(_currentPosition!);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(context.tr('map.started')),
      ),
    );
  }

  void _stopCapture(GameState g) {
    final meters = _sessionMeters;
    final hasPolygon = _walkTrack.length >= 3 && meters >= 20;
    setState(() {
      _capturing = false;
      if (hasPolygon) {
        _capturedAreas.add(List<LatLng>.from(_walkTrack));
      }
    });
    if (meters >= 10) {
      g.addDistance(meters / 1000.0);
      if (hasPolygon) {
        final areaKm2 = (meters / 1000.0) * 0.15;
        g.saveTerritory(
          _walkTrack.map((p) => (lat: p.latitude, lng: p.longitude)).toList(),
          areaKm2,
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hasPolygon
                ? context.tr('map.captured', {'km': (meters / 1000).toStringAsFixed(2)})
                : context.tr('map.walkDone', {'m': meters.round()}),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(context.tr('map.stopped')),
        ),
      );
    }
  }

  void _generateMockTrackIfNeeded(LatLng center) {
    // Yangi foydalanuvchi 0 dan boshlashi uchun sun'iy chiziq chizilmaydi
  }

  LatLng _getCenter(GameState g) {
    if (_currentPosition != null) return _currentPosition!;
    return regionCoordinates[g.league] ?? const LatLng(41.311081, 69.240562);
  }

  void _recenter(LatLng pos) {
    _mapController.move(pos, 15.2);
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final center = _getCenter(g);
    _generateMockTrackIfNeeded(center);

    // Conquered Polygons
    final ownPolygon = [
      LatLng(center.latitude - 0.0035, center.longitude - 0.0035),
      LatLng(center.latitude + 0.0030, center.longitude - 0.0040),
      LatLng(center.latitude + 0.0045, center.longitude + 0.0025),
      LatLng(center.latitude - 0.0020, center.longitude + 0.0040),
    ];

    final Rival selectedRival = g.rivals.firstWhere(
      (r) => r.id == _selectedTerritory,
      orElse: () => g.rivals.isNotEmpty ? g.rivals.first : Rival(id: 'ali', name: 'Ali', color: QC.blue, power: 3.1, ownTiles: 31, conqueredTiles: 4, castleLevel: 2),
    );

    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 14.8,
            minZoom: 10,
            maxZoom: 18.5,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.pinchZoom |
                  InteractiveFlag.drag |
                  InteractiveFlag.doubleTapZoom |
                  InteractiveFlag.scrollWheelZoom,
            ),
          ),
          children: [
            // Tanlangan xarita qatlami: Google Maps / Google Satellite / CARTO Dark
            if (_mapTileStyle == 1)
              TileLayer(
                urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                userAgentPackageName: 'uz.harakatlan.app',
                retinaMode: RetinaMode.isHighDensity(context),
              )
            else if (_mapTileStyle == 2)
              TileLayer(
                urlTemplate: 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}',
                userAgentPackageName: 'uz.harakatlan.app',
                retinaMode: RetinaMode.isHighDensity(context),
              )
            else if (kCartoApiKey.isNotEmpty)
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/dark_all/{z}/{x}/{y}{r}.png?key=$kCartoApiKey',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'uz.harakatlan.app',
                retinaMode: RetinaMode.isHighDensity(context),
              )
            else
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'uz.harakatlan.app',
                tileBuilder: (context, tileWidget, tile) => ColorFiltered(
                  colorFilter: const ColorFilter.matrix([
                    -0.7, 0, 0, 0, 178,
                    0, -0.7, 0, 0, 178,
                    0, 0, -0.7, 0, 178,
                    0, 0, 0, 1, 0,
                  ]),
                  child: tileWidget,
                ),
              ),

            // Captured Territories on Real Streets
            PolygonLayer(
              polygons: [
                // 0. Serverdagi barcha real foydalanuvchilar egallagan hududlar
                for (final t in g.mapTerritories)
                  if (t.points.length >= 3)
                    Polygon(
                      points: t.points.map((p) => LatLng(p.lat, p.lng)).toList(),
                      color: t.color.withAlpha(55),
                      borderColor: t.color,
                      borderStrokeWidth: t.isMine ? 3.0 : 2.4,
                    ),
                // 1. Joriy sessiyada chizilgan mahalliy hududlar
                for (final area in _capturedAreas)
                  Polygon(
                    points: area,
                    color: QC.lime.withAlpha(65),
                    borderColor: QC.lime,
                    borderStrokeWidth: 3.0,
                  ),
                // 2. O'z hududingiz (Neon Yashil) - faqat 0 dan katta bo'lganda ko'rsatiladi
                if (g.totalTiles > 0 && g.mapTerritories.where((t) => t.isMine).isEmpty)
                  Polygon(
                    points: ownPolygon,
                    color: QC.lime.withAlpha(50),
                    borderColor: QC.lime,
                    borderStrokeWidth: 2.8,
                  ),
              ],
            ),

            // Walk Path (Real-time Walked Route GPS Track with Neon Glow)
            if (_walkTrack.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _walkTrack,
                    color: QC.lime.withAlpha(80),
                    strokeWidth: 9.0,
                  ),
                  Polyline(
                    points: _walkTrack,
                    color: QC.lime,
                    strokeWidth: 4.5,
                  ),
                ],
              ),

            // Castle Markers on Real Streets
            MarkerLayer(
              markers: [
                // Sizning Qal'angiz
                Marker(
                  point: center,
                  width: 90,
                  height: 90,
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selectedTerritory = 'own';
                      _showCard = true;
                    }),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _pulseAnim,
                          builder: (context, _) => Container(
                            width: 60 + _pulseAnim.value * 24,
                            height: 60 + _pulseAnim.value * 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: QC.lime.withAlpha((40 * (1 - _pulseAnim.value)).toInt()),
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
                            child: Text(
                              'Siz · Lv ${g.castleLevel}',
                              style: body(11, color: QC.lime, weight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Boshqa real foydalanuvchilarning qal'alari va hududlari
                for (final t in g.mapTerritories)
                  if (!t.isMine)
                    Marker(
                      point: LatLng(t.centerLat, t.centerLng),
                      width: 100,
                      height: 80,
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedTerritory = 'player';
                          _selectedMapTerritory = t;
                          _showCard = true;
                        }),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: t.color,
                                shape: BoxShape.circle,
                                border: Border.all(color: QC.bg, width: 3),
                                boxShadow: [BoxShadow(color: t.color, blurRadius: 8)],
                              ),
                              child: const Icon(Icons.fort_rounded, color: Colors.white, size: 20),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: QC.bg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: t.color),
                              ),
                              child: Text(
                                '${t.name} · Lv ${t.castleLevel}',
                                style: body(10, color: t.color, weight: FontWeight.w700),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ],
        ),
        ),

        // Floating Action Buttons (faqat to'liq xarita rejimida)
        if (!widget.isCompact) ...[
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
                    final name = _mapTileStyle == 1
                        ? context.tr('map.layerGoogle')
                        : _mapTileStyle == 2
                            ? context.tr('map.layerSat')
                            : context.tr('map.layerDark');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 1),
                        content: Text(context.tr('map.typeSnack', {'name': name})),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _MapActionBtn(
                  icon: Icons.explore_rounded,
                  tooltip: context.t('map.north'),
                  onPressed: () {
                    _mapController.rotate(0);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 1),
                        content: Text(context.tr('map.northDone')),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _MapActionBtn(
                  icon: Icons.my_location_rounded,
                  iconColor: QC.lime,
                  tooltip: context.t('map.locate'),
                  onPressed: () => _recenter(center),
                ),
              ],
            ),
          ),

          // Bottom Controls: Hudud egallashni boshlash / to'xtatish va hudud kartasi
          Positioned(
            left: 14,
            right: 14,
            bottom: 14 + MediaQuery.paddingOf(context).bottom,
            child: _capturing
                ? GlassCard(
                    color: const Color(0xF5141414),
                    radius: 999,
                    padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
                    borderColor: QC.lime,
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF5A4E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.t('map.capturing'), style: display(14, color: QC.lime)),
                              Text(
                                context.t('map.session', {'m': _sessionMeters.round(), 'n': _walkTrack.length}),
                                style: body(12, color: QC.textSoft),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _stopCapture(g),
                          icon: const Icon(Icons.stop_rounded, size: 18),
                          label: Text(context.t('map.stop')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF5A4E),
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  )
                : !_showCard
                    ? Row(
                        children: [
                          Expanded(
                            child: LimeButton(
                              label: context.t('map.start'),
                              icon: Icons.play_arrow_rounded,
                              height: 54,
                              glow: true,
                              onPressed: _startCapture,
                            ),
                          ),
                          const SizedBox(width: 10),
                          _MapActionBtn(
                            icon: Icons.castle_rounded,
                            iconColor: QC.lime,
                            size: 54,
                            tooltip: context.t('map.info'),
                            onPressed: () => setState(() => _showCard = true),
                          ),
                        ],
                      )
                    : _selectedTerritory == 'own'
                  ? GlassCard(
                      color: const Color(0xF2141414),
                      radius: 28,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: const BoxDecoration(color: QC.lime, shape: BoxShape.circle),
                                child: const Icon(Icons.castle_rounded, color: QC.bg, size: 24),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(context.t('map.yourCity'), style: display(17)),
                                    const SizedBox(height: 2),
                                    Text(
                                      context.t('map.protected', {'n': g.ownTiles, 'km': (g.ownTiles * 0.15).toStringAsFixed(1)}),
                                      style: body(13, color: QC.muted),
                                    ),
                                  ],
                                ),
                              ),
                              Chip2('${g.castleLevel}-daraja', background: QC.lime, foreground: QC.bg),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => setState(() => _showCard = false),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(color: QC.surface2, shape: BoxShape.circle),
                                  child: const Icon(Icons.close_rounded, size: 18, color: QC.textSoft),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  context.t('map.walkHint'),
                                  style: body(12, color: QC.textSoft),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : _selectedTerritory == 'clan'
                      ? GlassCard(
                          color: const Color(0xF2141414),
                          radius: 28,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: const BoxDecoration(color: Color(0xFF7FE3D6), shape: BoxShape.circle),
                                    child: const Icon(Icons.groups_rounded, color: QC.bg, size: 24),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(context.t('map.centerSector'), style: display(17)),
                                        Text(context.t('map.claimants'), style: body(13, color: QC.muted)),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(() => _showCard = false),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(color: QC.surface2, shape: BoxShape.circle),
                                      child: const Icon(Icons.close_rounded, size: 18, color: QC.textSoft),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              LimeButton(
                                label: context.t('map.clanClaim'),
                                icon: Icons.flag_rounded,
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(context.tr('map.clanClaimed'))),
                                  );
                                },
                              ),
                            ],
                          ),
                        )
                      : GlassCard(
                          color: const Color(0xF2141414),
                          radius: 28,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: _selectedMapTerritory?.color ?? selectedRival.color,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        (_selectedMapTerritory?.name ?? selectedRival.name).isNotEmpty
                                            ? (_selectedMapTerritory?.name ?? selectedRival.name)[0]
                                            : '?',
                                        style: display(18, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedMapTerritory != null
                                              ? context.t('map.territoryOf', {'name': _selectedMapTerritory!.name, 'lv': _selectedMapTerritory!.castleLevel})
                                              : context.t('map.castleOf', {'name': selectedRival.name, 'lv': selectedRival.castleLevel}),
                                          style: display(17),
                                        ),
                                        Text(
                                          _selectedMapTerritory != null
                                              ? context.t('map.area', {'km': _selectedMapTerritory!.areaKm2.toStringAsFixed(2)})
                                              : context.t('map.powerCompare', {'a': g.power.toStringAsFixed(1), 'b': selectedRival.power.toStringAsFixed(1)}),
                                          style: body(13, color: QC.muted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(() => _showCard = false),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(color: QC.surface2, shape: BoxShape.circle),
                                      child: const Icon(Icons.close_rounded, size: 18, color: QC.textSoft),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              LimeButton(
                                label: context.t('map.attackTerritory', {'name': _selectedMapTerritory?.name ?? selectedRival.name}),
                                icon: Icons.bolt_rounded,
                                onPressed: () async {
                                  final targetRival = _selectedMapTerritory != null
                                      ? g.rivals.firstWhere(
                                          (r) => r.id == _selectedMapTerritory!.uid,
                                          orElse: () => selectedRival,
                                        )
                                      : selectedRival;
                                  final err = g.attackBlockReason(targetRival);
                                  if (err != null) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                                    return;
                                  }
                                  final res = await runWithSpinner(context, () => g.attack(targetRival));
                                  if (res == null || !context.mounted) return;
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => AttackResultScreen(result: res)),
                                  );
                                },
                              ),
                            ],
                          ),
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
    this.size = 46,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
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
