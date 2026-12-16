import 'dart:async';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// YENI-78: who may see brain cells written before per-account stamping.
///
/// Finance hides its unstamped legacy cells from everyone (the unclaimed
/// archive). For the other cells that would erase a single-account user's
/// whole history on upgrade, so they are claimed ONCE:
///  * the device knows its account scopes from the first-account marker of
///    `GuestDataClaim` plus the scope active now (the guest area is not an
///    account);
///  * exactly one account scope known: that scope claims the legacy cells;
///  * pure guest device (no account known yet): the guest area sees them,
///    undecided until an account appears (same direction as `GuestDataClaim`:
///    the device's first account takes the guest area);
///  * more than one account scope known: nobody sees them, decided for good.
/// A decision with an account in it is persisted in `app_meta` and never
/// changes, so two accounts can never both see the same legacy cell.
abstract final class BrainLegacyClaim {
  static const metaKey = GuestDataClaim.brainLegacyMetaKey;
  static const _ownerField = 'owner';

  /// Account scopes that already keep data on this device: the keys of the
  /// per-scope `app_meta` slices (`HiveService.writeScopedMeta`) that hold
  /// something. An account that signed out before the upgrade still shows up.
  static Iterable<String> _scopesWithData(Map<String, dynamic> meta) {
    final scopes = meta['scopes'];
    if (scopes is! Map) return const [];
    return [
      for (final e in scopes.entries)
        if (e.key is String &&
            e.key != ScopeService.guestScope &&
            e.value is Map &&
            (e.value as Map).isNotEmpty)
          e.key as String,
    ];
  }

  /// Pure decision. Returns the claimant ref ('' = nobody) and whether it is
  /// final (to be persisted).
  static ({String claimant, bool final_}) decide({
    required Map<String, dynamic> meta,
    required String currentScope,
  }) {
    final stored = meta[metaKey];
    if (stored is Map && stored[_ownerField] is String) {
      return (claimant: stored[_ownerField] as String, final_: false);
    }
    final accounts = <String>{
      ?GuestDataClaim.ownerOf(meta),
      ..._scopesWithData(meta),
      if (currentScope != ScopeService.guestScope) currentScope,
    };
    if (accounts.length > 1) return (claimant: '', final_: true);
    if (accounts.length == 1) {
      return (
        claimant: FinanceOwnerRefs.forScope(accounts.single),
        final_: true,
      );
    }
    return (claimant: FinanceOwnerRefs.guest, final_: false);
  }

  /// True when [ownerRef] is the device's first owner and the legacy decision
  /// is "nobody": its deletion also removes the unclaimed old cells.
  static bool deletesUnclaimed(String ownerRef) {
    final meta = HiveService.readAppMeta();
    if (meta == null || !ownerRef.startsWith('acct:')) return false;
    final scope = ownerRef.substring(5);
    if (GuestDataClaim.ownerOf(meta) != scope) return false;
    return decide(meta: meta, currentScope: scope).claimant.isEmpty;
  }

  /// Production resolver: reads/persists in `app_meta`. [sessionOwnerRef] is
  /// the asking session's owner ref (only its scope matters here).
  static String? resolve(String sessionOwnerRef) {
    // Fail closed: no readable app_meta (not initialised, box missing) means
    // "hidden" and nothing is written, so a decision is never computed from
    // less information than the device really has.
    final meta = HiveService.readAppMeta();
    if (meta == null) return null;
    final scope = sessionOwnerRef.startsWith('acct:')
        ? sessionOwnerRef.substring(5)
        : ScopeService.guestScope;
    final decision = decide(meta: meta, currentScope: scope);
    if (decision.final_) {
      // Whole map preserved (spread), only this key added. A failed write
      // leaves the decision unmade and the cells hidden.
      try {
        unawaited(
          HiveService.writeAppMeta({
            ...meta,
            metaKey: {_ownerField: decision.claimant},
          }).catchError((Object _) {}),
        );
      } on Object {
        return null;
      }
    }
    return decision.claimant.isEmpty ? null : decision.claimant;
  }
}
