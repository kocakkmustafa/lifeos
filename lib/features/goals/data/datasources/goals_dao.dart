import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'goals_dao.g.dart';

@DriftAccessor(tables: [Goals])
class GoalsDao extends DatabaseAccessor<AppDatabase> with _$GoalsDaoMixin {
  GoalsDao(super.db);

  Future<List<Goal>> getActiveGoals(int userId) =>
      (select(goals)
            ..where(
                (t) => t.userId.equals(userId) & t.isCompleted.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.deadline)]))
          .get();

  Future<int> insertGoal(GoalsCompanion goal) => into(goals).insert(goal);

  Future<bool> toggleComplete(int id, bool complete) =>
      (update(goals)..where((t) => t.id.equals(id)))
          .write(GoalsCompanion(isCompleted: Value(complete)))
          .then((r) => r > 0);
}
