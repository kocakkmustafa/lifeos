// lifeos-03: consistent encrypted rollback point before the v22 finance owner
// migration, and an atomic migration that restores exact v21 on any fault.
// Synthetic data only; SQLCipher (sqlite3mc) file databases in a temp dir.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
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

/// Exact v21 schema, encrypted, WAL, with synthetic legacy finance rows
/// (including a soft-deleted row) in all seven finance tables.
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
    db.execute(
      "INSERT INTO finance_profiles (user_id, monthly_income, "
      "monthly_fixed_expense, risk_profile, currency, created_at, updated_at) "
      "VALUES ('local_user', 4100.5, 1200, 'balanced', 'TRY', $t, $t)",
    );
    for (var i = 0; i < 40; i++) {
      final deleted = i == 7 ? '${t + 99}' : 'NULL';
      db.execute(
        "INSERT INTO finance_transactions (id, date, type, amount, category, "
        "note, created_at, updated_at, deleted_at) VALUES ('tx-$i', "
        "'2026-10-${(i % 28 + 1).toString().padLeft(2, '0')}', 'expense', "
        "${i * 1.25}, 'c$i', 'n$i', ${t + i}, ${t + i}, $deleted)",
      );
    }
    db.execute(
      "INSERT INTO assets (id, asset_name, asset_type, quantity, avg_price, "
      "created_at, updated_at) VALUES ('as-1', 'Fund', 'fund', 3, 1000, $t, $t)",
    );
    db.execute(
      "INSERT INTO portfolio_snapshots (id, date, total_value, daily_change, "
      "created_at, updated_at) VALUES ('sn-1', '2026-10-20', 3000, 12, $t, $t)",
    );
    db.execute(
      "INSERT INTO finance_budgets (id, category, monthly_limit, currency, "
      "created_at, updated_at) VALUES ('bu-1', 'food', 500, 'TRY', $t, $t)",
    );
    db.execute(
      "INSERT INTO finance_goals (id, name, target_amount, created_at, "
      "updated_at, deleted_at) VALUES ('go-1', 'Goal', 9000, $t, $t, ${t + 5})",
    );
    db.execute(
      "INSERT INTO subscriptions (id, title, amount, next_charge_date, "
      "created_at, updated_at) VALUES ('su-1', 'Rent', 900, '2026-11-01', $t, "
      "$t)",
    );
  } finally {
    db.close();
  }
}

Map<String, Object?> _read(File file) {
  final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
  try {
    _cipher(db);
    final columns = db
        .select('PRAGMA table_info(finance_transactions)')
        .map((r) => r['name'])
        .toList();
    return {
      'version': db.select('PRAGMA user_version').single.values.single,
      'hasOwner': columns.contains('owner_ref'),
      'digests': financeDigests(db, excludedColumns: {'owner_ref'}),
      'integrity': db.select('PRAGMA integrity_check').single.values.single,
    };
  } finally {
    db.close();
  }
}

AppDatabase _open(File file) =>
    AppDatabase.forTesting(NativeDatabase(file, setup: _cipher));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late File main;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_fin_rollback_');
    main = File('${root.path}/lifeos_encrypted.sqlite');
    _seedEncryptedV21(main);
  });

  tearDown(() async {
    AppDatabase.debugOwnerMigrationFault = null;
    await root.delete(recursive: true);
  });

  test(
    'LIFE-P0-06d: real pre-v22 copy is deleted only after v22 migration',
    () async {
      final point = FinanceRollbackPoint.ensureBeforeOwnerMigration(
        mainDb: main,
        key: _key,
      )!;
      File('${point.path}.tmp').writeAsBytesSync([1]);
      // Still v21: the copy is the rollback net and stays.
      expect(
        FinanceRollbackPoint.deleteAfterOwnerMigration(
          mainDb: main,
          userVersion: 21,
        ),
        isFalse,
      );
      expect(point.existsSync(), isTrue);
      final db = _open(main);
      try {
        final version =
            (await db.customSelect('PRAGMA user_version').getSingle())
                    .data
                    .values
                    .single
                as int;
        expect(version, greaterThanOrEqualTo(22));
        expect(
          FinanceRollbackPoint.deleteAfterOwnerMigration(
            mainDb: main,
            userVersion: version,
          ),
          isTrue,
        );
      } finally {
        await db.close();
      }
      expect(point.existsSync(), isFalse);
      expect(File('${point.path}.tmp').existsSync(), isFalse);
    },
  );

  test('rollback point is an encrypted, verified, consistent copy', () {
    final original = _read(main);
    final point = FinanceRollbackPoint.ensureBeforeOwnerMigration(
      mainDb: main,
      key: _key,
    )!;
    expect(point.path, endsWith(FinanceRollbackPoint.fileName));
    final head = point.openSync().readSync(16);
    expect(latin1.decode(head), isNot('SQLite format 3\u0000'));
    expect(
      File('${main.path}-wal').existsSync() &&
          File('${main.path}-wal').lengthSync() > 0,
      isFalse,
    );
    expect(_read(point), original);
    // The wrong key cannot read it: no plaintext route to the data.
    final wrong = sqlite3.open(point.path, mode: OpenMode.readOnly);
    try {
      wrong.execute("PRAGMA cipher = 'sqlcipher'");
      wrong.execute('PRAGMA legacy = 4');
      wrong.execute("PRAGMA key = 'not-the-key'");
      expect(
        () => wrong.select('SELECT COUNT(*) FROM finance_transactions'),
        throwsA(isA<SqliteException>()),
      );
    } finally {
      wrong.close();
    }
    // Idempotent: a verified point is reused, never silently replaced.
    final mtime = point.lastModifiedSync();
    FinanceRollbackPoint.ensureBeforeOwnerMigration(mainDb: main, key: _key);
    expect(point.lastModifiedSync(), mtime);
    // Not needed for a database already at/after the owner schema.
  });

  for (final fault in ['columns', 'profiles', 'snapshots', 'verified']) {
    test('fault after "$fault" leaves the exact v21 database', () async {
      final original = _read(main);
      AppDatabase.debugOwnerMigrationFault = fault;
      final db = _open(main);
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      final after = _read(main);
      expect(after, original, reason: 'IDs, fields and deletedAt unchanged');
      expect(after['hasOwner'], isFalse);
      expect(after['version'], 21);

      // The next normal start migrates successfully, content preserved.
      AppDatabase.debugOwnerMigrationFault = null;
      final retry = _open(main);
      await retry.customSelect('SELECT 1').get();
      await retry.close();
      final migrated = _read(main);
      expect(migrated['version'], 27);
      expect(migrated['hasOwner'], isTrue);
      expect(migrated['digests'], original['digests']);
      expect(migrated['integrity'], 'ok');
    });
  }

  test('restore puts the exact pre-migration database back', () async {
    final original = _read(main);
    FinanceRollbackPoint.ensureBeforeOwnerMigration(mainDb: main, key: _key);
    final db = _open(main);
    await db.customSelect('SELECT 1').get();
    await db.customStatement(
      "UPDATE finance_transactions SET amount = -1 WHERE id = 'tx-3'",
    );
    await db.close();
    expect(_read(main)['version'], 27);

    FinanceRollbackPoint.restore(mainDb: main, key: _key);
    expect(_read(main), original);
    expect(FinanceRollbackPoint.pointFor(main).existsSync(), isTrue);
    FinanceRollbackPoint.delete(main);
    expect(FinanceRollbackPoint.pointFor(main).existsSync(), isFalse);
  });

  test('a wrong key keeps the original error for the boot classifier', () {
    expect(
      () => FinanceRollbackPoint.ensureBeforeOwnerMigration(
        mainDb: main,
        key: 'not-the-key',
      ),
      throwsA(isA<SqliteException>().having((e) => e.resultCode, 'code', 26)),
    );
  });

  test('an older copy that cannot be read is replaced, not a dead end', () {
    final old = FinanceRollbackPoint.ensureBeforeOwnerMigration(
      mainDb: main,
      key: _key,
    )!;
    final holder = sqlite3.open(old.path);
    try {
      _cipher(holder);
      holder.execute('BEGIN EXCLUSIVE');
      final fresh = FinanceRollbackPoint.ensureBeforeOwnerMigration(
        mainDb: main,
        key: _key,
      );
      expect(fresh?.path, old.path);
    } finally {
      holder.close();
    }
    final db = sqlite3.open(old.path);
    _cipher(db);
    expect(db.select('PRAGMA integrity_check').single.values.single, 'ok');
    db.close();
  });

  test('a read failure keeps the SQLite code', () {
    // Page 1 stays readable (key and version), everything after it does not.
    final bytes = main.readAsBytesSync();
    for (var i = 4096; i < bytes.length; i++) {
      bytes[i] ^= 0xff;
    }
    main.writeAsBytesSync(bytes);
    expect(
      () => FinanceRollbackPoint.ensureBeforeOwnerMigration(
        mainDb: main,
        key: _key,
      ),
      throwsA(
        isA<FinanceRollbackPointUnavailable>().having(
          (e) => e.reason,
          'reason',
          startsWith('read: SqliteException('),
        ),
      ),
    );
  });

  test('no point is taken for a fresh or already-migrated database', () async {
    final db = _open(main);
    await db.customSelect('SELECT 1').get();
    await db.close();
    expect(
      FinanceRollbackPoint.ensureBeforeOwnerMigration(mainDb: main, key: _key),
      isNull,
    );
    final fresh = File('${root.path}/missing.sqlite');
    expect(
      FinanceRollbackPoint.ensureBeforeOwnerMigration(mainDb: fresh, key: _key),
      isNull,
    );
  });

  test('non-empty WAL is a FinanceRollbackPointUnavailable, no copy', () {
    // A reader pinned to an old snapshot blocks wal_checkpoint(TRUNCATE), so
    // the WAL stays non-empty when the point is taken.
    final reader = sqlite3.open(main.path);
    final writer = sqlite3.open(main.path);
    try {
      _cipher(reader);
      reader.execute('BEGIN');
      reader.select('SELECT COUNT(*) FROM assets');
      _cipher(writer);
      writer.execute(
        "INSERT INTO assets (id, asset_name, asset_type, quantity, "
        "avg_price, created_at, updated_at) VALUES ('as-2', 'Fund2', "
        "'fund', 1, 1, 1760000000, 1760000000)",
      );
      expect(File('${main.path}-wal').lengthSync(), greaterThan(0));
      expect(
        () => FinanceRollbackPoint.ensureBeforeOwnerMigration(
          mainDb: main,
          key: _key,
        ),
        throwsA(
          isA<FinanceRollbackPointUnavailable>().having(
            (e) => e.reason,
            'reason',
            'wal not empty',
          ),
        ),
      );
      expect(FinanceRollbackPoint.pointFor(main).existsSync(), isFalse);
      expect(
        File('${FinanceRollbackPoint.pointFor(main).path}.tmp').existsSync(),
        isFalse,
      );
    } finally {
      writer.close();
      reader.close();
    }
  });
}
