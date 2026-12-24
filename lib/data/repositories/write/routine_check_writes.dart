/// L2-156 — a routine's day log written for a source row (a Loop habit
/// check) behind the write gate, under the caller's idempotency key: the log
/// and its journal row in one transaction, a repeated key writes nothing
/// and answers duplicate. The log only goes to a routine of the owner taken
/// at the write (as `RoutineWrites.createLog`).
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Refused: no gate is bound.
const kRoutineCheckNoGate = 'no_gate';

/// Refused: the routine (or the log to change) is not the owner's.
const kRoutineCheckNotOwned = 'not_owned';

class RoutineCheckWrites {
  RoutineCheckWrites(this._db);
  final AppDatabase _db;

  /// A create inserts log [logId] of [routineId]; an update changes the log
  /// [logId] (it must be of a routine of [owner]).
  Future<WriteResult> write({
    required OwnerAtWrite owner,
    required String idempotencyKey,
    required WriteOp op,
    required String logId,
    required String routineId,
    required String day,
    required bool skipped,
    required String note,
    required DateTime occurredAt,
    WriteSource source = WriteSource.import,
    DateTime Function()? clock,
  }) async {
    final gate = JournaledWriters.current;
    if (gate == null) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kRoutineCheckNoGate,
      );
    }
    final now = (clock ?? DateTime.now)().toUtc();
    const refused = WriteResult(
      status: WriteStatus.rejected,
      error: kRoutineCheckNotOwned,
    );
    var notOwned = false;
    Never notMine() {
      notOwned = true;
      throw const NotOwnedRecord();
    }

    try {
      final r = await gate.run(
        TxWrite(
          kind: Kinds042.routineLog,
          op: op,
          recordId: logId,
          ownerRef: owner.ownerRef,
          source: source,
          occurredAt: occurredAt.toUtc().millisecondsSinceEpoch,
          idempotencyKey: idempotencyKey,
        ),
        () async {
          final parent =
              await (selectOf(_db, owner, _db.routines)
                    ..where(
                      (r) =>
                          r.id.equals(routineId) &
                          r.deletedAt.isNull() &
                          owner.owns(_db.routines),
                    )
                    ..limit(1))
                  .getSingleOrNull();
          if (parent == null) notMine();
          if (op == WriteOp.create) {
            // A plain insert: an id that exists is never replaced.
            await _db
                .into(_db.routineLogs)
                .insert(
                  RoutineLogsCompanion.insert(
                    id: logId,
                    routineId: routineId,
                    date: day,
                    completed: !skipped,
                    skipped: Value(skipped),
                    note: Value(note.isEmpty ? null : note),
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
            return;
          }
          final n =
              await (_db.update(_db.routineLogs)..where(
                    (l) => l.id.equals(logId) & l.routineId.equals(routineId),
                  ))
                  .write(
                    RoutineLogsCompanion(
                      completed: Value(!skipped),
                      skipped: Value(skipped),
                      note: Value(note.isEmpty ? null : note),
                      updatedAt: Value(now),
                    ),
                  );
          if (n != 1) notMine();
        },
      );
      // The gate rolls the transaction back and answers failed: refused.
      return notOwned ? refused : r;
    } on NotOwnedRecord {
      return refused;
    }
  }

  /// The day logs of [owner]'s routines on [day] (not deleted).
  Future<List<RoutineLogData>> logsOn(OwnerAtWrite owner, String day) =>
      (selectOf(_db, owner, _db.routineLogs)..where(
            (l) =>
                l.date.equals(day) &
                l.deletedAt.isNull() &
                owner.owns(_db.routineLogs),
          ))
          .get();
}
