/// Decides whether a write or an undo may happen (LIFE-206). Pure: no storage,
/// clock or network.
///
/// The caller reads the journal and the row under the record lock, passes what
/// it saw, and carries out only the answer. Row, journal and, for an undo, the
/// `undone` mark of the target are stored in one transaction; without an answer
/// the same request is asked again under the same operation id. A repeat, a
/// timeout and a change in between then end in the same safe result.
///
/// What the caller must guarantee, because it cannot be seen here:
/// - Every stored change raises the version, also a rollback, a restored
///   backup, an import and sync. No older version number is written back.
/// - A deleted record keeps its row with the deletion mark and its version.
///   Only permanent deletion removes it; that id stays known as used, and no
///   request for it, not even a repeated one, is asked here again.
/// - An unfinished operation is recovered before any other write to its record.
///
/// Rust twin: `rust/crate/src/write_rules.rs` (bridge: `writeDecide`,
/// `undoDecide`). Both pass `test/fixtures/write_rules/vectors.json`. Not yet
/// used by [WriteGate.commit]; that follows with the single store.
library;

import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart' show WriteGate;
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The previous value is kept for an undo at most this long.
const int kUndoLimitMs = 30 * 24 * 60 * 60 * 1000;

const int _maxInt = 0x7fffffffffffffff;

/// A write request. No field changes when it is repeated.
class WriteAsk {
  final String operationId;

  /// Digest of the content; other content under the same id is not written.
  /// Must not start with `undo:`.
  final String contentKey;
  final WriteOp op;
  final String recordId;
  final String owner;
  final int session;

  /// The version the user saw: required to update and delete, absent to create.
  final int? expectedRevision;

  const WriteAsk({
    required this.operationId,
    required this.contentKey,
    required this.op,
    required this.recordId,
    required this.owner,
    required this.session,
    this.expectedRevision,
  });
}

/// An undo request with its own operation id. Its `contentKey` in the journal
/// is [undoContentKey].
class UndoAsk {
  final String operationId;
  final String targetOperationId;
  final String owner;
  final int session;

  const UndoAsk({
    required this.operationId,
    required this.targetOperationId,
    required this.owner,
    required this.session,
  });
}

/// The account and session version that are open now.
class ActiveSession {
  final String owner;
  final int session;

  const ActiveSession({required this.owner, required this.session});
}

/// An operation in the journal.
class OperationFact {
  final String owner;
  final String recordId;
  final WriteOp op;
  final String contentKey;
  final JournalStatus status;

  /// The version it produced (a delete uses up a version too).
  final int revision;
  final int finishedAtMs;

  /// The previous value is still there: not expired, not permanently erased.
  final bool hasPrevious;
  final bool undone;

  const OperationFact({
    required this.owner,
    required this.recordId,
    required this.op,
    required this.contentKey,
    required this.status,
    required this.revision,
    required this.finishedAtMs,
    required this.hasPrevious,
    required this.undone,
  });
}

/// The stored row; [deleted] means it carries a deletion mark.
class RowFact {
  final String owner;
  final int revision;
  final bool deleted;

  const RowFact({
    required this.owner,
    required this.revision,
    this.deleted = false,
  });
}

/// What a read returned: nothing readable, no entry, or an entry.
class Lookup<T extends Object> {
  final bool readable;
  final T? found;

  const Lookup.unreadable() : readable = false, found = null;
  const Lookup.absent() : readable = true, found = null;
  const Lookup.found(T this.found) : readable = true;
}

enum WriteVerdict {
  /// Carry out `action`. The only answer that writes.
  apply,

  /// It already happened: show the first result, write nothing.
  done,

  /// Unknown: do not say "saved"; ask again with the same request.
  retry,

  /// An operation was left half done: finish it first, then ask again.
  recover,

  /// The record changed: ask the user, write nothing.
  conflict,

  /// This request never writes.
  refused,
}

enum WriteAction {
  nothing,
  put,
  remove,

  /// Write the previous value back under the new version.
  restore,
}

enum WriteReason {
  ok,
  alreadyApplied,
  alreadyGone,
  alreadyUndone,
  operationUnreadable,
  recordUnreadable,
  unfinishedOperation,
  recordExists,
  recordMissing,
  revisionChanged,
  invalidRequest,
  otherOwner,
  otherSession,

  /// The operation id was used for another request.
  operationReused,

  /// The operation ended without a write; a new operation id is needed.
  operationEnded,
  nothingToUndo,
  undoExpired,
}

class WriteDecision {
  final WriteVerdict verdict;
  final WriteAction action;

  /// `apply`: the version to write. `done` with `alreadyApplied`: the version
  /// of the first result. `conflict`: the stored version, if there is a row.
  final int? revision;
  final WriteReason reason;

  const WriteDecision(
    this.verdict,
    this.reason, {
    this.action = WriteAction.nothing,
    this.revision,
  });
}

WriteDecision _refused(WriteReason reason) =>
    WriteDecision(WriteVerdict.refused, reason);

WriteDecision _retry(WriteReason reason) =>
    WriteDecision(WriteVerdict.retry, reason);

WriteDecision _conflict(WriteReason reason, RowFact? row) =>
    WriteDecision(WriteVerdict.conflict, reason, revision: row?.revision);

/// Applies with the version after [after]; without a next one it is invalid.
WriteDecision _apply(WriteAction action, int after) => after == _maxInt
    ? _refused(WriteReason.invalidRequest)
    : WriteDecision(
        WriteVerdict.apply,
        WriteReason.ok,
        action: action,
        revision: after + 1,
      );

bool _blank(String s) => s.trim().isEmpty;

/// The answer when this operation id was used before.
WriteDecision _earlier(OperationFact found, {required bool sameRequest}) {
  if (!sameRequest) return _refused(WriteReason.operationReused);
  return switch (found.status) {
    JournalStatus.applied => WriteDecision(
      WriteVerdict.done,
      WriteReason.alreadyApplied,
      revision: found.revision,
    ),
    JournalStatus.intent || JournalStatus.compensating => const WriteDecision(
      WriteVerdict.recover,
      WriteReason.unfinishedOperation,
    ),
    JournalStatus.rolledBack ||
    JournalStatus.failed => _refused(WriteReason.operationEnded),
  };
}

/// [operation]: the journal entry of `ask.operationId`. [row]: the row of
/// `ask.recordId`.
WriteDecision decideWrite(
  WriteAsk ask, {
  required ActiveSession active,
  required Lookup<OperationFact> operation,
  required Lookup<RowFact> row,
}) {
  final expected = ask.expectedRevision;
  final revisionOk = ask.op == WriteOp.create
      ? expected == null
      : expected != null && expected >= 1;
  if (!revisionOk ||
      ask.contentKey.startsWith(_undoPrefix) ||
      _blank(ask.operationId) ||
      _blank(ask.contentKey) ||
      _blank(ask.recordId) ||
      _blank(ask.owner)) {
    return _refused(WriteReason.invalidRequest);
  }
  if (ask.owner != active.owner) return _refused(WriteReason.otherOwner);
  if (!operation.readable) return _retry(WriteReason.operationUnreadable);
  final earlier = operation.found;
  if (earlier != null) {
    return _earlier(
      earlier,
      sameRequest:
          earlier.owner == ask.owner &&
          earlier.recordId == ask.recordId &&
          earlier.op == ask.op &&
          earlier.contentKey == ask.contentKey,
    );
  }
  // The result of a finished operation is told after a new sign-in too; a new
  // write never happens for an old session.
  if (ask.session != active.session) return _refused(WriteReason.otherSession);
  if (!row.readable) return _retry(WriteReason.recordUnreadable);
  final stored = row.found;
  if (stored != null && stored.owner != ask.owner) {
    return _refused(WriteReason.otherOwner);
  }
  if (ask.op == WriteOp.create) {
    return stored == null
        ? _apply(WriteAction.put, 0)
        : _conflict(WriteReason.recordExists, stored);
  }
  if (stored == null || stored.deleted) {
    return ask.op == WriteOp.delete
        ? const WriteDecision(WriteVerdict.done, WriteReason.alreadyGone)
        : _conflict(WriteReason.recordMissing, stored);
  }
  if (stored.revision != expected) {
    return _conflict(WriteReason.revisionChanged, stored);
  }
  return _apply(
    ask.op == WriteOp.delete ? WriteAction.remove : WriteAction.put,
    stored.revision,
  );
}

const String _undoPrefix = 'undo:';

/// The `contentKey` of an undo in the journal.
String undoContentKey(String targetOperationId) =>
    '$_undoPrefix$targetOperationId';

/// [operation]: the journal entry of `ask.operationId`; [target]: the one of
/// `ask.targetOperationId`. [row]: the row of the target's record.
WriteDecision decideUndo(
  UndoAsk ask, {
  required ActiveSession active,
  required Lookup<OperationFact> operation,
  required Lookup<OperationFact> target,
  required Lookup<RowFact> row,
  required int nowMs,
}) {
  if (_blank(ask.operationId) ||
      _blank(ask.targetOperationId) ||
      _blank(ask.owner) ||
      ask.operationId == ask.targetOperationId) {
    return _refused(WriteReason.invalidRequest);
  }
  if (ask.owner != active.owner) return _refused(WriteReason.otherOwner);
  if (!operation.readable) return _retry(WriteReason.operationUnreadable);
  final earlier = operation.found;
  if (earlier != null) {
    return _earlier(
      earlier,
      sameRequest:
          earlier.owner == ask.owner &&
          earlier.contentKey == undoContentKey(ask.targetOperationId),
    );
  }
  if (ask.session != active.session) return _refused(WriteReason.otherSession);
  if (!target.readable) return _retry(WriteReason.operationUnreadable);
  final done = target.found;
  if (done == null) return _refused(WriteReason.nothingToUndo);
  if (done.owner != ask.owner) return _refused(WriteReason.otherOwner);
  // An undo is not undone: the first operation would count again while its
  // `undone` mark stayed.
  if (done.contentKey.startsWith(_undoPrefix)) {
    return _refused(WriteReason.nothingToUndo);
  }
  switch (done.status) {
    case JournalStatus.applied:
      break;
    case JournalStatus.intent || JournalStatus.compensating:
      return const WriteDecision(
        WriteVerdict.recover,
        WriteReason.unfinishedOperation,
      );
    case JournalStatus.rolledBack || JournalStatus.failed:
      return _refused(WriteReason.nothingToUndo);
  }
  if (done.undone) {
    return const WriteDecision(WriteVerdict.done, WriteReason.alreadyUndone);
  }
  // The clock may have been set back, but by no more than the limit.
  if (done.finishedAtMs < nowMs - kUndoLimitMs ||
      done.finishedAtMs > nowMs + kUndoLimitMs ||
      (done.op != WriteOp.create && !done.hasPrevious)) {
    return _refused(WriteReason.undoExpired);
  }
  if (!row.readable) return _retry(WriteReason.recordUnreadable);
  final stored = row.found;
  if (stored != null && stored.owner != ask.owner) {
    return _refused(WriteReason.otherOwner);
  }
  final live = stored != null && !stored.deleted;
  if (done.op == WriteOp.create && !live) {
    return const WriteDecision(WriteVerdict.done, WriteReason.alreadyGone);
  }
  // Without even a deletion mark it was erased for good and stays away.
  if (stored == null || (done.op == WriteOp.update && !live)) {
    return _conflict(WriteReason.recordMissing, stored);
  }
  if (done.op == WriteOp.delete && live) {
    return _conflict(WriteReason.recordExists, stored);
  }
  if (stored.revision != done.revision) {
    return _conflict(WriteReason.revisionChanged, stored);
  }
  return _apply(
    done.op == WriteOp.create ? WriteAction.remove : WriteAction.restore,
    done.revision,
  );
}
