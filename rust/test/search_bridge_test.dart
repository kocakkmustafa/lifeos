// LIFE-103 B1: arama köprüsü, Dart↔Rust ortak vektörleri.
// Vektör dosyası: ../test/fixtures/search/vectors.json (Rust tarafı aynı dosyayı
// `cargo test` ile okur). Bu test `rust/` içinden `dart test` ile koşar.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show ExternalLibrary;
import 'package:lifeos_rust/lifeos_rust.dart';
import 'package:test/test.dart';

Map<String, Object?> _vectors() =>
    jsonDecode(File('../test/fixtures/search/vectors.json').readAsStringSync())
        as Map<String, Object?>;

List<Map<String, Object?>> _list(Map<String, Object?> v, String key) =>
    (v[key]! as List).cast<Map<String, Object?>>();

SearchTextMode _mode(String m) => switch (m) {
  'free' => SearchTextMode.free,
  'phrase' => SearchTextMode.phrase,
  'prefix' => SearchTextMode.prefix,
  _ => throw ArgumentError.value(m, 'mode'),
};

SearchIntentDto _intent(Map<String, Object?> j) => SearchIntentDto(
  text: j['text']! as String,
  mode: _mode(j['mode']! as String),
  kinds: (j['kinds']! as List).cast<String>(),
  excludeSensitive: j['excludeSensitive']! as int,
  owner: j['owner'] as String?,
  fromDay: j['fromDay'] as int?,
  toDay: j['toDay'] as int?,
  limit: j['limit']! as int,
);

SearchIntentDto _base({String text = 'a', List<String> kinds = const []}) =>
    SearchIntentDto(
      text: text,
      mode: SearchTextMode.free,
      kinds: kinds,
      excludeSensitive: 0,
      limit: 0,
    );

Matcher _throwsCode(String code) =>
    throwsA(predicate((Object e) => e.toString().contains(code), code));

void main() {
  setUpAll(
    () async => RustLib.init(
      externalLibrary: ExternalLibrary.open(
        '.dart_tool/lib/liblifeos_rust.dylib',
      ),
    ),
  );
  tearDownAll(RustLib.dispose);

  final v = _vectors();

  test('sabitler vektörle aynı', () {
    expect(searchFoldVersion(), v['foldVersion']);
    final bits = v['sensitiveBits']! as Map<String, Object?>;
    final got = searchSensitiveBits();
    expect(got.health, bits['health']);
    expect(got.finance, bits['finance']);
    expect(got.relationships, bits['relationships']);
  });

  test('katlama vektörleri', () {
    final cases = _list(v, 'fold');
    expect(cases, hasLength(13));
    for (final c in cases) {
      expect(
        searchFold(input: c['in']! as String),
        c['out'],
        reason: '${c['in']}',
      );
    }
  });

  test('jeton vektörleri', () {
    final cases = _list(v, 'tokens');
    expect(cases, hasLength(6));
    for (final c in cases) {
      expect(
        searchTokens(input: c['in']! as String),
        (c['out']! as List).cast<String>(),
        reason: '${c['in']}',
      );
    }
  });

  test('plan vektörleri (SQL + parametreler)', () {
    final cases = _list(v, 'plans');
    expect(cases, hasLength(5));
    for (final c in cases) {
      final plan = searchPlan(
        intent: _intent(c['intent']! as Map<String, Object?>),
      );
      expect(plan.sql, c['sql']);
      final want = (c['params']! as List).cast<Map<String, Object?>>();
      expect(plan.params, hasLength(want.length));
      for (var i = 0; i < want.length; i++) {
        expect(
          plan.params[i].text,
          want[i]['text'],
          reason: '${c['intent']} #$i',
        );
        expect(
          plan.params[i].number,
          want[i]['int'],
          reason: '${c['intent']} #$i',
        );
      }
    }
  });

  test('hata vektörleri istisna olur, kod korunur', () {
    final cases = _list(v, 'errors');
    expect(cases, hasLength(7));
    for (final c in cases) {
      expect(
        () => searchPlan(intent: _intent(c['intent']! as Map<String, Object?>)),
        _throwsCode(c['error']! as String),
        reason: '${c['intent']}',
      );
    }
  });

  test('üretilmiş hata vektörleri (sınırlar)', () {
    expect(
      () => searchPlan(intent: _base(text: 'a' * 1025)),
      _throwsCode('query_too_long'),
    );
    expect(searchPlan(intent: _base(text: 'a' * 1024)).sql, contains('MATCH'));
    expect(
      () => searchPlan(intent: _base(kinds: List.filled(33, 'k'))),
      _throwsCode('too_many_kinds'),
    );
    expect(
      searchPlan(intent: _base(kinds: List.filled(32, 'k'))).sql,
      contains('d.kind IN'),
    );
  });

  test('şema dizgeleri ve yeniden kurma', () {
    final stmts = searchSchemaStatements();
    expect(stmts, hasLength(7));
    expect(stmts.first, contains('ref TEXT NOT NULL UNIQUE'));
    expect(stmts.first, contains('sensitive INTEGER NOT NULL DEFAULT 0'));
    expect(searchRebuildSql(), contains("'rebuild'"));
  });
}
