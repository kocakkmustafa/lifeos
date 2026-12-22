// LIFE-P0-06 PR-C: yanlış SQLCipher anahtarı ile boot.
//
// Sabitlenen davranış: anahtar uyuşmazlığı veriyi SİLMEZ. Boot
// `failedCipherMismatch` bildirir, dosya diskte aynen kalır, hiçbir kod yolu
// kendiliğinden wipe başlatmaz (wipe yalnız recovery ekranındaki açık kullanıcı
// onayıyla `SecureWipeService.wipeAllData` çağrısıdır). Doğru anahtarla yeniden
// açılınca veri sağlam gelir. Anahtarlar test için uydurulmuştur.
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/integrity/db_open_guard.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/recovery_orchestrator.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  @override
  Future<String?> getApplicationDocumentsPath() async => root.path;
  @override
  Future<String?> getTemporaryPath() async => root.path;
}

// base64url alfabesi (sqlcipher_key_escape doğrulaması); gerçek anahtar değil.
const _rightKey = 'test-right-key-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
const _wrongKey = 'test-wrong-key-BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=';

AppDatabase _open(File file, String key) => AppDatabase.forTesting(
  NativeDatabase(
    file,
    // db_factory ile aynı üç şifre PRAGMA'sı, aynı sırada (WAL/foreign_keys yok).
    setup: (db) {
      db.execute("PRAGMA cipher = 'sqlcipher'");
      db.execute('PRAGMA legacy = 4');
      db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
    },
  ),
);

String _digest(File f) => sha256.convert(f.readAsBytesSync()).toString();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late File dbFile;
  late PathProviderPlatform previousPaths;
  final opened = <AppDatabase>[];

  AppDatabase track(AppDatabase db) {
    opened.add(db);
    return db;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    fixture = await Directory.systemTemp.createTemp('lifeos_wrong_key_');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(fixture);
    dbFile = File(p.join(fixture.path, 'lifeos_encrypted.sqlite'));
    opened.clear();
    EncryptionKeyManager.disableDevFallbackForTesting = true;

    // Doğru anahtarla gerçek şifreli dosya + bir satır veri.
    final seed = _open(dbFile, _rightKey);
    await seed
        .into(seed.appSettings)
        .insert(
          AppSettingsCompanion.insert(
            themeMode: const Value('dark'),
            onboardingCompleted: const Value(true),
          ),
        );
    await seed.close();
  });

  tearDown(() async {
    for (final db in opened) {
      try {
        await db.close();
      } catch (_) {}
    }
    PathProviderPlatform.instance = previousPaths;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    await fixture.delete(recursive: true);
  });

  test(
    'ön koşul: dosya gerçekten şifreli, yanlış anahtar gerçekten reddediliyor',
    () async {
      final header = Uint8List.fromList(
        dbFile.readAsBytesSync().sublist(0, 16),
      );
      expect(
        String.fromCharCodes(header),
        isNot(startsWith('SQLite format 3')),
      );

      final wrong = track(_open(dbFile, _wrongKey));
      await expectLater(
        wrong.customSelect('SELECT 1').getSingle(),
        throwsA(
          predicate(
            (e) => e.toString().toLowerCase().contains('not a database'),
          ),
        ),
      );

      final plain = track(AppDatabase.forTesting(NativeDatabase(dbFile)));
      await expectLater(
        plain.customSelect('SELECT 1').getSingle(),
        throwsA(anything),
      );
    },
  );

  test('yanlış anahtarla boot: failedCipherMismatch, dosya diskte aynen kalır, '
      'wipe tetiklenmez', () async {
    final sizeBefore = dbFile.lengthSync();
    final digestBefore = _digest(dbFile);
    final filesBefore = fixture
        .listSync()
        .map((e) => p.basename(e.path))
        .toSet();

    final status = await DatabaseBootManager.bootstrap(
      track(_open(dbFile, _wrongKey)),
    );

    expect(status, DbBootStatus.failedCipherMismatch);
    expect(DatabaseBootManager.status, DbBootStatus.failedCipherMismatch);
    expect(
      DatabaseBootManager.lastError.toString().toLowerCase(),
      contains('not a database'),
    );

    expect(dbFile.existsSync(), isTrue);
    expect(dbFile.lengthSync(), sizeBefore);
    expect(_digest(dbFile), digestBefore);
    final filesAfter = fixture
        .listSync()
        .map((e) => p.basename(e.path))
        .toSet();
    expect(
      filesAfter.containsAll(filesBefore),
      isTrue,
      reason: 'boot hiçbir dosyayı silmemeli: $filesBefore -> $filesAfter',
    );

    // Wipe işaretçisi kurulmadı; kurulsaydı checkAndResumeWipe silerdi.
    expect(await FailureJournal.getWipeState(), isNull);
    // Dosya, wipe'ın silecekleri listesindedir; yani korunan şey gerçekten hedef.
    expect(DatabaseFileWipe.fileNames, contains('lifeos_encrypted.sqlite'));
  });

  test('DbOpenGuard yolu da aynı: hata kaydedilir ama wipe durumu kurulmaz, '
      'dosya kalır', () async {
    final digestBefore = _digest(dbFile);

    final status = await DbOpenGuard.open(track(_open(dbFile, _wrongKey)));

    expect(status, DbBootStatus.failedCipherMismatch);
    expect(await FailureJournal.getRetryCount(), 1);
    expect(await FailureJournal.getWipeState(), isNull);
    expect(dbFile.existsSync(), isTrue);
    expect(_digest(dbFile), digestBefore);
  });

  test('tekrarlanan yanlış anahtar denemeleri otomatik silme üretmez ve gerçek '
      'nedeni örtmez', () async {
    final digestBefore = _digest(dbFile);
    // L2-013: üç hatadan sonra kilit yok; her deneme gerçekten dener.
    for (var i = 1; i <= 5; i++) {
      expect(
        await DbOpenGuard.open(track(_open(dbFile, _wrongKey))),
        DbBootStatus.failedCipherMismatch,
        reason: '$i. deneme',
      );
    }
    expect(await FailureJournal.getRetryCount(), 5);
    expect(await FailureJournal.getWipeState(), isNull);
    expect(dbFile.existsSync(), isTrue);
    expect(_digest(dbFile), digestBefore);
  });

  test(
    'bilgi amaçlı: öneri sınıfı wipe değil (üretimde çağrılmaz, kanıt değil)',
    () async {
      await DatabaseBootManager.bootstrap(track(_open(dbFile, _wrongKey)));
      expect(
        RecoveryOrchestrator.getRecommendedOption(
          DatabaseBootManager.lastError,
        ),
        isNot(RecoveryOption.wipe),
      );
    },
  );

  test(
    'yanlış anahtardan sonra doğru anahtarla açınca veri sağlam gelir',
    () async {
      await DatabaseBootManager.bootstrap(track(_open(dbFile, _wrongKey)));

      final good = track(_open(dbFile, _rightKey));
      expect(await DatabaseBootManager.bootstrap(good), DbBootStatus.success);
      final rows = await good.select(good.appSettings).get();
      expect(rows, hasLength(1));
      expect(rows.single.themeMode, 'dark');
      expect(rows.single.onboardingCompleted, isTrue);
    },
  );

  test('üretim yolu: createAppDatabase + yanlış anahtar -> gerçek durum, dosya '
      'silinmez, wipe kurulmaz', () async {
    // Üretim, anahtarı EncryptionKeyManager'dan alır. LIFE-142 sonrası boş depo
    // "anahtar kayıp" demektir (yanlış anahtar değil); gerçek yanlış anahtar
    // için depoya etkin kimlik + _rightKey'den FARKLI bir anahtar gövdesi
    // yazılır. Dev anahtarı kısayolu kapalı: macOS ana makinede de Linux CI ile
    // aynı yol koşar.
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_db_active_key_id': 'v1',
      'lifeos_db_key_v1': _wrongKey,
    });
    DbInstanceGuard.reset();
    final digestBefore = _digest(dbFile);
    final sizeBefore = dbFile.lengthSync();

    final prod = track(AppDatabase());
    final status = await DatabaseBootManager.bootstrap(prod);
    final err = DatabaseBootManager.lastError;

    // Üretim yolunda yanlış anahtar: FinanceRollbackPoint okuma aşamasında
    // özgün SqliteException('file is not a database') korunur; açılış
    // fail-closed kalır ama gerçek neden (anahtar uyuşmazlığı) sınıflanır.
    expect(err, isA<SqliteException>());
    expect(status, DbBootStatus.failedCipherMismatch);
    expect(
      RecoveryOrchestrator.getInstruction(err),
      startsWith('An unknown error occurred'),
      reason:
          'RecoveryOrchestrator metni değişmedi (kapsam dışı): wipe önerisi '
          'yalnız doğrulanmış anahtar kalıplarında verilir',
    );

    expect(dbFile.existsSync(), isTrue);
    expect(dbFile.lengthSync(), sizeBefore);
    expect(_digest(dbFile), digestBefore);
    expect(await FailureJournal.getWipeState(), isNull);
    expect(
      File(p.join(fixture.path, FinanceRollbackPoint.fileName)).existsSync(),
      isFalse,
    );
  });

  test('üretim yolu (LIFE-142): şifreli veri var + anahtar hiç kaydedilmemiş '
      '-> LocalDataKeyMissingException, dosya değişmez, anahtar yazılmaz, '
      'wipe önerilmez', () async {
    FlutterSecureStorage.setMockInitialValues({});
    DbInstanceGuard.reset();
    final digestBefore = _digest(dbFile);
    final sizeBefore = dbFile.lengthSync();

    final prod = track(AppDatabase());
    await DatabaseBootManager.bootstrap(prod);
    final err = DatabaseBootManager.lastError;

    expect(err, isA<LocalDataKeyMissingException>());
    expect(
      RecoveryOrchestrator.getRecommendedOption(err),
      isNot(RecoveryOption.wipe),
    );
    expect(dbFile.existsSync(), isTrue);
    expect(dbFile.lengthSync(), sizeBefore);
    expect(_digest(dbFile), digestBefore);
    expect(
      await const FlutterSecureStorage().readAll(),
      isEmpty,
      reason: 'yeni anahtar depoya yazılmamalı',
    );
    expect(await FailureJournal.getWipeState(), isNull);
  });
}
