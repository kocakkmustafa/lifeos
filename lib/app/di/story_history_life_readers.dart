/// L2-080 — the history's readers by kind id:
/// tracker, category, plan, life plan, progress, thing, reminder.
library;

import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/life_record_readers.dart';

/// The readers go through the ports the kinds write with, so they need no
/// handle of their own; a kind without a bound port reads nothing.
Map<String, StoryRecordReader> lifeRecordReaders(AppDatabase db) => {
  TrackerKind.kindId: const TrackerRecordReader(),
  CategoryKind.kindId: const CategoryRecordReader(),
  PlanKind.kindId: const PlanRecordReader(),
  LifePlanKind.kindId: const LifePlanRecordReader(),
  LifePlanProgressKind.kindId: const LifePlanProgressRecordReader(),
  assetKindId: const AssetRecordReader(),
};
