import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'habits_dao.g.dart';

@DriftAccessor(tables: [Habits, HabitLogs])
class HabitsDao extends DatabaseAccessor<AppDatabase> with _$HabitsDaoMixin {
  HabitsDao(super.db);

  Future<List<Habit>> getActiveHabits(int userId) =>
      (select(habits)
            ..where((t) => t.userId.equals(userId) & t.isActive.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<int> insertHabit(HabitsCompanion habit) =>
      into(habits).insert(habit);

  Future<int> logHabit(HabitLogsCompanion log) =>
      into(habitLogs).insert(log);

  Future<List<HabitLog>> getHabitLogs(int habitId, DateTime start, DateTime end) =>
      (select(habitLogs)
            ..where((t) =>
                t.habitId.equals(habitId) &
                t.performedAt.isBiggerOrEqualValue(start) &
                t.performedAt.isSmallerOrEqualValue(end)))
          .get();

  /// Returns logs for all habits of a user in the given range.
  Future<List<HabitLog>> getAllLogs(
      List<int> habitIds, DateTime start, DateTime end) =>
      (select(habitLogs)
            ..where((t) =>
                t.habitId.isIn(habitIds) &
                t.performedAt.isBiggerOrEqualValue(start) &
                t.performedAt.isSmallerOrEqualValue(end)))
          .get();
}
