import 'package:lifeos/domain/models/life/goal_progress.dart';
import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';

abstract class LifeReadRepository {
  Future<LifeProfile?> getLifeProfile(String userId);
  Future<List<LongTermGoal>> getLongTermGoals();

  /// L2-084: the kept progress steps of the person's goals, newest first.
  Future<List<GoalProgress>> getGoalProgress();

  /// Paginated fetch for life daily logs.
  Future<List<LifeDailyLog>> getLifeDailyLogsPaginated({
    required int limit,
    String? lastDate,
  });
}
