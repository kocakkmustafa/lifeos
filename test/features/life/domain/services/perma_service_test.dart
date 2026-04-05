import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/life/domain/services/perma_service.dart';

void main() {
  group('PERMAService', () {
    const service = PERMAService();

    // ─── Dimension Scoring Tests ────────────────────────────────────────

    group('PERMA Index Calculation', () {
      test('calculatePERMAIndex: all dimensions at 10 returns 10', () {
        final scores = {
          'positive_emotion': 10,
          'engagement': 10,
          'relationships': 10,
          'meaning': 10,
          'accomplishment': 10,
        };
        final index = service.calculatePERMAIndex(scores);
        expect(index, 10.0);
      });

      test('calculatePERMAIndex: all dimensions at 5 returns 5', () {
        final scores = {
          'positive_emotion': 5,
          'engagement': 5,
          'relationships': 5,
          'meaning': 5,
          'accomplishment': 5,
        };
        final index = service.calculatePERMAIndex(scores);
        expect(index, 5.0);
      });

      test('calculatePERMAIndex: all dimensions at 0 returns 0', () {
        final scores = {
          'positive_emotion': 0,
          'engagement': 0,
          'relationships': 0,
          'meaning': 0,
          'accomplishment': 0,
        };
        final index = service.calculatePERMAIndex(scores);
        expect(index, 0.0);
      });

      test('calculatePERMAIndex: mixed scores', () {
        final scores = {
          'positive_emotion': 10,
          'engagement': 8,
          'relationships': 6,
          'meaning': 4,
          'accomplishment': 2,
        };
        final index = service.calculatePERMAIndex(scores);
        expect(index, closeTo(6.0, 0.01));
      });

      test('calculatePERMAIndex: empty scores returns 0', () {
        final index = service.calculatePERMAIndex({});
        expect(index, 0.0);
      });

      test('calculatePERMAIndex: partial dimensions', () {
        final scores = {
          'positive_emotion': 10,
          'engagement': 10,
          // missing other dimensions (treated as 0)
        };
        final index = service.calculatePERMAIndex(scores);
        expect(index, closeTo(4.0, 0.01)); // (10 + 10 + 0 + 0 + 0) / 5
      });
    });

    // ─── Dimension Health Tests ─────────────────────────────────────────

    group('Dimension Health Analysis', () {
      test('DimensionHealth: basic initialization', () {
        final health = const DimensionHealth(
          avg: 7.5,
          min: 5.0,
          max: 10.0,
          dataPoints: 10,
        );

        expect(health.avg, 7.5);
        expect(health.min, 5.0);
        expect(health.max, 10.0);
        expect(health.dataPoints, 10);
      });

      test('DimensionHealth: zero dataPoints', () {
        final health = const DimensionHealth(
          avg: 0,
          min: 0,
          max: 0,
          dataPoints: 0,
        );

        expect(health.dataPoints, 0);
        expect(health.avg, 0);
      });

      test('DimensionHealth: single dataPoint', () {
        final health = const DimensionHealth(
          avg: 8.0,
          min: 8.0,
          max: 8.0,
          dataPoints: 1,
        );

        expect(health.avg, 8.0);
        expect(health.min, health.max);
      });

      test('getDimensionHealth: returns all 5 dimensions', () {
        final health = service.getDimensionHealth(7);

        expect(health.length, 5);
        expect(health.containsKey('positive_emotion'), true);
        expect(health.containsKey('engagement'), true);
        expect(health.containsKey('relationships'), true);
        expect(health.containsKey('meaning'), true);
        expect(health.containsKey('accomplishment'), true);
      });
    });

    // ─── Data Model Tests ───────────────────────────────────────────────

    group('PERMADailyEntry Model', () {
      test('PERMADailyEntry: initialization', () {
        final now = DateTime.now();
        final entry = PERMADailyEntry(
          date: now,
          scores: {
            'positive_emotion': 8,
            'engagement': 7,
            'relationships': 9,
            'meaning': 8,
            'accomplishment': 7,
          },
        );

        expect(entry.date, now);
        expect(entry.scores.length, 5);
        expect(entry.notes, isNull);
      });

      test('PERMADailyEntry: toMap and fromMap round-trip', () {
        final now = DateTime.now();
        final original = PERMADailyEntry(
          date: now,
          scores: {
            'positive_emotion': 8,
            'engagement': 7,
            'relationships': 9,
            'meaning': 8,
            'accomplishment': 7,
          },
          notes: 'Good day',
        );

        final map = original.toMap();
        final restored = PERMADailyEntry.fromMap(map);

        expect(restored.scores, original.scores);
        expect(restored.notes, original.notes);
      });

      test('PERMADailyEntry: fromMap with missing fields', () {
        final map = {
          'date': DateTime.now().toIso8601String(),
          // missing scores
        };

        final entry = PERMADailyEntry.fromMap(map);
        expect(entry.scores, isEmpty);
      });

      test('PERMADailyEntry: with notes', () {
        final entry = PERMADailyEntry(
          date: DateTime.now(),
          scores: {'positive_emotion': 8},
          notes: 'Felt great today',
        );

        expect(entry.notes, 'Felt great today');
      });
    });

    // ─── Trend Analysis Tests ───────────────────────────────────────────

    group('Trend Analysis', () {
      test('analyzeWeeklyTrends: returns all 5 dimensions', () {
        final trends = service.analyzeWeeklyTrends();

        for (final dim in PERMAService.dimensions) {
          expect(trends.containsKey(dim), true);
        }
      });

      test('analyzeMonthlyTrends: returns all 5 dimensions', () {
        final trends = service.analyzeMonthlyTrends();

        for (final dim in PERMAService.dimensions) {
          expect(trends.containsKey(dim), true);
        }
      });

      test('analyzeWeeklyTrends: empty data returns zeros', () {
        final trends = service.analyzeWeeklyTrends();

        for (final dim in PERMAService.dimensions) {
          expect(trends[dim], 0.0);
        }
      });
    });

    // ─── Correlation Analysis Tests ─────────────────────────────────────

    group('Correlation Analysis', () {
      test('CorrelationResult: getInterpretation for negligible', () {
        final result = const CorrelationResult(coefficient: 0.1, dataPoints: 10);
        expect(result.getInterpretation(), 'Negligible');
      });

      test('CorrelationResult: getInterpretation for weak', () {
        final result = const CorrelationResult(coefficient: 0.3, dataPoints: 10);
        expect(result.getInterpretation(), 'Weak');
      });

      test('CorrelationResult: getInterpretation for moderate', () {
        final result = const CorrelationResult(coefficient: 0.5, dataPoints: 10);
        expect(result.getInterpretation(), 'Moderate');
      });

      test('CorrelationResult: getInterpretation for strong', () {
        final result = const CorrelationResult(coefficient: 0.7, dataPoints: 10);
        expect(result.getInterpretation(), 'Strong');
      });

      test('CorrelationResult: getInterpretation for very strong', () {
        final result = const CorrelationResult(coefficient: 0.9, dataPoints: 10);
        expect(result.getInterpretation(), 'Very Strong');
      });

      test('CorrelationResult: getDirection positive', () {
        final result = const CorrelationResult(coefficient: 0.5, dataPoints: 10);
        expect(result.getDirection(), 'Positive');
      });

      test('CorrelationResult: getDirection negative', () {
        final result = const CorrelationResult(coefficient: -0.5, dataPoints: 10);
        expect(result.getDirection(), 'Negative');
      });

      test('CorrelationResult: getDirection none', () {
        final result = const CorrelationResult(coefficient: 0.0, dataPoints: 10);
        expect(result.getDirection(), 'None');
      });

      test('correlateWithHealth: insufficient data returns zeros', () {
        final results = service.correlateWithHealth(
          healthMetrics: {
            'steps': [1000, 2000, 3000],
          },
        );

        for (final dim in PERMAService.dimensions) {
          expect(results[dim]?.coefficient, 0.0);
          expect(results[dim]?.dataPoints, 0);
        }
      });

      test('correlateWithEducation: insufficient data returns zeros', () {
        final results = service.correlateWithEducation(
          educationMetrics: {
            'studyHours': [1.0, 2.0, 3.0],
          },
        );

        for (final dim in PERMAService.dimensions) {
          expect(results[dim]?.coefficient, 0.0);
        }
      });

      test('correlateWithFinance: insufficient data returns zeros', () {
        final results = service.correlateWithFinance(
          financeMetrics: {
            'savings': [100.0, 200.0, 300.0],
          },
        );

        for (final dim in PERMAService.dimensions) {
          expect(results[dim]?.coefficient, 0.0);
        }
      });
    });

    // ─── Radar Chart Data Tests ─────────────────────────────────────────

    group('Radar Chart Data', () {
      test('getRadarChartData: returns correct structure', () {
        final data = service.getRadarChartData(turkish: false);

        expect(data.containsKey('dimensions'), true);
        expect(data.containsKey('scores'), true);
        expect(data.containsKey('labels'), true);
        expect(data.containsKey('permaIndex'), true);
      });

      test('getRadarChartData: has all 5 dimensions', () {
        final data = service.getRadarChartData(turkish: false);
        final dimensions = data['dimensions'] as List<String>;

        expect(dimensions.length, 5);
      });

      test('getRadarChartData: english labels', () {
        final data = service.getRadarChartData(turkish: false);
        final labels = data['labels'] as List<String>;

        expect(labels.isNotEmpty, true);
        for (final label in labels) {
          expect(label, isNotEmpty);
        }
      });

      test('getRadarChartData: turkish labels', () {
        final data = service.getRadarChartData(turkish: true);
        final labels = data['labels'] as List<String>;

        expect(labels.isNotEmpty, true);
      });

      test('getRadarChartData: scores normalized to 0-1', () {
        final data = service.getRadarChartData(turkish: false);
        final scores = data['scores'] as Map<String, double>;

        for (final score in scores.values) {
          expect(score, greaterThanOrEqualTo(0.0));
          expect(score, lessThanOrEqualTo(1.0));
        }
      });

      test('getRadarChartData: no entry returns zero index', () {
        final data = service.getRadarChartData(turkish: false);
        expect(data['permaIndex'], 0.0);
      });
    });

    // ─── Dimension Labels Tests ─────────────────────────────────────────

    group('Dimension Definitions', () {
      test('dimensions: has 5 dimensions', () {
        expect(PERMAService.dimensions.length, 5);
      });

      test('dimensionLabelsEn: covers all dimensions', () {
        for (final dim in PERMAService.dimensions) {
          expect(
            PERMAService.dimensionLabelsEn.containsKey(dim),
            true,
            reason: 'Missing English label for $dim',
          );
        }
      });

      test('dimensionLabelsTr: covers all dimensions', () {
        for (final dim in PERMAService.dimensions) {
          expect(
            PERMAService.dimensionLabelsTr.containsKey(dim),
            true,
            reason: 'Missing Turkish label for $dim',
          );
        }
      });

      test('dimensionDescriptionsEn: covers all dimensions', () {
        for (final dim in PERMAService.dimensions) {
          expect(
            PERMAService.dimensionDescriptionsEn.containsKey(dim),
            true,
            reason: 'Missing English description for $dim',
          );
        }
      });

      test('dimensionDescriptionsTr: covers all dimensions', () {
        for (final dim in PERMAService.dimensions) {
          expect(
            PERMAService.dimensionDescriptionsTr.containsKey(dim),
            true,
            reason: 'Missing Turkish description for $dim',
          );
        }
      });
    });

    // ─── Edge Cases Tests ───────────────────────────────────────────────

    group('Edge Cases', () {
      test('calculatePERMAIndex: negative scores', () {
        final scores = {
          'positive_emotion': -5,
          'engagement': -3,
          'relationships': -1,
          'meaning': 0,
          'accomplishment': 0,
        };
        final index = service.calculatePERMAIndex(scores);
        expect(index, closeTo(-1.8, 0.01));
      });

      test('calculatePERMAIndex: very high scores above 10', () {
        final scores = {
          'positive_emotion': 100,
          'engagement': 100,
          'relationships': 100,
          'meaning': 100,
          'accomplishment': 100,
        };
        final index = service.calculatePERMAIndex(scores);
        expect(index, 100.0);
      });

      test('DimensionHealth: min equals max (stable)', () {
        final health = const DimensionHealth(
          avg: 7.0,
          min: 7.0,
          max: 7.0,
          dataPoints: 5,
        );

        expect(health.min, health.max);
        expect(health.avg, health.min);
      });

      test('PERMADailyEntry: date normalization', () {
        final originalDate = DateTime(2026, 4, 5, 15, 30, 45);
        final entry = PERMADailyEntry(
          date: originalDate,
          scores: {'positive_emotion': 8},
        );

        final map = entry.toMap();
        final restored = PERMADailyEntry.fromMap(map);

        // Date should be normalized to midnight
        expect(restored.date.hour, 0);
        expect(restored.date.minute, 0);
        expect(restored.date.second, 0);
      });
    });
  });
}
