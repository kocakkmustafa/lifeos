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

import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Ref prefix of an old money entry's document; never the id of a record.
const String kOldMoneyRefPrefix = 'money:';

/// Ref prefix of an old health day entry's document.
const String kOldHealthRefPrefix = 'health:';

/// Source refs a filled record names for its old money row (L2-047).
const String kOldMoneySourcePrefix = 'drift/finance_transactions/';

/// The reader of the old entries the start binds; null = not bound (then the
/// search reads the record table only).
abstract final class OldRecordSearch {
  static SearchRecordSource? current;
}

/// [SearchRecordSource] of the record table plus the old entries of
/// [OldRecordSearch.current] read at every call (a reader bound or unbound
/// after the index was made is followed at the next search).
///
/// An old entry whose row was already filled into the record table (any
/// record of the owner naming it as its source, deleted or not) is left out:
/// the record stands for it.
class WithOldRecords implements SearchRecordSource {
  WithOldRecords(this._records, {SearchRecordSource? Function()? old})
    : _old = old ?? (() => OldRecordSearch.current);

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
    final records = await _records.recordsOf(owner);
    final old = _old();
    if (old == null) return records;
    final filled = await _filled(owner);
    return [
      ...records,
      for (final row in await old.recordsOf(owner))
        if (row.ownerRef == owner && !filled.contains(row.sourceRef)) row,
    ];
  }

  @override
  Future<String> stampOf(String owner) async {
    final stamp = await _records.stampOf(owner);
    final old = _old();
    if (old == null) return stamp;
    return '$stamp|${await old.stampOf(owner)}';
  }
}
