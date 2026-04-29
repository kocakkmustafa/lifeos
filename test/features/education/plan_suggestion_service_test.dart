import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/domain/services/plan_suggestion_service.dart';

void main() {
  final start = DateTime(2025, 2, 10);

  EducationTracker tracker(String id, String title, int behindByMinutes) {
    return EducationTracker(
      id: id,
      title: title,
      type: EducationTrackerType.online_course,
      metadata: TrackerMetadata(startDate: start),
      goal: const TrackerGoal(weeklyTargetMinutes: 60),
    ).withComputed(progressWeeklyMinutes: 0, behindByMinutes: behindByMinutes);
  }

  EducationTaskEntity task(String id, String title, DateTime due) {
    return EducationTaskEntity(
      id: id,
      title: title,
      dueDateTime: due,
      createdAt: start,
      status: EducationTaskStatus.todo,
      estimatedMinutes: 30,
    );
  }

  group('PlanSuggestionService', () {
    test('respects time budget cap', () {
      final trackers = [tracker('t1', 'A', 120)];
      final result = PlanSuggestionService.suggest(
        trackersWithProgress: trackers,
        incompleteTasks: [],
        timeBudgetMinutes: 30,
        focusMode: PlanFocusMode.goalFirst,
        includeRoutineBlocks: false,
      );
      final total = result.fold<int>(0, (s, i) => s + i.plannedMinutes);
      expect(total, lessThanOrEqualTo(30 + 15));
    });

    test('goalFirst prioritizes behind trackers first', () {
      final trackers = [
        tracker('t1', 'Behind A', 90),
        tracker('t2', 'Behind B', 60),
      ];
      final dueSoon = [
        task('task1', 'Urgent', DateTime.now().add(const Duration(days: 1))),
      ];
      final result = PlanSuggestionService.suggest(
        trackersWithProgress: trackers,
        incompleteTasks: dueSoon,
        timeBudgetMinutes: 90,
        focusMode: PlanFocusMode.goalFirst,
        includeRoutineBlocks: false,
      );
      expect(result.isNotEmpty, true);
      expect(result.first.trackerId, 't1');
    });

    test('deadlineFirst prioritizes urgent tasks first', () {
      final trackers = [tracker('t1', 'A', 90)];
      final dueSoon = [
        task('task1', 'Due tomorrow',
            DateTime.now().add(const Duration(days: 1))),
      ];
      final result = PlanSuggestionService.suggest(
        trackersWithProgress: trackers,
        incompleteTasks: dueSoon,
        timeBudgetMinutes: 60,
        focusMode: PlanFocusMode.deadlineFirst,
        includeRoutineBlocks: false,
      );
      expect(result.isNotEmpty, true);
      expect(result.first.taskId, 'task1');
    });

    test('suggestWithReasons returns reasons', () {
      final trackers = [tracker('t1', 'Behind', 60)];
      final result = PlanSuggestionService.suggestWithReasons(
        trackersWithProgress: trackers,
        incompleteTasks: [],
        timeBudgetMinutes: 45,
        focusMode: PlanFocusMode.goalFirst,
        includeRoutineBlocks: false,
      );
      expect(result.items.isNotEmpty, true);
      expect(result.reasons.isNotEmpty, true);
    });

    test('includes routine blocks when enabled', () {
      final trackers = <EducationTracker>[];
      final blocks = [
        const RoutineBlock(
            trackerId: 't1',
            title: 'Morning',
            startTime: '09:00',
            endTime: '10:00'),
      ];
      final result = PlanSuggestionService.suggest(
        trackersWithProgress: trackers,
        incompleteTasks: [],
        timeBudgetMinutes: 120,
        focusMode: PlanFocusMode.balanced,
        routineBlocksTomorrow: blocks,
        includeRoutineBlocks: true,
      );
      expect(result.any((i) => i.title == 'Morning'), true);
    });
  });
}
