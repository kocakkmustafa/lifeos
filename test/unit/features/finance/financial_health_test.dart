import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/domain/usecases/financial_health_calculator.dart';

void main() {
  group('calculateFinancialHealth', () {
    test('perfect inputs (1.0, 1.0, 0.0) returns 100.0', () {
      final result = calculateFinancialHealth(
        budgetCompliance: 1.0,
        savingsRate: 1.0,
        debtToIncomeRatio: 0.0,
      );
      expect(result, 100.0);
    });

    test('worst inputs (0.0, 0.0, 1.0) returns 0.0', () {
      final result = calculateFinancialHealth(
        budgetCompliance: 0.0,
        savingsRate: 0.0,
        debtToIncomeRatio: 1.0,
      );
      expect(result, 0.0);
    });

    test('mixed inputs (0.7, 0.5, 0.3) returns 64.0', () {
      // budget: 0.7 * 0.4 = 0.28
      // savings: 0.5 * 0.3 = 0.15
      // debt factor: (1 - 0.3) * 0.3 = 0.21
      // raw = 0.64, scaled = 64.0
      final result = calculateFinancialHealth(
        budgetCompliance: 0.7,
        savingsRate: 0.5,
        debtToIncomeRatio: 0.3,
      );
      expect(result, closeTo(64.0, 0.001));
    });
  });
}
