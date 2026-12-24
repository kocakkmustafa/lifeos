// L2-074 — the family "a course with its sessions" (kind
// `study_course_start`) for the tests of the study kind. It is the family the
// education list of L2-042 takes over (patch
// `scratch/2026-12-22-lifeos-orch/t/L2-074-families_042-study_course_start.patch`,
// same read and restore, there with the family's owner mark); until then the
// tests pass it to the gate through `writeFamilies(db, extra: [...])`.
import 'package:drift/drift.dart';
import 'package:lifeos/application/story/kinds/study_story_port.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// `{"course": {...}, "logs": [...], "programs": [...]}` ordered by id, or
/// null when none of it exists. An undo of the first write removes the
/// course with its sessions; the gate refuses it when anything of it changed
/// after the write (a later session, an edit).
class StudyCourseStartFamily implements TxFamily {
  StudyCourseStartFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => kStudyCourseStartKind;

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final course = await (_db.select(
      _db.courses,
    )..where((t) => t.id.equals(recordId))).getSingleOrNull();
    final logs =
        await (_db.select(_db.studyDailyLogs)
              ..where((t) => t.courseId.equals(recordId))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    final programs =
        await (_db.select(_db.studyPrograms)
              ..where((t) => t.courseId.equals(recordId))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    if (course == null && logs.isEmpty && programs.isEmpty) return null;
    return {
      if (course != null) kTxOwnerField: course.ownerRef,
      'course': course?.toJson(),
      'logs': [for (final r in logs) r.toJson()],
      'programs': [for (final r in programs) r.toJson()],
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (_db.delete(
      _db.studyDailyLogs,
    )..where((t) => t.courseId.equals(recordId))).go();
    await (_db.delete(
      _db.studyPrograms,
    )..where((t) => t.courseId.equals(recordId))).go();
    await (_db.delete(_db.courses)..where((t) => t.id.equals(recordId))).go();
    if (state == null) return;
    final course = state['course'];
    if (course is Map) {
      await _db
          .into(_db.courses)
          .insert(CourseData.fromJson(Map<String, dynamic>.from(course)));
    }
    for (final r in _list(state['logs'])) {
      await _db.into(_db.studyDailyLogs).insert(StudyDailyLogData.fromJson(r));
    }
    for (final r in _list(state['programs'])) {
      await _db.into(_db.studyPrograms).insert(StudyProgramData.fromJson(r));
    }
  }
}

List<Map<String, dynamic>> _list(Object? v) => [
  if (v is List)
    for (final r in v) Map<String, dynamic>.from(r as Map),
];
