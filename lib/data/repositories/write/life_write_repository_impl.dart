import '../../../domain/repositories/write/life_write_repository.dart';
import '../../database/app_database.dart';
import 'package:drift/drift.dart';

class LifeWriteRepositoryImpl implements LifeWriteRepository {
  final AppDatabase db;
  LifeWriteRepositoryImpl(this.db);

  @override
  Future<void> insertLifeProfile(LifeProfilesCompanion profile) async {
    await db.into(db.lifeProfiles).insert(profile, mode: InsertMode.replace);
  }

  @override
  Future<void> insertDailyAlignmentLog(DailyAlignmentLogsCompanion log) async {
    await db.into(db.dailyAlignmentLogs).insert(log, mode: InsertMode.replace);
  }

  @override
  Future<void> insertLongTermGoal(LongTermGoalsCompanion goal) async {
    await db.into(db.longTermGoals).insert(goal, mode: InsertMode.replace);
  }
}
