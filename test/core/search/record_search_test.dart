// L2-093: one query over the five areas and the memory. Turkish folding
// (`Işıl` with `ışıl`, i/İ/ı/I), dates in words, an entity, a filter; a hit
// names the real record it opens. An area that is off gives nothing, also
// not through a filter or an entity.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';

const _h = SearchSensitive.health;
const _f = SearchSensitive.finance;
const _r = SearchSensitive.relationships;
const _all = SearchSensitive.all;
const _a = 'acct:a';
const _b = 'acct:b';
final _now = DateTime(2026, 12, 24, 10);

late AppDatabase db;
late SearchIndex index;

Future<void> put(
  String id,
  String kind,
  Map<String, Object?> payload, {
  String owner = _a,
  String day = '2026-12-20',
  int? version,
}) => db
    .into(db.records)
    .insertOnConflictUpdate(
      RecordsCompanion.insert(
        id: id,
        ownerRef: Value(owner),
        sourceRef: 'new/$id',
        kind: kind,
        kindVersion: version ?? (kind == 'memory' ? 1 : 2),
        occurredAt: 0,
        recordedAt: 1,
        localDay: day,
        utcOffsetMinutes: 180,
        source: 'test',
        payload: jsonEncode(payload),
      ),
    );

Future<List<String>> ask(
  String raw, {
  String owner = _a,
  int areas = _all,
  RecordSearchFilters filters = const RecordSearchFilters(),
  int limit = 0,
}) async => [
  for (final hit in await searchRecords(
    index,
    raw: raw,
    now: _now,
    owner: owner,
    enabledMask: areas,
    filters: filters,
    limit: limit,
  ))
    hit.ref,
];

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    index = SearchIndex(DatabaseSearchRecordSource(db));
    // The five areas and the memory.
    await put('pressure', 'measurement', {
      'metric': 'tansiyon',
      'unit': 'mmHg',
      'value': 120,
    }, day: '2026-12-23');
    await put('pharmacy', 'movement', {
      'amountMinor': 4500,
      'currency': 'TRY',
      'direction': 'out',
      'note': 'İlaç',
    }, day: '2026-11-12');
    await put('lesson', 'event', {
      'title': 'Fizik dersi',
      'courseId': 'c1',
    }, day: '2026-12-22');
    await put('memory', 'memory', {
      'text': 'Işıl ile sahilde yürüyüş',
      'relatedIds': ['p-isil'],
    }, day: '2026-12-16');
    await put('car', 'event', {
      'assetId': 'car-1',
      'maintenanceType': 'oil',
      'amount': 900,
    }, day: '2026-12-18');
    await put('plan', 'intent', {
      'title': 'Koşu planı',
      'moduleType': 'health',
    }, day: '2026-12-01');
    await put('theirs', 'memory', {'text': 'Işıl başka hesapta'}, owner: _b);
  });

  tearDown(() async {
    index.dispose();
    await db.close();
  });

  group('Turkish', () {
    test('Işıl is found with ışıl, IŞIL, isil and ISIL', () async {
      for (final q in ['ışıl', 'IŞIL', 'Işıl', 'isil', 'ISIL', 'işıl']) {
        expect(await ask(q), ['memory'], reason: q);
      }
    });

    test('İlaç, ilaç, ILAÇ and the start of a word find the same', () async {
      for (final q in ['İlaç', 'ilaç', 'ILAÇ', 'ILAC', 'ila']) {
        expect(await ask(q), ['pharmacy'], reason: q);
      }
    });

    test('one query reaches every area and the memory', () async {
      expect(await ask('tansiyon'), ['pressure']);
      expect(await ask('fizik'), ['lesson']);
      expect(await ask('sahil'), ['memory']);
      expect(await ask('oil'), ['car']);
      expect(await ask('koşu'), ['plan']);
    });
  });

  group('dates in words', () {
    test('a date alone lists that day, newest first', () async {
      expect(await ask('dün'), ['pressure']);
      expect(await ask('bu hafta'), ['pressure', 'lesson']);
      expect(await ask('geçen ay'), ['pharmacy']);
    });

    test('a date with words narrows the words to its days', () async {
      expect(await ask('geçen hafta ışıl'), ['memory']);
      expect(await ask('bu hafta ışıl'), isEmpty);
      expect(await ask('kasımda ilaç'), ['pharmacy']);
    });

    test('a date and a chosen range are intersected', () async {
      const range = RecordSearchFilters(fromDay: 20261201, toDay: 20261231);
      expect(await ask('geçen ay', filters: range), isEmpty);
      expect(await ask('dün', filters: range), ['pressure']);
    });
  });

  group('filters', () {
    test('a kind, an area and an entity filter the hits', () async {
      expect(
        await ask('', filters: const RecordSearchFilters(kinds: ['memory'])),
        ['memory'],
      );
      expect(
        (await ask('', filters: const RecordSearchFilters(areas: _h)))..sort(),
        ['plan', 'pressure'],
      );
      expect(
        await ask(
          '',
          filters: const RecordSearchFilters(entity: 'person:p-isil'),
        ),
        ['memory'],
      );
      expect(
        await ask(
          '',
          filters: const RecordSearchFilters(entity: 'asset:car-1'),
        ),
        ['car'],
      );
      expect(
        await ask(
          'fizik',
          filters: const RecordSearchFilters(entity: 'course:c1'),
        ),
        ['lesson'],
      );
    });

    test('the limit is applied after the filters', () async {
      for (var i = 0; i < 5; i++) {
        await put('m$i', 'measurement', {'metric': 'nabız', 'value': 60 + i});
      }
      await put('car2', 'event', {'assetId': 'car-1', 'amount': 5});
      expect(
        await ask(
          '',
          filters: const RecordSearchFilters(entity: 'asset:car-1'),
          limit: 1,
        ),
        hasLength(1),
      );
      expect(
        await ask('', filters: const RecordSearchFilters(areas: _f), limit: 2),
        hasLength(2),
      );
    });

    test('nothing to search is no error and no hit', () async {
      expect(await ask(''), isEmpty);
      expect(await ask('  !!! '), isEmpty);
      expect(await ask('bugün geçen ay'), isEmpty);
      expect(await ask('x' * 2000), isEmpty);
      expect(await ask('ışıl', owner: ''), isEmpty);
    });
  });

  group('an area that is off', () {
    test('gives nothing, not through an area filter or an entity', () async {
      const noRelations = _all & ~_r;
      expect(await ask('ışıl', areas: noRelations), isEmpty);
      expect(
        await ask(
          '',
          areas: noRelations,
          filters: const RecordSearchFilters(entity: 'person:p-isil'),
        ),
        isEmpty,
      );
      expect(
        await ask(
          '',
          areas: _all & ~_h,
          filters: const RecordSearchFilters(areas: _h),
        ),
        isEmpty,
      );
      expect(
        await ask(
          '',
          areas: _all & ~_f,
          filters: const RecordSearchFilters(entity: 'asset:car-1'),
        ),
        isEmpty,
      );
      expect(await ask('dün', areas: 0), isEmpty);
    });

    test('education stays when every sensitive area is off', () async {
      expect(await ask('fizik', areas: 0), ['lesson']);
    });
  });

  test('another owner is never found', () async {
    expect(await ask('başka'), isEmpty);
    expect(await ask('başka', owner: _b), ['theirs']);
    expect(await ask('ışıl', owner: _b), ['theirs']);
  });

  test(
    'a hit carries the record id, kind, day and its allowed words',
    () async {
      final hits = await searchRecords(
        index,
        raw: 'tansiyon',
        now: _now,
        owner: _a,
        enabledMask: _all,
      );
      expect(hits.single.ref, 'pressure');
      expect(hits.single.kind, 'measurement');
      expect(hits.single.day, 20261223);
      expect(hits.single.areas, _h);
      expect(hits.single.body, contains('tansiyon'));
    },
  );

  group('opening a hit', () {
    test('gives the record with what it points to, for its owner', () async {
      final hit = await index.open('memory', owner: _a, enabledMask: _all);
      expect(hit!.body, contains('Işıl'));
      expect(hit.entities, ['person:p-isil']);
      final car = await index.open('car', owner: _a, enabledMask: _all);
      expect(car!.entities, ['asset:car-1']);
    });

    test('another owner, an area off, a gone or empty id give null', () async {
      expect(await index.open('theirs', owner: _a, enabledMask: _all), isNull);
      expect(await index.open('memory', owner: _b, enabledMask: _all), isNull);
      expect(
        await index.open('memory', owner: _a, enabledMask: _all & ~_r),
        isNull,
      );
      expect(
        await index.open('car', owner: _a, enabledMask: _all & ~_f),
        isNull,
      );
      expect(await index.open('nothing', owner: _a, enabledMask: _all), isNull);
      expect(await index.open('', owner: _a, enabledMask: _all), isNull);
    });

    test('a record changed after the search opens as it is now', () async {
      expect(await ask('tansiyon'), ['pressure']);
      await put('pressure', 'measurement', {
        'metric': 'nabız',
        'unit': 'bpm',
        'value': 70,
      }, day: '2026-12-23');
      final hit = await index.open('pressure', owner: _a, enabledMask: _all);
      expect(hit!.body, isNot(contains('tansiyon')));
      expect(hit.body, contains('nabız'));
    });
  });

  test(
    'an entity of a dropped document does not survive the rebuild',
    () async {
      const person = RecordSearchFilters(entity: 'person:p-isil');
      expect(await ask('', filters: person), ['memory']);
      // Relationships off: the index is built again without the document and
      // its entities; nothing answers for the person.
      expect(await ask('', filters: person, areas: _all & ~_r), isEmpty);
      expect(await ask('sahil', filters: person, areas: _all & ~_r), isEmpty);
      // The record is deleted while relationships are on: gone for good.
      await put('memory', 'memory', {
        'text': 'Işıl ile sahilde yürüyüş',
        'relatedIds': ['p-isil'],
      }, day: '2026-12-16');
      await db.customStatement(
        "UPDATE records SET deleted = 1 WHERE id = 'memory'",
      );
      expect(await ask('', filters: person), isEmpty);
      expect(await index.open('memory', owner: _a, enabledMask: _all), isNull);
    },
  );

  group('in the words of a day', () {
    late SearchIndex spoken;
    setUp(() async {
      spoken = SearchIndex(
        DatabaseSearchRecordSource(db),
        labels: searchLabelsOf(() => 'en'),
      );
      await put('water', 'measurement', {
        'metric': 'water_ml',
        'unit': 'ml',
        'value': 300,
      });
      await put('sleep', 'measurement', {
        'metric': 'sleep_hours',
        'unit': 'h',
        'value': 7,
      });
      await put('lunch', 'movement', {
        'amountMinor': 700,
        'currency': 'USD',
        'direction': 'out',
        'note': 'I paid 7 USD for lunch',
      });
    });
    tearDown(() => spoken.dispose());

    Future<List<SearchHit>> hits(String raw, {int areas = _all}) =>
        searchRecords(
          spoken,
          raw: raw,
          now: _now,
          owner: _a,
          enabledMask: areas,
          language: 'en',
        );

    test('water and sleep are found by what is said of them', () async {
      for (final (raw, ref) in const [
        ('how much water did I drink', 'water'),
        ('when did I drink water', 'water'),
        ('hydration', 'water'),
        ('drank', 'water'),
        ('water last week', 'water'),
        ('slept', 'sleep'),
        ('how long have I slept', 'sleep'),
      ]) {
        expect([for (final h in await hits(raw)) h.ref], [ref], reason: raw);
      }
      // One word of two is not enough, and an area that is off gives none.
      expect(await hits('drank tea'), isEmpty);
      expect(await hits('slept', areas: _f), isEmpty);
      // What was measured is not a thing the record points to.
      final opened = await spoken.open('water', owner: _a, enabledMask: _all);
      expect(opened!.entities, isEmpty);
    });

    test('an expense is found by the words it was told in, only while every '
        'area is on', () async {
      for (final raw in ['lunch', 'paid', 'when did I pay for lunch']) {
        expect(
          [for (final h in await hits(raw)) h.ref],
          contains('lunch'),
          reason: raw,
        );
        expect(await hits(raw, areas: _f | _h), isEmpty, reason: raw);
      }
    });
  });
}
