import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Handles the migration from an unencrypted database to an encrypted one.
///
/// L2-026: the app does not use this any more (`MigrationOrchestrator` does the
/// work): it keeps the readable source as `.backup`.
class EncryptedDbMigrator {
  final File plaintextFile;
  final File encryptedFile;
  final String encryptionKey;

  EncryptedDbMigrator({
    required this.plaintextFile,
    required this.encryptedFile,
    required this.encryptionKey,
  });

  /// Migrates data if the plaintext file exists and the encrypted one doesn't.
  Future<void> migrateIfNeeded() async {
    if (!await plaintextFile.exists()) {
      if (kDebugMode) {
        debugPrint(
          '[Migration] No plaintext database found. Skipping migration.',
        );
      }
      return;
    }

    if (await encryptedFile.exists()) {
      if (kDebugMode) {
        debugPrint(
          '[Migration] Encrypted database already exists. Migration already performed or fresh install.',
        );
      }
      return;
    }

    if (kDebugMode) {
      debugPrint('[Migration] Starting plaintext -> encrypted migration...');
    }

    // 1. Open both databases
    // We use a temporary Drift instance for the plaintext DB (unencrypted)
    final plaintextDb = AppDatabase.forTesting(NativeDatabase(plaintextFile));

    // The encrypted DB instance will be created via the standard app path but we need it here
    // to perform the copy. We'll use NativeDatabase with the key directly for the migration step.
    final encryptedDb = AppDatabase.forTesting(
      NativeDatabase(
        encryptedFile,
        setup: (db) {
          // sqlite3mc: select SQLCipher v4 scheme before the key (no-op on a
          // plain SQLite build).
          db.execute("PRAGMA cipher = 'sqlcipher'");
          db.execute('PRAGMA legacy = 4');
          // Escape key content to prevent SQL injection in PRAGMA.
          db.execute("PRAGMA key = '${escapeSqlCipherKey(encryptionKey)}'");
        },
      ),
    );

    try {
      await _copyData(plaintextDb, encryptedDb);

      if (kDebugMode) {
        debugPrint(
          '[Migration] Migration successful. Backing up plaintext database.',
        );
      }

      // 2. Backup/Rename plaintext file
      final backupFile = File('${plaintextFile.path}.backup');
      await plaintextFile.rename(backupFile.path);
    } catch (e, stack) {
      debugPrint('[Migration] ERROR during migration: $e');
      debugPrint(stack.toString());
      // Re-throw or handle as critical failure
      rethrow;
    } finally {
      await plaintextDb.close();
      await encryptedDb.close();
    }
  }

  /// Copies all data table-by-table.
  Future<void> _copyData(AppDatabase source, AppDatabase target) async {
    // We must ensure target schema is created
    // Drift's checkSchema usually handles this during creation,
    // but we'll trigger a simple query to ensure it's open and ready.

    // Get all tables from the database
    final tables = source.allTables;

    // Disable FK checks during migration to allow copying potentially orphaned data
    // from older versions where FKs were not enforced.
    await target.customStatement('PRAGMA foreign_keys = OFF');

    try {
      await target.transaction(() async {
        for (final table in tables) {
          final tableName = table.actualTableName;
          if (kDebugMode) {
            debugPrint('[Migration] Migrating table: $tableName');
          }

          // Select all rows from source
          final rows = await source.select(table).get();
          if (rows.isEmpty) continue;

          // Insert all rows into target
          // Note: insertAll expects a list of Insertables
          await target.batch((batch) {
            batch.insertAll(table, rows.cast<Insertable>());
          });

          // Verify row count
          final query = target.selectOnly(table)..addColumns([countAll()]);
          final result = await query.getSingle();
          final targetCount = result.read(countAll()) ?? 0;
          if (targetCount != rows.length) {
            throw Exception(
              'Row count mismatch for table $tableName: source=${rows.length}, target=$targetCount',
            );
          }
        }
      });
    } finally {
      // Re-enable FK checks
      await target.customStatement('PRAGMA foreign_keys = ON');
    }
  }
}
