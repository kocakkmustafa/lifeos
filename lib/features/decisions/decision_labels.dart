import 'package:lifeos/core/decisions/weekly_support.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// L2-224 — the name of a goal of [kWeeklyGoals] in the app's own words.
String decisionGoalLabel(AppLocalizations l, String goal) => switch (goal) {
  'water' => l.brainMetricWater,
  'sleep' => l.brainMetricSleep,
  'steps' => l.brainMetricSteps,
  'mood' => l.brainMetricMood,
  'workout' => l.brainMetricWorkout,
  'weight' => l.brainMetricWeight,
  'caffeine' => l.brainMetricCaffeine,
  'screen_time' => l.brainMetricScreenTime,
  'meditation' => l.brainMetricMeditation,
  'reading' => l.brainMetricReading,
  'energy' => l.brainMetricEnergy,
  kMoneyOutGoal => l.financeEntryNounExpense,
  kMoneyInGoal => l.financeEntryNounIncome,
  _ => goal,
};
