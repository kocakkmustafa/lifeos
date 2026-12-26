// L2-070 to L2-073, L2-079 — a guest without a finance profile tells money in
// the chat and finds it on the finance screens, through the real start of the
// write gate: budget, savings goal, subscription and holding are listed, and
// a category rule reaches the next expense. Invented values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/kinds_070.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late FinancePlanningRepository screens;

  setUp(() async {
    await h.setUp();
    ScopeService.setCurrentUserId(null);
    // The fault needs this: on a phone the box is open and a guest's row may
    // also stand without a name.
    final meta = await Hive.openBox<Map>('app_meta');
    await meta.put('meta', <String, dynamic>{});
    expect(OwnerAtWrite.now().ownerRef, 'guest');
    expect(OwnerAtWrite.now().rowOwner, '');
    screens = FinancePlanningRepository(h.db);
  });
  tearDown(h.tearDown);

  Future<(StoryCommit, StripItem)> tell(
    StoryKind kind,
    String text, {
    String id = 'in-1',
  }) async {
    final kinds = StoryKinds.forTest([kind]);
    final c = h.commit(kinds);
    final item = await c.prepare(
      h
          .items(kinds, text, id: id, profileCurrency: 'USD', ownerRef: 'guest')
          .single,
      h.now,
    );
    final saved = await c.choose(item, ownerRefNow: 'guest', now: h.now);
    expect(saved.state, StripItemState.saved, reason: '$text: ${saved.note}');
    return (c, saved);
  }

  test('a budget is on the budget screen, undo takes it away', () async {
    final (c, saved) = await tell(
      BudgetKind(),
      'set a monthly grocery budget of 400 USD',
    );
    expect((await screens.getBudgets()).single.monthlyLimit, 400);
    await c.undo(saved, ownerRefNow: 'guest');
    expect(await screens.getBudgets(), isEmpty);
  });

  test('a savings goal is on the goals screen, undo takes it away', () async {
    final (c, saved) = await tell(
      FinanceGoalKind(),
      'save up 5000 USD for a car',
    );
    expect((await screens.getGoals()).single.targetAmount, 5000);
    await c.undo(saved, ownerRefNow: 'guest');
    expect(await screens.getGoals(), isEmpty);
  });

  test('a goal told in euros is kept in euros beside a dollar store', () async {
    await tell(FinanceGoalKind(), 'save up 2000 EUR for a trip');
    final goal = (await screens.getGoals()).single;
    expect((goal.targetAmount, goal.currency), (2000, 'EUR'));
  });

  test('a subscription told with its day is due on that day', () async {
    await tell(
      SubscriptionKind(),
      'my Netflix subscription is 10 USD a month, next payment today',
    );
    expect(
      (await screens.getDueSubscriptions('2026-12-24')).single.nextChargeDate,
      '2026-12-24',
    );
  });

  test('a subscription is on its screen, undo takes it away', () async {
    final (c, saved) = await tell(
      SubscriptionKind(),
      'my Netflix subscription is 10 USD a month',
    );
    expect((await screens.getSubscriptions()).single.amount, 10);
    await c.undo(saved, ownerRefNow: 'guest');
    expect(await screens.getSubscriptions(), isEmpty);
  });

  test('a holding is on the portfolio screen without a finance profile, undo '
      'takes it away', () async {
    final (c, saved) = await tell(
      PortfolioKind(),
      'I have 10 shares of ACME worth 500 USD',
    );
    expect((await screens.getAssets()).single.quantity, 10);
    await c.undo(saved, ownerRefNow: 'guest');
    expect(await screens.getAssets(), isEmpty);
  });

  /// Told over the guest's own hand-entered record: "replace" is chosen.
  Future<(StoryCommit, StripItem)> replaceSaved(
    StoryKind kind,
    String text,
  ) async {
    final kinds = StoryKinds.forTest([kind]);
    final c = h.commit(kinds);
    final item = await c.prepare(
      h.items(kinds, text, profileCurrency: 'USD', ownerRef: 'guest').single,
      h.now,
      twins: true,
    );
    expect(item.existing, isNotNull, reason: 'the saved record is shown');
    final saved = await c.choose(
      item.copyWith(conflict: ConflictChoice.replace),
      ownerRefNow: 'guest',
      now: h.now,
    );
    expect(saved.state, StripItemState.saved, reason: '$text: ${saved.note}');
    return (c, saved);
  }

  group('a record the guest entered by hand:', () {
    test('a budget takes the told limit, undo brings the old back', () async {
      final id = await screens.upsertBudget(
        category: 'grocery',
        monthlyLimit: 250,
      );
      final before = (await screens.getBudgets()).single;
      final (c, saved) = await replaceSaved(
        BudgetKind(),
        'set a monthly grocery budget of 400 USD',
      );
      final now = (await screens.getBudgets()).single;
      expect((now.id, now.monthlyLimit), (id, 400));
      await c.undo(saved, ownerRefNow: 'guest');
      expect((await screens.getBudgets()).single, before);
    });

    test('a goal takes the told target, undo brings the old back', () async {
      final id = await screens.upsertGoal(
        name: 'car',
        targetAmount: 3000,
        currentAmount: 120,
      );
      final before = (await screens.getGoals()).single;
      final (c, saved) = await replaceSaved(
        FinanceGoalKind(),
        'save up 5000 USD for a car',
      );
      final now = (await screens.getGoals()).single;
      expect((now.id, now.targetAmount, now.currentAmount), (id, 5000, 120));
      await c.undo(saved, ownerRefNow: 'guest');
      expect((await screens.getGoals()).single, before);
    });

    test('a subscription takes the told amount, undo brings the old '
        'back', () async {
      final id = await screens.upsertSubscription(title: 'Netflix', amount: 7);
      final before = (await screens.getSubscriptions()).single;
      final (c, saved) = await replaceSaved(
        SubscriptionKind(),
        'my Netflix subscription is 10 USD a month',
      );
      final now = (await screens.getSubscriptions()).single;
      expect((now.id, now.amount), (id, 10));
      await c.undo(saved, ownerRefNow: 'guest');
      expect((await screens.getSubscriptions()).single, before);
    });

    test(
      'a holding takes the told numbers, undo brings the old back',
      () async {
        final id = await screens.upsertAsset(
          assetName: 'ACME',
          assetType: 'stock',
          quantity: 4,
          avgPrice: 20,
        );
        final before = (await screens.getAssets()).single;
        final (c, saved) = await replaceSaved(
          PortfolioKind(),
          'I have 10 shares of ACME worth 500 USD',
        );
        final now = (await screens.getAssets()).single;
        expect(
          (now.id, now.quantity, now.avgPrice, now.currentValueOverride),
          (id, 10, 20, 500),
        );
        await c.undo(saved, ownerRefNow: 'guest');
        expect((await screens.getAssets()).single, before);
      },
    );
  });

  test('an old row without a name stays as it is: the story makes the '
      "person's own", () async {
    await h.db
        .into(h.db.financeBudgets)
        .insert(
          FinanceBudgetsCompanion.insert(
            id: 'old',
            ownerRef: const Value(''),
            category: 'grocery',
            monthlyLimit: 1,
            createdAt: h.now,
            updatedAt: h.now,
          ),
        );
    await tell(BudgetKind(), 'set a monthly grocery budget of 400 USD');
    expect((await screens.getBudgets()).single.monthlyLimit, 400);
    final old = (await h.db.select(h.db.financeBudgets).get()).singleWhere(
      (b) => b.id == 'old',
    );
    expect((old.ownerRef, old.monthlyLimit), ('', 1));
  });

  Future<Map<String, String>> categories() async => {
    for (final t in await h.db.select(h.db.financeTransactions).get())
      t.note: t.category,
  };

  test('a rule told in chat reaches the next expense and no other', () async {
    await tell(ExpenseKind(), 'I paid 4 USD for coffee', id: 'before');
    await tell(kinds070().single, 'always put coffee in the food category');
    expect(FinanceRulesService().all(), hasLength(1));
    await tell(ExpenseKind(), 'I paid 5 USD for coffee', id: 'after');
    await tell(ExpenseKind(), 'I paid 6 USD for parking', id: 'other');
    final rows = await h.db.select(h.db.financeTransactions).get();
    String of(double amount) =>
        rows.singleWhere((t) => t.amount == amount).category;
    expect(of(4), 'general');
    expect(of(5), 'food', reason: '${await categories()}');
    expect(of(6), 'general');
  });

  test('a rule that is off, or of another person, changes nothing', () async {
    ScopeService.setCurrentUserId('user-b');
    await FinanceRulesService().add(
      name: 'B',
      field: FinanceRuleField.description,
      op: FinanceRuleOp.contains,
      value: 'coffee',
      targetCategory: 'food',
    );
    ScopeService.setCurrentUserId(null);
    await FinanceRulesService().add(
      name: 'off',
      field: FinanceRuleField.description,
      op: FinanceRuleOp.contains,
      value: 'coffee',
      targetCategory: 'food',
      enabled: false,
    );
    await tell(ExpenseKind(), 'I paid 5 USD for coffee');
    expect((await categories()).values, ['general']);
  });
}
