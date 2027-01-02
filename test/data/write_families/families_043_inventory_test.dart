// L2-043: every direct write of the finance and import family, counted from
// the code. Each one is behind the write gate or stands here with its reason;
// a new direct write (or a moved one) turns this test red.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Files of the family (contract requests/L2-038.md section 7).
List<File> _familyFiles() => [
  for (final dir in ['lib/features/finance', 'lib/features/import'])
    ...Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart')),
  File('lib/core/storage/finance_entry_write_lock.dart'),
  ...Directory('lib/data/repositories/write')
      .listSync()
      .whereType<File>()
      .where((f) => f.uri.pathSegments.last.startsWith('finance_')),
  File('lib/data/write_families/families_043.dart'),
  File('lib/data/repositories/money_entry_rows.dart'),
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
  r'\b(?:_?money!?|MoneyEntryRows\(\s*_?db,?\s*\))\s*\.\s*'
  r'(?:insert|put|change|unmake|restore|eraseOldRow)\s*\(',
);
final _hive = RegExp(
  r'\b_?\w*(?:[bB]ox|_entries|_assets|_snapshots)\w*\s*\.\s*'
  r'(?:put|putAll|putAt|delete|deleteAll|deleteAt|clear|add|addAll)\s*\(',
);
final _gate = RegExp(r'\bfinanceGateWrite\s*<');

/// file -> (Drift writes, Hive writes, reason). Nothing else may write.
const _allowed = <String, (int, int, String)>{
  // Behind the gate: every write sits in the body of financeGateWrite.
  'lib/data/repositories/write/finance_planning_writes.dart': (
    3,
    0,
    'gate: create, edit, soft delete of budgets, goals, holdings, '
        'recurring items',
  ),
  'lib/data/repositories/write/finance_write_repository_impl.dart': (
    7,
    0,
    'gate: profile, transaction insert/edit/soft delete, asset, import run',
  ),
  // The expense of a story: the insert is the body of `gate.run` itself (one
  // TxWrite with owner, origin and idempotency key), not of financeGateWrite.
  // L2-080: the correction and the deletion from the history share one
  // update (`_standing`), run only inside their own `gate.run`.
  'lib/data/repositories/write/finance_story_expense_store.dart': (
    3,
    0,
    'gate: one journaled movement of a story, its correction and deletion, '
        'each inside gate.run',
  ),
  // L2-080: correction and deletion from the list share one update, run only
  // inside `gate.run` (one TxWrite with owner and idempotency key).
  'lib/data/repositories/write/finance_saved_movement_store.dart': (
    1,
    0,
    'gate: one saved movement corrected or marked deleted, inside gate.run',
  ),
  'lib/data/repositories/write/finance_import_run_store.dart': (
    1,
    0,
    'gate: the rows of one import run, one transaction in one gate write',
  ),
  // The gate's own families: restore is called only by the gate's undo,
  // inside its transaction.
  'lib/data/write_families/families_043.dart': (
    6,
    0,
    'family restore for undo (inside the gate transaction): delete and put '
        'back for a row, the profile, an import batch, an import run',
  ),
  // The one place that writes a movement into the store that counts for its
  // owner (L2-229): called only by the writers and families of this list and by
  // `day_writes.dart`, each inside its gate call; and the old row of an entry
  // erased for good.
  'lib/data/repositories/money_entry_rows.dart': (
    7,
    0,
    'both stores of one entry, behind its callers',
  ),
  // Whole-account erasure: out of the gate's scope (contract section 0),
  // a direct path under the record lock.
  'lib/features/finance/data/finance_owner_purge.dart': (
    1,
    1,
    'erasure of one owner, or of the rows without one (clearScopeData class), '
        'locked; one statement for every table',
  ),
  // Device store of the movements list (Hive). Same ids as the main
  // database rows; a manual entry is kept by its durable intent, an import
  // by FinanceImportMirror. Moves to the new store with the switch-over.
  'lib/features/finance/data/repositories/finance_repository.dart': (
    1,
    10,
    'movements device store: entries, holdings, snapshots; the old row of an '
        'entry erased for good',
  ),
  // Undo journal of the bridged finance cell (its own box, local only).
  'lib/features/finance/data/finance_bridge_journal.dart': (
    0,
    5,
    'local bridge journal of the correlation cell, the per-owner mark up '
        'to which story expenses were settled (a time, not a record), the '
        'mark of a changed movement whose day has still to follow (id and '
        'day, no amount), and the mark of an import run that is not finished '
        '(its name and a time, no amount)',
  ),
  // Settings (currency, methodology): not a record (contract section 0).
  'lib/features/finance/data/finance_prefs_store.dart': (
    0,
    2,
    'settings, not a record',
  ),
};

/// Files whose Drift writes must be inside a gate call.
const _gated = {
  'lib/data/repositories/write/finance_import_run_store.dart',
  'lib/data/repositories/write/finance_planning_writes.dart',
  'lib/data/repositories/write/finance_write_repository_impl.dart',
};

/// Writes beyond one per gate call, where not one: `_upsertOwned` is the body
/// of one gate call with three ways to write its row: update, insert and, for a
/// movement, into the store that counts for its owner (L2-229).
const _sameGate = {
  'lib/data/repositories/write/finance_write_repository_impl.dart': 2,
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
      final d = _drift.allMatches(code).length;
      final h = _hive.allMatches(code).length;
      if (d + h > 0) found[f.path] = (d, h);
    }
    final expected = {
      for (final e in _allowed.entries) e.key: (e.value.$1, e.value.$2),
    };
    expect(found, expected);
  });

  test('gated files call the gate for each of their Drift writes', () {
    for (final path in _gated) {
      final code = _code(File(path));
      expect(
        _gate.allMatches(code).length,
        greaterThanOrEqualTo(_allowed[path]!.$1 - (_sameGate[path] ?? 1)),
        reason: path,
      );
    }
  });

  test('the counter sees a new direct write', () {
    const probe =
        'await _db.into(_db.financeBudgets).insert(x);\n'
        'await box.put(k, v); // await db.delete(t)';
    final code = probe.replaceAllMapped(
      _strip,
      (m) => m[0]!.startsWith('//') ? '' : "''",
    );
    expect(_drift.allMatches(code).length, 1);
    expect(_hive.allMatches(code).length, 1);
  });
}
