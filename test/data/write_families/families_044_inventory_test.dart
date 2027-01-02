// L2-044: every direct write of the brain, health, day and remaining Drift
// family, counted from the code. Each one is behind the write gate or stands
// here with its reason; a new direct write (or a moved one) turns this test
// red.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _writeDir = 'lib/data/repositories/write';

/// Files of the family.
List<File> _familyFiles() => [
  for (final dir in [
    'lib/features/brain',
    'lib/features/today',
    'lib/features/health',
    'lib/application/today',
  ])
    ...Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart')),
  for (final name in [
    'day_writes',
    'brain_rows',
    'health_entry_writes',
    'cross_module_write_repository_impl',
    'health_write_repository_impl',
    'life_write_repository_impl',
    'core_write_repository_impl',
  ])
    File('$_writeDir/$name.dart'),
  File('lib/application/compute/day_closure_service.dart'),
  File('lib/core/storage/bloodwork_entry_store.dart'),
  File('lib/core/storage/people_card_keys.dart'),
  File('lib/data/write_families/families_044.dart'),
];

final _strip = RegExp(
  r"'''[\s\S]*?'''|"
  r'"""[\s\S]*?"""|'
  r"'(?:\\.|[^'\\\n])*'|"
  r'"(?:\\.|[^"\\\n])*"|//[^\n]*|/\*[\s\S]*?\*/',
);
final _drift = RegExp(
  r'\b_?\w*(?:[dD]b|[dD]atabase)\w*\s*\.\s*'
  r'(?:into|update|delete|customUpdate|customStatement|customInsert|batch)\s*\(|'
  // The money entries, in whichever store counts for their owner (L2-229).
  r'\b(?:_?money|MoneyEntryRows\(\s*_?db,?\s*\))\s*\.\s*'
  r'(?:insert|put|change|unmake|restore|eraseOldRow)\s*\(',
);
final _hive = RegExp(
  r'\b_?\w*(?:[bB]ox|_entries|_assets|_snapshots)\w*\s*\.\s*'
  r'(?:put|putAll|putAt|delete|deleteAll|deleteAt|clear|add|addAll)\s*\(|'
  r'\bHiveService\s*\.\s*(?:write|delete|add|clear|put|remove)\w*\s*\(|'
  r'\bBloodworkEntryStore\s*\.\s*(?:save|remove)\s*\(',
);
final _brain = RegExp(
  r'(?:\b_rows|\bBrainRows\s*\([^()]*\))\s*\.\s*'
  r'(?:put|insert|deleteIn|deleteEdgesTouching|deleteEdgesInRange|changeId|'
  r'deleteAll)\s*\(',
);
final _gate = RegExp(r'\bownedGateWrite\s*<|\bfinanceGateWrite\s*<');

/// file -> (Drift writes, Hive writes, brain row writes, reason).
const _allowed = <String, (int, int, int, String)>{
  // Behind the gate: each write sits in the body of a gate call.
  '$_writeDir/day_writes.dart': (
    5,
    0,
    0,
    'gate: health row, money movement, alignment, day summary, closure',
  ),
  '$_writeDir/cross_module_write_repository_impl.dart': (
    4,
    0,
    0,
    'gate: day summary (journal, onboarding); no caller in lib: weekly and '
        'monthly summaries, routine log batch (see _noCaller)',
  ),
  // The gate's own executors and families: called only by the gate (plan
  // steps, undo, Recovery) inside its run.
  '$_writeDir/brain_rows.dart': (
    7,
    0,
    0,
    'the one place of brain row SQL: the gate executor and the paths below',
  ),
  'lib/data/write_families/families_044.dart': (
    2,
    0,
    0,
    'family restore for undo (inside the gate transaction)',
  ),
  // Brain repository: cell, relation and vector writes of a session go
  // through BrainSessionWrites (gate when bound to this database); what
  // stays direct here is the old way without a gate, the review batch and
  // its undo (own receipt), the owner move of a sign-in, and removal, which
  // is erasure (record erasure hook, journal rows emptied; contract
  // section 0).
  'lib/features/brain/data/drift_brain_repository.dart': (
    0,
    0,
    14,
    'old way without a gate; review batch and its undo; owner move; erasure',
  ),
  'lib/features/brain/data/drift_semantic_index.dart': (
    0,
    0,
    2,
    'old way without a gate (vector of a cell); vector removal with its cell',
  ),
  'lib/features/brain/data/brain_database.dart': (
    0,
    0,
    1,
    'reset of the whole brain (clearAllUserData class)',
  ),
  // People cards (L2-083): one key per owner; the bare 1.6.1 key goes once
  // to the owner of the old memory (take-over, guest move, erasure). The
  // people screen writes through these keys. Follow-up: the gate.
  'lib/core/storage/people_card_keys.dart': (
    0,
    7,
    0,
    'per-owner people cards; take-over, guest move, erasure',
  ),
  // Health: the screens' day entries go through HealthEntryWrites when the
  // gate is bound (the three writes here are the old way without a gate).
  'lib/features/today/data/repositories/daily_entry_repository.dart': (
    0,
    3,
    0,
    'old way without a gate (add, change, delete of a day entry)',
  ),
  // Copy of the phone's health platform for one day, rewritten on every
  // sync from the platform (the source); owner captured with its lifetime.
  'lib/features/health/integrations/health_platform_service_impl.dart': (
    0,
    1,
    0,
    'platform copy, rewritten by each sync',
  ),
  // Settings, not records (contract section 0).
  'lib/features/health/integrations/health_sync_provider.dart': (
    0,
    3,
    0,
    'setting: platform connected yes/no',
  ),
  'lib/features/health/providers/health_providers_v2.dart': (
    0,
    1,
    0,
    'setting: hydration goal',
  ),
  'lib/application/today/config_integrity_service.dart': (
    3,
    0,
    0,
    'setting: Today card configuration',
  ),
  // First start: seeds of tables without an owner column (archive tables
  // of OwnedRows) and the first long-term goals, written once before any
  // undo exists; app settings and the user profile are settings.
  '$_writeDir/health_write_repository_impl.dart': (
    8,
    2,
    0,
    'onboarding seeds (profile, targets, program, supplements); bloodwork '
        'store of the owner (follow-up: a gate kind); no caller in lib: '
        'health day log insert',
  ),
  '$_writeDir/life_write_repository_impl.dart': (
    3,
    0,
    0,
    'onboarding seeds (life profile, first long-term goals); no caller in '
        'lib: alignment insert',
  ),
  '$_writeDir/core_write_repository_impl.dart': (
    2,
    0,
    0,
    'settings: user profile and app settings at onboarding',
  ),
  // Bloodwork entries of one owner (Hive, owner key); called by the health
  // write repository above.
  'lib/core/storage/bloodwork_entry_store.dart': (
    0,
    2,
    0,
    'bloodwork store of the owner (follow-up: a gate kind)',
  ),
};

/// Files whose Drift writes must be inside a gate call (each but the
/// listed old-way ones).
const _gated = {
  '$_writeDir/day_writes.dart': 5,
  '$_writeDir/cross_module_write_repository_impl.dart': 1,
};

/// Writers named above as without a caller: a caller turns this red (it
/// must then go behind the gate).
const _noCaller = [
  'insertWeeklySummary',
  'insertMonthlySummary',
  'upsertRoutineLogsBatch',
  'insertHealthDailyLog',
  'insertDailyAlignmentLog',
];

String _code(File f) => f.readAsStringSync().replaceAllMapped(
  _strip,
  (m) => m[0]!.startsWith('//') || m[0]!.startsWith('/*') ? '' : "''",
);

void main() {
  test('every direct write of the family is listed with its reason', () {
    final found = <String, (int, int, int)>{};
    for (final f in _familyFiles()) {
      final code = _code(f);
      final d = _drift.allMatches(code).length;
      final h = _hive.allMatches(code).length;
      final b = _brain.allMatches(code).length;
      if (d + h + b > 0) found[f.path] = (d, h, b);
    }
    final expected = {
      for (final e in _allowed.entries)
        e.key: (e.value.$1, e.value.$2, e.value.$3),
    };
    expect(found, expected);
  });

  test('gated files call the gate for their writes', () {
    for (final e in _gated.entries) {
      expect(
        _gate.allMatches(_code(File(e.key))).length,
        greaterThanOrEqualTo(e.value),
        reason: e.key,
      );
    }
  });

  test('the writers without a caller still have none in lib', () {
    final lib = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path.contains('/repositories/write/') &&
            !f.path.contains('/domain/repositories/write/'))
          f,
    ];
    for (final name in _noCaller) {
      final call = RegExp('\\.$name\\s*\\(');
      expect(
        [
          for (final f in lib)
            if (call.hasMatch(_code(f))) f.path,
        ],
        isEmpty,
        reason: name,
      );
    }
  });

  test('the counters see a new direct write', () {
    const probe =
        'await _db.into(_db.dailyStatus).insert(x);\n'
        'await box.put(k, v); await HiveService.writeBox(k, v);\n'
        'await _rows.put(t, v); await BrainRows(db).deleteAll();\n'
        '// await db.delete(t)';
    final code = probe.replaceAllMapped(
      _strip,
      (m) => m[0]!.startsWith('//') ? '' : "''",
    );
    expect(_drift.allMatches(code).length, 1);
    expect(_hive.allMatches(code).length, 2);
    expect(_brain.allMatches(code).length, 2);
  });
}
