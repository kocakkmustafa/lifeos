import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';

/// Where the server's answer about an account's purchases stands.
enum EntitlementCheckPhase {
  /// Nothing open: the local entitlement of this account decides.
  settled,

  /// The account was just signed in and the server has not answered yet.
  /// No price and no purchase are offered meanwhile.
  checking,

  /// The server could not be asked or did not answer. A right this phone
  /// already knows for the account stays; nothing unknown is claimed.
  failed,
}

/// L2-181: after every sign-in the server's answer about the new account's
/// purchases is read once, before any price is offered.
///
/// Every way in (password, Apple, Google, the link from the mail, an account
/// switch) ends in the one auth stream, so this listens there instead of
/// naming the ways in. A change to the same account (a token refresh) asks
/// nothing. An answer is applied only to the account that asked for it: a
/// later sign-in or a sign-out drops it. Signing out forgets every open state.
class EntitlementSignInCheck extends ChangeNotifier {
  EntitlementSignInCheck({
    this._premium = const PremiumService(),
    Future<void> Function()? networkReady,
    this.scopeWait = const Duration(seconds: 5),
    this.networkWait = const Duration(seconds: 20),
  }) : _networkReady = networkReady ?? (() => StartNetworkGate.opened);

  final PremiumService _premium;
  final Future<void> Function() _networkReady;

  /// How long the app may take to move its storage to the new account.
  final Duration scopeWait;

  /// How long the start may keep the network closed before the check gives up.
  final Duration networkWait;

  StreamSubscription<AuthUser?>? _sub;
  bool _listening = false;
  String? _seen;
  int _turn = 0;
  final Map<String, EntitlementCheckPhase> _phases = {};

  /// The state for [userId]; a guest has nothing to check.
  EntitlementCheckPhase phaseFor(String? userId) => userId == null
      ? EntitlementCheckPhase.settled
      : _phases[userId] ?? EntitlementCheckPhase.settled;

  /// The state for the account signed in now.
  EntitlementCheckPhase get current => phaseFor(ScopeService.currentUserId());

  /// Starts listening. [initialUserId] is the account the app started with:
  /// its session was restored, nobody signed in, and its entitlement is the
  /// one this phone already holds (the resume read keeps it current).
  void listen(Stream<AuthUser?> authEvents, {String? initialUserId}) {
    if (_listening) return;
    _listening = true;
    _seen = initialUserId;
    _sub = authEvents.listen(
      (user) => _onAccount(user?.id),
      // An auth error (an ended session) is told by the app; the account
      // change itself arrives as its own event.
      onError: (Object _) {},
    );
  }

  /// Asks again for the account signed in now (the person tapped retry).
  Future<void> retry() async {
    final userId = ScopeService.currentUserId();
    if (userId == null || _seen != userId) return;
    await _check(userId, ++_turn);
  }

  void _onAccount(String? userId) {
    if (userId == _seen) return;
    _seen = userId;
    final turn = ++_turn;
    if (userId == null) {
      // Nothing of the account that left stays for the next person.
      _phases.clear();
      notifyListeners();
      return;
    }
    unawaited(_check(userId, turn));
  }

  Future<void> _check(String userId, int turn) async {
    _phases
      ..clear()
      ..[userId] = EntitlementCheckPhase.checking;
    notifyListeners();
    var answered = false;
    try {
      if (await _scopeIs(userId) && turn == _turn) {
        await _networkReady().timeout(networkWait);
        if (turn == _turn) {
          answered = await _premium.readAfterSignIn();
        }
      }
    } catch (_) {
      answered = false;
    }
    // A later sign-in, a sign-out or a retry owns the state now.
    if (turn != _turn || _seen != userId) return;
    if (answered && ScopeService.currentUserId() == userId) {
      _phases.remove(userId);
    } else {
      _phases[userId] = EntitlementCheckPhase.failed;
    }
    notifyListeners();
  }

  /// The app moves its storage to the account a moment after the event; the
  /// answer must land there, never on the account before.
  Future<bool> _scopeIs(String userId) async {
    if (ScopeService.currentUserId() == userId) return true;
    final moved = Completer<bool>();
    void check() {
      if (ScopeService.currentUserId() == userId && !moved.isCompleted) {
        moved.complete(true);
      }
    }

    ScopeService.changes.addListener(check);
    try {
      return await moved.future.timeout(scopeWait, onTimeout: () => false);
    } finally {
      ScopeService.changes.removeListener(check);
    }
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    _sub = null;
    super.dispose();
  }
}

/// One per app; started in `LifeOSApp` with the app's auth stream.
final entitlementSignInCheckProvider = Provider<EntitlementSignInCheck>((ref) {
  final check = EntitlementSignInCheck();
  ref.onDispose(check.dispose);
  return check;
});
