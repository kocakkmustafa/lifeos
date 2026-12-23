/// L2-151 — which source records an owner has already written, read from the
/// write journal of the gate (requests/L2-151.md section 10 point 2). No
/// table of its own: a source write has the key
/// 'src:<ownerRef>:<sourceId>:<externalId>:<attempt>' and its journal row the
/// id 'j-<key>'. Journal rows stay (only their prior values are emptied after
/// 30 days, and a record erased for good keeps its row without content), so a
/// record written once is never offered again as new.
///
/// The owner and the source are taken literally: the owner is compared with
/// `owner_ref` for equality and the prefix with `substr(...) = ?`, never with
/// LIKE, so `%`, `_` or `:` inside an id cannot reach another owner's or
/// another source's rows.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';

/// Journal id prefix of every source write of [ownerRef] from [sourceId].
String sourceJournalPrefix(String ownerRef, SourceId sourceId) =>
    'j-src:$ownerRef:$sourceId:';

class JournalSourceMemory implements SourceMemory {
  JournalSourceMemory(this._db);

  final AppDatabase _db;

  @override
  Future<Map<SourceRecordRef, SourceTrace>> traces(
    String ownerRef,
    List<SourceRecordRef> refs,
  ) async {
    final out = <SourceRecordRef, SourceTrace>{};
    if (ownerRef.isEmpty) return out; // rows before schema 27 have no owner
    final bySource = <SourceId, Map<String, SourceRecordRef>>{};
    for (final r in refs) {
      (bySource[r.sourceId] ??= {})[r.externalId] = r;
    }
    for (final MapEntry(key: sourceId, value: asked) in bySource.entries) {
      final prefix = sourceJournalPrefix(ownerRef, sourceId);
      final rows = await _db
          .customSelect(
            'SELECT w.journal_id AS id, '
            'EXISTS (SELECT 1 FROM write_journals u '
            'WHERE u.undo_of = w.journal_id AND u.owner_ref = w.owner_ref '
            'AND u.status = ?) AS undone '
            'FROM write_journals w '
            'WHERE w.owner_ref = ? AND w.status = ? AND w.undo_of IS NULL '
            'AND substr(w.journal_id, 1, ?) = ?',
            variables: [
              Variable.withString(JournalStatus.applied.name),
              Variable.withString(ownerRef),
              Variable.withString(JournalStatus.applied.name),
              Variable.withInt(prefix.length),
              Variable.withString(prefix),
            ],
            readsFrom: {_db.writeJournals},
          )
          .get();
      for (final row in rows) {
        final parsed = _parse(row.read<String>('id').substring(prefix.length));
        if (parsed == null) continue;
        final ref = asked[parsed.$1];
        if (ref == null) continue;
        final undone = row.read<bool>('undone');
        final before = out[ref];
        // The highest attempt decides; a "replace" write of an attempt counts
        // as that attempt.
        if (before == null ||
            parsed.$2 > before.lastAttempt ||
            (parsed.$2 == before.lastAttempt && before.undone && !undone)) {
          out[ref] = SourceTrace(lastAttempt: parsed.$2, undone: undone);
        }
      }
    }
    return out;
  }

  /// '<externalId>:<attempt>' or '<externalId>:<attempt>:replace' ->
  /// (externalId, attempt); anything else is not a source write.
  static (String, int)? _parse(String rest) {
    var s = rest;
    if (s.endsWith(':replace')) s = s.substring(0, s.length - 8);
    final cut = s.lastIndexOf(':');
    if (cut <= 0) return null;
    final attempt = int.tryParse(s.substring(cut + 1));
    if (attempt == null || attempt < 1 || '$attempt' != s.substring(cut + 1)) {
      return null;
    }
    return (s.substring(0, cut), attempt);
  }
}
