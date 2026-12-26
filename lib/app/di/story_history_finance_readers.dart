/// L2-080 — the history's readers by kind id:
/// budget, savings goal, subscription, holding, category rule.
library;

import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/database/app_database.dart';

Map<String, StoryRecordReader> financeRecordReaders(AppDatabase db) => {};
