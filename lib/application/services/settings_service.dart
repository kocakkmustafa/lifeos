import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/data/dao/global_dao.dart';
import 'package:lifeos/data/db/app_database.dart';

class SettingsService {
  final GlobalDao dao;
  final uuid = const Uuid();

  SettingsService(this.dao);

  Future<List<RoutineTemplateRow>> getAllRoutineTemplates() =>
      dao.getAllRoutineTemplates();
  Future<List<RoutineScheduleRow>> getAllRoutineSchedules() =>
      dao.getAllRoutineSchedules();
  Future<List<RoutineTrackerLinkRow>> getAllRoutineTrackerLinks() =>
      dao.getAllRoutineTrackerLinks();
  Future<List<TrackerDefinitionRow>> getAllTrackerDefinitions() =>
      dao.getAllTrackerDefinitions();
  Future<List<GoalRow>> getAllGoals() => dao.getAllGoals();

  Future<void> toggleRoutine(String routineId, bool isEnabled,
      List<RoutineScheduleRow> currentSchedules) async {
    final schedule = currentSchedules.firstWhere(
      (s) => s.routineId == routineId,
      orElse: () => RoutineScheduleRow(
        id: uuid.v4(),
        routineId: routineId,
        weekMask: 127,
        isEnabled: isEnabled,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        deletedAt: null,
        dirty: true,
        version: 1,
      ),
    );

    final isNew = !currentSchedules.any((s) => s.routineId == routineId);

    if (isNew) {
      await dao.insertRoutineSchedule(RoutineSchedulesCompanion.insert(
        id: Value(schedule.id),
        routineId: schedule.routineId,
        weekMask: schedule.weekMask,
        isEnabled: Value(isEnabled),
      ));
    } else {
      await dao.db
          .update(dao.db.routineSchedules)
          .replace(schedule.copyWith(isEnabled: isEnabled));
    }
  }

  Future<void> updateWeekMask(String scheduleId, int newMask,
      List<RoutineScheduleRow> schedules) async {
    final schedule = schedules.firstWhere((s) => s.id == scheduleId);
    await dao.db
        .update(dao.db.routineSchedules)
        .replace(schedule.copyWith(weekMask: newMask));
  }

  Future<void> updateTarget(String linkId, double newTarget,
      List<RoutineTrackerLinkRow> links) async {
    final link = links.firstWhere((l) => l.id == linkId);
    await dao.db
        .update(dao.db.routineTrackerLinks)
        .replace(link.copyWith(targetValue: Value(newTarget)));
  }

  Future<void> addGoal(String title, String goalType, double? targetValue,
      String moduleName) async {
    await dao.insertGoal(GoalsCompanion.insert(
      id: Value(uuid.v4()),
      module: moduleName,
      title: title,
      goalType: goalType,
      targetValue: Value(targetValue),
    ));
  }

  Future<void> updateGoal(
      GoalRow goal, String title, double? targetValue) async {
    await dao.db.update(dao.db.goals).replace(goal.copyWith(
          title: title,
          targetValue: Value(targetValue),
        ));
  }

  Future<void> deleteGoal(GoalRow goal) async {
    await dao.db
        .update(dao.db.goals)
        .replace(goal.copyWith(deletedAt: Value(DateTime.now())));
  }
}
