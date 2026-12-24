import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/summaries/summary_compute_service.dart';

void main() {
  late SummaryComputeService service;

  setUp(() {
    service = SummaryComputeService();
  });

  group('SummaryComputeService', () {
    test('computeAverageHealthScore computes correct average', () {
      final avg = service.computeAverageHealthScore([100.0, 50.0, 75.0]);
      expect(avg, 75.0);
    });

    test('computeAverageHealthScore handles empty list', () {
      expect(service.computeAverageHealthScore([]), 0.0);
    });

    test('computeSummaryFinanceScore caps at 100', () {
      final score = service.computeSummaryFinanceScore(
        periodSavingsRate: 0.25,
      ); // 25% savings -> maxes 100
      expect(score, 100.0);
    });

    test('computeSummaryFinanceScore scales correctly', () {
      final score = service.computeSummaryFinanceScore(
        periodSavingsRate: 0.10,
      ); // 10% savings -> 50 score
      expect(score, 50.0);
    });

    test('computeSummaryFinanceScore handles negative savings', () {
      final score = service.computeSummaryFinanceScore(
        periodSavingsRate: -0.10,
      );
      expect(score, 0.0);
    });

    test('computeOverallLifeOsScore averages 4 modules', () {
      final overall = service.computeOverallLifeOsScore(
        healthScore: 80,
        educationScore: 90,
        financeScore: 60,
        lifeScore: 70,
      );
      // (80 + 90 + 60 + 70) / 4 = 300 / 4 = 75
      expect(overall, 75.0);
    });
  });
}
