// LIFE-225 · diske YAZILAMAYAN geri çekme: izin KAPALI sayılır.
// Süreç içi örtü (depo katmanında) + yeniden açılış için İÇERİKSİZ bayrak
// (SharedPreferences, Q2). Gerçek depo (Hive) ve SharedPreferences sahtesiyle.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/consent/consent_codec.dart';

import '../../helpers/consent_fixtures.dart';

void main() {
  late Directory tempDir;
  const store = SecureSettingsConsentStore();
  final t0 = DateTime.utc(2026, 12, 3, 20);

  /// Hive yazımını yutan sahte: yazım "tamamlanır" ama geri okuma tutmaz
  /// (diskin yazamadığı durum; depo `write` → false görür).
  Future<void> swallowWrites(String key, Object? value) async {}

  Future<SharedPreferences> brokenPrefs() => throw StateError('prefs');

  ConsentSnapshot disk() => ConsentCodec.decode(
    HiveService.readSecureSetting(SecureSettingsConsentStore.recordsKey),
  );

  /// A'nın dört izni + B'nin R3'ü verili.
  ConsentSnapshot initial() =>
      consentFixture(
        granted: {
          ConsentPurpose.aiTransfer,
          ConsentPurpose.health,
          ConsentPurpose.crashReport,
          ConsentPurpose.externalAccess,
        },
        accountId: 'a',
      ).withGrant(
        ConsentPurpose.crashReport,
        at: t0,
        source: 'test',
        accountId: 'b',
      );

  /// A'nın [purpose] geri çekmesi: disk yazamaz, depo geri çekmeyi tutar.
  Future<ConsentSnapshot> failedWithdrawal(
    ConsentPurpose purpose, {
    String account = 'a',
  }) async {
    SecureSettingsConsentStore.secureWriter = swallowWrites;
    final next = store.read().withWithdrawal(
      purpose,
      at: t0,
      source: 'test',
      accountId: account,
    );
    // Servisin sırası: niyet önce (örtü + bayrak), sonra yazım.
    await store.holdPendingWithdrawal(next);
    expect(await store.write(next), isFalse, reason: 'disk yazamadı');
    return next;
  }

  void restoreDisk() =>
      SecureSettingsConsentStore.secureWriter = HiveService.writeSecureSetting;

  Future<bool> flagPersisted() async => (await SharedPreferences.getInstance())
      .containsKey(PendingWithdrawalFlag.key);

  /// Uygulamanın yeniden açılışı: süreç içi durum gider; disk ve kalıcı
  /// bayrak kalır; açılışta bayrak yüklenir (BootScreen).
  Future<void> restartProcess() async {
    resetConsentProcessState();
    await PendingWithdrawalFlag.load();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    resetConsentProcessState();
    useConsentOwner('a');
    tempDir = await Directory.systemTemp.createTemp('lifeos_pending_wd_');
    await HiveService.initForTesting(tempDir.path);
    expect(await store.write(initial()), isTrue);
  });

  tearDown(() async {
    resetConsentProcessState();
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  group('süreç içi örtü (depo katmanında)', () {
    test('yazılamayan geri çekme: depo okuması ve ConsentLocal KAPALI; disk '
        'hâlâ "verildi" (yazım gerçekten başarısız)', () async {
      expect(ConsentLocal.crashReportingConsented(), isTrue);
      await failedWithdrawal(ConsentPurpose.crashReport);
      expect(
        disk().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isTrue,
      );
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isFalse,
        reason: 'depo okuması örtüyü görür',
      );
      expect(
        ConsentLocal.crashReportingConsented(),
        isFalse,
        reason: 'eşzamanlı kapı (Sentry, sahip değişimi) örtüyü görür',
      );
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'b'),
        isTrue,
        reason: 'başka hesabın kaydına dokunulmadı',
      );
      expect(
        store.read().isGranted(ConsentPurpose.aiTransfer, accountId: 'a'),
        isTrue,
        reason: 'yalnız geri çekilen izin kapandı',
      );
    });

    test('hesapsız kişinin R2 geri çekmesi: süreçte ve yeniden açılışta '
        'kapalı (L2-173)', () async {
      expect(
        await store.write(
          store.read().withGrant(ConsentPurpose.health, at: t0, source: 'test'),
        ),
        isTrue,
      );
      expect(store.read().isGranted(ConsentPurpose.health), isTrue);
      SecureSettingsConsentStore.secureWriter = swallowWrites;
      await store.holdPendingWithdrawal(
        store.read().withWithdrawal(
          ConsentPurpose.health,
          at: t0,
          source: 'test',
        ),
      );
      // Until it is written, one without an account closes every account's
      // record too (the safe direction, the rule above).
      expect(store.read().isGranted(ConsentPurpose.health), isFalse);
      expect(disk().isGranted(ConsentPurpose.health), isTrue);
      await restartProcess();
      expect(store.read().isGranted(ConsentPurpose.health), isFalse);
    });

    test('yazılamayan VERME örtü üretmez: izin açılmaz', () async {
      SecureSettingsConsentStore.secureWriter = swallowWrites;
      final next = store.read().withGrant(
        ConsentPurpose.health,
        at: t0,
        source: 'test',
        accountId: 'b',
      );
      expect(await store.write(next), isFalse);
      expect(
        store.read().isGranted(ConsentPurpose.health, accountId: 'b'),
        isFalse,
      );
      expect(await flagPersisted(), isFalse);
    });

    test('başarılı yazım örtüyü ve bayrağı temizler; sonraki verme normal '
        '(bayat geri çekme verilen izni yeniden kapatmaz)', () async {
      await failedWithdrawal(ConsentPurpose.crashReport);
      expect(await flagPersisted(), isTrue);
      restoreDisk();
      // Başka bir karar başarıyla yazılır: yazılan görüntü örtüyü içerir.
      expect(
        await store.write(
          store.read().withWithdrawal(
            ConsentPurpose.externalAccess,
            at: t0,
            source: 'test',
            accountId: 'a',
          ),
        ),
        isTrue,
      );
      expect(await flagPersisted(), isFalse, reason: 'bayrak silindi');
      expect(
        disk().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isFalse,
        reason: 'kapatma artık diskte',
      );
      // Kullanıcı R3'ü yeniden verir: açık kalmalı.
      expect(
        await store.write(
          store.read().withGrant(
            ConsentPurpose.crashReport,
            at: t0.add(const Duration(minutes: 1)),
            source: 'test',
            accountId: 'a',
          ),
        ),
        isTrue,
      );
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isTrue,
      );
      expect(ConsentLocal.crashReportingConsented(), isTrue);
    });

    test('örtü kuralı: diskte çiftin son kararı zaten geri çekmeyse kanıt '
        'çoğalmaz; verilmişse geri çekme eklenir', () {
      final pending = PendingWithdrawals();
      final withdrawn = initial().withWithdrawal(
        ConsentPurpose.crashReport,
        at: t0,
        source: 'test',
        accountId: 'a',
      );
      pending.hold(withdrawn);
      expect(
        identical(pending.apply(withdrawn), withdrawn),
        isTrue,
        reason: 'disk zaten geri çekilmiş: görüntü aynen döner',
      );
      final applied = pending.apply(initial());
      expect(
        applied.history(ConsentPurpose.crashReport, accountId: 'a'),
        hasLength(2),
        reason: 'verme + bekleyen geri çekme',
      );
      expect(
        applied.isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isFalse,
      );
      expect(
        applied.isGranted(ConsentPurpose.crashReport, accountId: 'b'),
        isTrue,
      );
      pending.clear();
      final plain = initial();
      expect(pending.isEmpty, isTrue);
      expect(identical(pending.apply(plain), plain), isTrue);
    });

    test('örtü YALNIZ geri çekme taşır: verili kayıtlar örtüye alınmaz', () {
      final pending = PendingWithdrawals()..hold(initial());
      expect(pending.isEmpty, isTrue);
      expect(pending.apply(ConsentSnapshot.empty), ConsentSnapshot.empty);
    });

    test('tam cihaz silmesi: bekleyen geri çekme (hesap kimliği) ve bayrak '
        'önbelleği bellekten bırakılır; temiz depoya geri yazılmaz', () async {
      await failedWithdrawal(ConsentPurpose.crashReport);
      // Silme: kayıt kutusu gider, tercihler (bayrak dahil) silinir.
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.recordsKey,
        null,
      );
      await (await SharedPreferences.getInstance()).clear();
      SecureSettingsConsentStore.forgetPendingAfterErasure();
      expect(store.read(), ConsentSnapshot.empty);
      restoreDisk();
      expect(
        await store.write(
          store.read().withGrant(
            ConsentPurpose.health,
            at: t0,
            source: 'test',
            accountId: 'c',
          ),
        ),
        isTrue,
      );
      expect(disk().log.map((e) => e.accountId).toSet(), {
        'c',
      }, reason: 'silinen hesapların kimliği yeni kayda sızmadı');
      await restartProcess();
      expect(store.read(), disk(), reason: 'bayrak önbelleği temiz');
    });

    test('hesap silme: bekleyen geri çekme diske işlenir, kapı yeniden '
        'açılmaz; bayrak silinir', () async {
      await failedWithdrawal(ConsentPurpose.crashReport, account: 'b');
      restoreDisk();
      expect(await store.purgeAccount('a'), isTrue);
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'b'),
        isFalse,
      );
      expect(
        disk().isGranted(ConsentPurpose.crashReport, accountId: 'b'),
        isFalse,
        reason: 'B\'nin geri çekmesi purge yazımıyla kalıcı oldu',
      );
      expect(
        disk().history(ConsentPurpose.aiTransfer, accountId: 'a'),
        isEmpty,
      );
      expect(await flagPersisted(), isFalse);
    });

    test('hesap silme yazımı da başarısızsa B kapalı kalır, A\'nın kaydı '
        'diskte durur (silme tamamlanmadı: false)', () async {
      await failedWithdrawal(ConsentPurpose.crashReport, account: 'b');
      // Disk hâlâ yazamıyor.
      expect(await store.purgeAccount('a'), isFalse);
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'b'),
        isFalse,
      );
    });

    test('okunamayan ham kayıt + bekleyen örtü: purge ham kaydı ve yedeğini '
        'yine siler (okunabilirlik DİSKTEN ölçülür)', () async {
      // Disk bozuldu; hesabın kimliğini taşıyan ham metin kaldı.
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.recordsKey,
        '{"v":2,"log":[{"acct":"a","p":',
      );
      await store.holdPendingWithdrawal(
        ConsentSnapshot.empty.withWithdrawal(
          ConsentPurpose.crashReport,
          at: t0,
          source: 'test',
          accountId: 'a',
        ),
      );
      expect(await store.purgeAccount('a'), isTrue);
      for (final key in [
        SecureSettingsConsentStore.recordsKey,
        SecureSettingsConsentStore.unreadableKey,
      ]) {
        final raw = HiveService.readSecureSetting(key);
        expect(
          raw is String && raw.contains('"acct":"a"'),
          isFalse,
          reason: 'ham kayıt $key içinde iz kalmadı',
        );
      }
    });
  });

  group('yeniden açılış: içeriksiz bayrak', () {
    test('bayrak İÇERİKSİZ: tek anahtar; değer yalnız sürüm, zaman ve sayaç; '
        'hesap/izin YOK', () async {
      await failedWithdrawal(ConsentPurpose.crashReport);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {PendingWithdrawalFlag.key});
      expect(
        prefs.get(PendingWithdrawalFlag.key),
        matches(RegExp(r'^v2:\d+:0$')),
      );
    });

    test('yeniden açılışta bayrak varsa hesaba bağlı HER verili izin kapalı; '
        'disk açılışta yeniden yazılmaz', () async {
      await failedWithdrawal(ConsentPurpose.crashReport);
      final rawBefore = HiveService.readSecureSetting(
        SecureSettingsConsentStore.recordsKey,
      );
      await restartProcess();
      for (final p in ConsentPurpose.values) {
        expect(
          store.read().isGranted(p, accountId: 'a'),
          isFalse,
          reason: 'A ${p.name}',
        );
      }
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'b'),
        isFalse,
        reason: 'B de kapalı (hangi izin geri çekildi bilinmez: güvenli yön)',
      );
      expect(ConsentLocal.crashReportingConsented(), isFalse);
      expect(
        HiveService.readSecureSetting(SecureSettingsConsentStore.recordsKey),
        rawBefore,
        reason: 'okuma diske yazmaz',
      );
      expect(
        disk().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isTrue,
        reason: 'disk eski halini taşır; kapatma bellekte',
      );
    });

    test('kullanıcı yeniden karar verince bayrak silinir; kapatma kalıcı olur, '
        'karar verilmeyen izinler kapalı kalır', () async {
      await failedWithdrawal(ConsentPurpose.crashReport);
      await restartProcess();
      restoreDisk();
      final granted = store.read().withGrant(
        ConsentPurpose.crashReport,
        at: t0.add(const Duration(hours: 1)),
        source: 'test',
        accountId: 'a',
      );
      expect(await store.write(granted), isTrue);
      expect(await flagPersisted(), isFalse);
      for (var i = 0; i < 2; i++) {
        expect(
          store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
          isTrue,
          reason: 'verilen izin açık (açılış $i)',
        );
        for (final p in [
          ConsentPurpose.aiTransfer,
          ConsentPurpose.health,
          ConsentPurpose.externalAccess,
        ]) {
          expect(
            store.read().isGranted(p, accountId: 'a'),
            isFalse,
            reason: 'karar verilmedi: ${p.name} kapalı (açılış $i)',
          );
        }
        expect(
          store.read().isGranted(ConsentPurpose.crashReport, accountId: 'b'),
          isFalse,
        );
        await restartProcess(); // bayrak yok: disk esas
      }
    });

    test('bayrak yokken yeniden açılış diski olduğu gibi okur', () async {
      await restartProcess();
      expect(store.read(), initial());
    });

    test('bayrağın değeri false ise (silinemeyen bayrak) açılışta YOK sayılır; '
        'başka tür/bozuk değer VAR sayılır', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(PendingWithdrawalFlag.key, false);
      await restartProcess();
      expect(store.read(), initial(), reason: 'false: bekleyen geri çekme yok');
      await prefs.setString(PendingWithdrawalFlag.key, 'bozuk');
      await restartProcess();
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isFalse,
        reason: 'beklenmeyen değer kapalı-başarısız',
      );
    });

    test('niyet önce: yazım başlamadan kapı kapalı ve bayrak kalıcı; başarılı '
        'yazım ikisini de siler', () async {
      final next = store.read().withWithdrawal(
        ConsentPurpose.crashReport,
        at: t0,
        source: 'test',
        accountId: 'a',
      );
      expect(await store.holdPendingWithdrawal(next), isTrue);
      // Henüz hiçbir şey yazılmadı: disk "verildi", kapı kapalı, bayrak var.
      expect(
        disk().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isTrue,
      );
      expect(ConsentLocal.crashReportingConsented(), isFalse);
      expect(await flagPersisted(), isTrue);
      expect(await store.write(next), isTrue);
      expect(await flagPersisted(), isFalse);
      expect(
        disk().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isFalse,
      );
      expect(ConsentLocal.crashReportingConsented(), isFalse);
    });

    test('süreç yazımın ORTASINDA ölürse (yazım atar): bayrak kalır, yeniden '
        'açılışta kapalı', () async {
      final next = store.read().withWithdrawal(
        ConsentPurpose.crashReport,
        at: t0,
        source: 'test',
        accountId: 'a',
      );
      await store.holdPendingWithdrawal(next);
      SecureSettingsConsentStore.secureWriter = (key, value) async =>
          throw StateError('süreç öldü');
      await expectLater(store.write(next), throwsStateError);
      await restartProcess();
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isFalse,
      );
    });

    test('başarısız (yazılamayan) VERME bekleyen bayrağı ve örtüyü SİLMEZ; '
        'yalnız başarılı yazım siler', () async {
      await failedWithdrawal(ConsentPurpose.crashReport);
      final grant = store.read().withGrant(
        ConsentPurpose.health,
        at: t0,
        source: 'test',
        accountId: 'b',
      );
      expect(await store.write(grant), isFalse);
      expect(await flagPersisted(), isTrue);
      expect(ConsentLocal.crashReportingConsented(), isFalse);
      await restartProcess();
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isFalse,
      );
    });

    test('açılışta üretilen kapatma olayları açılış anını ve ayırt edici '
        'kaynağı taşır (kullanıcı kararı gibi görünmez)', () async {
      await failedWithdrawal(ConsentPurpose.crashReport);
      resetConsentProcessState();
      final boot = DateTime.utc(2026, 12, 4, 0, 5);
      PendingWithdrawalFlag.clock = () => boot;
      await PendingWithdrawalFlag.load();
      restoreDisk();
      for (final account in ['a', 'b']) {
        final last = store
            .read()
            .history(ConsentPurpose.crashReport, accountId: account)
            .last;
        expect(last.granted, isFalse, reason: account);
        expect(last.decidedAt, boot, reason: account);
        expect(last.source, PendingWithdrawalFlag.recoverySource);
      }
      // Kullanıcı yeniden karar verince bu olaylar kalıcı olur (kanıt zinciri).
      expect(
        await store.write(
          store.read().withGrant(
            ConsentPurpose.health,
            at: boot.add(const Duration(minutes: 1)),
            source: 'test',
            accountId: 'a',
          ),
        ),
        isTrue,
      );
      expect(
        disk().history(ConsentPurpose.crashReport, accountId: 'b').last.source,
        PendingWithdrawalFlag.recoverySource,
      );
    });

    test(
      'açılış sırası (kaynak tripwire): bayrak Hive AÇILMADAN önce yüklenir',
      () {
        // Açılış adımları `BootPreparation.run` içindedir (LIFE-226).
        final src = File(
          'lib/features/system/recovery/boot_preparation.dart',
        ).readAsStringSync();
        final load = src.indexOf('await PendingWithdrawalFlag.load();');
        // Yorum satırlarındaki anmalar değil, gerçek çağrı ifadesi.
        final init = src.indexOf('await HiveService.init();');
        expect(
          load,
          greaterThan(0),
          reason: 'BootPreparation bayrağı yüklemeli',
        );
        expect(init, greaterThan(0));
        expect(
          load,
          lessThan(init),
          reason:
              'Hive açıldıktan sonra yüklenirse aradaki aralıkta kök '
              'dinleyici kapıyı bayraksız okur (gözden geçiren P1)',
        );
      },
    );

    test(
      'GERÇEK çift hata (disk + bayrak): bu süreçte kapalı; yeniden açılışta '
      'disk eski haliyle görünür (KALAN SINIR, belgeli)',
      () async {
        PendingWithdrawalFlag.prefs = brokenPrefs;
        SecureSettingsConsentStore.secureWriter = swallowWrites;
        final next = store.read().withWithdrawal(
          ConsentPurpose.crashReport,
          at: t0,
          source: 'test',
          accountId: 'a',
        );
        expect(
          await store.holdPendingWithdrawal(next),
          isFalse,
          reason: 'bayrak kalıcı yazılamadı',
        );
        expect(await store.write(next), isFalse);
        expect(
          ConsentLocal.crashReportingConsented(),
          isFalse,
          reason: 'bu süreç boyunca yine kapalı',
        );
        await restartProcess();
        expect(
          store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
          isTrue,
          reason:
              'sınır: iki depo da yazılamadıysa yeniden açılışta eski kayıt '
              'görünür; sürpriz değişirse bu test düşer',
        );
      },
    );

    test('bayrak OKUNAMAZSA açılışta kapalı-başarısız; yeniden karar normal '
        'yoldan açar', () async {
      resetConsentProcessState();
      PendingWithdrawalFlag.prefs = brokenPrefs;
      await PendingWithdrawalFlag.load();
      for (final p in ConsentPurpose.values) {
        expect(
          store.read().isGranted(p, accountId: 'a'),
          isFalse,
          reason: p.name,
        );
      }
      expect(
        await store.write(
          store.read().withGrant(
            ConsentPurpose.crashReport,
            at: t0.add(const Duration(hours: 1)),
            source: 'test',
            accountId: 'a',
          ),
        ),
        isTrue,
      );
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isTrue,
      );
    });
  });

  group('YENİ-55: silinemeyen bayrak döngüsü sınırlı', () {
    var tick = 0;
    DateTime fakeClock() =>
        DateTime.utc(2026, 12, 4).add(Duration(hours: tick));

    /// Yeniden açılış; her açılış ayrı zaman damgası alır. [prefs] verilirse
    /// sıfırlamadan sonra takılır.
    Future<void> boot({Future<SharedPreferences> Function()? prefs}) async {
      tick++;
      resetConsentProcessState();
      PendingWithdrawalFlag.clock = fakeClock;
      if (prefs != null) PendingWithdrawalFlag.prefs = prefs;
      await PendingWithdrawalFlag.load();
    }

    /// Kullanıcı açılıştan sonra bir izni yeniden verir (başarılı yazım).
    Future<void> regrant() async {
      final next = store.read().withGrant(
        ConsentPurpose.crashReport,
        at: t0.add(Duration(days: tick)),
        source: 'test',
        accountId: 'a',
      );
      expect(await store.write(next), isTrue);
    }

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test(
      'bayrak SİLİNEMİYOR (remove/setBool başarısız): 3 açılıştan sonra '
      'yeniden kapatma durur, bilgi durumu üretilir, bayrak "uygulandı"',
      () async {
        tick = 0;
        PendingWithdrawalFlag.clock = fakeClock;
        await failedWithdrawal(ConsentPurpose.crashReport);
        final real = await SharedPreferences.getInstance();
        Future<SharedPreferences> stuck() async => _StuckPrefs(real);

        for (var i = 1; i <= PendingWithdrawalFlag.maxApplications; i++) {
          await boot(prefs: stuck);
          expect(
            store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
            isFalse,
            reason: 'açılış $i: güvenli yön, kapalı',
          );
          expect(
            PendingWithdrawalFlag.notice,
            i == 1
                ? PendingWithdrawalNotice.permissionsClosed
                : PendingWithdrawalNotice.none,
            reason: 'bilgi yalnız ilk kapatmada',
          );
          await settle();
          await regrant(); // silme başarısız: bayrak kalır
          expect(real.get(PendingWithdrawalFlag.key), isNotNull);
        }

        await boot(prefs: stuck);
        expect(
          store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
          isTrue,
          reason: 'sınır aşıldı: kullanıcının yeniden verdiği izin kapanmaz',
        );
        expect(
          PendingWithdrawalFlag.notice,
          PendingWithdrawalNotice.loopStopped,
        );
        await settle();
        expect(
          real.get(PendingWithdrawalFlag.key),
          matches(RegExp(r'^v2:\d+:3:done$')),
        );

        await boot(prefs: stuck);
        expect(
          store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
          isTrue,
          reason: '"uygulandı" bayrak sonraki açılışta da kapatmaz',
        );
        expect(PendingWithdrawalFlag.notice, PendingWithdrawalNotice.none);
      },
    );

    test(
      'PREFS BOZUK (okunamaz, yazılamaz): sayaç izin kaydındaki '
      'açılış kapatmalarından sayılır; 3. açılıştan sonra döngü biter',
      () async {
        tick = 0;
        for (var i = 1; i <= PendingWithdrawalFlag.maxApplications; i++) {
          await boot(prefs: brokenPrefs);
          expect(
            store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
            isFalse,
            reason: 'açılış $i: okunamayan bayrak kapalı-başarısız',
          );
          await regrant();
        }
        await boot(prefs: brokenPrefs);
        expect(
          store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
          isTrue,
          reason: 'döngü sınırlı: izin yeniden kapanmıyor',
        );
        expect(
          PendingWithdrawalFlag.notice,
          PendingWithdrawalNotice.loopStopped,
        );
      },
    );

    test('eski sürüm bayrağı (true) tek seferlik kapatır, bilgi üretir; '
        'başarılı yazım silince döngü olmaz', () async {
      tick = 0;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(PendingWithdrawalFlag.key, true);
      await boot();
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isFalse,
      );
      expect(
        PendingWithdrawalFlag.notice,
        PendingWithdrawalNotice.permissionsClosed,
      );
      await regrant();
      expect(await flagPersisted(), isFalse);
    });

    test(
      'GERİ ÇEKME DİSKE HİÇ YAZILAMIYOR: sayaç dolsa da (4., 5. açılış) izinler '
      'KAPALI kalır; yalnız bildirim/sayaç durur',
      () async {
        tick = 0;
        PendingWithdrawalFlag.clock = fakeClock;
        await failedWithdrawal(ConsentPurpose.crashReport);
        for (var i = 1; i <= 5; i++) {
          await boot();
          SecureSettingsConsentStore.secureWriter = swallowWrites;
          for (final p in ConsentPurpose.values) {
            expect(
              store.read().isGranted(p, accountId: 'a'),
              isFalse,
              reason: 'açılış $i: ${p.name} kapalı (disk eski "verildi")',
            );
          }
          expect(
            disk().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
            isTrue,
            reason: 'disk gerçekten yazılamadı',
          );
          expect(
            await SecureSettingsConsentStore.persistBootClosure(),
            isFalse,
            reason: 'yazım denemesi başarısız; kapatma bellekte sürer',
          );
          expect(
            PendingWithdrawalFlag.notice,
            i == 4
                ? PendingWithdrawalNotice.loopStopped
                : i == 1
                ? PendingWithdrawalNotice.permissionsClosed
                : PendingWithdrawalNotice.none,
            reason: 'bildirim açılış $i',
          );
          await settle();
        }
      },
    );

    test('yazım çalışıyorsa kapatma görüntüsü açılışta BİR KEZ diske işlenir '
        've bayrak temizlenir', () async {
      await failedWithdrawal(ConsentPurpose.crashReport);
      await boot();
      expect(await SecureSettingsConsentStore.persistBootClosure(), isTrue);
      expect(
        disk().isGranted(ConsentPurpose.crashReport, accountId: 'a'),
        isFalse,
      );
      expect(await flagPersisted(), isFalse);
    });

    test('geri çekme ZATEN diskte, bayrak kalmış: persistBootClosure bayrağı '
        'temizler, bildirim çıkmaz', () async {
      tick = 0;
      await failedWithdrawal(ConsentPurpose.crashReport);
      restoreDisk();
      // Geri çekme (tüm izinler) diske işlendi ama bayrak silinememiş.
      var closed = store.read();
      for (final p in ConsentPurpose.values) {
        closed = closed.withWithdrawal(
          p,
          at: t0,
          source: PendingWithdrawalFlag.recoverySource,
        );
      }
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.recordsKey,
        ConsentCodec.encode(closed),
      );
      final real = await SharedPreferences.getInstance();
      expect(real.containsKey(PendingWithdrawalFlag.key), isTrue);
      await boot();
      store.read(); // karar + bildirim üretimi
      expect(await SecureSettingsConsentStore.persistBootClosure(), isTrue);
      expect(await flagPersisted(), isFalse);
      expect(PendingWithdrawalFlag.notice, PendingWithdrawalNotice.none);
    });

    test(
      'raise() yazamazsa eski "uygulandı" bayrağı silinmeye çalışılır; '
      'silinemese de bu süreçte yeni geri çekme KAPATIR (done a takılmaz)',
      () async {
        for (final removeWorks in [true, false]) {
          tick = 0;
          SharedPreferences.setMockInitialValues({
            PendingWithdrawalFlag.key: 'v2:1:3:done',
          });
          final real = await SharedPreferences.getInstance();
          await boot();
          PendingWithdrawalFlag.prefs = () async => _StuckPrefs(
            real,
            setStringWorks: false,
            removeWorks: removeWorks,
          );
          SecureSettingsConsentStore.secureWriter = swallowWrites;
          final next = store.read().withWithdrawal(
            ConsentPurpose.health,
            at: t0,
            source: 'test',
            accountId: 'a',
          );
          expect(await store.holdPendingWithdrawal(next), isFalse);
          expect(
            real.containsKey(PendingWithdrawalFlag.key),
            !removeWorks,
            reason: 'removeWorks=$removeWorks: eski done bayrağı',
          );
          expect(
            store.read().isGranted(ConsentPurpose.health, accountId: 'a'),
            isFalse,
            reason: 'yeni gerçek geri çekme bu süreçte kapalı',
          );
        }
      },
    );

    test(
      'bilgi durumu sağlayıcıdan okunur ve "gördüm" ile sıfırlanır',
      () async {
        tick = 0;
        await failedWithdrawal(ConsentPurpose.crashReport);
        await boot();
        store.read(); // ilk okuma kararı verir
        final c = ProviderContainer();
        addTearDown(c.dispose);
        expect(
          c.read(pendingWithdrawalNoticeProvider),
          PendingWithdrawalNotice.permissionsClosed,
        );
        c.read(pendingWithdrawalNoticeProvider.notifier).acknowledge();
        expect(
          c.read(pendingWithdrawalNoticeProvider),
          PendingWithdrawalNotice.none,
        );
      },
    );
  });

  group('sağlayıcı katmanı: invalidate sonrası da kapalı', () {
    ProviderContainer make() {
      final c = ProviderContainer(
        overrides: [
          consentAccountIdProvider.overrideWithValue('a'),
          consentEffectsProvider.overrideWithValue(const NoConsentEffects()),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    for (final p in [
      ConsentPurpose.crashReport,
      ConsentPurpose.health,
      ConsentPurpose.externalAccess,
    ]) {
      test('${p.name}: yazılamayan geri çekmeden sonra ConsentSnapshotNotifier '
          'yenilense de KAPALI', () async {
        final c = make();
        expect(
          c.read(consentSnapshotProvider).isGranted(p, accountId: 'a'),
          isTrue,
        );
        SecureSettingsConsentStore.secureWriter = swallowWrites;
        final r = await c
            .read(consentServiceProvider)
            .withdraw(p, source: 'test');
        expect(r.outcome, ConsentOutcome.withdrawnUnsaved);
        c.invalidate(consentSnapshotProvider);
        expect(
          c.read(consentSnapshotProvider).isGranted(p, accountId: 'a'),
          isFalse,
          reason: 'yenilenen durum diskten değil depodan (örtü dahil) okur',
        );
        expect(
          c.read(consentServiceProvider).snapshot.isGranted(p, accountId: 'a'),
          isFalse,
        );
      });
    }
  });
}

/// Bayrağı SİLEMEYEN (remove/setBool başarısız), ama okuyan ve `setString`
/// yazabilen tercih deposu (silinemeyen bayrak senaryosu).
class _StuckPrefs implements SharedPreferences {
  _StuckPrefs(
    this._inner, {
    this.setStringWorks = true,
    this.removeWorks = false,
  });
  final SharedPreferences _inner;
  final bool setStringWorks;
  final bool removeWorks;

  @override
  Object? get(String key) => _inner.get(key);

  @override
  bool containsKey(String key) => _inner.containsKey(key);

  @override
  Future<bool> remove(String key) async =>
      removeWorks ? _inner.remove(key) : false;

  @override
  Future<bool> setBool(String key, bool value) async => false;

  @override
  Future<bool> setString(String key, String value) async =>
      setStringWorks ? _inner.setString(key, value) : false;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
