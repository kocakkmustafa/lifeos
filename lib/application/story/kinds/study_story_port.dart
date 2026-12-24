/// L2-074 — the study kind's port to the education family (L2-042): one
/// journaled Drift write through the gate the strip hands over, with the
/// story key as idempotency key, so the strip gets the journal id back and
/// the gate's undo restores the state before.
///
/// A session on a course the owner has is the session alone (kind
/// `study_log`). Without such a course, the course and its first session are
/// ONE record (kind [kStudyCourseStartKind]: the course with its sessions),
/// so an undo takes both back and a cut leaves neither.
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';

/// Journal kind of "a course with its sessions" (family of L2-042; the
/// record id is the course id).
const kStudyCourseStartKind = 'study_course_start';

/// Record ids made from the story's record id: never random, so a retry
/// finds the same rows.
String studyLogIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:study_log:$storyRecordId');
String studyCourseIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:study_course:$storyRecordId');

/// The course a write needs is gone, or one of that name came meanwhile:
/// nothing was written (the strip may try again).
final class _Refused implements Exception {
  const _Refused(this.why);
  final String why;
}

class GateStudyStoryPort implements StudyStoryPort {
  GateStudyStoryPort(
    this._db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final String Function() _scope;
  final DateTime Function() _clock;

  /// The owner of the active scope when it is [ownerRef]; else null: another
  /// owner's rows are never read or written from here.
  OwnerAtWrite? _ownerOf(String ownerRef) {
    final o = OwnerAtWrite(_scope());
    return o.ownerRef == ownerRef ? o : null;
  }

  static WriteResult _rejected(String why) =>
      WriteResult(status: WriteStatus.rejected, error: why);

  Future<List<CourseData>> _activeCourses(OwnerAtWrite owner) =>
      (selectOf(_db, owner, _db.courses)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  /// The owner's active course of that name (the oldest when two share it).
  Future<CourseData?> _courseNamed(OwnerAtWrite owner, String name) async {
    final key = studyNameKey(name);
    for (final c in await _activeCourses(owner)) {
      if (studyNameKey(c.name) == key) return c;
    }
    return null;
  }

  @override
  Future<WriteResult> writeSession(
    KindWriteContext c, {
    required String course,
    required StudyType type,
    required int minutes,
    required String day,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kStudyForeignOwner);
    if (minutes <= 0 || minutes > kStudyMinutesMax) return _rejected('asked');
    final now = _clock().toUtc();
    if (c.op == WriteOp.update) {
      final id = c.replaces;
      if (id == null) return _rejected('asked');
      return _run(
        c,
        kind: Kinds042.studyLog,
        recordId: id,
        body: () async {
          final n =
              await (updateOf(
                _db,
                owner,
                _db.studyDailyLogs,
              )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
                StudyDailyLogsCompanion(
                  date: Value(day),
                  minutesStudied: Value(minutes),
                  updatedAt: Value(now),
                ),
              );
          if (n != 1) throw const _Refused('gone');
        },
      );
    }

    final courseId = studyCourseIdOf(c.recordId);
    final logId = studyLogIdOf(c.recordId);
    final found = await _courseNamed(owner, course);
    // The course this item made itself on an earlier try stays the same
    // record, so the gate answers the same key with the same journal row.
    if (found != null && found.id != courseId) {
      return _run(
        c,
        kind: Kinds042.studyLog,
        recordId: logId,
        body: () async {
          final still =
              await (selectOf(
                    _db,
                    owner,
                    _db.courses,
                  )..where((t) => t.id.equals(found.id) & t.deletedAt.isNull()))
                  .getSingleOrNull();
          if (still == null) throw const _Refused('gone');
          await _db
              .into(_db.studyDailyLogs)
              .insert(_log(logId, found.id, day, minutes, now));
        },
      );
    }
    return _run(
      c,
      kind: kStudyCourseStartKind,
      recordId: courseId,
      body: () async {
        // A course of that name made meanwhile (a screen, a sync) is never
        // doubled: nothing is written, the next try finds it.
        final other = await _courseNamed(owner, course);
        if (other != null && other.id != courseId) {
          throw const _Refused('exists');
        }
        await _db
            .into(_db.courses)
            .insert(
              CoursesCompanion.insert(
                id: courseId,
                name: course.trim(),
                type: type == StudyType.book ? 'book' : 'self_study',
                startDate: day,
                createdAt: now,
                updatedAt: now,
                ownerRef: Value(owner.rowOwner),
              ),
            );
        await _db
            .into(_db.studyDailyLogs)
            .insert(_log(logId, courseId, day, minutes, now));
      },
    );
  }

  static StudyDailyLogsCompanion _log(
    String id,
    String courseId,
    String day,
    int minutes,
    DateTime now,
  ) => StudyDailyLogsCompanion.insert(
    id: id,
    date: day,
    courseId: courseId,
    minutesStudied: minutes,
    completed: true,
    createdAt: now,
    updatedAt: now,
  );

  Future<WriteResult> _run(
    KindWriteContext c, {
    required String kind,
    required String recordId,
    required Future<void> Function() body,
  }) async {
    _Refused? refused;
    final r = await c.gate.run(
      TxWrite(
        kind: kind,
        op: c.op,
        recordId: recordId,
        ownerRef: c.ownerRef,
        source: c.source,
        occurredAt: c.occurredAt.toUtc().millisecondsSinceEpoch,
        idempotencyKey: c.key,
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
      return WriteResult(status: WriteStatus.failed, error: why.why);
    }
    return r;
  }

  @override
  Future<Map<String, num>> minutesOn(String ownerRef, String day) async {
    final d = parseStoryDay(day);
    if (d == null || _ownerOf(ownerRef) == null) return const {};
    // The education screens' own sum (active owner's rows).
    final byDay = await StudyLogService(_db).minutesByDay(d, d);
    final n = byDay[day] ?? 0;
    return n == 0 ? const {} : {'min': n};
  }

  @override
  Future<List<StudySession>> sessionsOn(String ownerRef, String day) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return const [];
    final logs = await (selectOf(
      _db,
      owner,
      _db.studyDailyLogs,
    )..where((t) => t.date.equals(day) & t.deletedAt.isNull())).get();
    if (logs.isEmpty) return const [];
    final names = {for (final c in await _activeCourses(owner)) c.id: c.name};
    return [
      for (final l in logs)
        if (names[l.courseId] != null)
          StudySession(
            recordId: l.id,
            courseName: names[l.courseId]!,
            minutes: l.minutesStudied,
          ),
    ];
  }
}
