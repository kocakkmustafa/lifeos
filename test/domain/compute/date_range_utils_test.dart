import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/utils/date_range_utils.dart';

void main() {
  group('DateRangeUtils', () {
    test('getWeekStart returns correct Monday', () {
      // 2026-02-22 is Sunday
      final sunday = DateTime(2026, 2, 22, 14, 30);
      final weekStart = DateRangeUtils.getWeekStart(sunday);
      
      expect(weekStart.year, 2026);
      expect(weekStart.month, 2);
      expect(weekStart.day, 16); // Monday
      expect(weekStart.hour, 0);
      expect(weekStart.minute, 0);
      expect(weekStart.second, 0);
      expect(weekStart.millisecond, 0);

      // 2026-02-16 is Monday
      final monday = DateTime(2026, 2, 16, 8, 0);
      final weekStart2 = DateRangeUtils.getWeekStart(monday);
      
      expect(weekStart2.year, 2026);
      expect(weekStart2.month, 2);
      expect(weekStart2.day, 16); // Still Monday
      expect(weekStart2.hour, 0);
    });

    test('getMonthStart returns 1st day of the month', () {
      final date = DateTime(2026, 2, 22, 14, 30);
      final monthStart = DateRangeUtils.getMonthStart(date);
      
      expect(monthStart.year, 2026);
      expect(monthStart.month, 2);
      expect(monthStart.day, 1);
      expect(monthStart.hour, 0);
      expect(monthStart.minute, 0);
      expect(monthStart.second, 0);
      expect(monthStart.millisecond, 0);
    });
  });
}
