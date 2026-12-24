import 'dart:async';
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications_method_channel.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The platform interface comes with shared_preferences; only this test uses it.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'package:lifeos/app/di/onboarding_providers.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/app_lock_gate.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// L2-010 (LIFE-229A) · "dördüncü halka" erişim testi.
//
// Yol: Hive açılır, ama şifreli ana veri tabanı diskte DOLUYKEN anahtarı yoktur.
// `db_factory` LocalDataKeyMissingException fırlatır, `appDatabaseProvider`
// açılamamış örneği önbellekte tutar; kurtarma ekranındaki «Tekrar dene» ve
// sıfırlama o ölü örneğe rastlar. Buradaki soru: kullanıcı bu yola gerçek
// açılışla varabiliyor mu ve varınca #400'ün söz verdikleri tutuyor mu?
//
// Gerçek `BootScreen` + `BootPreparation` + `DbOpenGuard` + `appDatabaseProvider`
// + beyin açıcısı + `SecureWipeService` gerçek dizinlerde koşar. Taklitler:
// güvenli depo kanalı, yol sağlayıcı, SharedPreferences, mağaza; taşıma kapısı
// boş durumdaki yanıtını (`proceed`) sabit verir. Durum elle kurulmaz: gerçek
// ilk açılış yapılır, sonra anahtar deposu boşalır.
//
// «GERÇEK KÖK» testleri uygulamanın kendi kökünü (`LifeOSApp`) sürer: orada
// `BootScreen`in üstünde Navigator YOKTUR (L2-013-R1). Öbürleri `BootScreen`i
// sade bir `MaterialApp` altında kurar.

const _activeId = 'lifeos_db_active_key_id';
const _dbKeyPrefix = 'lifeos_db_key_';
const _hiveKey = 'lifeos_hive_encryption_key';

/// Gerçek IO beklemelerinin sınırı; koşul sağlanınca bekleme hemen biter.
const _budget = Duration(seconds: 60);

class _IdleSubscription extends Fake implements SubscriptionService {
  @override
  Future<void> initialize() async => starts++;
  static int starts = 0;
}

/// L2-021'in açılış adımı; başladığında sıfırlama işaretinin ne olduğunu yazar.
class _ObservedErase extends CaptureEraseRecovery {
  _ObservedErase(super._ref);
  static final seen = <String?>[];
  @override
  Future<void> start() async {
    seen.add(await FailureJournal.getWipeState());
    await super.start();
  }
}

/// Depo dolu: hiçbir ayar yazılamaz.
class _RefusingPreferences extends InMemorySharedPreferencesStore {
  _RefusingPreferences() : super.empty();
  @override
  Future<bool> setValue(String valueType, String key, Object value) async =>
      false;
}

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

Map<String, Uint8List> _bytes(Directory dir) => {
  for (final f in dir.listSync(recursive: true).whereType<File>())
    f.path.substring(dir.path.length): f.readAsBytesSync(),
};

bool _isDbKey(String key) => key == _activeId || key.startsWith(_dbKeyPrefix);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory root;
  late Directory documents;
  late Directory support;
  late PathProviderPlatform previousPaths;
  late Map<String, String> secure;
  late List<String> writes;
  late List<String> deletes;
  late int activeIdReads;
  late bool failKeyDeletion;
  late bool failDbKeyRead;

  /// Android anahtar deposu bozuk: eklenti her çağrıyı (silmeyi de) reddeder,
  /// ta ki bir çağrı bozuk deponun bırakılmasına izin verene dek.
  late bool keyStoreBroken;
  late bool keyStoreRepairable;

  /// Telefonda uygulamanın dışında duran izler.
  late int notificationCancels;
  late bool notificationsHang;
  late Map<String, Object?> widgetData;
  late bool dbKeyWrittenBeforeErasure;
  late AppLocalizations l10n;
  ProviderContainer? container;

  void resetProcessState() {
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    DbInstanceGuard.reset();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    resetProcessState();
    root = Directory.systemTemp.createTempSync('lifeos_fourth_path_');
    documents = Directory('${root.path}/documents')..createSync();
    support = Directory('${root.path}/support')..createSync();
    final cache = Directory('${root.path}/cache')..createSync();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(documents, cache, support);
    secure = {};
    writes = [];
    deletes = [];
    activeIdReads = 0;
    failKeyDeletion = false;
    failDbKeyRead = false;
    keyStoreBroken = false;
    keyStoreRepairable = true;
    notificationCancels = 0;
    notificationsHang = false;
    widgetData = {'summary': 'old-summary', 'date': 'old-date'};
    _ObservedErase.seen.clear();
    // Test makinesinde eklenti boş bir uygulama seçer; telefondaki konur.
    AwesomeNotificationsPlatform.instance = MethodChannelAwesomeNotifications();
    messenger.setMockMethodCallHandler(
      const MethodChannel('awesome_notifications'),
      (call) async {
        if (call.method == 'cancelAllNotifications') notificationCancels++;
        if (notificationsHang) await Completer<void>().future;
        return null;
      },
    );
    messenger.setMockMethodCallHandler(const MethodChannel('home_widget'), (
      call,
    ) async {
      if (call.method == 'saveWidgetData') {
        final args = call.arguments as Map;
        widgetData[args['id'] as String] = args['data'];
      }
      return true;
    });
    dbKeyWrittenBeforeErasure = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = Map<Object?, Object?>.from(
        (call.arguments as Map?) ?? const {},
      );
      final key = args['key'] as String?;
      if (keyStoreBroken) {
        final options = args['options'] as Map?;
        if (!keyStoreRepairable || options?['resetOnError'] != 'true') {
          throw PlatformException(code: 'Exception', message: 'BadPadding');
        }
        // Onarım ayrı ön ekle (asıl deponun ayarı değişmez) ve ancak veri
        // dosyaları gittikten sonra istenir.
        expect(options!['preferencesKeyPrefix'], 'lifeos_reset');
        expect(_bytes(documents), isEmpty);
        expect(_bytes(support).keys.where((k) => k.endsWith('.hive')), isEmpty);
        keyStoreBroken = false;
        secure.clear();
      }
      switch (call.method) {
        case 'read':
          if (key == _activeId) activeIdReads++;
          if (failDbKeyRead && _isDbKey(key!)) {
            throw PlatformException(code: '-25308', message: 'locked');
          }
          return secure[key];
        case 'write':
          writes.add(key!);
          if (_isDbKey(key) && !deletes.contains('*')) {
            dbKeyWrittenBeforeErasure = true;
          }
          secure[key] = args['value'] as String;
          return null;
        case 'delete':
          deletes.add(key!);
          secure.remove(key);
          return null;
        case 'deleteAll':
          if (failKeyDeletion) throw PlatformException(code: 'keystore-down');
          deletes.add('*');
          secure.clear();
          return null;
        case 'readAll':
          return Map.of(secure);
        default:
          return null;
      }
    });
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  tearDown(() async {
    await Hive.close();
    messenger.setMockMethodCallHandler(channel, null);
    for (final name in ['awesome_notifications', 'home_widget']) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
    PathProviderPlatform.instance = previousPaths;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    resetProcessState();
    root.deleteSync(recursive: true);
  });

  final ready = find.text('ready-fixture');
  final recovery = find.byType(RecoveryScreen);

  /// Gerçek kökte açılış bitti: `BootScreen` artık uygulamanın kendisini kurar.
  final appOpened = find.byType(AppLockGate);

  /// [condition] sağlanana dek hem gerçek zaman hem ekran ilerler.
  Future<void> pumpUntil(
    WidgetTester tester,
    bool Function() condition,
    String reason,
  ) async {
    final clock = Stopwatch()..start();
    while (!condition() && clock.elapsed < _budget) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(condition(), isTrue, reason: '$reason (${clock.elapsed})');
    expect(tester.takeException(), isNull);
  }

  /// Sahte zamanda başlamış yazıların bitmesi için ekran pompalanarak beklenir.
  Future<void> pumpFuture(WidgetTester tester, Future<Object?> future) async {
    var done = false;
    Object? failure;
    future.then<void>(
      (_) => done = true,
      onError: (Object e) {
        failure = e;
        done = true;
      },
    );
    await pumpUntil(tester, () => done, 'işlem bitmedi');
    expect(failure, isNull);
  }

  /// Uygulamayı gerçek kökle (`main.dart`) aynı sırada açar: önce beyin
  /// açıcısı, sonra silme köprüsü, sonra gerçek `BootScreen`. [realRoot]:
  /// `BootScreen`i uygulamanın kendi kökü (`LifeOSApp`) kurar.
  Future<void> launch(
    WidgetTester tester, {
    bool realRoot = false,
    Size size = const Size(900, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final brain = await openEncryptedBrainDatabase();
      final scope = container = ProviderContainer(
        overrides: [
          ...persistentBrainOverrides(
            brain.db,
            mode: brain.mode,
            reopen: openEncryptedBrainDatabase,
          ),
          transferBootGateProvider.overrideWithValue(
            () async => TransferGateOutcome.proceed,
          ),
          subscriptionServiceProvider.overrideWithValue(_IdleSubscription()),
          captureEraseRecoveryProvider.overrideWith(_ObservedErase.new),
        ],
      );
      scope.read(privateDataErasureProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: scope,
          child: realRoot
              ? const LifeOSApp()
              : const MaterialApp(
                  locale: Locale('en'),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: BootScreen(
                    child: Scaffold(body: Text('ready-fixture')),
                  ),
                ),
        ),
      );
    });
  }

  /// Süreç ölür; diskteki dosyalar ve (taklit) güvenli depo kalır.
  Future<void> killProcess(WidgetTester tester) async {
    final old = container;
    if (old == null) return;
    container = null;
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFuture(tester, old.read(brainPersistenceOwnerProvider)!.close());
    if (old.exists(appDatabaseProvider)) {
      await pumpFuture(tester, old.read(appDatabaseProvider).close());
    }
    old.dispose();
    await pumpFuture(tester, Hive.close());
    resetProcessState();
  }

  /// Platform bayrağı ve açık kaynaklar gövdenin SONUNDA bırakılır
  /// (flutter_test değişmezleri `tearDown`dan önce denetler).
  void appTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await body(tester);
      } finally {
        await killProcess(tester);
        // Silme sırasının sonu (statik Future) bu testin sahte zamanında
        // doğduysa sonraki testin silmesi onu sonsuza dek bekler. Sıraya
        // gerçek zamanda boş bir halka eklenir (yalnız düzenek; ürün değil).
        late Future<void> tail;
        await tester.runAsync(() async {
          tail = BackupLifecycle.wipe(() async {});
        });
        await pumpFuture(tester, tail);
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  /// Gerçek ilk açılış: anahtarlar üretilir, veri tabanına ayırt edilebilir bir
  /// satır yazılır, süreç kapanır.
  Future<void> firstLaunchWithData(WidgetTester tester) async {
    await launch(tester);
    await pumpUntil(tester, () => ready.evaluate().isNotEmpty, 'ilk açılış');
    final db = container!.read(appDatabaseProvider);
    await pumpFuture(
      tester,
      db.customStatement('CREATE TABLE l2010_probe (body TEXT)'),
    );
    await pumpFuture(
      tester,
      db.customStatement("INSERT INTO l2010_probe VALUES ('old-data')"),
    );
    final brain = container!.read(brainPersistenceOwnerProvider)!.database;
    await pumpFuture(
      tester,
      brain.customStatement('CREATE TABLE l2013_probe (body TEXT)'),
    );
    await pumpFuture(
      tester,
      brain.customStatement("INSERT INTO l2013_probe VALUES ('old-brain')"),
    );
    await killProcess(tester);
    expect(
      File('${documents.path}/lifeos_encrypted.sqlite').lengthSync(),
      greaterThan(0),
      reason: 'önkoşul: dolu şifreli veri tabanı',
    );
    expect(
      secure.keys,
      containsAll([_activeId, '${_dbKeyPrefix}v1', _hiveKey]),
    );
    writes.clear();
    deletes.clear();
    _ObservedErase.seen.clear();
    dbKeyWrittenBeforeErasure = false;
  }

  /// Soğuk açılış kurtarma ekranına varır; hata gerçekten veri tabanı kolunda
  /// ve nedeni kayıp anahtardır.
  Future<void> expectFourthPath(
    WidgetTester tester, {
    bool realRoot = false,
    Size size = const Size(900, 2400),
  }) async {
    final hiveKeyBefore = secure.containsKey(_hiveKey);
    await launch(tester, realRoot: realRoot, size: size);
    await pumpUntil(
      tester,
      () => recovery.evaluate().isNotEmpty,
      'kurtarma ekranı gelmedi',
    );
    expect(ready, findsNothing);
    // Bütün anahtarlar yitikse Hive kapalı kalır, kendine anahtar üretmez
    // (LIFE-228); veri tabanı kolu yine gerçek nedeni söyler.
    expect(HiveService.isInitialized, hiveKeyBefore, reason: 'Hive kolu');
    final screen = tester.widget<RecoveryScreen>(recovery);
    expect(screen.status, DbBootStatus.failedUnknown);
    expect(
      screen.error,
      isA<LocalDataKeyMissingException>().having(
        (e) => e.store,
        'store',
        'sqlcipher',
      ),
    );
    expect(container!.exists(appDatabaseProvider), isTrue);
    expect(
      find.text(l10n.sysRecoveryKeyMissingBodyAndroid(l10n.xferFeatureName)),
      findsOneWidget,
      reason: 'ekran gerçek nedeni söyler',
    );
    expect(find.byKey(const ValueKey('recovery-transfer-entry')), findsOne);
  }

  final retryButton = find.widgetWithText(FilledButton, 'Try again');

  /// Sıfırlama yarım kaldıysa birincil düğme yeniden denemenin SİLDİĞİNİ söyler.
  final resumeReset = find.widgetWithText(FilledButton, 'RESET EVERYTHING');

  /// «Tekrar dene»: yeniden deneme anahtarı YENİDEN okuyana ve ekran
  /// yerleşene dek beklenir (kurtarma ekranı zaten görünürdü).
  Future<void> tapRetry(WidgetTester tester) async {
    final before = activeIdReads;
    await tester.tap(retryButton);
    await tester.pump();
    await pumpUntil(
      tester,
      () =>
          activeIdReads > before &&
          (recovery.evaluate().isNotEmpty ||
              ready.evaluate().isNotEmpty ||
              appOpened.evaluate().isNotEmpty),
      'yeniden deneme bitmedi',
    );
  }

  Future<void> openResetDialog(WidgetTester tester) async {
    await tester.tap(
      find.widgetWithText(TextButton, l10n.sysRecoveryResetLocalDestructive),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> openTypedConfirmation(WidgetTester tester) async {
    await openResetDialog(tester);
    await tester.tap(find.text(l10n.sysRecoveryResetEverything));
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> resetViaScreen(WidgetTester tester) async {
    await openTypedConfirmation(tester);
    await tester.enterText(find.byType(TextField), 'RESET');
    await tester.pump();
    await tester.tap(find.text(l10n.sysRecoveryConfirm));
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<List<Object?>> probeRows(WidgetTester tester) async {
    final rows = <Object?>[];
    await pumpFuture(
      tester,
      container!
          .read(appDatabaseProvider)
          .customSelect('SELECT body FROM l2010_probe')
          .get()
          .then((r) => rows.addAll(r.map((row) => row.data['body']))),
    );
    return rows;
  }

  /// Kurulum ekranının gerçek kaydı: önce Drift, sonra Hive önbelleği.
  Future<void> completeOnboarding(WidgetTester tester) async {
    await pumpFuture(
      tester,
      container!.read(onboardingRepositoryProvider).complete(),
    );
    expect(HiveService.readOnboardingCompleted(), isTrue);
  }

  void loseDbKeyOnly() => secure.removeWhere((k, _) => _isDbKey(k));

  for (final (name, hiveKeyKept) in [
    ('yalnız veri tabanı anahtarı yok', true),
    ('anahtar deposu tümden boş (P5-9)', false),
  ]) {
    appTest('erişim · $name: kurtarma ekranı çıkar; «Tekrar dene» ve vazgeçilen '
        'sıfırlama DB anahtarı üretmez, hiçbir şey silmez', (tester) async {
      await firstLaunchWithData(tester);
      final oldBoxes = _bytes(support);
      final oldDatabases = _bytes(documents);
      final oldErasure = BackupLifecycle.erasureRevision;
      hiveKeyKept ? loseDbKeyOnly() : secure.clear();

      await expectFourthPath(tester);
      // Sayaç bu nedeni saysaydı 4. açılış genel hataya düşerdi (sınır 3).
      for (var i = 0; i < 4; i++) {
        await tapRetry(tester);
      }
      expect(await tester.runAsync(FailureJournal.getRetryCount), 0);
      expect(recovery, findsOneWidget);
      expect(
        tester.widget<RecoveryScreen>(recovery).error,
        isA<LocalDataKeyMissingException>(),
        reason: 'yeniden deneme nedeni örtmez, sayaç genel hataya düşürmez',
      );

      // Vazgeçme: ilk soruda, yazarak onayda, ve yanlış sözcükle.
      await openResetDialog(tester);
      await tester.tap(find.text(l10n.sysRecoveryCancel));
      await tester.pump(const Duration(milliseconds: 300));
      await openTypedConfirmation(tester);
      await tester.tap(find.text(l10n.sysRecoveryCancel).last);
      await tester.pump(const Duration(milliseconds: 300));
      await openTypedConfirmation(tester);
      await tester.enterText(find.byType(TextField), 'reset');
      await tester.tap(find.text(l10n.sysRecoveryConfirm));
      await tester.pump(const Duration(milliseconds: 300));

      expect(recovery, findsOneWidget);
      expect(writes, isEmpty, reason: 'ne Hive ne DB anahtarı üretilir');
      expect(secure.keys.where(_isDbKey), isEmpty);
      expect(deletes, isEmpty, reason: 'güvenli depodan silme yok');
      final databases = _bytes(documents);
      expect(databases.keys.toSet(), oldDatabases.keys.toSet());
      for (final entry in oldDatabases.entries) {
        expect(databases[entry.key], entry.value, reason: entry.key);
      }
      expect(BackupLifecycle.erasureRevision, oldErasure, reason: 'silme yok');
      // Açılışın kendi günlüğü iki sistem kutusunu yazar; öbürleri aynı kalır.
      final boxes = _bytes(support);
      expect(boxes.keys, containsAll(oldBoxes.keys));
      for (final entry in oldBoxes.entries) {
        if (entry.key == '/app_meta.hive' ||
            entry.key == '/app_health_logs.hive') {
          continue;
        }
        expect(boxes[entry.key], entry.value, reason: entry.key);
      }
      expect(await tester.runAsync(FailureJournal.getWipeState), isNull);
    });
  }

  appTest('«Tekrar dene» · anahtar geri gelince eski veri açılır', (
    tester,
  ) async {
    await firstLaunchWithData(tester);
    final saved = Map.of(secure);
    loseDbKeyOnly();
    final oldDatabases = _bytes(documents);
    await expectFourthPath(tester);
    await tapRetry(tester);
    final untouched = _bytes(documents);
    expect(untouched.keys.toSet(), oldDatabases.keys.toSet());
    for (final entry in oldDatabases.entries) {
      expect(untouched[entry.key], entry.value, reason: entry.key);
    }

    secure.addAll(saved);
    await tapRetry(tester);

    expect(ready, findsOneWidget, reason: 'önbellekteki ölü örnek kullanılmaz');
    expect(await probeRows(tester), ['old-data']);
    expect(writes, isEmpty);
    expect(deletes, isEmpty);
    // Beyin deposu `main()`de anahtarsızken bellek içine düşmüştü; yeniden
    // deneme onu da kalıcı deposuna döndürür.
    expect(
      container!.read(brainPersistenceOwnerProvider)!.mode,
      BrainStorageMode.encrypted,
    );
    expect(
      container!.read(brainStorageModeProvider),
      BrainStorageMode.encrypted,
    );
    final brainRows = <Object?>[];
    await pumpFuture(
      tester,
      container!
          .read(brainPersistenceOwnerProvider)!
          .database
          .customSelect('SELECT body FROM l2013_probe')
          .get()
          .then((r) => brainRows.addAll(r.map((row) => row.data['body']))),
    );
    expect(brainRows, ['old-brain'], reason: 'eski beyin kaydı okunur');
  });

  /// Vazgeçilen her adımdan sonra: ekran yerinde, hiçbir şey silinmedi.
  void expectNothingErased(
    Map<String, Uint8List> oldDatabases,
    int oldErasure,
  ) {
    expect(find.byType(AlertDialog), findsNothing);
    expect(recovery, findsOneWidget);
    expect(BackupLifecycle.erasureRevision, oldErasure);
    expect(deletes, isEmpty);
    expect(secure.keys.where(_isDbKey), isEmpty);
    final databases = _bytes(documents);
    expect(databases.keys.toSet(), oldDatabases.keys.toSet());
    for (final entry in oldDatabases.entries) {
      expect(databases[entry.key], entry.value, reason: entry.key);
    }
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  // L2-013-R1: `LifeOSApp`, `BootScreen`i `MaterialApp.router(builder:)` içinde,
  // yani uygulamanın Navigator'ının ÜSTÜNDE kurar. Onay pencereleri yine açılır.
  appTest('GERÇEK KÖK · sıfırlama onayı iki adımda açılır; vazgeçme, sistem '
      'geri tuşu ve yanlış sözcük hiçbir şey silmez', (tester) async {
    var systemPops = 0;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') systemPops++;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await firstLaunchWithData(tester);
    loseDbKeyOnly();
    final oldDatabases = _bytes(documents);
    final oldErasure = BackupLifecycle.erasureRevision;
    await expectFourthPath(tester, realRoot: true);
    await tapRetry(tester);
    expect(recovery, findsOneWidget);

    Future<void> firstStep(Future<void> Function() leave) async {
      await openResetDialog(tester);
      expect(find.text(l10n.sysRecoveryResetWarning), findsOneWidget);
      expect(find.text(l10n.sysRecoveryResetIrreversible), findsOneWidget);
      await leave();
      await tester.pump(const Duration(milliseconds: 300));
      expectNothingErased(oldDatabases, oldErasure);
    }

    // İkinci adımda doğru sözcük yazılmış olsa bile vazgeçme silmez.
    Future<void> secondStep(Future<void> Function() leave) async {
      await openTypedConfirmation(tester);
      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'RESET');
      await leave();
      await tester.pump(const Duration(milliseconds: 300));
      expectNothingErased(oldDatabases, oldErasure);
    }

    for (final step in [firstStep, secondStep]) {
      await step(() => tester.tap(find.text(l10n.sysRecoveryCancel).last));
      await step(() => systemBack(tester));
      await step(() => tester.tapAt(const Offset(5, 5)));
    }
    await secondStep(() async {
      await tester.enterText(find.byType(TextField), 'reset');
      await tester.tap(find.text(l10n.sysRecoveryConfirm));
    });

    expect(systemPops, 0, reason: 'geri tuşu yalnız pencereyi kapatır');
    // Pencere yokken geri tuşu eskisi gibi sisteme gider (tutsaklık yok).
    await systemBack(tester);
    expect(systemPops, 1);
    expectNothingErased(oldDatabases, oldErasure);
    expect(await tester.runAsync(FailureJournal.getWipeState), isNull);
  });

  appTest('GERÇEK KÖK · onaylanan sıfırlama temiz uygulamayı açar, kayıt hemen '
      'yazılır ve kapat-açta durur', (tester) async {
    await firstLaunchWithData(tester);
    secure.clear();
    secure['leftover'] = 'x';
    await expectFourthPath(tester, realRoot: true);
    final startsBefore = _IdleSubscription.starts;

    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => appOpened.evaluate().isNotEmpty,
      'sıfırlamadan sonra açılış',
    );

    expect(recovery, findsNothing);
    expect(
      _IdleSubscription.starts,
      greaterThan(startsBefore),
      reason: 'mağaza dinleyicisi sıfırlamadan sonra yeniden kurulur',
    );
    expect(secure.containsKey('leftover'), isFalse);
    expect(dbKeyWrittenBeforeErasure, isFalse, reason: 'önce eski veri gider');
    expect(notificationCancels, 1, reason: 'eski hatırlatmalar susar');
    expect(widgetData, {'summary': null, 'date': null, 'owner': null});
    expect(secure.keys, contains('${_dbKeyPrefix}v1'));
    expect(await tester.runAsync(FailureJournal.getWipeState), 'completed');
    expect(HiveService.isInitialized, isTrue);
    expect(HiveService.readOnboardingCompleted(), isFalse);
    await completeOnboarding(tester);
    expect(
      container!.read(brainPersistenceOwnerProvider)!.mode,
      BrainStorageMode.encrypted,
    );

    await killProcess(tester);
    await launch(tester);
    await pumpUntil(tester, () => ready.evaluate().isNotEmpty, 'kapat-aç');
    expect(HiveService.readOnboardingCompleted(), isTrue);
  });

  for (final (name, restart) in [
    ('ekrandaki düğme silmeyi tamamlar', false),
    ('uygulama ölüp yeniden açılınca silme tamamlanır', true),
  ]) {
    appTest('GERÇEK KÖK · silme ortada kalır: ekran söyler, $name', (
      tester,
    ) async {
      await firstLaunchWithData(tester);
      loseDbKeyOnly();
      await expectFourthPath(tester, realRoot: true);

      failKeyDeletion = true;
      await resetViaScreen(tester);
      await pumpUntil(
        tester,
        () => find.byType(SnackBar).evaluate().isNotEmpty,
        'silme hatası söylenmedi',
      );
      expect(recovery, findsOneWidget);
      // «Ayrıntılar» penceresi de bir Navigator ister (L2-013).
      await tester.pump(const Duration(milliseconds: 750));
      await tester.tap(find.text(l10n.appFailureDetailsLabel));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('failure-details-raw')), findsOneWidget);
      await systemBack(tester);
      expect(find.byKey(const ValueKey('failure-details-raw')), findsNothing);
      expect(recovery, findsOneWidget, reason: 'yalnız pencere kapanır');
      expect(resumeReset, findsOneWidget, reason: 'ekran yeniden kullanılır');
      expect(await tester.runAsync(FailureJournal.getWipeState), 'started');
      expect(secure.keys.where(_isDbKey), isEmpty, reason: 'yeni anahtar yok');

      expect(_ObservedErase.seen, isEmpty, reason: 'sıfırlama önce biter');
      failKeyDeletion = false;
      // İlk denemeden sonra yeniden yazılmış olsunlar: sürdürülen silme de
      // kendisi temizler.
      notificationCancels = 0;
      widgetData = {'summary': 'old-summary', 'date': 'old-date'};
      final startsBefore = _IdleSubscription.starts;
      if (restart) {
        await killProcess(tester);
        await launch(tester, realRoot: true);
      } else {
        await tester.tap(resumeReset);
        await tester.pump();
      }
      await pumpUntil(
        tester,
        () => appOpened.evaluate().isNotEmpty,
        'silme sürdürülmedi',
      );
      expect(deletes, contains('*'), reason: 'silme sürdürüldü');
      expect(notificationCancels, 1);
      expect(widgetData, {'summary': null, 'date': null, 'owner': null});
      expect(_ObservedErase.seen, [
        'completed',
      ], reason: 'yarım kayıt silmeleri ancak sıfırlama bitince ele alınır');
      // Silmeden sonraki kurulum; soğuk açılışta ondan önce bir de
      // `LifeOSApp`in (silmenin kapattığı) ilk kurulumu.
      await pumpUntil(
        tester,
        () => _IdleSubscription.starts - startsBefore == (restart ? 2 : 1),
        'mağaza dinleyicisi silmeden sonra yeniden kurulmadı',
      );
      expect(await tester.runAsync(FailureJournal.getWipeState), 'completed');
      expect(HiveService.isInitialized, isTrue);
      await completeOnboarding(tester);
    });
  }

  appTest(
    'GERÇEK KÖK · ekran okuyucu: iki onay okunur, arkadaki ekran okunmaz',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await firstLaunchWithData(tester);
        loseDbKeyOnly();
        await expectFourthPath(tester, realRoot: true);
        expect(find.semantics.byLabel(l10n.sysRecoveryRetry), findsOneWidget);
        await openResetDialog(tester);
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.bySemanticsLabel(
            RegExp(RegExp.escape(l10n.sysRecoveryResetWarning)),
          ),
          findsOneWidget,
        );
        expect(
          tester.getSemantics(find.text(l10n.sysRecoveryResetEverything)),
          isSemantics(isButton: true, hasTapAction: true),
        );
        expect(
          find.semantics.byLabel(l10n.sysRecoveryRetry),
          findsNothing,
          reason: 'pencere açıkken arkadaki ekran okunmaz',
        );
        await tester.tap(find.text(l10n.sysRecoveryResetEverything));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.bySemanticsLabel(
            RegExp(RegExp.escape(l10n.sysRecoveryTypeToConfirm('RESET'))),
          ),
          findsOneWidget,
        );
        expect(
          tester.getSemantics(find.byType(EditableText)).label,
          contains(l10n.sysRecoveryConfirmTitle),
          reason: 'yazı alanının adı vardır',
        );
        for (final action in [
          l10n.sysRecoveryCancel,
          l10n.sysRecoveryConfirm,
        ]) {
          expect(
            tester.getSemantics(find.text(action)),
            isSemantics(isButton: true, hasTapAction: true),
          );
        }
      } finally {
        semantics.dispose();
      }
    },
  );

  appTest(
    'GERÇEK KÖK · küçük ekran, 2 kat yazı: iki onayın da metninin tamamına '
    'ulaşılır, sıfırlama biter',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await firstLaunchWithData(tester);
      loseDbKeyOnly();
      await expectFourthPath(
        tester,
        realRoot: true,
        size: const Size(360, 640),
      );
      await tester.ensureVisible(
        find.text(l10n.sysRecoveryResetLocalDestructive),
      );
      await tester.pump();
      await openResetDialog(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'ilk onay taşmaz');
      final lastLine = find.text(l10n.sysRecoveryResetIrreversible);
      await tester.ensureVisible(lastLine);
      await tester.pump();
      expect(lastLine.hitTestable(), findsOneWidget, reason: 'sonuna inilir');
      await tester.tap(find.text(l10n.sysRecoveryResetEverything));
      await tester.pump(const Duration(milliseconds: 300));
      // Klavye açık: `autofocus` alanı gerçek telefonda onu hemen açar.
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'ikinci onay sığar');
      await tester.enterText(find.byType(TextField), 'RESET');
      await tester.pump();
      await tester.tap(find.text(l10n.sysRecoveryConfirm));
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      tester.view.reset();
      await pumpUntil(
        tester,
        () => appOpened.evaluate().isNotEmpty,
        'sıfırlamadan sonra açılış',
      );
      expect(HiveService.isInitialized, isTrue);
    },
  );

  final resetEntry = find.text('Reset local data (destructive)');
  final transferEntry = find.byKey(const ValueKey('recovery-transfer-entry'));

  Future<void> reachRecovery(WidgetTester tester) async {
    await launch(tester, realRoot: true);
    await pumpUntil(
      tester,
      () => recovery.evaluate().isNotEmpty,
      'kurtarma ekranı gelmedi',
    );
  }

  /// Dokunuştan sonra yükleme ekranı gelir; yeni sonuç ekranı beklenir.
  Future<void> retryUntilSettled(WidgetTester tester) async {
    final boots = BootScreen.debugBootsStarted;
    await tester.tap(retryButton);
    await tester.pump();
    expect(BootScreen.debugBootsStarted, boots + 1, reason: 'deneme başladı');
    await pumpUntil(
      tester,
      () =>
          !BootScreen.debugBootBusy &&
          (recovery.evaluate().isNotEmpty || appOpened.evaluate().isNotEmpty),
      'yeniden deneme bitmedi',
    );
  }

  Future<void> expectOldDataOpen(WidgetTester tester) async {
    expect(appOpened, findsOneWidget);
    expect(await probeRows(tester), ['old-data']);
    expect(deletes, isEmpty);
    expect(await tester.runAsync(FailureJournal.getRetryCount), 0);
  }

  // Sayılan üç hatadan sonra veri tabanı bir daha HİÇ denenmiyordu.
  for (final (name, byRestart) in [
    ('«Tekrar dene»', false),
    ('uygulamayı yeniden açmak', true),
  ]) {
    appTest(
      'GERÇEK KÖK · anahtar deposu geçici okunamıyor: sıfırlama önerilmez; '
      'beş hatadan sonra bile $name veriyi açar',
      (tester) async {
        await firstLaunchWithData(tester);
        failDbKeyRead = true;
        await reachRecovery(tester);
        for (var i = 0; i < 4; i++) {
          await retryUntilSettled(tester);
        }
        expect(recovery, findsOneWidget);
        expect(find.text(l10n.sysRecoveryKeyAccessUnavailable), findsOneWidget);
        expect(resetEntry, findsNothing);
        expect(transferEntry, findsNothing);

        failDbKeyRead = false;
        if (byRestart) {
          await killProcess(tester);
          await launch(tester, realRoot: true);
          await pumpUntil(
            tester,
            () => appOpened.evaluate().isNotEmpty,
            'yeni açılış denemedi',
          );
        } else {
          await retryUntilSettled(tester);
        }
        await expectOldDataOpen(tester);
      },
    );
  }

  appTest('GERÇEK KÖK · geri dönüş kopyası yazılamıyor (yer yok): sıfırlama '
      'önerilmez; yer açılınca «Tekrar dene» veriyi açar', (tester) async {
    await firstLaunchWithData(tester);
    await launch(tester);
    await pumpUntil(tester, () => ready.evaluate().isNotEmpty, 'açılış');
    await pumpFuture(
      tester,
      container!
          .read(appDatabaseProvider)
          .customStatement('PRAGMA user_version = 21'),
    );
    await killProcess(tester);
    // Kopyanın yazılacağı yol dolu bir dizin: gerçek `copySync` düşer.
    final blocker = Directory(
      '${documents.path}/${FinanceRollbackPoint.fileName}.tmp/x',
    )..createSync(recursive: true);

    await reachRecovery(tester);
    for (var i = 0; i < 3; i++) {
      await retryUntilSettled(tester);
    }
    expect(
      tester.widget<RecoveryScreen>(recovery).error,
      isA<FinanceRollbackPointUnavailable>().having(
        (e) => e.toString(),
        'neden',
        contains('copy: '),
      ),
    );
    expect(find.text(l10n.sysRecoveryTemporaryFault), findsOneWidget);
    expect(find.text(l10n.sysRecoverySecurityWarning), findsNothing);
    expect(resetEntry, findsNothing);

    blocker.parent.deleteSync(recursive: true);
    await retryUntilSettled(tester);
    await expectOldDataOpen(tester);
  });

  appTest('karşı örnek · GERÇEK KÖK · bozuk veri tabanı: önce «Tekrar dene», '
      'altında uyarısıyla sıfırlama durur', (tester) async {
    await firstLaunchWithData(tester);
    File(
      '${documents.path}/lifeos_encrypted.sqlite',
    ).writeAsBytesSync(List<int>.generate(8192, (i) => (i * 31) & 0xFF));
    await reachRecovery(tester);
    expect(retryButton, findsOneWidget);
    expect(resetEntry, findsOneWidget);
    expect(find.text(l10n.sysRecoveryKeyMissingResetNote), findsOneWidget);
    expect(
      tester.getTopLeft(resetEntry).dy,
      greaterThan(tester.getBottomLeft(retryButton).dy),
    );
  });

  // Yarım kalmış sıfırlama sürerken geri yükleme önerilirse, sonraki açılış
  // geri yüklenen veriyi siler.
  appTest('GERÇEK KÖK · yarım kalmış sıfırlamada geri yükleme önerilmez, '
      'yeniden açılışta da', (tester) async {
    await firstLaunchWithData(tester);
    loseDbKeyOnly();
    await expectFourthPath(tester, realRoot: true);
    expect(transferEntry, findsOneWidget);

    failKeyDeletion = true;
    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => find.byType(SnackBar).evaluate().isNotEmpty,
      'silme hatası söylenmedi',
    );
    void expectOnlyResume() {
      expect(transferEntry, findsNothing);
      expect(retryButton, findsNothing);
      expect(resetEntry, findsNothing);
      expect(resumeReset, findsOneWidget);
      expect(find.text(l10n.sysRecoveryResetUnfinished), findsOneWidget);
      expect(find.text(l10n.sysRecoverySecurityWarning), findsNothing);
      expect(find.text(l10n.sysRecoveryKeyMissingResetNote), findsOneWidget);
    }

    expectOnlyResume();
    await killProcess(tester);
    await reachRecovery(tester);
    expectOnlyResume();

    failKeyDeletion = false;
    await tester.tap(resumeReset);
    await tester.pump();
    await pumpUntil(
      tester,
      () => appOpened.evaluate().isNotEmpty,
      'silme sürdürülmedi',
    );
    expect(await tester.runAsync(FailureJournal.getWipeState), 'completed');
  });

  Future<void> relaunch(WidgetTester tester) async {
    await killProcess(tester);
    await reachRecovery(tester);
  }

  final persistsText = find.textContaining('on several starts');

  void expectOnlyRetry() {
    expect(retryButton, findsOneWidget);
    expect(persistsText, findsNothing);
    expect(resetEntry, findsNothing);
    expect(deletes, isEmpty);
  }

  appTest(
    'GERÇEK KÖK · anahtar deposu üç açılışta da okunamıyor: «Tekrar dene» '
    'yine çözmezse metin değişir ve sıfırlama önerilir; sözcük yazılmadan '
    'silinmez, deposu düzelince veri açılır',
    (tester) async {
      await firstLaunchWithData(tester);
      final oldDatabases = _bytes(documents);
      final oldErasure = BackupLifecycle.erasureRevision;
      failDbKeyRead = true;
      // Tek açılışta ne kadar denenirse denensin kalıcı sayılmaz.
      await reachRecovery(tester);
      for (var i = 0; i < 4; i++) {
        await retryUntilSettled(tester);
      }
      expectOnlyRetry();
      await relaunch(tester);
      await retryUntilSettled(tester);
      expectOnlyRetry();
      // Üçüncü açılış: bu oturumda henüz denenmedi.
      await relaunch(tester);
      expectOnlyRetry();

      await retryUntilSettled(tester);
      expect(persistsText, findsOneWidget);
      expect(retryButton, findsOneWidget, reason: 'birincil yol yine denemek');
      expect(resetEntry, findsOneWidget);
      expect(find.text(l10n.sysRecoveryKeyMissingResetNote), findsOneWidget);
      expect(transferEntry, findsNothing, reason: 'veri yerinde duruyor');

      await openTypedConfirmation(tester);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textCapitalization, TextCapitalization.characters);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      await tester.enterText(find.byType(TextField), 'reset');
      await tester.tap(find.text(l10n.sysRecoveryConfirm));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AlertDialog), findsNothing);
      expect(BackupLifecycle.erasureRevision, oldErasure);
      expect(deletes, isEmpty);
      final databases = _bytes(documents);
      for (final entry in oldDatabases.entries) {
        expect(databases[entry.key], entry.value, reason: entry.key);
      }

      failDbKeyRead = false;
      await retryUntilSettled(tester);
      await expectOldDataOpen(tester);

      // İyi bir açılış sayacı sıfırlar.
      failDbKeyRead = true;
      await relaunch(tester);
      await retryUntilSettled(tester);
      expectOnlyRetry();
    },
  );

  appTest('GERÇEK KÖK · Android anahtar deposu kalıcı bozuk: yazarak onaylanan '
      'sıfırlama biter ve uygulama temiz açılır', (tester) async {
    await firstLaunchWithData(tester);
    keyStoreBroken = true;
    await reachRecovery(tester);
    await relaunch(tester);
    await relaunch(tester);
    await retryUntilSettled(tester);
    expect(persistsText, findsOneWidget);
    expect(keyStoreBroken, isTrue, reason: 'onaysız hiçbir şey bırakılmaz');

    await tester.ensureVisible(resetEntry);
    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => appOpened.evaluate().isNotEmpty,
      'bozuk depoyla sıfırlama bitmedi',
    );
    expect(await tester.runAsync(FailureJournal.getWipeState), 'completed');
    expect(secure.keys, containsAll([_activeId, _hiveKey]));
    await completeOnboarding(tester);
  });

  appTest('karşı örnek · depo onarılamıyor: sıfırlama bitmiş sayılmaz, ekran '
      'yarım kaldığını söyler', (tester) async {
    await firstLaunchWithData(tester);
    loseDbKeyOnly();
    await expectFourthPath(tester, realRoot: true);
    keyStoreBroken = true;
    keyStoreRepairable = false;
    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => find.byType(SnackBar).evaluate().isNotEmpty,
      'silme hatası söylenmedi',
    );
    expect(await tester.runAsync(FailureJournal.getWipeState), 'started');
    expect(find.text(l10n.sysRecoveryResetUnfinished), findsOneWidget);
    expect(persistsText, findsNothing);
    keyStoreBroken = false;
  });

  // Silme başladıktan sonra beyin açıcısı koşsaydı, silinemeyen eski Hive
  // dosyalarının yanına yeni bir anahtar yazardı.
  appTest('GERÇEK KÖK · bütün anahtarlar yitik, Hive dosyası silinemiyor: yeni '
      'anahtar yazılmaz, engel kalkınca sıfırlama biter', (tester) async {
    await launch(tester);
    await pumpUntil(tester, () => ready.evaluate().isNotEmpty, 'ilk açılış');
    await pumpFuture(tester, HiveService.writeSecureSetting('persona', 'x'));
    await killProcess(tester);
    secure.clear();
    await reachRecovery(tester);
    expect(HiveService.isInitialized, isFalse, reason: 'Hive kapalı');
    writes.clear();
    final blocker = Directory('${support.path}/blocked.hive')..createSync();

    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => find.byType(SnackBar).evaluate().isNotEmpty,
      'silme hatası söylenmedi',
    );
    expect(writes, isEmpty);
    expect(secure, isEmpty);
    expect(await tester.runAsync(FailureJournal.getWipeState), 'started');

    // Yeni süreç: beyin açıcısı `main()`de, sıfırlama sürdürülmeden önce koşar.
    await killProcess(tester);
    await reachRecovery(tester);
    expect(writes, isEmpty, reason: 'soğuk açılış da anahtar üretmez');
    expect(secure, isEmpty);

    blocker.deleteSync();
    await tester.tap(resumeReset);
    await tester.pump();
    await pumpUntil(
      tester,
      () => appOpened.evaluate().isNotEmpty,
      'silme sürdürülmedi',
    );
    expect(HiveService.isInitialized, isTrue);
    expect(await tester.runAsync(FailureJournal.getWipeState), 'completed');
    expect(
      container!.read(brainPersistenceOwnerProvider)!.mode,
      BrainStorageMode.encrypted,
    );
  });

  appTest('GERÇEK KÖK · bildirim eklentisi hiç yanıt vermese de sıfırlama '
      'biter', (tester) async {
    await firstLaunchWithData(tester);
    loseDbKeyOnly();
    await expectFourthPath(tester, realRoot: true);
    notificationsHang = true;
    await resetViaScreen(tester);
    // Sınır ekranın (sahte) zamanıyla işler.
    for (var i = 0; i < 40 && notificationCancels == 0; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }
    expect(notificationCancels, 1);
    await tester.pump(const Duration(seconds: 6));
    await pumpUntil(
      tester,
      () => appOpened.evaluate().isNotEmpty,
      'takılan eklenti silmeyi durdurdu',
    );
    expect(await tester.runAsync(FailureJournal.getWipeState), 'completed');
  });

  appTest('GERÇEK KÖK · silmeden duran sıfırlama: veri yerinde, sıfırlama yine '
      'önerilir', (tester) async {
    await firstLaunchWithData(tester);
    failDbKeyRead = true;
    await reachRecovery(tester);
    await relaunch(tester);
    await relaunch(tester);
    await retryUntilSettled(tester);
    final oldDatabases = _bytes(documents);
    final store = _RefusingPreferences();
    final previousStore = SharedPreferencesStorePlatform.instance;
    SharedPreferencesStorePlatform.instance = store;
    await tester.ensureVisible(resetEntry);
    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => find.byType(SnackBar).evaluate().isNotEmpty,
      'silme hatası söylenmedi',
    );
    SharedPreferencesStorePlatform.instance = previousStore;
    expect(_bytes(documents).keys, containsAll(oldDatabases.keys));
    expect(deletes, isEmpty);
    expect(persistsText, findsOneWidget, reason: 'metin hâlâ doğru');
    expect(resetEntry, findsOneWidget);
  });

  // Yapıştırma menüsü de bir Overlay ister; o da Navigator'dan gelir.
  appTest('GERÇEK KÖK · «yedeğim var» kod alanında uzun basma menüsü açılır', (
    tester,
  ) async {
    await firstLaunchWithData(tester);
    loseDbKeyOnly();
    await expectFourthPath(tester, realRoot: true);
    await tester.tap(find.byKey(const ValueKey('recovery-transfer-entry')));
    await tester.pump();
    final code = find.byKey(const ValueKey('transfer-code-input'));
    await tester.enterText(code, 'ABCD');
    await tester.pump();
    await tester.longPress(code);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
  });

  appTest('açık sıfırlama · eski veri ve anahtarlar gider, veri tabanı temiz '
      'açılır', (tester) async {
    await firstLaunchWithData(tester);
    secure.clear();
    secure['leftover'] = 'x';
    await expectFourthPath(tester);

    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => ready.evaluate().isNotEmpty,
      'sıfırlamadan sonra açılış',
    );

    expect(deletes, contains('*'));
    expect(secure.containsKey('leftover'), isFalse);
    expect(secure.keys, contains('${_dbKeyPrefix}v1'));
    expect(await tester.runAsync(FailureJournal.getWipeState), 'completed');
    final tables = <Object?>[];
    await pumpFuture(
      tester,
      container!
          .read(appDatabaseProvider)
          .customSelect(
            "SELECT name FROM sqlite_master WHERE name = 'l2010_probe'",
          )
          .get()
          .then(tables.addAll),
    );
    expect(tables, isEmpty, reason: 'eski veri tabanı silindi');
  });

  // L2-013-R1: silme Hive'ı kapatır; sonraki yeniden deneme TAM açılışı koşar.
  appTest('sıfırlamadan sonra Hive açıktır, kurulum kaydı hemen yazılır ve '
      'kapat-açta durur', (tester) async {
    await firstLaunchWithData(tester);
    secure.clear();
    await expectFourthPath(tester);
    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => ready.evaluate().isNotEmpty,
      'sıfırlamadan sonra açılış',
    );

    expect(HiveService.isInitialized, isTrue);
    await completeOnboarding(tester);

    await killProcess(tester);
    await launch(tester);
    await pumpUntil(tester, () => ready.evaluate().isNotEmpty, 'kapat-aç');
    expect(HiveService.isInitialized, isTrue);
    expect(HiveService.readOnboardingCompleted(), isTrue);
  });

  appTest('karşı örnek · Hive kutusunda kullanıcı verisi varken tam kayıp Hive '
      'kolunda durur; sıfırlama tam açılış koşar', (tester) async {
    await launch(tester);
    await pumpUntil(tester, () => ready.evaluate().isNotEmpty, 'ilk açılış');
    await pumpFuture(tester, HiveService.writeSecureSetting('persona', 'x'));
    await killProcess(tester);
    secure.clear();
    writes.clear();

    await launch(tester);
    await pumpUntil(
      tester,
      () => recovery.evaluate().isNotEmpty,
      'kurtarma ekranı gelmedi',
    );
    final screen = tester.widget<RecoveryScreen>(recovery);
    expect(screen.status, DbBootStatus.failedStorageInit);
    expect(HiveService.isInitialized, isFalse);
    expect(container!.exists(appDatabaseProvider), isFalse);
    expect(writes, isEmpty, reason: 'hiçbir anahtar üretilmez');

    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => ready.evaluate().isNotEmpty,
      'sıfırlamadan sonra açılış',
    );
    expect(HiveService.isInitialized, isTrue);
  });
}
