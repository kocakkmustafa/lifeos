import 'dart:async';

import 'package:flutter/foundation.dart';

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

  /// Called once at start, before anybody can sign in.
  static void listen() {
    if (_listening) return;
    _listening = true;
    _last = ScopeService.currentScope();
    ScopeService.changes.addListener(_onChange);
  }

  @visibleForTesting
  static void debugReset() {
    ScopeService.changes.removeListener(_onChange);
    _listening = false;
  }

  static void _onChange() {
    final from = _last;
    _last = ScopeService.currentScope();
    if (from != ScopeService.guestScope ||
        _last == ScopeService.guestScope ||
        ScopeService.isRestoredSession) {
      return;
    }
    settleForGuest();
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
    const guest = {'owner': ScopeService.guestScope};
    final brain = _undecidedGuestDevice(meta, _brainKey);
    final facts = _undecidedGuestDevice(meta, _factsKey);
    if (!brain && !facts) return;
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
