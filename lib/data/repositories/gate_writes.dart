/// L2-039 — the shared entry of writers that do not write the main database
/// (contract `requests/L2-038.md` section 5).
///
/// - [GateWrites.hive]: one Hive record through the journaled plan (journal
///   `intent` with the sealed prior value, the step, then `applied`; Recovery
///   finishes or rolls back a cut). The owner comes from the scope of the
///   target. Same flow as the tracker writers.
/// - [GateWrites.steps]: several steps of one owner into one store (brain)
///   under one journal row.
///
/// Without an executor (no gate bound) a caller writes the old way.
library;

import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class GateWrites {
  /// Writes one Hive record of [scope] through the gate; [direct] is the old
  /// way, used by the gate only where the plan says so. Throws when the plan
  /// is refused or the write failed (nothing is left half written).
  ///
  /// W1 (L2-039): [idempotencyKey] makes a repeated call (double tap, retry)
  /// write once: the second answers `applied` + `duplicate` with the same
  /// `journalId`. Null: a new key per call (old callers). The `journalId` of
  /// an applied result undoes the write through
  /// `JournaledWriters.current!.undo(journalId, ownerRef:)`, owner
  /// `ownerRefForScope(scope)`. A result without `journalId` was written the
  /// old way and has nothing to undo. A key used before for another record
  /// or owner throws and writes nothing.
  static Future<WriteResult> hive(
    StoreExecutor ex, {
    required String box,
    required String kind,
    required String label,
    required String scope,
    required String id,
    required Map<String, dynamic> stored,
    required WriteOp op,
    required int? occurredAt,
    required Future<void> Function() direct,
    Map<String, dynamic> Function()? freshStored,
    WriteSource source = WriteSource.ui,
    String? idempotencyKey,
  }) => TrackerEntryGateWriter.commitRecordResult(
    ex,
    idempotencyKey: idempotencyKey,
    box: box,
    kind: kind,
    label: label,
    scope: scope,
    id: id,
    stored: stored,
    op: op,
    occurredAt: occurredAt,
    direct: direct,
    freshStored: freshStored,
    source: source,
  );

  /// Plans and commits [r] (see [WriteGate.planSteps]). A refused plan is
  /// `rejected` with the violations in `error`; nothing is written.
  static Future<WriteResult> steps(
    StepsWriteRequest r,
    StoreExecutor ex, {
    DateTime Function()? clock,
  }) async {
    final now = (clock ?? DateTime.now)().millisecondsSinceEpoch;
    final res = WriteGate.planSteps(r, WriteContext(nowMs: now));
    final plan = res.plan;
    if (plan == null) {
      return WriteResult(
        status: WriteStatus.rejected,
        journalId: WriteGate.journalIdFor(r.idempotencyKey),
        error: res.violations.map((v) => v.name).join(','),
      );
    }
    return WriteGate.commit(plan, ex);
  }
}
