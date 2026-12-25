import 'dart:async';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

/// LIFE-177 dilim 2: bridge from the gateway's own exception to [AppFailure].
/// [AiGatewayException] stays as is (its `code` still drives the paywall and
/// the consent flow, e.g. `consent_required` / `entitlement_required`); only
/// the user-facing message goes through the single `appFailureMessage` mapper.
extension AiGatewayExceptionFailure on AiGatewayException {
  /// Null for consent and account codes (`consent_required`,
  /// `consent_unavailable` (503, consent record unreadable: fails closed),
  /// `consent_off`, `consent_changed`, `owner_changed`,
  /// `entitlement_required`) and for the settled model outcomes
  /// `model_refused` / `model_output_invalid` (YENI-46; outcome known, text
  /// kept, own copy via `aiGatewayMessage`, never retried automatically):
  /// they are not
  /// failures of the session, so no [AppFailure] subtype fits (a consent card
  /// is LIFE-218). The caller keeps its existing handling for them.
  AppFailure? toAppFailure() {
    final c = cause;
    final st = stackTrace;
    // A POST that was sent but whose result is unreadable (timeout, broken
    // body, unknown review state): the note is safe, the result is not known.
    if (outcomeUnknown ||
        code == 'review_required' ||
        code == 'request_not_retryable') {
      return OutcomeUnknownFailure(cause: c ?? this, stackTrace: st);
    }
    return switch (code) {
      'limit' => RateLimitedFailure(
        cause: this,
        stackTrace: st,
        retryAfter: retryAfter,
      ),
      'request_conflict' => ConflictFailure(cause: this, stackTrace: st),
      'consent_required' ||
      'consent_unavailable' ||
      'entitlement_required' ||
      'consent_off' ||
      'consent_changed' ||
      'owner_changed' ||
      'model_refused' ||
      'model_output_invalid' ||
      // L2-223: stopped on the server; its own quiet copy, the text is kept.
      'service_paused' ||
      // L2-103: a crisis signal; the caller shows the crisis card instead.
      'crisis' ||
      // AI switched off on this device, or a non-transport 5xx: the text is
      // kept; the old "AI unavailable, your text was kept" copy is the right
      // one (not "unexpected problem, restart the app").
      'disabled' => null,
      'unavailable' when !_isTransport(c) => null,
      'signed_out' => SessionFailure(cause: this, stackTrace: st),
      'input_limit' => ValidationFailure(cause: this, stackTrace: st),
      'unavailable' when _isTransport(c) => NetworkUnavailableFailure(
        cause: c,
        stackTrace: st,
      ),
      _ => UnknownFailure(cause: c ?? this, stackTrace: st),
    };
  }

  static bool _isTransport(Object? c) =>
      c is http.ClientException ||
      c is TimeoutException ||
      c is SocketException;
}
