/// The `yyyy-MM-dd` day of a stored finance row. The finance writer
/// (`DailyFinanceEntry.toJson`) stores the day as `date`, a local midnight
/// ISO string, not as `dateKey`: the day is the first 10 characters of
/// `date` when they form a day, else `dateKey`; null when neither does.
String? financeEntryDay(Map<dynamic, dynamic> row) {
  final date = row['date'];
  if (date is String && date.length >= 10 && _isDay(date.substring(0, 10))) {
    return date.substring(0, 10);
  }
  final key = row['dateKey'];
  return key is String && _isDay(key) ? key : null;
}

bool _isDay(String s) => RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s);
