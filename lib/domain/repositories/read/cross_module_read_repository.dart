import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/models/cross_module/legacy_weekly_summary.dart';
import 'package:lifeos/domain/models/cross_module/legacy_monthly_summary.dart';

abstract class CrossModuleReadRepository {
  Future<DailyEntry?> getDailyEntry(String date);
  Future<LegacyWeeklySummary?> getWeeklySummary(String weekStart);
  Future<LegacyMonthlySummary?> getMonthlySummary(String monthStart);
}
