import 'package:lifeos/core/search/search_fold.dart';

/// Query planner and index schema, the Dart side of
/// `rust/crate/src/search/planner.rs` and `schema.rs`. Same SQL, same
/// parameters, same errors: both pass `test/fixtures/search/vectors.json`, and
/// a test compares [kSearchSchemaStatements] with the Rust strings.
///
/// The person's text never enters the SQL string: the MATCH expression is
/// built from folded tokens, each in double quotes, and bound as a parameter.

/// `search_docs.sensitive` bits; a document may carry several.
abstract final class SearchSensitive {
  static const health = 1;
  static const finance = 2;
  static const relationships = 4;
  static const all = health | finance | relationships;
}

const int kSearchMaxQueryChars = 1024;
const int kSearchMaxTokens = 16;
const int kSearchMaxKinds = 32;
const int kSearchDefaultLimit = 50;
const int kSearchMaxLimit = 10000;

enum SearchTextMode { free, phrase, prefix }

/// Stable codes, equal to the `error` strings of the shared vectors.
enum SearchPlanError {
  emptyQuery('empty_query'),
  queryTooLong('query_too_long'),
  tooManyKinds('too_many_kinds'),
  emptyKind('empty_kind'),
  unknownSensitiveBit('unknown_sensitive_bit'),
  emptyOwner('empty_owner'),
  invalidRange('invalid_range');

  const SearchPlanError(this.code);
  final String code;
}

final class SearchPlanException implements Exception {
  const SearchPlanException(this.error);
  final SearchPlanError error;

  @override
  String toString() => 'SearchPlanException(${error.code})';
}

class SearchIntent {
  const SearchIntent({
    this.text = '',
    this.mode = SearchTextMode.free,
    this.kinds = const [],
    required this.excludeSensitive,
    this.owner,
    this.fromDay,
    this.toDay,
    this.limit = 0,
  });

  final String text;
  final SearchTextMode mode;
  final List<String> kinds;

  /// Bits of [SearchSensitive] that must not come out; 0 = none.
  final int excludeSensitive;

  /// `null`: only documents without an owner; otherwise those and the
  /// owner's own.
  final String? owner;

  /// Inclusive bounds, `YYYYMMDD`.
  final int? fromDay;
  final int? toDay;

  /// 0 = [kSearchDefaultLimit]; cut at [kSearchMaxLimit].
  final int limit;
}

/// One bound parameter: exactly one of the two is set.
class SearchParam {
  const SearchParam.text(String this.text) : number = null;
  const SearchParam.number(int this.number) : text = null;

  final String? text;
  final int? number;

  Object get value => text ?? number!;
}

class SearchPlan {
  const SearchPlan(this.sql, this.params);
  final String sql;
  final List<SearchParam> params;
}

String _quoted(String t) => '"${t.replaceAll('"', '""')}"';

String _matchExpression(List<String> tokens, SearchTextMode mode) =>
    switch (mode) {
      SearchTextMode.free => tokens.map(_quoted).join(' '),
      SearchTextMode.prefix => tokens.map((t) => '${_quoted(t)}*').join(' '),
      SearchTextMode.phrase => _quoted(tokens.join(' ')),
    };

/// Parameterised SQL for [intent]; throws [SearchPlanException].
SearchPlan planSearch(SearchIntent intent) {
  SearchPlanException fail(SearchPlanError e) => SearchPlanException(e);
  if (intent.text.runes.length > kSearchMaxQueryChars) {
    throw fail(SearchPlanError.queryTooLong);
  }
  if (intent.kinds.length > kSearchMaxKinds) {
    throw fail(SearchPlanError.tooManyKinds);
  }
  if (intent.kinds.any((k) => k.isEmpty)) throw fail(SearchPlanError.emptyKind);
  if (intent.excludeSensitive < 0 ||
      intent.excludeSensitive & ~SearchSensitive.all != 0) {
    throw fail(SearchPlanError.unknownSensitiveBit);
  }
  if (intent.owner == '') throw fail(SearchPlanError.emptyOwner);
  final from = intent.fromDay, to = intent.toDay;
  if (from != null && to != null && from > to) {
    throw fail(SearchPlanError.invalidRange);
  }
  final tokens = searchTokens(intent.text).take(kSearchMaxTokens).toList();
  final hasFilter = intent.kinds.isNotEmpty || from != null || to != null;
  if (tokens.isEmpty && !hasFilter) throw fail(SearchPlanError.emptyQuery);

  final params = <SearchParam>[];
  final sql = StringBuffer();
  final String order;
  if (tokens.isEmpty) {
    sql.write('SELECT d.ref FROM search_docs d WHERE 1 = 1');
    order = ' ORDER BY d.day DESC, d.id DESC';
  } else {
    params.add(SearchParam.text(_matchExpression(tokens, intent.mode)));
    sql.write(
      'SELECT d.ref FROM search_fts JOIN search_docs d ON d.id = '
      'search_fts.rowid WHERE search_fts MATCH ?1',
    );
    order = ' ORDER BY search_fts.rank, d.id';
  }
  final owner = intent.owner;
  if (owner == null) {
    sql.write(' AND d.owner IS NULL');
  } else {
    params.add(SearchParam.text(owner));
    sql.write(' AND (d.owner IS NULL OR d.owner = ?${params.length})');
  }
  if (intent.excludeSensitive != 0) {
    params.add(SearchParam.number(intent.excludeSensitive));
    sql.write(' AND (d.sensitive & ?${params.length}) = 0');
  }
  if (intent.kinds.isNotEmpty) {
    final holders = <String>[];
    for (final k in intent.kinds) {
      params.add(SearchParam.text(k));
      holders.add('?${params.length}');
    }
    sql.write(' AND d.kind IN (${holders.join(', ')})');
  }
  if (from != null) {
    params.add(SearchParam.number(from));
    sql.write(' AND d.day >= ?${params.length}');
  }
  if (to != null) {
    params.add(SearchParam.number(to));
    sql.write(' AND d.day <= ?${params.length}');
  }
  sql.write(order);
  final limit = intent.limit <= 0
      ? kSearchDefaultLimit
      : (intent.limit > kSearchMaxLimit ? kSearchMaxLimit : intent.limit);
  params.add(SearchParam.number(limit));
  sql.write(' LIMIT ?${params.length}');
  return SearchPlan(sql.toString(), params);
}

/// Statements of the index schema, run one by one, in this order.
const List<String> kSearchSchemaStatements = [
  'CREATE TABLE IF NOT EXISTS search_docs (id INTEGER PRIMARY KEY, '
      'ref TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, '
      'sensitive INTEGER NOT NULL DEFAULT 0, owner TEXT, '
      'day INTEGER NOT NULL, body TEXT NOT NULL, folded TEXT NOT NULL)',
  'CREATE INDEX IF NOT EXISTS search_docs_kind_day ON search_docs(kind, day)',
  'CREATE INDEX IF NOT EXISTS search_docs_day ON search_docs(day)',
  'CREATE VIRTUAL TABLE IF NOT EXISTS search_fts USING fts5(folded, '
      "content='search_docs', content_rowid='id', "
      "tokenize='unicode61 remove_diacritics 2', prefix='2 3 4')",
  'CREATE TRIGGER IF NOT EXISTS search_docs_ai AFTER INSERT ON search_docs '
      'BEGIN INSERT INTO search_fts(rowid, folded) VALUES '
      '(new.id, new.folded); END',
  'CREATE TRIGGER IF NOT EXISTS search_docs_ad AFTER DELETE ON search_docs '
      "BEGIN INSERT INTO search_fts(search_fts, rowid, folded) VALUES "
      "('delete', old.id, old.folded); END",
  'CREATE TRIGGER IF NOT EXISTS search_docs_au AFTER UPDATE ON search_docs '
      "BEGIN INSERT INTO search_fts(search_fts, rowid, folded) VALUES "
      "('delete', old.id, old.folded); "
      'INSERT INTO search_fts(rowid, folded) VALUES (new.id, new.folded); END',
];
