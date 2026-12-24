// L2-101: the AI part of the period summary. The model is shown a menu of
// figures without a value, a record or a word of the person; it only picks.
// Every picked number is computed again from its records through
// proveAnswer; what cannot be proved is not said.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/period_answer.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';

const _all = SearchSensitive.all;
const _from = 20261221;
const _to = 20261224;
final _now = DateTime(2026, 12, 24, 12);

late AppDatabase db;
late SearchIndex index;

Future<void> put(
  String id,
  String kind,
  Map<String, Object?> payload, {
  String owner = 'acct:a',
  String day = '2026-12-22',
  bool deleted = false,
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
        deleted: Value(deleted),
        payload: jsonEncode(payload),
      ),
    );

Map<String, Object?> sleep(num hours) => {
  'metric': 'sleep',
  'unit': 'hours',
  'value': hours,
};

Map<String, Object?> spent(int minor, {String currency = 'TRY'}) => {
  'amountMinor': minor,
  'currency': currency,
  'direction': 'out',
  'category': 'Market',
};

Future<PeriodMenu?> menu({
  String area = 'health',
  String owner = 'acct:a',
  int mask = _all,
  int from = _from,
  int to = _to,
}) => buildPeriodMenu(
  index,
  areaKey: area,
  fromDay: from,
  toDay: to,
  owner: owner,
  enabledMask: mask,
  now: _now,
);

PeriodMenuEntry pick(PeriodMenu m, AnswerOp op) =>
    m.entries.firstWhere((e) => e.figure.op == op);

Future<List<PeriodLine>?> prove(
  PeriodMenu m,
  List<String> ids, {
  String owner = 'acct:a',
  int mask = _all,
  String Function(PeriodMenuEntry)? template,
}) => provePeriodPicks(
  index,
  m,
  ids,
  owner: owner,
  enabledMask: mask,
  now: _now,
  template: template ?? (e) => 'value {0}',
);

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    index = SearchIndex(DatabaseSearchRecordSource(db));
    await put('s1', 'measurement', sleep(6));
    await put('s2', 'measurement', sleep(8), day: '2026-12-23');
  });

  tearDown(() async {
    index.dispose();
    await db.close();
  });

  group('the menu', () {
    test('every entry is computed from the records of the period', () async {
      final m = (await menu())!;
      expect(m.refs, unorderedEquals(['s1', 's2']));
      expect(pick(m, AnswerOp.count).proved.value, 2);
      expect(pick(m, AnswerOp.average).proved.value, 7);
      expect(pick(m, AnswerOp.min).proved.value, 6);
      expect(pick(m, AnswerOp.max).proved.value, 8);
      expect(pick(m, AnswerOp.average).names, {
        'metric': 'sleep',
        'unit': 'hours',
      });
    });

    test('money is summed only with its currency and direction', () async {
      await put('m1', 'movement', spent(4500));
      await put('m2', 'movement', spent(1250));
      await put('m3', 'movement', spent(999, currency: 'EUR'));
      final m = (await menu(area: 'finance'))!;
      final sums = [
        for (final e in m.entries)
          if (e.figure.op == AnswerOp.sum) e,
      ];
      expect(
        sums.map((e) => (e.proved.value, e.proved.currency)),
        unorderedEquals([(5750, 'TRY'), (999, 'EUR')]),
      );
      // No average of money is offered, and health is not in it.
      expect(m.entries.where((e) => e.figure.op == AnswerOp.average), isEmpty);
      expect(m.refs, isNot(contains('s1')));
    });

    test('days outside the period are not in it', () async {
      await put('old', 'measurement', sleep(3), day: '2026-12-20');
      final m = (await menu())!;
      expect(m.refs, isNot(contains('old')));
      expect(pick(m, AnswerOp.min).proved.value, 6);
    });

    test('an area that is off gives nothing', () async {
      expect(
        await menu(
          mask: SearchSensitive.finance | SearchSensitive.relationships,
        ),
        isNull,
      );
    });

    test('an area the search cannot tell from the structure: none', () async {
      expect(await menu(area: 'life'), isNull);
      expect(await menu(area: 'relationships'), isNull);
    });

    test('a record of an unclear area is never given to this one', () async {
      // An event with free words carries every area bit, but its structure
      // names none: it is not a health record.
      await put('e1', 'event', {'title': 'koşu', 'durationMinutes': 30});
      final m = (await menu())!;
      expect(m.refs, isNot(contains('e1')));
    });

    test('another owner, a deleted record and memory stay out', () async {
      await put('b1', 'measurement', sleep(1), owner: 'acct:b');
      await put('d1', 'measurement', sleep(2), deleted: true);
      final m = (await menu())!;
      expect(m.refs, unorderedEquals(['s1', 's2']));
      expect(await menu(owner: 'acct:c'), isNull);
      expect(await menu(owner: ''), isNull);
    });

    test('a list that may be cut is not summed up', () async {
      for (var i = 0; i < 3; i++) {
        await put('x$i', 'measurement', sleep(5));
      }
      // Five health records: at a cap of five the list may be cut.
      Future<PeriodMenu?> capped(int max, int rows) => buildPeriodMenu(
        index,
        areaKey: 'health',
        fromDay: _from,
        toDay: _to,
        owner: 'acct:a',
        enabledMask: _all,
        now: _now,
        maxRecords: max,
        plannerRows: rows,
      );
      expect(await capped(6, 100), isNotNull);
      expect(await capped(5, 100), isNull);
      // The planner may have cut the rows of every area before the area
      // filter ran: other records count too.
      await put('m1', 'movement', spent(100));
      await put('m2', 'movement', spent(200));
      expect(await capped(6, 8), isNotNull);
      expect(await capped(6, 7), isNull);
    });

    test('a month of many entries a day is summed up', () async {
      for (var d = 1; d <= 24; d++) {
        for (var i = 0; i < 3; i++) {
          await put('w$d-$i', 'measurement', {
            'metric': 'water',
            'unit': 'ml',
            'value': 250,
          }, day: '2026-12-${d.toString().padLeft(2, '0')}');
        }
      }
      final m = (await menu(from: 20261201))!;
      final water = m.entries.firstWhere(
        (e) => e.figure.op == AnswerOp.count && e.names['metric'] == 'water',
      );
      expect(water.proved.value, 72);
    });

    test('a group with a name the person wrote freely stays out', () async {
      await put('w1', 'measurement', {
        'metric': 'kahve 3 fincan',
        'unit': 'cups',
        'value': 3,
      });
      final m = (await menu())!;
      expect(m.refs, contains('w1'));
      expect(m.entries.expand((e) => e.figure.refs), isNot(contains('w1')));
    });

    test('a metric the app has no word for stays out', () async {
      await put('x1', 'measurement', {
        'metric': 'Xanax',
        'unit': 'mg',
        'value': 1,
      });
      final m = (await menu())!;
      expect(m.entries.expand((e) => e.figure.refs), isNot(contains('x1')));
      expect(periodMenuPrompt(m, period: 'week'), isNot(contains('Xanax')));
    });

    test('one metric in two units: neither is said', () async {
      await put('k1', 'measurement', {
        'metric': 'weight',
        'unit': 'kg',
        'value': 72,
      });
      await put('l1', 'measurement', {
        'metric': 'weight',
        'unit': 'lb',
        'value': 160,
      });
      final m = (await menu())!;
      final refs = m.entries.expand((e) => e.figure.refs).toSet();
      expect(refs, isNot(contains('k1')));
      expect(refs, isNot(contains('l1')));
      expect(refs, containsAll(['s1', 's2']));
    });

    test('money: known currency, one direction, its own type only', () async {
      await put('t1', 'movement', {...spent(700), 'txType': 'transfer'});
      await put('u1', 'movement', spent(300, currency: 'XQQ'));
      await put('v1', 'movement', {
        'amount': 12.5,
        'currency': 'TRY',
        'direction': 'out',
      });
      await put('m1', 'movement', spent(4500));
      final m = (await menu(area: 'finance'))!;
      final refs = m.entries.expand((e) => e.figure.refs).toSet();
      expect(refs, isNot(contains('t1')));
      expect(refs, isNot(contains('u1')));
      // A main-unit amount is not money in minor units: no sum is said
      // over a group where one record carries only that; it still counts.
      expect(m.entries.where((e) => e.figure.op == AnswerOp.sum), isEmpty);
      expect(
        pick(m, AnswerOp.count).figure.refs,
        unorderedEquals(['m1', 'v1']),
      );
      expect(m.entries.where((e) => e.figure.field == 'amount'), isEmpty);
    });

    test('the prompt holds no value, no record and no word', () async {
      await put('m1', 'movement', {...spent(4567), 'note': 'gizli not'});
      final health = periodMenuPrompt((await menu())!, period: 'week');
      final finance = periodMenuPrompt(
        (await menu(area: 'finance'))!,
        period: 'month',
      );
      for (final p in [health, finance]) {
        expect(p, isNot(contains('s1')));
        expect(p, isNot(contains('m1')));
        expect(p, isNot(contains('gizli')));
        expect(p, isNot(contains('Market')));
        expect(p, isNot(contains('4567')));
        expect(p, isNot(contains('45')));
      }
      expect(health, contains('f0: kind=measurement metric=sleep'));
      expect(health, isNot(contains(RegExp(r'\b[678]\b'))));
      expect(finance, contains('op=sum field=amountMinor'));
    });
  });

  group('reading the pick', () {
    late PeriodMenu m;
    setUp(() async => m = (await menu())!);

    test('the asked form, also in a code fence', () {
      expect(readPeriodPicks('{"pick": ["f1", "f0"]}', m), ['f1', 'f0']);
      expect(readPeriodPicks('```json\n{"pick": ["f2"]}\n```', m), ['f2']);
    });

    test('anything else is silent', () {
      for (final reply in <Object?>[
        null,
        42,
        'f1',
        'The average was 7 hours. {"pick": ["f1"]}',
        '{"pick": []}',
        '{"pick": ["f1", "f1"]}',
        '{"pick": ["f9"]}',
        '{"pick": ["f0", "f1", "f2", "f3"]}',
        '{"pick": ["f1"], "text": "you slept 9 hours"}',
        '{"pick": [1]}',
        '[]',
      ]) {
        expect(readPeriodPicks(reply, m), isNull, reason: '$reply');
      }
    });
  });

  group('proved again after the answer', () {
    late PeriodMenu m;
    setUp(() async => m = (await menu())!);

    test('a pick with its sources one by one', () async {
      final avg = pick(m, AnswerOp.average);
      final lines = (await prove(m, [avg.id]))!;
      expect(lines.single.figure.value, 7);
      // Each source with the number it gave, one by one.
      final given = {
        for (final (i, h) in lines.single.answer.sources.indexed)
          h.ref: lines.single.figure.values[i],
      };
      expect(given, {'s1': 6, 's2': 8});
      expect(lines.single.answer.template, 'value {0}');
    });

    test('a record changed in between: silent', () async {
      await put('s2', 'measurement', sleep(9), day: '2026-12-23');
      expect(await prove(m, [pick(m, AnswerOp.average).id]), isNull);
    });

    test('a record deleted in between: silent', () async {
      await put('s2', 'measurement', sleep(8), deleted: true);
      expect(await prove(m, [pick(m, AnswerOp.count).id]), isNull);
    });

    test('a record added in between: silent, also for the min', () async {
      await put('s3', 'measurement', sleep(7), day: '2026-12-24');
      expect(await prove(m, [pick(m, AnswerOp.min).id]), isNull);
    });

    test('a count whose record changed its direction: silent', () async {
      await put('m1', 'movement', spent(4500));
      final f = (await menu(area: 'finance'))!;
      final count = pick(f, AnswerOp.count);
      await put('m1', 'movement', {...spent(4500), 'direction': 'in'});
      expect(await prove(f, [count.id]), isNull);
    });

    test('another owner or other areas on: silent', () async {
      final id = pick(m, AnswerOp.count).id;
      expect(await prove(m, [id], owner: 'acct:b'), isNull);
      expect(await prove(m, [id], mask: SearchSensitive.health), isNull);
    });

    test('words with a number of their own: silent', () async {
      expect(
        await prove(m, [
          pick(m, AnswerOp.count).id,
        ], template: (e) => 'about 3 times {0}'),
        isNull,
      );
    });

    test('a pick outside the menu: silent', () async {
      expect(await prove(m, ['f99']), isNull);
    });
  });
}
