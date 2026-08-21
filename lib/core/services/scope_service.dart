import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ScopeService {
  ScopeService._();

  static const String guestScope = 'guest';
  static String? _userId;

  static void setCurrentUserId(String? userId) {
    _userId = userId;
  }

  static String? currentUserId() => _userId;

  /// Whether the auth event currently being processed is a RESTORE of a
  /// session that already existed, as opposed to somebody authenticating.
  ///
  /// LIFEOS-P0-05: the legacy-entitlement claim has to tell those apart.
  /// Supabase's initialize() is unawaited in main(), so a genuine subscriber's
  /// session can finish restoring after adoption has already run at 'guest' —
  /// that is the race the claim exists for, and it is the same person. A
  /// sign-in is not: on a shared device it is usually a different person, and
  /// letting them claim hands them the tier somebody else paid for.
  ///
  /// Written from `AuthChangeEvent.initialSession` rather than inferred from
  /// which of our own methods was called. Enumerating interactive entry points
  /// would silently miss the next one added — the same shape of mistake as a
  /// call site wired at the wrong moment.
  static bool _sessionRestoredOnly = false;

  static bool get isRestoredSession => _sessionRestoredOnly;

  static void setSessionRestoredOnly(bool value) {
    _sessionRestoredOnly = value;
  }

  /// Which auth events count as "a session that already existed, finishing its
  /// restore".
  ///
  /// A named function over the whole event set rather than an inline `==`, so
  /// the rule is exhaustively testable and a NEW event added by the library
  /// has to be classified deliberately instead of silently falling on whichever
  /// side the comparison happens to put it. Everything that is not a restore
  /// is somebody authenticating, and must not be able to claim.
  static bool isRestoreEvent(AuthChangeEvent event) {
    switch (event) {
      case AuthChangeEvent.initialSession:
        return true;
      case AuthChangeEvent.signedIn:
      case AuthChangeEvent.signedOut:
      case AuthChangeEvent.passwordRecovery:
      case AuthChangeEvent.tokenRefreshed:
      case AuthChangeEvent.userUpdated:
      case AuthChangeEvent.mfaChallengeVerified:
        return false;
      // The default exists only because `userDeleted` is deprecated upstream
      // and naming it would fail the analyzer. It is deliberately the REFUSING
      // answer: an event this switch has not considered must never be treated
      // as a restore, because the consequence of guessing wrong in that
      // direction is handing one person's paid tier to another. The cost of
      // guessing wrong the other way is a subscriber using Restore Purchases.
      default:
        return false;
    }
  }

  @visibleForTesting
  static void debugResetInteractiveAuthForTesting() {
    _sessionRestoredOnly = false;
  }

  static String currentScope() {
    return _userId ?? guestScope;
  }
}
