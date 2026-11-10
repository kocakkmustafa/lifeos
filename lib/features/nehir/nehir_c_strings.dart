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
}
