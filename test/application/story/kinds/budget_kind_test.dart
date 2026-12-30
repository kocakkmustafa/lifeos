// L2-071: a budget from chat. One budget per period and category, real
// spending apart, money never guessed (requests/L2-062.md section 6).
// Synthetic values only.
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/application/story/kinds/kinds_071.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'finance_story_support.dart';

/// The budget table of the finance family, read the way the budget screen
/// reads it (owner, not deleted).
class _Port implements FinanceBudgetPort {
  _Port(this.db);
  final AppDatabase db;

  @override
  Future<List<BudgetRecord>> budgets(String ownerRef) async => [
    for (final r
        in await (db.select(db.financeBudgets)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull()))
            .get())
      BudgetRecord(
        id: r.id,
        category: r.category,
        limit: Money((r.monthlyLimit * _scale(r.currency)).round(), r.currency),
      ),
  ];

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    BudgetRecord row, {
    required bool create,
  }) async {
    final digits = _scale(row.limit.currency);
    final now = DateTime.utc(2026, 12, 23);
    if (create) {
      await db
          .into(db.financeBudgets)
          .insert(
            FinanceBudgetsCompanion.insert(
              id: recordId,
              ownerRef: Value(ownerRef),
              category: row.category,
              monthlyLimit: row.limit.minor / digits,
              currency: Value(row.limit.currency),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (db.update(db.financeBudgets)
            ..where((t) => t.id.equals(recordId))
            ..where((t) => t.ownerRef.equals(ownerRef)))
          .write(
            FinanceBudgetsCompanion(
              monthlyLimit: Value(row.limit.minor / digits),
              currency: Value(row.limit.currency),
              updatedAt: Value(now),
            ),
          );
    }
  }
}

/// Sentence -> (category, minor, currency, period), exactly as written.
const _sentences = <String, (String, int, String, String)>{
  'market için aylık 5000 TL bütçe koy': ('market', 500000, 'TRY', 'month'),
  'market bütçem aylık 5000 TL olsun': ('market', 500000, 'TRY', 'month'),
  'set a monthly grocery budget of \$400': ('grocery', 40000, 'USD', 'month'),
  'my monthly budget for groceries is 400 dollars': (
    'groceries',
    40000,
    'USD',
    'month',
  ),
  'budget 400 a month for fuel': ('fuel', 40000, 'TRY', 'month'),
  'presupuesto mensual de 300 € para comida': ('comida', 30000, 'EUR', 'month'),
  'monatliches Budget für Lebensmittel 300 €': (
    'Lebensmittel',
    30000,
    'EUR',
    'month',
  ),
};

/// (sentence, category, amount words, period words, profile currency).
const _worded = [
  ('market için aylık 5000 TL bütçe koy', 'market', '5000 TL', 'aylık', 'TRY'),
  ('market bütçem aylık 5000 TL olsun', 'market', '5000 TL', 'aylık', 'TRY'),
  ('kira bütçem aylık 15000 TL olsun', 'kira', '15000 TL', 'aylık', 'TRY'),
  ('yakıt için aylık 3000 TL bütçe', 'yakıt', '3000 TL', 'aylık', 'TRY'),
  ('eğlence bütçesi aylık 2000 TL', 'eğlence', '2000 TL', 'aylık', 'TRY'),
  ('giyim bütçem her ay 1500 TL olsun', 'giyim', '1500 TL', 'her ay', 'TRY'),
  ('kafe için aylık 800 TL bütçe ayarla', 'kafe', '800 TL', 'aylık', 'TRY'),
  ('ulaşım bütçesi aylık 1200 TL olsun', 'ulaşım', '1200 TL', 'aylık', 'TRY'),
  ('fatura için aylık 4000 TL bütçe', 'fatura', '4000 TL', 'aylık', 'TRY'),
  ('hediye bütçem aylık 1000 TL', 'hediye', '1000 TL', 'aylık', 'TRY'),
  (
    'set a monthly grocery budget of \$400',
    'grocery',
    '\$400',
    'monthly',
    'USD',
  ),
  (
    'my monthly budget for groceries is 400 dollars',
    'groceries',
    '400 dollars',
    'monthly',
    'USD',
  ),
  ('budget 400 a month for fuel', 'fuel', '400', 'a month', 'USD'),
  ('monthly coffee budget \$60', 'coffee', '\$60', 'monthly', 'USD'),
  (
    'set a \$300 monthly budget for dining',
    'dining',
    '\$300',
    'monthly',
    'USD',
  ),
  ('monthly rent budget of \$900', 'rent', '\$900', 'monthly', 'USD'),
  ('my gym budget is \$50 a month', 'gym', '\$50', 'a month', 'USD'),
  ('monthly budget for travel \$200', 'travel', '\$200', 'monthly', 'USD'),
  ('set a pet budget of \$120 per month', 'pet', '\$120', 'per month', 'USD'),
  ('monthly gift budget 100 dollars', 'gift', '100 dollars', 'monthly', 'USD'),
];

/// Joined letter, plain letter, and the letter with a separate mark.
const _circumflexPairs = [('Kâğıt', 'Kağıt'), ('Kağıt', 'Ka\u0302ğıt')];

void main() {
  late AppDatabase db;
  late _Port port;
  late BudgetKind kind;
  var active = ownerA;

  setUp(() {
    db = memoryDb();
    port = _Port(db);
    active = ownerA;
    kind = BudgetKind(port: port, activeOwner: () => active);
  });
  tearDown(() => db.close());

  BudgetProposal one(String text, {String? profile = 'TRY'}) {
    final ps = proposeAll(kind, inputOf(text, profileCurrency: profile));
    expect(ps, hasLength(1), reason: text);
    return ps.single as BudgetProposal;
  }

  List<FieldProblem> problems(String text) =>
      kind.validate(one(text), contextOf(inputOf(text)));

  group('every value has its exact words (10 tr, 10 en)', () {
    for (final (t, cat, amount, period, cur) in _worded) {
      test(t, () {
        final input = inputOf(t, profileCurrency: cur);
        final p = one(t, profile: cur);
        expectSourced(p, t, {
          'category': cat,
          'amount': amount,
          'period': period,
        });
        expect(p.period, budgetMonth);
        expect(kind.validate(p, contextOf(input)), isEmpty);
        expect(checkOf(kind, p, input).canSave(0), isTrue);
      });
    }
  });

  test('a fix is validated again', () {
    const t = 'market bütçem 5000 TL olsun';
    final ctx = contextOf(inputOf(t));
    final p = one(t);
    expect(
      kind.validate(p, ctx),
      contains(const FieldProblem('period', 'asked')),
    );
    final fixed = p.withField('period', budgetMonth);
    expect(kind.validate(fixed, ctx), isEmpty);
    expect(
      kind.validate(fixed.withField('period', 'week'), ctx),
      contains(const FieldProblem('period', 'unsupported')),
    );
    expect(
      kind.validate(fixed.withField('category', 'all'), ctx),
      contains(const FieldProblem('category', 'invalid')),
    );
  });

  group('proposals and sources', () {
    for (final MapEntry(key: text, value: (cat, minor, cur, period))
        in _sentences.entries) {
      test(text, () {
        // The person's own currency: the profile.
        final p = one(text, profile: cur);
        expect(p.category, cat);
        expect(p.limit, Money(minor, cur));
        expect(p.period, period);
        for (final f in p.fields) {
          expect(f.hasSource, isTrue, reason: f.key);
        }
        expect(p.field('category')!.span!.of(text), cat);
        expect(
          kind.validate(p, contextOf(inputOf(text, profileCurrency: cur))),
          isEmpty,
        );
        expect(
          checkOf(kind, p, inputOf(text, profileCurrency: cur)).canSave(0),
          isTrue,
        );
      });
    }

    test('a currency other than the profile is held by the check', () {
      const t = 'set a monthly grocery budget of \$400';
      final p = one(t);
      expect(p.limit, const Money(40000, 'USD'));
      expect(checkOf(kind, p, inputOf(t)).canSave(0), isFalse);
    });

    test('a plain number takes the profile currency by name', () {
      final p = one('budget 400 a month for fuel');
      expect(p.field('amount')!.conversion, SourceConversion.profileCurrency);
      expect(
        one('market bütçem aylık 5000 TL olsun').field('amount')!.conversion,
        SourceConversion.asWritten,
      );
    });
  });

  group('the category is the right word, or asked', () {
    for (final (t, cat) in [
      ('tasarruf için market bütçemi aylık 4000 TL yapıyorum', 'market'),
      ('bu ay için market bütçem aylık 4000 TL', 'market'),
      ('my grocery budget for next month is \$400', 'grocery'),
      ('set an eating out budget of \$200 a month', null),
      ('dışarıda yemek için aylık 2000 TL bütçe', null),
      ('set a \$200 monthly budget for eating out', null),
      ('presupuesto mensual de 300 € para comida rápida', null),
      ('monthly budget for food and drinks \$400', null),
      ('presupuesto mensual de 300 € para comida y bebida', null),
    ]) {
      test(t, () => expect(one(t).category, cat));
    }
  });

  group('asked, never guessed', () {
    test('no period written: the period is asked', () {
      const t = 'market bütçem 5000 TL olsun';
      expect(one(t).period, isNull);
      expect(problems(t), contains(const FieldProblem('period', 'asked')));
    });

    test('another period is shown but cannot be chosen; never converted', () {
      const t = 'haftalık market bütçesi 1000 TL';
      final p = one(t);
      expect(p.period, 'week');
      expect(p.limit, const Money(100000, 'TRY'));
      expect(
        problems(t),
        contains(const FieldProblem('period', 'unsupported')),
      );
    });

    test('two periods: asked', () {
      expect(one('weekly or monthly grocery budget of \$400').period, isNull);
    });

    test('no profile and no mark: the amount is asked', () {
      final p = one('budget 400 a month for fuel', profile: null);
      expect(p.limit, isNull);
      expect(p.field('amount')!.asked, isTrue);
    });

    test('an unknown mark or an unclear number: asked', () {
      expect(one('monthly budget for fuel 400 rub').limit, isNull);
      expect(one('aylık market bütçesi 10.99 TL').limit, isNull);
    });

    test('no category named: asked', () {
      const t = 'aylık bütçem 5000 TL';
      expect(one(t).category, isNull);
      expect(problems(t), contains(const FieldProblem('category', 'asked')));
    });

    for (final t in [
      'market bütçesi koyma',
      "don't set a grocery budget",
      'no budget for groceries',
      'market bütçesini sil',
      'Starbucks kahve 90 TL',
    ]) {
      test('no budget: $t', () {
        expect(proposeAll(kind, inputOf(t)), isEmpty);
      });
    }

    test('a question never reaches the kind', () {
      final ctx = contextOf(inputOf('market bütçem ne kadar?'));
      expect(ctx.parts.every((p) => !kindReads(kind, p.route)), isTrue);
    });
  });

  group('real spending stays apart', () {
    for (final t in [
      'I spent \$300 of my monthly grocery budget',
      'aylık market bütçemi 3200 TL ile aştım',
      'market bütçesini aylık 500 TL artır',
      'increase my monthly grocery budget by \$50',
      'I have \$120 left in my monthly grocery budget',
      'I used \$300 of my monthly grocery budget',
      'me quedan 100 € del presupuesto mensual para comida',
      'noch 100 € übrig im monatlichen Budget für Lebensmittel',
      'aylık market bütçemde 500 TL kaldı',
    ]) {
      test('a spend or a change is no limit: $t', () {
        final ps = proposeAll(kind, inputOf(t));
        for (final p in ps.cast<BudgetProposal>()) {
          expect(p.limit, isNull, reason: t);
        }
      });
    }

    test('a sentence end is no ordinal: the spend after it is no limit', () {
      const t = 'monthly grocery budget 400. I spent 120';
      final p = one(t);
      expect(p.limit, const Money(40000, 'TRY'));
      expect(p.span.of(t), isNot(contains('120')));
    });

    test('a spend told beside it is never the limit', () {
      const t = 'market bütçem aylık 5000 TL, bu ay 3200 TL harcadım';
      final ps = proposeAll(kind, inputOf(t));
      expect(ps, hasLength(1));
      final p = ps.single as BudgetProposal;
      expect(p.limit, const Money(500000, 'TRY'));
      expect(p.span.of(t), isNot(contains('3200')));
    });

    test('two amounts in the budget words: the limit is asked', () {
      final p = one('monthly grocery budget 400 dollars or 500 dollars');
      expect(p.limit, isNull);
    });

    test('the expense of the same story stays its own item', () {
      const t = 'market bütçem aylık 5000 TL, bu ay 3200 TL harcadım';
      final items = proposeStory(inputOf(t), [
        ExpenseKind(),
        kind,
      ], now: writtenAt);
      final kinds = [
        for (final i in items)
          for (final a in i.alternatives) a.proposal.kindId,
      ];
      expect(kinds, containsAll(['expense', budgetKind]));
    });

    test('a budget write leaves the movements untouched', () async {
      final gate = gateOf(db);
      const t = 'market için aylık 5000 TL bütçe koy';
      final r = await kind.writer.write(one(t), writeContext(gate, budgetKind));
      expect(r.status, StoryWriteStatus.applied);
      expect(await db.select(db.financeTransactions).get(), isEmpty);
      expect(await kind.totals.single.read(_q(ownerA)), {
        'budgets': 1,
        'TRY': 500000,
      });
    });
  });

  group('one budget per period and category', () {
    const t = 'market için aylık 5000 TL bütçe koy';

    test(
      'a saved budget of the category is that budget, not a second',
      () async {
        final gate = gateOf(db);
        await kind.writer.write(one(t), writeContext(gate, budgetKind));
        final saved = await kind.existingOn(ownerA, '2026-12-23');
        expect(saved, hasLength(1));
        expect(saved.single.summary, 'market · 5000.00 TRY / month');
        expect(
          kind.same(one('MARKET bütçem aylık 4000 TL olsun'), saved.single),
          isTrue,
        );
        expect(
          kind.same(one('aylık yakıt bütçem 900 TL'), saved.single),
          isFalse,
        );
        // A second create of the category is refused; nothing changes.
        final again = await kind.writer.write(
          one('Market için aylık 4000 TL bütçe'),
          writeContext(gate, budgetKind, key: 'story:in2:in2:0:0:1'),
        );
        expect(again.status, StoryWriteStatus.rejected);
        expect(await port.budgets(ownerA), hasLength(1));
        expect((await port.budgets(ownerA)).single.limit.minor, 500000);
      },
    );

    test('replace changes exactly that budget, and undo restores it', () async {
      final gate = gateOf(db);
      final first = await kind.writer.write(
        one(t),
        writeContext(gate, budgetKind),
      );
      final id = first.recordId!;
      final r = await kind.writer.write(
        one('MARKET bütçem aylık 4000 TL olsun'),
        KindWriteContext(
          ownerRef: ownerA,
          key: 'story:in2:in2:0:0:1:replace',
          recordId: id,
          source: WriteSource.chat,
          occurredAt: writtenAt,
          gate: gate,
          op: WriteOp.update,
          replaces: id,
        ),
      );
      expect(r.status, StoryWriteStatus.applied);
      final rows = await port.budgets(ownerA);
      expect(rows, hasLength(1));
      expect(rows.single.limit, const Money(400000, 'TRY'));
      // The saved spelling stays: the screen matches spending by it.
      expect(rows.single.category, 'market');
      final u = await gate.undo(r.journalId!, ownerRef: ownerA);
      expect(u.status, UndoStatus.undone);
      expect((await port.budgets(ownerA)).single.limit.minor, 500000);
    });

    test('an update of another category is refused', () async {
      final gate = gateOf(db);
      final first = await kind.writer.write(
        one(t),
        writeContext(gate, budgetKind),
      );
      final r = await kind.writer.write(
        one('aylık yakıt bütçem 900 TL'),
        KindWriteContext(
          ownerRef: ownerA,
          key: 'k2',
          recordId: first.recordId!,
          source: WriteSource.chat,
          occurredAt: writtenAt,
          gate: gate,
          op: WriteOp.update,
          replaces: first.recordId,
        ),
      );
      expect(r.status, StoryWriteStatus.rejected);
      expect((await port.budgets(ownerA)).single.category, 'market');
    });

    test('a retry of the same write is the same row', () async {
      final gate = gateOf(db);
      final a = await kind.writer.write(one(t), writeContext(gate, budgetKind));
      final b = await kind.writer.write(one(t), writeContext(gate, budgetKind));
      expect(a.status, StoryWriteStatus.applied);
      expect(b.status, StoryWriteStatus.duplicate);
      expect(await port.budgets(ownerA), hasLength(1));
    });

    test('a budget saved between check and write stops the write', () async {
      final gate = gateOf(db);
      await kind.writer.write(one(t), writeContext(gate, budgetKind));
      final late = BudgetKind(port: _LatePort(port), activeOwner: () => active);
      final r = await late.writer.write(
        one('market bütçem aylık 4000 TL olsun'),
        writeContext(gate, budgetKind, key: 'story:in4:in4:0:0:1'),
      );
      expect(r.status, StoryWriteStatus.failed);
      final rows = await port.budgets(ownerA);
      expect(rows, hasLength(1));
      expect(rows.single.limit.minor, 500000);
    });

    test('dotted and dotless i are one category', () async {
      final gate = gateOf(db);
      await kind.writer.write(
        one('içki için aylık 900 TL bütçe'),
        writeContext(gate, budgetKind),
      );
      final saved = await kind.existingOn(ownerA, '2026-12-23');
      expect(kind.same(one('İÇKİ bütçem aylık 800 TL'), saved.single), isTrue);
    });

    test('a category is the same with and without the circumflex', () {
      final p = one('market bütçem aylık 5000 TL olsun');
      for (final (saved, said) in _circumflexPairs) {
        final a = p.withField('category', saved);
        final b = p.withField('category', said);
        expect(kind.sameProposal(a, b), isTrue, reason: said);
      }
    });

    test('two proposals of one category are the same thing', () {
      expect(
        kind.sameProposal(
          one('market bütçem aylık 5000 TL olsun'),
          one('Market için aylık 5000 TL bütçe'),
        ),
        isTrue,
      );
    });
  });

  group('gate, undo, two accounts', () {
    const t = 'market için aylık 5000 TL bütçe koy';

    // afterOutbox comes only with a sync outbox, which a budget write has not.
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
          writeContext(gate, budgetKind),
        );
        expect(r.status, StoryWriteStatus.failed);
        expect(await port.budgets(ownerA), isEmpty);
        expect(await journalOf(db), isEmpty);
      });
    }

    test(
      'undo by the owner removes it; another owner changes nothing',
      () async {
        final gate = gateOf(db);
        final r = await kind.writer.write(
          one(t),
          writeContext(gate, budgetKind),
        );
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerB)).status,
          UndoStatus.foreignOwner,
        );
        expect(await port.budgets(ownerA), hasLength(1));
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerA)).status,
          UndoStatus.undone,
        );
        expect(await port.budgets(ownerA), isEmpty);
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerA)).status,
          UndoStatus.duplicate,
        );
        expect(await kind.totals.single.read(_q(ownerA)), {'budgets': 0});
      },
    );

    test("A's story never writes into B's scope", () async {
      final gate = gateOf(db);
      active = ownerB;
      final r = await kind.writer.write(one(t), writeContext(gate, budgetKind));
      expect(r.status, StoryWriteStatus.foreignOwner);
      expect(await journalOf(db), isEmpty);
      expect(await port.budgets(ownerA), isEmpty);
      expect(await port.budgets(ownerB), isEmpty);
    });

    test("B's budgets are never A's: not counted, not the same", () async {
      final gate = gateOf(db);
      active = ownerB;
      await kind.writer.write(
        one(t),
        writeContext(gate, budgetKind, owner: ownerB),
      );
      expect(await kind.existingOn(ownerA, '2026-12-23'), isEmpty);
      expect(await kind.totals.single.read(_q(ownerA)), {'budgets': 0});
    });

    test('the writer refuses what the validator refuses', () async {
      final gate = gateOf(db);
      final r = await kind.writer.write(
        one('market bütçem 5000 TL olsun'),
        writeContext(gate, budgetKind),
      );
      expect(r.status, StoryWriteStatus.rejected);
      expect(await journalOf(db), isEmpty);
    });

    test('no store bound: no write', () async {
      final r = await BudgetKind().writer.write(
        one(t),
        writeContext(gateOf(db), budgetKind),
      );
      expect(r.status, StoryWriteStatus.noGate);
    });

    test('currencies are never summed together', () async {
      final gate = gateOf(db);
      await kind.writer.write(one(t), writeContext(gate, budgetKind));
      await kind.writer.write(
        one('set a monthly fuel budget of \$400'),
        writeContext(gate, budgetKind, key: 'story:in3:in3:0:0:1'),
      );
      expect(await kind.totals.single.read(_q(ownerA)), {
        'budgets': 2,
        'TRY': 500000,
        'USD': 40000,
      });
    });
  });

  group('off', () {
    test('release off; listed once; reads plan and record parts', () {
      expect(kind.release, KindRelease.off);
      expect(kinds071().map((k) => k.id), [budgetKind]);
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

    test(
      'one journal row: kind, create, owner; no words in plain columns',
      () async {
        final gate = gateOf(db);
        await kind.writer.write(
          one('market için aylık 5000 TL bütçe koy'),
          writeContext(gate, budgetKind),
        );
        final j = await journalOf(db);
        expect(j, hasLength(1));
        expect(j.single['kind'], budgetKind);
        expect(j.single['op'], 'create');
        expect(j.single['owner_ref'], ownerA);
        expect(j.single['status'], 'applied');
        for (final e in j.single.entries) {
          if (e.key == 'inverse_enc') continue;
          expect('${e.value}', isNot(contains('market')), reason: e.key);
        }
      },
    );

    test('the model path gives no budget', () {
      final ctx = contextOf(inputOf('market bütçem aylık 5000 TL olsun'));
      expect(kind.fromModel(const {'kind': budgetKind}, 0, ctx), isNull);
    });
  });

  group('two saved names that differ only by a mark or a dot', () {
    for (final (older, newer) in [('Kar', 'Kâr'), ('kır', 'kir')]) {
      test('$older and $newer: each is met by its own spelling', () async {
        for (final (id, name) in [('old', older), ('new', newer)]) {
          await port.put(
            ownerA,
            id,
            BudgetRecord(
              id: id,
              category: name,
              limit: const Money(100000, 'TRY'),
            ),
            create: true,
          );
        }
        for (final (id, name) in [('old', older), ('new', newer)]) {
          final twin = await savedTwin(
            kind,
            one(
              'market bütçem aylık 5000 TL olsun',
            ).withField('category', name),
            ownerA,
          );
          expect(twin?.recordId, id, reason: name);
        }
      });
    }
  });
}

int _scale(String currency) {
  var s = 1;
  for (var i = 0; i < minorDigitsOf(currency); i++) {
    s *= 10;
  }
  return s;
}

/// The first read finds nothing (a budget saved between check and write).
class _LatePort implements FinanceBudgetPort {
  _LatePort(this.inner);
  final FinanceBudgetPort inner;
  var reads = 0;

  @override
  Future<List<BudgetRecord>> budgets(String ownerRef) async =>
      reads++ == 0 ? const [] : inner.budgets(ownerRef);

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    BudgetRecord row, {
    required bool create,
  }) => inner.put(ownerRef, recordId, row, create: create);
}

TotalQuery _q(String owner) =>
    TotalQuery(ownerRef: owner, day: '2026-12-23', period: TotalPeriod.month);
