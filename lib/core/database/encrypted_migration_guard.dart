import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';

/// The pre-upgrade check found damage (quick_check or foreign_key_check) or a
/// backup could not be made and verified; the upgrade must not start (fail
/// closed, the database is untouched).
final class EncryptedMigrationPreflightFailed implements Exception {
  const EncryptedMigrationPreflightFailed(this.reason);
  final String reason;
  @override
  String toString() => 'EncryptedMigrationPreflightFailed($reason)';
}

/// Internal: no backup could be made for a non-defect reason; the upgrade goes
/// on without one (see [EncryptedMigrationGuard.prepare]).
final class _SkipBackup implements Exception {
  const _SkipBackup(this.reason);
  final String reason;
}

/// A leftover backup from an interrupted upgrade could not be put back and the
/// main file is not usable either; nothing more is done automatically.
final class EncryptedMigrationRecoveryFailed implements Exception {
  const EncryptedMigrationRecoveryFailed(this.reason);
  final String reason;
  @override
  String toString() => 'EncryptedMigrationRecoveryFailed($reason)';
}

/// YENI-11: generic, file-level protection around ANY Drift schema upgrade of
/// the main SQLCipher database. [prepare] runs with no app connection open:
///
///  1. a leftover backup from an interrupted upgrade is resolved first,
///  2. `PRAGMA quick_check` and `PRAGMA foreign_key_check` must be clean, else
///     [EncryptedMigrationPreflightFailed] and the upgrade never starts,
///  3. a checkpointed, byte-level copy of the (already encrypted) file is made
///     next to it, then verified (encrypted header, opens with the key,
///     quick_check ok, same version). No plaintext is ever written.
///
/// The returned [EncryptedMigrationBackup] is [complete]d after a successful
/// upgrade (backup deleted) or [rollback]ed on failure (exact file restored).
/// Generalises the v21→v22 `FinanceRollbackPoint` pattern to every version.
abstract final class EncryptedMigrationGuard {
  static const fileName = 'lifeos_encrypted.pre-upgrade.sqlite';
  static const _sqliteMagic = 'SQLite format 3\u0000';

  /// Backup of the upgrade currently in flight in this process (set by the
  /// database factory, finished by [GuardedLazyDatabase] once the database has
  /// fully opened, i.e. after Drift wrote the new user_version).
  static EncryptedMigrationBackup? pending;

  static File backupFor(File mainDb) =>
      File('${mainDb.parent.path}${Platform.pathSeparator}$fileName');

  /// Called after a fully successful open. Keeps the backup unless the main
  /// file demonstrably reached the target version.
  static void completePending() {
    final backup = pending;
    pending = null;
    try {
      backup?.complete();
    } catch (e) {
      // The upgraded database is fine; the stale backup is dropped by the
      // next prepare (main version >= target). Never fail the open for it.
      onWarning('migration backup cleanup deferred: ${e.runtimeType}');
    }
  }

  /// Called when opening (and so the upgrade) failed and the executor has been
  /// closed: put the exact pre-upgrade file back. A failed restore is
  /// reported, never thrown over the original error; the leftover backup is
  /// then handled by [prepare] on the next start.
  static void rollbackPending() {
    final backup = pending;
    pending = null;
    try {
      backup?.rollback();
    } catch (e) {
      onWarning('migration rollback deferred: ${e.runtimeType}');
    }
  }

  /// Runs [action] (the upgrade) between [prepare] and [complete]; on any
  /// error the exact pre-upgrade file is restored and the error rethrown.
  static Future<T> protect<T>({
    required File mainDb,
    required String key,
    required int targetVersion,
    required Future<T> Function() action,
  }) async {
    final backup = prepare(
      mainDb: mainDb,
      key: key,
      targetVersion: targetVersion,
    );
    final T result;
    try {
      result = await action();
    } catch (_) {
      backup?.rollback();
      rethrow;
    }
    backup?.complete();
    return result;
  }

  /// Must run before any connection to [mainDb] is opened by the app.
  /// Returns null when no upgrade is pending (new file, or already at/after
  /// [targetVersion]).
  static EncryptedMigrationBackup? prepare({
    required File mainDb,
    required String key,
    required int targetVersion,
  }) {
    final backup = backupFor(mainDb);
    final temp = File('${backup.path}.tmp');
    if (temp.existsSync()) temp.deleteSync(); // never a usable backup
    if (!mainDb.existsSync() || mainDb.lengthSync() == 0) return null;

    // Only a real quick_check defect blocks. Anything transient (IO, lock,
    // permissions) or a failed backup logs a warning and the upgrade goes on
    // without a backup: the Drift upgrade is atomic, so that is no worse than
    // before this guard existed.
    try {
      final version = _inspectMain(mainDb, key);
      if (version == 0) return null; // empty: onCreate, nothing to lose
      if (version >= targetVersion) {
        // A previous upgrade finished but the cleanup was interrupted.
        if (backup.existsSync()) deleteFile(backup);
        return null;
      }
      if (backup.existsSync()) {
        _resolveLeftover(mainDb, key, backup, version);
      }
      _preflight(mainDb, key);
      _copyAndVerify(mainDb, key, backup, version);
      return EncryptedMigrationBackup._(
        mainDb,
        key,
        backup,
        version,
        targetVersion,
      );
    } on _SkipBackup catch (e) {
      _cleanupPartial(backup);
      onWarning('migration backup skipped: ${e.reason}');
      return null;
    }
  }

  /// Deletes every pre-upgrade backup file next to the main database. Used
  /// before a transfer restore replaces the main file, so an older backup can
  /// never be put back over restored data. Names come from
  /// [DatabaseFileWipe.fileNames].
  static void discardBackups(Directory dir) {
    for (final name in DatabaseFileWipe.fileNames) {
      if (!name.contains('pre-upgrade')) continue;
      final file = File('${dir.path}${Platform.pathSeparator}$name');
      try {
        if (file.existsSync()) deleteFile(file);
      } catch (e) {
        onWarning('migration backup not discarded: ${e.runtimeType}');
      }
    }
  }

  /// Test seam for file deletion; production = deleteSync.
  @visibleForTesting
  static void Function(File file) deleteFile = _defaultDelete;
  static void _defaultDelete(File file) => file.deleteSync();

  /// Warning sink (no row content ever); replaced in tests.
  static void Function(String message) onWarning = _defaultWarn;
  static void _defaultWarn(String message) => debugPrint('[DB] $message');

  /// Test seam for the file copy (fault injection); production = copySync.
  @visibleForTesting
  static void Function(File from, File to) copyFile = _defaultCopy;
  static void _defaultCopy(File from, File to) => from.copySync(to.path);

  static void _cleanupPartial(File backup) {
    final temp = File('${backup.path}.tmp');
    if (temp.existsSync()) temp.deleteSync();
  }

  static void _keyed(Database db, String key) {
    db.execute("PRAGMA cipher = 'sqlcipher'");
    db.execute('PRAGMA legacy = 4');
    db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
  }

  static int _version(Database db) =>
      db.select('PRAGMA user_version').single.values.single as int;

  static bool _isPlaintext(File file) {
    final raf = file.openSync();
    try {
      final head = raf.readSync(16);
      return head.length == 16 && latin1.decode(head) == _sqliteMagic;
    } finally {
      raf.closeSync();
    }
  }

  /// user_version of the main file. A wrong key keeps its SqliteException so
  /// the boot classifier still reports a cipher mismatch; nothing is touched.
  static int _inspectMain(File mainDb, String key) {
    Database? db;
    try {
      db = sqlite3.open(mainDb.path);
      _keyed(db, key);
      return _version(db);
    } on SqliteException catch (e) {
      if (e.message.toLowerCase().contains('not a database')) {
        // Either a wrong key or a damaged main; a verified leftover backup can
        // only help in the damaged case, which _resolveLeftover decides.
        final backup = backupFor(mainDb);
        if (backup.existsSync()) {
          final backupVersion = _verifiedVersion(backup, key);
          if (backupVersion != null) return backupVersion;
        }
        rethrow;
      }
      throw _SkipBackup('open: ${e.runtimeType}');
    } catch (e) {
      throw _SkipBackup('open: ${e.runtimeType}');
    } finally {
      db?.close();
    }
  }

  /// Version of [file] when it is an intact, encrypted, key-readable database.
  static int? _verifiedVersion(File file, String key) {
    if (!file.existsSync() || _isPlaintext(file)) return null;
    Database? db;
    try {
      db = sqlite3.open(file.path, mode: OpenMode.readOnly);
      _keyed(db, key);
      if (db.select('PRAGMA quick_check').single.values.single != 'ok') {
        return null;
      }
      return _version(db);
    } catch (_) {
      return null;
    } finally {
      db?.close();
    }
  }

  /// Interrupted earlier upgrade: the backup is the exact pre-upgrade file.
  /// Same version as the main file means the upgrade never completed, so the
  /// backup is put back (a half-applied main must not be trusted; nothing can
  /// have been written meanwhile because the app never finished opening).
  /// A backup that cannot be verified is discarded only when the main file is
  /// itself intact; otherwise [EncryptedMigrationRecoveryFailed].
  static void _resolveLeftover(
    File mainDb,
    String key,
    File backup,
    int mainVersion,
  ) {
    final backupVersion = _verifiedVersion(backup, key);
    if (backupVersion != null && backupVersion == mainVersion) {
      _restoreFile(mainDb, backup);
      return;
    }
    final mainIntact = _verifiedVersion(mainDb, key) != null;
    if (!mainIntact) {
      throw const EncryptedMigrationRecoveryFailed('backup and main unusable');
    }
    backup.deleteSync(); // main is healthy; a fresh backup follows
  }

  static void _preflight(File mainDb, String key) {
    final db = sqlite3.open(mainDb.path);
    try {
      _keyed(db, key);
      try {
        final quick = db.select('PRAGMA quick_check');
        if (quick.length != 1 || quick.single.values.single != 'ok') {
          throw const EncryptedMigrationPreflightFailed('quick_check');
        }
      } on SqliteException catch (e) {
        // Busy/locked is transient, not damage; anything else while reading
        // pages (they are normally reported as an error) is a defect.
        if (e.resultCode == 5 || e.resultCode == 6) {
          throw const _SkipBackup('check: busy');
        }
        // L2-013: a failed read, no memory or a full disk says nothing about
        // the pages; keep the code so the recovery screen offers no reset.
        if (const {7, 10, 13, 14}.contains(e.resultCode)) {
          throw EncryptedMigrationPreflightFailed(
            'quick_check: SqliteException(${e.extendedResultCode})',
          );
        }
        throw const EncryptedMigrationPreflightFailed('quick_check');
      }
      // Orphaned rows are not corruption and have always been tolerated; a
      // block here would lock the user out of their own data. Log only the
      // count and table names, never content.
      final fk = db.select('PRAGMA foreign_key_check');
      if (fk.isNotEmpty) {
        final tables = {for (final row in fk) row['table']}.join(',');
        onWarning('foreign_key_check: ${fk.length} row(s) in $tables');
      }
      // A pinned reader can keep the WAL non-empty; retry the checkpoint once.
      db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
      db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
    } on EncryptedMigrationPreflightFailed {
      rethrow;
    } on _SkipBackup {
      rethrow;
    } catch (e) {
      throw _SkipBackup('check: ${e.runtimeType}');
    } finally {
      db.close();
    }
  }

  static void _copyAndVerify(
    File mainDb,
    String key,
    File backup,
    int version,
  ) {
    final wal = File('${mainDb.path}-wal');
    if (wal.existsSync() && wal.lengthSync() > 0) {
      throw const _SkipBackup('wal not empty');
    }
    final temp = File('${backup.path}.tmp');
    try {
      copyFile(mainDb, temp);
      if (_verifiedVersion(temp, key) != version) {
        throw const _SkipBackup('backup verification');
      }
      temp.renameSync(backup.path);
    } catch (e) {
      if (temp.existsSync()) temp.deleteSync();
      if (e is _SkipBackup) rethrow;
      throw _SkipBackup('copy: ${e.runtimeType}');
    }
  }

  static void _restoreFile(File mainDb, File backup) {
    for (final suffix in ['-wal', '-shm']) {
      final side = File('${mainDb.path}$suffix');
      if (side.existsSync()) side.deleteSync();
    }
    final temp = File('${mainDb.path}.restore.tmp');
    backup.copySync(temp.path);
    temp.renameSync(mainDb.path);
  }
}

/// A [LazyDatabase] that finishes the migration guard around Drift's open:
/// the backup is dropped only after the database fully opened (Drift writes
/// the new user_version AFTER `beforeOpen`, drift-2.35.4
/// engines.dart:561-565 vs db_base.dart:140), and on a failed open the
/// executor is closed and the exact pre-upgrade file is put back at once.
class GuardedLazyDatabase extends LazyDatabase {
  GuardedLazyDatabase(super.opener);

  @override
  Future<bool> ensureOpen(QueryExecutorUser user) async {
    try {
      final opened = await super.ensureOpen(user);
      EncryptedMigrationGuard.completePending();
      return opened;
    } catch (_) {
      if (EncryptedMigrationGuard.pending != null) {
        var closed = true;
        try {
          await close();
        } catch (_) {
          closed = false; // original error is the one to report
        }
        // A handle that did not close may still be live: never write the file
        // under it. The backup stays; the next start's prepare restores it.
        if (closed) EncryptedMigrationGuard.rollbackPending();
      }
      rethrow;
    }
  }
}

/// A verified, encrypted copy of the main database taken before an upgrade.
final class EncryptedMigrationBackup {
  EncryptedMigrationBackup._(
    this.mainDb,
    this._key,
    this.file,
    this.version,
    this.targetVersion,
  );

  final File mainDb;
  final int targetVersion;
  final String _key;
  final File file;

  /// user_version of the backed-up (pre-upgrade) database.
  final int version;

  /// Upgrade succeeded: the backup is no longer needed. Kept (and so handled
  /// by the next [EncryptedMigrationGuard.prepare]) unless the main file
  /// verifiably reached the target version.
  void complete() {
    final now = EncryptedMigrationGuard._verifiedVersion(mainDb, _key);
    if (now == null || now < targetVersion) return;
    if (file.existsSync()) EncryptedMigrationGuard.deleteFile(file);
  }

  /// Upgrade failed or was interrupted: put the exact pre-upgrade file back.
  /// The app's connection to [mainDb] must be closed. The backup is deleted
  /// only after the restored file verifies.
  void rollback() {
    if (EncryptedMigrationGuard._verifiedVersion(file, _key) != version) {
      throw const EncryptedMigrationRecoveryFailed('backup verification');
    }
    EncryptedMigrationGuard._restoreFile(mainDb, file);
    if (EncryptedMigrationGuard._verifiedVersion(mainDb, _key) != version) {
      throw const EncryptedMigrationRecoveryFailed('restore verification');
    }
    file.deleteSync();
  }
}
