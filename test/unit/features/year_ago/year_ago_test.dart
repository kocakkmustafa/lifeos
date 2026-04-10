import 'package:flutter_test/flutter_test.dart';

/// Computes the date exactly one year ago from the given [date].
/// Uses calendar subtraction (year - 1) to handle leap years correctly,
/// clamping the day if necessary (e.g., Feb 29 -> Feb 28 in non-leap year).
DateTime oneYearAgo(DateTime date) {
  final targetYear = date.year - 1;
  final targetMonth = date.month;
  // Clamp day to the last day of the target month/year.
  final lastDayOfTargetMonth =
      DateTime(targetYear, targetMonth + 1, 0).day;
  final targetDay =
      date.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : date.day;
  return DateTime(targetYear, targetMonth, targetDay);
}

void main() {
  group('Year-ago date calculation', () {
    test('one year ago from 2026-04-10 is 2025-04-10', () {
      final date = DateTime(2026, 4, 10);
      final result = oneYearAgo(date);
      expect(result, equals(DateTime(2025, 4, 10)));
    });

    test('one year ago from a regular date preserves month and day', () {
      final date = DateTime(2025, 7, 15);
      final result = oneYearAgo(date);
      expect(result.year, equals(2024));
      expect(result.month, equals(7));
      expect(result.day, equals(15));
    });

    test('Duration(days: 365) produces roughly one year difference', () {
      final now = DateTime(2026, 4, 10);
      final yearAgo = now.subtract(const Duration(days: 365));
      // 2026 is not a leap year, so 365 days back lands on 2025-04-10
      expect(yearAgo.year, equals(2025));
      expect(yearAgo.month, equals(4));
      expect(yearAgo.day, equals(10));
    });
  });

  group('Leap year handling', () {
    test('one year ago from 2024-02-29 (leap) gives 2023-02-28', () {
      final leapDate = DateTime(2024, 2, 29);
      final result = oneYearAgo(leapDate);
      expect(result, equals(DateTime(2023, 2, 28)));
    });

    test('one year ago from 2025-02-28 gives 2024-02-28 (leap year target)', () {
      final date = DateTime(2025, 2, 28);
      final result = oneYearAgo(date);
      expect(result, equals(DateTime(2024, 2, 28)));
    });
  });
}
