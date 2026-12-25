import 'package:lifeos/l10n/app_localizations.dart';

/// İçgörü etiket ve cümleleri, BuildContext gerektirmeden. Yalnız
/// uygulamanın içinde gösterilir, bildirim bu cümleleri taşımaz; hiçbir dil hardcoded değildir.
String? canonicalInsightLabel(AppLocalizations l10n, String kind) {
  switch (kind) {
    case 'water':
      return l10n.brainMetricWater;
    case 'sleep':
      return l10n.brainMetricSleep;
    case 'steps':
      return l10n.brainMetricSteps;
    case 'mood':
      return l10n.brainMetricMood;
    case 'workout':
      return l10n.brainMetricWorkout;
    case 'weight':
      return l10n.brainMetricWeight;
    case 'caffeine':
      return l10n.brainMetricCaffeine;
    case 'screen_time':
      return l10n.brainMetricScreenTime;
    case 'meditation':
      return l10n.brainMetricMeditation;
    case 'reading':
      return l10n.brainMetricReading;
    case 'gratitude':
      return l10n.brainMetricGratitude;
    case 'energy':
      return l10n.brainMetricEnergy;
    case 'cycle_phase':
      return l10n.brainMetricCyclePhase;
    case 'anxiety':
      return l10n.brainMetricAnxiety;
    case 'height':
      return l10n.brainMetricHeight;
    case 'spending':
      return l10n.brainMetricSpending;
    case 'calories':
      return l10n.brainMetricCalories;
    default:
      return null;
  }
}

/// L2-167: the word for [kind] where the person decides what leaves the
/// phone. The app's own word first; a name the person gave ([personNamed],
/// e.g. the name of their routine) stays as given; anything else (a raw id or
/// a name the app stored in one language) gives null, and such a kind does
/// not go.
String? mcpKindWord(
  AppLocalizations l10n,
  String kind, {
  String? storedLabel,
  bool personNamed = false,
}) {
  final word = canonicalInsightLabel(l10n, kind);
  if (word != null) return word;
  final name = storedLabel?.trim();
  if (!personNamed || name == null || name.isEmpty || name == kind) {
    return null;
  }
  return name;
}

/// Kanonik etiket; yoksa kullanıcının verdiği tür adı (çevrilmez).
String insightLabelFor(AppLocalizations l10n, String kind) =>
    canonicalInsightLabel(l10n, kind) ?? kind;

/// "A arttığında (ertesi gün) B artma/azalma eğiliminde" — nedensellik ima
/// etmeyen içgörü cümlesi.
String insightSentenceFor(
  AppLocalizations l10n, {
  required String a,
  required String b,
  required int lagDays,
  required bool positive,
}) {
  final la = insightLabelFor(l10n, a);
  final lb = insightLabelFor(l10n, b);
  if (lagDays >= 2) {
    return positive
        ? l10n.brainInsightSentenceLaterPositive(la, lb, lagDays)
        : l10n.brainInsightSentenceLaterNegative(la, lb, lagDays);
  }
  if (lagDays > 0) {
    return positive
        ? l10n.brainInsightSentenceLaggedPositive(la, lb)
        : l10n.brainInsightSentenceLaggedNegative(la, lb);
  }
  return positive
      ? l10n.brainInsightSentencePositive(la, lb)
      : l10n.brainInsightSentenceNegative(la, lb);
}
