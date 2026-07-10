import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/education_log.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';

// Helper to override standard providers with fixed values
// activeTrackersProvider is a Provider
// educationLogsInRangeProvider is a FutureProvider
// educationTasksProvider is a StreamProvider
// educationRangeProvider is a StateNotifierProvider

class MockEducationRangeNotifier extends EducationRangeNotifier {
  final PlatformDateRange fixedRange;
  MockEducationRangeNotifier(this.fixedRange) : super();

  @override
  PlatformDateRange get state => fixedRange;
}

void main() {
  group('EducationAnalyticsService', () {
    test('computeMetrics basics', () async {
      final now = DateTime.now();
      final fixedRange = PlatformDateRange(
        type: TimeRangeType.week,
        start: now.subtract(const Duration(days: 1)),
        end: now.add(const Duration(days: 1)),
        anchor: now,
      );

      final trackers = [
        EducationTracker(
          id: 't1',
          title: 'Math',
          type: EducationTrackerType.university_course,
          priority: EducationPriority.high,
          goal: const TrackerGoal(weeklyTargetMinutes: 100),
          isActive: true,
          metadata: TrackerMetadata(startDate: DateTime(2023)),
        ),
      ];

      final logs = [
        EducationLog(
            id: 'l1',
            date: DateTime.now(),
            trackerId: 't1',
            minutesStudied: 50,
            tasksCompletedCount: 0),
      ];

      final container = ProviderContainer(
        overrides: [
          // Override the Range Provider
          educationRangeProvider.overrideWith((ref) {
            return EducationRangeNotifier()..setAnchor(fixedRange.anchor);
          }),

          // Override logs
          educationLogsInRangeProvider.overrideWith((ref) => logs),

          // Override active trackers
          activeTrackersProvider.overrideWith((ref) => trackers),

          // Override tasks
          educationTasksProvider.overrideWith((ref) => Stream.value([])),
        ],
      );

      // Force the range state if needed (or just assume initial is okayish, but we want exact range)
      // Actually, standard EducationRangeNotifier initializes to current week.
      // The service reads `ref.read(educationRangeProvider)`.

      final service = container.read(educationAnalyticsServiceProvider);

      final metrics = await service.computeMetrics();

      expect(metrics.totalMinutes, 50); // service exposes raw minutes only;
      // display formatting (e.g. "0h 50m") now lives in the widget via l10n.
      // 50 / 100 = 0.5
      expect(metrics.goalCompletionRate, 0.5);
      // check enriched
      final t = metrics.trackersWithStats.first;
      // In service we map to 'progressWeeklyMinutes' for Week range
      expect(t.progressWeeklyMinutes, 50);
      expect(t.healthScore, 50);

      container.dispose();
    });

    test('computeMetrics empty', () async {
      final container = ProviderContainer(
        overrides: [
          educationLogsInRangeProvider.overrideWith((ref) => []),
          activeTrackersProvider.overrideWith((ref) => []),
          educationTasksProvider.overrideWith((ref) => Stream.value([])),
        ],
      );

      final service = container.read(educationAnalyticsServiceProvider);
      final metrics = await service.computeMetrics();

      expect(metrics.totalMinutes, 0);
      expect(metrics.goalCompletionRate, 0.0);

      container.dispose();
    });
  });
}
