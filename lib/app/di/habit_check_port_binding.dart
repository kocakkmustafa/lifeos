/// L2-156 — the habit check of a source (a Loop day) as the day log of the
/// routine the person matched it to, in the routine tables the routine
/// screens read, through the gate (L2-042 family `routine_log`) under the
/// item's key. Bound by [bindHabitCheckPort] at start; the strip that uses
/// it stays off (`kSourceStrip`).
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_check_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class GateHabitCheckPort implements HabitCheckPort {
  GateHabitCheckPort(AppDatabase db, {OwnerAtWrite Function()? owner})
    : _writes = RoutineCheckWrites(db),
      _owner = owner ?? OwnerAtWrite.now;

  final RoutineCheckWrites _writes;
  final OwnerAtWrite Function() _owner;

  @override
  Future<WriteResult> writeCheck(
    KindWriteContext c, {
    required String routineId,
    required String day,
    required bool skipped,
    String note = '',
  }) async {
    final owner = _owner();
    if (owner.ownerRef != c.ownerRef) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kHabitForeignOwner,
      );
    }
    final r = await _writes.write(
      owner: owner,
      idempotencyKey: c.key,
      op: c.op,
      logId: c.op == WriteOp.update ? (c.replaces ?? '') : c.recordId,
      routineId: routineId,
      day: day,
      skipped: skipped,
      note: note,
      occurredAt: c.occurredAt,
      source: c.source,
    );
    if (r.status != WriteStatus.rejected) return r;
    return switch (r.error) {
      kRoutineCheckNoGate => const WriteResult(
        status: WriteStatus.rejected,
        error: kHabitNoGate,
      ),
      kRoutineCheckNotOwned => const WriteResult(
        status: WriteStatus.rejected,
        error: kHabitNoRoutine,
      ),
      _ => r,
    };
  }

  @override
  Future<List<SavedCheck>> checksOn(String ownerRef, String day) async {
    final owner = _owner();
    if (owner.ownerRef != ownerRef) return const [];
    return [
      for (final l in await _writes.logsOn(owner, day))
        SavedCheck(
          logId: l.id,
          routineId: l.routineId,
          day: l.date,
          completed: l.completed,
          skipped: l.skipped,
        ),
    ];
  }
}

/// Binds the port over [db]; the habit check kind then reads and writes.
void bindHabitCheckPort(AppDatabase db) {
  HabitCheckPorts.current = GateHabitCheckPort(db);
}
