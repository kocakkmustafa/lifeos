// LIFE-UI-04 — Sağlık ayrıntı ekranları (kan tahlili, toparlanma, stres ve
// zihin, zaman çizelgesi, analiz, Programın) ortak metinleri.
//
// Metinler ARB'dedir (`saglikDetayStrings*`, LIFE-019 life_strings dilim 3a).
// life_strings.dart'a dokunulmaz; bu dosya yalnız sağlık ayrıntı alanına aittir.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsHealthDetail on LifeStrings {
  // Kan tahlili
  String bloodLastTest(String date) =>
      l10n.saglikDetayStringsBloodLastTest(date);
  String get bloodValuesWord => l10n.saglikDetayStringsBloodValuesWord;
  String bloodReference(String low, String high, String unit) =>
      l10n.saglikDetayStringsBloodReference(low, high, unit);
  String get thisValue => l10n.saglikDetayStringsThisValue;
  String get consultTag => l10n.saglikDetayStringsConsultTag;

  // Toparlanma
  String get recoveryToday => l10n.saglikDetayStringsRecoveryToday;
  String recoveryScoreOf100(String score) => '$score / 100';
  String get factors => l10n.saglikDetayStringsFactors;
  String get recoveryEmptyBody => l10n.saglikDetayStringsRecoveryEmptyBody;

  // Stres ve zihin
  String get stressDailyEmpty => l10n.saglikDetayStringsStressDailyEmpty;

  // Zaman çizelgesi

  // Analiz
  String get analysisHeroLabel => l10n.saglikDetayStringsAnalysisHeroLabel;
  String analysisHeroCaption(int perf, int def) =>
      l10n.saglikDetayStringsAnalysisHeroCaption(perf, def);
  String get analysisCountWord => l10n.saglikDetayStringsAnalysisCountWord;
  String get severityAlert => l10n.saglikDetayStringsSeverityAlert;
  String get severityWarning => l10n.saglikDetayStringsSeverityWarning;
  String get severityNudge => l10n.saglikDetayStringsSeverityNudge;
  String get severityInfo => l10n.saglikDetayStringsSeverityInfo;

  // Programın
  String get programTrainingTab => l10n.saglikDetayStringsProgramTrainingTab;
  String get programNutritionTab => l10n.saglikDetayStringsProgramNutritionTab;
  String get programMedsTab => l10n.saglikDetayStringsProgramMedsTab;
  String get programRoutineTab => l10n.saglikDetayStringsProgramRoutineTab;
  String get programReadOnlyNote => l10n.saglikDetayStringsProgramReadOnlyNote;
  String get programActive => l10n.saglikDetayStringsProgramActive;
  String get programPaused => l10n.saglikDetayStringsProgramPaused;
}
