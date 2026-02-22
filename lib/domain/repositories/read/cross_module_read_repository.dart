import '../../../data/models/models.dart';

abstract class CrossModuleReadRepository {
  Future<DailyEntry?> getDailyEntry(String date);
  Future<WeeklySummary?> getWeeklySummary(String weekStart);
  Future<MonthlySummary?> getMonthlySummary(String monthStart);
}
