// DateRangeUtils helper class for summary calculation.
// Provides pure functions to calculate week and month boundaries.

class DateRangeUtils {
  /// Returns the start of the week (Monday) for a given date.
  /// The time is set to 00:00:00.000.
  static DateTime getWeekStart(DateTime date) {
    // Iso8601 specifies Monday as 1, Sunday as 7.
    // So dayOfWeek - 1 is the number of days to subtract to get Monday.
    int daysToSubtract = date.weekday - 1;
    DateTime monday = date.subtract(Duration(days: daysToSubtract));
    return DateTime(monday.year, monday.month, monday.day);
  }

  /// Returns the start of the month for a given date.
  /// The time is set to 00:00:00.000.
  static DateTime getMonthStart(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }
}
