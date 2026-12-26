/// L2-080 — the history's readers by kind id:
/// task, routine, habit check, journal entry, study, person.
library;

import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/day_record_readers.dart';

/// Each reader asks the port its kind writes with, bound over [db].
Map<String, StoryRecordReader> dayRecordReaders(AppDatabase db) => const {
  TaskKind.kindId: TaskRecordReader(),
  RoutineKind.kindId: RoutineRecordReader(),
  HabitCheckKind.kindId: HabitCheckRecordReader(),
  JournalEntryKind.kindId: JournalEntryRecordReader(),
  StudyKind.kindId: StudyRecordReader(),
  PersonKind.kindId: PersonRecordReader(),
};
