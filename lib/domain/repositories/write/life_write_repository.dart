import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';

abstract class LifeWriteRepository {
  Future<void> insertLifeProfile(LifeProfile profile);
  Future<void> insertDailyAlignmentLog(DailyAlignmentLog log);
  Future<void> insertLongTermGoal(LongTermGoal goal);
}
