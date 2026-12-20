import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harakatlan/game/game_state.dart';
import 'package:harakatlan/game/grid.dart';
import 'package:harakatlan/game/world_service.dart';
import 'package:harakatlan/l10n/app_lang.dart';
import 'package:harakatlan/widgets/world_hud.dart';
import 'package:harakatlan/widgets/world_layers.dart';
import 'package:provider/provider.dart';

Future<void> pump(WidgetTester tester, WorldService world, Widget child, {String lang = 'uz'}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameState()),
        ChangeNotifierProvider(create: (_) => AppLang(lang)),
        ChangeNotifierProvider.value(value: world),
      ],
      child: MaterialApp(home: Scaffold(body: Center(child: child))),
    ),
  );
}

void main() {
  testWidgets('walk panel shows the hint first, then the numbers after a gain', (tester) async {
    final world = WorldService((a, d) async => {'claimed': 3, 'stolen': 0, 'blocked': 0, 'total': 40, 'reason': 'ok'});
    await pump(tester, world, const WalkPanel());
    expect(find.text("Yuring: yurgan yo'llaringiz avtomatik sizniki bo'ladi"), findsOneWidget);

    world.onPosition(41.3, 69.2, 8);
    await world.flush();
    await tester.pump();

    expect(find.text('+3'), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    expect(find.text('+3 katak'), findsOneWidget, reason: 'the gain toast');
    await tester.pump(const Duration(seconds: 3)); // toast timer finishes
  });

  testWidgets('the panel speaks Russian', (tester) async {
    await pump(tester, WorldService((a, d) async => null), const WalkPanel(), lang: 'ru');
    expect(find.textContaining('Идите'), findsOneWidget);
  });

  testWidgets('the panel speaks English', (tester) async {
    await pump(tester, WorldService((a, d) async => null), const WalkPanel(), lang: 'en');
    expect(find.textContaining('Just walk'), findsOneWidget);
  });

  testWidgets('a "too fast" notice replaces the hint', (tester) async {
    final world = WorldService((a, d) async => {'claimed': 0, 'stolen': 0, 'blocked': 0, 'total': 0, 'reason': 'speed'});
    await pump(tester, world, const WalkPanel());
    world.onPosition(41.3, 69.2, 8);
    await world.flush();
    await tester.pump();
    expect(find.textContaining('Tezlik juda yuqori'), findsOneWidget);
  });

  testWidgets('player card shows who is walking and how far, and hides attack when not allowed', (tester) async {
    const player = WorldPlayer(
      id: 'u1', name: 'Bobur', lat: 41.3, lng: 69.2, moving: true, castleLevel: 4, seenSecondsAgo: 3,
    );
    await pump(
      tester,
      WorldService((a, d) async => null),
      PlayerCard(player: player, distanceMeters: 250, onClose: () {}),
    );
    expect(find.text('Bobur · Lv 4'), findsOneWidget);
    expect(find.textContaining('Hozir yuribdi'), findsOneWidget);
    expect(find.textContaining('250 m uzoqlikda'), findsOneWidget);
    expect(find.textContaining('hujum'), findsNothing);
  });

  testWidgets('player card for a blurred player says the place is approximate', (tester) async {
    const player = WorldPlayer(
      id: 'u2', name: 'Dilya', lat: 41.3, lng: 69.2, moving: true, castleLevel: 2, seenSecondsAgo: 3, approx: true,
    );
    await pump(tester, WorldService((a, d) async => null), PlayerCard(player: player, distanceMeters: 300, onClose: () {}));
    expect(find.textContaining('Taxminiy joylashuv'), findsOneWidget);
    expect(find.textContaining('Hozir yuribdi'), findsNothing, reason: 'a blurred player should not look precisely tracked');
  });

  testWidgets('the privacy button cycles through all, clan and hidden', (tester) async {
    final world = WorldService((a, d) async => {'visibility': 'ok'});
    await pump(tester, world, const WalkPanel());
    expect(world.visibility, WorldVisibility.clan); // new players start clan-only
    expect(find.byIcon(Icons.groups_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.groups_rounded));
    await tester.pump();
    expect(world.visibility, WorldVisibility.hidden);

    await tester.tap(find.byIcon(Icons.visibility_off_rounded));
    await tester.pump();
    expect(world.visibility, WorldVisibility.all);

    await tester.tap(find.byIcon(Icons.visibility_rounded));
    await tester.pump();
    expect(world.visibility, WorldVisibility.clan);
  });

  testWidgets('live pill says offline when there is no server connection', (tester) async {
    await pump(tester, WorldService((a, d) async => null), const LivePill());
    expect(find.text('Jonli xarita uchun internet kerak'), findsOneWidget);
  });

  test('neighbouring cells of one owner merge into a single strip', () {
    final world = WorldService((a, d) async => null);
    final base = cellOf(41.3, 69.2);
    // three in a row (one strip) and one far away (second strip)
    for (final dx in [0, 1, 2, 9]) {
      world.onPosition((base.iy + 0.5) * cellDeg, (base.ix + dx + 0.5) * cellDeg, 5);
    }
    expect(buildCellPolygons(world).length, 2);
  });

  test('a player keeps the same colour every time', () {
    expect(worldOwnerColor('abc'), worldOwnerColor('abc'));
  });
}
