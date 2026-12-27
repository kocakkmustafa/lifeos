// L2-080 — the finance kinds in the history: the shared walk (read, correct,
// delete, undo, guest, another owner) and what is special to money: a name
// another record has, an amount that is not rounded by a rename, a rule that
// is no double of itself. Invented values only.
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/kinds_070.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import 'story_binding_harness.dart';
import 'story_history_kind_cases.dart';

String? _text(Iterable<String> rows) => rows.isEmpty ? null : rows.join(';');

void main() {
  historyKindTests([
    HistoryKindCase(
      name: 'budget',
      said: const {
        'change the grocery budget to 450.50 USD': {
          'amount': Money(45050, 'USD'),
        },
        'change the name of grocery to market': {'category': 'market'},
      },
      kinds: () => [BudgetKind()],
      save: (h, k, o) =>
          saveText(h, k, o, 'set a monthly grocery budget of 400 USD'),
      fields: const {'category': 'grocery', 'amount': Money(40000, 'USD')},
      fix: const {'category': 'market', 'amount': Money(45050, 'USD')},
      store: (h, o) async => _text([
        for (final b in await FinancePlanningRepository(h.db).getBudgets())
          '${b.category} ${b.monthlyLimit} ${b.currency}',
      ]),
    ),
    HistoryKindCase(
      name: 'savings goal',
      said: const {
        'change the car goal to 6000 USD': {'amount': Money(600000, 'USD')},
        'change the name of car to boat': {'name': 'boat'},
      },
      kinds: () => [FinanceGoalKind()],
      save: (h, k, o) => saveText(h, k, o, 'save up 5000 USD for a car'),
      fields: const {'name': 'car', 'amount': Money(500000, 'USD')},
      fix: const {'name': 'boat', 'amount': Money(600000, 'USD')},
      store: (h, o) async => _text([
        for (final g in await FinancePlanningRepository(h.db).getGoals())
          '${g.name} ${g.targetAmount} ${g.currentAmount} ${g.currency}',
      ]),
    ),
    HistoryKindCase(
      name: 'subscription',
      said: const {
        'change Netflix to 15 USD a month': {'amount': Money(1500, 'USD')},
        'change Netflix to Netflix family': {'name': 'Netflix family'},
      },
      kinds: () => [SubscriptionKind()],
      save: (h, k, o) =>
          saveText(h, k, o, 'my Netflix subscription is 10 USD a month'),
      fields: const {
        'name': 'Netflix',
        'amount': Money(1000, 'USD'),
        'period': 'monthly',
        'next': null,
      },
      fix: const {
        'name': 'Netflix family',
        'amount': Money(1500, 'USD'),
        'period': 'yearly',
        'next': '2027-01-10',
      },
      store: (h, o) async => _text([
        for (final s in await FinancePlanningRepository(
          h.db,
        ).getSubscriptions())
          '${s.title} ${s.amount} ${s.period} ${s.nextChargeDate} ${s.kind}',
      ]),
    ),
    HistoryKindCase(
      name: 'holding',
      said: const {
        'change ACME to 12 shares': {'quantity': Quantity(12, 'unit')},
      },
      kinds: () => [PortfolioKind()],
      save: (h, k, o) =>
          saveText(h, k, o, 'I have 10 shares of ACME worth 500 USD'),
      fields: const {
        'name': 'ACME',
        'quantity': Quantity(10, 'unit'),
        'amount': Money(50000, 'USD'),
        'role': 'value',
      },
      fix: const {'name': 'ACME Corp', 'quantity': Quantity(12, 'unit')},
      store: (h, o) async => _text([
        for (final a in await FinancePlanningRepository(h.db).getAssets())
          '${a.assetName} ${a.assetType} ${a.quantity} ${a.avgPrice} '
              '${a.currentValueOverride}',
      ]),
    ),
    HistoryKindCase(
      name: 'category rule',
      said: const {
        'change the name of coffee to espresso': {'pattern': 'espresso'},
      },
      kinds: kinds070,
      save: (h, k, o) =>
          saveText(h, k, o, 'always put coffee in the food category'),
      fields: const {'pattern': 'coffee', 'category': 'food'},
      fix: const {'pattern': 'espresso'},
      store: (h, o) async =>
          _text([for (final r in FinanceRulesService().all()) '${r.toMap()}']),
    ),
  ]);

  group('special to money:', () {
    final h = StoryBindingHarness();
    setUp(h.setUp);
    tearDown(h.tearDown);
    const a = storyBindingOwnerA;

    StoryHistory history(StoryKinds kinds) => StoryHistory(
      kinds: kinds,
      index: StoryHistoryIndexes.current!,
      journal: StoryJournalLookups.current!,
      activeOwner: () => a,
    );

    test('a name another budget has is refused, both stay', () async {
      final kinds = StoryKinds.forTest([BudgetKind()]);
      await saveText(h, kinds, a, 'set a monthly grocery budget of 400 USD');
      final port = FinanceBudgetPorts.current!;
      await port.put(
        a,
        'other',
        const BudgetRecord(
          id: 'other',
          category: 'Travel',
          limit: Money(100, 'USD'),
        ),
        create: true,
      );
      final r = (await history(kinds).list(a)).single;
      final fix = await history(kinds).correct(
        r,
        const {'category': 'travel'},
        ownerRefNow: a,
        actionId: 'x',
        now: h.now,
      );
      expect(fix.status, HistoryStatus.rejected);
      expect(
        {for (final b in await port.budgets(a)) b.category},
        {'grocery', 'Travel'},
      );
    });

    test('a record whose name is double already takes another value', () async {
      final kinds = StoryKinds.forTest([BudgetKind()]);
      await saveText(h, kinds, a, 'set a monthly grocery budget of 400 USD');
      final port = FinanceBudgetPorts.current!;
      await port.put(
        a,
        'other',
        const BudgetRecord(
          id: 'other',
          category: 'Grocery',
          limit: Money(100, 'USD'),
        ),
        create: true,
      );
      final r = (await history(kinds).list(a)).single;
      final fix = await history(kinds).correct(
        r,
        const {'amount': Money(50000, 'USD')},
        ownerRefNow: a,
        actionId: 'x',
        now: h.now,
      );
      expect(fix.status, HistoryStatus.applied);
      expect(
        {for (final b in await port.budgets(a)) b.id: b.limit.minor},
        {r.recordId: 50000, 'other': 100},
      );
    });

    test('a correction in another currency writes nothing', () async {
      final kinds = StoryKinds.forTest([FinanceGoalKind()]);
      await saveText(h, kinds, a, 'save up 5000 USD for a car');
      final r = (await history(kinds).list(a)).single;
      final fix = await history(kinds).correct(
        r,
        const {'amount': Money(7000, 'EUR')},
        ownerRefNow: a,
        actionId: 'x',
        now: h.now,
      );
      expect(fix.written, isFalse);
      expect(
        (await FinanceGoalPorts.current!.goals(a)).single.target,
        const Money(500000, 'USD'),
      );
    });

    test('a rename never rounds the price of a unit', () async {
      final kinds = StoryKinds.forTest([PortfolioKind()]);
      await saveText(h, kinds, a, 'I have 10 shares of ACME worth 500 USD');
      final id = (await FinancePortfolioPorts.current!.holdings(a)).single.id;
      await (h.db.update(h.db.assets)..where((t) => t.id.equals(id))).write(
        const AssetsCompanion(
          quantity: Value(3),
          avgPrice: Value(100 / 3),
          currentValueOverride: Value(null),
        ),
      );
      final r = (await history(kinds).list(a)).single;
      expect(r.proposal!.field('role')!.value, 'total');
      expect(r.proposal!.field('amount')!.value, const Money(10000, 'USD'));
      final fix = await history(kinds).correct(
        r,
        const {'name': 'ACME Corp'},
        ownerRefNow: a,
        actionId: 'x',
        now: h.now,
      );
      expect(fix.status, HistoryStatus.applied);
      final now = (await FinancePortfolioPorts.current!.holdings(a)).single;
      expect(
        (now.name, now.quantity, now.unitPrice),
        ('ACME Corp', 3, 100 / 3),
      );
    });
  });
}
