/// L2-039 — one gate write into the main database inside ONE transaction.
///
/// Pure Dart (no Drift/Hive import). The data layer implements
/// [JournaledWriter]; writer families describe their kinds with [TxFamily].
/// Contract: `requests/L2-038.md` sections 2, 4 and 5.
///
/// In one transaction, in this order: the writer's own changes, the journal
/// row (`applied`, owner, sealed prior and written state) and, when
/// [TxWrite.enqueueSync] is set, the outbox entry. A cut at any point leaves
/// all of it or none of it.
library;

import 'package:lifeos/domain/write_gate/write_types.dart';

/// One gate write into the main database.
class TxWrite {
  const TxWrite({
    required this.kind,
    required this.op,
    required this.recordId,
    required this.ownerRef,
    required this.source,
    this.origin = WriteOrigin.confirmed,
    required this.occurredAt,
    required this.idempotencyKey,
    this.enqueueSync = false,
  });

  /// Family kind registered by a [TxFamily] (e.g. 'routine').
  final String kind;
  final WriteOp op;

  /// Unique over all kinds: the uuid of the row, or `'<table>:<pk>'` for a
  /// table with an integer key.
  final String recordId;

  /// Owner key (`'guest'` or `'acct:<scope>'`), taken once by the writer.
  /// Never empty.
  final String ownerRef;
  final WriteSource source;
  final WriteOrigin origin;

  /// UTC epoch ms of the event.
  final int occurredAt;
  final String idempotencyKey;

  /// Adds an entry to the outbox of the new store in the same transaction.
  final bool enqueueSync;
}

/// What a writer family gives the gate for one kind. Registered once at start.
abstract interface class TxFamily {
  String get kind;

  /// State of the record now as plain JSON (null = absent). Called inside the
  /// transaction, before and after the writer's change.
  Future<Map<String, Object?>?> read(String recordId);

  /// Puts [state] back (null = remove the record). Used by undo only, inside
  /// the transaction.
  Future<void> restore(String recordId, Map<String, Object?>? state);
}

enum UndoStatus {
  /// The prior state is back; a new journal row records the undo.
  undone,

  /// This journal row was undone before; nothing changed.
  duplicate,

  /// The row belongs to another owner, or to nobody (`''`); nothing changed.
  foreignOwner,

  /// The prior value is gone (30 days or permanent erasure); nothing changed.
  expired,

  /// Someone wrote the record after this write; nothing changed.
  interfered,

  /// No such journal row, or its kind has no registered family.
  unknown,

  /// Storage error; nothing changed (the transaction was rolled back).
  failed,
}

class UndoResult {
  const UndoResult(this.status, {this.journalId});

  final UndoStatus status;

  /// Journal row of the undo itself (on [UndoStatus.undone] and
  /// [UndoStatus.duplicate]).
  final String? journalId;

  bool get ok => status == UndoStatus.undone;
}

/// The gate seen by writers of the main database.
abstract interface class JournaledWriter {
  /// Runs [apply] inside one transaction with the journal row. [apply] does
  /// the Drift writes of the family through the same database. Statuses:
  /// `applied`; `applied` + `duplicate` for a repeated idempotency key;
  /// `rejected` (empty owner, unknown kind, key reused for another record);
  /// `failed` when the transaction was rolled back (nothing written).
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply);

  /// Undoes one journal row of [ownerRef] (see [UndoStatus]).
  Future<UndoResult> undo(String journalId, {required String ownerRef});
}

/// Holder bound at start (`startWriteGateRuntime`). Null: write the old way.
abstract final class JournaledWriters {
  static JournaledWriter? current;
}
