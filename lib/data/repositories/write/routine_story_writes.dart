/// L2-082 — the Drift writes of a routine told in a story: ONE journaled
/// write through the gate the strip hands over, with the story key as
/// idempotency key, so the strip gets the journal id back and the gate's undo
/// restores the state before. A log is kind `routine_log`, a new routine kind
/// `routine` (the family of L2-042).
///
/// One tap, one event: a log row id is made from the story's record id (a
/// retry finds it), and a day of the routine already done (a skip: logged at
/// at all) gets no second row: nothing is written and the caller answers
/// with the existing log. Nothing here schedules a notification.
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:lifeos/application/story/circumflex.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Record ids made from the story's record id: never random.
String routineLogIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:routine_log:$storyRecordId');
String routineIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:routine:$storyRecordId');

/// Error of a refused write: the day is already logged ('done', with
/// [RoutineWriteOutcome.existing] the existing log), the routine is gone
/// ('gone') or one of that name exists ('exists').
const kRoutineDone = 'done';
const kRoutineGone = 'gone';
const kRoutineExists = 'exists';

final class _Refused implements Exception {
  const _Refused(this.why, [this.existing]);
  final String why;
  final String? existing;
}

/// The gate's answer and, for a refused write that met a saved record (the
/// log of that day, the routine of that name), that record's id.
typedef RoutineWriteOutcome = ({WriteResult result, String? existing});

/// One story write of the routine family.
class RoutineStoryWrite {
  const RoutineStoryWrite({
    required this.gate,
    required this.owner,
    required this.key,
    required this.storyRecordId,
    required this.source,
    required this.occurredAt,
  });
  final JournaledWriter gate;

  /// Taken once by the caller; its [OwnerAtWrite.ownerRef] is the journal's.
  final OwnerAtWrite owner;
  final String key;
  final String storyRecordId;
  final WriteSource source;
  final DateTime occurredAt;
}

/// The metadata of [r]; empty when it is no JSON object.
Map<String, Object?> _meta(RoutineData r) {
  try {
    final m = jsonDecode(r.metadataJson);
    return m is Map ? {for (final e in m.entries) '${e.key}': e.value} : {};
  } on FormatException {
    return {};
  }
}

/// How a saved routine repeats and what it asks, as [RoutineStoryWrites]
/// writes it.
class RoutineForm {
  const RoutineForm({this.days, this.minutes, this.time});

  /// Weekdays (1 = Monday), sorted; empty = every day; null = another way.
  final List<int>? days;

  /// Null when the routine has no duration, or not a whole number.
  final int? minutes;

  /// 'HH:mm' of its reminder.
  final String? time;

  static final _clock = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  static RoutineForm of(RoutineData r) {
    final meta = _meta(r);
    final type = meta['type'], time = meta['reminderTime'];
    final target = type is Map && type['kind'] == 'duration'
        ? type['target']
        : null;
    return RoutineForm(
      days: _daysOf(r),
      minutes: target is num && target > 0 && target == target.roundToDouble()
          ? target.toInt()
          : null,
      time: time is String && _clock.hasMatch(time) ? time : null,
    );
  }

  static List<int>? _daysOf(RoutineData r) {
    if (r.frequencyType == 'daily') return const [];
    if (r.frequencyType != 'weekly_specific_days') return null;
    try {
      final l = jsonDecode(r.specificDays);
      if (l is! List || l.isEmpty || l.any((d) => d is! int)) return null;
      return l.cast<int>().toSet().toList()..sort();
    } on FormatException {
      return null;
    }
  }
}

class RoutineStoryWrites {
  RoutineStoryWrites(this._db);
  final AppDatabase _db;

  /// The owner's active routines, oldest first.
  Future<List<RoutineData>> activeRoutines(OwnerAtWrite owner) =>
      (selectOf(_db, owner, _db.routines)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  /// The owner's logs of [day] (not deleted).
  Future<List<RoutineLogData>> logsOn(OwnerAtWrite owner, String day) =>
      (selectOf(
        _db,
        owner,
        _db.routineLogs,
      )..where((t) => t.date.equals(day) & t.deletedAt.isNull())).get();

  /// One log row of [routineId] on [day].
  Future<RoutineWriteOutcome> writeLog(
    RoutineStoryWrite w, {
    required String routineId,
    required String day,
    required bool skipped,
    int? minutes,
    required DateTime now,
  }) {
    final id = routineLogIdOf(w.storyRecordId);
    return _run(
      w,
      kind: Kinds042.routineLog,
      recordId: id,
      body: () async {
        final owner = w.owner;
        final parent =
            await (selectOf(_db, owner, _db.routines)
                  ..where((t) => t.id.equals(routineId) & t.deletedAt.isNull()))
                .getSingleOrNull();
        if (parent == null) throw const _Refused(kRoutineGone);
        // The screens count one per day: a done day meets any done log, a
        // skip any log of that day.
        final same =
            await (selectOf(_db, owner, _db.routineLogs)..where(
                  (t) =>
                      t.routineId.equals(routineId) &
                      t.date.equals(day) &
                      t.deletedAt.isNull(),
                ))
                .get();
        for (final l in same) {
          if (skipped || l.completed) throw _Refused(kRoutineDone, l.id);
        }
        await _db
            .into(_db.routineLogs)
            .insert(
              RoutineLogsCompanion.insert(
                id: id,
                routineId: routineId,
                date: day,
                completed: !skipped,
                skipped: Value(skipped),
                value: Value(skipped ? null : minutes?.toDouble()),
                createdAt: now,
                updatedAt: now,
              ),
            );
      },
    );
  }

  /// One new routine. [nameKey] of an active routine of the owner is never
  /// doubled.
  Future<RoutineWriteOutcome> createRoutine(
    RoutineStoryWrite w, {
    required String name,
    required String nameKey,
    required String Function(String) keyOf,
    required bool daily,
    List<int> days = const [],
    int? minutes,
    String? time,
    required DateTime now,
  }) {
    final id = routineIdOf(w.storyRecordId);
    return _run(
      w,
      kind: Kinds042.routine,
      recordId: id,
      body: () async {
        for (final r in await activeRoutines(w.owner)) {
          if (keyOf(r.name) == nameKey) throw _Refused(kRoutineExists, r.id);
        }
        final meta = <String, Object?>{
          if (minutes != null) 'type': {'kind': 'duration', 'target': minutes},
          'reminderTime': ?time,
        };
        await _db
            .into(_db.routines)
            .insert(
              RoutinesCompanion.insert(
                id: id,
                moduleType: 'life',
                name: name,
                frequency: daily ? 'daily' : 'specific_days',
                frequencyType: Value(daily ? 'daily' : 'weekly_specific_days'),
                specificDays: Value(jsonEncode(daily ? const <int>[] : days)),
                streakType: const Value('flexible'),
                metadataJson: Value(jsonEncode(meta)),
                createdAt: now,
                updatedAt: now,
                ownerRef: Value(w.owner.rowOwner),
              ),
            );
      },
    );
  }

  /// The owner's standing log [id] with its standing routine, or null.
  Future<(RoutineLogData, RoutineData)?> standingLog(
    OwnerAtWrite owner,
    String id,
  ) async {
    final log = await (selectOf(
      _db,
      owner,
      _db.routineLogs,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    final parent = log == null
        ? null
        : await standingRoutine(owner, log.routineId);
    return log == null || parent == null ? null : (log, parent);
  }

  /// The owner's standing routine [id], or null.
  Future<RoutineData?> standingRoutine(OwnerAtWrite owner, String id) =>
      (selectOf(_db, owner, _db.routines)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .getSingleOrNull();

  /// The log [logId] with these values. [minutes] null: its number stays;
  /// a skip holds none. A day the routine is logged on already is refused.
  Future<WriteResult> amendLog(
    RoutineStoryWrite w, {
    required String logId,
    required String day,
    required bool skipped,
    int? minutes,
    required DateTime now,
  }) => _change(
    w,
    kind: Kinds042.routineLog,
    op: WriteOp.update,
    recordId: logId,
    body: () async {
      final saved = await standingLog(w.owner, logId);
      if (saved == null) throw const _Refused(kRoutineGone);
      final log = saved.$1;
      if (log.date != day) {
        final there =
            await (selectOf(_db, w.owner, _db.routineLogs)
                  ..where(
                    (t) =>
                        t.routineId.equals(log.routineId) &
                        t.date.equals(day) &
                        t.id.equals(logId).not() &
                        t.deletedAt.isNull(),
                  )
                  ..limit(1))
                .getSingleOrNull();
        if (there != null) throw _Refused(kRoutineExists, there.id);
      }
      await _writeLog(
        w,
        logId,
        RoutineLogsCompanion(
          date: Value(day),
          completed: Value(!skipped),
          skipped: Value(skipped),
          value: skipped
              ? const Value(null)
              : minutes == null
              ? const Value.absent()
              : Value(minutes.toDouble()),
          updatedAt: Value(now),
        ),
      );
    },
  );

  /// Marks the log [logId] deleted, as the app marks its rows.
  Future<WriteResult> removeLog(
    RoutineStoryWrite w, {
    required String logId,
    required DateTime now,
  }) => _change(
    w,
    kind: Kinds042.routineLog,
    op: WriteOp.delete,
    recordId: logId,
    body: () => _writeLog(
      w,
      logId,
      RoutineLogsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    ),
  );

  Future<void> _writeLog(
    RoutineStoryWrite w,
    String logId,
    RoutineLogsCompanion to,
  ) async {
    final n = await (updateOf(
      _db,
      w.owner,
      _db.routineLogs,
    )..where((t) => t.id.equals(logId) & t.deletedAt.isNull())).write(to);
    if (n != 1) throw const _Refused(kRoutineGone);
  }

  /// The routine [routineId] with these values. A null one stays as saved;
  /// [days] empty is every day. What the screens keep beside them (module,
  /// streak, other metadata) stays. Another active routine of the new name
  /// is refused.
  Future<WriteResult> amendRoutine(
    RoutineStoryWrite w, {
    required String routineId,
    required String name,
    required String Function(String) keyOf,
    List<int>? days,
    int? minutes,
    String? time,
    required DateTime now,
  }) => _change(
    w,
    kind: Kinds042.routine,
    op: WriteOp.update,
    recordId: routineId,
    body: () async {
      final row = await standingRoutine(w.owner, routineId);
      if (row == null) throw const _Refused(kRoutineGone);
      final others = [
        for (final r in await activeRoutines(w.owner))
          if (r.id != routineId) r,
      ];
      if (renameMeets(name, row.name, [
        for (final r in others) r.name,
      ], keyOf)) {
        final twin = namedBy(others, name, nameOf: (r) => r.name, key: keyOf);
        throw _Refused(kRoutineExists, twin.first.id);
      }
      final was = RoutineForm.of(row);
      final newDays = days == null || _sameDays(days, was.days) ? null : days;
      final meta = _meta(row);
      if (minutes != null && minutes != was.minutes) {
        final type = meta['type'];
        meta['type'] = {
          if (type is Map) ...type,
          'kind': 'duration',
          'target': minutes,
        };
      }
      if (time != null) meta['reminderTime'] = time;
      final n =
          await (updateOf(
            _db,
            w.owner,
            _db.routines,
          )..where((t) => t.id.equals(routineId) & t.deletedAt.isNull())).write(
            RoutinesCompanion(
              name: Value(name),
              frequency: newDays == null
                  ? const Value.absent()
                  : Value(newDays.isEmpty ? 'daily' : 'specific_days'),
              frequencyType: newDays == null
                  ? const Value.absent()
                  : Value(newDays.isEmpty ? 'daily' : 'weekly_specific_days'),
              specificDays: newDays == null
                  ? const Value.absent()
                  : Value(jsonEncode(newDays)),
              metadataJson: minutes == null && time == null
                  ? const Value.absent()
                  : Value(jsonEncode(meta)),
              updatedAt: Value(now),
            ),
          );
      if (n != 1) throw const _Refused(kRoutineGone);
    },
  );

  /// Marks the routine [routineId] deleted, as `RoutineRepository.softDelete`
  /// does; its logs stay.
  Future<WriteResult> removeRoutine(
    RoutineStoryWrite w, {
    required String routineId,
    required DateTime now,
  }) => _change(
    w,
    kind: Kinds042.routine,
    op: WriteOp.delete,
    recordId: routineId,
    body: () async {
      final n =
          await (updateOf(
            _db,
            w.owner,
            _db.routines,
          )..where((t) => t.id.equals(routineId) & t.deletedAt.isNull())).write(
            RoutinesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
          );
      if (n != 1) throw const _Refused(kRoutineGone);
    },
  );

  static bool _sameDays(List<int> a, List<int>? b) =>
      b != null && jsonEncode([...a]..sort()) == jsonEncode(b);

  Future<WriteResult> _change(
    RoutineStoryWrite w, {
    required String kind,
    required WriteOp op,
    required String recordId,
    required Future<void> Function() body,
  }) async => (await _run(
    w,
    kind: kind,
    op: op,
    recordId: recordId,
    body: body,
  )).result;

  Future<RoutineWriteOutcome> _run(
    RoutineStoryWrite w, {
    required String kind,
    WriteOp op = WriteOp.create,
    required String recordId,
    required Future<void> Function() body,
  }) async {
    _Refused? refused;
    final r = await w.gate.run(
      TxWrite(
        kind: kind,
        op: op,
        recordId: recordId,
        ownerRef: w.owner.ownerRef,
        source: w.source,
        occurredAt: w.occurredAt.toUtc().millisecondsSinceEpoch,
        idempotencyKey: w.key,
      ),
      () async {
        try {
          await body();
        } on _Refused catch (e) {
          refused = e;
          rethrow;
        }
      },
    );
    final why = refused;
    if (why != null && !r.ok) {
      return (
        result: WriteResult(status: WriteStatus.failed, error: why.why),
        existing: why.existing,
      );
    }
    return (result: r, existing: null);
  }
}
