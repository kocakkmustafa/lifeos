// YENI-11: generic encrypted backup + preflight + rollback around any Drift
// schema upgrade (generalises finance_owner_migration_rollback_test.dart).
// Real upgrade under test: v21 -> v24 (AppDatabase.schemaVersion == 24).
// Synthetic data only; SQLCipher (sqlite3mc) files in a temp dir.
import 'dart:io';

import 'package:drift/drift.dart' show LazyDatabase;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/encrypted_migration_guard.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/data/database/app_database.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

const _key = 'c3ludGhldGljLXRlc3Qta2V5LWJhc2U2NHVybA_-';

void _cipher(Database db) {
  db.execute("PRAGMA cipher = 'sqlcipher'");
  db.execute('PRAGMA legacy = 4');
  db.execute("PRAGMA key = '${escapeSqlCipherKey(_key)}'");
}

void _seedEncryptedV21(File file) {
  final db = sqlite3.open(file.path);
  try {
    _cipher(db);
    db.execute('PRAGMA journal_mode = WAL');
    final sql = File('test/fixtures/app_schema_v21.sql').readAsStringSync();
    for (final statement in sql.split(';\n')) {
      if (statement.trim().isNotEmpty) db.execute(statement);
    }
    db.execute('PRAGMA user_version = 21');
    const t = 1760000000;
    db.execute(
      "INSERT INTO user_profiles (id, created_at, updated_at, name, age, "
      "gender, height_cm, weight_kg) VALUES ('local_user', $t, $t, "
      "'Synthetic', 30, 'other', 170, 70)",
    );
    for (var i = 0; i < 60; i++) {
      db.execute(
        "INSERT INTO finance_transactions (id, date, type, amount, category, "
        "note, created_at, updated_at) VALUES ('tx-$i', '2026-10-01', "
        "'expense', ${i * 1.25}, 'c$i', '${'n' * 200}', ${t + i}, ${t + i})",
      );
    }
  } finally {
    db.close();
  }
}

/// Runs [body] against the keyed file with a raw connection.
T _raw<T>(File file, T Function(Database db) body) {
  final db = sqlite3.open(file.path);
  try {
    _cipher(db);
    return body(db);
  } finally {
    db.close();
  }
}

int _version(File f) =>
    _raw(f, (db) => db.select('PRAGMA user_version').single.values.single)
        as int;

int _count(File f) =>
    _raw(
          f,
          (db) => db
              .select('SELECT COUNT(*) FROM finance_transactions')
              .single
              .values
              .single,
        )
        as int;

AppDatabase _open(File file) =>
    AppDatabase.forTesting(NativeDatabase(file, setup: _cipher));

Future<void> _upgrade(File file) async {
  final db = _open(file);
  try {
    await db.customSelect('SELECT 1').get();
  } finally {
    await db.close();
  }
}

Future<T> _guarded<T>(File file, Future<T> Function() action) =>
    EncryptedMigrationGuard.protect(
      mainDb: file,
      key: _key,
      targetVersion: appSchemaVersion,
      action: action,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late File main;
  late File backup;
  late List<String> warnings;

  setUp(() async {
    warnings = [];
    EncryptedMigrationGuard.onWarning = warnings.add;
    root = await Directory.systemTemp.createTemp('lifeos_enc_guard_');
    main = File('${root.path}/lifeos_encrypted.sqlite');
    backup = EncryptedMigrationGuard.backupFor(main);
    _seedEncryptedV21(main);
  });

  tearDown(() async {
    EncryptedMigrationGuard.copyFile = (from, to) => from.copySync(to.path);
    EncryptedMigrationGuard.deleteFile = (f) => f.deleteSync();
    EncryptedMigrationGuard.onWarning = (_) {};
    AppDatabase.debugOwnerMigrationFault = null;
    EncryptedMigrationGuard.pending = null;
    await root.delete(recursive: true);
  });

  test(
    '(1) fault in the middle of the upgrade restores the exact bytes',
    () async {
      final before = main.readAsBytesSync();
      AppDatabase.debugOwnerMigrationFault = 'profiles';
      await expectLater(
        _guarded(main, () => _upgrade(main)),
        throwsA(anything),
      );
      expect(
        main.readAsBytesSync(),
        before,
        reason: 'byte for byte pre-upgrade',
      );
      expect(_version(main), 21);
      expect(
        backup.existsSync(),
        isFalse,
        reason: 'backup consumed by restore',
      );
      expect(File('${main.path}-wal').existsSync(), isFalse);
    },
  );

  test(
    '(2a) foreign_key_check violation does not block: backup taken, warned',
    () async {
      _raw(main, (db) {
        db.execute(
          "INSERT INTO routine_logs (id, routine_id, date, completed, "
          "created_at, updated_at) VALUES ('l1', 'no-such-routine', "
          "'2026-10-01', 1, 1, 1)",
        );
      });
      var started = false;
      var backupSeen = false;
      await _guarded(main, () async {
        started = true;
        backupSeen = backup.existsSync();
        await _upgrade(main);
      });
      expect(started, isTrue);
      expect(backupSeen, isTrue, reason: 'backup still taken');
      expect(
        warnings.any((w) => w.contains('foreign_key_check: 1 row(s) in')),
        isTrue,
      );
      expect(warnings.join(), isNot(contains('no-such-routine')));
      expect(_version(main), appSchemaVersion);
      expect(backup.existsSync(), isFalse);
    },
  );

  test('(5) backup copy failure: upgrade proceeds, no leftovers', () async {
    EncryptedMigrationGuard.copyFile = (from, to) {
      to.writeAsBytesSync([1, 2, 3]); // partial file
      throw const FileSystemException('disk full');
    };
    var started = false;
    await _guarded(main, () async {
      started = true;
      await _upgrade(main);
    });
    expect(started, isTrue);
    expect(_version(main), appSchemaVersion);
    expect(backup.existsSync(), isFalse);
    expect(File('${backup.path}.tmp').existsSync(), isFalse);
    expect(warnings.any((w) => w.contains('backup skipped')), isTrue);
  });

  test('(6) WAL stays non-empty: no backup, upgrade proceeds', () async {
    final reader = sqlite3.open(main.path);
    final writer = sqlite3.open(main.path);
    try {
      _cipher(reader);
      reader.execute('BEGIN');
      reader.select('SELECT COUNT(*) FROM finance_transactions');
      _cipher(writer);
      writer.execute(
        "UPDATE finance_transactions SET note = 'x' WHERE id = 'tx-1'",
      );
      expect(File('${main.path}-wal').lengthSync(), greaterThan(0));
      final b = EncryptedMigrationGuard.prepare(
        mainDb: main,
        key: _key,
        targetVersion: appSchemaVersion,
      );
      expect(b, isNull);
      expect(backup.existsSync(), isFalse);
      expect(File('${backup.path}.tmp').existsSync(), isFalse);
      expect(warnings.any((w) => w.contains('wal not empty')), isTrue);
    } finally {
      writer.close();
      reader.close();
    }
  });

  AppDatabase openGuarded() => AppDatabase.forTesting(
    GuardedLazyDatabase(() async => NativeDatabase(main, setup: _cipher)),
  );

  test('(7) e2e: failing real upgrade through the guarded executor restores '
      'the exact bytes and leaves no backup', () async {
    final before = main.readAsBytesSync();
    EncryptedMigrationGuard.pending = EncryptedMigrationGuard.prepare(
      mainDb: main,
      key: _key,
      targetVersion: appSchemaVersion,
    );
    expect(backup.existsSync(), isTrue);
    AppDatabase.debugOwnerMigrationFault = 'profiles';
    final db = openGuarded();
    await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
    expect(main.readAsBytesSync(), before);
    expect(backup.existsSync(), isFalse);
    expect(EncryptedMigrationGuard.pending, isNull);
  });

  test('(8) e2e: process dies after a failed upgrade; next start restores '
      'the exact pre-upgrade bytes', () async {
    final before = main.readAsBytesSync();
    EncryptedMigrationGuard.pending = EncryptedMigrationGuard.prepare(
      mainDb: main,
      key: _key,
      targetVersion: appSchemaVersion,
    );
    AppDatabase.debugOwnerMigrationFault = 'verified';
    // Plain LazyDatabase: nothing finishes the guard, like a killed process.
    final db = AppDatabase.forTesting(
      LazyDatabase(() async => NativeDatabase(main, setup: _cipher)),
    );
    await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
    await db.close();
    EncryptedMigrationGuard.pending = null;
    expect(backup.existsSync(), isTrue);

    AppDatabase.debugOwnerMigrationFault = null;
    final next = EncryptedMigrationGuard.prepare(
      mainDb: main,
      key: _key,
      targetVersion: appSchemaVersion,
    )!;
    expect(main.readAsBytesSync(), before);
    EncryptedMigrationGuard.pending = next;
    final ok = openGuarded();
    await ok.customSelect('SELECT 1').get();
    await ok.close();
    expect(_version(main), appSchemaVersion);
    expect(backup.existsSync(), isFalse, reason: 'cleaned after full open');
    expect(_count(main), 60);
  });

  test(
    '(2b) damaged pages (quick_check): upgrade never starts, typed error',
    () async {
      final bytes = main.readAsBytesSync();
      expect(bytes.length, greaterThan(4096 * 6));
      final damaged = [...bytes];
      for (var i = 4096 * 4; i < 4096 * 4 + 64; i++) {
        damaged[i] = damaged[i] ^ 0xff;
      }
      main.writeAsBytesSync(damaged);
      var started = false;
      await expectLater(
        _guarded(main, () async {
          started = true;
        }),
        throwsA(
          isA<EncryptedMigrationPreflightFailed>().having(
            (e) => e.reason,
            'reason',
            'quick_check',
          ),
        ),
      );
      expect(started, isFalse);
      expect(main.readAsBytesSync(), damaged, reason: 'file untouched');
      expect(backup.existsSync(), isFalse);
    },
  );

  test('(3) a clean upgrade keeps data and cleans the backup', () async {
    var backupSeenDuringUpgrade = false;
    await _guarded(main, () async {
      backupSeenDuringUpgrade = backup.existsSync();
      await _upgrade(main);
    });
    expect(backupSeenDuringUpgrade, isTrue);
    expect(backup.existsSync(), isFalse);
    expect(File('${backup.path}.tmp').existsSync(), isFalse);
    expect(_version(main), appSchemaVersion);
    expect(_count(main), 60);
  });

  test('backup is an encrypted copy of the pre-upgrade file', () {
    final before = main.readAsBytesSync();
    final b = EncryptedMigrationGuard.prepare(
      mainDb: main,
      key: _key,
      targetVersion: appSchemaVersion,
    )!;
    expect(b.version, 21);
    expect(backup.readAsBytesSync(), before);
    expect(
      String.fromCharCodes(backup.readAsBytesSync().take(15)),
      isNot('SQLite format 3'),
    );
    b.complete();
  });

  test('no backup for a fresh file or an already current database', () async {
    expect(
      EncryptedMigrationGuard.prepare(
        mainDb: File('${root.path}/missing.sqlite'),
        key: _key,
        targetVersion: appSchemaVersion,
      ),
      isNull,
    );
    await _upgrade(main);
    // Leftover from an upgrade that finished but was not cleaned up.
    main.copySync(backup.path);
    expect(
      EncryptedMigrationGuard.prepare(
        mainDb: main,
        key: _key,
        targetVersion: appSchemaVersion,
      ),
      isNull,
    );
    expect(backup.existsSync(), isFalse);
  });

  test(
    '(4) leftover backup of an interrupted upgrade is restored at start',
    () async {
      // Why restore (not a typed error): same version means the upgrade never
      // completed, nothing could have been written since, and the backup is the
      // verified exact pre-upgrade state; a half-applied main must not be
      // trusted. A typed error would leave the user locked out of own data.
      final before = main.readAsBytesSync();
      EncryptedMigrationGuard.prepare(
        mainDb: main,
        key: _key,
        targetVersion: appSchemaVersion,
      ); // process "killed" here: backup stays
      _raw(main, (db) => db.execute('DELETE FROM finance_transactions'));
      expect(_count(main), 0);

      final b = EncryptedMigrationGuard.prepare(
        mainDb: main,
        key: _key,
        targetVersion: appSchemaVersion,
      )!;
      expect(_count(main), 60);
      expect(_version(main), 21);
      expect(main.readAsBytesSync(), before);
      b.complete(); // still v21: not at target, so the backup must stay
      expect(backup.existsSync(), isTrue);
    },
  );

  test('(4b) unverifiable leftover backup is dropped when main is intact', () {
    backup.writeAsBytesSync(List.filled(8192, 7));
    final b = EncryptedMigrationGuard.prepare(
      mainDb: main,
      key: _key,
      targetVersion: appSchemaVersion,
    )!;
    expect(b.version, 21);
    expect(_count(main), 60);
    b.complete();
  });

  test('wrong key is not swallowed or retyped', () {
    expect(
      () => EncryptedMigrationGuard.prepare(
        mainDb: main,
        key: 'a-different-key',
        targetVersion: appSchemaVersion,
      ),
      throwsA(isA<SqliteException>()),
    );
    expect(backup.existsSync(), isFalse);
  });

  test(
    '(9) backup cleanup failure after a good upgrade never fails the open',
    () async {
      EncryptedMigrationGuard.pending = EncryptedMigrationGuard.prepare(
        mainDb: main,
        key: _key,
        targetVersion: appSchemaVersion,
      );
      EncryptedMigrationGuard.deleteFile = (f) =>
          throw const FileSystemException('cannot delete');
      final db = openGuarded();
      await db.customSelect('SELECT 1').get(); // must not throw
      await db.close();
      expect(_version(main), appSchemaVersion);
      expect(backup.existsSync(), isTrue, reason: 'kept for the next prepare');
      expect(warnings.any((w) => w.contains('cleanup deferred')), isTrue);
      // Next start: version >= target drops the stale backup.
      EncryptedMigrationGuard.deleteFile = (f) => f.deleteSync();
      expect(
        EncryptedMigrationGuard.prepare(
          mainDb: main,
          key: _key,
          targetVersion: appSchemaVersion,
        ),
        isNull,
      );
      expect(backup.existsSync(), isFalse);
    },
  );

  test('(10) close failure after a failed open: no restore under a live '
      'handle, backup stays for the next start', () async {
    EncryptedMigrationGuard.pending = EncryptedMigrationGuard.prepare(
      mainDb: main,
      key: _key,
      targetVersion: appSchemaVersion,
    );
    AppDatabase.debugOwnerMigrationFault = 'profiles';
    final db = AppDatabase.forTesting(
      _CloseFails(() async => NativeDatabase(main, setup: _cipher)),
    );
    await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
    expect(backup.existsSync(), isTrue, reason: 'no rollback happened');
    expect(File('${main.path}.restore.tmp').existsSync(), isFalse);
  });

  test('(11) transient open error is not a defect: no backup, no block', () {
    Process.runSync('chmod', ['000', main.path]);
    try {
      final b = EncryptedMigrationGuard.prepare(
        mainDb: main,
        key: _key,
        targetVersion: appSchemaVersion,
      );
      expect(b, isNull);
      expect(backup.existsSync(), isFalse);
      expect(warnings.any((w) => w.contains('backup skipped: open')), isTrue);
    } finally {
      Process.runSync('chmod', ['644', main.path]);
    }
  });

  test('(12) discardBackups removes the backup and its .tmp only', () {
    backup.writeAsBytesSync([1]);
    File('${backup.path}.tmp').writeAsBytesSync([1]);
    EncryptedMigrationGuard.discardBackups(root);
    expect(backup.existsSync(), isFalse);
    expect(File('${backup.path}.tmp').existsSync(), isFalse);
    expect(main.existsSync(), isTrue);
  });

  // Production executor (db_factory): OpenFailureTolerantLazyDatabase extends
  // GuardedLazyDatabase, so both the guard and the LIFE-229A close rule hold.
  test('(13) production executor: failing real upgrade restores the exact '
      'bytes and leaves no backup', () async {
    final before = main.readAsBytesSync();
    EncryptedMigrationGuard.pending = EncryptedMigrationGuard.prepare(
      mainDb: main,
      key: _key,
      targetVersion: appSchemaVersion,
    );
    AppDatabase.debugOwnerMigrationFault = 'profiles';
    final db = AppDatabase.forTesting(
      OpenFailureTolerantLazyDatabase(
        () async => NativeDatabase(main, setup: _cipher),
      ),
    );
    await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
    expect(main.readAsBytesSync(), before);
    expect(backup.existsSync(), isFalse);
    expect(EncryptedMigrationGuard.pending, isNull);
  });

  test(
    '(14) production executor: opener fails before any executor exists; '
    'the error surfaces, close is quiet, the untouched file is kept',
    () async {
      final before = main.readAsBytesSync();
      EncryptedMigrationGuard.pending = EncryptedMigrationGuard.prepare(
        mainDb: main,
        key: _key,
        targetVersion: appSchemaVersion,
      );
      expect(backup.existsSync(), isTrue);
      final db = AppDatabase.forTesting(
        OpenFailureTolerantLazyDatabase(
          () async => throw StateError('opener failed'),
        ),
      );
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(isA<StateError>()),
      );
      expect(EncryptedMigrationGuard.pending, isNull);
      expect(main.readAsBytesSync(), before);
      expect(backup.existsSync(), isFalse, reason: 'rolled back at once');
      expect(File('${main.path}.restore.tmp').existsSync(), isFalse);
      await expectLater(db.close(), completes);
    },
  );
}

class _CloseFails extends GuardedLazyDatabase {
  _CloseFails(super.opener);
  @override
  Future<void> close() async => throw StateError('close failed');
}
