// L2-042: every direct Drift write to a table of the routine, education and
// asset family, counted over all of lib/. Each one is behind the write gate
// or stands here with its reason; a new direct write (or a moved one) turns
// this test red.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _tables =
    'routines|routineLogs|programs|programDays|programEnrollments|'
    'physicalAssets|assetMaintenanceRecords|assetReminders|courses|'
    'studyDailyLogs|studyPrograms|educationProfiles';

final _write = RegExp(
  r'\b(?:into|update|updateOwn|delete|insert|insertAll|'
          r'insertOnConflictUpdate|replace|deleteWhere)\s*\(\s*'
          r'_?\w*(?:db|Db|database|Database)\w*\s*\.\s*(' +
      _tables +
      r')\b',
);

/// An update through the owner-conditioned helper of the writers
/// (`updateOf(db, owner, db.<table>)`).
final _ownedUpdate = RegExp(
  r'\bupdateOf\s*\(\s*\w+\s*,\s*\w+\s*,\s*'
          r'_?\w*(?:db|Db|database|Database)\w*\s*\.\s*(' +
      _tables +
      r')\b',
);

/// Raw SQL that writes one of the tables.
final _sql = RegExp(
  r'(?:INSERT\s+(?:OR\s+\w+\s+)?INTO|UPDATE|DELETE\s+FROM)\s+\W?'
  r'(routines|routine_logs|programs|program_days|program_enrollments|'
  r'physical_assets|asset_maintenance_records|asset_reminders|courses|'
  r'study_daily_logs|study_programs|education_profiles)\b',
  caseSensitive: false,
);

final _strip = RegExp(r'//[^\n]*|/\*[\s\S]*?\*/');

const _gate = 'inside ownedGateWrite: one transaction with the journal row';

/// file -> (writes, reason). Nothing else may write these tables.
const _allowed = <String, (int, String)>{
  'lib/data/repositories/write/routine_writes.dart': (4, _gate),
  'lib/data/repositories/write/routine_story_writes.dart': (2, _gate),
  'lib/data/repositories/write/program_writes.dart': (
    5,
    '3 inside ownedGateWrite (program runs); 2 the built-in program '
        'catalogue (no owner column, not a person\'s record)',
  ),
  'lib/data/repositories/write/asset_writes.dart': (9, _gate),
  // L2-067: a thing, its warranty and its reminder told in a story; every
  // call stands in the apply step of the kind's gatedStoryWrite. L2-080: a
  // thing or a reminder corrected or deleted from the history, through
  // storyRowChange and the same gatedStoryWrite. (The warranty is written by
  // the one change of a thing.)
  'lib/data/repositories/write/asset_story_writes.dart': (5, _gate),
  // L2-094: a course and its first session as one record (2 of the 10), and
  // the delete of a course with its sessions and its plan (3), one record too.
  'lib/data/repositories/write/education_writes.dart': (11, _gate),
  // L2-074: a study session told in a story, inside the gate's run of the
  // strip's write (one transaction with the journal row).
  'lib/data/repositories/write/study_story_writes.dart': (3, _gate),
  // L2-156: a habit check of a source as a routine's day log, inside the
  // gate's run of the strip's write (one transaction with the journal row).
  'lib/data/repositories/write/routine_check_writes.dart': (2, _gate),
  // Undo of the gate: restore of a record's prior rows (inside the gate's
  // transaction, only after its owner and state checks).
  // The asset restore names its three tables; the other kinds restore
  // through the family's table handle, which this counter does not see.
  'lib/data/write_families/families_042.dart': (6, 'restore of an undo'),
  // L2-044 files (cross-module write repository): routine logs of the AI
  // entry path move behind the gate with that row.
  'lib/data/repositories/write/cross_module_write_repository_impl.dart': (
    1,
    'owned by L2-044, moves there',
  ),
};

void main() {
  test('every direct write to a table of the family is listed with its '
      'reason', () {
    final found = <String, int>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('.g.dart')) continue;
      final raw = f.readAsStringSync();
      final code = raw.replaceAll(_strip, '');
      final n =
          _write.allMatches(code).length +
          _ownedUpdate.allMatches(code).length +
          _sql.allMatches(code).length;
      if (n > 0) found[f.path] = n;
    }
    expect(found, {for (final e in _allowed.entries) e.key: e.value.$1});
  });

  test('the counter sees a new direct write', () {
    const probe =
        'await _db.into(_db.routines).insert(r);\n'
        'await (db.updateOwn(\n  db.courses,\n)..where(w)).write(c);\n'
        "await db.customStatement('DELETE FROM study_programs');\n"
        'await (updateOf(\n  _db,\n  owner,\n  _db.routines,\n)..where(w)).write(c);\n'
        '// await _db.into(_db.routines).insert(r);';
    final code = probe.replaceAll(_strip, '');
    expect(
      _write.allMatches(code).length +
          _ownedUpdate.allMatches(code).length +
          _sql.allMatches(code).length,
      4,
    );
  });
}
