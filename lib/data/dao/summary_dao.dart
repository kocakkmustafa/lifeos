import 'package:drift/drift.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/data/tables/weekly_summaries.dart';
import 'package:lifeos/data/tables/monthly_summaries.dart';

part 'summary_dao.g.dart';

@DriftAccessor(tables: [WeeklySummaries, MonthlySummaries])
class SummaryDao extends DatabaseAccessor<AppDatabase> with _$SummaryDaoMixin {
  SummaryDao(super.db);

  Future<int> insertWeeklySummary(WeeklySummariesCompanion summary) =>
      into(weeklySummaries).insertOnConflictUpdate(summary);

  Future<int> insertMonthlySummary(MonthlySummariesCompanion summary) =>
      into(monthlySummaries).insertOnConflictUpdate(summary);

  Future<List<MonthlySummary>> getMonthlySummariesForYear(int year) =>
      (select(monthlySummaries)
            ..where((t) => t.year.equals(year))
            ..orderBy([(t) => OrderingTerm.asc(t.month)]))
          .get();

  Future<List<MonthlySummary>> getMonthlySummariesSinceYear(int year) =>
      (select(monthlySummaries)
            ..where((t) => t.year.isBiggerOrEqualValue(year))
            ..orderBy([(t) => OrderingTerm.asc(t.month)]))
          .get();

  Future<List<WeeklySummary>> getWeeklySummariesForMonth(int year, int month) {
    // Basic grouping rule assuming period start or end is in the month
    // since we index unix timestamps.
    final startDate = DateTime.utc(year, month, 1).millisecondsSinceEpoch;
    // Rough calc of end of month millis
    final endDate = DateTime.utc(year, month + 1, 1)
        .subtract(const Duration(milliseconds: 1))
        .millisecondsSinceEpoch;

    return (select(weeklySummaries)
          ..where((t) =>
              t.periodEnd.isBetweenValues(startDate, endDate) |
              t.periodStart.isBetweenValues(startDate, endDate))
          ..orderBy([(t) => OrderingTerm.asc(t.isoWeek)]))
        .get();
  }

  Future<void> deleteWeeklySummary(int year, int isoWeek) {
    return (delete(weeklySummaries)
          ..where((t) => t.year.equals(year) & t.isoWeek.equals(isoWeek)))
        .go();
  }

  Future<void> deleteMonthlySummary(int year, int month) {
    return (delete(monthlySummaries)
          ..where((t) => t.year.equals(year) & t.month.equals(month)))
        .go();
  }
}
