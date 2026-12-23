import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/integrity/db_open_guard.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_database.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_refusal_log.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';

// LIFE-226 · "ilk açılışı yapılmış temiz kurulum".
//
// Neden bu dosya var: geri yükleme testleri (transfer_restore_service_test)
// yerel veriyi elle kurulmuş, TABLOSU BOŞ bir dosyayla taklit ediyordu. Gerçek
// bir kurulumda ise açılış kodu (Hive.init + DatabaseBootManager.bootstrap)
// `onboarding_states` tablosuna varsayılan bir satır yazar; sınıflandırma bunu
// "kullanıcı verisi" sanıp "Bu telefonda zaten LifeOS verisi var" diyordu
// (H1 P5-2, Android, iki temiz kurulumda). Burada yerel durum GERÇEK açılış
// kodundan üretilir; elle kurulmaz.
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

/// Üretimdeki `AppTransferLiveData` gibi: kapanışta HiveService kapanır,
/// dönüşte yeniden açılır (ret günlüğü dönüşten SONRA yazılır).
class _HiveLive extends _Live {
  @override
  Future<void> close() async {
    await super.close();
    await HiveService.closeForTransfer();
  }

  @override
  Future<void> reopen() async {
    await super.reopen();
    await HiveService.init();
  }
}

/// Günlüğe sızmaması gereken, ayırt edilebilir kullanıcı değeri.
const String _secretValue = 'GIZLI-DEGER-123-kimseye-gosterilmez';

class _Keys implements TransferKeyStore {
  _Keys(this.map);
  final Map<String, String> map;
  bool failRead = false;
  @override
  Future<Map<String, String>> readTransferKeys() async => Map.of(map);
  @override
  Future<String?> read(String name) async {
    if (failRead) throw StateError('keychain locked');
    return map[name];
  }

  @override
  Future<void> write(String name, String value) async => map[name] = value;
  @override
  Future<void> delete(String name) async => map.remove(name);
}

const packageDbKey = 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=';
final packageHiveKey = Uint8List.fromList(
  List<int>.generate(32, (i) => 200 - i),
);

void makeOldDb(File file, {int version = 22, String? sentinel}) {
  final db = sqlite3.open(file.path);
  db.execute("PRAGMA cipher = 'sqlcipher'");
  db.execute('PRAGMA legacy = 4');
  db.execute("PRAGMA key = '${escapeSqlCipherKey(packageDbKey)}'");
  db.execute('CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT)');
  if (sentinel != null) {
    db.execute('INSERT INTO notes (body) VALUES (?)', [sentinel]);
  }
  db.execute('PRAGMA user_version = $version');
  db.close();
}

String? readOldSentinel(File file) {
  final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
  try {
    db.execute("PRAGMA cipher = 'sqlcipher'");
    db.execute('PRAGMA legacy = 4');
    db.execute("PRAGMA key = '${escapeSqlCipherKey(packageDbKey)}'");
    final rows = db.select('SELECT body FROM notes');
    return rows.isEmpty ? null : rows.first['body'] as String;
  } finally {
    db.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory root;
  late Directory documents; // YENİ telefon (gerçek açılış kodu burada koşar)
  late Directory support;
  late Directory cache;
  late PathProviderPlatform previous;
  late Map<String, String> secure; // güvenli depo (kanal taklidi)
  late Uint8List code;
  late File package;
  late _Live live;
  final now = DateTime.utc(2026, 12, 4, 9, 0, 0);

  late _Keys store;

  /// Ret günlüğüne giden AD listeleri (üretimde `HiveService.appendLog`).
  late List<List<String>> refusalLogged;

  TransferRestoreService service({
    Future<void> Function(List<String> names)? refusalLog,
  }) => TransferRestoreService(
    documentsDir: documents,
    supportDir: support,
    keyStore: store,
    live: live,
    now: () => now,
    afterKeysWritten: () {},
    refusalLog: refusalLog ?? (names) async => refusalLogged.add(names),
  );

  /// Üretimdeki açılış: main() brain açıcısı → `BootPreparation.run` (BootScreen'in
  /// KENDİ adım dizisi; elle kopya DEĞİL, aynı işlev) → `DbOpenGuard.open`
  /// (`_tryBootstrap`). LIFE-226 ikinci gözden geçirme: ilk sürüm adımları elle
  /// sıralıyordu, entitlement devralma eksikti ve yorum "ölçüldü" diyordu;
  /// doğru değildi. Şimdi açılışa eklenen her adım testte kendiliğinden koşar.
  /// Kapsam sınırı: BootScreen'den SONRA (onboarding ekranı, servis
  /// başlatmaları) yazılanlar burada YOKTUR; bkz. ayrı envanter ve cihaz testi.
  /// Sonra taşımanın bağlantıları kapatacağı gibi her şey kapatılır.
  Future<void> firstLaunch({
    Future<void> Function(AppDatabase db)? beforeClose,
  }) async {
    final brain = await openEncryptedBrainDatabase(); // main()
    await brain.db.close();
    final container = ProviderContainer();
    try {
      final prep = await BootPreparation.run(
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
      expect(prep.status, BootPreparationStatus.completed);
      // _tryBootstrap: DbOpenGuard.open → DatabaseBootManager.bootstrap +
      // FailureJournal.reset.
      final registration = DbInstanceRegistration();
      final db = AppDatabase.forTesting(
        createAppDatabase(registration: registration),
      );
      // Bir beklenti düşerse de veri tabanı kapanır: açık kalan bağlantı,
      // tearDown geçici kökü sildikten sonra sonraki testleri bozuyordu.
      try {
        final status = await DbOpenGuard.open(db);
        expect(status, DbBootStatus.success, reason: 'açılış başarılı olmalı');
        if (beforeClose != null) await beforeClose(db);
      } finally {
        await db.close();
        registration.dispose();
      }
    } finally {
      container.dispose();
    }
    await HiveService.closeForTransfer();
  }

  File mainDbFile() => File(p.join(documents.path, 'lifeos_encrypted.sqlite'));
  String mainKey() => secure['${TransferKeys.dbKeyPrefix}v1']!;

  Database openRaw(File file, {bool readOnly = false}) {
    final db = sqlite3.open(
      file.path,
      mode: readOnly ? OpenMode.readOnly : OpenMode.readWrite,
    );
    db.execute("PRAGMA cipher = 'sqlcipher'");
    db.execute('PRAGMA legacy = 4');
    db.execute("PRAGMA key = '${escapeSqlCipherKey(mainKey())}'");
    return db;
  }

  List<String> userTables(Database db) => db
      .select(
        "SELECT name FROM sqlite_master WHERE type='table' "
        r"AND name NOT LIKE 'sqlite\_%' ESCAPE '\' "
        "AND name != 'onboarding_states' ORDER BY name",
      )
      .map((r) => r['name'] as String)
      .toList();

  /// Tabloya, NOT NULL sütunları tür varsayılanlarıyla doldurarak tek satır
  /// ekler. Eklenemezse (kısıt) `false`.
  bool insertOneRow(Database db, String table) {
    final cols = db.select('PRAGMA table_info("$table")');
    final names = <String>[];
    final values = <Object>[];
    for (final c in cols) {
      final notNull = (c['notnull'] as int) == 1;
      final hasDefault = c['dflt_value'] != null;
      if (!notNull || hasDefault) continue;
      final type = (c['type'] as String).toUpperCase();
      names.add('"${c['name']}"');
      values.add(
        type.contains('INT') || type.contains('BOOL') || type.contains('DATE')
            ? 0
            : type.contains('REAL') || type.contains('DOUBLE')
            ? 0.0
            : type.contains('BLOB')
            ? Uint8List(0)
            : 'x',
      );
    }
    try {
      db.execute('PRAGMA foreign_keys = OFF');
      if (names.isEmpty) {
        db.execute('INSERT INTO "$table" DEFAULT VALUES');
      } else {
        db.execute(
          'INSERT INTO "$table" (${names.join(',')}) '
          'VALUES (${List.filled(names.length, '?').join(',')})',
          values,
        );
      }
      return true;
    } on SqliteException {
      return false;
    }
  }

  /// Dizindeki dosyaların baytları. Salt-okur sınıflandırma, WAL kipindeki bir
  /// veri tabanını açarken boş `-wal` ve `-shm` yan dosyaları bırakır (veri
  /// değil, SQLite'ın dizin dosyaları); onlar karşılaştırmaya girmez, ama DOLU
  /// bir `-wal` (gerçek veri) girer.
  Map<String, Uint8List> snapshot(Directory dir) => {
    for (final f in dir.listSync(recursive: true).whereType<File>())
      if (!f.path.endsWith('-shm') &&
          !(f.path.endsWith('-wal') && f.lengthSync() == 0))
        p.relative(f.path, from: dir.path): f.readAsBytesSync(),
  };

  void expectSame(Map<String, Uint8List> a, Map<String, Uint8List> b) {
    expect(a.keys.toSet(), b.keys.toSet());
    for (final k in a.keys) {
      expect(a[k], b[k], reason: k);
    }
  }

  /// Geri yükleme reddedilir ve diskte/anahtar deposunda HİÇBİR ŞEY değişmez.
  Future<void> expectRefusedUntouched() async {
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
    expectSame(snapshot(documents), docsBefore);
    expectSame(snapshot(support), supportBefore);
    expect(secure, keysBefore);
    expect(live.events, ['close', 'reopen']);
  }

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    SharedPreferences.setMockInitialValues({}); // FailureJournal / wipe durumu
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
    root = Directory.systemTemp.createTempSync('lifeos_first_launch_');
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
  });

  tearDown(() async {
    await Hive.close();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    root.deleteSync(recursive: true);
  });

  group('ilk açılışı yapılmış temiz kurulum (gerçek açılış kodu)', () {
    // Taşıma paketini yalnız bu grubun testleri kullanır. Diğer gruplar onu
    // üretmez: her testte iki veri tabanı ve paket kurmak yük altında testi
    // süre sınırına itiyordu.
    setUp(() async {
      // Eski telefon: paketin kaynağı.
      final oldDocs = Directory('${root.path}/old_docs')..createSync();
      final oldSupport = Directory('${root.path}/old_support')..createSync();
      final share = Directory('${root.path}/share')..createSync();
      code = TransferCode.generate(Random(3));
      makeOldDb(
        File('${oldDocs.path}/lifeos_encrypted.sqlite'),
        sentinel: 'eski-telefon-verisi',
      );
      makeOldDb(
        File('${oldDocs.path}/brain.sqlite'),
        version: 1,
        sentinel: 'eski-beyin',
      );
      Hive.init(oldSupport.path);
      final box = await Hive.openBox<dynamic>(
        'lifeos',
        encryptionCipher: HiveAesCipher(packageHiveKey),
      );
      await box.put('k', 'eski-hive-degeri');
      await box.close();
      await Hive.close();
      package = await TransferExportService(
        documentsDir: oldDocs,
        supportDir: oldSupport,
        keyStore: _Keys({
          TransferKeys.activeIdName: 'v1',
          '${TransferKeys.dbKeyPrefix}v1': packageDbKey,
          TransferKeys.hiveKeyName: base64Url.encode(packageHiveKey),
        }),
        live: _Live(),
        appVersion: '1.6.2+33',
        workDir: Directory('${root.path}/old_work')..createSync(),
        now: () => DateTime.utc(2026, 12, 3, 8, 0, 0),
      ).export(code: code, outputDir: share);
    });

    test('KÖK NEDEN: açılış yalnız onboarding_states\'e varsayılan satır '
        'yazar; başka tabloda satır yok', () async {
      await firstLaunch();
      final dbKey = secure['${TransferKeys.dbKeyPrefix}v1']!;
      final raw = sqlite3.open(
        p.join(documents.path, 'lifeos_encrypted.sqlite'),
        mode: OpenMode.readOnly,
      );
      final filled = <String>[];
      try {
        raw.execute("PRAGMA cipher = 'sqlcipher'");
        raw.execute('PRAGMA legacy = 4');
        raw.execute("PRAGMA key = '${escapeSqlCipherKey(dbKey)}'");
        final tables = raw
            .select(
              "SELECT name FROM sqlite_master WHERE type='table' "
              r"AND name NOT LIKE 'sqlite\_%' ESCAPE '\'",
            )
            .map((r) => r['name'] as String);
        for (final t in tables) {
          final n = raw.select('SELECT count(*) AS n FROM "$t"').first['n'];
          if ((n as int) > 0) filled.add('$t=$n');
        }
        final row = raw.select('SELECT * FROM onboarding_states').single;
        printOnFailure('onboarding_states: $row');
      } finally {
        raw.close();
      }
      expect(filled, ['onboarding_states=1']);
    });

    test('taşıma dosyasından geri yükleme BAŞARILI (H1 P5-2)', () async {
      await firstLaunch();
      final listing = [
        for (final f in support.listSync().whereType<File>())
          '${p.basename(f.path)}:${f.lengthSync()}',
      ]..sort();
      printOnFailure('support/*: $listing');

      final result = await service().restore(package: package, code: code);

      expect(result.setAside, contains('lifeos_encrypted.sqlite'));
      expect(
        readOldSentinel(
          File(p.join(documents.path, 'lifeos_encrypted.sqlite')),
        ),
        'eski-telefon-verisi',
      );
    });

    test('app_meta: gerçek açılışın yazdığı HER anahtar sistem listesinde; '
        'içerik "veri" sayılmaz', () async {
      await firstLaunch();
      Hive.init(support.path);
      final box = await Hive.openBox<dynamic>('app_meta');
      try {
        expect(box.keys.map((k) => '$k').toList(), ['meta']);
        final meta = Map<String, dynamic>.from(box.get('meta') as Map);
        printOnFailure('app_meta.meta anahtarları: ${meta.keys.toList()}');
        for (final k in meta.keys) {
          expect(
            k == 'scopes' ||
                HiveBoxTransferValidator.appMetaSystemKeys.contains(k),
            isTrue,
            reason:
                'açılış yeni bir app_meta anahtarı yazıyor: "$k" — sistem '
                'anahtarıysa appMetaSystemKeys\'e bilerek ekle, kullanıcı '
                'verisiyse geri yükleme onu "dolu" saymalıdır',
          );
        }
        expect(HiveBoxTransferValidator.appMetaHoldsUserData(box), isFalse);
      } finally {
        await box.close();
      }
    });

    test('app_meta\'ya kullanıcı verisi (userProfile) yazılmışsa → ret, '
        'hiçbir şey değişmez', () async {
      await firstLaunch();
      Hive.init(support.path);
      final box = await Hive.openBox<dynamic>('app_meta');
      final meta = Map<String, dynamic>.from(box.get('meta') as Map);
      meta['userProfile'] = {'name': 'Ada'};
      await box.put('meta', meta);
      await box.close();
      await Hive.close();
      await expectRefusedUntouched();
    });

    test('RET GÜNLÜĞÜ (app_meta): "dolu" sayan anahtarın ADI yazılır, DEĞERİ '
        'asla', () async {
      await firstLaunch();
      Hive.init(support.path);
      final box = await Hive.openBox<dynamic>('app_meta');
      final meta = Map<String, dynamic>.from(box.get('meta') as Map);
      meta['userProfile'] = {'name': _secretValue};
      await box.put('meta', meta);
      await box.close();
      await Hive.close();
      await expectRefusedUntouched();
      expect(refusalLogged, hasLength(1));
      expect(refusalLogged.single, ['app_meta:userProfile']);
      final logged = jsonEncode(TransferRefusalLog.entry(refusalLogged.single));
      expect(logged, contains('app_meta:userProfile'));
      expect(logged, isNot(contains(_secretValue)));
    });

    test('RET GÜNLÜĞÜ (sqlite): "dolu" sayan TABLONUN adı yazılır, satır '
        'DEĞERİ asla', () async {
      await firstLaunch();
      final raw = openRaw(mainDbFile());
      try {
        raw.execute('CREATE TABLE ozel_notlar (govde TEXT)');
        raw.execute('INSERT INTO ozel_notlar VALUES (?)', [_secretValue]);
      } finally {
        raw.close();
      }
      await expectRefusedUntouched();
      expect(refusalLogged, hasLength(1));
      expect(refusalLogged.single, [
        'sqlite:lifeos_encrypted.sqlite:table:ozel_notlar',
      ]);
      final logged = jsonEncode(TransferRefusalLog.entry(refusalLogged.single));
      expect(logged, contains('ozel_notlar'));
      expect(logged, isNot(contains(_secretValue)));
    });

    test('RET GÜNLÜĞÜ: başarılı geri yükleme ve taze kurulum ret günlüğü '
        'YAZMAZ', () async {
      await firstLaunch();
      await service().restore(package: package, code: code);
      expect(refusalLogged, isEmpty);
    });

    test('RET GÜNLÜĞÜ (gerçek yazıcı): ret anında mevcut tanılama günlüğüne '
        'yalnız ADLAR girer; günlük kutusu sistem kutusudur, sonraki denetimi '
        'bozmaz', () async {
      await firstLaunch();
      Hive.init(support.path);
      final box = await Hive.openBox<dynamic>('app_meta');
      final meta = Map<String, dynamic>.from(box.get('meta') as Map);
      meta['userProfile'] = {'name': _secretValue};
      await box.put('meta', meta);
      await box.close();
      await Hive.close();
      // Üretimdeki yazıcı: HiveService.appendLog (şifreli, sistem kutusu).
      await HiveService.init();
      live = _HiveLive();
      Object? thrown;
      try {
        await service(
          refusalLog: TransferRefusalLog.write,
        ).restore(package: package, code: code);
      } catch (e) {
        thrown = e;
      }
      expect(thrown, isA<TransferRestoreException>());
      final logs = HiveService.getRecentLogs(50);
      final line = logs.where((l) => l['tag'] == 'transfer').toList();
      expect(line, hasLength(1), reason: 'ret günlüğe tam bir satır yazar');
      final text = jsonEncode(line.single);
      expect(text, contains('box:user_profile'));
      expect(text, isNot(contains(_secretValue)));
      // Günlük kutusu sistem kutusu: aynı kurulum yine "dolu" yalnız
      // userProfile yüzünden sayılır, başka bir şey yüzünden değil.
      await Hive.close();
      HiveService.debugResetInitializedForTesting();
    });

    test('Beyin veri tabanında (brain.sqlite) tek satır → ret, ana veri '
        'tabanı "boş" olsa bile', () async {
      await firstLaunch();
      final brain = File(p.join(documents.path, 'brain.sqlite'));
      final raw = openRaw(brain);
      late final String seeded;
      try {
        final tables = raw
            .select(
              "SELECT name FROM sqlite_master WHERE type='table' "
              r"AND name NOT LIKE 'sqlite\_%' ESCAPE '\' ORDER BY name",
            )
            .map((r) => r['name'] as String)
            .toList();
        seeded = tables.firstWhere((t) => insertOneRow(raw, t));
      } finally {
        raw.close();
      }
      printOnFailure('brain.sqlite tek satır eklenen tablo: $seeded');
      expect(
        TransferDatabase.classify(
          mainDbFile(),
          mainKey(),
          pristineOnboardingIsEmpty: true,
        ),
        TransferDbState.readableEmpty,
        reason: 'önkoşul: ana veri tabanı boş',
      );
      await expectRefusedUntouched();
    });

    test(
      'onboarding YARIDA (lastStep dolu, modül seçimi var) → başarı',
      () async {
        await firstLaunch(
          beforeClose: (db) async {
            final repo = OnboardingRepository(db);
            await repo.checkpoint('intent');
            await repo.setModuleStatuses({});
          },
        );
        final raw = openRaw(mainDbFile(), readOnly: true);
        try {
          final row = raw.select('SELECT * FROM onboarding_states').single;
          expect(row['last_step'], 'intent', reason: 'önkoşul: yarıda');
          expect(row['version_completed'], 0);
        } finally {
          raw.close();
        }
        final result = await service().restore(package: package, code: code);
        expect(result.setAside, contains('lifeos_encrypted.sqlite'));
      },
    );

    test('onboarding "sonra bitir" (finish_later) → başarı', () async {
      await firstLaunch(
        beforeClose: (db) => OnboardingRepository(db).finishLater(),
      );
      await service().restore(package: package, code: code);
      expect(
        readOldSentinel(
          File(p.join(documents.path, 'lifeos_encrypted.sqlite')),
        ),
        'eski-telefon-verisi',
      );
    });

    test('onboarding TAMAMLANMIŞ → ret, hiçbir şey değişmez', () async {
      await firstLaunch(
        beforeClose: (db) => OnboardingRepository(db).complete(),
      );
      await expectRefusedUntouched();
    });

    test('kullanıcı tablosunda TEK satır → ret (varsayılan onboarding satırı '
        'yanında bile)', () async {
      await firstLaunch();
      final raw = openRaw(mainDbFile());
      late final String seeded;
      try {
        seeded = userTables(raw).firstWhere((t) => insertOneRow(raw, t));
      } finally {
        raw.close();
      }
      printOnFailure('tek satır eklenen tablo: $seeded');
      await expectRefusedUntouched();
    });

    test('KİLİT: veri tabanı başka bağlantıda kilitliyken sayılamaz → ret '
        '(boş sayılmaz)', () async {
      await firstLaunch();
      // WAL kipinde yazar okuyucuyu engellemez; kilidin okumayı gerçekten
      // engellemesi için günlük kipi DELETE'e çevrilir.
      final conv = openRaw(mainDbFile());
      conv.execute('PRAGMA journal_mode = DELETE');
      conv.close();
      // Önkoşul: kilitsiz hâlde bu dosya "boş" (başarı yolu).
      expect(
        TransferDatabase.classify(
          mainDbFile(),
          mainKey(),
          pristineOnboardingIsEmpty: true,
        ),
        TransferDbState.readableEmpty,
      );
      final holder = openRaw(mainDbFile());
      holder.execute('BEGIN EXCLUSIVE');
      try {
        expect(
          TransferDatabase.classify(
            mainDbFile(),
            mainKey(),
            pristineOnboardingIsEmpty: true,
          ),
          TransferDbState.readableFull,
        );
        await expectRefusedUntouched();
      } finally {
        holder.execute('ROLLBACK');
        holder.close();
      }
    });

    test(
      'okuma hatası: onboarding tablosu beklenen biçimde değil → ret',
      () async {
        await firstLaunch();
        final raw = openRaw(mainDbFile());
        try {
          raw.execute('DROP TABLE onboarding_states');
          raw.execute(
            'CREATE TABLE onboarding_states (id INTEGER PRIMARY KEY)',
          );
          raw.execute('INSERT INTO onboarding_states (id) VALUES (1)');
        } finally {
          raw.close();
        }
        await expectRefusedUntouched();
      },
    );

    test('anahtar deposu okunamıyor → durur, hiçbir şey değişmez', () async {
      await firstLaunch();
      final docsBefore = snapshot(documents);
      final supportBefore = snapshot(support);
      store.failRead = true;
      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.keyUnavailable,
          ),
        ),
      );
      expectSame(snapshot(documents), docsBefore);
      expectSame(snapshot(support), supportBefore);
      expect(live.events, ['close', 'reopen']);
    });

    test('EZMEDEN ÖNCE: eski dosyalar bayt bayt yana alınır, hiçbiri silinmez, '
        'üretilmiş anahtarlar yedek adla kalır', () async {
      await firstLaunch();
      final docsBefore = snapshot(documents);
      final supportBefore = snapshot(support);
      final mintedDbKey = mainKey();
      final mintedHiveKey = secure[TransferKeys.hiveKeyName]!;

      final result = await service().restore(package: package, code: code);

      final aside = [
        if (result.yanaDocuments != null) result.yanaDocuments!,
        if (result.yanaSupport != null) result.yanaSupport!,
      ];
      expect(aside, isNotEmpty);
      final asideFiles = <String, Uint8List>{
        for (final d in aside)
          for (final f in d.listSync().whereType<File>())
            '${p.basename(d.path)}/${p.basename(f.path)}': f.readAsBytesSync(),
      };
      // Yeni telefonda önceden var olan HER dosya: ya yerinde aynen duruyor ya
      // da yana alınmış kopyası bayt bayt aynı.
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
          expect(kept, isTrue, reason: 'silinmiş/değişmiş: ${e.key}');
        }
      }

      expectPreserved(docsBefore, documents);
      expectPreserved(supportBefore, support);
      expect(
        asideFiles.keys.any((k) => k.endsWith('/lifeos_encrypted.sqlite')),
        isTrue,
      );

      // Yana alınan ana veri tabanı üretilmiş anahtarla hâlâ açılıyor ve
      // varsayılan satırı taşıyor (hiçbir şey yok edilmedi).
      final asideDb = File(
        p.join(result.yanaDocuments!.path, 'lifeos_encrypted.sqlite'),
      );
      final conn = sqlite3.open(asideDb.path, mode: OpenMode.readOnly);
      try {
        conn.execute("PRAGMA cipher = 'sqlcipher'");
        conn.execute('PRAGMA legacy = 4');
        conn.execute("PRAGMA key = '${escapeSqlCipherKey(mintedDbKey)}'");
        expect(
          conn.select('SELECT count(*) AS n FROM onboarding_states').first['n'],
          1,
        );
      } finally {
        conn.close();
      }
      expect(
        secure['lifeos_yana_2026-12-04_${TransferKeys.dbKeyPrefix}v1'],
        mintedDbKey,
      );
      expect(
        secure['lifeos_yana_2026-12-04_${TransferKeys.hiveKeyName}'],
        mintedHiveKey,
      );
      // Paket anahtarları şimdi geçerli.
      expect(secure['${TransferKeys.dbKeyPrefix}v1'], packageDbKey);
    });
  });

  group('app_meta içerik denetimi (HiveBoxTransferValidator)', () {
    /// `app_meta` kutusunu verilen kayıtlarla kurar ve denetimi koşar.
    Future<bool> holds(Map<String, dynamic> entries) async {
      final dir = Directory('${root.path}/meta_unit')..createSync();
      Hive.init(dir.path);
      final box = await Hive.openBox<dynamic>('app_meta_unit');
      try {
        await box.clear();
        for (final e in entries.entries) {
          await box.put(e.key, e.value);
        }
        return HiveBoxTransferValidator.appMetaHoldsUserData(box);
      } finally {
        await box.close();
      }
    }

    test('boş kutu ve yalnız sistem/tercih anahtarları → veri değil', () async {
      expect(await holds({}), isFalse);
      expect(await holds({'meta': <String, dynamic>{}}), isFalse);
      expect(
        await holds({
          'meta': {
            for (final k in HiveBoxTransferValidator.appMetaSystemKeys) k: 1,
            'scopes': {
              'guest': {'entitlement': 'free'},
              'u1': {'entitlement': 'pro'},
            },
          },
        }),
        isFalse,
      );
    });

    test(
      'bilinmeyen anahtar / ikinci kayıt / harita olmayan meta → veri',
      () async {
        for (final userKey in [
          'userProfile',
          'reminders',
          'okrCycles',
          'perma',
          'swls',
          'baska',
        ]) {
          expect(
            await holds({
              'meta': {'schemaVersion': 3, userKey: 'x'},
            }),
            isTrue,
            reason: userKey,
          );
        }
        expect(
          await holds({'meta': <String, dynamic>{}, 'k': 'v'}),
          isTrue,
          reason: 'meta dışında ikinci kayıt',
        );
        expect(await holds({'meta': 'metin'}), isTrue, reason: 'harita değil');
        expect(
          await holds({
            'meta': [1, 2],
          }),
          isTrue,
          reason: 'liste',
        );
      },
    );

    test('appMetaOffendingNames yalnız AD döndürür: değer ve kapsam kimliği '
        'günlüğe GİRMEZ', () async {
      final dir = Directory('${root.path}/meta_names')..createSync();
      Hive.init(dir.path);
      final box = await Hive.openBox<dynamic>('app_meta_names');
      try {
        await box.put('meta', {
          'schemaVersion': 3,
          'userProfile': {'name': _secretValue},
          'scopes': {
            'hesap-kimligi-$_secretValue': {
              'entitlement': 'pro',
              'notlarim': _secretValue,
            },
          },
        });
        await box.put('ikinci', _secretValue);
        final names = HiveBoxTransferValidator.appMetaOffendingNames(box);
        expect(
          names,
          unorderedEquals([
            'box-key:ikinci',
            'userProfile',
            'scopes.*.notlarim',
          ]),
        );
        expect(names.join('|'), isNot(contains(_secretValue)));
      } finally {
        await box.close();
      }
    });

    test('TransferRefusalLog.entry: boş liste → girdi yok; dolu liste → '
        'yalnız ad listesi', () {
      expect(TransferRefusalLog.entry(const []), isNull);
      final e = TransferRefusalLog.entry(const ['app_meta:userProfile'])!;
      expect(e['tag'], 'transfer');
      expect(e['level'], 'warn');
      expect((e['data'] as Map).keys, ['because']);
      expect((e['data'] as Map)['because'], ['app_meta:userProfile']);
    });

    test(
      'scopes: entitlement dışı anahtar ya da beklenmedik biçim → veri',
      () async {
        expect(
          await holds({
            'meta': {
              'scopes': {
                'guest': {'entitlement': 'free', 'notes': 'x'},
              },
            },
          }),
          isTrue,
        );
        expect(
          await holds({
            'meta': {
              'scopes': {'guest': 'metin'},
            },
          }),
          isTrue,
        );
        expect(
          await holds({
            'meta': {'scopes': 'metin'},
          }),
          isTrue,
        );
      },
    );
  });

  group('sınıflandırma (TransferDatabase.classify)', () {
    test('HERHANGİ bir kullanıcı tablosunda tek satır → dolu (bütün tablolar '
        'tek tek)', () async {
      await firstLaunch();
      final copy = File('${root.path}/classify_copy.sqlite');
      mainDbFile().copySync(copy.path);
      final raw = sqlite3.open(copy.path);
      raw.execute("PRAGMA cipher = 'sqlcipher'");
      raw.execute('PRAGMA legacy = 4');
      raw.execute("PRAGMA key = '${escapeSqlCipherKey(mainKey())}'");
      final tables = userTables(raw);
      final skipped = <String>[];
      var checked = 0;
      try {
        // Önkoşul: kopya "boş".
        expect(
          TransferDatabase.classify(
            copy,
            mainKey(),
            pristineOnboardingIsEmpty: true,
          ),
          TransferDbState.readableEmpty,
        );
        for (final table in tables) {
          if (!insertOneRow(raw, table)) {
            skipped.add(table);
            continue;
          }
          checked++;
          expect(
            TransferDatabase.classify(
              copy,
              mainKey(),
              pristineOnboardingIsEmpty: true,
            ),
            TransferDbState.readableFull,
            reason: 'tek satırlı tablo "boş" sayıldı: $table',
          );
          raw.execute('DELETE FROM "$table"');
        }
      } finally {
        raw.close();
      }
      printOnFailure('satır eklenemeyen tablolar (kısıt): $skipped');
      // Atlanan tablolar AÇIKÇA adlandırılır: yeni bir tablo (ya da kısıt)
      // eklendiğinde sessizce "atlandı" sayılmaz, bu liste bilerek güncellenir.
      expect(skipped.toSet(), _skippedTables);
      expect(checked, tables.length - _skippedTables.length);
      expect(tables.length, greaterThan(40));
    });

    test('onboarding_states tamamlanmışlık işaretlerinin HER BİRİ tek başına '
        'dolu sayar', () async {
      await firstLaunch();
      final copy = File('${root.path}/classify_copy.sqlite');
      mainDbFile().copySync(copy.path);
      final raw = sqlite3.open(copy.path);
      raw.execute("PRAGMA cipher = 'sqlcipher'");
      raw.execute('PRAGMA legacy = 4');
      raw.execute("PRAGMA key = '${escapeSqlCipherKey(mainKey())}'");
      TransferDbState state() => TransferDatabase.classify(
        copy,
        mainKey(),
        pristineOnboardingIsEmpty: true,
      );
      try {
        expect(state(), TransferDbState.readableEmpty);
        for (final sql in [
          'UPDATE onboarding_states SET version_completed = 1',
          'UPDATE onboarding_states SET completed_at = 1764000000',
          "UPDATE onboarding_states SET exit_mode = 'completed'",
          'UPDATE onboarding_states SET id = 2',
        ]) {
          raw.execute(sql);
          expect(state(), TransferDbState.readableFull, reason: sql);
          raw.execute(
            "UPDATE onboarding_states SET version_completed = 0, "
            "completed_at = NULL, exit_mode = 'none', id = 1",
          );
          expect(state(), TransferDbState.readableEmpty, reason: 'geri: $sql');
        }
        // İki satır: beklenmedik → dolu.
        raw.execute('INSERT INTO onboarding_states (id) VALUES (2)');
        expect(state(), TransferDbState.readableFull);
        raw.execute('DELETE FROM onboarding_states WHERE id = 2');
        // lastStep / moduleStatuses / finish_later "boş"u değiştirmez.
        raw.execute(
          "UPDATE onboarding_states SET last_step = 'x', "
          "exit_mode = 'finish_later', module_statuses = '{\"a\":\"b\"}'",
        );
        expect(state(), TransferDbState.readableEmpty);
      } finally {
        raw.close();
      }
    });

    test(
      'exit_mode İZİN LİSTESİ: bilinmeyen / farklı yazımlı değer → dolu',
      () async {
        await firstLaunch();
        final copy = File('${root.path}/classify_copy.sqlite');
        mainDbFile().copySync(copy.path);
        final raw = sqlite3.open(copy.path);
        raw.execute("PRAGMA cipher = 'sqlcipher'");
        raw.execute('PRAGMA legacy = 4');
        raw.execute("PRAGMA key = '${escapeSqlCipherKey(mainKey())}'");
        TransferDbState state() => TransferDatabase.classify(
          copy,
          mainKey(),
          pristineOnboardingIsEmpty: true,
        );
        try {
          expect(state(), TransferDbState.readableEmpty);
          for (final value in [
            'yeni_kip',
            'COMPLETED',
            'Completed',
            '',
            ' none',
          ]) {
            raw.execute('UPDATE onboarding_states SET exit_mode = ?', [value]);
            expect(
              state(),
              TransferDbState.readableFull,
              reason: 'bilinmeyen exit_mode "$value" boş sayıldı',
            );
          }
          for (final value in TransferDatabase.pristineExitModes) {
            raw.execute('UPDATE onboarding_states SET exit_mode = ?', [value]);
            expect(state(), TransferDbState.readableEmpty, reason: value);
          }
        } finally {
          raw.close();
        }
      },
    );

    test('yalnız -wal içinde (checkpoint edilmemiş) duran kullanıcı satırı → '
        'dolu', () async {
      await firstLaunch();
      final holder = openRaw(mainDbFile());
      try {
        holder.execute('PRAGMA wal_autocheckpoint = 0');
        final mode = holder.select('PRAGMA journal_mode').first.values.first;
        expect(mode, 'wal', reason: 'önkoşul: WAL kipi');
        final table = userTables(
          holder,
        ).firstWhere((t) => insertOneRow(holder, t));
        final wal = File('${mainDbFile().path}-wal');
        expect(
          wal.existsSync() && wal.lengthSync() > 0,
          isTrue,
          reason: 'önkoşul: satır yalnız -wal içinde ($table)',
        );
        expect(
          TransferDatabase.classify(
            mainDbFile(),
            mainKey(),
            pristineOnboardingIsEmpty: true,
          ),
          TransferDbState.readableFull,
        );
      } finally {
        holder.close();
      }
    });

    test('LIKE joker tuzağı: "sqliteXnotes" gibi kullanıcı tablosu sistem '
        'tablosu sayılıp sayım dışı kalmaz', () async {
      await firstLaunch();
      final copy = File('${root.path}/classify_copy.sqlite');
      mainDbFile().copySync(copy.path);
      final raw = sqlite3.open(copy.path);
      raw.execute("PRAGMA cipher = 'sqlcipher'");
      raw.execute('PRAGMA legacy = 4');
      raw.execute("PRAGMA key = '${escapeSqlCipherKey(mainKey())}'");
      try {
        expect(
          TransferDatabase.classify(
            copy,
            mainKey(),
            pristineOnboardingIsEmpty: true,
          ),
          TransferDbState.readableEmpty,
          reason: 'önkoşul: boş',
        );
        raw.execute('CREATE TABLE sqliteXnotes (body TEXT)');
        raw.execute("INSERT INTO sqliteXnotes (body) VALUES ('kullanici')");
        expect(
          TransferDatabase.classify(
            copy,
            mainKey(),
            pristineOnboardingIsEmpty: true,
          ),
          TransferDbState.readableFull,
        );
      } finally {
        raw.close();
      }
    });

    test(
      'muafiyet yalnız istendiğinde: bayraksız aynı dosya dolu sayılır',
      () async {
        await firstLaunch();
        expect(
          TransferDatabase.classify(mainDbFile(), mainKey()),
          TransferDbState.readableFull,
        );
        expect(
          TransferDatabase.classify(
            mainDbFile(),
            mainKey(),
            pristineOnboardingIsEmpty: true,
          ),
          TransferDbState.readableEmpty,
        );
      },
    );

    test('anahtar yok / yanlış anahtar → okunamaz (eski davranış değişmedi: '
        'yana alınır, silinmez)', () async {
      await firstLaunch();
      expect(
        TransferDatabase.classify(
          mainDbFile(),
          null,
          pristineOnboardingIsEmpty: true,
        ),
        TransferDbState.unreadable,
      );
      expect(
        TransferDatabase.classify(
          mainDbFile(),
          'ZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmY=',
          pristineOnboardingIsEmpty: true,
        ),
        TransferDbState.unreadable,
      );
    });
  });
}

/// Genel "tek satır" ekleyicisinin kısıt yüzünden dolduramadığı tablolar
/// (yabancı anahtar/CHECK vb.); onlar için satır ekleme test dışıdır.
const Set<String> _skippedTables = <String>{};

bool _same(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
