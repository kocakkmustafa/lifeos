// LIFE-UI-06 — Rutin ekranları (Rutinlerim, Rutin ayrıntısı, Rutin içgörüleri)
// metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Kaynak: tuval Egitim5, Egitim6.
//
// DÜRÜSTLÜK: sohbet bugün rutin kurmaz, değiştirmez, tamamlamaz, silmez. Bu
// yüzden Rutin ekranlarında yalnız "Sohbette sor" (chatAsk) kullanılır;
// "Sohbette ekle/düzelt/yanıtla" ve "yakında" vaadi YOKTUR.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsRutin on LifeStrings {
  String _r(String t, String e) => tr ? t : e;

  /// 0..1 oran → yüzde metni (TR `%62`, EN `62%`). NaN/Infinity/negatif güvenli.
  String rutinPct(double fraction) {
    final f = fraction.isFinite ? fraction.clamp(0.0, 1.0) : 0.0;
    final n = (f * 100).round();
    return tr ? '%$n' : '$n%';
  }

  /// 0..100 puan → yüzde metni.
  String rutinPctOf100(double score) =>
      rutinPct(score.isFinite ? score / 100 : 0);

  // ── Rutinlerim ────────────────────────────────────────────────────
  String get routinesTitle => _r('Rutinlerim', 'My routines');
  String get routineScreenTitle => _r('Rutin', 'Routine');
  String get routinesTodayLabel => _r('Bugün', 'Today');
  String get routinesTodayCaption =>
      _r('rutin tamamlandı', 'routines completed');
  String get routinesTodayNoRoutine =>
      _r('Bugün için rutin yok', 'No routines for today');
  String get routineDoneToday => _r('Bugün tamam', 'Done today');
  String get routineWaitingToday => _r('Bugün bekliyor', 'Waiting today');
  String routineLast7(double fraction) => _r(
    'son 7 gün ${rutinPct(fraction)}',
    'last 7 days ${rutinPct(fraction)}',
  );
  String get routineMarkDone => _r('Bugün tamamla', 'Complete today');
  String routineMarkDoneFor(String name) =>
      _r('$name için bugün tamamla', 'Complete $name today');
  String get routineMarkedDone => _r('Tamamlandı', 'Completed');
  String get routinesInsightsLink => _r('Rutin içgörüleri', 'Routine insights');
  String get routinesEmptyTitle => _r('Henüz rutin yok', 'No routines yet');
  String get routinesEmptyBody => _r(
    'Kayıtlı bir rutinin yok. Rutinlerin oluştuğunda burada listelenir.',
    'You have no saved routines. They will be listed here once they exist.',
  );
  String get routinesCountSuffix => _r('rutin', 'routines');

  // ── Rutin ayrıntısı ───────────────────────────────────────────────
  String get routineStreakCaption => _r('gün seri', 'day streak');
  String get routineLongest => _r('En uzun', 'Longest');
  String get routineStrength => _r('Alışkanlık gücü', 'Habit strength');
  String get routineLast30 => _r('Son 30 gün', 'Last 30 days');
  String routineDaysShort(int n) => _r('$n gün', '$n d');
  String get routineFreezeNote => _r(
    'Esnek gün kullanıldı, seri sürüyor.',
    'A grace day was used; the streak continues.',
  );
  String get routineTodayTitle => _r('Bugün', 'Today');
  String get routineDetailsTitle => _r('Ayrıntılar', 'Details');
  String get routineKvArea => _r('Alan', 'Area');
  String get routineKvFrequency => _r('Sıklık', 'Frequency');
  String get routineKvStreakType => _r('Seri türü', 'Streak type');
  String get routineKvCritical => _r('Önemli', 'Important');
  String get routineKvReminder => _r('Hatırlatma', 'Reminder');
  String get routineKvTracking => _r('Takip', 'Tracking');
  String get routineKvIdentity => _r('Kimlik cümlesi', 'Identity statement');
  String get routineKvTemplate => _r('Şablon kaynağı', 'Template source');
  String get routineYes => _r('Evet', 'Yes');
  String get heatmapTitle => _r('Son 12 hafta', 'Last 12 weeks');
  String get heatmapLegendDone => _r('Tamam', 'Done');
  String get heatmapLegendSkipped => _r('Atlandı', 'Skipped');
  String get heatmapLegendNone => _r('Kayıt yok', 'No record');
  String heatmapSummary(int done, int skipped) => _r(
    'Son 12 haftada $done gün tamam, $skipped gün atlandı.',
    'In the last 12 weeks: $done days done, $skipped skipped.',
  );
  String get heatmapStateDone => _r('tamam', 'done');
  String get heatmapStateSkipped => _r('atlandı', 'skipped');
  String get heatmapStateNone => _r('kayıt yok', 'no record');
  String get weeklyTitle => _r('Haftalık tamamlama', 'Weekly completion');
  String weeklyChartLabel(String list) =>
      _r('Haftalık tamamlanan gün sayısı: $list', 'Days done per week: $list');
  String weeklySummary(int total, int best) => _r(
    'Son 12 haftada toplam $total gün tamam. En yüksek hafta: $best gün.',
    '$total days done in 12 weeks. Best week: $best days.',
  );
  String get weeklyEmpty =>
      _r('Bu dönemde tamamlanan gün yok.', 'No completed days in this period.');
  String get routineNotesTitle => _r('Notlar', 'Notes');

  // ── Rutin içgörüleri ──────────────────────────────────────────────
  String get insightsTitle => _r('Rutin içgörüleri', 'Routine insights');
  String get insightsConsistency => _r('Tutarlılık', 'Consistency');
  String get insightsConsistencyCaption => _r(
    'son 30 gün, rutin başına ortalama',
    'last 30 days, average per routine',
  );
  String get insightsStatActive => _r('Aktif rutin', 'Active routines');
  String get insightsStatLast30 => _r('Son 30 gün', 'Last 30 days');
  String get insightsStatTotal => _r('Toplam', 'Total');
  String get insightTag => _r('İçgörü', 'Insight');
  String insightTop(String name, int n) => _r(
    'Son 30 günde en çok tamamladığın rutin: $name ($n gün).',
    'Your most completed routine in the last 30 days: $name ($n days).',
  );
  String insightWeekday(String day) => _r(
    'En çok tamamlama yaptığın gün: $day.',
    'Your strongest weekday: $day.',
  );
  String get insightsModulesTitle => _r('Alanlara göre', 'By area');
  String insightsModuleValue(int count, double share) => _r(
    '$count tamamlama · ${rutinPct(share)}',
    '$count completions · ${rutinPct(share)}',
  );
  String get insightsHealthTitle => _r('Sağlık verisi', 'Health data');
}
