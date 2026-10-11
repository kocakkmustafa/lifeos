import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/auth_failure.dart';

/// Only sends the captured owner's password PUT and validates its receipt.
/// It has no GoTrue client, session storage, event stream, or session setters.
final class PasswordUpdateTransport {
  const PasswordUpdateTransport();

  Future<void> update({
    required Uri endpoint,
    required String publishableKey,
    required String accessToken,
    required String expectedUserId,
    required String password,
  }) async {
    final client = http.Client();
    try {
      final request = http.Request('PUT', endpoint)
        ..followRedirects = false
        ..headers.addAll({
          'apikey': publishableKey,
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
          'X-Supabase-Api-Version': '2024-01-01',
        })
        ..body = jsonEncode({'password': password});
      // A mutation with an unknown result must not be retried automatically.
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 20));
      Object? body;
      try {
        body = jsonDecode(response.body);
      } on FormatException {
        body = null;
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final code = body is Map ? body['code'] ?? body['error_code'] : null;
        throw AuthFailure(
          classifyAuthFailure(
            AuthException(
              'Password update rejected',
              statusCode: response.statusCode.toString(),
              code: code is String ? code : null,
            ),
          ),
        );
      }
      final user = body is Map && body['user'] is Map ? body['user'] : body;
      if (user is! Map || user['id'] != expectedUserId) {
        throw const AuthFailure(AuthFailureKind.unavailable);
      }
    } catch (error) {
      throw AuthFailure(classifyAuthFailure(error));
    } finally {
      client.close();
    }
  }
}
