import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'strings.dart';

/// The app language (uz / ru / en). Picks the phone's language the first time,
/// then remembers the player's choice. Same behaviour on iOS and Android.
class AppLang extends ChangeNotifier {
  AppLang([this.code = 'uz', this._prefs]) {
    current = code;
  }

  /// Language the app is showing right now; sent to the server as X-Lang.
  static String current = 'uz';

  static const _prefsKey = 'app_lang';

  String code;
  final SharedPreferences? _prefs;

  static Future<AppLang> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      return AppLang(
        saved != null && supportedLangs.contains(saved)
            ? saved
            : deviceDefault(),
        prefs,
      );
    } catch (_) {
      return AppLang(deviceDefault());
    }
  }

  static String deviceDefault() {
    final lang = PlatformDispatcher.instance.locale.languageCode;
    return supportedLangs.contains(lang) ? lang : 'uz';
  }

  Future<void> set(String lang) async {
    if (!supportedLangs.contains(lang) || lang == code) return;
    code = lang;
    current = lang;
    notifyListeners();
    await _prefs?.setString(_prefsKey, lang);
  }

  /// Text in the language currently shown, for code that has no BuildContext.
  static String now(String key, [Map<String, Object?> args = const {}]) {
    final entry = strings[key];
    var text = entry?[current] ?? entry?['uz'] ?? key;
    args.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
    return text;
  }

  /// Text for [key] with `{placeholders}` replaced. Falls back to Uzbek, then the key.
  String t(String key, [Map<String, Object?> args = const {}]) {
    final entry = strings[key];
    var text = entry?[code] ?? entry?['uz'] ?? key;
    args.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
    return text;
  }

  List<String> list(String key) => t(key).split('|');
}

extension AppLangContext on BuildContext {
  /// Translated text; rebuilds the widget when the language changes.
  String t(String key, [Map<String, Object?> args = const {}]) =>
      watch<AppLang>().t(key, args);

  List<String> tList(String key) => watch<AppLang>().list(key);

  /// Same as [t] but without listening: use it in callbacks (onPressed, after await).
  String tr(String key, [Map<String, Object?> args = const {}]) =>
      read<AppLang>().t(key, args);
}
