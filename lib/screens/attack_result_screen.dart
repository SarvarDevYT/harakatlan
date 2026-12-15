import 'dart:math';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../game/game_state.dart';
import '../game/models.dart';
import '../l10n/app_lang.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Runs an attack (if allowed) and shows the result screen.
Future<void> startAttack(BuildContext context, Rival rival) async {
  final g = context.read<GameState>();
  final reason = g.attackBlockReason(rival);
  if (reason != null) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reason)));
    return;
  }
  final result = await runWithSpinner(context, () => g.attack(rival));
  if (result == null || !context.mounted) return;
  await Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => AttackResultScreen(result: result)));
}

class AttackResultScreen extends StatefulWidget {
  const AttackResultScreen({super.key, required this.result});

  final AttackResult result;

  @override
  State<AttackResultScreen> createState() => _AttackResultScreenState();
}

class _AttackResultScreenState extends State<AttackResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _buzzed = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      // One tactile "hit" when the verdict lands (same on iOS and Android).
      if (!_buzzed && _c.value >= 0.5) {
        _buzzed = true;
        widget.result.won
            ? HapticFeedback.heavyImpact()
            : HapticFeedback.lightImpact();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
      } else {
        _c.forward();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _at(
    double begin,
    double end, [
    Curve curve = Curves.easeOutCubic,
  ]) => CurvedAnimation(
    parent: _c,
    curve: Interval(begin, end, curve: curve),
  );

  Widget _slideIn(Animation<double> a, Offset from, Widget child) =>
      FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(begin: from, end: Offset.zero).animate(a),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final r = widget.result;
    final total = (r.myPower + r.rivalPower) == 0
        ? 1
        : r.myPower + r.rivalPower;
    final myShare = r.myPower / total;
    final now = TimeOfDay.now();

    final title = _at(0.0, 0.3, Curves.easeOutBack);
    final left = _at(0.05, 0.4);
    final right = _at(0.1, 0.45);
    final vs = _at(0.2, 0.55, Curves.elasticOut);
    final bar = _at(0.4, 0.75, Curves.easeInOutCubic);
    final cards = _at(0.6, 0.9);
    final info = _at(0.75, 1.0);
    final count = _at(0.55, 0.9);

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            left: -140,
            top: -120,
            child: _Glow(
              color: r.won ? QC.lime : QC.red,
              size: 460,
              opacity: 0.22,
            ),
          ),
          Positioned(
            right: -160,
            top: 220,
            child: _Glow(color: r.rivalColor, size: 420, opacity: 0.28),
          ),
          const ContourBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              RoundIconButton(
                                icon: Icons.close_rounded,
                                tooltip: context.t('common.close'),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const Spacer(),
                              Chip2(
                                context.t('attack.chip', {'time': '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}'}),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            context.t('attack.result'),
                            style: body(
                              13,
                              color: QC.muted,
                              weight: FontWeight.w500,
                            ).copyWith(letterSpacing: 1.2),
                          ),
                          FadeTransition(
                            opacity: title,
                            child: ScaleTransition(
                              scale: Tween(begin: 0.8, end: 1.0).animate(title),
                              alignment: Alignment.centerLeft,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      context.t(r.won ? 'attack.win' : 'attack.lose'),
                                      style: display(
                                        64,
                                        color: r.won ? QC.lime : QC.text,
                                        height: 1,
                                        letterSpacing: -2,
                                      ),
                                    ),
                                  ),
                                  if (r.won)
                                    Positioned(
                                      right: 0,
                                      top: -16,
                                      child: HandNote(
                                        context.t('attack.tilesBadge', {'n': r.gained}),
                                        color: QC.text,
                                        size: 28,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _slideIn(
                                left,
                                const Offset(-0.7, 0),
                                _Fighter(
                                  name: context.t('attack.you'),
                                  initial: g.playerName,
                                  color: QC.lime,
                                  power: r.myPower,
                                  glow: r.won,
                                ),
                              ),
                              ScaleTransition(
                                scale: vs,
                                child: Transform.rotate(
                                  angle: -0.14,
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    decoration: const BoxDecoration(
                                      color: QC.text,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Color(0x99000000),
                                          blurRadius: 30,
                                          offset: Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.sports_martial_arts_rounded,
                                      color: QC.bg,
                                      size: 30,
                                    ),
                                  ),
                                ),
                              ),
                              _slideIn(
                                right,
                                const Offset(0.7, 0),
                                _Fighter(
                                  name: r.rivalName,
                                  initial: r.rivalName,
                                  color: r.rivalColor,
                                  power: r.rivalPower,
                                  glow: !r.won,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Semantics(
                            label:
                                context.t('attack.share', {'p': (myShare * 100).round()}),
                            child: AnimatedBuilder(
                              animation: bar,
                              builder: (context, _) {
                                final share = 0.5 + (myShare - 0.5) * bar.value;
                                return SizedBox(
                                  height: 14,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: (share * 100).round().clamp(
                                          1,
                                          99,
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: QC.lime,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        flex: (100 - share * 100).round().clamp(
                                          1,
                                          99,
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: r.rivalColor,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 18),
                          _slideIn(
                            cards,
                            const Offset(0, 0.25),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: r.won ? QC.lime : QC.glass,
                                      borderRadius: BorderRadius.circular(26),
                                      border: r.won
                                          ? null
                                          : Border.all(color: QC.glassBorder),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.won
                                              ? context.t('attack.gotWin')
                                              : context.t('attack.gotLose'),
                                          style: body(
                                            13,
                                            color: r.won ? QC.bg : QC.muted,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                        AnimatedBuilder(
                                          animation: count,
                                          builder: (context, _) => Text(
                                            r.won
                                                ? '+${(r.gained * count.value).round()}'
                                                : '0',
                                            style: display(
                                              44,
                                              color: r.won ? QC.bg : QC.text,
                                              height: 1.1,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          context.t(r.won ? 'attack.bonusTiles' : 'attack.nothing'),
                                          style: body(
                                            13,
                                            color: r.won ? QC.bg : QC.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: GlassCard(
                                    radius: 26,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          context.t('attack.rivalLost', {'name': r.rivalName}),
                                          style: body(13, color: QC.muted),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '0',
                                          style: display(44, height: 1.1),
                                        ),
                                        Text(
                                          context.t('attack.fromOwn'),
                                          style: body(13, color: QC.muted),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          _slideIn(
                            info,
                            const Offset(0, 0.25),
                            GlassCard(
                              radius: 22,
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: Color(0x1FD4FF3F),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.shield_outlined,
                                      color: QC.lime,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      r.won
                                          ? context.t('attack.infoWin', {'name': r.rivalName, 'n': r.rivalOwnTiles})
                                          : context.t('attack.infoLose'),
                                      style: body(
                                        13,
                                        color: QC.textSoft,
                                        height: 1.45,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeTransition(
                    opacity: info,
                    child: LimeButton(
                      label: context.t('attack.back'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (r.won)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => CustomPaint(
                    painter: _ConfettiPainter(
                      ((_c.value - 0.45) / 0.55).clamp(0.0, 1.0),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Short confetti burst for a win. Deterministic, so no extra state is needed.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);

  final double t;

  static const _colors = [QC.lime, QC.gold, QC.text, QC.orange, QC.blueSoft];
  static final _pieces = () {
    final rnd = Random(7);
    return List.generate(
      46,
      (i) => (
        angle: -pi / 2 + (rnd.nextDouble() - 0.5) * 2.4,
        speed: 0.35 + rnd.nextDouble() * 0.6,
        size: 5.0 + rnd.nextDouble() * 6,
        spin: rnd.nextDouble() * 8,
        color: _colors[i % _colors.length],
      ),
    );
  }();

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final origin = Offset(size.width / 2, size.height * 0.2);
    for (final p in _pieces) {
      final dx = cos(p.angle) * p.speed * t * size.width * 0.9;
      final dy =
          sin(p.angle) * p.speed * t * size.height * 0.5 +
          0.5 * 1.5 * t * t * size.height * 0.5;
      canvas.save();
      canvas.translate(origin.dx + dx, origin.dy + dy);
      canvas.rotate(p.spin * t);
      final paint = Paint()
        ..color = p.color.withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.5,
          ),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

class _Fighter extends StatelessWidget {
  const _Fighter({
    required this.name,
    required this.initial,
    required this.color,
    required this.power,
    required this.glow,
  });

  final String name;
  final String initial;
  final Color color;
  final double power;
  final bool glow;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 120,
    child: Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: glow
                ? [BoxShadow(color: color.withAlpha(115), blurRadius: 40)]
                : null,
          ),
          child: Avatar(name: initial, color: color, size: 80, ring: color),
        ),
        const SizedBox(height: 14),
        Text(
          name,
          style: body(15, weight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          '${power.toStringAsFixed(1)} km',
          style: display(26, color: glow ? QC.text : QC.textSoft),
        ),
      ],
    ),
  );
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size, required this.opacity});

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withAlpha((opacity * 255).round()),
            color.withAlpha(0),
          ],
          stops: const [0, 0.65],
        ),
      ),
    ),
  );
}
