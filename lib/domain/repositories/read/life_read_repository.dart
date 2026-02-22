import '../../../data/models/models.dart';

abstract class LifeReadRepository {
  Future<LifeProfile?> getLifeProfile(String userId);
  Future<List<LongTermGoal>> getLongTermGoals();
}
