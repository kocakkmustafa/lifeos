import '../../../data/models/models.dart';

abstract class CrossModuleWriteRepository {
  Future<void> insertDailyEntry(DailyEntriesCompanion entry);
  Future<void> insertWeeklySummary(WeeklySummariesCompanion summary);
  Future<void> insertMonthlySummary(MonthlySummariesCompanion summary);
}
