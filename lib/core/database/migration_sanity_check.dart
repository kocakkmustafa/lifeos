import 'package:lifeos/data/database/app_database.dart';

/// Lightweight runtime check that critical tables are accessible after migration.
///
/// Call once after DB open. If any table fails, it indicates a broken migration.
class MigrationSanityCheck {
  final AppDatabase _db;

  MigrationSanityCheck(this._db);

  /// Returns a map of table name → ok/error message.
  Future<Map<String, String>> runAll() async {
    final results = <String, String>{};

    results['app_settings'] =
        await _checkTable(() => _db.select(_db.appSettings).get());
    results['user_profiles'] =
        await _checkTable(() => _db.select(_db.userProfiles).get());
    results['health_profiles'] =
        await _checkTable(() => _db.select(_db.healthProfiles).get());
    results['health_daily_logs'] =
        await _checkTable(() => _db.select(_db.healthDailyLogs).get());
    results['education_profiles'] =
        await _checkTable(() => _db.select(_db.educationProfiles).get());
    results['study_daily_logs'] =
        await _checkTable(() => _db.select(_db.studyDailyLogs).get());
    results['finance_profiles'] =
        await _checkTable(() => _db.select(_db.financeProfiles).get());
    results['finance_transactions'] =
        await _checkTable(() => _db.select(_db.financeTransactions).get());
    results['life_profiles'] =
        await _checkTable(() => _db.select(_db.lifeProfiles).get());
    results['daily_alignment_logs'] =
        await _checkTable(() => _db.select(_db.dailyAlignmentLogs).get());
    results['routines'] =
        await _checkTable(() => _db.select(_db.routines).get());
    results['routine_logs'] =
        await _checkTable(() => _db.select(_db.routineLogs).get());
    results['daily_entries'] =
        await _checkTable(() => _db.select(_db.dailyEntries).get());
    results['daily_status'] =
        await _checkTable(() => _db.select(_db.dailyStatus).get());
    results['weekly_summaries'] =
        await _checkTable(() => _db.select(_db.weeklySummaries).get());
    results['monthly_summaries'] =
        await _checkTable(() => _db.select(_db.monthlySummaries).get());

    return results;
  }

  Future<String> _checkTable(Future<List<dynamic>> Function() query) async {
    try {
      await query();
      return 'ok';
    } catch (e) {
      return 'ERROR: $e';
    }
  }

  /// Quick pass/fail — true if ALL tables accessible.
  Future<bool> isHealthy() async {
    final results = await runAll();
    return results.values.every((v) => v == 'ok');
  }
}
