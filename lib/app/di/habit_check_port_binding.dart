/// L2-156 — the habit check of a source (a Loop day) as the day log of the
/// routine the person matched it to, in the routine tables the routine
/// screens read, through the gate (L2-042 family `routine_log`) under the
/// item's key. Bound by [bindHabitCheckPort] at start; the strip that uses
/// it stays off (`kSourceStrip`).
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/saved_row_change.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_check_writes.dart';
import 'package:lifeos/data/repositories/write/routine_story_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class GateHabitCheckPort implements HabitCheckPort, HabitCheckEditor {
  GateHabitCheckPort(AppDatabase db, {OwnerAtWrite Function()? owner})
    : _writes = RoutineCheckWrites(db),
      _logs = RoutineStoryWrites(db),
      _owner = owner ?? OwnerAtWrite.now;

  final RoutineCheckWrites _writes;
  final OwnerAtWrite Function() _owner;

  /// The same day logs, changed and deleted by their id.
  final RoutineStoryWrites _logs;

  @override
  Future<HabitCheckProposal?> saved(String ownerRef, String logId) async {
    final owner = _owner();
    if (owner.ownerRef != ownerRef) return null;
    final s = await _logs.standingLog(owner, logId);
    if (s == null) return null;
    final (log, routine) = s;
    return HabitCheckProposal.saved(
      recordId: logId,
      routineId: routine.id,
      habit: routine.name,
      day: log.date,
      skipped: !log.completed,
      open: !log.completed && !log.skipped,
    );
  }

  @override
  Future<WriteResult> amend(
    KindWriteContext c, {
    required String day,
    required bool skipped,
  }) => _change(
    c,
    (w) => _logs.amendLog(
      w,
      logId: c.recordId,
      day: day,
      skipped: skipped,
      now: DateTime.now().toUtc(),
    ),
  );

  @override
  Future<WriteResult> remove(KindWriteContext c) => _change(
    c,
    (w) => _logs.removeLog(w, logId: c.recordId, now: DateTime.now().toUtc()),
  );

  Future<WriteResult> _change(
    KindWriteContext c,
    Future<WriteResult> Function(RoutineStoryWrite w) run,
  ) async {
    final owner = _owner();
    if (owner.ownerRef != c.ownerRef) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kHabitForeignOwner,
      );
    }
    return savedRowRefusal(
      await run(
        RoutineStoryWrite(
          gate: c.gate,
          owner: owner,
          key: c.key,
          storyRecordId: c.recordId,
          source: c.source,
          occurredAt: c.occurredAt,
        ),
      ),
    );
  }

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
