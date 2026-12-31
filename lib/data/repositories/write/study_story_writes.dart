/// L2-074 — the Drift write of a study session told in a story: ONE journaled
/// write through the gate the strip hands over, with the story key as
/// idempotency key, so the strip gets the journal id back and the gate's undo
/// restores the state before.
///
/// A session on a course the owner has is the session alone (kind
/// `study_log` of L2-042). Without such a course, the course and its first
/// session are ONE record (kind [kStudyCourseStartKind]: the course with its
/// sessions), so an undo takes both back and a cut leaves neither.
library;

import 'package:drift/drift.dart';
import 'package:lifeos/application/story/circumflex.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of "a course with its sessions" (record id = the course id).
/// Its family joins the education list of L2-042.
const kStudyCourseStartKind = 'study_course_start';

/// Record ids made from the story's record id: never random, so a retry
/// finds the same rows.
String studyLogIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:study_log:$storyRecordId');
String studyCourseIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:study_course:$storyRecordId');

/// Id of the session a course was made with outside a story (L2-094): read
/// from the course's own id, so the pair is known without any time.
String firstSessionIdOf(String courseId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:study_first:$courseId');

/// The course a write needs is gone, or one of that name came meanwhile:
/// nothing was written (the strip may try again).
final class _Refused implements Exception {
  const _Refused(this.why);
  final String why;
}

/// One story write of the education family.
class StudyStoryWrite {
  const StudyStoryWrite({
    required this.gate,
    required this.owner,
    required this.key,
    required this.storyRecordId,
    required this.source,
    required this.occurredAt,
    this.op = WriteOp.create,
    this.replaces,
  });
  final JournaledWriter gate;

  /// Taken once by the caller; its [OwnerAtWrite.ownerRef] is the journal's.
  final OwnerAtWrite owner;
  final String key;
  final String storyRecordId;
  final WriteSource source;
  final DateTime occurredAt;
  final WriteOp op;

  /// The saved session an update changes.
  final String? replaces;
}

class StudyStoryWrites {
  StudyStoryWrites(this._db);
  final AppDatabase _db;

  /// The owner's active courses, oldest first.
  Future<List<CourseData>> activeCourses(OwnerAtWrite owner) =>
      (selectOf(_db, owner, _db.courses)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  /// The owner's active course [name] names by [keyOf]: the one spelled as
  /// [name] is, else the oldest of the others that share the key.
  Future<CourseData?> courseNamed(
    OwnerAtWrite owner,
    String name,
    String Function(String) keyOf,
  ) async => namedBy(
    await activeCourses(owner),
    name,
    nameOf: (c) => c.name,
    key: keyOf,
  ).firstOrNull;

  /// The owner's sessions of [day] (not deleted).
  Future<List<StudyDailyLogData>> sessionsOn(OwnerAtWrite owner, String day) =>
      (selectOf(
        _db,
        owner,
        _db.studyDailyLogs,
      )..where((t) => t.date.equals(day) & t.deletedAt.isNull())).get();

  /// The minutes of the owner's sessions of [day], as the education screens
  /// sum them (sessions not deleted), read with the owner taken once.
  Future<int> minutesOn(OwnerAtWrite owner, String day) async {
    var n = 0;
    for (final l in await sessionsOn(owner, day)) {
      n += l.minutesStudied;
    }
    return n;
  }

  /// The update of a saved session's minutes and day ([w.replaces]).
  Future<WriteResult> updateSession(
    StudyStoryWrite w, {
    required int minutes,
    required String day,
    required DateTime now,
  }) {
    final id = w.replaces!;
    return _run(
      w,
      kind: Kinds042.studyLog,
      recordId: id,
      body: () async {
        // Only a session of the owner on a course the owner still has: a
        // session of a deleted course is not brought back by a story.
        final log =
            await (selectOf(_db, w.owner, _db.studyDailyLogs)
                  ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
                .getSingleOrNull();
        if (log == null) throw const _Refused('gone');
        final course =
            await (selectOf(_db, w.owner, _db.courses)..where(
                  (t) => t.id.equals(log.courseId) & t.deletedAt.isNull(),
                ))
                .getSingleOrNull();
        if (course == null) throw const _Refused('gone');
        final n =
            await (updateOf(
              _db,
              w.owner,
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

  /// A session on the owner's active course of that name, or the course and
  /// its first session as one record when there is none.
  Future<WriteResult> writeSession(
    StudyStoryWrite w, {
    required String course,
    required String nameKey,
    required String Function(String) keyOf,
    required bool book,
    required int minutes,
    required String day,
    required DateTime now,
  }) async {
    final owner = w.owner;
    final courseId = studyCourseIdOf(w.storyRecordId);
    final logId = studyLogIdOf(w.storyRecordId);
    // An earlier try of this item that was applied is answered as itself:
    // the kind and record follow the session it wrote, never what the
    // courses look like now (a course of that name made or deleted since).
    final earlier = await (selectOf(
      _db,
      owner,
      _db.studyDailyLogs,
    )..where((t) => t.id.equals(logId))).getSingleOrNull();
    if (earlier != null) {
      final started = earlier.courseId == courseId;
      return _run(
        w,
        kind: started ? kStudyCourseStartKind : Kinds042.studyLog,
        recordId: started ? courseId : logId,
        body: () async => throw const _Refused('exists'),
      );
    }
    final found = await courseNamed(owner, course, keyOf);
    // The course this item made itself on an earlier try stays the same
    // record, so the gate answers the same key with the same journal row.
    if (found != null && found.id != courseId) {
      return _run(
        w,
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
      w,
      kind: kStudyCourseStartKind,
      recordId: courseId,
      body: () async {
        // A course of that name made meanwhile (a screen, a sync) is never
        // doubled: nothing is written, the next try finds it.
        final other = await courseNamed(owner, course, keyOf);
        if (other != null && other.id != courseId) {
          throw const _Refused('exists');
        }
        await _db
            .into(_db.courses)
            .insert(
              CoursesCompanion.insert(
                id: courseId,
                name: course.trim(),
                type: book ? 'book' : 'self_study',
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

  /// The owner's standing session [id] with its standing course, or null.
  Future<(StudyDailyLogData, CourseData)?> standingSession(
    OwnerAtWrite owner,
    String id,
  ) async {
    final log = await (selectOf(
      _db,
      owner,
      _db.studyDailyLogs,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    final course = log == null
        ? null
        : await _standingCourse(owner, log.courseId);
    return log == null || course == null ? null : (log, course);
  }

  /// Whether the course of the owner's session [logId], itself deleted or
  /// not, stands.
  Future<bool> courseStandsOf(OwnerAtWrite owner, String logId) async {
    final log = await (selectOf(
      _db,
      owner,
      _db.studyDailyLogs,
    )..where((t) => t.id.equals(logId))).getSingleOrNull();
    return log != null && await _standingCourse(owner, log.courseId) != null;
  }

  /// The owner has a session [logId], deleted or not, whose course is gone:
  /// brought back, it would be in no list.
  Future<bool> courseGoneOf(OwnerAtWrite owner, String logId) async {
    final log = await (selectOf(
      _db,
      owner,
      _db.studyDailyLogs,
    )..where((t) => t.id.equals(logId))).getSingleOrNull();
    return log != null && await _standingCourse(owner, log.courseId) == null;
  }

  Future<CourseData?> _standingCourse(OwnerAtWrite owner, String id) =>
      (selectOf(_db, owner, _db.courses)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .getSingleOrNull();

  /// The owner's standing course [id] with the session it was made with: by
  /// the session's id ([firstSessionIdOf]), else (a story's) the two were
  /// written at one moment. Null when either is gone.
  Future<(StudyDailyLogData, CourseData)?> standingStart(
    OwnerAtWrite owner,
    String id,
  ) async {
    final course = await _standingCourse(owner, id);
    if (course == null) return null;
    final sessions = await _sessionsOf(owner, id);
    final named = firstSessionIdOf(id);
    for (final l in sessions) {
      if (l.id == named) return l.deletedAt == null ? (l, course) : null;
    }
    final first = [
      for (final l in sessions)
        if (l.deletedAt == null &&
            l.createdAt.isAtSameMomentAs(course.createdAt))
          l,
    ];
    return first.length == 1 ? (first.single, course) : null;
  }

  /// The course the app made that goes with its last standing session
  /// [logId]. Null while something else stands on it, or when the person
  /// made it (its id is not the one derived from the session) or changed it since.
  Future<String?> courseMadeBy(OwnerAtWrite owner, String logId) async {
    final standing = await standingSession(owner, logId);
    if (standing == null) return null;
    final course = standing.$2, id = course.id;
    if (await _held(owner, course, except: logId)) return null;
    // The session it was made with says so by its id, or (a story's) was
    // written at the same moment; it may be deleted already.
    final named = firstSessionIdOf(id);
    final derived = Uuid.isValidUUID(fromString: id) && id[14] == '5';
    final first = (await _sessionsOf(owner, id)).where(
      (l) =>
          l.id == named ||
          (derived && l.createdAt.isAtSameMomentAs(course.createdAt)),
    );
    if (first.isEmpty) return null;
    final unchanged =
        course.updatedAt.isAtSameMomentAs(course.createdAt) ||
        // A correction of the telling writes both rows at one moment. A
        // deleted session tells the moment of its delete instead: the course
        // then stays, for the person may have changed it.
        first.any(
          (l) =>
              l.deletedAt == null &&
              l.updatedAt.isAtSameMomentAs(course.updatedAt),
        );
    return unchanged ? id : null;
  }

  /// Whether something keeps [course] without its session [except]: another
  /// session, a plan row, or something filled in on its screen.
  Future<bool> _held(
    OwnerAtWrite owner,
    CourseData course, {
    required String except,
  }) async {
    if (course.progressPct != 0 ||
        course.endDate != null ||
        course.platform != null ||
        course.certificateUrl != null) {
      return true;
    }
    final sessions = await _sessionsOf(owner, course.id);
    if (sessions.any((l) => l.id != except && l.deletedAt == null)) return true;
    final plans =
        await (selectOf(_db, owner, _db.studyPrograms)
              ..where(
                (t) => t.courseId.equals(course.id) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .get();
    return plans.isNotEmpty;
  }

  Future<List<StudyDailyLogData>> _sessionsOf(OwnerAtWrite owner, String id) =>
      (selectOf(
        _db,
        owner,
        _db.studyDailyLogs,
      )..where((t) => t.courseId.equals(id))).get();

  /// The course [w.replaces] a story made and its first session with these
  /// values. Another active course of the new name is refused.
  Future<WriteResult> amendStart(
    StudyStoryWrite w, {
    required String course,
    required String Function(String) keyOf,
    required bool book,
    required int minutes,
    required String day,
    required DateTime now,
  }) {
    final id = w.replaces!;
    return _run(
      w,
      kind: kStudyCourseStartKind,
      recordId: id,
      body: () async {
        final saved = await standingStart(w.owner, id);
        if (saved == null) throw const _Refused('gone');
        final (log, was) = saved;
        if (renameMeets(course, was.name, [
          for (final c in await activeCourses(w.owner))
            if (c.id != id) c.name,
        ], keyOf)) {
          throw const _Refused('exists');
        }
        await _writeCourse(
          w,
          id,
          CoursesCompanion(
            name: Value(course),
            // A form the screens gave it (school, online) stays while it is
            // a course.
            type: book == (was.type == 'book')
                ? const Value.absent()
                : Value(book ? 'book' : 'self_study'),
            startDate: was.startDate == log.date
                ? Value(day)
                : const Value.absent(),
            updatedAt: Value(now),
          ),
        );
        await _writeSession(
          w,
          log.id,
          StudyDailyLogsCompanion(
            date: Value(day),
            minutesStudied: Value(minutes),
            updatedAt: Value(now),
          ),
        );
      },
    );
  }

  /// A session marked deleted: its words leave the row at once; an undo
  /// brings them back from the sealed journal.
  StudyDailyLogsCompanion _removed(DateTime now) => StudyDailyLogsCompanion(
    note: const Value(null),
    deletedAt: Value(now),
    updatedAt: Value(now),
  );

  /// Marks the session [w.replaces] deleted.
  Future<WriteResult> removeSession(
    StudyStoryWrite w, {
    required DateTime now,
  }) => _run(
    w,
    kind: Kinds042.studyLog,
    recordId: w.replaces!,
    body: () => _writeSession(w, w.replaces!, _removed(now)),
  );

  /// Marks the first session of the course [w.replaces] deleted, and the
  /// course too when the person kept nothing else on it: no other session,
  /// no plan row, nothing filled in on its screen. [session] names the
  /// course's last session when the first one is deleted already.
  Future<WriteResult> removeStart(
    StudyStoryWrite w, {
    String? session,
    required DateTime now,
  }) {
    final id = w.replaces!;
    return _run(
      w,
      kind: kStudyCourseStartKind,
      recordId: id,
      body: () async {
        final saved = session == null
            ? await standingStart(w.owner, id)
            : await standingSession(w.owner, session);
        if (saved == null || saved.$2.id != id) throw const _Refused('gone');
        final (log, course) = saved;
        final held = await _held(w.owner, course, except: log.id);
        await _writeSession(w, log.id, _removed(now));
        if (held) return;
        await _writeCourse(
          w,
          id,
          CoursesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
      },
    );
  }

  /// The course that goes with the session [logId] ([courseMadeBy]); null
  /// when the session goes alone.
  Future<CourseData?> courseGoingWith(OwnerAtWrite owner, String logId) async {
    final id = await courseMadeBy(owner, logId);
    return id == null ? null : _standingCourse(owner, id);
  }

  Future<void> _writeCourse(
    StudyStoryWrite w,
    String id,
    CoursesCompanion to,
  ) async {
    final n = await (updateOf(
      _db,
      w.owner,
      _db.courses,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(to);
    if (n != 1) throw const _Refused('gone');
  }

  Future<void> _writeSession(
    StudyStoryWrite w,
    String id,
    StudyDailyLogsCompanion to,
  ) async {
    final n = await (updateOf(
      _db,
      w.owner,
      _db.studyDailyLogs,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(to);
    if (n != 1) throw const _Refused('gone');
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
    StudyStoryWrite w, {
    required String kind,
    required String recordId,
    required Future<void> Function() body,
  }) async {
    _Refused? refused;
    final r = await w.gate.run(
      TxWrite(
        kind: kind,
        op: w.op,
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
      return WriteResult(status: WriteStatus.failed, error: why.why);
    }
    return r;
  }
}
