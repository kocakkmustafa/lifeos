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
              ..orderBy([(t) => OrderingTerm.asc(t.ts)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    return FirstEntry(
      at: DateTime.fromMillisecondsSinceEpoch(row.ts),
      account: row.ownerRef.startsWith('acct:')
          ? row.ownerRef.substring('acct:'.length)
          : null,
      usedBefore: await _olderThanJournal(),
    );
  }

  /// Every write of today's app leaves a journal row. A record made before the
  /// first of them comes from a former version or a restored backup.
  Future<bool> _olderThanJournal() async {
    final j = _db.writeJournals;
    final ts = j.ts.min();
    final began = await (_db.selectOnly(j)..addColumns([ts])).getSingle();
    final start = DateTime.fromMillisecondsSinceEpoch(began.read(ts)!);
    Future<bool> older(
      TableInfo<Table, Object?> table,
      GeneratedColumn<DateTime> created,
    ) async {
      final c = created.min();
      final r = await (_db.selectOnly(table)..addColumns([c])).getSingle();
      final at = r.read(c);
      // A day apart: the clock of a record and of its journal row may differ.
      return at != null && at.isBefore(start.subtract(const Duration(days: 1)));
    }

    return await older(_db.routines, _db.routines.createdAt) ||
        await older(_db.routineLogs, _db.routineLogs.createdAt) ||
        await older(_db.subscriptions, _db.subscriptions.createdAt);
  }
}
