// Candidate tests against real product modules after patch integration. UNRUN.
// These assertions preserve app arithmetic; they do not validate a clinical scale.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/domain/services/stress_score_service.dart';

List<int> _responsesForTotal(int total) {
  var remaining = total;
  return List<int>.generate(10, (index) {
    final points = remaining > 4 ? 4 : remaining;
    remaining -= points;
    return {3, 4, 6, 7}.contains(index) ? 4 - points : points;
  });
}

PSS10Result _result(int total) => PSS10Result(
  id: 'synthetic-$total',
  date: DateTime.utc(2026, 10, 20),
  responses: _responsesForTotal(total),
  totalScore: total,
);

void main() {
  test('known response vectors retain original reverse-scored raw totals', () {
    expect(PSS10Result.computeTotal(List<int>.filled(10, 0)), 16);
    expect(PSS10Result.computeTotal(List<int>.filled(10, 4)), 24);
    expect(PSS10Result.computeTotal(List<int>.filled(10, 2)), 20);
    expect(PSS10Result.computeTotal([0, 0, 0, 4, 4, 0, 4, 4, 0, 0]), 0);
    expect(PSS10Result.computeTotal([4, 4, 4, 0, 0, 4, 0, 0, 4, 4]), 40);
  });

  for (var index = 0; index < 10; index++) {
    test('response item ${index + 1} keeps its original scoring direction', () {
      final answers = List<int>.filled(10, 2);
      answers[index] = 3;
      final expected = {3, 4, 6, 7}.contains(index) ? 19 : 21;
      expect(PSS10Result.computeTotal(answers), expected);
    });
  }

  test(
    'an existing JSON record round-trips without category or schema changes',
    () {
      final previous = <String, dynamic>{
        'id': 'existing-history-row',
        'date': '2026-09-01T12:00:00.000Z',
        'responses': [0, 1, 2, 3, 4, 0, 1, 2, 3, 4],
        'totalScore': 20,
      };
      final record = PSS10Result.fromJson(previous);
      expect(record.toJson(), previous);
      expect(record.responses, previous['responses']);
      expect(record.totalScore, 20);
    },
  );

  test('ten questions, five response labels and reverse indexes remain intact', () {
    expect(PSS10Questions.items, hasLength(10));
    expect(PSS10Questions.options, [
      'Never',
      'Almost Never',
      'Sometimes',
      'Fairly Often',
      'Very Often',
    ]);
    expect(PSS10Questions.reverseIndices, {3, 4, 6, 7});
    expect(
      PSS10Questions.items.first,
      'In the last month, how often have you been upset because of something that happened unexpectedly?',
    );
    expect(
      PSS10Questions.items.last,
      'In the last month, how often have you felt difficulties were piling up so high that you could not overcome them?',
    );
  });

  for (final total in [0, 13, 14, 26, 27, 40]) {
    test(
      'raw total $total has numeric self-report explanation, no cutoff label',
      () {
        final record = _result(total);
        expect(PSS10Result.computeTotal(record.responses), total);
        final score = StressScoreService.compute(
          latestPSS: record,
          sources: const ['synthetic-pss'],
        );
        // Preserved app normalization, not an asserted clinical measurement.
        expect(score.value, closeTo((40 - total) * 2.5, 1e-9));
        expect(score.confidence, 0.9);
        expect(score.sourcesUsed, ['synthetic-pss']);
        expect(score.explain, ['PSS-10 total: $total/40 (self-report)']);
        expect(
          score.explain.join(' '),
          isNot(
            matches(
              RegExp(
                r'low perceived|moderate perceived|high perceived|accurate|validated',
                caseSensitive: false,
              ),
            ),
          ),
        );
      },
    );
  }

  test(
    'existing PSS/daily blend and behavioral bonus stay numerically unchanged',
    () {
      final score = StressScoreService.compute(
        latestPSS: _result(20),
        dailyQuickStressValues: const [2, 4],
        breathworkSessionsThisWeek: 3,
      );
      expect(score.value, closeTo(59, 1e-9));
      expect(score.confidence, 0.9);
      expect(score.explain.first, 'PSS-10 total: 20/40 (self-report)');
      expect(score.explain.join(' '), contains('blended with PSS'));
    },
  );

  test(
    'daily-only fallback keeps its score without claiming greater accuracy',
    () {
      final score = StressScoreService.compute(
        dailyQuickStressValues: const [2, 4],
      );
      expect(score.value, 70);
      expect(score.confidence, 0.5);
      expect(
        score.explain,
        contains('Track self-reported stress with daily quick entries'),
      );
      expect(
        score.explain.join(' '),
        isNot(
          matches(
            RegExp(r'accurate|validated|gold standard', caseSensitive: false),
          ),
        ),
      );
    },
  );

  test(
    'empty inputs retain the existing neutral value and zero confidence',
    () {
      final score = StressScoreService.compute();
      expect(score.value, 50);
      expect(score.confidence, 0);
      expect(score.explain.single, contains('No stress data available'));
    },
  );
}
