import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/education/domain/services/spaced_repetition_service.dart';
import 'package:lifeos/features/education/domain/services/pomodoro_service.dart';

void main() {
  group('SpacedRepetitionService', () {
    const service = SpacedRepetitionService();

    test('first good review sets interval to 1 day', () {
      final item = ReviewItem(
        id: '1', trackerId: 't1', title: 'Test',
        createdAt: DateTime.now(),
        nextReviewDate: DateTime.now(),
      );
      final updated = service.processReview(item, ReviewResponse.good);
      expect(updated.intervalDays, 1);
      expect(updated.repetitionCount, 1);
    });

    test('second good review sets interval to 6 days', () {
      final item = ReviewItem(
        id: '1', trackerId: 't1', title: 'Test',
        createdAt: DateTime.now(),
        nextReviewDate: DateTime.now(),
        repetitionCount: 1,
        intervalDays: 1,
      );
      final updated = service.processReview(item, ReviewResponse.good);
      expect(updated.intervalDays, 6);
      expect(updated.repetitionCount, 2);
    });

    test('again resets repetitions to 0', () {
      final item = ReviewItem(
        id: '1', trackerId: 't1', title: 'Test',
        createdAt: DateTime.now(),
        nextReviewDate: DateTime.now(),
        repetitionCount: 5,
        intervalDays: 30,
      );
      final updated = service.processReview(item, ReviewResponse.again);
      expect(updated.repetitionCount, 0);
      expect(updated.intervalDays, 1);
    });

    test('easy review increases ease factor', () {
      final item = ReviewItem(
        id: '1', trackerId: 't1', title: 'Test',
        createdAt: DateTime.now(),
        nextReviewDate: DateTime.now(),
        easeFactor: 2.5,
      );
      final updated = service.processReview(item, ReviewResponse.easy);
      expect(updated.easeFactor, greaterThan(2.5));
    });

    test('getDueItems filters by date', () {
      final items = [
        ReviewItem(
          id: '1', trackerId: 't1', title: 'Due',
          createdAt: DateTime.now(),
          nextReviewDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
        ReviewItem(
          id: '2', trackerId: 't1', title: 'Future',
          createdAt: DateTime.now(),
          nextReviewDate: DateTime.now().add(const Duration(days: 5)),
        ),
      ];
      final due = service.getDueItems(items);
      expect(due.length, 1);
      expect(due.first.title, 'Due');
    });
  });

  group('PomodoroService', () {
    test('after work phase goes to short break', () {
      final next = PomodoroService.nextPhase(FocusPhase.work, 0, 4);
      expect(next, FocusPhase.shortBreak);
    });

    test('after 4th work phase goes to long break', () {
      final next = PomodoroService.nextPhase(FocusPhase.work, 3, 4);
      expect(next, FocusPhase.longBreak);
    });

    test('after break goes to work', () {
      final next = PomodoroService.nextPhase(FocusPhase.shortBreak, 1, 4);
      expect(next, FocusPhase.work);
    });

    test('phaseDurationSeconds returns correct values', () {
      const config = PomodoroConfig();
      expect(PomodoroService.phaseDurationSeconds(FocusPhase.work, config), 1500);
      expect(PomodoroService.phaseDurationSeconds(FocusPhase.shortBreak, config), 300);
      expect(PomodoroService.phaseDurationSeconds(FocusPhase.longBreak, config), 900);
    });

    test('computeStats handles empty sessions', () {
      final stats = PomodoroService.computeStats([]);
      expect(stats.totalMinutes, 0);
      expect(stats.totalSessions, 0);
    });

    test('computeStats finds best hour', () {
      final sessions = [
        const FocusSessionData(durationMinutes: 50, startHour: 9, weekday: 1, focusScore: 85),
        const FocusSessionData(durationMinutes: 25, startHour: 14, weekday: 2, focusScore: 70),
        const FocusSessionData(durationMinutes: 45, startHour: 9, weekday: 3, focusScore: 90),
      ];
      final stats = PomodoroService.computeStats(sessions);
      expect(stats.bestHourOfDay, 9);
      expect(stats.totalMinutes, 120);
    });
  });
}
