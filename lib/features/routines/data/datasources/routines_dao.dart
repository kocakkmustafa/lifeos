import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'routines_dao.g.dart';

@DriftAccessor(tables: [Routines, TodayChecklist])
class RoutinesDao extends DatabaseAccessor<AppDatabase>
    with _$RoutinesDaoMixin {
  RoutinesDao(super.db);

  // ── Routines ──

  Future<List<Routine>> getActiveRoutines(int userId) =>
      (select(routines)
            ..where((t) => t.userId.equals(userId) & t.isActive.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<List<Routine>> getRoutinesForDashboard(int dashboardId) =>
      (select(routines)
            ..where((t) =>
                t.dashboardId.equals(dashboardId) & t.isActive.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<int> insertRoutine(RoutinesCompanion routine) =>
      into(routines).insert(routine);

  Future<bool> updateRoutine(RoutinesCompanion routine, int id) =>
      (update(routines)..where((t) => t.id.equals(id)))
          .write(routine)
          .then((rows) => rows > 0);

  Future<int> deleteRoutine(int id) =>
      (delete(routines)..where((t) => t.id.equals(id))).go();

  // ── Today Checklist ──

  Future<List<TodayChecklistData>> getTodayChecklist(DateTime date) {
    final dayStart = DateTime.utc(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return (select(todayChecklist)
          ..where((t) => t.date.isBetweenValues(dayStart, dayEnd))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<bool> markComplete(int id) =>
      (update(todayChecklist)..where((t) => t.id.equals(id)))
          .write(TodayChecklistCompanion(
            isCompleted: const Value(true),
            completedAt: Value(DateTime.now().toUtc()),
          ))
          .then((rows) => rows > 0);

  /// Generates daily checklist items from active routines.
  Future<void> generateDailyChecklist(
    int userId,
    DateTime date,
    List<Routine> activeRoutines,
  ) async {
    final dayStart = DateTime.utc(date.year, date.month, date.day);
    for (final routine in activeRoutines) {
      await into(todayChecklist).insert(TodayChecklistCompanion(
        routineId: Value(routine.id),
        date: Value(dayStart),
        isCompleted: const Value(false),
      ));
    }
  }
}
