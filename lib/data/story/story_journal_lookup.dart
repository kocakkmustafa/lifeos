/// L2-080 — what the write journal says about one journal id, for the
/// history: only a row that stands (status applied) counts, an undo row
/// pointing at it makes it undone.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/write/person_card_writes.dart'
    show kPersonCardKind;
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class DriftStoryJournalLookup {
  const DriftStoryJournalLookup(this._db);
  final AppDatabase _db;

  Future<JournalFact?> call(String journalId) async {
    final row =
        await (_db.select(_db.writeJournals)..where(
              (t) =>
                  t.journalId.equals(journalId) &
                  t.status.equals(JournalStatus.applied.name),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    // The journal of the person is ONE list, and a people card holds the
    // words of many stories: their rows name the list or the card, and change
    // it whatever is done to one entry. What was done to the entry stands in
    // the write's own key, and the entry names itself.
    final list =
        row.kind == JournalGateWriter.kind || row.kind == kPersonCardKind;
    final op = !list
        ? WriteOp.values.asNameMap()[row.op]
        : journalId.startsWith('j-edit:')
        ? WriteOp.update
        : journalId.startsWith('j-delete:')
        ? WriteOp.delete
        : WriteOp.create;
    if (op == null) return null;
    final undo =
        await (_db.select(_db.writeJournals)
              ..where(
                (t) =>
                    t.undoOf.equals(journalId) &
                    t.status.equals(JournalStatus.applied.name),
              )
              ..limit(1))
            .getSingleOrNull();
    return JournalFact(
      op: op,
      ts: row.ts,
      undone: undo != null,
      ownerRef: row.ownerRef.isEmpty ? null : row.ownerRef,
      recordId: list ? null : row.recordId,
    );
  }
}
