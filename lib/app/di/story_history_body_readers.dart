/// L2-080 — the history's readers by kind id:
/// workout, meal, body measure, pulse, blood pressure.
library;

import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/story/body_record_readers.dart';

/// These records are kept in the encrypted boxes of the health screens, not
/// in the main database. Pulse and blood pressure are one kind.
Map<String, StoryRecordReader> bodyRecordReaders(AppDatabase db) => const {
  WorkoutKind.kindId: WorkoutRecordReader(),
  MealKind.kindId: MealRecordReader(),
  BodyKind.kindId: BodyRecordReader(),
  VitalsKind.kindId: VitalsRecordReader(),
};
