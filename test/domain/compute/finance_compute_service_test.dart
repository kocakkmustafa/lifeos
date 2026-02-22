import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/finance_compute_service.dart';

void main() {
  group('FinanceComputeService', () {
    group('dailyNetBudget', () {
      test('returns correct daily net budget', () {
        final result = FinanceComputeService.dailyNetBudget(
          monthlyIncome: 6000,
          monthlyFixedExpense: 3000,
        );
        // (6000 - 3000) / 30 = 100
        expect(result, 100.0);
      });

      test('returns 0 when expense exceeds income', () {
        final result = FinanceComputeService.dailyNetBudget(
          monthlyIncome: 2000,
          monthlyFixedExpense: 3000,
        );
        expect(result, 0.0);
      });

      test('returns 0 when income equals expense', () {
        final result = FinanceComputeService.dailyNetBudget(
          monthlyIncome: 3000,
          monthlyFixedExpense: 3000,
        );
        expect(result, 0.0);
      });
    });

    group('monthlySavingsAmount', () {
      test('calculates correct amount at 20% rate', () {
        final result = FinanceComputeService.monthlySavingsAmount(
          monthlyIncome: 5000,
          monthlyFixedExpense: 3000,
          targetSavingsRatePercent: 20,
        );
        // (5000 - 3000) * 20 / 100 = 400
        expect(result, 400.0);
      });

      test('returns 0 when no surplus', () {
        final result = FinanceComputeService.monthlySavingsAmount(
          monthlyIncome: 3000,
          monthlyFixedExpense: 3000,
          targetSavingsRatePercent: 20,
        );
        expect(result, 0.0);
      });
    });

    group('emergencyFundTarget', () {
      test('calculates correct emergency fund target', () {
        final result = FinanceComputeService.emergencyFundTarget(
          monthlyFixedExpense: 3000,
          emergencyFundMonths: 6,
        );
        expect(result, 18000.0);
      });

      test('returns 0 when months is 0', () {
        final result = FinanceComputeService.emergencyFundTarget(
          monthlyFixedExpense: 3000,
          emergencyFundMonths: 0,
        );
        expect(result, 0.0);
      });
    });

    group('savingsRatePercent', () {
      test('calculates correct savings rate', () {
        final result = FinanceComputeService.savingsRatePercent(
          monthlyIncome: 10000,
          monthlyFixedExpense: 6000,
        );
        expect(result, 40.0);
      });

      test('returns 0 when income is 0', () {
        final result = FinanceComputeService.savingsRatePercent(
          monthlyIncome: 0,
          monthlyFixedExpense: 3000,
        );
        expect(result, 0.0);
      });

      test('clamps to 0 when expenses exceed income', () {
        final result = FinanceComputeService.savingsRatePercent(
          monthlyIncome: 2000,
          monthlyFixedExpense: 3000,
        );
        expect(result, 0.0);
      });
    });
  });
}
