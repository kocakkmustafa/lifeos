import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

const _text = 'Synthetic text, not user data';
const _user = '10000000-0000-4000-8000-000000000001';
const _session = '20000000-0000-4000-8000-000000000001';
const _metadata = {
  'policyVersion': '30000000-0000-4000-8000-000000000001',
  'provider': 'synthetic',
  'model': 'fixture',
  'consentVersion': 'ai-text-v2',
  'dailyRequests': 2,
  'maxInputBytes': 1000,
};

class _Fixture {
  _Fixture({
    bool enabled = true,
    Future<http.Response> Function(http.Request)? reply,
    Map<String, Object> metadata = _metadata,
  }) {
    transport = MockClient((request) async {
      requests.add(request);
      if (request.method == 'GET') {
        return http.Response(jsonEncode(metadata), 200);
      }
      if (reply != null) return reply(request);
      return http.Response(
        jsonEncode({
          'id': jsonDecode(request.body)['id'],
          'result': 'synthetic reply',
        }),
        200,
      );
    });
    gateway = AiGatewayClient(
      enabled: enabled,
      endpoint: Uri.https('fixture.invalid', '/ai-gateway'),
      publishableKey: 'public-fixture',
      client: transport,
      session: () => owner,
      epoch: () => generation,
      isWiping: () => wiping,
      consentAllows: (_, _) => true,
      healthReportWaits: (_) => waits,
    );
  }
  AiGatewaySession? owner = const AiGatewaySession(
    _user,
    _session,
    'synthetic-access-token',
  );
  Object generation = Object();
  bool wiping = false;
  bool waits = false;
  final requests = <http.Request>[];
  late final MockClient transport;
  late final AiGatewayClient gateway;
  Future<AiTextGrant> approve({
    AiTextTask task = AiTextTask.ask,
    String text = _text,
  }) => gateway.prepare(task, text, approve: (d) async => true);
  int get posts => requests.where((r) => r.method == 'POST').length;
  void close() => transport.close();
}

Matcher _error(String code) =>
    isA<AiGatewayException>().having((e) => e.code, 'code', code);

class _ErrorStreamClient extends http.BaseClient {
  _ErrorStreamClient(this.status, {this.oversize = false, this.bodyText});
  final int status;
  final bool oversize;

  /// When set, this exact text is the first (and only) chunk; the stream then
  /// stays open like the other bodies here.
  final String? bodyText;
  bool cancelled = false;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    late StreamController<List<int>> body;
    body = StreamController<List<int>>(
      onListen: () {
        body.add(
          utf8.encode(bodyText ?? (oversize ? 'x' * 2048 : 'private upstream')),
        );
      },
      onCancel: () {
        cancelled = true;
      },
    );
    // Deliberately remains open: a bounded client must cancel, not hang/drain.
    return http.StreamedResponse(body.stream, status);
  }
}

void main() {
  test('L2-173: while the health consent waits for the server no text leaves, '
      'before the approval and after it', () async {
    final f = _Fixture()..waits = true;
    addTearDown(f.close);
    await expectLater(f.approve(), throwsA(_error('consent_unavailable')));
    expect(f.requests, isEmpty);
    f.waits = false;
    final grant = await f.approve();
    f.waits = true;
    expect(
      () => f.gateway.execute(grant, AiTextTask.ask, _text),
      throwsA(_error('consent_unavailable')),
    );
    expect(f.posts, 0);
    f.waits = false;
    await f.gateway.execute(grant, AiTextTask.ask, _text);
    expect(f.posts, 1);
  });

  test('disabled and signed out fail before any HTTP', () async {
    final f = _Fixture(enabled: false);
    addTearDown(f.close);
    await expectLater(f.approve(), throwsA(_error('disabled')));
    expect(f.requests, isEmpty);
    final signedOut = _Fixture();
    addTearDown(signedOut.close);
    signedOut.owner = null;
    await expectLater(signedOut.approve(), throwsA(_error('signed_out')));
    expect(signedOut.requests, isEmpty);
  });
  test('metadata sends no selected text; declining never POSTs', () async {
    final f = _Fixture();
    addTearDown(f.close);
    await expectLater(
      f.gateway.prepare(
        AiTextTask.ask,
        _text,
        approve: (d) async {
          expect(
            (d.text, d.provider, d.model, d.dailyLimit),
            (_text, 'synthetic', 'fixture', 2),
          );
          return false;
        },
      ),
      throwsA(_error('consent_required')),
    );
    expect(f.posts, 0);
    expect(f.requests.single.body, isEmpty);
    expect(f.requests.single.url.query, isEmpty);
  });
  test(
    'grant is bound to exact text, task, client and current account',
    () async {
      final f = _Fixture();
      addTearDown(f.close);
      final grant = await f.approve();
      for (final args in [
        (AiTextTask.ask, 'other'),
        (AiTextTask.metricsExtract, _text),
      ]) {
        await expectLater(
          Future.sync(() => f.gateway.execute(grant, args.$1, args.$2)),
          throwsA(_error('consent_changed')),
        );
      }
      f.owner = const AiGatewaySession('other-user', _session, 'token');
      await expectLater(
        Future.sync(() => f.gateway.execute(grant, AiTextTask.ask, _text)),
        throwsA(_error('consent_changed')),
      );
      expect(f.posts, 0);
    },
  );
  test(
    'concurrent and completed local retries share one id and provider attempt',
    () async {
      final f = _Fixture();
      addTearDown(f.close);
      final grant = await f.approve();
      final output = await Future.wait(
        List.generate(
          8,
          (_) => f.gateway.execute(grant, AiTextTask.ask, _text),
        ),
      );
      expect(output, everyElement('synthetic reply'));
      expect(f.posts, 1);
      final payload = jsonDecode(f.requests.last.body) as Map<String, dynamic>;
      expect(payload.keys.toSet(), {
        'id',
        'task',
        'text',
        'consentVersion',
        'policyVersion',
      });
      expect(payload['text'], _text);
      expect(payload.containsKey('userId'), isFalse);
      expect(f.requests.last.headers['apikey'], 'public-fixture');
    },
  );
  test(
    'quota/network failures do not retry, mint ids, or expose upstream errors',
    () async {
      for (final status in [409, 429, 503]) {
        final f = _Fixture(
          reply: (_) async => http.Response('SECRET upstream text', status),
        );
        addTearDown(f.close);
        final grant = await f.approve();
        final code = status == 429
            ? 'limit'
            : status == 409
            ? 'request_conflict'
            : 'unavailable';
        for (var i = 0; i < 2; i++) {
          await expectLater(
            f.gateway.execute(grant, AiTextTask.ask, _text),
            throwsA(_error(code)),
          );
        }
        expect(f.posts, 1);
        expect(grant.text, _text);
      }
    },
  );
  group('429 Retry-After (LIFE-177g)', () {
    Future<AiGatewayException> failWith(
      String body,
      Map<String, String> headers, {
      int status = 429,
    }) async {
      final f = _Fixture(
        reply: (_) async => http.Response(body, status, headers: headers),
      );
      addTearDown(f.close);
      final grant = await f.approve();
      try {
        await f.gateway.execute(grant, AiTextTask.ask, _text);
      } on AiGatewayException catch (e) {
        expect(f.posts, 1, reason: 'a POST is never retried');
        return e;
      }
      fail('expected AiGatewayException');
    }

    test(
      'rate_limit and concurrent_limit carry the wait, code stays',
      () async {
        for (final code in ['rate_limit', 'concurrent_limit']) {
          final e = await failWith(jsonEncode({'error': code}), {
            'retry-after': '30',
          });
          expect(e.code, 'limit', reason: 'paywall/consent flows key on it');
          expect(e.retryAfter, const Duration(seconds: 30));
        }
        // Bare 429 without a known body: code 'limit', header still honoured.
        final bare = await failWith('{}', {'retry-after': '7'});
        expect(bare.code, 'limit');
        expect(bare.retryAfter, const Duration(seconds: 7));
      },
    );

    test('daily_limit without a header has no wait', () async {
      final e = await failWith(jsonEncode({'error': 'daily_limit'}), {});
      expect(e.retryAfter, isNull);
    });

    test('invalid or absurd headers give null', () async {
      for (final bad in [
        'abc',
        '-5',
        '0',
        '',
        '1.5',
        'Wed, 21 Oct 2026 07:28:00 GMT',
        '3601',
        '99999999999',
      ]) {
        final e = await failWith(jsonEncode({'error': 'rate_limit'}), {
          'retry-after': bad,
        });
        expect(e.retryAfter, isNull, reason: bad);
        expect(e.code, 'limit');
      }
      final edge = await failWith(jsonEncode({'error': 'rate_limit'}), {
        'retry-after': '3600',
      });
      expect(edge.retryAfter, const Duration(hours: 1));
    });

    test('non-429 statuses ignore the header', () async {
      final e = await failWith(jsonEncode({'error': 'unavailable'}), {
        'retry-after': '30',
      }, status: 503);
      expect(e.retryAfter, isNull);
    });
  });

  test(
    'reset/account ABA invalidates old grant before send and late responses',
    () async {
      final pending = Completer<http.Response>();
      final f = _Fixture(reply: (_) => pending.future);
      addTearDown(f.close);
      final grant = await f.approve();
      final result = f.gateway.execute(grant, AiTextTask.ask, _text);
      final expectation = expectLater(result, throwsA(_error('owner_changed')));
      await Future<void>.delayed(Duration.zero);
      f.generation = Object();
      pending.complete(
        http.Response(jsonEncode({'id': grant.id, 'result': 'late'}), 200),
      );
      await expectation;
      await expectLater(
        Future.sync(() => f.gateway.execute(grant, AiTextTask.ask, _text)),
        throwsA(_error('owner_changed')),
      );
      expect(f.posts, 1);
    },
  );
  test('review statuses are allowlisted, cached and never retried', () async {
    for (final code in ['review_required', 'request_not_retryable']) {
      final f = _Fixture(
        reply: (_) async => http.Response(jsonEncode({'error': code}), 409),
      );
      addTearDown(f.close);
      final grant = await f.approve();
      for (var i = 0; i < 2; i++) {
        await expectLater(
          f.gateway.execute(grant, AiTextTask.ask, _text),
          throwsA(_error(code)),
        );
      }
      expect(f.posts, 1);
    }
    for (final body in [
      jsonEncode({'error': 'SECRET'}),
      'x' * 2048,
    ]) {
      final f = _Fixture(reply: (_) async => http.Response(body, 409));
      addTearDown(f.close);
      final grant = await f.approve();
      await expectLater(
        f.gateway.execute(grant, AiTextTask.ask, _text),
        throwsA(_error('request_conflict')),
      );
    }
  });
  test(
    'LIFE-193: üç yanıt ayrılır — rıza, ödeme ve geçici rıza hatası',
    () async {
      final cases = <(int, String, String)>[
        // (HTTP durumu, sunucu gövde kodu, istemci kodu)
        (403, 'consent_required', 'consent_required'),
        (403, 'entitlement_required', 'entitlement_required'),
        (503, 'consent_unavailable', 'consent_unavailable'),
        // L2-223: AI stopped on the server; no retry, the text stays.
        (503, 'service_paused', 'service_paused'),
      ];
      for (final (status, serverCode, clientCode) in cases) {
        final f = _Fixture(
          reply: (_) async =>
              http.Response(jsonEncode({'error': serverCode}), status),
        );
        addTearDown(f.close);
        final grant = await f.approve();
        for (var i = 0; i < 2; i++) {
          await expectLater(
            f.gateway.execute(grant, AiTextTask.ask, _text),
            throwsA(_error(clientCode)),
            reason: '$status $serverCode',
          );
        }
        expect(f.posts, 1, reason: 'yeniden deneme yok: $status $serverCode');
        expect(grant.text, _text, reason: 'metin korunur');
      }
    },
  );
  test(
    'LIFE-193 negatif: ödeme duvarı koduna YALNIZ 403 + açık entitlement_required '
    'gövdesi götürür; gövdesiz, bozuk, büyük ya da yanlış durumdaki hiçbiri götürmez',
    () async {
      final cases = <(int, String, String)>[
        // (HTTP durumu, gövde, beklenen istemci kodu)
        (403, '', 'unavailable'),
        (403, 'not json', 'unavailable'),
        (403, 'x' * 2048, 'unavailable'),
        (403, jsonEncode({'error': 'SECRET'}), 'unavailable'),
        (403, jsonEncode({'error': 42}), 'unavailable'),
        // Geçerli JSON ama 1 KB sınırını aşar: sınırlı okuma gövdeyi almaz.
        // (`complete` kapısı ayrı testte: akış açık kalan geçerli gövde.)
        (
          403,
          jsonEncode({'error': 'entitlement_required', 'pad': 'x' * 2048}),
          'unavailable',
        ),
        (
          403,
          jsonEncode({'error': 'consent_required', 'pad': 'x' * 2048}),
          'unavailable',
        ),
        (403, jsonEncode(['entitlement_required']), 'unavailable'),
        // Kod yanlış durumla gelirse güvenilmez: tablo durum başınadır.
        (403, jsonEncode({'error': 'consent_unavailable'}), 'unavailable'),
        (503, jsonEncode({'error': 'entitlement_required'}), 'unavailable'),
        (503, jsonEncode({'error': 'consent_required'}), 'unavailable'),
        // L2-223: the stop code is trusted only with 503.
        (403, jsonEncode({'error': 'service_paused'}), 'unavailable'),
        (409, jsonEncode({'error': 'service_paused'}), 'request_conflict'),
        (
          409,
          jsonEncode({'error': 'entitlement_required'}),
          'request_conflict',
        ),
        (429, jsonEncode({'error': 'entitlement_required'}), 'limit'),
        (401, jsonEncode({'error': 'entitlement_required'}), 'signed_out'),
      ];
      for (final (status, body, expected) in cases) {
        final f = _Fixture(reply: (_) async => http.Response(body, status));
        addTearDown(f.close);
        final grant = await f.approve();
        Object? caught;
        try {
          await f.gateway.execute(grant, AiTextTask.ask, _text);
        } catch (e) {
          caught = e;
        }
        expect(caught, _error(expected), reason: '$status "$body"');
        expect(
          (caught as AiGatewayException).code,
          isNot('entitlement_required'),
          reason: 'ödeme duvarı açılmamalı: $status "$body"',
        );
      }
    },
  );
  test('metadata review stops before disclosure and any text upload', () async {
    var approvals = 0;
    final requests = <http.Request>[];
    final transport = MockClient((r) async {
      requests.add(r);
      return http.Response(jsonEncode({'error': 'review_required'}), 409);
    });
    addTearDown(transport.close);
    final generation = Object();
    final gateway = AiGatewayClient(
      enabled: true,
      endpoint: Uri.https('fixture.invalid', '/gateway'),
      publishableKey: 'fixture',
      client: transport,
      session: () => const AiGatewaySession(_user, _session, 'fixture'),
      epoch: () => generation,
      isWiping: () => false,
      consentAllows: (_, _) => true,
    );
    await expectLater(
      gateway.prepare(
        AiTextTask.ask,
        _text,
        approve: (_) async {
          approvals++;
          return true;
        },
      ),
      throwsA(_error('review_required')),
    );
    expect(approvals, 0);
    expect(requests.single.method, 'GET');
    expect(requests.single.body, isEmpty);
    expect(requests.single.url.query, isEmpty);
  });
  test('LIFE-193: gövde tam okunamadıysa (akış açık kaldı) geçerli '
      'entitlement_required/consent_required bile güvenilmez', () async {
    for (final serverCode in ['entitlement_required', 'consent_required']) {
      final transport = _ErrorStreamClient(
        403,
        bodyText: jsonEncode({'error': serverCode}),
      );
      final generation = Object();
      final gateway = AiGatewayClient(
        enabled: true,
        endpoint: Uri.https('fixture.invalid', '/gateway'),
        publishableKey: 'fixture',
        client: transport,
        session: () => const AiGatewaySession(_user, _session, 'fixture'),
        epoch: () => generation,
        isWiping: () => false,
        consentAllows: (_, _) => true,
      );
      await expectLater(
        gateway.prepare(AiTextTask.ask, _text, approve: (_) async => true),
        throwsA(_error('unavailable')),
        reason: serverCode,
      );
      expect(transport.cancelled, isTrue, reason: serverCode);
      transport.close();
    }
  });
  test(
    'every HTTP error stream is bounded and cancelled without leaking its body',
    () async {
      for (final status in [401, 403, 409, 429, 503]) {
        final transport = _ErrorStreamClient(status, oversize: true);
        final generation = Object();
        final gateway = AiGatewayClient(
          enabled: true,
          endpoint: Uri.https('fixture.invalid', '/gateway'),
          publishableKey: 'fixture',
          client: transport,
          session: () => const AiGatewaySession(_user, _session, 'fixture'),
          epoch: () => generation,
          isWiping: () => false,
          consentAllows: (_, _) => true,
        );
        // LIFE-193: bounded/oversize 403 body has no trusted `error`, so it is a
        // plain "unavailable" (never the paywall).
        final code = status == 401
            ? 'signed_out'
            : status == 409
            ? 'request_conflict'
            : status == 429
            ? 'limit'
            : 'unavailable';
        await expectLater(
          gateway.prepare(AiTextTask.ask, _text, approve: (_) async => true),
          throwsA(_error(code)),
        );
        expect(transport.cancelled, isTrue, reason: 'status=$status');
        transport.close();
      }
    },
  );
  test(
    'POST network timeout is explicitly unknown and is never auto retried',
    () async {
      final f = _Fixture(
        reply: (_) async => throw TimeoutException('synthetic timeout'),
      );
      addTearDown(f.close);
      final grant = await f.approve();
      for (var i = 0; i < 2; i++) {
        await expectLater(
          f.gateway.execute(grant, AiTextTask.ask, _text),
          throwsA(_error('review_required')),
        );
      }
      expect(f.posts, 1);
      expect(grant.text, _text);
    },
  );
  test('account switch during approval prevents POST', () async {
    final f = _Fixture();
    addTearDown(f.close);
    await expectLater(
      f.gateway.prepare(
        AiTextTask.ask,
        _text,
        approve: (_) async {
          f.generation = Object();
          return true;
        },
      ),
      throwsA(_error('owner_changed')),
    );
    expect(f.posts, 0);
  });
  test('mismatched result id and overlarge reply are rejected', () async {
    for (final result in [
      {'id': 'wrong', 'result': 'x'},
      {'id': 'wrong', 'result': 'x' * 70000},
    ]) {
      final f = _Fixture(
        reply: (_) async => http.Response(jsonEncode(result), 200),
      );
      addTearDown(f.close);
      final grant = await f.approve();
      await expectLater(
        f.gateway.execute(grant, AiTextTask.ask, _text),
        throwsA(_error('unavailable')),
      );
    }
  });
  test(
    'API answer sends only approved question, no local graph or personal cells',
    () async {
      final f = _Fixture();
      addTearDown(f.close);
      final repo = InMemoryBrainRepository();
      await repo.upsertCell(
        Cell(
          id: 'private',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: 'menstrual_cycle',
          provenance: Provenance.userStated,
          label: 'Never automatically upload',
          occurredAt: DateTime(2026),
          recordedAt: DateTime(2026),
          data: const {'private_note': 'LOCAL_ONLY_SENTINEL'},
        ),
      );
      final brain = BrainService(
        repo: repo,
        index: InMemorySemanticIndex(),
        gateway: f.gateway,
      );
      final grant = await f.approve();
      final answer = await brain.answerApproved(_text, grant);
      expect(answer.grounded, isFalse);
      expect(answer.usedCells, isEmpty);
      expect(f.requests.last.body, contains(_text));
      expect(f.requests.last.body, isNot(contains('LOCAL_ONLY_SENTINEL')));
    },
  );
  test(
    'offline manual capture still saves while AI gateway is unavailable',
    () async {
      final f = _Fixture(reply: (_) async => throw StateError('must not call'));
      addTearDown(f.close);
      final repo = InMemoryBrainRepository();
      final brain = BrainService(
        repo: repo,
        index: InMemorySemanticIndex(),
        gateway: f.gateway,
      );
      await CaptureBrainBridge.fromService(
        brain,
      ).ingest(CaptureType.water, 250, DateTime(2026, 10, 16));
      expect((await repo.cellById('water:2026-10-16'))?.data['value'], 250);
      expect(f.requests, isEmpty);
    },
  );
  test(
    'quota failure produces no Z-report writes and preserves existing records',
    () async {
      final f = _Fixture(reply: (_) async => http.Response('{}', 429));
      addTearDown(f.close);
      final repo = InMemoryBrainRepository();
      final brain = BrainService(
        repo: repo,
        index: InMemorySemanticIndex(),
        gateway: f.gateway,
      );
      final grant = await f.approve(task: AiTextTask.metricsExtract);
      await expectLater(
        brain.ingestZReportApproved(
          _text,
          day: DateTime(2026, 10, 16),
          sharing: grant,
        ),
        throwsA(_error('limit')),
      );
      expect(await repo.cellCount(), 0);
      expect(grant.text, _text);
    },
  );

  // ── Çok turlu mentör (kurucu kararı 2026-11-04) ─────────────────────────
  group('multi-turn history', () {
    const conversation = [
      AiChatExchange('Earlier question', 'Earlier answer'),
      AiChatExchange('Second question', 'Second answer'),
    ];
    const multi = {..._metadata, 'maxHistoryMessages': 8};

    test(
      'window is disclosed, bound to the grant and posted as turns',
      () async {
        final f = _Fixture(metadata: multi);
        addTearDown(f.close);
        AiTextDisclosure? shown;
        final grant = await f.gateway.prepare(
          AiTextTask.ask,
          _text,
          conversation: conversation,
          approve: (d) async {
            shown = d;
            return true;
          },
        );
        expect(shown!.history, hasLength(4));
        expect(grant.history, shown!.history);
        expect(
          () => grant.history.add(const AiChatTurn.user('x')),
          throwsUnsupportedError,
        );
        await f.gateway.execute(grant, AiTextTask.ask, _text);
        final payload =
            jsonDecode(f.requests.last.body) as Map<String, dynamic>;
        expect(payload['history'], [
          {'role': 'user', 'text': 'Earlier question'},
          {'role': 'assistant', 'text': 'Earlier answer'},
          {'role': 'user', 'text': 'Second question'},
          {'role': 'assistant', 'text': 'Second answer'},
        ]);
        expect(payload['text'], _text);
        expect(payload.keys.toSet(), {
          'id',
          'task',
          'text',
          'history',
          'consentVersion',
          'policyVersion',
        });
      },
    );

    test('server limits choose the window (messages and bytes)', () async {
      final f = _Fixture(metadata: {..._metadata, 'maxHistoryMessages': 2});
      addTearDown(f.close);
      final grant = await f.gateway.prepare(
        AiTextTask.ask,
        _text,
        conversation: conversation,
        approve: (_) async => true,
      );
      expect(grant.history, const [
        AiChatTurn.user('Second question'),
        AiChatTurn.assistant('Second answer'),
      ]);
      // maxInputBytes 1000: a long pair does not fit beside the question.
      final g = _Fixture(metadata: multi);
      addTearDown(g.close);
      final long = await g.gateway.prepare(
        AiTextTask.ask,
        _text,
        conversation: [AiChatExchange('q' * 600, 'a' * 400)],
        approve: (_) async => true,
      );
      expect(long.history, isEmpty);
    });

    test('a gateway without maxHistoryMessages stays single-turn', () async {
      final f = _Fixture();
      addTearDown(f.close);
      final grant = await f.gateway.prepare(
        AiTextTask.ask,
        _text,
        conversation: conversation,
        approve: (d) async {
          expect(d.history, isEmpty);
          return true;
        },
      );
      await f.gateway.execute(grant, AiTextTask.ask, _text);
      final payload = jsonDecode(f.requests.last.body) as Map<String, dynamic>;
      expect(payload.containsKey('history'), isFalse);
    });

    test('conversation is ask-only and fails before any HTTP', () async {
      final f = _Fixture(metadata: multi);
      addTearDown(f.close);
      for (final task in [
        AiTextTask.journalExtract,
        AiTextTask.metricsExtract,
        AiTextTask.narrativeExtract,
      ]) {
        await expectLater(
          f.gateway.prepare(
            task,
            _text,
            conversation: conversation,
            approve: (_) async => true,
          ),
          throwsA(_error('input_limit')),
        );
      }
      expect(f.requests, isEmpty);
    });
  });

  // ── L2-057: temporary chat ──────────────────────────────────────────────
  group('temporary chat', () {
    test('a gateway that does not take temporary requests gets no text; one '
        'that does gets the mark, and the disclosure says it', () async {
      final old = _Fixture();
      addTearDown(old.close);
      await expectLater(
        old.gateway.prepare(
          AiTextTask.journalExtract,
          _text,
          temporary: true,
          approve: (_) async => true,
        ),
        throwsA(_error('unavailable')),
      );
      expect(old.posts, 0);

      final f = _Fixture(metadata: {..._metadata, 'temporaryRequests': true});
      addTearDown(f.close);
      AiTextDisclosure? shown;
      final grant = await f.gateway.prepare(
        AiTextTask.journalExtract,
        _text,
        temporary: true,
        approve: (d) async {
          shown = d;
          return true;
        },
      );
      expect(shown!.temporary, isTrue);
      await f.gateway.execute(grant, AiTextTask.journalExtract, _text);
      final payload = jsonDecode(f.requests.last.body) as Map<String, dynamic>;
      expect(payload['temporary'], isTrue);

      // A normal request carries no mark.
      final normal = await f.approve(task: AiTextTask.journalExtract);
      await f.gateway.execute(normal, AiTextTask.journalExtract, _text);
      final plain = jsonDecode(f.requests.last.body) as Map<String, dynamic>;
      expect(plain.containsKey('temporary'), isFalse);
    });
  });
}
