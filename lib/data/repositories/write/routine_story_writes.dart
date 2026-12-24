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
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Record ids made from the story's record id: never random.
String routineLogIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:routine_log:$storyRecordId');
String routineIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:routine:$storyRecordId');

/// Error of a refused write: the day is already logged ('done', with
/// [RoutineStoryWrites.lastRefused] the existing log), the routine is gone
/// ('gone') or one of that name exists ('exists').
const kRoutineDone = 'done';
const kRoutineGone = 'gone';
const kRoutineExists = 'exists';

final class _Refused implements Exception {
  const _Refused(this.why, [this.existing]);
  final String why;
  final String? existing;
}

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

class RoutineStoryWrites {
  RoutineStoryWrites(this._db);
  final AppDatabase _db;

  /// The record a refused write met (the log of that day, the routine of
  /// that name); set by the last refused write.
  String? lastRefused;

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

  /// The newest applied journal row of [recordId] of [ownerRef].
  Future<String?> lastChangeOf(String ownerRef, String recordId) async {
    final rows =
        await (_db.select(_db.writeJournals)
              ..where(
                (j) =>
                    j.ownerRef.equals(ownerRef) &
                    j.recordId.equals(recordId) &
                    j.undoOf.isNull() &
                    j.status.equals(JournalStatus.applied.name),
              )
              ..orderBy([(j) => OrderingTerm.desc(j.ts)])
              ..limit(1))
            .get();
    return rows.isEmpty ? null : rows.single.journalId;
  }

  /// One log row of [routineId] on [day].
  Future<WriteResult> writeLog(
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
  Future<WriteResult> createRoutine(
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

  Future<WriteResult> _run(
    RoutineStoryWrite w, {
    required String kind,
    required String recordId,
    required Future<void> Function() body,
  }) async {
    _Refused? refused;
    lastRefused = null;
    final r = await w.gate.run(
      TxWrite(
        kind: kind,
        op: WriteOp.create,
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
      lastRefused = why.existing;
      return WriteResult(status: WriteStatus.failed, error: why.why);
    }
    return r;
  }
}
