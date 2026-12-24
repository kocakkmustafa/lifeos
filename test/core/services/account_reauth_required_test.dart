// LIFE-181: the server's 403 `reauthentication_required` reaches the client
// as AccountReauthenticationRequired; every other refusal keeps its old path.
// No live server: the edge function answer is a fixture response.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/auth_service.dart';

String _jwt(Map<String, Object?> payload) {
  String part(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.${part(payload)}.c2ln';
}

const _reauthBody = {
  'error': 'reauthentication_required',
  'max_auth_age_seconds': 600,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('isReauthenticationRequired', () {
    test('403 with the contract body (decoded or raw JSON) matches', () {
      expect(
        isReauthenticationRequired(
          const FunctionException(status: 403, details: _reauthBody),
        ),
        isTrue,
      );
      expect(
        isReauthenticationRequired(
          FunctionException(status: 403, details: jsonEncode(_reauthBody)),
        ),
        isTrue,
      );
    });

    test('any other status, body or error type does not match', () {
      for (final error in <Object>[
        const FunctionException(status: 401, details: _reauthBody),
        const FunctionException(status: 500, details: _reauthBody),
        const FunctionException(status: 403, details: {'error': 'forbidden'}),
        const FunctionException(status: 403, details: 'not json'),
        const FunctionException(status: 403),
        StateError('reauthentication_required'),
      ]) {
        expect(isReauthenticationRequired(error), isFalse, reason: '$error');
      }
    });
  });

  group('authAgeSecondsFromAccessToken', () {
    const now = 1_800_000_000;

    test('uses the NEWEST non-anonymous amr timestamp, not iat', () {
      final token = _jwt({
        'iat': now - 5,
        'amr': [
          {'method': 'password', 'timestamp': now - 3000},
          {'method': 'otp', 'timestamp': now - 700},
          {'method': 'anonymous', 'timestamp': now - 1},
        ],
      });
      expect(authAgeSecondsFromAccessToken(token, now), 700);
    });

    test(
      'a renewed token, an e-mail change or a second step is no sign-in',
      () {
        for (final method in [
          'token_refresh',
          'email_change',
          'mfa/totp',
          'x',
        ]) {
          final token = _jwt({
            'iat': now - 5,
            'amr': [
              {'method': 'password', 'timestamp': now - 3000},
              {'method': method, 'timestamp': now - 5},
            ],
          });
          expect(
            authAgeSecondsFromAccessToken(token, now),
            3000,
            reason: method,
          );
        }
      },
    );

    test('the app and the server count the same methods', () {
      final source = File(
        'supabase/functions/delete-account/auth_age.ts',
      ).readAsStringSync();
      final list = RegExp(
        r'SIGN_IN_METHODS[^=]*=[^\[]*\[([^\]]*)\]',
      ).firstMatch(source)!.group(1)!;
      expect({
        for (final m in RegExp('"([^"]+)"').allMatches(list)) m.group(1),
      }, signInMethods);
    });

    test('anonymous, missing, unreadable or empty amr is unknown (null)', () {
      expect(
        authAgeSecondsFromAccessToken(
          _jwt({
            'is_anonymous': true,
            'amr': [
              {'method': 'password', 'timestamp': now - 900},
            ],
          }),
          now,
        ),
        isNull,
      );
      expect(
        authAgeSecondsFromAccessToken(
          _jwt({
            'amr': [
              {'method': 'anonymous', 'timestamp': now - 900},
            ],
          }),
          now,
        ),
        isNull,
      );
      expect(authAgeSecondsFromAccessToken(_jwt({'iat': now}), now), isNull);
      expect(authAgeSecondsFromAccessToken(_jwt({'amr': []}), now), isNull);
      expect(authAgeSecondsFromAccessToken('not-a-jwt', now), isNull);
    });

    test('a timestamp in the future (clock skew) counts as fresh', () {
      final token = _jwt({
        'amr': [
          {'method': 'password', 'timestamp': now + 30},
        ],
      });
      expect(authAgeSecondsFromAccessToken(token, now), 0);
    });
  });

  group('SupabaseAuthService.deleteAccount', () {
    Future<(SupabaseAuthService, List<http.Request>)> signedIn({
      required http.Response Function(http.Request request) onDelete,
      int authAgeSeconds = 900,
    }) async {
      final requests = <http.Request>[];
      final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final user = {
        'id': 'fixture-user',
        'email': 'fixture@example.test',
        'aud': 'authenticated',
        'created_at': '2026-10-02T00:00:00Z',
        'app_metadata': <String, Object?>{},
        'user_metadata': <String, Object?>{},
      };
      final transport = MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/auth/v1/token') {
          return http.Response(
            jsonEncode({
              'access_token': _jwt({
                'sub': 'fixture-user',
                'exp': nowSeconds + 3600,
                'iat': nowSeconds,
                'amr': [
                  {
                    'method': 'password',
                    'timestamp': nowSeconds - authAgeSeconds,
                  },
                ],
              }),
              'token_type': 'bearer',
              'expires_in': 3600,
              'refresh_token': 'fixture-refresh',
              'user': user,
            }),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (request.url.path == '/functions/v1/delete-account') {
          return onDelete(request);
        }
        return http.Response('{}', 404, request: request);
      });
      final client = SupabaseClient(
        'https://lifeos-auth-fixture.invalid',
        'fixture-publishable-key',
        httpClient: transport,
        authOptions: const AuthClientOptions(
          autoRefreshToken: false,
          authFlowType: AuthFlowType.implicit,
        ),
      );
      addTearDown(client.dispose);
      final service = SupabaseAuthService(client: client);
      await service.signInWithPassword(
        email: 'fixture@example.test',
        password: 'Fixture1!',
      );
      return (service, requests);
    }

    http.Response json(http.Request request, int status, Object body) =>
        http.Response(
          jsonEncode(body),
          status,
          headers: {'content-type': 'application/json'},
          request: request,
        );

    test('403 reauthentication_required becomes the typed exception', () async {
      final (service, requests) = await signedIn(
        onDelete: (request) => json(request, 403, _reauthBody),
      );
      await expectLater(
        service.deleteAccount(idempotencyKey: 'fixture-key'),
        throwsA(isA<AccountReauthenticationRequired>()),
      );
      expect(
        requests.where((r) => r.url.path == '/functions/v1/delete-account'),
        hasLength(1),
      );
    });

    test('other refusals keep their previous (untyped) path', () async {
      for (final (status, body) in [
        (403, <String, Object>{'error': 'forbidden'}),
        (401, _reauthBody),
        (500, <String, Object>{'error': 'internal'}),
      ]) {
        final (service, _) = await signedIn(
          onDelete: (request) => json(request, status, body),
        );
        await expectLater(
          service.deleteAccount(idempotencyKey: 'fixture-key'),
          throwsA(
            allOf(
              isNot(isA<AccountReauthenticationRequired>()),
              isA<FunctionException>(),
            ),
          ),
          reason: '$status $body',
        );
      }
    });

    test('authAgeSeconds reads the session token (amr), anonymous is not '
        'set', () async {
      final (service, _) = await signedIn(
        authAgeSeconds: 900,
        onDelete: (request) => json(request, 200, {}),
      );
      final age = service.authAgeSeconds();
      expect(age, inInclusiveRange(899, 905));
      expect(service.currentUser?.isAnonymous, isFalse);
    });
  });
}
