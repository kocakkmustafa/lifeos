import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/auth_failure.dart';

void main() {
  const sensitive = 'fixture-token https://callback.invalid/?code=fixture-code';

  for (final code in [
    'otp_expired',
    'flow_state_expired',
    'flow_state_not_found',
    'bad_code_verifier',
  ]) {
    test('$code is an expired or replayed recovery link', () {
      expect(
        classifyAuthFailure(
          const AuthException(
            sensitive,
            statusCode: '400',
            code: 'unexpected_failure',
          ),
        ),
        AuthFailureKind.unavailable,
      );
      expect(
        classifyAuthFailure(
          AuthException(sensitive, statusCode: '400', code: code),
          recovery: true,
        ),
        AuthFailureKind.recoveryExpired,
      );
    });
  }

  test(
    'locked SDK missing PKCE verifier and implicit expiry are classified',
    () {
      for (final message in [
        'Code verifier could not be found in local storage.',
        'Email link is invalid or has expired',
        'Token has expired or is invalid',
      ]) {
        expect(
          classifyAuthFailure(AuthException(message), recovery: true),
          AuthFailureKind.recoveryExpired,
        );
      }
    },
  );

  test('rate limit and offline remain distinct from invalid credentials', () {
    for (final code in [
      'over_request_rate_limit',
      'over_email_send_rate_limit',
    ]) {
      expect(
        classifyAuthFailure(AuthException(sensitive, code: code)),
        AuthFailureKind.rateLimited,
      );
    }
    expect(
      classifyAuthFailure(const AuthException(sensitive, statusCode: '429')),
      AuthFailureKind.rateLimited,
    );
    expect(
      classifyAuthFailure(
        const AuthException(
          sensitive,
          statusCode: 'over_request_rate_limit',
          code: 'access_denied',
        ),
        recovery: true,
      ),
      AuthFailureKind.rateLimited,
    );
    expect(
      classifyAuthFailure(http.ClientException(sensitive)),
      AuthFailureKind.offline,
    );
    expect(
      classifyAuthFailure(AuthRetryableFetchException(message: sensitive)),
      AuthFailureKind.offline,
    );
    expect(
      classifyAuthFailure(
        const AuthException(sensitive, code: 'invalid_credentials'),
      ),
      AuthFailureKind.credentialsMismatch,
    );
    expect(
      classifyAuthFailure(
        const AuthException(sensitive, code: 'email_not_confirmed'),
      ),
      AuthFailureKind.emailUnconfirmed,
    );
    expect(
      classifyAuthFailure(AuthSessionMissingException(sensitive)),
      AuthFailureKind.sessionExpired,
    );
  });

  test('typed exceptions never retain sensitive SDK or callback text', () {
    for (final kind in AuthFailureKind.values) {
      final failure = AuthFailure(kind);
      expect(classifyAuthFailure(failure), kind);
      expect(failure.toString(), isNot(contains('fixture-token')));
      expect(failure.toString(), isNot(contains('callback.invalid')));
    }
    expect(
      const AuthRemoteSignOutUnconfirmed().toString(),
      isNot(contains('fixture-token')),
    );
  });
}
