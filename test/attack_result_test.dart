import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harakatlan/game/game_state.dart';
import 'package:harakatlan/game/models.dart';
import 'package:harakatlan/l10n/app_lang.dart';
import 'package:harakatlan/screens/attack_result_screen.dart';
import 'package:provider/provider.dart';

AttackResult result({required bool won}) => AttackResult(
  won: won,
  gained: 12,
  rivalName: 'Ali',
  rivalColor: Colors.blue,
  myPower: 6,
  rivalPower: 4,
  rivalOwnTiles: 30,
);

Widget wrap(Widget child, {String lang = 'uz'}) => MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => GameState()),
    ChangeNotifierProvider(create: (_) => AppLang(lang)),
  ],
  child: child,
);

Future<void> pumpScreen(WidgetTester tester, AttackResult r) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await tester.pumpWidget(
    wrap(MaterialApp(home: AttackResultScreen(result: r))),
  );
}

void main() {
  testWidgets('win: animation plays and ends on the final numbers', (
    tester,
  ) async {
    await pumpScreen(tester, result(won: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('+12'), findsNothing); // counter has not finished yet
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('+12'), findsOneWidget);
    expect(find.text("G'ALABA!"), findsOneWidget);
  });

  testWidgets('loss: shows zero and no confetti crash', (tester) async {
    await pumpScreen(tester, result(won: false));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text("BU SAFAR YO'Q"), findsOneWidget);
  });

  testWidgets('reduced motion: final state is shown immediately', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.pumpWidget(
      wrap(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: AttackResultScreen(result: result(won: true)),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('+12'), findsOneWidget);
  });

  testWidgets('language switch changes the screen text', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.pumpWidget(
      wrap(
        MaterialApp(home: AttackResultScreen(result: result(won: true))),
        lang: 'ru',
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('ПОБЕДА!'), findsOneWidget);
    expect(find.text("G'ALABA!"), findsNothing);
  });
}
