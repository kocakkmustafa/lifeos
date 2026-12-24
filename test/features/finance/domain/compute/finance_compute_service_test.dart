import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/domain/compute/finance_compute_service.dart';

void main() {
  late FinanceComputeService service;

  setUp(() {
    service = FinanceComputeService();
  });

  group('FinanceComputeService Tests', () {
    test('calculateSavingsRate', () {
      expect(service.calculateSavingsRate(10000, 4000), 0.6);
      expect(service.calculateSavingsRate(0, 4000), 0.0);
    });

    test('calculateLiquidityMonths', () {
      expect(service.calculateLiquidityMonths(12000, 3000), 4.0);
      expect(service.calculateLiquidityMonths(12000, 0), 0.0);
    });

    test('calculateDebtRatio', () {
      expect(service.calculateDebtRatio(50000, 200000), 0.25);
      expect(service.calculateDebtRatio(50000, 0), 0.0);
    });

    test('calculateHHI', () {
      expect(service.calculateHHI([0.5, 0.5]), 0.5); // 0.25 + 0.25
      expect(service.calculateHHI([1.0]), 1.0);
    });

    test('calculateSharpe', () {
      expect(
        service.calculateSharpe(0.10, 0.04, 0.15),
        0.4,
      ); // (0.10 - 0.04) / 0.15 = 0.06 / 0.15
      expect(service.calculateSharpe(0.10, 0.04, 0), 0.0);
    });

    test('calculateSortino', () {
      expect(
        service.calculateSortino(0.10, 0.04, 0.10),
        0.6,
      ); // (0.10 - 0.04) / 0.10 = 0.06 / 0.10
      expect(service.calculateSortino(0.10, 0.04, 0), 0.0);
    });

    test('calculateCalmar', () {
      expect(service.calculateCalmar(0.10, 0.20), 0.5); // 0.10 / 0.20
      expect(service.calculateCalmar(0.10, 0), 0.0);
    });

    test('calculateRiskScore', () {
      final score = service.calculateRiskScore(
        volatilityScore: 50,
        concentrationScore: 50,
        liquidityScore: 50,
        debtScore: 50,
        drawdownScore: 50,
      );
      // 50 * 0.3 + 50 * 0.2 + 50 * 0.1 + 50 * 0.2 + 50 * 0.2 = 15 + 10 + 5 + 10 + 10 = 50
      expect(score, 50.0);
    });
  });
}
