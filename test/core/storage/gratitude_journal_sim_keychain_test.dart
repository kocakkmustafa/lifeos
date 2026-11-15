import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/security/ios_simulator_keychain.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keychain that always reports the unsigned-simulator status (-34018) and
/// records whether anything was ever written to it.
class _Keychain34018 extends Fake implements FlutterSecureStorage {
  int writes = 0;

  Never _fail() => throw PlatformException(
    code: 'Unexpected security result code',
    message: 'Code: -34018',
  );

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    writes++;
    _fail();
  }
}

void main() {
  late _Keychain34018 keychain;
  late GratitudeJournalStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    resetIosSimulatorKeychainCache();
    GratitudeJournalStore.resetSimMemory();
    keychain = _Keychain34018();
    store = GratitudeJournalStore(secure: keychain);
  });
  tearDown(resetIosSimulatorKeychainCache);

  test('kapı true: yazma/okuma bellekte, keychain çağrılmaz', () async {
    iosSimulatorKeychainUnavailableOverrideForTest(true);
    await store.writeDay('2026-11-14', [' a ', 'b', 'c']);
    expect(await store.readDay('2026-11-14'), ['a', 'b', 'c']);
    expect(await store.readDay('2026-11-15'), ['', '', '']);
    expect(keychain.writes, 0);
  });

  test('kapı true: deleteAll belleği boşaltır', () async {
    iosSimulatorKeychainUnavailableOverrideForTest(true);
    await store.writeDay('2026-11-14', ['a', 'b', 'c']);
    await BackupLifecycle.wipe(() => store.deleteAll());
    expect(await store.readDay('2026-11-14'), ['', '', '']);
  });

  test('kapı false: -34018 düşmez, yukarı fırlar', () async {
    iosSimulatorKeychainUnavailableOverrideForTest(false);
    await expectLater(
      store.readDay('2026-11-14'),
      throwsA(isA<PlatformException>()),
    );
    await expectLater(
      store.writeDay('2026-11-14', ['a', 'b', 'c']),
      throwsA(isA<PlatformException>()),
    );
    expect(keychain.writes, 1);
  });

  test('gerçek kapı test ana makinesinde (iOS değil) kapalı', () async {
    // Override yok: Platform.isIOS false -> düşüş devreye girmez.
    await expectLater(
      store.readDay('2026-11-14'),
      throwsA(isA<PlatformException>()),
    );
  });
}

void iosSimulatorKeychainUnavailableOverrideForTest(bool v) =>
    iosSimulatorKeychainOverride = v;
