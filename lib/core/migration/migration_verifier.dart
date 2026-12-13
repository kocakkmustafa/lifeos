import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Verification result for a single check.
class VerificationCheck {
  final String name;
  final bool passed;
  final String? detail;

  const VerificationCheck({
    required this.name,
    required this.passed,
    this.detail,
  });

  @override
  String toString() =>
      '$name: ${passed ? "✓" : "✗"}'
      '${detail != null ? " ($detail)" : ""}';
}

/// Aggregated verification result.
class VerificationResult {
  final List<VerificationCheck> checks;
  final DateTime timestamp;

  VerificationResult({required this.checks}) : timestamp = DateTime.now();

  bool get allPassed => checks.every((c) => c.passed);
  List<VerificationCheck> get failures =>
      checks.where((c) => !c.passed).toList();

  @override
  String toString() {
    final passed = checks.where((c) => c.passed).length;
    return 'Verification: $passed/${checks.length} passed'
        '${failures.isNotEmpty ? "\nFailures:\n${failures.join("\n")}" : ""}';
  }
}

/// Post-migration integrity verifier.
///
/// Two modes:
/// - **Minimal** (release): row counts + PRAGMA foreign_key_check
/// - **Deep** (debug): minimal + app-level invariant checks
class MigrationVerifier {
  final AppDatabase source;
  final AppDatabase target;

  MigrationVerifier({required this.source, required this.target});

  /// Run minimal verification (suitable for release builds).
  Future<VerificationResult> runMinimal() async {
    final checks = <VerificationCheck>[];

    // 1. Row count comparison for every table
    for (final table in source.allTables) {
      final tableName = table.actualTableName;

      try {
        final srcQuery = source.selectOnly(table)..addColumns([countAll()]);
        final srcResult = await srcQuery.getSingle();
        final srcCount = srcResult.read(countAll()) ?? 0;

        final tgtQuery = target.selectOnly(table)..addColumns([countAll()]);
        final tgtResult = await tgtQuery.getSingle();
        final tgtCount = tgtResult.read(countAll()) ?? 0;

        checks.add(
          VerificationCheck(
            name: 'row_count:$tableName',
            passed: srcCount == tgtCount,
            detail: 'source=$srcCount, target=$tgtCount',
          ),
        );
      } catch (e) {
        checks.add(
          VerificationCheck(
            name: 'row_count:$tableName',
            passed: false,
            detail: 'ERROR: $e',
          ),
        );
      }
    }

    // 2. PRAGMA foreign_key_check on target
    try {
      final fkResults = await target
          .customSelect('PRAGMA foreign_key_check')
          .get();

      final violations = fkResults.length;
      checks.add(
        VerificationCheck(
          name: 'fk_integrity',
          passed: violations == 0,
          detail: '$violations violations',
        ),
      );
    } catch (e) {
      checks.add(
        VerificationCheck(
          name: 'fk_integrity',
          passed: false,
          detail: 'ERROR: $e',
        ),
      );
    }

    return VerificationResult(checks: checks);
  }

  /// Run deep verification (debug only — includes app-level invariants).
  Future<VerificationResult> runDeep() async {
    final minimal = await runMinimal();
    final deepChecks = List<VerificationCheck>.from(minimal.checks);

    // 3. Check that every profile table has at least matching user IDs
    await _checkFkConsistency(
      deepChecks,
      'health_profiles_user_fk',
      'SELECT COUNT(*) as cnt FROM health_profiles '
          'WHERE user_id NOT IN (SELECT id FROM user_profiles)',
    );

    await _checkFkConsistency(
      deepChecks,
      'education_profiles_user_fk',
      'SELECT COUNT(*) as cnt FROM education_profiles '
          'WHERE user_id NOT IN (SELECT id FROM user_profiles)',
    );

    await _checkFkConsistency(
      deepChecks,
      'finance_profiles_user_fk',
      'SELECT COUNT(*) as cnt FROM finance_profiles '
          'WHERE user_id NOT IN (SELECT id FROM user_profiles)',
    );

    await _checkFkConsistency(
      deepChecks,
      'life_profiles_user_fk',
      'SELECT COUNT(*) as cnt FROM life_profiles '
          'WHERE user_id NOT IN (SELECT id FROM user_profiles)',
    );

    // 4. Check routine_logs reference valid routines
    await _checkFkConsistency(
      deepChecks,
      'routine_logs_routine_fk',
      'SELECT COUNT(*) as cnt FROM routine_logs '
          'WHERE routine_id NOT IN (SELECT id FROM routines)',
    );

    // 5. Check goal_progress_logs reference valid goals
    await _checkFkConsistency(
      deepChecks,
      'goal_progress_logs_goal_fk',
      'SELECT COUNT(*) as cnt FROM goal_progress_logs '
          'WHERE goal_id NOT IN (SELECT id FROM long_term_goals)',
    );

    if (kDebugMode) {
      debugPrint(
        '[Migration Verifier] Deep check: ${deepChecks.length} checks',
      );
    }

    return VerificationResult(checks: deepChecks);
  }

  Future<void> _checkFkConsistency(
    List<VerificationCheck> checks,
    String name,
    String sql,
  ) async {
    try {
      final result = await target.customSelect(sql).getSingle();
      final orphanCount = result.data['cnt'] as int? ?? 0;
      checks.add(
        VerificationCheck(
          name: name,
          passed: orphanCount == 0,
          detail: '$orphanCount orphan rows',
        ),
      );
    } catch (e) {
      checks.add(
        VerificationCheck(name: name, passed: false, detail: 'ERROR: $e'),
      );
    }
  }
}

/// Standalone verifier for an already-open database (used by debug panel).
class DatabaseIntegrityChecker {
  final AppDatabase db;

  DatabaseIntegrityChecker(this.db);

  /// Run FK integrity check on the given database.
  Future<VerificationResult> check() async {
    final checks = <VerificationCheck>[];

    // FK check
    try {
      final fkResults = await db.customSelect('PRAGMA foreign_key_check').get();
      checks.add(
        VerificationCheck(
          name: 'fk_integrity',
          passed: fkResults.isEmpty,
          detail: '${fkResults.length} violations',
        ),
      );
    } catch (e) {
      checks.add(
        VerificationCheck(
          name: 'fk_integrity',
          passed: false,
          detail: 'ERROR: $e',
        ),
      );
    }

    // Table accessibility
    for (final table in db.allTables) {
      try {
        await db.select(table).get();
        checks.add(
          VerificationCheck(
            name: 'access:${table.actualTableName}',
            passed: true,
          ),
        );
      } catch (e) {
        checks.add(
          VerificationCheck(
            name: 'access:${table.actualTableName}',
            passed: false,
            detail: 'ERROR: $e',
          ),
        );
      }
    }

    // Cipher scheme (sqlite3mc): `PRAGMA cipher` echoes the active cipher name
    // (e.g. "sqlcipher"). A non-empty value ⇒ encryption is engaged. This
    // replaced the old `PRAGMA cipher_version` (an sqlcipher_flutter_libs-only
    // pragma) after the migration to SQLite3MultipleCiphers.
    try {
      final result = await db.customSelect('PRAGMA cipher').getSingle();
      final scheme = result.data.values.isEmpty
          ? null
          : result.data.values.first?.toString();
      checks.add(
        VerificationCheck(
          name: 'cipher_scheme',
          passed: scheme != null && scheme.isNotEmpty,
          detail: scheme == null || scheme.isEmpty ? 'NOT ACTIVE' : scheme,
        ),
      );
    } catch (e) {
      checks.add(
        VerificationCheck(
          name: 'cipher_scheme',
          passed: false,
          detail: 'ERROR: $e',
        ),
      );
    }

    return VerificationResult(checks: checks);
  }
}
