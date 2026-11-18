/// Computes recurrence dates for recurring transactions and subscriptions.
class RecurrenceEngine {
  const RecurrenceEngine();

  DateTime computeNextDueDate({
    required DateTime fromDate,
    required String frequency,
    int? intervalDays,
    int? dayOfMonth,
  }) {
    switch (frequency) {
      case 'daily':
        return fromDate.add(const Duration(days: 1));
      case 'weekly':
        return fromDate.add(const Duration(days: 7));
      case 'biweekly':
        return fromDate.add(const Duration(days: 14));
      case 'monthly':
        return _nextMonthlyDate(fromDate, dayOfMonth ?? fromDate.day);
      case 'quarterly':
        return _nextMonthlyDate(
          fromDate,
          dayOfMonth ?? fromDate.day,
          monthsAhead: 3,
        );
      case 'yearly':
        return DateTime(fromDate.year + 1, fromDate.month, fromDate.day);
      case 'custom':
        return fromDate.add(Duration(days: intervalDays ?? 30));
      default:
        return fromDate.add(const Duration(days: 30));
    }
  }

  DateTime _nextMonthlyDate(
    DateTime from,
    int targetDay, {
    int monthsAhead = 1,
  }) {
    int nextMonth = from.month + monthsAhead;
    int nextYear = from.year;
    while (nextMonth > 12) {
      nextMonth -= 12;
      nextYear++;
    }
    final maxDay = DateTime(nextYear, nextMonth + 1, 0).day;
    final clampedDay = targetDay == -1 ? maxDay : targetDay.clamp(1, maxDay);
    return DateTime(nextYear, nextMonth, clampedDay);
  }

  List<DateTime> projectOccurrences({
    required DateTime startDate,
    required DateTime endDate,
    required String frequency,
    int? intervalDays,
    int? dayOfMonth,
  }) {
    final occurrences = <DateTime>[];
    var current = startDate;
    while (current.isBefore(endDate)) {
      occurrences.add(current);
      current = computeNextDueDate(
        fromDate: current,
        frequency: frequency,
        intervalDays: intervalDays,
        dayOfMonth: dayOfMonth,
      );
    }
    return occurrences;
  }

  double? detectPriceChange(double currentAmount, double? previousAmount) {
    if (previousAmount == null || previousAmount == 0) return null;
    final change = ((currentAmount - previousAmount) / previousAmount) * 100;
    return change.abs() > 0.01 ? change : null;
  }

  double totalMonthlyRecurringCost(List<RecurringRuleSummary> rules) {
    double total = 0;
    for (final rule in rules) {
      if (rule.type != 'expense') continue;
      switch (rule.frequency) {
        case 'daily':
          total += rule.amount * 30;
        case 'weekly':
          total += rule.amount * 4.33;
        case 'biweekly':
          total += rule.amount * 2.17;
        case 'monthly':
          total += rule.amount;
        case 'quarterly':
          total += rule.amount / 3;
        case 'yearly':
          total += rule.amount / 12;
        case 'custom':
          total += rule.amount * (30.0 / (rule.intervalDays ?? 30));
      }
    }
    return total;
  }
}

class RecurringRuleSummary {
  final String type;
  final String frequency;
  final double amount;
  final int? intervalDays;

  const RecurringRuleSummary({
    required this.type,
    required this.frequency,
    required this.amount,
    this.intervalDays,
  });
}
