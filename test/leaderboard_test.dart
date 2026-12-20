import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harakatlan/game/models.dart';
import 'package:harakatlan/l10n/app_lang.dart';
import 'package:harakatlan/screens/inbox_screen.dart';
import 'package:harakatlan/game/game_state.dart';
import 'package:harakatlan/widgets/leaderboard_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> pump(WidgetTester tester, Widget child, {String lang = 'uz'}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameState()),
        ChangeNotifierProvider(create: (_) => AppLang(lang)),
      ],
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
}

Map<String, dynamic> row(int rank, String name, int cells, {bool mine = false}) =>
    {'rank': rank, 'id': 'id$rank', 'name': name, 'castleLevel': 2, 'cells': cells, 'mine': mine};

void main() {
  testWidgets('leaderboard lists players in order and shows my place below when I am not in the top', (tester) async {
    await pump(
      tester,
      LeaderboardSheet(
        load: () async => {
          'rows': [row(1, 'Aziz', 900), row(2, 'Bobur', 500), row(3, 'Dilya', 120)],
          'me': row(41, 'Men', 7, mine: true),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reyting'), findsOneWidget);
    expect(find.text('Aziz'), findsOneWidget);
    expect(find.text('900 katak'), findsOneWidget);
    expect(find.text('Sizning o\'rningiz'), findsOneWidget);
    expect(find.text('41'), findsOneWidget);
    expect(find.text('Men · Siz'), findsOneWidget);
  });

  testWidgets('leaderboard does not repeat me when I am already in the list', (tester) async {
    await pump(
      tester,
      LeaderboardSheet(
        load: () async => {
          'rows': [row(1, 'Men', 50, mine: true)],
          'me': row(1, 'Men', 50, mine: true),
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Men · Siz'), findsOneWidget);
    expect(find.text('Sizning o\'rningiz'), findsNothing);
  });

  testWidgets('empty leaderboard invites the player to be first', (tester) async {
    await pump(tester, LeaderboardSheet(load: () async => {'rows': [], 'me': null}));
    await tester.pumpAndSettle();
    expect(find.textContaining('Birinchi bo\'ling'), findsOneWidget);
  });

  testWidgets('offline shows an error and a working retry', (tester) async {
    var online = false;
    await pump(
      tester,
      LeaderboardSheet(load: () async => online ? {'rows': [row(1, 'Aziz', 9)], 'me': null} : null),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reytingni yuklab bo\'lmadi'), findsOneWidget);

    online = true;
    await tester.tap(find.text('Qayta urinish'));
    await tester.pumpAndSettle();
    expect(find.text('Aziz'), findsOneWidget);
  });

  test('inbox parses the three kinds, including land taken', () {
    final land = InboxItem.fromJson({'id': '1', 'kind': 'landLost', 'by': 'Ali', 'cells': 7});
    expect(land.kind, InboxKind.landLost);
    expect(land.cells, 7);
    expect(land.attacked, isFalse);
    expect(InboxItem.fromJson({'id': '2', 'kind': 'attacked', 'by': 'B'}).attacked, isTrue);
    expect(InboxItem.fromJson({'id': '3', 'kind': 'defended', 'by': 'C'}).kind, InboxKind.defended);
  });

  testWidgets('the inbox card for taken land tells who took how many cells', (tester) async {
    final g = GameState();
    g.inbox = [InboxItem(id: '1', kind: InboxKind.landLost, by: 'Ali', defenseLost: 0, soldiersLost: 0, cells: 7)];
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: g),
          ChangeNotifierProvider(create: (_) => AppLang('uz')),
        ],
        child: const MaterialApp(home: InboxScreen()),
      ),
    );
    // The screen marks messages read (and clears them) right after its first frame, so look at that frame.
    expect(find.text('Hududingiz egallandi'), findsOneWidget);
    expect(find.textContaining('Ali sizning 7 ta katagingizni egalladi'), findsOneWidget);
  });
}
