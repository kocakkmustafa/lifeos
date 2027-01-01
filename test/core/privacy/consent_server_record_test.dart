// L2-112: her kararın sürümü ve zamanı, hesabı olan kişi için sunucuda; hesabı
// olmayan için yalnız cihazda. Hesap açmak bir izin uydurmaz.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import 'package:lifeos/core/privacy/consent_process_memory.dart';
import 'package:lifeos/core/privacy/consent_queue.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/supabase_consent_decisions.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/domain/consent/consent.dart';

class _Decisions implements ConsentDecisions {
  final calls = <(String, List<Map<String, Object>>)>[];
  bool fail = false;

  /// A purpose the server does not know: the whole call is refused.
  String? refuses;
  final arrived = <Map<String, Object>>[];
  Completer<void>? gate;

  @override
  Future<void> record(
    List<Map<String, Object>> decisions, {
    required String account,
  }) async {
    calls.add((account, decisions));
    await gate?.future;
    if (fail || decisions.any((d) => d['purpose'] == refuses)) {
      throw const ConsentRemoteFailure('offline');
    }
    arrived.addAll(decisions);
  }
}

class _Remote implements ConsentRemote {
  final calls = <String>[];
  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) async => calls.add('PUT');
  @override
  Future<void> delete({required String account}) async => calls.add('DELETE');
}

void main() {
  const a = 'acct-a';
  late InMemoryConsentStore store;
  late _Decisions server;
  late _Remote remote;
  String? account;
  late DateTime now;

  ConsentService make() => ConsentService(
    store: store,
    remote: remote,
    effects: const NoConsentEffects(),
    decisions: server,
    accountId: () => account,
    onSnapshot: (_) {},
    clock: () => now,
  );

  setUp(() {
    ConsentService.debugResetQueues();
    store = InMemoryConsentStore();
    server = _Decisions();
    remote = _Remote();
    account = a;
    now = DateTime.utc(2026, 12, 3, 9);
  });

  test('her izin: verme ve geri çekme sürümü ve zamanıyla gider', () async {
    final s = make();
    for (final p in ConsentPurpose.values) {
      server.calls.clear();
      await s.grant(p, source: 's', aiScope: {AiDataClass.finance});
      now = now.add(const Duration(minutes: 1));
      await s.withdraw(p, source: 's');
      expect(server.calls, hasLength(2), reason: p.wire);
      final (to, sent) = server.calls.last;
      expect(to, a);
      final mine = sent.where((d) => d['purpose'] == p.wire).toList();
      expect(mine.map((d) => d['granted']), [true, false]);
      expect(mine.map((d) => d['textVersion']).toSet(), {p.textVersion});
      expect(mine.map((d) => d['scopeVersion']).toSet(), {p.scopeVersion});
      expect(
        mine.last['decidedAt'],
        now.toIso8601String(),
        reason: 'kararın zamanı, UTC',
      );
      expect(mine.first['scope'], [
        if (p == ConsentPurpose.aiTransfer) 'finance',
      ]);
    }
  });

  test('hesapsız karar cihazda kalır; oturum açmak onu ne gönderir ne de '
      'izne çevirir', () async {
    account = null;
    final s = make();
    await s.withdraw(ConsentPurpose.crashReport, source: 's');
    expect(
      (await s.grant(ConsentPurpose.crashReport, source: 's')).outcome,
      ConsentOutcome.signedOut,
    );
    // Yalnız R2 hesapsız da verilir (L2-173): o da bu kişide kalır.
    expect(
      (await s.grant(ConsentPurpose.health, source: 's')).outcome,
      ConsentOutcome.done,
    );
    account = a;
    await s.retryPending();
    expect(server.calls, isEmpty);
    expect(store.read().log, hasLength(2), reason: 'kayıtlar cihazda durur');
    for (final p in ConsentPurpose.values) {
      expect(store.read().isGranted(p, accountId: a), isFalse);
    }
  });

  group('L2-173: R6 kararları ayrı çağrıda gider', () {
    List<Set<Object?>> purposes() => [
      for (final (_, sent) in server.calls)
        {for (final d in sent) d['purpose']},
    ];

    test('tanımayan sunucu ötekileri engellemez; R6 sonra yeniden denenir, '
        'ötekiler yeniden gitmez', () async {
      server.refuses = 'ai_health';
      final s = make();
      expect(
        (await s.grant(ConsentPurpose.aiHealth, source: 's')).outcome,
        ConsentOutcome.done,
      );
      await s.grant(ConsentPurpose.health, source: 's');
      expect(server.arrived.map((d) => d['purpose']), ['health']);
      expect(purposes().every((p) => p.length == 1), isTrue);
      server.calls.clear();
      server.refuses = null;
      await s.retryPending();
      expect(purposes(), [
        {'ai_health'},
      ]);
      server.calls.clear();
      await s.retryPending();
      expect(server.calls, isEmpty);
    });

    test('öteki kararlar iletilemezse R6 yine gider, sonuç yine bekliyor '
        'değil "tam" sayılmaz', () async {
      server.refuses = 'crash_report';
      final s = make();
      await s.grant(ConsentPurpose.crashReport, source: 's');
      await s.grant(ConsentPurpose.aiHealth, source: 's');
      expect(server.arrived.map((d) => d['purpose']), ['ai_health']);
      server.refuses = null;
      server.calls.clear();
      expect(await s.retryPending(), isTrue);
      expect(purposes(), [
        {'crash_report'},
      ]);
    });
  });

  test('başka hesabın kararı gönderilmez', () async {
    final s = make();
    await s.grant(ConsentPurpose.health, source: 's');
    account = 'acct-b';
    await s.grant(ConsentPurpose.crashReport, source: 's');
    final (to, sent) = server.calls.last;
    expect(to, 'acct-b');
    expect(sent.map((d) => d['purpose']), ['crash_report']);
  });

  test('ulaşmayan karar sonraki denemede gider; ulaşan yeniden '
      'gitmez', () async {
    final s = make();
    server.fail = true;
    expect(
      (await s.grant(ConsentPurpose.crashReport, source: 's')).outcome,
      ConsentOutcome.done,
      reason: 'karar cihazda geçerlidir',
    );
    server.fail = false;
    await s.retryPending();
    expect(server.calls, hasLength(2));
    await s.retryPending();
    expect(server.calls, hasLength(2));
  });

  test('geri çekme: kapıyı kapatan DELETE, karar kaydını beklemez', () async {
    final s = make();
    await s.grant(ConsentPurpose.aiTransfer, source: 's');
    server.gate = Completer<void>();
    final withdraw = s.withdraw(ConsentPurpose.aiTransfer, source: 's');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(server.calls, hasLength(2), reason: 'karar kaydı hâlâ yolda');
    expect(remote.calls, ['PUT', 'DELETE']);
    server.gate!.complete();
    expect((await withdraw).outcome, ConsentOutcome.done);
  });

  test('dış erişim: sunucu kaydı yoksa sonuç "bekliyor" der', () async {
    server.fail = true;
    expect(
      (await make().grant(ConsentPurpose.externalAccess, source: 's')).outcome,
      ConsentOutcome.serverPending,
    );
  });

  test('silinen hesabın kararları gönderilmez', () async {
    final s = make();
    await s.grant(ConsentPurpose.health, source: 's');
    expect(await s.purgeAccount(a), isTrue);
    server.calls.clear();
    await s.retryPending();
    expect(server.calls, isEmpty);
  });

  test('tam cihaz silmesi: yoldaki gönderim kimliği belleğe geri yazmaz, '
      'sırada bekleyen karar yazılmaz', () async {
    final s = make();
    server.gate = Completer<void>();
    final running = s.grant(ConsentPurpose.crashReport, source: 's');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(server.calls, hasLength(1));
    final hold = Completer<void>();
    unawaited(ConsentQueue.records.run(() => hold.future));
    final waiting = s.withdraw(ConsentPurpose.health, source: 's');
    ConsentProcessMemory.clear();
    hold.complete();
    server.gate!.complete();
    await running;
    expect((await waiting).outcome, ConsentOutcome.signedOut);
    expect(ConsentProcessMemory.accounts, isEmpty);
    expect(s.snapshot.entry(ConsentPurpose.health, accountId: a), isNull);
  });

  test('oturum yoksa ağa istek çıkmaz', () async {
    var requests = 0;
    final client = SupabaseClient(
      'https://x.invalid',
      'k',
      httpClient: MockClient((_) async {
        requests++;
        return http.Response('', 204);
      }),
    );
    addTearDown(client.dispose);
    for (final c in [client, null]) {
      await expectLater(
        SupabaseConsentDecisions(() => c).record(const [], account: a),
        throwsA(isA<ConsentRemoteFailure>()),
      );
    }
    expect(requests, 0);
  });

  test('the gateway, its client and the consent name the same AI text', () {
    final gateway = RegExp(r'CONSENT_VERSION = "([\w-]+)"').firstMatch(
      File('supabase/functions/ai-gateway/handler.ts').readAsStringSync(),
    )![1];
    expect(gateway, 'ai-text-v3');
    expect(AiGatewayClient.consentVersion, gateway);
    expect(ConsentPurpose.aiTransfer.textVersion, gateway);
  });

  test('sunucunun güncel sürümleri uygulamanınkiyle aynı', () {
    final sql =
        (Directory('supabase/migrations')
                .listSync()
                .whereType<File>()
                .where((f) => f.path.endsWith('.sql'))
                .toList()
              ..sort((x, y) => x.path.compareTo(y.path)))
            .map((f) => f.readAsStringSync())
            .lastWhere(
              (t) => t.contains(
                'function ai_gateway_private.consent_is_current(p_purpose',
              ),
            );
    final body = sql.substring(sql.indexOf('consent_is_current(p_purpose'));
    expect(
      RegExp(
        r"\('(\w+)', '([\w-]+)', (\d+)\)",
      ).allMatches(body.substring(0, body.indexOf(r'$$;'))).map((m) => m[0]),
      [
        for (final p in ConsentPurpose.values)
          "('${p.wire}', '${p.textVersion}', ${p.scopeVersion})",
      ],
    );
  });
}
