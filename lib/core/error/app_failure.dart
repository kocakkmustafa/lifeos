/// LIFE-177 — single failure model shared by every layer.
///
/// A failure carries the raw cause and stack trace only as "detail" for
/// diagnostics; it is never rendered to the user (see `app_failure_message.dart`
/// for the one place that maps a failure to localized text).
sealed class AppFailure {
  const AppFailure({this.cause, this.stackTrace});

  /// Raw error object. Diagnostics only; never shown in a user-facing message.
  final Object? cause;

  /// Raw stack trace. Diagnostics only.
  final StackTrace? stackTrace;

  /// True only when repeating the same request is known to be harmless.
  /// An unknown-outcome write is never retried automatically (LIFE-177).
  bool get safeToRetry => switch (this) {
    NetworkUnavailableFailure() || RateLimitedFailure() => true,
    SessionFailure() ||
    ConflictFailure() ||
    OutcomeUnknownFailure() ||
    StorageFailure() ||
    ValidationFailure() ||
    UnknownFailure() => false,
  };

  /// Raw detail for a collapsible "details" field; empty when there is none.
  String get detail => cause == null ? '' : cause.toString();

  /// Deliberately omits [cause]: logs and debug prints must not leak raw text
  /// into UI that happens to call `toString`.
  @override
  String toString() => '$runtimeType';
}

/// No connection to the network.
final class NetworkUnavailableFailure extends AppFailure {
  const NetworkUnavailableFailure({super.cause, super.stackTrace});
}

/// The session ended or is no longer valid.
final class SessionFailure extends AppFailure {
  const SessionFailure({super.cause, super.stackTrace});
}

/// The server asked us to slow down (HTTP 429).
final class RateLimitedFailure extends AppFailure {
  const RateLimitedFailure({super.cause, super.stackTrace, this.retryAfter});

  /// LIFE-177g: the wait the server asked for (`Retry-After`), when known.
  final Duration? retryAfter;
}

/// The data changed elsewhere at the same time (HTTP 409).
final class ConflictFailure extends AppFailure {
  const ConflictFailure({super.cause, super.stackTrace});
}

/// A write may or may not have reached the server (timeout after send).
final class OutcomeUnknownFailure extends AppFailure {
  const OutcomeUnknownFailure({super.cause, super.stackTrace});
}

/// Local protected storage or password handling failed.
final class StorageFailure extends AppFailure {
  const StorageFailure({super.cause, super.stackTrace});
}

/// Input did not pass validation.
final class ValidationFailure extends AppFailure {
  const ValidationFailure({super.cause, super.stackTrace});
}

/// Anything not covered above.
final class UnknownFailure extends AppFailure {
  const UnknownFailure({super.cause, super.stackTrace});
}
