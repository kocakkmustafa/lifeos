// L2-023: rıza sahipliği ve geri çekme. Kapalı ya da yazılamayan depo "kaydedildi"
// demez; eski bir geri çekme (yarış, hesap değişimi, geç sunucu yanıtı) sonradan
// verilen izni silmez; izin verildiği hesapta kalır.
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/privacy/ai_gateway_consent_remote.dart';
import 'package:lifeos/core/privacy/consent_process_memory.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/services/diagnostics_settings_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/consent/consent_codec.dart';

import '../../helpers/consent_fixtures.dart' show resetConsentProcessState;

class _Remote implements ConsentRemote {
  final calls = <String>[];

  /// Sıradaki çağrıların hatası (boş ya da null: başarılı).
  final failures = <Object?>[];
  Completer<void>? gate;

  Future<void> _run(String call) async {
    calls.add(call);
    await gate?.future;
    final e = failures.isEmpty ? null : failures.removeAt(0);
    if (e != null) throw e;
  }

  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) => _run('PUT $account ${scope.join(',')}');

  @override
  Future<void> delete({required String account}) => _run('DELETE $account');
}

class _Effects implements ConsentEffects {
  final calls = <String>[];
  @override
  Future<void> setCrashReporting(bool enabled) async =>
      calls.add('crash:$enabled');
  @override
  Future<void> healthWithdrawn() async => calls.add('health');
  @override
  Future<void> externalWithdrawn() async => calls.add('external');
}

class _UnsavedScopeStore extends InMemoryConsentStore {
  bool failScope = false;

  @override
  Future<bool> writeSyncedScope(String account, String scope) async =>
      failScope ? false : await super.writeSyncedScope(account, scope);
}

class _SlowStore extends InMemoryConsentStore {
  _SlowStore(this.gate);
  final Future<void> gate;
  bool slow = false;

  @override
  Future<bool> write(ConsentSnapshot snapshot) async {
    if (slow) await gate;
    return super.write(snapshot);
  }
}

class _Client extends http.BaseClient {
  _Client(this.handler);
  final Future<http.StreamedResponse> Function(http.BaseRequest) handler;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      handler(request);
}

void main() {
  const a = 'acct-a';
  const b = 'acct-b';
  const r1 = ConsentPurpose.aiTransfer;
  const r3 = ConsentPurpose.crashReport;
  final t0 = DateTime.utc(2026, 12, 3, 9);
  late DateTime now;
  late String? account;
  late _Remote remote;
  late _Effects effects;

  ConsentService make(ConsentStore store, {ConsentEffects? fx}) =>
      ConsentService(
        store: store,
        remote: remote,
        effects: fx ?? effects,
        accountId: () => account,
        onSnapshot: (_) {},
        clock: () => now,
      );

  setUp(() {
    ConsentService.debugResetQueues();
    now = t0;
    account = a;
    remote = _Remote();
    effects = _Effects();
  });

  group('kapalı ya da yazılamayan depo', () {
    const store = SecureSettingsConsentStore();
    late Directory dir;

    Future<void> closeBox() => Hive.box<dynamic>('secure_settings').close();
    Future<void> openBox() => HiveService.initForTesting(dir.path);
    ConsentSnapshot disk() => ConsentCodec.decode(
      HiveService.readSecureSetting(SecureSettingsConsentStore.recordsKey),
    );

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      resetConsentProcessState();
      dir = await Directory.systemTemp.createTemp('lifeos_consent_owner_');
      await openBox();
      expect(
        await store.write(
          ConsentSnapshot.empty
              .withGrant(r3, at: t0, source: 't', accountId: a)
              .withGrant(r3, at: t0, source: 't', accountId: b),
        ),
        isTrue,
      );
    });

    tearDown(() async {
      resetConsentProcessState();
      await Hive.deleteFromDisk();
      await dir.delete(recursive: true);
    });

    test('oturumsuz geri çekme kapalı depoda: depo sonra açılınca hiçbir '
        'hesabın izni açık görünmez', () async {
      account = null;
      await closeBox();
      final r = await make(store).withdraw(r3, source: 's');
      expect(r.outcome, ConsentOutcome.withdrawnUnsaved);
      await openBox();
      expect(store.read().isGranted(r3, accountId: a), isFalse);
      expect(store.read().isGranted(r3, accountId: b), isFalse);
    });

    test('depo karar sürerken açılırsa diğer hesapların kaydı '
        'ezilmez', () async {
      await closeBox();
      final gate = Completer<void>();
      final real = await SharedPreferences.getInstance();
      PendingWithdrawalFlag.prefs = () async {
        await gate.future;
        return real;
      };
      final done = make(store).withdraw(r3, source: 's');
      await Future<void>.delayed(Duration.zero);
      await openBox();
      gate.complete();
      expect((await done).outcome, ConsentOutcome.done);
      expect(disk().isGranted(r3, accountId: b), isTrue);
      expect(disk().status(r3, accountId: a), ConsentStatus.withdrawn);
      expect(disk().history(r3, accountId: a), hasLength(2), reason: 'kanıt');
    });

    test('kapalı depoda verme reddedilir ve sunucuya gitmez', () async {
      await closeBox();
      final r = await make(store).grant(r1, source: 's');
      expect(r.outcome, ConsentOutcome.storageFailed);
      expect(remote.calls, isEmpty);
    });

    test('kapalı depoda geri çekme sunucuya yine bildirilir', () async {
      await make(store).grant(r1, source: 's');
      remote.calls.clear();
      await closeBox();
      final r = await make(store).withdraw(r1, source: 's');
      expect(r.outcome, ConsentOutcome.withdrawnUnsaved);
      expect(remote.calls, ['DELETE $a']);
    });

    test('kapalı depoda kapsam dokunuşu sessiz kalmaz', () async {
      await make(store).grant(r1, source: 's');
      await closeBox();
      final r = await make(
        store,
      ).setAiScope(AiDataClass.finance, true, source: 's');
      expect(r?.outcome, ConsentOutcome.storageFailed);
    });

    test('kapalı depoda sunucu eşitlemesi "eşit" demez', () async {
      await closeBox();
      expect(await make(store).retryPending(), isFalse);
      expect(remote.calls, isEmpty);
    });

    test('silme sürerken kutu kapanırsa "silindi" denmez', () async {
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.unreadableKey,
        '{"acct":"$a", bozuk',
      );
      SecureSettingsConsentStore.secureWriter = (key, value) => closeBox();
      expect(await store.purgeAccount(a), isFalse);
    });

    test('hesap silme, o sırada yazılan başka hesabın sunucu durumunu '
        'ezmez', () async {
      await store.writeSyncedScope(a, 'normal');
      SecureSettingsConsentStore.secureWriter = (key, value) async {
        await HiveService.writeSecureSetting(key, value);
        if (key == SecureSettingsConsentStore.recordsKey) {
          await store.writeSyncedScope(b, '?');
        }
      };
      expect(await store.purgeAccount(a), isTrue);
      expect(store.readSyncedScope(a), isNull);
      expect(store.readSyncedScope(b), '?');
    });

    test('açılış kapatması kullanıcının o sırada verdiği izni ezmez', () async {
      await PendingWithdrawalFlag.raise();
      resetConsentProcessState();
      await PendingWithdrawalFlag.load();
      final gate = Completer<void>();
      var first = true;
      SecureSettingsConsentStore.secureWriter = (key, value) async {
        if (first) {
          first = false;
          await gate.future;
        }
        await HiveService.writeSecureSetting(key, value);
      };
      final boot = SecureSettingsConsentStore.persistBootClosure();
      await Future<void>.delayed(Duration.zero);
      now = DateTime.now().toUtc();
      final grant = make(store).grant(r3, source: 's');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      gate.complete();
      await boot;
      expect((await grant).outcome, ConsentOutcome.done);
      expect(store.read().isGranted(r3, accountId: a), isTrue);
      expect(store.read().isGranted(r3, accountId: b), isFalse);
    });

    test('yazılamamış geri çekme, depo açılınca açılış adımıyla diske '
        'işlenir', () async {
      await closeBox();
      await make(store).withdraw(r3, source: 's');
      await openBox();
      expect(await SecureSettingsConsentStore.persistBootClosure(), isTrue);
      expect(disk().isGranted(r3, accountId: a), isFalse);
      expect(disk().isGranted(r3, accountId: b), isTrue);
    });

    test('silinmesi bekleyen hesabın kimliği, açılış kapatması yüzünden '
        'cihazda kalmaz', () async {
      await closeBox();
      final s = make(store);
      await s.withdraw(r3, source: 's');
      expect(await s.purgeAccount(a), isFalse);
      resetConsentProcessState();
      await PendingWithdrawalFlag.load();
      await openBox();
      expect(await SecureSettingsConsentStore.persistBootClosure(), isTrue);
      expect(await make(store).retryPendingPurges(), 0);
      expect(store.knownAccounts(), isNot(contains(a)));
    });

    test('aynı anda iki hesabın izi: ikisi de "saklandı" der', () async {
      SecureSettingsConsentStore.secureWriter = (key, value) async {
        await HiveService.writeSecureSetting(key, value);
        await Future<void>.delayed(const Duration(milliseconds: 5));
      };
      expect(
        await Future.wait([
          store.writeSyncedScope(a, 'normal'),
          store.writeSyncedScope(b, '?'),
        ]),
        [isTrue, isTrue],
      );
      expect(store.readSyncedScope(a), 'normal');
    });

    test('kapalı depoda yanıtsız kalan DELETE sonradan işlenebilir: depo '
        'açılınca verilen izin bir kez daha yazılır', () async {
      final s = make(store);
      await s.grant(r1, source: 's');
      await closeBox();
      remote.failures.add(const ConsentRemoteOutcomeUnknown());
      await s.withdraw(r1, source: 's');
      await openBox();
      expect((await s.grant(r1, source: 's')).outcome, ConsentOutcome.done);
      remote.calls.clear();
      now = t0.add(const Duration(minutes: 11));
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, ['PUT $a normal']);
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, hasLength(1), reason: 'yalnız bir kez');
    });

    test('kapalı depoda açıkça reddedilen DELETE fazladan istek '
        'doğurmaz', () async {
      final s = make(store);
      await s.grant(r1, source: 's');
      await closeBox();
      remote.failures.add(StateError('401'));
      await s.withdraw(r1, source: 's');
      await openBox();
      await s.grant(r1, source: 's');
      remote.calls.clear();
      now = t0.add(const Duration(minutes: 11));
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, isEmpty);
    });

    test('tam cihaz silmesinden sonra hesap kimliği bellekte kalmaz; yoldaki '
        'istek de geri yazmaz', () async {
      final s = make(store);
      await s.grant(r1, source: 's');
      await closeBox();
      await s.withdraw(r1, source: 's');
      expect(ConsentProcessMemory.accounts, {a});
      remote.gate = Completer<void>();
      final running = s.retryPending();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      SecureSettingsConsentStore.forgetPendingAfterErasure();
      expect(ConsentProcessMemory.accounts, isEmpty);
      remote.gate!.complete();
      await running;
      expect(ConsentProcessMemory.accounts, isEmpty);
    });

    test('kapalı depoda yoldaki DELETE, bu arada silinen hesabın kimliğini '
        'belleğe geri yazmaz', () async {
      final s = make(store);
      await s.grant(r1, source: 's');
      await closeBox();
      remote.gate = Completer<void>();
      final withdraw = s.withdraw(r1, source: 's');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(remote.calls.last, 'DELETE $a');
      await openBox();
      expect(await s.purgeAccount(a), isTrue);
      expect(ConsentProcessMemory.accounts, isEmpty);
      remote.gate!.complete();
      await withdraw;
      expect(ConsentProcessMemory.accounts, isEmpty);
      expect(store.knownAccounts(), isNot(contains(a)));
    });

    test('hesap silme süren bir yazımla karşılaşır: silinen hesabın izi geri '
        'gelmez, öteki hesabınki kaybolmaz', () async {
      await store.writeSyncedScope(a, 'normal');
      final gate = Completer<void>();
      var first = true;
      SecureSettingsConsentStore.secureWriter = (key, value) async {
        if (key == SecureSettingsConsentStore.syncedKey && first) {
          first = false;
          await gate.future;
        }
        await HiveService.writeSecureSetting(key, value);
      };
      final write = store.writeSyncedScope(b, '?');
      final purge = store.purgeAccount(a);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      gate.complete();
      expect(await Future.wait([write, purge]), [isTrue, isTrue]);
      expect(store.readSyncedScope(a), isNull);
      expect(store.readSyncedScope(b), '?');
    });

    group('R3 yerel bayrağı', () {
      setUp(() async {
        CrashReportingRuntime.debugReset();
        final previous = ConsentLocal.ownerId;
        ConsentLocal.ownerId = () => account;
        addTearDown(() => ConsentLocal.ownerId = previous);
        await HiveService.writeCrashReportingEnabled(true);
      });

      test("B'nin geri çekmesi A'nın iznini etkisiz bırakmaz", () async {
        account = b;
        await make(
          store,
          fx: const CoreConsentEffects(),
        ).withdraw(r3, source: 's');
        expect(ConsentLocal.crashReportingConsented(), isFalse);
        account = a;
        expect(ConsentLocal.crashReportingConsented(), isTrue);
        expect(HiveService.readCrashReportingEnabled(), isTrue);
      });

      test('kayıt yazılamayınca bayrak yine kapanır', () async {
        SecureSettingsConsentStore.secureWriter = (_, _) async {};
        await make(
          store,
          fx: const CoreConsentEffects(),
        ).withdraw(r3, source: 's');
        expect(HiveService.readCrashReportingEnabled(), isFalse);
      });

      test('son izin de çekilince bayrak kapanır', () async {
        final s = make(store, fx: const CoreConsentEffects());
        await s.withdraw(r3, source: 's');
        account = b;
        await s.withdraw(r3, source: 's');
        expect(HiveService.readCrashReportingEnabled(), isFalse);
      });
    });
  });

  test("hesap değişimi: A'nın geç işlenen geri çekmesi B'nin açık iznini "
      'kapatmaz', () async {
    var initial = ConsentSnapshot.empty;
    for (final p in [r3, ConsentPurpose.health]) {
      for (final id in [a, b]) {
        initial = initial.withGrant(p, at: t0, source: 't', accountId: id);
      }
    }
    final store = InMemoryConsentStore(initial: initial);
    final s = make(store);
    final one = s.withdraw(r3, source: 's');
    final two = s.withdraw(ConsentPurpose.health, source: 's');
    account = b;
    await Future.wait([one, two]);
    expect(effects.calls, isEmpty);
    expect(store.read().isGranted(r3, accountId: a), isFalse);
    expect(store.read().isGranted(r3, accountId: b), isTrue);
  });

  test("hesap değişse de A'nın dış erişim belirteçleri iptal edilir "
      '(liste cihaz genelidir)', () async {
    var initial = ConsentSnapshot.empty;
    for (final id in [a, b]) {
      initial = initial.withGrant(
        ConsentPurpose.externalAccess,
        at: t0,
        source: 't',
        accountId: id,
      );
    }
    final done = make(
      InMemoryConsentStore(initial: initial),
    ).withdraw(ConsentPurpose.externalAccess, source: 's');
    account = b;
    await done;
    expect(effects.calls, ['external']);
  });

  test('ayar anahtarı: B\'nin "kapat" dokunuşu, A\'nın süren "kapat"ı '
      'yüzünden düşmez', () async {
    final gate = Completer<void>();
    final store = _SlowStore(gate.future);
    for (final id in [a, b]) {
      store.write(
        store.read().withGrant(r3, at: t0, source: 't', accountId: id),
      );
    }
    final container = ProviderContainer(
      overrides: [
        consentAccountIdProvider.overrideWith((ref) => account),
        consentServiceProvider.overrideWithValue(make(store)),
      ],
    );
    addTearDown(container.dispose);
    final toggle = container.read(crashReportingEnabledProvider.notifier);
    toggle.state = true;
    store.slow = true;
    final one = toggle.setEnabled(false);
    account = b;
    container.invalidate(consentAccountIdProvider);
    container.read(crashReportingEnabledProvider);
    toggle.state = true;
    final two = toggle.setEnabled(false);
    gate.complete();
    await Future.wait([one, two]);
    expect(store.read().isGranted(r3, accountId: b), isFalse);
  });

  test('ayar anahtarı yalnız kayıtlı durumu gösterir: kayıt sürerken ikinci '
      'dokunuş isteği geri alır', () async {
    final gate = Completer<void>();
    final store = _SlowStore(gate.future)..slow = true;
    final container = ProviderContainer(
      overrides: [
        consentAccountIdProvider.overrideWith((ref) => account),
        consentServiceProvider.overrideWithValue(make(store)),
      ],
    );
    addTearDown(container.dispose);
    // Anahtarın yaptığı: göründüğünün tersini ister.
    Future<void> tap() => container
        .read(crashReportingEnabledProvider.notifier)
        .setEnabled(!container.read(crashReportingEnabledProvider));
    final one = tap();
    expect(
      container.read(crashReportingEnabledProvider),
      isFalse,
      reason: 'henüz saklanmadı',
    );
    final two = tap();
    gate.complete();
    await Future.wait([one, two]);
    expect(store.read().status(r3, accountId: a), ConsentStatus.withdrawn);
    expect(container.read(crashReportingEnabledProvider), isFalse);
  });

  test('ayar anahtarı: art arda gelen "kapat" hiçbir zaman izne '
      'dönmez', () async {
    final gate = Completer<void>();
    final store = _SlowStore(gate.future);
    final container = ProviderContainer(
      overrides: [
        consentAccountIdProvider.overrideWith((ref) => account),
        consentServiceProvider.overrideWithValue(make(store)),
      ],
    );
    addTearDown(container.dispose);
    await make(store).grant(r3, source: 's');
    store.slow = true;
    final toggle = container.read(crashReportingEnabledProvider.notifier);
    toggle.state = true;
    final all = [toggle.setEnabled(false), toggle.setEnabled(false)];
    gate.complete();
    await Future.wait(all);
    expect(store.read().status(r3, accountId: a), ConsentStatus.withdrawn);
    expect(store.read().history(r3, accountId: a), hasLength(2));
  });

  group('iki hızlı dokunuş: R1 kapsamı', () {
    const both = {AiDataClass.finance, AiDataClass.relationships};

    test('finans ve ilişkiler art arda seçilince ikisi de kalır', () async {
      final store = InMemoryConsentStore();
      final s = make(store);
      await s.grant(r1, source: 's');
      await Future.wait([
        for (final c in both) s.setAiScope(c, true, source: 's'),
      ]);
      expect(store.read().entry(r1, accountId: a)!.aiScope, both);
    });

    test('geri çekmenin ardından gelen kapsam dokunuşu izni yeniden '
        'AÇMAZ', () async {
      final store = InMemoryConsentStore();
      final s = make(store);
      await s.grant(r1, source: 's');
      final w = s.withdraw(r1, source: 's');
      final scope = s.setAiScope(AiDataClass.finance, true, source: 's');
      await w;
      expect(await scope, isNull);
      expect(store.read().isGranted(r1, accountId: a), isFalse);
      expect(remote.calls.last, 'DELETE $a');
    });

    test('eksik sınıf düğmeleri art arda: verilen kapsam birleşir', () async {
      final store = InMemoryConsentStore();
      final s = make(store);
      await Future.wait([
        for (final c in both)
          s.grant(r1, source: 's', aiScope: {c}, addToScope: true),
      ]);
      expect(store.read().entry(r1, accountId: a)!.aiScope, both);
    });
  });

  group('geç sunucu yanıtı', () {
    const late = ConsentRemoteOutcomeUnknown();

    test('zaman aşımına uğrayan DELETE sonradan işlenebilir: yeni izin bir '
        'kez daha yazılır', () async {
      final store = InMemoryConsentStore();
      final s = make(store);
      await s.grant(r1, source: 's');
      remote.failures.add(late);
      expect(
        (await s.withdraw(r1, source: 's')).outcome,
        ConsentOutcome.serverPending,
      );
      expect((await s.grant(r1, source: 's')).outcome, ConsentOutcome.done);
      remote.calls.clear();
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, isEmpty, reason: 'eski istek hâlâ yolda olabilir');
      now = t0.add(const Duration(minutes: 11));
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, ['PUT $a normal']);
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, hasLength(1), reason: 'yalnız bir kez');
      expect(store.synced[a], 'ai-text-v3/normal');
    });

    test('zaman aşımına uğrayan PUT: geri çekme sonra bir kez daha '
        'DELETE edilir', () async {
      final store = InMemoryConsentStore();
      final s = make(store);
      remote.failures.add(late);
      await s.grant(r1, source: 's');
      await s.withdraw(r1, source: 's');
      now = t0.add(const Duration(minutes: 11));
      remote.calls.clear();
      await s.retryPending();
      await s.retryPending();
      expect(remote.calls, ['DELETE $a']);
      expect(store.synced[a], '');
    });

    test('istek yoldayken uygulama kapandıysa da yeni izin bir kez daha '
        'yazılır', () async {
      final store = InMemoryConsentStore();
      await make(store).grant(r1, source: 's');
      remote.gate = Completer<void>();
      unawaited(make(store).withdraw(r1, source: 's'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(remote.calls.last, 'DELETE $a');
      // Yeni süreç.
      ConsentService.debugResetQueues();
      remote = _Remote();
      final s = make(store);
      expect((await s.grant(r1, source: 's')).outcome, ConsentOutcome.done);
      now = t0.add(const Duration(minutes: 11));
      remote.calls.clear();
      await s.retryPending();
      expect(remote.calls, ['PUT $a normal']);
    });

    test('sunucunun açık reddi "yanıtsız" sayılmaz: fazladan istek '
        'yok', () async {
      final store = InMemoryConsentStore();
      final s = make(store);
      remote.failures.add(StateError('401'));
      await s.grant(r1, source: 's');
      expect(await s.retryPending(), isTrue);
      expect(store.synced[a], 'ai-text-v3/normal');
    });

    test('saat geri alınsa da yeniden deneme kaybolmaz', () async {
      final store = InMemoryConsentStore();
      final s = make(store);
      remote.failures.add(late);
      await s.grant(r1, source: 's');
      await s.withdraw(r1, source: 's');
      now = t0.subtract(const Duration(days: 1));
      remote.calls.clear();
      await s.retryPending();
      expect(remote.calls, ['DELETE $a']);
    });

    test('hesap silindikten sonra gelen yanıt hesabın izini geri '
        'yazmaz', () async {
      final store = InMemoryConsentStore();
      final s = make(store);
      remote.gate = Completer<void>();
      final grant = s.grant(r1, source: 's');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(remote.calls, hasLength(1));
      expect(await s.purgeAccount(a), isTrue);
      remote.gate!.complete();
      await grant;
      expect(store.knownAccounts(), isEmpty);
    });

    test('"gönderildi" izi saklanamıyorsa PUT gitmez: sonraki geri çekme '
        "DELETE'i atlayamaz", () async {
      final store = _UnsavedScopeStore()
        ..synced[a] = ''
        ..failScope = true;
      expect(
        (await make(store).grant(r1, source: 's')).outcome,
        ConsentOutcome.serverPending,
      );
      expect(remote.calls, isEmpty);
    });

    test('DELETE gitti ama izi saklanamadı: aynı kapsam yeniden verilince '
        'PUT atlanmaz', () async {
      final store = _UnsavedScopeStore();
      final s = make(store);
      await s.grant(r1, source: 's');
      store.failScope = true;
      await s.withdraw(r1, source: 's');
      store.failScope = false;
      remote.calls.clear();
      await s.grant(r1, source: 's');
      expect(remote.calls, ['PUT $a normal']);
    });

    test('izi saklanamamış hesap silinince kimliği eşitlemeyle geri '
        'yazılmaz', () async {
      final store = _UnsavedScopeStore();
      final s = make(store);
      await s.grant(r1, source: 's');
      store.failScope = true;
      await s.withdraw(r1, source: 's');
      store.failScope = false;
      expect(await s.purgeAccount(a), isTrue);
      await s.retryPending();
      expect(store.knownAccounts(), isEmpty);
    });

    test('geçit: bağlantı hatası "sonucu bilinmiyor", sunucunun reddi '
        'değil', () async {
      AiGatewayConsentRemote gateway(
        Future<http.StreamedResponse> Function(http.BaseRequest) handler,
      ) => AiGatewayConsentRemote(
        AiGatewayClient(
          enabled: true,
          endpoint: Uri.parse('https://gateway.invalid/x'),
          publishableKey: 'k',
          client: _Client(handler),
          session: () => const AiGatewaySession(a, 's', 't'),
          epoch: () => 1,
          isWiping: () => false,
          consentAllows: (_, _) => true,
        ),
      );
      await expectLater(
        gateway((_) async => throw TimeoutException('x')).delete(account: a),
        throwsA(isA<ConsentRemoteOutcomeUnknown>()),
      );
      await expectLater(
        gateway(
          (_) async => http.StreamedResponse(const Stream.empty(), 401),
        ).delete(account: a),
        throwsA(isA<AiGatewayException>()),
      );
    });
  });
}
