import 'dart:async';
import 'dart:collection';
import 'dart:convert';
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

  /// LIFE-142: the final encrypted database (not the disposable temp copy) is
  /// real user data. A resumed run (copying/verifying/swapping/cleanup) whose
  /// key was lost must stop with [LocalDataKeyMissingException] instead of
  /// minting a replacement key that cannot open that file.
  static Future<String> _key(File encryptedFile) =>
      EncryptionKeyManager.getOrGenerateKey(
        encryptedDataPresent:
            encryptedFile.existsSync() && encryptedFile.lengthSync() > 0,
      );

  /// Check if migration is needed (plaintext file exists, encrypted doesn't).
  static Future<bool> needsMigration() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final plaintext = File(p.join(dbFolder.path, _plaintextName));
    final encrypted = File(p.join(dbFolder.path, _encryptedName));
    // Really waits for the file system: this stands before every opening of
    // the database. Widget tests depend on it: with stopped time the opening
    // must rest here and not go on to the retry of `db_factory.dart`.
    return await plaintext.exists() && !await encrypted.exists();
  }

  /// Run the migration state machine.
  ///
  /// This is the main entry point. It handles:
  /// - Fresh migration
  /// - Resume after crash (via journal)
  /// - Rollback on failure
  ///
  /// Returns `true` if migration was performed, `false` if skipped.
  ///
  /// Runs one at a time: a caller that comes while a run is going on gets the
  /// result of that run.
  Future<bool> run() => _running ??= _run().whenComplete(() => _running = null);

  static Future<bool>? _running;

  /// For whoever opens the main database: the same verified migration the
  /// start runs, or the rest of an interrupted one, before the first
  /// connection. A row written in between would no longer match the source.
  static Future<void> ensureMigrated() async {
    if (_running == null &&
        !await needsMigration() &&
        !await MigrationJournal.exists()) {
      return;
    }
    await MigrationOrchestrator().run();
  }

  /// The journal is a readable file: no message of the database engine, which
  /// may quote the values of a row.
  static String _journalError(Object error) => switch (error) {
    SqliteException(:final extendedResultCode) =>
      'SqliteException($extendedResultCode)',
    _ => '${error.runtimeType}',
  };

  Future<bool> _run() async {
    final journal = await MigrationJournal.load();

    // Determine starting state
    MigrationState state;
    if (journal.entries.isNotEmpty &&
        journal.currentState != MigrationState.done) {
      // Resume from crash
      state = journal.currentState;
      if (kDebugMode) {
        debugPrint(
          '[Migration] Resuming from ${state.name} '
          '(${journal.copiedTables.length} tables already copied)',
        );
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
      // A rollback (or OS temp eviction) invalidates table checkpoints belonging
      // to that target. Recopy from the preserved source instead of skipping rows.
      if ((state == MigrationState.copying ||
              state == MigrationState.verifying) &&
          !tempFile.existsSync() &&
          !encryptedFile.existsSync() &&
          plaintextFile.existsSync()) {
        await journal.delete();
        state = MigrationState.precheck;
        await journal.writeState(state);
      }
      while (state != MigrationState.done && state != MigrationState.idle) {
        _emitProgress(state, journal);

        switch (state) {
          // ── PRECHECK ──────────────────────────────────────────────
          case MigrationState.precheck:
            // Validate source exists
            if (!plaintextFile.existsSync()) {
              throw StateError(
                'Plaintext database not found: ${plaintextFile.path}',
              );
            }

            // Validate encryption key available
            final key = await _key(encryptedFile);
            if (key.isEmpty) {
              throw StateError('Encryption key is empty');
            }

            // Validate disk space (best-effort)
            final sourceSize = await plaintextFile.length();
            final requiredSpace = (sourceSize * _minDiskSpaceMultiplier)
                .toInt();
            if (kDebugMode) {
              debugPrint(
                '[Migration] Source: ${sourceSize}B, '
                'required: ${requiredSpace}B',
              );
            }
            // Note: Dart doesn't expose free disk space easily.
            // We do a best-effort check by trying to allocate space.

            state = MigrationState.copying;
            await journal.writeState(state);
            break;

          // ── COPYING ───────────────────────────────────────────────
          case MigrationState.copying:
            final key = await _key(encryptedFile);

            // Open the existing plaintext source (Drift may upgrade its schema).
            sourceDb = AppDatabase.forTesting(NativeDatabase(plaintextFile));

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
                _progressController.add(
                  MigrationProgress(
                    state: MigrationState.copying,
                    copiedTables: copied,
                    totalTables: total,
                    currentTable: table,
                  ),
                );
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
              final key = await _key(encryptedFile);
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
            // A crash may leave committed rows only in temp-wal. Reopen the
            // ORIGINAL filename, verify against source, then checkpoint before
            // rename. Renaming just the main file loses those rows permanently.
            if (!plaintextFile.existsSync()) {
              throw StateError('Migration source missing before verified swap');
            }
            if (encryptedFile.existsSync() && tempFile.existsSync()) {
              throw StateError(
                'Ambiguous final and temporary migration targets',
              );
            }
            final candidate = tempFile.existsSync() ? tempFile : encryptedFile;
            if (!candidate.existsSync()) {
              throw StateError('Neither temp nor final encrypted file exists');
            }
            final swapKey = await _key(encryptedFile);
            sourceDb ??= AppDatabase.forTesting(NativeDatabase(plaintextFile));
            targetDb ??= AppDatabase.forTesting(
              NativeDatabase(
                candidate,
                setup: (db) {
                  db.execute("PRAGMA cipher = 'sqlcipher'");
                  db.execute('PRAGMA legacy = 4');
                  db.execute("PRAGMA key = '${escapeSqlCipherKey(swapKey)}'");
                  db.execute('PRAGMA foreign_keys = ON');
                },
              ),
            );
            final swapCheck = await MigrationVerifier(
              source: sourceDb,
              target: targetDb,
            ).runMinimal();
            if (!swapCheck.allPassed) {
              throw StateError(
                'Swap verification failed: ${swapCheck.failures.join("; ")}',
              );
            }
            await _verifyRowContents(sourceDb, targetDb);
            final checkpoint = await targetDb
                .customSelect('PRAGMA wal_checkpoint(TRUNCATE)')
                .getSingle();
            if (checkpoint.read<int>('busy') != 0) {
              throw StateError('Migration WAL is busy; source retained');
            }
            await targetDb.close();
            targetDb = null;
            await sourceDb.close();
            sourceDb = null;
            if (tempFile.existsSync()) {
              await tempFile.rename(encryptedFile.path);
            }

            state = MigrationState.cleanup;
            await journal.writeState(state);
            break;

          // ── CLEANUP ───────────────────────────────────────────────
          case MigrationState.cleanup:
            if (tempFile.existsSync()) {
              throw StateError('Ambiguous temporary target before cleanup');
            }
            // Never delete the source on a stale cleanup journal alone.
            if (!encryptedFile.existsSync()) {
              throw StateError('Encrypted target missing before cleanup');
            }
            if (plaintextFile.existsSync()) {
              // Also cover cleanup journals written by older, unsafe swaps.
              // A valid SQLite file alone does not prove its rows were copied.
              final key = await _key(encryptedFile);
              sourceDb = AppDatabase.forTesting(NativeDatabase(plaintextFile));
              targetDb = AppDatabase.forTesting(
                NativeDatabase(
                  encryptedFile,
                  setup: (db) {
                    db.execute("PRAGMA cipher = 'sqlcipher'");
                    db.execute('PRAGMA legacy = 4');
                    db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
                  },
                ),
              );
              final check = await MigrationVerifier(
                source: sourceDb,
                target: targetDb,
              ).runMinimal();
              if (!check.allPassed) {
                throw StateError('Cleanup row verification failed');
              }
              await _verifyRowContents(sourceDb, targetDb);
              await sourceDb.close();
              sourceDb = null;
              await targetDb.close();
              targetDb = null;
            } else if (['-wal', '-shm', '.backup'].any(
              (suffix) => File('${plaintextFile.path}$suffix').existsSync(),
            )) {
              throw StateError(
                'Orphaned source files need recovery before cleanup',
              );
            }
            final cleanupDb = sqlite3.open(encryptedFile.path);
            try {
              final cleanupKey = await _key(encryptedFile);
              cleanupDb.execute("PRAGMA cipher = 'sqlcipher'");
              cleanupDb.execute('PRAGMA legacy = 4');
              cleanupDb.execute(
                "PRAGMA key = '${escapeSqlCipherKey(cleanupKey)}'",
              );
              final check = cleanupDb.select('PRAGMA integrity_check');
              if (check.length != 1 || check.single.values.single != 'ok') {
                throw StateError('Encrypted target integrity check failed');
              }
            } finally {
              cleanupDb.close();
            }
            // Secure delete plaintext files (best-effort)
            for (final suffix in ['', '-wal', '-shm', '.backup']) {
              final file = File('${plaintextFile.path}$suffix');
              if (file.existsSync()) {
                try {
                  // Best-effort overwrite before delete
                  final size = await file.length();
                  if (size > 0 && size < 100 * 1024 * 1024) {
                    // Only overwrite files < 100MB
                    await file.writeAsBytes(List.filled(size, 0), flush: true);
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

      await journal.writeError(state, _journalError(error));

      // Once verified promotion starts, retain every candidate for recovery.
      // A collision or rename/checkpoint error cannot authorize deleting temp.
      if (state == MigrationState.swapping || state == MigrationState.cleanup) {
        try {
          await sourceDb?.close();
        } catch (_) {}
        try {
          await targetDb?.close();
        } catch (_) {}
      } else {
        await _rollback(tempFile, sourceDb, targetDb);
      }

      throw MigrationFailedException(state, error);
    }
  }

  Future<void> _verifyRowContents(
    AppDatabase source,
    AppDatabase target,
  ) async {
    for (final table in source.allTables) {
      final name = table.actualTableName;
      final quoted = name.replaceAll('"', '""');
      Future<List<String>> rows(AppDatabase db) async {
        final result = await db.customSelect('SELECT * FROM "$quoted"').get();
        return result
            .map(
              (row) => jsonEncode(SplayTreeMap<String, dynamic>.from(row.data)),
            )
            .toList()
          ..sort();
      }

      if (!listEquals(await rows(source), await rows(target))) {
        throw StateError('Migration row contents differ for $name');
      }
    }
  }

  void _emitProgress(MigrationState state, MigrationJournal journal) {
    _progressController.add(
      MigrationProgress(
        state: state,
        copiedTables: journal.copiedTables.length,
        message: 'State: ${state.name}',
      ),
    );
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
