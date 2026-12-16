// LIFE-UI-04 — Sağlık ekranları metinleri. Metinler ARB'dedir (`healthStrings*`,
// LIFE-019 life_strings dilim 4a + 4b).
// Ekranlar gösterir, sohbet yazar: giriş formları yok, yerine sohbet satırı.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsHealth on LifeStrings {
  // Ana Sağlık ekranı
  String get healthTitle => l10n.healthStringsHealthTitle;
  String get healthReadiness => l10n.healthStringsHealthReadiness;
  String get healthOutOf100 => l10n.healthStringsHealthOutOf100;
  String healthConfidence(int pct) => l10n.healthStringsHealthConfidence(pct);
  String get healthNoScore => l10n.healthStringsHealthNoScore;

  String get areaTraining => l10n.healthStringsAreaTraining;
  String get areaTrainingSub => l10n.healthStringsAreaTrainingSub;
  String get areaNutrition => l10n.healthStringsAreaNutrition;
  String get areaNutritionSub => l10n.healthStringsAreaNutritionSub;
  String get areaHydration => l10n.healthStringsAreaHydration;
  String get areaHydrationSub => l10n.healthStringsAreaHydrationSub;
  String get areaSleep => l10n.healthStringsAreaSleep;
  String get areaSleepSub => l10n.healthStringsAreaSleepSub;
  String get areaMeds => l10n.healthStringsAreaMeds;
  String get areaMedsSub => l10n.healthStringsAreaMedsSub;
  String get areaBiology => l10n.healthStringsAreaBiology;
  String get areaBiologySub => l10n.healthStringsAreaBiologySub;
  String get areaBloodwork => l10n.healthStringsAreaBloodwork;
  String get areaBloodworkSub => l10n.healthStringsAreaBloodworkSub;
  String get areaBody => l10n.healthStringsAreaBody;
  String get areaBodySub => l10n.healthStringsAreaBodySub;
  String get areaStress => l10n.healthStringsAreaStress;
  String get areaStressSub => l10n.healthStringsAreaStressSub;
  String get areaChronic => l10n.healthStringsAreaChronic;
  String get areaChronicSub => l10n.healthStringsAreaChronicSub;
  String get areaTimeline => l10n.healthStringsAreaTimeline;
  String get areaTimelineSub => l10n.healthStringsAreaTimelineSub;
  String get areaHealthAnalytics => l10n.healthStringsAreaHealthAnalytics;
  String get areaHealthAnalyticsSub => l10n.healthStringsAreaHealthAnalyticsSub;
  String sessionsValue(int n) => l10n.healthStringsSessionsValue(n);
  String activeMedsValue(int n) => l10n.healthStringsActiveMedsValue(n);

  // Ortak
  String get loading => l10n.healthStringsLoading;
  String get loadError => l10n.healthStringsLoadError;
  String get seeAll => l10n.healthStringsSeeAll;
  String get bloodworkLink => l10n.healthStringsBloodworkLink;

  // Antrenman
  String get trainingSessions => l10n.healthStringsTrainingSessions;
  String get trainingEmpty => l10n.healthStringsTrainingEmpty;
  String get bodyComposition => l10n.healthStringsBodyComposition;
  String get bodyEmpty => l10n.healthStringsBodyEmpty;

  // Beslenme
  String get nutritionToday => l10n.healthStringsNutritionToday;
  String get nutritionEmpty => l10n.healthStringsNutritionEmpty;
  String get meals => l10n.healthStringsMeals;
  String get calories => l10n.healthStringsCalories;
  String get protein => l10n.healthStringsProtein;
  String get carbs => l10n.healthStringsCarbs;
  String get fat => l10n.healthStringsFat;
  String caloriesOfTarget(int target) =>
      l10n.healthStringsCaloriesOfTarget(target);

  // Biyoloji
  String get vitals => l10n.healthStringsVitals;
  String get vitalsEmpty => l10n.healthStringsVitalsEmpty;

  // İlaç
  String get medsToday => l10n.healthStringsMedsToday;
  String get medsEmpty => l10n.healthStringsMedsEmpty;
  String get taken => l10n.healthStringsTaken;
  String get pending => l10n.healthStringsPending;
  String get supplementStack => l10n.healthStringsSupplementStack;

  // Kronik
  String get chronicTitle => l10n.healthStringsChronicTitle;
  String get chronicIntro => l10n.healthStringsChronicIntro;

  // Vücut ölçüleri
  String get bodyTitle => l10n.healthStringsBodyTitle;
  String get bodyRecords => l10n.healthStringsBodyRecords;
  String get bodyNone => l10n.healthStringsBodyNone;

  // Skor ayrıntısı
  String get scoreTitle => l10n.healthStringsScoreTitle;
  String get components => l10n.healthStringsComponents;
  String get howTitle => l10n.healthStringsHowTitle;
  String get lowConfidence => l10n.healthStringsLowConfidence;

  // PSS-10
  String get pssBody => l10n.healthStringsPssBody;
  String get pssSafety => l10n.healthStringsPssSafety;
}
