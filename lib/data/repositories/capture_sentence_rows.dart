/// L2-080 — the rows of `capture_candidates` as a whole: taken out with the
/// record they became and put back by its undo, unchanged.
library;

import 'package:drift/drift.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class CaptureSentenceRows {
  const CaptureSentenceRows(this._db);
  final AppDatabase _db;

  Future<List<CaptureCandidateRow>> of(Set<String> owners) => (_db.select(
    _db.captureCandidates,
  )..where((t) => t.ownerRef.isIn(owners))).get();

  Future<void> remove(Iterable<String> ids) async {
    for (final id in ids) {
      await (_db.delete(
        _db.captureCandidates,
      )..where((t) => t.id.equals(id))).go();
    }
  }

  /// A row that is there already stays as it is.
  Future<void> putBack(List<CaptureCandidateRow> rows) => _db.batch(
    (b) => b.insertAll(
      _db.captureCandidates,
      rows,
      mode: InsertMode.insertOrIgnore,
    ),
  );

  /// Ids of the captured records [owner] deleted, by proof: the journal's row
  /// of a day entry's delete that was not taken back, or the row of a
  /// movement marked deleted.
  Future<Set<String>> deletedRecordIds(String owner) async {
    final j = _db.writeJournals;
    final undone = _db.alias(j, 'undone');
    final entries = _db.selectOnly(j, distinct: true)
      ..addColumns([j.recordId])
      ..where(
        j.ownerRef.equals(owner) &
            j.kind.equals(kHealthEntryKind) &
            j.op.equals(WriteOp.delete.name) &
            j.status.equals(JournalStatus.applied.name) &
            j.recordId.like('cap-%') &
            notExistsQuery(
              _db.selectOnly(undone)
                ..addColumns([undone.journalId])
                ..where(
                  undone.undoOf.equalsExp(j.journalId) &
                      undone.status.equals(JournalStatus.applied.name),
                ),
            ),
      );
    final t = _db.financeTransactions;
    final money = _db.selectOnly(t)
      ..addColumns([t.id])
      ..where(
        t.ownerRef.equals(owner) & t.deletedAt.isNotNull() & t.id.like('cap-%'),
      );
    return {
      for (final r in await entries.get()) ?r.read(j.recordId),
      for (final r in await money.get()) ?r.read(t.id),
    };
  }

  /// Ids of the captured movements of [owner] that stand.
  Future<Set<String>> standingMovements(String owner) async {
    final t = _db.financeTransactions;
    final rows = _db.selectOnly(t)
      ..addColumns([t.id])
      ..where(
        t.ownerRef.equals(owner) & t.deletedAt.isNull() & t.id.like('cap-%'),
      );
    return {for (final r in await rows.get()) ?r.read(t.id)};
  }

  /// Whether a movement [id] stands, of any owner.
  Future<bool> movementStands(String id) async {
    final t = _db.financeTransactions;
    final row =
        await (_db.select(t)
              ..where((x) => x.id.equals(id))
              ..where((x) => x.deletedAt.isNull()))
            .getSingleOrNull();
    return row != null;
  }
}
