import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// LIFE-229 A · "sıfırlamadan sonra «Tekrar dene» her kolda TAM açılışı koşar".
//
// Hata: anahtarı yitik telefonda veri tabanı açılamayınca kurtarma ekranı çıkar;
// «Yerel veriyi sıfırla»dan sonra yeniden deneme yalnız veri tabanını yeniden
// açıyordu (`_tryBootstrap`). Hive yeniden başlamaz, taşıma kapısı değerlendirilmez,
// kullanıcı «Yedeğim var»a kapat-aç yapmadan ulaşamazdı. Bu dosya GERÇEK ekranı
// (`BootScreen` + `RecoveryScreen` + `SecureWipeService` + `BootPreparation` +
// `DbOpenGuard`) gerçek dizinlerde ve güvenli depo kanal taklidiyle koşar;
// elle kurulmuş boş durum YOKTUR (LIFE-226 dersi): durum gerçek ilk açılışla,
// anahtar kaybı da anahtar deposunu boşaltarak üretilir.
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

/// LIFE-250: koşullu beklemelerin GERÇEK zaman sınırı. Koşul sağlanınca
/// bekleme hemen biter; sınır yalnız gerçekten takılan açılışı yakalar.
const _realTimeBudget = Duration(seconds: 60);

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

Map<String, Uint8List> _bytes(Directory dir) => {
  for (final f in dir.listSync(recursive: true).whereType<File>())
    f.path.substring(dir.path.length): f.readAsBytesSync(),
};

/// SQLite'ın yalnız açık bağlantı varken tuttuğu yan dosyalar.
List<String> _openDbTraces(Directory dir) => [
  for (final f in dir.listSync().whereType<File>())
    if (f.path.endsWith('-wal') || f.path.endsWith('-shm'))
      f.path.substring(dir.path.length),
];

/// Holds the close of the main database until the test lets it go.
class _HeldClose extends QueryInterceptor {
  final asked = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> close(QueryExecutor inner) async {
    if (!asked.isCompleted) asked.complete();
    await release.future;
    await inner.close();
  }
}

class _IdleSubscription extends Fake implements SubscriptionService {
  @override
  Future<void> initialize() async {}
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
  late ProviderContainer container;
  late int gateCalls;
  late bool denyDbKeyRead;
  _HeldClose? heldClose;
  // DB anahtar kimliği okuma sayacı: açılış yolunun gerçekten koştuğunun
  // gözlemi (çapraz koruma ve DB açılışı bu anahtarı okur).
  late int activeIdReads;
  // [keyLostColdStart]ın anahtarsız soğuk açılışında ölçülen okuma sayısı.
  late int coldLaunchIdReads;
  late AppLocalizations l10n;
  var appLive = false;
  late Future<void> Function(WidgetTester) kill; // = killProcess (aşağıda)

  // LIFE-254: test başına TEK ortak gerçek-zaman bütçesi (60 sn); tüm
  // beklemeler ([awaitWork], [settleUntil], [pumpUntilDone], A8 döngüsü) aynı
  // saati paylaşır, süre toplamda uzamaz.
  var budget = Stopwatch();
  // Kullanıcı eyleminden sonra işin BAŞLADIĞI görülene dek bekleme boş sayılmaz.
  var awaitingStart = false;
  var startedAtAction = 0;
  int workStarted() =>
      BootScreen.debugBootsStarted + SecureWipeService.debugWipesStarted;

  /// Açılış/silme işi başlatacak eylemden ÖNCE çağrılır.
  void expectWork() {
    startedAtAction = workStarted();
    awaitingStart = true;
  }

  /// Android davranışı bu testlerin önkoşuludur (anahtar deposu dosyası).
  /// Bayrak test gövdesinin SONUNDA sıfırlanır: flutter_test değişmezleri
  /// `tearDown`dan ÖNCE denetler ve bayrak açık kalırsa testi düşürür.
  /// Ekran ve veri tabanı da gövdenin `finally`sinde kapatılır (test başarısız
  /// olsa bile): `addTearDown` içinde, başarısız testten sonra kapatma takılıyor
  /// ve koşuyu zaman aşımına kadar kilitliyordu.
  void appTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      budget = Stopwatch()..start();
      awaitingStart = false;
      try {
        await body(tester);
      } finally {
        // Kapatma ayrı bir temizlik evresidir: kendi 60 sn'si (gövde bütçesi
        // aşılmış olsa da kapanış denenir; gövdeye ek süre VERMEZ).
        budget = Stopwatch()..start();
        final held = heldClose?.release;
        if (held != null && !held.isCompleted) held.complete();
        try {
          if (appLive) await kill(tester);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      }
    });
  }

  setUp(() async {
    appLive = false;
    SharedPreferences.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    BackupLifecycle.debugResetForTesting();
    DbInstanceGuard.reset();
    root = Directory.systemTemp.createTempSync('lifeos_retry_boot_');
    documents = Directory('${root.path}/documents')..createSync();
    support = Directory('${root.path}/support')..createSync();
    cache = Directory('${root.path}/cache')..createSync();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(documents, cache, support);
    secure = {};
    gateCalls = 0;
    denyDbKeyRead = false;
    heldClose = null;
    activeIdReads = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = Map<Object?, Object?>.from(
        (call.arguments as Map?) ?? const {},
      );
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          if (key == TransferKeys.activeIdName) activeIdReads++;
          if (denyDbKeyRead && key == TransferKeys.activeIdName) {
            throw PlatformException(code: '-25308', message: 'denied');
          }
          return secure[key];
        case 'write':
          secure[key!] = args['value'] as String;
          return null;
        case 'delete':
          secure.remove(key);
          return null;
        case 'deleteAll':
          // Sıfırlama (`SecureWipeService`) `deleteAll` + `readAll` boş mu
          // doğrulaması yapar; taklit gerçek depo gibi hepsini siler.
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
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
    try {
      root.deleteSync(recursive: true);
    } catch (_) {}
  });

  /// Uygulamayı (yeniden) açar: gerçek `BootScreen`, gerçek veri tabanı
  /// sağlayıcısı; taşıma kapısı yalnız SAYILIR (gerçek kapı boş durumda
  /// `proceed` verir, burada aynısını döndürür).
  Future<void> launch(WidgetTester tester) async {
    appLive = true;
    // Varsayılan 800×600 yüzeyde kurtarma ekranının alt düğmeleri ekran dışında
    // kalır (ilk koşuda «Yerel veriyi sıfırla» y=620 vuruş testinden düştü).
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        // Sıfırlama mağaza dinleyicisini yeniden kurar; testte mağaza yoktur.
        subscriptionServiceProvider.overrideWithValue(_IdleSubscription()),
        if (heldClose case final held?)
          appDatabaseProvider.overrideWith((ref) {
            final registration = DbInstanceRegistration();
            final db = AppDatabase.forTesting(
              createAppDatabase(registration: registration).interceptWith(held),
              registration,
            );
            ref.onDispose(db.close);
            return db;
          }),
        transferBootGateProvider.overrideWithValue(() async {
          gateCalls++;
          return TransferGateOutcome.proceed;
        }),
      ],
    );
    // Gerçek kök (`main.dart`) silme köprüsünü açılışta okuyup kaydeder:
    // sıfırlama sonunda `SecureWipeService` onu tüm sağlayıcıları (başarısız
    // açılmış `appDatabaseProvider` dahil) yenilemek için kullanır. Kaydı
    // olmayan bir test, yeniden denemede eski DB örneğini görürdü.
    container.read(privateDataErasureProvider);
    expectWork(); // BootScreen.initState açılış işini başlatır
    await tester.runAsync(
      () => tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BootScreen(child: Scaffold(body: Text('ready-fixture'))),
          ),
        ),
      ),
    );
  }

  /// LIFE-254: belirlenimci tamamlanma sinyali. Sürmekte olan açılış
  /// ([BootScreen.debugBootsSettled]) ve silme
  /// ([SecureWipeService.debugWipesSettled]) işlerinin Future'ları
  /// `runAsync` içinde (gerçek zaman) beklenir; sahte zamanda başlamış
  /// zamanlayıcılar için her turda ekran pompalanır. İş bitince çıkılır:
  /// gereksiz tur ve ekran/saat yarışı yok. İş ile sürdürme arasındaki boşluk
  /// (silme bitti → «yeniden dene» henüz çağrılmadı) için iki ardışık boş tur
  /// aranır. En çok [_realTimeBudget] beklenir.
  ///
  /// Bütçe test başına TEK ve ortaktır ([budget]): ardışık beklemeler toplamda
  /// 60 sn'yi aşamaz. Kullanıcı eylemi sonrası ([expectWork]) iş BAŞLAYANA dek
  /// bekleme boş sayılmaz (silme henüz başlamadıysa `busy` yanlışlıkla false
  /// olabilir). İşin yakalanmamış hatası `takeException` ile görünür kalır.
  Future<void> awaitWork(WidgetTester tester) async {
    bool busy() => BootScreen.debugBootBusy || SecureWipeService.debugWipeBusy;
    bool started() => workStarted() > startedAtAction;
    var idleRounds = 0;
    while ((idleRounds < 2 || (awaitingStart && !started())) &&
        budget.elapsed < _realTimeBudget) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(
        () => Future.any<void>([
          Future.wait<void>([
            BootScreen.debugBootsSettled,
            SecureWipeService.debugWipesSettled,
          ]),
          Future<void>.delayed(const Duration(milliseconds: 10)),
        ]),
      );
      idleRounds = busy() ? 0 : idleRounds + 1;
    }
    expect(
      !awaitingStart || started(),
      isTrue,
      reason: 'eylemden sonra açılış/silme işi başlamadı',
    );
    awaitingStart = false;
    expect(
      busy(),
      isFalse,
      reason: 'açılış/silme işi ${_realTimeBudget.inSeconds} sn içinde bitmedi',
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  /// Açılış GERÇEK IO yapar (SQLCipher anahtar türetme, Hive açılışı, silme).
  /// Eski sınır 800 tur × 10 ms (~8 sn gerçek zaman) idi; tam test koşusu
  /// makineyi yüklerken bu IO 8 sn'yi aşınca ekran gelmeden `findsWidgets`
  /// düşüyordu (LIFE-250; tek başına 7/7 yeşil). Bekleme artık tur sayısına
  /// değil gerçek saate bağlı: koşul sağlanınca hemen çıkar, en çok
  /// [_realTimeBudget] bekler, aşımda nedeni açık yazar. Ürün kodu değişmez.
  ///
  /// LIFE-254: bekleme artık önce işin KENDİSİNE bağlanır ([awaitWork]); ekran
  /// yoklaması yalnız yedektir. Sınır (60 sn) yerinde durur.
  Future<void> settleUntil(WidgetTester tester, Finder finder) async {
    await awaitWork(tester);
    final clock = Stopwatch()..start(); // yalnız rapor için; sınır [budget]
    while (finder.evaluate().isEmpty && budget.elapsed < _realTimeBudget) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.takeException(), isNull);
    expect(
      finder,
      findsWidgets,
      reason:
          'ekran ${clock.elapsed.inMilliseconds} ms gerçek zamanda gelmedi '
          '(sınır ${_realTimeBudget.inSeconds} sn)',
    );
  }

  /// Test gövdesinde (sahte zaman) BAŞLAMIŞ Hive yazıları ekran pompalanmadan
  /// bitmez: `Hive.close()` ve sıfırlama bu yüzden `runAsync`te sonsuza dek
  /// asılı kalıyordu (LIFE-229A: düzenek nedeni, ürün değil). [future] bitene
  /// dek ekran pompalanır; süre aşımında ya da hatada test düşer.
  Future<void> pumpUntilDone(
    WidgetTester tester,
    Future<Object?> future,
  ) async {
    var done = false;
    Object? failure;
    final guarded = future.then<void>((_) => done = true).catchError((
      Object e,
    ) {
      failure = e;
    });
    // LIFE-250: tur sayısı yerine gerçek saat (bkz. [settleUntil]); LIFE-254:
    // sınır test başına ortak [budget].
    while (!done && failure == null && budget.elapsed < _realTimeBudget) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(failure, isNull, reason: 'işlem hata vermeden biter');
    expect(done, isTrue, reason: 'işlem zamanında biter');
    await guarded;
  }

  /// Süreç ölür: ekran kalkar, Hive kapanır, bellekteki her durum sıfırlanır.
  /// Diskteki dosyalar ve (taklit) anahtar deposu kalır.
  ///
  /// L2-013: gerçek süreç ölünce açık dosyası kalmaz. Burada sağlayıcı yok
  /// edilirken veri tabanının kapanışı BAŞLAR ama beklenmez; drift de döndüğünde
  /// arka plandaki dosyanın kapandığını garanti etmez. Bu yüzden önce kapanış, sonra SQLite'ın
  /// kendi işareti beklenir: son bağlantı kapanınca `-wal` ve `-shm` silinir.
  /// Beklenmezse sonraki açılışın dosya karşılaştırması eski bağlantıyı görür.
  Future<void> killProcess(
    WidgetTester tester, {
    void Function()? beforeDbClosed,
  }) async {
    appLive = false;
    final db = container.read(appDatabaseProvider.exists)
        ? container.read(appDatabaseProvider)
        : null;
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await pumpUntilDone(tester, Hive.close());
    beforeDbClosed?.call();
    if (db != null) await pumpUntilDone(tester, db.close());
    while (_openDbTraces(documents).isNotEmpty &&
        budget.elapsed < _realTimeBudget) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(
      _openDbTraces(documents),
      isEmpty,
      reason: 'önceki sürecin veri tabanı bağlantısı kapandı',
    );
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    DbInstanceGuard.reset();
  }

  kill = killProcess;

  final ready = find.text('ready-fixture');
  final recovery = find.byType(RecoveryScreen);

  /// Gerçek ilk açılış; ardından anahtar deposu BOŞALTILIR (dosya silindi) ve
  /// uygulama soğuk başlar → veri tabanı açılamaz → kurtarma ekranı.
  ///
  /// [fullLoss] false (varsayılan): yalnız veri tabanı anahtarları yitik, Hive
  /// anahtarı korunur → «Hive açık, veri tabanı açılamadı» kolu.
  /// [fullLoss] true: anahtar deposu tümden boş. LIFE-228 çapraz koruması
  /// bu durumda (Hive kutularında şifreli veri yok + ana veri tabanı dolu)
  /// YENİ Hive anahtarı ÜRETMEZ; Hive açılmaz, açılış veri tabanı koluna
  /// bırakılır ve kurtarma ekranı çıkar.
  Future<void> keyLostColdStart(
    WidgetTester tester, {
    bool fullLoss = false,
  }) async {
    await launch(tester);
    await settleUntil(tester, ready);
    expect(HiveService.isInitialized, isTrue, reason: 'önkoşul: ilk açılış');
    expect(
      File('${documents.path}/lifeos_encrypted.sqlite').lengthSync(),
      greaterThan(0),
      reason: 'önkoşul: dolu şifreli veri tabanı dosyası var',
    );
    await killProcess(tester);
    if (fullLoss) {
      secure.clear(); // Android'de silinen anahtar dosyası (H1 P5-9).
    } else {
      secure.removeWhere(
        (k, _) =>
            k == TransferKeys.activeIdName ||
            k.startsWith(TransferKeys.dbKeyPrefix),
      );
      expect(
        secure.containsKey(TransferKeys.hiveKeyName),
        isTrue,
        reason: 'önkoşul: Hive anahtarı korunur',
      );
    }
    activeIdReads = 0;
    await launch(tester);
    await settleUntil(tester, recovery);
    coldLaunchIdReads = activeIdReads;
    expect(ready, findsNothing);
    if (fullLoss) {
      expect(
        HiveService.isInitialized,
        isFalse,
        reason:
            'LIFE-228: tam anahtar kaybında Hive açılmaz (yeni anahtar yok)',
      );
      expect(
        secure.containsKey(TransferKeys.hiveKeyName),
        isFalse,
        reason: 'LIFE-228: çapraz koruma yeni Hive anahtarı üretmedi',
      );
    } else {
      // Hive açıldı, veri tabanı açılamadı: tam bu kolda sıfırlama sonrası
      // yeniden deneme eskiden yalnız `_tryBootstrap`ı koşardı.
      expect(
        HiveService.isInitialized,
        isTrue,
        reason: 'hata veri tabanı kolunda',
      );
    }
    gateCalls = 0;
  }

  /// Kurtarma ekranındaki yıkıcı sıfırlama akışı: iki onay, yazarak onay.
  Future<void> resetViaScreen(WidgetTester tester) async {
    expectWork(); // silme (ve ardından tam açılış) başlayacak
    await tester.tap(
      find.widgetWithText(TextButton, l10n.sysRecoveryResetLocalDestructive),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(l10n.sysRecoveryResetEverything));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'RESET');
    await tester.pump();
    await tester.tap(find.text(l10n.sysRecoveryConfirm));
    await tester.pump(const Duration(milliseconds: 300));
  }

  appTest('A1 uçtan uca: anahtar kaybı → kurtarma ekranı → sıfırla → '
      'otomatik tam açılış (Hive + taşıma kapısı) → gerçek taşıma dosyası '
      'geri yüklenir', (tester) async {
    // ESKİ telefonun gerçek dışa aktarım paketi, uygulama HİÇ açılmadan önce
    // hazırlanır: uygulama açıkken `Hive.close()` (başlatma sırasında sahte
    // zamanda başlamış yazılar yüzünden) dönmüyordu (LIFE-229A Bulgu, «Açık»).
    late final File package;
    final code = TransferCode.generate(Random(9));
    await tester.runAsync(() async {
      final oldDocs = Directory('${root.path}/old_docs')..createSync();
      final oldSupport = Directory('${root.path}/old_support')..createSync();
      final share = Directory('${root.path}/share')..createSync();
      _makeOldDb(File('${oldDocs.path}/lifeos_encrypted.sqlite'), version: 22);
      _makeOldDb(File('${oldDocs.path}/brain.sqlite'), version: 1);
      Hive.init(oldSupport.path);
      final box = await Hive.openBox<dynamic>('app_meta');
      await box.put('meta', {'userProfile': 'old-phone-profile'});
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
        appVersion: '1.7.0+34',
        workDir: Directory('${root.path}/old_work')..createSync(),
        now: () => DateTime.utc(2026, 12, 3, 8),
      ).export(code: code, outputDir: share);
      HiveService.debugResetInitializedForTesting();
      HiveEncryptionService.forgetCachedCipherAfterErasure();
      DbInstanceGuard.reset();
    });

    // Tam anahtar kaybı: sıfırlama öncesi Hive KAPALI (LIFE-228), sonrası açık.
    await keyLostColdStart(tester, fullLoss: true);

    await resetViaScreen(tester);
    await settleUntil(tester, ready);

    // Tam açılış koştu: Hive yeniden başladı, taşıma kapısı yeniden değerlendirildi.
    expect(HiveService.isInitialized, isTrue);
    expect(gateCalls, 1, reason: 'taşıma kapısı sıfırlamadan sonra da koşar');
    expect(recovery, findsNothing);
    await tester.runAsync(() async {
      expect(await FailureJournal.getWipeState(), 'completed');
    });

    // Karşılama durumu: yerel veri yok → taşıma «verisiz telefon» sayar. Gerçek
    // paket (ESKİ telefon, gerçek dışa aktarım) bu telefona geri yüklenir.
    // Gerçek `TransferLiveData.close`: uygulamanın Hive kutuları önce kapanır.
    // Sahte zamanda başlamış yazıların devamı ancak pompalanınca koşar; bu
    // yüzden kapatma sürerken ekran pompalanır.
    await pumpUntilDone(tester, HiveService.closeForTransfer());
    await tester.runAsync(() async {
      final outcome = await TransferRestoreService(
        documentsDir: documents,
        supportDir: support,
        keyStore: _Keys(secure),
        live: _Live(),
        now: () => DateTime.utc(2026, 12, 4, 9),
        afterKeysWritten: () {},
        refusalLog: (_) async {},
      ).restore(package: package, code: code);
      expect(outcome, isNotNull, reason: 'geri yükleme reddedilmedi');
    });
  });

  appTest('A2sıfırlamasız «Tekrar dene»: tam açılış koşar, Hive yeniden '
      'başlatılmaz, hiçbir dosya değişmez, ekran yine kurtarma ekranı', (
    tester,
  ) async {
    await keyLostColdStart(tester);
    final before = _bytes(documents)..addAll(_bytes(support));
    final box = Hive.box<Map>('app_meta');

    expectWork();
    await tester.tap(find.widgetWithText(FilledButton, l10n.sysRecoveryRetry));
    await tester.pump(const Duration(milliseconds: 100));
    await settleUntil(tester, recovery);

    // LIFE-254: tamamlanma sinyali işin bittiğini söyler (ekran değil iş).
    expect(BootScreen.debugBootBusy, isFalse, reason: 'açılış işi bitti');
    expect(SecureWipeService.debugWipeBusy, isFalse);
    expect(gateCalls, 1, reason: 'her yeniden denemede tam açılış koşar');
    expect(
      identical(Hive.box<Map>('app_meta'), box),
      isTrue,
      reason: 'Hive iki kez init edilmez: kutu aynı örnek',
    );
    final after = _bytes(documents)..addAll(_bytes(support));
    final changed = <String>[
      for (final k in {...before.keys, ...after.keys})
        if (!listEquals(before[k], after[k]))
          '$k (${before[k]?.length} → ${after[k]?.length} bayt)',
    ];
    // Tam açılış SİSTEM kayıtlarını yazar (ilk koşuda ölçüldü: `app_meta`
    // 2731→3263 bayt, `app_health_logs` 9189→13385 bayt: açılış günlüğü ve
    // sistem anahtarları). Kullanıcı verisi (veri tabanı, şifreli kutular,
    // anahtar deposu) DEĞİŞMEZ.
    final userDataChanged = changed
        .where(
          (c) =>
              !c.startsWith('/app_meta.hive') &&
              !c.startsWith('/app_health_logs.hive'),
        )
        .toList();
    expect(userDataChanged, isEmpty, reason: 'kullanıcı verisi değişmez');
    expect(ready, findsNothing);
  });

  appTest('A8 tam anahtar kaybı (LIFE-228) + sıfırlamasız «Tekrar dene»: Hive '
      'açılmaz, anahtar üretilmez, hiçbir dosya değişmez, kurtarma ekranı '
      'kalır', (tester) async {
    await keyLostColdStart(tester, fullLoss: true);
    expect(DbInstanceGuard.openCount, 0, reason: 'anahtarsız açılış yok');
    final before = _bytes(documents)..addAll(_bytes(support));
    expect(_openDbTraces(documents), isEmpty);
    final secureBefore = Map.of(secure);
    expect(
      coldLaunchIdReads,
      greaterThan(0),
      reason: 'önkoşul: anahtarsız soğuk açılış DB anahtar kimliğini okur',
    );
    activeIdReads = 0;

    expectWork();
    await tester.tap(find.widgetWithText(FilledButton, l10n.sysRecoveryRetry));
    await tester.pump(const Duration(milliseconds: 100));
    // Kurtarma ekranı zaten görünür: `settleUntil` tek başına yeniden
    // denemenin koştuğunu kanıtlamaz. Yeniden deneme, soğuk açılışla aynı
    // anahtar okumalarını yapana dek pompalanır.
    await awaitWork(tester); // LIFE-254: işin kendisi (yoklama yedek)
    // LIFE-250: gerçek saat sınırı; LIFE-254: test başına ortak [budget].
    while (activeIdReads < coldLaunchIdReads &&
        budget.elapsed < _realTimeBudget) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await settleUntil(tester, recovery);
    expect(
      activeIdReads,
      coldLaunchIdReads,
      reason: 'yeniden deneme soğuk açılışın yolunu baştan sona koştu',
    );

    expect(HiveService.isInitialized, isFalse);
    expect(ready, findsNothing);
    expect(secure, secureBefore, reason: 'yeni anahtar üretilmedi');
    final after = _bytes(documents)..addAll(_bytes(support));
    expect(
      {
        ...before.keys,
        ...after.keys,
      }.where((k) => !listEquals(before[k], after[k])).toList(),
      isEmpty,
      reason: 'Hive kapalıyken diskteki hiçbir dosya değişmez',
    );
    expect(DbInstanceGuard.openCount, 0, reason: 'anahtarsız açılış yok');
  });

  appTest('düzenek: süreç ölümü, geç kapanan veri tabanını bekler', (
    tester,
  ) async {
    final held = heldClose = _HeldClose();
    await launch(tester);
    await settleUntil(tester, ready);
    var stillOpen = <String>[];
    await killProcess(
      tester,
      beforeDbClosed: () {
        stillOpen = _openDbTraces(documents);
        held.release.complete();
      },
    );
    expect(held.asked.isCompleted, isTrue);
    expect(
      stillOpen,
      containsAll([
        '/lifeos_encrypted.sqlite-shm',
        '/lifeos_encrypted.sqlite-wal',
      ]),
      reason: 'önkoşul: Hive kapandığında veri tabanı hâlâ açıktı',
    );
    expect(_openDbTraces(documents), isEmpty);
  });

  appTest('A3 yarıda kalmış silme + yeniden dene: silme sürdürülür, ardından '
      'tam açılış', (tester) async {
    await keyLostColdStart(tester);
    // Silme başlamış ama bitmemiş (süreç ölmüş): içerik taşımayan işaret.
    await tester.runAsync(() => FailureJournal.setWipeState('started'));

    expectWork();
    await tester.tap(find.widgetWithText(FilledButton, l10n.sysRecoveryRetry));
    await tester.pump(const Duration(milliseconds: 100));
    await settleUntil(tester, ready);

    expect(HiveService.isInitialized, isTrue);
    expect(gateCalls, 1);
    await tester.runAsync(() async {
      expect(await FailureJournal.getWipeState(), 'completed');
    });
  });

  appTest('A5 geçici hata (güvenli depo okunamadı) + sıfırlamasız yeniden '
      'dene: veri ve taşıma kapısı durumu değişmez, açılış tamamlanır', (
    tester,
  ) async {
    await launch(tester);
    await settleUntil(tester, ready);
    await tester.runAsync(
      () => HiveService.writeSecureSetting('user.persona', 'x'),
    );
    await killProcess(tester);
    final before = _bytes(documents)..addAll(_bytes(support));

    denyDbKeyRead = true; // anahtar kimliği okunamıyor: geçici erişim hatası
    await launch(tester);
    await settleUntil(tester, recovery);
    expect(ready, findsNothing);
    expect(
      find.widgetWithText(TextButton, l10n.sysRecoveryResetLocalDestructive),
      findsNothing,
      reason: 'geçici erişim hatasında sıfırlama sunulmaz',
    );
    gateCalls = 0;

    denyDbKeyRead = false; // depo geri geldi
    expectWork();
    await tester.tap(find.widgetWithText(FilledButton, l10n.sysRecoveryRetry));
    await tester.pump(const Duration(milliseconds: 100));
    await settleUntil(tester, ready);

    expect(gateCalls, 1);
    expect(HiveService.isInitialized, isTrue);
    expect(HiveService.readSecureSetting('user.persona'), 'x');
    await tester.runAsync(() async {
      expect(await FailureJournal.getWipeState(), isNull);
    });
    // Yalnız açılışın kendi yazımları (hata sayacı sıfırlama vb.) olabilir;
    // kullanıcı verisi dosyaları aynen durur.
    final after = _bytes(documents)..addAll(_bytes(support));
    expect(
      before.keys.every(after.containsKey),
      isTrue,
      reason: 'hiçbir dosya silinmedi',
    );
  });

  // A6 · sıfırlamanın ilk adımı: silme köprüsü açık kaynakları kapatır
  // (`SecureWipeService.wipeAllData` → `PrivateDataResources.closeAll`). Anahtarı
  // yitik telefonda `appDatabaseProvider` AÇILAMAMIŞ bir veri tabanı tutar;
  // kapatma bunu açmaya kalkıp aynı `LocalDataKeyMissingException`ı yeniden
  // fırlatırsa sıfırlama daha ilk adımda düşer ve kullanıcı kurtarma ekranından
  // çıkamaz (A1'in bulduğu hata).
  appTest('A6 anahtarı yitik telefonda silme köprüsü açılamamış veri '
      'tabanını kapatırken düşmez', (tester) async {
    await keyLostColdStart(tester);
    await tester.runAsync(() async {
      await PrivateDataResources.closeAll();
    });
  });

  // A7 · sıfırlama bittiğinde: veri tabanı dosyası SİLİNMİŞ, güvenli depo BOŞ,
  // silme durumu `completed` (LIFE-229A kabul (c)). Silme, açılamamış veri
  // tabanını kapatırken düşerse hiçbiri sağlanmaz.
  appTest('A7 anahtarı yitik telefonda sıfırlama: dosya silinir, güvenli depo '
      'boşalır, silme durumu tamamlanır', (tester) async {
    await keyLostColdStart(tester);
    secure['leftover-key'] = 'x'; // boşalıp boşalmadığı görülsün
    final dbFile = File('${documents.path}/lifeos_encrypted.sqlite');
    expect(dbFile.existsSync(), isTrue, reason: 'önkoşul: dosya var');
    final before = dbFile.readAsBytesSync();

    await resetViaScreen(tester);
    await settleUntil(tester, ready);

    // Sıfırlamanın ardından otomatik tam açılış taze bir dosya ve anahtar
    // üretir; bu yüzden «silindi» eski içeriğin gitmesiyle, «boşaldı» eski
    // anahtarın yokluğuyla kanıtlanır.
    expect(
      dbFile.existsSync() && listEquals(dbFile.readAsBytesSync(), before),
      isFalse,
      reason: 'eski veri tabanı dosyası silindi',
    );
    expect(
      secure.containsKey('leftover-key'),
      isFalse,
      reason: 'güvenli depo boşaldı',
    );
    await tester.runAsync(() async {
      expect(await FailureJournal.getWipeState(), 'completed');
    });
  });
}
