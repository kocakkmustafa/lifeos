import '../../../data/models/models.dart';

abstract class LifeWriteRepository {
  Future<void> insertLifeProfile(LifeProfilesCompanion profile);
  Future<void> insertDailyAlignmentLog(DailyAlignmentLogsCompanion log);
  Future<void> insertLongTermGoal(LongTermGoalsCompanion goal);
}
