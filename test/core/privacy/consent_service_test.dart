import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/domain/consent/consent.dart';

class _Remote implements ConsentRemote {
  final calls = <String>[];
  var active = 0;
  var maxActive = 0;
  bool fail = false;
  Completer<void>? gate;

  Future<void> _run(String call) async {
    calls.add(call);
    active++;
    if (active > maxActive) maxActive = active;
    try {
      await gate?.future;
      if (fail) throw const ConsentRemoteFailure('unavailable');
    } finally {
      active--;
    }
  }

  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
  }) => _run('PUT $consentVersion ${scope.join(',')}');

  @override
  Future<void> delete() => _run('DELETE');
}

class _Effects implements ConsentEffects {
  final calls = <String>[];
  @override
  Future<void> setCrashReporting(bool enabled) async =>
      calls.add('crash:$enabled');
  @override
  Future<void> healthWithdrawn() async => calls.add('health_withdrawn');
  @override
  Future<void> externalWithdrawn() async => calls.add('external_withdrawn');
}

void main() {
  late InMemoryConsentStore store;
  late _Remote remote;
  late _Effects effects;
  late ConsentSnapshot ui;
  String? account;
  var now = DateTime.utc(2026, 12, 3, 9);

  ConsentService make() => ConsentService(
    store: store,
    remote: remote,
    effects: effects,
    accountId: () => account,
    onSnapshot: (s) => ui = s,
    clock: () => now,
  );

  setUp(() {
    store = InMemoryConsentStore();
    remote = _Remote();
    effects = _Effects();
    ui = ConsentSnapshot.empty;
    account = 'user-a';
    now = DateTime.utc(2026, 12, 3, 9);
  });

  group('R1 yapay zekâ aktarımı', () {
    test(
      'ver: yerel kayıt + sunucuya PUT {normal}; kayıt metin/zaman/ekran taşır',
      () async {
        final r = await make().grant(
          ConsentPurpose.aiTransfer,
          source: 'chat.disclosure',
        );
        expect(r.outcome, ConsentOutcome.done);
        expect(remote.calls, ['PUT ai-text-v2 normal']);
        final e = store.read().entry(ConsentPurpose.aiTransfer)!;
        expect(e.granted, isTrue);
        expect(e.textVersion, 'ai-text-v2');
        expect(e.source, 'chat.disclosure');
        expect(e.accountId, 'user-a');
        expect(e.decidedAt, now);
        expect(ui, store.read(), reason: 'arayüz durumu depoyla aynı');
      },
    );

    test('ver + finans seçimi: PUT normal,finance', () async {
      await make().grant(
        ConsentPurpose.aiTransfer,
        source: 's',
        aiScope: {AiDataClass.finance},
      );
      expect(remote.calls, ['PUT ai-text-v2 normal,finance']);
    });

    test('geri çek: yerel kapı hemen kapanır, sunucuya DELETE', () async {
      final s = make();
      await s.grant(ConsentPurpose.aiTransfer, source: 's');
      remote.calls.clear();
      now = now.add(const Duration(hours: 1));
      final r = await s.withdraw(ConsentPurpose.aiTransfer, source: 'settings');
      expect(r.outcome, ConsentOutcome.done);
      expect(remote.calls, ['DELETE']);
      expect(
        store.read().status(ConsentPurpose.aiTransfer, accountId: 'user-a'),
        ConsentStatus.withdrawn,
      );
      expect(store.read().entry(ConsentPurpose.aiTransfer)!.decidedAt, now);
    });

    test(
      'geri çek, sunucu ulaşılamıyor: yerel kapı KAPALI kalır, işaret yazılır, sonra eşitlenir',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 's');
        remote.calls.clear();
        remote.fail = true;
        final r = await s.withdraw(ConsentPurpose.aiTransfer, source: 'x');
        expect(r.outcome, ConsentOutcome.serverPending);
        expect(r.changed, isTrue);
        expect(
          store.read().isGranted(
            ConsentPurpose.aiTransfer,
            accountId: 'user-a',
          ),
          isFalse,
        );
        expect(store.pending, 'user-a');
        // Sunucu dönünce bekleyen iş tamamlanır ve işaret kalkar.
        remote.fail = false;
        remote.calls.clear();
        expect(await s.retryPending(), isTrue);
        expect(remote.calls, ['DELETE']);
        expect(store.pending, isNull);
      },
    );

    test('bekleyen yokken retryPending ağa HİÇ gitmez', () async {
      expect(await make().retryPending(), isTrue);
      expect(remote.calls, isEmpty);
    });

    test(
      'bekleyen başka hesaba aitse oturumdaki hesap için ağ çağrısı yok',
      () async {
        store.pending = 'user-b';
        expect(await make().retryPending(), isTrue);
        expect(remote.calls, isEmpty);
        expect(store.pending, 'user-b');
      },
    );

    test(
      'oturum yokken geri çek: yerel kapı kapanır, sunucu eşlemesi hesap için bekletilir',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 's');
        remote.calls.clear();
        account = null;
        final r = await s.withdraw(ConsentPurpose.aiTransfer, source: 'x');
        expect(r.outcome, ConsentOutcome.serverPending);
        expect(remote.calls, isEmpty);
        expect(store.pending, 'user-a');
        account = 'user-a';
        expect(await s.retryPending(), isTrue);
        expect(remote.calls, ['DELETE']);
      },
    );

    test('oturum yokken VER reddedilir: kayıt yazılmaz, ağ yok', () async {
      account = null;
      final r = await make().grant(ConsentPurpose.aiTransfer, source: 's');
      expect(r.outcome, ConsentOutcome.signedOut);
      expect(r.changed, isFalse);
      expect(store.read(), ConsentSnapshot.empty);
      expect(remote.calls, isEmpty);
    });

    test(
      'ver, sunucu ulaşılamıyor: yerel kayıt var ama sunucu bekliyor',
      () async {
        remote.fail = true;
        final r = await make().grant(ConsentPurpose.aiTransfer, source: 's');
        expect(r.outcome, ConsentOutcome.serverPending);
        expect(store.pending, 'user-a');
      },
    );

    test(
      'yeniden rıza: eski metin sürümlü kayıt kapalı sayılır, ver güncel sürümü yazar ve PUT eder',
      () async {
        store = InMemoryConsentStore(
          initial: ConsentSnapshot([
            ConsentEntry(
              purpose: ConsentPurpose.aiTransfer,
              granted: true,
              textVersion: 'ai-text-v1',
              scopeVersion: 1,
              decidedAt: DateTime.utc(2026, 1, 1),
              source: 'old',
              accountId: 'user-a',
            ),
          ]),
        );
        final s = make();
        expect(
          s.snapshot.status(ConsentPurpose.aiTransfer, accountId: 'user-a'),
          ConsentStatus.needsReconsent,
        );
        await s.grant(ConsentPurpose.aiTransfer, source: 'again');
        expect(remote.calls, ['PUT ai-text-v2 normal']);
        expect(
          store.read().entry(ConsentPurpose.aiTransfer)!.textVersion,
          'ai-text-v2',
        );
      },
    );

    test('depo yazamıyor: hiçbir şey değişmez, sunucuya gidilmez', () async {
      store.failWrites = true;
      final r = await make().grant(ConsentPurpose.aiTransfer, source: 's');
      expect(r.outcome, ConsentOutcome.storageFailed);
      expect(r.changed, isFalse);
      expect(remote.calls, isEmpty);
      expect(store.read(), ConsentSnapshot.empty);
    });

    test('PUT ve DELETE iç içe geçmez (sunucu sıralamaz)', () async {
      final s = make();
      remote.gate = Completer<void>();
      final a = s.grant(ConsentPurpose.aiTransfer, source: 'a');
      final b = s.withdraw(ConsentPurpose.aiTransfer, source: 'b');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(remote.calls, [
        'PUT ai-text-v2 normal',
      ], reason: 'DELETE PUT bitmeden başlamamalı');
      remote.gate!.complete();
      await Future.wait([a, b]);
      expect(remote.calls, ['PUT ai-text-v2 normal', 'DELETE']);
      expect(remote.maxActive, 1);
      expect(
        store.read().status(ConsentPurpose.aiTransfer, accountId: 'user-a'),
        ConsentStatus.withdrawn,
      );
    });
  });

  group('R2 sağlık verisi', () {
    test('ver: R1 kapalıyken sunucuya HİÇ gitmez', () async {
      final r = await make().grant(
        ConsentPurpose.health,
        source: 'health.connect',
      );
      expect(r.outcome, ConsentOutcome.done);
      expect(remote.calls, isEmpty);
      expect(store.read().isGranted(ConsentPurpose.health), isTrue);
      expect(effects.calls, isEmpty);
    });

    test(
      'ver: R1 açıkken kapsam sağlıkla genişler (PUT normal,health)',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        remote.calls.clear();
        await s.grant(ConsentPurpose.health, source: 'b');
        expect(remote.calls, ['PUT ai-text-v2 normal,health']);
      },
    );

    test(
      'geri çek: sağlık eşitlemesi kesilir, sunucu kapsamı daralır, R1 sürer',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        await s.grant(ConsentPurpose.health, source: 'b');
        remote.calls.clear();
        await s.withdraw(ConsentPurpose.health, source: 'c');
        expect(effects.calls, ['health_withdrawn']);
        expect(remote.calls, ['PUT ai-text-v2 normal']);
        expect(
          store.read().isGranted(
            ConsentPurpose.aiTransfer,
            accountId: 'user-a',
          ),
          isTrue,
        );
      },
    );

    test('hesapsız (oturum yok) da verilir: cihaz düzeyi', () async {
      account = null;
      final r = await make().grant(ConsentPurpose.health, source: 's');
      expect(r.outcome, ConsentOutcome.done);
    });

    test('yeniden rıza: metin değişince kapalı, ver açar', () async {
      store = InMemoryConsentStore(
        initial: ConsentSnapshot([
          ConsentEntry(
            purpose: ConsentPurpose.health,
            granted: true,
            textVersion: 'health-v0',
            scopeVersion: 1,
            decidedAt: DateTime.utc(2026, 1, 1),
            source: 'old',
          ),
        ]),
      );
      final s = make();
      expect(
        s.snapshot.status(ConsentPurpose.health),
        ConsentStatus.needsReconsent,
      );
      await s.grant(ConsentPurpose.health, source: 'again');
      expect(s.snapshot.status(ConsentPurpose.health), ConsentStatus.granted);
    });
  });

  group('R3 çökme raporu', () {
    test('ver: Sentry açılır; geri çek: Sentry kapanır', () async {
      final s = make();
      await s.grant(ConsentPurpose.crashReport, source: 'settings.privacy');
      expect(effects.calls, ['crash:true']);
      expect(remote.calls, isEmpty);
      await s.withdraw(ConsentPurpose.crashReport, source: 'settings.privacy');
      expect(effects.calls, ['crash:true', 'crash:false']);
      expect(
        s.snapshot.status(ConsentPurpose.crashReport),
        ConsentStatus.withdrawn,
      );
    });

    test('depo yazamazsa Sentry AÇILMAZ', () async {
      store.failWrites = true;
      final r = await make().grant(ConsentPurpose.crashReport, source: 's');
      expect(r.outcome, ConsentOutcome.storageFailed);
      expect(effects.calls, isEmpty);
    });

    test('yeniden rıza: eski metinle kapalı, ver açar', () async {
      store = InMemoryConsentStore(
        initial: ConsentSnapshot([
          ConsentEntry(
            purpose: ConsentPurpose.crashReport,
            granted: true,
            textVersion: 'crash-v0',
            scopeVersion: 1,
            decidedAt: DateTime.utc(2026, 1, 1),
            source: 'old',
          ),
        ]),
      );
      final s = make();
      expect(
        s.snapshot.status(ConsentPurpose.crashReport),
        ConsentStatus.needsReconsent,
      );
      await s.grant(ConsentPurpose.crashReport, source: 'again');
      expect(
        s.snapshot.status(ConsentPurpose.crashReport),
        ConsentStatus.granted,
      );
      expect(effects.calls, ['crash:true']);
    });
  });

  group('R4 dış yapay zekâ / MCP erişimi', () {
    test('ver hesap ister; geri çek açık belirteçleri iptal ettirir', () async {
      account = null;
      expect(
        (await make().grant(
          ConsentPurpose.externalAccess,
          source: 's',
        )).outcome,
        ConsentOutcome.signedOut,
      );
      account = 'user-a';
      final s = make();
      expect(
        (await s.grant(ConsentPurpose.externalAccess, source: 's')).outcome,
        ConsentOutcome.done,
      );
      expect(remote.calls, isEmpty, reason: 'R4 yapay zekâ kaydına dokunmaz');
      await s.withdraw(ConsentPurpose.externalAccess, source: 's');
      expect(effects.calls, ['external_withdrawn']);
      expect(
        s.snapshot.status(ConsentPurpose.externalAccess, accountId: 'user-a'),
        ConsentStatus.withdrawn,
      );
    });

    test('başka hesapta R4 kapalıdır', () async {
      final s = make();
      await s.grant(ConsentPurpose.externalAccess, source: 's');
      expect(
        s.snapshot.status(ConsentPurpose.externalAccess, accountId: 'user-b'),
        ConsentStatus.otherAccount,
      );
    });

    test('yeniden rıza: eski metinle kapalı, ver açar', () async {
      store = InMemoryConsentStore(
        initial: ConsentSnapshot([
          ConsentEntry(
            purpose: ConsentPurpose.externalAccess,
            granted: true,
            textVersion: 'external-v0',
            scopeVersion: 1,
            decidedAt: DateTime.utc(2026, 1, 1),
            source: 'old',
            accountId: 'user-a',
          ),
        ]),
      );
      final s = make();
      expect(
        s.snapshot.status(ConsentPurpose.externalAccess, accountId: 'user-a'),
        ConsentStatus.needsReconsent,
      );
      await s.grant(ConsentPurpose.externalAccess, source: 'again');
      expect(
        s.snapshot.status(ConsentPurpose.externalAccess, accountId: 'user-a'),
        ConsentStatus.granted,
      );
    });
  });

  test('etki hatası kararı geri almaz', () async {
    final s = ConsentService(
      store: store,
      remote: remote,
      effects: _ThrowingEffects(),
      accountId: () => account,
      onSnapshot: (x) => ui = x,
      clock: () => now,
    );
    final r = await s.grant(ConsentPurpose.crashReport, source: 's');
    expect(r.outcome, ConsentOutcome.done);
    expect(store.read().isGranted(ConsentPurpose.crashReport), isTrue);
  });

  test(
    '"Şimdi değil": hiçbir şey yazılmaz, hiçbir ağ/etki yok (izin kapalı kalır)',
    () {
      // "Şimdi değil" bir servis çağrısı değildir: arayüz hiçbir şey çağırmaz.
      expect(store.read(), ConsentSnapshot.empty);
      for (final p in ConsentPurpose.values) {
        expect(store.read().isGranted(p, accountId: 'user-a'), isFalse);
      }
      expect(remote.calls, isEmpty);
      expect(effects.calls, isEmpty);
    },
  );
}

class _ThrowingEffects implements ConsentEffects {
  @override
  Future<void> setCrashReporting(bool enabled) async => throw StateError('x');
  @override
  Future<void> healthWithdrawn() async => throw StateError('x');
  @override
  Future<void> externalWithdrawn() async => throw StateError('x');
}
