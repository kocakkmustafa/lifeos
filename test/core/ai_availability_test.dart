// Rule 2026-10-23: online AI is offered only once the provider key is
// configured server side. The probe is metadata only (GET, no user text).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

const _policy = {
  'policyVersion': '30000000-0000-4000-8000-000000000001',
  'provider': 'anthropic',
  'model': 'claude-haiku-5-5',
  'consentVersion': 'ai-text-v3',
  'dailyRequests': 20,
  'maxInputBytes': 16384,
};

AiGatewayClient _client({
  required Future<http.Response> Function(http.Request) handle,
  bool enabled = true,
  bool signedIn = true,
  List<http.Request>? seen,
}) {
  final epoch = Object();
  return AiGatewayClient(
    enabled: enabled,
    endpoint: Uri.https('fixture.invalid', '/gateway'),
    publishableKey: 'public-fixture',
    client: MockClient((r) async {
      seen?.add(r);
      return handle(r);
    }),
    session: () =>
        signedIn ? const AiGatewaySession('u', 's', 'synthetic-token') : null,
    epoch: () => epoch,
    isWiping: () => false,
    consentAllows: (_, _) => true,
  );
}

http.Response _json(int status, Object body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  test('configured provider (valid policy) → available, GET only', () async {
    final seen = <http.Request>[];
    final client = _client(
      handle: (_) async => _json(200, _policy),
      seen: seen,
    );
    expect(await client.checkAvailable(), isTrue);
    expect(seen.single.method, 'GET');
    expect(seen.single.body, isEmpty, reason: 'no user text is sent');
  });

  for (final code in ['provider_unconfigured', 'gateway_disabled']) {
    test('server says $code (no key / policy off) → hidden', () async {
      final client = _client(handle: (_) async => _json(503, {'error': code}));
      expect(await client.checkAvailable(), isFalse);
    });
  }

  test('account under review → visible so the user gets the message', () async {
    final client = _client(
      handle: (_) async => _json(409, {'error': 'review_required'}),
    );
    expect(await client.checkAvailable(), isTrue);
  });

  test('build without gateway → hidden, no request', () async {
    final seen = <http.Request>[];
    final client = _client(
      enabled: false,
      handle: (_) async => _json(200, _policy),
      seen: seen,
    );
    expect(await client.checkAvailable(), isFalse);
    expect(seen, isEmpty);
  });

  test('signed out → hidden, no request', () async {
    final seen = <http.Request>[];
    final client = _client(
      signedIn: false,
      handle: (_) async => _json(200, _policy),
      seen: seen,
    );
    expect(await client.checkAvailable(), isFalse);
    expect(seen, isEmpty);
  });

  test('server on another consent text → hidden, nothing is sent', () async {
    for (final other in ['ai-text-v2', 'ai-text-v4']) {
      final seen = <http.Request>[];
      final client = _client(
        handle: (_) async => _json(200, {..._policy, 'consentVersion': other}),
        seen: seen,
      );
      expect(await client.checkAvailable(), isFalse, reason: other);
      expect(seen.single.method, 'GET');
    }
  });

  test('offline or malformed policy → hidden', () async {
    final offline = _client(
      handle: (_) async => throw http.ClientException('offline fixture'),
    );
    expect(await offline.checkAvailable(), isFalse);
    final malformed = _client(
      handle: (_) async => _json(200, {..._policy, 'model': ''}),
    );
    expect(await malformed.checkAvailable(), isFalse);
  });
}
