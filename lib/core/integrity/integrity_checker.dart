import 'package:lifeos/data/database/app_database.dart';

class IntegrityReport {
  final bool isHealthy;
  final String? integrityResult;
  final List<String> foreignKeyViolations;
  final Map<String, int> tableCounts;

  IntegrityReport({
    required this.isHealthy,
    this.integrityResult,
    required this.foreignKeyViolations,
    required this.tableCounts,
  });
}

class IntegrityChecker {
  final AppDatabase _db;

  IntegrityChecker(this._db);

  Future<IntegrityReport> runDeepCheck() async {
    // 1. Run PRAGMA integrity_check
    final integrityResult = await _db.customSelect('PRAGMA integrity_check').getSingle();
    final integrityOk = integrityResult.data['integrity_check'] == 'ok';

    // 2. Run PRAGMA foreign_key_check
    final fkRows = await _db.customSelect('PRAGMA foreign_key_check').get();
    final fkViolations = fkRows.map((r) => 'Table: ${r.data['table']}, Row: ${r.data['rowid']}, Parent: ${r.data['parent']}').toList();

    // 3. Simple table counts for diagnostic report
    final tables = ['health_daily_logs', 'study_daily_logs', 'routines', 'routine_logs'];
    final tableCounts = <String, int>{};
    for (final table in tables) {
      try {
        final count = await _db.customSelect('SELECT COUNT(*) as c FROM $table').getSingle();
        tableCounts[table] = count.data['c'] as int;
      } catch (_) {
        tableCounts[table] = -1;
      }
    }

    return IntegrityReport(
      isHealthy: integrityOk && fkViolations.isEmpty,
      integrityResult: integrityResult.data['integrity_check']?.toString(),
      foreignKeyViolations: fkViolations,
      tableCounts: tableCounts,
    );
  }

  Future<bool> runQuickCheck() async {
    final result = await _db.customSelect('PRAGMA quick_check').getSingle();
    return result.data['quick_check'] == 'ok';
  }
}
