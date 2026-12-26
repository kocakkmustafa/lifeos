/// L2-080 — the history's readers by kind id:
/// tracker, category, plan, life plan, progress, thing, reminder.
library;

import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/database/app_database.dart';

Map<String, StoryRecordReader> lifeRecordReaders(AppDatabase db) => {};
