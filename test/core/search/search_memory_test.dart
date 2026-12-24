// L2-093: the search finds the kept memory facts, read from the memory's own
// store (read only). A forgotten, corrected or not yet kept fact is never
// found, nor one of another owner, nor one while an area is off.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/search/memory_search_source.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';

class _Box extends Fake implements Box<Map> {
  final data = <String, Map>{};
  int writes = 0;
  @override
  bool get isOpen => true;
  @override
  Iterable<dynamic> get keys => data.keys.toList();
  @override
  Iterable<Map> get values => data.values;
  @override
  bool containsKey(dynamic key) => data.containsKey(key);
  @override
  Map? get(dynamic key, {Map? defaultValue}) => data[key] ?? defaultValue;
  @override
  Future<void> delete(dynamic key) async {
    writes++;
    data.remove(key);
  }

  @override
  Future<void> put(dynamic key, Map value) async {
    writes++;
    data[key as String] = value;
  }

  @override
  Future<void> flush() async {}
}

const _all = SearchSensitive.all;

void main() {
  late AppDatabase db;
  late _Box box;
  late String scope;
  late MemoryFactsService memory;
  late SearchIndex index;

  Future<List<String>> find(
    String text, {
    String owner = 'acct:a',
    int areas = _all,
  }) => index.search(
    SearchQuery(text: text),
    owner: owner,
    enabledMask: areas,
  );

  void expectNoWord(String word) {
    for (final body in index.debugBodies()) {
      expect(searchFold(body), isNot(contains(searchFold(word))));
    }
  }

  setUp(() {
    BackupLifecycle.debugResetForTesting();
    MemoryFactsService.resetQueueForTest();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    box = _Box();
    scope = 'a';
    memory = MemoryFactsService.forTesting(
      () => box,
      scope: () => scope,
      legacyOwner: (_) => null,
    );
    index = SearchIndex(
      DatabaseSearchRecordSource(db),
      memory: MemoryFactsSearchSource(() => memory, scope: () => scope),
    );
  });

  tearDown(() async {
    index.dispose();
    await db.close();
  });

  test('a kept fact is found and opens as itself', () async {
    final fact = await memory.add(content: 'Işıl çayı şekersiz içer');
    final ref = '$kMemoryRefPrefix${fact.id}';
    expect(await find('ışıl'), [ref]);
    expect(await find('ISIL'), [ref]);
    final opened = await index.open(ref, owner: 'acct:a', enabledMask: _all);
    expect(opened?.kind, kKindMemory);
    expect(opened?.body, 'Işıl çayı şekersiz içer');
  });

  test('the search reads the store and writes nothing to it', () async {
    final fact = await memory.add(content: 'Pazar sabahı yüzer');
    final before = Map.of(box.data);
    final writes = box.writes;
    expect(await find('yüzer'), ['$kMemoryRefPrefix${fact.id}']);
    expect(box.writes, writes);
    expect(box.data, before);
    // No record is made for it either.
    expect(await db.select(db.records).get(), isEmpty);
  });

  test('a forgotten fact is never found and leaves the index', () async {
    final fact = await memory.add(content: 'Zeytin sevmez');
    expect(await find('zeytin'), hasLength(1));
    expect(await memory.delete(fact.id), isTrue);
    expect(await find('zeytin'), isEmpty);
    expectNoWord('zeytin');
  });

  test('after "reset all" nothing of the memory is found', () async {
    await memory.add(content: 'Zeytin sevmez');
    await memory.add(content: 'Kahveyi sütlü içer');
    expect(await find('zeytin'), hasLength(1));
    expect(await memory.resetAll(), 2);
    expect(await find('zeytin'), isEmpty);
    expect(await find('kahveyi'), isEmpty);
    expect(index.debugDocumentCount, 0);
  });

  test('a corrected fact is found only by its new words', () async {
    final fact = await memory.add(content: 'Ankara da oturur');
    expect(await find('ankara'), hasLength(1));
    expect(await memory.edit(fact.id, 'İzmir de oturur'), isTrue);
    expect(await find('ankara'), isEmpty);
    expectNoWord('ankara');
    expect(await find('izmir'), ['$kMemoryRefPrefix${fact.id}']);
  });

  test('an offered fact is found only once it is kept', () async {
    const offered = MemoryFact(
      id: 'rel1',
      content: 'Yürüdüğü günler erken uyur',
      addedAt: '2026-12-20T10:00:00Z',
      derivedKey: 'walk>sleep',
      pending: true,
    );
    await memory.syncDerived([offered]);
    expect(await find('yürüdüğü'), isEmpty);
    expectNoWord('yürüdüğü');
    expect(await memory.approveDerived('rel1'), isTrue);
    expect(await find('yürüdüğü'), ['${kMemoryRefPrefix}rel1']);
  });

  test('a fact the numbers no longer carry is not found', () async {
    const kept = MemoryFact(
      id: 'rel2',
      content: 'Kahve içtiği günler geç uyur',
      addedAt: '2026-12-20T10:00:00Z',
      derivedKey: 'coffee>sleep',
    );
    await memory.syncDerived([kept]);
    expect(await memory.approveDerived('rel2'), isTrue);
    expect(await find('kahve'), hasLength(1));
    // Not offered any more: the kept one stays, marked, and is not used.
    await memory.syncDerived(const []);
    expect(memory.all().single.unsupported, isTrue);
    expect(await find('kahve'), isEmpty);
  });

  test('a relation derived from a sensitive area is left out', () async {
    const derived = MemoryFact(
      id: 'rel3',
      content: 'Nabzı yüksek günler az uyur',
      addedAt: '2026-12-20T10:00:00Z',
      derivedKey: 'pulse>sleep',
      sensitive: 'health',
    );
    await memory.syncDerived([derived]);
    expect(await memory.approveDerived('rel3'), isTrue);
    expect(memory.all().single.inUse, isTrue);
    expect(await find('nabzı'), isEmpty);
  });

  test('another owner never finds the fact', () async {
    await memory.add(content: 'Bisikletle işe gider');
    expect(await find('bisikletle'), hasLength(1));
    // The search asks for B while A is signed in.
    expect(await find('bisikletle', owner: 'acct:b'), isEmpty);
    // B signs in: A's fact is not B's.
    scope = 'b';
    expect(await find('bisikletle', owner: 'acct:b'), isEmpty);
    expectNoWord('bisikletle');
    // The guest neither.
    scope = 'guest';
    expect(await find('bisikletle', owner: 'guest'), isEmpty);
    scope = 'a';
    expect(await find('bisikletle'), hasLength(1));
  });

  test('every area must be on: a fact is free text', () async {
    final fact = await memory.add(
      content: 'Şeker hastalığı için ilaç alır',
      category: 'health',
    );
    for (final off in [
      SearchSensitive.health,
      SearchSensitive.finance,
      SearchSensitive.relationships,
    ]) {
      expect(await find('şeker', areas: _all & ~off), isEmpty);
      expectNoWord('şeker');
    }
    expect(await find('şeker'), ['$kMemoryRefPrefix${fact.id}']);
    expect(
      await index.open(
        '$kMemoryRefPrefix${fact.id}',
        owner: 'acct:a',
        enabledMask: _all & ~SearchSensitive.health,
      ),
      isNull,
    );
  });

  test('the memory filter and an area filter find the fact', () async {
    final health = await memory.add(content: 'Sabah koşar', category: 'health');
    final plain = await memory.add(content: 'Sabah kitap okur');
    final hits = await searchRecords(
      index,
      raw: 'sabah',
      now: DateTime(2026, 12, 24),
      owner: 'acct:a',
      enabledMask: _all,
      filters: const RecordSearchFilters(kinds: [kKindMemory]),
    );
    expect(hits.map((h) => h.ref).toSet(), {
      '$kMemoryRefPrefix${health.id}',
      '$kMemoryRefPrefix${plain.id}',
    });
    final inHealth = await searchRecords(
      index,
      raw: 'sabah',
      now: DateTime(2026, 12, 24),
      owner: 'acct:a',
      enabledMask: _all,
      filters: const RecordSearchFilters(areas: SearchSensitive.health),
    );
    expect(inHealth.map((h) => h.ref), ['$kMemoryRefPrefix${health.id}']);
  });

  test('a closed store gives nothing, not an error', () async {
    final closed = SearchIndex(
      DatabaseSearchRecordSource(db),
      memory: MemoryFactsSearchSource(
        () => MemoryFactsService.forTesting(() => null, scope: () => 'a'),
        scope: () => 'a',
      ),
    );
    addTearDown(closed.dispose);
    expect(
      await closed.search(
        const SearchQuery(text: 'sabah'),
        owner: 'acct:a',
        enabledMask: _all,
      ),
      isEmpty,
    );
  });

  test(
    'a day filter keeps or leaves out a fact by the day it was kept',
    () async {
      {
        final fact = await memory.add(content: 'Pilav sever');
        final now = DateTime.now();
        // The day the fact was kept, not of now (midnight in between).
        final kept = DateTime.parse(fact.addedAt).toLocal();
        final today = kept.year * 10000 + kept.month * 100 + kept.day;
        Future<List<String>> within(int from, int to) async => [
          for (final hit in await searchRecords(
            index,
            raw: 'pilav',
            now: now,
            owner: 'acct:a',
            enabledMask: _all,
            filters: RecordSearchFilters(fromDay: from, toDay: to),
          ))
            hit.ref,
        ];
        expect(await within(today, today), ['$kMemoryRefPrefix${fact.id}']);
        expect(await within(today + 1, 99991231), isEmpty);
        expect(await within(19000101, today - 1), isEmpty);
      }
    },
  );

  test('records and facts are found by one query; records as before', () async {
    await db
        .into(db.records)
        .insert(
          RecordsCompanion.insert(
            id: 'walk',
            ownerRef: const Value('acct:a'),
            sourceRef: 'new/walk',
            kind: 'event',
            kindVersion: 2,
            occurredAt: 0,
            recordedAt: 1,
            localDay: '2026-12-20',
            utcOffsetMinutes: 180,
            source: 'test',
            payload: jsonEncode({'title': 'Deniz kenarı yürüyüş'}),
          ),
        );
    final fact = await memory.add(content: 'Deniz kenarını sever');
    expect((await find('deniz')).toSet(), {
      'walk',
      '$kMemoryRefPrefix${fact.id}',
    });
    final opened = await index.open('walk', owner: 'acct:a', enabledMask: _all);
    expect(opened?.kind, 'event');
  });

  test('a row moved to its owner while its old row stays is one hit', () async {
    final raw = const MemoryFact(
      id: 'old1',
      content: 'Erken kalkar',
      addedAt: '2026-12-20T10:00:00',
    ).toMap();
    box.data['old1'] = raw;
    box.data['a::old1'] = Map.of(raw);
    final legacy = MemoryFactsService.forTesting(
      () => box,
      scope: () => scope,
      legacyOwner: (s) => s == 'a' ? 'a' : null,
    );
    final both = SearchIndex(
      DatabaseSearchRecordSource(db),
      memory: MemoryFactsSearchSource(() => legacy, scope: () => scope),
    );
    addTearDown(both.dispose);
    Future<List<String>> look(String owner) => both.search(
      const SearchQuery(text: 'erken'),
      owner: owner,
      enabledMask: _all,
    );
    expect(await look('acct:a'), ['${kMemoryRefPrefix}old1']);
    // The old row without an owner is not another account's.
    box.data.remove('a::old1');
    scope = 'b';
    expect(await look('acct:b'), isEmpty);
    scope = 'a';
    expect(await look('acct:a'), ['${kMemoryRefPrefix}old1']);
  });

  test('a broken memory row hides the memory, not the records', () async {
    await db
        .into(db.records)
        .insert(
          RecordsCompanion.insert(
            id: 'walk',
            ownerRef: const Value('acct:a'),
            sourceRef: 'new/walk',
            kind: 'event',
            kindVersion: 2,
            occurredAt: 0,
            recordedAt: 1,
            localDay: '2026-12-20',
            utcOffsetMinutes: 180,
            source: 'test',
            payload: jsonEncode({'title': 'Deniz kenarı yürüyüş'}),
          ),
        );
    await memory.add(content: 'Deniz kenarını sever');
    expect(await find('deniz'), hasLength(2));
    box.data['a::bad'] = {'id': 'bad', 'content': 7, 'addedAt': 1};
    expect(await find('deniz'), ['walk']);
    expectNoWord('kenarını');
  });

  group('document of a fact', () {
    const kept = MemoryFact(
      id: 'f1',
      content: 'Sabah koşar',
      addedAt: '2026-12-20T10:00:00',
    );

    test('a kept fact with every area on', () {
      final doc = buildMemoryDocument(kept, 'acct:a', _all)!;
      expect(doc.ref, '${kMemoryRefPrefix}f1');
      expect(doc.kind, kKindMemory);
      expect(doc.sensitive, _all);
      expect(doc.day, 20261220);
    });

    test('nothing for what may not come out', () {
      for (final fact in [
        kept.copyWith(deleted: true),
        kept.copyWith(pending: true),
        kept.copyWith(unsupported: true),
        kept.copyWith(evicted: true),
        kept.copyWith(content: '  '),
        kept.toRejectionMarker(),
        const MemoryFact(id: 'f2', content: 'x', addedAt: 'not a date'),
      ]) {
        expect(buildMemoryDocument(fact, 'acct:a', _all), isNull);
      }
      expect(buildMemoryDocument(kept, '', _all), isNull);
      expect(buildMemoryDocument(kept, 'acct:a', 0), isNull);
    });
  });
}
