import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/repositories/read/cross_module_read_repository.dart';
import 'package:lifeos/data/database/app_database.dart' as db;
import 'package:lifeos/data/mappers/cross_module/cross_module_mappers.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/models/cross_module/legacy_weekly_summary.dart';
import 'package:lifeos/domain/models/cross_module/legacy_monthly_summary.dart';

class CrossModuleReadRepositoryImpl implements CrossModuleReadRepository {
  final db.AppDatabase _db;
  CrossModuleReadRepositoryImpl(this._db);

  @override
  Future<DailyEntry?> getDailyEntry(String date) async {
    final data =
        await (_db.selectOwn(_db.dailyEntries)
              ..where((t) => t.date.equals(date))
              ..where((t) => t.deletedAt.isNull()))
            .getSingleOrNull();
    return data != null ? DailyEntryMapper.fromData(data) : null;
  }

  @override
  Future<LegacyWeeklySummary?> getWeeklySummary(String weekStart) async {
    final data = await (_db.select(
      _db.legacyWeeklySummaries,
    )..where((t) => t.weekStart.equals(weekStart))).getSingleOrNull();
    return data != null ? LegacyWeeklySummaryMapper.fromData(data) : null;
  }

  @override
  Future<LegacyMonthlySummary?> getMonthlySummary(String monthStart) async {
    final data = await (_db.select(
      _db.legacyMonthlySummaries,
    )..where((t) => t.monthStart.equals(monthStart))).getSingleOrNull();
    return data != null ? LegacyMonthlySummaryMapper.fromData(data) : null;
  }
}
