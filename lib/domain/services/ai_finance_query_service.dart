import '../../data/dao/summary_dao.dart';
import '../../data/db/app_database.dart';

class AiFinanceQueryService {
  final SummaryDao summaryDao;

  AiFinanceQueryService(this.summaryDao);

  /// AI Access Policy: Only retrieve prepared summaries avoiding raw data parsing natively.
  Future<List<MonthlySummary>> getYearSince(DateTime date) async {
    return (summaryDao.select(summaryDao.db.monthlySummaries)
          ..where((t) => t.year.isBiggerOrEqualValue(date.year))
          ..orderBy([(t) => OrderingTerm.asc(t.month)]))
        .get();
  }

  Future<List<WeeklySummary>> getCurrentMonthWeekly(int year, int month) async {
    // Queries weekly records overlapping the targeted month bounds defined by DAOs rules.
    return summaryDao.getWeeklySummariesForMonth(year, month);
  }
}
