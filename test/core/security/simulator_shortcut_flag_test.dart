import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/ios_simulator_keychain.dart';

// YENİ-52: iOS simülatör kısayolu iki yolda da tek bayrağa
// (`disableDevFallbackForTesting`) bağlıdır. Bayrak true iken kapı (override)
// true dönse bile iki yol da dev anahtarını DÖNMEZ, gerçek depolamaya gider.
class _MemStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> data = {};
  int touched = 0;
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    touched++;
    return data[key];
  }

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
    touched++;
    data[key] = value!;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const devKey = 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=';

  late List<String> calls;
  late Map<String, String> store;

  setUp(() {
    resetIosSimulatorKeychainCache();
    iosSimulatorKeychainOverride = true;
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    calls = [];
    store = {};
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      final args = Map<Object?, Object?>.from(call.arguments as Map);
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return store[key];
        case 'write':
          store[key!] = args['value'] as String;
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    resetIosSimulatorKeychainCache();
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
  });

  test('EncryptionKeyManager: bayrak true + kapı true -> dev anahtarı YOK, '
      'gerçek depolama kullanılır', () async {
    final st = _MemStorage();
    EncryptionKeyManager.setStorage(st);
    final k = await EncryptionKeyManager.getOrGenerateKey();
    expect(k, isNot(devKey));
    expect(st.touched, greaterThan(0));
    expect(st.data, isNotEmpty);
  });

  test('HiveEncryptionService: bayrak true + kapı true -> dev anahtarı YOK, '
      'gerçek depolama kullanılır', () async {
    await HiveEncryptionService.getEncryptionCipher();
    expect(calls, contains('read'));
    expect(calls, contains('write'));
    expect(store['lifeos_hive_encryption_key'], isNotNull);
  });
}
