// L2-041: every direct write of the tracker, streak and journal family,
// counted from the code. Each one is behind the write gate or stands here with
// its reason; a new direct write (or a moved one) turns this test red.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/write_families/families_041.dart';

/// Files of the family (contract requests/L2-038.md section 7, plus the two
/// writers this row adds). `hive_service_tracker_scoped.dart` is the store
/// itself (part of `hive_service.dart`, allowed like it) and is not counted.
List<File> _familyFiles() => [
  ...Directory('lib/data/repositories').listSync().whereType<File>().where((f) {
    final n = f.uri.pathSegments.last;
    return n.startsWith('tracker_') ||
        n == 'lifestyle_gate_writer.dart' ||
        n == 'streak_gate_writer.dart' ||
        n == 'journal_gate_writer.dart';
  }),
  ...Directory('lib/features/journal')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart')),
  File('lib/core/services/streak_service.dart'),
  File('lib/core/services/lifestyle_repository.dart'),
  File('lib/features/today/data/repositories/lifestyle_repository.dart'),
  File('lib/core/storage/journal_store.dart'),
  File('lib/core/storage/gratitude_journal_store.dart'),
  File('lib/core/storage/tracker_mutations.dart'),
  File('lib/data/write_families/families_041.dart'),
];

final _strip = RegExp(
  r"'''[\s\S]*?'''|"
  r'"""[\s\S]*?"""|'
  r"'(?:\\.|[^'\\\n])*'|"
  r'"(?:\\.|[^"\\\n])*"|//[^\n]*|/\*[\s\S]*?\*/',
);

/// Record-writing HiveService APIs (same list as GATE_HIVE_APIS in
/// tool/architecture_rules.py) and the scoped journal and streak writers.
final _hive = RegExp(
  r'\bHiveService\s*\.\s*(?:addSupplement|addDailyLog|deleteDailyLog|'
  r'clearDailyLogsForDate|writeTracker|writeTrackers|deleteTracker|'
  r'writeCategory|deleteCategory|writeTrackerEntry|deleteTrackerEntry|'
  r'deleteEntriesByTrackerId|deleteEntriesByDateAndTracker|'
  r'writeCategoryEntry|deleteCategoryEntry|deleteEntriesByCategoryId|'
  r'writeTrackerPlan|deleteTrackerPlan|deletePlansByTrackerId|'
  r'writeCategoryPlan|deleteCategoryPlan|deletePlansByCategoryId|'
  r'deleteTrackerByStorageKey|deleteEntryByStorageKey|'
  r'deletePlanByStorageKey|writeJournalEntries|writeLifestyleActivity|'
  r'deleteLifestyleActivity|writeHealthEntry|writeStreakDayStatus|'
  r'removeStreakDayStatus|putTrackerRecordInScope|'
  r'deleteTrackerRecordInScope|writeBox)\b'
  r'|\b(?:(?:put|delete)JournalListInScope|putStreakCurrentInScope)\s*\(',
);

/// Raw box, secure storage and key moves.
final _raw = RegExp(
  r'(?:\b\w*[bB]ox\w*(?:\(\))?|\b_secure|\bHive\.box<\w+>\([^)]*\)|'
  r'\bScopeKeyMove)\s*\.\s*'
  r'(?:put|putAll|delete|deleteAll|clear|add|addAll|write|moveKey)\s*\(',
);

const _noGate =
    'no gate bound (tests, early start, failed bind): the old way, '
    'contract section 0';

/// file -> (HiveService/list writes, raw writes, reason). Nothing else may
/// write.
const _allowed = <String, (int, int, String)>{
  // The gate's executor: the steps of a plan (and its undo, Recovery).
  'lib/data/repositories/tracker_hive_executor.dart': (
    4,
    0,
    'executor of the gate: put/delete of a planned step',
  ),
  // Each writer: the old way without a gate, and the direct way the gate
  // itself chooses for a rejected plan (it writes the planned scope).
  'lib/data/repositories/tracker_entry_gate_writer.dart': (2, 0, _noGate),
  'lib/data/repositories/tracker_gate_writer.dart': (3, 0, _noGate),
  'lib/data/repositories/tracker_plan_gate_writer.dart': (5, 0, _noGate),
  'lib/data/repositories/tracker_erasure_gate_writer.dart': (
    1,
    0,
    'permanent erasure: gate delete, direct only for targets the gate '
        'refuses, under the record lock',
  ),
  'lib/data/repositories/tracker_sync_gate_writer.dart': (
    4,
    0,
    'sync pull: direct only without a gate, decided under the record lock; '
        'sync send: only the marks of the sent version go, no content '
        '(L2-131); only the time of a copy an older app left (L2-133)',
  ),
  // 2 = the direct way of the plan (put, delete), used without a gate or
  // where the gate refuses; 1 = the derived "current status" setting (not a
  // record: out of the rule's scope, like writeCurrentUserStatus).
  'lib/data/repositories/streak_gate_writer.dart': (
    3,
    0,
    'old way and planned direct way; derived current status setting',
  ),
  // 1 old way + 1 gate fallback + 1 permanent erasure of one entry (hard
  // delete: the prior value must not stay in the journal; record lock and
  // the record's journal trace emptied).
  'lib/data/repositories/journal_gate_writer.dart': (
    3,
    0,
    'old way; permanent erasure of an entry under the record lock',
  ),
  // 1 old way + 1 gate fallback + 1 permanent erasure (same hard delete).
  'lib/data/repositories/lifestyle_gate_writer.dart': (
    3,
    0,
    'old way; permanent erasure under the record lock',
  ),
  // Whole-account erasure (deleteScope) and the one-time legacy key move
  // (migration): out of the gate's scope, contract section 0.
  'lib/core/storage/journal_store.dart': (
    0,
    2,
    'whole-account erasure; one-time legacy key move',
  ),
  // Gratitude lines live in the platform's secure storage, not in Hive or
  // the main database: no executor of the gate reaches it. Moves with the
  // switch-over (L2-045).
  'lib/core/storage/gratitude_journal_store.dart': (
    0,
    3,
    'secure storage (no gate executor); write, legacy key removal and the '
        "own lines of an erased person on a phone others keep (L2-225)",
  ),
};

String _code(File f) => f.readAsStringSync().replaceAllMapped(
  _strip,
  (m) => m[0]!.startsWith('//') || m[0]!.startsWith('/*') ? '' : "''",
);

void main() {
  test('every direct write of the family is listed with its reason', () {
    final found = <String, (int, int)>{};
    for (final f in _familyFiles()) {
      final code = _code(f);
      final h = _hive.allMatches(code).length;
      final r = _raw.allMatches(code).length;
      if (h + r > 0) found[f.path] = (h, r);
    }
    final expected = {
      for (final e in _allowed.entries) e.key: (e.value.$1, e.value.$2),
    };
    expect(found, expected);
  });

  test('screens and services of the family write only through the writers', () {
    for (final path in [
      'lib/core/services/streak_service.dart',
      'lib/core/services/lifestyle_repository.dart',
      'lib/features/today/data/repositories/lifestyle_repository.dart',
      'lib/features/journal/domain/providers/journal_provider.dart',
    ]) {
      final code = _code(File(path));
      expect(_hive.allMatches(code), isEmpty, reason: path);
      expect(_raw.allMatches(code), isEmpty, reason: path);
    }
  });

  test('the family has no main-database table: its list of TxFamily is '
      'empty (every write is a journaled Hive plan)', () {
    expect(families041(_NoDb()), isEmpty);
  });

  test('the counter sees a new direct write', () {
    const probe =
        'await HiveService.writeStreakDayStatus(k, s);\n'
        'await box.put(k, v); await _secure.write(key: k, value: v);\n'
        'await putJournalListInScope(s, l); // HiveService.writeBox(k, v)';
    final code = probe.replaceAllMapped(
      _strip,
      (m) => m[0]!.startsWith('//') ? '' : "''",
    );
    expect(_hive.allMatches(code).length, 2);
    expect(_raw.allMatches(code).length, 2);
  });
}

class _NoDb implements AppDatabase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
