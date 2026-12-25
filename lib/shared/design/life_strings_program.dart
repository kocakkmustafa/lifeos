// LIFE-UI-06 — Programlar ve Program ayrıntısı metinleri (tuval E7).
//
// Metinler ARB'dedir (`lifeStrings*` anahtarları, 14 dil).
//
// DÜRÜSTLÜK: sohbet bugün program katılma/değiştirme/ilerleme yazmaz. Bu
// yüzden Program ekranları yalnız "Sohbette sor" (chatAsk) bağlantısı
// kullanır; ekle/değiştir vaadi yoktur. Başlat/duraklat/devam/bırak/bugünü
// tamamla düğmeleri yerel yürütme eylemleridir (veri girişi değil).
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsProgram on LifeStrings {
  String get programsTitle => l10n.miscProgramsTopBarLabel;
  String get programTitle => l10n.miscProgramDetailTopBarLabel;
  String get programActiveSection => l10n.lifeTextProgramActiveSection;
  String get programLibrarySection => l10n.todayTabAreas;
  String get programDaysSection => l10n.lifeTextProgramDaysSection;
  String get programLoadFailed => l10n.lifeTextProgramLoadFailed;
  String get programNoneTitle => l10n.lifeTextProgramNoneTitle;
  String get programNoneNote => l10n.lifeTextProgramNoneNote;
  String get programChatNote => l10n.lifeTextProgramChatNote;

  String programDuration(int days) => l10n.lifeTextProgramDuration(_c(days));
  String programDayOf(int day, int total) =>
      l10n.lifeTextProgramDayOf(_c(day), _c(total));
  String programDoneOf(int done, int total) =>
      l10n.lifeTextProgramDoneOf(_c(done), _c(total));
  String programDayLabel(int day) => l10n.lifeTextProgramDayLabel(_c(day));
  String programWeekLetter(int week) => l10n.lifeTextProgramWeekLetter(week);

  String get programStart => l10n.lifeTextProgramStart;
  String get programStartedTag => l10n.lifeTextProgramStartedTag;
  String get programPause => l10n.miscProgramPauseButton;
  String get programResume => l10n.lifeBreathingResume;
  String get programRestart => l10n.miscProgramRestartButton;
  String get programAbandon => l10n.lifeTextProgramAbandon;
  String get programCompleteToday => l10n.miscProgramCompleteToday;
  String get programTodayDone => l10n.lifeTextProgramTodayDone;
  String get programTodayLabel => l10n.today;
  String get programPausedTag => l10n.srcStatePaused;
  String get programFinishedTag => l10n.lifeTextProgramFinishedTag;
  String get programStatusDone => l10n.educationPomodoroStatusDone;
  String get programStatusPending => l10n.lifeTextProgramStatusPending;
  String get programStatusToday => l10n.educationAnalyticsLegendToday;

  String programStartedSnack(String name) =>
      l10n.lifeTextProgramStartedSnack(name);
  String programResumedSnack(String name) =>
      l10n.lifeTextProgramResumedSnack(name);
  String programPausedSnack(String name) =>
      l10n.lifeTextProgramPausedSnack(name);
  String programRestartedSnack(String name) =>
      l10n.lifeTextProgramRestartedSnack(name);
  String programStoppedSnack(String name) =>
      l10n.lifeTextProgramStoppedSnack(name);
  String programDayDoneSnack(int day) =>
      l10n.lifeTextProgramDayDoneSnack(_c(day));
  String programDayDoneRoutinesSnack(int day, int count) =>
      l10n.lifeTextProgramDayDoneRoutinesSnack(_c(day), count);

  String get programAbandonTitle => l10n.lifeTextProgramAbandonTitle;
  String programAbandonBody(String name) =>
      l10n.lifeTextProgramAbandonBody(name);
  String get programCancel => l10n.captureSheetCancel;
  String get programAbandonConfirm => l10n.lifeTextProgramAbandonConfirm;
  String programPausedNote(String name) =>
      l10n.lifeTextProgramPausedNote(name);
  String programFinishedSummary(int done, int total, int pct, int missed) =>
      '${programDoneOf(done, total)} (${lifePercent(pct, locale: l10n.localeName)})'
      '${missed > 0 ? ' · ${l10n.lifeTextProgramSkippedDays(missed)}' : ''}.';
  String get programRoutineAsk => l10n.lifeTextProgramRoutineAsk;

  /// Sonlu, negatif olmayan tam sayı (NaN/∞ güvenli).
  /// Negatif ya da geçersiz sayı 0 sayılır.
  static int _c(num v) => (v.isFinite && v > 0) ? v.round() : 0;
}
