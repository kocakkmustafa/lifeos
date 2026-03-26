import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/models/cross_module/legacy_weekly_summary.dart';
import 'package:lifeos/domain/models/cross_module/legacy_monthly_summary.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';

abstract class CrossModuleWriteRepository {
  Future<void> insertDailyEntry(DailyEntry entry);
  Future<void> insertWeeklySummary(LegacyWeeklySummary summary);
  Future<void> insertMonthlySummary(LegacyMonthlySummary summary);
  Future<void> upsertRoutineLogsBatch(List<RoutineLog> logs);
}
