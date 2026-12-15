import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../game/game_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/real_gps_map.dart';
import '../widgets/region_selector_sheet.dart';
import 'inbox_screen.dart';
import '../l10n/app_lang.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();

    return SizedBox.expand(
      child: Stack(
        children: [
        // Real Google Maps GPS xaritasi
        const Positioned.fill(child: RealGpsMapWidget()),

        // Yuqori qismdagi yengil qoraytirilgan fon
        IgnorePointer(
          child: Container(
            height: 140,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [QC.bg, Color(0xCC0B0B0B), Color(0x000B0B0B)],
                stops: [0, 0.55, 1],
              ),
            ),
          ),
        ),

        // Sarlavha, Viloyat tanlash va Bildirishnomalar
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(
              children: [
                Text(context.t('nav.map'), style: display(30)),
                const Spacer(),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 190),
                  child: GestureDetector(
                    onTap: () => showRegionSelector(context),
                    child: Chip2(
                      g.league,
                      dot: QC.lime,
                      background: QC.surface,
                      trailingIcon: Icons.keyboard_arrow_down_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const InboxBell(),
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }
}
