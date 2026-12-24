// L2-095: an answer is shown only with its proof. Every source is opened
// for its owner and the areas on now, every number is computed again from
// the records it names, and a text carries no number of its own. Without
// proof: silent (null), never a part of an answer.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';

const _all = SearchSensitive.all;

late AppDatabase db;
late SearchIndex index;

Future<void> put(
  String id,
  String kind,
  Map<String, Object?> payload, {
  String owner = 'acct:a',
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
        localDay: '2026-12-20',
        utcOffsetMinutes: 180,
        source: 'test',
        deleted: Value(deleted),
        payload: jsonEncode(payload),
      ),
    );

Map<String, Object?> spent(
  int minor, {
  String currency = 'TRY',
  String direction = 'out',
}) => {
  'amountMinor': minor,
  'currency': currency,
  'direction': direction,
  'category': 'Market',
};

Future<List<OpenedRecord>?> openAll(
  List<String> refs, {
  String owner = 'acct:a',
  int areas = _all,
}) => index.openAll(refs, owner: owner, enabledMask: areas);

Future<ProvedAnswer?> prove(AnswerDraft draft, {int areas = _all}) async =>
    proveAnswer(draft, await openAll(draft.refs, areas: areas));

AnswerDraft sumOf(List<String> refs, {String? template}) => AnswerDraft(
  refs: refs,
  figures: [AnswerFigure(op: AnswerOp.sum, field: kMoneyField, refs: refs)],
  template: template,
);

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    index = SearchIndex(DatabaseSearchRecordSource(db));
    await put('m1', 'movement', spent(4500));
    await put('m2', 'movement', spent(1250));
  });

  tearDown(() async {
    index.dispose();
    await db.close();
  });

  group('numbers are computed from the records', () {
    test('a sum, with its sources one by one', () async {
      final answer = await prove(sumOf(['m1', 'm2']));
      expect(answer!.figures.single.value, 5750);
      expect(answer.figures.single.currency, 'TRY');
      expect(answer.sources.map((h) => h.ref), ['m1', 'm2']);
    });

    test('count, average, min, max', () async {
      final refs = ['m1', 'm2'];
      final answer = await prove(
        AnswerDraft(
          refs: refs,
          figures: [
            AnswerFigure(op: AnswerOp.count, refs: refs),
            AnswerFigure(op: AnswerOp.average, field: kMoneyField, refs: refs),
            AnswerFigure(op: AnswerOp.min, field: kMoneyField, refs: refs),
            AnswerFigure(op: AnswerOp.max, field: kMoneyField, refs: refs),
          ],
        ),
      );
      expect(answer!.figures.map((f) => f.value), [2, 2875, 1250, 4500]);
    });

    test('a changed record gives its new number', () async {
      expect((await prove(sumOf(['m1', 'm2'])))!.figures.single.value, 5750);
      await put('m2', 'movement', spent(250));
      expect((await prove(sumOf(['m1', 'm2'])))!.figures.single.value, 4750);
    });
  });

  group('silent without proof', () {
    test('no source', () async {
      expect(proveAnswer(const AnswerDraft(refs: []), const []), isNull);
      expect(await prove(sumOf([])), isNull);
    });

    test('a number in the words', () async {
      expect(await prove(sumOf(['m1'], template: 'Spent {0}')), isNotNull);
      expect(await prove(sumOf(['m1'], template: 'Spent 45 TL: {0}')), isNull);
      expect(await prove(sumOf(['m1'], template: 'Spent ٤٥ {0}')), isNull);
    });

    test('words and figures that do not fit', () async {
      expect(await prove(sumOf(['m1'], template: 'Spent')), isNull);
      expect(await prove(sumOf(['m1'], template: '{0} and {1}')), isNull);
    });

    test('a figure over a record that is not a source', () async {
      final answer = await prove(
        const AnswerDraft(
          refs: ['m1'],
          figures: [
            AnswerFigure(
              op: AnswerOp.sum,
              field: kMoneyField,
              refs: ['m1', 'm2'],
            ),
          ],
        ),
      );
      expect(answer, isNull);
    });

    test('a source twice, or a record twice in a figure', () async {
      expect(await prove(sumOf(['m1', 'm1'])), isNull);
      expect(
        await prove(
          const AnswerDraft(
            refs: ['m1', 'm1'],
            figures: [
              AnswerFigure(op: AnswerOp.count, refs: ['m1']),
            ],
          ),
        ),
        isNull,
      );
      expect(
        await prove(
          const AnswerDraft(
            refs: ['m1', 'm2'],
            figures: [
              AnswerFigure(op: AnswerOp.count, refs: ['m1', 'm1']),
            ],
          ),
        ),
        isNull,
      );
    });

    test('a record that is gone, unknown or of another owner', () async {
      await put('m3', 'movement', spent(100), deleted: true);
      expect(await prove(sumOf(['m1', 'm3'])), isNull);
      expect(await prove(sumOf(['m1', 'nothing'])), isNull);
      await put('b1', 'movement', spent(100), owner: 'acct:b');
      expect(await prove(sumOf(['m1', 'b1'])), isNull);
      expect(await openAll(['m1'], owner: 'acct:b'), isNull);
    });

    test('a record of an area that is off', () async {
      expect(await prove(sumOf(['m1'])), isNotNull);
      expect(
        await prove(sumOf(['m1']), areas: _all & ~SearchSensitive.finance),
        isNull,
      );
    });

    test('money of two currencies or in and out is not added', () async {
      await put('e1', 'movement', spent(100, currency: 'EUR'));
      await put('i1', 'movement', spent(100, direction: 'in'));
      expect(await prove(sumOf(['m1', 'e1'])), isNull);
      expect(await prove(sumOf(['m1', 'i1'])), isNull);
    });

    test('money without a direction, or two kinds of entry', () async {
      final noWay = spent(100)..remove('direction');
      await put('n1', 'movement', noWay);
      await put('n2', 'movement', noWay);
      expect(await prove(sumOf(['m1', 'n1'])), isNull);
      expect(await prove(sumOf(['n1', 'n2'])), isNull);
      await put('t1', 'movement', {...spent(100), 'txType': 'income'});
      await put('t2', 'movement', {...spent(100), 'txType': 'expense'});
      expect(await prove(sumOf(['t1', 't2'])), isNull);
      expect(await prove(sumOf(['t2'])), isNotNull);
    });

    test('numbers too large to add exactly', () async {
      await put('big', 'movement', spent(2000000000000000));
      expect(await prove(sumOf(['m1', 'big'])), isNull);
    });

    test('other signs of a number, and slots that are no slots', () async {
      for (final words in [
        'Spent ½ of it: {0}',
        'Spent Ⅻ: {0}',
        'Spent {0} {99999}',
      ]) {
        expect(await prove(sumOf(['m1'], template: words)), isNull);
      }
    });

    test('each record gives its own number, in order', () async {
      final answer = await prove(sumOf(['m2', 'm1']));
      expect(answer!.figures.single.values, [1250, 4500]);
    });

    test('a field that is missing, not a number or not allowed', () async {
      await put('x1', 'movement', {
        'amountMinor': '4500',
        'currency': 'TRY',
        'direction': 'out',
        'category': 'Market',
      });
      expect(await prove(sumOf(['m1', 'x1'])), isNull);
      await put('m1', 'movement', {...spent(4500), 'updatedAt': 7});
      final refs = ['m1'];
      for (final figure in [
        // A number of the record that is not one to compute with.
        AnswerFigure(op: AnswerOp.sum, field: 'updatedAt', refs: refs),
        AnswerFigure(op: AnswerOp.sum, refs: refs),
        AnswerFigure(op: AnswerOp.count, field: kMoneyField, refs: refs),
        AnswerFigure(op: AnswerOp.sum, field: 'value', refs: refs),
      ]) {
        expect(await prove(AnswerDraft(refs: refs, figures: [figure])), isNull);
      }
    });

    test('a sum over two kinds of record', () async {
      await put('b1', 'event', {
        'title': 'Market',
        'amountMinor': 100,
        'currency': 'TRY',
        'direction': 'out',
      });
      final opened = await openAll(['m1', 'b1']);
      expect(opened, isNotNull);
      expect(proveAnswer(sumOf(['m1', 'b1']), opened), isNull);
    });
  });

  group('the answer of the search', () {
    test('only over records that still show what the list shows', () async {
      final opened = (await openAll(['m1']))!;
      final shown = opened.single.hit;
      expect(sameAsShown(opened, [shown]), isTrue);
      final older = SearchHit(
        ref: 'm1',
        kind: shown.kind,
        day: shown.day,
        areas: shown.areas,
        body: 'Pazar',
      );
      expect(sameAsShown(opened, [older]), isFalse);
      expect(sameAsShown(opened, const []), isFalse);
    });

    SearchHit hit(String ref) =>
        SearchHit(ref: ref, kind: 'movement', day: 0, areas: 0, body: '');

    test('nothing when the list may be cut or holds no record', () {
      expect(draftFromHits(const [], limit: 50), isNull);
      expect(
        draftFromHits([for (var i = 0; i < 50; i++) hit('r$i')], limit: 50),
        isNull,
      );
      expect(draftFromHits([hit('memory:f1')], limit: 50), isNull);
    });

    test('the sum goes when it cannot be proved; the count stays', () async {
      await put('e1', 'movement', spent(100, currency: 'EUR'));
      final draft = draftFromHits([hit('m1'), hit('e1')], limit: 50)!;
      final answer = proveSearchAnswer(draft, await openAll(draft.refs));
      expect(answer!.figures.single.op, AnswerOp.count);
      expect(answer.figures.single.value, 2);
    });

    test('money of one kind: count and sum', () async {
      final draft = draftFromHits([hit('m1'), hit('m2')], limit: 50)!;
      final answer = proveSearchAnswer(draft, await openAll(draft.refs));
      expect(answer!.figures.map((f) => f.value), [2, 5750]);
    });
  });
}
