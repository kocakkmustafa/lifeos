/// L2-093 — the search finds the money and health entries a person saved in
/// the stores the screens read (`finance_transactions`, the day entries of
/// `health_daily_entries`), not only the rows of the record table.
///
/// Those entries are read where they are, for the owner asked for only, and
/// handed to the index as records of their kind (`movement`,
/// `measurement`); the same document rules then decide what may come out
/// (an area that is off gives no document). Nothing is copied, moved,
/// changed or deleted: the reader only reads, and the index lives in memory.
/// It does not wait for the handover of the old store (L2-047): an entry
/// already filled into the record table is found there and not twice.
library;

import 'package:lifeos/core/search/old_row_words.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Ref prefix of an old money entry's document; never the id of a record.
const String kOldMoneyRefPrefix = 'money:';

/// Ref prefix of an old health day entry's document.
const String kOldHealthRefPrefix = 'health:';

/// How the start reads the old entries of a database; null = not bound
/// (then the search reads the record table only). Each index makes its
/// reader over its own database, so a database opened again (an export, a
/// reset) is read, never a closed one.
abstract final class OldRecordSearch {
  static SearchRecordSource Function(AppDatabase db)? reader;

  /// The reader of [db], or null while none is bound.
  static SearchRecordSource? of(AppDatabase db) => reader?.call(db);
}

/// [SearchRecordSource] of the record table plus the old entries of
/// [old] read at every call (a reader bound or unbound after the index was
/// made is followed at the next search). The old side failing to read
/// leaves the record table: the search goes on without the old entries.
///
/// An old entry whose row was already filled into the record table (any
/// record of the owner naming it as its source, deleted or not) is left out:
/// the record stands for it.
class WithOldRecords implements SearchRecordSource {
  WithOldRecords(this._records, {required SearchRecordSource? Function() old})
    : _old = old;

  final SearchRecordSource _records;
  final SearchRecordSource? Function() _old;

  /// Source refs of every record of [owner], deleted ones too. Read by the
  /// primary source only when it can tell them.
  Future<Set<String>> _filled(String owner) async {
    final source = _records;
    if (source is DatabaseSearchRecordSource) {
      return source.sourceRefsOf(owner);
    }
    return {for (final r in await source.recordsOf(owner)) r.sourceRef};
  }

  @override
  Future<List<RecordRow>> recordsOf(String owner) async {
    final records = [
      for (final r in await _records.recordsOf(owner)) searchedRecord(r),
    ];
    final old = _old();
    if (old == null) return withPlanNames(records);
    final List<RecordRow> rows;
    try {
      rows = await old.recordsOf(owner);
    } on Object {
      return withPlanNames(records);
    }
    final filled = await _filled(owner);
    return withPlanNames([
      ...records,
      for (final row in rows)
        if (row.ownerRef == owner && !filled.contains(row.sourceRef)) row,
    ]);
  }

  @override
  Future<String> stampOf(String owner) async {
    final stamp = await _records.stampOf(owner);
    final old = _old();
    if (old == null) return stamp;
    try {
      return '$stamp|${await old.stampOf(owner)}';
    } on Object {
      return '$stamp|none';
    }
  }
}

/// The old sources of [parts] read as one: their rows one after the other,
/// their stamps side by side. A part that fails to read is left out of that
/// search (its stamp says so, so the next search tries it again); the other
/// parts are still found.
class OldSourcesTogether implements SearchRecordSource {
  OldSourcesTogether(this.parts);
  final List<SearchRecordSource> parts;

  @override
  Future<List<RecordRow>> recordsOf(String owner) async => [
    for (final p in parts) ...await _orNone(() => p.recordsOf(owner), const []),
  ];

  @override
  Future<String> stampOf(String owner) async => [
    for (final p in parts) await _orNone(() => p.stampOf(owner), 'none'),
  ].join('#');

  static Future<T> _orNone<T>(Future<T> Function() read, T none) async {
    try {
      return await read();
    } on Object {
      return none;
    }
  }
}
