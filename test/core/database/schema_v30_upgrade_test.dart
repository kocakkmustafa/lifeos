// L2-229: the step to schema 30. The key of a record becomes owner and id,
// a record names its form, the outbox is keyed by its owner. The fixture is
// the schema version 29 created (test/fixtures/app_schema_v29.sql). Every
// row stays, a cut leaves the old file as it was, a second start repeats
// nothing. Invented values only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

const _a = 'acct:a', _b = 'acct:b';
const _added = ['form', 'natural_key', 'updated_at', 'deleted_at'];

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('lifeos_v30_'));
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

  File old({int more = 0}) {
    final file = File('${dir.path}/v29.db');
    final db = raw.sqlite3.open(file.path);
    for (final s in File(
      'test/fixtures/app_schema_v29.sql',
    ).readAsStringSync().split(';\n')) {
      if (s.trim().isNotEmpty) db.execute(s);
    }
    void record(String id, String owner, String source, String kind, int v) =>
        db.execute(
          'INSERT INTO records (id, owner_ref, source_ref, kind, '
          'kind_version, occurred_at, recorded_at, local_day, '
          'utc_offset_minutes, source, revision, deleted, payload) VALUES '
          "(?, ?, ?, ?, ?, 5, 6, '2026-12-21', 180, 'userStated', 3, 1, ?)",
          [id, owner, source, kind, v, '{"title":"$id"}'],
        );
    record('t1', _a, 'new/t1', 'task', 1);
    record('g1', _a, 'drift/finance_goals/["g1"]', 'intent', 2);
    record('b1', _b, 'drift/finance_budgets/["b1"]', 'intent', 2);
    record('n1', _b, 'new/n1', 'note', 1);
    for (var i = 0; i < more; i++) {
      record('m$i', _a, 'new/m$i', 'task', 1);
    }
    for (final (id, rec, owner, rev) in [
      ('z-first', 't1', _a, 1),
      ('a-second', 't1', _a, 2),
      ('m-third', 'b1', _b, 1),
    ]) {
      db.execute(
        'INSERT INTO record_outbox (id, record_id, owner_ref, revision, '
        "journal_id, enqueued_at) VALUES (?, ?, ?, ?, 'j', 9)",
        [id, rec, owner, rev],
      );
    }
    db.execute('PRAGMA user_version = 29');
    db.close();
    return file;
  }

  List<Map<String, Object?>> rows(raw.Database db, String sql) => [
    for (final r in db.select(sql)) {...r},
  ];

  List<String> key(raw.Database db, String table) {
    final cols = [
      for (final c in db.select('PRAGMA table_info("$table")'))
        if ((c['pk'] as int) > 0) (c['pk'] as int, c['name'] as String),
    ]..sort((x, y) => x.$1.compareTo(y.$1));
    return [for (final c in cols) c.$2];
  }

  const oldColumns =
      'SELECT id, owner_ref, source_ref, kind, kind_version, occurred_at, '
      'recorded_at, local_day, utc_offset_minutes, source, revision, deleted, '
      'payload FROM records ORDER BY rowid';

  test('every record stays as it was, names its form and is keyed by owner '
      'and id; the queue keeps its order', () async {
    final file = old();
    final before = raw.sqlite3.open(file.path);
    final was = rows(before, oldColumns);
    expect(key(before, 'records'), ['id'], reason: 'a real 29 file');
    before.close();

    await open(file);
    final db = raw.sqlite3.open(file.path);
    addTearDown(db.close);
    expect(
      db.select('PRAGMA user_version').single.values.single,
      appSchemaVersion,
    );
    expect(was, hasLength(4));
    expect(rows(db, oldColumns), was);
    expect(key(db, 'records'), ['owner_ref', 'id']);
    expect(
      {
        for (final r in db.select('SELECT id, form FROM records'))
          r['id']: r['form'],
      },
      // A note has no form of its own: it is not guessed.
      {'t1': 'task', 'g1': 'finance_goal', 'b1': 'finance_budget', 'n1': null},
    );
    expect(
      rows(
        db,
        'SELECT id, record_id, owner_ref, revision, journal_id, enqueued_at '
        'FROM record_outbox ORDER BY rowid',
      ),
      [
        for (final (rec, owner, rev) in [
          ('t1', _a, 1),
          ('t1', _a, 2),
          ('b1', _b, 1),
        ])
          {
            'id': '$owner|$rec#$rev',
            'record_id': rec,
            'owner_ref': owner,
            'revision': rev,
            'journal_id': 'j',
            'enqueued_at': 9,
          },
      ],
    );
    // Two owners may hold one id now, one owner still not twice.
    void add(String owner, String source) => db.execute(
      'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
      'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
      "payload) VALUES ('t1', ?, ?, 'task', 1, 1, 1, '2026-12-21', 0, "
      "'userStated', '{}')",
      [owner, source],
    );
    add(_b, 'new/t1');
    expect(() => add(_a, 'new/other'), throwsA(isA<raw.SqliteException>()));
  });

  test('a file of today has the same shape as an upgraded one', () async {
    final upgraded = old();
    await open(upgraded);
    final fresh = File('${dir.path}/fresh.db');
    await open(fresh);
    List<Object?> shape(File f) {
      final db = raw.sqlite3.open(f.path);
      try {
        return [
          for (final t in ['records', 'record_outbox']) ...[
            key(db, t),
            {
              for (final c in db.select('PRAGMA table_info("$t")'))
                '${c['name']} ${c['type']} ${c['notnull']} ${c['dflt_value']}',
            },
            {
              for (final i in db.select('PRAGMA index_list("$t")'))
                '${i['unique']} '
                    '${[for (final c in db.select('PRAGMA index_info("${i['name']}")')) c['name']]}',
            },
          ],
        ];
      } finally {
        db.close();
      }
    }

    expect(shape(upgraded), shape(fresh));
  });

  test('a full disk leaves the old file as it was; the next start finishes '
      'the step', () async {
    final file = old(more: 400);
    final before = raw.sqlite3.open(file.path);
    final was = rows(before, oldColumns);
    final pages =
        before.select('PRAGMA page_count').single.values.single as int;
    before.close();
    await expectLater(open(file, maxPages: pages + 2), throwsA(anything));
    final cut = raw.sqlite3.open(file.path);
    expect(cut.select('PRAGMA user_version').single.values.single, 29);
    expect(key(cut, 'records'), ['id']);
    expect(rows(cut, oldColumns), was);
    cut.close();

    await open(file);
    final db = raw.sqlite3.open(file.path);
    addTearDown(db.close);
    expect(key(db, 'records'), ['owner_ref', 'id']);
    expect(rows(db, oldColumns), was);
  });

  test('a step cut before its version was written changes nothing the second '
      'time', () async {
    final file = old();
    await open(file);
    final half = raw.sqlite3.open(file.path);
    half.execute("UPDATE records SET natural_key = 'k', updated_at = 7");
    final was = rows(half, 'SELECT * FROM records ORDER BY rowid');
    final queue = rows(half, 'SELECT * FROM record_outbox ORDER BY rowid');
    half.execute('PRAGMA user_version = 29');
    half.close();
    await open(file);
    final db = raw.sqlite3.open(file.path);
    addTearDown(db.close);
    expect(rows(db, 'SELECT * FROM records ORDER BY rowid'), was);
    expect(rows(db, 'SELECT * FROM record_outbox ORDER BY rowid'), queue);
    expect({
      for (final c in db.select('PRAGMA table_info("records")')) c['name'],
    }, containsAll(_added));
  });
}
