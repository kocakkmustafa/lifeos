import 'dart:async';

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/data/database/app_database.dart';

/// What a search asks for; the owner and the areas come from the caller's
/// state, never from the request.
class SearchQuery {
  const SearchQuery({
    this.text = '',
    this.mode = SearchTextMode.free,
    this.kinds = const [],
    this.fromDay,
    this.toDay,
    this.limit = 0,
  });

  final String text;
  final SearchTextMode mode;
  final List<String> kinds;
  final int? fromDay;
  final int? toDay;
  final int limit;
}

/// A search that failed for a reason inside the index; it carries no data.
final class SearchIndexFailure implements Exception {
  const SearchIndexFailure();

  @override
  String toString() => 'SearchIndexFailure';
}

/// Reads one owner's records and a stamp that changes when they change.
abstract interface class SearchRecordSource {
  Future<List<RecordRow>> recordsOf(String owner);
  Future<String> stampOf(String owner);
}

/// [SearchRecordSource] over the record store of the main database.
///
/// Its stamp is a change counter (raised by every write drift reports on the
/// record table) plus a digest of the owner's rows themselves: a payload that
/// is changed in place with the same revision, or a hard delete followed by
/// an insert of an older row, still changes the stamp.
class DatabaseSearchRecordSource implements SearchRecordSource {
  DatabaseSearchRecordSource(this._db) {
    _updates = _db
        .tableUpdates(TableUpdateQuery.onTable(_db.records))
        .listen((_) => _changes++);
  }
  final AppDatabase _db;
  late final StreamSubscription<Set<TableUpdate>> _updates;
  int _changes = 0;

  /// Stops listening to the record table.
  Future<void> close() => _updates.cancel();

  @override
  Future<List<RecordRow>> recordsOf(String owner) => (_db.select(
    _db.records,
  )..where((r) => r.ownerRef.equals(owner) & r.deleted.equals(false))).get();

  @override
  Future<String> stampOf(String owner) async {
    final changes = _changes;
    final rows = await _db
        .customSelect(
          'SELECT id, revision, deleted, kind, kind_version, local_day, '
          'payload FROM records WHERE owner_ref = ? ORDER BY id',
          variables: [Variable.withString(owner)],
          readsFrom: {_db.records},
        )
        .get();
    // FNV-1a, 64 bit, over every field a document is built from.
    var hash = 0xcbf29ce484222325;
    void add(String value) {
      for (final unit in value.codeUnits) {
        hash = (hash ^ unit) * 0x100000001b3;
      }
      hash = (hash ^ 0x1f) * 0x100000001b3;
    }

    for (final row in rows) {
      for (final column in const [
        'id',
        'revision',
        'deleted',
        'kind',
        'kind_version',
        'local_day',
        'payload',
      ]) {
        add('${row.data[column]}');
      }
    }
    return '$changes|${rows.length}|$hash';
  }
}

/// The search index: one document per record of the active owner, only of
/// the areas that are on.
///
/// It lives in memory only (no file, so nothing of it reaches a backup, an
/// export or the disk) and holds one owner at a time. Whenever the owner, the
/// areas, the records or the device's data lifetime change, the whole index
/// is thrown away BEFORE anything else happens and built again from the
/// records: turning an area off removes its documents, turning it on builds
/// them again. A thrown-away index is a closed database, not a table with
/// deleted rows, so no word of a removed document survives in the FTS
/// segments.
///
/// What comes out is the list of record ids that may be shown, nothing
/// else: no count of what was left out, no titles of hidden records. It
/// writes no log.
class SearchIndex implements PrivateDataResource {
  /// [activeOwner] and [storedAreas], when given, are read inside every
  /// search: a search for another owner than the active one returns nothing,
  /// and the areas are those the caller asks for AND those stored now (a
  /// switch written straight to storage is followed at the next search).
  SearchIndex(
    this._source, {
    sql.Database Function()? open,
    String Function()? activeOwner,
    Future<int> Function()? storedAreas,
  }) : _open = open ?? sql.sqlite3.openInMemory,
       _activeOwner = activeOwner,
       _storedAreas = storedAreas {
    // An account switch or a wipe drops the index at once, not only at the
    // next search.
    BackupLifecycle.changes.addListener(drop);
  }

  final SearchRecordSource _source;
  final sql.Database Function() _open;
  final String Function()? _activeOwner;
  final Future<int> Function()? _storedAreas;
  var _disposed = false;

  sql.Database? _db;
  String? _key;
  int _generation = 0;
  Future<void> _tail = Future<void>.value();

  /// Owner, areas, record stamp and data lifetime the index was built for;
  /// null while there is none. For tests.
  @visibleForTesting
  String? get debugKey => _key;

  /// Number of documents held now. For tests; never shown.
  @visibleForTesting
  int get debugDocumentCount =>
      _db?.select('SELECT COUNT(*) AS n FROM search_docs').first['n'] as int? ??
      0;

  /// Words of every document held now. For tests; never shown.
  @visibleForTesting
  List<String> debugBodies() => [
    for (final r
        in _db?.select('SELECT body FROM search_docs ORDER BY id') ??
            const <sql.Row>[])
      r['body'] as String,
  ];

  /// Record ids of [owner] that match [query], for the areas in
  /// [enabledMask]. Completes with a [SearchPlanException] for an empty or
  /// invalid query.
  Future<List<String>> search(
    SearchQuery query, {
    required String owner,
    required int enabledMask,
  }) async {
    if (owner.isEmpty) {
      throw const SearchPlanException(SearchPlanError.emptyOwner);
    }
    if (_disposed) return const <String>[];
    // Read when the search is asked for, not when its turn comes: a switch
    // while it waits in the queue makes it one of the past.
    if (BackupLifecycle.isWiping) return const <String>[];
    final lifetime = BackupLifecycle.revision;
    final asked = enabledMask & SearchSensitive.all;
    planSearch(_intent(query, owner, asked));
    return _serial(() async {
      if (_disposed) return const <String>[];
      if (BackupLifecycle.isWiping) {
        drop();
        return const <String>[];
      }
      var generation = _generation;
      // After every await: a drop, a wipe or another account in between
      // makes this search one of the past.
      bool stale() =>
          _disposed ||
          generation != _generation ||
          BackupLifecycle.isWiping ||
          BackupLifecycle.revision != lifetime;

      if (stale()) return const <String>[];
      final active = _activeOwner;
      if (active != null && active() != owner) return const <String>[];
      try {
        var mask = asked;
        final stored = _storedAreas;
        if (stored != null) {
          mask &= await stored();
          if (stale()) return const <String>[];
        }
        final plan = planSearch(_intent(query, owner, mask));
        final stamp = await _source.stampOf(owner);
        if (stale()) return const <String>[];
        final key = [owner, mask, stamp, lifetime].join('\u0000');
        if (key != _key || _db == null) {
          drop();
          generation = _generation;
          final records = await _source.recordsOf(owner);
          if (stale()) return const <String>[];
          _db = _build(records, owner, mask);
          _key = key;
        }
        // No await from here on: nothing can drop the index in between.
        return [
          for (final row in _db!.select(plan.sql, [
            for (final p in plan.params) p.value,
          ]))
            row['ref'] as String,
        ];
      } on SearchPlanException {
        rethrow;
      } catch (_) {
        // A source closed by an erasure in between: nothing, not an error.
        if (stale()) return const <String>[];
        drop();
        // No statement, parameter or record text leaves in the error.
        throw const SearchIndexFailure();
      }
    });
  }

  static SearchIntent _intent(SearchQuery query, String owner, int mask) =>
      SearchIntent(
        text: query.text,
        mode: query.mode,
        kinds: query.kinds,
        excludeSensitive: SearchSensitive.all & ~mask,
        owner: owner,
        fromDay: query.fromDay,
        toDay: query.toDay,
        limit: query.limit,
      );

  sql.Database _build(List<RecordRow> records, String owner, int mask) {
    final db = _open();
    try {
      // Sorting and temporary tables stay in memory, never in a file.
      db.execute(
        'PRAGMA temp_store=MEMORY; ${kSearchSchemaStatements.join('; ')}',
      );
      final insert = db.prepare(
        'INSERT INTO search_docs (ref, kind, sensitive, owner, day, body, '
        'folded) VALUES (?, ?, ?, ?, ?, ?, ?)',
      );
      try {
        db.execute('BEGIN');
        for (final record in records) {
          if (record.ownerRef != owner) continue;
          final doc = buildSearchDocument(record, mask);
          if (doc == null) continue;
          insert.executeWith(
            sql.StatementParameters([
              doc.ref,
              doc.kind,
              doc.sensitive,
              doc.owner,
              doc.day,
              doc.body,
              doc.folded,
            ]),
          );
        }
        db.execute('COMMIT');
      } finally {
        insert.close();
      }
      return db;
    } catch (_) {
      db.close();
      rethrow;
    }
  }

  /// Throws the whole index away at once. Every search that started before
  /// returns nothing.
  void drop() {
    _generation++;
    _key = null;
    final db = _db;
    _db = null;
    db?.close();
  }

  /// Drops the index and stops listening; the provider calls it.
  void dispose() {
    _disposed = true;
    BackupLifecycle.changes.removeListener(drop);
    drop();
  }

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  @override
  Future<void> closeForErasure() async => drop();

  @override
  Future<void> reopenAfterErasure() async {}

  @override
  void invalidatePrivateState() => drop();
}
