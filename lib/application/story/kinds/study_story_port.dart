/// L2-074 — the study kind's port to the education family (L2-042). The
/// write itself is [StudyStoryWrites] (one journaled Drift write through the
/// gate the strip hands over); this port takes the owner once, refuses
/// another owner and reads what the education screens read.
library;

import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/study_story_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';

export 'package:lifeos/data/repositories/write/study_story_writes.dart'
    show kStudyCourseStartKind, studyCourseIdOf, studyLogIdOf;

class GateStudyStoryPort implements StudyStoryPort {
  GateStudyStoryPort(
    this._db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _writes = StudyStoryWrites(_db),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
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
    final w = StudyStoryWrite(
      gate: c.gate,
      owner: owner,
      key: c.key,
      storyRecordId: c.recordId,
      source: c.source,
      occurredAt: c.occurredAt,
      op: c.op,
      replaces: c.replaces,
    );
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

  @override
  Future<Map<String, num>> minutesOn(String ownerRef, String day) async {
    final d = parseStoryDay(day);
    if (d == null || _ownerOf(ownerRef) == null) return const {};
    // The education screens' own sum (the active owner's rows).
    final byDay = await StudyLogService(_db).minutesByDay(d, d);
    final n = byDay[day] ?? 0;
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
