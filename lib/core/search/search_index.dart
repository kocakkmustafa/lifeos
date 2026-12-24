import 'dart:async';

import 'package:drift/drift.dart';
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

/// Reads one owner's records and a stamp that changes when they change.
abstract interface class SearchRecordSource {
  Future<List<RecordRow>> recordsOf(String owner);
  Future<String> stampOf(String owner);
}

/// [SearchRecordSource] over the record store of the main database.
class DatabaseSearchRecordSource implements SearchRecordSource {
  DatabaseSearchRecordSource(this._db);
  final AppDatabase _db;

  @override
  Future<List<RecordRow>> recordsOf(String owner) => (_db.select(
    _db.records,
  )..where((r) => r.ownerRef.equals(owner) & r.deleted.equals(false))).get();

  /// Count, revisions, deletions and the newest write of the owner's rows:
  /// a write through the gate raises the revision, a hard delete the count.
  @override
  Future<String> stampOf(String owner) async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS n, COALESCE(SUM(revision), 0) AS r, '
          'COALESCE(SUM(deleted), 0) AS d, '
          'COALESCE(MAX(recorded_at), 0) AS t '
          'FROM records WHERE owner_ref = ?',
          variables: [Variable.withString(owner)],
          readsFrom: {_db.records},
        )
        .getSingle();
    return '${row.data['n']}|${row.data['r']}|${row.data['d']}|${row.data['t']}';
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
  SearchIndex(this._source, {sql.Database Function()? open})
    : _open = open ?? sql.sqlite3.openInMemory;

  final SearchRecordSource _source;
  final sql.Database Function() _open;

  sql.Database? _db;
  String? _key;
  int _generation = 0;
  Future<void> _tail = Future<void>.value();

  /// Owner, areas, record stamp and data lifetime the index was built for;
  /// null while there is none. For tests.
  String? get debugKey => _key;

  /// Number of documents held now. For tests; never shown.
  int get debugDocumentCount =>
      _db?.select('SELECT COUNT(*) AS n FROM search_docs').first['n'] as int? ??
      0;

  /// Words of every document held now. For tests; never shown.
  List<String> debugBodies() => [
    for (final r
        in _db?.select('SELECT body FROM search_docs ORDER BY id') ??
            const <sql.Row>[])
      r['body'] as String,
  ];

  /// Record ids of [owner] that match [query], for the areas in
  /// [enabledMask]. Throws [SearchPlanException] for an empty or invalid
  /// query.
  Future<List<String>> search(
    SearchQuery query, {
    required String owner,
    required int enabledMask,
  }) {
    if (owner.isEmpty) {
      throw const SearchPlanException(SearchPlanError.emptyOwner);
    }
    final mask = enabledMask & SearchSensitive.all;
    final plan = planSearch(
      SearchIntent(
        text: query.text,
        mode: query.mode,
        kinds: query.kinds,
        excludeSensitive: SearchSensitive.all & ~mask,
        owner: owner,
        fromDay: query.fromDay,
        toDay: query.toDay,
        limit: query.limit,
      ),
    );
    return _serial(() async {
      var generation = _generation;
      if (BackupLifecycle.isWiping) {
        drop();
        return const <String>[];
      }
      final stamp = await _source.stampOf(owner);
      final key = [
        owner,
        mask,
        stamp,
        // Raised by every account switch (also A -> B -> A) and wipe.
        BackupLifecycle.revision,
      ].join('\u0000');
      // Dropped while the stamp was read: this search belongs to the past.
      if (generation != _generation) return const <String>[];
      if (key != _key || _db == null) {
        drop();
        generation = _generation;
        final records = await _source.recordsOf(owner);
        if (generation != _generation) return const <String>[];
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
    });
  }

  sql.Database _build(List<RecordRow> records, String owner, int mask) {
    final db = _open();
    try {
      for (final statement in kSearchSchemaStatements) {
        db.execute(statement);
      }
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
          insert.execute([
            doc.ref,
            doc.kind,
            doc.sensitive,
            doc.owner,
            doc.day,
            doc.body,
            doc.folded,
          ]);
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
