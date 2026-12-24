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
      // The range lets SQLite use the primary key; substr keeps it literal.
      final upper =
          '${prefix.substring(0, prefix.length - 1)}'
          '${String.fromCharCode(prefix.codeUnitAt(prefix.length - 1) + 1)}';
      final rows = await _db
          .customSelect(
            'SELECT w.journal_id AS id, w.status AS status, '
            'EXISTS (SELECT 1 FROM write_journals u '
            'WHERE u.journal_id = (\'j-undo-\' || w.journal_id) '
            'AND u.undo_of = w.journal_id AND u.owner_ref = w.owner_ref '
            'AND u.status = ?) AS undone '
            'FROM write_journals w '
            'WHERE w.owner_ref = ? AND w.undo_of IS NULL '
            'AND w.journal_id >= ? AND w.journal_id < ? '
            'AND substr(w.journal_id, 1, ?) = ?',
            variables: [
              Variable.withString(JournalStatus.applied.name),
              Variable.withString(ownerRef),
              Variable.withString(prefix),
              Variable.withString(upper),
              Variable.withInt(prefix.length),
              Variable.withString(prefix),
            ],
            readsFrom: {_db.writeJournals},
          )
          .get();
      final tries = <SourceRecordRef, int>{};
      final applied = <SourceRecordRef, (int, bool)>{};
      for (final row in rows) {
        final parsed = _parse(row.read<String>('id').substring(prefix.length));
        if (parsed == null) continue;
        final ref = asked[parsed.$1];
        if (ref == null) continue;
        final attempt = parsed.$2;
        if (attempt > (tries[ref] ?? 0)) tries[ref] = attempt;
        if (row.read<String>('status') != JournalStatus.applied.name) continue;
        final undone = row.read<bool>('undone');
        final before = applied[ref];
        // The newest written attempt decides; a "replace" write of an
        // attempt counts as that attempt.
        if (before == null ||
            attempt > before.$1 ||
            (attempt == before.$1 && before.$2 && !undone)) {
          applied[ref] = (attempt, undone);
        }
      }
      for (final MapEntry(key: ref, value: last) in tries.entries) {
        final w = applied[ref];
        out[ref] = SourceTrace(
          lastAttempt: last,
          written: w != null,
          undone: w?.$2 ?? false,
        );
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

/// Which of [journalIds] of [ownerRef] have an applied undo row of the same
/// owner (`RunHeldSourceMemory` asks it for the runs of a file source).
Future<Set<String>> undoneJournalIds(
  AppDatabase db,
  String ownerRef,
  Set<String> journalIds,
) async {
  if (ownerRef.isEmpty || journalIds.isEmpty) return const {};
  final ids = journalIds.toList();
  final out = <String>{};
  // SQLite allows a limited number of variables per statement.
  for (var i = 0; i < ids.length; i += 500) {
    final part = ids.sublist(i, i + 500 > ids.length ? ids.length : i + 500);
    final rows = await db
        .customSelect(
          'SELECT u.undo_of AS id FROM write_journals u '
          'WHERE u.owner_ref = ? AND u.status = ? AND u.undo_of IN '
          '(${List.filled(part.length, '?').join(',')})',
          variables: [
            Variable.withString(ownerRef),
            Variable.withString(JournalStatus.applied.name),
            for (final j in part) Variable.withString(j),
          ],
          readsFrom: {db.writeJournals},
        )
        .get();
    for (final r in rows) {
      out.add(r.read<String>('id'));
    }
  }
  return out;
}
