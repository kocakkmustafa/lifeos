import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/hive_key_cross_guard.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

// LIFE-228 · Hive anahtarı çapraz koruması (C1-C5). Dayanak: LIFE-229/228
// tasarım ve test planı §3. Koşul İKİLİ: DB dosyası dolu VE DB anahtar kimliği
// yok. En ağır risk temiz kurulumda yanlış pozitiftir (C1, üç sıralama).
class _Paths extends PathProviderPlatform {
  _Paths(this.documents, this.cache, this.support);
  final Directory documents;
  final Directory cache;
  final Directory support;
  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
  @override
  Future<String?> getApplicationSupportPath() async => support.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory root;
  late Directory documents;
  late Directory support;
  late PathProviderPlatform previous;
  late Map<String, String> secure;
  late List<String> writes;

  void resetProcessState() {
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
  }

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    resetProcessState();
    root = Directory.systemTemp.createTempSync('lifeos_hive_cross_');
    documents = Directory('${root.path}/documents')..createSync();
    support = Directory('${root.path}/support')..createSync();
    final cache = Directory('${root.path}/cache')..createSync();
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(documents, cache, support);
    secure = {};
    writes = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = Map<Object?, Object?>.from(
        (call.arguments as Map?) ?? const {},
      );
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return secure[key];
        case 'write':
          writes.add(key!);
          secure[key] = args['value'] as String;
          return null;
        case 'delete':
          secure.remove(key);
          return null;
        case 'readAll':
          return Map.of(secure);
        default:
          return null;
      }
    });
  });

  tearDown(() async {
    await Hive.close();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    HiveKeyCrossGuard.debugLengthSync = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    resetProcessState();
    HiveEncryptionService.disableDevFallbackForTesting = false;
    root.deleteSync(recursive: true);
  });

  Future<void> openMainDb() async {
    final registration = DbInstanceRegistration();
    final db = AppDatabase.forTesting(
      createAppDatabase(registration: registration),
    );
    expect(await DatabaseBootManager.bootstrap(db), DbBootStatus.success);
    await db.close();
    registration.dispose();
  }

  Future<void> openBrain() async {
    final brain = await openEncryptedBrainDatabase();
    expect(brain.mode, BrainStorageMode.encrypted);
    await brain.db.close();
  }

  Future<void> finish() async {
    await HiveService.closeForTransfer();
    resetProcessState();
  }

  Future<void> brainThenHive() async {
    await openBrain();
    await HiveService.init();
    await openMainDb();
    await finish();
  }

  Map<String, List<int>> dbBytes() => {
    for (final n in HiveKeyCrossGuard.dbFileNames)
      n: File(p.join(documents.path, n)).readAsBytesSync(),
  };

  group('C1 temiz kurulumda yanlış pozitif yok (üç sıralama)', () {
    test('brain → Hive → ana DB', () async {
      await brainThenHive();
      expect(secure['lifeos_hive_encryption_key'], isNotNull);
    });

    test('Hive → brain → ana DB', () async {
      await HiveService.init();
      await openBrain();
      await openMainDb();
      await finish();
      expect(secure['lifeos_hive_encryption_key'], isNotNull);
    });

    test('DB anahtarı yazıldı ama DB dosyaları 0 bayt', () async {
      secure['lifeos_db_key_v1'] =
          'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=';
      secure['lifeos_db_active_key_id'] = 'v1';
      File(p.join(documents.path, 'brain.sqlite')).writeAsBytesSync([]);
      File(
        p.join(documents.path, 'lifeos_encrypted.sqlite'),
      ).writeAsBytesSync([]);
      await HiveService.init();
      expect(secure['lifeos_hive_encryption_key'], isNotNull);
      await finish();
    });
  });

  test('C2 anahtar kaybı: DB dolu + anahtar deposu boş → Hive anahtarı '
      'ÜRETİLMEZ, dosyalar aynen', () async {
    await brainThenHive();
    final before = dbBytes();
    secure.clear();
    writes.clear();

    await expectLater(
      HiveService.init(),
      throwsA(isA<LocalDataKeyMissingException>()),
    );

    expect(writes.where((k) => k.startsWith('lifeos_hive_')), isEmpty);
    expect(secure, isEmpty);
    expect(dbBytes(), before);
  });

  test(
    'C3 yalnız Hive anahtarı kayıp (DB anahtarı var) → üretim serbest',
    () async {
      await brainThenHive();
      secure.remove('lifeos_hive_encryption_key');
      writes.clear();

      await HiveService.init();

      expect(writes, ['lifeos_hive_encryption_key']);
      await finish();
    },
  );

  test('C4 silme tamamlandı (dosyalar + anahtarlar yok) → sonra üretim '
      'serbest', () async {
    await brainThenHive();
    for (final n in HiveKeyCrossGuard.dbFileNames) {
      File(p.join(documents.path, n)).deleteSync();
    }
    for (final f in support.listSync().whereType<File>()) {
      if (f.path.endsWith('.hive')) f.deleteSync();
    }
    secure.clear();

    await brainThenHive();
    expect(secure['lifeos_hive_encryption_key'], isNotNull);
  });

  test('C5 dosya denetimi FileSystemException → fail-closed', () async {
    await brainThenHive();
    secure.clear();
    HiveKeyCrossGuard.debugLengthSync = (_) =>
        throw const FileSystemException('denetlenemedi');

    expect(
      await HiveKeyCrossGuard.dbDataPresentWithoutKey(documents.path),
      isTrue,
    );
    await expectLater(
      HiveService.init(),
      throwsA(isA<LocalDataKeyMissingException>()),
    );
  });

  group('mainDbFilled (LIFE-228 önyükleme kararı)', () {
    File mainDb() =>
        File(p.join(documents.path, HiveKeyCrossGuard.dbFileNames.first));

    test('dosya yok → false', () {
      expect(HiveKeyCrossGuard.mainDbFilled(documents.path), isFalse);
    });

    test('boş dosya → false', () {
      mainDb().writeAsBytesSync([]);
      expect(HiveKeyCrossGuard.mainDbFilled(documents.path), isFalse);
    });

    test('dolu dosya → true', () {
      mainDb().writeAsBytesSync([1, 2, 3]);
      expect(HiveKeyCrossGuard.mainDbFilled(documents.path), isTrue);
    });

    test('yalnız brain.sqlite dolu → false (ana DB sayılır)', () {
      File(p.join(documents.path, 'brain.sqlite')).writeAsBytesSync([1]);
      expect(HiveKeyCrossGuard.mainDbFilled(documents.path), isFalse);
    });

    test('FileSystemException → false (hata yukarı taşınsın)', () {
      mainDb().writeAsBytesSync([1]);
      HiveKeyCrossGuard.debugLengthSync = (_) =>
          throw const FileSystemException('denetlenemedi');
      expect(HiveKeyCrossGuard.mainDbFilled(documents.path), isFalse);
    });
  });

  group('BootPreparation.run · Hive anahtarı yok (LIFE-228)', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<BootPreparationResult> runBoot() => BootPreparation.run(
      transferGate: () async => TransferGateOutcome.proceed,
      onTransferGateProceed: () {},
      isMounted: () => true,
      hydrateAppearance: () => false,
      hydrateLocale: () => false,
    );

    // Hive kutularında şifreli veri var sayılsın (işaret kutusu + dolu kutu).
    void plantEncryptedHiveData() {
      File(
        p.join(support.path, 'hive_encryption_migration.hive'),
      ).writeAsBytesSync([1]);
      File(p.join(support.path, 'lifeos.hive')).writeAsBytesSync([1, 2, 3]);
    }

    test('(b) Hive şifreli veri VAR + anahtar yok → hata yükselir', () async {
      await brainThenHive();
      secure.clear();
      writes.clear();
      plantEncryptedHiveData();

      await expectLater(
        runBoot(),
        throwsA(isA<LocalDataKeyMissingException>()),
      );
      expect(writes.where((k) => k.startsWith('lifeos_hive_')), isEmpty);
    });

    test('(c) Hive verisi yok + ana DB boş (yalnız brain dolu) → hata '
        'yükselir', () async {
      await brainThenHive();
      File(
        p.join(documents.path, HiveKeyCrossGuard.dbFileNames.first),
      ).writeAsBytesSync([]);
      secure.clear();
      writes.clear();

      await expectLater(
        runBoot(),
        throwsA(isA<LocalDataKeyMissingException>()),
      );
      expect(writes.where((k) => k.startsWith('lifeos_hive_')), isEmpty);
    });

    test('(c) Hive verisi yok + ana DB dosyası yok → hata yükselir', () async {
      await brainThenHive();
      File(
        p.join(documents.path, HiveKeyCrossGuard.dbFileNames.first),
      ).deleteSync();
      secure.clear();
      writes.clear();

      await expectLater(
        runBoot(),
        throwsA(isA<LocalDataKeyMissingException>()),
      );
    });

    test('(d) Hive verisi yok + ana DB dolu + anahtar yok → completed, '
        'Hive anahtarı ÜRETİLMEZ', () async {
      await brainThenHive();
      final before = dbBytes();
      secure.clear();
      writes.clear();

      final result = await runBoot();

      expect(result.status, BootPreparationStatus.completed);
      expect(writes.where((k) => k.startsWith('lifeos_hive_')), isEmpty);
      expect(secure.containsKey('lifeos_hive_encryption_key'), isFalse);
      expect(dbBytes(), before);
    });
  });
}
