import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// User-facing text for an [AppFailure], in three parts: what happened, whether
/// the data is safe, and what the user can do. Raw cause text never appears here.
class AppFailureMessage {
  const AppFailureMessage({
    required this.what,
    required this.safe,
    required this.action,
    required this.canRetry,
  });

  final String what;
  final String safe;
  final String action;

  /// Whether the UI may offer a retry action. False for an unknown-outcome
  /// write: it is never retried automatically (LIFE-177).
  final bool canRetry;

  @override
  String toString() => '$what $safe $action';
}

/// The single [AppFailure] -> localized text mapper. The `switch` is exhaustive
/// over the sealed hierarchy, so a new subtype will not compile until mapped.
AppFailureMessage appFailureMessage(AppLocalizations loc, AppFailure failure) =>
    switch (failure) {
      NetworkUnavailableFailure() => AppFailureMessage(
        what: loc.appFailureNetworkWhat,
        safe: loc.appFailureNetworkSafe,
        action: loc.appFailureNetworkAction,
        canRetry: failure.safeToRetry,
      ),
      SessionFailure() => AppFailureMessage(
        what: loc.appFailureSessionWhat,
        safe: loc.appFailureSessionSafe,
        action: loc.appFailureSessionAction,
        canRetry: failure.safeToRetry,
      ),
      RateLimitedFailure() => AppFailureMessage(
        what: loc.appFailureRateLimitedWhat,
        safe: loc.appFailureRateLimitedSafe,
        action: switch (failure.retryAfter) {
          null => loc.appFailureRateLimitedAction,
          // Waits of minutes (an earlier request still open) read in minutes.
          final wait when wait.inSeconds >= 120 =>
            loc.appFailureRateLimitedActionAfterMinutes(
              (wait.inSeconds + 59) ~/ 60,
            ),
          final wait => loc.appFailureRateLimitedActionAfter(wait.inSeconds),
        },
        canRetry: failure.safeToRetry,
      ),
      ConflictFailure() => AppFailureMessage(
        what: loc.appFailureConflictWhat,
        safe: loc.appFailureConflictSafe,
        action: loc.appFailureConflictAction,
        canRetry: failure.safeToRetry,
      ),
      OutcomeUnknownFailure() => AppFailureMessage(
        what: loc.appFailureOutcomeUnknownWhat,
        safe: loc.appFailureOutcomeUnknownSafe,
        action: loc.appFailureOutcomeUnknownAction,
        canRetry: failure.safeToRetry,
      ),
      StorageFailure() => AppFailureMessage(
        what: loc.appFailureStorageWhat,
        safe: loc.appFailureStorageSafe,
        action: loc.appFailureStorageAction,
        canRetry: failure.safeToRetry,
      ),
      ValidationFailure() => AppFailureMessage(
        what: loc.appFailureValidationWhat,
        safe: loc.appFailureValidationSafe,
        action: loc.appFailureValidationAction,
        canRetry: failure.safeToRetry,
      ),
      UnknownFailure() => AppFailureMessage(
        what: loc.appFailureUnknownWhat,
        safe: loc.appFailureUnknownSafe,
        action: loc.appFailureUnknownAction,
        canRetry: failure.safeToRetry,
      ),
    };
