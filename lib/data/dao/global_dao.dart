import 'package:drift/drift.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/data/tables/global/tracker_definitions_table.dart';
import 'package:lifeos/data/tables/global/routine_templates_table.dart';
import 'package:lifeos/data/tables/global/routine_schedules_table.dart';
import 'package:lifeos/data/tables/global/routine_tracker_links_table.dart';
import 'package:lifeos/data/tables/global/goals_table.dart';
import 'package:lifeos/data/tables/global/tracker_entries_table.dart';

part 'global_dao.g.dart';

@DriftAccessor(tables: [
  TrackerDefinitions,
  RoutineTemplates,
  RoutineSchedules,
  RoutineTrackerLinks,
  Goals,
  TrackerEntries,
])
class GlobalDao extends DatabaseAccessor<AppDatabase> with _$GlobalDaoMixin {
  GlobalDao(AppDatabase db) : super(db);

  // Tracker Definitions
  Future<List<TrackerDefinitionRow>> getAllTrackerDefinitions() =>
      select(trackerDefinitions).get();
  Future<int> insertTrackerDefinition(TrackerDefinitionsCompanion d) =>
      into(trackerDefinitions).insert(d);

  // Routine Templates
  Future<List<RoutineTemplateRow>> getAllRoutineTemplates() =>
      select(routineTemplates).get();
  Future<int> insertRoutineTemplate(RoutineTemplatesCompanion r) =>
      into(routineTemplates).insert(r);

  // Routine Schedules
  Future<List<RoutineScheduleRow>> getAllRoutineSchedules() =>
      select(routineSchedules).get();
  Future<int> insertRoutineSchedule(RoutineSchedulesCompanion s) =>
      into(routineSchedules).insert(s);

  // Routine Tracker Links
  Future<List<RoutineTrackerLinkRow>> getAllRoutineTrackerLinks() =>
      select(routineTrackerLinks).get();
  Future<int> insertRoutineTrackerLink(RoutineTrackerLinksCompanion l) =>
      into(routineTrackerLinks).insert(l);

  // Goals
  Future<List<GoalRow>> getAllGoals() => select(goals).get();
  Future<int> insertGoal(GoalsCompanion g) => into(goals).insert(g);

  // Tracker Entries
  Future<List<TrackerEntryRow>> getAllTrackerEntries() =>
      select(trackerEntries).get();
  Future<int> insertTrackerEntry(TrackerEntriesCompanion e) =>
      into(trackerEntries).insert(e);

  // Find active routines for a week mask (bitwise AND)
  Future<List<RoutineScheduleRow>> getActiveSchedulesForDay(int dayMask) {
    return (select(routineSchedules)
          ..where((s) => s.isEnabled.equals(true))
          // Bitwise AND in drift:
          ..where((s) => s.weekMask
              .bitwiseAnd(Variable<int>(dayMask))
              .isBiggerThanValue(0)))
        .get();
  }
}
