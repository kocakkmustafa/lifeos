import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';

abstract class LifeReadRepository {
  Future<LifeProfile?> getLifeProfile(String userId);
  Future<List<LongTermGoal>> getLongTermGoals();

  /// Paginated fetch for life daily logs.
  Future<List<LifeDailyLog>> getLifeDailyLogsPaginated({
    required int limit,
    String? lastDate,
  });
}
