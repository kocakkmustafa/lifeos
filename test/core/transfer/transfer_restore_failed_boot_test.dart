import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/integrity/db_open_guard.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

// LIFE-226 · envanter #19 · "anahtarı yitik telefon → veri tabanı AÇILAMAZ →
// hata ekranı taşıma dosyasına yönlendirir → «Yedeğim var» → geri yükleme".
//
// Soru: başarısız önyükleme sırasında yazılan şeyler (özellikle hata sayacı:
// `FailureJournal`, `secure_settings` kutusu) geri yüklemeyi "Bu telefonda zaten
// LifeOS verisi var" diye reddettirir mi? Yerel durum burada GERÇEK açılış
// koduyla üretilir (main() brain açıcısı → `BootPreparation.run` →
// `DbOpenGuard.open`); hata sayacını elle yazmayız, gerçek koruyucu yazar.
// Beklenen: geçerli taşıma dosyasıyla geri yükleme BAŞARILI, eski dosyalar
// `lifeos_yana_*` altında kenarda, hiçbiri silinmez.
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

class _Live implements TransferLiveData {
  final events = <String>[];
  @override
  Future<void> close() async => events.add('close');
  @override
  Future<void> reopen() async => events.add('reopen');
}

class _Keys implements TransferKeyStore {
  _Keys(this.map);
  final Map<String, String> map;
  @override
  Future<Map<String, String>> readTransferKeys() async => Map.of(map);
  @override
  Future<String?> read(String name) async => map[name];
  @override
  Future<void> write(String name, String value) async => map[name] = value;
  @override
  Future<void> delete(String name) async => map.remove(name);
}

const _packageDbKey = 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=';
final _packageHiveKey = Uint8List.fromList(
  List<int>.generate(32, (i) => 200 - i),
);

void _makeOldDb(File file, {int version = 22, String? sentinel}) {
  final db = sqlite3.open(file.path);
  db.execute("PRAGMA cipher = 'sqlcipher'");
  db.execute('PRAGMA legacy = 4');
  db.execute("PRAGMA key = '${escapeSqlCipherKey(_packageDbKey)}'");
  db.execute('CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT)');
  if (sentinel != null) {
    db.execute('INSERT INTO notes (body) VALUES (?)', [sentinel]);
  }
  db.execute('PRAGMA user_version = $version');
  db.close();
}

String? _readOldSentinel(File file) {
  final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
  try {
    db.execute("PRAGMA cipher = 'sqlcipher'");
    db.execute('PRAGMA legacy = 4');
    db.execute("PRAGMA key = '${escapeSqlCipherKey(_packageDbKey)}'");
    final rows = db.select('SELECT body FROM notes');
    return rows.isEmpty ? null : rows.first['body'] as String;
  } finally {
    db.close();
  }
}

bool _same(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Açılışın sonucu: hazırlık adımı fırlattı mı, veri tabanı açılışı ne dedi,
/// hata sayacı (secure_settings) o anda ne tutuyordu.
class _Boot {
  _Boot({
    required this.prepError,
    required this.dbStatus,
    required this.dbError,
    required this.journal,
  });

  /// `BootPreparation.run` fırlattıysa hata (BootScreen: `failedStorageInit`).
  final Object? prepError;

  /// `DbOpenGuard.open` sonucu; hazırlık fırlattıysa `null`.
  final DbBootStatus? dbStatus;
  final Object? dbError;

  /// `secure_settings` kutusundaki hata sayacının üç anahtarı (yalnız dolu olanlar).
  final Map<String, Object?> journal;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory root;
  late Directory documents;
  late Directory support;
  late Directory cache;
  late PathProviderPlatform previous;
  late Map<String, String> secure;
  late Uint8List code;
  late File package;
  late _Live live;
  late _Keys store;
  late List<List<String>> refusalLogged;
  final now = DateTime.utc(2026, 12, 4, 9, 0, 0);

  const journalKeys = [
    'integrity_retry_count',
    'integrity_last_failure_type',
    'integrity_last_failure_time',
  ];

  TransferRestoreService service() => TransferRestoreService(
    documentsDir: documents,
    supportDir: support,
    keyStore: store,
    live: live,
    now: () => now,
    afterKeysWritten: () {},
    refusalLog: (names) async => refusalLogged.add(names),
  );

  void resetProcessState() {
    DeviceIdService.debugResetCacheForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
  }

  /// BootScreen'in yaptığı: main() brain açıcısı → `BootPreparation.run` (aynı
  /// işlev, elle kopya değil) → `DbOpenGuard.open`. Hazırlık adımı fırlatırsa
  /// BootScreen `failedStorageInit` der ve veri tabanı açılışına HİÇ geçmez;
  /// burada da öyle. [whileOpen] yalnız açılış başarılıysa, Hive ve veri tabanı
  /// açıkken çağrılır. Sonunda taşımanın yapacağı gibi her şey kapatılır.
  Future<_Boot> boot({Future<void> Function(AppDatabase db)? whileOpen}) async {
    final brain = await openEncryptedBrainDatabase();
    await brain.db.close();
    final container = ProviderContainer();
    Object? prepError;
    DbBootStatus? status;
    Object? dbError;
    final journal = <String, Object?>{};
    try {
      BootPreparationResult? prep;
      try {
        prep = await BootPreparation.run(
          transferGate: () =>
              TransferBootGate.run(factory: () async => service()),
          onTransferGateProceed: () {},
          isMounted: () => true,
          hydrateAppearance: () => container
              .read(appearancePreferencesProvider.notifier)
              .hydrateFromStorage(),
          hydrateLocale: () => container
              .read(localePreferencesProvider.notifier)
              .hydrateFromStorage(),
        );
      } catch (e) {
        prepError = e;
      }
      if (prep != null) {
        expect(prep.status, BootPreparationStatus.completed);
        final registration = DbInstanceRegistration();
        final db = AppDatabase.forTesting(
          createAppDatabase(registration: registration),
        );
        status = await DbOpenGuard.open(db);
        dbError = DatabaseBootManager.lastError;
        for (final k in journalKeys) {
          try {
            final v = HiveService.readSecureSetting(k);
            if (v != null) journal[k] = v;
          } catch (_) {}
        }
        if (whileOpen != null && status == DbBootStatus.success) {
          await whileOpen(db);
        }
        try {
          await db.close();
        } catch (_) {}
        registration.dispose();
      }
    } finally {
      container.dispose();
    }
    try {
      await HiveService.closeForTransfer();
    } catch (_) {}
    resetProcessState();
    return _Boot(
      prepError: prepError,
      dbStatus: status,
      dbError: dbError,
      journal: journal,
    );
  }

  File mainDbFile() => File(p.join(documents.path, 'lifeos_encrypted.sqlite'));
  String mainKey() => secure['${TransferKeys.dbKeyPrefix}v1']!;

  /// Çalışan bir telefon: gerçek ilk açılış + (isteğe bağlı) kullanıcı verisi.
  /// Ana veri tabanına bir kullanıcı tablosunda tek satır, Hive'a şifreli
  /// `secure_settings`te bir ayar ve `app_meta`ya `userProfile` yazılır.
  Future<void> populatedPhone({
    bool dbUserRow = true,
    bool secureUserData = true,
    bool appMetaUserData = true,
  }) async {
    final first = await boot(
      whileOpen: (db) async {
        if (secureUserData) {
          await HiveService.writeSecureSetting('user.persona', 'x');
        }
      },
    );
    expect(first.dbStatus, DbBootStatus.success, reason: 'önkoşul');
    if (appMetaUserData) {
      Hive.init(support.path);
      final box = await Hive.openBox<dynamic>('app_meta');
      final meta = Map<String, dynamic>.from(box.get('meta') as Map);
      meta['userProfile'] = {'name': 'Ada'};
      await box.put('meta', meta);
      await box.close();
      await Hive.close();
    }
    if (dbUserRow) {
      final raw = sqlite3.open(mainDbFile().path);
      try {
        raw.execute("PRAGMA cipher = 'sqlcipher'");
        raw.execute('PRAGMA legacy = 4');
        raw.execute("PRAGMA key = '${escapeSqlCipherKey(mainKey())}'");
        final table = raw
            .select(
              "SELECT name FROM sqlite_master WHERE type='table' "
              r"AND name NOT LIKE 'sqlite\_%' ESCAPE '\' "
              "AND name != 'onboarding_states' ORDER BY name",
            )
            .map((r) => r['name'] as String)
            .first;
        raw.execute('PRAGMA foreign_keys = OFF');
        final cols = raw.select('PRAGMA table_info("$table")');
        final names = <String>[];
        final values = <Object>[];
        for (final c in cols) {
          if ((c['notnull'] as int) != 1 || c['dflt_value'] != null) continue;
          final type = (c['type'] as String).toUpperCase();
          names.add('"${c['name']}"');
          values.add(
            type.contains('INT') ||
                    type.contains('BOOL') ||
                    type.contains('DATE')
                ? 0
                : type.contains('REAL') || type.contains('DOUBLE')
                ? 0.0
                : type.contains('BLOB')
                ? Uint8List(0)
                : 'x',
          );
        }
        if (names.isEmpty) {
          raw.execute('INSERT INTO "$table" DEFAULT VALUES');
        } else {
          raw.execute(
            'INSERT INTO "$table" (${names.join(',')}) '
            'VALUES (${List.filled(names.length, '?').join(',')})',
            values,
          );
        }
        printOnFailure('kullanıcı satırı eklenen tablo: $table');
      } finally {
        raw.close();
      }
    }
    resetProcessState();
  }

  Map<String, Uint8List> snapshot(Directory dir) => {
    for (final f in dir.listSync(recursive: true).whereType<File>())
      if (!f.path.endsWith('-shm') &&
          !(f.path.endsWith('-wal') && f.lengthSync() == 0))
        p.relative(f.path, from: dir.path): f.readAsBytesSync(),
  };

  /// Geri yükleme BAŞARILI olur ve eskiden var olan HİÇBİR dosya/anahtar
  /// silinmez: ya yerinde bayt bayt aynıdır ya da `lifeos_yana_*` altında.
  Future<TransferRestoreResult> restoreAndExpectNothingLost() async {
    final docsBefore = snapshot(documents);
    final supportBefore = snapshot(support);
    final secureBefore = Map.of(secure);
    final TransferRestoreResult result;
    try {
      result = await service().restore(package: package, code: code);
    } catch (e) {
      printOnFailure('geri yükleme reddi/hatası: $e');
      printOnFailure('ret günlüğüne giden AD\'lar: $refusalLogged');
      rethrow;
    }

    expect(result.setAside, contains('lifeos_encrypted.sqlite'));
    expect(
      _readOldSentinel(mainDbFile()),
      'eski-telefon-verisi',
      reason: 'paketin veri tabanı yerinde',
    );

    final aside = [
      if (result.yanaDocuments != null) result.yanaDocuments!,
      if (result.yanaSupport != null) result.yanaSupport!,
    ];
    expect(aside, isNotEmpty);
    expect(
      aside.every((d) => p.basename(d.path).startsWith('lifeos_yana_')),
      isTrue,
    );
    final asideFiles = <String, Uint8List>{
      for (final d in aside)
        for (final f in d.listSync().whereType<File>())
          '${p.basename(d.path)}/${p.basename(f.path)}': f.readAsBytesSync(),
    };
    void expectPreserved(Map<String, Uint8List> before, Directory live) {
      for (final e in before.entries) {
        if (e.key.startsWith('lifeos_yana_')) continue;
        final inPlace = File(p.join(live.path, e.key));
        final kept =
            (inPlace.existsSync() &&
                _same(inPlace.readAsBytesSync(), e.value)) ||
            asideFiles.entries.any(
              (a) => a.key.endsWith('/${e.key}') && _same(a.value, e.value),
            );
        expect(kept, isTrue, reason: 'silinmiş/değişmiş dosya: ${e.key}');
      }
    }

    expectPreserved(docsBefore, documents);
    expectPreserved(supportBefore, support);
    for (final e in secureBefore.entries) {
      final kept =
          secure[e.key] == e.value ||
          secure['lifeos_yana_2026-12-04_${e.key}'] == e.value;
      expect(kept, isTrue, reason: 'silinmiş/değişmiş anahtar: ${e.key}');
    }
    expect(secure['${TransferKeys.dbKeyPrefix}v1'], _packageDbKey);
    return result;
  }

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    SharedPreferences.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    resetProcessState();
    root = Directory.systemTemp.createTempSync('lifeos_failed_boot_');
    documents = Directory('${root.path}/documents')..createSync();
    support = Directory('${root.path}/support')..createSync();
    cache = Directory('${root.path}/cache')..createSync();
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(documents, cache, support);
    secure = {};
    store = _Keys(secure);
    live = _Live();
    refusalLogged = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = Map<Object?, Object?>.from(
        (call.arguments as Map?) ?? const {},
      );
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return secure[key];
        case 'write':
          secure[key!] = args['value'] as String;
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

    // Eski telefon: paketin kaynağı (geçerli taşıma dosyası + kod).
    final oldDocs = Directory('${root.path}/old_docs')..createSync();
    final oldSupport = Directory('${root.path}/old_support')..createSync();
    final share = Directory('${root.path}/share')..createSync();
    code = TransferCode.generate(Random(3));
    _makeOldDb(
      File('${oldDocs.path}/lifeos_encrypted.sqlite'),
      sentinel: 'eski-telefon-verisi',
    );
    _makeOldDb(
      File('${oldDocs.path}/brain.sqlite'),
      version: 1,
      sentinel: 'eski-beyin',
    );
    Hive.init(oldSupport.path);
    final box = await Hive.openBox<dynamic>(
      'lifeos',
      encryptionCipher: HiveAesCipher(_packageHiveKey),
    );
    await box.put('k', 'eski-hive-degeri');
    await box.close();
    await Hive.close();
    package = await TransferExportService(
      documentsDir: oldDocs,
      supportDir: oldSupport,
      keyStore: _Keys({
        TransferKeys.activeIdName: 'v1',
        '${TransferKeys.dbKeyPrefix}v1': _packageDbKey,
        TransferKeys.hiveKeyName: base64Url.encode(_packageHiveKey),
      }),
      live: _Live(),
      appVersion: '1.6.2+33',
      workDir: Directory('${root.path}/old_work')..createSync(),
      now: () => DateTime.utc(2026, 12, 3, 8, 0, 0),
    ).export(code: code, outputDir: share);
  });

  tearDown(() async {
    await Hive.close();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    resetProcessState();
    root.deleteSync(recursive: true);
  });

  // Başarısız açılış veri tabanını yeniden dener (her açılış saniyeler sürer).
  const slow = Timeout(Duration(minutes: 5));

  group('başarısız önyükleme → «Yedeğim var» → geri yükleme (#19)', () {
    test('(i) dolu veri tabanı + dolu Hive kutuları, İKİ anahtar da yok → '
        'önyükleme hazırlıkta durur, geri yükleme BAŞARILI', () async {
      await populatedPhone();
      expect(
        File(p.join(support.path, 'secure_settings.hive')).lengthSync(),
        greaterThan(0),
        reason: 'önkoşul: şifreli kutu dolu',
      );
      secure.clear(); // anahtar deposu gitti: DB anahtarı + Hive anahtarı

      final b = await boot();
      expect(b.prepError, isA<LocalDataKeyMissingException>());
      expect(b.dbStatus, isNull, reason: 'veri tabanı açılışına hiç geçilmez');
      expect(secure, isEmpty, reason: 'başarısız açılış anahtar üretmedi');

      await restoreAndExpectNothingLost();
    }, timeout: slow);

    test('(ii-a) dolu veri tabanı, YALNIZ veri tabanı anahtarı yok (Hive '
        'anahtarı ve kutular sağlam, kutularda yalnız sistem kaydı) → '
        'geri yükleme BAŞARILI', () async {
      await populatedPhone(secureUserData: false, appMetaUserData: false);
      secure.removeWhere((k, _) => k.startsWith('lifeos_db_'));
      expect(secure.keys, contains(TransferKeys.hiveKeyName));

      final b = await boot();
      expect(b.prepError, isNull);
      expect(b.dbStatus, isNot(DbBootStatus.success));
      printOnFailure('(ii-a) açılış: ${b.dbStatus} · ${b.dbError.runtimeType}');
      printOnFailure('(ii-a) hata sayacı (secure_settings): ${b.journal}');

      await restoreAndExpectNothingLost();
    }, timeout: slow);

    test('(ii-b) dolu veri tabanı, veri tabanı anahtarı YANLIŞ (açılış '
        'başarısız, hata sayacı GERÇEK koruyucuyla secure_settings\'e yazılır) '
        '→ geri yükleme BAŞARILI', () async {
      await populatedPhone(secureUserData: false, appMetaUserData: false);
      secure['${TransferKeys.dbKeyPrefix}v1'] = _packageDbKey; // yanlış anahtar

      final b = await boot();
      expect(b.prepError, isNull);
      expect(b.dbStatus, isNot(DbBootStatus.success));
      expect(b.dbError, isNotNull);
      printOnFailure('(ii-b) açılış: ${b.dbStatus} · ${b.dbError.runtimeType}');
      expect(
        b.journal.keys,
        containsAll(journalKeys),
        reason: 'önkoşul: sayaç secure_settings kutusuna YAZILDI (#19 yolu)',
      );
      expect(b.journal['integrity_retry_count'], 1);
      expect(
        File(p.join(support.path, 'secure_settings.hive')).lengthSync(),
        greaterThan(0),
      );

      await restoreAndExpectNothingLost();
    }, timeout: slow);

    test('(ii-c) aynı, kullanıcı üç kez «Yeniden dene» demiş (4. açılış da '
        'gerçekten dener) → geri yükleme BAŞARILI', () async {
      await populatedPhone(secureUserData: false, appMetaUserData: false);
      secure['${TransferKeys.dbKeyPrefix}v1'] = _packageDbKey;

      for (var i = 1; i <= 3; i++) {
        final b = await boot();
        expect(b.prepError, isNull);
        expect(b.journal['integrity_retry_count'], i);
      }
      final forced = await boot();
      expect(forced.dbStatus, DbBootStatus.failedCipherMismatch);
      // L2-013-R1: üç hatadan sonra kilit yok; dördüncü deneme de sayılır.
      expect(forced.journal['integrity_retry_count'], 4);

      await restoreAndExpectNothingLost();
    }, timeout: slow);

    test('(iii) TAZE kurulum (gerçek ilk açılış), sonra anahtar deposu silindi '
        '(H1 emülatör yolu) → geri yükleme BAŞARILI', () async {
      final first = await boot();
      expect(first.dbStatus, DbBootStatus.success, reason: 'önkoşul');
      secure.clear();

      final b = await boot();
      expect(b.prepError, isNull);
      expect(b.dbStatus, isNot(DbBootStatus.success));
      printOnFailure('(iii) açılış: ${b.dbStatus} · ${b.dbError.runtimeType}');
      printOnFailure('(iii) hata sayacı (secure_settings): ${b.journal}');
      final listing = [
        for (final f in support.listSync().whereType<File>())
          '${p.basename(f.path)}:${f.lengthSync()}',
      ]..sort();
      printOnFailure('(iii) support/*: $listing');

      await restoreAndExpectNothingLost();
    }, timeout: slow);

    test('DOLU kutu kümesi: temiz kurulumda (BootPreparation.run + '
        'DbOpenGuard.open) dolu .hive dosyaları cihazdakiyle (H1 c9f63e8f, '
        'iOS ve Android) aynı', () async {
      final b = await boot();
      expect(b.dbStatus, DbBootStatus.success);
      final filled = <String, int>{
        for (final f in support.listSync().whereType<File>())
          if (f.path.endsWith('.hive') && f.lengthSync() > 0)
            p.basename(f.path): f.lengthSync(),
      };
      final all = [
        for (final f in support.listSync().whereType<File>())
          if (f.path.endsWith('.hive')) p.basename(f.path),
      ];
      debugPrint('YEREL dolu .hive dosyaları (bayt): $filled');
      debugPrint('YEREL toplam .hive dosyası: ${all.length}');
      // H1 ölçümü (temiz-kurulum-dosyalar.md): dolu yalnız bu dört kutu.
      expect(filled.keys.toSet(), {
        'app_health_logs.hive',
        'app_meta.hive',
        'box_cipher_registry.hive',
        'hive_encryption_migration.hive',
      });
      // Boyutlar (cihaz iOS = Android = yerel, 2026-12-03 ölçümü): app_meta 2199 ·
      // app_health_logs 5729 · box_cipher_registry 728 · hive_encryption_migration
      // 25; toplam 38 `.hive` dosyası. Hive ekleme günlüğü tutar: kutuya her
      // yazım tam bir çerçeve ekler (yüzlerce bayt), yani bir fazla/eksik yazım
      // ±64 bayttan çok kaydırır. Zaman damgası uzunluğu için küçük pay bırakıldı.
      expect(filled['hive_encryption_migration.hive'], 25);
      // YENİ-10a: açılışta `user_profile` kutusu da deftere işlenir (+24 bayt).
      // YENİ-10b: yedi kişisel kutu (`PersonalBoxes.names`) da deftere işlenir;
      // kayıt başına 12 + ad uzunluğu bayt: 7 × 12 + 122 = +206 bayt.
      // YENİ-10c: `app_health_logs` ve `conflict_audits` de deftere işlenir
      // (2 × 27 bayt: 12 + ad uzunluğu 15): 958 + 54 = 1012.
      // L2-102: açılış `app_meta_personal` kutusunu da açar; deftere bir kayıt
      // daha işlenir (12 + ad uzunluğu 17 = 29 bayt): 1012 + 29 = 1041.
      expect(filled['box_cipher_registry.hive'], 1041);
      // LIFE-245: açılış, profil/seri sahiplenme işaretini tek bir app_meta
      // çerçevesi olarak yazar (+681 bayt, ölçüm 2880); bu ARTIK beklenen tek
      // fazladan yazımdır (işaret her kurulumda bir kez, kurulum durumudur).
      // LIFE-246: sağlık günlüğü sahiplenme işareti de açılışta ayrı bir
      // app_meta çerçevesi olarak yazılır (+750 bayt, ölçüm 3630); aynı
      // gerekçe: kurulum durumudur, her kurulumda bir kez.
      // LIFE-249: günlük (`journal_entries`) sahiplenme işareti
      // (`journalScopeAdopted` + `journalAdoptedBy`) açılışta bir app_meta
      // çerçevesi daha yazar (+783 bayt, ölçüm 4413); aynı gerekçe: kurulum
      // durumudur, her kurulumda bir kez (silmede korunur).
      expect(filled['app_meta.hive'], closeTo(4413, 64));
      // YENİ-10c: günlük kutusu artık şifreli (çerçeve başına dolgu): 5729 → ~5906.
      expect(filled['app_health_logs.hive'], closeTo(5906, 64));
      // YENİ-10a: +boş `user_profile.hive`; L2-102: +boş `app_meta_personal.hive`
      expect(all.length, 40);
    }, timeout: slow);

    test('(ii-d) kullanıcının KENDİ ayarı secure_settings\'te + hata sayacı '
        '→ ret (kullanıcı verisi sayaçla örtülmez); yalnız AD günlüğe, '
        'hiçbir şey değişmez', () async {
      await populatedPhone(appMetaUserData: false);
      secure['${TransferKeys.dbKeyPrefix}v1'] = _packageDbKey;

      final b = await boot();
      expect(b.prepError, isNull);
      expect(b.journal.keys, containsAll(journalKeys), reason: 'önkoşul');

      final docsBefore = snapshot(documents);
      final supportBefore = snapshot(support);
      final keysBefore = Map.of(secure);
      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.alreadyHasData,
          ),
        ),
      );
      expect(refusalLogged, [
        ['secure_settings:user.persona'],
      ], reason: 'yalnız kullanıcı anahtarının ADI; sayaç adı ve değer yok');
      void expectSame(Map<String, Uint8List> a, Map<String, Uint8List> b) {
        expect(a.keys.toSet(), b.keys.toSet());
        for (final k in a.keys) {
          expect(_same(a[k]!, b[k]!), isTrue, reason: k);
        }
      }

      expectSame(snapshot(documents), docsBefore);
      expectSame(snapshot(support), supportBefore);
      expect(secure, keysBefore);
    }, timeout: slow);

    test('(ii-e) KARAKTERİZASYON: yalnız veri tabanı anahtarı yok ama Hive '
        'anahtarı ve kutular sağlam, kutularda kullanıcı verisi var → ret '
        '(okunabilir dolu Hive ezilmez; karar Yönetim\'de)', () async {
      await populatedPhone();
      secure.removeWhere((k, _) => k.startsWith('lifeos_db_'));

      final b = await boot();
      expect(b.prepError, isNull);
      expect(b.dbStatus, isNot(DbBootStatus.success));

      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.alreadyHasData,
          ),
        ),
      );
      expect(
        refusalLogged.single,
        // YENİ-10a: profil açılışta şifreli `user_profile` kutusuna göçer.
        containsAll(['secure_settings:user.persona', 'box:user_profile']),
      );
    }, timeout: slow);
  });

  group('secure_settings içerik denetimi (HiveBoxTransferValidator)', () {
    /// `secure_settings` kutusunu verilen kayıtlarla kurar ve denetimi koşar.
    Future<List<String>> offending(Map<String, dynamic> entries) async {
      final dir = Directory('${root.path}/secure_unit')..createSync();
      Hive.init(dir.path);
      final box = await Hive.openBox<dynamic>('secure_unit');
      try {
        await box.clear();
        for (final e in entries.entries) {
          await box.put(e.key, e.value);
        }
        final names = HiveBoxTransferValidator.secureSettingsOffendingNames(
          box,
        );
        expect(
          HiveBoxTransferValidator.secureSettingsHoldsUserData(box),
          names.isNotEmpty,
        );
        return names;
      } finally {
        await box.close();
      }
    }

    // Anahtar adları BİLEREK burada ayrıca yazılı: doğrulayıcının kendi
    // listesinden türetilirse liste değişince test de onunla değişir.
    test('boş kutu ve hata sayacının ÜÇ anahtarı (tek tek ve birlikte) → '
        'veri değil', () async {
      expect(await offending({}), isEmpty);
      for (final k in [
        'integrity_retry_count',
        'integrity_last_failure_type',
        'integrity_last_failure_time',
      ]) {
        expect(await offending({k: 1}), isEmpty, reason: k);
      }
      expect(
        await offending({
          'integrity_retry_count': 3,
          'integrity_last_failure_type': 'DbBootStatus.failedUnknown',
          'integrity_last_failure_time': '2026-12-04T09:00:00.000',
        }),
        isEmpty,
      );
    });

    test('sayaç dışındaki HER anahtar → veri (kullanıcı anahtarları sistem '
        'sayılmaz)', () async {
      for (final k in [
        'user.persona',
        'user.persona.dashboards',
        'user.persona.selectedAt',
        'mentor_persona_id',
        'health_connected',
        'on_device_llm_opt_in',
        'integrity_wipe_state', // kayıt dışı: sistem sayacı DEĞİL
        'tamamen_bilinmeyen',
        'integrity_retry_count_x', // sayaç adına benzeyen ama farklı
      ]) {
        expect(await offending({k: 'x'}), [k], reason: k);
        expect(await offending({'integrity_retry_count': 1, k: 'x'}), [
          k,
        ], reason: '$k sayaçla birlikte');
      }
    });

    test('yalnız ADLAR döner (değer yok), 40 karakterle sınırlı; sistem ve '
        'kullanıcı kümeleri ayrık', () async {
      final longKey = 'k' * 60;
      expect(
        await offending({
          'user.persona': 'GIZLI-DEGER-123',
          'integrity_retry_count': 2,
          longKey: 'GIZLI-DEGER-456',
        }),
        unorderedEquals(['user.persona', 'k' * 40]),
      );
      expect(
        HiveBoxTransferValidator.secureSettingsSystemKeys.intersection(
          HiveBoxTransferValidator.secureSettingsUserKeys,
        ),
        isEmpty,
      );
    });
  });
}
