// LIFE-UI-04 — Yaşam ana, hedef kurma, alışkanlık ve çeyrek planı ekran
// metinleri. Metinler ARB'dedir (`yasamStrings*`, LIFE-019 life_strings
// dilim 2b). LifeStrings uzantısıdır.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsYasamAna on LifeStrings {
  // Yaşam ana
  String get yasamSections => l10n.yasamStringsSections;
  String get yasamAlignmentBarLabel => l10n.yasamStringsAlignmentBarLabel;

  // Hedef kurma (sohbette)
  String get goalIntroTitle => l10n.yasamStringsGoalIntroTitle;
  String get goalIntroBody => l10n.yasamStringsGoalIntroBody;
  String get goalSafetyNote => l10n.yasamStringsGoalSafetyNote;
  String get goalsSaved => l10n.yasamStringsGoalsSaved;
  String get goalsNoneSaved => l10n.yasamStringsGoalsNoneSaved;

  // Alışkanlıklar
  String get habitsTitle => l10n.yasamStringsHabitsTitle;
  String get habitsEmpty => l10n.yasamStringsHabitsEmpty;
  String streakDays(int n) => l10n.yasamStringsStreakDays(n);
  String get habitDoneToday => l10n.yasamStringsHabitDoneToday;
  String get habitNotYet => l10n.yasamStringsHabitNotYet;

  // Çeyrek planı
  String weekOf(int w) => l10n.yasamStringsWeekOf(w);
  String get qpGoals => l10n.yasamStringsQpGoals;
  String get qpEmptyBody => l10n.yasamStringsQpEmptyBody;
  String get qpTimeline => l10n.yasamStringsQpTimeline;
  String get qpNoMilestones => l10n.yasamStringsQpNoMilestones;
}
