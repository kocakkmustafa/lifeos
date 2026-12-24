import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_scope_claim.dart';

/// L2-022: brain cells and memory facts from before per-account stamping, on a
/// phone that was only ever used as a guest.
///
/// `LegacyScopeClaim` gives such rows to the first account that appears. That
/// is right for a restored session (the same person after an update), but at a
/// real sign-in it would hand guest memory over without the question. So the
/// moment a guest signs in the rows are settled as the GUEST's; they then move
/// only with the guest's other memory, if the person says yes.
abstract final class GuestLegacyRows {
  // `GuestDataClaim.brainLegacyMetaKey` and `.memoryLegacyMetaKey`, spelled out:
  // the key registry test reads the keys a file writes from that file.
  static const String _brainKey = 'brainLegacyClaim';
  static const String _factsKey = 'memoryLegacyClaim';

  static bool _listening = false;
  static String _last = ScopeService.guestScope;

  /// The account that signed in before storage was open (a confirmation link
  /// that starts the app); see [settleWaiting].
  static String? _waitingFor;

  static StreamSubscription<AuthUser?>? _events;
  static bool _eventSeen = false;

  /// The account whose stored session this run began with. A refreshed token
  /// looks like a sign-in to [ScopeService.isRestoredSession]; it is not one.
  static String? _restored;

  /// Called once at start, before anybody can sign in. [authEvents] is
  /// `AuthService.onAuthStateChange`: it sets the restored flag right before
  /// it hands over the user.
  static void listen({Stream<AuthUser?>? authEvents}) {
    if (_listening) return;
    _listening = true;
    _last = ScopeService.currentScope();
    ScopeService.changes.addListener(_onChange);
    _events = authEvents?.listen((user) {
      _eventSeen = true;
      if (user != null && ScopeService.isRestoredSession) _restored = user.id;
    }, onError: (Object _) {});
  }

  @visibleForTesting
  static void debugReset() {
    ScopeService.changes.removeListener(_onChange);
    _listening = false;
    _waitingFor = null;
    unawaited(_events?.cancel());
    _events = null;
    _eventSeen = false;
    _restored = null;
  }

  static void _onChange() {
    final from = _last;
    _last = ScopeService.currentScope();
    if (from != ScopeService.guestScope ||
        _last == ScopeService.guestScope ||
        ScopeService.isRestoredSession) {
      return;
    }
    if (HiveService.readAppMeta() == null) {
      _waitingFor = _last;
      return;
    }
    settleForGuest();
  }

  /// Asked before every use of the old decision: does nothing unless a guest
  /// signed in while storage was still closed.
  ///
  /// By now the account may already be noted as the first one of the phone.
  /// If it is the only one known, the old rows are settled as the guest's all
  /// the same: at worst the person is asked about rows of their own.
  static void settleWaiting() {
    final scope = _waitingFor;
    if (scope == null) return;
    final meta = HiveService.readAppMeta();
    if (meta == null) return;
    _waitingFor = null;
    // The stored session, or nothing is known about where the account came
    // from: the usual rule.
    if (!_eventSeen || scope == _restored) return;
    bool undecided(String key) =>
        !meta.containsKey(key) &&
        LegacyScopeClaim.decide(
              meta: meta,
              currentScope: scope,
              metaKey: key,
              tokenOf: (s) => s,
            ).claimant ==
            scope;
    _writeGuest(meta, brain: undecided(_brainKey), facts: undecided(_factsKey));
  }

  /// Owner of the memory written before per-account keys, for a request of
  /// [scope]: the memory facts and the people cards (L2-083) read this one
  /// decision. Null: nobody.
  static String? memoryOwnerOf(String scope) {
    settleWaiting();
    return LegacyScopeClaim.resolve(
      currentScope: scope,
      metaKey: _factsKey,
      tokenOf: (s) => s,
    );
  }

  static bool _undecidedGuestDevice(Map<String, dynamic> meta, String key) {
    if (meta.containsKey(key)) return false;
    final rule = LegacyScopeClaim.decide(
      meta: meta,
      currentScope: ScopeService.guestScope,
      metaKey: key,
      tokenOf: (scope) => scope,
    );
    return !rule.final_ && rule.claimant == ScopeService.guestScope;
  }

  /// Synchronous up to the write, which Hive makes visible at once: nobody can
  /// ask for the old decision in between.
  @visibleForTesting
  static void settleForGuest() {
    final meta = HiveService.readAppMeta();
    if (meta == null) return;
    _writeGuest(
      meta,
      brain: _undecidedGuestDevice(meta, _brainKey),
      facts: _undecidedGuestDevice(meta, _factsKey),
    );
  }

  static void _writeGuest(
    Map<String, dynamic> meta, {
    required bool brain,
    required bool facts,
  }) {
    if (!brain && !facts) return;
    const guest = {'owner': ScopeService.guestScope};
    final write = HiveService.writeAppMeta({
      ...meta,
      if (brain) _brainKey: guest,
      if (facts) _factsKey: guest,
    });
    unawaited(write.catchError((Object _) {}));
  }

  /// Nothing unstamped is left, so the guest has nothing to keep: from now on
  /// the rule is the usual one again (the first account of the phone), and an
  /// old backup restored later belongs to that account as before.
  /// [brainToken] is how the brain writes [scope] as an owner.
  static void handOver({
    required String scope,
    required String brainToken,
    required bool brainEmpty,
    required bool factsEmpty,
  }) {
    final meta = HiveService.readAppMeta();
    if (meta == null || scope == ScopeService.guestScope) return;
    if (GuestDataClaim.ownerOf(meta) != scope) return;
    bool guests(String key) {
      final stored = meta[key];
      return stored is Map && stored['owner'] == ScopeService.guestScope;
    }

    final brain = brainEmpty && guests(_brainKey);
    final facts = factsEmpty && guests(_factsKey);
    if (!brain && !facts) return;
    final write = HiveService.writeAppMeta({
      ...meta,
      if (brain) _brainKey: {'owner': brainToken},
      if (facts) _factsKey: {'owner': scope},
    });
    unawaited(write.catchError((Object _) {}));
  }
}
