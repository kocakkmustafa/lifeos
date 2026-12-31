// L2-072: a finance goal from chat. A finance goal is not a life goal,
// currencies are never summed together, money never guessed
// (requests/L2-062.md section 6). Synthetic values only.
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/application/story/kinds/kinds_072.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'finance_story_support.dart';

/// The finance goals table of the finance family, read the way the goals
/// screen reads it (owner, not deleted).
class _Port implements FinanceGoalPort {
  _Port(this.db);
  final AppDatabase db;

  @override
  Future<List<FinanceGoalRecord>> goals(String ownerRef) async => [
    for (final r
        in await (db.select(db.financeGoals)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull()))
            .get())
      FinanceGoalRecord(
        id: r.id,
        name: r.name,
        target: Money(
          (r.targetAmount * _scale(r.currency)).round(),
          r.currency,
        ),
      ),
  ];

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    FinanceGoalRecord row, {
    required bool create,
  }) async {
    final scale = _scale(row.target.currency);
    final now = DateTime.utc(2026, 12, 24);
    if (create) {
      await db
          .into(db.financeGoals)
          .insert(
            FinanceGoalsCompanion.insert(
              id: recordId,
              ownerRef: Value(ownerRef),
              name: row.name,
              targetAmount: row.target.minor / scale,
              currency: Value(row.target.currency),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (db.update(db.financeGoals)
            ..where((t) => t.id.equals(recordId))
            ..where((t) => t.ownerRef.equals(ownerRef)))
          .write(
            FinanceGoalsCompanion(
              targetAmount: Value(row.target.minor / scale),
              updatedAt: Value(now),
            ),
          );
    }
  }
}

/// (sentence, name words, amount words, minor, currency = profile).
const _worded = [
  (
    'telefon için 30000 TL biriktireceğim',
    'telefon',
    '30000 TL',
    3000000,
    'TRY',
  ),
  ('okul için 80000 TL biriktirmeliyiz', 'okul', '80000 TL', 8000000, 'TRY'),
  (
    'bisiklet için 15000 TL biriktirelim',
    'bisiklet',
    '15000 TL',
    1500000,
    'TRY',
  ),
  ('kurs için 12000 TL tasarruf hedefi', 'kurs', '12000 TL', 1200000, 'TRY'),
  ('save up \$2000 for a vacation', 'vacation', '\$2000', 200000, 'USD'),
  ('I plan to save \$600 for a bike', 'bike', '\$600', 60000, 'USD'),
  ('help me save \$10000 for a house', 'house', '\$10000', 1000000, 'USD'),
  (
    'we want to save 900 dollars for a sofa',
    'sofa',
    '900 dollars',
    90000,
    'USD',
  ),
  ('saving \$300 for a phone', 'phone', '\$300', 30000, 'USD'),
  (
    'my savings goal is \$4000 for a wedding',
    'wedding',
    '\$4000',
    400000,
    'USD',
  ),
  (
    'araba için 200000 TL biriktirmek istiyorum',
    'araba',
    '200000 TL',
    20000000,
    'TRY',
  ),
  (
    'yeni araba için 200000 TL biriktireceğim',
    'yeni araba',
    '200000 TL',
    20000000,
    'TRY',
  ),
  ('tatil için 50000 TL birikim hedefi', 'tatil', '50000 TL', 5000000, 'TRY'),
  (
    'düğün için 300000 TL biriktirmeliyim',
    'düğün',
    '300000 TL',
    30000000,
    'TRY',
  ),
  ('ev için 1.500.000 TL biriktir', 'ev', '1.500.000 TL', 150000000, 'TRY'),
  ('bilgisayar için 40000 biriktirmek', 'bilgisayar', '40000', 4000000, 'TRY'),
  (
    'I want to save \$5000 for a trip to Japan',
    'trip',
    '\$5000',
    500000,
    'USD',
  ),
  (
    'save up 8000 dollars for a new car by June',
    'new car',
    '8000 dollars',
    800000,
    'USD',
  ),
  ('I need to save \$1200 for my laptop', 'laptop', '\$1200', 120000, 'USD'),
  (
    'savings goal of \$3000 for an emergency fund',
    'emergency fund',
    '\$3000',
    300000,
    'USD',
  ),
  (
    'quiero ahorrar 3000 euros para un viaje',
    'viaje',
    '3000 euros',
    300000,
    'EUR',
  ),
  (
    'ich will 2000 Euro für ein Auto sparen',
    'Auto',
    '2000 Euro',
    200000,
    'EUR',
  ),
];

/// Joined letter, plain letter, and the letter with a separate mark.
const _circumflexPairs = [('Kâğıt', 'Kağıt'), ('Kağıt', 'Ka\u0302ğıt')];

void main() {
  late AppDatabase db;
  late _Port port;
  late FinanceGoalKind kind;
  var active = ownerA;

  setUp(() {
    db = memoryDb();
    port = _Port(db);
    active = ownerA;
    kind = FinanceGoalKind(port: port, activeOwner: () => active);
  });
  tearDown(() => db.close());

  List<Proposal> all(String text, {String? profile = 'TRY'}) =>
      proposeAll(kind, inputOf(text, profileCurrency: profile));

  FinanceGoalProposal one(String text, {String? profile = 'TRY'}) {
    final ps = all(text, profile: profile);
    expect(ps, hasLength(1), reason: text);
    return ps.single as FinanceGoalProposal;
  }

  group('every value has its exact words', () {
    for (final (t, name, amount, minor, cur) in _worded) {
      test(t, () {
        final input = inputOf(t, profileCurrency: cur);
        final p = one(t, profile: cur);
        expectSourced(p, t, {'name': name, 'amount': amount});
        expect(p.target, Money(minor, cur));
        expect(kind.validate(p, contextOf(input)), isEmpty);
        expect(checkOf(kind, p, input).canSave(0), isTrue);
      });
    }
  });

  test('a goal name is the same with and without the circumflex', () {
    final p = one('araba için 200.000 TL biriktirmek istiyorum');
    for (final (saved, said) in _circumflexPairs) {
      final a = p.withField('name', saved);
      final b = p.withField('name', said);
      expect(kind.sameProposal(a, b), isTrue, reason: said);
      final record = ExistingRecord(
        recordId: 'r1',
        kindId: financeGoalKind,
        summary: '$saved · 200000.00 TRY',
      );
      expect(kind.same(b, record), isTrue, reason: said);
    }
  });

  test('"200.000 TL": read as written, held by the check until confirmed', () {
    const t = 'araba için 200.000 TL biriktirmek istiyorum';
    final p = one(t);
    expect(p.target, const Money(20000000, 'TRY'));
    expect(checkOf(kind, p, inputOf(t)).canSave(0), isFalse);
  });

  test('a short Turkish sentence reads its number the Turkish way', () {
    expect(
      one('200.000 TL biriktirmek istiyorum').target,
      const Money(20000000, 'TRY'),
    );
  });

  group('a finance goal is not a life goal', () {
    for (final t in [
      'hedefim maraton koşmak',
      'bu yıl hedefim 10 kilo vermek',
      'my goal is to run 10 km',
      'I want to read 20 books this year',
      'mi meta es correr 10 km',
      'mein Ziel ist es, 5 kg abzunehmen',
      'save this note for later',
      'remember to call mom',
    ]) {
      test('no goal: $t', () => expect(all(t), isEmpty));
    }

    test('the kind never reaches the life goals store', () {
      final src = File(
        'lib/application/story/kinds/finance_goal_kind.dart',
      ).readAsStringSync();
      for (final life in [
        'features/brain',
        'models/global/goal',
        'goal_service',
        'features/life',
      ]) {
        expect(src, isNot(contains(life)), reason: life);
      }
    });

    test('a written goal is a row of the finance goals only', () async {
      await kind.writer.write(
        one('araba için 200.000 TL biriktirmek istiyorum'),
        writeContext(gateOf(db), financeGoalKind),
      );
      final j = await journalOf(db);
      expect(j.single['kind'], financeGoalKind);
      expect(await db.select(db.financeGoals).get(), hasLength(1));
    });
  });

  group('asked, never guessed', () {
    for (final (t, why) in [
      ('araba için 200 bin TL biriktirmek istiyorum', 'multiplier'),
      ('I want to save \$5 thousand for a car', 'multiplier'),
      ('save 10k for a car', 'glued multiplier'),
      ('araba için ayda 5000 TL biriktirmek istiyorum', 'monthly amount'),
      ('save \$200 a month for a car', 'monthly amount'),
      ('araba için 1000 \$ ya da 30000 TL biriktirmek istiyorum', 'two'),
      ('save for a car', 'no amount'),
      ('araba için biriktirmek istiyorum', 'no amount'),
      ('having saved \$200 I want to save up for a trip', 'past saving'),
      ('tatil için 5000 TL biriktirdim yine biriktireceğim', 'past saving'),
      ('araba için 200bin TL biriktirmek istiyorum, elimde 10000 TL', 'glued'),
    ]) {
      test('$why: $t', () {
        final p = one(t);
        expect(p.target, isNull);
        expect(
          kind.validate(p, contextOf(inputOf(t))),
          contains(const FieldProblem('amount', 'asked')),
        );
      });
    }

    test('no profile and no mark: the amount is asked', () {
      expect(
        one('bilgisayar için 40000 biriktirmek', profile: null).target,
        isNull,
      );
    });

    for (final t in [
      '200.000 TL biriktirmek istiyorum',
      "save \$500 for my daughter's wedding",
      "Ali'nin düğünü için 5000 TL biriktirmek istiyorum",
      'araba ve ev için 500.000 TL biriktirmek istiyorum',
      'save \$900 for a car and a house',
      'dün markete 300 TL harcadım ve araba için 200000 TL biriktirmek istiyorum',
    ]) {
      test('no single name: asked: $t', () {
        final p = one(t);
        expect(p.name, isNull);
        expect(
          kind.validate(p, contextOf(inputOf(t))),
          contains(const FieldProblem('name', 'asked')),
        );
      });
    }

    test('a fixed value the words do not hold waits for the check', () {
      const t = 'araba için 200000 TL biriktirmek istiyorum';
      final input = inputOf(t);
      expect(checkOf(kind, one(t), input).canSave(0), isTrue);
      final other = one(t).withField('amount', const Money(30000000, 'TRY'));
      expect(checkOf(kind, other, input).canSave(0), isFalse);
      final name = one(t).withField('name', 'yat');
      expect(checkOf(kind, name, input).canSave(0), isFalse);
    });

    test('a fix is validated again', () {
      const t = '200.000 TL biriktirmek istiyorum';
      final ctx = contextOf(inputOf(t));
      final p = one(t);
      final fixed = p.withField('name', 'araba');
      expect(kind.validate(fixed, ctx), isEmpty);
      expect(
        kind.validate(fixed.withField('name', 'para'), ctx),
        contains(const FieldProblem('name', 'invalid')),
      );
      expect(
        kind.validate(fixed.withField('amount', const Money(0, 'TRY')), ctx),
        contains(const FieldProblem('amount', 'invalid')),
      );
    });
  });

  group('the name stays in its own line and words', () {
    test('a new line ends the name', () {
      const fwd = 'I want to save \$5000 for a car\nbuy milk';
      final p = all(fwd, profile: 'USD').whereType<FinanceGoalProposal>();
      expect(p.single.name, 'car');
      const back = 'süt al\naraba için 200000 TL biriktirmek istiyorum';
      expect(all(back).whereType<FinanceGoalProposal>().single.name, 'araba');
    });

    test('a time word before the name is not the name', () {
      expect(
        one('Artık araba için 200000 TL biriktirmek istiyorum').name,
        'araba',
      );
    });
  });

  test('a refusal is no goal even where the router would not catch it', () {
    for (final t in [
      'araba için 200000 TL biriktirmek istemiyorum',
      'araba için 200000 TL biriktirmek zorunda değilim',
    ]) {
      final ctx = contextOf(inputOf(t));
      expect(kind.propose(ctx.parts.single, ctx), isEmpty, reason: t);
    }
  });

  group('not a goal at all', () {
    for (final t in [
      'araba için 50.000 TL biriktirdim',
      'I saved \$500 for the car',
      'ahorré 300 euros para el viaje',
      'ich habe 200 Euro für das Auto gespart',
      'save \$50 on groceries this month',
      'araba için para biriktirmek istemiyorum',
      "I don't want to save for a car",
      'araba hedefini sil',
      'savings account balance is \$900',
      'araba için 200000 TL biriktirmek istemiyorum',
      'araba için 200000 TL biriktirmek zorunda değilim',
      'stop saving \$200 for a car',
      'dejé de ahorrar 300 euros para el viaje',
      'ich habe aufgehört, 200 Euro für ein Auto zu sparen',
    ]) {
      test(t, () => expect(all(t), isEmpty));
    }
  });

  group('currencies are never summed together', () {
    test('totals per currency; a goal in each currency', () async {
      final gate = gateOf(db);
      await kind.writer.write(
        one('araba için 200.000 TL biriktirmek istiyorum'),
        writeContext(gate, financeGoalKind),
      );
      await kind.writer.write(
        one('I want to save \$5000 for a trip to Japan', profile: 'USD'),
        writeContext(gate, financeGoalKind, key: 'story:in2:in2:0:0:1'),
      );
      expect(await kind.totals.single.read(_q(ownerA)), {
        'goals': 2,
        'TRY': 20000000,
        'USD': 500000,
      });
    });

    test(
      'a currency changed between check and write stops the update',
      () async {
        final gate = gateOf(db);
        final first = writeContext(gate, financeGoalKind);
        await kind.writer.write(
          one('araba için 200000 TL biriktirmek istiyorum'),
          first,
        );
        final k = FinanceGoalKind(
          port: _SwapPort(port),
          activeOwner: () => active,
        );
        final r = await k.writer.write(
          one('araba için 250000 TL biriktirmek istiyorum'),
          _update(gate, first.recordId),
        );
        expect(r.status, StoryWriteStatus.failed);
        expect(
          (await port.goals(ownerA)).single.target,
          const Money(20000000, 'TRY'),
        );
      },
    );

    test('a change of a goal never changes its currency', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, financeGoalKind);
      await kind.writer.write(
        one('araba için 200.000 TL biriktirmek istiyorum'),
        first,
      );
      final r = await kind.writer.write(
        one('save \$9000 for a araba', profile: 'USD'),
        _update(gate, first.recordId),
      );
      expect(r.status, StoryWriteStatus.rejected);
      expect(r.error, 'currency');
      expect(
        (await port.goals(ownerA)).single.target,
        const Money(20000000, 'TRY'),
      );
    });

    test(
      'a change in the same currency keeps the name, undo restores it',
      () async {
        final gate = gateOf(db);
        final first = writeContext(gate, financeGoalKind);
        await kind.writer.write(
          one('Araba için 200.000 TL biriktirmek istiyorum'),
          first,
        );
        final r = await kind.writer.write(
          one('araba için 250.000 TL biriktirmek istiyorum'),
          _update(gate, first.recordId),
        );
        expect(r.status, StoryWriteStatus.applied);
        final g = (await port.goals(ownerA)).single;
        expect(g.name, 'Araba');
        expect(g.target, const Money(25000000, 'TRY'));
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerA)).status,
          UndoStatus.undone,
        );
        expect(
          (await port.goals(ownerA)).single.target,
          const Money(20000000, 'TRY'),
        );
      },
    );
  });

  group('one goal per name', () {
    test(
      'the saved goal is shown as the same; a second create is refused',
      () async {
        final gate = gateOf(db);
        await kind.writer.write(
          one('araba için 200.000 TL biriktirmek istiyorum'),
          writeContext(gate, financeGoalKind),
        );
        final existing = await kind.existingOn(ownerA, '2026-12-24');
        final again = one('ARABA için 300.000 TL biriktireceğim');
        expect(kind.same(again, existing.single), isTrue);
        final r = await kind.writer.write(
          again,
          writeContext(gate, financeGoalKind, key: 'story:in2:in2:0:0:1'),
        );
        expect(r.error, 'exists');
        expect(await port.goals(ownerA), hasLength(1));
      },
    );

    test('a retry of the same write is the same row', () async {
      final gate = gateOf(db);
      final c = writeContext(gate, financeGoalKind);
      final p = one('araba için 200.000 TL biriktirmek istiyorum');
      await kind.writer.write(p, c);
      final r = await kind.writer.write(p, c);
      expect(r.status, StoryWriteStatus.duplicate);
      expect(await port.goals(ownerA), hasLength(1));
    });

    test('a goal saved between check and write stops the write', () async {
      final late = _LatePort(port);
      final k = FinanceGoalKind(port: late, activeOwner: () => active);
      await port.put(
        ownerA,
        'other',
        const FinanceGoalRecord(
          id: 'other',
          name: 'araba',
          target: Money(100, 'TRY'),
        ),
        create: true,
      );
      final r = await k.writer.write(
        one('araba için 200.000 TL biriktirmek istiyorum'),
        writeContext(gateOf(db), financeGoalKind),
      );
      expect(r.status, StoryWriteStatus.failed);
      expect(await port.goals(ownerA), hasLength(1));
      expect(await journalOf(db), isEmpty);
    });

    test('an update of another goal is refused', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, financeGoalKind);
      await kind.writer.write(
        one('araba için 200.000 TL biriktirmek istiyorum'),
        first,
      );
      final r = await kind.writer.write(
        one('tatil için 50.000 TL biriktirmek istiyorum'),
        _update(gate, first.recordId),
      );
      expect(r.error, 'replaces');
    });

    test('two proposals of one name are the same thing', () {
      expect(
        kind.sameProposal(
          one('araba için 200.000 TL biriktirmek istiyorum'),
          one('Araba için 50.000 TL birikim hedefi'),
        ),
        isTrue,
      );
    });
  });

  group('gate, undo, two accounts', () {
    const t = 'araba için 200.000 TL biriktirmek istiyorum';

    for (final step in [
      TxStep.afterRead,
      TxStep.afterApply,
      TxStep.afterJournal,
    ]) {
      test('a cut at ${step.name} leaves nothing', () async {
        final gate = gateOf(
          db,
          cut: (s) {
            if (s == step) throw StateError('cut');
          },
        );
        final r = await kind.writer.write(
          one(t),
          writeContext(gate, financeGoalKind),
        );
        expect(r.status, StoryWriteStatus.failed);
        expect(await port.goals(ownerA), isEmpty);
        expect(await journalOf(db), isEmpty);
      });
    }

    test(
      'undo by the owner removes it; another owner changes nothing',
      () async {
        final gate = gateOf(db);
        final r = await kind.writer.write(
          one(t),
          writeContext(gate, financeGoalKind),
        );
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerB)).status,
          UndoStatus.foreignOwner,
        );
        expect(await port.goals(ownerA), hasLength(1));
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerA)).status,
          UndoStatus.undone,
        );
        expect(await port.goals(ownerA), isEmpty);
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerA)).status,
          UndoStatus.duplicate,
        );
        expect(await kind.totals.single.read(_q(ownerA)), {'goals': 0});
      },
    );

    test("A's story never writes into B's scope", () async {
      active = ownerB;
      final r = await kind.writer.write(
        one(t),
        writeContext(gateOf(db), financeGoalKind),
      );
      expect(r.status, StoryWriteStatus.foreignOwner);
      expect(await journalOf(db), isEmpty);
      expect(await port.goals(ownerA), isEmpty);
      expect(await port.goals(ownerB), isEmpty);
    });

    test("B's goals are never A's: not counted, not the same", () async {
      active = ownerB;
      await kind.writer.write(
        one(t),
        writeContext(gateOf(db), financeGoalKind, owner: ownerB),
      );
      expect(await kind.existingOn(ownerA, '2026-12-24'), isEmpty);
      expect(await kind.totals.single.read(_q(ownerA)), {'goals': 0});
    });

    test('the writer refuses what the validator refuses', () async {
      final r = await kind.writer.write(
        one('200.000 TL biriktirmek istiyorum'),
        writeContext(gateOf(db), financeGoalKind),
      );
      expect(r.status, StoryWriteStatus.rejected);
      expect(await journalOf(db), isEmpty);
    });

    test('no store bound: no write', () async {
      final r = await FinanceGoalKind().writer.write(
        one(t),
        writeContext(gateOf(db), financeGoalKind),
      );
      expect(r.status, StoryWriteStatus.noGate);
    });

    test('one journal row: no words in plain columns', () async {
      await kind.writer.write(
        one(t),
        writeContext(gateOf(db), financeGoalKind),
      );
      final j = await journalOf(db);
      expect(j, hasLength(1));
      expect(j.single['op'], 'create');
      expect(j.single['owner_ref'], ownerA);
      for (final e in j.single.entries) {
        if (e.key == 'inverse_enc') continue;
        expect('${e.value}', isNot(contains('araba')), reason: e.key);
        expect(
          '${e.value}',
          isNot(matches(RegExp(r'(?<!\d)(?:200000|20000000)(?:\.0+)?(?!\d)'))),
          reason: e.key,
        );
      }
    });
  });

  group('beside other kinds', () {
    test('a budget sentence is no goal, a goal sentence no budget', () {
      expect(all('market için aylık 5000 TL bütçe koy'), isEmpty);
      expect(
        proposeAll(
          BudgetKind(),
          inputOf('araba için 200.000 TL biriktirmek istiyorum'),
        ),
        isEmpty,
      );
    });

    test('the expense of the same story stays its own item', () {
      const t =
          'dün markete 300 TL harcadım ve araba için 200.000 TL '
          'biriktirmek istiyorum';
      final items = proposeStory(inputOf(t), [
        ExpenseKind(),
        kind,
      ], now: writtenAt);
      final kinds = [
        for (final i in items)
          for (final a in i.alternatives) a.proposal.kindId,
      ];
      expect(kinds, containsAll(['expense', financeGoalKind]));
    });
  });

  group('a goal keeps the currency it is told in', () {
    List<StripItem> read(String t) => proposeStory(
      inputOf(t, profileCurrency: 'USD'),
      [ExpenseKind(), kind],
      now: writtenAt,
    );
    for (final (t, code) in [
      ('save up 2000 EUR for a trip', 'EUR'),
      ('save up €2000 for a trip', 'EUR'),
      ('tatil için 2000 TL biriktirmek istiyorum', 'TRY'),
      ('save up 2000 USD for a trip', 'USD'),
    ]) {
      test('a dollar store takes it: $t', () {
        final i = read(t).single;
        expect(i.proposal.kindId, financeGoalKind, reason: 'read first');
        expect((i.proposal as FinanceGoalProposal).target, Money(200000, code));
        expect(i.canChoose, isTrue, reason: '${i.verdict.gaps}');
      });
    }

    test('an amount whose words name another currency stays blocked', () {
      final input = inputOf('save up 2000 EUR for a trip');
      final wrong = one(input.text, profile: 'USD').withField('name', 'trip');
      SourceVerdict check(ModelRow row) => checkModelRows(
        input.text,
        [row],
        reference: input.writtenAt,
        now: writtenAt,
        profileCurrency: 'USD',
        languageCode: 'en',
      );
      final row = kind.toModelRow(wrong);
      expect(check(row).isBlocked(0), isFalse);
      ModelRow as(String code, {required bool own}) => ModelRow(
        values: row.values,
        money: true,
        currency: code,
        ownCurrency: own,
        names: row.names,
        checkDay: false,
      );
      expect(check(as('GBP', own: true)).isBlocked(0), isTrue);
      expect(
        check(as('EUR', own: false)).isBlocked(0),
        isTrue,
        reason: 'a store of one currency refuses it as before',
      );
    });

    test('its amount can be changed, the currency stays its own', () {
      final p = one(
        'save up 2000 EUR for a trip',
        profile: 'USD',
      ).withField('amount', const Money(250000, 'EUR'));
      SourceVerdict check(ModelRow row) => checkModelRows(
        'save up 2000 EUR for a trip',
        [row],
        reference: writtenAt,
        now: writtenAt,
        profileCurrency: 'USD',
        languageCode: 'en',
      );
      final row = kind.toModelRow(p);
      expect(row.values.single.value, 2500);
      expect(check(row).isBlocked(0), isFalse);
      final other = kind.toModelRow(
        p.withField('amount', const Money(250000, 'GBP')),
      );
      expect(check(other).isBlocked(0), isTrue);
      const two = 'Save up 2000 EUR for a trip. I paid 12 USD for lunch.';
      expect(
        checkModelRows(
          two,
          [row],
          reference: writtenAt,
          now: writtenAt,
          profileCurrency: 'USD',
          languageCode: 'en',
        ).isBlocked(0),
        isFalse,
        reason: 'the other sentence is not about the goal',
      );
      expect(
        checkModelRows(
          'save up 2000 EUR for a trip, I paid 12 USD for lunch',
          [row],
          reference: writtenAt,
          now: writtenAt,
          profileCurrency: 'USD',
          languageCode: 'en',
        ).isBlocked(0),
        isFalse,
      );
      final asTold = proposeStory(
        inputOf(two, profileCurrency: 'USD'),
        [ExpenseKind(), kind],
        now: writtenAt,
      ).firstWhere((i) => i.proposal.kindId == financeGoalKind);
      expect(asTold.canChoose, isTrue, reason: '${asTold.verdict.gaps}');
      final foreign = kind.toModelRow(
        p.withField('amount', const Money(1200, 'EUR')),
      );
      expect(
        checkModelRows(
          two,
          [foreign],
          reference: writtenAt,
          now: writtenAt,
          profileCurrency: 'USD',
          languageCode: 'en',
        ).isBlocked(0),
        isTrue,
        reason: '12 is told in dollars',
      );
    });

    test('no caffeine and no payment of another sentence before it', () {
      String first(String t) => proposeStory(
        inputOf(t, profileCurrency: 'USD'),
        [MeasureKind(), ExpenseKind(), kind],
        now: writtenAt,
      ).first.proposal.kindId;
      expect(first('save up for a coffee machine'), financeGoalKind);
      expect(
        first('Save up 2000 EUR for a trip. I bought milk.'),
        financeGoalKind,
      );
    });

    test('a payment stays a payment first', () {
      expect(
        read('I paid 2000 EUR to save up for a trip').first.proposal.kindId,
        'expense',
      );
    });
  });

  group('off', () {
    test('release off; listed once; reads plan and record parts', () {
      expect(kind.release, KindRelease.off);
      expect(kinds072().map((k) => k.id), [financeGoalKind]);
      expect(kind.routes, {MessageRoute.plan, MessageRoute.record});
      expect(kind.replaces, isEmpty);
      expect(
        StoryKinds.liveFrom(sliceOn: true, listed: () => [kind]).all,
        isEmpty,
      );
      expect(
        StoryKinds.liveFrom(
          sliceOn: false,
          listed: () => throw StateError('list read'),
        ).all,
        isEmpty,
      );
    });

    test('the model path gives no goal', () {
      final ctx = contextOf(inputOf('araba için 200.000 TL biriktir'));
      expect(kind.fromModel(const {'kind': financeGoalKind}, 0, ctx), isNull);
    });
  });

  group('two saved names that differ only by a mark or a dot', () {
    for (final (older, newer) in [('Kar', 'Kâr'), ('kır', 'kir')]) {
      test('$older and $newer: each is met by its own spelling', () async {
        for (final (id, name) in [('old', older), ('new', newer)]) {
          await port.put(
            ownerA,
            id,
            FinanceGoalRecord(
              id: id,
              name: name,
              target: const Money(100000, 'TRY'),
            ),
            create: true,
          );
        }
        for (final (id, name) in [('old', older), ('new', newer)]) {
          final twin = await savedTwin(
            kind,
            one(
              'araba için 200.000 TL biriktirmek istiyorum',
            ).withField('name', name),
            ownerA,
          );
          expect(twin?.recordId, id, reason: name);
        }
      });
    }
  });

  test('a goal typed in capitals keeps its circumflex', () async {
    for (final name in ['Kağıt', 'Kâğıt']) {
      await port.put(
        ownerA,
        name,
        FinanceGoalRecord(
          id: name,
          name: name,
          target: const Money(100000, 'TRY'),
        ),
        create: true,
      );
    }
    for (final (said, id) in [('KÂĞIT', 'Kâğıt'), ('kâğit', 'Kâğıt')]) {
      final twin = await savedTwin(
        kind,
        one(
          'araba için 200.000 TL biriktirmek istiyorum',
        ).withField('name', said),
        ownerA,
      );
      expect(twin?.recordId, id, reason: said);
    }
  });
}

KindWriteContext _update(JournaledWriter gate, String recordId) =>
    KindWriteContext(
      ownerRef: ownerA,
      key: 'story:in9:in9:0:0:1',
      recordId: recordId,
      source: WriteSource.chat,
      occurredAt: writtenAt,
      gate: gate,
      op: WriteOp.update,
      replaces: recordId,
    );

int _scale(String currency) {
  var s = 1;
  for (var i = 0; i < minorDigitsOf(currency); i++) {
    s *= 10;
  }
  return s;
}

/// The first read finds nothing (a goal saved between check and write).
class _LatePort implements FinanceGoalPort {
  _LatePort(this.inner);
  final FinanceGoalPort inner;
  var reads = 0;

  @override
  Future<List<FinanceGoalRecord>> goals(String ownerRef) async =>
      reads++ == 0 ? const [] : inner.goals(ownerRef);

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    FinanceGoalRecord row, {
    required bool create,
  }) => inner.put(ownerRef, recordId, row, create: create);
}

/// The second read finds the goal in another currency (changed between
/// the check and the write).
class _SwapPort implements FinanceGoalPort {
  _SwapPort(this.inner);
  final FinanceGoalPort inner;
  var reads = 0;

  @override
  Future<List<FinanceGoalRecord>> goals(String ownerRef) async {
    final g = await inner.goals(ownerRef);
    if (reads++ == 0) return g;
    return [
      for (final x in g)
        FinanceGoalRecord(
          id: x.id,
          name: x.name,
          target: Money(x.target.minor, 'USD'),
        ),
    ];
  }

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    FinanceGoalRecord row, {
    required bool create,
  }) => inner.put(ownerRef, recordId, row, create: create);
}

TotalQuery _q(String owner) =>
    TotalQuery(ownerRef: owner, day: '2026-12-24', period: TotalPeriod.month);
