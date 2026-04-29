import 'package:drift/drift.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/data/tables/asset_goals.dart';

part 'goal_dao.g.dart';

@DriftAccessor(tables: [AssetGoals])
class GoalDao extends DatabaseAccessor<AppDatabase> with _$GoalDaoMixin {
  GoalDao(super.db);

  Future<int> upsertGoal(AssetGoalsCompanion goal) =>
      into(assetGoals).insertOnConflictUpdate(goal);

  Future<List<AssetGoal>> getActiveGoals(int dateMs) => (select(assetGoals)
        ..where((t) =>
            t.startDate.isSmallerOrEqualValue(dateMs) &
            t.endDate.isBiggerOrEqualValue(dateMs)))
      .get();
}
