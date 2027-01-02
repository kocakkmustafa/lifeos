// LIFE-UX-04 / LIFE-019b — Gün Nehri metinleri.
//
// Metinler ARB'dedir (17 dosya, `nehir*` anahtarları); bu sınıf yalnız ince
// bir sarmalayıcıdır (çağrı yerlerini kısa tutar). Hafta günü ve ay adları ARB
// listesi değil, yerel ayarla `intl` DateFormat'tan gelir.
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// [CandidateKind] → yerelleştirilmiş tür adı (ARB `nehirKind*`).
String nehirKindLabel(AppLocalizations l, CandidateKind k) => switch (k) {
  CandidateKind.expense => l.nehirKindExpense,
  CandidateKind.income => l.nehirKindIncome,
  CandidateKind.water => l.nehirKindWater,
  CandidateKind.sleep => l.nehirKindSleep,
  CandidateKind.caffeine => l.nehirKindCaffeine,
  CandidateKind.workout => l.nehirKindWorkout,
  CandidateKind.steps => l.nehirKindSteps,
  CandidateKind.mood => l.nehirKindMood,
  CandidateKind.bill => l.nehirKindBill,
  CandidateKind.appointment => l.nehirKindAppointment,
  CandidateKind.warranty => l.nehirKindWarranty,
  CandidateKind.receipt => l.nehirKindReceipt,
  CandidateKind.subscription => l.stripKindSubscription,
  CandidateKind.unknown => l.nehirKindUnknown,
};

class NehirStrings {
  const NehirStrings(this.l, this.locale);

  final AppLocalizations l;
  final Locale locale;

  static NehirStrings of(BuildContext context) => NehirStrings(
    AppLocalizations.of(context)!,
    Localizations.localeOf(context),
  );

  String get _tag => locale.toLanguageTag().replaceAll('-', '_');

  String get tabToday => l.nehirTabToday;
  String get tabDiscover => l.nehirTabDiscover;
  String get tabInsights => l.nehirTabInsights;
  String get tabMe => l.nehirTabMe;
  String get zoomLabel => l.nehirZoomLabel;
  String get zoomDay => l.nehirZoomDay;
  String get zoomWeek => l.nehirZoomWeek;
  String get zoomMonth => l.nehirZoomMonth;
  String get todayButton => l.nehirTodayButton;
  String get pickDate => l.nehirGoToDate;
  String get pastInfo => l.nehirPastInfo;
  String get futureInfo => l.nehirFutureInfo;
  String get statusPlanned => l.nehirStatusPlanned;
  String get statusDetected => l.nehirStatusDetected;
  String get statusConfirmed => l.nehirStatusConfirmed;
  String get statusDone => l.nehirStatusDone;
  String get statusDevice => l.nehirStatusDevice;
  String get statusSkipped => l.nehirStatusSkipped;
  String get statusPrefix => l.nehirStatusPrefix;
  String get complete => l.nehirComplete;
  String get skip => l.nehirSkip;
  String get groupUntimed => l.nehirGroupUntimed;
  String get emptyDay => l.nehirEmptyDay;
  String get emptyDayHint => l.nehirEmptyDayHint;
  String get emptyWeek => l.nehirEmptyWeek;
  String get loadError => l.nehirLoadError;
  String cellRecords(int n) => l.nehirCellRecords(n);
  String get sourceManual => l.nehirSourceManual;
  String get sourceImport => l.nehirSourceImport;
  String get sourceHealth => l.nehirSourceHealth;
  String get sourceCalendar => l.nehirSourceCalendar;
  String get sourcePhoto => l.nehirSourcePhoto;
  String get sourceAi => l.nehirSourceAi;
  String get sourcePrefix => l.nehirSourcePrefix;
  String get routineSource => l.nehirRoutineSource;
  String get areasTitle => l.nehirAreasTitle;
  String get areaFinance => l.nehirAreaFinance;
  String get areaHealth => l.nehirAreaHealth;
  String get areaEducation => l.nehirAreaEducation;
  String get areaLife => l.nehirAreaLife;
  String get areaAssets => l.nehirAreaAssets;

  /// Pazartesi..Pazar (ISO sırası), yerel kısa hafta günü adları.
  List<String> get weekdaysShort {
    final f = DateFormat.E(_tag);
    // 2024-01-01 bir Pazartesi.
    return [for (var i = 0; i < 7; i++) f.format(DateTime(2024, 1, 1 + i))];
  }

  /// CandidateKind.index sırası.
  List<String> get kindNames => [
    for (final k in CandidateKind.values) nehirKindLabel(l, k),
  ];

  /// "Pazartesi 9 Kasım 2026" / "Monday, November 9, 2026" (yerel düzen).
  String dateTitle(DateTime d) => DateFormat.yMMMMEEEEd(_tag).format(d);

  /// "Kasım 2026" / "November 2026".
  String monthTitle(DateTime d) => DateFormat.yMMMM(_tag).format(d);
}
