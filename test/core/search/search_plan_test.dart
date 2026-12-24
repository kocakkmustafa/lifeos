// L2-092: the Dart planner and folding pass the vectors Rust passes, and the
// index schema is the same text as in Rust.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_plan.dart';

Map<String, Object?> _vectors() =>
    jsonDecode(File('test/fixtures/search/vectors.json').readAsStringSync())
        as Map<String, Object?>;

List<Map<String, Object?>> _list(Map<String, Object?> v, String key) =>
    (v[key]! as List).cast<Map<String, Object?>>();

SearchIntent _intent(Map<String, Object?> j) => SearchIntent(
  text: j['text']! as String,
  mode: SearchTextMode.values.byName(j['mode']! as String),
  kinds: (j['kinds']! as List).cast<String>(),
  excludeSensitive: j['excludeSensitive']! as int,
  owner: j['owner'] as String?,
  fromDay: j['fromDay'] as int?,
  toDay: j['toDay'] as int?,
  limit: j['limit']! as int,
);

Object? _param(Map<String, Object?> p) => p['text'] ?? p['int'];

Matcher _throwsCode(String code) => throwsA(
  isA<SearchPlanException>().having((e) => e.error.code, 'code', code),
);

/// The string literals of `schema_statements()` in Rust, joined as Rust
/// joins a `\` line continuation (the newline and the next line's leading
/// spaces fall away).
List<String> _rustSchema() {
  final src = File('rust/crate/src/search/schema.rs').readAsStringSync();
  final body = src.substring(
    src.indexOf('pub fn schema_statements'),
    src.indexOf('pub const REBUILD_SQL'),
  );
  return [
    for (final m in RegExp(
      r'"((?:[^"\\]|\\.)*)"',
      dotAll: true,
    ).allMatches(body))
      m.group(1)!.replaceAll(RegExp(r'\\\n\s*'), ''),
  ];
}

void main() {
  final v = _vectors();

  test('constants are those of the vectors', () {
    expect(kSearchFoldVersion, v['foldVersion']);
    expect(v['sensitiveBits'], {
      'health': SearchSensitive.health,
      'finance': SearchSensitive.finance,
      'relationships': SearchSensitive.relationships,
    });
  });

  test('folding', () {
    for (final c in _list(v, 'fold')) {
      final input = c['in']! as String;
      expect(searchFold(input), c['out'], reason: input);
    }
  });

  test('Turkish i forms fold to one letter: Işıkgöl is found with ışıkgöl', () {
    for (final s in [
      'Işıkgöl',
      'ışıkgöl',
      'IŞIKGÖL',
      'isikgol',
      'İşikgöl',
      'ISIKGOL',
    ]) {
      expect(searchFold(s), 'isikgol', reason: s);
    }
  });

  test('tokens', () {
    for (final c in _list(v, 'tokens')) {
      final input = c['in']! as String;
      expect(searchTokens(input), c['out'], reason: input);
    }
  });

  test('vowel signs, harakat and alphabetic symbols stay inside a token, as '
      'in Rust (is_alphanumeric)', () {
    expect(searchTokens('हिंदी'), ['हिंदी']);
    expect(searchTokens('كَتَبَ'), ['كَتَبَ']);
    expect(searchTokens('กัน'), ['กัน']);
    expect(searchTokens('Ⓐb'), ['ⓐb']);
    expect(searchTokens('a-b'), ['a', 'b']);
  });

  test('plans', () {
    for (final c in _list(v, 'plans')) {
      final plan = planSearch(_intent(c['intent']! as Map<String, Object?>));
      expect(plan.sql, c['sql']);
      expect(
        plan.params.map((p) => p.value).toList(),
        (c['params']! as List).cast<Map<String, Object?>>().map(_param),
      );
    }
  });

  test('errors', () {
    for (final c in _list(v, 'errors')) {
      expect(
        () => planSearch(_intent(c['intent']! as Map<String, Object?>)),
        _throwsCode(c['error']! as String),
      );
    }
    expect(
      () => planSearch(SearchIntent(text: 'a' * 1025, excludeSensitive: 0)),
      _throwsCode('query_too_long'),
    );
    expect(
      planSearch(SearchIntent(text: 'a' * 1024, excludeSensitive: 0)).sql,
      isNotEmpty,
    );
    expect(
      () => planSearch(
        SearchIntent(
          text: 'a',
          kinds: List.filled(33, 'k'),
          excludeSensitive: 0,
        ),
      ),
      _throwsCode('too_many_kinds'),
    );
    expect(
      () => planSearch(const SearchIntent(text: 'a', excludeSensitive: -1)),
      _throwsCode('unknown_sensitive_bit'),
    );
    expect(_list(v, 'generatedErrors').map((e) => e['error']), [
      'query_too_long',
      'too_many_kinds',
    ]);
  });

  test('the schema is the Rust schema, statement by statement', () {
    final rust = _rustSchema();
    expect(rust, hasLength(7));
    expect(kSearchSchemaStatements, rust);
  });
}
