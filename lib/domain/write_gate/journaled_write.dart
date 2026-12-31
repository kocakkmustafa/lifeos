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

/// Key of the owner in a state read by [TxFamily.read] (the name Drift's
/// `toJson` gives an `owner_ref` column).
const kTxOwnerField = 'ownerRef';

/// Owner named in [state], or null when the state carries none (absent
/// record, or a kind without an owner column of its own).
String? txOwnerOf(Map<String, Object?>? state) {
  final v = state?[kTxOwnerField];
  return v is String ? v : null;
}

/// What a writer family gives the gate for one kind. Registered once at start.
abstract interface class TxFamily {
  String get kind;

  /// State of the record now as plain JSON (null = absent). Called inside the
  /// transaction, before and after the writer's change.
  ///
  /// A kind with an owner column puts the owner key under [kTxOwnerField]
  /// (`'guest'`, `'acct:<scope>'`, or `''` for a row without a named owner).
  /// The gate refuses a write whose record names another owner before or
  /// after the change, and an undo whose record names another owner now.
  /// A row of `''` is not checked by the gate: whether such a row belongs to
  /// the writer is the family's rule (`OwnedRows`), checked in its `apply`.
  Future<Map<String, Object?>?> read(String recordId);

  /// Puts [state] back (null = remove the record). Used by undo only, inside
  /// the transaction.
  Future<void> restore(String recordId, Map<String, Object?>? state);
}

/// A family whose record is found by its owner AND its id: two owners of one
/// phone may hold the same id, and which store holds the record can depend on
/// the owner (L2-229). The gate calls these two instead of [read] and
/// [restore] and names the owner of the write or of the undone journal row.
abstract interface class OwnedTxFamily implements TxFamily {
  /// Like [TxFamily.read], for [ownerRef]'s record only.
  Future<Map<String, Object?>?> readOf(String ownerRef, String recordId);

  /// Like [TxFamily.restore], for [ownerRef]'s record only.
  Future<void> restoreOf(
    String ownerRef,
    String recordId,
    Map<String, Object?>? state,
  );
}

enum UndoStatus {
  /// The prior state is back; a new journal row records the undo.
  undone,

  /// This journal row was undone before; nothing changed.
  duplicate,

  /// The journal row belongs to another owner, or to nobody (`''`), or the
  /// record names another owner now; nothing changed.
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
  /// `rejected` (empty owner, unknown kind, key reused for another record or
  /// owner, a record that names another owner before or after the change);
  /// `failed` when the transaction was rolled back (nothing written).
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply);

  /// Undoes one journal row of [ownerRef] (see [UndoStatus]).
  Future<UndoResult> undo(String journalId, {required String ownerRef});
}

/// Holder bound at start (`startWriteGateRuntime`). Null: write the old way.
abstract final class JournaledWriters {
  static JournaledWriter? current;
}
