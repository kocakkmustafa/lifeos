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
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

const _text = 'Synthetic text, not user data';
const _user = '10000000-0000-4000-8000-000000000001';
const _session = '20000000-0000-4000-8000-000000000001';
const _metadata = {
  'policyVersion': '30000000-0000-4000-8000-000000000001',
  'provider': 'synthetic',
  'model': 'fixture',
  'consentVersion': 'ai-text-v1',
  'dailyRequests': 2,
  'maxInputBytes': 1000,
};

class _Fixture {
  _Fixture({
    bool enabled = true,
    Future<http.Response> Function(http.Request)? reply,
  }) {
    transport = MockClient((request) async {
      requests.add(request);
      if (request.method == 'GET') {
        return http.Response(jsonEncode(_metadata), 200);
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
    );
  }
  AiGatewaySession? owner = const AiGatewaySession(
    _user,
    _session,
    'synthetic-access-token',
  );
  Object generation = Object();
  bool wiping = false;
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

void main() {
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
        ai: const LocalAiServiceStub(),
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
        ai: const LocalAiServiceStub(),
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
        ai: const LocalAiServiceStub(),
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
}
