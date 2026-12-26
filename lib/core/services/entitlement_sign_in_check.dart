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
  /// already knows for the account stays; nothing unknown is claimed, no
  /// price and no purchase are offered, and the person can ask again.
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
///
/// The read waits for the app to move its storage to the account (the move
/// has its own limit) and for the start to open the network, at most
/// [networkWait]; then the check fails and runs again by itself once the
/// network opens. The read itself has its own limit (PremiumService). A newer
/// account change ends the waits of the older one; dispose ends every wait.
class EntitlementSignInCheck extends ChangeNotifier {
  EntitlementSignInCheck({
    this._premium = const PremiumService(),
    Future<void> Function()? networkReady,
    this.networkWait = const Duration(seconds: 20),
  }) : _networkReady = networkReady ?? (() => StartNetworkGate.opened);

  final PremiumService _premium;
  final Future<void> Function() _networkReady;

  /// How long the start may keep the network closed before the check fails.
  final Duration networkWait;
  Timer? _networkTimer;
  Completer<bool>? _networkWaiter;

  StreamSubscription<AuthUser?>? _sub;
  bool _listening = false;
  bool _disposed = false;
  String? _seen;
  int _turn = 0;
  Completer<bool>? _scopeWaiter;
  final Map<String, EntitlementCheckPhase> _phases = {};

  /// The state for [userId]; a guest has nothing to check.
  EntitlementCheckPhase phaseFor(String? userId) => userId == null
      ? EntitlementCheckPhase.settled
      : _phases[userId] ?? EntitlementCheckPhase.settled;

  /// The state for the person using the app now. Between an account change
  /// and the moment the app has moved its storage to it, the storage still
  /// holds the account before: neither its right nor an offer is shown then.
  EntitlementCheckPhase get current =>
      storageMoving ? EntitlementCheckPhase.checking : phaseFor(_storage);

  /// The app has not yet moved its storage to the account last signed in
  /// (or to the guest after a sign-out). What the storage holds belongs to
  /// the account before: not even its right is shown.
  bool get storageMoving => _listening && _seen != _storage;

  static String? get _storage => ScopeService.currentUserId();

  /// Starts listening. [initialUserId] is the account the app started with:
  /// its session was restored, nobody signed in, and its entitlement is the
  /// one this phone already holds (the resume read keeps it current).
  void listen(Stream<AuthUser?> authEvents, {String? initialUserId}) {
    if (_listening || _disposed) return;
    _listening = true;
    _seen = initialUserId;
    ScopeService.changes.addListener(_onStorage);
    _sub = authEvents.listen(
      (user) => _onAccount(user?.id),
      // An auth error (an ended session) is told by the app; the account
      // change itself arrives as its own event.
      onError: (Object _) {},
    );
  }

  void _onStorage() {
    if (!_disposed) notifyListeners();
  }

  /// Asks again for the account signed in now (the person tapped retry).
  Future<void> retry() async {
    final userId = ScopeService.currentUserId();
    if (_disposed || userId == null || _seen != userId) return;
    if (_phases[userId] == EntitlementCheckPhase.checking) return;
    await _check(userId, _nextTurn());
  }

  int _nextTurn() {
    final waiter = _scopeWaiter;
    if (waiter != null && !waiter.isCompleted) waiter.complete(false);
    _scopeWaiter = null;
    _networkTimer?.cancel();
    _networkTimer = null;
    final network = _networkWaiter;
    if (network != null && !network.isCompleted) network.complete(false);
    _networkWaiter = null;
    return ++_turn;
  }

  void _onAccount(String? userId) {
    if (_disposed || userId == _seen) return;
    _seen = userId;
    final turn = _nextTurn();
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
      if (await _scopeIs(userId, turn) &&
          turn == _turn &&
          await _networkOpen(userId, turn) &&
          turn == _turn) {
        answered = await _premium.readAfterSignIn();
      }
    } catch (_) {
      answered = false;
    }
    // A later sign-in, a sign-out or a retry owns the state now.
    if (_disposed || turn != _turn || _seen != userId) return;
    if (answered && ScopeService.currentUserId() == userId) {
      _phases.remove(userId);
    } else {
      _phases[userId] = EntitlementCheckPhase.failed;
    }
    notifyListeners();
  }

  /// True once the start has opened the network. After [networkWait] it is
  /// false, and the check runs again by itself when the network opens.
  Future<bool> _networkOpen(String userId, int turn) {
    final open = Completer<bool>();
    final timer = Timer(networkWait, () {
      if (!open.isCompleted) open.complete(false);
    });
    _networkTimer = timer;
    _networkWaiter = open;
    unawaited(
      _networkReady().then(
        (_) {
          if (!open.isCompleted) {
            timer.cancel();
            open.complete(true);
          } else if (!_disposed && turn == _turn && _seen == userId) {
            // It opened after the check had given up: ask now.
            unawaited(_check(userId, _nextTurn()));
          }
        },
        onError: (Object _) {
          if (!open.isCompleted) open.complete(false);
        },
      ),
    );
    return open.future;
  }

  /// The app moves its storage to the account a moment after the event (an
  /// erasure under way may hold the move); the answer must land there, never
  /// on the account before.
  Future<bool> _scopeIs(String userId, int turn) async {
    if (ScopeService.currentUserId() == userId) return true;
    final moved = Completer<bool>();
    _scopeWaiter = moved;
    void check() {
      if (ScopeService.currentUserId() == userId && !moved.isCompleted) {
        moved.complete(true);
      }
    }

    ScopeService.changes.addListener(check);
    try {
      return await moved.future;
    } finally {
      ScopeService.changes.removeListener(check);
      if (identical(_scopeWaiter, moved)) _scopeWaiter = null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _nextTurn();
    if (_listening) ScopeService.changes.removeListener(_onStorage);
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
