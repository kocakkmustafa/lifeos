import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/sqlcipher_key_escape.dart';

/// Finance tables whose content the v22 owner migration must carry unchanged.
const financeRollbackTables = [
  'finance_profiles',
  'assets',
  'finance_transactions',
  'portfolio_snapshots',
  'finance_budgets',
  'finance_goals',
  'subscriptions',
];

/// The v22 owner migration aborts (and rolls back) with this when anything it
/// would carry over is not byte-for-byte the same afterwards.
final class FinanceMigrationVerificationFailed implements Exception {
  const FinanceMigrationVerificationFailed(this.table);
  final String table;
  @override
  String toString() => 'FinanceMigrationVerificationFailed($table)';
}

/// The rollback point could not be created and verified; the migration must
/// not run (fail closed, data untouched).
final class FinanceRollbackPointUnavailable implements Exception {
  const FinanceRollbackPointUnavailable(this.reason);
  final String reason;
  @override
  String toString() => 'FinanceRollbackPointUnavailable($reason)';
}

/// Order-independent digest of every row and column of [table] except
/// [excludedColumns]: IDs, amounts, timestamps and deletedAt all count.
String financeTableDigest(
  Database db,
  String table, {
  Set<String> excludedColumns = const {},
}) => financeRowsDigest(
  db.select('SELECT * FROM "$table"'),
  excludedColumns: excludedColumns,
);

/// Shared by the raw-file check and the in-migration (Drift) verification.
String financeRowsDigest(
  Iterable<Map<String, Object?>> rows, {
  Set<String> excludedColumns = const {},
}) {
  final encoded = <String>[
    for (final row in rows)
      jsonEncode({
        for (final column in row.keys.toList()..sort())
          if (!excludedColumns.contains(column)) column: row[column],
      }),
  ]..sort();
  return '${encoded.length}:${sha256.convert(utf8.encode(encoded.join('\n')))}';
}

Map<String, String> financeDigests(
  Database db, {
  Set<String> excludedColumns = const {},
}) => {
  for (final table in financeRollbackTables)
    table: financeTableDigest(db, table, excludedColumns: excludedColumns),
};

/// lifeos-03: a consistent, encrypted rollback point of the whole main
/// database, taken with the app's own connection CLOSED before the v22 owner
/// migration first runs. It is a page-level copy of the already SQLCipher-
/// encrypted file (no plaintext is ever written), checkpointed first so the
/// copy is self-contained, then reopened with the same key and verified:
/// encrypted header, integrity, schema version and per-table finance digests.
///
/// The migration itself is transactional and verifies its own result; this
/// point additionally survives a committed-but-wrong result or a damaged
/// main file, and [restore] puts the exact pre-migration database back.
/// Full-device erasure deletes it with the other database files.
abstract final class FinanceRollbackPoint {
  /// The main encrypted database file name; shared with db_factory.dart and
  /// the account-erasure service so there is a single definition.
  static const mainFileName = 'lifeos_encrypted.sqlite';
  static const fileName = 'lifeos_encrypted.pre-v22.sqlite';
  static const _ownerSchemaVersion = 22;
  static const _sqliteMagic = 'SQLite format 3\u0000';

  /// Type and SQLite code only (no path, no statement): the recovery screen
  /// tells a full disk (13) from a damaged file (11, 26) by the code.
  static String _cause(Object e) => e is SqliteException
      ? 'SqliteException(${e.extendedResultCode})'
      : '${e.runtimeType}';

  static void _openKeyed(Database db, String key) {
    db.execute("PRAGMA cipher = 'sqlcipher'");
    db.execute('PRAGMA legacy = 4');
    db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
  }

  static int _userVersion(Database db) =>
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

  static File pointFor(File mainDb) =>
      File('${mainDb.parent.path}${Platform.pathSeparator}$fileName');

  /// Must run before any connection to [mainDb] is opened by the app.
  /// Returns the verified point, or null when no point is needed (new
  /// database, or already at/after the owner schema). Throws
  /// [FinanceRollbackPointUnavailable] when a needed point cannot be made.
  static File? ensureBeforeOwnerMigration({
    required File mainDb,
    required String key,
  }) {
    if (!mainDb.existsSync()) return null;
    final point = pointFor(mainDb);
    final Database source;
    try {
      source = sqlite3.open(mainDb.path);
    } catch (e) {
      throw FinanceRollbackPointUnavailable('open: ${_cause(e)}');
    }
    Map<String, String> expected;
    int version;
    try {
      _openKeyed(source, key);
      version = _userVersion(source);
      if (version == 0 || version >= _ownerSchemaVersion) return null;
      if (point.existsSync() && _usable(point, key, version)) return point;
      // Fold the WAL into the main file so a single-file copy is complete.
      source.execute('PRAGMA wal_checkpoint(TRUNCATE)');
      expected = financeDigests(source);
    } catch (e) {
      if (e is FinanceRollbackPointUnavailable) rethrow;
      // Wrong key: keep the original SqliteException so the boot classifier
      // reports a cipher mismatch. Still fail-closed: nothing is migrated.
      if (e is SqliteException &&
          e.message.toLowerCase().contains('not a database')) {
        rethrow;
      }
      throw FinanceRollbackPointUnavailable('read: ${_cause(e)}');
    } finally {
      source.close();
    }
    final wal = File('${mainDb.path}-wal');
    if (wal.existsSync() && wal.lengthSync() > 0) {
      throw const FinanceRollbackPointUnavailable('wal not empty');
    }
    final temp = File('${point.path}.tmp');
    try {
      if (temp.existsSync()) temp.deleteSync();
      mainDb.copySync(temp.path);
      if (!_verify(temp, key, version, expected)) {
        throw const FinanceRollbackPointUnavailable('verification');
      }
      temp.renameSync(point.path);
      return point;
    } catch (e) {
      if (temp.existsSync()) temp.deleteSync();
      if (e is FinanceRollbackPointUnavailable) rethrow;
      throw FinanceRollbackPointUnavailable('copy: ${_cause(e)}');
    }
  }

  /// An older copy that cannot be read is simply replaced: it must not keep a
  /// healthy database from opening.
  static bool _usable(File point, String key, int version) {
    try {
      return _verify(point, key, version, null);
    } catch (_) {
      return false;
    }
  }

  /// Encrypted, opens with [key], intact, same version and (when given) the
  /// same finance content as the source.
  static bool _verify(
    File file,
    String key,
    int version,
    Map<String, String>? expected,
  ) {
    if (_isPlaintext(file)) return false;
    final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      _openKeyed(db, key);
      if (db.select('PRAGMA integrity_check').single.values.single != 'ok') {
        return false;
      }
      if (_userVersion(db) != version) return false;
      if (expected == null) return true;
      final actual = financeDigests(db);
      return expected.keys.every((t) => expected[t] == actual[t]);
    } on SqliteException catch (e) {
      // L2-013: could not be read right now is not "the copy is damaged".
      if (const {5, 6, 7, 10, 13, 14}.contains(e.resultCode)) {
        throw FinanceRollbackPointUnavailable('verification: ${_cause(e)}');
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      db.close();
    }
  }

  /// Puts the exact pre-migration database back. The app's connection to
  /// [mainDb] must be closed. The point itself is kept.
  static void restore({required File mainDb, required String key}) {
    final point = pointFor(mainDb);
    if (!point.existsSync()) {
      throw const FinanceRollbackPointUnavailable('missing');
    }
    final check = sqlite3.open(point.path, mode: OpenMode.readOnly);
    final int version;
    try {
      _openKeyed(check, key);
      version = _userVersion(check);
    } finally {
      check.close();
    }
    if (!_verify(point, key, version, null)) {
      throw const FinanceRollbackPointUnavailable('verification');
    }
    for (final suffix in ['-wal', '-shm']) {
      final side = File('${mainDb.path}$suffix');
      if (side.existsSync()) side.deleteSync();
    }
    final temp = File('${mainDb.path}.restore.tmp');
    point.copySync(temp.path);
    temp.renameSync(mainDb.path);
  }

  /// LIFE-P0-06d: after an account-only erasure the pre-v22 copy would keep
  /// the erased account's ownerless finance rows on the device, and it cannot
  /// be purged by owner. It is only a fallback for a failed v22 migration, so
  /// once the main database is at/after the owner schema it is deleted.
  /// Below that (or an unknown version) it is kept. Returns true when a copy
  /// was removed; throws (FileSystemException) when it exists but cannot be.
  static bool deleteAfterOwnerMigration({
    required File mainDb,
    required int? userVersion,
  }) {
    if (userVersion == null || userVersion < _ownerSchemaVersion) return false;
    var existed = false;
    Object? firstError;
    for (final file in [
      pointFor(mainDb),
      File('${pointFor(mainDb).path}.tmp'),
    ]) {
      if (FileSystemEntity.typeSync(file.path, followLinks: false) ==
          FileSystemEntityType.notFound) {
        continue;
      }
      existed = true;
      try {
        file.deleteSync();
      } catch (e) {
        firstError ??= e; // still try the remaining file
      }
    }
    if (firstError != null) throw firstError;
    return existed;
  }

  static void delete(File mainDb) {
    for (final file in [
      pointFor(mainDb),
      File('${pointFor(mainDb).path}.tmp'),
    ]) {
      if (file.existsSync()) file.deleteSync();
    }
  }
}
