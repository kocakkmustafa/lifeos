// LIFE-UI-04 — Sağlık ön ekranları (Uyku, Stres, İlaç, Beslenme, Su, Antrenman,
// Kardiyo, Esneme) ortak metinleri. Metinler ARB'dedir (`saglikStrings*`,
// LIFE-019 life_strings dilim 3b).
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsSaglik on LifeStrings {
  // Uyku
  String get sleepDetail => l10n.saglikStringsSleepDetail;
  String get week => l10n.saglikStringsWeek;
  String get month => l10n.saglikStringsMonth;
  String sleepAvgLabel(int days) => l10n.saglikStringsSleepAvgLabel(days);
  String get sleepBest => l10n.saglikStringsSleepBest;
  String get sleepShortest => l10n.saglikStringsSleepShortest;
  String sleepChartTitle(int days) => l10n.saglikStringsSleepChartTitle(days);
  String get sleepTarget7 => l10n.saglikStringsSleepTarget7;
  String get lastNight => l10n.saglikStringsLastNight;
  String get sleepTotal => l10n.saglikStringsSleepTotal;
  String get sleepInBed => l10n.saglikStringsSleepInBed;
  String get sleepAwake => l10n.saglikStringsSleepAwake;
  String get sleepScore => l10n.saglikStringsSleepScore;
  String get sleepScoreHow => l10n.saglikStringsSleepScoreHow;
  String lastRecordOf(int day, int month) =>
      l10n.saglikStringsLastRecordOf(day, month);
  String get sleepEfficiency => l10n.saglikStringsSleepEfficiency;
  String get sleepEmpty => l10n.saglikStringsSleepEmpty;
  String sleepInsightBelow(int pct) => l10n.saglikStringsSleepInsightBelow(pct);
  String sleepInsightMeets(int nights) =>
      l10n.saglikStringsSleepInsightMeets(nights);
  String get hourUnit => l10n.saglikStringsHourUnit;
  String get minUnit => l10n.saglikStringsMinUnit;

  /// `432` → "7 sa 12 dk" / "7 h 12 min".
  String hoursMinutes(num minutes) {
    final total = minutes.round();
    final h = total ~/ 60;
    final m = total % 60;
    if (h == 0) return '$m $minUnit';
    if (m == 0) return '$h $hourUnit';
    return '$h $hourUnit $m $minUnit';
  }

  // Ortak
  String get noData => l10n.saglikStringsNoData;
  String get stressFactors => l10n.saglikStringsStressFactors;
  String get stressNoInputsNote => l10n.saglikStringsStressNoInputsNote;
  String get medsTaken => l10n.saglikStringsMedsTaken;
  String get medsPending => l10n.saglikStringsMedsPending;
  String get medsEmpty => l10n.saglikStringsMedsEmpty;
  String get mealsEmpty => l10n.saglikStringsMealsEmpty;
  String get kcalUnit => 'kcal';
  String get waterToday => l10n.saglikStringsWaterToday;
  String get waterEmpty => l10n.saglikStringsWaterEmpty;
  String get waterLogs => l10n.saglikStringsWaterLogs;
  String waterGoal(int ml) => l10n.saglikStringsWaterGoal(ml);
  String get workoutRest => l10n.saglikStringsWorkoutRest;
  String get programToday => l10n.saglikStringsProgramToday;
  String get cardioEmpty => l10n.saglikStringsCardioEmpty;
  String get stretchEmpty => l10n.saglikStringsStretchEmpty;
  String get done => l10n.saglikStringsDone;
}
