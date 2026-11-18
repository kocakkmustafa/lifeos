// LIFE-UI-06 (A2) — Eğitim plan / değerlendirme / analiz / geçmiş / rutin
// ekranlarının metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Kaynak: tuval Egitim4, Egitim8.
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
  String _eb(String t, String e) => tr ? t : e;

  /// Dakika → "2 sa 30 dk" / "45 dk". Negatif 0 sayılır.
  String eduDuration(int minutes) {
    final m = minutes < 0 ? 0 : minutes;
    final h = m ~/ 60;
    final r = m % 60;
    if (h > 0 && r > 0) return tr ? '$h sa $r dk' : '$h h $r min';
    if (h > 0) return tr ? '$h sa' : '$h h';
    return tr ? '$r dk' : '$r min';
  }

  // Ortak
  String get eduLoadError =>
      _eb('Eğitim verisi yüklenemedi.', 'Could not load study data.');
  String get eduRetry => _eb('Yeniden dene', 'Try again');
  String eduDays(int n) => _eb('$n gün', '$n days');

  // Haftalık plan
  String get eduPlanTitle => _eb('Haftalık plan', 'Weekly plan');
  String get eduPlanHeroLabel => _eb('Haftalık hedef', 'Weekly goal');
  String eduPlanCourseCount(int n) =>
      _eb('$n derste planlı çalışma', 'Planned study in $n courses');
  String get eduPlanCoursesLabel => _eb('Dersler', 'Courses');
  String get eduPlanEmpty =>
      _eb('Kayıtlı haftalık plan yok.', 'There is no saved weekly plan.');

  // Haftalık değerlendirme
  String get eduReviewTitle => _eb('Haftalık değerlendirme', 'Weekly review');
  String get eduReviewHeroLabel => _eb('Bu hafta', 'This week');
  String eduReviewVsPlan(String done, String planned) => _eb(
    '$planned planın $done kadarı çalışıldı',
    '$done studied of $planned planned',
  );
  String eduReviewNoPlan(String done) => _eb(
    '$done çalışıldı · hafta için plan yok',
    '$done studied · no plan for the week',
  );
  String get eduReviewStudied => _eb('Çalışma', 'Studied');
  String get eduReviewPlanned => _eb('Plan', 'Planned');
  String get eduReviewSubjects => _eb('Konulara göre', 'By subject');
  String get eduReviewEmpty =>
      _eb('Bu hafta çalışma kaydı yok.', 'No study logged this week.');
  String eduSubjectOf(String done, String planned) =>
      _eb('$done / $planned', '$done / $planned');
  String get eduSubjectReached => _eb('↑ Hedefe ulaşıldı', '↑ Goal reached');
  String get eduSubjectLow =>
      _eb('↓ Hedefin yarısının altında', '↓ Under half of the goal');
  String get eduSubjectOnTrack => _eb('→ Yolunda', '→ On track');

  // Eğitim analizi
  String get eduAnalyticsTitle => _eb('Eğitim analizi', 'Study analytics');
  String get eduPremiumTag => _eb('Premium', 'Premium');
  String get eduAnalyticsHeroLabel =>
      _eb('Son 30 gün · çalışma', 'Last 30 days · study');
  String get eduAnalyticsStreak => _eb('Seri', 'Streak');
  String get eduAnalyticsActiveDays => _eb('Çalışılan gün', 'Active days');
  String get eduAnalyticsByWeekday =>
      _eb('Güne göre ortalama (dakika)', 'Average by weekday (minutes)');
  String eduAnalyticsChartSummary(String detail) => _eb(
    'Haftanın gününe göre ortalama çalışma dakikası. $detail',
    'Average study minutes by weekday. $detail',
  );
  String eduAnalyticsBestDay(String day, int minutes) => _eb(
    'En çok çalıştığın gün $day; günde ortalama $minutes dk.',
    'You study most on $day, about $minutes min a day.',
  );
  String get eduAnalyticsSubjects => _eb('Ders dağılımı', 'Subject split');
  String get eduAnalyticsEmpty => _eb(
    'Son 30 günde çalışma kaydı yok.',
    'No study logged in the last 30 days.',
  );

  // Geçmiş
  String get eduHistoryTitle => _eb('Geçmiş', 'History');
  String get eduHistoryHeatmap => _eb('Süreklilik haritası', 'Consistency map');
  String get eduHistoryLast90 => _eb('Son 90 gün', 'Last 90 days');
  String eduHistoryHeatSummary(int days, String top) => _eb(
    'Son 90 günde $days gün çalışıldı; en yoğun gün $top.',
    'Studied on $days of the last 90 days; busiest day $top.',
  );
  String get eduHistoryRecentWeeks => _eb('Son haftalar', 'Recent weeks');
  String get eduHistoryThisWeek => _eb('Bu hafta', 'This week');
  String get eduHistoryLastWeek => _eb('Geçen hafta', 'Last week');
  String get eduHistory2Weeks => _eb('2 hafta önce', '2 weeks ago');
  String get eduHistory3Weeks => _eb('3 hafta önce', '3 weeks ago');
  String get eduHistoryRecentDays =>
      _eb('Son çalışılan günler', 'Recent study days');
  String get eduHistoryToday => _eb('Bugün', 'Today');
  String get eduHistoryYesterday => _eb('Dün', 'Yesterday');
  String get eduHistoryEmpty =>
      _eb('Henüz çalışma kaydı yok.', 'No study logged yet.');

  // Rutin şablonu (salt-okunur)
  String get eduRoutineTitle => _eb('Haftalık rutin', 'Weekly routine');
  String get eduRoutineNone =>
      _eb('Kayıtlı haftalık rutin şablonu yok.', 'No weekly routine saved.');
  String get eduRoutineDayEmpty =>
      _eb('Bu gün için blok yok.', 'No blocks for this day.');
}
