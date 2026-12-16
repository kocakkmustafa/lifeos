// LIFE-UI-06 — Rutin ekranları (Rutinlerim, Rutin ayrıntısı, Rutin içgörüleri)
// metinleri.
//
// Metinler ARB'dedir (`rutinStrings*`, LIFE-019 life_strings dilim 5a/5b).
// Kaynak: tuval Egitim5, Egitim6.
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
  String get routinesTitle => l10n.rutinStringsRoutinesTitle;
  String get routineScreenTitle => l10n.rutinStringsRoutineScreenTitle;
  String get routinesTodayLabel => l10n.rutinStringsRoutinesTodayLabel;
  String get routinesTodayCaption => l10n.rutinStringsRoutinesTodayCaption;
  String get routinesTodayNoRoutine => l10n.rutinStringsRoutinesTodayNoRoutine;
  String get routineDoneToday => l10n.rutinStringsRoutineDoneToday;
  String get routineWaitingToday => l10n.rutinStringsRoutineWaitingToday;
  String routineLast7(double fraction) =>
      l10n.rutinStringsRoutineLast7(rutinPct(fraction));
  String get routineMarkDone => l10n.rutinStringsRoutineMarkDone;
  String routineMarkDoneFor(String name) =>
      l10n.rutinStringsRoutineMarkDoneFor(name);
  String get routineMarkedDone => l10n.rutinStringsRoutineMarkedDone;
  String get routinesInsightsLink => l10n.rutinStringsRoutinesInsightsLink;
  String get routinesEmptyTitle => l10n.rutinStringsRoutinesEmptyTitle;
  String get routinesEmptyBody => l10n.rutinStringsRoutinesEmptyBody;
  String get routinesCountSuffix => l10n.rutinStringsRoutinesCountSuffix;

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
  String get insightsTitle => l10n.rutinStringsInsightsTitle;
  String get insightsConsistency => l10n.rutinStringsInsightsConsistency;
  String get insightsConsistencyCaption =>
      l10n.rutinStringsInsightsConsistencyCaption;
  String get insightsStatActive => l10n.rutinStringsInsightsStatActive;
  String get insightsStatLast30 => l10n.rutinStringsInsightsStatLast30;
  String get insightsStatTotal => l10n.rutinStringsInsightsStatTotal;
  String get insightTag => l10n.rutinStringsInsightTag;
  String insightTop(String name, int n) => l10n.rutinStringsInsightTop(name, n);
  String insightWeekday(String day) => l10n.rutinStringsInsightWeekday(day);
  String get insightsModulesTitle => l10n.rutinStringsInsightsModulesTitle;
  String insightsModuleValue(int count, double share) =>
      l10n.rutinStringsInsightsModuleValue(count, rutinPct(share));
  String get insightsHealthTitle => l10n.rutinStringsInsightsHealthTitle;
}
