/// L2-080 — reads the records of the day a story saved back for the history:
/// task, routine and its logs, habit check, study, journal entry and person,
/// through the ports the kinds write with. A deleted, a missing or another
/// owner's record reads as null.
library;

import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract class _DayReader extends StoryRowReader {
  const _DayReader();

  @override
  Set<WriteOp> get ops => const {WriteOp.update, WriteOp.delete};
}

class TaskRecordReader extends _DayReader {
  const TaskRecordReader({this.clock = DateTime.now});
  final DateTime Function() clock;

  @override
  Set<String> editable(Proposal now) => const {'title', 'state', 'day'};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final Object? port = TaskStoryPorts.current;
    final t = port is TaskStoryEditor
        ? await port.saved(ownerRef, recordId)
        : null;
    return t == null
        ? null
        : TaskProposal.saved(
            title: t.title,
            state: t.done ? TaskState.done : TaskState.open,
            day: t.day,
            week: t.done ? null : t.week,
            now: clock(),
          );
  }
}

/// A log of a routine, or the routine a story made.
class RoutineRecordReader extends _DayReader {
  const RoutineRecordReader({this.clock = DateTime.now});
  final DateTime Function() clock;

  /// The routine of a log is not moved, and the weekdays of a routine have
  /// no form: both stay.
  @override
  Set<String> editable(Proposal now) => {
    for (final f in now.fields)
      if (f.key != 'routine' && f.key != 'days') f.key,
  };

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final Object? port = RoutineStoryPorts.current;
    if (port is! RoutineStoryEditor) return null;
    final log = await port.savedLog(ownerRef, recordId);
    if (log != null) return RoutineLogProposal.saved(log, clock());
    final routine = await port.savedRoutine(ownerRef, recordId);
    return routine == null ? null : RoutinePlanProposal.saved(routine);
  }
}

class HabitCheckRecordReader extends _DayReader {
  const HabitCheckRecordReader();

  @override
  Set<String> editable(Proposal now) => const {'state', 'day'};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final Object? port = HabitCheckPorts.current;
    return port is HabitCheckEditor ? port.saved(ownerRef, recordId) : null;
  }
}

class StudyRecordReader extends _DayReader {
  const StudyRecordReader({this.clock = DateTime.now});
  final DateTime Function() clock;

  /// The name and the type belong to the course: only one the story made
  /// with this session is changed by it.
  @override
  Set<String> editable(Proposal now) => {
    if (now is StudyProposal && now.ownCourse) ...{'course', 'type'},
    'minutes',
    'day',
  };

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final Object? port = StudyStoryPorts.current;
    final s = port is StudyStoryEditor
        ? await port.saved(ownerRef, recordId)
        : null;
    if (s == null) return null;
    return StudyProposal.saved(s, clock());
  }

  @override
  Future<bool> canReturn(String ownerRef, String recordId) async {
    final Object? port = StudyStoryPorts.current;
    return port is! StudyStoryEditor ||
        await port.canReturn(ownerRef, recordId);
  }
}

class JournalEntryRecordReader extends _DayReader {
  const JournalEntryRecordReader();

  @override
  Set<String> editable(Proposal now) => const {'text', 'day'};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final Object? port = JournalEntryPorts.current;
    return port is JournalEntryEditor ? port.saved(ownerRef, recordId) : null;
  }
}

/// What a story said of a person, on the card that holds it.
class PersonRecordReader extends _DayReader {
  const PersonRecordReader();

  @override
  Set<String> editable(Proposal now) =>
      now is PersonProposal ? now.changeable : const {};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final Object? port = PersonStoryPorts.current;
    return port is PersonStoryEditor ? port.saved(ownerRef, recordId) : null;
  }
}
