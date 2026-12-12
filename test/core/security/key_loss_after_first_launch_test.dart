import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';

// LIFE-227 · "Android'de silinen anahtar dosyası yeniden oluştu" (H1 P5-9).
//
// Soru: anahtar deposu boşken (dosya silindi) açılış YENİ anahtar üretiyor mu?
// Cevap koddan ve bu testlerden: DB anahtarı (SQLCipher) şifreli DB dosyası
// diskte doluyken ÜRETİLMEZ; Hive anahtarı ise yalnız diskte DOLU şifreli Hive
// kutusu YOKKEN üretilir (taze çalışma alanında bütün hassas kutular 0 bayttır).
// Gerçek açılış kodu gerçek dizinlerle, güvenli depo kanal taklidiyle koşar.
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
    root = Directory.systemTemp.createTempSync('lifeos_key_loss_');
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
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    resetProcessState();
    HiveEncryptionService.disableDevFallbackForTesting = false;
    root.deleteSync(recursive: true);
  });

  /// Üretimdeki açılış: brain açıcı (main) → Hive → ana DB. Açıldıktan sonra
  /// her şey kapatılır; [beforeClose] açık kaynaklarla bir şey yazabilir.
  Future<void> firstLaunch({Future<void> Function()? beforeClose}) async {
    final brain = await openEncryptedBrainDatabase();
    await brain.db.close();
    await HiveService.init();
    final registration = DbInstanceRegistration();
    final db = AppDatabase.forTesting(
      createAppDatabase(registration: registration),
    );
    expect(await DatabaseBootManager.bootstrap(db), DbBootStatus.success);
    if (beforeClose != null) await beforeClose();
    await db.close();
    registration.dispose();
    await HiveService.closeForTransfer();
    resetProcessState();
  }

  Map<String, List<int>> bytesOf(Directory dir, String suffix) => {
    for (final f in dir.listSync().whereType<File>())
      if (f.path.endsWith(suffix) && f.lengthSync() > 0)
        p.basename(f.path): f.readAsBytesSync(),
  };

  test('P5-9 taklidi (taze çalışma alanı): anahtar deposu silinince DB '
      'anahtarı ÜRETİLMEZ, DB dosyası aynen kalır', () async {
    await firstLaunch();
    final dbFile = File(p.join(documents.path, 'lifeos_encrypted.sqlite'));
    final dbBefore = dbFile.readAsBytesSync();
    final brainBefore = File(
      p.join(documents.path, 'brain.sqlite'),
    ).readAsBytesSync();
    expect(secure.keys, contains('${'lifeos_db_key_'}v1'), reason: 'önkoşul');

    // Android'de FlutterSecureStorage.xml silindi: depodaki her şey gitti.
    secure.clear();
    writes.clear();

    // 1) main()'deki brain açıcı: anahtar üretmez, bellek içine düşer.
    final brain = await openEncryptedBrainDatabase();
    expect(brain.mode, BrainStorageMode.inMemoryFallback);
    await brain.db.close();

    // 2) Ana DB açılışı: LocalDataKeyMissingException, anahtar yazılmaz.
    final registration = DbInstanceRegistration();
    final db = AppDatabase.forTesting(
      createAppDatabase(registration: registration),
    );
    await expectLater(
      db.customSelect('SELECT 1').get(),
      throwsA(isA<LocalDataKeyMissingException>()),
    );
    registration.dispose();

    expect(
      writes.where((k) => k.startsWith('lifeos_db_')),
      isEmpty,
      reason: 'DB anahtarı (lifeos_db_*) yazılmamalı',
    );
    expect(secure.keys.where((k) => k.startsWith('lifeos_db_')), isEmpty);
    expect(dbFile.readAsBytesSync(), dbBefore);
    expect(
      File(p.join(documents.path, 'brain.sqlite')).readAsBytesSync(),
      brainBefore,
    );
  });

  // LIFE-228: LIFE-227 karakterizasyonu BİLEREK güncellendi. Eskiden bu durum
  // (Hive kutuları boş, DB dolu, anahtar deposu boş) yeni Hive anahtarı üretirdi;
  // artık çapraz koruma (HiveKeyCrossGuard) üretimi engeller.
  test('LIFE-228: aynı durumda (Hive kutuları boş, DB dolu, anahtar deposu '
      'boş) Hive açılışı YENİ anahtar üretmez', () async {
    await firstLaunch();
    // Önkoşul: taze çalışma alanında bütün hassas kutular 0 bayt.
    expect(HiveService.encryptedBoxDataPresent(support.path), isFalse);

    secure.clear();
    writes.clear();
    await expectLater(
      HiveService.init(),
      throwsA(isA<LocalDataKeyMissingException>()),
    );

    expect(writes, isEmpty);
    expect(secure, isEmpty);
  });

  test('Hive kutusunda kullanıcı verisi VARKEN anahtar yoksa Hive anahtarı '
      'da ÜRETİLMEZ, kutu aynen kalır', () async {
    await firstLaunch(
      beforeClose: () => HiveService.writeSecureSetting('persona', 'x'),
    );
    final boxesBefore = bytesOf(support, '.hive');
    expect(boxesBefore, contains('secure_settings.hive'));
    expect(HiveService.encryptedBoxDataPresent(support.path), isTrue);

    secure.clear();
    writes.clear();
    await expectLater(
      HiveService.init(),
      throwsA(isA<LocalDataKeyMissingException>()),
    );

    expect(writes, isEmpty);
    expect(secure, isEmpty);
    expect(bytesOf(support, '.hive'), boxesBefore);
  });
}
