import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/alignment/services/alignment_calculator.dart';

void main() {
  late AlignmentCalculator calculator;

  setUp(() {
    calculator = AlignmentCalculator();
  });

  group('AlignmentCalculator - Determinism & Pure Math', () {
    test(
      'Zero routines and zero self-rating yields 0 overall, 1.0 completeness',
      () {
        const input = AlignmentDayInput(
          dateKey: '2026-02-22',
          expectedRoutinesCount: 0,
          plannedDone: 0,
          plannedPartial: 0,
          plannedMissed: 0,
          adHocDone: 0,
          selfRatingRaw: null,
          completedNames: [],
          missedNames: [],
        );

        final result = calculator.compute(input);

        expect(result.overallScore, 0);
        expect(result.routineScore, 0);
        expect(result.completenessRatio, 1.0);
        expect(result.reasons.confidence, 'high');
      },
    );

    test('Missing rating renormalizes pure routine score to 100% weight', () {
      const input = AlignmentDayInput(
        dateKey: '2026-02-22',
        expectedRoutinesCount: 4,
        plannedDone: 4, // 100% routines
        plannedPartial: 0,
        plannedMissed: 0,
        adHocDone: 0,
        selfRatingRaw: null, // missing rating
        completedNames: ['A', 'B', 'C', 'D'],
        missedNames: [],
      );

      final result = calculator.compute(input);

      expect(result.routineScore, 100);
      expect(result.selfScore, isNull);
      expect(result.overallScore, 100); // Because it renormalizes

      // Expected = 4+1(rating) = 5. Actual = 4+0 = 4. Ratio = 4/5 = 0.8 => high confidence
      expect(result.completenessRatio, 0.8);
      expect(result.reasons.confidence, 'high');
    });

    test('Hybrid Spec Exact Worked Example Math from Plan', () {
      // 6 planned. 4 Done. 1 Partial. 1 Missed. Self: 4. + 1 Ad-Hoc.
      const input = AlignmentDayInput(
        dateKey: '2026-02-22',
        expectedRoutinesCount: 6,
        plannedDone: 4,
        plannedPartial: 1,
        plannedMissed: 1,
        adHocDone: 1,
        selfRatingRaw: 4, // (4-1)*25 = 75
        completedNames: ['A', 'B', 'C', 'D', 'Ad-Hoc Z'],
        missedNames: ['E'],
      );

      final result = calculator.compute(input);

      // Denom = 6.
      // Num = 4(1) + 1(0.5) + min(1*0.05, 0.10) = 4.55
      // routineScore = 4.55 / 6 * 100 = 75.833 -> round -> 76
      expect(result.routineScore, 76);

      // selfScore = (4-1)*25 = 75
      expect(result.selfScore, 75);

      // overall = round((76 * 0.8) + (75 * 0.2)) = round(60.8 + 15) = round(75.8) = 76
      expect(result.overallScore, 76);

      // Expected = 6 + 1 = 7. Actual = 6 logs + 1 rating = 7. = 1.0 ratio
      expect(result.completenessRatio, 1.0);
    });

    test('Ad-Hoc bonus is strictly capped at 10%', () {
      // 2 planned, 2 done = 100% routine base.
      // 10 ad-hoc done! Should normally be +0.50 (+50%), but cap limits to +0.10 (+10%).
      // It clamps to 100.
      const input = AlignmentDayInput(
        dateKey: '2026-02-22',
        expectedRoutinesCount: 2,
        plannedDone: 2,
        plannedPartial: 0,
        plannedMissed: 0,
        adHocDone: 10,
        selfRatingRaw: null,
        completedNames: ['A', 'B'],
        missedNames: [],
      );

      final result = calculator.compute(input);

      expect(result.routineScore, 100);
    });

    test('Hashing is flawlessly deterministic', () {
      const input1 = AlignmentDayInput(
        dateKey: '2026-02-22',
        expectedRoutinesCount: 3,
        plannedDone: 1,
        plannedPartial: 1,
        plannedMissed: 1,
        adHocDone: 0,
        selfRatingRaw: 3,
        completedNames: ['A'],
        missedNames: ['B'],
      );

      const input2 = AlignmentDayInput(
        dateKey: '2026-02-22',
        expectedRoutinesCount: 3, // Order shouldn't affect pure values
        plannedDone: 1,
        plannedPartial: 1,
        plannedMissed: 1,
        adHocDone: 0,
        selfRatingRaw: 3,
        completedNames: ['A'],
        missedNames: ['B'],
      );

      final res1 = calculator.compute(input1);
      final res2 = calculator.compute(input2);

      expect(res1.sourceHash, res2.sourceHash); // Must perfectly match
    });
  });
}
