import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../game/game_state.dart';
import '../theme.dart';
import 'common.dart';

/// O'zbekistonning 14 ta hududi haqida to'liq ma'lumot
class UzbekistanRegion {
  final String name;
  final String centerName;
  final List<String> cities;
  final LatLng coords;

  const UzbekistanRegion({
    required this.name,
    required this.centerName,
    required this.cities,
    required this.coords,
  });

  bool matches(String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    if (name.toLowerCase().contains(q)) return true;
    if (centerName.toLowerCase().contains(q)) return true;
    for (final c in cities) {
      if (c.toLowerCase().contains(q)) return true;
    }
    return false;
  }
}

/// Barcha 14 ta hudud koordinatalari va tuman/shaharlari
const List<UzbekistanRegion> uzbekistanRegionsData = [
  UzbekistanRegion(
    name: 'Toshkent shahri',
    centerName: 'Toshkent',
    coords: LatLng(41.311081, 69.279737),
    cities: [
      'Toshkent', 'Yunusobod', 'Chilonzor', 'Mirzo Ulug\'bek', 'Yakkasaroy',
      'Yashnobod', 'Shayxontohur', 'Olmazor', 'Mirobod', 'Sergeli', 'Uchtepa',
      'Bektemir', 'Yangihayot'
    ],
  ),
  UzbekistanRegion(
    name: 'Surxondaryo viloyati',
    centerName: 'Termiz',
    coords: LatLng(37.2286, 67.2753),
    cities: [
      'Termiz', 'Denov', 'Sherobod', 'Boysun', 'Jarqo\'rg\'on', 'Sho\'rchi',
      'Qumqo\'rg\'on', 'Sariosiyo', 'Uzun', 'Angor', 'Muzrabot', 'Oltinsoy',
      'Qiziriq', 'Bandixon'
    ],
  ),
  UzbekistanRegion(
    name: 'Qashqadaryo viloyati',
    centerName: 'Qarshi',
    coords: LatLng(38.8606, 65.7891),
    cities: [
      'Qarshi', 'Shahrisabz', 'Kitob', 'Koson', 'G\'uzor', 'Nishon', 'Chiroqchi',
      'Dehqonobod', 'Yakkabog\'', 'Kasbi', 'Muborak', 'Qamashi', 'Mirishkor', 'Ko\'kdala'
    ],
  ),
  UzbekistanRegion(
    name: 'Samarqand viloyati',
    centerName: 'Samarqand',
    coords: LatLng(39.6542, 66.9597),
    cities: [
      'Samarqand', 'Kattaqo\'rg\'on', 'Urgut', 'Bulung\'ur', 'Pastdarg\'om',
      'Ishtixon', 'Narpay', 'Toyloq', 'Payariq', 'Oqdaryo', 'Jomboy',
      'Paxtachi', 'Nurobod', 'Qo\'shrabot'
    ],
  ),
  UzbekistanRegion(
    name: 'Buxoro viloyati',
    centerName: 'Buxoro',
    coords: LatLng(39.7681, 64.4556),
    cities: [
      'Buxoro', 'Kogon', 'G\'ijduvon', 'Vobkent', 'Romitan', 'Shofirkon',
      'Jondor', 'Qorako\'l', 'Olot', 'Peshku', 'Qorovulbozor'
    ],
  ),
  UzbekistanRegion(
    name: 'Andijon viloyati',
    centerName: 'Andijon',
    coords: LatLng(40.7821, 72.3442),
    cities: [
      'Andijon', 'Asaka', 'Shahrixon', 'Xonobod', 'Paxtaobod', 'Marhamat',
      'Baliqchi', 'Oltinko\'l', 'Bo\'ston', 'Jalaquduq', 'Xo\'jaobod',
      'Buloqboshi', 'Izboskan', 'Qo\'rg\'ontepa'
    ],
  ),
  UzbekistanRegion(
    name: 'Farg\'ona viloyati',
    centerName: 'Farg\'ona',
    coords: LatLng(40.3842, 71.7843),
    cities: [
      'Farg\'ona', 'Qo\'qon', 'Marg\'ilon', 'Quva', 'Oltiariq', 'Rishton',
      'Bag\'dod', 'Beshariq', 'Uchko\'prik', 'Buvayda', 'Toshloq', 'Quvasoy',
      'Dang\'ara', 'So\'x', 'O\'zbekiston', 'Furqat'
    ],
  ),
  UzbekistanRegion(
    name: 'Namangan viloyati',
    centerName: 'Namangan',
    coords: LatLng(40.9983, 71.6726),
    cities: [
      'Namangan', 'Chust', 'Pop', 'Kosonsoy', 'To\'raqo\'rg\'on', 'Uchqo\'rg\'on',
      'Chortoq', 'Norin', 'Mingbuloq', 'Yangiqo\'rg\'on', 'Uychi',
      'Davlatobod', 'Yangi Namangan'
    ],
  ),
  UzbekistanRegion(
    name: 'Xorazm viloyati',
    centerName: 'Urganch',
    coords: LatLng(41.5545, 60.6313),
    cities: [
      'Urganch', 'Xiva', 'Xonqa', 'Shovot', 'Gurlan', 'Hazorasp', 'Bog\'ot',
      'Qo\'shko\'pir', 'Yangiariq', 'Yangibozor', 'Tuproqqal\'a'
    ],
  ),
  UzbekistanRegion(
    name: 'Qoraqalpog\'iston Respublikasi',
    centerName: 'Nukus',
    coords: LatLng(42.4602, 59.6166),
    cities: [
      'Nukus', 'Xo\'jayli', 'Qo\'ng\'irot', 'To\'rtko\'l', 'Beruniy', 'Chimboy',
      'Mo\'ynoq', 'Amudaryo', 'Ellikqala', 'Qorao\'zak', 'Taxtako\'pir',
      'Shumanay', 'Qonliko\'l', 'Kegeyli', 'Bo\'zatov'
    ],
  ),
  UzbekistanRegion(
    name: 'Jizzax viloyati',
    centerName: 'Jizzax',
    coords: LatLng(40.1158, 67.8422),
    cities: [
      'Jizzax', 'Zomin', 'Do\'stlik', 'Paxtakor', 'G\'allaorol', 'Mirzacho\'l',
      'Zafarobod', 'Baxmal', 'Zarbdor', 'Yangiobod', 'Forish', 'Sharof Rashidov'
    ],
  ),
  UzbekistanRegion(
    name: 'Navoiy viloyati',
    centerName: 'Navoiy',
    coords: LatLng(40.0844, 65.3792),
    cities: [
      'Navoiy', 'Zarafshon', 'Karmana', 'Qiziltepa', 'Xatirchi', 'Nurota',
      'Konimex', 'Uchquduq', 'Tomdi'
    ],
  ),
  UzbekistanRegion(
    name: 'Sirdaryo viloyati',
    centerName: 'Guliston',
    coords: LatLng(40.8373, 68.6618),
    cities: [
      'Guliston', 'Shirin', 'Yangiyer', 'Boyovut', 'Sayxunobod', 'Mirzaobod',
      'Oqoltin', 'Sardoba', 'Xovos', 'Sirdaryo'
    ],
  ),
  UzbekistanRegion(
    name: 'Toshkent viloyati',
    centerName: 'Nurafshon',
    coords: LatLng(41.2858, 69.3400),
    cities: [
      'Nurafshon', 'Chirchiq', 'Olmaliq', 'Angren', 'Bekobod', 'Yangiyo\'l',
      'Ohangaron', 'Bo\'stonliq', 'Zangiota', 'Qibray', 'Parkent', 'Piskent',
      'Chinoz', 'O\'rtachirchiq', 'Yuqorichirchiq', 'Quyichirchiq'
    ],
  ),
];

/// Berilgan koordinataga eng yaqin O'zbekiston hududini topish
UzbekistanRegion findClosestRegion(double lat, double lon) {
  const d = Distance();
  final userPos = LatLng(lat, lon);
  UzbekistanRegion closest = uzbekistanRegionsData.first;
  double minDistance = double.infinity;

  for (final r in uzbekistanRegionsData) {
    final dist = d.as(LengthUnit.Kilometer, userPos, r.coords);
    if (dist < minDistance) {
      minDistance = dist;
      closest = r;
    }
  }
  return closest;
}

const List<String> uzbekistanRegions = [
  'Toshkent shahri',
  'Surxondaryo viloyati',
  'Qashqadaryo viloyati',
  'Samarqand viloyati',
  'Buxoro viloyati',
  'Farg\'ona viloyati',
  'Andijon viloyati',
  'Namangan viloyati',
  'Xorazm viloyati',
  'Jizzax viloyati',
  'Navoiy viloyati',
  'Sirdaryo viloyati',
  'Toshkent viloyati',
  'Qoraqalpog\'iston Respublikasi',
];

Future<void> showRegionSelector(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _RegionSelectorSheet(),
  );
}

class _RegionSelectorSheet extends StatefulWidget {
  const _RegionSelectorSheet();

  @override
  State<_RegionSelectorSheet> createState() => _RegionSelectorSheetState();
}

class _RegionSelectorSheetState extends State<_RegionSelectorSheet> {
  String _search = '';
  bool _detectingGps = false;
  LatLng? _userGps;

  @override
  void initState() {
    super.initState();
    _checkLastLocation();
  }

  Future<void> _checkLastLocation() async {
    try {
      final pos = await Geolocator.getLastKnownPosition();
      if (pos != null && mounted) {
        setState(() => _userGps = LatLng(pos.latitude, pos.longitude));
      }
    } catch (_) {}
  }

  Future<void> _detectAndSelectGps() async {
    setState(() => _detectingGps = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('GPS ruxsati berilmadi. Joylashuvni qo\'lda tanlashingiz mumkin.')),
          );
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );

      final closest = findClosestRegion(pos.latitude, pos.longitude);

      if (mounted) {
        setState(() => _userGps = LatLng(pos.latitude, pos.longitude));
        context.read<GameState>().changeLeague(closest.name);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: QC.surface,
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: QC.lime),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "📍 Joylashuvingiz aniqlandi: ${closest.name} (${closest.centerName})!",
                    style: body(14, color: QC.text),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("GPS aniqlashda xatolik yuz berdi: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _detectingGps = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final currentLeague = g.league;
    const distCalc = Distance();

    final filtered = uzbekistanRegionsData.where((r) => r.matches(_search)).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: QC.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: QC.glassBorder, width: 1.5)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(color: QC.outline, borderRadius: BorderRadius.circular(99)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hududingizni tanlang', style: display(22)),
                      const SizedBox(height: 3),
                      Text("O'z viloyatingiz ligasida g'alaba qozoning", style: body(13, color: QC.muted)),
                    ],
                  ),
                ),
                RoundIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Yopish',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // 📍 GPS Avtomatik Aniqlash Tugmasi
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: _detectingGps ? null : _detectAndSelectGps,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: QC.lime.withAlpha(20),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: QC.lime, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: QC.lime,
                          shape: BoxShape.circle,
                        ),
                        child: _detectingGps
                            ? const Padding(
                                padding: EdgeInsets.all(10),
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: QC.bg),
                              )
                            : const Icon(Icons.my_location_rounded, color: QC.bg, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _detectingGps ? "Joylashuv aniqlanmoqda..." : "Joylashuvimni aniqlash (GPS)",
                              style: display(15, color: QC.lime, weight: FontWeight.w700),
                            ),
                            Text(
                              "GPS orqali hozir turgan viloyatingiz avtomatik tanlanadi",
                              style: body(12, color: QC.muted),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: QC.lime, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              onChanged: (v) => setState(() => _search = v.trim()),
              style: body(15),
              decoration: InputDecoration(
                hintText: "Viloyat yoki shahar (Termiz, Samarqand...)",
                prefixIcon: const Icon(Icons.search_rounded, color: QC.muted),
                filled: true,
                fillColor: QC.surface2,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: filtered.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final region = filtered[i];
                final isSelected = region.name.toLowerCase() == currentLeague.toLowerCase();

                String? distanceText;
                if (_userGps != null) {
                  final km = distCalc.as(LengthUnit.Kilometer, _userGps!, region.coords);
                  if (km < 35) {
                    distanceText = 'Siz bu hududdasiz 📍';
                  } else {
                    distanceText = '~${km.round()} km uzoqlikda';
                  }
                }

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      context.read<GameState>().changeLeague(region.name);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("${region.name} ligasiga o'tdingiz!")),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? QC.lime.withAlpha(25) : QC.surface2.withAlpha(140),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected ? QC.lime : QC.glassBorder,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isSelected ? QC.lime : QC.surface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.location_on_rounded,
                              size: 20,
                              color: isSelected ? QC.bg : QC.textSoft,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        region.name,
                                        style: display(
                                          16,
                                          weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                          color: isSelected ? QC.lime : QC.text,
                                        ),
                                      ),
                                    ),
                                    if (distanceText != null)
                                      Text(
                                        distanceText,
                                        style: body(11, color: isSelected ? QC.lime : QC.muted),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Markaz: ${region.centerName} · ${region.cities.take(4).join(', ')}...",
                                  style: body(12, color: QC.muted),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isSelected)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: QC.lime,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                'Faol',
                                style: body(11, color: QC.bg, weight: FontWeight.w700),
                              ),
                            )
                          else
                            const Icon(Icons.chevron_right_rounded, color: QC.muted, size: 20),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
