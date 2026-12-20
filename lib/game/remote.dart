import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../l10n/app_lang.dart';

/// Talks to the game server (server/ on Vercel). The phone keeps a private
/// key it got when the player registered; every request carries it.
class Remote {
  Remote._(this._prefs, this._vault);

  static const _credKey = 'qadam_qala_credentials_v1';
  final SharedPreferences _prefs;

  /// Keychain (iOS) / Keystore-backed storage (Android) for the private key.
  final FlutterSecureStorage _vault;
  String? _uid;
  String? _secret;

  static Future<Remote> connect({FlutterSecureStorage? vault}) async {
    final r = Remote._(
      await SharedPreferences.getInstance(),
      vault ?? const FlutterSecureStorage(),
    );
    await r._loadCredentials();
    return r;
  }

  /// Reads the key from secure storage. A key left in plain SharedPreferences by
  /// an older app version is moved over once and then deleted.
  Future<void> _loadCredentials() async {
    String? raw;
    try {
      raw = await _vault.read(key: _credKey);
    } catch (_) {
      // Unreadable vault (e.g. Android keystore reset after a restore): treat as
      // signed out so the player can simply log in again.
      raw = null;
    }
    final legacy = _prefs.getString(_credKey);
    if (raw == null && legacy != null) {
      raw = legacy;
      try {
        await _vault.write(key: _credKey, value: legacy);
      } catch (_) {
        return _apply(raw); // keep working this session; retry migration next launch
      }
    }
    if (legacy != null) await _prefs.remove(_credKey);
    _apply(raw);
  }

  void _apply(String? raw) {
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _uid = j['uid'] as String?;
      _secret = j['secret'] as String?;
    } on FormatException {
      _uid = null;
      _secret = null;
    }
  }

  Future<void> _saveCredentials() =>
      _vault.write(key: _credKey, value: jsonEncode({'uid': _uid, 'secret': _secret}));

  bool get hasAccount => _uid != null && _secret != null;
  String? get uid => _uid;

  /// Creates the account on the server and remembers its key on this phone.
  Future<Map<String, dynamic>> register(String name, {String? password, String? referralCode}) async {
    final res = await _post(
      'register',
      {
        'name': name,
        if (password != null && password.isNotEmpty) 'password': password,
        if (referralCode != null && referralCode.isNotEmpty) 'referralCode': referralCode,
      },
      auth: false,
    );
    _uid = res['uid'] as String;
    _secret = res['secret'] as String;
    await _saveCredentials();
    return res;
  }

  Future<Map<String, dynamic>> login(String name, String password) async {
    final res = await _post('login', {'name': name, 'password': password}, auth: false);
    _uid = res['uid'] as String;
    _secret = res['secret'] as String;
    await _saveCredentials();
    return res;
  }

  Future<Map<String, dynamic>> call(String action, [Map<String, dynamic>? data, Duration? timeout]) =>
      _post(action, data ?? const {}, auth: true, timeout: timeout);

  Future<void> saveFcmToken(String token) async {
    try {
      await call('saveFcmToken', {'token': token});
    } catch (_) {}
  }

  Future<void> forget() async {
    _uid = null;
    _secret = null;
    try {
      await _vault.delete(key: _credKey);
    } catch (_) {}
    await _prefs.remove(_credKey);
  }

  Future<Map<String, dynamic>> _post(String action, Map<String, dynamic> data,
      {required bool auth, Duration? timeout}) async {
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('$kServerUrl/api/$action'),
            headers: {
              'Content-Type': 'application/json',
              'X-Lang': AppLang.current,
              if (auth && hasAccount) 'Authorization': 'Bearer $_uid.$_secret',
            },
            body: jsonEncode(data),
          )
          .timeout(timeout ?? const Duration(seconds: 20));
    } catch (_) {
      throw RemoteError(AppLang.now('err.offline'));
    }
    Map<String, dynamic> body;
    try {
      body = Map<String, dynamic>.from(jsonDecode(res.body) as Map);
    } catch (_) {
      throw RemoteError(AppLang.now('err.serverCode', {'code': res.statusCode}));
    }
    // Faqat tizimga kirgan so'rov rad etilsa seansni o'chiramiz; noto'g'ri parol bilan
    // kirishga urinish saqlangan seansni buzmasligi kerak.
    if (auth && res.statusCode == 401) {
      await forget();
    }
    if (res.statusCode != 200) {
      final serverMessage = body['error'];
      throw RemoteError(serverMessage is String ? serverMessage : AppLang.now('err.server'));
    }
    return body;
  }
}

class RemoteError implements Exception {
  const RemoteError(this.message);

  final String message;

  @override
  String toString() => message;
}
