import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../game/chests.dart';
import '../game/game_state.dart';
import '../game/world_service.dart';
import '../l10n/app_lang.dart';
import '../theme.dart';
import 'common.dart';
import 'world_layers.dart';

/// Rough size of one cell, used to turn a cell count into square kilometres.
const _cellAreaKm2 = 0.00148;

/// "Live" badge at the top of the map: is anyone out walking right now?
class LivePill extends StatelessWidget {
  const LivePill({super.key});

  @override
  Widget build(BuildContext context) {
    final world = context.watch<WorldService>();
    final online = context.select<GameState, bool>((g) => g.online);
    final walking = world.walkingPlayers;
    final near = world.players.length;
    final text = !online
        ? context.t('world.offline')
        : walking > 0
            ? context.t('world.walkingNow', {'n': walking})
            : near > 0
                ? context.t('world.playersNear', {'n': near})
                : context.t('world.nobodyNear');
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 14, 7),
      decoration: BoxDecoration(
        color: const Color(0xEB141414),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withAlpha(40)),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: online ? QC.lime : QC.muted,
              boxShadow: online ? const [BoxShadow(color: QC.lime, blurRadius: 6)] : null,
            ),
          ),
          const SizedBox(width: 8),
          Text(online ? context.t('world.live') : '', style: body(12, color: QC.lime, weight: FontWeight.w800)),
          if (online) Text('  ·  ', style: body(12, color: QC.muted)),
          Flexible(child: Text(text, overflow: TextOverflow.ellipsis, style: body(12, color: QC.textSoft))),
        ],
      ),
    );
  }
}

/// Bottom panel while walking: what this walk earned so far, plus the privacy switch.
class WalkPanel extends StatefulWidget {
  const WalkPanel({super.key});

  @override
  State<WalkPanel> createState() => _WalkPanelState();
}

class _WalkPanelState extends State<WalkPanel> {
  int _seenGain = 0;
  int _seenChests = 0;
  String? _chestText;
  int? _toast;
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _showGain(WorldService world) {
    _seenGain = world.gainCount;
    _toast = world.lastGain;
    HapticFeedback.selectionClick();
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  void _showChests(WorldService world) {
    _seenChests = world.chestEvents;
    final parts = <String>[];
    for (final open in world.lastChests) {
      final r = open.reward;
      final key = switch (r.kind) {
        ChestKind.infantry => 'chest.infantry',
        ChestKind.cavalry => 'chest.cavalry',
        ChestKind.bombs => 'chest.bombs',
      };
      parts.add(context.t(key, {'n': r.amount}));
    }
    _chestText = '${context.t('chest.found')}  ${parts.join('  ')}';
    HapticFeedback.heavyImpact();
    Timer(const Duration(milliseconds: 3600), () {
      if (mounted) setState(() => _chestText = null);
    });
  }

  Future<void> _claimGoal(WorldService world) async {
    final bombs = await world.claimDailyGoal();
    if (!mounted || bombs <= 0) return;
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 3), content: Text(context.tr('goal.won', {'b': bombs}))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final world = context.watch<WorldService>();
    if (world.gainCount != _seenGain) _showGain(world);
    if (world.chestEvents != _seenChests) _showChests(world);
    final goal = world.dailyGoal;

    final warning = switch (world.notice) {
      WorldNotice.tooFast => context.t('world.noticeSpeed'),
      WorldNotice.dailyLimit => context.t('world.noticeDaily'),
      WorldNotice.protectedCells => context.t('world.noticeBlocked'),
      WorldNotice.none => null,
    };
    final km2 = (world.totalClaimed * _cellAreaKm2).toStringAsFixed(2);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(anim),
              child: child,
            ),
          ),
          child: _toast == null
              ? const SizedBox(key: ValueKey('none'), height: 0)
              : Align(
                  key: ValueKey('gain${world.gainCount}'),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: QC.lime,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [BoxShadow(color: Color(0x88D4FF3F), blurRadius: 14)],
                    ),
                    child: Text(context.t('world.gain', {'n': _toast}), style: display(15, color: QC.bg)),
                  ),
                ),
        ),
        if (_chestText != null)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: QC.gold,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Color(0x88F2C94C), blurRadius: 16)],
            ),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_rounded, color: QC.bg, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(_chestText!, style: display(14, color: QC.bg))),
              ],
            ),
          ),
        GlassCard(
          color: const Color(0xF2141414),
          radius: 28,
          padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Stat(value: '+${world.sessionCells}', label: context.t('world.session')),
                  Container(width: 1, height: 34, margin: const EdgeInsets.symmetric(horizontal: 16), color: QC.outline),
                  _Stat(
                    value: '${world.totalClaimed}',
                    label: '${context.t('world.total')} · ${context.t('world.area', {'km': km2})}',
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: context.t('world.ghostTip'),
                    onPressed: () {
                      final next = WorldVisibility.values[(world.visibility.index + 1) % WorldVisibility.values.length];
                      world.setVisibility(next);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          duration: const Duration(seconds: 3),
                          content: Text(context.tr(_visibilityMessage(next))),
                        ),
                      );
                    },
                    icon: Icon(
                      switch (world.visibility) {
                        WorldVisibility.all => Icons.visibility_rounded,
                        WorldVisibility.clan => Icons.groups_rounded,
                        WorldVisibility.hidden => Icons.visibility_off_rounded,
                      },
                      color: world.visibility == WorldVisibility.hidden ? QC.muted : QC.lime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _GoalRow(goal: goal, onClaim: () => _claimGoal(world)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    warning != null ? Icons.info_outline_rounded : Icons.directions_walk_rounded,
                    size: 15,
                    color: warning != null ? QC.orange : QC.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      warning ?? context.t('world.hint'),
                      style: body(12, color: warning != null ? QC.orange : QC.textSoft),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Today's goal: progress bar that turns into a claim button once reached.
class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.goal, required this.onClaim});

  final DailyGoal goal;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    if (goal.claimed) {
      return Row(
        children: [
          const Icon(Icons.check_circle_rounded, size: 16, color: QC.lime),
          const SizedBox(width: 6),
          Text(context.t('goal.claimed'), style: body(12, color: QC.textSoft)),
        ],
      );
    }
    if (goal.reached) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onClaim,
          icon: const Icon(Icons.card_giftcard_rounded, size: 18),
          label: Text(context.t('goal.claim', {'b': goal.bombs})),
        ),
      );
    }
    final shown = goal.n > goal.goal ? goal.goal : goal.n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(context.t('goal.title'), style: body(12, color: QC.textSoft, weight: FontWeight.w700)),
            const Spacer(),
            Text(context.t('goal.progress', {'n': shown, 't': goal.goal}), style: body(12, color: QC.muted)),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: goal.fraction,
            minHeight: 6,
            backgroundColor: QC.outline,
            color: QC.lime,
          ),
        ),
      ],
    );
  }
}

String _visibilityMessage(WorldVisibility v) => switch (v) {
      WorldVisibility.all => 'world.visAll',
      WorldVisibility.clan => 'world.visClan',
      WorldVisibility.hidden => 'world.visHidden',
    };

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: display(26, color: QC.lime)),
        Text(label, style: body(11, color: QC.muted)),
      ],
    );
  }
}

/// Card for a tapped player: who they are, what they are doing, how far away.
class PlayerCard extends StatelessWidget {
  const PlayerCard({
    super.key,
    required this.player,
    required this.distanceMeters,
    required this.onClose,
    this.onAttack,
  });

  final WorldPlayer player;
  final double? distanceMeters;
  final VoidCallback onClose;

  /// Null when this player cannot be attacked from here (for example another league).
  final VoidCallback? onAttack;

  @override
  Widget build(BuildContext context) {
    final color = worldOwnerColor(player.id);
    final status = player.moving
        ? context.t('world.walking')
        : context.t('world.seenAgo', {'m': (player.seenSecondsAgo ~/ 60).clamp(1, 99)});
    final away = distanceMeters == null ? '' : '  ·  ${context.t('world.away', {'m': distanceMeters!.round()})}';
    final statusLine = player.approx ? '${context.t('world.approx')}$away' : '$status$away';
    return GlassCard(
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
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Text(
                  player.name.isNotEmpty ? player.name.characters.first.toUpperCase() : '?',
                  style: display(18, color: QC.bg),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t('world.playerTitle', {'name': player.name, 'lv': player.castleLevel}),
                      style: display(17),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(statusLine, style: body(13, color: player.moving && !player.approx ? QC.lime : QC.muted)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(color: QC.surface2, shape: BoxShape.circle),
                  child: const Icon(Icons.close_rounded, size: 18, color: QC.textSoft),
                ),
              ),
            ],
          ),
          if (onAttack != null) ...[
            const SizedBox(height: 14),
            LimeButton(
              label: context.t('map.attackTerritory', {'name': player.name}),
              icon: Icons.bolt_rounded,
              onPressed: onAttack,
            ),
          ],
        ],
      ),
    );
  }
}
