import '../../../domain/repositories/read/life_read_repository.dart';
import '../../database/app_database.dart';
import '../../models/models.dart';

class LifeReadRepositoryImpl implements LifeReadRepository {
  final AppDatabase db;
  LifeReadRepositoryImpl(this.db);

  @override
  Future<LifeProfile?> getLifeProfile(String userId) async {
    return (db.select(db.lifeProfiles)..where((t) => t.userId.equals(userId))).getSingleOrNull();
  }

  @override
  Future<List<LongTermGoal>> getLongTermGoals() async {
    return db.select(db.longTermGoals).get();
  }
}
