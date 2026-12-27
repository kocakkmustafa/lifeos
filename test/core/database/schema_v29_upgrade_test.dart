// L2-094: the step to schema 29 adds one empty column to the study sessions
// (words kept with a session). Every old session stays as it was; a step cut
// after the column came is finished at the next start. The way from 1.6.1
// and every schema since is in schema_v27_upgrade_test.dart.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('lifeos_v29_'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<List<StudyDailyLogData>> open(File file) async {
    final db = AppDatabase.forTesting(NativeDatabase(file));
    try {
      return await db.select(db.studyDailyLogs).get();
    } finally {
      await db.close();
    }
  }

  /// A file of schema 28: today's schema without the new column.
  Future<File> old({required bool columnThere}) async {
    final file = File('${dir.path}/v28.db');
    await open(file);
    final db = raw.sqlite3.open(file.path);
    if (!columnThere) {
      db.execute('ALTER TABLE study_daily_logs DROP COLUMN note');
    }
    db.execute(
      'INSERT INTO courses (id, name, type, start_date, created_at, '
      "updated_at) VALUES ('c', 'Hat', 'book', '2026-12-01', 1, 1)",
    );
    db.execute(
      'INSERT INTO study_daily_logs (id, date, course_id, minutes_studied, '
      "completed, created_at, updated_at) VALUES ('s', '2026-12-01', 'c', "
      '25, 1, 1, 1)',
    );
    db.execute('PRAGMA user_version = 28');
    db.close();
    return file;
  }

  for (final cut in [false, true]) {
    test('from 28${cut ? ', cut after the column came' : ''}: the session '
        'stays, without a note', () async {
      final file = await old(columnThere: cut);
      final session = (await open(file)).single;
      expect((session.id, session.minutesStudied), ('s', 25));
      expect(session.note, isNull);
      final db = raw.sqlite3.open(file.path);
      addTearDown(db.close);
      expect(
        db.select('PRAGMA user_version').single.values.single,
        appSchemaVersion,
      );
    });
  }
}
