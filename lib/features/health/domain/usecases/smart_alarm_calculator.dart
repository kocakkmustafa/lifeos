/// Calculates optimal bedtimes based on 90-minute sleep cycles.
///
/// Each sleep cycle is 90 minutes. An additional 15-minute fall-asleep buffer
/// is added to every suggestion.
///
/// Returns a list of optimal bedtimes for [cycles] down to 3 cycles,
/// ordered from most cycles (earliest bedtime) to fewest (latest bedtime).
List<DateTime> calculateOptimalAlarms(
  DateTime targetWakeUp, {
  int cycles = 6,
}) {
  const cycleDuration = Duration(minutes: 90);
  const fallAsleepBuffer = Duration(minutes: 15);

  final results = <DateTime>[];

  for (var c = cycles; c >= 3; c--) {
    final sleepDuration = cycleDuration * c;
    final bedtime = targetWakeUp.subtract(sleepDuration + fallAsleepBuffer);
    results.add(bedtime);
  }

  return results;
}
