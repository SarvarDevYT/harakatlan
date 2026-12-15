import 'package:flutter_test/flutter_test.dart';
import 'package:harakatlan/l10n/app_lang.dart';
import 'package:harakatlan/l10n/strings.dart';

Set<String> placeholders(String s) =>
    RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m.group(1)!).toSet();

void main() {
  test('every key is translated into every language', () {
    for (final e in strings.entries) {
      for (final lang in supportedLangs) {
        expect(
          e.value[lang]?.trim().isNotEmpty,
          true,
          reason: '${e.key} missing "$lang"',
        );
      }
    }
  });

  test('translations keep the same {placeholders} as Uzbek', () {
    for (final e in strings.entries) {
      for (final lang in supportedLangs) {
        expect(
          placeholders(e.value[lang]!),
          placeholders(e.value['uz']!),
          reason: '${e.key} ($lang)',
        );
      }
    }
  });

  test('calendar lists have the same length in every language', () {
    for (final key in ['cal.weekdays', 'cal.weekdaysShort', 'cal.months']) {
      final lengths = supportedLangs
          .map((l) => strings[key]![l]!.split('|').length)
          .toSet();
      expect(lengths.length, 1, reason: key);
    }
    expect(strings['cal.weekdays']!['uz']!.split('|').length, 7);
    expect(strings['cal.months']!['uz']!.split('|').length, 12);
  });

  test('t() fills placeholders and falls back safely', () {
    final l = AppLang('en');
    expect(l.t('home.hello', {'name': 'Ali'}), 'Hi, Ali');
    expect(l.t('no.such.key'), 'no.such.key');
    expect(AppLang('ru').t('nav.map'), 'Карта');
  });
}
