// LIFE-UI-04 — Yaşam ayrıntı ekranları (şükran, meditasyon, nefes, yaşam
// tarzı, karakter, vizyon, proje, özgürlük, şablon kütüphanesi) metinleri.
//
// Metinler ARB'dedir (`yasamStrings*`, LIFE-019 life_strings dilim 2a).
// Kaynak: tuval Yasam5..Yasam9.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsYasamDetay on LifeStrings {
  // Şükran
  String get gratitudeScreenTitle => l10n.yasamStringsGratitudeScreenTitle;
  String get gratitudeWeekLabel => l10n.yasamStringsGratitudeWeekLabel;
  String gratitudeNoteCount(int n) => l10n.yasamStringsGratitudeNoteCount(n);
  String get gratitudeYesterday => l10n.yasamStringsGratitudeYesterday;
  String get gratitudeEmpty => l10n.yasamStringsGratitudeEmpty;

  // Meditasyon / Nefes
  String get meditationScreenTitle => l10n.yasamStringsMeditationScreenTitle;
  String get breathingScreenTitle => l10n.yasamStringsBreathingScreenTitle;

  // Yaşam tarzı
  String get lifestyleActivitiesTitle =>
      l10n.yasamStringsLifestyleActivitiesTitle;
  String get statusTodo => l10n.yasamStringsStatusTodo;
  String get statusInProgress => l10n.yasamStringsStatusInProgress;
  String get statusCompleted => l10n.yasamStringsStatusCompleted;
  String get statusDropped => l10n.yasamStringsStatusDropped;
  String get journalNoEntry => l10n.yasamStringsJournalNoEntry;
  String get journalRecent => l10n.yasamStringsJournalRecent;
  String get journalCaffeine => l10n.yasamStringsJournalCaffeine;
  String get journalAlcohol => l10n.yasamStringsJournalAlcohol;
  String get journalScreen => l10n.yasamStringsJournalScreen;
  String get journalOutdoor => l10n.yasamStringsJournalOutdoor;
  String get journalSocial => l10n.yasamStringsJournalSocial;
  String get journalStress => l10n.yasamStringsJournalStress;
  String get journalNotes => l10n.yasamStringsJournalNotes;
  String minutesShort(int m) {
    if (m < 60) return l10n.yasamStringsMinutesShort(m);
    final h = m ~/ 60;
    final r = m % 60;
    return r > 0
        ? l10n.yasamStringsHoursMinutesShort(h, r)
        : l10n.yasamStringsHoursShort(h);
  }

  // Karakter / Vizyon / Proje / Özgürlük
  String get characterScreenTitle => l10n.yasamStringsCharacterScreenTitle;
  String get visionScreenTitle => l10n.yasamStringsVisionScreenTitle;
  String get visionEmpty => l10n.yasamStringsVisionEmpty;
  String get areaHealth => l10n.yasamStringsAreaHealth;
  String get areaWealth => l10n.yasamStringsAreaWealth;
  String get areaRelationships => l10n.yasamStringsAreaRelationships;
  String get areaGrowth => l10n.yasamStringsAreaGrowth;
  String get areaContribution => l10n.yasamStringsAreaContribution;
  String get areaLifestyle => l10n.yasamStringsAreaLifestyle;
  String get projectScreenTitle => l10n.yasamStringsProjectScreenTitle;
  String get projectNoSteps => l10n.yasamStringsProjectNoSteps;
  String get projectSteps => l10n.yasamStringsProjectSteps;
  String get freedomScreenTitle => l10n.yasamStringsFreedomScreenTitle;

  // Şablon kütüphanesi
  String get templatesChatHint => l10n.yasamStringsTemplatesChatHint;
}
