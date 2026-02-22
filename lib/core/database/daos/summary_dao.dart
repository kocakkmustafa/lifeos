import 'package:drift/drift.dart';
import '../app_database.dart';

class SummaryDao {
  final AppDatabase db;
  SummaryDao(this.db);

  Future<List<WeeklySummary>> getWeeklySummariesForMonth(int year, int month) => db.select(db.weeklySummaries).get();
  
  Future<List<MonthlySummary>> getMonthlySummariesForYear(int year) => 
      (db.select(db.monthlySummaries)..where((tbl) => tbl.year.equals(year))).get();

  Future<int> insertMonthlySummary(MonthlySummariesCompanion summary) => db.into(db.monthlySummaries).insert(summary);
}
