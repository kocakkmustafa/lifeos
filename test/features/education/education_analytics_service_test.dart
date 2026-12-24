import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/education_log.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/services/education_analytics_service.dart';

void main() {
  group('EducationAnalyticsService', () {
    test('rangeBounds week returns Monday to Sunday', () {
      final anchor = DateTime(2025, 2, 12); // Wednesday
      final bounds = EducationAnalyticsService.rangeBounds(
        EducationTimeRange.week,
        anchor,
      );
      expect(bounds.start.weekday, 1);
      expect(bounds.start.day, 10);
      expect(bounds.end.weekday, 7);
      expect(bounds.end.day, 16);
    });

    test('rangeBounds month returns first and last day of month', () {
      final anchor = DateTime(2025, 2, 15);
      final bounds = EducationAnalyticsService.rangeBounds(
        EducationTimeRange.month,
        anchor,
      );
      expect(bounds.start, DateTime(2025, 2, 1));
      expect(bounds.end, DateTime(2025, 2, 28));
    });

    test('rangeBounds year returns Jan 1 and Dec 31', () {
      final anchor = DateTime(2025, 6, 15);
      final bounds = EducationAnalyticsService.rangeBounds(
        EducationTimeRange.year,
        anchor,
      );
      expect(bounds.start, DateTime(2025, 1, 1));
      expect(bounds.end, DateTime(2025, 12, 31));
    });

    test('withComputedProgress aggregates logs per tracker', () {
      final start = DateTime(2025, 2, 10);
      final end = DateTime(2025, 2, 16);
      final trackers = [
        EducationTracker(
          id: 't1',
          title: 'Course A',
          type: EducationTrackerType.online_course,
          metadata: TrackerMetadata(startDate: start),
          goal: const TrackerGoal(weeklyTargetMinutes: 120),
        ),
      ];
      final logs = [
        EducationLog(
          id: '1',
          date: DateTime(2025, 2, 10),
          trackerId: 't1',
          minutesStudied: 30,
        ),
        EducationLog(
          id: '2',
          date: DateTime(2025, 2, 11),
          trackerId: 't1',
          minutesStudied: 45,
        ),
      ];
      final result = EducationAnalyticsService.withComputedProgress(
        trackers: trackers,
        logsInRange: logs,
        rangeStart: start,
        rangeEnd: end,
      );
      expect(result.length, 1);
      expect(result.first.progressWeeklyMinutes, 75);
      expect(result.first.completionRateWeekly, 75 / 120);
      expect(result.first.behindByMinutes, 45);
    });

    test('computeRangeAnalytics returns totalMinutes and completionRate', () {
      final start = DateTime(2025, 2, 10);
      final end = DateTime(2025, 2, 16);
      final trackers = [
        EducationTracker(
          id: 't1',
          title: 'A',
          type: EducationTrackerType.online_course,
          metadata: TrackerMetadata(startDate: start),
          goal: const TrackerGoal(weeklyTargetMinutes: 60),
        ),
        EducationTracker(
          id: 't2',
          title: 'B',
          type: EducationTrackerType.reading,
          metadata: TrackerMetadata(startDate: start),
          goal: const TrackerGoal(weeklyTargetMinutes: 0),
        ),
      ];
      final trackersWithComputed = [
        trackers[0].withComputed(
          progressWeeklyMinutes: 30,
          completionRateWeekly: 0.5,
          behindByMinutes: 30,
        ),
        trackers[1].withComputed(progressWeeklyMinutes: 0),
      ];
      final logs = [
        EducationLog(id: '1', date: start, trackerId: 't1', minutesStudied: 30),
      ];
      final tasks = <EducationTaskEntity>[];
      final analytics = EducationAnalyticsService.computeRangeAnalytics(
        rangeStart: start,
        rangeEnd: end,
        trackersWithComputed: trackersWithComputed,
        logsInRange: logs,
        allTasks: tasks,
      );
      expect(analytics.totalMinutes, 30);
      expect(analytics.completionRatePercent, 50.0);
      expect(analytics.remainingMinutesToTarget, 30);
    });

    test('TaskRiskLevel: red for overdue or within 24h', () {
      final now = DateTime.now();
      expect(
        EducationTaskEntity.riskLevel(
          now.subtract(const Duration(hours: 1)),
          EducationTaskStatus.todo,
        ),
        TaskRiskLevel.red,
      );
      expect(
        EducationTaskEntity.riskLevel(
          now.add(const Duration(hours: 12)),
          EducationTaskStatus.todo,
        ),
        TaskRiskLevel.red,
      );
    });

    test('TaskRiskLevel: green for done or no due date', () {
      expect(
        EducationTaskEntity.riskLevel(
          DateTime.now().add(const Duration(days: 1)),
          EducationTaskStatus.done,
        ),
        TaskRiskLevel.green,
      );
      expect(
        EducationTaskEntity.riskLevel(null, EducationTaskStatus.todo),
        TaskRiskLevel.green,
      );
    });

    test('computeRangeAnalytics includes riskCounts and behindTrackers', () {
      final start = DateTime(2025, 2, 10);
      final end = DateTime(2025, 2, 16);
      final t1 = EducationTracker(
        id: 't1',
        title: 'A',
        type: EducationTrackerType.online_course,
        metadata: TrackerMetadata(startDate: start),
        goal: const TrackerGoal(weeklyTargetMinutes: 60),
      ).withComputed(progressWeeklyMinutes: 20, behindByMinutes: 40);
      final now = DateTime(2025, 2, 12);
      final dueSoonDate = now.add(const Duration(days: 2)); // within 3 days
      final tasks = [
        EducationTaskEntity(
          id: 'task1',
          title: 'Due soon',
          dueDateTime: dueSoonDate,
          createdAt: start,
          status: EducationTaskStatus.todo,
        ),
      ];
      final a = EducationAnalyticsService.computeRangeAnalytics(
        rangeStart: start,
        rangeEnd: end,
        trackersWithComputed: [t1],
        logsInRange: [],
        allTasks: tasks,
      );
      expect(a.riskCounts.dueSoon + a.riskCounts.overdue + a.riskCounts.ok, 1);
      expect(a.behindTrackers.length, 1);
      expect(a.behindTrackers.first.id, 't1');
    });

    test('computeConsistency returns streak and consistencyPercent', () {
      final start = DateTime(2025, 2, 10);
      final end = DateTime(2025, 2, 16);
      final logs = [
        EducationLog(
          id: '1',
          date: DateTime(2025, 2, 10),
          trackerId: 't1',
          minutesStudied: 45,
        ),
        EducationLog(
          id: '2',
          date: DateTime(2025, 2, 11),
          trackerId: 't1',
          minutesStudied: 30,
        ),
        EducationLog(
          id: '3',
          date: DateTime(2025, 2, 12),
          trackerId: 't1',
          minutesStudied: 60,
        ),
      ];
      final c = EducationAnalyticsService.computeConsistency(
        logsInRange: logs,
        rangeStart: start,
        rangeEnd: end,
        minimumDailyMinutes: 30,
      );
      expect(c.daysWithMinimumMinutes, 3);
      expect(c.totalDaysInRange, 7);
      expect(c.consistencyPercent, closeTo(3 / 7 * 100, 1));
    });
  });
}
