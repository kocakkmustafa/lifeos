import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/education/education_compute_service.dart';

void main() {
  late EducationComputeService computeService;

  setUp(() {
    computeService = EducationComputeService();
  });

  group('EducationComputeService calculateDailyBaseMinutes', () {
    test('distributes 10 hours over 5 days correctly', () {
      final daily = computeService.calculateDailyBaseMinutes(
        targetWeeklyHours: 10,
        availableDays: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
      );
      // 10 hours = 600 minutes / 5 = 120 minutes/day
      expect(daily, 120);
    });

    test('handles 0 target hours gracefully', () {
      final daily = computeService.calculateDailyBaseMinutes(
        targetWeeklyHours: 0,
        availableDays: ['Monday'],
      );
      expect(daily, 0);
    });
  });

  group('EducationComputeService distributeStudyMinutes', () {
    test('evenly splits 5 hours between 2 courses over 3 days', () {
      // 5 hours = 300 minutes.
      // 2 courses without strict targets.
      // Leftover per course = 150 minutes.
      // 150 / 3 days = 50 minutes per day per course.
      final result = computeService.distributeStudyMinutes(
        targetWeeklyHours: 5,
        availableDays: ['Monday', 'Wednesday', 'Friday'],
        courses: [
          {'id': 'course_math'},
          {'id': 'course_science'},
        ],
      );

      expect(result['course_math']!['Monday'], 50);
      expect(result['course_science']!['Friday'], 50);
    });

    test('respects strict course targets before leftovers', () {
      // 10 hours = 600 minutes.
      // math strict = 300 minutes (100 min/day)
      // physics strict = 120 minutes (40 min/day)
      // remaining = 180 minutes.
      // history (no target) = gets 180 min (60 min/day).
      final result = computeService.distributeStudyMinutes(
        targetWeeklyHours: 10,
        availableDays: ['Mon', 'Wed', 'Fri'],
        courses: [
          {'id': 'math', 'targetWeeklyMinutes': 300},
          {'id': 'physics', 'targetWeeklyMinutes': 120},
          {'id': 'history'},
        ],
      );

      expect(result['math']!['Mon'], 100);
      expect(result['physics']!['Wed'], 40);
      expect(result['history']!['Fri'], 60);
    });
  });
}
