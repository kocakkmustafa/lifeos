import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/domain/consent/consent.dart' show AiDataClass;

// LIFE-218 dilim 2: the 403 `consent_required` body's `missing` array.

const _text = 'Synthetic text, not user data';
const _metadata = {
  'policyVersion': '30000000-0000-4000-8000-000000000001',
  'provider': 'synthetic',
  'model': 'fixture',
  'consentVersion': 'ai-text-v2',
  'dailyRequests': 2,
  'maxInputBytes': 1000,
};

/// Sends one POST that the fixture server answers with [status] / [body];
/// returns the exception and the POST count.
Future<(AiGatewayException, int)> _post(int status, String body) async {
  var posts = 0;
  final gateway = AiGatewayClient(
    enabled: true,
    endpoint: Uri.https('fixture.invalid', '/ai-gateway'),
    publishableKey: 'public-fixture',
    client: MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(jsonEncode(_metadata), 200);
      }
      posts++;
      return http.Response(body, status);
    }),
    session: () => const AiGatewaySession(
      '10000000-0000-4000-8000-000000000001',
      '20000000-0000-4000-8000-000000000001',
      'synthetic-access-token',
    ),
    epoch: () => _epoch,
    isWiping: () => false,
    consentAllows: (_, _) => true,
  );
  final grant = await gateway.prepare(
    AiTextTask.ask,
    _text,
    approve: (_) async => true,
  );
  try {
    await gateway.execute(grant, AiTextTask.ask, _text);
  } on AiGatewayException catch (e) {
    return (e, posts);
  }
  fail('expected AiGatewayException');
}

final Object _epoch = Object();

String _consent(Object? missing) =>
    jsonEncode({'error': 'consent_required', 'missing': ?missing});

void main() {
  test('403 consent_required carries the known missing classes', () async {
    final (e, posts) = await _post(403, _consent(['health', 'finance']));
    expect(e.code, 'consent_required');
    expect(e.missing, [AiDataClass.health, AiDataClass.finance]);
    expect(posts, 1, reason: 'a rejected POST is never resent');
  });

  test('unknown names, non-strings and duplicates are dropped', () async {
    final (e, _) = await _post(
      403,
      _consent(['xyz', 7, null, 'health', 'health', 'HEALTH', 'finance']),
    );
    expect(e.missing, [AiDataClass.health, AiDataClass.finance]);
  });

  test('at most four classes', () async {
    final raw = [
      'normal',
      'health',
      'finance',
      'relationships',
      'normal',
      'health',
    ];
    expect(AiGatewayException.parseMissing(raw), hasLength(4));
    final (e, _) = await _post(403, _consent(raw));
    expect(e.missing, AiDataClass.values);
  });

  test(
    'absent, malformed or non-list missing keeps the old behaviour',
    () async {
      for (final body in [
        jsonEncode({'error': 'consent_required'}),
        _consent('health'),
        _consent({'health': true}),
        _consent(<String>[]),
        '{"error":"consent_required","missing":[',
      ]) {
        final (e, posts) = await _post(403, body);
        expect(e.missing, isEmpty, reason: body);
        expect(posts, 1);
        // Unreadable body: the bare 403 stays a plain "unavailable".
        expect(
          e.code,
          body.endsWith('[') ? 'unavailable' : 'consent_required',
          reason: body,
        );
      }
    },
  );

  test('entitlement_required never carries missing', () async {
    final (e, _) = await _post(
      403,
      jsonEncode({
        'error': 'entitlement_required',
        'missing': ['health'],
      }),
    );
    expect(e.code, 'entitlement_required');
    expect(e.missing, isEmpty);
  });
}
