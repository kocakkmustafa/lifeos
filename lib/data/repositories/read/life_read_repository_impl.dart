import 'package:drift/drift.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/repositories/read/life_read_repository.dart';
import 'package:lifeos/data/database/app_database.dart' as db;
import 'package:lifeos/data/mappers/life/life_mappers.dart';
import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';

class LifeReadRepositoryImpl implements LifeReadRepository {
  final db.AppDatabase _db;
  LifeReadRepositoryImpl(this._db);

  @override
  Future<LifeProfile?> getLifeProfile(String userId) async {
    final data =
        await (_db.select(_db.lifeProfiles)
              ..where((t) => t.userId.equals(userId))
              ..where((t) => t.deletedAt.isNull()))
            .getSingleOrNull();
    return data != null ? LifeProfileMapper.fromData(data) : null;
  }

  @override
  Future<List<LongTermGoal>> getLongTermGoals() async {
    final data = await (_db.selectOwn(
      _db.longTermGoals,
    )..where((t) => t.deletedAt.isNull())).get();
    return data.map<LongTermGoal>(LongTermGoalMapper.fromData).toList();
  }

  @override
  Future<List<LifeDailyLog>> getLifeDailyLogsPaginated({
    required int limit,
    String? lastDate,
  }) async {
    final query = _db.selectOwn(_db.dailyAlignmentLogs)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ])
      ..limit(limit);

    if (lastDate != null) {
      // Assuming lastDate is an ISO string mapped against createdAt.
      query.where(
        (t) => t.createdAt.isSmallerThanValue(DateTime.parse(lastDate)),
      );
    }

    final results = await query.get();
    return results.map<LifeDailyLog>(DailyAlignmentLogMapper.fromData).toList();
  }
}
