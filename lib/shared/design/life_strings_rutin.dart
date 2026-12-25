// LIFE-UI-06 — Rutin ekranları (Rutinlerim, Rutin ayrıntısı, Rutin içgörüleri)
// metinleri.
//
// Metinler ARB'dedir (`rutinStrings*`, LIFE-019 life_strings dilim 5a/5b).
// Kaynak: tuval Egitim5, Egitim6.
//
// DÜRÜSTLÜK: sohbet bugün rutin kurmaz, değiştirmez, tamamlamaz, silmez. Bu
// yüzden Rutin ekranlarında yalnız "Sohbette sor" (chatAsk) kullanılır;
// "Sohbette ekle/düzelt/yanıtla" ve "yakında" vaadi YOKTUR.
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsRutin on LifeStrings {
  /// 0..1 oran → yüzde metni, uygulama dilinin kuralıyla (TR `%62`, EN `62%`,
  /// DE/FR `62 %`). NaN/Infinity/negatif güvenli.
  String rutinPct(double fraction) {
    final f = fraction.isFinite ? fraction.clamp(0.0, 1.0) : 0.0;
    return lifePercent((f * 100).round(), locale: l10n.localeName);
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
  String get routineStreakCaption => l10n.rutinStringsRoutineStreakCaption;
  String get routineLongest => l10n.rutinStringsRoutineLongest;
  String get routineStrength => l10n.rutinStringsRoutineStrength;
  String get routineLast30 => l10n.rutinStringsRoutineLast30;
  String routineDaysShort(int n) => l10n.rutinStringsRoutineDaysShort(n);
  String get routineFreezeNote => l10n.rutinStringsRoutineFreezeNote;
  String get routineTodayTitle => l10n.rutinStringsRoutineTodayTitle;
  String get routineDetailsTitle => l10n.rutinStringsRoutineDetailsTitle;
  String get routineKvArea => l10n.rutinStringsRoutineKvArea;
  String get routineKvFrequency => l10n.rutinStringsRoutineKvFrequency;
  String get routineKvStreakType => l10n.rutinStringsRoutineKvStreakType;
  String get routineKvCritical => l10n.rutinStringsRoutineKvCritical;
  String get routineKvReminder => l10n.rutinStringsRoutineKvReminder;
  String get routineKvTracking => l10n.rutinStringsRoutineKvTracking;
  String get routineKvIdentity => l10n.rutinStringsRoutineKvIdentity;
  String get routineKvTemplate => l10n.rutinStringsRoutineKvTemplate;
  String get routineYes => l10n.rutinStringsRoutineYes;
  String get heatmapTitle => l10n.rutinStringsHeatmapTitle;
  String get heatmapLegendDone => l10n.rutinStringsHeatmapLegendDone;
  String get heatmapLegendSkipped => l10n.rutinStringsHeatmapLegendSkipped;
  String get heatmapLegendNone => l10n.rutinStringsHeatmapLegendNone;
  String heatmapSummary(int done, int skipped) =>
      l10n.rutinStringsHeatmapSummary(done, skipped);
  String get heatmapStateDone => l10n.rutinStringsHeatmapStateDone;
  String get heatmapStateSkipped => l10n.rutinStringsHeatmapStateSkipped;
  String get heatmapStateNone => l10n.rutinStringsHeatmapStateNone;
  String get weeklyTitle => l10n.rutinStringsWeeklyTitle;
  String weeklyChartLabel(String list) =>
      l10n.rutinStringsWeeklyChartLabel(list);
  String weeklySummary(int total, int best) =>
      l10n.rutinStringsWeeklySummary(total, best);
  String get weeklyEmpty => l10n.rutinStringsWeeklyEmpty;
  String get routineNotesTitle => l10n.rutinStringsRoutineNotesTitle;

  // ── Rutin içgörüleri ──────────────────────────────────────────────
  String get insightsTitle => l10n.rutinStringsInsightsTitle;
  String get insightsConsistency => l10n.rutinStringsInsightsConsistency;
  String get insightsConsistencyCaption =>
      l10n.rutinStringsInsightsConsistencyCaption;
  String get insightsStatActive => l10n.rutinStringsInsightsStatActive;
  String get insightsStatLast30 => l10n.rutinStringsInsightsStatLast30;
  String get insightsStatTotal => l10n.rutinStringsInsightsStatTotal;
  String insightTop(String name, int n) => l10n.rutinStringsInsightTop(name, n);
  String insightWeekday(String day) => l10n.rutinStringsInsightWeekday(day);
  String get insightsModulesTitle => l10n.rutinStringsInsightsModulesTitle;
  String insightsModuleValue(int count, double share) =>
      l10n.rutinStringsInsightsModuleValue(count, rutinPct(share));
  String get insightsHealthTitle => l10n.rutinStringsInsightsHealthTitle;
}
