import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/life/domain/services/swls_service.dart';

void main() {
  group('SWLSService', () {
    const service = SWLSService();

    // ─── Scoring Tests ──────────────────────────────────────────────────

    group('Scoring', () {
      test('computeScore: minimum score (5 = all responses 1)', () {
        final responses = {
          'q1': 1,
          'q2': 1,
          'q3': 1,
          'q4': 1,
          'q5': 1,
        };
        expect(service.computeScore(responses), 5);
      });

      test('computeScore: maximum score (35 = all responses 7)', () {
        final responses = {
          'q1': 7,
          'q2': 7,
          'q3': 7,
          'q4': 7,
          'q5': 7,
        };
        expect(service.computeScore(responses), 35);
      });

      test('computeScore: mid-range score (20 = all responses 4)', () {
        final responses = {
          'q1': 4,
          'q2': 4,
          'q3': 4,
          'q4': 4,
          'q5': 4,
        };
        expect(service.computeScore(responses), 20);
      });

      test('computeScore: mixed responses', () {
        final responses = {
          'q1': 7,
          'q2': 6,
          'q3': 5,
          'q4': 4,
          'q5': 3,
        };
        expect(service.computeScore(responses), 25);
      });

      test('computeScore: clamps to min (missing responses)', () {
        final responses = {
          'q1': 1,
          'q2': 1,
          // q3, q4, q5 missing (0)
        };
        expect(service.computeScore(responses), 5); // clamped to min
      });

      test('computeScore: handles empty responses', () {
        final responses = <String, int>{};
        expect(service.computeScore(responses), 5); // clamped to min
      });
    });

    // ─── Classification Tests ───────────────────────────────────────────

    group('Classification - English', () {
      test('classifyScoreEn: extremely dissatisfied (score <= 9)', () {
        expect(service.classifyScoreEn(5), 'Extremely Dissatisfied');
        expect(service.classifyScoreEn(9), 'Extremely Dissatisfied');
      });

      test('classifyScoreEn: dissatisfied (10-14)', () {
        expect(service.classifyScoreEn(10), 'Dissatisfied');
        expect(service.classifyScoreEn(14), 'Dissatisfied');
      });

      test('classifyScoreEn: slightly below average (15-19)', () {
        expect(service.classifyScoreEn(15), 'Slightly Below Average');
        expect(service.classifyScoreEn(19), 'Slightly Below Average');
      });

      test('classifyScoreEn: neutral (score = 20)', () {
        expect(service.classifyScoreEn(20), 'Neutral');
      });

      test('classifyScoreEn: slightly above average (21-25)', () {
        expect(service.classifyScoreEn(21), 'Slightly Above Average');
        expect(service.classifyScoreEn(25), 'Slightly Above Average');
      });

      test('classifyScoreEn: satisfied (26-30)', () {
        expect(service.classifyScoreEn(26), 'Satisfied');
        expect(service.classifyScoreEn(30), 'Satisfied');
      });

      test('classifyScoreEn: extremely satisfied (31-35)', () {
        expect(service.classifyScoreEn(31), 'Extremely Satisfied');
        expect(service.classifyScoreEn(35), 'Extremely Satisfied');
      });
    });

    group('Classification - Turkish', () {
      test('classifyScoreTr: çok düşük tatmin (score <= 9)', () {
        expect(service.classifyScoreTr(5), 'Çok Düşük Tatmin');
        expect(service.classifyScoreTr(9), 'Çok Düşük Tatmin');
      });

      test('classifyScoreTr: düşük tatmin (10-14)', () {
        expect(service.classifyScoreTr(10), 'Düşük Tatmin');
        expect(service.classifyScoreTr(14), 'Düşük Tatmin');
      });

      test('classifyScoreTr: ortalamanın biraz altında (15-19)', () {
        expect(service.classifyScoreTr(15), 'Ortalamanın Biraz Altında');
        expect(service.classifyScoreTr(19), 'Ortalamanın Biraz Altında');
      });

      test('classifyScoreTr: tarafsız (score = 20)', () {
        expect(service.classifyScoreTr(20), 'Tarafsız');
      });

      test('classifyScoreTr: ortalamanın biraz üstünde (21-25)', () {
        expect(service.classifyScoreTr(21), 'Ortalamanın Biraz Üstünde');
        expect(service.classifyScoreTr(25), 'Ortalamanın Biraz Üstünde');
      });

      test('classifyScoreTr: yüksek tatmin (26-30)', () {
        expect(service.classifyScoreTr(26), 'Yüksek Tatmin');
        expect(service.classifyScoreTr(30), 'Yüksek Tatmin');
      });

      test('classifyScoreTr: çok yüksek tatmin (31-35)', () {
        expect(service.classifyScoreTr(31), 'Çok Yüksek Tatmin');
        expect(service.classifyScoreTr(35), 'Çok Yüksek Tatmin');
      });
    });

    // ─── Detailed Classification Tests ──────────────────────────────────

    group('getClassification', () {
      test('getClassification: returns correct structure', () {
        final result = service.getClassification(25, turkish: false);
        expect(result, isA<Map<String, dynamic>>());
        expect(result.containsKey('classification'), true);
        expect(result.containsKey('interpretation'), true);
        expect(result.containsKey('score'), true);
        expect(result['score'], 25);
        expect(result['minScore'], 5);
        expect(result['maxScore'], 35);
      });

      test('getClassification: english interpretation for high score', () {
        final result = service.getClassification(32, turkish: false);
        expect(result['classification'], 'Extremely Satisfied');
        expect(result['interpretation'], contains('extremely high'));
      });

      test('getClassification: turkish interpretation for low score', () {
        final result = service.getClassification(8, turkish: true);
        expect(result['classification'], 'Çok Düşük Tatmin');
        expect(result['interpretation'], contains('Profesyonel'));
      });

      test('getClassification: neutral interpretation', () {
        final result = service.getClassification(20, turkish: false);
        expect(result['classification'], 'Neutral');
        expect(result['interpretation'], contains('neutral'));
      });
    });

    // ─── Trend Analysis Tests ───────────────────────────────────────────

    group('Trend Analysis', () {
      test('analyzeTrendMonthly: empty assessments returns zeros', () {
        final trend = service.analyzeTrendMonthly();
        expect(trend.avgScore, 0);
        expect(trend.trend, 0);
        expect(trend.minScore, 0);
        expect(trend.maxScore, 0);
        expect(trend.dataPoints, 0);
      });

      test('SWLSTrend: stability calculation', () {
        // High stability (low std dev) = score closer to 1.0
        final trend1 = const SWLSTrend(
          avgScore: 25,
          trend: 0,
          minScore: 24,
          maxScore: 26,
          stability: 0.99,
          dataPoints: 4,
        );
        expect(trend1.stability, closeTo(0.99, 0.01));

        // Low stability (high std dev) = score closer to 0.0
        final trend2 = const SWLSTrend(
          avgScore: 20,
          trend: 0,
          minScore: 5,
          maxScore: 35,
          stability: 0.01,
          dataPoints: 4,
        );
        expect(trend2.stability, closeTo(0.01, 0.01));
      });

      test('SWLSTrend: positive trend (improving)', () {
        final trend = const SWLSTrend(
          avgScore: 25,
          trend: 5,
          minScore: 20,
          maxScore: 30,
          stability: 0.95,
          dataPoints: 4,
        );
        expect(trend.trend, 5); // positive = improving
      });

      test('SWLSTrend: negative trend (declining)', () {
        final trend = const SWLSTrend(
          avgScore: 20,
          trend: -5,
          minScore: 15,
          maxScore: 25,
          stability: 0.85,
          dataPoints: 4,
        );
        expect(trend.trend, -5); // negative = declining
      });
    });

    // ─── Data Model Tests ───────────────────────────────────────────────

    group('SWLSAssessment Model', () {
      test('SWLSAssessment: initialization with default values', () {
        final now = DateTime.now();
        final assessment = SWLSAssessment(
          week: now,
          responses: {'q1': 5, 'q2': 6, 'q3': 5, 'q4': 6, 'q5': 5},
          score: 27,
        );

        expect(assessment.week, now);
        expect(assessment.score, 27);
        expect(assessment.completedAt, isNotNull);
        expect(assessment.notes, isNull);
      });

      test('SWLSAssessment: toMap and fromMap round-trip', () {
        final now = DateTime.now();
        final original = SWLSAssessment(
          week: now,
          responses: {'q1': 7, 'q2': 6, 'q3': 5, 'q4': 4, 'q5': 3},
          score: 25,
          notes: 'Good week',
        );

        final map = original.toMap();
        final restored = SWLSAssessment.fromMap(map);

        expect(restored.score, original.score);
        expect(restored.responses, original.responses);
        expect(restored.notes, original.notes);
      });

      test('SWLSAssessment: fromMap with missing fields', () {
        final map = {
          'week': DateTime.now().toIso8601String(),
          'score': 20,
          // missing responses
        };

        final assessment = SWLSAssessment.fromMap(map);
        expect(assessment.score, 20);
        expect(assessment.responses, isEmpty);
      });
    });

    // ─── Questions Tests ────────────────────────────────────────────────

    group('Questions & Likert Scale', () {
      test('questionIds: all 5 questions present', () {
        expect(SWLSService.questionIds.length, 5);
        expect(SWLSService.questionIds.contains('q1'), true);
        expect(SWLSService.questionIds.contains('q5'), true);
      });

      test('questionsEn: all questions have labels', () {
        for (final qId in SWLSService.questionIds) {
          expect(SWLSService.questionsEn.containsKey(qId), true);
          expect(SWLSService.questionsEn[qId], isNotEmpty);
        }
      });

      test('questionsTr: all questions have Turkish labels', () {
        for (final qId in SWLSService.questionIds) {
          expect(SWLSService.questionsTr.containsKey(qId), true);
          expect(SWLSService.questionsTr[qId], isNotEmpty);
        }
      });

      test('likertLabelsEn: covers all scale values 1-7', () {
        for (int i = 1; i <= 7; i++) {
          expect(SWLSService.likertLabelsEn.containsKey(i), true);
        }
        expect(SWLSService.likertLabelsEn.length, 7);
      });

      test('likertLabelsTr: covers all scale values 1-7', () {
        for (int i = 1; i <= 7; i++) {
          expect(SWLSService.likertLabelsTr.containsKey(i), true);
        }
        expect(SWLSService.likertLabelsTr.length, 7);
      });
    });

    // ─── Edge Cases Tests ───────────────────────────────────────────────

    group('Edge Cases', () {
      test('computeScore: negative values clamped to 5', () {
        final responses = {'q1': -10, 'q2': -5};
        final score = service.computeScore(responses);
        expect(score, 5); // min value
      });

      test('computeScore: values above 35 clamped', () {
        final responses = {
          'q1': 100,
          'q2': 100,
          'q3': 100,
          'q4': 100,
          'q5': 100,
        };
        final score = service.computeScore(responses);
        expect(score, 35); // max value
      });

      test('computeScore: partial responses calculated correctly', () {
        final responses = {
          'q1': 7,
          'q2': 7,
          // q3, q4, q5 missing
        };
        final score = service.computeScore(responses);
        expect(score, 14); // 7 + 7 + 0 + 0 + 0 = 14
      });

      test('classifyScoreEn: boundary value at 9/10', () {
        expect(service.classifyScoreEn(9), 'Extremely Dissatisfied');
        expect(service.classifyScoreEn(10), 'Dissatisfied');
      });

      test('classifyScoreEn: boundary value at 20', () {
        expect(service.classifyScoreEn(20), 'Neutral');
        expect(service.classifyScoreEn(19), 'Slightly Below Average');
        expect(service.classifyScoreEn(21), 'Slightly Above Average');
      });
    });
  });
}
