// L2-149: the meaning part of the search index. It is built only from the
// documents the text index allows, so an area that is off, another owner, a
// removed record or a wipe never leaves a vector or a hit; its version,
// content and queries can each be thrown away, and the words keep working.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/meaning/meaning_index.dart';
import 'package:lifeos/core/search/meaning/meaning_vectors.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';

const _a = 'acct:a';
const _b = 'acct:b';
const _all = SearchSensitive.all;

/// The local vectors, with a model id that can change and a wait that a test
/// can hold; counts what it was asked to make.
class _Embedder implements MeaningEmbedder {
  String id = 'test-grams-1';
  Completer<void>? hold;
  final List<String> asked = [];

  @override
  String get modelId => id;

  @override
  int get dimensions => kLocalGramDimensions;

  @override
  Future<List<Float32List>> embed(List<String> texts) async {
    asked.addAll(texts);
    final wait = hold;
    if (wait != null) await wait.future;
    return [for (final t in texts) localGramVector(t)];
  }

  @override
  Future<List<Float32List>> embedAll(List<String> texts) => embed(texts);

  @override
  Duration? get longestWait => null;
}

class _Failing extends _Embedder {
  @override
  Future<List<Float32List>> embed(List<String> texts) async {
    final wait = hold;
    if (wait != null) await wait.future;
    throw StateError('no meaning');
  }
}

void main() {
  late AppDatabase db;
  late DatabaseSearchRecordSource source;
  late SearchIndex index;
  late _Embedder embedder;

  Future<void> put(
    String id,
    String kind,
    Map<String, Object?> payload, {
    String owner = _a,
    String day = '2026-12-20',
  }) => db
      .into(db.records)
      .insertOnConflictUpdate(
        RecordsCompanion.insert(
          id: id,
          ownerRef: Value(owner),
          sourceRef: 'new/$id',
          kind: kind,
          kindVersion: 2,
          occurredAt: 0,
          recordedAt: 1,
          localDay: day,
          utcOffsetMinutes: 180,
          source: 'test',
          payload: jsonEncode(payload),
        ),
      );

  Future<List<String>> find(
    String text, {
    String owner = _a,
    int areas = _all,
    bool meaning = true,
    List<String> kinds = const [],
    int? fromDay,
    String? entity,
  }) async => [
    for (final hit in await index.find(
      SearchQuery(
        text: text,
        mode: SearchTextMode.prefix,
        meaning: meaning,
        kinds: kinds,
        fromDay: fromDay,
        entity: entity,
      ),
      owner: owner,
      enabledMask: areas,
    ))
      hit.ref,
  ];

  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    source = DatabaseSearchRecordSource(db);
    embedder = _Embedder();
    index = SearchIndex(source, meaning: embedder);
    await put('run', 'event', {
      'title': 'Sabah koşusu',
      'note': 'Sahilde koştum',
    });
    await put('pressure', 'measurement', {
      'metric': 'tansiyon',
      'unit': 'mmHg',
      'value': 120,
    });
    await put('physics', 'event', {'title': 'Fizik dersi', 'courseId': 'c1'});
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    index.dispose();
    await source.close();
    await db.close();
  });

  MeaningIndex meaning() => index.debugMeaning!;

  test('another form of a word is found only with meaning', () async {
    expect(await find('koştuğum', meaning: false), isEmpty);
    expect(meaning().debugVectorCount, 0, reason: 'no vector without asking');
    expect(await find('koştuğum'), ['run']);
    expect(meaning().debugVectorCount, 3);
    expect(meaning().version?.modelId, 'test-grams-1');
  });

  test('an index without a meaning part ignores the wish', () async {
    final plain = SearchIndex(source);
    addTearDown(plain.dispose);
    expect(plain.hasMeaning, isFalse);
    expect(
      await plain.search(
        const SearchQuery(
          text: 'koştuğum',
          mode: SearchTextMode.prefix,
          meaning: true,
        ),
        owner: _a,
        enabledMask: _all,
      ),
      isEmpty,
    );
  });

  test('an area that is off has no vector and no hit', () async {
    // Health off: the measurement has no document, so no vector either.
    expect(
      await find('tansiyonum', areas: _all & ~SearchSensitive.health),
      isEmpty,
    );
    expect(meaning().debugVectorCount, 1, reason: 'only the course remains');
    expect(embedder.asked.join(' '), isNot(contains('mmHg')));
    // On again: built again from the records.
    expect(await find('tansiyonum'), ['pressure']);
    expect(meaning().debugVectorCount, 3);
  });

  test('another owner is never answered from these vectors', () async {
    await put('other', 'event', {
      'title': 'Akşam koşusu',
      'note': 'koştum',
    }, owner: _b);
    expect(await find('koştuğum'), ['run']);
    expect(await find('koştuğum', owner: _b), ['other']);
    expect(meaning().debugVectorCount, 1, reason: 'only the owner of now');
    expect(await find('koştuğum'), ['run']);
  });

  test('a removed record leaves no vector', () async {
    expect(await find('koştuğum'), ['run']);
    await (db.delete(db.records)..where((r) => r.id.equals('run'))).go();
    expect(await find('koştuğum'), isEmpty);
    expect(meaning().debugVectorCount, 2);
  });

  test('a wipe or a drop throws the vectors and queries away', () async {
    expect(await find('koştuğum'), ['run']);
    expect(meaning().debugQueryCount, 1);
    ScopeService.setCurrentUserId('someone-else');
    expect(meaning().debugVectorCount, 0);
    expect(meaning().debugQueryCount, 0);
    expect(meaning().version, isNull);
    expect(await find('koştuğum'), ['run']);
    final gate = Completer<void>();
    final wipe = BackupLifecycle.wipe(() => gate.future);
    expect(await find('koştuğum'), isEmpty);
    expect(meaning().debugVectorCount, 0);
    gate.complete();
    await wipe;
    expect(await find('koştuğum'), ['run']);
    index.drop();
    expect(meaning().debugVectorCount, 0);
  });

  test('deleting meaning keeps the words working', () async {
    expect(await find('koştuğum'), ['run']);
    index.deleteMeaning();
    expect(meaning().debugVectorCount, 0);
    expect(meaning().debugQueryCount, 0);
    expect(await find('koşusu', meaning: false), ['run']);
    expect(meaning().debugVectorCount, 0);
  });

  test('queries are kept per version, bounded, and deleted alone', () async {
    expect(await find('koştuğum'), ['run']);
    final made = embedder.asked.length;
    expect(await find('koştuğum'), ['run']);
    expect(embedder.asked.length, made, reason: 'the query came from cache');
    meaning().deleteQueries();
    expect(meaning().debugQueryCount, 0);
    expect(meaning().debugVectorCount, 3, reason: 'content stays');
    for (var i = 0; i < kMeaningQueryCacheSize + 5; i++) {
      await find('koşu$i');
    }
    expect(meaning().debugQueryCount, kMeaningQueryCacheSize);
  });

  test('a new model version makes every vector again', () async {
    expect(await find('koştuğum'), ['run']);
    embedder.asked.clear();
    embedder.id = 'test-grams-2';
    expect(await find('koştuğum'), ['run']);
    expect(meaning().version?.modelId, 'test-grams-2');
    // Three documents and the query, all made again.
    expect(embedder.asked.length, 4);
  });

  test('kinds, days and entity bind the records close in meaning', () async {
    await put('run-old', 'event', {
      'title': 'Eski koşu',
      'note': 'koştum',
    }, day: '2026-01-02');
    expect(await find('koştuğum'), unorderedEquals(['run', 'run-old']));
    expect(await find('koştuğum', fromDay: 20261201), ['run']);
    expect(await find('koştuğum', kinds: ['measurement']), isEmpty);
    expect(await find('koştuğum', entity: 'course:c1'), isEmpty);
  });

  test(
    'a drop while the vectors are made gives nothing and keeps none',
    () async {
      embedder.hold = Completer<void>();
      final pending = find('sabah koşusu');
      await pumpEventQueue();
      index.drop();
      embedder.hold!.complete();
      expect(await pending, isEmpty);
      expect(meaning().debugVectorCount, 0);
    },
  );

  test('an account change while the query is made gives nothing', () async {
    expect(await find('koştuğum'), ['run']);
    embedder.hold = Completer<void>();
    final pending = find('sahilde koşusu');
    await pumpEventQueue();
    ScopeService.setCurrentUserId('someone-else');
    embedder.hold!.complete();
    expect(await pending, isEmpty);
    expect(meaning().debugVectorCount, 0);
  });

  test('deleting meaning while vectors are made keeps the words', () async {
    embedder.hold = Completer<void>();
    final pending = find('koşusu');
    await pumpEventQueue();
    index.deleteMeaning();
    embedder.hold!.complete();
    expect(await pending, ['run']);
    expect(meaning().debugVectorCount, 0, reason: 'not put back');
  });

  test('a new version while the query is made gives the words', () async {
    expect(await find('koşusu'), ['run']);
    embedder.hold = Completer<void>();
    final pending = find('sabah koşusu');
    await pumpEventQueue();
    embedder.id = 'test-grams-2';
    embedder.hold!.complete();
    expect(await pending, ['run']);
  });

  test('a failing meaning part leaves the words and the index', () async {
    final failing = SearchIndex(source, meaning: _Failing());
    addTearDown(failing.dispose);
    final hits = await failing.find(
      const SearchQuery(
        text: 'koşusu',
        mode: SearchTextMode.prefix,
        meaning: true,
      ),
      owner: _a,
      enabledMask: _all,
    );
    expect([for (final h in hits) h.ref], ['run']);
    expect(failing.debugDocumentCount, 3, reason: 'not dropped');
  });

  test('a failure after an account change gives nothing', () async {
    final failing = _Failing()..hold = Completer<void>();
    final other = SearchIndex(source, meaning: failing);
    addTearDown(other.dispose);
    final pending = other.find(
      const SearchQuery(
        text: 'koşusu',
        mode: SearchTextMode.prefix,
        meaning: true,
      ),
      owner: _a,
      enabledMask: _all,
    );
    await pumpEventQueue();
    ScopeService.setCurrentUserId('someone-else');
    failing.hold!.complete();
    expect(await pending, isEmpty);
  });

  test('a model changed while vectors are made keeps none of them', () async {
    embedder.hold = Completer<void>();
    final pending = find('sabah koşusu');
    await pumpEventQueue();
    embedder.id = 'test-grams-2';
    embedder.hold!.complete();
    expect(await pending, ['run']);
    expect(meaning().debugVectorCount, 0);
  });

  test('areas and the last day bind the records close in meaning', () async {
    await put('run-late', 'event', {
      'title': 'Geç koşu',
      'note': 'koştum',
    }, day: '2026-12-22');
    expect(await find('koştuğum'), unorderedEquals(['run', 'run-late']));
    final late = await index.find(
      const SearchQuery(
        text: 'koştuğum',
        mode: SearchTextMode.prefix,
        meaning: true,
        toDay: 20261221,
      ),
      owner: _a,
      enabledMask: _all,
    );
    expect([for (final h in late) h.ref], ['run']);
    await put('shoes', 'movement', {
      'amountMinor': 90000,
      'currency': 'TRY',
      'direction': 'out',
      'category': 'Koşu',
      'note': 'koştum',
    });
    expect(await find('koştuğum'), contains('shoes'));
    final money = await index.find(
      const SearchQuery(
        text: 'koştuğum',
        mode: SearchTextMode.prefix,
        meaning: true,
        areas: SearchSensitive.finance,
      ),
      owner: _a,
      enabledMask: _all,
    );
    // Only a record whose structure is of money; free text names no area.
    expect([for (final h in money) h.ref], ['shoes']);
  });

  test('a hit of the words never gives way to one of meaning', () async {
    await put('run-two', 'event', {'title': 'Koşusu uzun', 'note': 'koştum'});
    Future<List<SearchHit>> first(int limit) => index.find(
      SearchQuery(
        text: 'koşusu',
        mode: SearchTextMode.prefix,
        meaning: true,
        limit: limit,
      ),
      owner: _a,
      enabledMask: _all,
    );
    final one = await first(1);
    expect(one.single.byMeaning, isFalse);
    final words = await index.find(
      const SearchQuery(text: 'koşusu', mode: SearchTextMode.prefix),
      owner: _a,
      enabledMask: _all,
    );
    final both = await first(10);
    expect(
      [for (final h in both.take(words.length)) h.ref],
      [for (final h in words) h.ref],
    );
    expect(both.where((h) => h.byMeaning), isEmpty);
    final close = await index.find(
      const SearchQuery(
        text: 'koştuğum',
        mode: SearchTextMode.prefix,
        meaning: true,
      ),
      owner: _a,
      enabledMask: _all,
    );
    expect(close, isNotEmpty);
    expect(close.every((h) => h.byMeaning), isTrue);
  });

  test('the record search asks for meaning only when told to', () async {
    final now = DateTime(2026, 12, 24);
    expect(
      await searchRecords(
        index,
        raw: 'koştuğum',
        now: now,
        owner: _a,
        enabledMask: _all,
      ),
      isEmpty,
    );
    final hits = await searchRecords(
      index,
      raw: 'koştuğum',
      now: now,
      owner: _a,
      enabledMask: _all,
      meaning: true,
    );
    expect([for (final h in hits) h.ref], ['run']);
    expect(hits.single.body, contains('Sabah'));
  });

  test('local vectors: same stem close, empty text zero', () {
    final a = localGramVector('koşu');
    final b = localGramVector('koştum');
    final c = localGramVector('tansiyon');
    expect(meaningCloseness(a, b), greaterThan(meaningCloseness(a, c)));
    expect(localGramVector('ne zaman').every((x) => x == 0), isTrue);
    expect(meaningCloseness(a, Float32List(3)), 0);
  });
}
