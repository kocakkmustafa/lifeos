import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final operation in ['signup', 'recover']) {
    test('$operation sends an explicit native email callback', () async {
      final requests = <http.Request>[];
      final transport = MockClient((request) async {
        expect(request.url.host, 'lifeos-auth-fixture.invalid');
        requests.add(request);
        return http.Response(
          jsonEncode(
            operation == 'signup'
                ? {
                    'id': 'fixture-user',
                    'email': 'fixture@example.test',
                    'aud': 'authenticated',
                    'created_at': '2026-10-02T00:00:00Z',
                    'app_metadata': <String, Object?>{},
                    'user_metadata': <String, Object?>{},
                  }
                : <String, Object?>{},
          ),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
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
      if (operation == 'signup') {
        await service.signUp(
          email: 'fixture@example.test',
          password: 'Fixture1!',
        );
      } else {
        await service.sendPasswordReset(email: 'fixture@example.test');
      }
      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.url.path, '/auth/v1/$operation');
      final callback = operation == 'signup'
          ? 'login-callback'
          : 'reset-password';
      final redirect = 'io.supabase.lifeos://$callback';
      expect(request.url.queryParameters['redirect_to'], redirect);
      // The same scheme must be registered on both native platforms. This is
      // source-contract evidence; provider allowlist and actual boot are separate.
      expect(
        File('ios/Runner/Info.plist').readAsStringSync(),
        contains('<string>io.supabase.lifeos</string>'),
      );
      expect(
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('android:scheme="io.supabase.lifeos"'),
      );
      expect(
        client.auth.currentSession,
        isNull,
        reason:
            'Email confirmation must not be mistaken for an established session.',
      );
    });
  }
}
