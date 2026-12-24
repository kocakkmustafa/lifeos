import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/consent/consent_codec.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

import '../../helpers/consent_fixtures.dart';

// LIFE-230 · açılışta çökme raporu kapısı (LIFE-155) + taşıma dosyası.
//
// Neden bu dosya var: 1.6.x açılış adımlarını `BootPreparation.run`a taşıdı ve
// orada çökme raporunu yalnız yerel bayrağa bakarak başlatıyordu; main'in
// LIFE-155 kapısı (`crashReportingAllowed`: bayrak VE bu hesabın güncel R3
// rızası) atlanıyordu. Birleşmede kapı `BootPreparation`a geri kondu; bu
// testler GERÇEK `BootPreparation.run` ile (Hive gerçek, Sentry başlatıcısı
// sayaç) şunları kilitler:
//  1. çökme raporu izinden önce başlamaz (rıza yok / başka hesap / oturum yok /
//     bayrak kapalı / taşıma kapısı durdurdu → hiçbir şey başlamaz);
//  2. başladığı anda kapı gerçekten açıktır (Hive açık, kayıt okunmuş);
//  3. rıza adımları (`onConsentReadable`) çökme kapısından sonra, görünüm/dil
//     okumasından önce çalışır;
//  4. taşıma dosyası AYNI hesaba geri yüklenirse izin taşınır (kullanıcının
//     kendi seçimi); BAŞKA hesaba geri yüklenirse taşınmaz (hesap sahipliği).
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
  @override
  Future<void> close() async {}
  @override
  Future<void> reopen() async {}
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

void _makeOldDb(File file, {required int version}) {
  final db = sqlite3.open(file.path);
  db.execute("PRAGMA cipher = 'sqlcipher'");
  db.execute('PRAGMA legacy = 4');
  db.execute("PRAGMA key = '${escapeSqlCipherKey(_packageDbKey)}'");
  db.execute('CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT)');
  db.execute('PRAGMA user_version = $version');
  db.close();
}

/// Üretimdeki gibi: yalnız `_sensitiveBoxNames` kutuları şifreli (örn.
/// `secure_settings`); `app_meta` DÜZ yazılır.
Future<void> _writeOldBox(
  Directory dir,
  String name,
  Map<String, Object?> entries, {
  required bool encrypted,
}) async {
  Hive.init(dir.path);
  final box = await Hive.openBox<dynamic>(
    name,
    encryptionCipher: encrypted ? HiveAesCipher(_packageHiveKey) : null,
  );
  for (final e in entries.entries) {
    await box.put(e.key, e.value);
  }
  await box.close();
  await Hive.close();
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
  late PathProviderPlatform previousPaths;
  late Map<String, String> secure;
  late int sentryStarts;
  late List<bool> gateAtSentryStart;
  late String? Function() previousOwner;

  /// Her "uygulama açılışı"nda sırayı kaydeder.
  late List<String> events;

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    SharedPreferences.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
    root = Directory.systemTemp.createTempSync('lifeos_boot_consent_');
    documents = Directory('${root.path}/documents')..createSync();
    support = Directory('${root.path}/support')..createSync();
    cache = Directory('${root.path}/cache')..createSync();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(documents, cache, support);
    secure = {};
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
    previousOwner = ConsentLocal.ownerId;
    events = [];
    sentryStarts = 0;
    gateAtSentryStart = [];
    CrashReportingRuntime.debugReset();
    CrashReportingRuntime.debugInit = (configure) async {
      sentryStarts++;
      // Sentry başladığı AN kapı gerçekten açık mı (Hive açık, kayıt okunmuş)?
      gateAtSentryStart.add(crashReportingAllowed());
    };
    CrashReportingRuntime.debugClose = () async {};
    CrashReportingRuntime.configure(
      dsn: 'https://public@sentry.invalid/1',
      environment: 'test',
    );
  });

  tearDown(() async {
    await Hive.close();
    ConsentLocal.ownerId = previousOwner;
    CrashReportingRuntime.debugReset();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previousPaths;
    debugDefaultTargetPlatformOverride = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    root.deleteSync(recursive: true);
  });

  /// Gerçek `BootPreparation.run`; [owner] = oturumdaki hesap (null: oturum yok).
  Future<BootPreparationResult> boot({
    String? owner,
    TransferGateOutcome gate = TransferGateOutcome.proceed,
  }) async {
    ConsentLocal.ownerId = () => owner;
    final prep = await BootPreparation.run(
      transferGate: () async {
        events.add('gate');
        return gate;
      },
      onTransferGateProceed: () {},
      isMounted: () => true,
      hydrateAppearance: () {
        events.add('hydrate');
        return true;
      },
      hydrateLocale: () => true,
      onConsentReadable: () => events.add('consent'),
    );
    // `CrashReportingRuntime.apply` açılışta `unawaited`; kuyruğu boşalt.
    await pumpEventQueue();
    return prep;
  }

  /// Uygulamayı kapatıp yeniden açmaya benzer: Hive kapanır, durum sıfırlanır.
  Future<void> restartProcess() async {
    await HiveService.closeForTransfer();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    CrashReportingRuntime.debugReset();
    CrashReportingRuntime.debugInit = (configure) async {
      sentryStarts++;
      gateAtSentryStart.add(crashReportingAllowed());
    };
    CrashReportingRuntime.debugClose = () async {};
    CrashReportingRuntime.configure(
      dsn: 'https://public@sentry.invalid/1',
      environment: 'test',
    );
    sentryStarts = 0;
    gateAtSentryStart = [];
    events = [];
  }

  /// Önceki oturumda kullanıcının seçimi: bayrak + rıza kaydı.
  Future<void> seedChoice({
    required bool flag,
    ConsentSnapshot? consent,
    String? owner = 'fixture-user',
  }) async {
    await boot(owner: owner); // temiz kurulum: Hive'ı gerçek açılış açar
    await HiveService.writeCrashReportingEnabled(flag);
    if (consent != null) {
      expect(await const SecureSettingsConsentStore().write(consent), isTrue);
    }
    await restartProcess();
  }

  group('açılış: çökme raporu izinden önce başlamaz', () {
    test('temiz kurulum (bayrak yok, rıza yok) → başlamaz', () async {
      await boot(owner: 'fixture-user');
      expect(sentryStarts, 0);
      expect(CrashReportingRuntime.isRunning, isFalse);
    });

    test('ESKİ KULLANICI: bayrak AÇIK ama R3 rıza kaydı YOK → başlamaz '
        '(1.6.x\'in yalnız bayrağı okuyan kapısı burada başlatırdı)', () async {
      await seedChoice(flag: true);
      await boot(owner: 'fixture-user');
      expect(HiveService.readCrashReportingEnabled(), isTrue);
      expect(crashReportingAllowed(), isFalse);
      expect(sentryStarts, 0, reason: 'rıza olmadan Sentry başlamamalı');
      expect(CrashReportingRuntime.isRunning, isFalse);
    });

    test('bayrak AÇIK + bu hesabın güncel R3 rızası → TAM BİR KEZ başlar ve '
        'başladığı anda kapı açıktır', () async {
      await seedChoice(
        flag: true,
        consent: consentFixture(granted: {ConsentPurpose.crashReport}),
      );
      await boot(owner: 'fixture-user');
      expect(sentryStarts, 1);
      expect(gateAtSentryStart, [true]);
      expect(CrashReportingRuntime.isRunning, isTrue);
    });

    test('bayrak KAPALI + rıza kayıtlı → başlamaz', () async {
      await seedChoice(
        flag: false,
        consent: consentFixture(granted: {ConsentPurpose.crashReport}),
      );
      await boot(owner: 'fixture-user');
      expect(sentryStarts, 0);
    });

    test('rıza başka hesabın (oturumdaki hesap değişti) → başlamaz', () async {
      await seedChoice(
        flag: true,
        consent: consentFixture(
          granted: {ConsentPurpose.crashReport},
          accountId: 'user-a',
        ),
        owner: 'user-a',
      );
      await boot(owner: 'user-b');
      expect(sentryStarts, 0);
    });

    test('oturum yok (hesap null) → başlamaz', () async {
      await seedChoice(
        flag: true,
        consent: consentFixture(granted: {ConsentPurpose.crashReport}),
      );
      await boot(owner: null);
      expect(sentryStarts, 0);
    });

    test('taşıma kapısı durdurursa: Hive açılmaz, rıza adımı koşmaz, hiçbir '
        'şey başlamaz', () async {
      final prep = await boot(
        owner: 'fixture-user',
        gate: TransferGateOutcome.failed,
      );
      expect(prep.status, BootPreparationStatus.transferGateStopped);
      expect(events, ['gate']);
      expect(sentryStarts, 0);
    });

    test('sıra: kapı → rıza adımları (önbellek yenileme) → görünüm okuması; '
        'rıza adımları Hive açıldıktan SONRA koşar', () async {
      await seedChoice(
        flag: true,
        consent: consentFixture(granted: {ConsentPurpose.crashReport}),
      );
      await boot(owner: 'fixture-user');
      expect(events, ['gate', 'consent', 'hydrate']);
    });
  });

  group('taşıma dosyası ve hesap sahipliği', () {
    late TransferRestoreService restoreService;
    late File package;

    TransferRestoreService service(_Keys keys) => TransferRestoreService(
      documentsDir: documents,
      supportDir: support,
      keyStore: keys,
      live: _Live(),
      now: () => DateTime.utc(2026, 12, 4, 9),
      afterKeysWritten: () {},
      refusalLog: (_) async {},
    );

    /// ESKİ telefon: 'user-a' hesabı çökme raporunu açmış (bayrak + R3 kaydı);
    /// gerçek dışa aktarım hizmetiyle paket üretilir.
    Future<void> makePackageFromOldPhone(Uint8List code) async {
      final oldDocs = Directory('${root.path}/old_docs')..createSync();
      final oldSupport = Directory('${root.path}/old_support')..createSync();
      final share = Directory('${root.path}/share')..createSync();
      _makeOldDb(File('${oldDocs.path}/lifeos_encrypted.sqlite'), version: 22);
      _makeOldDb(File('${oldDocs.path}/brain.sqlite'), version: 1);
      await _writeOldBox(oldSupport, 'app_meta', {
        'meta': {'crashReportingEnabled': true},
      }, encrypted: false);
      await _writeOldBox(oldSupport, 'secure_settings', {
        SecureSettingsConsentStore.recordsKey: ConsentCodec.encode(
          consentFixture(
            granted: {ConsentPurpose.crashReport},
            accountId: 'user-a',
          ),
        ),
      }, encrypted: true);
      package = await TransferExportService(
        documentsDir: oldDocs,
        supportDir: oldSupport,
        keyStore: _Keys({
          TransferKeys.activeIdName: 'v1',
          '${TransferKeys.dbKeyPrefix}v1': _packageDbKey,
          TransferKeys.hiveKeyName: base64Url.encode(_packageHiveKey),
        }),
        live: _Live(),
        appVersion: '1.7.0+34',
        workDir: Directory('${root.path}/old_work')..createSync(),
        now: () => DateTime.utc(2026, 12, 3, 8),
      ).export(code: code, outputDir: share);
    }

    setUp(() async {
      final code = TransferCode.generate(Random(5));
      await makePackageFromOldPhone(code);
      restoreService = service(_Keys(secure));
      // Yeni telefon boş: taşıma dosyası geri yüklenir.
      await restoreService.restore(package: package, code: code);
    });

    test('AYNI hesaba geri yükleme: izin taşınır (kullanıcının kendi seçimi) → '
        'ilk açılışta çökme raporu başlar', () async {
      await boot(owner: 'user-a');
      expect(HiveService.readCrashReportingEnabled(), isTrue);
      expect(sentryStarts, 1);
      expect(gateAtSentryStart, [true]);
    });

    test('BAŞKA hesaba geri yükleme: izin yeni telefona TAŞINMAZ; bayrak '
        'dosyayla gelse de çökme raporu başlamaz', () async {
      await boot(owner: 'user-b');
      expect(
        HiveService.readCrashReportingEnabled(),
        isTrue,
        reason: 'bayrak dosyayla gelir; engel hesap sahipliğidir',
      );
      expect(crashReportingAllowed(), isFalse);
      expect(sentryStarts, 0);
      expect(CrashReportingRuntime.isRunning, isFalse);
    });

    test(
      'oturum kapalıyken (hesap yok) taşınan izin geçerli sayılmaz',
      () async {
        await boot(owner: null);
        expect(sentryStarts, 0);
      },
    );
  });
}
