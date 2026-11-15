import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/ios_simulator_keychain.dart';

class _FakeStorage extends Fake implements FlutterSecureStorage {}

final _e34018 = PlatformException(
  code: 'Unexpected security result code',
  message: 'Code: -34018',
);

void main() {
  late FlutterSecureStorage s;
  setUp(() {
    s = _FakeStorage();
    resetIosSimulatorKeychainCache();
  });

  Future<bool> run({
    bool debug = true,
    bool ios = true,
    bool sim = true,
    Future<void> Function()? probe,
  }) => iosSimulatorKeychainUnavailable(
    s,
    isDebug: debug,
    isIos: ios,
    isSimulator: sim,
    probe: probe ?? () async => throw _e34018,
  );

  group('kapı matrisi', () {
    test(
      'release -> false',
      () async => expect(await run(debug: false), isFalse),
    );
    test(
      'Android -> false',
      () async => expect(await run(ios: false), isFalse),
    );
    test(
      'gerçek iOS cihaz -> false',
      () async => expect(await run(sim: false), isFalse),
    );
    test(
      'simülatör+debug+-34018 -> true',
      () async => expect(await run(), isTrue),
    );
    test('simülatör+başka hata -> false', () async {
      expect(
        await run(
          probe: () async => throw PlatformException(
            code: 'x',
            message: 'entitlement BadPadding',
          ),
        ),
        isFalse,
      );
    });
    test('probe başarılı -> false', () async {
      expect(await run(probe: () async {}), isFalse);
    });
    test('önbellek storage başına', () async {
      expect(await run(), isTrue);
      final other = _FakeStorage();
      expect(
        await iosSimulatorKeychainUnavailable(
          other,
          isDebug: true,
          isIos: true,
          isSimulator: true,
          probe: () async {},
        ),
        isFalse,
      );
    });
  });

  test('simülatör süreci tespiti', () {
    expect(
      isIosSimulatorProcess(
        resolvedExecutable: '/x/CoreSimulator/Devices/A/Runner',
        environment: {},
      ),
      isTrue,
    );
    expect(
      isIosSimulatorProcess(
        resolvedExecutable: '/var/containers/Bundle/Runner',
        environment: {},
      ),
      isFalse,
    );
    expect(
      isIosSimulatorProcess(
        resolvedExecutable: '/a',
        environment: {'SIMULATOR_DEVICE_NAME': 'x'},
      ),
      isTrue,
    );
  });

  test(
    'EncryptionKeyManager bağlantısı: kapı true -> dev anahtarı, storage dokunulmaz',
    () async {
      iosSimulatorKeychainOverride = true;
      final st = _ThrowingStorage();
      EncryptionKeyManager.setStorage(st);
      final k = await EncryptionKeyManager.getOrGenerateKey();
      expect(k, 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=');
      expect(st.touched, isFalse);
    },
  );

  test('HiveEncryptionService bağlantısı: kapı true -> cipher döner', () async {
    iosSimulatorKeychainOverride = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    final c = await HiveEncryptionService.getEncryptionCipher();
    expect(c, isNotNull);
    HiveEncryptionService.forgetCachedCipherAfterErasure();
  });
}

class _ThrowingStorage extends Fake implements FlutterSecureStorage {
  bool touched = false;
  @override
  dynamic noSuchMethod(Invocation invocation) {
    touched = true;
    throw _e34018;
  }
}
