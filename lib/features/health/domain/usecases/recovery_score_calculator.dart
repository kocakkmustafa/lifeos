/// Calculates a recovery score from sleep quality, mood and rest days.
///
/// All inputs should be in the range 0–10. The output is clamped to 0–10.
///
/// Formula:
///   recovery = (sleepQuality × 0.4) + (mood × 0.3) + (restDays × 0.3)
double calculateRecovery({
  required double sleepQuality,
  required double mood,
  required double restDays,
}) {
  final score =
      (sleepQuality * 0.4) + (mood * 0.3) + (restDays * 0.3);
  return score.clamp(0.0, 10.0);
}
