import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_scope_claim.dart';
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

  /// Pure decision. Returns the claimant ref ('' = nobody) and whether it is
  /// final (to be persisted). The rule itself lives in [LegacyScopeClaim].
  static ({String claimant, bool final_}) decide({
    required Map<String, dynamic> meta,
    required String currentScope,
  }) => LegacyScopeClaim.decide(
    meta: meta,
    currentScope: currentScope,
    metaKey: metaKey,
    tokenOf: FinanceOwnerRefs.forScope,
  );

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
    GuestLegacyRows.settleWaiting();
    final scope = sessionOwnerRef.startsWith('acct:')
        ? sessionOwnerRef.substring(5)
        : ScopeService.guestScope;
    return LegacyScopeClaim.resolve(
      currentScope: scope,
      metaKey: metaKey,
      tokenOf: FinanceOwnerRefs.forScope,
    );
  }
}
