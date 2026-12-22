import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ScopeService {
  ScopeService._();

  static const String guestScope = 'guest';
  static String? _userId;
  static final _changes = ValueNotifier<int>(0);

  /// Synchronous account transitions, including A -> B -> A between frames.
  /// Consumers keep their own monotonic lifetime when they also handle wipes.
  static Listenable get changes => _changes;

  /// Hesap geçiş nesli (YENİ-15): her kimlik değişiminde artar.
  static int get generation => _changes.value;

  static void setCurrentUserId(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _changes.value++;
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

  static bool _authEventSeen = false;

  /// False until the first auth event of this run: until then an account comes
  /// from the stored session, whatever [isRestoredSession] says.
  static bool get authEventSeen => _authEventSeen;

  static void setSessionRestoredOnly(bool value) {
    _sessionRestoredOnly = value;
    _authEventSeen = true;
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
      // Deprecated upstream, so naming it needs the ignore — but naming it is
      // the point. With every member listed there is no `default`, which makes
      // the switch exhaustive, which makes a NEW library event a COMPILE ERROR
      // here instead of silently inheriting an answer. A `default` would have
      // absorbed it, and the test below would not have seen it either.
      // ignore: deprecated_member_use
      case AuthChangeEvent.userDeleted:
        return false;
    }
  }

  @visibleForTesting
  static void debugResetInteractiveAuthForTesting() {
    _sessionRestoredOnly = false;
    _authEventSeen = false;
  }

  static String currentScope() {
    return _userId ?? guestScope;
  }
}
