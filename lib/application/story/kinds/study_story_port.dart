/// L2-074 — the study kind's port to the education family (L2-042). The
/// write itself is [StudyStoryWrites] (one journaled Drift write through the
/// gate the strip hands over); this port takes the owner once, refuses
/// another owner and reads what the education screens read.
library;

import 'package:lifeos/application/story/kinds/saved_row_change.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/study_story_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

export 'package:lifeos/data/repositories/write/study_story_writes.dart'
    show kStudyCourseStartKind, studyCourseIdOf, studyLogIdOf;

class GateStudyStoryPort implements StudyStoryPort, StudyStoryEditor {
  GateStudyStoryPort(
    AppDatabase db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _writes = StudyStoryWrites(db),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  final StudyStoryWrites _writes;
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
    final w = _write(c, owner);
    final now = _clock().toUtc();
    if (c.op == WriteOp.update) {
      if (c.replaces == null) return _rejected('asked');
      return _writes.updateSession(w, minutes: minutes, day: day, now: now);
    }
    return _writes.writeSession(
      w,
      course: course,
      nameKey: studyNameKey(course),
      keyOf: studyNameKey,
      book: type == StudyType.book,
      minutes: minutes,
      day: day,
      now: now,
    );
  }

  static StudyStoryWrite _write(
    KindWriteContext c,
    OwnerAtWrite owner, {
    String? replaces,
  }) => StudyStoryWrite(
    gate: c.gate,
    owner: owner,
    key: c.key,
    storyRecordId: c.recordId,
    source: c.source,
    occurredAt: c.occurredAt,
    op: c.op,
    replaces: replaces ?? c.replaces,
  );

  @override
  Future<SavedStudy?> saved(String ownerRef, String recordId) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return null;
    final session = await _writes.standingSession(owner, recordId);
    final s = session ?? await _writes.standingStart(owner, recordId);
    if (s == null) return null;
    final (log, course) = s;
    return (
      course: course.name,
      type: course.type == 'book' ? StudyType.book : StudyType.course,
      minutes: log.minutesStudied,
      day: log.date,
      ownCourse: session == null,
    );
  }

  @override
  Future<WriteResult> amend(
    KindWriteContext c, {
    required String course,
    required StudyType type,
    required int minutes,
    required String day,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kStudyForeignOwner);
    final now = _clock().toUtc(), w = _write(c, owner);
    final was = await saved(c.ownerRef, c.recordId);
    if (was == null) return _rejected('gone');
    return savedRowRefusal(
      was.ownCourse
          ? await _writes.amendStart(
              w,
              course: course,
              keyOf: studyNameKey,
              book: type == StudyType.book,
              minutes: minutes,
              day: day,
              now: now,
            )
          : await _writes.updateSession(
              w,
              minutes: minutes,
              day: day,
              now: now,
            ),
    );
  }

  @override
  Future<WriteResult> remove(KindWriteContext c) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kStudyForeignOwner);
    final now = _clock().toUtc(), w = _write(c, owner);
    final was = await saved(c.ownerRef, c.recordId);
    if (was == null) return _rejected('gone');
    if (was.ownCourse) {
      return savedRowRefusal(await _writes.removeStart(w, now: now));
    }
    // The last session on a course the app made takes the course along.
    final made = await _writes.courseMadeBy(owner, c.recordId);
    return savedRowRefusal(
      made == null
          ? await _writes.removeSession(w, now: now)
          : await _writes.removeStart(
              _write(c, owner, replaces: made),
              session: c.recordId,
              now: now,
            ),
    );
  }

  @override
  Future<bool> canReturn(String ownerRef, String recordId) async {
    final owner = _ownerOf(ownerRef);
    return owner != null && !await _writes.courseGoneOf(owner, recordId);
  }

  @override
  Future<Map<String, num>> minutesOn(String ownerRef, String day) async {
    final owner = _ownerOf(ownerRef);
    if (parseStoryDay(day) == null || owner == null) return const {};
    // The education screens' sum, read with the owner taken above.
    final n = await _writes.minutesOn(owner, day);
    return n == 0 ? const {} : {'min': n};
  }

  @override
  Future<List<StudySession>> sessionsOn(String ownerRef, String day) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return const [];
    final logs = await _writes.sessionsOn(owner, day);
    if (logs.isEmpty) return const [];
    final names = {
      for (final c in await _writes.activeCourses(owner)) c.id: c.name,
    };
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
