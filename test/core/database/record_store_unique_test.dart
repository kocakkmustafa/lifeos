// L2-038: owner and source are unique together on `records` and
// `legacy_holds`, on a new install and after the step from schema 26. One old
// record is copied once per owner, never twice; the same source under another
// owner is a different row.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as raw;

const _now = 1766400000000;

Future<void> _record(AppDatabase db, String id, String owner, String src) =>
    db.customStatement(
      'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
      'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
      "payload) VALUES (?, ?, ?, 'note', 1, $_now, $_now, '2026-12-21', 180, "
      "'test', '{}')",
      [id, owner, src],
    );

Future<void> _hold(AppDatabase db, String id, String owner, String src) =>
    db.customStatement(
      'INSERT INTO legacy_holds (id, owner_ref, source_ref, legacy_store, '
      "legacy_name, reason, payload, held_at) VALUES (?, ?, ?, 'hive', "
      "'old_box', 'no target', '{}', $_now)",
      [id, owner, src],
    );

Future<int> _count(AppDatabase db, String table) async =>
    (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
        .read<int>('n');

void _cases(String where, Future<AppDatabase> Function() open) {
  final inserts = {'records': _record, 'legacy_holds': _hold};
  for (final e in inserts.entries) {
    final table = e.key, insert = e.value;

    test(
      '$where: $table refuses a second row of one owner and source',
      () async {
        final db = await open();
        addTearDown(db.close);
        await insert(db, 'a1', 'user:A', 'hive/old_box/1');
        await expectLater(
          insert(db, 'a2', 'user:A', 'hive/old_box/1'),
          throwsA(
            isA<Exception>().having(
              (x) => '$x',
              'message',
              contains('UNIQUE constraint failed'),
            ),
          ),
        );
        expect(await _count(db, table), 1);
      },
    );

    test('$where: $table keeps one source once per owner', () async {
      final db = await open();
      addTearDown(db.close);
      await insert(db, 'a1', 'user:A', 'hive/old_box/1');
      await insert(db, 'b1', 'user:B', 'hive/old_box/1');
      await insert(db, 'g1', '', 'hive/old_box/1');
      await insert(db, 'a2', 'user:A', 'hive/old_box/2');
      expect(await _count(db, table), 4);
    });
  }
}

void main() {
  _cases(
    'new install',
    () async => AppDatabase.forTesting(NativeDatabase.memory()),
  );

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('l2_038_unique_'));
  tearDown(() => dir.deleteSync(recursive: true));

  _cases('after the step from 26', () async {
    final file = File('${dir.path}/v26.db');
    final old = raw.sqlite3.open(file.path);
    final sql = File('test/fixtures/app_schema_v26.sql').readAsStringSync();
    for (final s in sql.split(';\n')) {
      if (s.trim().isNotEmpty) old.execute(s);
    }
    old.execute('PRAGMA user_version = 26');
    old.close();
    final db = AppDatabase.forTesting(NativeDatabase(file));
    expect(
      await db
          .customSelect('PRAGMA user_version')
          .getSingle()
          .then((r) => r.data.values.first),
      db.schemaVersion,
    );
    return db;
  });
}
