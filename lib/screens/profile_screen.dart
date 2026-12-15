import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../game/game_state.dart';
import '../game/models.dart';
import '../l10n/app_lang.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'inbox_screen.dart';
import 'season_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final dayShort = context.tList('cal.weekdaysShort');
    final week = g.lastWeek;
    final maxKm = week.fold<double>(1, (m, e) => e.value > m ? e.value : m);
    final hasGoldRing = g.claimedRewards.contains('gold_ring');

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          Row(children: [
            Avatar(name: g.playerName, color: QC.lime, size: 56, ring: hasGoldRing ? QC.gold : null),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(g.playerName, style: display(24), overflow: TextOverflow.ellipsis),
                Text(context.t('profile.level', {'lv': g.castleLevel, 'w': g.wins}), style: body(13, color: QC.muted)),
              ]),
            ),
            const InboxBell(),
          ]),
          const SizedBox(height: 16),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SeasonScreen())),
              child: GlassCard(
                color: g.tier.color.withAlpha(26),
                borderColor: g.tier.color.withAlpha(110),
                child: Row(children: [
                  HexBlock(
                    width: 40,
                    top: g.tier.color,
                    side: Color.lerp(g.tier.color, Colors.black, 0.5)!,
                    depth: 6,
                    child: const Icon(Icons.workspace_premium_rounded, size: 20, color: QC.bg),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(context.t('profile.season'), style: body(12, color: QC.muted)),
                      Text('${g.tier.label.toUpperCase()} ${g.division}', style: display(20, color: g.tier.color)),
                    ]),
                  ),
                  Text('${g.rankPoints} RP', style: body(13, color: QC.textSoft)),
                  const SizedBox(width: 6),
                  const Icon(Icons.chevron_right_rounded, color: QC.muted),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            color: QC.surface,
            radius: 28,
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.t('profile.totalWalked'), style: body(13, color: QC.muted)),
                    Text.rich(TextSpan(children: [
                      TextSpan(text: g.totalKm.toStringAsFixed(1), style: display(40, height: 1)),
                      TextSpan(text: ' km', style: display(18, color: QC.muted)),
                    ])),
                  ]),
                ),
                Chip2(context.t('profile.neverDrops'), foreground: QC.lime, background: QC.surface2),
              ]),
              const SizedBox(height: 16),
              Semantics(
                label: context.t('profile.weekSemantics', {'list': week.map((e) => '${dayShort[e.key.weekday - 1]} ${e.value.toStringAsFixed(1)}').join(', ')}),
                child: SizedBox(
                  height: 100,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(week.length, (i) {
                      final e = week[i];
                      final isToday = i == week.length - 1;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                            Container(
                              height: 4 + 70 * (e.value / maxKm),
                              decoration: BoxDecoration(
                                color: isToday ? QC.lime : QC.outline,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(dayShort[e.key.weekday - 1], style: body(11, color: QC.muted)),
                          ]),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: QC.lime, borderRadius: BorderRadius.circular(24)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.shield_rounded, color: QC.bg, size: 22),
                  const SizedBox(height: 6),
                  Text('${g.ownTiles}', style: display(32, color: QC.bg, height: 1)),
                  Text(context.t('profile.ownLand'), style: body(13, color: QC.bg, weight: FontWeight.w500)),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GlassCard(
                color: QC.surface,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.flag_rounded, color: QC.lime, size: 22),
                  const SizedBox(height: 6),
                  Text('${g.conqueredTiles}', style: display(32, height: 1)),
                  Text(context.t('profile.conquered'), style: body(13, color: QC.muted)),
                ]),
              ),
            ),
          ]),
          if (g.online) ...[
            const SizedBox(height: 12),
            _InviteCard(code: g.referralCode, count: g.referralCount),
          ],
          const SizedBox(height: 18),
          SectionHeader(context.t('profile.arsenal'), trailing: context.t('profile.weaponsCount', {'a': g.ownedWeapons.length, 'b': allWeapons.length})),
          const SizedBox(height: 10),
          GlassCard(
            color: QC.surface,
            radius: 24,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.sports_kabaddi_rounded, color: QC.gold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    g.weaponBonusPower > 0 || g.weaponBonusDefense > 0
                        ? context.t('profile.weaponBonus', {'p': g.weaponBonusPower, 'd': g.weaponBonusDefense})
                        : context.t('profile.weaponHint'),
                    style: body(13, color: QC.gold, weight: FontWeight.w600),
                  ),
                ]),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: allWeapons.map((w) {
                    final has = g.ownedWeapons.contains(w.id);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: has ? w.color.withAlpha(30) : QC.surface2,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: has ? w.color : QC.glassBorder),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(has ? w.icon : Icons.lock_rounded,
                            size: 16, color: has ? w.color : QC.muted),
                        const SizedBox(width: 6),
                        Text(w.name,
                            style: body(12,
                                color: has ? QC.text : QC.muted,
                                weight: has ? FontWeight.w600 : FontWeight.w400)),
                      ]),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(context.t('profile.language')),
          const SizedBox(height: 10),
          const LanguageSwitcher(),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: QC.surface,
                  title: Text(context.t('profile.deleteTitle'), style: display(20)),
                  content: Text(
                    context.t('profile.deleteBody'),
                    style: body(14, color: QC.textSoft),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.t('common.cancel'))),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.t('common.delete'), style: const TextStyle(color: QC.red))),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                await runWithSpinner(context, () => context.read<GameState>().deleteAccount());
              }
            },
            child: Text(context.t('profile.deleteTitle'), style: body(14, color: QC.muted)),
          ),
        ],
      ),
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.code, required this.count});

  final String? code;
  final int count;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      color: QC.surface,
      radius: 24,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.card_giftcard_rounded, color: QC.lime, size: 22),
          const SizedBox(width: 8),
          Expanded(child: Text(context.t('invite.title'), style: display(17))),
          Text(context.t('invite.count', {'n': count}), style: body(13, color: QC.muted)),
        ]),
        const SizedBox(height: 6),
        Text(context.t('invite.body'), style: body(13, color: QC.muted)),
        const SizedBox(height: 12),
        if (code == null)
          OutlinePill(
            label: context.t('invite.getCode'),
            icon: Icons.vpn_key_rounded,
            color: QC.lime,
            onPressed: () => runWithSpinner(context, () => context.read<GameState>().ensureReferral()),
          )
        else
          Row(children: [
            Expanded(
              child: Container(
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: QC.surface2,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: QC.glassBorder),
                ),
                child: SelectableText(code!, style: display(24, color: QC.lime, letterSpacing: 4)),
              ),
            ),
            const SizedBox(width: 10),
            RoundIconButton(
              icon: Icons.copy_rounded,
              tooltip: context.t('invite.copy'),
              onPressed: () async {
                HapticFeedback.selectionClick();
                final lang = context.read<AppLang>();
                await Clipboard.setData(ClipboardData(text: lang.t('invite.message', {'code': code})));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(lang.t('invite.copied'))));
                }
              },
            ),
          ]),
      ]),
    );
  }
}
