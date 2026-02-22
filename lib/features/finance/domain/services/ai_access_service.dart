import '../../data/db/app_database.dart';

class AiAccessService {
  final AppDatabase db;

  AiAccessService(this.db);

  /// AI Access Policy: Only retrieve prepared summaries.
  Future<List<MonthlySummary>> getYearlySummaries(int year) async {
    return (db.select(db.monthlySummaries)
          ..where((t) => t.year.equals(year))
          ..orderBy([(t) => OrderingTerm.asc(t.month)]))
        .get();
  }

  Future<List<WeeklySummary>> getCurrentMonthWeekly() async {
    final now = DateTime.now();
    // Simplified logic to represent "current month" weeks.
    // Assuming week numbers approximate current month.
    return (db.select(db.weeklySummaries)
          ..where((t) => t.year.equals(now.year))
          ..orderBy([(t) => OrderingTerm.desc(t.weekNumber)])
          ..limit(4)) // Just grabbing last 4 as rough "month"
        .get();
  }
}
