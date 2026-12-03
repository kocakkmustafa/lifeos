import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

const _json = {'content-type': 'application/json; charset=utf-8'};

/// A real [AiGatewayClient] over a synthetic transport (no network, no key):
/// GET returns a valid server policy; POST echoes the request ID with
/// [result] for the posted body. Every POST body is appended to [posts] so a
/// test can prove exactly what left the device. Synthetic values only.
AiGatewayClient syntheticAiGateway({
  bool enabled = true,
  required Object? Function(Map<String, dynamic> body) result,
  List<Map<String, dynamic>>? posts,
  // Multi-turn gateways advertise it; null mimics a pre-2026-11-04 gateway.
  int? maxHistoryMessages,
}) {
  final client = MockClient((r) async {
    if (r.method == 'GET') {
      return http.Response(
        jsonEncode({
          'policyVersion': '30000000-0000-4000-8000-000000000001',
          'provider': 'synthetic',
          'model': 'fixture',
          'consentVersion': 'ai-text-v2',
          'dailyRequests': 20,
          'maxInputBytes': 1000,
          'maxHistoryMessages': ?maxHistoryMessages,
        }),
        200,
        headers: _json,
      );
    }
    final body = jsonDecode(r.body) as Map<String, dynamic>;
    posts?.add(body);
    return http.Response(
      jsonEncode({'id': body['id'], 'result': result(body)}),
      200,
      // Without a charset http.Response encodes latin1 and throws on text
      // such as Turkish 'ı'.
      headers: _json,
    );
  });
  final epoch = Object();
  return AiGatewayClient(
    enabled: enabled,
    endpoint: Uri.https('fixture.invalid', '/gateway'),
    publishableKey: 'public-fixture',
    client: client,
    session: () => const AiGatewaySession('u', 's', 'synthetic-token'),
    epoch: () => epoch,
    isWiping: () => false,
    consentAllows: (_, _) => true,
  );
}

/// Lets the synthetic transport's real futures complete between frames.
Future<void> settleAiGateway(WidgetTester tester, {int rounds = 20}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.pump();
    await tester.runAsync(() async {});
  }
  await tester.pump();
}
