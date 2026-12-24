import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';

/// L2-117: a slow sign-in server ends in the "try again" answer instead of a
/// spinner without end.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <String, Future<void> Function(SupabaseAuthService)>{
    'sign-in': (s) =>
        s.signInWithPassword(email: 'fixture@example.test', password: 'x'),
    'sign-up': (s) =>
        s.signUp(email: 'fixture@example.test', password: 'Fixture1!'),
    'resend': (s) => s.resendSignupConfirmation(email: 'fixture@example.test'),
    'password reset': (s) => s.sendPasswordReset(email: 'fixture@example.test'),
  };

  for (final MapEntry(key: name, value: call) in calls.entries) {
    test('$name: a server that never answers ends as unavailable', () async {
      final never = Completer<http.Response>();
      final client = SupabaseClient(
        'https://lifeos-auth-fixture.invalid',
        'fixture-publishable-key',
        httpClient: MockClient((_) => never.future),
        authOptions: const AuthClientOptions(
          autoRefreshToken: false,
          authFlowType: AuthFlowType.implicit,
        ),
      );
      addTearDown(client.dispose);
      final service = SupabaseAuthService(
        client: client,
        callTimeout: const Duration(milliseconds: 50),
      );
      await expectLater(
        call(service),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.kind,
            'kind',
            AuthFailureKind.unavailable,
          ),
        ),
      );
    });
  }

  test('the limit is short enough to wait for and long enough for a slow '
      'network', () {
    expect(authCallTimeout, greaterThanOrEqualTo(const Duration(seconds: 10)));
    expect(authCallTimeout, lessThanOrEqualTo(const Duration(seconds: 30)));
  });
}
