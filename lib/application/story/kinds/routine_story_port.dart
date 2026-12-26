/// L2-082 — the routine kind's port to the routines store (family L2-042).
/// The write itself is [RoutineStoryWrites] (one journaled Drift write
/// through the gate the strip hands over); this port takes the owner once,
/// refuses another owner and reads the numbers with the routines screens'
/// own functions ([RoutineRepository]). It has no notification scheduler: a
/// changed or deleted routine is only named to [GateRoutineStoryPort.follow].
library;

import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/saved_row_change.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_story_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

export 'package:lifeos/data/repositories/write/routine_story_writes.dart'
    show
        kRoutineDone,
        kRoutineExists,
        kRoutineGone,
        routineIdOf,
        routineLogIdOf;

class GateRoutineStoryPort implements RoutineStoryPort, RoutineStoryEditor {
  GateRoutineStoryPort(
    AppDatabase db, {
    String Function()? scope,
    DateTime Function()? clock,
    this.follow,
  }) : _writes = RoutineStoryWrites(db),
       _screens = RoutineRepository(db),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  /// Told the id of a routine the history changed or deleted, after the
  /// write stood: its planned reminder follows the row.
  final Future<void> Function(String routineId)? follow;

  final RoutineStoryWrites _writes;

  /// The routines screens' repository: the numbers are its own.
  final RoutineRepository _screens;
  final String Function() _scope;
  final DateTime Function() _clock;

  /// The owner of the active scope when it is [ownerRef]; else null.
  OwnerAtWrite? _ownerOf(String ownerRef) {
    final o = OwnerAtWrite(_scope());
    return o.ownerRef == ownerRef ? o : null;
  }

  static WriteResult _rejected(String why) =>
      WriteResult(status: WriteStatus.rejected, error: why);

  RoutineStoryWrite _write(KindWriteContext c, OwnerAtWrite owner) =>
      RoutineStoryWrite(
        gate: c.gate,
        owner: owner,
        key: c.key,
        storyRecordId: c.recordId,
        source: c.source,
        occurredAt: c.occurredAt,
      );

  /// A refused write that met a saved record of that day or name: the
  /// answer names that record and carries no journal id of its own (an undo
  /// of this item must never take back the other write).
  static RoutineWriteAnswer _answer(RoutineWriteOutcome o, String why) =>
      o.result.status == WriteStatus.failed &&
          o.result.error == why &&
          o.existing != null
      ? RoutineWriteAnswer(o.result, existing: o.existing)
      : RoutineWriteAnswer(o.result);

  @override
  Future<RoutineWriteAnswer> writeLog(
    KindWriteContext c, {
    required String routineId,
    required String day,
    required RoutineLogState state,
    int? minutes,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) {
      return RoutineWriteAnswer(_rejected(kRoutineForeignOwner));
    }
    if (c.op != WriteOp.create || parseStoryDay(day) == null) {
      return RoutineWriteAnswer(_rejected('asked'));
    }
    final r = await _writes.writeLog(
      _write(c, owner),
      routineId: routineId,
      day: day,
      skipped: state == RoutineLogState.skipped,
      minutes: minutes,
      now: _clock().toUtc(),
    );
    return _answer(r, kRoutineDone);
  }

  @override
  Future<RoutineWriteAnswer> createRoutine(
    KindWriteContext c, {
    required String name,
    required RoutineFrequency frequency,
    List<int> days = const [],
    int? minutes,
    String? time,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) {
      return RoutineWriteAnswer(_rejected(kRoutineForeignOwner));
    }
    if (c.op != WriteOp.create) return RoutineWriteAnswer(_rejected('asked'));
    final r = await _writes.createRoutine(
      _write(c, owner),
      name: name.trim(),
      nameKey: routineNameKey(name),
      keyOf: routineNameKey,
      daily: frequency == RoutineFrequency.daily,
      days: days,
      minutes: minutes,
      time: time,
      now: _clock().toUtc(),
    );
    return _answer(r, kRoutineExists);
  }

  @override
  Future<SavedRoutineLog?> savedLog(String ownerRef, String logId) async {
    final owner = _ownerOf(ownerRef);
    final s = owner == null ? null : await _writes.standingLog(owner, logId);
    return s == null ? null : savedLogOf(s.$1, s.$2);
  }

  /// The history's reading of a log row and its routine.
  static SavedRoutineLog savedLogOf(RoutineLogData log, RoutineData routine) {
    final v = log.value;
    return (
      routineId: log.routineId,
      routine: routine.name,
      state: log.completed
          ? RoutineLogState.done
          : log.skipped
          ? RoutineLogState.skipped
          : null,
      day: log.date,
      minutes: v != null && v > 0 && v == v.roundToDouble() ? v.toInt() : null,
    );
  }

  static const _weekdays = [1, 2, 3, 4, 5];

  @override
  Future<SavedRoutine?> savedRoutine(String ownerRef, String routineId) async {
    final owner = _ownerOf(ownerRef);
    final r = owner == null
        ? null
        : await _writes.standingRoutine(owner, routineId);
    if (r == null) return null;
    final form = RoutineForm.of(r);
    final days = form.days;
    return (
      name: r.name,
      frequency: days == null
          ? null
          : days.isEmpty
          ? RoutineFrequency.daily
          : days.join() == _weekdays.join()
          ? RoutineFrequency.weekdays
          : RoutineFrequency.days,
      days: days ?? const [],
      minutes: form.minutes,
      time: form.time,
    );
  }

  @override
  Future<WriteResult> amendLog(
    KindWriteContext c, {
    required String day,
    required RoutineLogState state,
    int? minutes,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kRoutineForeignOwner);
    return savedRowRefusal(
      await _writes.amendLog(
        _write(c, owner),
        logId: c.recordId,
        day: day,
        skipped: state == RoutineLogState.skipped,
        minutes: minutes,
        now: _clock().toUtc(),
      ),
    );
  }

  @override
  Future<WriteResult> removeLog(KindWriteContext c) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kRoutineForeignOwner);
    return savedRowRefusal(
      await _writes.removeLog(
        _write(c, owner),
        logId: c.recordId,
        now: _clock().toUtc(),
      ),
    );
  }

  @override
  Future<WriteResult> amendRoutine(
    KindWriteContext c, {
    required String name,
    RoutineFrequency? frequency,
    List<int> days = const [],
    int? minutes,
    String? time,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kRoutineForeignOwner);
    return _followed(
      c,
      await _writes.amendRoutine(
        _write(c, owner),
        routineId: c.recordId,
        name: name,
        keyOf: routineNameKey,
        days: switch (frequency) {
          null => null,
          RoutineFrequency.daily => const [],
          RoutineFrequency.weekdays => _weekdays,
          RoutineFrequency.days => days,
        },
        minutes: minutes,
        time: time,
        now: _clock().toUtc(),
      ),
    );
  }

  @override
  Future<WriteResult> removeRoutine(KindWriteContext c) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kRoutineForeignOwner);
    return _followed(
      c,
      await _writes.removeRoutine(
        _write(c, owner),
        routineId: c.recordId,
        now: _clock().toUtc(),
      ),
    );
  }

  /// A reminder that cannot be set never changes the answer of the write.
  Future<WriteResult> _followed(KindWriteContext c, WriteResult r) async {
    if (r.ok) {
      try {
        await follow?.call(c.recordId);
      } on Object {
        // The next start of the app sets the reminders again.
      }
    }
    return savedRowRefusal(r);
  }

  @override
  Future<List<RoutineRecord>> routines(String ownerRef) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return const [];
    return [
      for (final r in await _writes.activeRoutines(owner))
        RoutineRecord(id: r.id, name: r.name),
    ];
  }

  @override
  Future<List<RoutineLogRecord>> logsOn(String ownerRef, String day) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return const [];
    final names = {
      for (final r in await _writes.activeRoutines(owner)) r.id: r.name,
    };
    return [
      for (final l in await _writes.logsOn(owner, day))
        if (names[l.routineId] != null)
          RoutineLogRecord(
            recordId: l.id,
            routineId: l.routineId,
            routineName: names[l.routineId]!,
            day: l.date,
            completed: l.completed,
            skipped: l.skipped,
          ),
    ];
  }

  @override
  Future<Map<String, num>> numbersOn(String ownerRef, String day) async {
    final date = parseStoryDay(day);
    if (date == null || _ownerOf(ownerRef) == null) return const {};
    // The day summary's count and the routine list of the screens.
    final done = await _screens.countCompletedOn(date);
    final active = await _screens.listActive();
    // logsForRoutine counts its days back from the wall clock.
    final span = DateTime.now().difference(date).inDays + 2;
    var skipped = 0;
    num minutes = 0;
    for (final r in active) {
      final logs = [
        for (final l in await _screens.logsForRoutine(
          r.id,
          days: span < 1 ? 1 : span,
        ))
          if (l.date == day) l,
      ];
      // Completion wins over a skip of the same day (the screens' rule).
      if (logs.any((l) => l.completed)) {
        for (final l in logs) {
          if (l.completed) minutes += l.value ?? 0;
        }
      } else if (logs.any((l) => l.skipped)) {
        skipped++;
      }
    }
    return {
      if (done > 0) 'done': done,
      if (skipped > 0) 'skipped': skipped,
      if (minutes > 0) 'min': minutes,
      if (active.isNotEmpty) 'active': active.length,
    };
  }
}
