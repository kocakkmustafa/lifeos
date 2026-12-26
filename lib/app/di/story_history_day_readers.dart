/// L2-080 — the history's readers by kind id:
/// task, routine, habit check, journal entry, study, person.
library;

import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/database/app_database.dart';

Map<String, StoryRecordReader> dayRecordReaders(AppDatabase db) => {};
