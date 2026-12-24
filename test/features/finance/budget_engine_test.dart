import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/domain/services/budget_engine.dart';
import 'package:lifeos/features/finance/domain/services/recurrence_engine.dart';
import 'package:lifeos/features/finance/domain/services/savings_goal_service.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';

void main() {
  group('BudgetEngine', () {
    const engine = BudgetEngine();

    test('calculateUnassigned returns correct amount', () {
      final envelopes = [
        const EnvelopeState(
          id: '1',
          name: 'Rent',
          allocatedAmount: 3000,
          spentAmount: 0,
          rolloverAmount: 0,
          allowRollover: false,
        ),
        const EnvelopeState(
          id: '2',
          name: 'Food',
          allocatedAmount: 1500,
          spentAmount: 0,
          rolloverAmount: 0,
          allowRollover: true,
        ),
      ];
      expect(
        engine.calculateUnassigned(totalIncome: 5000, envelopes: envelopes),
        500,
      );
    });

    test('safeToSpend calculates correctly', () {
      expect(
        engine.safeToSpend(
          monthlyIncome: 10000,
          fixedBillsTotal: 4000,
          savingsGoalContributions: 2000,
          alreadySpentDiscretionary: 1500,
        ),
        2500,
      );
    });

    test('envelopeRemaining includes rollover', () {
      const envelope = EnvelopeState(
        id: '1',
        name: 'Food',
        allocatedAmount: 1000,
        spentAmount: 400,
        rolloverAmount: 200,
        allowRollover: true,
      );
      expect(engine.envelopeRemaining(envelope), 800);
    });

    test('rolloverPeriod resets spending and keeps leftover', () {
      final envelopes = [
        const EnvelopeState(
          id: '1',
          name: 'Food',
          allocatedAmount: 1000,
          spentAmount: 800,
          rolloverAmount: 0,
          allowRollover: true,
        ),
        const EnvelopeState(
          id: '2',
          name: 'Rent',
          allocatedAmount: 3000,
          spentAmount: 3000,
          rolloverAmount: 0,
          allowRollover: false,
        ),
      ];
      final rolled = engine.rolloverPeriod(envelopes);
      expect(rolled[0].rolloverAmount, 200);
      expect(rolled[0].spentAmount, 0);
      expect(rolled[1].rolloverAmount, 0); // no rollover
    });

    test('budgetHealthScore penalizes overspending', () {
      final envelopes = [
        const EnvelopeState(
          id: '1',
          name: 'Food',
          allocatedAmount: 500,
          spentAmount: 800,
          rolloverAmount: 0,
          allowRollover: true,
        ),
      ];
      final score = engine.budgetHealthScore(
        unassignedAmount: 0,
        envelopes: envelopes,
      );
      expect(score, lessThan(100));
    });

    test('calculateAgeOfMoney with simple case', () {
      final incomes = [DatedAmount(date: DateTime(2026, 1, 1), amount: 5000)];
      final expenses = [DatedAmount(date: DateTime(2026, 1, 15), amount: 1000)];
      final age = engine.calculateAgeOfMoney(
        incomes: incomes,
        expenses: expenses,
      );
      expect(age, 14); // 14 days between income and expense
    });
  });

  group('RecurrenceEngine', () {
    const engine = RecurrenceEngine();

    test('monthly recurrence handles end-of-month', () {
      final next = engine.computeNextDueDate(
        fromDate: DateTime(2026, 1, 31),
        frequency: 'monthly',
        dayOfMonth: 31,
      );
      expect(next.month, 2);
      expect(next.day, 28); // Feb doesn't have 31 days
    });

    test('weekly recurrence adds 7 days', () {
      final next = engine.computeNextDueDate(
        fromDate: DateTime(2026, 3, 1),
        frequency: 'weekly',
      );
      expect(next, DateTime(2026, 3, 8));
    });

    test('projectOccurrences returns correct count', () {
      final occurrences = engine.projectOccurrences(
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 31),
        frequency: 'weekly',
      );
      expect(occurrences.length, 5); // Jan 1, 8, 15, 22, 29
    });

    test('totalMonthlyRecurringCost aggregates correctly', () {
      final rules = [
        const RecurringRuleSummary(
          type: 'expense',
          frequency: 'monthly',
          amount: 100,
        ),
        const RecurringRuleSummary(
          type: 'expense',
          frequency: 'yearly',
          amount: 1200,
        ),
        const RecurringRuleSummary(
          type: 'income',
          frequency: 'monthly',
          amount: 5000,
        ),
      ];
      final total = engine.totalMonthlyRecurringCost(rules);
      expect(total, 200); // 100 + 1200/12, income excluded
    });
  });

  group('SavingsGoalService', () {
    const service = SavingsGoalService();

    test('projectGoalCompletion with no returns', () {
      final projection = service.projectGoalCompletion(
        currentAmount: 0,
        targetAmount: 12000,
        monthlyContribution: 1000,
      );
      expect(projection.monthsToGoal, 12);
      expect(projection.onTrack, true);
    });

    test('projectGoalCompletion with zero contribution', () {
      final projection = service.projectGoalCompletion(
        currentAmount: 0,
        targetAmount: 12000,
        monthlyContribution: 0,
      );
      expect(projection.monthsToGoal, -1);
      expect(projection.onTrack, false);
    });

    test('already reached goal returns 0 months', () {
      final projection = service.projectGoalCompletion(
        currentAmount: 15000,
        targetAmount: 12000,
        monthlyContribution: 1000,
      );
      expect(projection.monthsToGoal, 0);
    });
  });

  group('CurrencyService', () {
    test('same currency returns same amount', () {
      final service = CurrencyService();
      expect(
        service.convert(amount: 100, fromCurrency: 'TRY', toCurrency: 'TRY'),
        100,
      );
    });

    test('symbol returns correct symbols', () {
      expect(CurrencyService.symbol('USD'), '\$');
      expect(CurrencyService.symbol('TRY'), '\u20BA');
      expect(CurrencyService.symbol('EUR'), '\u20AC');
    });
  });
}
