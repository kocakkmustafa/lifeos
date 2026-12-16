import 'dart:async';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_boxes.dart';

/// Who may see rows written before per-account stamping (YENI-78 brain cells,
/// YENI-80a memory facts). One rule, parameterised by the `app_meta` key that
/// stores the decision and by how a scope is written as a claimant token:
///  * the device knows its account scopes from the first-account marker of
///    [GuestDataClaim] plus the per-scope `app_meta` slices plus the scope
///    active now (the guest area is not an account);
///  * exactly one account scope known: that scope claims the legacy rows;
///  * pure guest device: the guest area sees them, undecided until an account
///    appears;
///  * more than one account scope known: nobody sees them, decided for good.
/// A decision with an account in it is persisted and never changes.
abstract final class LegacyScopeClaim {
  static const _ownerField = 'owner';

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

  /// Pure decision. Returns the claimant token ('' = nobody) and whether it
  /// is final (to be persisted).
  static ({String claimant, bool final_}) decide({
    required Map<String, dynamic> meta,
    required String currentScope,
    required String metaKey,
    required String Function(String scope) tokenOf,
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
      return (claimant: tokenOf(accounts.single), final_: true);
    }
    return (claimant: tokenOf(ScopeService.guestScope), final_: false);
  }

  /// Production resolver: reads/persists in `app_meta`. Null = hidden (also
  /// when `app_meta` is unreadable: fail closed, nothing is written).
  static String? resolve({
    required String currentScope,
    required String metaKey,
    required String Function(String scope) tokenOf,
  }) {
    final meta = HiveService.readAppMeta();
    if (meta == null) return null;
    final decision = decide(
      meta: meta,
      currentScope: currentScope,
      metaKey: metaKey,
      tokenOf: tokenOf,
    );
    if (decision.final_) {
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

  /// YENI-80a, account deletion (`HiveService.clearScopeData`): deletes the
  /// unscoped legacy memory facts (key == row id) when the rule names [scope]
  /// their owner; rows nobody owns and another owner's rows stay. Runs before
  /// the scope's `app_meta` slice is removed, so the rule still sees the scope.
  static Future<int> wipeMemoryFacts(String scope) async {
    final owner = resolve(
      currentScope: scope,
      metaKey: GuestDataClaim.memoryLegacyMetaKey,
      tokenOf: (s) => s,
    );
    if (owner != scope) return 0;
    return PersonalBoxes.deleteLegacyRows('ai_memory_facts');
  }
}
