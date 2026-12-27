/// L2-042 — one write of the routine, education or asset family through the
/// gate of the main database (contract `requests/L2-038.md` sections 0, 1,
/// 4 and 5).
///
/// The owner is taken ONCE, when the write starts ([OwnerAtWrite.now]); the
/// row's owner column, the owner conditions of every read and change inside
/// the write and the journal row all use that one value, also when the
/// account changes while the write runs.
///
/// With a bound gate the change and its journal row (owner, kind, operation,
/// sealed prior and written value) run in ONE SQLite transaction: a cut
/// leaves all of it or none of it. Without a gate (tests, very early start,
/// failed bind) the change runs exactly as before, in its own transaction.
/// Side effects (callbacks, events, provider refreshes) belong AFTER the call.
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The gate refused or could not finish a write; nothing of it was stored.
final class GateWriteFailed implements Exception {
  const GateWriteFailed(this.status, this.reason);
  final WriteStatus status;
  final String? reason;
  @override
  String toString() => 'Write not stored (${status.name})';
}

/// The record is missing or belongs to someone else: nothing was written and
/// no journal row exists.
final class NotOwnedRecord implements Exception {
  const NotOwnedRecord();
  @override
  String toString() => 'Not a record of the person using the app';
}

/// Reason the gate gives when the record names another owner
/// (`JournaledTransaction.run`); kept equal by a test of the family.
const kGateForeignOwnerReason = 'kayıt başka sahipte';

/// The owner of one write, taken once.
final class OwnerAtWrite {
  OwnerAtWrite(this.scope)
    : ownerRef = FinanceOwnerRefs.forScope(scope),
      rowOwner = scope == ScopeService.guestScope && OwnedBox.ownsBare(scope)
          ? FinanceOwnerRefs.unclaimed
          : FinanceOwnerRefs.forScope(scope);

  /// The owner of the session now.
  factory OwnerAtWrite.now() => OwnerAtWrite(ScopeService.currentScope());

  final String scope;

  /// Owner key of the journal row (`'guest'` or `'acct:<scope>'`), never ''.
  final String ownerRef;

  /// Value of the `owner_ref` column of a row created now (same rule as
  /// `OwnedRows.forWrite`, with the scope taken once).
  final String rowOwner;

  /// Rows of [table] that belong to this owner (for a child table: whose
  /// parent does).
  Expression<bool> owns(TableInfo<Table, dynamic> table) =>
      CustomExpression<bool>(OwnedRows.condition(table.actualTableName, scope));
}

const _uuid = Uuid();

/// Runs [body] (Drift writes of ONE record of the family) behind the gate.
/// An error thrown by [body] reaches the caller unchanged, after the
/// transaction was rolled back. A repeated [idempotencyKey] runs nothing and
/// returns null. [onJournal] gets the id of the journal row an undo needs.
Future<T?> ownedGateWrite<T>(
  AppDatabase db, {
  required String kind,
  required WriteOp op,
  required String recordId,
  required OwnerAtWrite owner,
  required Future<T> Function() body,
  WriteSource source = WriteSource.ui,
  String? idempotencyKey,
  DateTime? occurredAt,
  void Function(String journalId)? onJournal,
}) async {
  final gate = JournaledWriters.current;
  if (gate == null) return db.transaction(body);
  T? out;
  Object? error;
  StackTrace? stack;
  final result = await gate.run(
    TxWrite(
      kind: kind,
      op: op,
      recordId: recordId,
      ownerRef: owner.ownerRef,
      source: source,
      occurredAt: (occurredAt ?? DateTime.now()).toUtc().millisecondsSinceEpoch,
      idempotencyKey: idempotencyKey ?? 'w042-${_uuid.v4()}',
    ),
    () async {
      try {
        out = await body();
      } catch (e, s) {
        error = e;
        stack = s;
        rethrow;
      }
    },
  );
  final thrown = error;
  if (thrown != null) Error.throwWithStackTrace(thrown, stack!);
  if (!result.ok) {
    // The gate itself refused a record that names another owner before or
    // after the change: the same answer as the writer's own owner check.
    if (result.status == WriteStatus.rejected &&
        result.error == kGateForeignOwnerReason) {
      throw const NotOwnedRecord();
    }
    throw GateWriteFailed(result.status, result.error);
  }
  if (result.journalId case final String id) onJournal?.call(id);
  // A duplicate key ran nothing now; the first run stored the same change.
  return result.duplicate ? null : out;
}

/// True when [write] ran; false when it met a missing or foreign record
/// ([NotOwnedRecord]: nothing was written, no journal row).
Future<bool> ownedOnly(Future<void> write) async {
  try {
    await write;
    return true;
  } on NotOwnedRecord {
    return false;
  }
}

/// The rows of [table] that belong to [owner] (taken once). Every read and
/// change of an owned table inside a writer of the family starts here, so
/// none of them can miss the owner condition (`owned_rows_test`).
SimpleSelectStatement<T, D> selectOf<T extends Table, D>(
  AppDatabase db,
  OwnerAtWrite owner,
  TableInfo<T, D> table,
) => db.select(table)..where((_) => owner.owns(table));

/// Like [selectOf], for changes.
UpdateStatement<T, D> updateOf<T extends Table, D>(
  AppDatabase db,
  OwnerAtWrite owner,
  TableInfo<T, D> table,
) => db.update(table)..where((_) => owner.owns(table));
