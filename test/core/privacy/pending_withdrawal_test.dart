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
    expect(await store.write(next), isFalse, reason: 'disk yazamadı');
    await store.holdUnsavedWithdrawal(next);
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
      await store.holdUnsavedWithdrawal(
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
    test(
      'bayrak İÇERİKSİZ: tek anahtar, değeri true; hesap/izin/zaman YOK',
      () async {
        await failedWithdrawal(ConsentPurpose.crashReport);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getKeys(), {PendingWithdrawalFlag.key});
        expect(prefs.get(PendingWithdrawalFlag.key), true);
      },
    );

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
        expect(await store.write(next), isFalse);
        expect(
          await store.holdUnsavedWithdrawal(next),
          isFalse,
          reason: 'bayrak kalıcı yazılamadı',
        );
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
