import 'dart:convert';
import 'dart:io';

import 'package:meta/meta.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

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
  /// database factory, finished from Drift's `beforeOpen` after an upgrade).
  static EncryptedMigrationBackup? pending;

  static File backupFor(File mainDb) =>
      File('${mainDb.parent.path}${Platform.pathSeparator}$fileName');

  /// Hook for Drift's `beforeOpen` when `details.hadUpgrade` is true.
  static void completePending() {
    final backup = pending;
    pending = null;
    backup?.complete();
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

    final version = _inspectMain(mainDb, key);
    if (version == 0) return null; // empty database: onCreate, nothing to lose
    if (version >= targetVersion) {
      // A previous upgrade finished but the cleanup was interrupted.
      if (backup.existsSync()) backup.deleteSync();
      return null;
    }
    if (backup.existsSync()) {
      _resolveLeftover(mainDb, key, backup, version);
    }
    _preflight(mainDb, key);
    _copyAndVerify(mainDb, key, backup, version);
    return EncryptedMigrationBackup._(mainDb, key, backup, version);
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
      throw EncryptedMigrationPreflightFailed('open: ${e.runtimeType}');
    } catch (e) {
      throw EncryptedMigrationPreflightFailed('open: ${e.runtimeType}');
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
      final quick = db.select('PRAGMA quick_check');
      if (quick.length != 1 || quick.single.values.single != 'ok') {
        throw const EncryptedMigrationPreflightFailed('quick_check');
      }
      if (db.select('PRAGMA foreign_key_check').isNotEmpty) {
        throw const EncryptedMigrationPreflightFailed('foreign_key_check');
      }
      db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
    } on EncryptedMigrationPreflightFailed {
      rethrow;
    } catch (e) {
      throw EncryptedMigrationPreflightFailed('check: ${e.runtimeType}');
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
      throw const EncryptedMigrationPreflightFailed('wal not empty');
    }
    final temp = File('${backup.path}.tmp');
    try {
      mainDb.copySync(temp.path);
      if (_verifiedVersion(temp, key) != version) {
        throw const EncryptedMigrationPreflightFailed('backup verification');
      }
      temp.renameSync(backup.path);
    } catch (e) {
      if (temp.existsSync()) temp.deleteSync();
      if (e is EncryptedMigrationPreflightFailed) rethrow;
      throw EncryptedMigrationPreflightFailed('copy: ${e.runtimeType}');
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

  @visibleForTesting
  static void restoreForTesting(File mainDb) =>
      _restoreFile(mainDb, backupFor(mainDb));
}

/// A verified, encrypted copy of the main database taken before an upgrade.
final class EncryptedMigrationBackup {
  EncryptedMigrationBackup._(this.mainDb, this._key, this.file, this.version);

  final File mainDb;
  final String _key;
  final File file;

  /// user_version of the backed-up (pre-upgrade) database.
  final int version;

  /// Upgrade succeeded: the backup is no longer needed.
  void complete() {
    if (file.existsSync()) file.deleteSync();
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
