import '../../../domain/repositories/write/cross_module_write_repository.dart';
import '../../database/app_database.dart';
import 'package:drift/drift.dart';

class CrossModuleWriteRepositoryImpl implements CrossModuleWriteRepository {
  final AppDatabase db;
  CrossModuleWriteRepositoryImpl(this.db);

  @override
  Future<void> insertDailyEntry(DailyEntriesCompanion entry) async {
    await db.into(db.dailyEntries).insert(entry, mode: InsertMode.replace);
  }

  @override
  Future<void> insertWeeklySummary(WeeklySummariesCompanion summary) async {
    await db.into(db.weeklySummaries).insert(summary, mode: InsertMode.replace);
  }

  @override
  Future<void> insertMonthlySummary(MonthlySummariesCompanion summary) async {
    await db.into(db.monthlySummaries).insert(summary, mode: InsertMode.replace);
  }
}
