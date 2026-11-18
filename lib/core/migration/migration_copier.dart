import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/core/migration/fk_dependency_graph.dart';
import 'package:lifeos/core/migration/migration_journal.dart';

/// Copies data table-by-table in FK-safe order from source to target DB.
///
/// - Uses topological sort to determine parent-before-child order.
/// - Copies in batches to avoid excessive memory usage.
/// - Skips tables already copied (per journal) for retry safety.
/// - Disables FK constraints during copy, re-enables after.
class MigrationCopier {
  final AppDatabase source;
  final AppDatabase target;
  final MigrationJournal journal;
  final int batchSize;

  /// Progress callback: (copiedTables, totalTables, currentTable)
  final void Function(int copied, int total, String current)? onProgress;

  MigrationCopier({
    required this.source,
    required this.target,
    required this.journal,
    this.batchSize = 500,
    this.onProgress,
  });

  /// Copies all tables from source to target in FK-safe order.
  /// Skips tables already marked as copied in the journal.
  Future<void> copyAll() async {
    final tables = source.allTables.toList();
    final sortedTables = FkDependencyGraph.topoSort(tables);
    final totalTables = sortedTables.length;

    if (kDebugMode) {
      debugPrint(
        '[Migration Copier] Copy order: '
        '${sortedTables.map((t) => t.actualTableName).join(" → ")}',
      );
    }

    // Disable FK checks on target during copy
    await target.customStatement('PRAGMA foreign_keys = OFF');

    try {
      var copiedCount = journal.copiedTables.length;

      for (final table in sortedTables) {
        final tableName = table.actualTableName;

        // Skip if already copied (retry safety)
        if (journal.isTableCopied(tableName)) {
          if (kDebugMode) {
            debugPrint(
              '[Migration Copier] Skipping $tableName (already copied)',
            );
          }
          copiedCount++;
          continue;
        }

        onProgress?.call(copiedCount, totalTables, tableName);

        // Read all rows from source
        final rows = await source.select(table).get();

        if (rows.isNotEmpty) {
          // Insert in batches within a transaction
          for (var i = 0; i < rows.length; i += batchSize) {
            final batch = rows.sublist(
              i,
              i + batchSize > rows.length ? rows.length : i + batchSize,
            );

            await target.batch((b) {
              b.insertAll(
                table,
                batch.cast<Insertable>(),
                mode: InsertMode.insertOrReplace,
              );
            });
          }
        }

        // Verify row count
        final sourceCount = rows.length;
        final targetQuery = target.selectOnly(table)..addColumns([countAll()]);
        final targetResult = await targetQuery.getSingle();
        final targetCount = targetResult.read(countAll()) ?? 0;

        if (targetCount != sourceCount) {
          throw StateError(
            'Row count mismatch for $tableName: '
            'source=$sourceCount, target=$targetCount',
          );
        }

        // Mark as copied in journal
        await journal.markTableCopied(tableName);
        copiedCount++;

        if (kDebugMode) {
          debugPrint('[Migration Copier] ✓ $tableName ($sourceCount rows)');
        }
      }
    } finally {
      // Re-enable FK checks
      await target.customStatement('PRAGMA foreign_keys = ON');
    }
  }
}
