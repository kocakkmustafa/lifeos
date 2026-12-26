/// L2-220a — the first record a person confirmed on this phone, read from the
/// write journal that is kept anyway. Read only; nothing is noted for it.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/core/privacy/usage_counting.dart' show FirstEntry;
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/write_gate/confirmed_entry_hook.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class DriftFirstEntryReader {
  const DriftFirstEntryReader(this._db);
  final AppDatabase _db;

  Future<FirstEntry?> call() async {
    final j = _db.writeJournals;
    final row =
        await (_db.select(j)
              ..where(
                (t) =>
                    t.op.equals(WriteOp.create.name) &
                    t.origin.equals(WriteOrigin.confirmed.name) &
                    t.source.isIn([
                      for (final s in ConfirmedEntryHook.byPerson) s.name,
                    ]) &
                    t.status.equals(JournalStatus.applied.name) &
                    t.undoOf.isNull(),
              )
              // In the order of writing: `ts` follows the phone's clock,
              // which may have been wrong.
              ..orderBy([(t) => OrderingTerm.asc(t.rowId)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    return FirstEntry(
      at: DateTime.fromMillisecondsSinceEpoch(row.ts),
      account: row.ownerRef.startsWith('acct:')
          ? row.ownerRef.substring('acct:'.length)
          : null,
      usedBefore: await _madeByFormerVersion(),
    );
  }

  /// Whether a former version of the app made this database file. The upgrade
  /// to schema 26 rebuilt `routines`, so there it stands behind the journal
  /// table; in a new file it stands before it. A copy of a former version that
  /// was brought back is upgraded the same way. A later upgrade step
  /// must keep this order: rebuilding `write_journals` would let former users
  /// count as new, rebuilding `routines` would shut new people out.
  Future<bool> _madeByFormerVersion() async {
    final rows = await _db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name IN ('routines', 'write_journals') ORDER BY rowid",
        )
        .get();
    return rows.first.read<String>('name') != 'routines';
  }
}
