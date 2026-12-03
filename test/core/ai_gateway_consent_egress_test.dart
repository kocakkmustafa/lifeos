// SEC-LIFE-01: consent gates the network. Table-driven. Each "no request"
// case is paired with a positive control: the same environment, with only the
// offending condition repaired, does reach the fake transport (so an empty
// request log cannot be a broken fixture). Covered here: prepare gates,
// declined disclosure, invalid-grant execute, approval-time owner change,
// server maxInputBytes, grant body contents (single and multi-turn), and
// single use. Not covered: grant expiry (the client has no TTL).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

const _text = 'ZXQ raw private diary line';
const _other = 'ZXQ a different line';
const _user = '10000000-0000-4000-8000-000000000001';
const _session = '20000000-0000-4000-8000-000000000001';
const _token = 'synthetic-access-token';
const _metadata = {
  'policyVersion': '30000000-0000-4000-8000-000000000001',
  'provider': 'synthetic',
  'model': 'fixture',
  'consentVersion': 'ai-text-v2',
  'dailyRequests': 2,
  'maxInputBytes': 1000,
};

class _Env {
  _Env({
    this.enabled = true,
    this.scheme = 'https',
    this.key = 'public-fixture',
    Map<String, Object> metadata = _metadata,
    Future<http.Response> Function(http.Request)? onPost,
  }) {
    transport = MockClient((r) async {
      requests.add(r);
      if (r.method == 'GET') return http.Response(jsonEncode(metadata), 200);
      if (onPost != null) return onPost(r);
      return http.Response(
        jsonEncode({'id': jsonDecode(r.body)['id'], 'result': 'ok'}),
        200,
      );
    });
    gateway = build();
  }
  bool enabled;
  String scheme, key;
  AiGatewaySession? owner = const AiGatewaySession(_user, _session, _token);
  Object epoch = Object();
  bool wiping = false;
  final requests = <http.Request>[];
  late final MockClient transport;
  late final AiGatewayClient gateway;

  AiGatewayClient build() => AiGatewayClient(
    enabled: enabled,
    endpoint: Uri(scheme: scheme, host: 'fixture.invalid', path: '/ai'),
    publishableKey: key,
    client: transport,
    session: () => owner,
    epoch: () => epoch,
    isWiping: () => wiping,
    consentAllows: (_, _) => true,
  );

  Future<AiTextGrant> grant({
    AiTextTask task = AiTextTask.ask,
    String text = _text,
    AiGatewayClient? via,
  }) => (via ?? gateway).prepare(task, text, approve: (_) async => true);
  List<http.Request> get posts =>
      requests.where((r) => r.method == 'POST').toList();
  void close() => transport.close();
}

Matcher _code(String code) =>
    isA<AiGatewayException>().having((e) => e.code, 'code', code);

void _noRawText(Object error) {
  expect(error.toString(), isNot(contains('ZXQ')));
  expect(error.toString(), isNot(contains(_token)));
  expect(error.toString(), isNot(contains(_user)));
}

void main() {
  group('prepare: no network before consent', () {
    // name, broken env, repair (positive control), expected code.
    final cases = <(String, _Env Function(), void Function(_Env), String)>[
      (
        'build flag off',
        () => _Env(enabled: false),
        (e) => e.enabled = true,
        'disabled',
      ),
      (
        'plain-http endpoint',
        () => _Env(scheme: 'http'),
        (e) => e.scheme = 'https',
        'disabled',
      ),
      (
        'empty publishable key',
        () => _Env(key: ''),
        (e) => e.key = 'public-fixture',
        'disabled',
      ),
      (
        'signed out',
        () => _Env()..owner = null,
        (e) => e.owner = const AiGatewaySession(_user, _session, _token),
        'signed_out',
      ),
      (
        'empty access token',
        () => _Env()..owner = const AiGatewaySession(_user, _session, ''),
        (e) => e.owner = const AiGatewaySession(_user, _session, _token),
        'signed_out',
      ),
      (
        'wipe in progress',
        () => _Env()..wiping = true,
        (e) => e.wiping = false,
        'owner_changed',
      ),
    ];
    for (final c in cases) {
      test(
        '${c.$1} -> ${c.$4}, zero requests (control: repaired passes)',
        () async {
          final env = c.$2();
          addTearDown(env.close);
          var approved = false;
          Object? caught;
          try {
            await env.gateway.prepare(
              AiTextTask.ask,
              _text,
              approve: (_) async => approved = true,
            );
          } catch (e) {
            caught = e;
          }
          expect(caught, _code(c.$4));
          _noRawText(caught!);
          expect(approved, isFalse, reason: 'dialog must not be shown');
          expect(env.requests, isEmpty);
          // Positive control: repair only that condition, same transport.
          c.$3(env);
          final control = await env.build().prepare(
            AiTextTask.ask,
            _text,
            approve: (_) async => true,
          );
          expect(control.text, _text);
          expect(env.requests.map((r) => r.method), ['GET']);
        },
      );
    }

    test(
      'server maxInputBytes exceeded: GET only, input_limit, no POST',
      () async {
        final env = _Env(metadata: {..._metadata, 'maxInputBytes': 10});
        addTearDown(env.close);
        var approved = false;
        Object? caught;
        try {
          await env.gateway.prepare(
            AiTextTask.ask,
            _text,
            approve: (_) async => approved = true,
          );
        } catch (e) {
          caught = e;
        }
        expect(caught, _code('input_limit'));
        _noRawText(caught!);
        expect(approved, isFalse);
        expect(env.requests.map((r) => r.method), [
          'GET',
        ], reason: 'policy read');
        expect(env.posts, isEmpty);
        // Control: text within the same limit goes through the same path.
        final ok = await env.grant(text: 'short');
        expect(ok.text, 'short');
      },
    );

    for (final change in <(String, void Function(_Env))>[
      ('epoch changes', (e) => e.epoch = Object()),
      (
        'session changes',
        (e) => e.owner = const AiGatewaySession(_user, 'other-session', _token),
      ),
    ]) {
      test(
        '${change.$1} while the dialog is open: no grant, no POST',
        () async {
          final env = _Env();
          addTearDown(env.close);
          Object? caught;
          try {
            await env.gateway.prepare(
              AiTextTask.ask,
              _text,
              approve: (_) async {
                change.$2(env);
                return true;
              },
            );
          } catch (e) {
            caught = e;
          }
          expect(caught, _code('owner_changed'));
          _noRawText(caught!);
          expect(env.requests.map((r) => r.method), ['GET']);
          expect(env.posts, isEmpty);
        },
      );
    }

    test(
      'blank / oversize text and non-ask history stop before HTTP',
      () async {
        final env = _Env();
        addTearDown(env.close);
        for (final text in ['   ', 'x' * 16385]) {
          await expectLater(
            env.grant(text: text),
            throwsA(_code('input_limit')),
          );
        }
        await expectLater(
          env.gateway.prepare(
            AiTextTask.journalExtract,
            _text,
            conversation: const [AiChatExchange('q', 'a')],
            approve: (_) async => true,
          ),
          throwsA(_code('input_limit')),
        );
        expect(env.requests, isEmpty);
        // Control: the same env does reach the network for a valid request.
        await env.grant();
        expect(env.requests, isNotEmpty);
      },
    );

    test(
      'declined disclosure: metadata GET only, consent_required, no POST',
      () async {
        final env = _Env();
        addTearDown(env.close);
        Object? caught;
        try {
          await env.gateway.prepare(
            AiTextTask.ask,
            _text,
            approve: (_) async => false,
          );
        } catch (e) {
          caught = e;
        }
        expect(caught, _code('consent_required'));
        _noRawText(caught!);
        expect(env.posts, isEmpty);
        expect(env.requests.single.method, 'GET');
        expect(env.requests.single.body, isEmpty);
        expect(env.requests.single.url.query, isEmpty);
        expect(env.requests.single.toString(), isNot(contains('ZXQ')));
        // Control: with consent the same env and text do POST exactly once.
        final grant = await env.grant();
        await env.gateway.execute(grant, AiTextTask.ask, _text);
        expect(env.posts, hasLength(1));
      },
    );
  });

  group('execute: an invalid grant never POSTs', () {
    final cases =
        <(String, Future<Object?> Function(_Env, AiTextGrant), String)>[
          (
            'other text',
            (e, g) => e.gateway.execute(g, AiTextTask.ask, _other),
            'consent_changed',
          ),
          (
            'other task',
            (e, g) => e.gateway.execute(g, AiTextTask.metricsExtract, _text),
            'consent_changed',
          ),
          (
            'other account',
            (e, g) {
              e.owner = const AiGatewaySession('other-user', _session, 'tok');
              return e.gateway.execute(g, AiTextTask.ask, _text);
            },
            'consent_changed',
          ),
          (
            'other session of same account',
            (e, g) {
              e.owner = const AiGatewaySession(_user, 'other-session', 'tok');
              return e.gateway.execute(g, AiTextTask.ask, _text);
            },
            'consent_changed',
          ),
          (
            'revoked by data reset / account epoch',
            (e, g) {
              e.epoch = Object();
              return e.gateway.execute(g, AiTextTask.ask, _text);
            },
            'owner_changed',
          ),
          (
            'signed out after consent',
            (e, g) {
              e.owner = null;
              return e.gateway.execute(g, AiTextTask.ask, _text);
            },
            'signed_out',
          ),
          (
            'wipe started after consent',
            (e, g) {
              e.wiping = true;
              return e.gateway.execute(g, AiTextTask.ask, _text);
            },
            'owner_changed',
          ),
          (
            'grant used on a different client instance',
            (e, g) => e.build().execute(g, AiTextTask.ask, _text),
            'consent_changed',
          ),
        ];
    for (final c in cases) {
      test('${c.$1} -> ${c.$3}', () async {
        final env = _Env();
        addTearDown(env.close);
        final grant = await env.grant();
        expect(env.posts, isEmpty, reason: 'precondition: nothing sent yet');
        Object? caught;
        try {
          await c.$2(env, grant);
        } catch (e) {
          caught = e;
        }
        expect(caught, _code(c.$3));
        _noRawText(caught!);
        expect(env.posts, isEmpty);
      });
    }
  });

  group('execute: valid grant', () {
    test('exactly one POST; body carries only the approved fields', () async {
      final env = _Env();
      addTearDown(env.close);
      final grant = await env.grant(task: AiTextTask.journalExtract);
      expect(env.posts, isEmpty);
      await env.gateway.execute(grant, AiTextTask.journalExtract, _text);
      expect(env.posts, hasLength(1));
      final post = env.posts.single;
      final body = jsonDecode(post.body) as Map<String, dynamic>;
      expect(body.keys.toSet(), {
        'id',
        'task',
        'text',
        'consentVersion',
        'policyVersion',
      });
      expect(body['text'], _text);
      expect(body['task'], 'journal_extract');
      expect(body['consentVersion'], 'ai-text-v2');
      // Identity travels only in the auth header, never in the payload/URL.
      for (final v in [_user, _session, _token, 'public-fixture']) {
        expect(post.body, isNot(contains(v)));
        expect(post.url.toString(), isNot(contains(v)));
      }
      expect(post.headers['Authorization'], 'Bearer $_token');
      expect(post.url.query, isEmpty);
    });

    test('ask + history: body carries only the approved window', () async {
      final env = _Env(metadata: {..._metadata, 'maxHistoryMessages': 2});
      addTearDown(env.close);
      AiTextDisclosure? shown;
      final grant = await env.gateway.prepare(
        AiTextTask.ask,
        _text,
        conversation: const [
          AiChatExchange('ZXQ-old question', 'ZXQ-old answer'),
          AiChatExchange('ZXQ-new question', 'ZXQ-new answer'),
        ],
        approve: (d) async {
          shown = d;
          return true;
        },
      );
      expect(env.posts, isEmpty);
      // Precondition: the window is the shown one and excludes older turns.
      expect(shown!.history, hasLength(2));
      await env.gateway.execute(grant, AiTextTask.ask, _text);
      final body = jsonDecode(env.posts.single.body) as Map<String, dynamic>;
      expect(body['history'], [for (final t in shown!.history) t.toWire()]);
      expect(body['history'], [
        {'role': 'user', 'text': 'ZXQ-new question'},
        {'role': 'assistant', 'text': 'ZXQ-new answer'},
      ]);
      expect(env.posts.single.body, isNot(contains('ZXQ-old')));
      expect(body.keys.toSet(), {
        'id',
        'task',
        'text',
        'history',
        'consentVersion',
        'policyVersion',
      });
    });

    test('second and concurrent uses of one grant add no request', () async {
      final env = _Env();
      addTearDown(env.close);
      final grant = await env.grant();
      await Future.wait([
        env.gateway.execute(grant, AiTextTask.ask, _text),
        env.gateway.execute(grant, AiTextTask.ask, _text),
      ]);
      await env.gateway.execute(grant, AiTextTask.ask, _text);
      expect(env.posts, hasLength(1));
    });

    test('a fresh disclosure is required for a new send (new id)', () async {
      final env = _Env();
      addTearDown(env.close);
      final a = await env.grant();
      await env.gateway.execute(a, AiTextTask.ask, _text);
      final b = await env.grant();
      await env.gateway.execute(b, AiTextTask.ask, _text);
      expect(env.posts, hasLength(2));
      expect(
        jsonDecode(env.posts[0].body)['id'],
        isNot(jsonDecode(env.posts[1].body)['id']),
      );
    });

    test('transport failures never echo raw text and never retry', () async {
      final env = _Env(onPost: (r) async => throw Exception(r.body));
      addTearDown(env.close);
      final grant = await env.grant();
      for (var i = 0; i < 2; i++) {
        Object? caught;
        try {
          await env.gateway.execute(grant, AiTextTask.ask, _text);
        } catch (e) {
          caught = e;
        }
        expect(caught, isNotNull, reason: 'attempt $i must throw');
        expect(caught, _code('review_required'));
        _noRawText(caught!);
      }
      expect(env.posts, hasLength(1));
    });
  });
}
