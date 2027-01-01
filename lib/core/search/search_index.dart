import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'package:lifeos/core/search/meaning/meaning_index.dart';
import 'package:lifeos/core/search/meaning/meaning_vectors.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_language.dart';
import 'package:lifeos/core/search/search_letters.dart';
import 'package:lifeos/core/search/search_money.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/search_question.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';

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
    this.areas = 0,
    this.entity,
    this.ref,
    this.meaning = false,
    this.terms = const [],
    this.money = MoneyAsked.no,
  });

  final String text;
  final SearchTextMode mode;
  final List<String> kinds;
  final int? fromDay;
  final int? toDay;
  final int limit;

  /// [SearchSensitive] bits of the areas a hit must belong to by its
  /// structure (not by free text in it), all of them; 0 = any. An area that
  /// is off has no document, so asking for it finds nothing.
  final int areas;

  /// One thing the records point to (`person:<id>`, `asset:<id>`, ...);
  /// only records that name it are hits. See [SearchDocument.entities].
  final String? entity;

  /// One record by its id, when a hit is opened: the rest of the query is
  /// not used, and the record is given only as the areas allow it now.
  final String? ref;

  /// Records close in meaning are mixed in with the hits of the words, when
  /// the index was given a [MeaningEmbedder]; without one this is ignored.
  final bool meaning;

  /// Filters the shared planner does not know; applied on its rows.
  /// What a whole question asks for (`questionTerms`): when given, the
  /// documents that hold most of it are the hits, each marked
  /// [SearchHit.near], and [text], [mode] and [meaning] are not used.
  final List<String> terms;

  /// Whether [terms] are asked about money (`moneyAsked`). For a sum: no
  /// measurement is a hit, but an item of the medicine stock when nothing
  /// else is. Perhaps: what holds the words comes, measurements first, and
  /// what was measured under them when nothing does. With a verb of spending
  /// what holds the words comes, but no measurement of the thing that a sum
  /// was asked for ([spentOn]).
  final MoneyAsked money;

  bool get _filtersAfter => areas != 0 || entity != null;
}

/// One hit: the record it opens and what of it may be shown, all taken from
/// the document, which holds only what the areas that are on allow.
class SearchHit {
  const SearchHit({
    required this.ref,
    required this.kind,
    required this.day,
    required this.areas,
    required this.body,
    this.entities = const [],
    this.byMeaning = false,
    this.near = false,
    this.parts = const [],
  });

  /// Id of the record; a hit opens this record.
  final String ref;
  final String kind;

  /// `YYYYMMDD`.
  final int day;

  /// [SearchSensitive] bits of the record.
  final int areas;
  final String body;

  /// What the record points to (`person:`, `asset:`, `course:`, `goal:`,
  /// `routine:`); set only on a record that was opened.
  final List<String> entities;

  /// Found only because it is close in meaning, not by the words; an answer
  /// built on numbers is never made over such a hit.
  final bool byMeaning;

  /// Found by most of what a question asks for, not by every word as
  /// written; an answer built on numbers is never made over such a hit.
  final bool near;

  /// Close to what was asked, by meaning or by most of its words: shown
  /// apart and left out of every count.
  bool get loose => byMeaning || near;

  /// What [body] is made of, for a screen ([SearchDocument.parts]).
  final List<SearchPart> parts;

  /// This hit, marked [near].
  SearchHit asNear() => SearchHit(
    ref: ref,
    kind: kind,
    day: day,
    areas: areas,
    body: body,
    entities: entities,
    byMeaning: byMeaning,
    near: true,
    parts: parts,
  );
}

/// The app's word for a stored value of a closed set ("water_ml" is "Water"),
/// in the language [language] names now; null for a value without one.
typedef SearchLabels = ({
  String Function() language,
  String? Function(String field, String value) word,
});

/// A record opened for an answer: what may be shown of it and its payload
/// (null for a memory fact).
class OpenedRecord {
  const OpenedRecord(this.hit, this.payload);
  final SearchHit hit;
  final Map<String, Object?>? payload;
}

/// A search that failed for a reason inside the index; it carries no data.
final class SearchIndexFailure implements Exception {
  const SearchIndexFailure();

  @override
  String toString() => 'SearchIndexFailure';
}

/// Ref prefixes of the older training lists (workouts and cardio), whose
/// records carry no metric.
const List<String> kOldTrainingRefPrefixes = ['box:workouts:', 'box:cardio:'];

/// Ref prefix of an item of the medicine stock: a thing that is bought,
/// though it is kept as a measurement.
const String kBoughtRefPrefix = 'stock:';

/// The metrics of a training and of the weight.
const Set<String> _trainedOrWeighed = {
  'workout',
  'workout_minutes',
  'cardio_minutes',
  'weight',
};

/// Reads one owner's records and a stamp that changes when they change.
abstract interface class SearchRecordSource {
  Future<List<RecordRow>> recordsOf(String owner);
  Future<String> stampOf(String owner);
}

/// Reads the kept memory facts of one owner from the memory's own store.
/// Only reads; the facts stay where they are, the index never writes one.
abstract interface class SearchMemorySource {
  /// The facts of [owner] as the store holds them now, or none when [owner]
  /// is not the one the store shows. Kept or not, forgotten or not: which
  /// may come out is decided by [buildMemoryDocument].
  List<MemoryFact> factsOf(String owner);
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
  Future<List<RecordRow>> recordsOf(String owner) =>
      (_db.select(_db.records)..where(
            (r) =>
                CustomExpression<bool>(OwnedRows.recordsShownTo(owner)) &
                r.deleted.equals(false),
          ))
          .get();

  /// Source refs of every record of [owner], deleted ones too: an old entry
  /// filled into the record table is found as its record, never twice.
  Future<Set<String>> sourceRefsOf(String owner) async => {
    for (final row
        in await _db
            .customSelect(
              'SELECT source_ref FROM records '
              'WHERE ${OwnedRows.recordsShownTo(owner)}',
              readsFrom: {_db.records},
            )
            .get())
      row.read<String>('source_ref'),
  };

  @override
  Future<String> stampOf(String owner) async {
    final changes = _changes;
    final rows = await _db
        .customSelect(
          'SELECT id, revision, deleted, kind, kind_version, local_day, '
          'payload FROM records WHERE ${OwnedRows.recordsShownTo(owner)} '
          'ORDER BY id',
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
/// The things each document points to and, as `metric:<name>`, what was
/// measured in it; Dart only (the shared schema with
/// Rust stays as it is), in the same in-memory database, so it goes with it.
const String _entitySchema =
    'CREATE TABLE search_entities (ref TEXT NOT NULL, entity TEXT NOT NULL, '
    'PRIMARY KEY (ref, entity)) WITHOUT ROWID';

/// What each document is made of, for a screen ([SearchDocument.parts]);
/// Dart only, like the entities, and goes with the index.
const String _partsSchema =
    'CREATE TABLE search_parts (ref TEXT PRIMARY KEY NOT NULL, '
    'parts TEXT NOT NULL) WITHOUT ROWID';

String _partsJson(List<SearchPart> parts) => jsonEncode([
  for (final p in parts) [p.field, p.value],
]);

List<SearchPart> _partsOf(sql.Database db, String ref) {
  final row = db.select('SELECT parts FROM search_parts WHERE ref = ?', [ref]);
  if (row.isEmpty) return const [];
  return [
    for (final p in jsonDecode(row.single['parts'] as String) as List)
      (field: (p as List)[0] as String, value: p[1] as String),
  ];
}

class SearchIndex implements PrivateDataResource {
  /// [activeOwner] and [storedAreas], when given, are read inside every
  /// search: a search for another owner than the active one returns nothing,
  /// and the areas are those the caller asks for AND those stored now (a
  /// switch written straight to storage is followed at the next search).
  SearchIndex(
    this._source, {
    sql.Database Function()? open,
    this._activeOwner,
    this._storedAreas,
    this._memory,
    this._labels,
    MeaningEmbedder? meaning,
  }) : _open = open ?? sql.sqlite3.openInMemory,
       _meaning = meaning == null ? null : MeaningIndex(meaning) {
    // An account switch or a wipe drops the index at once, not only at the
    // next search.
    BackupLifecycle.changes.addListener(drop);
  }

  final SearchRecordSource _source;
  final sql.Database Function() _open;
  final String Function()? _activeOwner;
  final Future<int> Function()? _storedAreas;
  final SearchMemorySource? _memory;

  /// Words of the closed sets as the screens show them: what a person reads
  /// on a record, they can search for (L2-105). The stored ids stay too.
  final SearchLabels? _labels;
  final MeaningIndex? _meaning;
  var _disposed = false;

  /// A meaning part was bound (L2-149); without it a meaning query is a
  /// search of the words only.
  bool get hasMeaning => _meaning != null;

  /// The meaning part, for tests; never shown.
  @visibleForTesting
  MeaningIndex? get debugMeaning => _meaning;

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
  }) async => [
    for (final hit in await find(query, owner: owner, enabledMask: enabledMask))
      hit.ref,
  ];

  /// Hits of [owner] that match [query], for the areas in [enabledMask], in
  /// the order of the search. Completes with a [SearchPlanException] for an
  /// empty or invalid query.
  Future<List<SearchHit>> find(
    SearchQuery query, {
    required String owner,
    required int enabledMask,
  }) async {
    if (owner.isEmpty) {
      throw const SearchPlanException(SearchPlanError.emptyOwner);
    }
    if (_disposed) return const <SearchHit>[];
    // Read when the search is asked for, not when its turn comes: a switch
    // while it waits in the queue makes it one of the past.
    if (BackupLifecycle.isWiping) return const <SearchHit>[];
    final lifetime = BackupLifecycle.revision;
    final asked = enabledMask & SearchSensitive.all;
    planSearch(_intent(query, owner, asked));
    return _serial(() async {
      if (_disposed) return const <SearchHit>[];
      if (BackupLifecycle.isWiping) {
        drop();
        return const <SearchHit>[];
      }
      var generation = _generation;
      // After every await: a drop, a wipe or another account in between
      // makes this search one of the past.
      bool stale() =>
          _disposed ||
          generation != _generation ||
          BackupLifecycle.isWiping ||
          BackupLifecycle.revision != lifetime;

      if (stale()) return const <SearchHit>[];
      final active = _activeOwner;
      if (active != null && active() != owner) return const <SearchHit>[];
      try {
        var mask = asked;
        final stored = _storedAreas;
        if (stored != null) {
          mask &= await stored();
          if (stale()) return const <SearchHit>[];
        }
        final plan = planSearch(_intent(query, owner, mask));
        final stamp = await _source.stampOf(owner);
        if (stale()) return const <SearchHit>[];
        // Read at every search, with no await after it: a fact forgotten,
        // corrected or kept since the last search changes the key.
        final memory = _memoryDocs(owner, mask);
        final language = _labels?.language() ?? '';
        final key = [
          owner,
          mask,
          stamp,
          lifetime,
          language,
          _memoryStamp(memory),
        ].join('\u0000');
        if (key != _key || _db == null) {
          drop();
          generation = _generation;
          final records = await _source.recordsOf(owner);
          if (stale()) return const <SearchHit>[];
          final now = _memoryDocs(owner, mask);
          // The facts changed while the records were read: build from what
          // is there now, under the key of now.
          final nowStamp = _memoryStamp(now);
          _db = _build(records, now, owner, mask);
          _key = [
            owner,
            mask,
            stamp,
            lifetime,
            language,
            nowStamp,
          ].join('\u0000');
        }
        final ref = query.ref;
        if (ref != null) return _opened(_db!, ref);
        // No await from here on: nothing can drop the index in between.
        if (query.terms.isNotEmpty) {
          return _near(_db!, query, owner, mask, SearchLanguage.of(language));
        }
        final words = _hits(_db!, plan, query);
        final meaning = _meaning;
        if (!query.meaning ||
            meaning == null ||
            searchTokens(query.text).isEmpty) {
          return words;
        }
        return await _withMeaning(
          meaning,
          words,
          query,
          owner: owner,
          mask: mask,
          stale: stale,
        );
      } on SearchPlanException {
        rethrow;
      } catch (_) {
        // A source closed by an erasure in between: nothing, not an error.
        if (stale()) return const <SearchHit>[];
        drop();
        // No statement, parameter or record text leaves in the error.
        throw const SearchIndexFailure();
      }
    });
  }

  /// [words] with the records close in meaning after them. Every wait may
  /// see a drop, a wipe or another account ([stale]): then nothing of before
  /// comes out. The meaning part thrown away in between ([deleteMeaning]),
  /// failing, or not made yet leaves the hits of the words.
  Future<List<SearchHit>> _withMeaning(
    MeaningIndex meaning,
    List<SearchHit> words,
    SearchQuery query, {
    required String owner,
    required int mask,
    required bool Function() stale,
  }) async {
    final built = _key!;
    try {
      if (!meaning.isCurrent(built)) {
        // One is on its way: the words at once, no second one.
        if (meaning.building) return words;
        await meaning.build(built, {
          for (final r in _db!.select(
            'SELECT ref, body FROM search_docs WHERE owner = ? '
            'AND sensitive & ? = 0',
            [owner, SearchSensitive.all & ~mask],
          ))
            r['ref'] as String: r['body'] as String,
        });
        if (stale() || _key != built) return const <SearchHit>[];
        // Not made yet, failed, thrown away, or of another model.
        if (!meaning.isCurrent(built)) return words;
      }
      final said = await meaning.queryVector(query.text);
      if (stale() || _key != built) return const <SearchHit>[];
      if (said == null || !meaning.isCurrent(built)) return words;
      return _mixed(_db!, words, meaning, said, query, owner, mask);
    } on Object {
      if (stale()) return const <SearchHit>[];
      return words;
    }
  }

  static SearchIntent _intent(SearchQuery query, String owner, int mask) =>
      SearchIntent(
        text: queryLetters(
          query.terms.isEmpty ? query.text : query.terms.join(' '),
        ),
        mode: query.mode,
        kinds: query.kinds,
        excludeSensitive: SearchSensitive.all & ~mask,
        owner: owner,
        fromDay: query.fromDay,
        toDay: query.toDay,
        // The filters after the planner see every row it may give (at most
        // kSearchMaxLimit); the limit is cut after them.
        limit: query._filtersAfter ? kSearchMaxLimit : query.limit,
      );

  static List<SearchHit> _opened(sql.Database db, String ref) {
    final doc = db.select(
      'SELECT kind, day, sensitive, body FROM search_docs WHERE ref = ?',
      [ref],
    );
    if (doc.isEmpty) return const <SearchHit>[];
    final row = doc.single;
    return [
      SearchHit(
        ref: ref,
        kind: row['kind'] as String,
        day: row['day'] as int,
        areas: row['sensitive'] as int,
        body: row['body'] as String,
        parts: _partsOf(db, ref),
        entities: [
          for (final e in db.select(
            "SELECT entity FROM search_entities WHERE ref = ? AND "
            "entity NOT LIKE 'area:%' AND entity NOT LIKE 'metric:%' "
            'ORDER BY entity',
            [ref],
          ))
            e['entity'] as String,
        ],
      ),
    ];
  }

  /// The record [ref] of [owner] as the areas in [enabledMask] allow it now,
  /// or null: gone, of another owner, or of an area that is off.
  Future<SearchHit?> open(
    String ref, {
    required String owner,
    required int enabledMask,
  }) async {
    if (ref.isEmpty) return null;
    final hits = await find(
      SearchQuery(ref: ref, fromDay: 0),
      owner: owner,
      enabledMask: enabledMask,
    );
    return hits.isEmpty ? null : hits.single;
  }

  /// The records [refs] of [owner], each opened as the areas in
  /// [enabledMask] allow it now and with its payload (none for a memory
  /// fact), in the order of [refs]; null when any one is gone, of another
  /// owner or of an area that is off, or changed while it was read.
  Future<List<OpenedRecord>?> openAll(
    List<String> refs, {
    required String owner,
    required int enabledMask,
  }) async {
    if (refs.isEmpty || owner.isEmpty) return null;
    Future<List<SearchHit>?> openEach() async {
      final out = <SearchHit>[];
      for (final ref in refs) {
        final hit = await open(ref, owner: owner, enabledMask: enabledMask);
        if (hit == null) return null;
        out.add(hit);
      }
      return out;
    }

    final hits = await openEach();
    if (hits == null || _disposed) return null;
    final Map<String, RecordRow> rows;
    try {
      // Only the owner's records that are not deleted.
      rows = {for (final row in await _source.recordsOf(owner)) row.id: row};
    } catch (_) {
      return null;
    }
    final out = <OpenedRecord>[];
    for (final hit in hits) {
      if (hit.ref.startsWith(kMemoryRefPrefix)) {
        out.add(OpenedRecord(hit, null));
        continue;
      }
      final row = rows[hit.ref];
      if (row == null) return null;
      try {
        final decoded = jsonDecode(row.payload);
        if (decoded is! Map<String, Object?>) return null;
        out.add(OpenedRecord(hit, decoded));
      } on FormatException {
        return null;
      }
    }
    // Opened again after the payloads were read: a record changed, moved to
    // an area that is off or removed in between gives no answer.
    final again = await openEach();
    if (again == null) return null;
    for (var i = 0; i < hits.length; i++) {
      if (again[i].body != hits[i].body || again[i].areas != hits[i].areas) {
        return null;
      }
    }
    return out;
  }

  static List<SearchHit> _hits(
    sql.Database db,
    SearchPlan plan,
    SearchQuery query,
  ) {
    final rows = db.select(plan.sql, [for (final p in plan.params) p.value]);
    final docs = db.prepare(
      'SELECT kind, day, sensitive, body FROM search_docs WHERE ref = ?',
    );
    final named = db.prepare(
      'SELECT 1 FROM search_entities WHERE ref = ? AND entity = ?',
    );
    final limit = query.limit <= 0
        ? kSearchDefaultLimit
        : (query.limit > kSearchMaxLimit ? kSearchMaxLimit : query.limit);
    try {
      final out = <SearchHit>[];
      for (final row in rows) {
        if (out.length >= limit) break;
        final ref = row['ref'] as String;
        final doc = docs.select([ref]).first;
        bool names(String entity) => named.select([ref, entity]).isNotEmpty;
        final wanted = [
          for (final MapEntry(:key, :value) in SearchAreas.bits.entries)
            if (query.areas & value != 0) 'area:$key',
          ?query.entity,
        ];
        if (!wanted.every(names)) continue;
        final areas = doc['sensitive'] as int;
        out.add(
          SearchHit(
            ref: ref,
            kind: doc['kind'] as String,
            day: doc['day'] as int,
            areas: areas,
            body: doc['body'] as String,
            parts: _partsOf(db, ref),
          ),
        );
      }
      return out;
    } finally {
      docs.close();
      named.close();
    }
  }

  /// The hits of the words, in their order, then the records close in
  /// meaning that the words did not find, closest first, marked
  /// [SearchHit.byMeaning]; the filters of [query] kept. A hit of the words
  /// never gives way to one of meaning.
  static List<SearchHit> _mixed(
    sql.Database db,
    List<SearchHit> words,
    MeaningIndex meaning,
    Float32List asked,
    SearchQuery query,
    String owner,
    int mask,
  ) {
    final limit = query.limit <= 0
        ? kSearchDefaultLimit
        : (query.limit > kSearchMaxLimit ? kSearchMaxLimit : query.limit);
    if (words.length >= limit) return words.take(limit).toList();
    final found = {for (final hit in words) hit.ref};
    final close = meaning.nearest(
      asked,
      allowed: _allowed(db, query, owner, mask)..removeAll(found),
      minCloseness: kMeaningMinCloseness,
      limit: limit - words.length,
    );
    final docs = db.prepare(
      'SELECT kind, day, sensitive, body FROM search_docs WHERE ref = ?',
    );
    try {
      return [
        ...words,
        for (final match in close)
          () {
            final doc = docs.select([match.ref]).first;
            return SearchHit(
              ref: match.ref,
              kind: doc['kind'] as String,
              day: doc['day'] as int,
              areas: doc['sensitive'] as int,
              body: doc['body'] as String,
              byMeaning: true,
              parts: _partsOf(db, match.ref),
            );
          }(),
      ];
    } finally {
      docs.close();
    }
  }

  /// The hits of a question ([SearchQuery.terms]), the filters of [query]
  /// kept. A word [speaks] knows for something measured ("drank", "slept")
  /// stands in every record of that measure.
  static List<SearchHit> _near(
    sql.Database db,
    SearchQuery query,
    String owner,
    int mask,
    SearchLanguage? speaks,
  ) {
    final refs = _allowed(db, query, owner, mask);
    final sure = query.money == MoneyAsked.yes;
    final allowed = <int, int>{};
    final stock = <int, int>{};
    final measurements = <int>{};
    final stocked = <int>{};
    for (final r in db.select('SELECT id, ref, kind, day FROM search_docs')) {
      final ref = r['ref'] as String;
      if (!refs.contains(ref)) continue;
      final id = r['id'] as int;
      final measurement = r['kind'] == kKindMeasurement;
      if (measurement) measurements.add(id);
      if (measurement && ref.startsWith(kBoughtRefPrefix)) stocked.add(id);
      if (sure && measurement && !ref.startsWith(kBoughtRefPrefix)) continue;
      (sure && measurement ? stock : allowed)[id] = r['day'] as int;
    }
    // Per term the records of what it measures, as far as [counts] it.
    Map<String, Set<int>> measuredBy(
      List<String> terms,
      bool Function(String metric) counts,
    ) => {
      for (final term in terms)
        if ([...?speaks?.measuresOf(term).where(counts)] case final metrics
            when metrics.isNotEmpty)
          term: {
            for (final metric in metrics)
              for (final r in db.select(
                'SELECT d.id FROM search_docs d JOIN search_entities e '
                'ON e.ref = d.ref WHERE e.entity = ?',
                ['metric:$metric'],
              ))
                r['id'] as int,
          },
    };
    final limit = query.limit <= 0
        ? kSearchDefaultLimit
        : (query.limit > kSearchMaxLimit ? kSearchMaxLimit : query.limit);
    List<int> among(
      Map<int, int> documents, {
      bool Function(String metric)? counts,
    }) => nearDocuments(
      db,
      query.terms,
      documents,
      measured: measuredBy(query.terms, counts ?? (_) => true),
      forms: query.money == MoneyAsked.no || query.money == MoneyAsked.other
          ? null
          : speaks?.formsOf,
    );
    bool spent(String metric) => metric == kSpentMeasure;
    List<int> measuredFirst(List<int> all) => [
      ...all.where(measurements.contains),
      ...all.where((id) => !measurements.contains(id)),
    ];
    final List<int> found;
    switch (query.money) {
      case MoneyAsked.no:
        found = among(allowed);
      case MoneyAsked.other:
        // "How many hours of gym": the trainings, not the fee.
        final all = among(allowed);
        final measures = all.where(measurements.contains).toList();
        final only = query.terms.every(
          (t) => speaks?.measuresOf(t).any((m) => !spent(m)) ?? false,
        );
        found = only && measures.isNotEmpty ? measures : all;
      case MoneyAsked.yes:
        final paid = among(allowed, counts: spent);
        found = paid.isEmpty ? among(stock, counts: spent) : paid;
      case MoneyAsked.maybe:
        // "How much was the gym": what is called so, its price too, before
        // every training.
        final called = among(
          allowed,
          counts: (metric) => !_trainedOrWeighed.contains(metric),
        );
        final all = called.isEmpty ? among(allowed) : called;
        found = measuredFirst(all);
      case MoneyAsked.paid:
        // "When did I buy the medicine": the payments, then the medicine.
        final all = among(
          allowed,
          counts: (metric) => !_trainedOrWeighed.contains(metric),
        );
        found = [
          ...all.where((id) => !measurements.contains(id)),
          ...all.where(measurements.contains),
        ];
      case MoneyAsked.spent || MoneyAsked.howMuchSpent:
        // What is called so always comes ("when did I use up the medicine"),
        // but where a sum is asked: no measurement of the very thing that
        // the money went to.
        final all = among(
          allowed,
          counts: (metric) => !_trainedOrWeighed.contains(metric),
        );
        final things = speaks == null
            ? const <int>{}
            : {
                for (final (:word, :ending) in spentOn(query.text, speaks))
                  ...documentsOf(
                    db,
                    word,
                    allowed,
                    measured: measuredBy([word], (_) => true),
                    forms: speaks.formsOf,
                  ).difference(ending ? holding(db, word) : const {}),
              };
        final kept = [
          for (final id in all)
            if (query.money == MoneyAsked.spent ||
                !measurements.contains(id) ||
                !things.contains(id))
              id,
        ];
        final bought = [
          for (final id in all)
            if (stocked.contains(id)) id,
        ];
        found = kept.isEmpty
            ? bought
            : kept.any(
                (id) => !measurements.contains(id) && things.contains(id),
              )
            ? [
                ...kept.where((id) => !measurements.contains(id)),
                ...kept.where(measurements.contains),
              ]
            : measuredFirst(kept);
    }
    final docs = db.prepare(
      'SELECT ref, kind, day, sensitive, body FROM search_docs WHERE id = ?',
    );
    try {
      return [
        for (final id in found.take(limit))
          () {
            final doc = docs.select([id]).single;
            return SearchHit(
              ref: doc['ref'] as String,
              kind: doc['kind'] as String,
              day: doc['day'] as int,
              areas: doc['sensitive'] as int,
              body: doc['body'] as String,
              near: true,
              parts: _partsOf(db, doc['ref'] as String),
            );
          }(),
      ];
    } finally {
      docs.close();
    }
  }

  /// The metrics [doc] is a record of: the stored one, money that went out
  /// as [kSpentMeasure], a training of the older lists as `workout`.
  static Iterable<String> _measuredIn(SearchDocument doc) sync* {
    for (final (:field, :value) in doc.parts) {
      if (field == 'metric') yield value;
      if (doc.kind == kKindMovement &&
          (field == 'direction' && value == 'out' ||
              field == 'txType' && value == 'expense')) {
        yield kSpentMeasure;
      }
    }
    if (kOldTrainingRefPrefixes.any(doc.ref.startsWith)) yield 'workout';
  }

  /// The words of [doc] as the index holds them: its text and the words the
  /// screens show for its stored values.
  String _indexed(SearchDocument doc) => indexLetters(
    [
      doc.body,
      if (_labels case final labels?)
        for (final part in doc.parts) ?labels.word(part.field, part.value),
    ].join(' '),
  );

  /// Refs of the documents held now that pass the kinds, days, areas and
  /// entity of [query]: what a record close in meaning must also pass.
  static Set<String> _allowed(
    sql.Database db,
    SearchQuery query,
    String owner,
    int mask,
  ) {
    final wanted = [
      for (final MapEntry(:key, :value) in SearchAreas.bits.entries)
        if (query.areas & value != 0) 'area:$key',
      ?query.entity,
    ];
    final named = db.prepare(
      'SELECT 1 FROM search_entities WHERE ref = ? AND entity = ?',
    );
    try {
      return {
        for (final r in db.select(
          'SELECT ref, kind, day FROM search_docs WHERE owner = ? '
          'AND sensitive & ? = 0',
          [owner, SearchSensitive.all & ~mask],
        ))
          if ((query.kinds.isEmpty || query.kinds.contains(r['kind'])) &&
              (query.fromDay == null || (r['day'] as int) >= query.fromDay!) &&
              (query.toDay == null || (r['day'] as int) <= query.toDay!) &&
              wanted.every(
                (e) => named.select([r['ref'] as String, e]).isNotEmpty,
              ))
            r['ref'] as String,
      };
    } finally {
      named.close();
    }
  }

  /// The documents of the kept facts of [owner], one per fact id, in the
  /// order of their refs. The memory's store failing to read gives none: the
  /// records are still searched, and no fact of before is kept.
  List<SearchDocument> _memoryDocs(String owner, int mask) {
    final List<MemoryFact> facts;
    try {
      facts = _memory?.factsOf(owner) ?? const <MemoryFact>[];
    } catch (_) {
      return const <SearchDocument>[];
    }
    // A fact moved to its owner's key while its old row is still there is
    // one fact; both rows are the same.
    final byRef = <String, SearchDocument>{};
    for (final fact in facts) {
      final doc = buildMemoryDocument(fact, owner, mask);
      if (doc != null) byRef.putIfAbsent(doc.ref, () => doc);
    }
    return [for (final ref in byRef.keys.toList()..sort()) byRef[ref]!];
  }

  /// Digest of every field a memory document is built from.
  static String _memoryStamp(List<SearchDocument> docs) {
    var hash = 0xcbf29ce484222325;
    void add(String value) {
      for (final unit in value.codeUnits) {
        hash = (hash ^ unit) * 0x100000001b3;
      }
      hash = (hash ^ 0x1f) * 0x100000001b3;
    }

    for (final doc in docs) {
      add(doc.ref);
      add('${doc.day}');
      add(doc.body);
      doc.entities.forEach(add);
    }
    return '${docs.length}|$hash';
  }

  sql.Database _build(
    List<RecordRow> records,
    List<SearchDocument> memory,
    String owner,
    int mask,
  ) {
    final db = _open();
    try {
      // Sorting and temporary tables stay in memory, never in a file.
      db.execute(
        'PRAGMA temp_store=MEMORY; ${kSearchSchemaStatements.join('; ')}; '
        '$_entitySchema; $_partsSchema; $kQuestionVocabularySchema',
      );
      final name = db.prepare(
        'INSERT INTO search_entities (ref, entity) VALUES (?, ?)',
      );
      final shown = db.prepare(
        'INSERT INTO search_parts (ref, parts) VALUES (?, ?)',
      );
      final insert = db.prepare(
        'INSERT INTO search_docs (ref, kind, sensitive, owner, day, body, '
        'folded) VALUES (?, ?, ?, ?, ?, ?, ?)',
      );
      try {
        db.execute('BEGIN');
        final docs = [
          for (final record in records)
            if (record.ownerRef == owner) ?buildSearchDocument(record, mask),
          ...memory,
        ];
        for (final doc in docs) {
          insert.executeWith(
            sql.StatementParameters([
              doc.ref,
              doc.kind,
              doc.sensitive,
              doc.owner,
              doc.day,
              doc.body,
              _indexed(doc),
            ]),
          );
          shown.executeWith(
            sql.StatementParameters([doc.ref, _partsJson(doc.parts)]),
          );
          for (final entity in {
            ...doc.entities,
            for (final metric in _measuredIn(doc)) 'metric:$metric',
          }) {
            name.executeWith(sql.StatementParameters([doc.ref, entity]));
          }
        }
        db.execute('COMMIT');
      } finally {
        insert.close();
        name.close();
        shown.close();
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
    _meaning?.deleteContent();
    final db = _db;
    _db = null;
    db?.close();
  }

  /// Throws the vectors and the query vectors away; the text index stays and
  /// a meaning query becomes a search of the words until they are made
  /// again.
  void deleteMeaning() => _meaning?.deleteContent();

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
