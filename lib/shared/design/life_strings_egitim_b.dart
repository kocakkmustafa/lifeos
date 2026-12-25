// LIFE-UI-06 (A2) — Eğitim plan / değerlendirme / analiz / geçmiş / rutin
// ekranlarının metinleri.
//
// Metinler ARB'dedir (`lifeStrings*` anahtarları, 14 dil). Kaynak: tuval Egitim4, Egitim8.
//
// DÜRÜSTLÜK: sohbet Eğitim'de yalnız ÇALIŞMA KAYDI yazar (Drift
// `study_daily_logs`). Bu yüzden `studyChatAdd` yalnız o depoyu okuyan
// ekranlarda (değerlendirme, analiz, geçmiş); plan ve rutin ekranları
// `chatAsk` kullanır. Hiçbir metin sohbetin yapamadığı şeyi vaat etmez.
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_strings.dart';

/// Yüzde, sonlu değilse null. Negatif 0'a çekilir (round() sonsuzda çöker).
String? eduPercent(double? ratio) {
  if (ratio == null || !ratio.isFinite) return null;
  return lifePercent(ratio < 0 ? 0 : ratio * 100);
}

extension LifeStringsEgitimB on LifeStrings {
  // eduDuration / eduLoadError / eduRetry: life_strings_egitim_a.dart.
  String eduDays(int n) => l10n.lifeTextEduDays(n);

  // Haftalık plan
  String get eduPlanTitle => l10n.lifeTextEduPlanTitle;
  String get eduPlanHeroLabel => l10n.educationTrackerDetailWeeklyGoal;
  String eduPlanCourseCount(int n) => l10n.lifeTextEduPlanCourseCount(n);
  String get eduPlanCoursesLabel => l10n.lifeTextEduPlanCoursesLabel;
  String get eduPlanEmpty => l10n.lifeTextEduPlanEmpty;

  // Haftalık değerlendirme
  String get eduReviewTitle => l10n.educationHubWeeklyReviewTitle;
  String get eduReviewHeroLabel => l10n.educationTrackerDetailThisWeek;
  String eduReviewVsPlan(String done, String planned) =>
      l10n.lifeTextEduReviewVsPlan(done, planned);
  String eduReviewNoPlan(String done) => l10n.lifeTextEduReviewNoPlan(done);
  String get eduReviewStudied => l10n.lifeTextEduReviewStudied;
  String get eduReviewPlanned => l10n.lifeTextEduReviewPlanned;
  String get eduReviewSubjects => l10n.lifeTextEduReviewSubjects;
  String get eduReviewEmpty => l10n.lifeTextEduReviewEmpty;
  String eduSubjectOf(String done, String planned) =>
      l10n.lifeTextEduSubjectOf(done, planned);
  String get eduSubjectReached => l10n.lifeTextEduSubjectReached;
  String get eduSubjectLow => l10n.lifeTextEduSubjectLow;
  String get eduSubjectOnTrack => l10n.lifeTextEduSubjectOnTrack;

  // Eğitim analizi
  String get eduAnalyticsTitle => l10n.lifeTextEduAnalyticsTitle;
  String get eduPremiumTag => l10n.lifeTextEduPremiumTag;
  String get eduAnalyticsHeroLabel => l10n.lifeTextEduAnalyticsHeroLabel;
  String get eduAnalyticsStreak => l10n.lifeTextEduAnalyticsStreak;
  String get eduAnalyticsActiveDays => l10n.educationAnalyticsKpiActiveDays;
  String get eduAnalyticsByWeekday => l10n.lifeTextEduAnalyticsByWeekday;
  String eduAnalyticsChartSummary(String detail) =>
      l10n.lifeTextEduAnalyticsChartSummary(detail);
  String eduAnalyticsBestDay(String day, int minutes) =>
      l10n.lifeTextEduAnalyticsBestDay(day, minutes);
  String get eduAnalyticsSubjects => l10n.lifeTextEduAnalyticsSubjects;
  String get eduAnalyticsEmpty => l10n.lifeTextEduAnalyticsEmpty;

  // Geçmiş
  String get eduHistoryTitle => l10n.educationHubHistoryTitle;
  String get eduHistoryHeatmap => l10n.lifeTextEduHistoryHeatmap;
  String get eduHistoryLast90 => l10n.educationHistoryLast90Days;
  String eduHistoryHeatSummary(int days, String top) =>
      l10n.lifeTextEduHistoryHeatSummary(days, top);
  String get eduHistoryRecentWeeks => l10n.lifeTextEduHistoryRecentWeeks;
  String get eduHistoryThisWeek => l10n.educationTrackerDetailThisWeek;
  String get eduHistoryLastWeek => l10n.lifeTrendLastWeek;
  String get eduHistory2Weeks => l10n.lifeTrendTwoWeeksAgo;
  String get eduHistory3Weeks => l10n.lifeTrendThreeWeeksAgo;
  String get eduHistoryRecentDays => l10n.lifeTextEduHistoryRecentDays;
  String get eduHistoryToday => l10n.today;
  String get eduHistoryYesterday => l10n.lifeTextEduHistoryYesterday;
  String get eduHistoryEmpty => l10n.lifeTextEduHistoryEmpty;

  // Rutin şablonu (salt-okunur)
  String get eduRoutineTitle => l10n.lifeTextEduRoutineTitle;
  String get eduRoutineNone => l10n.lifeTextEduRoutineNone;
  String get eduRoutineDayEmpty => l10n.lifeTextEduRoutineDayEmpty;
}
