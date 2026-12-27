/// L2-042 — the Drift writes of courses, study logs and the weekly study
/// plan, each behind the write gate ([ownedGateWrite]).
///
/// Owner rule: a create stamps the owner taken once; a change touches only a
/// row of that owner; a log or a plan row only goes to a course of that
/// owner. An id of another owner is never overwritten. The weekly plan is one
/// record per owner ([Kinds042.studyWeekPlan]): saving it changes all its
/// rows in one write.
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;

class EducationWrites {
  EducationWrites(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();
  final AppDatabase _db;
  final Uuid _uuid;

  Future<CourseData?> _ownCourse(OwnerAtWrite owner, String id) => (selectOf(
    _db,
    owner,
    _db.courses,
  )..where((t) => t.id.equals(id) & owner.owns(_db.courses))).getSingleOrNull();

  Future<bool> _exists(TableInfo<Table, dynamic> table, String id) async =>
      (await _db
              .customSelect(
                'SELECT 1 FROM "${table.actualTableName}" '
                'WHERE "id" = ? LIMIT 1',
                variables: [Variable.withString(id)],
                readsFrom: {table},
              )
              .get())
          .isNotEmpty;

  /// Creates course [row] or writes it over the owner's course of the same
  /// id. [keep] gets the row as it is and returns the row to write (by
  /// default its `createdAt` is kept). [NotOwnedRecord] for an id of someone
  /// else.
  Future<void> upsertCourse(
    OwnerAtWrite owner,
    CoursesCompanion row, {
    WriteOp op = WriteOp.update,
    CoursesCompanion Function(CourseData existing, CoursesCompanion row)? keep,
  }) {
    final id = row.id.value;
    return ownedGateWrite<void>(
      _db,
      kind: Kinds042.course,
      op: op,
      recordId: id,
      owner: owner,
      body: () async {
        final existing = await _ownCourse(owner, id);
        if (existing == null && await _exists(_db.courses, id)) {
          throw const NotOwnedRecord();
        }
        final out = existing == null
            ? row.copyWith(ownerRef: Value(owner.rowOwner))
            : (keep ?? _keepCreated)(
                existing,
                row,
              ).copyWith(ownerRef: Value(existing.ownerRef));
        await _db.into(_db.courses).insert(out, mode: InsertMode.replace);
      },
    );
  }

  static CoursesCompanion _keepCreated(CourseData e, CoursesCompanion row) =>
      row.copyWith(createdAt: Value(e.createdAt));

  /// Marks the owner's course [id] deleted with its sessions and its row of
  /// the weekly plan: one record, one write, so one undo brings all of it
  /// back ([onJournal] gets its journal row). A session left behind would
  /// stand on the screens without a name.
  Future<bool> deleteCourse(
    OwnerAtWrite owner,
    String id,
    DateTime now, {
    void Function(String journalId)? onJournal,
  }) => ownedOnly(
    ownedGateWrite<void>(
      _db,
      kind: Kinds042.studyCourseStart,
      op: WriteOp.delete,
      recordId: id,
      owner: owner,
      onJournal: onJournal,
      body: () async {
        final n =
            await (updateOf(
              _db,
              owner,
              _db.courses,
            )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
              CoursesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
            );
        if (n != 1) throw const NotOwnedRecord();
        await (updateOf(
          _db,
          owner,
          _db.studyDailyLogs,
        )..where((t) => t.courseId.equals(id) & t.deletedAt.isNull())).write(
          StudyDailyLogsCompanion(
            note: const Value(null),
            deletedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
        await (updateOf(
          _db,
          owner,
          _db.studyPrograms,
        )..where((t) => t.courseId.equals(id) & t.deletedAt.isNull())).write(
          StudyProgramsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
      },
    ),
  );

  /// Inserts study log [row] on a course of [owner] that is not deleted.
  /// False (nothing written, no journal row) otherwise.
  Future<bool> insertStudyLog(
    OwnerAtWrite owner,
    StudyDailyLogsCompanion row, {
    InsertMode mode = InsertMode.insert,
  }) => ownedOnly(
    ownedGateWrite<void>(
      _db,
      kind: Kinds042.studyLog,
      op: WriteOp.create,
      recordId: row.id.value,
      owner: owner,
      body: () async {
        final course = await _ownCourse(owner, row.courseId.value);
        if (course == null || course.deletedAt != null) {
          throw const NotOwnedRecord();
        }
        if (mode != InsertMode.insert &&
            await _exists(_db.studyDailyLogs, row.id.value) &&
            await _ownLog(owner, row.id.value) == null) {
          throw const NotOwnedRecord();
        }
        await _db.into(_db.studyDailyLogs).insert(row, mode: mode);
      },
    ),
  );

  /// Inserts [course] and its first session [log] as ONE record: a cut
  /// leaves neither, an undo takes both back (L2-094).
  Future<void> insertCourseStart(
    OwnerAtWrite owner,
    CoursesCompanion course,
    StudyDailyLogsCompanion log,
  ) => ownedGateWrite<void>(
    _db,
    kind: Kinds042.studyCourseStart,
    op: WriteOp.create,
    recordId: course.id.value,
    owner: owner,
    body: () async {
      await _db
          .into(_db.courses)
          .insert(course.copyWith(ownerRef: Value(owner.rowOwner)));
      await _db.into(_db.studyDailyLogs).insert(log);
    },
  );

  Future<StudyDailyLogData?> _ownLog(OwnerAtWrite owner, String id) =>
      (selectOf(_db, owner, _db.studyDailyLogs)
            ..where((t) => t.id.equals(id) & owner.owns(_db.studyDailyLogs)))
          .getSingleOrNull();

  /// Inserts or replaces one study plan row [row] on a course of [owner].
  Future<bool> putStudyProgram(
    OwnerAtWrite owner,
    StudyProgramsCompanion row,
  ) => ownedOnly(
    ownedGateWrite<void>(
      _db,
      kind: Kinds042.studyProgram,
      op: WriteOp.update,
      recordId: row.id.value,
      owner: owner,
      body: () async {
        if (await _ownCourse(owner, row.courseId.value) == null) {
          throw const NotOwnedRecord();
        }
        final id = row.id.value;
        final own =
            await (selectOf(_db, owner, _db.studyPrograms)..where(
                  (t) => t.id.equals(id) & owner.owns(_db.studyPrograms),
                ))
                .getSingleOrNull();
        if (own == null && await _exists(_db.studyPrograms, id)) {
          throw const NotOwnedRecord();
        }
        await _db.into(_db.studyPrograms).insert(row, mode: InsertMode.replace);
      },
    ),
  );

  /// Saves the weekly plan of [owner] (course id → minutes) in one write.
  /// Courses that are not the owner's active courses are skipped; a value of
  /// 0 or less soft-deletes that course's weekly row. Returns how many rows
  /// carry minutes now.
  Future<int> saveWeeklyPlan(
    OwnerAtWrite owner,
    Map<String, int> minutesByCourse,
    DateTime now,
  ) async {
    final written = await ownedGateWrite<int>(
      _db,
      kind: Kinds042.studyWeekPlan,
      op: WriteOp.update,
      recordId: Kinds042.studyWeekPlanId(owner.scope),
      owner: owner,
      body: () async {
        final courses = await (selectOf(
          _db,
          owner,
          _db.courses,
        )..where((t) => t.deletedAt.isNull() & owner.owns(_db.courses))).get();
        final validIds = {for (final c in courses) c.id};
        final existing =
            await (selectOf(_db, owner, _db.studyPrograms)..where(
                  (t) =>
                      t.scheduledDay.equals(Kinds042.weeklyBucket) &
                      owner.owns(_db.studyPrograms),
                ))
                .get();
        final idByCourse = {for (final r in existing) r.courseId: r.id};
        var n = 0;
        for (final entry in minutesByCourse.entries) {
          if (!validIds.contains(entry.key)) continue;
          final rowId = idByCourse[entry.key];
          if (entry.value <= 0) {
            if (rowId != null) {
              await (updateOf(
                _db,
                owner,
                _db.studyPrograms,
              )..where((t) => t.id.equals(rowId))).write(
                StudyProgramsCompanion(
                  deletedAt: Value(now),
                  updatedAt: Value(now),
                ),
              );
            }
            continue;
          }
          await _db
              .into(_db.studyPrograms)
              .insert(
                StudyProgramsCompanion.insert(
                  id: rowId ?? _uuid.v4(),
                  courseId: entry.key,
                  scheduledDay: Kinds042.weeklyBucket,
                  plannedMinutes: entry.value,
                  createdAt: now,
                  updatedAt: now,
                  deletedAt: const Value(null),
                ),
                mode: InsertMode.insertOrReplace,
              );
          n++;
        }
        return n;
      },
    );
    return written ?? 0;
  }

  /// Writes the education profile [row]. The table has no owner column: its
  /// rows belong to whoever owns the device's bare records, so for anyone
  /// else nothing is written ([NotOwnedRecord]) and another person's profile
  /// is never overwritten.
  Future<void> putEducationProfile(
    OwnerAtWrite owner,
    EducationProfilesCompanion row,
  ) => ownedGateWrite<void>(
    _db,
    kind: Kinds042.educationProfile,
    op: WriteOp.update,
    recordId: '${Kinds042.educationProfilePrefix}${row.userId.value}',
    owner: owner,
    body: () async {
      if (!OwnedBox.ownsBare(owner.scope)) throw const NotOwnedRecord();
      await _db
          .into(_db.educationProfiles)
          .insert(row, mode: InsertMode.replace);
    },
  );
}
