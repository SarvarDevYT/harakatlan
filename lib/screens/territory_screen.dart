import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../game/game_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/real_gps_map.dart';
import 'inbox_screen.dart';
import '../l10n/app_lang.dart';

class TerritoryScreen extends StatelessWidget {
  const TerritoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final level = g.castleLevel;
    final next = g.nextLevelTiles;
    final ownShare = next == 0 ? 0.0 : (g.ownTiles / next).clamp(0.0, 1.0);
    final conqShare = next == 0 ? 0.0 : (g.conqueredTiles / next).clamp(0.0, 1.0 - ownShare);
    final pending = g.pendingTiles;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          Row(children: [
            Expanded(child: Text(context.t('terr.title'), style: display(26))),
            Chip2(context.t('terr.level', {'n': level}), background: QC.lime, foreground: QC.bg),
            const SizedBox(width: 8),
            const InboxBell(),
          ]),
          const SizedBox(height: 14),
          SizedBox(
            height: 290,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: QC.glassBorder),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const RealGpsMapWidget(isCompact: true),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const SizedBox(height: 12),
          GlassCard(
            color: QC.surface,
            radius: 28,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('terr.toLevel', {'n': level + 1}), style: body(15, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        (next - g.totalTiles) > 0
                            ? context.t('terr.needMore', {'n': next - g.totalTiles})
                            : context.t('terr.readyLevel'),
                        style: body(12, color: QC.muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: QC.glass,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: QC.glassBorder),
                  ),
                  child: Text(
                    context.t('terr.tilesProgress', {'a': g.totalTiles, 'b': next}),
                    style: display(14, weight: FontWeight.w700, color: QC.lime),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 12,
                  child: Stack(children: [
                    Container(color: QC.surface2),
                    FractionallySizedBox(widthFactor: ownShare + conqShare, child: Container(color: const Color(0xFF9DBE2A))),
                    FractionallySizedBox(widthFactor: ownShare, child: Container(color: QC.lime)),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 14, runSpacing: 6, children: [
                _Legend(color: QC.lime, text: context.t('terr.own', {'n': g.ownTiles})),
                _Legend(color: const Color(0xFF9DBE2A), text: context.t('terr.conqueredLegend', {'n': g.conqueredTiles})),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: StatTile(label: context.t('terr.defense'), value: '${g.power.toStringAsFixed(1)} km')),
            const SizedBox(width: 8),
            Expanded(child: StatTile(label: context.t('terr.wins'), value: '${g.wins}')),
            const SizedBox(width: 8),
            Expanded(child: StatTile(label: context.t('terr.pending'), value: '+$pending', valueColor: QC.lime)),
          ]),
          const SizedBox(height: 18),
          LimeButton(
            label: pending > 0 ? context.t('terr.place', {'n': pending}) : context.t('terr.walkMore'),
            onPressed: pending > 0
                ? () async {
                    final placed = await runWithSpinner(context, () => context.read<GameState>().placeTiles());
                    if (placed == null || !context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.read<AppLang>().t('terr.placed', {'n': placed}))),
                    );
                  }
                : null,
          ),
          const SizedBox(height: 10),
          Text(
            context.t('terr.note'),
            textAlign: TextAlign.center,
            style: body(12.5, color: QC.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(text, style: body(12, color: QC.textSoft)),
      ]);
}
