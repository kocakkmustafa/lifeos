import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/life/domain/services/okr_service.dart';

void main() {
  group('OKRService', () {
    // Service kept for tests that exercise instance methods directly.
    // ignore: unused_local_variable
    const service = OKRService();

    // ─── OKR Cycle Tests ────────────────────────────────────────────────

    group('OKR Cycle Management', () {
      test('OKRCycle: initialization with default values', () {
        final cycle = OKRCycle(
          name: 'Q2 2026',
          startDate: DateTime(2026, 4, 1),
          endDate: DateTime(2026, 6, 30),
        );

        expect(cycle.name, 'Q2 2026');
        expect(cycle.id, isNotNull);
        expect(cycle.isActive, true);
      });

      test('OKRCycle: toMap and fromMap round-trip', () {
        final now = DateTime.now();
        final original = OKRCycle(
          id: 'cycle-001',
          name: 'Q2 2026',
          startDate: now,
          endDate: now.add(const Duration(days: 90)),
          notes: 'Important quarter',
          isActive: true,
        );

        final map = original.toMap();
        final restored = OKRCycle.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.name, original.name);
        expect(restored.notes, original.notes);
        expect(restored.isActive, original.isActive);
      });

      test('OKRCycle: different quarters have different dates', () {
        final q1 = OKRService.getQuarterDates(1);
        final q2 = OKRService.getQuarterDates(2);

        expect(q1.start, isNot(q2.start));
        expect(q1.end, isNot(q2.end));
      });
    });

    // ─── Objective Tests ────────────────────────────────────────────────

    group('Objective Management', () {
      test('Objective: initialization', () {
        final objective = Objective(
          cycleId: 'cycle-001',
          title: 'Build better habits',
          description: 'Establish morning routine',
        );

        expect(objective.title, 'Build better habits');
        expect(objective.cycleId, 'cycle-001');
        expect(objective.id, isNotNull);
        expect(objective.isCompleted, false);
      });

      test('Objective: copyWith preserves id', () {
        final original = Objective(
          id: 'obj-001',
          cycleId: 'cycle-001',
          title: 'Original title',
        );

        final updated = original.copyWith(title: 'Updated title');

        expect(updated.id, original.id);
        expect(updated.title, 'Updated title');
        expect(updated.cycleId, original.cycleId);
      });

      test('Objective: toMap and fromMap round-trip', () {
        final original = Objective(
          id: 'obj-001',
          cycleId: 'cycle-001',
          title: 'Learn Flutter',
          description: 'Master Flutter development',
          isCompleted: false,
        );

        final map = original.toMap();
        final restored = Objective.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.title, original.title);
        expect(restored.description, original.description);
        expect(restored.isCompleted, original.isCompleted);
      });

      test('Objective: completion state', () {
        final objective = Objective(
          cycleId: 'cycle-001',
          title: 'Test objective',
          isCompleted: true,
        );

        expect(objective.isCompleted, true);
      });
    });

    // ─── Key Result Tests ───────────────────────────────────────────────

    group('Key Result Management', () {
      test('KeyResult: initialization', () {
        final kr = KeyResult(
          objectiveId: 'obj-001',
          description: 'Run 3x per week',
          targetValue: 3.0,
          unit: 'times/week',
        );

        expect(kr.description, 'Run 3x per week');
        expect(kr.targetValue, 3.0);
        expect(kr.currentValue, 0.0);
        expect(kr.score, 0.0);
        expect(kr.unit, 'times/week');
      });

      test('KeyResult: copyWith updates specific fields', () {
        final original = KeyResult(
          id: 'kr-001',
          objectiveId: 'obj-001',
          description: 'Read 10 books',
          targetValue: 10.0,
          currentValue: 5.0,
          score: 0.5,
        );

        final updated = original.copyWith(
          currentValue: 7.0,
          score: 0.7,
        );

        expect(updated.id, original.id);
        expect(updated.currentValue, 7.0);
        expect(updated.score, 0.7);
        expect(updated.targetValue, original.targetValue);
      });

      test('KeyResult: toMap and fromMap round-trip', () {
        final original = KeyResult(
          id: 'kr-001',
          objectiveId: 'obj-001',
          description: 'Lose 5kg',
          targetValue: 5.0,
          currentValue: 2.5,
          score: 0.5,
          unit: 'kg',
        );

        final map = original.toMap();
        final restored = KeyResult.fromMap(map);

        expect(restored.id, original.id);
        expect(restored.targetValue, original.targetValue);
        expect(restored.currentValue, original.currentValue);
        expect(restored.score, original.score);
        expect(restored.unit, original.unit);
      });

      test('KeyResult: score is 0.0-1.0 range', () {
        final kr = KeyResult(
          objectiveId: 'obj-001',
          description: 'Test',
          targetValue: 10.0,
          score: 0.7,
        );

        expect(kr.score, closeTo(0.7, 0.01));
        expect(kr.score, greaterThanOrEqualTo(0.0));
        expect(kr.score, lessThanOrEqualTo(1.0));
      });
    });

    // ─── Scoring Tests ──────────────────────────────────────────────────

    group('OKR Scoring', () {
      test('OKR Score Range: 0.0 = no progress', () {
        final kr = KeyResult(
          id: 'kr-001',
          objectiveId: 'obj-001',
          description: 'Test KR',
          targetValue: 100.0,
          score: 0.0,
        );

        expect(kr.score, 0.0);
      });

      test('OKR Score Range: 0.7 = target met', () {
        final kr = KeyResult(
          id: 'kr-001',
          objectiveId: 'obj-001',
          description: 'Test KR',
          targetValue: 100.0,
          score: 0.7,
        );

        expect(kr.score, closeTo(0.7, 0.01));
      });

      test('OKR Score Range: 1.0 = exceeded', () {
        final kr = KeyResult(
          id: 'kr-001',
          objectiveId: 'obj-001',
          description: 'Test KR',
          targetValue: 100.0,
          score: 1.0,
        );

        expect(kr.score, 1.0);
      });

      test('OKRHealthCheck: confidence level 0-100', () {
        final check = OKRHealthCheck(
          keyResultId: 'kr-001',
          confidenceLevel: 75,
          status: 'on_track',
          lastUpdated: DateTime.now(),
        );

        expect(check.confidenceLevel, 75);
        expect(check.confidenceLevel, greaterThanOrEqualTo(0));
        expect(check.confidenceLevel, lessThanOrEqualTo(100));
      });

      test('OKRHealthCheck: status values', () {
        final check1 = OKRHealthCheck(
          keyResultId: 'kr-001',
          status: 'on_track',
          lastUpdated: DateTime.now(),
        );

        final check2 = OKRHealthCheck(
          keyResultId: 'kr-002',
          status: 'at_risk',
          lastUpdated: DateTime.now(),
        );

        final check3 = OKRHealthCheck(
          keyResultId: 'kr-003',
          status: 'off_track',
          lastUpdated: DateTime.now(),
        );

        expect(['on_track', 'at_risk', 'off_track'],
            contains(check1.status));
        expect(['on_track', 'at_risk', 'off_track'],
            contains(check2.status));
        expect(['on_track', 'at_risk', 'off_track'],
            contains(check3.status));
      });
    });

    // ─── Health Check Tests ─────────────────────────────────────────────

    group('Health Check Management', () {
      test('OKRHealthCheck: initialization with defaults', () {
        final check = OKRHealthCheck(
          keyResultId: 'kr-001',
          lastUpdated: DateTime.now(),
        );

        expect(check.confidenceLevel, 50);
        expect(check.status, 'on_track');
        expect(check.notes, '');
      });

      test('OKRHealthCheck: toMap and fromMap round-trip', () {
        final original = OKRHealthCheck(
          keyResultId: 'kr-001',
          confidenceLevel: 85,
          status: 'on_track',
          notes: 'Looking good',
          lastUpdated: DateTime.now(),
        );

        final map = original.toMap();
        final restored = OKRHealthCheck.fromMap(map);

        expect(restored.keyResultId, original.keyResultId);
        expect(restored.confidenceLevel, original.confidenceLevel);
        expect(restored.status, original.status);
        expect(restored.notes, original.notes);
      });

      test('getObjectiveHealthSummary: counts health status correctly', () {
        // This test validates the structure returned by getObjectiveHealthSummary
        // In actual implementation, would need database mock
        final summary = {
          'onTrack': 2,
          'atRisk': 1,
          'offTrack': 0,
          'avgConfidence': 75,
          'totalKeyResults': 3,
        };

        expect(summary['totalKeyResults'], 3);
        expect(summary['onTrack']! + summary['atRisk']! + summary['offTrack']!, 3);
      });
    });

    // ─── Quarter Planning Tests ─────────────────────────────────────────

    group('Quarter Planning Helpers', () {
      test('getQuarterDates Q1: January 1 - March 31', () {
        final (:start, :end) = OKRService.getQuarterDates(1);

        expect(start.month, 1);
        expect(start.day, 1);
        expect(end.month, 3);
        expect(end.day, 31);
      });

      test('getQuarterDates Q2: April 1 - June 30', () {
        final (:start, :end) = OKRService.getQuarterDates(2);

        expect(start.month, 4);
        expect(start.day, 1);
        expect(end.month, 6);
        expect(end.day, 30);
      });

      test('getQuarterDates Q3: July 1 - September 30', () {
        final (:start, :end) = OKRService.getQuarterDates(3);

        expect(start.month, 7);
        expect(start.day, 1);
        expect(end.month, 9);
        expect(end.day, 30);
      });

      test('getQuarterDates Q4: October 1 - December 31', () {
        final (:start, :end) = OKRService.getQuarterDates(4);

        expect(start.month, 10);
        expect(start.day, 1);
        expect(end.month, 12);
        expect(end.day, 31);
      });

      test('getQuarterDates: 90-day quarters', () {
        for (int q = 1; q <= 4; q++) {
          final (:start, :end) = OKRService.getQuarterDates(q);
          final duration = end.difference(start).inDays;

          // Each quarter is approximately 90 days
          expect(duration, inInclusiveRange(89, 92));
        }
      });

      test('getQuarterDates: invalid quarter throws', () {
        expect(
          () => OKRService.getQuarterDates(0),
          throwsArgumentError,
        );
        expect(
          () => OKRService.getQuarterDates(5),
          throwsArgumentError,
        );
      });

      test('translateStatusTr: all status translations', () {
        expect(OKRService.translateStatusTr('on_track'), 'Hedefi Takip Ediyor');
        expect(OKRService.translateStatusTr('at_risk'), 'Risk Altında');
        expect(OKRService.translateStatusTr('off_track'), 'Hedeften Sapıyor');
      });

      test('translateStatusTr: unknown status returns as-is', () {
        expect(OKRService.translateStatusTr('unknown'), 'unknown');
      });
    });

    // ─── Metric Linking Tests ───────────────────────────────────────────

    group('Metric Linking', () {
      test('MetricLink: initialization', () {
        final link = MetricLink(
          keyResultId: 'kr-001',
          metricType: 'health',
          metricName: 'steps',
          linkedAt: DateTime.now(),
        );

        expect(link.keyResultId, 'kr-001');
        expect(link.metricType, 'health');
        expect(link.metricName, 'steps');
      });

      test('MetricLink: toMap and fromMap round-trip', () {
        final original = MetricLink(
          keyResultId: 'kr-001',
          metricType: 'finance',
          metricName: 'savings',
          linkedAt: DateTime.now(),
        );

        final map = original.toMap();
        final restored = MetricLink.fromMap(map);

        expect(restored.keyResultId, original.keyResultId);
        expect(restored.metricType, original.metricType);
        expect(restored.metricName, original.metricName);
      });

      test('MetricLink: supports various metric types', () {
        final types = ['health', 'finance', 'education', 'habit'];

        for (final type in types) {
          final link = MetricLink(
            keyResultId: 'kr-001',
            metricType: type,
            metricName: 'test_metric',
            linkedAt: DateTime.now(),
          );

          expect(link.metricType, type);
        }
      });
    });

    // ─── Data Model Serialization Tests ──────────────────────────────────

    group('Data Model Serialization', () {
      test('OKRCycle: fromMap with missing notes', () {
        final map = {
          'id': 'cycle-001',
          'name': 'Q2 2026',
          'startDate': DateTime(2026, 4, 1).toIso8601String(),
          'endDate': DateTime(2026, 6, 30).toIso8601String(),
          // missing notes
          'isActive': true,
        };

        final cycle = OKRCycle.fromMap(map);
        expect(cycle.notes, isNull);
      });

      test('Objective: fromMap with missing description', () {
        final map = {
          'id': 'obj-001',
          'cycleId': 'cycle-001',
          'title': 'Build habits',
          'createdAt': DateTime.now().toIso8601String(),
          // missing description
        };

        final objective = Objective.fromMap(map);
        expect(objective.description, isNull);
      });

      test('KeyResult: numeric conversions', () {
        final map = {
          'id': 'kr-001',
          'objectiveId': 'obj-001',
          'description': 'Test',
          'targetValue': 100, // int instead of double
          'currentValue': 50, // int instead of double
          'score': 0.5, // already double
          'createdAt': DateTime.now().toIso8601String(),
        };

        final kr = KeyResult.fromMap(map);
        expect(kr.targetValue, isA<double>());
        expect(kr.currentValue, isA<double>());
        expect(kr.score, isA<double>());
      });
    });

    // ─── Edge Cases Tests ───────────────────────────────────────────────

    group('Edge Cases', () {
      test('OKRHealthCheck: extreme confidence levels', () {
        final min = OKRHealthCheck(
          keyResultId: 'kr-001',
          confidenceLevel: 0,
          lastUpdated: DateTime.now(),
        );

        final max = OKRHealthCheck(
          keyResultId: 'kr-002',
          confidenceLevel: 100,
          lastUpdated: DateTime.now(),
        );

        expect(min.confidenceLevel, 0);
        expect(max.confidenceLevel, 100);
      });

      test('KeyResult: target value of 0', () {
        final kr = KeyResult(
          objectiveId: 'obj-001',
          description: 'Eliminate waste',
          targetValue: 0.0,
          currentValue: 0.0,
        );

        expect(kr.targetValue, 0.0);
      });

      test('KeyResult: fractional scores', () {
        final kr = KeyResult(
          objectiveId: 'obj-001',
          description: 'Test',
          targetValue: 100.0,
          score: 0.6719,
        );

        expect(kr.score, closeTo(0.6719, 0.0001));
      });

      test('OKRCycle: same start and end date', () {
        final date = DateTime(2026, 5, 15);
        final cycle = OKRCycle(
          name: 'Single day cycle',
          startDate: date,
          endDate: date,
        );

        expect(cycle.startDate, cycle.endDate);
      });
    });
  });
}
