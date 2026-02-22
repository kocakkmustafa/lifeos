import '../../../domain/repositories/read/cross_module_read_repository.dart';
import '../../database/app_database.dart';
import '../../models/models.dart';

class CrossModuleReadRepositoryImpl implements CrossModuleReadRepository {
  final AppDatabase db;
  CrossModuleReadRepositoryImpl(this.db);

  @override
  Future<DailyEntry?> getDailyEntry(String date) async {
    return (db.select(db.dailyEntries)..where((t) => t.date.equals(date))).getSingleOrNull();
  }

  @override
  Future<WeeklySummary?> getWeeklySummary(String weekStart) async {
    return (db.select(db.weeklySummaries)..where((t) => t.weekStart.equals(weekStart))).getSingleOrNull();
  }

  @override
  Future<MonthlySummary?> getMonthlySummary(String monthStart) async {
    return (db.select(db.monthlySummaries)..where((t) => t.monthStart.equals(monthStart))).getSingleOrNull();
  }
}
