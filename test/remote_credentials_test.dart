import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:harakatlan/game/remote.dart';

const _key = 'qadam_qala_credentials_v1';
const _creds = '{"uid":"u1","secret":"s1"}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('moves a key from SharedPreferences into secure storage once', () async {
    SharedPreferences.setMockInitialValues({_key: _creds});
    FlutterSecureStorage.setMockInitialValues({});

    final remote = await Remote.connect();

    expect(remote.hasAccount, isTrue);
    expect(remote.uid, 'u1');
    expect(await const FlutterSecureStorage().read(key: _key), _creds);
    expect((await SharedPreferences.getInstance()).getString(_key), isNull);
  });

  test('reads the key from secure storage on later launches', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({_key: _creds});

    final remote = await Remote.connect();

    expect(remote.hasAccount, isTrue);
    expect(remote.uid, 'u1');
  });

  test('starts signed out when nothing is stored', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});

    final remote = await Remote.connect();

    expect(remote.hasAccount, isFalse);
  });

  test('ignores a corrupted stored key instead of crashing', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({_key: 'not json'});

    final remote = await Remote.connect();

    expect(remote.hasAccount, isFalse);
  });

  test('forget clears both stores', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({_key: _creds});
    final remote = await Remote.connect();

    await remote.forget();

    expect(remote.hasAccount, isFalse);
    expect(await const FlutterSecureStorage().read(key: _key), isNull);
  });
}
