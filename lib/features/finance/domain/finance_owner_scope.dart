import 'package:flutter/foundation.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';

/// Owner references persisted on finance records (A/1 decision, 2026-10-20).
///
/// Every finance row written from schema v22 on carries the owner of the
/// account or device-guest area that wrote it. Rows written before carry no
/// owner: they are the locked, unclaimed device archive. They are preserved
/// byte-for-byte, never shown, summed, exported per account or attributed to
/// the first, current or last account or to the guest area.
abstract final class FinanceOwnerRefs {
  /// SQL `owner_ref` of a legacy row. Hive legacy rows simply lack the
  /// envelope key; both mean "unclaimed".
  static const unclaimed = '';

  /// The single device-local guest area.
  static const guest = 'guest';

  static String forScope(String scope) =>
      scope == ScopeService.guestScope ? guest : 'acct:$scope';
}

/// Owner envelope stored next to the business fields of a finance Hive row,
/// written in the same `put`. Business payload serialization is a whitelist
/// (`toJson`), so the envelope never reaches DTOs, Drift or exports.
abstract final class FinanceOwnerEnvelope {
  static const key = '_financeOwnerV1';

  static bool owns(Map<dynamic, dynamic> row, String ownerRef) =>
      ownerRef.isNotEmpty && row[key] == ownerRef;

  static Map<dynamic, dynamic> stamp(
    Map<dynamic, dynamic> row,
    String ownerRef,
  ) => Map<dynamic, dynamic>.from(row)..[key] = ownerRef;

  /// Physical key of an owner-qualified singleton (snapshot day, preference).
  /// Legacy day-only/plain keys never match it, so there is no fallback.
  static String qualifiedKey(String ownerRef, String key) => 'o:$ownerRef|$key';
}

/// Production resolution for [FinanceOwnerGuard].
///
/// Receipts: the schema-v22 owner columns are created by the Drift migration,
/// which runs before any statement on the database can execute, and Hive needs
/// no rewrite (an absent envelope already means unclaimed). So once this code
/// runs, both stores are at the owner format. No legacy row is rewritten.
final class ScopeFinanceOwnerResolution
    implements FinanceOwnerResolutionSource {
  const ScopeFinanceOwnerResolution();

  static const migrationId = 'finance-owner-v22';

  @override
  Object? currentResolution() {
    final scope = ScopeService.currentScope();
    Map<String, Object?> receipt(String store) => {
      'version': 1,
      'store': store,
      'phase': 'complete',
      'migrationId': migrationId,
      'mapRevision': 1,
    };
    return {
      'version': 1,
      'scope': scope,
      'kind': scope == ScopeService.guestScope ? 'guest' : 'account',
      'ownerRef': FinanceOwnerRefs.forScope(scope),
      'readinessRevision': 1,
      'sqlReceipt': receipt('sql'),
      'hiveReceipt': receipt('hive'),
    };
  }
}

/// One captured finance owner lifetime. Capture BEFORE the first await of an
/// operation; call [check] after every await and before publishing a result.
/// An account change (including A -> B -> A) or a wipe revokes it.
final class FinanceOwner {
  FinanceOwner._(this._guard);

  final FinanceOwnerGuard _guard;

  @visibleForTesting
  static FinanceOwnerResolutionSource source =
      const ScopeFinanceOwnerResolution();

  /// Throws [FinanceOwnerNotReady] or [BackupOperationCancelled].
  static FinanceOwner capture() =>
      FinanceOwner._(FinanceOwnerGuard.capture(source));

  /// Readers that degrade to an empty state use this; writers use [capture].
  static FinanceOwner? tryCapture() {
    try {
      return capture();
    } on FinanceOwnerNotReady {
      return null;
    } on BackupOperationCancelled {
      return null;
    }
  }

  /// Revalidates, then returns the owner reference for storage predicates.
  String get ref => _guard.ownerRef;

  bool get isCurrent {
    try {
      _guard.checkCurrent();
      return true;
    } on Object {
      return false;
    }
  }

  void check() => _guard.checkCurrent();
}
