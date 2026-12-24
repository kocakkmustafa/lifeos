import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthFailureKind {
  credentialsMismatch,
  emailUnconfirmed,
  rateLimited,
  offline,
  recoveryExpired,
  sessionExpired,

  /// The server no longer accepts this phone's session, so the SDK removed it.
  /// The records of the account are still on the phone.
  sessionEnded,
  sessionChanged,
  passwordPolicy,
  emailAlreadyRegistered,
  captchaFailed,
  unavailable,

  /// This build has no auth backend (no server configuration). Distinct from
  /// [unavailable], which is a real server/transport failure and keeps the
  /// generic "try again" text.
  notInThisVersion,
}

/// Safe to log or display through localized, fixed text. Never holds an SDK
/// message, callback URL, token, email address, or HTTP response body.
final class AuthFailure implements Exception {
  const AuthFailure(this.kind);
  final AuthFailureKind kind;

  @override
  String toString() => 'AuthFailure(${kind.name})';
}

/// The SDK removed its local session, but /logout did not return a confirmed
/// server result. Callers must distinguish this from a failed local sign-out.
final class AuthRemoteSignOutUnconfirmed implements Exception {
  const AuthRemoteSignOutUnconfirmed();

  @override
  String toString() =>
      'Local sign-out completed; remote revocation unconfirmed';
}

/// Whether [error] is the server's limit on sent mails (L2-117): a sign-up
/// held back by it is shown the mail text, not the password text.
bool isMailSendLimit(Object error) =>
    error is AuthException &&
    (error.code == 'over_email_send_rate_limit' ||
        error.statusCode == 'over_email_send_rate_limit');

AuthFailureKind classifyAuthFailure(Object error, {bool recovery = false}) {
  if (error is AuthFailure) return error.kind;
  if (error is http.ClientException || error is TimeoutException) {
    return AuthFailureKind.offline;
  }
  if (error is AuthRetryableFetchException) {
    final status = int.tryParse(error.statusCode ?? '');
    return status != null && status >= 500
        ? AuthFailureKind.unavailable
        : AuthFailureKind.offline;
  }
  if (error is AuthSessionMissingException) {
    return AuthFailureKind.sessionExpired;
  }
  if (error is AuthException) {
    if (error.statusCode == '429') return AuthFailureKind.rateLimited;
    if (error.statusCode == '401') return AuthFailureKind.sessionExpired;
    // GoTrue's URL parser puts callback error_code in statusCode and the
    // OAuth error in code. HTTP API failures use a numeric statusCode.
    final code =
        error.statusCode != null && int.tryParse(error.statusCode!) == null
        ? error.statusCode
        : error.code;
    switch (code) {
      case 'invalid_credentials':
        return AuthFailureKind.credentialsMismatch;
      case 'email_not_confirmed':
        return AuthFailureKind.emailUnconfirmed;
      case 'over_request_rate_limit':
      case 'over_email_send_rate_limit':
      case 'over_sms_send_rate_limit':
        return AuthFailureKind.rateLimited;
      case 'otp_expired':
      case 'flow_state_expired':
      case 'flow_state_not_found':
      case 'bad_code_verifier':
        return AuthFailureKind.recoveryExpired;
      case 'session_not_found':
      case 'bad_jwt':
      case 'no_authorization':
        return AuthFailureKind.sessionExpired;
      case 'weak_password':
        return AuthFailureKind.passwordPolicy;
      case 'user_already_exists':
      case 'email_exists':
        return AuthFailureKind.emailAlreadyRegistered;
      case 'captcha_failed':
        return AuthFailureKind.captchaFailed;
    }
    if (recovery) {
      // Locked GoTrue emits the missing PKCE verifier without an API code.
      // Recognize known recovery failures without publishing their raw text.
      final message = error.message.toLowerCase();
      if (error is AuthPKCEGrantCodeExchangeError ||
          message == 'code verifier could not be found in local storage.' ||
          message == 'email link is invalid or has expired' ||
          message == 'token has expired or is invalid') {
        return AuthFailureKind.recoveryExpired;
      }
    }
  }
  return AuthFailureKind.unavailable;
}
