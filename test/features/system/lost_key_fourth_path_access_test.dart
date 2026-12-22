import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/core/error/error_handler.dart';
import 'package:lifeos/core/error/global_error_notifier.dart';
import 'package:lifeos/core/integrity/db_open_guard.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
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
// DİKKAT: sıfırlama testleri `BootScreen`i Navigator ALTINDA kurar. Gerçek
// uygulamada (`LifeOSApp`) o Navigator yoktur; bkz. «GERÇEK KÖK» testi.

const _activeId = 'lifeos_db_active_key_id';
const _dbKeyPrefix = 'lifeos_db_key_';
const _hiveKey = 'lifeos_hive_encryption_key';

/// Gerçek IO beklemelerinin sınırı; koşul sağlanınca bekleme hemen biter.
const _budget = Duration(seconds: 60);

class _IdleSubscription extends Fake implements SubscriptionService {
  @override
  Future<void> initialize() async {}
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
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = Map<Object?, Object?>.from(
        (call.arguments as Map?) ?? const {},
      );
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          if (key == _activeId) activeIdReads++;
          return secure[key];
        case 'write':
          writes.add(key!);
          secure[key] = args['value'] as String;
          return null;
        case 'delete':
          deletes.add(key!);
          secure.remove(key);
          return null;
        case 'deleteAll':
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
    PathProviderPlatform.instance = previousPaths;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    resetProcessState();
    root.deleteSync(recursive: true);
  });

  final ready = find.text('ready-fixture');
  final recovery = find.byType(RecoveryScreen);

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
  Future<void> launch(WidgetTester tester, {bool realRoot = false}) async {
    tester.view.physicalSize = const Size(900, 2400);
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
  }

  /// Soğuk açılış kurtarma ekranına varır; hata gerçekten veri tabanı kolunda
  /// ve nedeni kayıp anahtardır.
  Future<void> expectFourthPath(
    WidgetTester tester, {
    bool realRoot = false,
  }) async {
    await launch(tester, realRoot: realRoot);
    await pumpUntil(
      tester,
      () => recovery.evaluate().isNotEmpty,
      'kurtarma ekranı gelmedi',
    );
    expect(ready, findsNothing);
    expect(HiveService.isInitialized, isTrue, reason: 'Hive kolu geçildi');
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
          (recovery.evaluate().isNotEmpty || ready.evaluate().isNotEmpty),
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
      for (var i = 0; i < DbOpenGuard.maxRetries + 1; i++) {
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
      // Bilinen sınır (LIFE-227): depo tümden boş VE hassas Hive kutuları da
      // boşken Hive kendi anahtarını yeniden üretir; DB anahtarı üretilmez.
      expect(writes, hiveKeyKept ? isEmpty : [_hiveKey]);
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
    await expectFourthPath(tester);

    secure.addAll(saved);
    await tapRetry(tester);

    expect(ready, findsOneWidget, reason: 'önbellekteki ölü örnek kullanılmaz');
    expect(await probeRows(tester), ['old-data']);
    expect(writes, isEmpty);
    expect(deletes, isEmpty);
    // KARAKTERİZASYON: beyin deposu `main()`de açılır, yeniden deneme onu
    // açmaz; bu oturumda bellek içi (kalıcı değil) kalır.
    expect(
      container!.read(brainPersistenceOwnerProvider)!.mode,
      BrainStorageMode.inMemoryFallback,
    );
  });

  // KARAKTERİZASYON (L2-010 bulgusu, düzeltme L2-013): `LifeOSApp`, `BootScreen`i
  // `MaterialApp.router(builder:)` içinde, yani Navigator'ın ÜSTÜNDE kurar.
  // `_handleReset` içindeki `showDialog` Navigator bulamaz ve fırlatır: onay
  // penceresi hiç çıkmaz, sıfırlama başlatılamaz. Hata ölümcül sayılmadığı için
  // `SafeRecoveryScreen` de gelmez. «Tekrar dene» gerçek kökte de çalışır.
  appTest('GERÇEK KÖK · KARAKTERİZASYON · kurtarma ekranı çıkar ve «Tekrar '
      'dene» çalışır, ama sıfırlama onayı açılmaz', (tester) async {
    await firstLaunchWithData(tester);
    loseDbKeyOnly();
    final oldErasure = BackupLifecycle.erasureRevision;
    await expectFourthPath(tester, realRoot: true);
    await tapRetry(tester);
    expect(recovery, findsOneWidget);

    // `onPressed` beklenmeyen bir Future döndürür: hata bölgeye (zone) düşer.
    Object? error;
    await runZonedGuarded(() => openResetDialog(tester), (e, _) => error = e);
    expect(error, isA<FlutterError>());
    expect('$error', contains('does not include a Navigator'));
    ErrorHandler.handle(error!, null);
    expect(GlobalErrorNotifier.isFatalError.value, isFalse);
    expect(find.byType(AlertDialog), findsNothing);
    expect(recovery, findsOneWidget);
    expect(BackupLifecycle.erasureRevision, oldErasure);
    expect(deletes, isEmpty);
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

  // KARAKTERİZASYON (L2-010 bulgusu, düzeltme L2-013): bu kolda sıfırlamadan
  // sonraki yeniden deneme yalnız `_tryBootstrap`tır. Silme Hive'ı kapattığı
  // hâlde `BootPreparation.run` koşmaz; uygulama Hive KAPALI açılır, kayıt
  // yazamaz ve ancak kapat-aç ile düzelir. main'de #398 (`_retryFullBoot`) bunu
  // giderir. Düzeltme gelince kapat-açtan önceki iki beklenti tersine çevrilir.
  appTest('KARAKTERİZASYON · sıfırlamadan sonra uygulama Hive kapalı açılır, '
      'yeniden başlatınca düzelir', (tester) async {
    await firstLaunchWithData(tester);
    secure.clear();
    await expectFourthPath(tester);
    await resetViaScreen(tester);
    await pumpUntil(
      tester,
      () => ready.evaluate().isNotEmpty,
      'sıfırlamadan sonra açılış',
    );

    expect(HiveService.isInitialized, isFalse);
    Object? writeError;
    await tester.runAsync(() async {
      try {
        await HiveService.writeOnboardingCompleted(true);
      } catch (e) {
        writeError = e;
      }
    });
    expect(writeError, isA<HiveError>(), reason: 'kurulum kaydı yazılamaz');

    await killProcess(tester);
    await launch(tester);
    await pumpUntil(tester, () => ready.evaluate().isNotEmpty, 'kapat-aç');
    expect(HiveService.isInitialized, isTrue);
    await pumpFuture(tester, HiveService.writeOnboardingCompleted(true));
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
