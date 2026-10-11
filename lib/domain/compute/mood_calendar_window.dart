/// Seven chronological dates in the current device's local calendar, ending
/// on [now]'s local day. Calendar constructors normalize month/year boundaries;
/// elapsed 24-hour subtraction can miss a day across an offset transition.
List<DateTime> moodTrendCalendarWindow(DateTime now) {
  final local = now.toLocal();
  return List.generate(
    7,
    (i) => DateTime(local.year, local.month, local.day - 6 + i),
    growable: false,
  );
}
