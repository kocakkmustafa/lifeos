import 'package:drift/drift.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/today/repositories/today_repository.dart';
import 'package:lifeos/data/database/app_database.dart';

class TodayRepositoryImpl implements TodayRepository {
  final AppDatabase _db;

  TodayRepositoryImpl(this._db);

  @override
  Future<bool> hasDailyEntryFlag(String date, String module) async {
    final entries = await (_db.selectOwn(
      _db.dailyEntries,
    )..where((tbl) => tbl.date.equals(date))).get();
    if (entries.isEmpty) return false;
    final entry = entries.first;
    switch (module) {
      case 'health':
        return entry.hasHealthEntry;
      case 'education':
        return entry.hasEducationEntry;
      case 'finance':
        return entry.hasFinanceEntry;
      case 'life':
        return entry.hasLifeEntry;
      default:
        return false;
    }
  }

  @override
  Future<dynamic> getRoutineLog(String routineId, String date) async {
    final logs =
        await (_db.selectOwn(_db.routineLogs)..where(
              (tbl) => tbl.routineId.equals(routineId) & tbl.date.equals(date),
            ))
            .get();
    return logs.isNotEmpty ? logs.first : null;
  }

  @override
  Future<List<dynamic>> getAllConfigs() async {
    return await _db.select(_db.todayCardConfigs).get();
  }

  @override
  Future<void> disableConfig(String id, String reason) async {
    await (_db.update(
      _db.todayCardConfigs,
    )..where((tbl) => tbl.id.equals(id))).write(
      TodayCardConfigsCompanion(
        isEnabled: const Value(false),
        disableReason: Value(reason),
      ),
    );
  }

  @override
  Future<void> updatePosition(String id, int position) async {
    await (_db.update(_db.todayCardConfigs)..where((tbl) => tbl.id.equals(id)))
        .write(TodayCardConfigsCompanion(position: Value(position)));
  }
}
