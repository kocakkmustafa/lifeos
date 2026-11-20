// LIFE-UX-05a — Gün Nehri eksen/Gün sonu/Hızlı kayıt/özet metinleri.
// Metinler ARB'dedir (17 dosya, `nehir*` anahtarları); bu sınıf yalnız ince
// bir sarmalayıcıdır (çağrı yerlerini kısa tutar).
import 'package:flutter/widgets.dart';

import 'package:lifeos/l10n/app_localizations.dart';

class NehirC {
  const NehirC(this.l);
  final AppLocalizations l;

  static NehirC of(BuildContext context) =>
      NehirC(AppLocalizations.of(context)!);

  // Eksen
  String get axisPast => l.nehirAxisPast;
  String get axisNow => l.nehirAxisNow;
  String get axisFuture => l.nehirAxisFuture;
  String get axisDayEnd => l.nehirAxisDayEnd;
  String get axisTimed => l.nehirAxisTimed;
  String tomorrowRows(int n) => l.nehirTomorrowRows(n);
  String get tomorrowNone => l.nehirTomorrowNone;
  String get emptyPlan => l.nehirEmptyPlan;
  String get saySomething => l.nehirSaySomething;
  List<String> get examples => [
    l.nehirExample1,
    l.nehirExample2,
    l.nehirExample3,
  ];

  // Gün sonu
  String get mood => l.nehirMood;
  String get journalHint => l.nehirJournalHint;
  String get journalSave => l.nehirJournalSave;
  String get journalSaved => l.nehirJournalSaved;
  String get journalReadOnly => l.nehirJournalReadOnly;
  String get journalNone => l.nehirJournalNone;
  String get more => l.nehirMore;
  String get archive => l.nehirArchive;
  String get programs => l.nehirPrograms;
  String get aiJournal => l.nehirAiJournal;
  String get zReport => l.nehirZReport;

  // Hızlı kayıt (manuel giriş, ikincil katman)
  String get quickTooltip => l.nehirQuickTooltip;
  String get quickTitle => l.nehirQuickTitle;
  String get quickNote => l.nehirQuickNote;
  String get waterTitle => l.nehirWaterTitle;
  String get waterAdd250 => l.nehirWaterAdd250;
  String get waterAdd500 => l.nehirWaterAdd500;
  String get waterTodayOnly => l.nehirWaterTodayOnly;

  // Gün özeti (salt-okunur)
  String get summaryTitle => l.nehirSummaryTitle;
  String get summaryNone => l.nehirSummaryNone;
  String summaryRoutines(int done, int total) =>
      l.nehirSummaryRoutines(done, total);
  String summaryRecords(int n) => l.nehirSummaryRecords(n);
  String summaryWater(int ml) => l.nehirSummaryWater(ml);

  // LIFE-UX-05c — onaylı kaydı düzeltme + onay şeridi
  String get amendKeepsOld => l.nehirAmendKeepsOld;
  String get amendSaved => l.nehirAmendSaved;
  String get amendFailed => l.nehirAmendFailed;
  String get amendFuture => l.nehirAmendFuture;
  String get amendNotForKind => l.nehirAmendNotForKind;

  // Alanlar derin katmanı (LIFE-UX-05e)
  String areaFinanceToday(int n) => l.nehirAreaFinanceToday(n);
  String areaHealthToday(int n) => l.nehirAreaHealthToday(n);
  String areaLifeRoutines(int n) => l.nehirAreaLifeRoutines(n);
  String areaAssetsCount(int n) => l.assetsHomeCount(n);
  String areaAssetsDue(int n) => l.assetsHomeDue(n);
  String areaStudyMinutes(int n) => l.homeMetricMinutesToday(n);
  String get areasNote => l.nehirAreasNote;
}

/// LIFE-UX-05b — takvim (tarih atlama, ay ızgarası) metinleri; ARB'den.
class NehirZ {
  const NehirZ(this.l);
  final AppLocalizations l;

  static NehirZ of(BuildContext context) =>
      NehirZ(AppLocalizations.of(context)!);

  String get tomorrow => l.nehirJumpTomorrow;
  String get nextWeek => l.nehirJumpNextWeek;
  String get nextMonth => l.nehirJumpNextMonth;
  String get close => l.nehirJumpClose;
  String get prevMonth => l.nehirPrevMonth;
  String get nextMonthNav => l.nehirNextMonth;
  String get prevWeek => l.nehirPrevWeek;
  String get nextWeekNav => l.nehirNextWeek;
  String get weeklySummary => l.nehirWeeklySummary;
  String get monthlyDigest => l.nehirMonthlyDigest;
  String get cellToday => l.nehirCellToday;
}
