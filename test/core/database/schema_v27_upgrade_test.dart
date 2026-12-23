// L2-038: the way to schema 27 from 1.6.1 (schema 22) and from every schema
// since. The fixtures are the schemas those versions created
// (test/fixtures/app_schema_v<N>.sql). Every old row stays as it was, the
// step only adds, a full disk or a cut leaves the old file as it was and the
// next start finishes the step; a reader of 26 still finds every column.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

const _versions = [22, 23, 24, 25, 26];
const _new27 = {'records', 'record_outbox', 'legacy_holds'};

/// Creates a file of schema [v] with one row in every table.
File _oldFile(Directory dir, int v) {
  final file = File('${dir.path}/v$v.db');
  final db = raw.sqlite3.open(file.path);
  final sql = File('test/fixtures/app_schema_v$v.sql').readAsStringSync();
  for (final s in sql.split(';\n')) {
    if (s.trim().isNotEmpty) db.execute(s);
  }
  db.execute('PRAGMA user_version = $v');
  for (final t in _tables(db)) {
    final names = <String>[], values = <Object?>[];
    final info = db.select('PRAGMA table_info("$t")');
    final pks = info.where((c) => (c['pk'] as int) > 0).length;
    for (final c in info) {
      final name = c['name'] as String;
      final type = (c['type'] as String).toUpperCase();
      final pk = (c['pk'] as int) > 0;
      if (pk && pks == 1 && type == 'INTEGER') continue; // rowid alias
      names.add(name);
      values.add(
        type.contains('INT')
            ? (name.contains('_at') || name == 'ts' ? 1766400000000 : 1)
            : type.contains('REAL')
            ? 1.5
            : type.contains('BLOB')
            ? [1, 2, 3]
            : name == 'date' || name.endsWith('_date')
            ? '2026-12-21'
            : name == 'month'
            ? '2026-12'
            : 'old-$t-$name',
      );
    }
    db.execute(
      'INSERT INTO "$t" (${names.map((n) => '"$n"').join(', ')}) '
      'VALUES (${names.map((_) => '?').join(', ')})',
      values,
    );
  }
  db.close();
  return file;
}

List<String> _tables(raw.Database db) => [
  for (final r in db.select(
    "SELECT name FROM sqlite_master WHERE type = 'table' "
    "AND name NOT LIKE 'sqlite_%' ORDER BY name",
  ))
    r['name'] as String,
];

/// Every row of every table, as the old schema's columns see them.
Map<String, List<Map<String, Object?>>> _rows(
  raw.Database db,
  Map<String, List<String>> columns,
) => {
  for (final e in columns.entries)
    e.key: [
      for (final r in db.select(
        'SELECT ${e.value.map((c) => '"$c"').join(', ')} FROM "${e.key}" '
        'ORDER BY rowid',
      ))
        {for (final c in e.value) c: r[c]},
    ],
};

Map<String, List<String>> _columns(raw.Database db) => {
  for (final t in _tables(db))
    t: [
      for (final c in db.select('PRAGMA table_info("$t")')) c['name'] as String,
    ],
};

Future<void> _open(File file, {int? maxPages}) async {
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

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('lifeos_v27_'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('the fixture of 26 is what schema 26 creates, 27 is the target', () {
    expect(appSchemaVersion, 27);
    final v26 = File('test/fixtures/app_schema_v26.sql').readAsStringSync();
    for (final t in _new27) {
      expect(v26, isNot(contains('"$t"')), reason: t);
    }
    expect(
      v26,
      isNot(contains('"owner_ref" TEXT NOT NULL DEFAULT \'\', "undo_of"')),
    );
  });

  for (final v in _versions) {
    test('from $v: every old row stays, the new tables are empty', () async {
      final file = _oldFile(dir, v);
      final before = raw.sqlite3.open(file.path);
      final oldColumns = _columns(before);
      // The step to 26 names no owner: owner_ref is '' in every old row.
      final rowsBefore = _rows(before, oldColumns);
      before.close();

      await _open(file);

      final after = raw.sqlite3.open(file.path);
      addTearDown(after.close);
      expect(after.select('PRAGMA user_version').single.values.single, 27);
      expect(_rows(after, oldColumns), rowsBefore);
      for (final t in _new27) {
        expect(after.select('SELECT * FROM "$t"'), isEmpty, reason: t);
      }
      if (v < 26) {
        for (final t in oldColumns.keys) {
          final cols = after.select('PRAGMA table_info("$t")');
          if (cols.any((c) => c['name'] == 'owner_ref') &&
              !oldColumns[t]!.contains('owner_ref')) {
            expect(
              {
                for (final r in after.select('SELECT owner_ref FROM "$t"'))
                  r['owner_ref'],
              },
              {''},
              reason: t,
            );
          }
        }
      }
      final journal = {
        for (final c in after.select('PRAGMA table_info("write_journals")'))
          c['name'] as String,
      };
      expect(journal, containsAll(['owner_ref', 'undo_of']));
      final idx = {
        for (final r in after.select(
          "SELECT name FROM sqlite_master WHERE type = 'index'",
        ))
          r['name'] as String,
      };
      expect(
        idx,
        containsAll([
          'idx_write_journals_owner_record',
          'idx_records_owner_kind',
        ]),
      );
    });

    test('from $v: a full disk leaves the old file as it was; the next start '
        'finishes', () async {
      final file = _oldFile(dir, v);
      final before = raw.sqlite3.open(file.path);
      final oldColumns = _columns(before);
      final rowsBefore = _rows(before, oldColumns);
      final pages =
          before.select('PRAGMA page_count').single.values.single! as int;
      before.close();

      // The disk fills at every point of the way, one page later each time.
      var cuts = 0;
      for (var extra = 0; ; extra++) {
        final copy = file.copySync('${dir.path}/v$v-$extra.db');
        try {
          await _open(copy, maxPages: pages + extra);
        } on Object {
          cuts++;
          final mid = raw.sqlite3.open(copy.path);
          expect(
            mid.select('PRAGMA user_version').single.values.single,
            v,
            reason: '+$extra pages',
          );
          expect(_rows(mid, oldColumns), rowsBefore, reason: '+$extra pages');
          mid.close();
          await _open(copy);
          final after = raw.sqlite3.open(copy.path);
          expect(after.select('PRAGMA user_version').single.values.single, 27);
          expect(_rows(after, oldColumns), rowsBefore, reason: '+$extra');
          after.close();
          continue;
        }
        final done = raw.sqlite3.open(copy.path);
        expect(done.select('PRAGMA user_version').single.values.single, 27);
        expect(_rows(done, oldColumns), rowsBefore);
        done.close();
        break;
      }
      expect(cuts, greaterThan(0));
      // ignore: avoid_print
      print('from $v: $cuts cut points');
    });
  }

  test('a step to 27 cut in the middle is finished at the next start', () async {
    final file = _oldFile(dir, 26);
    final half = raw.sqlite3.open(file.path);
    final oldColumns = _columns(half);
    final rowsBefore = _rows(half, oldColumns);
    // What a cut after the first statements leaves without a transaction:
    // one column and one table there, the version still 26.
    half.execute(
      "ALTER TABLE write_journals ADD COLUMN owner_ref TEXT NOT NULL DEFAULT ''",
    );
    half.execute(
      'CREATE TABLE IF NOT EXISTS "legacy_holds" ("id" TEXT NOT NULL, '
      '"owner_ref" TEXT NOT NULL DEFAULT \'\', "source_ref" TEXT NOT NULL, '
      '"legacy_store" TEXT NOT NULL, "legacy_name" TEXT NOT NULL, '
      '"reason" TEXT NOT NULL, "payload" TEXT NOT NULL, '
      '"held_at" INTEGER NOT NULL, PRIMARY KEY ("id"), '
      'UNIQUE ("owner_ref", "source_ref"))',
    );
    half.close();

    await _open(file);
    final after = raw.sqlite3.open(file.path);
    addTearDown(after.close);
    expect(after.select('PRAGMA user_version').single.values.single, 27);
    expect(_rows(after, oldColumns), rowsBefore);
    for (final t in _new27) {
      expect(after.select('SELECT * FROM "$t"'), isEmpty, reason: t);
    }
  });

  test(
    'a file of 27 set back to 26 by an older app is 27 again, rows kept',
    () async {
      final file = _oldFile(dir, 26);
      await _open(file);
      final back = raw.sqlite3.open(file.path);
      final columns = _columns(back);
      final before = _rows(back, columns);
      back.execute('PRAGMA user_version = 26');
      back.close();
      await _open(file);
      final after = raw.sqlite3.open(file.path);
      addTearDown(after.close);
      expect(after.select('PRAGMA user_version').single.values.single, 27);
      expect(_rows(after, columns), before);
    },
  );

  test('a reader of 26 finds every column it reads, unchanged, and can '
      'still insert its rows', () async {
    final file = _oldFile(dir, 26);
    final old = raw.sqlite3.open(file.path);
    final info = {
      for (final t in _tables(old))
        t: {
          for (final c in old.select('PRAGMA table_info("$t")'))
            c['name'] as String: [
              c['type'],
              c['notnull'],
              c['dflt_value'],
              c['pk'],
            ],
        },
    };
    old.close();

    await _open(file);
    final now = raw.sqlite3.open(file.path);
    addTearDown(now.close);
    for (final e in info.entries) {
      final cols = {
        for (final c in now.select('PRAGMA table_info("${e.key}")'))
          c['name'] as String: c,
      };
      for (final c in e.value.entries) {
        final n = cols[c.key];
        expect(n, isNotNull, reason: '${e.key}.${c.key}');
        expect(
          [n!['type'], n['notnull'], n['dflt_value'], n['pk']],
          c.value,
          reason: '${e.key}.${c.key}',
        );
      }
      // A column added by 27 has a default or may be null.
      for (final c in cols.values) {
        if (e.value.containsKey(c['name'])) continue;
        expect(
          c['notnull'] == 0 || c['dflt_value'] != null,
          isTrue,
          reason: '${e.key}.${c['name']}',
        );
      }
    }
    // The write of a 26 journal row, as the old code does it.
    now.execute(
      'INSERT INTO write_journals (journal_id, ts, source, origin, kind, op, '
      'record_id, occurred_at, status, step_count, schema_version, '
      "inverse_enc) VALUES ('j-old', 1, 'ui', 'confirmed', 'k', 'create', "
      "'r', 1, 'applied', 1, 1, x'00')",
    );
    expect(
      now
          .select(
            "SELECT owner_ref, undo_of FROM write_journals "
            "WHERE journal_id = 'j-old'",
          )
          .single
          .values,
      ['', null],
    );
  });
}
