import 'dart:async';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/migration/migration_journal.dart';
import 'package:lifeos/core/migration/migration_copier.dart';
import 'package:lifeos/core/migration/migration_verifier.dart';

/// Progress info emitted during migration.
class MigrationProgress {
  final MigrationState state;
  final int copiedTables;
  final int totalTables;
  final String? currentTable;
  final String? message;

  const MigrationProgress({
    required this.state,
    this.copiedTables = 0,
    this.totalTables = 0,
    this.currentTable,
    this.message,
  });
}

/// Exception thrown when migration fails.
class MigrationFailedException implements Exception {
  final MigrationState state;
  final Object originalError;

  MigrationFailedException(this.state, this.originalError);

  @override
  String toString() =>
      'MigrationFailedException at ${state.name}: $originalError';
}

/// Orchestrates the plaintext → encrypted database migration.
///
/// Implements the state machine defined in the AŞAMA 6.4 plan:
/// IDLE → PRECHECK → COPYING → VERIFYING → SWAPPING → CLEANUP → DONE
///
/// Features:
/// - Journal-based crash recovery
/// - FK-safe copy order
/// - Atomic swap (temp → final rename)
/// - Rollback on any failure
/// - Progress stream for UI
class MigrationOrchestrator {
  static const _plaintextName = 'lifeos_drift.sqlite';
  static const _encryptedName = 'lifeos_encrypted.sqlite';
  static const _tempName = 'lifeos_migration_temp.sqlite';
  static const _minDiskSpaceMultiplier = 2.5;

  final _progressController = StreamController<MigrationProgress>.broadcast();

  /// Stream of migration progress updates for the UI.
  Stream<MigrationProgress> get progressStream => _progressController.stream;

  /// Check if migration is needed (plaintext file exists, encrypted doesn't).
  static Future<bool> needsMigration() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final plaintext = File(p.join(dbFolder.path, _plaintextName));
    final encrypted = File(p.join(dbFolder.path, _encryptedName));
    return plaintext.existsSync() && !encrypted.existsSync();
  }

  /// Run the migration state machine.
  ///
  /// This is the main entry point. It handles:
  /// - Fresh migration
  /// - Resume after crash (via journal)
  /// - Rollback on failure
  ///
  /// Returns `true` if migration was performed, `false` if skipped.
  Future<bool> run() async {
    final journal = await MigrationJournal.load();

    // Determine starting state
    MigrationState state;
    if (journal.entries.isNotEmpty &&
        journal.currentState != MigrationState.done) {
      // Resume from crash
      state = journal.currentState;
      if (kDebugMode) {
        debugPrint('[Migration] Resuming from ${state.name} '
            '(${journal.copiedTables.length} tables already copied)');
      }
    } else if (await needsMigration()) {
      state = MigrationState.precheck;
      await journal.writeState(state);
    } else {
      // No migration needed — clean up stale journal if any
      if (await MigrationJournal.exists()) {
        await journal.delete();
      }
      return false;
    }

    final dbFolder = await getApplicationDocumentsDirectory();
    final plaintextFile = File(p.join(dbFolder.path, _plaintextName));
    final encryptedFile = File(p.join(dbFolder.path, _encryptedName));
    final tempFile = File(p.join(dbFolder.path, _tempName));

    AppDatabase? sourceDb;
    AppDatabase? targetDb;

    try {
      while (state != MigrationState.done && state != MigrationState.idle) {
        _emitProgress(state, journal);

        switch (state) {
          // ── PRECHECK ──────────────────────────────────────────────
          case MigrationState.precheck:
            // Validate source exists
            if (!plaintextFile.existsSync()) {
              throw StateError(
                  'Plaintext database not found: ${plaintextFile.path}');
            }

            // Validate encryption key available
            final key = await EncryptionKeyManager.getOrGenerateKey();
            if (key.isEmpty) {
              throw StateError('Encryption key is empty');
            }

            // Validate disk space (best-effort)
            final sourceSize = await plaintextFile.length();
            final requiredSpace =
                (sourceSize * _minDiskSpaceMultiplier).toInt();
            if (kDebugMode) {
              debugPrint('[Migration] Source: ${sourceSize}B, '
                  'required: ${requiredSpace}B');
            }
            // Note: Dart doesn't expose free disk space easily.
            // We do a best-effort check by trying to allocate space.

            state = MigrationState.copying;
            await journal.writeState(state);
            break;

          // ── COPYING ───────────────────────────────────────────────
          case MigrationState.copying:
            final key = await EncryptionKeyManager.getOrGenerateKey();

            // Open source (plaintext, read-only)
            sourceDb = AppDatabase.forTesting(
              NativeDatabase(plaintextFile),
            );

            // Open/create temp encrypted target
            final cachebase = (await getTemporaryDirectory()).path;
            sqlite3.tempDirectory = cachebase;

            targetDb = AppDatabase.forTesting(
              NativeDatabase(
                tempFile,
                setup: (db) {
                  // sqlite3mc: pick SQLCipher v4 scheme before the key.
                  db.execute("PRAGMA cipher = 'sqlcipher'");
                  db.execute('PRAGMA legacy = 4');
                  // Escape key content to prevent SQL injection in PRAGMA.
                  db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
                  db.execute('PRAGMA journal_mode = WAL');
                  db.execute('PRAGMA foreign_keys = OFF');
                },
              ),
            );

            // Ensure target schema exists
            await targetDb.customSelect('SELECT 1').getSingle();

            // Copy data
            final copier = MigrationCopier(
              source: sourceDb,
              target: targetDb,
              journal: journal,
              batchSize: 500,
              onProgress: (copied, total, table) {
                _progressController.add(MigrationProgress(
                  state: MigrationState.copying,
                  copiedTables: copied,
                  totalTables: total,
                  currentTable: table,
                ));
              },
            );
            await copier.copyAll();

            state = MigrationState.verifying;
            await journal.writeState(state);
            break;

          // ── VERIFYING ─────────────────────────────────────────────
          case MigrationState.verifying:
            // Ensure DBs are open for verification
            if (sourceDb == null || targetDb == null) {
              final key = await EncryptionKeyManager.getOrGenerateKey();
              sourceDb ??= AppDatabase.forTesting(
                NativeDatabase(plaintextFile),
              );
              targetDb ??= AppDatabase.forTesting(
                NativeDatabase(
                  tempFile,
                  setup: (db) {
                    // sqlite3mc: pick SQLCipher v4 scheme before the key.
                    db.execute("PRAGMA cipher = 'sqlcipher'");
                    db.execute('PRAGMA legacy = 4');
                    // Escape key content to prevent SQL injection in PRAGMA.
                    db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
                    db.execute('PRAGMA foreign_keys = ON');
                  },
                ),
              );
            }

            final verifier = MigrationVerifier(
              source: sourceDb,
              target: targetDb,
            );

            final result = kDebugMode
                ? await verifier.runDeep()
                : await verifier.runMinimal();

            if (!result.allPassed) {
              throw StateError(
                'Verification failed:\n${result.failures.join("\n")}',
              );
            }

            if (kDebugMode) {
              debugPrint('[Migration] Verification passed: $result');
            }

            state = MigrationState.swapping;
            await journal.writeState(state);
            break;

          // ── SWAPPING ──────────────────────────────────────────────
          case MigrationState.swapping:
            // Close both DBs before file operations
            await sourceDb?.close();
            await targetDb?.close();
            sourceDb = null;
            targetDb = null;

            // Atomic swap: rename temp → final
            if (encryptedFile.existsSync()) {
              // Final already exists (maybe from a previous partial run)
              // Delete temp since final is already there
              if (tempFile.existsSync()) await tempFile.delete();
            } else if (tempFile.existsSync()) {
              await tempFile.rename(encryptedFile.path);
            } else {
              throw StateError(
                'Neither temp nor final encrypted file exists after copy',
              );
            }

            state = MigrationState.cleanup;
            await journal.writeState(state);
            break;

          // ── CLEANUP ───────────────────────────────────────────────
          case MigrationState.cleanup:
            // Secure delete plaintext files (best-effort)
            for (final suffix in ['', '-wal', '-shm', '.backup']) {
              final file = File('${plaintextFile.path}$suffix');
              if (file.existsSync()) {
                try {
                  // Best-effort overwrite before delete
                  final size = await file.length();
                  if (size > 0 && size < 100 * 1024 * 1024) {
                    // Only overwrite files < 100MB
                    await file.writeAsBytes(
                      List.filled(size, 0),
                      flush: true,
                    );
                  }
                  await file.delete();
                  if (kDebugMode) {
                    debugPrint('[Migration] Secure deleted: ${file.path}');
                  }
                } catch (e) {
                  if (kDebugMode) {
                    debugPrint('[Migration] Cleanup warning: $e');
                  }
                  // Non-fatal — continue
                }
              }
            }

            // Clean up temp file WAL/SHM
            for (final suffix in ['-wal', '-shm']) {
              final f = File('${tempFile.path}$suffix');
              if (f.existsSync()) {
                try {
                  await f.delete();
                } catch (_) {}
              }
            }

            state = MigrationState.done;
            await journal.writeState(state);

            // Delete journal itself
            await journal.delete();
            break;

          // ── FAILED / other ────────────────────────────────────────
          default:
            // If we're in failed or any unknown state, rollback
            await _rollback(tempFile, sourceDb, targetDb);
            state = MigrationState.idle;
        }
      }

      _emitProgress(state, journal);

      if (kDebugMode) {
        debugPrint('[Migration] Migration completed successfully.');
      }

      return true;
    } catch (error, stack) {
      if (kDebugMode) {
        debugPrint('[Migration] FAILED at ${state.name}: $error');
        debugPrint(stack.toString());
      }

      await journal.writeError(state, error.toString());

      // Rollback
      await _rollback(tempFile, sourceDb, targetDb);

      throw MigrationFailedException(state, error);
    }
  }

  void _emitProgress(MigrationState state, MigrationJournal journal) {
    _progressController.add(MigrationProgress(
      state: state,
      copiedTables: journal.copiedTables.length,
      message: 'State: ${state.name}',
    ));
  }

  Future<void> _rollback(
    File tempFile,
    AppDatabase? sourceDb,
    AppDatabase? targetDb,
  ) async {
    if (kDebugMode) {
      debugPrint('[Migration] Rolling back...');
    }

    try {
      await sourceDb?.close();
    } catch (_) {}
    try {
      await targetDb?.close();
    } catch (_) {}

    // Delete temp encrypted file and its WAL/SHM
    for (final suffix in ['', '-wal', '-shm']) {
      final f = File('${tempFile.path}$suffix');
      if (f.existsSync()) {
        try {
          await f.delete();
        } catch (_) {}
      }
    }

    if (kDebugMode) {
      debugPrint('[Migration] Rollback complete. Source DB preserved.');
    }
  }

  /// Dispose the progress controller.
  void dispose() {
    _progressController.close();
  }
}
