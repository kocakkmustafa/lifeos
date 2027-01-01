// LIFEOS-M16 — a plain number means the same amount from the words to the
// saved row and back, whatever small units the currency has: the REAL start,
// gate, stores and history. Dollars are walked beside the others. Invented
// values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_correction_words.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/saved_movements.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/story/confirm_strip.dart'
    show formatMoney, minorOf;
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import 'story_binding_harness.dart';

const _whole = ['HUF', 'KRW', 'IDR', 'JPY', 'ISK', 'CLP'];

/// How people write the ones whose code the words are not read by.
const _written = {'ISK': 'kronur', 'CLP': 'pesos'};
const _a = storyBindingOwnerA;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  Future<void> profile(String currency) async {
    await h.db.customStatement(
      'INSERT OR IGNORE INTO user_profiles (id, created_at, updated_at, name, '
      "age, gender, height_cm, weight_kg) VALUES ('u', 0, 0, 'n', 30, 'x', "
      '1.0, 1.0)',
    );
    await h.db.customStatement(
      'INSERT INTO finance_profiles (owner_ref, user_id, monthly_income, '
      'monthly_fixed_expense, risk_profile, currency, created_at, updated_at) '
      "VALUES (?, 'u', 1.0, 1.0, 'balanced', ?, 0, 0)",
      [_a, currency],
    );
  }

  Future<StripItem> save(StoryKind kind, String text, String currency) async {
    final kinds = StoryKinds.forTest([kind]);
    final c = h.commit(kinds);
    final item = h.items(kinds, text, profileCurrency: currency).single;
    // What the words leave open, the person types into the fix sheet.
    var told = item;
    for (final (key, value) in [
      ('amount', Money(minorOf('50000', currency)!, currency)),
      ('role', 'value'),
    ]) {
      if (told.proposal.field(key)?.asked ?? false) {
        told = c.fix(told, key, value, h.now);
      }
    }
    final done = await c.choose(
      await c.prepare(told, h.now),
      ownerRefNow: _a,
      now: h.now,
    );
    expect(done.state, StripItemState.saved, reason: '${done.note} $done');
    return done;
  }

  StoryHistory history(StoryKind kind) => StoryHistory(
    kinds: StoryKinds.forTest([kind]),
    index: StoryHistoryIndexes.current!,
    journal: StoryJournalLookups.current!,
    activeOwner: () => ownerRefForScope(ScopeService.currentScope()),
  );

  Future<HistoryRecord> correct(
    StoryKind kind,
    Map<String, Object?> values,
  ) async {
    final r = (await history(kind).list(_a)).single;
    final fix = await history(
      kind,
    ).correct(r, values, ownerRefNow: _a, actionId: 'act', now: h.now);
    expect(fix.status, HistoryStatus.applied, reason: '${fix.problems}');
    return (await history(kind).list(_a)).single;
  }

  FinancePlanningRepository screens() => FinancePlanningRepository(h.db);
  String digitsOf(Money m) =>
      formatMoney(m, 'en').replaceAll(RegExp(r'[^0-9.]'), '');

  for (final cur in [..._whole, 'USD']) {
    final whole = cur != 'USD';
    Money money(int major) => Money(whole ? major : major * 100, cur);

    group('$cur:', () {
      setUp(() => profile(cur));

      Future<void> walk(
        StoryKind kind,
        String text, {
        required Future<double> Function() saved,
        required Future<String> Function() summary,
      }) async {
        final item = await save(kind, text, cur);
        final shown = item.proposal.field('amount')!.value! as Money;
        expect(shown, money(50000));
        expect(digitsOf(shown), whole ? '50000' : '50000.00');
        expect(await saved(), 50000);
        expect(
          await summary(),
          contains(whole ? '50000 $cur' : '50000.00 $cur'),
        );
        final r = (await history(kind).list(_a)).single;
        expect(r.proposal!.field('amount')!.value, money(50000));
        final now = await correct(kind, {'amount': money(60000)});
        expect(now.proposal!.field('amount')!.value, money(60000));
        expect(await saved(), 60000);
      }

      test('budget', () async {
        final port = FinanceBudgetPorts.current!;
        await walk(
          BudgetKind(),
          'set a monthly grocery budget of 50000',
          saved: () async => (await screens().getBudgets()).single.monthlyLimit,
          summary: () async => budgetSummary((await port.budgets(_a)).single),
        );
      });

      test('savings goal', () async {
        final port = FinanceGoalPorts.current!;
        await walk(
          FinanceGoalKind(),
          'my savings goal for a car is 50000',
          saved: () async => (await screens().getGoals()).single.targetAmount,
          summary: () async =>
              financeGoalSummary((await port.goals(_a)).single),
        );
      });

      test('subscription', () async {
        final port = FinanceSubscriptionPorts.current!;
        await walk(
          SubscriptionKind(),
          'my Netflix subscription is 50000 a month',
          saved: () async => (await screens().getSubscriptions()).single.amount,
          summary: () async =>
              subscriptionSummary((await port.subscriptions(_a)).single),
        );
      });

      test(
        'holding: a correction of the quantity only keeps the amount',
        () async {
          final port = FinancePortfolioPorts.current!;
          final kind = PortfolioKind();
          final item = await save(
            kind,
            'I have 10 shares of ACME worth 50000',
            cur,
          );
          expect(item.proposal.field('amount')!.value, money(50000));
          expect(
            portfolioSummary((await port.holdings(_a)).single, cur),
            endsWith(whole ? ' 50000 $cur' : ' 50000.00 $cur'),
          );
          final now = await correct(kind, {
            'quantity': const Quantity(12, 'unit'),
          });
          expect(now.proposal!.field('amount')!.value, money(50000));
          final row = (await screens().getAssets()).single;
          expect(row.quantity, 12);
          expect(row.currentValueOverride, 50000);
        },
      );

      test('a new amount said in words', () async {
        final item = await save(
          SubscriptionKind(),
          'my Netflix subscription is 50000 a month',
          cur,
        );
        expect(
          CorrectionWords(
            'change Netflix to 60000',
            ownerRef: _a,
            now: h.now,
            appLanguage: 'en',
          ).valuesFor(item.proposal, SubscriptionKind(), editable: {'amount'}),
          {'amount': money(60000)},
        );
      });

      test('expense, its day total and its double', () async {
        final kind = ExpenseKind();
        final item = await save(
          kind,
          'dün markette 50000 ${_written[cur] ?? cur} harcadım',
          cur,
        );
        expect(item.proposal.field('amount')!.value, money(50000));
        final row = (await h.db.select(h.db.financeTransactions).get()).single;
        expect(row.amount, 50000);
        final port = ExpenseMovementPorts.current!;
        expect(await port.spend(_a, '2026-12-23', TotalPeriod.day), {
          cur: money(50000).minor,
        });
      });
    });
  }

  test('a saved fraction of a forint does not make the total vanish', () async {
    for (final (id, amount) in [('x', 1500.5), ('y', 200.0)]) {
      await h.db
          .into(h.db.financeTransactions)
          .insert(
            FinanceTransactionsCompanion.insert(
              id: id,
              ownerRef: const Value(_a),
              date: '2026-12-23',
              type: 'expense',
              amount: amount,
              category: 'food',
              createdAt: h.now,
              updatedAt: h.now,
            ),
          );
    }
    await profile('HUF');
    final port = ExpenseMovementPorts.current!;
    expect(await port.spend(_a, '2026-12-23', TotalPeriod.day), {'HUF': 1701});
    final on = await SavedMovementsOn(
      h.db,
      currency: (_) async => 'HUF',
    ).call(_a, '2026-12-23');
    expect(on.map((e) => e.summary), [
      'expense 1501 HUF 2026-12-23',
      'expense 200 HUF 2026-12-23',
    ]);
  });
}
