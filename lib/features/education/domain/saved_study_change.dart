/// L2-080 — corrects or deletes ONE saved study session by its own id, from
/// the list that shows it, and takes that change back. The same journaled
/// writes as the story's; a course that was made with the session goes and
/// comes back with it, unless something else is kept on it.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart'
    show studyNameKey;
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/study_story_writes.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:uuid/uuid.dart';

/// The course that went with a session: its name, and the other courses of
/// that name standing then.
typedef _Went = ({String name, Set<String> stood});

/// Made at the tap: it stays with the account whose list was tapped.
class SavedStudyChange {
  SavedStudyChange(AppDatabase db, {required this._changed})
    : _writes = StudyStoryWrites(db),
      _tapped = OwnerAtWrite.now().ownerRef;

  final StudyStoryWrites _writes;
  final String _tapped;

  /// Told after a change stands, so that open screens read again.
  final void Function() _changed;

  static const _uuid = Uuid();

  /// One session is at most a day long.
  static const maxMinutes = 1440;

  /// The store keeps whole minutes: a part of one is refused, never rounded.
  Future<RecordChangeAnswer> correct(String id, double minutes) =>
      minutes <= 0 || minutes > maxMinutes || minutes % 1 != 0
      ? Future.value(const RecordChangeAnswer.notDone())
      : _change(id, WriteOp.update, (w) async {
          final now = DateTime.now().toUtc();
          final was = await _writes.standingSession(w(id).owner, id);
          if (was == null) return null;
          return (
            result: await _writes.updateSession(
              w(id),
              minutes: minutes.toInt(),
              day: was.$1.date,
              now: now,
            ),
            stood: true,
            went: null,
          );
        });

  Future<RecordChangeAnswer> delete(String id) =>
      _change(id, WriteOp.delete, (w) async {
        final now = DateTime.now().toUtc();
        final owner = w(id).owner;
        final stood = await _writes.courseStandsOf(owner, id);
        // Alone unless the course goes too: what is done on the course later
        // is then no reason to refuse the undo.
        final course = await _writes.courseGoingWith(owner, id);
        return (
          result: course == null
              ? await _writes.removeSession(w(id), now: now)
              : await _writes.removeStart(w(course.id), session: id, now: now),
          stood: stood,
          went: course == null
              ? null
              : (name: course.name, stood: await _sameKey(owner, course)),
        );
      });

  /// The other courses standing now that read as [course]'s name.
  Future<Set<String>> _sameKey(OwnerAtWrite owner, CourseData course) async {
    final key = studyNameKey(course.name);
    return {
      for (final c in await _writes.activeCourses(owner))
        if (c.id != course.id && studyNameKey(c.name) == key) c.id,
    };
  }

  /// The gate and the owner while the account of the tap is still in.
  (JournaledWriter, OwnerAtWrite)? _now() {
    final gate = JournaledWriters.current;
    final owner = OwnerAtWrite.now();
    return gate == null || owner.ownerRef != _tapped ? null : (gate, owner);
  }

  Future<RecordChangeAnswer> _change(
    String id,
    WriteOp op,
    Future<({WriteResult result, bool stood, _Went? went})?> Function(
      StudyStoryWrite Function(String replaces) w,
    )
    write,
  ) => AccountSwitchBarrier.hold(
    () => RecordErasureHook.guard([id], () async {
      const no = RecordChangeAnswer.notDone();
      final at = _now();
      if (at == null) return no;
      final (gate, owner) = at;
      final key = 'list-study-${_uuid.v4()}';
      final done = await write(
        (replaces) => StudyStoryWrite(
          gate: gate,
          owner: owner,
          key: key,
          storyRecordId: id,
          source: WriteSource.ui,
          occurredAt: DateTime.now(),
          op: op,
          replaces: replaces,
        ),
      );
      final journalId = done?.result.journalId;
      if (done == null || !done.result.ok || journalId == null) return no;
      _changed();
      return RecordChangeAnswer(
        RecordChange.done,
        undo: () => _undo(id, journalId, stood: done.stood, went: done.went),
      );
    }),
  );

  Future<RecordChange> _undo(
    String id,
    String journalId, {
    required bool stood,
    required _Went? went,
  }) => AccountSwitchBarrier.hold(
    () => RecordErasureHook.guard([id], () async {
      final at = _now();
      if (at == null) return RecordChange.notDone;
      final (gate, owner) = at;
      if (went != null) {
        // Not two of one name: a course made since, or one spelled the same.
        // One spelled differently that stood before is no reason.
        final name = studyNameKey(went.name), spelled = spelledKey(went.name);
        for (final c in await _writes.activeCourses(owner)) {
          if (studyNameKey(c.name) == name &&
              (!went.stood.contains(c.id) || spelledKey(c.name) == spelled)) {
            return RecordChange.changedSince;
          }
        }
      } else if (stood && !await _writes.courseStandsOf(owner, id)) {
        // A session does not come back under a course deleted since; one whose
        // course was gone before comes back as it was.
        return RecordChange.changedSince;
      }
      final r = await gate.undo(journalId, ownerRef: owner.ownerRef);
      switch (r.status) {
        case UndoStatus.undone:
        case UndoStatus.duplicate:
          _changed();
          return RecordChange.done;
        case UndoStatus.interfered:
          return RecordChange.changedSince;
        case UndoStatus.foreignOwner:
        case UndoStatus.expired:
        case UndoStatus.unknown:
        case UndoStatus.failed:
          return RecordChange.notDone;
      }
    }),
  );
}
