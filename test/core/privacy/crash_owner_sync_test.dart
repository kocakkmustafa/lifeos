// Sahip değişimi (c127c4d): hesap değişince Sentry yürütücüsü yeni sahibin R3
// kaydına göre yeniden uygulanır. Sentry sentetik DSN ile, ağ yok.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/privacy/pending_purge.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/consent_fixtures.dart' show resetConsentProcessState;

void main() {
  late Directory tempDir;
  late int inits;
  late int closes;
  String? owner;
  final account = StateProvider<String?>((ref) => null);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    resetConsentProcessState();
    tempDir = await Directory.systemTemp.createTemp('lifeos_crash_owner_');
    await HiveService.initForTesting(tempDir.path);
    CrashReportingRuntime.debugReset();
    inits = 0;
    closes = 0;
    CrashReportingRuntime.debugInit = (configure) async {
      await configure(
        SentryFlutterOptions(dsn: 'https://public@sentry.invalid/1'),
      );
      inits++;
    };
    CrashReportingRuntime.debugClose = () async => closes++;
    CrashReportingRuntime.configure(
      dsn: 'https://public@sentry.invalid/1',
      environment: 'test',
    );
    owner = null;
    final previous = ConsentLocal.ownerId;
    ConsentLocal.ownerId = () => owner;
    addTearDown(() => ConsentLocal.ownerId = previous);
    // A'nın R3 kaydı + yerel bayrak açık.
    await const SecureSettingsConsentStore().write(
      ConsentSnapshot.empty.withGrant(
        ConsentPurpose.crashReport,
        at: DateTime.utc(2026, 12, 3),
        source: 'test',
        accountId: 'a',
      ),
    );
    await HiveService.writeCrashReportingEnabled(true);
  });

  tearDown(() async {
    resetConsentProcessState();
    CrashReportingRuntime.debugReset();
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  ProviderContainer make() {
    final c = ProviderContainer(
      overrides: [
        consentAccountIdProvider.overrideWith((ref) => ref.watch(account)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> signInAs(ProviderContainer c, String? id) async {
    owner = id;
    c.read(account.notifier).state = id;
    await c.pump(); // Riverpod 3: bağımlı sağlayıcılar ve dinleyiciler
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  test('açılışta oturum geç yüklenir: sahip A gelince Sentry başlar', () async {
    final c = make();
    c.listen(crashOwnerSyncProvider, (_, _) {}); // kök izler (app.dart)
    await CrashReportingRuntime.apply(
      crashReportingAllowed(),
    ); // açılış: oturum yok
    expect(CrashReportingRuntime.isRunning, isFalse);
    await signInAs(c, 'a');
    expect(CrashReportingRuntime.isRunning, isTrue);
    expect(inits, 1);
  });

  test(
    'A çıkış yapınca ya da B girince Sentry KAPANIR; A dönünce açılır',
    () async {
      final c = make();
      c.listen(crashOwnerSyncProvider, (_, _) {}); // kök izler (app.dart)
      await signInAs(c, 'a');
      expect(CrashReportingRuntime.isRunning, isTrue);
      await signInAs(c, null);
      expect(CrashReportingRuntime.isRunning, isFalse, reason: 'çıkış');
      await signInAs(c, 'a');
      expect(CrashReportingRuntime.isRunning, isTrue);
      await signInAs(c, 'b');
      expect(CrashReportingRuntime.isRunning, isFalse, reason: 'yeni sahip');
      expect(closes, 2);
      await signInAs(c, 'a');
      expect(
        CrashReportingRuntime.isRunning,
        isTrue,
        reason: 'kayıt silinmedi',
      );
    },
  );

  group('uçuştaki R3 verme etkisi sahibi yeniden doğrular (Codex P1)', () {
    test('verme saklanırken sahip B olduysa Sentry AÇILMAZ', () async {
      owner = 'b'; // verme A için başladı; etki çalışırken oturum B
      await const CoreConsentEffects().setCrashReporting(true);
      expect(CrashReportingRuntime.isRunning, isFalse);
      expect(inits, 0);
    });

    test('verme saklanırken oturum kapandıysa Sentry AÇILMAZ', () async {
      owner = null;
      await const CoreConsentEffects().setCrashReporting(true);
      expect(CrashReportingRuntime.isRunning, isFalse);
    });

    test('aynı hesapta verme tamamlanınca Sentry açılır', () async {
      owner = 'a';
      await const CoreConsentEffects().setCrashReporting(true);
      expect(CrashReportingRuntime.isRunning, isTrue);
      expect(inits, 1);
    });

    test('Sentry B açıkken geç gelen A verme etkisi onu kapatır', () async {
      owner = 'a';
      await const CoreConsentEffects().setCrashReporting(true);
      expect(CrashReportingRuntime.isRunning, isTrue);
      owner = 'b';
      await const CoreConsentEffects().setCrashReporting(true);
      expect(CrashReportingRuntime.isRunning, isFalse);
    });
  });

  group('bayrak yazımı hata verdiğinde (gözden geçiren, ddb6dc1d)', () {
    Future<void> failing(bool _) async => throw StateError('disk');
    final effects = CoreConsentEffects(writeFlag: failing);

    test('geri çekme: bayrak true kalsa da Sentry KAPANIR', () async {
      owner = 'a';
      await const CoreConsentEffects().setCrashReporting(true);
      expect(CrashReportingRuntime.isRunning, isTrue);
      // Kayıt hâlâ "verildi", bayrak hâlâ true: kapı true döner.
      expect(crashReportingAllowed(), isTrue);
      await expectLater(effects.setCrashReporting(false), throwsStateError);
      expect(CrashReportingRuntime.isRunning, isFalse);
      expect(closes, 1);
    });

    test(
      'verme: bayrak yazımı atınca Sentry açılmaz (bayrak kapalı)',
      () async {
        await HiveService.writeCrashReportingEnabled(false);
        owner = 'a';
        await expectLater(effects.setCrashReporting(true), throwsStateError);
        expect(CrashReportingRuntime.isRunning, isFalse);
        expect(inits, 0);
      },
    );
  });

  group('yazılamayan R3 geri çekmesi (LIFE-225, LIFE-155b §7)', () {
    // Gerçek hata zinciri: kayıt YAZILAMIYOR ve yerel bayrak yazımı da atıyor
    // (bayrak hâlâ true). Kapıyı yalnız kayıt (örtü) kapalı tutabilir.
    ProviderContainer makeFailing() {
      final c = ProviderContainer(
        overrides: [
          consentAccountIdProvider.overrideWith((ref) => ref.watch(account)),
          consentEffectsProvider.overrideWithValue(
            CoreConsentEffects(
              writeFlag: (_) async => throw StateError('disk dolu'),
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('sahip A→B→A: A dönse bile Sentry AÇILMAZ (kapı diskteki eski '
        '"verildi"yi görmez)', () async {
      final c = makeFailing();
      c.listen(crashOwnerSyncProvider, (_, _) {}); // kök izler (app.dart)
      await signInAs(c, 'a');
      expect(CrashReportingRuntime.isRunning, isTrue);

      SecureSettingsConsentStore.secureWriter = (key, value) async {};
      final r = await c
          .read(consentServiceProvider)
          .withdraw(ConsentPurpose.crashReport, source: 'test');
      expect(r.outcome, ConsentOutcome.withdrawnUnsaved);
      expect(CrashReportingRuntime.isRunning, isFalse);
      expect(
        HiveService.readCrashReportingEnabled(),
        isTrue,
        reason: 'önkoşul: yerel bayrak yazımı atmıştı, hâlâ true',
      );

      await signInAs(c, 'b');
      await signInAs(c, 'a');
      expect(
        CrashReportingRuntime.isRunning,
        isFalse,
        reason: 'A döndü; diskte "verildi" duruyor ama geri çekme örtüde',
      );
      expect(crashReportingAllowed(), isFalse);
      expect(inits, 1, reason: 'Sentry yeniden başlatılmadı');
    });

    test('yeniden açılışta (bayrak) A için Sentry AÇILMAZ', () async {
      final c = makeFailing();
      await signInAs(c, 'a');
      SecureSettingsConsentStore.secureWriter = (key, value) async {};
      await c
          .read(consentServiceProvider)
          .withdraw(ConsentPurpose.crashReport, source: 'test');
      expect(HiveService.readCrashReportingEnabled(), isTrue);

      // Uygulama yeniden açılır: süreç içi durum gider, bayrak kalır.
      resetConsentProcessState();
      await PendingWithdrawalFlag.load();
      await CrashReportingRuntime.apply(crashReportingAllowed());
      expect(crashReportingAllowed(), isFalse);
      expect(CrashReportingRuntime.isRunning, isFalse);
    });
  });

  test('izin kaydı yenilenince (invalidate) dinleyici bozulmaz', () async {
    final c = make();
    c.listen(crashOwnerSyncProvider, (_, _) {}); // kök izler (app.dart)
    await signInAs(c, 'a');
    c.invalidate(consentSnapshotProvider);
    await signInAs(c, 'b');
    expect(CrashReportingRuntime.isRunning, isFalse);
  });

  group('the reporting follows an erased consent (LIFEOS-M17)', () {
    // Nobody signs out here: the listener on the owner has nothing to do.
    Future<ConsentService> running(String id) async {
      final c = make();
      c.listen(crashOwnerSyncProvider, (_, _) {});
      await signInAs(c, id);
      return c.read(consentServiceProvider);
    }

    Future<void> grantAlsoFor(String id) async {
      const store = SecureSettingsConsentStore();
      await store.write(
        store.read().withGrant(
          ConsentPurpose.crashReport,
          at: DateTime.utc(2026, 12, 4),
          source: 'test',
          accountId: id,
        ),
      );
    }

    bool consentOf(String id) => const SecureSettingsConsentStore()
        .read()
        .isGranted(ConsentPurpose.crashReport, accountId: id);

    test('own consent erased while signed in: Sentry closes', () async {
      final s = await running('a');
      expect(CrashReportingRuntime.isRunning, isTrue);
      expect(await s.purgeAccount('a'), isTrue);
      await pumpEventQueue();
      expect(CrashReportingRuntime.isRunning, isFalse);
      expect(closes, 1);
    });

    test('an erase finished by a later attempt closes it too', () async {
      final s = await running('a');
      await PendingPurgeQueue.add('a', at: DateTime.utc(2026, 12, 5));
      expect(await s.retryPendingPurges(), 0);
      await pumpEventQueue();
      expect(consentOf('a'), isFalse);
      expect(CrashReportingRuntime.isRunning, isFalse);
    });

    test("another account's consent erased: the owner's reporting and "
        'consent stay', () async {
      await grantAlsoFor('b');
      final s = await running('a');
      expect(await s.purgeAccount('b'), isTrue);
      await pumpEventQueue();
      expect(CrashReportingRuntime.isRunning, isTrue);
      expect(closes, 0);
      expect(consentOf('a'), isTrue);
    });

    test("own consent erased: another account's consent stays and works "
        'when it signs in', () async {
      await grantAlsoFor('b');
      final c = make();
      c.listen(crashOwnerSyncProvider, (_, _) {});
      await signInAs(c, 'a');
      await c.read(consentServiceProvider).purgeAccount('a');
      await pumpEventQueue();
      expect(CrashReportingRuntime.isRunning, isFalse);
      expect(consentOf('b'), isTrue);
      await signInAs(c, 'b');
      expect(CrashReportingRuntime.isRunning, isTrue);
    });

    test('an erase never starts a reporting that was off', () async {
      await grantAlsoFor('b');
      final s = await running('a');
      await CrashReportingRuntime.apply(false);
      expect(crashReportingAllowed(), isTrue);
      await s.purgeAccount('b');
      await pumpEventQueue();
      expect(CrashReportingRuntime.isRunning, isFalse);
      expect(inits, 1);
    });

    test('a close that fails does not fail the erase', () async {
      final s = await running('a');
      CrashReportingRuntime.debugClose = () async => throw StateError('x');
      expect(await s.purgeAccount('a'), isTrue);
      await pumpEventQueue();
      expect(consentOf('a'), isFalse);
    });
  });
}
