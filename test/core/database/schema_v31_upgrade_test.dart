// L2-132: the step to schema 31, what a phone knows of the sync of a record.
// The fixture is the schema version 30 created
// (test/fixtures/app_schema_v30.sql). Nothing that was there changes, a cut is
// finished by the next start, and the triggers touch no row of a phone that
// syncs no records. Invented values only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

const _new = ['record_sync', 'record_sync_names', 'record_sync_places'];

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('lifeos_v31_'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> open(File file, {int? maxPages}) async {
    final db = AppDatabase.forTesting(
      NativeDatabase(
        file,
        setup: maxPages == null
            ? null
            : (d) => d.execute('PRAGMA max_page_count = $maxPages'),
      ),
    );
    try {
      await db.customSelect('SELECT 1').get();
    } finally {
      await db.close();
    }
  }

  void record(raw.Database db, String id, {String owner = 'acct:a'}) =>
      db.execute(
        'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
        'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
        "payload, form) VALUES (?, ?, ?, 'task', 1, 5, 6, '2026-12-21', 180, "
        "'userStated', '{\"title\":\"x\"}', 'task')",
        [id, owner, 'new/$id'],
      );

  File old() {
    final file = File('${dir.path}/v30.db');
    final db = raw.sqlite3.open(file.path);
    for (final s in File(
      'test/fixtures/app_schema_v30.sql',
    ).readAsStringSync().split(';\n')) {
      if (s.trim().isNotEmpty) db.execute(s);
    }
    for (var i = 0; i < 40; i++) {
      record(db, 't$i');
    }
    db.execute('PRAGMA user_version = 30');
    db.close();
    return file;
  }

  List<List<Object?>> all(raw.Database db, String sql) => [
    for (final r in db.select(sql)) [...r.values],
  ];

  /// Everything but the new tables, with the rows of `records`.
  Object before31(raw.Database db) => [
    all(
      db,
      'SELECT type, name, sql FROM sqlite_master '
      "WHERE name NOT LIKE '%record_sync%' ORDER BY name",
    ),
    all(db, 'SELECT * FROM records ORDER BY rowid'),
  ];

  Object shape(raw.Database db) => [
    for (final t in _new)
      {
        for (final c in db.select('PRAGMA table_info("$t")'))
          [...c.values].join(' '),
      },
    {
      for (final r in db.select(
        'SELECT name FROM sqlite_master '
        "WHERE name LIKE '%record_sync%' AND name NOT LIKE 'sqlite_%'",
      ))
        r['name'],
    },
  ];

  test('only adds; an upgraded file is like a new one', () async {
    final file = old();
    final b = raw.sqlite3.open(file.path);
    final was = before31(b);
    b.close();
    await open(file);
    final db = raw.sqlite3.open(file.path);
    addTearDown(db.close);
    expect(
      db.select('PRAGMA user_version').single.values.single,
      appSchemaVersion,
    );
    expect(before31(db), was);
    for (final t in _new) {
      expect(db.select('SELECT * FROM $t'), isEmpty, reason: t);
    }
    final fresh = File('${dir.path}/fresh.db');
    await open(fresh);
    final f = raw.sqlite3.open(fresh.path);
    addTearDown(f.close);
    expect(shape(db), shape(f));
  });

  test('a full disk leaves the old file as it was; the next start finishes '
      'the step', () async {
    final file = old();
    final b = raw.sqlite3.open(file.path);
    final was = before31(b);
    final pages = b.select('PRAGMA page_count').single.values.single as int;
    b.close();
    await expectLater(open(file, maxPages: pages + 2), throwsA(anything));
    final cut = raw.sqlite3.open(file.path);
    expect(cut.select('PRAGMA user_version').single.values.single, 30);
    expect(before31(cut), was);
    // A cut after the step and before its version was written.
    cut.close();
    await open(file);
    final half = raw.sqlite3.open(file.path)
      ..execute('PRAGMA user_version = 30')
      ..execute(
        "INSERT INTO record_sync_places (owner_ref, device_id, phone) "
        "VALUES ('acct:a', 'd', 'p')",
      );
    half.close();
    await open(file);
    final db = raw.sqlite3.open(file.path);
    addTearDown(db.close);
    expect(before31(db), was);
    expect(db.select('SELECT * FROM record_sync_places'), hasLength(1));
  });

  test('every change of a row is noticed, and only in its own line', () async {
    final file = old();
    await open(file);
    final db = raw.sqlite3.open(file.path);
    addTearDown(db.close);
    // No line, nothing to do: no line comes from a write.
    record(db, 'n1');
    db.execute("UPDATE records SET payload = '{}' WHERE id = 'n1'");
    expect(db.select('SELECT * FROM record_sync'), isEmpty);

    void line(String id, [String owner = 'acct:a']) => db.execute(
      'INSERT INTO record_sync (owner_ref, id, state, seen, unsent) '
      "VALUES (?, ?, '{}', 1, 0)",
      [owner, id],
    );
    List<Object?> unseen() {
      final ids = [
        for (final r in db.select(
          'SELECT owner_ref, id FROM record_sync WHERE seen = 0 ORDER BY id',
        ))
          '${r['owner_ref']} ${r['id']}',
      ];
      db.execute('UPDATE record_sync SET seen = 1');
      return ids;
    }

    for (final id in ['t1', 't2', 'later']) {
      line(id);
    }
    line('t1', 'acct:b');
    db.execute("UPDATE records SET revision = 1 WHERE id = 't1'");
    expect(unseen(), ['acct:a t1']);
    db.execute("DELETE FROM records WHERE id = 't2'");
    expect(unseen(), ['acct:a t2']);
    record(db, 'later');
    expect(unseen(), ['acct:a later']);
    db.execute("UPDATE records SET owner_ref = 'acct:b' WHERE id = 't1'");
    expect(unseen(), ['acct:a t1', 'acct:b t1']);

    // Once the sync has begun for an owner, a new row of theirs gets a line.
    db.execute(
      'INSERT INTO record_sync_places (owner_ref, device_id, phone) '
      "VALUES ('acct:a', 'd', 'p')",
    );
    record(db, 'n2');
    record(db, 'n3', owner: 'acct:b');
    expect(unseen(), ['acct:a n2']);
    db.execute('INSERT OR REPLACE INTO records SELECT * FROM records');
    expect(unseen(), containsAll(['acct:a n2', 'acct:a t3']));
    expect(
      db
          .select("SELECT state FROM record_sync WHERE id = 'later'")
          .single
          .values,
      ['{}'],
      reason: 'a line that was there keeps what it says',
    );
  });
}
