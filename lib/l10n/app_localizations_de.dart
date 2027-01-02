// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'Datenschutzhinweis';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Einige Berechtigungen wurden zu deiner Sicherheit ausgeschaltet.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'Wir konnten das Ausschalten einiger Berechtigungen nicht abschließen und haben weitere Versuche gestoppt.';

  @override
  String get pendingWithdrawalBannerOk => 'OK';

  @override
  String get pendingWithdrawalBannerReopen =>
      'Berechtigungen wieder aktivieren';

  @override
  String get bloodCatalogRangeTitle => 'Über diese Bereiche';

  @override
  String get bloodCatalogRangeBody =>
      'Dies sind Katalogbereiche, nicht die Referenzbereiche deines Laborbefunds. Prüfe die Einheiten und das Referenzintervall auf deinem eigenen Befund.';

  @override
  String get bloodCatalogReviewTitle => 'Ergebnisse prüfen';

  @override
  String get bloodCatalogReviewBody =>
      'Ein Wert innerhalb oder außerhalb dieser Bereiche kann allein weder eine Erkrankung feststellen noch ausschließen. Besprich deine Ergebnisse mit einer qualifizierten medizinischen Fachperson.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Diese Ansicht beurteilt keine Notfälle. Suche bei dringenden Beschwerden umgehend medizinische Hilfe.';

  @override
  String get lifeGratitudeGuidance =>
      'Du kannst Zeilen leer lassen. Speichere, wenn du bereit bist.';

  @override
  String get lifeBreathingGuidance =>
      'Wähle einen Rhythmus und folge dem Timer. Du kannst jederzeit pausieren.';

  @override
  String get settingsMentorSampleLabel => 'BEISPIELSTIL';

  @override
  String get settingsMentorCalmSample1 =>
      'Wähle einen kleinen Schritt, der heute machbar erscheint.';

  @override
  String get settingsMentorCalmSample2 =>
      'Du kannst deinen Plan anpassen, ohne ihn aufzugeben.';

  @override
  String get settingsMentorToughSample1 =>
      'Wähle deine nächste Handlung und entscheide, wann du sie umsetzt.';

  @override
  String get settingsMentorToughSample2 =>
      'Mach deinen Plan konkret: Was, wann und wo?';

  @override
  String get settingsMentorStoicSample1 =>
      'Konzentriere dich auf das, was du heute beeinflussen kannst.';

  @override
  String get settingsMentorStoicSample2 =>
      'Kehre zum nächsten Schritt zurück, den du selbst steuern kannst.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'In dieser Kategorie sind noch keine Notizen gespeichert.';

  @override
  String get settingsMemoryEmpty =>
      'Noch keine Notizen gespeichert. Ergänze oben eine Notiz, um dir eine Vorliebe oder ein Detail zu merken.';

  @override
  String get settingsMemoryExamples =>
      'Beispiel: „Ich trainiere lieber morgens“ oder „Ich lerne am besten in einem ruhigen Raum“.';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Hinzugefügt am $date';
  }

  @override
  String todaySleepComputationExplanation(
    String wakeTime,
    String bedTime,
    String tibMinutes,
    String tibHours,
    String solMinutes,
    String wasoMinutes,
    String tstMinutes,
    String tstHours,
    String efficiencyPercent,
  ) {
    return 'SCHLAFWERTE — BERECHNUNG\n\n1) Bettzeit (TIB)\n   = Aufwachzeit − Zubettgehzeit\n   = $wakeTime − $bedTime\n   = $tibMinutes Min.  ($tibHours h)\n\n2) Gesamtschlafzeit (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes Min.  ($tstHours h)\n\n3) Schlafeffizienz (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent %\n\nDefinitionen\n  SOL  = Einschlaflatenz (Zeit bis zum Einschlafen)\n  WASO = Wachzeit nach dem Einschlafen (nächtliche Wachzeit)\n\nQuelle: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline =>
      '07:00 — versuche es zum Tagesbeginn';

  @override
  String get routinesSuggestMindRationale =>
      'Probiere eine ruhige Zeit, die zu deinem Morgen passt.';

  @override
  String get routinesSuggestSleepHeadline =>
      '22:00 — eine Stunde vor dem Schlafengehen';

  @override
  String get routinesSuggestSleepRationale =>
      'Wähle eine regelmäßige Zeit vor dem Schlafengehen, die zu dir passt.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — später Nachmittag';

  @override
  String get routinesSuggestMovementRationale =>
      'Probiere diese Zeit aus und passe sie an deinen Alltag an.';

  @override
  String get routinesSuggestNutritionHeadline =>
      '08:00 — mit dem Frühstück verbinden';

  @override
  String get routinesSuggestNutritionRationale =>
      'Nutze das Frühstück als Erinnerung an deine Routine.';

  @override
  String get routinesSuggestFocusHeadline => '09:30 — ein Fokusblock am Morgen';

  @override
  String get routinesSuggestFocusRationale =>
      'Reserviere einen Fokusblock, der zu deinem Tag passt.';

  @override
  String get rutinStringsRoutinesTitle => 'Meine Routinen';

  @override
  String get rutinStringsRoutineScreenTitle => 'Routine';

  @override
  String get rutinStringsRoutinesTodayLabel => 'Heute';

  @override
  String get rutinStringsRoutinesTodayCaption => 'Routinen erledigt';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => 'Heute keine Routinen';

  @override
  String get rutinStringsRoutineDoneToday => 'Heute erledigt';

  @override
  String get rutinStringsRoutineWaitingToday => 'Heute offen';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return 'letzte 7 Tage $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'Heute abschließen';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return '$name heute abschließen';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'Erledigt';

  @override
  String get rutinStringsRoutinesInsightsLink => 'Routine-Einblicke';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'Noch keine Routinen';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'Du hast keine gespeicherten Routinen. Sobald es welche gibt, werden sie hier aufgelistet.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'Routinen';

  @override
  String get rutinStringsInsightsTitle => 'Routine-Einblicke';

  @override
  String get rutinStringsInsightsConsistency => 'Beständigkeit';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      'letzte 30 Tage, Durchschnitt pro Routine';

  @override
  String get rutinStringsInsightsStatActive => 'Aktive Routinen';

  @override
  String get rutinStringsInsightsStatLast30 => 'Letzte 30 Tage';

  @override
  String get rutinStringsInsightsStatTotal => 'Gesamt';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '$n Tag',
    );
    return 'Deine am häufigsten erledigte Routine in den letzten 30 Tagen: $name ($_temp0).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'Dein stärkster Wochentag: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'Nach Bereich';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 erledigt · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'Gesundheitsdaten';

  @override
  String get rutinStringsRoutineStreakCaption => 'Tage in Folge';

  @override
  String get rutinStringsRoutineLongest => 'Längste';

  @override
  String get rutinStringsRoutineStrength => 'Gewohnheitsstärke';

  @override
  String get rutinStringsRoutineLast30 => 'Letzte 30 Tage';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n T';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'Ein Gnadentag wurde genutzt; die Serie läuft weiter.';

  @override
  String get rutinStringsRoutineTodayTitle => 'Heute';

  @override
  String get rutinStringsRoutineDetailsTitle => 'Details';

  @override
  String get rutinStringsRoutineKvArea => 'Bereich';

  @override
  String get rutinStringsRoutineKvFrequency => 'Häufigkeit';

  @override
  String get rutinStringsRoutineKvStreakType => 'Serientyp';

  @override
  String get rutinStringsRoutineKvCritical => 'Wichtig';

  @override
  String get rutinStringsRoutineKvReminder => 'Erinnerung';

  @override
  String get rutinStringsRoutineKvTracking => 'Tracking';

  @override
  String get rutinStringsRoutineKvIdentity => 'Identitätssatz';

  @override
  String get rutinStringsRoutineKvTemplate => 'Vorlagenquelle';

  @override
  String get rutinStringsRoutineYes => 'Ja';

  @override
  String get rutinStringsHeatmapTitle => 'Letzte 12 Wochen';

  @override
  String get rutinStringsHeatmapLegendDone => 'Erledigt';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'Übersprungen';

  @override
  String get rutinStringsHeatmapLegendNone => 'Kein Eintrag';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done Tage',
      one: '$done Tag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      one: '$skipped',
    );
    return 'In den letzten 12 Wochen: $_temp0 erledigt, $_temp1 übersprungen.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'erledigt';

  @override
  String get rutinStringsHeatmapStateSkipped => 'übersprungen';

  @override
  String get rutinStringsHeatmapStateNone => 'kein Eintrag';

  @override
  String get rutinStringsWeeklyTitle => 'Wöchentlicher Fortschritt';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'Erledigte Tage pro Woche: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Tage',
      one: '$total Tag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: '$best Tage',
      one: '$best Tag',
    );
    return '$_temp0 in 12 Wochen erledigt. Beste Woche: $_temp1.';
  }

  @override
  String get rutinStringsWeeklyEmpty =>
      'In diesem Zeitraum keine erledigten Tage.';

  @override
  String get rutinStringsRoutineNotesTitle => 'Notizen';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'Sonntag 20:00 — Wochenrückblick';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Nimm dir jede Woche Zeit, um deine Finanzen durchzugehen.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Versuche es um 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Wähle eine regelmäßige Zeit, die in deinen Tag passt.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Wie wäre es mit einem Wochenrückblick?';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Probiere einen wöchentlichen Termin und passe ihn bei Bedarf an.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — ein Lernfenster am Morgen';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Wähle eine Lernzeit, die zu deinem Zeitplan passt.';

  @override
  String get financeMerchantLabel => 'Händler';

  @override
  String get lifeJournalTemplatesSub => 'Dankbarkeit, Stoa, Morgenseiten';

  @override
  String get brainInsightsRecordedData => 'ERFASSTE DATEN';

  @override
  String get nightThemeSystem => 'System';

  @override
  String get nightThemeLight => 'Hell';

  @override
  String get nightThemeDark => 'Dunkel';

  @override
  String get nightThemeHelp =>
      'System übernimmt das Erscheinungsbild deines Geräts.';

  @override
  String get ageGateTitle => 'Bevor wir beginnen';

  @override
  String get ageGateIntro =>
      'Nenne uns dein Geburtsjahr und deinen Geburtsmonat. Wir speichern nur das Ergebnis dieser Prüfung, niemals dein Geburtsdatum.';

  @override
  String get ageGateYearLabel => 'Geburtsjahr';

  @override
  String get ageGateMonthLabel => 'Geburtsmonat';

  @override
  String get ageGateContinue => 'Weiter';

  @override
  String get ageGateLockedTitle => 'LifeOS ist für dich nicht verfügbar';

  @override
  String get ageGateLockedBody =>
      'Danke für deine Ehrlichkeit. LifeOS ist für Erwachsene gemacht, deshalb können wir die App für dich nicht öffnen. Auf diesem Gerät wurde nichts gelöscht, und du kannst deine Daten jederzeit exportieren.';

  @override
  String get ageGateExportData => 'Meine Daten exportieren';

  @override
  String get health => 'Gesundheit';

  @override
  String get finance => 'Finanzen';

  @override
  String get education => 'Bildung';

  @override
  String get life => 'Leben';

  @override
  String get profile => 'Profil';

  @override
  String get steps => 'Schritte';

  @override
  String get sleep => 'Schlaf';

  @override
  String get heartRate => 'Herzfrequenz';

  @override
  String get weight => 'Gewicht';

  @override
  String get budget => 'Budget';

  @override
  String get goals => 'Ziele';

  @override
  String get journal => 'Tagebuch';

  @override
  String get vehicle => 'Fahrzeug';

  @override
  String get today => 'Heute';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get add => 'Hinzufügen';

  @override
  String get search => 'Suchen';

  @override
  String get loading => 'Wird geladen...';

  @override
  String get error => 'Fehler';

  @override
  String get success => 'Erfolg';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get version => 'Version';

  @override
  String get calories => 'Kalorien';

  @override
  String get protein => 'Eiweiß';

  @override
  String get carbs => 'Kohlenhydrate';

  @override
  String get fat => 'Fett';

  @override
  String get fiber => 'Ballaststoffe';

  @override
  String get water => 'Wasser';

  @override
  String get medicalDisclaimerTitle => 'Medizinischer Haftungsausschluss';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS hilft dir, persönliche Gesundheitswerte zu erfassen. Die App ist nicht zur Diagnose, Behandlung oder medizinischen Beratung bestimmt. Daten und Erkenntnisse in der App ersetzen keine qualifizierte medizinische Fachperson.\n\nTriff Gesundheitsentscheidungen nicht allein anhand von LifeOS-Daten. Wende dich an eine zugelassene medizinische Fachperson, bevor du Medikamente oder Behandlungen änderst oder mit einem neuen Gesundheitsprogramm beginnst.\n\nRufe im Notfall sofort die örtliche Notrufnummer an.\n\nMit der Nutzung von LifeOS akzeptierst du diesen Haftungsausschluss.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'Ich habe diesen Haftungsausschluss gelesen und akzeptiere ihn';

  @override
  String get medicalDisclaimerAcceptButton => 'Weiter';

  @override
  String get medicalDisclaimerCloseButton => 'Schließen';

  @override
  String get close => 'Schließen';

  @override
  String get restorePurchases => 'Wiederherstellen';

  @override
  String get restoreCompleted =>
      'Wiederherstellung angefordert. Der Zugriff erscheint nach der Kaufprüfung. Wenn sich nichts ändert, prüfe das im Store verwendete Konto.';

  @override
  String get subscriptionActivated => 'Dein Abonnement ist jetzt aktiv.';

  @override
  String get addVehicle => 'Fahrzeug hinzufügen';

  @override
  String get invalidNumber => 'Bitte gib eine gültige Zahl ein';

  @override
  String get biologicalAge => 'Biologisches Alter';

  @override
  String get brainTopBarLabel => 'Brain';

  @override
  String get brainCrossPatternsHero => 'Bereichsübergreifende Muster.';

  @override
  String get appFailureDetailsLabel => 'Details';

  @override
  String get brainAskSectionLabel => 'FRAG BRAIN';

  @override
  String get brainAskHelper =>
      'Stelle eine Frage zu deinen eigenen Lebensdaten — z. B. „Was mache ich an den Tagen, an denen ich am besten schlafe?“';

  @override
  String get brainAskThinking => 'Brain denkt nach…';

  @override
  String get brainAskButton => 'Brain fragen';

  @override
  String get brainDisclaimerShort =>
      'Vorschläge dienen nur der Information, nicht der Diagnose oder Anlageberatung.';

  @override
  String get brainInsightsEmpty =>
      'Noch keine Muster. Die Analyse benötigt mindestens 14 Tage mit überlappenden Daten, zum Beispiel Stimmung und Schlaf an denselben Tagen. Auch bei ausreichenden Daten ist ein Muster nicht garantiert.';

  @override
  String get brainInsightsEmptyCta => 'Mit einer Vorlage beginnen';

  @override
  String get brainInsightActionCta => 'Daraus eine Routine machen';

  @override
  String brainInsightsSummary(int total, int strong) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Zusammenhänge',
      one: '$total Zusammenhang',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strong,
      locale: localeName,
      other: '$strong starke Signale',
      one: '$strong starkes Signal',
    );
    return 'Ich habe $_temp0 gefunden — $_temp1. Welchen möchtest du ansehen?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Alle · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Stark · $count';
  }

  @override
  String get brainNoStrongInFilter => 'Keine starken Muster in diesem Filter.';

  @override
  String get brainCorrelationFootnote =>
      'Muster sind Korrelationen. Stärke ≥ 0,85 stark · 0,60–0,85 möglich · mindestens 14 gemeinsame Tage. Sie belegen keine Ursache — es sind Signale, die sich gemeinsam verändern.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Wenn „$a“ steigt, steigt tendenziell auch „$b“.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Wenn „$a“ steigt, sinkt tendenziell „$b“.';
  }

  @override
  String get brainVerdictStrong => 'stark';

  @override
  String get brainVerdictCandidate => 'möglich';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gemeinsame Tage',
      one: '$n gemeinsamen Tag',
    );
    return 'Gemessen über $_temp0 (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Zeitraum: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Korrelation, keine Ursache — ein beobachtenswertes Signal, keine Diagnose.';

  @override
  String get brainInsightConfHigh => 'Hohe Sicherheit';

  @override
  String get brainInsightConfMedium => 'Mittlere Sicherheit';

  @override
  String get brainInsightConfLow => 'Geringe Sicherheit';

  @override
  String get brainInsightConfUncertain => 'Unsicher';

  @override
  String get periodSummaryTitle => 'Zeitraumübersicht';

  @override
  String get periodSummaryComputedNote =>
      'Auf diesem Gerät aus deinen Einträgen berechnet.';

  @override
  String get periodSummaryWeek => 'Diese Woche';

  @override
  String get periodSummaryMonth => 'Dieser Monat';

  @override
  String get periodSummaryWeekSoFar =>
      'Diese Woche bisher, verglichen mit demselben Abschnitt der letzten Woche.';

  @override
  String get periodSummaryMonthSoFar =>
      'Dieser Monat bisher, verglichen mit demselben Abschnitt des letzten Monats.';

  @override
  String get periodSummaryEmpty =>
      'In diesem Bereich gibt es für diesen Zeitraum noch keine Einträge.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'an $count Tagen',
      one: 'an 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'Durchschnitt $mean (niedrigster $min, höchster $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'Ein Wert: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge als nicht passiert markiert, als 0 gezählt',
      one: '1 Eintrag als nicht passiert markiert, als 0 gezählt',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => 'Keine Einträge in diesem Zeitraum';

  @override
  String periodSummaryPrevious(String records) {
    return 'Vorheriger Zeitraum: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'Keine Einträge im vorherigen Zeitraum, daher kein Vergleich.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'Änderung des Durchschnitts: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'Durchschnitt unverändert';

  @override
  String get periodSummaryMeanTooLittle =>
      'Zu wenige Werte, um Durchschnitte zu vergleichen.';

  @override
  String get periodSummaryMeanNotComparable =>
      'Die Durchschnitte konnten nicht verglichen werden.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return 'Quellen: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Einträge nicht aufgelistet',
      one: '1 weiterer Eintrag nicht aufgelistet',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'nicht passiert';

  @override
  String get periodSummaryHiddenNote =>
      'Bereiche, deren Kategorie in den Gedächtniseinstellungen ausgeschaltet ist, werden hier nicht angezeigt.';

  @override
  String get periodSummaryNearZero => 'fast 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '$n Tag',
    );
    return '$_temp0 Daten';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '$n Tag',
    );
    return 'Zu wenig Daten ($_temp0) — kein Zusammenhang behauptet';
  }

  @override
  String get brainInsightConfNotCausationShort =>
      'Ein Zusammenhang, keine Ursache';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'Nach einem Tag mit höherem „$a“ ist „$b“ am Folgetag tendenziell höher.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'Nach einem Tag mit höherem „$a“ ist „$b“ am Folgetag tendenziell niedriger.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return '95-%-Bereich für r: $low bis $high.';
  }

  @override
  String brainInsightDetailSplit(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Tage mit höherem „$a“ (n=$highDays): „$b“ im Schnitt $highMean · niedrigere Tage (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightDetailSplitLagged(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Nach Tagen mit höherem „$a“ (n=$highDays): „$b“ am Folgetag im Schnitt $highMean · nach niedrigeren Tagen (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'Nach einem Tag mit höherem „$a“ ist „$b“ $_temp0 später tendenziell höher.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'Nach einem Tag mit höherem „$a“ ist „$b“ $_temp0 später tendenziell niedriger.';
  }

  @override
  String brainInsightDetailSplitLater(
    Object a,
    Object b,
    int days,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'Nach Tagen mit höherem „$a“ (n=$highDays): „$b“ $_temp0 später im Schnitt $highMean · nach niedrigeren Tagen (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '„$a“ × „$b“: noch nicht genug gemeinsame Tage — noch benötigt: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS ist gesperrt';

  @override
  String get appLockSubtitle => 'Entsperre, um fortzufahren.';

  @override
  String get appLockUnlock => 'Entsperren';

  @override
  String get appLockReason => 'Entsperre LifeOS, um deine Daten zu sehen';

  @override
  String get appLockUnavailable =>
      'Richte Face ID, Touch ID, Fingerabdruck oder einen Gerätecode ein, um die App-Sperre zu nutzen.';

  @override
  String get appLockSettingTitle => 'App-Sperre';

  @override
  String get appLockSettingSub =>
      'Beim Öffnen von LifeOS nach Face ID, Fingerabdruck oder Gerätecode fragen.';

  @override
  String get brainStreakForgivenessNote =>
      'Ein ausgelassener Tag beendet keine Gewohnheit — Studien zeigen, dass dich ein einmaliges Auslassen nicht zurückwirft. Mach dort weiter, wo du aufgehört hast.';

  @override
  String get reengageChannelName => 'Sanfte Nachfragen';

  @override
  String get reengageChannelDesc =>
      'Eine seltene, freundliche Einladung, nachzusehen, was dein Zwilling gelernt hat — ohne zu drängen.';

  @override
  String get earlyWindowTitle => 'Woche zwei — die schwierigste Kurve';

  @override
  String get earlyWindowBody =>
      'Gewohnheiten festigen sich im Durchschnitt nach etwa 66 Tagen; in Woche 2–3 geraten die meisten ins Straucheln. Ein ausgelassener Tag macht nichts zunichte — kleine Fortsetzungen reichen.';

  @override
  String get reengageTitle => 'Eine ruhige Woche — das ist okay';

  @override
  String get reengageBody =>
      'Zwei Minuten reichen, um nachzusehen, was dein Zwilling über dich gelernt hat. Du musst nichts erfassen.';

  @override
  String get routinesTodayCompleteAction => 'Abschließen';

  @override
  String get routinesSkipToday => 'Heute bewusst auslassen';

  @override
  String get routinesSkipTodaySub =>
      'Beeinträchtigt weder deine Serie noch die Gewohnheitsstärke — eine Entscheidung, kein Versäumnis.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '$name heute ausgelassen — deine Serie bleibt erhalten.';
  }

  @override
  String get todayFreshStartKicker => 'NEUANFANG';

  @override
  String get todayFreshStartWeek =>
      'Neue Woche — ein guter Moment, etwas Kleines zu beginnen.';

  @override
  String get todayFreshStartMonth =>
      'Neuer Monat — ein guter Moment, etwas Kleines zu beginnen.';

  @override
  String get todayFreshStartCta => 'Programme entdecken';

  @override
  String get todayFreshStartDismiss => 'Heute nicht';

  @override
  String get routinesStrengthLabel => 'GEWOHNHEITSSTÄRKE';

  @override
  String get routinesStrengthHint =>
      'Neuere Tage zählen stärker — ein Auslassen dämpft sie, setzt sie aber nie zurück.';

  @override
  String get settingsRowYourDataTitle => 'Über deine Daten';

  @override
  String get settingsRowYourDataSub =>
      'Wo sie liegen, was die KI sieht, was synchronisiert wird';

  @override
  String get yourDataTitle => 'Deine Daten';

  @override
  String get yourDataHero =>
      'Lokal erfassen. Manuelle Einträge funktionieren offline.';

  @override
  String get yourDataWhereTitle => 'WO DEINE DATEN LIEGEN';

  @override
  String get yourDataWhereBody =>
      'LifeOS speichert Aufzeichnungen auf diesem Gerät. Wenn du die Cloud-Synchronisierung aktivierst, werden unterstützte Messdatensätze auch an dein Konto gesendet. Der Speicherschutz hängt von Plattform und Speichertyp ab.';

  @override
  String get yourDataAiTitle => 'WAS DIE KI SIEHT';

  @override
  String get yourDataAiBody =>
      'Die Online-KI erhält nur den Text, der dir bei jeder Anfrage in einer gesonderten Freigabe angezeigt wird, bei Bedarf einschließlich eines lokalen Bezugsdatums. Die Freigabe nennt Anbieter und Modell. Dein gespeicherter Verlauf, Fotos und Audio werden nicht automatisch angehängt. Manuelles Erfassen funktioniert offline ohne KI.';

  @override
  String get yourDataSyncTitle =>
      'WAS SYNCHRONISIERT WIRD — NUR WENN DU ES AKTIVIERST';

  @override
  String get yourDataSyncBody =>
      'Die Cloud-Synchronisierung bleibt aus, bis du sie für ein angemeldetes Konto aktivierst. Sie umfasst unterstützte Messungen und Einträge; sie ist keine vollständige Sicherung aller Bereiche. Lies die Datenschutzhinweise, bevor du Synchronisierung oder externe Datenquellen aktivierst.';

  @override
  String get yourDataProofTitle => 'ÜBERZEUGE DICH SELBST';

  @override
  String get yourDataProofBody =>
      'Manuelles Erfassen und verfügbare lokale Erkenntnisse funktionieren offline. Die optionale Online-KI benötigt eine Verbindung, einen verfügbaren Dienst und deine Freigabe des genauen Texts für jede Anfrage. Cloud-Synchronisierung ist eine eigene Entscheidung; die manuelle Eingabe bleibt verfügbar, wenn KI nicht verfügbar ist.';

  @override
  String get yourDataYoursTitle => 'DEINE DATEN GEHÖREN DIR';

  @override
  String get yourDataBackupCta => 'Daten sichern';

  @override
  String get yourDataPolicyCta => 'Datenschutzerklärung';

  @override
  String get todayCaptureHint =>
      'Schreib es auf: „Kaffee 45, Wasser 500, 8 Stunden geschlafen“';

  @override
  String get todayCaptureVoiceStart => 'Erzähl deinen Tag';

  @override
  String get todayCaptureVoiceStop => 'Stoppen und Text einfügen';

  @override
  String get todayCaptureVoiceUnavailable =>
      'Spracheingabe ist auf diesem Gerät oder in dieser Sprache nicht verfügbar. Du kannst stattdessen tippen.';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0 gespeichert';
  }

  @override
  String get captureSheetTitle => 'DAS HABE ICH VERSTANDEN';

  @override
  String get captureSheetUnknown => 'nicht verstanden — wird nicht gespeichert';

  @override
  String get captureSheetUnknownLabel => 'Nicht verstanden';

  @override
  String get captureSheetLowConfidence => 'bitte prüfen';

  @override
  String get captureSheetEdit => 'Wert korrigieren';

  @override
  String get captureSheetEditInvalid =>
      'Dieser Wert passt nicht zu diesem Eintragstyp.';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0 hinzufügen';
  }

  @override
  String get captureSheetCancel => 'Abbrechen';

  @override
  String get captureTypeExpense => 'Ausgabe';

  @override
  String get captureTypeIncome => 'Einnahme';

  @override
  String get captureTypeWater => 'Wasser';

  @override
  String get captureTypeSleep => 'Schlaf';

  @override
  String get captureTypeCaffeine => 'Koffein';

  @override
  String get captureTypeWorkout => 'Bewegung';

  @override
  String get captureTypeSteps => 'Schritte';

  @override
  String get captureTypeMood => 'Stimmung';

  @override
  String get captureTypeBill => 'Rechnung';

  @override
  String get captureTypeAppointment => 'Termin';

  @override
  String get captureTypeWarranty => 'Garantie';

  @override
  String get captureTypeReceipt => 'Beleg';

  @override
  String get captureSheetDateNeeded => 'Datum nötig';

  @override
  String get captureTwinTitle => 'Sieht nach einem Duplikat aus';

  @override
  String get captureTwinBody =>
      'Etwas sehr Ähnliches ist bereits gespeichert. Trotzdem hinzufügen?';

  @override
  String get captureTwinAdd => 'Trotzdem hinzufügen';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count bereits gespeichert – übersprungen';
  }

  @override
  String get financeDueTitle => 'JETZT FÄLLIG';

  @override
  String get financeDueConfirm => 'Erfassen';

  @override
  String get financeDueSkip => 'Überspringen';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title erfasst';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / Jahr';
  }

  @override
  String get financeSubsDueBadge => 'jetzt fällig';

  @override
  String get financeSubKindSubscription => 'Abonnement';

  @override
  String get financeSubKindBill => 'Rechnung';

  @override
  String get financeSubKindRent => 'Miete';

  @override
  String get financeSubKindSalary => 'Gehalt';

  @override
  String get financeSubsFieldNextCharge =>
      'Nächster Fälligkeitstermin (optional)';

  @override
  String get financeBudgetMethodFlat => 'Frei gestalten';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Nullbasiert';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Nicht zugewiesen: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Zu viel zugewiesen: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Jede Geldeinheit hat eine Aufgabe.';

  @override
  String get financeBudgetNoIncomeNote =>
      'Diesen Monat wurden keine Einnahmen erfasst — daraus lassen sich keine Ziele ableiten, und wir erfinden keine.';

  @override
  String get financeBudgetApply503020 =>
      'Aus tatsächlichen Einnahmen übernehmen';

  @override
  String get financeBudget503020Applied =>
      '3 Budgettöpfe aus den tatsächlichen Einnahmen dieses Monats festgelegt';

  @override
  String get financeBudgetCatNeeds => 'Notwendiges';

  @override
  String get financeBudgetCatWants => 'Wünsche';

  @override
  String get financeBudgetCatSavings => 'Sparen';

  @override
  String get financeReflectTitle => 'WOCHENRÜCKBLICK';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'Diese Woche hast du $amount ausgegeben — am meisten für $category.';
  }

  @override
  String get financeReflectQuestion =>
      'Was davon fühlte sich richtig an, was war Gewohnheit? Ohne Bewertung — nur wahrnehmen.';

  @override
  String get financeReflectCta => 'Notiz machen';

  @override
  String get financeReflectJournalTitle => 'Wöchentlicher Finanzrückblick';

  @override
  String get financeReflectSaved => 'In deinem Tagebuch gespeichert';

  @override
  String get financeDueNotifTitle => 'Ein wiederkehrender Posten ist fällig';

  @override
  String get financeDueNotifBody =>
      'Bestätige oder überspringe ihn unter Finanzen — ohne dich wird nichts erfasst.';

  @override
  String get financeReflectNotifTitle => '2-minütiger Finanzrückblick';

  @override
  String get financeReflectNotifBody =>
      'Die Woche geht zu Ende — ein kurzer Blick darauf, wohin dein Geld geflossen ist.';

  @override
  String get brainInsightHideWrong => 'Falsch · ausblenden';

  @override
  String get brainMiniChartInsufficient => 'unzureichende Daten';

  @override
  String get brainAskFieldHint => 'Stelle deinem Brain eine Frage…';

  @override
  String get brainAnswerNeedsModel =>
      'KI ist nicht verfügbar. Deine gespeicherten Daten und lokalen Muster bleiben verfügbar.';

  @override
  String get brainAnswerRoleTag => 'BRAIN';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zellen',
      one: '$count Zelle',
    );
    return 'Basierend auf $_temp0 — nur deine Daten.';
  }

  @override
  String get brainSettingsTopBar => 'Brain-Einstellungen';

  @override
  String get brainSettingsSubtitle =>
      'Verfügbarkeit von Brain, lokalen Speicher und Datenschutzoptionen verwalten.';

  @override
  String get brainSettingsPrivacySection => '🔒 DATENSCHUTZ';

  @override
  String get brainSettingsPreparing => 'Wird vorbereitet…';

  @override
  String get brainSettingsCycleSection => '🩸 PERIODEN- / ZYKLUSERFASSUNG';

  @override
  String get brainSettingsCycleDesc =>
      'Bleibt vollständig auf deinem Gerät. Wenn du die Funktion aktivierst, erscheint eine Zykluskarte unter Heute; Phaseninformationen ergänzen deine Erkenntnisse neben Stimmung und Schlaf.';

  @override
  String get brainSettingsOpenCycleTracking => 'Zykluserfassung aktivieren';

  @override
  String get brainSettingsCycleCardOpened =>
      'Zykluskarte unter Heute aktiviert.';

  @override
  String get brainSettingsStatsSection => '📊 BRAIN-STATISTIK';

  @override
  String get brainSettingsReportDesc =>
      'Hat die KI etwas falsch oder unangemessen dargestellt? Markiere es — deine Meldung bleibt privat auf diesem Gerät.';

  @override
  String get aiReportTitle => 'KI-Antwort melden';

  @override
  String get aiReportSubtitle =>
      'Markiere eine ungenaue oder unangemessene KI-Ausgabe. Deine Meldung wird auf diesem Gerät gespeichert; du kannst sie auch selbst per E-Mail an den Support senden.';

  @override
  String get aiReportReasonInaccurate => 'Ungenau';

  @override
  String get aiReportReasonInappropriate => 'Unangemessen';

  @override
  String get aiReportReasonUnhelpful => 'Nicht hilfreich';

  @override
  String get aiReportReasonOther => 'Sonstiges';

  @override
  String get aiReportNoteHint => 'Details hinzufügen (optional)';

  @override
  String get aiReportSubmit => 'Meldung speichern';

  @override
  String get aiReportSaved =>
      'Danke — deine Meldung wurde auf diesem Gerät gespeichert.';

  @override
  String get brainSettingsResetSection => '🗑 BRAIN ZURÜCKSETZEN';

  @override
  String get brainSettingsResetDesc =>
      'Löscht alle Wissenszellen in deinem Brain dauerhaft. Dies lässt sich nicht rückgängig machen — sei vorsichtig.';

  @override
  String get brainSettingsResetting => 'Wird zurückgesetzt…';

  @override
  String get brainSettingsResetButton => 'Brain zurücksetzen';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Dein Brain bleibt auf diesem Gerät; Online-KI erhält nur den Text, den du für die jeweilige Anfrage freigibst. Vorschläge dienen der Information; sie sind keine medizinische Beratung oder Anlageberatung.';

  @override
  String get brainSettingsDisclaimer =>
      'Brain-Vorschläge nutzen die in der App verfügbaren Informationen. Sie dienen nur der Information, nicht der Diagnose oder Anlageberatung.';

  @override
  String get brainSettingsPrivacyCard =>
      'Brain-Aufzeichnungen werden auf diesem Gerät gespeichert. Hier siehst du den Speicherstatus, einschließlich einer Warnung bei temporären Aufzeichnungen. Die optionale Online-KI sendet nur den Text, den du für jede Anfrage freigibst; Cloud-Synchronisierung und externe Datenquellen sind eigenständige Entscheidungen.';

  @override
  String get brainStorageFallbackWarning =>
      'Die verschlüsselte Brain-Datenbank konnte auf diesem Gerät nicht geöffnet werden. Brain läuft deshalb im temporären Arbeitsspeicher: Alles, was du in dieser Sitzung schreibst, wird NICHT gespeichert und geht beim Schließen der App verloren. Ein Neustart der App behebt dies meistens.';

  @override
  String get brainSettingsModelLabel => 'Modell';

  @override
  String get brainSettingsTierLabel => 'Stufe';

  @override
  String get brainSettingsStatusLabel => 'Status';

  @override
  String get brainSettingsStatusLoaded => 'Geladen';

  @override
  String get brainSettingsCapabilitiesLabel => 'Funktionen';

  @override
  String get brainTierBasic => 'Basis (nur Text)';

  @override
  String get brainTierStandard => 'Standard (Text + RAG)';

  @override
  String get brainTierFull => 'Vollständig (multimodal)';

  @override
  String get brainTierNone => 'Keine';

  @override
  String get brainCapabilityGenerate => 'Texterzeugung';

  @override
  String get brainCapabilityEmbed => 'Semantische Suche';

  @override
  String get brainCapabilityFunctionCall => 'Strukturierte Extraktion';

  @override
  String get brainCapabilityTranscribe => 'Sprache zu Text';

  @override
  String get brainCapabilityVision => 'Bildverständnis';

  @override
  String get brainSettingsCellCountEmpty =>
      'Dein Brain hat noch keine Wissenszellen. Fülle es mit „Brain einrichten“ oder verarbeite deinen Tag mit dem „Z-Bericht“.';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wissenszellen',
      one: '$count Wissenszelle',
    );
    return 'Dein Brain hat $_temp0.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'Das Modell konnte nicht geladen werden. Prüfe den verfügbaren Gerätespeicher. Neue Downloads benötigen eine Netzwerkverbindung, deine Download-Zustimmung und verifizierte Zugangsdaten für Hugging Face. Du kannst es erneut versuchen.';

  @override
  String get brainSettingsResetDone => 'Dein Brain wurde zurückgesetzt.';

  @override
  String get brainSettingsResetDialogBody =>
      'ALLE Wissenszellen in deinem Brain (Gesundheitsprofil, Ziele, verarbeitete Tage, erkannte Muster) werden dauerhaft gelöscht.';

  @override
  String get brainSettingsResetIrreversible =>
      'Diese Aktion lässt sich nicht rückgängig machen.';

  @override
  String get brainSettingsCancel => 'Abbrechen';

  @override
  String get brainSetupTopBar => 'Brain einrichten';

  @override
  String get brainSetupTitle => 'Fülle dein Brain';

  @override
  String get brainSetupSubtitle =>
      'Deine Angaben bleiben AUF DEINEM GERÄT und bilden dein persönliches Brain. Sie werden Online-KI-Anfragen nicht automatisch beigefügt — die optionale KI sendet nur den Text, den du jedes Mal freigibst. Teile so viel, wie du möchtest; alles ist optional.';

  @override
  String get privacyHook3 =>
      'Die optionale Online-KI benötigt eine Verbindung und deine Freigabe des genauen Texts für jede Anfrage. Die Freigabe nennt Anbieter und Modell. Manuelle Einträge funktionieren ohne KI.';

  @override
  String get brainSetupHealthSection => '🩺 GESUNDHEITSPROFIL';

  @override
  String get brainSetupHealthDesc =>
      'Damit Brain seine Vorschläge sicher gestaltet — deine Angaben sind keine Diagnose, sondern nur Kontext.';

  @override
  String get brainSetupDiseasesLabel => 'Erkrankungen';

  @override
  String get brainSetupDiseasesHint => 'z. B. Typ-2-Diabetes';

  @override
  String get brainSetupAllergiesLabel => 'Allergien';

  @override
  String get brainSetupAllergiesHint => 'z. B. Erdnüsse, Pollen';

  @override
  String get brainSetupMedicationsLabel => 'Medikamente';

  @override
  String get brainSetupMedicationsHint => 'z. B. Metformin';

  @override
  String get brainSetupSupplementsLabel => 'Nahrungsergänzungsmittel';

  @override
  String get brainSetupSupplementsHint => 'z. B. Vitamin D, Omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 MEIN JETZIGES ICH';

  @override
  String get brainSetupCurrentSelfHint =>
      'Wie würdest du dich im Moment beschreiben?';

  @override
  String get brainSetupDreamSelfSection => '✨ MEIN WUNSCH-ICH';

  @override
  String get brainSetupDreamSelfHint => 'Wer möchtest du werden?';

  @override
  String get brainSetupGoalsSection => '🎯 ZIELE';

  @override
  String get brainSetupGoalsDesc => 'Sie können konkret oder abstrakt sein.';

  @override
  String get brainSetupGoalsLabel => 'Deine Ziele';

  @override
  String get brainSetupGoalsHint =>
      'Einen Marathon laufen / Weniger Bildschirmzeit…';

  @override
  String get brainSetupSeeding => 'Brain wird aufgebaut…';

  @override
  String get brainSetupBuildButton => 'Mein Brain aufbauen';

  @override
  String get brainSetupSkipButton => 'Vorerst überspringen';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Ergänze mindestens eine Angabe, um dein Brain aufzubauen (eine Erkrankung, ein Ziel oder „Mein jetziges Ich“).';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Angaben',
      one: '$count Angabe',
    );
    return 'Dein Brain wurde mit $_temp0 aufgebaut.';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Angaben',
      one: '$count Angabe',
    );
    return 'Dein Brain wurde mit $_temp0 aufgebaut. Es ist jetzt bereit, deine Tage allein anhand deiner Daten zu verstehen.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Es wurden keine Informationen zum Hinzufügen gefunden. Fülle die Felder aus und versuche es erneut, wenn du möchtest.';

  @override
  String get brainSetupResultRoleTag => 'BRAIN · AUFGEBAUT';

  @override
  String get brainSetupDisclaimer =>
      'Deine Angaben bleiben auf deinem Gerät. Vorschläge dienen nur der Information, nicht der Diagnose oder Anlageberatung.';

  @override
  String get brainSetupAddButton => 'Hinzufügen';

  @override
  String get brainZReportMicFailed =>
      'Das Mikrofon konnte nicht gestartet werden — die Aufnahme wurde nicht begonnen und nichts aufgezeichnet. Prüfe die Mikrofonberechtigung oder beschreibe deinen Tag einfach unten.';

  @override
  String get brainZReportMicDenied =>
      'Der Mikrofonzugriff wurde verweigert, daher wurde die Aufnahme nicht gestartet. Öffne zum Erlauben die Einstellungen, dann die Berechtigungen dieser App und aktiviere das Mikrofon – oder tippe deinen Tag einfach unten ein.';

  @override
  String get brainZReportMicOpenSettings => 'Einstellungen öffnen';

  @override
  String get brainZReportPhotoPrompt =>
      'Beschreibe die Speisen und Getränke auf diesem Foto mit ungefähren Portionsgrößen. Antworte in einem kurzen Satz. Wenn du unsicher bist, sage es, statt zu raten.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Einige Fotos konnten nicht analysiert werden und wurden ausgelassen. Prüfe den Text oben vor der Verarbeitung.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Deine Fotos wurden nicht analysiert: Die Fotoanalyse ist derzeit nicht verfügbar. Sie wurden dem heutigen Bericht nicht hinzugefügt.';

  @override
  String get brainZReportAbsentValue => 'ist nicht passiert';

  @override
  String get brainZReportTopBar => 'Z-Bericht';

  @override
  String get brainZReportTitle => 'Verarbeite deinen Tag für Brain';

  @override
  String get brainZReportSubtitle =>
      'Beschreibe deinen Tag abends in wenigen Sätzen — Brain lernt nur aus DEINEN Daten, die auf deinem Gerät bleiben. Wenn du Online-KI zur Verarbeitung nutzt, wird nur der Text gesendet, den du freigibst.';

  @override
  String get brainZReportVoiceSection => '🎙 SPRACHBERICHT';

  @override
  String get brainZReportVoiceDesc =>
      'Starte die Aufnahme, erzähle von deinem Tag und stoppe sie. Nach der Transkription kannst du den Text unten bearbeiten — oder ihn selbst eingeben.';

  @override
  String get brainZReportFoodSection => '🍽 ESSENSFOTO';

  @override
  String get brainZReportFoodDesc =>
      'Fotografiere deine Mahlzeiten — sobald die KI bereit ist, analysiert sie jede Aufnahme automatisch (Lebensmittelart + Portion).';

  @override
  String get brainZReportTakePhoto => 'Foto aufnehmen';

  @override
  String get brainZReportPickGallery => 'Aus Galerie wählen';

  @override
  String get brainZReportAutoAnalyzed =>
      'Wird automatisch analysiert, sobald die KI bereit ist.';

  @override
  String get brainZReportProcessSection => '📝 TAG VERARBEITEN';

  @override
  String get brainZReportProcessing => 'Brain verarbeitet…';

  @override
  String get brainZReportEmptyNote =>
      'Beschreibe zuerst deinen Tag in wenigen Sätzen oder füge ein Essensfoto hinzu.';

  @override
  String get brainZReportNoMetrics =>
      'Aus diesem Bericht ließ sich noch nichts Messbares entnehmen.';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Messwerte wurden',
      one: '$count Messwert wurde',
    );
    return '$_temp0 in Brain verarbeitet. Dein Tag ist jetzt Teil deiner bereichsübergreifenden Muster.';
  }

  @override
  String get brainZReportResultRoleTag => 'BRAIN · VERARBEITET';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Diese Werte warten auf Bestätigung (mögliche Doppelzählung): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'Was hast du heute gemacht? Z. B. „Ich habe 2 Liter Wasser getrunken, bin 8.000 Schritte gegangen und abends 30 Minuten spaziert…“';

  @override
  String get brainZReportTranscribing => 'Wird transkribiert…';

  @override
  String get brainZReportStopRecording => 'Aufnahme stoppen';

  @override
  String get brainZReportStartRecording => 'Aufnahme starten';

  @override
  String get brainZReportRecordingPulse => 'Aufnahme läuft';

  @override
  String get brainZReportDisclaimer =>
      'Vorschläge dienen nur der Information, nicht der Diagnose oder Anlageberatung.';

  @override
  String get brainCycleOptInQuestion =>
      'Möchtest du deine Periode / deinen Zyklus erfassen?';

  @override
  String get brainCycleOptInPrivacy =>
      'Die Daten bleiben vollständig auf deinem Gerät und verlassen es nie. Du kannst die Funktion jederzeit deaktivieren und alle Daten löschen.';

  @override
  String get brainCycleOptInYes => 'Ja, einrichten';

  @override
  String get brainCycleOptInNo => 'Nein';

  @override
  String get brainCycleOptInSkip => 'Vorerst überspringen';

  @override
  String get brainCycleSetupTitle => 'ZYKLUS EINRICHTEN';

  @override
  String get brainCycleAvgLength => 'Durchschnittliche Zykluslänge';

  @override
  String get brainCycleLastPeriodStart => 'Beginn der letzten Periode';

  @override
  String get brainCycleRegularityLabel => 'Regelmäßigkeit';

  @override
  String get brainCycleStatusOptional => 'Status (optional)';

  @override
  String get brainCycleClear => 'löschen';

  @override
  String get brainCycleSaving => 'Wird gespeichert…';

  @override
  String get brainCycleSave => 'Speichern';

  @override
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value Tage',
      one: '$value Tag',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleChange => 'ändern';

  @override
  String get brainCycleTodaysPhase => 'HEUTIGE PHASE';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'Letzter Test · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'Werte';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'Referenz $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'Dieser Wert';

  @override
  String get saglikDetayStringsConsultTag => 'Sprich mit einem Arzt';

  @override
  String get saglikDetayStringsRecoveryToday => 'Erholung · heute';

  @override
  String get saglikDetayStringsFactors => 'Faktoren';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'Die Erholung erscheint hier, sobald Schlaf-, HRV- oder Herzfrequenzdaten vorliegen.';

  @override
  String get saglikDetayStringsStressDailyEmpty =>
      'Noch keine Stress-Einträge.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'Analyse · aktuell';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf Leistung · $def Ernährung und Stoffwechsel';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'Einblicke';

  @override
  String get saglikDetayStringsSeverityAlert => 'Warnung';

  @override
  String get saglikDetayStringsSeverityWarning => 'Achtung';

  @override
  String get saglikDetayStringsSeverityNudge => 'Vorschlag';

  @override
  String get saglikDetayStringsSeverityInfo => 'Info';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'Training';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'Ernährung';

  @override
  String get saglikDetayStringsProgramMedsTab => 'Medikamente';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'Routine';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'Dieser Bildschirm zeigt dein gespeichertes Programm. Es per Chat zu ändern, kommt bald.';

  @override
  String get saglikDetayStringsProgramActive => 'Aktiv';

  @override
  String get saglikDetayStringsProgramPaused => 'Pausiert';

  @override
  String get brainCycleEdit => 'Bearbeiten';

  @override
  String get brainCycleLengthRow => 'Zykluslänge';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleStatusRow => 'Status';

  @override
  String get brainCycleRegularityRegular => 'Regelmäßig';

  @override
  String get brainCycleRegularityIrregular => 'Unregelmäßig';

  @override
  String get brainCycleStatusPregnancy => 'Schwangerschaft';

  @override
  String get brainCycleStatusBreastfeeding => 'Stillzeit';

  @override
  String get brainCycleStatusBirthControl => 'Verhütung';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopause';

  @override
  String get brainCycleSyncAction => 'Aus Gesundheitsdaten aktualisieren';

  @override
  String get brainCycleSyncDialogTitle => 'Zyklus-Bezugsdatum aktualisieren?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Laut deinen Gesundheitsdaten begann die letzte Periode am $date. Möchtest du dieses Datum als Zyklus-Bezugsdatum übernehmen?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Aktualisieren';

  @override
  String get brainCycleSyncDialogCancel => 'Abbrechen';

  @override
  String get brainCycleSyncNoData =>
      'In deinen Gesundheitsdaten wurde kein Periodeneintrag gefunden.';

  @override
  String get brainCycleSyncDenied =>
      'Berechtigung verweigert. Aktiviere den Zugriff in den Gesundheitseinstellungen, um zu synchronisieren.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Liest direkt aus Apple Health / Health Connect. Nichts verlässt dein Gerät.';

  @override
  String get brainMoodErrorRead =>
      'Konnte gerade nicht gelesen werden. Deine Daten sind sicher auf deinem Gerät.';

  @override
  String get brainMoodRetry => 'Erneut versuchen';

  @override
  String get brainMoodTodayLabel => 'HEUTE';

  @override
  String get brainMoodEditLink => 'bearbeiten';

  @override
  String get brainMoodRow => 'Deine Stimmung';

  @override
  String get brainEnergyRow => 'Energie';

  @override
  String get brainMoodFormTitle => 'WIE GEHT ES DIR HEUTE?';

  @override
  String get brainMoodLabel => 'Stimmung';

  @override
  String get brainMoodFactorsLabel => 'Einflussfaktoren';

  @override
  String get brainMoodFactorsHide => 'ausblenden';

  @override
  String get brainMoodFactorsAdd => 'hinzufügen';

  @override
  String get brainMoodSaving => 'Wird gespeichert…';

  @override
  String get brainMoodSave => 'Speichern';

  @override
  String get brainMoodHistoryDisconnected =>
      'Verbindung fehlgeschlagen. Deine Daten sind sicher auf deinem Gerät.';

  @override
  String get brainMoodHistoryEmpty =>
      'Du hast noch keine Stimmungseinträge. Erstelle deinen ersten.';

  @override
  String get brainMoodHistoryLast30 => 'Letzte 30 Tage';

  @override
  String get brainMoodHistorySubtitle =>
      'Deine Stimmung von Tag zu Tag. Höher = besser.';

  @override
  String get brainMoodHistoryRecentEntries => 'LETZTE EINTRÄGE';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · Energie $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Aktuelle Serie';

  @override
  String get brainStreakLongest => 'Längste Serie';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'Fang wieder an — dein Bestwert war $_temp0 💪';
  }

  @override
  String get brainStreakOneDay => '1 Tag';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String get brainStreakFreezeActive =>
      'Serienschutz aktiv — deine Serie ist geschützt';

  @override
  String get brainStreakHeatmapEmpty =>
      'Noch keine Daten. Schließe deinen ersten Tag ab.';

  @override
  String get brainStreakLegendCompleted => 'abgeschlossen';

  @override
  String get brainStreakLegendSkipped => 'ausgelassen';

  @override
  String get brainStreakLegendMissed => 'verpasst';

  @override
  String get brainStreakBadgeDay => 'Tage';

  @override
  String get brainDomainAddAction => '+ Hinzufügen';

  @override
  String get brainDomainTodayLabel => 'HEUTE';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Noch keine Zusammenfassung für heute. Sie füllt sich im Laufe des Tages.';

  @override
  String get educationAreaTitle => 'Bereiche · Bildung';

  @override
  String get educationPillToday => 'Heute';

  @override
  String get educationPillCourses => 'Kurse';

  @override
  String get educationPillBooks => 'Bücher';

  @override
  String get educationCoursesEmpty => 'Du hast noch keine Kurse hinzugefügt.';

  @override
  String get educationBooksEmpty => 'Du hast noch keine Bücher hinzugefügt.';

  @override
  String get lifeDailySummaryTitle => 'Tageszusammenfassung';

  @override
  String get domainContentEmptyDefault =>
      'Noch keine Daten. Erstelle deinen ersten Eintrag.';

  @override
  String get healthRoleCoach => 'COACH';

  @override
  String get brainMetricWater => 'Wasser';

  @override
  String get brainMetricSleep => 'Schlaf';

  @override
  String get brainMetricSteps => 'Schritte';

  @override
  String get brainMetricMood => 'Stimmung';

  @override
  String get brainMetricWorkout => 'Training';

  @override
  String get brainMetricWeight => 'Gewicht';

  @override
  String get brainMetricCaffeine => 'Koffein';

  @override
  String get brainMetricScreenTime => 'Bildschirmzeit';

  @override
  String get brainMetricMeditation => 'Meditation';

  @override
  String get brainMetricReading => 'Lesen';

  @override
  String get brainMetricGratitude => 'Dankbarkeit';

  @override
  String get brainMetricEnergy => 'Energie';

  @override
  String get brainMetricCyclePhase => 'Zyklusphase';

  @override
  String get brainMetricCalories => 'Kalorien';

  @override
  String get brainMetricAnxiety => 'Angst';

  @override
  String get brainMetricHeight => 'Größe';

  @override
  String get brainMetricSpending => 'Ausgaben';

  @override
  String get mcpApproveUnnamed =>
      'Manche Einträge werden nicht geteilt: Es ist nicht sicher, dass du sie selbst eingegeben hast, oder die App hat in deiner Sprache keinen Namen dafür.';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Rückblick';

  @override
  String get educationAddTaskTemplateChip => 'Aufgabe / Vorlage hinzufügen';

  @override
  String get educationHubSheetTitle => 'Bildung · Aufgabe / Vorlage hinzufügen';

  @override
  String get educationHubSheetSubtitle =>
      'Schnelle Aufgabe, fertige Vorlage oder erweiterte Werkzeuge.';

  @override
  String get educationSectionQuickAdd => 'SCHNELL HINZUFÜGEN';

  @override
  String get educationHubNewTaskTitle => 'Neue Aufgabe';

  @override
  String get educationHubNewTaskSub => 'Kurs, Buch oder Aufgabe hinzufügen';

  @override
  String get educationHubNewBookTitle => 'Neues Buch';

  @override
  String get educationHubNewBookSub => 'Zur Leseliste hinzufügen';

  @override
  String get educationSectionStudyTemplates => 'LERNVORLAGEN';

  @override
  String get educationHubPomodoroVariantsTitle => 'Pomodoro-Varianten';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Klassisch 25/5, 52/17, 90 Min. · 5 Varianten';

  @override
  String get educationHubStudyTechniquesTitle => 'Lerntechniken';

  @override
  String get educationHubStudyTechniquesSub =>
      'Verteiltes Wiederholen, aktives Abrufen, Feynman';

  @override
  String get educationSectionAdvancedTools => 'ERWEITERTE WERKZEUGE';

  @override
  String get educationHubWeeklyPlanningTitle => 'Wochenplanung';

  @override
  String get educationHubWeeklyPlanningSub => 'Wöchentliche Lernziele je Kurs';

  @override
  String get educationHubWeeklyReviewTitle => 'Wochenrückblick';

  @override
  String get educationHubWeeklyReviewSub =>
      'Erfasste Lernzeit mit deinem Wochenplan vergleichen';

  @override
  String get educationHubRoutineTemplatesTitle => 'Routinenvorlagen';

  @override
  String get educationHubRoutineTemplatesSub => 'Lernblöcke am Morgen';

  @override
  String get educationHubHistoryTitle => 'Verlauf';

  @override
  String get educationHubHistorySub => 'Erfasster Lernverlauf';

  @override
  String get educationHeroThisWeek => 'DIESE WOCHE';

  @override
  String get educationHeroStudyLabel => 'gelernt';

  @override
  String get educationPomodoroAppBar => 'Bildung · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten',
      one: '$minutes Minute',
    );
    return 'Einheit $session · Noch $_temp0.';
  }

  @override
  String get educationPomodoroFocusMode => 'Fokusmodus';

  @override
  String get educationPomodoroShortBreak => 'kurze Pause';

  @override
  String get educationPomodoroLongBreak => 'lange Pause';

  @override
  String get educationPomodoroPause => 'Pausieren';

  @override
  String get educationPomodoroResume => 'Fortsetzen';

  @override
  String get educationPomodoroBreak => 'Pause';

  @override
  String get educationPomodoroReset => 'Zurücksetzen';

  @override
  String get educationPomodoroTodaySessions => 'Heutige Lerneinträge';

  @override
  String get educationPomodoroTodayTotalFocus => 'Heutige Lernzeit';

  @override
  String get educationHistoryAppBar => 'Bildung · Verlauf';

  @override
  String get educationHistoryStudyHistory => 'LERNVERLAUF';

  @override
  String get educationHistorySubtitle =>
      'Regelmäßigkeit und die letzten Wochen.';

  @override
  String get educationHistoryEmpty =>
      'Noch keine Lernzeit erfasst. Abgeschlossene Pomodoro-Einheiten und manuelle Lerneinträge bauen hier deinen Verlauf auf.';

  @override
  String get educationHistoryRecentWeeks => 'LETZTE WOCHEN';

  @override
  String get educationHistoryThisWeek => 'Diese Woche';

  @override
  String get educationHistoryLastWeek => 'Letzte Woche';

  @override
  String get educationHistoryTwoWeeksAgo => 'Vor 2 Wochen';

  @override
  String get educationHistoryThreeWeeksAgo => 'Vor 3 Wochen';

  @override
  String get educationHistoryConsistencyHeatmap =>
      'Aktivitätskarte zur Regelmäßigkeit';

  @override
  String get educationHistoryLast90Days => 'Letzte 90 Tage';

  @override
  String get educationRoutineEditorAppBar => 'Bildung · Zeitplan bearbeiten';

  @override
  String get educationRoutineEditorNoBlocks => 'Keine Blöcke für diesen Tag';

  @override
  String get educationRoutineEditorAddBlock => 'Block hinzufügen';

  @override
  String get educationRoutineEditorNewBlock => 'NEUER BLOCK';

  @override
  String get educationRoutineEditorAddStudyBlock => 'Lernblock hinzufügen';

  @override
  String get educationRoutineEditorTitleHint =>
      'Titel (z. B. Lernen am Morgen)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Beginn: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Ende: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Fach (optional)';

  @override
  String get educationTaskDetailTitleFallback => 'Aufgabe';

  @override
  String get educationTaskDetailNotFound => 'Aufgabe nicht gefunden.';

  @override
  String get educationTaskDetailNoEstimate => 'Keine Schätzung';

  @override
  String get educationTaskDetailCompleted => 'Abgeschlossen';

  @override
  String get educationTaskDetailInProgress => 'In Bearbeitung';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'Heute $minutes Min. gearbeitet';
  }

  @override
  String get educationTaskDetailProgress => 'FORTSCHRITT';

  @override
  String get educationTaskDetailAddSession => 'LERNEINHEIT HINZUFÜGEN';

  @override
  String get educationTaskDetailMinutesHint => 'Minuten';

  @override
  String get educationTaskDetailAddSessionButton => 'Einheit hinzufügen';

  @override
  String get educationTaskDetailMarkCompleted => 'Als abgeschlossen markieren';

  @override
  String get educationTaskDetailTaskCompleted => 'Aufgabe abgeschlossen';

  @override
  String get educationTaskDetailTodayActivity => 'HEUTIGE AKTIVITÄT';

  @override
  String get saglikStringsSleepDetail => 'Schlafdetails';

  @override
  String get saglikStringsWeek => 'Woche';

  @override
  String get saglikStringsMonth => 'Monat';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Letzte $days Nächte',
      one: 'Letzte Nacht',
    );
    return '$_temp0 · Durchschnitt';
  }

  @override
  String get saglikStringsSleepBest => 'Beste';

  @override
  String get saglikStringsSleepShortest => 'Kürzeste';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Letzte $days Nächte',
      one: 'Letzte Nacht',
    );
    return '$_temp0';
  }

  @override
  String get saglikStringsSleepTarget7 => 'Ziel 7 h';

  @override
  String get saglikStringsLastNight => 'Letzte Nacht';

  @override
  String get saglikStringsSleepTotal => 'Schlafdauer';

  @override
  String get saglikStringsSleepInBed => 'Im Bett';

  @override
  String get saglikStringsSleepScore => 'Schlafwert';

  @override
  String get saglikStringsSleepScoreHow =>
      'Wie lange du geschlafen hast und, falls bekannt, welchen Teil der Zeit im Bett du geschlafen hast. Jede Nacht zählt für sich.';

  @override
  String get saglikStringsSleepAwake => 'Wach';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'Letzter Eintrag · $day.$month.';
  }

  @override
  String get saglikStringsSleepEfficiency => 'Effizienz';

  @override
  String get saglikStringsSleepEmpty =>
      'Noch keine Schlafeinträge. Du kannst es dem Chat sagen.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'Dein durchschnittlicher Schlaf liegt in diesem Zeitraum $pct % unter deinem Ziel.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'Der Durchschnitt der $nights erfassten Nächte liegt',
      one: 'Die $nights erfasste Nacht liegt',
    );
    return '$_temp0 auf oder über deinem Ziel.';
  }

  @override
  String get saglikStringsHourUnit => 'Std.';

  @override
  String get saglikStringsMinUnit => 'min';

  @override
  String get saglikStringsNoData => 'Noch keine Daten.';

  @override
  String get saglikStringsStressFactors => 'Faktoren';

  @override
  String get saglikStringsStressNoInputsNote =>
      'Der Wert nutzt nur Daten von deinem Gerät und aus deinen Einträgen; fehlende Faktoren werden mit einem Standardwert gezählt.';

  @override
  String get saglikStringsMedsTaken => 'Eingenommen';

  @override
  String get saglikStringsMedsPending => 'Ausstehend';

  @override
  String get saglikStringsMedsEmpty =>
      'Für heute gibt es keinen Medikamenten- oder Supplement-Plan.';

  @override
  String get saglikStringsMealsEmpty =>
      'Für heute gibt es keinen Mahlzeitenplan.';

  @override
  String get saglikStringsWaterToday => 'Wasser · heute';

  @override
  String get saglikStringsWaterEmpty =>
      'Für heute gibt es noch keine Wassereinträge.';

  @override
  String get saglikStringsWaterLogs => 'Heutige Einträge';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'Ziel $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => 'Heute ist ein Ruhetag.';

  @override
  String get saglikStringsProgramToday => 'Heutiges Programm';

  @override
  String get saglikStringsCardioEmpty =>
      'Für heute gibt es keinen Cardio-Plan.';

  @override
  String get saglikStringsStretchEmpty => 'Für heute gibt es keinen Dehnplan.';

  @override
  String get saglikStringsDone => 'Fertig';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent % · $minutes Min. gearbeitet';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes Min. · $percent % gespeichert';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Bildung · Messung';

  @override
  String get educationTrackerDetailNotFound => 'Messung nicht gefunden.';

  @override
  String get educationTrackerDetailCurrentProgress => 'AKTUELLER FORTSCHRITT';

  @override
  String get educationTrackerDetailThisWeek => 'Diese Woche';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten',
      one: '$minutes Minute',
    );
    return '$_temp0 hinter dem Ziel';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Im Plan';

  @override
  String get educationTrackerDetailGoals => 'ZIELE';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Wochenziel';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Monatsziel';

  @override
  String get educationTrackerDetailDeadline => 'Frist';

  @override
  String get educationTrackerDetailHealthScore => 'ZUSTANDSWERT DER MESSUNG';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Wert: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• Alles sieht gut aus!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Wert: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Regelmäßige Einträge...';

  @override
  String get educationTrackerDetailForecast => 'LANGFRISTIGE PROGNOSE';

  @override
  String get educationTrackerDetailForecastLocked =>
      'Bei deinem derzeitigen Tempo (durchschn. 140 Min./Woche) erreichst du etwa 78 % deines Jahresziels.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Anpassbarer Zielvorschlag';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Du übertriffst dein Wochenziel ($percent %)! Sollen wir es um 10 % erhöhen?';
  }

  @override
  String get educationTrackerDetailApply => 'Anwenden';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Zum morgigen Plan hinzufügen (+30 Min.)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Zum Wochenpaket hinzufügen';

  @override
  String get educationWeeklyReviewAppBar => 'Bildung · Wochenrückblick';

  @override
  String get educationWeeklyReviewExporting => 'Bericht wird exportiert...';

  @override
  String get educationWeeklyReviewThisWeek => 'DIESE WOCHE';

  @override
  String get educationWeeklyReviewSubtitle => 'Deine wöchentliche Leistung.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'WOCHENLEISTUNG';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours gelernt';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Du hast diese Woche $score % deiner Ziele erreicht.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'NACH FACH';

  @override
  String get educationWeeklyReviewAiCoachTag => 'KI-COACH · NÄCHSTE WOCHE';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ziele automatisch anpassen';

  @override
  String get educationAnalyticsAppBar => 'Bildung · Auswertung';

  @override
  String get educationAnalyticsSubtitle => 'Deine 30 Tage im Überblick.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Gesamtstunden';

  @override
  String get educationAnalyticsKpiActiveDays => 'Aktive Tage';

  @override
  String get educationAnalyticsKpiStreak => 'Serie';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Fokus %';

  @override
  String get educationAnalyticsDailyHours =>
      'LETZTE 30 TAGE · TÄGLICHE STUNDEN';

  @override
  String get educationAnalyticsLegendLow => 'niedrig';

  @override
  String get educationAnalyticsLegendHigh => 'hoch';

  @override
  String get educationAnalyticsLegendToday => 'heute';

  @override
  String get educationAnalyticsFocusByHour => 'FOKUSINTENSITÄT NACH UHRZEIT';

  @override
  String get educationAnalyticsSubjectDistribution => 'VERTEILUNG NACH FACH';

  @override
  String get educationAnalyticsFootnote =>
      'Fokus % berücksichtigt Unterbrechungen und Telefonnutzung während Pomodoro-Einheiten. Die Stundenintensität basiert auf den jeweils letzten 90 Tagen.';

  @override
  String get educationWeeklyPlanAppBar => 'Bildung · Wochenplan';

  @override
  String get educationWeeklyPlanGoalLabel => 'WOCHENZIEL';

  @override
  String get educationWeeklyPlanSetGoal => 'Lege dein Ziel fest.';

  @override
  String get educationWeeklyPlanTotalHours => 'Wöchentliche Gesamtstunden';

  @override
  String get educationWeeklyPlanAllocate => 'ZEIT VERTEILEN';

  @override
  String get educationWeeklyPlanDistribute =>
      'Verteile deine Zielstunden auf aktive Kurse.';

  @override
  String get educationWeeklyPlanNoCourses => 'Keine Kurse zum Planen.';

  @override
  String get educationWeeklyPlanSave => 'Wochenplan speichern';

  @override
  String get educationWeeklyPlanSaved => 'Plan gespeichert!';

  @override
  String get financePillToday => 'Heute';

  @override
  String get financePillPortfolio => 'Portfolio';

  @override
  String get financePillBudget => 'Budget';

  @override
  String get financePillGoals => 'Ziele';

  @override
  String get financePillSubscriptions => 'Abonnements';

  @override
  String get financePillNews => 'Nachrichten';

  @override
  String get financeTopBarHome => 'Bereiche · Finanzen';

  @override
  String get financeTopBarPortfolio => 'Finanzen · Portfolio';

  @override
  String get financeTopBarBudget => 'Finanzen · Budget';

  @override
  String get financeTopBarGoals => 'Finanzen · Ziele';

  @override
  String get financeTopBarNews => 'Finanzen · Nachrichten';

  @override
  String get financeTopBarNewEntry => 'Finanzen · Neue Buchung';

  @override
  String get financeRoleTagFinance => 'FINANZEN';

  @override
  String get financeRoleTagPlanner => 'PLANUNG';

  @override
  String get financeRoleTagGuide => 'BEGLEITUNG';

  @override
  String get financeRoleTagCommentator => 'ANALYSE';

  @override
  String get financeAddTransactionTemplateChip =>
      'Buchung / Vorlage hinzufügen';

  @override
  String get financeHubSheetTitle => 'Finanzen · Buchung / Vorlage hinzufügen';

  @override
  String get financeHubSheetSubtitle =>
      'Schnelle Buchung, fertige Finanzvorlage oder Verwaltung.';

  @override
  String get financeSectionQuickTransaction => 'SCHNELLE BUCHUNG';

  @override
  String get financeHubQuickEntryTitle => 'Buchung schnell erfassen';

  @override
  String get financeHubQuickEntrySub =>
      'Einnahme, Ausgabe, Umbuchung · in einem Formular';

  @override
  String get financeSectionFinanceTemplates => 'FINANZVORLAGEN';

  @override
  String get financeHubBudgetSystemsTitle => 'Budgetsysteme';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, nullbasiert, Umschläge · 4 Systeme';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Anlagestrategien';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fonds, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Schuldentilgungspläne';

  @override
  String get financeHubDebtPlansSub => 'Schneeball, Lawine, Umschuldung';

  @override
  String get financeSectionManagement => 'VERWALTUNG';

  @override
  String get financeHubPortfolioMgmtTitle => 'Portfolioverwaltung';

  @override
  String get financeHubPortfolioMgmtSub => 'Vermögensaufteilung';

  @override
  String get financeHubBudgetSub => 'Kategorielimits';

  @override
  String get financeHubGoalsSub => 'Notgroschen, Eigenheim, Urlaub';

  @override
  String get financeHubSubscriptionsSub => 'Aktive und ungenutzte ansehen';

  @override
  String get financeHubNewsSub => 'Markt und Portfolio';

  @override
  String get financeHubRulesTitle => 'Automatische Kategorieregeln';

  @override
  String get financeHubRulesSub => 'Händler → Kategorie';

  @override
  String get financeHeroNetWorthLabel => 'NETTOVERMÖGEN';

  @override
  String get financeEntryAddIncomeTitle => 'Einnahme hinzufügen';

  @override
  String get financeEntryAddExpenseTitle => 'Ausgabe hinzufügen';

  @override
  String get financeEntryAddSavingsTitle => 'Sparbetrag hinzufügen';

  @override
  String get financeEntryDefaultTitle => 'Finanzen';

  @override
  String get financeEntryNounIncome => 'Einnahme';

  @override
  String get financeEntryNounExpense => 'Ausgabe';

  @override
  String get financeEntryNounSavings => 'Sparbetrag';

  @override
  String get financeEntryNounRecord => 'Eintrag';

  @override
  String get financeEntryTodaysTotal => 'Heutige Summe';

  @override
  String get financeEntryAmountLabel => 'BETRAG';

  @override
  String get financeEntryCategoryLabel => 'KATEGORIE';

  @override
  String get financeEntryTargetInvestmentLabel => 'ANLAGEZIEL';

  @override
  String get financeEntryNoteHint => 'Notiz (optional)';

  @override
  String financeEntrySaveButton(Object noun) {
    return '$noun speichern';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'HEUTIGE EINTRÄGE: $noun';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Gib einen gültigen Betrag ein';

  @override
  String get financeQuickSaveButton => 'Buchung speichern';

  @override
  String get financeQuickSegmentExpense => 'Ausgabe';

  @override
  String get financeQuickSegmentIncome => 'Einnahme';

  @override
  String get financeQuickSegmentTransfer => 'Umbuchung';

  @override
  String get financeQuickFieldDescription => 'Beschreibung';

  @override
  String get financeQuickFieldDate => 'Datum';

  @override
  String get financeQuickFieldAccount => 'Konto';

  @override
  String get financeQuickFieldTag => 'Schlagwort';

  @override
  String get financeQuickAddTagPlaceholder => '+ Schlagwort hinzufügen';

  @override
  String get financeQuickCategoryLabel => 'KATEGORIE';

  @override
  String get financeCategoryGroceries => 'Lebensmittel';

  @override
  String get financeCategoryFood => 'Essen';

  @override
  String get financeCategoryTransport => 'Verkehr';

  @override
  String get financeCategoryBills => 'Rechnungen';

  @override
  String get financeCategoryHealth => 'Gesundheit';

  @override
  String get financeCategoryEntertainment => 'Unterhaltung';

  @override
  String get financeCategoryEducation => 'Bildung';

  @override
  String get financeCategoryOther => 'Sonstiges';

  @override
  String get financeQuickAiCategorized =>
      'Ich habe die Kategorie „Lebensmittel“ zugewiesen.';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Ort + Betrag + Zeit → passte zum Migros-Lebensmittelmuster. Ändere die Kategorie unten, falls sie falsch ist.';

  @override
  String get financeBudgetSectionCategories => 'KATEGORIEN';

  @override
  String get financeBudgetSectionFixedExpenses =>
      'FESTE AUSGABEN (automatisch)';

  @override
  String get financeRulesBackLabel => 'Finanzen';

  @override
  String get financeRulesNewRuleLink => '+ Neue Regel';

  @override
  String get financeRulesHeroTitle => 'Automatische\nKategorieregeln.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'AUTOMATISCHE KATEGORIEREGELN · $count AKTIV';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '„Bei einer neuen Buchung werden diese Regeln der Reihe nach geprüft; die erste passende Kategorie wird zugewiesen.“';

  @override
  String get financeRulesStatActive => 'aktive Regeln';

  @override
  String get financeRulesStatTotal => 'Regeln insgesamt';

  @override
  String get financeRulesStatAccuracy => 'Trefferquote';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Regel „$name“ gelöscht';
  }

  @override
  String get financeRulesFooterNote =>
      'Regeln werden der Reihe nach geprüft — der erste Treffer gilt. Neue Buchungen werden automatisch kategorisiert; du kannst die Kategorie jederzeit manuell ändern.';

  @override
  String get financeRulesDismissDelete => 'Löschen';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'Priorität $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '„Noch keine Regeln. Füge eine hinzu, damit künftige Buchungen automatisch kategorisiert werden.“';

  @override
  String get financeRulesCreateFirstButton => '+ Erste Regel erstellen';

  @override
  String get financeRulesEditorTitle => 'Neue Regel.';

  @override
  String get financeRulesEditorSubtitle =>
      '„Formuliere eine Bedingung und wähle die Zielkategorie. Ich teste sie bei der ersten Buchung.“';

  @override
  String get financeRulesEditorIfLabel => 'WENN';

  @override
  String get financeRulesFieldDescription => 'Beschreibung';

  @override
  String get financeRulesFieldAmount => 'Betrag';

  @override
  String get financeRulesFieldAccount => 'Konto';

  @override
  String get financeRulesContainsLabel => 'ENTHÄLT';

  @override
  String get financeRulesValueHint => 'starbucks, Café';

  @override
  String get financeRulesAssignCategoryLabel => 'KATEGORIE ZUWEISEN';

  @override
  String get financeRulesCategoryHint => 'Cafés';

  @override
  String get financeRulesApplyNote =>
      '„Ab jetzt werden neue Buchungen, die zu dieser Regel passen, automatisch kategorisiert. Bestehende Buchungen behalten ihre bisherige Kategorie.“';

  @override
  String get financeRulesCancelButton => 'Abbrechen';

  @override
  String get financeRulesSaveButton => 'Regel speichern';

  @override
  String get financeGoalsSectionActive => 'AKTIVE ZIELE';

  @override
  String get financeGoalsSectionCompleted => 'ABGESCHLOSSEN';

  @override
  String get financeGoalsHeaderLabel => 'GESAMTFORTSCHRITT DER ZIELE';

  @override
  String get financeNewsSectionMarketSummary => 'MARKTÜBERBLICK';

  @override
  String get financeNewsHeroTitle => 'Heutige Schlagzeilen.';

  @override
  String get financeNewsEmptyState => 'Keine Nachrichten.';

  @override
  String get financeNewsSentimentPositive => 'Steigend';

  @override
  String get financeNewsSentimentNegative => 'Fallend';

  @override
  String get financeNewsSentimentNeutral => 'Neutral';

  @override
  String get financePortfolioSectionAllocation => 'AUFTEILUNG';

  @override
  String get financePortfolioSectionHoldings => 'BESTÄNDE';

  @override
  String get financePortfolioSectionMonthlySummary => 'MONATSÜBERSICHT';

  @override
  String get financePortfolioNetWorthLabel => 'NETTOVERMÖGEN';

  @override
  String get financePortfolioLast30Days => 'letzte 30 Tage';

  @override
  String get financeSubsBackLabel => 'Finanzen';

  @override
  String get financeSubsAddButton => '+ Abonnement hinzufügen';

  @override
  String get financeSubsCancelBothLink => 'Beide kündigen →';

  @override
  String get financeSubsFooterNote =>
      'Nutzungsdaten werden aus deinen gespeicherten Kontoauszügen und der Häufigkeit berechnet, mit der du die App öffnest.';

  @override
  String get financeSubsUnusedBadge => 'Ungenutzt';

  @override
  String get healthTopBarLabel => 'Bereiche · Gesundheit';

  @override
  String get healthPillToday => 'Heute';

  @override
  String get healthPillTraining => 'Training';

  @override
  String get healthPillNutrition => 'Ernährung';

  @override
  String get healthPillSleep => 'Schlaf';

  @override
  String get healthPillStress => 'Stress';

  @override
  String get healthPillMedication => 'Medikamente';

  @override
  String get healthPillMeasurement => 'Messung';

  @override
  String get healthPillBloodwork => 'Blutwerte';

  @override
  String get healthAddRoutineLog => 'Routine / Eintrag hinzufügen';

  @override
  String get healthStressNowLevel => 'AKTUELLES STRESSNIVEAU';

  @override
  String get healthStressCalm => 'Ruhig';

  @override
  String get healthStressVeryHigh => 'Sehr hoch';

  @override
  String get healthStressSaveNow => 'Jetzt erfassen';

  @override
  String get healthLast24Hours => 'LETZTE 24 STUNDEN';

  @override
  String get healthStressLevelLabel => 'Stressniveau';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Stress $level/10 gespeichert';
  }

  @override
  String get healthNewMeasurement => 'NEUE MESSUNG';

  @override
  String get healthMeasurementType => 'Messart';

  @override
  String get healthMeasureWeight => 'Gewicht (kg)';

  @override
  String get healthMeasureBodyFat => 'Körperfett (%)';

  @override
  String get healthMeasureWaist => 'Taille (cm)';

  @override
  String get healthMeasureHip => 'Hüfte (cm)';

  @override
  String get healthMeasureChest => 'Brust (cm)';

  @override
  String get healthMeasureArm => 'Arm (cm)';

  @override
  String get healthValueLabel => 'Wert';

  @override
  String get healthValueHintExample => 'z. B. 75,5';

  @override
  String get healthSaveButton => 'Speichern';

  @override
  String get healthRecentMeasurements => 'LETZTE MESSUNGEN';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value gespeichert';
  }

  @override
  String get healthHubSheetTitle => 'Gesundheit · Routine / Eintrag hinzufügen';

  @override
  String get healthHubSheetSubtitle =>
      'Wähle einen schnellen Eintrag, eine fertige Vorlage oder die Verwaltung.';

  @override
  String get healthQuickLog => 'SCHNELL ERFASSEN';

  @override
  String get healthAddActivity => 'Aktivität hinzufügen';

  @override
  String get healthAddActivitySub =>
      'Training, Mahlzeit, Messung — in einem Formular';

  @override
  String get healthReadyTemplates => 'FERTIGE VORLAGEN';

  @override
  String get healthWorkoutPrograms => 'Trainingsprogramme';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 Programme';

  @override
  String get healthNutritionPlans => 'Ernährungspläne';

  @override
  String get healthNutritionPlansSub =>
      'Mediterran, Keto, IF, Diät/Aufbau · 9 Pläne';

  @override
  String get healthHubMedsTitle => 'Medikamente';

  @override
  String get healthHubMedsSub => 'Erfasse, was du wann einnimmst';

  @override
  String get healthHubStretchTitle => 'Dehnprogramm';

  @override
  String get healthHubStretchSub =>
      'Beweglichkeitsroutine, Schritt für Schritt';

  @override
  String get healthSupplementStacks => 'Supplement-Kombinationen';

  @override
  String get healthSupplementStacksSub =>
      'Morgens, abends, vor dem Training · 8 Kombinationen';

  @override
  String get healthManagement => 'VERWALTUNG';

  @override
  String get healthTrainingManagementMenu => 'Trainingsverwaltung';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, Satz, Fortschritt';

  @override
  String get healthNutritionManagementMenu => 'Ernährungsverwaltung';

  @override
  String get healthNutritionManagementMenuSub =>
      'Makronährstoffziel, Mahlzeitenvorlage';

  @override
  String get healthMedsSupplementMenu => 'Medikamente und Nahrungsergänzung';

  @override
  String get healthMedsSupplementMenuSub => 'Aktueller Einnahmeplan';

  @override
  String get healthRoutinesMenu => 'Routinen';

  @override
  String get healthRoutinesMenuSub => 'Morgen-/Abendprotokoll';

  @override
  String get healthTimelineMenu => 'Gesundheitsverlauf';

  @override
  String get healthTimelineMenuSub => 'Ereignisse, Meilensteine';

  @override
  String get healthRecoveryMenu => 'Erholungsanalyse';

  @override
  String get healthRecoveryMenuSub => 'HRV, Schlaf, Stressbelastung';

  @override
  String get healthStressAnalyticsMenu => 'Stressauswertung';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, Häufigkeit';

  @override
  String get healthIntegrationsMenu => 'Gesundheitsintegrationen';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Korrelationen, Leistung und Hinweise auf Defizite';

  @override
  String get healthBiologyMenu => 'Biologie und Vitalwerte';

  @override
  String get healthBiologyMenuSub =>
      'Vitalwerttrends, Blut- und Nährstoffprofile';

  @override
  String get healthBodyMenu => 'Körpermaße';

  @override
  String get healthBodyMenuSub => 'Taille, Hüfte, Brust und Arm';

  @override
  String get healthBloodworkMenu => 'Blutwerte';

  @override
  String get healthBloodworkMenuSub => 'Marker, Referenzbereiche und Trends';

  @override
  String get healthWellnessScoreMenu => 'Wohlbefindenswert';

  @override
  String get healthWellnessScoreMenuSub =>
      'Tägliche Bereitschaft und Aufschlüsselung nach Bereichen';

  @override
  String get healthReadinessLabel => 'BEREITSCHAFT';

  @override
  String get healthStringsHealthTitle => 'Gesundheit';

  @override
  String get healthStringsHealthReadiness => 'Bereitschaft · heute';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'Verlässlichkeit $pct %';
  }

  @override
  String get healthStringsHealthNoScore =>
      'Noch kein Wert. Er wird berechnet, sobald sich Daten ansammeln.';

  @override
  String get healthStringsAreaTraining => 'Training';

  @override
  String get healthStringsAreaTrainingSub =>
      'Einheiten und Körperzusammensetzung';

  @override
  String get healthStringsAreaNutrition => 'Ernährung';

  @override
  String get healthStringsAreaNutritionSub => 'Mahlzeiten und Makros';

  @override
  String get healthStringsAreaHydration => 'Flüssigkeit';

  @override
  String get healthStringsAreaHydrationSub => 'Heutiges Wasser und Ziel';

  @override
  String get healthStringsAreaSleep => 'Schlaf';

  @override
  String get healthStringsAreaSleepSub => 'Dauer und Regelmäßigkeit';

  @override
  String get healthStringsAreaMeds => 'Medikamente';

  @override
  String get healthStringsAreaMedsSub => 'Heutiger Plan';

  @override
  String get healthStringsAreaBiology => 'Biologie und Vitalwerte';

  @override
  String get healthStringsAreaBiologySub =>
      'Herzfrequenz, Blutdruck, Sauerstoff';

  @override
  String get healthStringsAreaBloodwork => 'Blutwerte';

  @override
  String get healthStringsAreaBloodworkSub => 'Marker und Panels';

  @override
  String get healthStringsAreaBody => 'Körpermaße';

  @override
  String get healthStringsAreaBodySub => 'Gewicht, Fett, Umfänge';

  @override
  String get healthStringsAreaStress => 'Stress und Geist';

  @override
  String get healthStringsAreaStressSub => 'Stresslevel und Atmung';

  @override
  String get healthStringsAreaChronic => 'Chronische Erkrankungen';

  @override
  String get healthStringsAreaChronicSub =>
      'Medikamente, Messungen und Laborwerte an einem Ort';

  @override
  String get healthStringsAreaTimeline => 'Zeitverlauf';

  @override
  String get healthStringsAreaTimelineSub =>
      'Verlauf der Gesundheitsereignisse';

  @override
  String get healthStringsAreaHealthAnalytics => 'Gesundheitsanalyse';

  @override
  String get healthStringsAreaHealthAnalyticsSub =>
      'Trends und detaillierte Analyse';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einheiten',
      one: '$n Einheit',
    );
    return '$_temp0';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n aktiv';
  }

  @override
  String get healthStringsLoading => 'Wird geladen';

  @override
  String get healthStringsLoadError => 'Daten konnten nicht geladen werden.';

  @override
  String get healthStringsSeeAll => 'Alle Messungen';

  @override
  String get healthStringsBloodworkLink => 'Blutwerte';

  @override
  String get healthMetricMovement => 'Bewegung';

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGIE UND VITALWERTE';

  @override
  String get healthVitalTrendsTitle => 'Vitalwerttrends und Profil.';

  @override
  String get healthVitalTrendsHeader => 'VITALWERTTRENDS';

  @override
  String get healthBloodPanelHeader => 'BLUTPROFIL';

  @override
  String get healthLastBloodPanel => 'Letztes Blutprofil';

  @override
  String get healthNutrientPanelHeader => 'NÄHRSTOFFPROFIL';

  @override
  String get healthRecordsHeader => 'GESUNDHEITSAUFZEICHNUNGEN';

  @override
  String get healthAllergies => 'Allergien';

  @override
  String get healthNotRecorded => 'Nicht erfasst';

  @override
  String get healthVitalHeartRate => 'Herzfrequenz';

  @override
  String get healthVitalBloodOxygen => 'Blutsauerstoff';

  @override
  String get healthVitalBodyTemp => 'Körpertemperatur';

  @override
  String get healthVitalBloodGlucose => 'Blutzucker';

  @override
  String get healthBodyTopBarLabel => 'Gesundheit · Körper';

  @override
  String get healthBodyTrackingTitle => 'Körperentwicklung.';

  @override
  String get healthWeightTrend90d => 'GEWICHTSTREND · 90 TAGE';

  @override
  String get healthLast5Measurements => 'LETZTE 5 MESSUNGEN';

  @override
  String get healthNewMeasurementButton => '+ Neue Messung';

  @override
  String get healthFromSmartScale => 'Von intelligenter Waage abrufen';

  @override
  String get healthNutritionTopBarLabel => 'Gesundheit · Ernährung';

  @override
  String get healthDailyNutritionHeader => 'TÄGLICHE ERNÄHRUNG';

  @override
  String get healthTodaysBalanceTitle => 'Heutige Bilanz.';

  @override
  String get healthMealTimelineHeader => 'MAHLZEITENVERLAUF';

  @override
  String get healthLowProteinWarning =>
      'Geringe Eiweißaufnahme — du könntest einen Proteinshake erwägen.';

  @override
  String get healthMacroCalories => 'Kalorien';

  @override
  String get healthMacroProtein => 'Eiweiß';

  @override
  String get healthMacroCarbs => 'Kohlenhydrate';

  @override
  String get healthMacroFat => 'Fett';

  @override
  String get healthTrainingTopBarLabel => 'Gesundheit · Training';

  @override
  String get healthFitnessBodyHeader => 'FITNESS UND KÖRPER';

  @override
  String get healthTrainingFormTitle => 'Training und Fitness.';

  @override
  String get healthWeeklyProgressHeader => 'WOCHENFORTSCHRITT';

  @override
  String get healthSparklineSoon => 'Trendlinie (bald)';

  @override
  String get healthTrainingProgramHeader => 'TRAININGSPROGRAMM';

  @override
  String get healthNoPlan => 'Kein Plan';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes aktive Minuten',
      one: '$minutes aktive Minute',
    );
    return '$_temp0';
  }

  @override
  String get healthBodyCompositionHeader => 'KÖRPERZUSAMMENSETZUNG';

  @override
  String get healthNoDataYet => 'Noch keine Daten.';

  @override
  String get healthStatWeight => 'Gewicht';

  @override
  String get healthStatFat => 'Fett';

  @override
  String get healthStatMuscle => 'Muskeln';

  @override
  String get healthWellnessTopBarLabel => 'Gesundheit · Wohlbefindenswert';

  @override
  String get healthWellnessScoreTitle => 'Wohlbefindenswert';

  @override
  String get healthDailyReadinessSubtitle => 'Tägliche Bereitschaft';

  @override
  String get healthTotalWellness => 'Gesamtes Wohlbefinden';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Geringe Sicherheit ($percent %). Einige Daten fehlen (Schlaf, HRV oder Aktivität).';
  }

  @override
  String get healthDomainDistribution => 'AUFSCHLÜSSELUNG NACH BEREICHEN';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'Letzte 7 Tage · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'SICHERHEIT $percent %';
  }

  @override
  String get healthScoreLoadError =>
      'Der Wert kann gerade nicht berechnet werden.';

  @override
  String get healthDimFitness => 'Fitness';

  @override
  String get healthDimStrength => 'Kraft';

  @override
  String get healthDimSleep => 'Schlaf';

  @override
  String get healthDimNutrition => 'Ernährung';

  @override
  String get healthDimStress => 'Stress';

  @override
  String get healthDimCardio => 'Kardiometabolik';

  @override
  String get healthHowTitle => 'SO WIRD DIESER WERT BERECHNET';

  @override
  String get healthHowShrinkage =>
      'Jeder Bereich erhält einen Sicherheitsgrad anhand der Menge erfasster Daten. Bereiche mit geringer Sicherheit werden zum neutralen Wert 70 hin verschoben und geringer gewichtet — wenige Daten können keinen starken Wert vortäuschen.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Gewichtung $weight % · Sicherheit $confidence %';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: nicht enthalten — noch nicht genug Daten';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Anpassung an die Gesamtbelastung: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Anpassung an das Erholungsgleichgewicht: $delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Bereichen',
      one: '$total Bereich',
    );
    return '$active von $_temp0 haben genug Daten · durchschnittliche Sicherheit $percent %';
  }

  @override
  String get healthFactors => 'Faktoren';

  @override
  String get healthSuggestion => 'Vorschlag';

  @override
  String get healthMedicalDisclaimer =>
      'Nur zur Information; keine medizinische Beratung.';

  @override
  String get healthMedTopBarLabel => 'Gesundheit · Medikamente';

  @override
  String get healthMedSupplementHeader => 'MEDIKAMENTE UND NAHRUNGSERGÄNZUNG';

  @override
  String get healthTodaysScheduleTitle => 'Heutiger Plan.';

  @override
  String get healthTodaysScheduleHeader => 'HEUTIGER PLAN';

  @override
  String get healthNoMedsToday => 'Für heute sind keine Medikamente geplant.';

  @override
  String get healthInteractionWarning => 'Wechselwirkungswarnung';

  @override
  String get healthInteractionWarningBody =>
      'Magnesium und Antibiotika können sich bei Einnahme innerhalb von 2 Stunden gegenseitig beeinflussen.';

  @override
  String get healthSupplementStackHeader => 'SUPPLEMENT-KOMBINATION';

  @override
  String get healthVitalsTopBarLabel => 'Gesundheit · Vitalwerte';

  @override
  String get healthVitalSignalsTitle => 'Vitalsignale.';

  @override
  String get healthBloodworkTopBarLabel => 'Gesundheit · Biologie · Blutwerte';

  @override
  String get healthAllMarkersTitle => 'Alle Marker.';

  @override
  String get healthAddPanelButton => '+ Profil hinzufügen';

  @override
  String get healthDownloadPdf => 'Als PDF herunterladen';

  @override
  String get healthShareWithDoctor => 'Mit ärztlicher Fachperson teilen';

  @override
  String get healthBloodworkFooterHelp =>
      'Ziehe Befund-PDFs hierher oder mache ein Foto — die KI liest die Marker automatisch aus. Referenzbereiche werden je Labor vereinheitlicht.';

  @override
  String get healthMarkerLabel => 'Marker';

  @override
  String get healthNoteOptionalHint => 'Notiz (optional)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker gespeichert';
  }

  @override
  String get healthMarkerSearchHint => 'Marker suchen…';

  @override
  String get healthMarkerNotFound => 'Marker nicht gefunden';

  @override
  String get healthEnterNewValue => 'Neuen Wert eingeben';

  @override
  String get healthReferenceRange => 'Referenzbereich';

  @override
  String get bloodTrendTitle => 'Trend';

  @override
  String get bloodTrendSingle =>
      'Für einen Trend brauchst du mindestens zwei Tests — nach deinem nächsten Test erscheint hier deine Kurve.';

  @override
  String get bloodTrendLatest => 'Aktuell';

  @override
  String get bloodTrendPrevious => 'Vorher';

  @override
  String get bloodTrendRising => 'Steigend';

  @override
  String get bloodTrendFalling => 'Fallend';

  @override
  String get bloodTrendStable => 'Stabil';

  @override
  String get bloodConsultPersistent =>
      'Dieser Wert lag bei deinen letzten beiden Tests außerhalb des Referenzbereichs. Du könntest ihn mit einer medizinischen Fachperson besprechen.';

  @override
  String get bloodConsultSevere =>
      'Dieser Wert liegt deutlich außerhalb des Referenzbereichs. Du könntest ihn mit einer medizinischen Fachperson besprechen.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS stellt keine Diagnosen; dies ist nur eine Zusammenfassung deiner eigenen Daten. Besprich Entscheidungen mit deiner Ärztin oder deinem Arzt.';

  @override
  String get healthTrainingManagementTitle => 'Trainingsverwaltung';

  @override
  String get healthAddProgram => 'Programm hinzufügen';

  @override
  String get healthMedsManagementTitle => 'Medikamente und Nahrungsergänzung';

  @override
  String get healthNutritionLabTitle => 'Ernährungslabor';

  @override
  String get healthRoutinesManagementTitle =>
      'Tägliche und wöchentliche Routinen';

  @override
  String get healthPss10ScreenTitle => 'PSS-10-Fragebogen';

  @override
  String get healthTimelineScreenTitle => 'Gesundheitsverlauf';

  @override
  String get healthConnectScreenTitle => 'Gesundheitsintegrationen';

  @override
  String get healthAnalyticsScreenTitle => 'Gesundheitsauswertung';

  @override
  String homeTopBarAreas(Object date) {
    return '5 Bereiche · $date';
  }

  @override
  String get homeDomainHealth => 'Gesundheit';

  @override
  String get homeDomainFinance => 'Finanzen';

  @override
  String get homeDomainEducation => 'Bildung';

  @override
  String get homeDomainLife => 'Leben';

  @override
  String get homeDomainVehicle => 'Fahrzeug';

  @override
  String homeVehicleWithName(Object name) {
    return 'Fahrzeug · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'kein Fahrzeug hinzugefügt';

  @override
  String homeVehicleService(Object date) {
    return 'Wartung $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '$hours h Schlaf';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'Serie: $_temp0';
  }

  @override
  String get healthStringsTrainingSessions => 'Letzte Einheiten';

  @override
  String get healthStringsTrainingEmpty => 'Noch kein Training.';

  @override
  String get healthStringsBodyComposition => 'Körperzusammensetzung';

  @override
  String get healthStringsBodyEmpty => 'Noch keine Körperdaten.';

  @override
  String get healthStringsNutritionToday => 'Heutige Bilanz';

  @override
  String get healthStringsNutritionEmpty => 'Heute keine Mahlzeiten.';

  @override
  String get healthStringsMeals => 'Mahlzeiten';

  @override
  String get healthStringsCalories => 'Kalorien';

  @override
  String get healthStringsProtein => 'Eiweiß';

  @override
  String get healthStringsCarbs => 'Kohlenhydrate';

  @override
  String get healthStringsFat => 'Fett';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'Ziel $target kcal';
  }

  @override
  String get healthStringsVitals => 'Vitalwerte';

  @override
  String get healthStringsVitalsEmpty => 'Noch keine Vitalwerte.';

  @override
  String get healthStringsMedsToday => 'Heutiger Plan';

  @override
  String get healthStringsMedsEmpty => 'Heute keine Medikamente.';

  @override
  String get healthStringsTaken => 'Eingenommen';

  @override
  String get healthStringsPending => 'Ausstehend';

  @override
  String get healthStringsSupplementStack => 'Supplement-Kombination';

  @override
  String get healthStringsChronicTitle => 'Chronische Erkrankungen';

  @override
  String get healthStringsChronicIntro =>
      'Deine regelmäßige Medikamenten-, Mess- und Laborverfolgung auf einem Bildschirm.';

  @override
  String get healthStringsBodyTitle => 'Körpermaße';

  @override
  String get healthStringsBodyRecords => 'Einträge';

  @override
  String get healthStringsBodyNone => 'Noch keine Messungen.';

  @override
  String get healthStringsScoreTitle => 'Gesundheitswert';

  @override
  String get healthStringsComponents => 'Bestandteile';

  @override
  String get healthStringsHowTitle => 'So wird der Wert berechnet';

  @override
  String get healthStringsLowConfidence =>
      'Die Verlässlichkeit ist niedrig; der Wert beruht auf unvollständigen Daten.';

  @override
  String get healthStringsPssBody =>
      'Du beantwortest den PSS-10 im Chat: Ich stelle dir die 10 Fragen nacheinander und lege dir am Ende die Summe zur Bestätigung vor. Zum Starten schreibst du „Lass uns PSS-10 machen“ in den Chat. Das ist keine Diagnose und keine medizinische Auswertung.';

  @override
  String get healthStringsPssSafety =>
      'Wenn du dich überfordert oder nicht sicher fühlst, schreib im Chat, dann zeigen wir dir Hilfsangebote. Im Notfall wähle die Notrufnummer deines Landes.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return 'Heute $minutes Min.';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Aufgaben',
      one: '$total Aufgabe',
    );
    return '$completed/$_temp0';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Werteausrichtung $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gewohnheiten',
      one: '1 Gewohnheit',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => 'Bereiche · Leben';

  @override
  String get lifeTopBarHabits => 'Leben · Gewohnheiten';

  @override
  String get lifeTopBarQuarterlyPlan => 'Leben · Quartalsplan';

  @override
  String get lifeTopBarGoals => 'Leben · Ziele';

  @override
  String get lifeTopBarCharacter => 'Leben · Charakter';

  @override
  String get lifeTopBarMeditation => 'Leben · Meditation';

  @override
  String get lifeTopBarBreathing => 'Leben · Atmung';

  @override
  String get lifeTopBarVision => 'Leben · Vision';

  @override
  String get lifeTopBarLifestyle => 'Leben · Lebensstil';

  @override
  String get lifeTopBarFreedom => 'Leben · Freiheitssimulator';

  @override
  String get lifeTopBarGratitude => 'Leben · Dankbarkeit';

  @override
  String get lifeCenterScreenTitle => 'Lebenszentrum';

  @override
  String get lifePillToday => 'Heute';

  @override
  String get lifePillGoals => 'Ziele';

  @override
  String get lifePillAlignment => 'Werteausrichtung';

  @override
  String get lifePillCharacter => 'Charakter';

  @override
  String get lifePillVision => 'Vision';

  @override
  String get lifeRoleTagPsychologist => 'PSYCHOLOGE';

  @override
  String get lifeAddLife => 'Zum Leben hinzufügen';

  @override
  String get lifeHeroAlignmentThisMonth => 'WERTEAUSRICHTUNG DIESEN MONAT';

  @override
  String get lifeTodayAlignmentQuestion =>
      'WIE SEHR HAST DU HEUTE NACH DEINEN WERTEN GELEBT?';

  @override
  String get lifeTodayHabits => 'HEUTIGE GEWOHNHEITEN';

  @override
  String get lifeTodayJournal => 'HEUTIGES TAGEBUCH';

  @override
  String get lifeHabitsLoading => 'Gewohnheiten werden geladen…';

  @override
  String get lifeNoHabitsYet => 'Noch keine Gewohnheiten.';

  @override
  String get lifeAddHabit => 'Gewohnheit hinzufügen';

  @override
  String get lifeGoalsLoading => 'Ziele werden geladen…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Kein aktiver Quartalsplan.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Quartalsplan erstellen';

  @override
  String get lifeGoalTotal => 'GESAMT';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount Ziele · Durchschnitt $average · Woche $week/12',
      one: '1 Ziel · Durchschnitt $average · Woche $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Dieses Quartal';

  @override
  String get lifeMonthlyAlignmentTrend =>
      'MONATLICHER TREND DER WERTEAUSRICHTUNG';

  @override
  String get lifeTrendThisWeek => 'Diese Woche';

  @override
  String get lifeTrendAverage => 'Durchschnitt';

  @override
  String get lifeTrendLastWeek => 'Letzte Woche';

  @override
  String get lifeTrendTwoWeeksAgo => 'Vor 2 Wochen';

  @override
  String get lifeTrendThreeWeeksAgo => 'Vor 3 Wochen';

  @override
  String get lifeTrendMonthly => 'Monatlich';

  @override
  String get lifeTrendRising => 'steigend';

  @override
  String get lifeTrendFalling => 'fallend';

  @override
  String get lifeTrendNotEnoughData => 'Noch nicht genug Daten';

  @override
  String get lifeCharacterEmptyMessage =>
      'Deine Charaktereigenschaften erscheinen hier, sobald genügend Tagebuch- und Gewohnheitsdaten vorliegen.';

  @override
  String get lifeOpenCharacterFarm => 'Charakterfarm öffnen';

  @override
  String get lifeVisionEmptyMessage =>
      'Du hast deine 10-Jahres-Vision noch nicht aufgeschrieben. Beschreibe hier die Zukunft, die du dir für jeden Lebensbereich wünschst.';

  @override
  String get lifeOpenVisionNotebook => 'Visionsnotizbuch öffnen';

  @override
  String get lifeJournalHint => 'Was beschäftigt dich heute?';

  @override
  String get lifeSaveArrow => 'Speichern →';

  @override
  String get lifeJournalDefaultTitle => 'Tagebuch';

  @override
  String get lifeJournalSaved => 'Tagebuch gespeichert';

  @override
  String get lifeHubTitle => 'Leben · Hinzufügen';

  @override
  String get lifeHubSubtitle =>
      'Ziele, Vorlagen, Werkzeuge — alles in einem Menü.';

  @override
  String get lifeHubSectionGoalMgmt => 'ZIELE UND VERWALTUNG';

  @override
  String get lifeHubNewGoal => 'Neues Ziel';

  @override
  String get lifeHubNewGoalSub => 'Ein SMART-Ziel erstellen';

  @override
  String get lifeHubQuarterlyPlan => 'Quartalsplan';

  @override
  String get lifeHubQuarterlyPlanSub => '12 Wochen · Vision → Aufgabe';

  @override
  String get lifeHubHabits => 'Gewohnheiten';

  @override
  String get lifeHubHabitsSub => 'Erfassung und Fortschritt';

  @override
  String get lifeHubLifeCenter => 'Lebenszentrum';

  @override
  String get lifeHubLifeCenterSub =>
      'Erfasse, was heute wichtig war — es fließt in deinen Wert zur Werteausrichtung ein';

  @override
  String get todayQuickChipLifeCenter => '+ Lebenszentrum';

  @override
  String get lifeHubLifestyle => 'Lebensstil';

  @override
  String get lifeHubLifestyleSub =>
      'Filme, Serien, Bücher und Spiele aus deinem Tagebuch';

  @override
  String get lifeHubTemplates => 'Vorlagenübersicht';

  @override
  String get lifeHubTemplatesSub => 'Fertige Programme für alle Bereiche';

  @override
  String get lifeHubSectionTemplates => 'LEBENSVORLAGEN';

  @override
  String get lifeHubHabitFrameworks => 'Gewohnheitsmodelle';

  @override
  String get lifeHubMeditationPrograms => 'Meditationsprogramme';

  @override
  String get lifeHubBreathingExercises => 'Atemübungen';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Dankbarkeit und Tagebuch';

  @override
  String get lifeHubGoalFrameworks => 'Zielmodelle';

  @override
  String get lifeHubSectionTools => 'WERKZEUGE FÜRS LEBEN';

  @override
  String get lifeHubProjects => 'Projekte';

  @override
  String get lifeHubProjectsSub => 'Aktive Quartalsprojekte';

  @override
  String get lifeHubCharacterFarm => 'Charakterfarm';

  @override
  String get lifeHubCharacterFarmSub =>
      '6 Eigenschaften · langfristige Gewohnheiten';

  @override
  String get lifeHubVisionNotebook => 'Visionsnotizbuch';

  @override
  String get lifeHubVisionNotebookSub => 'Träume für 1/3/5/10 Jahre';

  @override
  String get lifeHubFreedomSimulator => 'Freiheitssimulator';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Passives Einkommen im Verhältnis zur Ausgabenreichweite';

  @override
  String get lifeHubLifeJournal => 'Lebenstagebuch';

  @override
  String get lifeHubLifeJournalSub => 'Momentanes Gefühl und Tagesreflexion';

  @override
  String get lifeHubBreathingSub => 'Übungsansicht';

  @override
  String get lifeHubGratitudeJournal => 'Dankbarkeitstagebuch';

  @override
  String get lifeHubGratitudeJournalSub => '3 Punkte · Abendritual';

  @override
  String get lifeHubMeditationProgramsSub => '6 Programme · 7–30 Tage';

  @override
  String get lifeHabitsTitle => 'Gewohnheiten';

  @override
  String get lifeHabitsEmptyTitle => 'Noch keine Gewohnheiten hinzugefügt';

  @override
  String get lifeHabitsEmptyHint => 'Tippe unten auf +, um anzufangen';

  @override
  String get lifeHabitsAllDone => 'Großartig! Alle Gewohnheiten erledigt!';

  @override
  String get lifeHabitsKeepGoing => 'Weiter so, du hast es fast geschafft!';

  @override
  String get lifeHabitChained => 'Verkettet';

  @override
  String get lifeNewHabit => 'Neue Gewohnheit';

  @override
  String get lifeHabitNameHint => 'Name der Gewohnheit...';

  @override
  String get lifeChooseIcon => 'Symbol wählen';

  @override
  String get lifeFrequency => 'Häufigkeit';

  @override
  String get lifeFreqDaily => 'Jeden Tag';

  @override
  String get lifeFreqWeekdays => 'Mo–Fr';

  @override
  String get lifeFreqWeekends => 'Am Wochenende';

  @override
  String get lifeFreqCustom => 'Benutzerdefiniert';

  @override
  String get lifeFreqFlexible => 'Flexibel';

  @override
  String get lifeWeeklyTargetLabel => 'Tage pro Woche';

  @override
  String get lifeWeeklyTargetHint =>
      'Ein ausgelassener Tag macht nichts kaputt — es zählt nur die Woche.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target diese Woche';
  }

  @override
  String get lifeAddHabitButton => 'Gewohnheit hinzufügen';

  @override
  String get lifeQpEmptyTitle => 'Kein aktiver Quartalsplan';

  @override
  String get lifeQpEmptyBody =>
      'Erstelle einen 12-Wochen-Plan und\nrichte deine Energie auf das Wesentliche.';

  @override
  String get lifeQpCreateButton => 'Quartalsplan erstellen';

  @override
  String get lifeQpNotStarted => 'Der Plan hat noch nicht begonnen';

  @override
  String get lifeQpCompleted => 'Plan abgeschlossen';

  @override
  String get lifeQpVision => 'Vision';

  @override
  String get lifeQpVisionPlaceholder =>
      'Tippe, um deine Quartalsvision aufzuschreiben...';

  @override
  String get lifeQpAddFirstGoal =>
      'Tippe auf +, um dein erstes Ziel hinzuzufügen (bis zu 4)';

  @override
  String get lifeQpTimelineTitle => '12-Wochen-Zeitplan';

  @override
  String get lifeQpVisionStatementTitle => 'Visionsbeschreibung';

  @override
  String get lifeQpVisionHint => 'Worum soll es in diesem Quartal gehen?';

  @override
  String get lifeSave => 'Speichern';

  @override
  String get lifeNewGoalTitle => 'Neues Ziel';

  @override
  String get lifeEditGoalTitle => 'Ziel bearbeiten';

  @override
  String get lifeGoalName => 'Zielname';

  @override
  String get lifeDescriptionOptional => 'Beschreibung (optional)';

  @override
  String get lifeModule => 'Modul';

  @override
  String get lifeTargetValue => 'Zielwert';

  @override
  String get lifeUnit => 'Einheit';

  @override
  String get lifeCurrentValue => 'Aktueller Wert';

  @override
  String get lifePriorityRange => 'Priorität (1–4)';

  @override
  String get lifeAdd => 'Hinzufügen';

  @override
  String get lifeUpdate => 'Aktualisieren';

  @override
  String get lifeModuleHealth => 'Gesundheit';

  @override
  String get lifeModuleEducation => 'Bildung';

  @override
  String get lifeModuleFinance => 'Finanzen';

  @override
  String get lifeModuleLife => 'Leben';

  @override
  String get lifeDeleteGoalTitle => 'Ziel löschen';

  @override
  String get lifeCancel => 'Abbrechen';

  @override
  String get lifeDelete => 'Löschen';

  @override
  String get lifeDeletePlanTitle => 'Plan löschen';

  @override
  String get lifeDeletePlanConfirm =>
      'Möchtest du diesen Quartalsplan wirklich löschen?';

  @override
  String get lifeCenterDailyAlignment => 'TÄGLICHE WERTEAUSRICHTUNG';

  @override
  String get lifeCenterScoreEducation => 'Bildung';

  @override
  String get lifeCenterScoreHealth => 'Gesundheit';

  @override
  String get lifeCenterScoreFinance => 'Finanzen';

  @override
  String get lifeCenterScoreLifeCenter => 'Lebenszentrum';

  @override
  String get lifeCenterScoreSleep => 'Schlaf';

  @override
  String get lifeCenterLongTermQuestion =>
      'WAS HAST DU HEUTE FÜR DEINE LANGFRISTIGEN ZIELE GETAN?';

  @override
  String get lifeCenterEntryHint =>
      'Z. B. 2 Stunden für die Prüfung gelernt, 3 Bewerbungen verschickt...';

  @override
  String get lifeCenterCategory => 'KATEGORIE';

  @override
  String get lifeCenterAddEntry => 'Eintrag hinzufügen';

  @override
  String get lifeCenterNoEntries =>
      'Noch keine Einträge. Denke über deine Fortschritte nach.';

  @override
  String get lifeCenterEmptyEntryWarning =>
      'Schreib etwas über deinen Fortschritt';

  @override
  String get lifeGoalCreateTitle => 'Ziel erstellen';

  @override
  String get lifeGoalCreateSubtitle => 'Definiere ein SMART-Ziel';

  @override
  String get lifeGoalInfoSection => 'Zieldetails';

  @override
  String get lifeGoalFieldTitle => 'Titel';

  @override
  String get lifeGoalTitleHint => 'Name deines Ziels';

  @override
  String get lifeGoalFieldDescription => 'Beschreibung';

  @override
  String get lifeGoalDescriptionHint => 'Beschreibe dein Ziel im Detail';

  @override
  String get lifeGoalCategory => 'Kategorie';

  @override
  String get lifeGoalCatHealth => 'Gesundheit';

  @override
  String get lifeGoalCatFinance => 'Finanzen';

  @override
  String get lifeGoalCatEducation => 'Bildung';

  @override
  String get lifeGoalCatCareer => 'Karriere';

  @override
  String get lifeGoalCatRelationships => 'Beziehungen';

  @override
  String get lifeGoalCatPersonalGrowth => 'Persönliche Entwicklung';

  @override
  String get lifeGoalTermType => 'Zeitraum';

  @override
  String get lifeGoalTermShort => 'Kurzfristig';

  @override
  String get lifeGoalTermShortRange => '1–3 Monate';

  @override
  String get lifeGoalTermMedium => 'Mittelfristig';

  @override
  String get lifeGoalTermMediumRange => '3–12 Monate';

  @override
  String get lifeGoalTermLong => 'Langfristig';

  @override
  String get lifeGoalTermLongRange => '1–5 Jahre';

  @override
  String get lifeGoalMeasurable => 'Messbares Ziel';

  @override
  String get lifeGoalTargetValue => 'Zielwert';

  @override
  String get lifeGoalUnit => 'Einheit';

  @override
  String get lifeGoalUnitHint => 'km, \$, Bücher...';

  @override
  String get lifeGoalDeadline => 'Frist';

  @override
  String get lifeGoalPickDate => 'Datum wählen...';

  @override
  String get lifeGoalMilestones => 'Meilensteine';

  @override
  String get lifeGoalAddMilestone => 'Meilenstein hinzufügen';

  @override
  String get lifeGoalPriority => 'Priorität';

  @override
  String get lifeGoalPriorityLow => 'Niedrig';

  @override
  String get lifeGoalPriorityMedium => 'Mittel';

  @override
  String get lifeGoalPriorityHigh => 'Hoch';

  @override
  String get lifeGoalPriorityCritical => 'Kritisch';

  @override
  String get lifeGoalCreateButton => 'Ziel erstellen';

  @override
  String get lifeGoalActiveGoals => 'Aktive Ziele';

  @override
  String get lifeMilestoneDialogTitle => 'Meilenstein';

  @override
  String get lifeMilestoneNameHint => 'Name des Teilziels';

  @override
  String get lifeMilestoneDateOptional => 'Datum wählen (optional)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Bitte gib einen Zieltitel ein';

  @override
  String get lifeGoalCreated => 'Ziel erstellt';

  @override
  String get lifeLifestyleHubTitle => 'Lebensstil-Zentrale';

  @override
  String get lifeLifestyleTabWatch => 'Ansehen';

  @override
  String get lifeLifestyleTabLibrary => 'Bibliothek';

  @override
  String get lifeLifestyleTabPlay => 'Spiele';

  @override
  String get lifeLifestyleAddComingSoon => 'Demnächst: Aktivität hinzufügen';

  @override
  String get lifeLifestyleEmptyWatch => 'Noch keine Filme oder Serien';

  @override
  String get lifeLifestyleEmptyRead => 'Noch keine Bücher';

  @override
  String get lifeLifestyleEmptyPlay => 'Noch keine Spiele oder Hobbys';

  @override
  String get lifeMeditationTitle => 'Meditationsprogramme';

  @override
  String get lifeMeditationSubtitle =>
      'Angeleitete Übungen für Anfänger und Fortgeschrittene';

  @override
  String get lifeMeditationSessions => 'EINHEITEN';

  @override
  String get lifeMeditationStart => 'PROGRAMM STARTEN';

  @override
  String get lifeBreathingTitle => 'Atemtimer.';

  @override
  String get lifeBreathingPhaseInhale => 'einatmen';

  @override
  String get lifeBreathingPhaseHold => 'anhalten';

  @override
  String get lifeBreathingPhaseExhale => 'ausatmen';

  @override
  String get lifeBreathingRhythm => 'RHYTHMUS';

  @override
  String get lifeBreathingPatternBox => 'Boxatmung';

  @override
  String get lifeBreathingPatternCalm => 'ruhig';

  @override
  String get lifeBreathingPatternBalance => 'ausgeglichen';

  @override
  String get lifeBreathingPatternLong => 'lang';

  @override
  String get lifeBreathingPause => 'Pausieren';

  @override
  String get lifeBreathingResume => 'Fortsetzen';

  @override
  String get lifeCharacterTitle => 'Charakterfarm.';

  @override
  String get lifeCharacterAvgLast30d => 'DURCHSCHNITT · LETZTE 30 TAGE';

  @override
  String get lifeCharacterFooter =>
      'Eigenschaftswerte werden automatisch aus den Zusammenhängen zwischen Tagebuch-, Gewohnheits-, Finanz- und Stimmungsdaten berechnet. Sie lassen sich nicht manuell bearbeiten — sie ändern sich durch dein Leben.';

  @override
  String get lifeFreedomTitle => 'Wie weit ist es bis zur Freiheit?';

  @override
  String get lifeFreedomNetWorth => 'Nettovermögen';

  @override
  String get lifeFreedomPassiveIncome => 'Passives Einkommen';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ Monat · Dividenden und Zinsen';

  @override
  String get lifeFreedomMonthlySpendLabel => 'Gewünschte monatliche Ausgaben';

  @override
  String get lifeFreedomAssumptions => 'ANNAHMEN';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'Monatlicher DCA-Sparbetrag';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'Erwartete Jahresrendite';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflation';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Sichere Entnahme';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Zielkapital';

  @override
  String get lifeFreedomDisclaimer =>
      'Dies ist eine Schätzung, keine Anlageberatung. Du kannst das Modell über die Annahmen anpassen.';

  @override
  String get lifeGratitudeTitle => 'Heutige Dankbarkeit.';

  @override
  String get lifeGratitudePrompt => '„3 Dinge für heute...“';

  @override
  String get lifeGratitudeHint1 => 'Erstes Ding...';

  @override
  String get lifeGratitudeHint2 => 'Zweites Ding...';

  @override
  String get lifeGratitudeHint3 => 'Drittes Ding...';

  @override
  String get lifeGratitudeSkip => 'Überspringen';

  @override
  String get lifeGratitudeSaved => 'Heutige Dankbarkeit gespeichert.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'MUSTER DER LETZTEN 7 TAGE';

  @override
  String get lifeVisionYear1 => 'In 1 Jahr.';

  @override
  String get lifeVisionYear3 => 'In 3 Jahren.';

  @override
  String get lifeVisionYear5 => 'In 5 Jahren.';

  @override
  String get lifeVisionYear10 => 'In 10 Jahren.';

  @override
  String get lifeVisionEdit => 'Bearbeiten';

  @override
  String get lifeVisionChipFamily => '+ Familie';

  @override
  String get lifeVisionChipPlace => '+ Ort';

  @override
  String get lifeVisionChipWork => '+ Arbeit';

  @override
  String get lifeVisionChipHabit => '+ Gewohnheit';

  @override
  String get lifeVisionChipRelationship => '+ Beziehung';

  @override
  String get lifeVisionFooter =>
      'Deine Vision fließt in deine Ziele und die Werteausrichtung ein. Zielausrichtung ansehen →';

  @override
  String get lifeProjectDetailHeader => 'PROJEKTDETAILS';

  @override
  String get lifeProjectStatus => 'STATUS';

  @override
  String get lifeProjectCompleted => 'Abgeschlossen';

  @override
  String get lifeProjectInProgress => 'In Bearbeitung';

  @override
  String get lifeProjectMilestones => 'MEILENSTEINE';

  @override
  String get lifeProjectRequiredResources => 'BENÖTIGTE RESSOURCEN';

  @override
  String get miscVehicleTopBarLabel => 'Bereiche · Fahrzeug';

  @override
  String get miscVehicleHubChip => '+ Kraftstoff / Wartung / Vorlage';

  @override
  String get miscVehiclePillToday => 'Heute';

  @override
  String get miscVehiclePillService => 'Wartung';

  @override
  String get miscVehiclePillInsurance => 'Versicherung';

  @override
  String get miscVehiclePillFuel => 'Kraftstoff';

  @override
  String get miscVehiclePillCost => 'Kosten';

  @override
  String get miscVehiclePillVehicles => 'Fahrzeuge';

  @override
  String get miscVehicleHubSheetTitle => 'Fahrzeug · Hinzufügen';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Kraftstoff, Wartung, eine Ausgabe oder eine Wartungsvorlage hinzufügen.';

  @override
  String get miscVehicleSectionQuickAdd => 'SCHNELL HINZUFÜGEN';

  @override
  String get miscVehicleQuickFuelTitle => 'Tankfüllung';

  @override
  String get miscVehicleQuickFuelSub => 'Liter, Preis, Tankstelle';

  @override
  String get miscVehicleQuickServiceTitle => 'Wartungseintrag';

  @override
  String get miscVehicleQuickServiceSub => 'Öl, Filter, Teile';

  @override
  String get miscVehicleQuickExpenseTitle => 'Ausgabe';

  @override
  String get miscVehicleQuickExpenseSub => 'Parken, Maut, Versicherung';

  @override
  String get miscVehicleSectionTemplates => 'WARTUNGSVORLAGEN';

  @override
  String get miscVehicleTplScheduleTitle => 'Wartungsplan';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · Standard';

  @override
  String get miscVehicleTplByFuelTitle => 'Nach Antriebsart';

  @override
  String get miscVehicleTplByFuelSub =>
      'Speziell für Benzin, Diesel, Hybrid/Elektro';

  @override
  String get miscVehicleTplSeasonalTitle => 'Saisonvorbereitung';

  @override
  String get miscVehicleTplSeasonalSub => 'Winter (Oktober) · Sommer (März)';

  @override
  String get miscVehicleKpiConsumption => 'VERBRAUCH';

  @override
  String get miscVehicleKpiConsumptionSub => 'Durchschnitt der letzten 30 Tage';

  @override
  String get miscVehicleKpiThisMonth => 'DIESEN MONAT';

  @override
  String get miscVehicleKpiMonthly => 'MONATLICH';

  @override
  String get miscVehicleKpiMonthlySub => 'Kraftstoff und Wartung';

  @override
  String get miscProgramsTopBarLabel => 'Programme';

  @override
  String get miscProgramsHeroSubtitle =>
      'Eine mehrtägige Struktur mit schrittweiser Entwicklung. Eine deutlich tiefere Veränderung als eine einzelne Gewohnheit.';

  @override
  String get miscSectionActive => 'AKTIV';

  @override
  String get miscProgramUnknown => 'Unbekannt';

  @override
  String get miscProgramsSectionLibrary => 'BIBLIOTHEK';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Tag $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0';
  }

  @override
  String get miscProgramCtaActive => 'Aktiv';

  @override
  String get miscProgramStart => 'Programm starten';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Du hast das Programm „$name“ gestartet';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Programm';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Tag $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '„$name“ fortgesetzt';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Routinen',
      one: '$count neue Routine',
    );
    return '✓ Tag $day abgeschlossen · $_temp0 hinzugefügt';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Tag $day abgeschlossen';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '„$name“ neu gestartet';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Du hast das Programm „$name“ gestartet';
  }

  @override
  String get miscProgramStartButton => 'Programm starten';

  @override
  String get miscProgramSectionDays => 'TAGE';

  @override
  String get miscProgramPauseButton => 'Programm pausieren';

  @override
  String miscProgramPausedSnack(Object name) {
    return '„$name“ pausiert — setze es jederzeit fort';
  }

  @override
  String get miscProgramAbandonTitle => 'Programm beenden?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '„$name“ wird angehalten. Dein Fortschritt bleibt gespeichert, und du kannst jederzeit neu beginnen.';
  }

  @override
  String get miscCancel => 'Abbrechen';

  @override
  String get miscProgramAbandonConfirm => 'Beenden';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '„$name“ angehalten';
  }

  @override
  String get miscProgramAbandonFooter => 'Programm beenden';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Tag $day';
  }

  @override
  String get miscProgramPausedBadge => 'PAUSIERT';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '„$name“ ist gerade pausiert. Setze es jederzeit fort — du machst am zuletzt erreichten Tag weiter, kein Tag geht verloren.';
  }

  @override
  String get miscProgramResumeButton => 'Fortsetzen';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'HEUTE — TAG $day';
  }

  @override
  String get miscProgramTodayDone => 'Heute abgeschlossen ✓';

  @override
  String get miscProgramCompleteToday => 'Heute abschließen';

  @override
  String get miscProgramFinishedBadge => 'ABGESCHLOSSEN';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0 abgeschlossen 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Erstelle deine eigene Routine im Smart Builder';

  @override
  String get miscProgramRestartButton => 'Programm neu starten';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'WOCHE $week · DEIN BRIEF';
  }

  @override
  String get miscProgramLetterPreparing => 'Dein Brief wird vorbereitet…';

  @override
  String get miscZRaporuTopBarLabel => 'Leben · Z-Bericht';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Berichte',
      one: '$count Bericht',
    );
    return '$_temp0';
  }

  @override
  String get miscZRaporuTitle => 'Täglicher Z-Bericht';

  @override
  String get miscZRaporuSubtitle => 'Fasse deinen Tag in 5 Minuten zusammen';

  @override
  String get miscZRaporuMicroTip =>
      'Mach deinen täglichen Z-Bericht regelmäßiger! Du hast in den letzten 7 Tagen 4 Berichte abgegeben.';

  @override
  String get miscZRaporuRecording => 'Aufnahme läuft...';

  @override
  String get miscZRaporuTapToSpeak => 'Zum Sprechen tippen';

  @override
  String get miscZRaporuTextHint => 'Oder hier schreiben...';

  @override
  String get miscZRaporuExtractFields => 'Zu extrahierende Felder';

  @override
  String get miscZRaporuModuleHealth => 'Gesundheit';

  @override
  String get miscZRaporuModuleFinance => 'Finanzen';

  @override
  String get miscZRaporuModuleEducation => 'Bildung';

  @override
  String get miscZRaporuModuleLife => 'Leben';

  @override
  String get miscZRaporuSubmit => 'Meinen Bericht abgeben';

  @override
  String get miscZRaporuExtractedData => 'Extrahierte Daten';

  @override
  String get miscZRaporuPreviousReports => 'Frühere Berichte';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Datenpunkte',
      one: '$count Datenpunkt',
    );
    return '$_temp0 extrahiert';
  }

  @override
  String get miscZRaporuEnterTextOrRecord =>
      'Bitte Text eingeben oder aufnehmen';

  @override
  String get miscZRaporuProcessing => 'Bericht wird verarbeitet...';

  @override
  String get miscPaywallDisclaimerHeader => 'HINWEIS';

  @override
  String get miscPaywallDisclaimerBody =>
      'Das Abonnement verlängert sich automatisch am Ende jedes Zeitraums; du kannst jederzeit kündigen. Die Zahlung erfolgt über den App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Widerrufsrecht';

  @override
  String get miscPaywallTermsOfUse => 'Nutzungsbedingungen';

  @override
  String get miscPaywallPrivacyNotice => 'Datenschutzhinweis';

  @override
  String get miscPaywallFree => 'Kostenlos';

  @override
  String get miscPaywallProductUnavailable =>
      'Das ausgewählte Produkt kann gerade nicht aus dem Store geladen werden. Bitte versuche es in einigen Sekunden erneut.';

  @override
  String get miscPaywallPurchasePending =>
      'Dein Kauf wartet auf Freigabe. Du wirst nach der Bestätigung benachrichtigt.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Wiederherstellung fehlgeschlagen: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain ist eine Premium-Funktion';
  }

  @override
  String get miscPaywallLockedBody =>
      'Starte dein Abonnement, um alle Bereiche und erweiterte Auswertungen freizuschalten.';

  @override
  String get miscPaywallUpgrade => 'Upgrade';

  @override
  String get miscWeeklyTopBarLabel => 'Leben · Rückblick';

  @override
  String get miscWeeklyTitle => 'Z-Bericht';

  @override
  String get miscWeeklySectionEssence => 'DAS WESENTLICHE DIESER WOCHE';

  @override
  String get miscWeeklyAiRoleTag => 'RÜCKBLICK · KI';

  @override
  String get miscWeeklySectionRetreat => 'WOCHENRÜCKBLICK';

  @override
  String get miscErrorStateTitle => 'Etwas ist schiefgelaufen';

  @override
  String get onboardingConsentDialogTitle => 'Abschließende Bestätigungen';

  @override
  String get onboardingConsentIntro =>
      'Bevor du LifeOS nutzt, benötigen wir die folgenden Bestätigungen:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'Ich habe die Datenschutzerklärung gelesen und akzeptiere sie';

  @override
  String get onboardingConsentPrivacyLink => 'Datenschutzerklärung lesen';

  @override
  String get onboardingConsentTermsTitle =>
      'Ich akzeptiere die Nutzungsbedingungen';

  @override
  String get onboardingConsentTermsLink => 'Bedingungen lesen';

  @override
  String get onboardingConsentAiTitle =>
      'KI-Funktionen aktivieren (Anfragen werden von einem KI-Dienst verarbeitet)';

  @override
  String get onboardingConsentAiHint =>
      'Deine bisherigen Daten werden NICHT zum Trainieren von KI verwendet. Du kannst dies später unter Ich → Datenschutz deaktivieren.';

  @override
  String get onboardingConsentSyncTitle => 'Cloud-Synchronisierung (optional)';

  @override
  String get onboardingConsentSyncHint =>
      'Zur Synchronisierung zwischen Geräten. Lass sie ausgeschaltet, wenn du möchtest.';

  @override
  String get onboardingConsentCancelButton => 'Abbrechen';

  @override
  String get onboardingConsentConfirmButton => 'Bestätigen und starten';

  @override
  String get onboardingRecoTopBar => 'Für dich empfohlen';

  @override
  String get onboardingRecoTitle => 'Womit beginnen wir?';

  @override
  String get onboardingRecoSubtitle =>
      'Wähle einen Bereich — ich schlage dir ein wissenschaftlich gestütztes Starterpaket vor.';

  @override
  String get onboardingRecoFocusSleep => 'Besser schlafen';

  @override
  String get onboardingRecoFocusFitness => 'Bewegung';

  @override
  String get onboardingRecoFocusMind => 'Geist / Stress';

  @override
  String get onboardingRecoFocusLearning => 'Lernen / Konzentration';

  @override
  String get onboardingRecoFocusNutrition => 'Ernährung';

  @override
  String get onboardingRecoFocusNewHabit => 'Neue Gewohnheit';

  @override
  String get onboardingRecoSeededNote =>
      'Aus deinen Einführungsantworten ausgewählt — ändere es, wenn du möchtest.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TÄGLICHER ZEITAUFWAND';

  @override
  String get onboardingRecoTimeLow => 'Wenig · 5 Min.';

  @override
  String get onboardingRecoTimeMedium => 'Mittel · 15 Min.';

  @override
  String get onboardingRecoTimeHigh => 'Viel · 45 Min.';

  @override
  String get onboardingRecoStructureTitle =>
      'Ich möchte ein angeleitetes Programm';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Ergänzt einen mehrtägigen Weg, Schritt für Schritt.';

  @override
  String get onboardingRecoForYouLabel => 'FÜR DICH';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMM';

  @override
  String get onboardingRecoProgramSubtitle => 'Angeleiteter Weg';

  @override
  String get onboardingRecoRoutinesLabel => 'ROUTINEN';

  @override
  String get onboardingRecoAddAllButton => 'Alle hinzufügen';

  @override
  String get onboardingRecoSkip => 'Vorerst überspringen';

  @override
  String get onboardingPersonaHeaderLabel => 'IDENTITÄT WÄHLEN';

  @override
  String get onboardingPersonaTitle => 'Wer bist du?';

  @override
  String get onboardingPersonaSubtitle =>
      'Deine Wahl richtet LifeOS nach dir aus — Übersichten, Standardziele und KI-Vorschläge werden entsprechend gestaltet.';

  @override
  String get onboardingPersonaConfirmEmpty => 'IDENTITÄT WÄHLEN';

  @override
  String get onboardingPersonaConfirmSelected => 'MEINE IDENTITÄT BESTÄTIGEN →';

  @override
  String get onboardingPersonaAthleteTitle => 'Sportlich';

  @override
  String get onboardingPersonaAthleteTagline => 'Leistung, Erholung, Training';

  @override
  String get onboardingPersonaProfessionalTitle => 'Berufstätig';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Produktivität, Finanzen, Ausgleich';

  @override
  String get onboardingPersonaStudentTitle => 'Studierend';

  @override
  String get onboardingPersonaStudentTagline =>
      'Lernen, Karteikarten, Konzentration';

  @override
  String get onboardingPersonaParentTitle => 'Elternteil';

  @override
  String get onboardingPersonaParentTagline => 'Familie, Routinen, Planung';

  @override
  String get onboardingPersonaRetireeTitle => 'Im Ruhestand';

  @override
  String get onboardingPersonaRetireeTagline => 'Gesundheit, Kontakte, Hobbys';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Unternehmerisch';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKRs, Kennzahlen, Wachstum';

  @override
  String get onboardingPersonaCustomTitle => 'Individuell';

  @override
  String get onboardingPersonaCustomTagline =>
      'Alle Übersichten aktivieren und selbst einrichten';

  @override
  String get onboardingHealthAppBarTitle => 'Gesundheitsprofil';

  @override
  String get onboardingHealthStep1Title => 'Grundangaben';

  @override
  String get onboardingHealthStep1Desc =>
      'Diese Angaben benötigen wir, um deinen Grundumsatz und Gesamtenergiebedarf genau zu berechnen.';

  @override
  String get onboardingHealthFillAllError => 'Bitte fülle alle Felder aus';

  @override
  String get onboardingHealthGenderMale => 'Männlich';

  @override
  String get onboardingHealthGenderFemale => 'Weiblich';

  @override
  String get onboardingHealthFieldAge => 'Alter';

  @override
  String get onboardingHealthFieldHeight => 'Größe';

  @override
  String get onboardingHealthFieldWeight => 'Gewicht';

  @override
  String get onboardingHealthStep2Title => 'Krankengeschichte';

  @override
  String get onboardingHealthStep2Desc =>
      'Hast du aktuelle Erkrankungen oder Allergien oder nimmst du Medikamente?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Medizinische Angabe hinzufügen (optional)';

  @override
  String get onboardingHealthStep3Title => 'Hauptziel';

  @override
  String get onboardingHealthStep3Desc => 'Was möchtest du erreichen?';

  @override
  String get onboardingHealthGoalCut => 'Fettabbau';

  @override
  String get onboardingHealthGoalBulk => 'Masseaufbau';

  @override
  String get onboardingHealthGoalMaintain => 'Erhalten';

  @override
  String get onboardingHealthGoalRecomp => 'Körperrekomposition';

  @override
  String get onboardingHealthStep4Title => 'Aktivitätsniveau';

  @override
  String get onboardingHealthStep4Desc => 'Wie aktiv bist du im Durchschnitt?';

  @override
  String get onboardingHealthActivitySedentary => 'Überwiegend sitzend (1,2)';

  @override
  String get onboardingHealthActivityLight => 'Leicht aktiv (1,375)';

  @override
  String get onboardingHealthActivityModerate => 'Mäßig aktiv (1,55)';

  @override
  String get onboardingHealthActivityActive => 'Aktiv (1,725)';

  @override
  String get onboardingHealthStep5Title => 'Ernährungsvorliebe';

  @override
  String get onboardingHealthStep5Desc =>
      'Wie möchtest du deine Makronährstoffe verteilen?';

  @override
  String get onboardingHealthDietBalanced => 'Ausgewogen';

  @override
  String get onboardingHealthDietHighProtein => 'Eiweißreich';

  @override
  String get onboardingHealthDietLowCarb => 'Kohlenhydratarm';

  @override
  String get onboardingHealthStep6Title => 'Trainingsaufteilung';

  @override
  String get onboardingHealthStep6Desc =>
      'Lege deine wöchentliche Trainingsaufteilung fest.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Entwurf der Trainingsaufteilung... Tippe vorerst auf Weiter.';

  @override
  String get onboardingHealthStep7Title => 'Übungen zusammenstellen';

  @override
  String get onboardingHealthStep7Desc => 'Wähle deine Übungen für jeden Tag.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Erstelle deine Routine... Tippe auf Weiter, um zum Ausdauertraining zu gelangen';

  @override
  String get onboardingHealthStep8Title => 'Ausdauerziel';

  @override
  String get onboardingHealthStep8Desc => 'Wöchentliches Minutenziel.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minuten / Woche';

  @override
  String get onboardingHealthStep9Title => 'Wasserziel';

  @override
  String get onboardingHealthStep9Desc =>
      'Wir empfehlen 35 ml pro kg Körpergewicht.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / Tag';

  @override
  String get onboardingHealthStep10Title => 'Schlafziel';

  @override
  String get onboardingHealthStep10Desc => 'Strebe 7–9 Stunden pro Nacht an.';

  @override
  String get onboardingHealthFieldHours => 'Stunden';

  @override
  String get onboardingHealthStep11Title =>
      'Prüfen und Berechnungsgrundlage erstellen';

  @override
  String get onboardingHealthStep11Desc =>
      'Hier sind deine berechneten Ausgangswerte.';

  @override
  String get onboardingHealthSummaryGoal => 'Ziel';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Kalorienziel';

  @override
  String get onboardingHealthSummaryProtein => 'Eiweiß';

  @override
  String get onboardingHealthSummaryFat => 'Fett';

  @override
  String get onboardingHealthSummaryCarbs => 'Kohlenhydrate';

  @override
  String get onboardingHealthSubmitBuilding => 'Wird erstellt...';

  @override
  String get onboardingHealthSubmitButton => 'Einrichtung abschließen';

  @override
  String get onboardingWizardBack => 'Zurück';

  @override
  String get onboardingFinanceAppBarTitle => 'Finanzen einrichten';

  @override
  String get onboardingFinanceSkip => 'Überspringen';

  @override
  String get onboardingFinanceStep1Title => 'Einkommensart';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'Wie erzielst du dein Haupteinkommen?';

  @override
  String get onboardingFinanceIncomeSalary => 'Gehalt';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Selbstständig';

  @override
  String get onboardingFinanceIncomeMixed => 'Gemischt';

  @override
  String get onboardingFinancePayFreqLabel => 'ZAHLUNGSRHYTHMUS';

  @override
  String get onboardingFinancePayWeekly => 'Wöchentlich';

  @override
  String get onboardingFinancePayBiweekly => 'Alle zwei Wochen';

  @override
  String get onboardingFinancePayMonthly => 'Monatlich';

  @override
  String get onboardingFinanceStep2Title => 'Monatliche Beträge';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Gib deine ungefähren monatlichen Beträge ein.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Monatliches Einkommen';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Monatliche Fixkosten';

  @override
  String get onboardingFinanceDailyNetBudget => 'Tägliches Nettobudget';

  @override
  String get onboardingFinanceStep3Title => 'Verpflichtungen';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Hast du Schulden oder laufende Verpflichtungen?';

  @override
  String get onboardingFinanceDebtNo => 'Keine Schulden';

  @override
  String get onboardingFinanceDebtYes => 'Schulden vorhanden';

  @override
  String get onboardingFinanceObligationLabel => 'HÖHE DER VERPFLICHTUNGEN';

  @override
  String get onboardingFinanceLevelLow => 'Niedrig';

  @override
  String get onboardingFinanceLevelMedium => 'Mittel';

  @override
  String get onboardingFinanceLevelHigh => 'Hoch';

  @override
  String get onboardingFinanceStep4Title => 'Risikoprofil';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'Wie wohl fühlst du dich mit Anlagerisiken?';

  @override
  String get onboardingFinanceRiskConservative => 'Konservativ';

  @override
  String get onboardingFinanceRiskBalanced => 'Ausgewogen';

  @override
  String get onboardingFinanceRiskAggressive => 'Aggressiv';

  @override
  String get onboardingFinanceHorizonLabel => 'ANLAGEHORIZONT';

  @override
  String get onboardingFinanceHorizonShort => 'Kurz (< 2 Jahre)';

  @override
  String get onboardingFinanceHorizonMedium => 'Mittel (2–5 Jahre)';

  @override
  String get onboardingFinanceHorizonLong => 'Lang (5+ Jahre)';

  @override
  String get onboardingFinanceStep5Title => 'Portfolio';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Füge bestehende Vermögenswerte hinzu, wenn du möchtest. Du kannst diesen Schritt überspringen.';

  @override
  String get onboardingFinanceAddAsset => 'Vermögenswert hinzufügen';

  @override
  String get onboardingFinanceStep6Title => 'Sparziele';

  @override
  String get onboardingFinanceStep6Subtitle =>
      'Lege deine finanziellen Ziele fest.';

  @override
  String get onboardingFinanceSavingsRate => 'Sparquote';

  @override
  String get onboardingFinanceEmergencyFund => 'Notgroschen';

  @override
  String get onboardingFinanceMonthlySavings => 'Monatlicher Sparbetrag';

  @override
  String get onboardingFinanceEmergencyFundTarget => 'Ziel für den Notgroschen';

  @override
  String get onboardingFinanceStep7Title => 'Prüfen und erstellen';

  @override
  String get onboardingFinanceStep7Subtitle => 'Dein Finanzbereich ist bereit.';

  @override
  String get onboardingFinanceSubmitButton => 'Einrichtung abschließen';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Einkommensart';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Zahlungsrhythmus';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Fixkosten';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Risikoprofil';

  @override
  String get onboardingFinanceSummaryHorizon => 'Zeithorizont';

  @override
  String get onboardingFinanceSummaryAssets => 'Vermögenswerte';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Sparziel';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Vermögenswert hinzufügen';

  @override
  String get onboardingFinanceAssetFieldType => 'Typ';

  @override
  String get onboardingFinanceAssetFieldName => 'Name (optional)';

  @override
  String get onboardingFinanceDialogCancel => 'Abbrechen';

  @override
  String get onboardingFinanceDialogAdd => 'Hinzufügen';

  @override
  String get routinesTopBarTitle => 'Meine Routinen';

  @override
  String get routinesNewFab => 'Neue Routine';

  @override
  String get routinesModuleAll => 'Alle';

  @override
  String get routinesModuleHealth => 'Gesundheit';

  @override
  String get routinesModuleLife => 'Leben';

  @override
  String get routinesModuleEducation => 'Bildung';

  @override
  String get routinesModuleFinance => 'Finanzen';

  @override
  String get routinesActiveHeading => 'Aktive Routinen';

  @override
  String get routinesSearchHint => 'Routinen suchen…';

  @override
  String get routinesNoFilterMatch => 'Keine Routinen passen zu den Filtern';

  @override
  String get routinesEmptyTitle => 'Du hast noch keine Routinen';

  @override
  String get routinesEmptySubtitle =>
      'Wähle eine aus der Vorlagenbibliothek oder erstelle deine eigene von Grund auf.';

  @override
  String get routinesBrowseTemplates => 'Vorlagen entdecken';

  @override
  String get routinesDeleteDialogTitle => 'Routine löschen?';

  @override
  String get routinesCancel => 'Abbrechen';

  @override
  String get routinesDelete => 'Löschen';

  @override
  String get routinesGentleStreakTooltip =>
      'Nachsichtige Serie: 1 ausgelassener Tag erlaubt';

  @override
  String get routinesCompleteTodayTooltip => 'Heute abschließen';

  @override
  String get routinesDetailTopBarTitle => 'Routine';

  @override
  String get routinesPillCritical => 'Kritisch';

  @override
  String get routinesPillGentleStreak => 'Nachsichtige Serie';

  @override
  String get routinesPillStrictStreak => 'Strenge Serie';

  @override
  String get routinesHeatmapSectionLabel => 'LETZTE 12 WOCHEN';

  @override
  String get routinesConsistencySectionLabel =>
      'REGELMÄSSIGKEIT · 7-TAGE-DURCHSCHNITT';

  @override
  String get routinesEditButton => 'Bearbeiten';

  @override
  String get routinesCompleteTodayButton => 'Heute abschließen';

  @override
  String get routinesDeleteRoutineButton => 'Routine löschen';

  @override
  String get routinesTemplateSourceLabel => 'VORLAGENQUELLE';

  @override
  String get routinesIdentityLabel => 'IDENTITÄT · WARUM';

  @override
  String get routinesNotesLabel => 'NOTIZEN';

  @override
  String get routinesConsistencyChartEmpty =>
      'Deine Regelmäßigkeitskurve erscheint hier, nachdem du einige Tage abgeschlossen hast.';

  @override
  String get routinesBuilderEditTopBar => 'Bearbeiten';

  @override
  String get routinesBuilderNewTopBar => 'Neue Routine';

  @override
  String get routinesBuilderEditHeading => 'Routine bearbeiten';

  @override
  String get routinesBuilderNewHeading => 'Routine von Grund auf';

  @override
  String get routinesBuilderEditSubtitle =>
      'Aktualisiere die Felder dieser Routine. Frühere Abschlüsse bleiben erhalten.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Erstelle deine eigene statt einer Vorlage. Alles auf einer Ansicht.';

  @override
  String get routinesBuilderNameLabel => 'Name';

  @override
  String get routinesBuilderNameHint => 'z. B. 10 Min. Morgenmeditation';

  @override
  String get routinesBuilderIdentityLabel => 'Identität · Warum (optional)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Zu wem macht dich diese Routine? Identitätsbasierte Gewohnheiten halten länger.';

  @override
  String get routinesBuilderIdentityHint =>
      'z. B. Ich möchte gesund und diszipliniert sein';

  @override
  String get routinesBuilderTrackTypeLabel => 'Wie erfasst du die Routine?';

  @override
  String get routinesKindCheckbox => 'Abhaken';

  @override
  String get routinesKindQuantity => 'Anzahl';

  @override
  String get routinesKindDuration => 'Dauer (Min.)';

  @override
  String get routinesKindTargetByDate => 'Bis zu einem Datum';

  @override
  String get routinesKindAvoid => 'Aufhören';

  @override
  String get routinesHealthSourceSteps => 'Schritte';

  @override
  String get routinesHealthSourceSleep => 'Schlaf';

  @override
  String get routinesHealthSourceWorkout => 'Training';

  @override
  String get routinesModuleLifeChip => 'Leben';

  @override
  String get routinesWeekdayMon => 'Mo';

  @override
  String get routinesWeekdayTue => 'Di';

  @override
  String get routinesWeekdayWed => 'Mi';

  @override
  String get routinesWeekdayThu => 'Do';

  @override
  String get routinesWeekdayFri => 'Fr';

  @override
  String get routinesWeekdaySat => 'Sa';

  @override
  String get routinesWeekdaySun => 'So';

  @override
  String get routinesBuilderNotFoundSnack => 'Routine nicht gefunden';

  @override
  String get routinesBuilderNameRequiredSnack =>
      'Die Routine braucht einen Namen';

  @override
  String get routinesBuilderPickDaySnack => 'Wähle mindestens einen Tag';

  @override
  String get routinesAvoidExplainer =>
      'Verzichtsroutine: Du vermeidest etwas, das du nicht tun möchtest (Alkohol, Bildschirm, Rauchen…). Markiere jeden Tag ohne diese Aktivität — deine Serie zählt diese Tage.';

  @override
  String get routinesTargetHint3 => 'Ziel (z. B. 3)';

  @override
  String get routinesUnitHintGlass => 'Einheit (z. B. Glas)';

  @override
  String get routinesDurationHint20 => 'Dauer in Minuten (z. B. 20)';

  @override
  String get routinesTargetHint5 => 'Ziel (z. B. 5)';

  @override
  String get routinesUnitHintKg => 'Einheit (z. B. kg)';

  @override
  String get routinesPickEndDate => 'Enddatum wählen';

  @override
  String get routinesHealthAutoLabel =>
      'Automatisch aus Gesundheitsdaten abschließen (optional)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect hakt diese Routine automatisch ab, sobald deine täglichen Schritte 7.000 überschreiten. Die Berechtigung wird auf dem Gerät angefragt.';

  @override
  String get routinesHealthSleepExplainer =>
      'Diese Routine wird automatisch abgeschlossen, sobald dein Nachtschlaf 6 Stunden (360 Min.) überschreitet. Die Berechtigung wird auf dem Gerät angefragt.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Diese Routine wird automatisch abgeschlossen, wenn für den Tag ein Training erfasst ist. Die Berechtigung wird auf dem Gerät angefragt.';

  @override
  String get routinesAreaLabel => 'Welcher Bereich?';

  @override
  String get routinesFrequencyLabel => 'Häufigkeit';

  @override
  String get routinesFreqDailySegment => 'Jeden Tag';

  @override
  String get routinesFreqSpecificDaysSegment => 'Bestimmte Tage';

  @override
  String get routinesDescriptionLabel => 'Beschreibung (optional)';

  @override
  String get routinesDescriptionHint =>
      'z. B. Täglich direkt nach dem Aufwachen';

  @override
  String get routinesReminderLabel => 'Erinnerung';

  @override
  String get routinesReminderNone => 'Keine Erinnerung (hinzufügen)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Du erfasst meistens gegen $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Übernehmen';

  @override
  String get routinesCriticalLabel => 'Kritische Routine';

  @override
  String get routinesCriticalSub =>
      'Das Auslassen dieser Routine gibt dem Tag die Bewertung „halb erledigt“';

  @override
  String get routinesGentleStreakLabel => 'Nachsichtige Serie';

  @override
  String get routinesGentleStreakSub =>
      'Aktiv: 1 ausgelassener Tag erlaubt. Inaktiv: streng — ein Versäumnis setzt die Serie zurück.';

  @override
  String get routinesSaveChangesButton => 'Änderungen speichern';

  @override
  String get routinesSaveRoutineButton => 'Routine speichern';

  @override
  String get routinesInsightsTopBar => 'Erkenntnisse';

  @override
  String get routinesInsightsEmpty =>
      'Noch keine Routinen. Deine Erkenntnisse erscheinen hier, nachdem du einige Routinen hinzugefügt und abgeschlossen hast.';

  @override
  String get routinesInsightsHeading => 'Routine-Erkenntnisse';

  @override
  String get routinesStatActive => 'Aktive Routinen';

  @override
  String get routinesStatTotalCompletions => 'Abschlüsse insgesamt';

  @override
  String get routinesStatLast30 => 'Letzte 30 Tage';

  @override
  String get routinesStatConsistency => 'Regelmäßigkeit';

  @override
  String get routinesInsightMostConsistent => 'Am regelmäßigsten';

  @override
  String get routinesInsightStrongestWeekday => 'Dein stärkster Tag';

  @override
  String get routinesModuleBreakdownLabel => 'AUFSCHLÜSSELUNG NACH MODUL';

  @override
  String get routinesHealthSectionLabel => 'GESUNDHEIT';

  @override
  String get routinesHealthSyncDescription =>
      'Liest Schritt-, Schlaf- und Trainingsdaten aus Apple Health / Health Connect und schließt passende Routinen automatisch ab. Die Berechtigung wird auf dem Gerät angefragt.';

  @override
  String get routinesHealthSyncFailed =>
      'Gesundheitsdaten konnten nicht gelesen werden — die Berechtigung muss auf dem Gerät erteilt werden.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Keine passenden Gesundheitsdaten zum Abschließen gefunden.';

  @override
  String get routinesHealthSyncBusy => 'Wird synchronisiert…';

  @override
  String get routinesHealthSyncButton => 'Mit Gesundheitsdaten synchronisieren';

  @override
  String get routinesValueCheckInEnterValue => 'Heutigen Wert eingeben';

  @override
  String get routinesValueCheckInValueHint => 'Wert';

  @override
  String get routinesValueCheckInNoteHint => 'Notiz (optional)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Gib eine gültige Zahl ein';

  @override
  String get routinesValueCheckInCancel => 'Abbrechen';

  @override
  String get routinesSaveButton => 'Speichern';

  @override
  String get routinesTodaySectionLabel => 'MEINE ROUTINEN';

  @override
  String get routinesTodaySeeAll => 'Alle ansehen';

  @override
  String get routinesTodayEmptyTitle => 'Du hast noch keine Routinen';

  @override
  String get routinesTodayEmptySubtitle =>
      'Wähle eine aus der Vorlagenbibliothek oder erstelle deine eigene Routine';

  @override
  String get routinesTodayGentleStreakTooltip => 'Nachsichtige Serie';

  @override
  String get routinesTodayCompleteTooltip => 'Abschließen';

  @override
  String get routinesMonthJan => 'Jan.';

  @override
  String get routinesMonthFeb => 'Feb.';

  @override
  String get routinesMonthMar => 'März';

  @override
  String get routinesMonthApr => 'Apr.';

  @override
  String get routinesMonthMay => 'Mai';

  @override
  String get routinesMonthJun => 'Juni';

  @override
  String get routinesMonthJul => 'Juli';

  @override
  String get routinesMonthAug => 'Aug.';

  @override
  String get routinesMonthSep => 'Sept.';

  @override
  String get routinesMonthOct => 'Okt.';

  @override
  String get routinesMonthNov => 'Nov.';

  @override
  String get routinesMonthDec => 'Dez.';

  @override
  String get settingsTopBarTitle => 'Einstellungen';

  @override
  String get settingsHeroTitle => 'Ich.';

  @override
  String get settingsSectionProfile => 'PROFIL';

  @override
  String get settingsRowIdentityTitle => 'Deine Identität';

  @override
  String get settingsRowIdentitySub => 'Körperdaten, Ziele, Schlafzeitfenster';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Archivierte Kategorien';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Archivierte Einträge ansehen und wiederherstellen';

  @override
  String get settingsRowMentorPersonaTitle => 'Mentor-Persönlichkeit';

  @override
  String get settingsRowMentorPersonaSub => 'Ton des KI-Coachings wählen';

  @override
  String get settingsRowAiMemoryTitle => 'KI-Gedächtnis';

  @override
  String get settingsRowAiMemorySub =>
      'Informationen, die sich die KI über dich merkt';

  @override
  String get settingsRowRoutinesTitle => 'Meine Routinen';

  @override
  String get settingsRowRoutinesSub =>
      'Aktive Routinen ansehen, abschließen und bearbeiten';

  @override
  String get settingsRowInsightsTitle => 'Erkenntnisse';

  @override
  String get settingsRowInsightsSub =>
      'Regelmäßigkeit, beständigste Routine, Aufschlüsselung nach Modul';

  @override
  String get settingsRowBrainSetupTitle => 'Brain einrichten';

  @override
  String get settingsRowBrainSetupSub =>
      'Brain mit Gesundheitsprofil, jetzigem/Wunsch-Ich und Zielen füllen';

  @override
  String get settingsRowBrainInsightsTitle => 'Brain-Erkenntnisse';

  @override
  String get settingsRowBrainInsightsSub =>
      'Bereichsübergreifende Muster und persönliche Fragen an Brain';

  @override
  String get settingsRowZReportTitle => 'Z-Bericht (täglich)';

  @override
  String get settingsRowZReportSub =>
      'Erfasse deinen Tag jeden Abend per Sprache oder Text für Brain';

  @override
  String get settingsRowBrainSettingsTitle => 'Brain-Einstellungen';

  @override
  String get settingsRowBrainSettingsSub =>
      'Datenschutz und Brain zurücksetzen';

  @override
  String get settingsRowProgramsTitle => 'Programme';

  @override
  String get settingsRowProgramsSub =>
      'Mehrtägige Programme — 21-Tage-Morgenneustart usw.';

  @override
  String get settingsSectionFinance => 'FINANZEN';

  @override
  String get settingsRowCategoryRulesTitle => 'Automatische Kategorieregeln';

  @override
  String get settingsRowCategoryRulesSub => 'Händler → Kategoriezuweisung';

  @override
  String get settingsRowSubscriptionsTitle => 'Abonnements';

  @override
  String get settingsRowSubscriptionsSub =>
      'Aktive und ungenutzte Abonnements erfassen';

  @override
  String get settingsSectionAccount => 'KONTO';

  @override
  String get settingsRowSignInTitle => 'Anmelden / Registrieren';

  @override
  String get settingsRowSignInSub => 'Für die Cloud-Synchronisierung';

  @override
  String get settingsRowSignOutTitle => 'Abmelden';

  @override
  String get settingsRowSignOutSub =>
      'Cloud-Synchronisierung endet auf diesem Gerät';

  @override
  String get settingsSignOutDialogTitle => 'Abmelden?';

  @override
  String get settingsSignOutDialogBody =>
      'Deine lokalen Daten bleiben auf diesem Gerät. Die Cloud-Synchronisierung pausiert, bis du dich erneut anmeldest.';

  @override
  String get settingsSignedOutSnack => 'Abgemeldet.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Auf diesem Gerät abgemeldet. Der Widerruf der Serversitzung konnte nicht bestätigt werden.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'Anbieter-Zugangsdaten konnten nicht entfernt werden. Versuche erneut, dich abzumelden.';

  @override
  String get settingsRowPlansTitle => 'Tarife / Upgrade';

  @override
  String get settingsRowPlansSub => 'Kostenlos / Premium — Store-Optionen';

  @override
  String get settingsSectionData => 'DATEN';

  @override
  String get settingsRowCategoriesTitle => 'Kategorien';

  @override
  String get settingsRowCategoriesSub =>
      'Aktive und archivierte Erfassungskategorien';

  @override
  String get settingsRowTrackersTitle => 'Eigene Messungen';

  @override
  String get settingsRowTrackersSub =>
      'Erfasse beliebige Dinge mit eigenen täglichen Messwerten';

  @override
  String get settingsRowTemplateLibraryTitle => 'Vorlagenbibliothek';

  @override
  String get settingsRowTemplateLibrarySub =>
      '60+ fertige Pläne · Training, Ernährung, Finanzen, Gewohnheiten';

  @override
  String get settingsRowSyncNowTitle => 'Jetzt synchronisieren';

  @override
  String get settingsRowSyncNowSub => 'Manuell mit der Cloud synchronisieren';

  @override
  String get settingsSyncStartedSnack => 'Synchronisierung gestartet.';

  @override
  String get settingsSyncDoneSnack =>
      'Synchronisierung abgeschlossen — deine Daten sind aktuell.';

  @override
  String get settingsSyncHeldSub =>
      'Einige Einträge sind zurückgehalten — zum Prüfen tippen';

  @override
  String get settingsSyncHeldDialogTitle => 'Zurückgehaltene Einträge';

  @override
  String get settingsSyncHeldDialogBody =>
      'Dieses Gerät war über 30 Tage offline, daher wurden einige Einträge, die auf dem Server nicht mehr vorhanden sind, nicht hochgeladen — ein anderes Gerät hat sie vielleicht gelöscht. Beim erneuten Abgleich wird zuerst eine Sicherung auf diesem Gerät gespeichert, dann der vollständige Stand vom Server geladen (der Server gilt, gelöschte Einträge bleiben gelöscht) und deine ungesendeten Änderungen werden erneut gesendet. Änderungen an anderswo gelöschten Einträgen werden verworfen.';

  @override
  String get settingsSyncResyncAction => 'Erneut abgleichen';

  @override
  String settingsSyncResyncDone(int requeued, int discarded) {
    String _temp0 = intl.Intl.pluralLogic(
      requeued,
      locale: localeName,
      other: '$requeued Änderungen',
      one: '$requeued Änderung',
    );
    String _temp1 = intl.Intl.pluralLogic(
      discarded,
      locale: localeName,
      other: 'der Eintrag anderswo gelöscht wurde',
      one: 'der Eintrag anderswo gelöscht wurde',
    );
    return 'Abgleich abgeschlossen: $_temp0 erneut gesendet, $discarded verworfen, weil $_temp1. Eine Sicherung bleibt auf diesem Gerät.';
  }

  @override
  String get syncBackupsTitle => 'Sync-Sicherungen';

  @override
  String get syncBackupsIntro =>
      'Vor jedem erneuten Abgleich werden nicht gesendete Änderungen und zurückgehaltene Einträge auf diesem Gerät gesichert. Beim Wiederherstellen werden sie zurückgeschrieben und erneut gesendet; die Sicherung bleibt.';

  @override
  String get syncBackupsEmpty =>
      'Noch keine Sicherungen. Beim ersten erneuten Abgleich erscheint hier eine.';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$when · $_temp0';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count weitere';
  }

  @override
  String get syncBackupsRestoreAction => 'Wiederherstellen';

  @override
  String syncBackupsRestored(int restored, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored Einträge',
      one: '$restored Eintrag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      one: '$skipped',
    );
    return '$_temp0 wiederhergestellt, $_temp1 übersprungen (endgültig gelöscht oder Messung fehlt).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Beim Wiederherstellen wird die aktuelle Version dieser Einträge auf diesem Gerät und nach dem Abgleich auch auf deinen anderen Geräten überschrieben. Fortfahren?';

  @override
  String get settingsSyncBackupsRowTitle => 'Sync-Sicherungen';

  @override
  String get settingsSyncBackupsRowSub =>
      'Vor dem erneuten Abgleich gesicherte Einträge';

  @override
  String get settingsSyncQuotaSnack =>
      'Der Cloud-Speicher ist voll. Neue Einträge und längere Änderungen bleiben nur auf diesem Gerät. Um Platz zu schaffen, lösche Kategorien im Archivzentrum dauerhaft. Änderungen von deinen anderen Geräten kommen weiterhin an.';

  @override
  String get settingsSyncTooLargeSnack =>
      'Ein Eintrag ist zu groß für die Synchronisierung. Er bleibt auf diesem Gerät und hält die anderen nicht auf.';

  @override
  String get settingsSyncQuotaRowSub =>
      'Cloud-Speicher voll: neue Einträge bleiben auf diesem Gerät';

  @override
  String get settingsSyncPausedSub =>
      'Die Synchronisierung ist bei uns pausiert. Deine Daten sind auf diesem Gerät sicher';

  @override
  String get settingsSyncPausedSnack =>
      'Die Synchronisierung ist bei uns für eine Weile pausiert. Deine Daten sind auf diesem Gerät sicher, nichts ist verloren. Sie läuft später von selbst weiter.';

  @override
  String get syncReviewTitle => 'Auf zwei Geräten geändert';

  @override
  String syncReviewRowSub(int count) {
    return 'Anzusehen: $count';
  }

  @override
  String get syncReviewIntro =>
      'Zwei deiner Geräte haben denselben Eintrag geändert, oder dieses Gerät konnte seine eigene Version nicht lesen. Die gültige Version steht oben. Die andere bleibt hier und wird 30 Tage, nachdem du sie gesehen hast, entfernt.';

  @override
  String get syncReviewClock =>
      'Die Uhren der Geräte entscheiden, was später ist. Geht eine falsch, kann die falsche Version gelten.';

  @override
  String get syncReviewSeenBefore => 'Schon gesehen';

  @override
  String get syncReviewMore =>
      'Die beiden Versionen unterscheiden sich auch in etwas, das hier nicht gezeigt wird, zum Beispiel Symbol, Farbe oder Rhythmus.';

  @override
  String get syncReviewEmpty => 'Nichts anzusehen.';

  @override
  String get syncReviewCounts => 'Diese Version gilt';

  @override
  String get syncReviewOther => 'Diese Version gilt nicht';

  @override
  String get syncReviewThisDevice => 'Dieses Gerät';

  @override
  String get syncReviewOtherDevice => 'Anderes Gerät';

  @override
  String get syncReviewDeleted => 'Gelöscht';

  @override
  String get syncReviewSeen => 'Gesehen';

  @override
  String syncReviewDropped(int count) {
    return 'Ältere Versionen, die fehlen, weil die Liste voll war: $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return 'Mit einer neueren LifeOS-Version gespeichert: $count. Aktualisiere die App, um sie zu sehen.';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return 'Nicht lesbar: $count. Sie bleiben auf dem Server; wir versuchen es erneut.';
  }

  @override
  String get syncRefusedNotYours =>
      'Einträge eines anderen Kontos wurden nicht angezeigt.';

  @override
  String get syncUpdateAppSnack =>
      'Synchronisierung abgeschlossen. Einige Einträge brauchen eine neuere LifeOS-Version: Aktualisiere die App.';

  @override
  String get settingsRowExportTitle => 'Exportieren';

  @override
  String get settingsRowExportSub => 'JSON / CSV herunterladen';

  @override
  String get settingsRowDoctorReportTitle => 'Bericht für die Arztpraxis (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Eine übersichtliche Zusammenfassung deiner Gesundheitsdaten teilen';

  @override
  String get doctorReportPeriodTitle => 'Berichtszeitraum';

  @override
  String get doctorReportPeriod7 => 'Letzte 7 Tage';

  @override
  String get doctorReportPeriod30 => 'Letzte 30 Tage';

  @override
  String get doctorReportPeriod90 => 'Letzte 90 Tage';

  @override
  String get doctorReportNote =>
      'Das PDF wird auf Englisch erstellt, damit es sich leicht mit medizinischen Fachpersonen teilen lässt. Nichts verlässt dein Gerät, solange du dich nicht zum Teilen entscheidest.';

  @override
  String get doctorReportGenerate => 'Erstellen und teilen';

  @override
  String get settingsRowBackupTitle => 'Datensicherung';

  @override
  String get settingsRowBackupSub => 'Lokale Teilsicherung';

  @override
  String get settingsRowArchiveTitle => 'Archiv';

  @override
  String get settingsRowArchiveSub => 'Alle Monatsberichte';

  @override
  String get settingsSectionDiagnostics => 'DIAGNOSE';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnose';

  @override
  String get settingsRowDiagnosticsSub =>
      'Protokolle zum App-Zustand, Absturzberichte';

  @override
  String get settingsRowHealthLogsTitle => 'App-Zustandsprotokolle';

  @override
  String get settingsRowHealthLogsSub =>
      'Detailliertes Protokoll zum App-Zustand';

  @override
  String get settingsRowPrivacyTitle => 'Datenschutz';

  @override
  String get settingsRowPrivacySub =>
      'Datenkontrolle und optionale Absturzberichte';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String get settingsRowPrivacyPolicySub => 'Datennutzung, DSGVO, KVKK';

  @override
  String get settingsRowTermsTitle => 'Nutzungsbedingungen';

  @override
  String get settingsRowTermsSub => 'Dienstbedingungen, Abonnementregeln';

  @override
  String get settingsSectionAccountActions => 'KONTOAKTIONEN';

  @override
  String get settingsRowDeleteAccountTitle => 'Mein Konto dauerhaft löschen';

  @override
  String get settingsRowDeleteAccountSub =>
      'Fordert die Online-Löschung an und löscht die Daten dieses Kontos auf diesem Gerät.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Persönliches Lebensbetriebssystem mit Offline-Priorität.';

  @override
  String get settingsDeleteDialogTitle => 'Konto löschen';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'Wenn du dein Konto löschst, geschieht Folgendes:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• Die App bittet unseren Server, dein Online-Konto und deine synchronisierten Einträge zu löschen. Erst wenn der Server das Löschen bestätigt, löscht sie die Daten dieses Kontos auf diesem Gerät; der Gastbereich und andere Konten auf diesem Telefon bleiben. Hat sonst niemand Daten auf dem Telefon, wird alles darauf gelöscht und die App startet neu mit der Einrichtung. Kann die App das nicht prüfen, löscht sie nur die Daten dieses Kontos. Dateien aus älteren App-Versionen, die zu keinem Konto gehören, bleiben, solange noch jemand anderes das Telefon nutzt. Schlägt das Löschen fehl oder kann es nicht bestätigt werden, wird kein Eintrag auf diesem Gerät gelöscht (Schlüssel, die du selbst für externe Datendienste eingegeben hast, werden zuerst entfernt); du siehst, was noch da ist, und kannst es erneut versuchen.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Ein aktives Abonnement musst du zusätzlich separat im App Store/Play kündigen.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Diese Aktion lässt sich nicht rückgängig machen.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Gib zur Bestätigung unten „DELETE“ ein:';

  @override
  String get settingsCancelButton => 'Abbrechen';

  @override
  String get settingsDeleteAccountButton => 'Mein Konto löschen';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'Löschung des Online-Kontos nicht bestätigt';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'Die Daten auf diesem Gerät wurden entfernt. Die Löschung deines Online-Kontos und deiner Cloud-Daten konnte nicht bestätigt werden; sie könnten weiterhin vorhanden sein. Melde dich erneut an, um die Löschung anzufordern, oder kontaktiere den Support über die Angaben in der Datenschutzerklärung.';

  @override
  String get settingsAccountDeletedSnack =>
      'Dein Konto wurde gelöscht. Du wirst abgemeldet...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Konto konnte nicht gelöscht werden: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Schließen';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsDomainFinance => 'Finanzen';

  @override
  String get settingsDomainLife => 'Leben';

  @override
  String get settingsDomainHealth => 'Gesundheit';

  @override
  String get settingsDomainVehicle => 'Fahrzeug';

  @override
  String get settingsDomainCalendar => 'Kalender';

  @override
  String get settingsDomainEducation => 'Bildung';

  @override
  String get settingsMemoryHero => 'Was sich die KI merkt.';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count FAKTEN',
      one: '$count FAKT',
    );
    return '$_temp0 GESPEICHERT';
  }

  @override
  String get settingsMemoryComposerHint => 'Neue Information hinzufügen...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'Das Speichern konnte nicht bestätigt werden. Deine Eingabe wurde nicht geleert.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'Die Löschung konnte nicht bestätigt werden.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Ich speichere deine Notiz unverändert und ohne Kategorie.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Alle · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Gesundheit · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Finanzen · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Bildung · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Leben · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Fahrzeug · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'Dies sind deine gespeicherten Notizen. Du kannst sie hier hinzufügen oder entfernen.';

  @override
  String get settingsMemoryCategoriesTitle => 'Was das Gedächtnis lernen darf';

  @override
  String get settingsMemoryCategoriesSub =>
      'Aus deinen bestätigten Einträgen gelernt. Schaltest du eine Kategorie aus, wird das daraus Gelernte gelöscht.';

  @override
  String get settingsMemoryCategoryRelationships => 'Beziehungen';

  @override
  String get settingsMemoryLearning => 'Aus meinen Einträgen lernen';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Noch nicht beantwortet: Bis du es einschaltest, wird daraus nichts gelernt.';

  @override
  String get settingsMemoryReset => 'Gedächtnis zurücksetzen';

  @override
  String get settingsMemoryResetConfirm =>
      'Alles im Gedächtnis vergessen? Gelernte Muster kommen nicht von selbst zurück.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Aus deinen Einträgen gelernt · wird gelöscht, wenn diese Einträge gelöscht werden';

  @override
  String get mentorNoticeTitle => 'Dein Mentor';

  @override
  String get mentorNoticeBody =>
      'Es gibt eine Beobachtung aus deinen Einträgen. Öffne die App und sieh unter „Einblicke“ nach.';

  @override
  String get settingsMentorNoticeTitle => 'Mentor-Hinweis';

  @override
  String get settingsMentorNoticeSub =>
      'Eine kurze Notiz, wenn es eine Beobachtung aus deinen bestätigten Einträgen gibt. Die Beobachtung und ihre Quelle liest du in der App. Ohne Grundlage wird nichts gesendet. Wenn du „Täglich“ gewählt und eine Routine-Erinnerung hast, kommt sie darin statt separat.';

  @override
  String get settingsMentorNoticeDaily => 'Täglich';

  @override
  String get settingsMentorNoticeWeekly => 'Wöchentlich';

  @override
  String get settingsMentorNoticeOff => 'Aus';

  @override
  String get mentorAskSectionLabel => 'FRAG DEINE EINTRÄGE';

  @override
  String get mentorAskHelper =>
      'Antworten stammen nur aus bestätigten Einträgen, mit Quelle darunter. Funktioniert offline.';

  @override
  String get mentorAskHint => 'z. B. wie läuft mein Schlaf?';

  @override
  String get mentorAskButton => 'Fragen';

  @override
  String mentorAnswerMetric(
    String label,
    String recent,
    int recentDays,
    String baseline,
    int baselineDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      recentDays,
      locale: localeName,
      other: '$recentDays Tage',
      one: '$recentDays Tag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays Tage',
      one: '$baselineDays Tag',
    );
    return '$label: im Schnitt $recent in den letzten 7 Tagen ($_temp0), $baseline in den 30 Tagen davor ($_temp1).';
  }

  @override
  String mentorAnswerMetricRecentOnly(
    String label,
    String recent,
    int recentDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      recentDays,
      locale: localeName,
      other: '$recentDays Tage',
      one: '$recentDays Tag',
    );
    return '$label: im Schnitt $recent in den letzten 7 Tagen ($_temp0); nichts Früheres zum Vergleich.';
  }

  @override
  String mentorAnswerMetricBaselineOnly(
    String label,
    String baseline,
    int baselineDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays Tage',
      one: '$baselineDays Tag',
    );
    return '$label: keine Einträge in den letzten 7 Tagen; im Schnitt $baseline in den 30 Tagen davor ($_temp0).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: keine Einträge in den letzten 37 Tagen.';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'Quelle: $_temp0 deiner Einträge. Ein Muster ist keine Ursache.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'Ich konnte die Frage keinem Eintrag zuordnen. Einträge gibt es für: $list.';
  }

  @override
  String get mentorAnswerNoRecords =>
      'Noch keine Einträge, aus denen ich antworten kann.';

  @override
  String get peopleSuggestLabel =>
      'Mit einer Personenkarte verknüpfen (optional)';

  @override
  String get peopleTitle => 'Personen';

  @override
  String get peopleSettingsSub => 'Personenkarten, nur auf diesem Gerät';

  @override
  String get peopleIntro =>
      'Wenn du über jemanden schreibst, kannst du die Person im Bestätigungsfenster mit einer Karte verknüpfen. Karten bleiben auf diesem Gerät und werden nie gesendet.';

  @override
  String get peopleEmpty => 'Noch keine Personenkarten.';

  @override
  String get peopleOff =>
      'Beziehungen sind in den Gedächtnis-Einstellungen ausgeschaltet. Personenkarten sind ausgeblendet und es werden keine Namen vorgeschlagen.';

  @override
  String peopleMentionCount(int count) {
    return 'Erwähnungen: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Zuletzt: $date';
  }

  @override
  String get peopleDeleteTitle => 'Diese Karte löschen?';

  @override
  String get peopleDeleteBody =>
      'Die Karte und ihre Verknüpfungen werden entfernt. Deine Notizen bleiben.';

  @override
  String get relatedRecordsTitle => 'Verwandte Einträge';

  @override
  String onThisDayTitle(String date) {
    return 'HEUTE VOR EINEM JAHR · $date';
  }

  @override
  String get onThisDaySource =>
      'Quelle: deine bestätigten Einträge von diesem Tag.';

  @override
  String get onThisDayShowFeelings => 'Zeigen, wie es mir an dem Tag ging';

  @override
  String memoryAddedLine(String sentence) {
    return 'Zum Gedächtnis hinzugefügt: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Rückgängig';

  @override
  String memoryProposalLine(String sentence) {
    return 'Im Gedächtnis behalten? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Behalten';

  @override
  String get memoryProposalNo => 'Nein';

  @override
  String get memoryFactPending =>
      'Vorgeschlagen, erst im Gedächtnis, wenn du es behältst';

  @override
  String get memoryFactUnsupported =>
      'Die Zahlen tragen das nicht mehr · nicht verwendet';

  @override
  String get memoryFactKept =>
      'Aus deinen Einträgen gelernt · im Gedächtnis, du kannst es hier löschen';

  @override
  String get memoryChatKnowsNothing =>
      'Ich habe noch nichts über dich gelernt.';

  @override
  String get memoryChatKnows => 'Das weiß ich über dich:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'Das vergessen? „$fact“';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return '„$fact“ in „$words“ ändern?';
  }

  @override
  String get memoryChatChoose => 'Mehrere Einträge passen. Welchen meinst du?';

  @override
  String get memoryChatDone =>
      'Erledigt. Die Änderung steht auf dem Gedächtnis-Bildschirm.';

  @override
  String get memoryChatNotFound =>
      'Nichts, was ich weiß, passt zu diesen Worten. Nichts wurde geändert.';

  @override
  String get memoryChatFailed =>
      'Das konnte nicht gespeichert werden. Nichts wurde geändert.';

  @override
  String get memoryChatUnchanged => 'In Ordnung, nichts wurde geändert.';

  @override
  String get memoryChatForget => 'Vergessen';

  @override
  String get memoryChatChange => 'Ändern';

  @override
  String get settingsMentorSaveButton => 'Stil wählen';

  @override
  String get settingsMentorSectionLabel => 'MENTOR-PERSÖNLICHKEIT';

  @override
  String get settingsMentorIntroQuote =>
      'Wähle einen Ton. Die Beispiele unten zeigen die einzelnen Stile.';

  @override
  String get settingsMentorPersonaCalmName => 'Ruhiger Coach';

  @override
  String get settingsMentorPersonaToughName => 'Strenger Coach';

  @override
  String get settingsMentorPersonaStoicName => 'Stoischer Weiser';

  @override
  String get settingsMentorFooter =>
      'Tippe auf einen Stil, um ihn auszuwählen. Du kannst deine Auswahl hier ändern.';

  @override
  String get settingsProfileAppBarTitle => 'Profil';

  @override
  String get settingsProfileSectionPersonal => 'Persönliche Angaben';

  @override
  String get settingsProfileFieldFullName => 'Vollständiger Name';

  @override
  String get settingsProfileFieldEmail => 'E-Mail';

  @override
  String get settingsProfileFieldBirthDate => 'Geburtsdatum';

  @override
  String get settingsProfileFieldGender => 'Geschlecht';

  @override
  String get settingsProfileFieldHeight => 'Größe (cm)';

  @override
  String get settingsProfileFieldWeight => 'Gewicht (kg)';

  @override
  String get settingsProfileGenderMale => 'Männlich';

  @override
  String get settingsProfileGenderFemale => 'Weiblich';

  @override
  String get settingsProfileGenderOther => 'Andere';

  @override
  String get settingsProfileFieldBloodType => 'Blutgruppe';

  @override
  String get settingsProfileFieldChronicDiseases => 'Chronische Erkrankungen';

  @override
  String get settingsProfileFieldAllergies => 'Allergien';

  @override
  String get settingsProfileAllergiesHint => 'Mit Kommas trennen';

  @override
  String get settingsProfileSectionGoals => 'Ziele';

  @override
  String get settingsProfileGoalDailyCalories => 'Tägliche Kalorien';

  @override
  String get settingsProfileGoalDailyWater => 'Tägliche Wassermenge';

  @override
  String get settingsProfileGoalSleep => 'Schlafziel';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Wöchentliche Bewegung';

  @override
  String get settingsProfileGoalMonthlySavings => 'Monatlicher Sparbetrag';

  @override
  String get settingsProfileGoalYearlyReading => 'Jährliches Leseziel';

  @override
  String get settingsProfileUnitHours => 'Stunden';

  @override
  String get settingsProfileUnitDays => 'Tage';

  @override
  String get settingsProfileUnitBooks => 'Bücher';

  @override
  String get settingsProfileSectionPreferences => 'Präferenzen';

  @override
  String get settingsProfileFieldLanguage => 'Sprache';

  @override
  String get settingsProfileFieldTheme => 'Darstellung';

  @override
  String get settingsProfileUpdateButton => 'Profil aktualisieren';

  @override
  String get settingsProfileUpdatedSnack => 'Profil aktualisiert';

  @override
  String get todayDomainFinance => 'Finanzen';

  @override
  String get todayDomainEducation => 'Bildung';

  @override
  String get todayDomainLife => 'Leben';

  @override
  String get todayDomainVehicle => 'Fahrzeug';

  @override
  String get todayGreetingMorning => 'Guten Morgen';

  @override
  String get todayGreetingAfternoon => 'Guten Tag';

  @override
  String get todayGreetingEvening => 'Guten Abend';

  @override
  String get todayGreetingNight => 'Gute Nacht';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0';
  }

  @override
  String get todaySectionQuickAdd => 'SCHNELL HINZUFÜGEN';

  @override
  String get todayQuickChipWeight => '+ Gewicht';

  @override
  String get todayQuickChipMeal => '+ Mahlzeit';

  @override
  String get todayQuickChipTransaction => '+ Buchung';

  @override
  String get todayQuickChipPomodoro => '+ Pomodoro';

  @override
  String get todayQuickChipMood => '+ Stimmung';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'TAGEBUCH';

  @override
  String get todayJournalHint => 'Was beschäftigt dich heute?';

  @override
  String get todayJournalSave => 'Speichern →';

  @override
  String get todayJournalDefaultTitle => 'Tagebuch';

  @override
  String get todayMonthJanuary => 'Januar';

  @override
  String get todayMonthFebruary => 'Februar';

  @override
  String get todayMonthMarch => 'März';

  @override
  String get todayMonthApril => 'April';

  @override
  String get todayMonthMay => 'Mai';

  @override
  String get todayMonthJune => 'Juni';

  @override
  String get todayMonthJuly => 'Juli';

  @override
  String get todayMonthAugust => 'August';

  @override
  String get todayMonthSeptember => 'September';

  @override
  String get todayMonthOctober => 'Oktober';

  @override
  String get todayMonthNovember => 'November';

  @override
  String get todayMonthDecember => 'Dezember';

  @override
  String get todayWeekdayMonday => 'Montag';

  @override
  String get todayWeekdayTuesday => 'Dienstag';

  @override
  String get todayWeekdayWednesday => 'Mittwoch';

  @override
  String get todayWeekdayThursday => 'Donnerstag';

  @override
  String get todayWeekdayFriday => 'Freitag';

  @override
  String get todayWeekdaySaturday => 'Samstag';

  @override
  String get todayWeekdaySunday => 'Sonntag';

  @override
  String get todayWeekdayShortMon => 'Mo';

  @override
  String get todayWeekdayShortTue => 'Di';

  @override
  String get todayWeekdayShortWed => 'Mi';

  @override
  String get todayWeekdayShortThu => 'Do';

  @override
  String get todayWeekdayShortFri => 'Fr';

  @override
  String get todayWeekdayShortSat => 'Sa';

  @override
  String get todayWeekdayShortSun => 'So';

  @override
  String get todayTabToday => 'Heute';

  @override
  String get todayTabAreas => 'Entdecken';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bereiche',
      one: '$count Bereich',
    );
    return '$_temp0';
  }

  @override
  String get discoverAskInChat => 'Im Chat fragen';

  @override
  String get discoverNotMedical => 'Das ist keine medizinische Beratung.';

  @override
  String get discoverNotInvestment => 'Keine Anlageberatung.';

  @override
  String get discoverLensesTitle => 'Blickwinkel entdecken';

  @override
  String get discoverLensEducationWorkTitle => 'Bildung & Arbeit';

  @override
  String get discoverLensLifeQuestion => 'Ziele, Routinen, wichtige Termine';

  @override
  String get discoverLensFinanceQuestion =>
      'Wohin fließt dein Geld in den nächsten 30 Tagen?';

  @override
  String get discoverLensHealthQuestion =>
      'Nur die Gesundheitssignale, die du aktivierst';

  @override
  String get discoverLensEducationWorkQuestion => 'Dein Fokus- und Lernplan';

  @override
  String get discoverLensAssetsQuestion => 'Garantien, Policen und Wartung';

  @override
  String get todayTabInsights => 'Erkenntnisse';

  @override
  String get todayTabMe => 'Ich';

  @override
  String get todayHowComputedHeader => 'SO WIRD ES BERECHNET';

  @override
  String get todaySleepTitle => 'Schlaf';

  @override
  String get todaySleepManualEntryHeader => 'SCHLAF MANUELL ERFASSEN';

  @override
  String get todaySleepBedtime => 'Zubettgehzeit';

  @override
  String get todaySleepWaketime => 'Aufwachzeit';

  @override
  String get todaySleepSol => 'Einschlaflatenz (SOL)';

  @override
  String get todaySleepWaso => 'Nächtliche Wachzeit (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count Min.';
  }

  @override
  String get todaySleepSave => 'Schlafdaten speichern';

  @override
  String get todaySaved => 'Gespeichert';

  @override
  String get todaySectionLast7Days => 'LETZTE 7 TAGE';

  @override
  String get todayStressTitle => 'Stress';

  @override
  String get todayStressFactorBreakdownHeader =>
      'AUFSCHLÜSSELUNG NACH FAKTOREN';

  @override
  String get todayStressManualInputsHeader => 'MANUELLE EINGABEN (OPTIONAL)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'Ruheherzfrequenz (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0–100)';

  @override
  String get todayStressSave => 'Stresswert speichern';

  @override
  String get todayStressFactorDefaultSuffix => ' (Standard)';

  @override
  String get todayDietTitle => 'Ernährung';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return 'Noch $kcal kcal';
  }

  @override
  String get todayDietCustomFoodHeader => 'EIGENES LEBENSMITTEL HINZUFÜGEN';

  @override
  String get todayDietFoodNameHint => 'Lebensmittelname';

  @override
  String get todayAddButton => 'Hinzufügen';

  @override
  String get todayHydrationGoalTitle => 'Tägliches Wasserziel';

  @override
  String get todayHydrationTitle => 'Flüssigkeitszufuhr';

  @override
  String get todaySectionQuickAddShort => 'SCHNELL HINZUFÜGEN';

  @override
  String get todayHydrationCustomMlHint => 'Eigene ml-Menge';

  @override
  String get todayHydrationTodaysLogHeader => 'HEUTIGE EINTRÄGE';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'Noch keine Einträge.';

  @override
  String get todayMedsTitle => 'Medikamente und Nahrungsergänzung';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total eingenommen';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count verbleibend';
  }

  @override
  String get todayMedsGroupMeds => 'MEDIKAMENTE';

  @override
  String get todayMedsGroupSupplements => 'NAHRUNGSERGÄNZUNG';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'HEUTE VERPASST ($count)';
  }

  @override
  String get todayMedsTaken => 'Eingenommen';

  @override
  String get todayMedsTapToTake => 'Zum Einnehmen tippen';

  @override
  String get todayMoodTitle => 'Stimmungserfassung';

  @override
  String get todayMoodEnergyLevel => 'Energieniveau';

  @override
  String get todayMoodAnxietyLevel => 'Angstniveau';

  @override
  String get todayMoodEmotionsHeader => 'GEFÜHLE';

  @override
  String get todayMoodStressTriggersHeader => 'STRESSAUSLÖSER';

  @override
  String get todayMoodGratitudeHeader => 'WOFÜR BIST DU HEUTE DANKBAR?';

  @override
  String get todayMoodGratitudeHint => 'Deine Dankbarkeitsnotiz...';

  @override
  String get todayMoodJournalNoteHeader => 'TAGEBUCHNOTIZ';

  @override
  String get todayMoodJournalNoteHint => 'Wie war dein Tag...';

  @override
  String get todayMoodSelectorHeader => 'WIE FÜHLST DU DICH HEUTE?';

  @override
  String get todayMoodLabelVeryBad => 'Sehr schlecht';

  @override
  String get todayMoodLabelBad => 'Schlecht';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'Gut';

  @override
  String get todayMoodLabelVeryGood => 'Sehr gut';

  @override
  String get todayMoodSavedSnack => 'Deine Stimmung wurde gespeichert';

  @override
  String get todaySaveButton => 'Speichern';

  @override
  String get todayCardioTitle => 'Ausdauertraining';

  @override
  String get todayCardioCustomMinutesHint => 'Eigene Minutenzahl';

  @override
  String get todaySaveButtonAlt => 'Speichern';

  @override
  String get todayWorkoutTitle => 'Training';

  @override
  String get todayWorkoutRestDay => 'Ruhetag — kein Training.';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Sätze',
      one: '$total Satz',
    );
    return '$done/$_temp0 abgeschlossen';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Satz $number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wiederholungen',
      one: '$count Wiederholung',
    );
    return '$_temp0';
  }

  @override
  String get todayStretchTitle => 'Dehnen und Beweglichkeit';

  @override
  String get todayLifestyleTitle => 'Lebensstiltagebuch';

  @override
  String get todayLifestyleCaffeine => 'Koffein';

  @override
  String get todayLifestyleCaffeineSub => 'heutige Tassen';

  @override
  String get todayLifestyleAlcohol => 'Alkohol';

  @override
  String get todayLifestyleAlcoholSub => 'heutige Einheiten';

  @override
  String get todayLifestyleScreenTime => 'Bildschirmzeit';

  @override
  String get todayLifestyleOutdoorTime => 'Zeit im Freien';

  @override
  String get todayLifestyleSocial => 'Soziale Kontakte';

  @override
  String get todayLifestyleSocialSub => 'bedeutungsvolle Begegnungen';

  @override
  String get todayLifestyleStressLevel => 'Stressniveau';

  @override
  String get todayLifestyleStressCalm => 'Ruhig';

  @override
  String get todayLifestyleStressMax => 'Max.';

  @override
  String get todayLifestyleNotes => 'Notizen';

  @override
  String get todayLifestyleNotesHint => 'Etwas Bemerkenswertes heute...';

  @override
  String get todayLifestyleSave => 'Tagebuch speichern';

  @override
  String get todayLifestyleSavedSnack => 'Lebensstiltagebuch gespeichert';

  @override
  String authResetLinkSent(Object email) {
    return 'Wenn ein Konto $email nutzt, ist ein Link zum Zurücksetzen unterwegs.';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Wert ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Bildung · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent % · Limit überschritten';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other:
          '$habitCount Gewohnheiten aktiv · Serie von $streak Tagen mit Einträgen',
      one: '1 Gewohnheit aktiv · Serie von $streak Tagen mit Einträgen',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total heute abgeschlossen';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks Wochen',
      one: '$weeks Woche',
    );
    return 'Noch $_temp0';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Priorität $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Möchtest du das Ziel „$title“ wirklich löschen?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · Zyklus $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'Zyklus $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '„Bei deinem aktuellen Tempo — also vierteljährlichem DCA und 38 % Sparquote — bist du mit $age frei.“';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years Jahren',
      one: '$years Jahr',
    );
    return 'in $_temp0 · 4 % sichere Entnahmerate';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'Programm $title gestartet';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Leben · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Absätze sind',
      one: '$count Absatz ist',
    );
    return '„Du hast sie im Dezember 2025 geschrieben und in den letzten 4 Monaten 3-mal gelesen. $_temp0 noch unverändert.“';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'HEUTIGE EINTRÄGE ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$value $unit • $_temp0';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Wert: $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '$count Element',
    );
    return '$_temp0';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    int total,
    Object consistency,
    Object missedSuffix,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Tage',
      one: '$total Tag',
    );
    return 'Dein Weg mit „$programName“ ist abgeschlossen. Du hast $completed/$_temp0 abgehakt ($consistency % Regelmäßigkeit)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays Tage',
      one: '$missedDays Tag',
    );
    return ' · du hast $_temp0 verpasst';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Woche $week ist geschafft, und du hast fast jeden Tag abgehakt ($days/7). Du findest in den Rhythmus von „$program“ — vergiss nicht, wie schwer sich das früher angefühlt hat. Letzte Woche erschien es vielleicht noch weit weg; jetzt wird es zur Gewohnheit. Dieses Tempo ist wunderbar.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Du hast in Woche $week an $days/7 Tagen den Schritt gemacht. Körper und Geist passen sich an — du liegst über der Hälfte, und das ist ein nachhaltiges Tempo. Was hatten die Tage gemeinsam, an denen du dabeigeblieben bist? Versuche, dieses Umfeld nächste Woche zu bewahren.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 in Woche $week. Das ist nicht wenig — es ist mehr als null. Mach dir wegen der verpassten Tage keine Vorwürfe; es liegt nicht an Faulheit, sondern an einem fehlenden Auslöser oder zu hoher Schwierigkeit. Verkleinere einen Schritt: Versuche zum Beispiel 3 statt 10 Minuten. Beginne nächste Woche.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'Woche $week ist vorbei. Es hat sich noch nicht gefestigt, und das ist okay. Die meisten fallen am Anfang hin, stehen auf und versuchen es erneut. Das Programm wartet nicht auf dich — du kannst jederzeit wieder mit Tag 1 anfangen. Was hat diese Woche gefehlt? Ändere das und kehre zum Programm zurück.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Täglich um $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$name · $_temp0-mal in den letzten 30 Tagen';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen',
      one: '$count Routine',
    );
    return '✓ $_temp0 anhand von Gesundheitsdaten abgeschlossen.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ „$name“ für heute abgeschlossen';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Routinen',
      one: '$total Routine',
    );
    return '$_temp0 gespeichert';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · aus einer Vorlage oder selbst erstellt';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown angezeigt';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '„$name“ wird gelöscht. Diese Aktion lässt sich nicht rückgängig machen.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Erinnerung um $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ „$name“ aktualisiert';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Routine „$name“ erstellt';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Ende: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Ziel: $target · Was hast du heute gemacht?';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Expertenentwürfe',
      one: '$count Expertenentwurf',
    );
    return '$_temp0 · wählen → anpassen → nutzen';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorlagen',
      one: '$count Vorlage',
    );
    return '$_temp0';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte',
      one: '$count Schritt',
    );
    return '$_temp0';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Vorlage';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '$count Element',
    );
    return '$_temp0';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Anpassung von „$title“ demnächst verfügbar';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Keine Ergebnisse für „$query“';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '„E-Mail und Passwort sind erforderlich.“';

  @override
  String get authErrorPasswordPolicy =>
      '„Das Passwort erfüllt die Sicherheitsanforderungen nicht.“';

  @override
  String get authConfirmEmailNotice =>
      '„Prüfe deine E-Mails — bestätige dein Konto.“';

  @override
  String get authErrorCredentialsMismatch =>
      '„E-Mail oder Passwort stimmen nicht. Möchtest du es erneut versuchen?“';

  @override
  String get authForgotPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get authForgotPasswordBody =>
      'Ein Link zum Zurücksetzen wird an deine E-Mail-Adresse gesendet.';

  @override
  String get authEmailHint => 'E-Mail';

  @override
  String get authCancel => 'Abbrechen';

  @override
  String get authSend => 'Senden';

  @override
  String get authErrorValidEmailRequired =>
      '„Eine gültige E-Mail-Adresse ist erforderlich.“';

  @override
  String get authWelcomeTitle => 'Willkommen bei\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '„Deine Daten gehören dir.“';

  @override
  String get authEmailLabel => 'E-MAIL';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'PASSWORT';

  @override
  String get authForgotPasswordLink => 'Passwort vergessen';

  @override
  String get authPasswordMinHint => 'mindestens 8 Zeichen';

  @override
  String get authPasswordRuleMinLength => 'Mindestens 8 Zeichen';

  @override
  String get authPasswordRuleUppercase => 'Mindestens 1 Großbuchstabe';

  @override
  String get authPasswordRuleLowercase => 'Mindestens 1 Kleinbuchstabe';

  @override
  String get authPasswordRuleDigit => 'Mindestens 1 Ziffer';

  @override
  String get authPasswordRuleSpecial =>
      'Mindestens 1 Sonderzeichen (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Mit dieser E-Mail-Adresse besteht möglicherweise schon ein Konto. Melde dich an oder setze dein Passwort zurück.';

  @override
  String get authErrorLabel => 'FEHLER';

  @override
  String get authCreateAccount => 'Konto erstellen';

  @override
  String get authSignIn => 'Anmelden';

  @override
  String get authLegalPrefix => 'Wenn du fortfährst, akzeptierst du die ';

  @override
  String get authTermsOfUse => 'Nutzungsbedingungen';

  @override
  String get authLegalAnd => ' und die ';

  @override
  String get authPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Anmelden';

  @override
  String get authSignUpTab => 'Registrieren';

  @override
  String get routinesDeleteConfirmTitle => 'Routine löschen?';

  @override
  String get routinesDeleteCancel => 'Abbrechen';

  @override
  String get routinesDeleteConfirmButton => 'Löschen';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ „$name“ heute abgeschlossen';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '„$name“ gelöscht';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ „$name“ abgeschlossen';
  }

  @override
  String get routineReminderChannelName => 'Routine-Erinnerungen';

  @override
  String get routineReminderChannelDesc =>
      'Tägliche Erinnerungen an deine Routinen';

  @override
  String get routineReminderTitle => 'Zeit für eine Routine';

  @override
  String get routineReminderBodyCalm =>
      'Ein sanfter Anstoß: Deine Routine wartet — sobald du bereit bist.';

  @override
  String get routineReminderBodyTough =>
      'Keine Ausreden. Erledige deine heutige Routine — jetzt.';

  @override
  String get routineReminderBodyStoic =>
      'Was du beeinflussen kannst: diese Routine. Kümmere dich darum.';

  @override
  String get routineReminderActionDone => 'Erledigt';

  @override
  String get logEditTopBarLabel => 'Eintrag · Bearbeiten';

  @override
  String get logEditTitle => 'Täglicher Check-in';

  @override
  String get logEditSearchHint => 'Kategorie suchen';

  @override
  String get logEditNoValueYet => 'Noch kein Wert';

  @override
  String get logEditNoRecordsYet => 'Noch keine Einträge';

  @override
  String get logEditSaveButton => 'Speichern';

  @override
  String get logEditCancelButton => 'Abbrechen';

  @override
  String get logEditTextLabel => 'Text';

  @override
  String get lifeMilestoneCancelButton => 'Abbrechen';

  @override
  String get lifeMilestoneAddButton => 'Hinzufügen';

  @override
  String get healthBodyLastMeasurementMeta =>
      'LETZTE MESSUNG · HEUTE MORGEN 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'LETZTE AKTUALISIERUNG · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Wert';

  @override
  String get healthBloodworkSaveButton => 'Speichern';

  @override
  String get financeBudgetMonthHeader => 'DIESEN MONAT · APRIL';

  @override
  String get financeSubsRoleTagFinance => 'FINANZEN';

  @override
  String get financeSubsSectionActive => 'AKTIV · 5';

  @override
  String get financeSubsSectionUnused => 'UNGENUTZT · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Leben einrichten';

  @override
  String get onboardingFlowSkip => 'Überspringen';

  @override
  String get onboardingFlowNext => 'Weiter';

  @override
  String get onboardingFlowBuilding => 'Wird erstellt...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Wer möchtest du sein?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Beschreibe den Menschen, der du werden möchtest.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'z. B. Ein disziplinierter, finanziell unabhängiger kreativer Mensch, der nach eigenen Vorstellungen lebt.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'IDENTITÄTSSCHLAGWÖRTER';

  @override
  String get onboardingFlowLifeDomainTitle => 'Prioritäten im Leben';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Bewerte, wie wichtig jeder Bereich in deinem Leben ist (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Gesundheit';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finanzen';

  @override
  String get onboardingFlowLifeDomainEducation => 'Bildung';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Beziehungen';

  @override
  String get onboardingFlowLifeDomainMindset => 'Denkweise';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Freiheit';

  @override
  String get onboardingFlowLifeVisionTitle => 'Langfristige Vision';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Füge Ziele für verschiedene Zeithorizonte hinzu.';

  @override
  String get onboardingFlowLifeAddGoal => 'Ziel hinzufügen';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Zeithorizont';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Titel';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Messbares Ziel';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'z. B. 100.000 \$ Nettovermögen';

  @override
  String get onboardingFlowCancel => 'Abbrechen';

  @override
  String get onboardingFlowAdd => 'Hinzufügen';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Strategische Richtung';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'Was leitet deine Entscheidungen in diesem Jahr?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'HAUPTFOKUS DIESES JAHR';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'z. B. Finanzielle Unabhängigkeit durch mein Start-up aufbauen';

  @override
  String get onboardingFlowLifeChangeLabel => 'WAS SICH ÄNDERN MUSS';

  @override
  String get onboardingFlowLifeChangeHint =>
      'z. B. Konzentrierte Arbeit nicht länger aufschieben';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Regel zur Werteausrichtung';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Wann soll ein Tag als mit deinen Zielen im Einklang gelten?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Mindestens 1 kritische Aufgabe abschließen';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Mindestens 3 produktive Stunden erfassen';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Meiner täglichen Routine folgen';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Eigene Regel';

  @override
  String get onboardingFlowLifeFinishButton =>
      'Einrichtung des Lebensbereichs abschließen';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Bildung einrichten';

  @override
  String get onboardingFlowEducationFocusTitle => 'Aktueller Fokus';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Was ist gerade dein wichtigstes Bildungs- oder Berufsziel?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSITÄT';

  @override
  String get onboardingFlowEducationFocusExam => 'PRÜFUNG';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'BERUFSWECHSEL';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'KOMPETENZAUFBAU';

  @override
  String get onboardingFlowEducationInterestTagsLabel =>
      'Interessenschlagwörter';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Wochenziel';

  @override
  String get onboardingFlowEducationItemsTitle => 'Lernthemen';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Füge Kurse, Bücher oder Projekte hinzu, an denen du gerade arbeitest.';

  @override
  String get onboardingFlowEducationAddItem => 'Thema hinzufügen';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'z. B. Analysis 101, Python-Bootcamp';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Wöchentliche Verfügbarkeit';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'An welchen Tagen kannst du lernen?';

  @override
  String get onboardingFlowDayMonday => 'Montag';

  @override
  String get onboardingFlowDayTuesday => 'Dienstag';

  @override
  String get onboardingFlowDayWednesday => 'Mittwoch';

  @override
  String get onboardingFlowDayThursday => 'Donnerstag';

  @override
  String get onboardingFlowDayFriday => 'Freitag';

  @override
  String get onboardingFlowDaySaturday => 'Samstag';

  @override
  String get onboardingFlowDaySunday => 'Sonntag';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Zeitplan erstellen';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Wir haben deine wöchentlichen Minuten gleichmäßig verteilt. Passe sie bei Bedarf an.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Noch kein Zeitplan erstellt.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Prüfen und erstellen';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Deine Lernumgebung ist bereit.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Fokus';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Aktive Themen';

  @override
  String get onboardingFlowEducationFinishButton => 'Einrichtung abschließen';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Aktueller Wert (\$)';

  @override
  String get templatesLibraryTitle => 'Vorlagenbibliothek';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Vorlagen · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Routine von Grund auf';

  @override
  String get templatesReadyHeading => 'Fertige Vorlagen';

  @override
  String get templatesRecommendCta =>
      'Du weißt nicht, wo du anfangen sollst? Ich schlage dir einen wissenschaftlich gestützten Einstieg vor.';

  @override
  String get templatesSearchHint => 'Vorlagen suchen...';

  @override
  String get templatesDomainAll => 'Alle';

  @override
  String get templatesNoMatch => 'Keine passenden Vorlagen';

  @override
  String get templatesNotFoundTitle => 'Vorlage nicht gefunden';

  @override
  String get templatesNotFoundHeading => 'Diese Vorlage existiert nicht';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'BESCHREIBUNG';

  @override
  String get templatesSectionWhy => 'WARUM DIESE VORLAGE?';

  @override
  String get templatesSectionContents => 'INHALTE';

  @override
  String get templatesSectionEvidence => 'WISSENSCHAFTLICHE GRUNDLAGE';

  @override
  String get templatesUseCta => 'Diese Vorlage nutzen';

  @override
  String get templatesCustomizeFirst => 'Zuerst anpassen';

  @override
  String get templatesStartStepByStep => 'Schritt für Schritt starten';

  @override
  String templatesAddedToList(Object title) {
    return '✓ „$title“ zu deiner Routinenliste hinzugefügt';
  }

  @override
  String get templatesPlayerTitle => 'Schritt für Schritt';

  @override
  String get templatesNoSteps => 'Diese Vorlage hat keine Schritte';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'SCHRITT $number';
  }

  @override
  String get templatesBack => 'Zurück';

  @override
  String get templatesFinishAddRoutine =>
      'Abschließen und zur Routine hinzufügen';

  @override
  String get templatesNextStep => 'Nächster Schritt';

  @override
  String get templatesUniversalTitle => 'Bibliothek';

  @override
  String get templatesUniversalSearchHint =>
      'Vorlagen, Übersichten, Protokolle suchen…';

  @override
  String get templatesUniversalEmptyCategory =>
      'Keine Inhalte in dieser Kategorie';

  @override
  String get categoriesTitle => 'Kategorien';

  @override
  String get categoriesArchive => 'Archiv';

  @override
  String get categoriesEmptyTitle => 'Noch keine Kategorien';

  @override
  String get categoriesEmptyMessage =>
      'Füge deine erste Kategorie hinzu, um anzufangen.';

  @override
  String get categoriesSearchHint => 'Kategorien suchen';

  @override
  String get categoriesNoMatchTitle => 'Kein Treffer';

  @override
  String get categoriesNoMatchMessage => 'Versuche eine andere Suche.';

  @override
  String get categoriesInactive => 'Inaktiv';

  @override
  String get categoriesBuiltIn => 'Integriert';

  @override
  String get categoriesUnarchived => 'Kategorie aus dem Archiv geholt';

  @override
  String get categoriesArchived => 'Kategorie archiviert';

  @override
  String get categoriesActionFailed => 'Aktion fehlgeschlagen';

  @override
  String get categoriesLoadFailedTitle =>
      'Kategorien konnten nicht geladen werden';

  @override
  String get categoriesTryAgain => 'Bitte versuche es erneut.';

  @override
  String get categoriesNewCategory => 'Neue Kategorie';

  @override
  String get categoriesFieldTitle => 'Titel';

  @override
  String get categoriesFieldType => 'Typ';

  @override
  String get categoriesTypeBoolean => 'Boolesch (erledigt / nicht erledigt)';

  @override
  String get categoriesTypeNumeric => 'Numerisch (kg, Min., ₺, Anzahl)';

  @override
  String get categoriesTypeText => 'Text';

  @override
  String get categoriesTypeScale => 'Skala (1–10, 0–5)';

  @override
  String get categoriesFieldUnit => 'Einheit';

  @override
  String get categoriesFieldMin => 'Min.';

  @override
  String get categoriesFieldMax => 'Max.';

  @override
  String get categoriesFieldColor => 'Farbe';

  @override
  String get categoriesFieldIcon => 'Symbol';

  @override
  String get categoriesCancel => 'Abbrechen';

  @override
  String get categoriesCreate => 'Erstellen';

  @override
  String get categoriesNameRequired => 'Name ist erforderlich';

  @override
  String get categoriesNameTaken => 'Name wird bereits verwendet';

  @override
  String get categoriesCreated => 'Kategorie erstellt';

  @override
  String get categoriesCreateFailed => 'Kategorie konnte nicht erstellt werden';

  @override
  String get categoriesTypeShortBoolean => 'Boolesch';

  @override
  String get categoriesTypeShortScale => 'Skala';

  @override
  String get categoriesTypeShortNumeric => 'Numerisch';

  @override
  String get categoriesDetailFallback => 'Kategorie';

  @override
  String get categoriesNotFound => 'Kategorie nicht gefunden';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Kategorie · $title';
  }

  @override
  String get categoriesSectionDetails => 'Details';

  @override
  String get categoriesActive => 'Aktiv';

  @override
  String get categoriesSave => 'Speichern';

  @override
  String get categoriesSectionLogs => 'Protokolleinträge';

  @override
  String get categoriesNoEntries => 'Noch keine Einträge.';

  @override
  String get categoriesSectionPlans => 'Pläne';

  @override
  String get categoriesAddPlan => 'Plan hinzufügen';

  @override
  String get categoriesNoPlans => 'Noch keine Pläne.';

  @override
  String get categoriesYes => 'Ja';

  @override
  String get categoriesNo => 'Nein';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Quelle: $source';
  }

  @override
  String get categoriesFilterAll => 'Alle';

  @override
  String get categoriesCadenceDaily => 'Täglich';

  @override
  String get categoriesCadenceWeekly => 'Wöchentlich';

  @override
  String get categoriesCadenceMonthly => 'Monatlich';

  @override
  String get categoriesCadenceYearly => 'Jährlich';

  @override
  String get categoriesFilterWithNotes => 'Mit Notizen';

  @override
  String get categoriesFilterRecent => 'Zuletzt';

  @override
  String get categoriesFilter7d => '7 T.';

  @override
  String get categoriesFilter30d => '30 T.';

  @override
  String get categoriesFilter90d => '90 T.';

  @override
  String get categoriesSummaryCount => 'Einträge';

  @override
  String get categoriesSummaryTotal => 'Gesamt';

  @override
  String get categoriesSummaryAvg => 'Durchschn.';

  @override
  String get categoriesNewEntry => 'Neuer Eintrag';

  @override
  String get categoriesEditEntry => 'Eintrag bearbeiten';

  @override
  String get categoriesPickDate => 'Datum wählen';

  @override
  String get categoriesCompleted => 'Abgeschlossen';

  @override
  String get categoriesFieldNote => 'Notiz';

  @override
  String get categoriesFieldSource => 'Quelle';

  @override
  String get categoriesDeleteConfirmTitle => 'Kategorie löschen?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Alle Einträge dieser Kategorie werden gelöscht.';

  @override
  String get categoriesDelete => 'Löschen';

  @override
  String get categoriesNewPlan => 'Neuer Plan';

  @override
  String get categoriesEditPlan => 'Plan bearbeiten';

  @override
  String get categoriesFieldCadence => 'Häufigkeit';

  @override
  String get categoriesFieldDetailOptional => 'Details (optional)';

  @override
  String get categoriesDeletePlanTitle => 'Plan löschen?';

  @override
  String get categoriesDeletePlanBody => 'Dieser Plan wird dauerhaft gelöscht.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'SCHRITT $step VON $total';
  }

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get onboardingContinue => 'Weiter';

  @override
  String get onboardingInitialize => 'LifeOS initialisieren';

  @override
  String get onboardingOptionalSuffix => '(optional)';

  @override
  String get onboardingStepActorTitle => 'Die Hauptperson';

  @override
  String get onboardingStepActorSubtitle =>
      'Deine Körperdaten bilden die Grundlage für jeden von LifeOS berechneten Wert.';

  @override
  String get onboardingGenderLabel => 'GESCHLECHT';

  @override
  String get onboardingGenderMale => 'Männlich';

  @override
  String get onboardingGenderFemale => 'Weiblich';

  @override
  String get onboardingAgeLabel => 'Alter';

  @override
  String get onboardingUnitYears => 'Jahre';

  @override
  String get onboardingHeightLabel => 'Größe';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'Gewicht';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'Der Antrieb';

  @override
  String get onboardingStepEngineSubtitle =>
      'Bestehende Erkrankungen, Medikamente und Nahrungsergänzung — für sichere und auf dich abgestimmte KI-Ratschläge.';

  @override
  String get onboardingConditionsLabel => 'Erkrankungen';

  @override
  String get onboardingConditionsHint => 'z. B. Asthma, Bluthochdruck';

  @override
  String get onboardingMedicationsLabel => 'Aktuelle Medikamente';

  @override
  String get onboardingMedicationNamePlaceholder => 'Medikamentenname';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dosis (z. B. 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'Häufigkeit (z. B. 1×/Tag)';

  @override
  String get onboardingSupplementsLabel => 'Nahrungsergänzungsmittel';

  @override
  String get onboardingSupplementNamePlaceholder => 'Name des Präparats';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Häufigkeit (z. B. täglich)';

  @override
  String get onboardingAllergiesLabel => 'Allergien';

  @override
  String get onboardingAllergiesHint => 'z. B. Erdnüsse, Penicillin';

  @override
  String get onboardingStepMotionTitle => 'Die Bewegung';

  @override
  String get onboardingStepMotionSubtitle =>
      'Lege dein grundlegendes Aktivitätsniveau und die Tage fest, an denen du zuverlässig trainierst.';

  @override
  String get onboardingActivityLevelLabel => 'AKTIVITÄTSNIVEAU';

  @override
  String get onboardingActivitySedentary => 'Überwiegend sitzend';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Schreibtischarbeit, meist im Sitzen.';

  @override
  String get onboardingActivityLight => 'Leicht aktiv';

  @override
  String get onboardingActivityLightDesc => '1–3 leichte Einheiten/Woche.';

  @override
  String get onboardingActivityModerate => 'Mäßig aktiv';

  @override
  String get onboardingActivityModerateDesc => '3–5 mäßige Einheiten/Woche.';

  @override
  String get onboardingActivityVery => 'Sehr aktiv';

  @override
  String get onboardingActivityVeryDesc => '6+ intensive Einheiten/Woche.';

  @override
  String get onboardingActivitySuper => 'Extrem aktiv';

  @override
  String get onboardingActivitySuperDesc =>
      'Leistungssport / körperliche Arbeit.';

  @override
  String get onboardingWorkoutDaysLabel => 'TRAININGSTAGE';

  @override
  String get onboardingDayMon => 'M';

  @override
  String get onboardingDayTue => 'D';

  @override
  String get onboardingDayWed => 'M';

  @override
  String get onboardingDayThu => 'D';

  @override
  String get onboardingDayFri => 'F';

  @override
  String get onboardingDaySat => 'S';

  @override
  String get onboardingDaySun => 'S';

  @override
  String get onboardingStepRechargeTitle => 'Das Aufladen';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Guter Schlaf ist die Grundlage für alle anderen Werte.';

  @override
  String get onboardingSleepTargetLabel => 'Gewünschte Schlafdauer';

  @override
  String get onboardingUnitHours => 'Std.';

  @override
  String get onboardingScheduleLabel => 'ZEITPLAN';

  @override
  String get onboardingBedtimeLabel => 'Zubettgehzeit';

  @override
  String get onboardingWakeUpLabel => 'Aufwachzeit';

  @override
  String get onboardingStepNorthStarTitle => 'Der Nordstern';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Wähle deine Richtung. Den Rest berechnen wir.';

  @override
  String get onboardingGoalLose => 'Abnehmen';

  @override
  String get onboardingGoalLoseDesc =>
      'Dauerhaftes Kaloriendefizit bei Erhalt der fettfreien Masse.';

  @override
  String get onboardingGoalMaintain => 'Erhalten';

  @override
  String get onboardingGoalMaintainDesc =>
      'Stabiles Gewicht, Fokus auf Leistung und Erholung.';

  @override
  String get onboardingGoalGain => 'Zunehmen';

  @override
  String get onboardingGoalGainDesc =>
      'Kalorienüberschuss mit dem Ziel des Muskelwachstums.';

  @override
  String get onboardingDailyFuelLabel => 'DEINE TÄGLICHE ENERGIE';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'EIWEISS';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Neues Passwort festlegen';

  @override
  String get resetPasswordBody => 'Gib ein neues Passwort für dein Konto ein.';

  @override
  String get resetPasswordSubmit => 'Passwort aktualisieren';

  @override
  String get resetPasswordSuccess => 'Dein Passwort wurde aktualisiert.';

  @override
  String get resetPasswordFailed =>
      'Das Passwort konnte nicht aktualisiert werden. Bitte versuche es erneut.';

  @override
  String get authErrorOffline =>
      'Du bist offline. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get authErrorRateLimited =>
      'Zu viele Versuche in kurzer Zeit. Zum Schutz der Konten pausieren wir neue Versuche für ein paar Minuten. Prüfe Adresse und Passwort und versuche es dann erneut; eine angeforderte E-Mail kann bis zu einer Stunde brauchen.';

  @override
  String get authErrorRateLimitedMail =>
      'In kurzer Zeit wurden zu viele E-Mails angefordert. Zum Schutz der Konten pausieren wir neue Anfragen eine Weile. Sieh im Posteingang und im Spam-Ordner nach; eine neue E-Mail kannst du später anfordern, spätestens in einer Stunde.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Bestätige deine E-Mail-Adresse vor der Anmeldung.';

  @override
  String get authErrorRecoveryExpired =>
      'Dieser Link zum Zurücksetzen ist abgelaufen oder wurde bereits verwendet. Fordere einen neuen Link an.';

  @override
  String get authErrorSessionExpired =>
      'Deine Sitzung ist abgelaufen. Melde dich erneut an.';

  @override
  String get authErrorSessionEnded =>
      'Du wurdest abgemeldet. Deine Einträge sind weiterhin auf diesem Telefon. Melde dich mit demselben Konto an, um sie zu sehen.';

  @override
  String get authErrorSessionChanged =>
      'Deine Sitzung hat sich geändert. Öffne zum Fortfahren einen neuen Link zum Zurücksetzen.';

  @override
  String get authErrorUnavailable =>
      'Diese Anfrage konnte nicht abgeschlossen werden. Versuche es erneut.';

  @override
  String get authErrorCaptchaFailed =>
      'Die Sicherheitsprüfung ist fehlgeschlagen. Versuche es erneut.';

  @override
  String get authCaptchaLabel => 'Sicherheitsprüfung';

  @override
  String get authCheckEmailTitle => 'Prüfe deine E-Mails';

  @override
  String authCheckEmailBody(Object email) {
    return 'Wenn $email für ein neues Konto genutzt werden kann, ist ein Bestätigungslink unterwegs. Öffne ihn, um dein Konto fertig einzurichten. Du hast mit dieser Adresse schon ein Konto? Melde dich an oder setze dein Passwort zurück.';
  }

  @override
  String get authCheckEmailResend => 'E-Mail erneut senden';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Erneut senden in $seconds s';
  }

  @override
  String get authCheckEmailResent =>
      'Wenn diese Adresse einen Link empfangen kann, ist er unterwegs.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Bestätige zuerst $email: Öffne den Link in der E-Mail, die wir gesendet haben. Ist sie nicht angekommen oder abgelaufen, fordere unten eine neue an.';
  }

  @override
  String get authCheckEmailChange => 'Andere Adresse verwenden';

  @override
  String get authLinkWorking => 'Dein Link wird geöffnet …';

  @override
  String get authLinkSwitchTitle => 'Konto wechseln?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'Du bist als $email angemeldet. Dieser Link meldet das Konto an, an das er geschickt wurde, und meldet dich auf diesem Telefon ab. Öffne ihn nur, wenn du diese E-Mail angefordert hast.';
  }

  @override
  String get authLinkSwitchConfirm => 'Link öffnen';

  @override
  String get authLinkConfirmedTitle => 'E-Mail bestätigt';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'Du bist als $email angemeldet.';
  }

  @override
  String get authLinkFailedTitle => 'Dieser Link hat nicht funktioniert';

  @override
  String get authLinkExpired =>
      'Er ist abgelaufen oder wurde bereits verwendet. Wenn deine E-Mail schon bestätigt ist, melde dich einfach an. Sonst schick dir eine neue E-Mail.';

  @override
  String get authLinkDamaged =>
      'Er ist unvollständig, beschädigt oder nicht von LifeOS. Öffne ihn direkt aus unserer E-Mail oder schick dir eine neue.';

  @override
  String get authLinkSendConfirmation => 'Neue Bestätigungs-E-Mail senden';

  @override
  String get authLinkSendReset => 'Neue E-Mail zum Zurücksetzen senden';

  @override
  String authLinkSent(Object email) {
    return 'Falls es zu $email ein passendes Konto gibt, ist eine neue E-Mail unterwegs.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'In dieser Version ist die Anmeldung mit einem Konto nicht verfügbar. Deine Daten bleiben auf diesem Telefon.';

  @override
  String get onb2HeroTitle => 'Eine KI, die dein ganzes Leben sieht.';

  @override
  String get onb2HeroTitleNoAi => 'Dein ganzes Leben an einem Ort.';

  @override
  String get onb2HeroQuote =>
      'Lokal erfassen. Manuelle Einträge funktionieren offline.';

  @override
  String get onb2Proof1T => 'Lokale Aufzeichnungen';

  @override
  String get onb2Proof1D =>
      'Speichere tägliche Aufzeichnungen auf deinem Gerät. Cloud-Synchronisierung ist optional.';

  @override
  String get onb2Proof2T => 'Kein Konto';

  @override
  String get onb2Proof2D =>
      'Keine E-Mail. Volle Nutzung ab der ersten Sekunde.';

  @override
  String get onb2Proof3T => 'KI mit deiner Freigabe';

  @override
  String get onb2Proof3D =>
      'Wenn Online-KI verfügbar ist, prüfe vor dem Senden den genauen Text und den genannten Anbieter.';

  @override
  String get onb2Disclaimer =>
      'LifeOS ist keine medizinische App; sie stellt keine Diagnosen und behandelt nicht. Angezeigte Muster sind Korrelationen, keine Ursachen.';

  @override
  String get onb2DisclaimerAck => 'Verstanden';

  @override
  String get onb2Start => 'Loslegen';

  @override
  String get onboardingPhoneEnough =>
      'Eine Smartwatch ist nicht erforderlich — LifeOS funktioniert vollständig mit den Daten deines Telefons und deinen manuellen Einträgen.';

  @override
  String get onboardingAhaExampleTag => 'BEISPIELERKENNTNIS';

  @override
  String get onboardingAhaExampleInsight =>
      'In Wochen, in denen dein Schlaf unter 6 Stunden fällt, steigen deine Ausgaben um 23 %.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS sucht Zusammenhänge in den Daten, die du erfassen möchtest. Dies ist ein veranschaulichendes Beispiel, keine Vorhersage; Muster setzen ausreichend überlappende Daten voraus und sind nicht garantiert.';

  @override
  String get onb2IntentTitle =>
      'Was möchtest du gerade am liebsten verbessern?';

  @override
  String get onb2IntentSub =>
      'Wähle eines — hier beginnt dein Zwilling. Du kannst es später jederzeit ändern.';

  @override
  String get onb2IntentSleep => 'Besser schlafen';

  @override
  String get onb2IntentSleepD => 'Rhythmus und Ruhe';

  @override
  String get onb2IntentEnergy => 'Mehr Energie';

  @override
  String get onb2IntentEnergyD => 'Bewegung und Ernährung';

  @override
  String get onb2IntentMoney => 'Geld im Griff';

  @override
  String get onb2IntentMoneyD => 'Budget und Sparen';

  @override
  String get onb2IntentFocus => 'Konzentration und Lernen';

  @override
  String get onb2IntentFocusD => 'Konzentriertes Arbeiten';

  @override
  String get onb2IntentHabit => 'Beständige Gewohnheiten';

  @override
  String get onb2IntentHabitD => 'Routine und Serie';

  @override
  String get onb2IntentBalance => 'Allgemeiner Ausgleich';

  @override
  String get onb2IntentBalanceD => 'Von allem etwas';

  @override
  String get onb2SkipForNow => 'Vorerst überspringen';

  @override
  String get onb2Continue => 'Weiter';

  @override
  String get onb2ContextTitle => 'Ein paar einfache Fragen.';

  @override
  String get onb2ContextSub =>
      'Komplexere Angaben (Medikamente, Körperdaten) kommen später — wenn du die jeweilige Funktion erstmals nutzt.';

  @override
  String get onb2BedtimeQ => 'Wann gehst du normalerweise ins Bett?';

  @override
  String get onb2BedBefore22 => 'Vor 22:00';

  @override
  String get onb2BedAfter01 => 'Nach 01:00';

  @override
  String get onb2WakeQ => 'Gewünschte Aufwachzeit?';

  @override
  String get onb2WakeVariable => 'unterschiedlich';

  @override
  String get onb2SleepTargetLabel => 'Schlafziel';

  @override
  String get onb2SkipStep => 'Überspringen';

  @override
  String get onb2TwinForming => 'Dein Zwilling entsteht.';

  @override
  String get onb2TwinFormingSub =>
      'Aus deiner Auswahl entsteht ein echter Anfang.';

  @override
  String get onb2SeedRoutineSub => '3 Schritte · täglich';

  @override
  String get onb2SeedTrackingT => 'Erfassung ist bereit';

  @override
  String get onb2SeedTrackingD => 'Schnellerfassung und manuelle Einträge';

  @override
  String get onb2SeedInsightT => 'Erstes Erkenntnisziel';

  @override
  String get onb2SeedInsightD => 'Dein erstes Muster mit 14 Tagen Daten';

  @override
  String get onb2Ready => 'Bereit';

  @override
  String get onb2RoutineSleep => 'Abends zur Ruhe kommen';

  @override
  String get onb2RoutineEnergy => 'Morgenroutine für Energie';

  @override
  String get onb2RoutineMoney => 'Abendliches Ausgabenprotokoll';

  @override
  String get onb2RoutineFocus => 'Block für tiefe Konzentration';

  @override
  String get onb2RoutineHabit => 'Tägliche Ankerroutine';

  @override
  String get onb2RoutineBalance => 'Abendliche Ausgleichsroutine';

  @override
  String get onb2FirstTouchTitle => 'Ein Tippen für heute.';

  @override
  String get onb2FirstTouchSub =>
      'Erfasse dein Wasser — hier beginnt dein Zwilling zu lernen.';

  @override
  String get onb2WaterCup => 'Ein Glas Wasser';

  @override
  String get onb2WaterHint => 'Beim Trinken auffüllen · Ziel 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'Deine ausgewählte Menge wird gespeichert, wenn du auf Weiter tippst.';

  @override
  String get onb2WaterRecorded =>
      'Diese Menge wurde erfasst. Beim Fortfahren wird sie nicht erneut hinzugefügt.';

  @override
  String get onb2DoLater => 'Das mache ich später';

  @override
  String get onb2NotifTitle =>
      'Möchtest du eine Erinnerung an deine Abendroutine?';

  @override
  String get onb2NotifSub =>
      'Im Ton deines Mentors, höchstens einmal am Tag. Jederzeit deaktivierbar.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifFootnote =>
      'Kein Spam. Ein sanfter Anstoß, nur zur Zeit deiner Routine.';

  @override
  String get privacyHookPermissionMicro =>
      'Erinnerungen werden auf deinem Gerät geplant — nichts davon verlässt es.';

  @override
  String get onb2NotifDecline => 'Nicht jetzt';

  @override
  String get onb2NotifAccept => 'Erinnere mich';

  @override
  String get onb2PaywallTitle => 'Eine App für alle drei?';

  @override
  String get onb2PaywallSub =>
      'Gesundheit, Geld und Lernen an einem Ort. Beginne kostenlos und entdecke Premium-Optionen.';

  @override
  String get onb2FreeFeatures =>
      '5 Bereiche · Schnellerfassung · Wochenübersicht · 5 aktive Routinen';

  @override
  String get onb2ProFeatures =>
      'Mehr Routinen · optionale Online-KI, wenn verfügbar, mit Textfreigabe je Anfrage · bereichsübergreifende Muster · Monatsübersichten';

  @override
  String get onb2ProFeaturesNoAi =>
      'Mehr Routinen · bereichsübergreifende Muster · Monatsübersichten';

  @override
  String get onb2ContinueFree => 'Kostenlos fortfahren';

  @override
  String get onb2TryPro => 'Premium entdecken';

  @override
  String get todayNowKickerRoutine => 'JETZT · ROUTINE';

  @override
  String get todayNowKickerBreak => 'JETZT · DURCHATMEN';

  @override
  String get todayNowKickerEvening => 'JETZT · TAGESENDE';

  @override
  String get todayNowMoodSub => 'Check-in am Mittag · 10 Sekunden';

  @override
  String get todayNowEveningTitle => 'Erzähle deinen Tag in 5 Minuten.';

  @override
  String get todayNowEveningSub => 'Z-Bericht · Sprache oder Text';

  @override
  String get todayNowStartZ => 'Z-Bericht starten';

  @override
  String get todayNowTomorrow => 'Morgen';

  @override
  String get todayNowComplete => 'Abschließen';

  @override
  String get todayNowSnooze => 'Später';

  @override
  String get todayNowAllDone =>
      'Für heute alles erledigt — beobachte einfach den Puls.';

  @override
  String get todayNowTodayTag => 'heute';

  @override
  String get todaySectionPulse => 'Bereichspuls';

  @override
  String get todayArchiveRow => 'Archiv — vergangene Tage';

  @override
  String get pw2Hero => 'Gesundheit, Geld und Lernen — ein Zwilling.';

  @override
  String get pw2HeroSub =>
      'Die kostenlose Stufe bleibt verfügbar. Premium ergänzt Analyse- und Verbindungsfunktionen.';

  @override
  String get pw2TableTitle => 'Ehrlicher Vergleich';

  @override
  String get pw2RowDomains => 'Grundlegende Erfassung in 5 Bereichen';

  @override
  String get pw2RowQuickAdd => 'Schnellerfassung';

  @override
  String get pw2RowWeekly => 'Wochenübersicht';

  @override
  String get pw2RowRoutines => 'Aktive Routinen';

  @override
  String get pw2RowTrackers => 'Eigene Messungen';

  @override
  String get pw2RowAiJournal =>
      'Optionale Online-KI-Tagebuchanalyse, wenn verfügbar';

  @override
  String get pw2RowCross => 'Bereichsübergreifende Korrelationen';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Monatsübersicht';

  @override
  String get pw2RowVoiceZ => 'Z-Bericht per Sprache';

  @override
  String get pw2RowAnalytics => 'Erweiterte Auswertungen';

  @override
  String get pw2RowExport => 'Datenexport';

  @override
  String get pw2TrialTitle => '14-tägiger Testzeitraum · Was wann passiert';

  @override
  String get pw2TrialNoSurprise => 'Keine Überraschungen. Klare Termine.';

  @override
  String get pw2TrialN1T => 'Heute · Vollzugriff';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · alle Pro-Funktionen';
  }

  @override
  String get pw2TrialN2T => 'Tag 12 · weiterhin kostenlos';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · Noch 2 Tage — jederzeit im Store kündigen';
  }

  @override
  String get pw2TrialN3T => 'Tag 14 · Abrechnung beginnt';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · Der Store berechnet den Betrag, sofern du nicht kündigst';
  }

  @override
  String get pw2TrialCta => '14 Tage kostenlos testen';

  @override
  String get pw2OfferConfirmationNote =>
      'Vor deiner Bestätigung zeigt der Store den Preis, die Abrechnungsbedingungen und jedes für dich verfügbare Angebot.';

  @override
  String get pw2GoPro => 'Premium wählen';

  @override
  String get pw2AlreadyPremium => 'Du hast bereits Premium';

  @override
  String get pw2CheckingAccount => 'Die Käufe dieses Kontos werden geprüft …';

  @override
  String get pw2CheckFailed =>
      'Die Käufe dieses Kontos konnten nicht geprüft werden, daher wird ein Abo, das du hast, hier vielleicht noch nicht angezeigt. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get restoreRefusedOtherAccount =>
      'Dieser Kauf gehört zu einem anderen LifeOS-Konto. Melde dich mit diesem Konto an, um ihn zu nutzen.';

  @override
  String get restoreRefusedSignIn =>
      'Melde dich bei deinem LifeOS-Konto an und stelle den Kauf dann erneut wieder her.';

  @override
  String get restoreRefusedNotConfirmed =>
      'Der Store hat für dieses Konto keinen aktiven Kauf bestätigt.';

  @override
  String get restoreRefusedUnreachable =>
      'Wir konnten den Kauf gerade nicht prüfen. Es hat sich nichts geändert. Versuche es später noch einmal.';

  @override
  String get onb2PlusActive => 'Dein Plus-Tarif ist aktiv';

  @override
  String get paywallPlusTitle => 'Du hast den Plus-Tarif. Er enthält:';

  @override
  String get paywallPlusOther =>
      'Die übrigen Funktionen gehören zu Premium. Kündige zum Wechseln Plus in deinem Store. Sobald es abgelaufen ist, kannst du Premium hier starten.';

  @override
  String get paywallManageSubscription => 'Abo verwalten';

  @override
  String get pw2GoPlus => 'Plus wählen';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/Monat · automatische Verlängerung · jederzeit kündbar';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/Jahr · automatische Verlängerung · jederzeit kündbar';
  }

  @override
  String get pw2PeriodMonthly => 'Monatlich';

  @override
  String get pw2PeriodYearly => 'Jährlich';

  @override
  String pw2YearlySavings(Object percent) {
    return '$percent % sparen';
  }

  @override
  String get pw2YearlyTrialNote =>
      'Der kostenlose Testzeitraum gilt für monatliche Tarife — der Jahrestarif beginnt sofort.';

  @override
  String get pw2NoTrialNote =>
      'Für dieses Produkt gibt es keinen Testzeitraum — die kostenlose Stufe bleibt aber vollständig und unbegrenzt. Probiere sie zuerst, wenn du möchtest.';

  @override
  String get pw2StoreFailMsg =>
      'Der Store konnte nicht erreicht werden. Preise wurden nicht geladen — prüfe deine Verbindung.';

  @override
  String get pw2CtaWaitsPrice => 'wird aktiv, sobald der Preis geladen ist';

  @override
  String get pw2FreeWorks =>
      'Die kostenlose Stufe bleibt immer vollständig nutzbar — auch wenn Preise nicht geladen werden.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Dein Tarif aktiviert keine Cloud-Synchronisierung. Optionale Verbindungen verwaltest du separat in den Einstellungen.';

  @override
  String get paywallFreeTierPromise =>
      'Die kostenlose Stufe wird dir nie entzogen — was heute kostenlos ist, bleibt kostenlos.';

  @override
  String get twinStateEmpty =>
      'Wir lernen uns gerade kennen. Je mehr du mir gibst, desto klarer werde ich.';

  @override
  String get twinStateSparse => 'Ich nehme Gestalt an — noch ein paar Tage.';

  @override
  String get twinStateRich =>
      'Ich kenne dich jetzt gut. Möchtest du etwas fragen?';

  @override
  String get twinStateDormant =>
      'Ich bin hier und warte. Komm zurück, wenn du bereit bist.';

  @override
  String get twinLabel => 'DEIN ZWILLING';

  @override
  String get healthConnectTitle => 'Gesundheitsdaten verbinden';

  @override
  String healthConnectBody(String source) {
    return 'Lies die von dir freigegebenen Schritte, Schlaf- und Trainingsdaten aus $source. Du steuerst den Zugriff in den Gesundheitseinstellungen deines Geräts.';
  }

  @override
  String get healthConnectCta => 'Verbinden';

  @override
  String get healthConnectConnected => 'Verbunden';

  @override
  String get healthConnectAppleRequestCompleted =>
      'Zugriffsanfrage abgeschlossen';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Verwalte den Lesezugriff in Apple Health. LifeOS kann nicht prüfen, welche Datentypen du freigegeben hast.';

  @override
  String get healthConnectSyncNow => 'Jetzt synchronisieren';

  @override
  String get healthConnectSyncing => 'Wird synchronisiert…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps Schritte',
      one: '$steps Schritt',
    );
    return 'Heute $_temp0';
  }

  @override
  String get healthConnectDenied =>
      'Berechtigung erforderlich — aktiviere den Gesundheitszugriff in den Einstellungen.';

  @override
  String get healthPhoneEnough =>
      'Kein Wearable? LifeOS funktioniert vollständig nur mit deinem Telefon.';

  @override
  String get privacyHook2 =>
      'Erfasse Gesundheit, Gewohnheiten und Routinen an einem Ort. Gesundheitszugriff und Cloud-Synchronisierung sind optional; verfügbare Funktionen hängen von Gerät und Berechtigungen ab.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Automatisch aus deinen Gesundheitsdaten abgeschlossen';

  @override
  String get healthCoachEmpty =>
      'Dein Coach meldet sich hier, sobald du Daten erfasst.';

  @override
  String get healthReadinessEmptyHint =>
      'Verbinde Apple Health oder ergänze einen Eintrag — aus deinen echten Daten entstehen hier Bereitschaftswert und Messwerte.';

  @override
  String get healthEmptyToday =>
      'Heute noch keine Einträge. Deine Tageseinträge erscheinen hier, sobald du sie hinzufügst.';

  @override
  String get healthEmptyWorkout => 'Noch keine Trainings erfasst.';

  @override
  String get healthEmptyNutrition => 'Noch keine Mahlzeiten erfasst.';

  @override
  String get healthEmptySleep => 'Noch kein Schlaf erfasst.';

  @override
  String get healthEmptyMedication =>
      'Noch keine Medikamente oder Nahrungsergänzung erfasst.';

  @override
  String get healthEmptyBloodwork => 'Noch keine Blutwerte erfasst.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes Min. · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · KH $c · F $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '$hours h $minutes Min. Schlaf';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Training erfassen';

  @override
  String get healthHubWorkoutLogSub =>
      'Kraft- oder Ausdauereinheit mit Dauer und Kalorien';

  @override
  String get healthHubNutritionLogTitle => 'Mahlzeit erfassen';

  @override
  String get healthHubNutritionLogSub =>
      'Mahlzeit mit Kalorien und Makronährstoffen — nichts wird geschätzt';

  @override
  String get healthEmptyMeasurementHistory => 'Noch keine Messungen erfasst.';

  @override
  String get healthEmptyLogCta => 'Eintrag hinzufügen';

  @override
  String get chronicTitle => 'Regelmäßige Gesundheitserfassung';

  @override
  String get chronicIntro =>
      'Für alle, die Medikamente, Messwerte oder Blutwerte regelmäßig erfassen — alles an einem Ort.';

  @override
  String chronicMedsCount(String count) {
    return 'Aktive Medikamente: $count';
  }

  @override
  String get chronicEmptyMeds =>
      'Noch keine aktiven Medikamente. Tippe, um eines hinzuzufügen.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Letzte Messung: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Noch keine Messungen erfasst. Tippe, um eine hinzuzufügen.';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Erfasste Profile: $_temp0 · zuletzt: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Noch keine Blutwerte erfasst. Tippe, um dein erstes Profil hinzuzufügen.';

  @override
  String get healthChronicRowTitle => 'Regelmäßige Gesundheitserfassung';

  @override
  String get healthChronicRowSub =>
      'Erfasse Medikamente, Messwerte und Blutwerte an einem Ort';

  @override
  String get educationMentorEmpty =>
      'Dein Mentor meldet sich hier, sobald du Lernzeiten erfasst.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Deine Wochensumme und Tagesaufteilung entstehen hier, während du Lernzeiten erfasst.';

  @override
  String get educationEmptyToday => 'Für heute noch keine Lernzeit erfasst.';

  @override
  String get educationEmptyCourses => 'Du hast noch keine Kurse hinzugefügt.';

  @override
  String get educationEmptyBooks => 'Du hast noch keine Bücher hinzugefügt.';

  @override
  String get educationEmptyPomodoro => 'Noch keine Pomodoro-Einheiten.';

  @override
  String get educationEmptyPlan => 'Noch kein Wochenplan.';

  @override
  String get educationEmptyReview =>
      'Ein Rückblick benötigt mindestens einige Tage mit Lerndaten.';

  @override
  String get educationEmptyAddCta => 'Aufgabe / Vorlage hinzufügen';

  @override
  String get miscVehicleEmpty =>
      'Du hast noch kein Fahrzeug hinzugefügt. Füge eines hinzu, um Kraftstoff, Wartung und Kosten an einem Ort zu erfassen.';

  @override
  String get miscVehicleEmptyCta => 'Fahrzeug hinzufügen';

  @override
  String get healthBloodworkEmpty =>
      'Noch keine Blutwerte hinzugefügt. Sobald du Befundergebnisse eingibst, erscheinen hier Marker, Referenzbereiche und Trends.';

  @override
  String get healthVitalsEmptyMessage =>
      'Deine Vitalwerte erscheinen hier, sobald Apple Health oder Health Connect verbunden ist oder du Daten erfasst.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Noch keine Körpermaße. Nach deiner ersten Messung erscheinen hier die Trends zu Gewicht, Taille, Körperfett und Muskeln.';

  @override
  String get weeklyEssenceEmpty =>
      'Noch nicht genug Daten für deine Wochenübersicht. Wenn du Stimmung, Konzentration und Gewohnheiten erfasst, erscheint hier das Wesentliche dieser Woche.';

  @override
  String get weeklyReflectionEmpty =>
      'Noch kein Rückblick. Sobald genügend Tagebucheinträge vorliegen, erscheint hier eine Wochenübersicht.';

  @override
  String get mealBreakfast => 'Frühstück';

  @override
  String get mealLunch => 'Mittagessen';

  @override
  String get mealDinner => 'Abendessen';

  @override
  String get mealSnack => 'Zwischenmahlzeit';

  @override
  String get mealPreWorkout => 'Vor dem Training';

  @override
  String get mealPostWorkout => 'Nach dem Training';

  @override
  String get healthLogWorkoutTitle => 'Training erfassen';

  @override
  String get healthLogCardioTitle => 'Ausdauertraining erfassen';

  @override
  String get healthLogMealTitle => 'Mahlzeit erfassen';

  @override
  String get healthLogVitalTitle => 'Messung erfassen';

  @override
  String get healthLogSheetSubtitle =>
      'Nur deine Eingaben werden gespeichert — nichts wird geschätzt.';

  @override
  String get healthFieldName => 'Name (optional)';

  @override
  String get healthFieldDurationMin => 'Dauer (Min.)';

  @override
  String get healthFieldCaloriesKcal => 'Kalorien (kcal)';

  @override
  String get healthFieldActivityName => 'Aktivität';

  @override
  String get healthFieldDistanceKm => 'Distanz (km, optional)';

  @override
  String get healthFieldProteinG => 'Eiweiß (g)';

  @override
  String get healthFieldCarbsG => 'Kohlenhydrate (g)';

  @override
  String get healthFieldFatG => 'Fett (g)';

  @override
  String get healthFieldValue => 'Wert';

  @override
  String get healthLogSave => 'Speichern';

  @override
  String get healthLogPositiveNumber => 'Gib eine Zahl größer als 0 ein';

  @override
  String get healthLogSavedSnack => 'Gespeichert';

  @override
  String get healthLogFailedSnack =>
      'Speichern fehlgeschlagen — nichts wurde geschrieben. Versuche es erneut.';

  @override
  String get commonNotSavedSnack =>
      'Anwenden fehlgeschlagen — nichts wurde geändert. Versuche es erneut.';

  @override
  String get healthVitalRestingHr => 'Ruheherzfrequenz';

  @override
  String get healthVitalSystolic => 'Systolisch';

  @override
  String get healthVitalDiastolic => 'Diastolisch';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Beweglichkeit';

  @override
  String get healthTrainingTypeOther => 'Sonstiges';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einheiten',
      one: '$count Einheit',
    );
    return '$_temp0 · $minutes Min.';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Alle Messungen';

  @override
  String healthBodyCompLatest(String date) {
    return 'Zuletzt: $date';
  }

  @override
  String get healthStatWaist => 'Taille';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mahlzeiten',
      one: '1 Mahlzeit',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Vorherige Woche';

  @override
  String get weeklyNextWeek => 'Nächste Woche';

  @override
  String get weeklyMetricSleep => 'Durchschnittlicher Schlaf';

  @override
  String get weeklyMetricWater => 'Wasser';

  @override
  String get weeklyMetricFocus => 'Fokuszeit';

  @override
  String get monthlySummarySection => 'MONATSÜBERSICHT';

  @override
  String get weeklyMetricHabits => 'Gewohnheiten';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abschlüsse',
      one: '$count Abschluss',
    );
    return '$_temp0';
  }

  @override
  String get weeklyMetricRoutines => 'Routineabschlüsse';

  @override
  String get weeklyMetricAlignment => 'Werteausrichtung';

  @override
  String get weeklyMetricJournal => 'Tagebucheinträge';

  @override
  String weeklyValueHours(String hours) {
    return '$hours h';
  }

  @override
  String weeklyValueLiters(String liters) {
    return '$liters L';
  }

  @override
  String weeklyValuePercent(int pct) {
    return '$pct %';
  }

  @override
  String weeklyValueScore(int score) {
    return '$score/100';
  }

  @override
  String weeklyInsightRange(String start, String end) {
    return 'Aus Notizen zwischen $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'Der Freiheitssimulator nutzt deine tatsächlichen Nettovermögens- und Spardaten. Ergänze Vermögenswerte und monatliche Sparbeträge unter Finanzen; hier siehst du dann, wann du finanzielle Freiheit erreichst.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Noch keine Meilensteine. Bearbeite dieses Projekt, um deine Ziele hinzuzufügen.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Noch keine Ressourcen. Ergänze für dieses Projekt Ressourcen wie Budget und Zeit.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Frist: $date';
  }

  @override
  String get alignSuggestPushTask => 'Bringe eine kritische Aufgabe voran.';

  @override
  String get alignSuggestFixPhysical => 'Verbessere deine körperliche Routine.';

  @override
  String get alignSuggestControlSpending => 'Kontrolliere deine Ausgaben.';

  @override
  String get alignSuggestLogGoals =>
      'Erfasse etwas für deine langfristigen Ziele.';

  @override
  String get alignSuggestImproveSleep => 'Verbessere deine Schlafqualität.';

  @override
  String get alignSuggestSolidDiscipline => 'Heute solide Disziplin.';

  @override
  String get alignSuggestStartLogging =>
      'Erfasse heute eine Sache — dein Wert beginnt mit dem, was du tatsächlich aufzeichnest.';

  @override
  String get alignNoDataYet => 'noch keine Daten';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — vom Kurs abgekommen · 10 — ganz im Einklang · heute $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabetes';

  @override
  String get profileChronicHypertension => 'Bluthochdruck';

  @override
  String get profileChronicAsthma => 'Asthma';

  @override
  String get profileChronicHeart => 'Herzerkrankung';

  @override
  String get profileChronicThyroid => 'Schilddrüse';

  @override
  String get profileChronicOther => 'Sonstiges';

  @override
  String get profileFieldSelectPlaceholder => 'Auswählen...';

  @override
  String get backupTitle => 'Sichern und Wiederherstellen';

  @override
  String get backupLoadingTitle => 'Wird geladen';

  @override
  String get backupLoadingMessage =>
      'Sicherungswerkzeuge werden vorbereitet...';

  @override
  String get backupToolsUnavailable => 'Sicherungswerkzeuge nicht verfügbar';

  @override
  String get backupSectionBackup => 'Datensicherung';

  @override
  String get backupPartialScopeNotice =>
      'Enthält nur Messungskategorien, Messungseinträge, Messungspläne, Tagebucheinträge und Löschaufzeichnungen. Moduldatenbanken und andere App-Daten sind nicht enthalten. Dies ist keine vollständige LifeOS-Sicherung.';

  @override
  String get backupLocalFileNotice =>
      'Die exportierte JSON-Datei ist nicht verschlüsselt. Sie wird innerhalb von LifeOS auf diesem Gerät gespeichert; diese Ansicht teilt keine Dateien und überträgt sie nicht an iCloud oder Google Drive. Eine Deinstallation der App oder der Verlust des Geräts kann diese Kopie entfernen.';

  @override
  String get backupExportToFile => 'Sicherung in Datei exportieren';

  @override
  String backupExportedTo(String path) {
    return 'Exportiert nach $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Letzter Export: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Exportiert am: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Wiederherstellen';

  @override
  String get backupRestoreMode => 'Wiederherstellungsmodus';

  @override
  String get backupModeReplace => 'Ersetzen';

  @override
  String get backupFilePickerUnsupported =>
      'Dateiauswahl noch nicht unterstützt';

  @override
  String get backupChooseFile => 'Sicherungsdatei wählen';

  @override
  String get backupPasteFilePath => 'Dateipfad einfügen';

  @override
  String get backupLoadPreview => 'Vorschau laden';

  @override
  String get backupReplaceWarning => 'Ersetzen überschreibt lokale Daten.';

  @override
  String get backupRestoreButton => 'Sicherung wiederherstellen';

  @override
  String get backupPreviewTitle => 'Vorschau';

  @override
  String backupPreviewSchema(String version) {
    return 'Schema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Exportiert am: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Kategorien: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Einträge: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Pläne: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Tagebucheinträge: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Ungültige übersprungen: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Sicherung wiederherstellen?';

  @override
  String get backupRestoreDialogBody =>
      'Dies ersetzt lokale Daten. Stelle sicher, dass du eine sichere Datensicherung hast.';

  @override
  String get backupCancel => 'Abbrechen';

  @override
  String get backupRestoreConfirm => 'Wiederherstellen';

  @override
  String get backupRestoreCompleted => 'Wiederherstellung abgeschlossen';

  @override
  String get privacyTitle => 'Datenschutz und Daten';

  @override
  String get privacyYourDataTitle => 'Deine Daten';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS speichert deine Daten hauptsächlich auf deinem Gerät.';

  @override
  String get privacyYourDataBody2 =>
      'Einträge, Kategorien, Pläne und Notizen werden lokal im App-Speicher gesichert.';

  @override
  String get privacyYourDataBody3 =>
      'Optionale Synchronisierung, Online-KI, externe Datenquellen und Absturzberichte können Daten gemäß ihren jeweiligen Einstellungen oder Freigaben an die Anbieter senden.';

  @override
  String get privacySyncTitle => 'Synchronisierung (optional)';

  @override
  String get privacySyncBody1 =>
      'Wenn du für ein angemeldetes Konto die Cloud-Synchronisierung aktivierst, werden unterstützte Messungen und Einträge in dieses Konto kopiert.';

  @override
  String get privacySyncBody2 =>
      'Synchronisierung ist keine vollständige Datensicherung. Aktualisierungen oder Löschungen können Datensätze geräteübergreifend ersetzen.';

  @override
  String get privacySyncBody3 =>
      'Du kannst LifeOS ohne aktivierte Synchronisierung nutzen.';

  @override
  String get privacyBackupTitle => 'Sicherung und Export';

  @override
  String get privacyBackupBody1 =>
      'Sicherungswerkzeuge exportieren die unterstützten Daten, die in der Sicherungsansicht angezeigt werden.';

  @override
  String get privacyBackupBody2 =>
      'Die Sicherungsansicht zeigt Umfang und Speicherort der Datei. Exportdateien sind von der Cloud-Synchronisierung unabhängig.';

  @override
  String get privacyBackupBody3 =>
      'Exportdateien können sensible Informationen enthalten.';

  @override
  String get privacyLogsTitle => 'Protokolle und Diagnose';

  @override
  String get privacyLogsBody1 =>
      'LifeOS führt technische Protokolle auf deinem Gerät, um Probleme zu diagnostizieren.';

  @override
  String get privacyLogsBody2 =>
      'Lokaler Protokollumfang und das Senden von Absturzberichten sind getrennte Einstellungen.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Diagnoseprotokolle';

  @override
  String get privacyVerbosityQuiet => 'Zurückhaltend';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Ausführlich';

  @override
  String get privacyVerbosityHelp =>
      'Zurückhaltend protokolliert nur Warnungen und Fehler. Ausführlich ergänzt mehr Details für den Support.';

  @override
  String get privacyCrashReportsTitle => 'Absturzberichte';

  @override
  String get privacyCrashReportsBody =>
      'Absturzberichte bleiben aus, bis du sie ausdrücklich aktivierst. Benutzer- und E-Mail-Felder werden vor dem Senden entfernt; technischer Fehlerkontext kann enthalten bleiben. Du kannst die Funktion wieder deaktivieren.';

  @override
  String get privacyCrashReportsToggle => 'Optionale Absturzberichte senden';

  @override
  String get privacyControlTitle => 'Deine Kontrolle';

  @override
  String get privacyControlBody1 => 'Daten jederzeit löschen oder archivieren';

  @override
  String get privacyControlBody2 => 'Daten exportieren oder wiederherstellen';

  @override
  String get privacyControlBody3 => 'Synchronisierung deaktivieren';

  @override
  String get privacyControlBody4 => 'Protokolle löschen';

  @override
  String get privacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String get privacyPolicyButton => 'Datenschutzerklärung ansehen';

  @override
  String get healthConnectAppleHealthDescription =>
      'Mit Apple Health für die automatische Datensynchronisierung verbinden';

  @override
  String get healthConnectHealthConnectDescription =>
      'Mit Google Health Connect für die automatische Datensynchronisierung verbinden';

  @override
  String healthConnectLastSync(String time) {
    return 'Letzte Synchronisierung: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Datenberechtigungen';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Berechtigung für $metric verweigert';
  }

  @override
  String get healthConnectConflictResolutionTitle => 'Datenkonflikte lösen';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Wenn manuelle und automatische Daten für denselben Messwert vorhanden sind:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Automatische bevorzugen (Standard)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Nutzt Wearable-/API-Daten. Manuelle Einträge bleiben als Referenz erhalten.';

  @override
  String get healthConnectPreferManualLabel => 'Manuelle bevorzugen';

  @override
  String get healthConnectPreferManualDescription =>
      'Manuelle Einträge ersetzen automatische Daten, wenn beide vorhanden sind.';

  @override
  String get healthConnectMetricSteps => 'Schritte';

  @override
  String get healthConnectMetricWorkouts => 'Trainings';

  @override
  String get healthConnectMetricActiveMinutes => 'Aktive Minuten';

  @override
  String get healthConnectMetricSleepDuration => 'Schlafdauer';

  @override
  String get healthConnectMetricSleepStages => 'Schlafphasen';

  @override
  String get healthConnectMetricRestingHeartRate => 'Ruheherzfrequenz';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Blutdruck';

  @override
  String get quickAddTitle => 'Schnellerfassung';

  @override
  String quickAddDateLabel(String date) {
    return 'Datum: $date';
  }

  @override
  String get quickAddEmptyTitle => 'Keine angehefteten Kategorien';

  @override
  String get quickAddEmptyMessage =>
      'Hefte Kategorien an, um die Schnellerfassung zu nutzen.';

  @override
  String get quickAddAddAllFilled => 'Alle ausgefüllten hinzufügen';

  @override
  String get quickAddNothingToAdd => 'Nichts hinzuzufügen';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0 hinzugefügt';
  }

  @override
  String get quickAddInvalidNumber => 'Ungültige Zahl';

  @override
  String get quickAddNoteTooltip => 'Notiz';

  @override
  String get quickAddDone => 'Erledigt';

  @override
  String get quickAddTextLabel => 'Text';

  @override
  String get quickAddValueLabel => 'Wert';

  @override
  String get quickAddNoteLabel => 'Notiz';

  @override
  String quickAddAddedSingle(String title) {
    return 'Hinzugefügt: $title';
  }

  @override
  String get quickAddAddButton => 'Hinzufügen';

  @override
  String get quickAddUndo => 'RÜCKGÄNGIG';

  @override
  String get quickAddUndone => 'Rückgängig gemacht';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Wenn du mehr Lernzeit erfasst, bietet dein Mentor persönliche Vorschläge auf Basis dieser Daten an.';

  @override
  String get healthScoreEmptyMessage =>
      'Dein Bereitschaftswert wird aus deinen echten Gesundheitsdaten berechnet. Verbinde Apple Health oder erfasse Schlaf/Aktivität/HRV — dein Wert erscheint dann hier.';

  @override
  String get healthScoreEmptyCta => 'Gesundheitsdaten verbinden';

  @override
  String get financeDeleteConfirmTitle => 'Löschen?';

  @override
  String get financeDeleteConfirmBody =>
      'Möchtest du dieses Element wirklich löschen? Dies lässt sich nicht rückgängig machen.';

  @override
  String get financeDeleteCancel => 'Abbrechen';

  @override
  String get financeDeleteConfirm => 'Löschen';

  @override
  String get healthStressHistoryEmpty => 'Noch keine Stresseinträge';

  @override
  String get healthTrainingEmpty =>
      'Noch keine Trainingsprogramme. Füge dein erstes hinzu, um anzufangen.';

  @override
  String get healthTrainingNewProgram => 'Neues Programm';

  @override
  String get healthTrainingEditProgram => 'Programm bearbeiten';

  @override
  String get healthTrainingProgramName => 'Programmname';

  @override
  String get healthTrainingTypeStrength => 'Kraft';

  @override
  String get healthTrainingTypeCardio => 'Ausdauer';

  @override
  String get healthTrainingTypeStretch => 'Dehnen';

  @override
  String get healthTrainingTypeSport => 'Sport';

  @override
  String get healthTrainingWeeklyFrequency => 'Wöchentliche Häufigkeit';

  @override
  String get healthTrainingDurationMin => 'Dauer (Min.)';

  @override
  String get healthTrainingIntensityLow => 'Niedrig';

  @override
  String get healthTrainingIntensityModerate => 'Mäßig';

  @override
  String get healthTrainingIntensityHigh => 'Hoch';

  @override
  String get healthTrainingNotes => 'Notizen';

  @override
  String get healthTrainingActive => 'Aktiv';

  @override
  String get healthTrainingCancel => 'Abbrechen';

  @override
  String get healthTrainingSave => 'Speichern';

  @override
  String get healthTrainingUnnamed => 'Unbenannt';

  @override
  String get healthTrainingPerWeekShort => '×/Woche';

  @override
  String get healthTrainingMinutesShort => 'Min.';

  @override
  String get healthNutritionEmpty =>
      'Noch keine Ernährungspläne. Füge deinen ersten hinzu, um anzufangen.';

  @override
  String get healthNutritionAddPlan => 'Plan hinzufügen';

  @override
  String get healthNutritionNewPlan => 'Neuer Plan';

  @override
  String get healthNutritionEditPlan => 'Plan bearbeiten';

  @override
  String get healthNutritionPlanName => 'Planname';

  @override
  String get healthNutritionTypeDaily => 'Täglich';

  @override
  String get healthNutritionTypeWeekly => 'Wöchentlich';

  @override
  String get healthNutritionTargetCalories => 'Kalorienziel';

  @override
  String get healthNutritionProteinG => 'Eiweiß (g)';

  @override
  String get healthNutritionCarbsG => 'Kohlenhydrate (g)';

  @override
  String get healthNutritionFatsG => 'Fette (g)';

  @override
  String get healthNutritionMealsPerDay => 'Mahlzeiten pro Tag';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mahlzeiten',
      one: '$count Mahlzeit',
    );
    return '$_temp0';
  }

  @override
  String get healthNutritionNotes => 'Notizen';

  @override
  String get healthNutritionActive => 'Aktiv';

  @override
  String get healthNutritionCancel => 'Abbrechen';

  @override
  String get healthNutritionSave => 'Speichern';

  @override
  String get healthNutritionUnnamed => 'Unbenannt';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Noch keine Medikamente oder Nahrungsergänzungsmittel. Füge dein erstes hinzu, um anzufangen.';

  @override
  String get healthMedsAddItem => 'Medikament / Nahrungsergänzung hinzufügen';

  @override
  String get healthMedsNewItem => 'Neues Element';

  @override
  String get healthMedsEditItem => 'Element bearbeiten';

  @override
  String get healthMedsName => 'Name';

  @override
  String get healthMedsTypeMedication => 'Medikament';

  @override
  String get healthMedsTypeSupplement => 'Nahrungsergänzungsmittel';

  @override
  String get healthMedsDose => 'Dosis';

  @override
  String get healthMedsFrequencyDaily => 'Täglich';

  @override
  String get healthMedsFrequencyWeekly => 'Wöchentlich';

  @override
  String get healthMedsNotes => 'Notizen';

  @override
  String get healthMedsActive => 'Aktiv';

  @override
  String get healthMedsCancel => 'Abbrechen';

  @override
  String get healthMedsSave => 'Speichern';

  @override
  String get healthMedsUnnamed => 'Unbenannt';

  @override
  String get healthRoutineEmpty =>
      'Noch keine Routinen. Füge deine erste hinzu, um anzufangen.';

  @override
  String get healthRoutineAddRoutine => 'Routine hinzufügen';

  @override
  String get healthRoutineNewRoutine => 'Neue Routine';

  @override
  String get healthRoutineEditRoutine => 'Routine bearbeiten';

  @override
  String get healthRoutineName => 'Routinenname';

  @override
  String get healthRoutineTypeDaily => 'Täglich';

  @override
  String get healthRoutineTypeWeekly => 'Wöchentlich';

  @override
  String get healthRoutineCategoryHealth => 'Gesundheit';

  @override
  String get healthRoutineCategoryMindset => 'Denkweise';

  @override
  String get healthRoutineCategoryMobility => 'Beweglichkeit';

  @override
  String get healthRoutineCategoryRecovery => 'Erholung';

  @override
  String get healthRoutineNotes => 'Notizen';

  @override
  String get healthRoutineReminder => 'Erinnerung';

  @override
  String get healthRoutineActive => 'Aktiv';

  @override
  String get healthRoutineCancel => 'Abbrechen';

  @override
  String get healthRoutineSave => 'Speichern';

  @override
  String get healthRoutineUnnamed => 'Unbenannt';

  @override
  String get healthRecoveryScreenTitle => 'Erholungszentrum';

  @override
  String get healthRecoveryLogTooltip => 'Schlafdaten erfassen';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Schlafbewertung auf Grundlage der AASM-Empfehlungen. HRV und Ruheherzfrequenz nutzen persönliche Ausgangstrends, keine allgemeingültigen Schwellenwerte.';

  @override
  String get healthRecoveryEmpty =>
      'Noch keine Erholungsdaten. Erfasse Schlaf-, HRV- oder Herzfrequenzdaten, um Erkenntnisse zur Erholung zu sehen.';

  @override
  String get healthRecoveryEmptyCta => 'Schlafdaten erfassen';

  @override
  String get healthRecoverySleepError => 'Fehler beim Laden der Schlafdaten';

  @override
  String get healthRecoverySleepDurationTitle => 'Schlafdauer';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7-Tage-Durchschnitt: $hours h';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Erfüllt AASM';

  @override
  String get healthRecoveryBelowAasm => 'Unter AASM (7+ Std.)';

  @override
  String get healthRecoverySleepDebtTitle => 'Schlafdefizit (7 Tage)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours Stunden unter dem AASM-Ziel';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV (RMSSD) – Ausgangswert';

  @override
  String get healthRecoveryHrvNote =>
      'Persönlicher 21-Tage-Ausgangswert. Es werden keine allgemeingültigen Schwellenwerte angewandt.';

  @override
  String get healthRecoveryRhrTitle => 'Ruheherzfrequenz – Ausgangswert';

  @override
  String get healthRecoveryRhrNote =>
      'Eine Ruheherzfrequenz über dem persönlichen Ausgangswert kann auf unvollständige Erholung hinweisen.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Aktuell: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Ausgangswert: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Bereitschaftswert';

  @override
  String get healthStressScreenTitle => 'Stress und Geist';

  @override
  String get healthStressLogTooltip => 'Stressdaten erfassen';

  @override
  String get healthStressPss10Title =>
      'PSS-10-Fragebogen zum wahrgenommenen Stress';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Letzter Wert: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Abgeschlossen: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'PSS-10 erfasst den selbst berichteten wahrgenommenen Stress. Er liefert weder eine Diagnose noch Grenzwerte für die Punktzahl.';

  @override
  String get healthStressDailyLogTitle => 'Tägliches Stressprotokoll';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return 'Diese Woche: $_temp0, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Schnelle tägliche Eingabe (0–10). Wird verwendet, wenn PSS-10 nicht verfügbar ist.';

  @override
  String get healthStressLogToday => 'Heutigen Stress erfassen';

  @override
  String get healthStressBreathworkTitle => 'Atemübungen und Meditation';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einheiten',
      one: '$count Einheit',
    );
    return '$_temp0 diese Woche';
  }

  @override
  String get healthStressBreathworkNote =>
      'Verhaltensanpassung: erhöht den Stresswert um bis zu +5 (Obergrenze)';

  @override
  String get healthStressMoodTitle => 'Stimmung und Denken';

  @override
  String get healthStressMoodEmpty =>
      'Keine Stimmungseinträge in diesem Zeitraum. Erfasse deine Stimmung unter Heute.';

  @override
  String get healthStressMoodSummaryTitle => 'Stimmungsübersicht';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stimmungseinträge',
      one: '$count Stimmungseintrag',
    );
    return '$_temp0 in diesem Zeitraum';
  }

  @override
  String get healthStressCorrelationTitle => 'Korrelationserkenntnisse';

  @override
  String get healthStressCorrelationEmpty =>
      'Zusammenhänge zwischen Stress, Schlaf und HRV erscheinen hier, sobald ausreichend Daten verfügbar sind.';

  @override
  String get healthStressCorrelationNote =>
      'Korrelation bedeutet keine Kausalität. Dies sind ausschließlich beobachtete Muster.';

  @override
  String get healthPss10ResultDisclaimer =>
      'Dieser Wert zeigt deinen wahrgenommenen Stress im vergangenen Monat. Er ist keine klinische Diagnose. Wenn du erheblichen Stress erlebst, erwäge ein Gespräch mit einer medizinischen Fachperson.';

  @override
  String get healthPss10Reference =>
      'Quelle: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'Nie';

  @override
  String get healthPss10OptionAlmostNever => 'Fast nie';

  @override
  String get healthPss10OptionSometimes => 'Manchmal';

  @override
  String get healthPss10OptionFairlyOften => 'Ziemlich oft';

  @override
  String get healthPss10OptionVeryOften => 'Sehr oft';

  @override
  String get healthPss10Question1 =>
      'Wie oft warst du im letzten Monat aufgebracht, weil etwas Unerwartetes passiert ist?';

  @override
  String get healthPss10Question2 =>
      'Wie oft hattest du im letzten Monat das Gefühl, die wichtigen Dinge in deinem Leben nicht kontrollieren zu können?';

  @override
  String get healthPss10Question3 =>
      'Wie oft hast du dich im letzten Monat nervös und gestresst gefühlt?';

  @override
  String get healthPss10Question4 =>
      'Wie oft hattest du im letzten Monat Vertrauen in deine Fähigkeit, deine persönlichen Probleme zu bewältigen?';

  @override
  String get healthPss10Question5 =>
      'Wie oft hattest du im letzten Monat das Gefühl, dass die Dinge nach deinen Vorstellungen liefen?';

  @override
  String get healthPss10Question6 =>
      'Wie oft hast du im letzten Monat festgestellt, dass du nicht alle anstehenden Aufgaben bewältigen konntest?';

  @override
  String get healthPss10Question7 =>
      'Wie oft konntest du im letzten Monat Ärgernisse in deinem Leben unter Kontrolle halten?';

  @override
  String get healthPss10Question8 =>
      'Wie oft hattest du im letzten Monat das Gefühl, die Dinge im Griff zu haben?';

  @override
  String get healthPss10Question9 =>
      'Wie oft hast du dich im letzten Monat über Dinge geärgert, die außerhalb deiner Kontrolle lagen?';

  @override
  String get healthPss10Question10 =>
      'Wie oft hattest du im letzten Monat das Gefühl, dass sich Schwierigkeiten so hoch auftürmten, dass du sie nicht überwinden konntest?';

  @override
  String get healthTimelinePreventiveTitle => 'Vorsorgeuntersuchungen';

  @override
  String get healthTimelineDueOverdue => 'Fällig / überfällig';

  @override
  String get healthTimelineUpcoming => 'Bevorstehend';

  @override
  String get healthTimelineHistory => 'Verlauf';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Allgemeine Erinnerungen zum Gesundheitsbewusstsein. Wende dich für persönliche Empfehlungen an deine medizinische Fachperson.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Korrelationsmatrix';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'Die Analyse benötigt mindestens einige Wochen mit Daten';

  @override
  String get healthAnalyticsPerformanceTitle => 'Leistungsanalyse';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'Keine Leistungsprobleme erkannt';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Erkennung von Mangelzuständen';

  @override
  String get healthAnalyticsNoDeficiencies => 'Keine Mangelzustände erkannt';

  @override
  String get healthAnalyticsInjuryTitle => 'Verletzungsprognose';

  @override
  String get healthAnalyticsLoadError => 'Daten konnten nicht geladen werden';

  @override
  String get healthFitnessLoadError => 'Daten konnten nicht geladen werden';

  @override
  String get educationAnalyticsEmpty =>
      'Noch keine Lernaktivitäten. Deine Auswertungen erscheinen hier, sobald du Themen hinzufügst und Einheiten erfasst.';

  @override
  String get educationAnalyticsNoSubjects =>
      'Keine Lernzeit in diesem Zeitraum erfasst.';

  @override
  String get educationAnalyticsError =>
      'Auswertung konnte nicht geladen werden.';

  @override
  String get educationAnalyticsUnitHours => 'h';

  @override
  String get educationAnalyticsUnitDays => 'Tage';

  @override
  String get trackersTitle => 'Messungen';

  @override
  String get trackersAddTooltip => 'Messung hinzufügen';

  @override
  String get trackersSegmentActive => 'Aktiv';

  @override
  String get trackersSegmentArchived => 'Archiviert';

  @override
  String get trackersEmptyActive => 'Noch keine Messungen.';

  @override
  String get trackersEmptyArchived => 'Keine archivierten Messungen.';

  @override
  String get trackersMenuEdit => 'Bearbeiten';

  @override
  String get trackersMenuPin => 'Anheften';

  @override
  String get trackersMenuUnpin => 'Loslösen';

  @override
  String get trackersMenuMoveUp => 'Angeheftete Messung nach oben';

  @override
  String get trackersMenuMoveDown => 'Angeheftete Messung nach unten';

  @override
  String get trackersMenuArchive => 'Archivieren';

  @override
  String get trackersMenuUnarchive => 'Aus Archiv holen';

  @override
  String get trackersMaxPinned => 'Höchstens 6 angeheftet';

  @override
  String get trackersInvalidTarget => 'Ungültiger Zielwert';

  @override
  String get trackersSheetNewTitle => 'Neue Messung';

  @override
  String get trackersSheetEditTitle => 'Messung bearbeiten';

  @override
  String get trackersFieldTitle => 'Titel';

  @override
  String get trackersFieldValueType => 'Werttyp';

  @override
  String get trackersFieldUnit => 'Einheit (optional)';

  @override
  String get trackersFieldEnableTarget => 'Ziel aktivieren';

  @override
  String get trackersFieldTargetValue => 'Zielwert';

  @override
  String get trackersFieldTargetDirection => 'Zielrichtung';

  @override
  String get trackersFieldAggregation => 'Zusammenfassung';

  @override
  String get trackersFieldScaleMin => 'Skalenminimum';

  @override
  String get trackersFieldScaleMax => 'Skalenmaximum';

  @override
  String get trackersFieldIcon => 'Symbol';

  @override
  String get trackersFieldColor => 'Farbe';

  @override
  String get trackersDirectionAtLeast => 'Mindestens';

  @override
  String get trackersDirectionAtMost => 'Höchstens';

  @override
  String get trackersDirectionExact => 'Genau';

  @override
  String get trackersAggregationSum => 'Summe';

  @override
  String get trackersAggregationAverage => 'Durchschnitt';

  @override
  String get trackersAggregationLast => 'Letzter Wert';

  @override
  String get trackersButtonCancel => 'Abbrechen';

  @override
  String get trackersButtonSave => 'Speichern';

  @override
  String get trackersTypeBoolean => 'Boolesch';

  @override
  String get trackersTypeText => 'Text';

  @override
  String get trackersTypeScale => 'Skala';

  @override
  String get trackersTypeNumeric => 'Numerisch';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numerisch ($unit)';
  }

  @override
  String get trackersIconFitness => 'Fitness';

  @override
  String get trackersIconFood => 'Essen';

  @override
  String get trackersIconMoney => 'Geld';

  @override
  String get trackersIconRead => 'Lesen';

  @override
  String get trackersIconMood => 'Stimmung';

  @override
  String get trackersIconWater => 'Wasser';

  @override
  String get trackersIconSleep => 'Schlaf';

  @override
  String get trackersIconCheck => 'Häkchen';

  @override
  String get trackersIconStar => 'Stern';

  @override
  String get trackersColorDefault => 'Standard';

  @override
  String get trackersColorBlue => 'Blau';

  @override
  String get trackersColorGreen => 'Grün';

  @override
  String get trackersColorOrange => 'Orange';

  @override
  String get trackersColorPurple => 'Lila';

  @override
  String get trackersColorPink => 'Rosa';

  @override
  String get trackersColorRed => 'Rot';

  @override
  String get trackersColorTeal => 'Petrol';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Gelöschte Einträge';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'Keine gelöschten Einträge zum Wiederherstellen.';

  @override
  String get trackerDetailRestoreEntry => 'Wiederherstellen';

  @override
  String get trackerDetailRestoreExplanation =>
      'Die Wiederherstellung fügt dieser Messung denselben Wert, dasselbe Datum und dieselbe Notiz wieder hinzu.';

  @override
  String get trackerDetailTitle => 'Messung';

  @override
  String get trackerDetailNotFound => 'Messung nicht gefunden';

  @override
  String get trackerDetailAddEntryTooltip => 'Eintrag hinzufügen';

  @override
  String get trackerDetailEmptyEntries => 'Noch keine Einträge.';

  @override
  String get trackerDetailMenuEdit => 'Bearbeiten';

  @override
  String get trackerDetailMenuDelete => 'Löschen';

  @override
  String get trackerDetailDeleteDialogTitle => 'Eintrag löschen?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Dadurch wird der Eintrag aus deiner Messung entfernt.';

  @override
  String get trackerDetailButtonCancel => 'Abbrechen';

  @override
  String get trackerDetailButtonDelete => 'Löschen';

  @override
  String get trackerDetailButtonSave => 'Speichern';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Neuer Eintrag';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Eintrag bearbeiten';

  @override
  String get trackerDetailPickDate => 'Datum wählen';

  @override
  String get trackerDetailPickTime => 'Uhrzeit wählen';

  @override
  String get trackerDetailEntryDone => 'Erledigt';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Wert ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Text';

  @override
  String get trackerDetailEntryFieldValue => 'Wert';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Wert ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Notiz (optional)';

  @override
  String get trackerDetailValueDone => 'Erledigt';

  @override
  String get trackerDetailValueNotDone => 'Nicht erledigt';

  @override
  String get trackerDetailValueText => 'Text';

  @override
  String get trackerDetailTypeBoolean => 'Boolesch';

  @override
  String get trackerDetailTypeText => 'Text';

  @override
  String get trackerDetailTypeScale => 'Skala';

  @override
  String get trackerDetailTypeNumeric => 'Numerisch';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numerisch ($unit)';
  }

  @override
  String get archiveTitle => 'Archivzentrum';

  @override
  String get archiveActionCancel => 'Abbrechen';

  @override
  String get archiveActionSelect => 'Auswählen';

  @override
  String get archiveSearchLabel => 'Archivierte Kategorien suchen';

  @override
  String get archiveEmptyTitle => 'Keine archivierten Kategorien';

  @override
  String get archiveEmptyMessage => 'Archivierte Kategorien erscheinen hier.';

  @override
  String archiveArchivedOn(String date) {
    return 'Archiviert am $date';
  }

  @override
  String get archiveMenuUnarchive => 'Aus Archiv holen';

  @override
  String get archiveMenuDeletePermanently => 'Dauerhaft löschen';

  @override
  String archiveSelectedCount(int count) {
    return 'Ausgewählt: $count';
  }

  @override
  String get archiveBulkDelete => 'Löschen';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Aus Archiv holen ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '„$title“ aus dem Archiv holen?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'Ausgewählte Kategorien aus dem Archiv holen?';

  @override
  String get archiveDialogCancel => 'Abbrechen';

  @override
  String get archiveDialogUnarchive => 'Aus Archiv holen';

  @override
  String get archiveDialogDeletePermanently => 'Dauerhaft löschen';

  @override
  String archiveDeleteOneTitle(String title) {
    return '„$title“ dauerhaft löschen?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Diese Aktion lässt sich nicht rückgängig machen. Diese Messung, ihre Einträge und Pläne werden gelöscht. Die Cloud-Löschung benötigt eine Verbindung und bleibt bis zur Bestätigung ausstehend.';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kategorien',
      one: '$count Kategorie',
    );
    return '$_temp0 dauerhaft löschen?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Diese Aktion lässt sich nicht rückgängig machen. Diese Messungen, ihre Einträge und Pläne werden gelöscht. Die Cloud-Löschung benötigt eine Verbindung und bleibt bis zur Bestätigung ausstehend.';

  @override
  String get archiveRemotePending =>
      'Die Cloud-Löschung ist noch nicht bestätigt. Stelle eine Internetverbindung her und versuche es erneut.';

  @override
  String get archiveDeletedLocally =>
      'Von diesem Gerät gelöscht. Cloud-Löschung steht noch aus.';

  @override
  String get archiveRemoteConfirmed => 'Cloud-Löschung bestätigt.';

  @override
  String get archiveSelectionChanged =>
      'Das Archiv hat sich geändert. Prüfe deine Auswahl und versuche es erneut.';

  @override
  String get archiveSnackRestored => 'Wiederhergestellt';

  @override
  String get archiveSnackDeleted => 'Dauerhaft gelöscht';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kategorien',
      one: '$count Kategorie',
    );
    return '$_temp0 dauerhaft gelöscht';
  }

  @override
  String get archiveDateToday => 'heute';

  @override
  String get archiveDateYesterday => 'gestern';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tagen',
      one: '$count Tag',
    );
    return 'vor $_temp0';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'am $day.$month.$year';
  }

  @override
  String get exportTitle => 'Exportieren';

  @override
  String get exportSectionFormat => 'Format';

  @override
  String get exportSectionCategory => 'Kategorie';

  @override
  String get exportSectionDateRange => 'Zeitraum';

  @override
  String get exportSectionPreview => 'Vorschau';

  @override
  String get exportAllCategories => 'Alle Kategorien';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (archiviert)';
  }

  @override
  String get exportFieldCategory => 'Kategorie';

  @override
  String get exportIncludeArchived => 'Archivierte Kategorien einbeziehen';

  @override
  String get exportRangeCustom => 'Benutzerdefiniert';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return 'Zum Export: $_temp0';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Ungültige übersprungen: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Zeitraum: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Kategorie: $label';
  }

  @override
  String get exportButtonExport => 'In Datei exportieren';

  @override
  String get exportButtonExporting => 'Wird exportiert...';

  @override
  String get exportLastPathTitle => 'Letzter Exportpfad';

  @override
  String get exportCopyPath => 'Pfad kopieren';

  @override
  String get exportSnackPathCopied => 'Pfad kopiert';

  @override
  String get exportErrorTitle => 'Export fehlgeschlagen';

  @override
  String get exportSnackFailed => 'Export fehlgeschlagen';

  @override
  String get exportSnackDone => 'Exportiert';

  @override
  String get searchTitle => 'Suche';

  @override
  String searchTabEntries(int count) {
    return 'Einträge ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Kategorien ($count)';
  }

  @override
  String get searchLoadingTitle => 'Wird geladen';

  @override
  String get searchLoadingMessage => 'Suche wird vorbereitet…';

  @override
  String get searchTypeToSearchTitle => 'Zum Suchen eingeben';

  @override
  String get searchEntriesHint =>
      'Einträge nach Notiz, Wert oder Kategorie suchen.';

  @override
  String get searchCategoriesHint => 'Kategorien nach Titel suchen.';

  @override
  String get searchNoResultsTitle => 'Keine Ergebnisse';

  @override
  String get searchNoResultsMessage => 'Versuche eine andere Suche.';

  @override
  String get searchAreasOffNote =>
      'Einträge in ausgeschalteten Gedächtniskategorien werden nicht durchsucht.';

  @override
  String get searchAreasOffOpen => 'Gedächtniseinstellungen öffnen';

  @override
  String searchShowingLatest(int count) {
    return 'Die letzten $count werden angezeigt (Suche eingrenzen, um mehr zu sehen)';
  }

  @override
  String get searchFieldLabel => 'Suche';

  @override
  String get searchFilterAll => 'Alle';

  @override
  String get searchFilterCustom => 'Benutzerdefiniert';

  @override
  String get searchIncludeArchived => 'Archivierte einbeziehen';

  @override
  String get searchFieldCategory => 'Kategorie';

  @override
  String get searchAllCategories => 'Alle Kategorien';

  @override
  String get searchCategoryArchived => 'Archiviert';

  @override
  String get searchCategoryActive => 'Aktiv';

  @override
  String get searchErrorTitle => 'Suche konnte nicht geladen werden';

  @override
  String get healthLogsTitle => 'App-Zustandsprotokolle';

  @override
  String get healthLogsLoadingTitle => 'Protokolle werden geladen';

  @override
  String get healthLogsLoadingMessage =>
      'Letzte App-Zustandsprotokolle werden abgerufen...';

  @override
  String get healthLogsErrorTitle => 'Protokolle konnten nicht geladen werden';

  @override
  String get healthLogsRetry => 'Erneut versuchen';

  @override
  String get healthLogsFilterAll => 'Alle';

  @override
  String get healthLogsFilterError => 'Fehler';

  @override
  String get healthLogsFilterWarn => 'Warnung';

  @override
  String get healthLogsFilterInfo => 'Info';

  @override
  String get healthLogsCopy => 'Kopieren';

  @override
  String get healthLogsExport => 'Exportieren';

  @override
  String get healthLogsClear => 'Leeren';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Die letzten $count werden angezeigt';
  }

  @override
  String get healthLogsEmptyTitle => 'Noch keine Protokolle';

  @override
  String get healthLogsEmptyMessage =>
      'App-Zustandsprotokolle erscheinen hier.';

  @override
  String get healthLogsEmptyFilterTitle => 'Keine Protokolle für diesen Filter';

  @override
  String get healthLogsEmptyFilterMessage => 'Versuche einen anderen Filter.';

  @override
  String get healthLogsSnackCopied => 'Kopiert';

  @override
  String get healthLogsExportUnsupported => 'Export noch nicht unterstützt';

  @override
  String healthLogsExportedTo(String path) {
    return 'Exportiert nach $path';
  }

  @override
  String get healthLogsExportFailed => 'Export fehlgeschlagen';

  @override
  String get healthLogsClearDialogTitle =>
      'Alle App-Zustandsprotokolle löschen?';

  @override
  String get healthLogsClearDialogBody =>
      'Dadurch werden alle Protokolle dauerhaft entfernt.';

  @override
  String get healthLogsDialogCancel => 'Abbrechen';

  @override
  String get healthLogsDialogClear => 'Leeren';

  @override
  String get healthLogsSnackCleared => 'Protokolle geleert';

  @override
  String get calendarTitle => 'Archiv';

  @override
  String get calendarEmptyDay => 'Keine Einträge für diesen Tag.';

  @override
  String get calendarUnknownLabel => 'Unbekannt';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Monat • $month.$year';
  }

  @override
  String get monthlyPrevTooltip => 'Zurück';

  @override
  String get monthlyNextTooltip => 'Weiter';

  @override
  String monthlyBestStreak(int count) {
    return 'Beste Serie: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Mo';

  @override
  String get monthlyWeekdayTue => 'Di';

  @override
  String get monthlyWeekdayWed => 'Mi';

  @override
  String get monthlyWeekdayThu => 'Do';

  @override
  String get monthlyWeekdayFri => 'Fr';

  @override
  String get monthlyWeekdaySat => 'Sa';

  @override
  String get monthlyWeekdaySun => 'So';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Erledigt: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Marker',
      one: '$count Marker',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours Stunden',
      one: '$hours Stunde',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks Wochen',
      one: '$weeks Woche',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0 / Woche';
  }

  @override
  String get templatesMetaFastCycle => 'Kurzer Zyklus';

  @override
  String get templatesMetaSustainable => 'Nachhaltig';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g Kohlenhydrate';

  @override
  String get templatesMetaMinuteRange => '45–60 Min.';

  @override
  String get templatesMetaDaily => 'Täglich';

  @override
  String get templatesDomainBloodwork => 'Blut';

  @override
  String get templatesDomainBreathing => 'Atmung';

  @override
  String get templatesDomainRoutine => 'Routine';

  @override
  String get templatesDomainDiet => 'Ernährung';

  @override
  String get templatesDomainWorkout => 'Training';

  @override
  String get templatesDomainSleep => 'Schlaf';

  @override
  String get templatesBreathingBoxTitle => 'Boxatmung';

  @override
  String get templatesBreathingBoxTagline => 'Ausgleich und Konzentration';

  @override
  String get templatesBreathing478Title => '4-7-8-Technik';

  @override
  String get templatesBreathing478Tagline => 'Ruhe vor dem Schlafen';

  @override
  String get templatesBreathingCoherentTitle => 'Kohärente Atmung';

  @override
  String get templatesBreathingCoherentTagline => 'Herzfrequenzvariabilität';

  @override
  String get templatesBreathingTriangleTitle => 'Dreiecksatmung';

  @override
  String get templatesBreathingTriangleTagline => 'Ein einfacher Einstieg';

  @override
  String get templatesBreathingExtendedTitle => 'Verlängertes Ausatmen';

  @override
  String get templatesBreathingExtendedTagline =>
      'Parasympathische Aktivierung';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energie und Widerstandskraft';

  @override
  String get templatesRoutineMorningTitle => 'Morgenroutine';

  @override
  String get templatesRoutineMorningTagline => 'Einstieg in einen idealen Tag';

  @override
  String get templatesRoutineEveningTitle => 'Abendroutine';

  @override
  String get templatesRoutineEveningTagline => 'Ausruhen und vorbereiten';

  @override
  String get templatesRoutineDeepWorkTitle =>
      'Block für konzentriertes Arbeiten';

  @override
  String get templatesRoutineDeepWorkTagline => '90 Min. Konzentration';

  @override
  String get templatesDietMediterraneanTitle => 'Mediterrane Ernährung';

  @override
  String get templatesDietMediterraneanTagline => 'Langfristig ausgewogen';

  @override
  String get templatesDietLowCarbTitle => 'Kohlenhydratarm';

  @override
  String get templatesDietLowCarbTagline => 'Blutzuckerkontrolle';

  @override
  String get templatesDietFasting168Title => 'Intervallfasten 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Metabolische Flexibilität';

  @override
  String get templatesWorkoutPplTitle => 'Drücken / Ziehen / Beine';

  @override
  String get templatesWorkoutPplTagline => 'Klassischer Muskelaufbau';

  @override
  String get templatesWorkoutFullBodyTitle => 'Ganzkörper';

  @override
  String get templatesWorkoutFullBodyTagline => 'Anfängerstufe';

  @override
  String get templatesWorkoutZone2Title => 'Zone-2-Ausdauertraining';

  @override
  String get templatesWorkoutZone2Tagline => 'Mitochondriale Kapazität';

  @override
  String get templatesSleepHygieneTitle => 'Schlafhygieneprotokoll';

  @override
  String get templatesSleepHygieneTagline => 'Zirkadianer Neustart';

  @override
  String get templatesSleepBlueLightTitle => 'Blaulichtverzicht';

  @override
  String get templatesSleepBlueLightTagline => 'Melatoninschutz';

  @override
  String get todayMoodTrendEmpty =>
      'Noch keine Stimmungseinträge. Beginne mit dem heutigen Eintrag.';

  @override
  String get todayMoodSaveError =>
      'Speichern fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get todayMoodEmotionHappy => 'Glücklich';

  @override
  String get todayMoodEmotionPeaceful => 'Friedlich';

  @override
  String get todayMoodEmotionMotivated => 'Motiviert';

  @override
  String get todayMoodEmotionWorried => 'Besorgt';

  @override
  String get todayMoodEmotionStressed => 'Gestresst';

  @override
  String get todayMoodEmotionTired => 'Müde';

  @override
  String get todayMoodEmotionSad => 'Traurig';

  @override
  String get todayMoodEmotionAngry => 'Wütend';

  @override
  String get todayMoodEmotionFocused => 'Konzentriert';

  @override
  String get todayMoodEmotionJoyful => 'Fröhlich';

  @override
  String get todayMoodEmotionGrateful => 'Dankbar';

  @override
  String get todayMoodEmotionAnxious => 'Ängstlich';

  @override
  String get todayMoodTriggerWork => 'Arbeit';

  @override
  String get todayMoodTriggerFamily => 'Familie';

  @override
  String get todayMoodTriggerHealth => 'Gesundheit';

  @override
  String get todayMoodTriggerMoney => 'Geld';

  @override
  String get todayMoodTriggerRelationship => 'Beziehung';

  @override
  String get todayMoodTriggerSleep => 'Schlaf';

  @override
  String get todayMoodTriggerOther => 'Sonstiges';

  @override
  String get lifeMeditationOutlineNote =>
      'Dies ist ein Programmüberblick — gehe die Schritte oben in deinem eigenen Tempo durch.';

  @override
  String get financePortfolioEmptyTitle =>
      'Du hast noch keine Vermögenswerte hinzugefügt.';

  @override
  String get financePortfolioEmptyBody =>
      'Gib den aktuellen Wert deiner Vermögenswerte ein; hier erscheinen dein Nettovermögen und die Aufteilung.';

  @override
  String get financePortfolioAddAssetButton => 'Vermögenswert hinzufügen';

  @override
  String get financePortfolioFormAddTitle => 'Vermögenswert hinzufügen';

  @override
  String get financePortfolioFormEditTitle => 'Vermögenswert bearbeiten';

  @override
  String get financePortfolioFieldName => 'Name des Vermögenswerts';

  @override
  String get financePortfolioFieldType => 'Typ (z. B. Bargeld, Gold, Fonds)';

  @override
  String get financePortfolioFieldValue => 'Aktueller Wert';

  @override
  String get financeFormSaveButton => 'Speichern';

  @override
  String get financeFormDeleteButton => 'Löschen';

  @override
  String get financeAssetTypeOther => 'sonstiges';

  @override
  String get financeBudgetEmptyTitle =>
      'Du hast noch keine Budgets hinzugefügt.';

  @override
  String get financeBudgetEmptyBody =>
      'Lege ein monatliches Limit je Kategorie fest; deine Ausgaben werden automatisch aus tatsächlichen Buchungen berechnet.';

  @override
  String get financeBudgetAddButton => 'Budget hinzufügen';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total Budget';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent % verbraucht';
  }

  @override
  String get financeBudgetFormAddTitle => 'Budget hinzufügen';

  @override
  String get financeBudgetFormEditTitle => 'Budget bearbeiten';

  @override
  String get financeBudgetFieldCategory => 'Kategorie';

  @override
  String get financeBudgetFieldLimit => 'Monatliches Limit';

  @override
  String get financeGoalsEmptyTitle => 'Du hast noch keine Ziele hinzugefügt.';

  @override
  String get financeGoalsEmptyBody =>
      'Lege ein Sparziel fest; wir erfassen deinen Fortschritt und das geschätzte Zieldatum.';

  @override
  String get financeGoalsAddButton => 'Ziel hinzufügen';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Ziele',
      one: '$count aktives Ziel',
    );
    return '$_temp0 · Durchschnitt';
  }

  @override
  String get financeGoalsEtaCompleted => 'abgeschlossen';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months Monate',
      one: '$months Monat',
    );
    return '~$_temp0 · $amount/Monat';
  }

  @override
  String get financeGoalsEtaNoContribution =>
      'kein monatlicher Sparbetrag festgelegt';

  @override
  String get financeGoalsFormAddTitle => 'Ziel hinzufügen';

  @override
  String get financeGoalsFormEditTitle => 'Ziel bearbeiten';

  @override
  String get financeGoalsFieldName => 'Zielname';

  @override
  String get financeGoalsFieldTarget => 'Zielbetrag';

  @override
  String get financeGoalsFieldCurrent => 'Aktueller Betrag';

  @override
  String get financeGoalsFieldMonthly => 'Monatlicher Sparbetrag';

  @override
  String get financeSubsEmptyTitle =>
      'Du hast noch keine Abonnements hinzugefügt.';

  @override
  String get financeSubsEmptyBody =>
      'Füge deine aktiven Abonnements hinzu und sieh deine monatlichen Gesamtkosten an einem Ort.';

  @override
  String get financeSubsAddSubscriptionButton => 'Abonnement hinzufügen';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Abonnements',
      one: '$count aktives Abonnement',
    );
    return '$_temp0';
  }

  @override
  String get financeSubsPerMonth => '/ Monat';

  @override
  String get financeSubsPerYear => '/ Jahr';

  @override
  String get financeSubsFormAddTitle => 'Abonnement hinzufügen';

  @override
  String get financeSubsFormEditTitle => 'Abonnement bearbeiten';

  @override
  String get financeSubsFieldName => 'Name';

  @override
  String get financeSubsFieldAmount => 'Betrag';

  @override
  String get financeSubsFieldCategory => 'Kategorie (z. B. Unterhaltung)';

  @override
  String get financeSubsPeriodMonthly => 'Monatlich';

  @override
  String get financeSubsPeriodYearly => 'Jährlich';

  @override
  String get diagnosticsTopBarLabel => 'Einstellungen · Diagnose';

  @override
  String get diagnosticsTitle => 'Diagnose';

  @override
  String get diagnosticsIntro =>
      'Diese Datei enthält technische Informationen und aktuelle Protokolle zur Fehlerbehebung.';

  @override
  String get diagnosticsGenerating => 'Wird erstellt...';

  @override
  String get diagnosticsGenerateExport => 'Erstellen und exportieren';

  @override
  String get diagnosticsExportFailed => 'Export fehlgeschlagen';

  @override
  String get diagnosticsExportSuccess => 'Diagnosedaten exportiert';

  @override
  String get diagnosticsLastGenerated => 'Zuletzt erstellt';

  @override
  String get diagnosticsCopyPath => 'Pfad kopieren';

  @override
  String get diagnosticsPathCopied => 'Pfad kopiert';

  @override
  String get aiJournalTitle => 'Schnelleintrag';

  @override
  String get aiJournalInstruction =>
      'Erzähle mir, was du heute gemacht hast, und ich erfasse es für dich.';

  @override
  String get aiJournalHint =>
      'z. B. „45 Min. trainiert, Hähnchensalat mit ~500 kcal gegessen, 2 L Wasser getrunken, 30 Min. Mathe gelernt“';

  @override
  String get aiJournalSubmitButton => 'Analysieren und erfassen';

  @override
  String get aiJournalStatusAnalyzing => 'Wird analysiert…';

  @override
  String get aiJournalStatusApplying => 'Wird angewandt…';

  @override
  String get aiJournalStatusCancelled => 'Abgebrochen.';

  @override
  String get aiJournalNothingApplied =>
      'Es konnte nichts gespeichert werden — dein Text ist noch da. Versuche es erneut oder erfasse manuell.';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aktionen',
      one: '$count Aktion',
    );
    return '$_temp0 angewandt';
  }

  @override
  String get aiJournalCloudDisabled =>
      'KI ist nicht aktiviert. Dein Text bleibt erhalten; manuelle Eingabe ist weiterhin möglich.';

  @override
  String get healthNoTrainingYet =>
      'Noch kein Training erfasst. Erfasse deine erste Einheit über Hinzufügen.';

  @override
  String get healthNoBodyDataYet =>
      'Noch keine Daten zur Körperzusammensetzung.';

  @override
  String get healthNoNutritionYet =>
      'Noch keine Ernährung erfasst. Erfasse deine erste Mahlzeit über Hinzufügen.';

  @override
  String get healthNoMealsLogged => 'Für heute noch keine Mahlzeiten erfasst.';

  @override
  String get healthBiologyTopBarLabel => 'Gesundheit · Biologie';

  @override
  String get healthNoVitalsYet =>
      'Noch keine Vitalwerte. Erfasse deinen ersten Messwert über Hinzufügen.';

  @override
  String get healthNoBloodPanelYet => 'Noch kein Blutprofil erfasst.';

  @override
  String get healthNoNutrientPanelYet => 'Noch kein Nährstoffprofil erfasst.';

  @override
  String get healthSupplementStackTitle => 'Heutige Nahrungsergänzung';

  @override
  String get archivedCatsTitle => 'Archivierte Kategorien';

  @override
  String get archivedCatsEmptyTitle => 'Keine archivierten Titel';

  @override
  String get archivedCatsEmptyMessage =>
      'Archiviere eine Kategorie, damit sie hier erscheint.';

  @override
  String get archivedCatsErrorTitle =>
      'Archivierte Kategorien konnten nicht geladen werden';

  @override
  String get archivedCatsErrorMessage => 'Bitte versuche es erneut.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Einheit: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Aus Archiv holen';

  @override
  String get archivedCatsUnarchivedSnack => 'Kategorie aus Archiv geholt';

  @override
  String get archivedCatsActionFailedSnack => 'Aktion fehlgeschlagen';

  @override
  String get archivedCatsTypeBoolean => 'Boolesch';

  @override
  String get archivedCatsTypeText => 'Text';

  @override
  String get archivedCatsTypeScale => 'Skala';

  @override
  String get archivedCatsTypeNumeric => 'Numerisch';

  @override
  String get sysRecoverySecurityWarning => 'SICHERHEITSWARNUNG';

  @override
  String get sysRecoveryDbFailed =>
      'Die Datenbank konnte nicht geöffnet werden.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'Die App kann gerade nicht auf den Sicherheitsschlüssel deiner Daten zugreifen. Versuche es erneut, sobald der sichere Speicher verfügbar ist, oder kontaktiere den Support. Das Zurücksetzen lokaler Daten stellt den Schlüsselzugriff nicht wieder her.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Deine Daten sind noch auf diesem Telefon. Gib Speicherplatz frei oder warte einen Moment und versuche es dann erneut. Wenn das Problem bleibt, wende dich an den Support.';

  @override
  String get sysRecoveryResetUnfinished =>
      'Das Zurücksetzen ist nicht abgeschlossen. Einige Daten sind möglicherweise schon gelöscht. Wenn du fortfährst, wird der Rest gelöscht.';

  @override
  String get sysRecoveryFaultPersists =>
      'Die App konnte deine Daten bei mehreren Starts nicht öffnen. Die Daten sind noch auf diesem Telefon. Starte zuerst das Telefon neu, aktualisiere die App und versuche es erneut. Wenn das nicht hilft, wende dich an den Support oder setze die App zurück und beginne neu.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Deine Daten befinden sich weiterhin auf diesem Telefon, aber der zugehörige Sicherheitsschlüssel wurde beim Sichern oder Wechseln des Telefons nicht mit übertragen.\n\nAktualisiere auf deinem alten Telefon die App und erstelle in den Einstellungen mit „$feature“ eine Übertragungsdatei. Oder richte dieses Telefon aus einer verschlüsselten Computer-Sicherung neu ein.\n\nWenn du das alte Telefon nicht mehr hast, lassen sich diese Daten nicht öffnen. Du kannst zurücksetzen und neu beginnen.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Deine Daten befinden sich weiterhin auf diesem Telefon, aber der zugehörige Sicherheitsschlüssel wurde beim Sichern oder Wechseln des Telefons nicht mit übertragen.\n\nAktualisiere auf deinem alten Telefon die App und erstelle in den Einstellungen mit „$feature“ eine Übertragungsdatei.\n\nWenn du das alte Telefon nicht mehr hast, lassen sich diese Daten nicht öffnen. Du kannst zurücksetzen und neu beginnen.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'Beim Zurücksetzen werden die Daten auf diesem Telefon dauerhaft gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get sysRecoveryRetry => 'Erneut versuchen';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Lokale Daten zurücksetzen (löscht Daten)';

  @override
  String get sysRecoveryResetTitle => 'Alle lokalen Daten zurücksetzen?';

  @override
  String get sysRecoveryResetWarning =>
      'Dadurch werden alle lokalen Gesundheits-, Finanz- und persönlichen Daten DAUERHAFT gelöscht.';

  @override
  String get sysRecoveryResetIrreversible =>
      'Diese Aktion lässt sich nicht rückgängig machen.';

  @override
  String get sysRecoveryCancel => 'Abbrechen';

  @override
  String get sysRecoveryResetEverything => 'ALLES ZURÜCKSETZEN';

  @override
  String get sysRecoveryConfirmTitle => 'Zurücksetzen bestätigen';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Gib zur Bestätigung „$token“ ein:';
  }

  @override
  String get sysRecoveryConfirm => 'Bestätigen';

  @override
  String get safeRecoveryCriticalError => 'KRITISCHER FEHLER';

  @override
  String get safeRecoveryHeadline => 'Etwas ist schiefgelaufen.';

  @override
  String get safeRecoveryQuote =>
      '„LifeOS kann nicht sicher fortfahren. Versuche, die App neu zu starten.“';

  @override
  String get safeRecoveryRestart => 'App neu starten';

  @override
  String get safeRecoveryResetLocal => 'Lokale Daten zurücksetzen';

  @override
  String get safeRecoveryResetDialogTitle => 'Daten zurücksetzen?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Alle lokalen Daten werden gelöscht. Dies lässt sich nicht rückgängig machen.';

  @override
  String get safeRecoveryResetDialogCancel => 'Abbrechen';

  @override
  String get safeRecoveryResetDialogConfirm => 'Zurücksetzen';

  @override
  String get backFabLabel => 'Zurück';

  @override
  String get dosedTagAdd => 'Hinzufügen';

  @override
  String get aiConfirmReviewTitle => 'KI-Ergebnisse prüfen';

  @override
  String get aiConfirmActionsTitle => 'Aktionen bestätigen';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Sicherheit: $percent %';
  }

  @override
  String get aiConfirmCancel => 'Abbrechen';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aktionen anwenden',
      one: '$count Aktion anwenden',
      zero: 'Aktion anwenden',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Noch keine aktiven Ziele. Erstelle oben dein erstes Ziel.';

  @override
  String get educationPomodoroFocusTip =>
      'Schütze dein Fokusfenster — widme dich in dieser Einheit deiner schwierigsten Aufgabe und hebe Ablenkungen für später auf.';

  @override
  String get educationPomodoroFocusLabel => 'Fokuseinheit';

  @override
  String get educationPomodoroBreakLabel => 'Pause';

  @override
  String get educationPomodoroSessionsEmpty => 'Heute noch keine Lerneinträge.';

  @override
  String get educationPomodoroCourseLabel => 'FACH';

  @override
  String get educationPomodoroCoursePick => 'Fach wählen';

  @override
  String get educationPomodoroNoCourses =>
      'Füge zuerst ein Fach hinzu, damit deine Fokuszeit gespeichert wird und in der Auswertung erscheint.';

  @override
  String get educationPomodoroAddCourse => 'Fach hinzufügen';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count abgeschlossene Fokusblöcke konnten nicht gespeichert werden.',
      one: '1 abgeschlossener Fokusblock konnte nicht gespeichert werden.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'Heute gespeichert';

  @override
  String get educationPomodoroStatusDone => 'erledigt';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes Min.';
  }

  @override
  String get stressLevelOptimal => 'Optimal – bereit';

  @override
  String get stressLevelLow => 'Geringer Stress';

  @override
  String get stressLevelModerate => 'Mäßige Belastung';

  @override
  String get stressLevelHigh => 'Hohe Beanspruchung';

  @override
  String get stressLevelOverreached => 'Überlastet';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'Ruheherzfrequenz';

  @override
  String get stressFactorSleepDebt => 'Schlafdefizit';

  @override
  String get stressFactorTrainingLoad => 'Trainingsbelastung';

  @override
  String get stressFactorNasaTlx => 'Subjektiv (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Bereit';

  @override
  String get recoveryLevelModerate => 'Mäßig';

  @override
  String get recoveryLevelFatigued => 'Ermüdet';

  @override
  String get recoveryLevelRest => 'Ausruhen';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV unter dem Ausgangswert; erwäge einen leichten Tag';

  @override
  String get recoveryRecHrvSuppressed =>
      'HRV deutlich vermindert; gib Erholung Vorrang';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'Ruheherzfrequenz um $bpm bpm erhöht';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Letzte Nacht nur $hours h Schlaf';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Angesammeltes Schlafdefizit von $hours h';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Zuletzt hohe Trainingsbelastung; beobachte deine Erholung';

  @override
  String get recoveryRecGood => 'Erholung sieht gut aus, bereit fürs Training';

  @override
  String get financeTodayNoTransactions => 'Heute keine Buchungen.';

  @override
  String get categoriesHeading => 'Kategorien';

  @override
  String get brainMoodSaveFailed =>
      'Speichern fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get brainMoodScaleVeryBad => 'sehr schlecht';

  @override
  String get brainMoodScaleBad => 'schlecht';

  @override
  String get brainMoodScaleOkay => 'okay';

  @override
  String get brainMoodScaleGood => 'gut';

  @override
  String get brainMoodScaleVeryGood => 'sehr gut';

  @override
  String get brainEnergyScaleVeryLow => 'sehr niedrig';

  @override
  String get brainEnergyScaleLow => 'niedrig';

  @override
  String get brainEnergyScaleMedium => 'mittel';

  @override
  String get brainEnergyScaleHigh => 'hoch';

  @override
  String get brainEnergyScaleVeryHigh => 'sehr hoch';

  @override
  String get brainCycleSaveFailed =>
      'Speichern fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Beginn des Zyklus. Gib dir Raum.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'Die Energie steigt. Eine gute Zeit für Neues.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Zeitfenster höchster Energie.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Eine Phase des Langsamerwerdens. Gib Erholung Vorrang.';

  @override
  String get brainCyclePhaseMenstrual => 'Menstruationsphase';

  @override
  String get brainCyclePhaseFollicular => 'Follikelphase';

  @override
  String get brainCyclePhaseOvulation => 'Eisprung';

  @override
  String get brainCyclePhaseLuteal => 'Lutealphase';

  @override
  String get onboardingRecoAddFailed =>
      'Hinzufügen fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen',
      one: '$count Routine',
    );
    return '✓ $_temp0 und 1 Programm hinzugefügt';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen',
      one: '$count Routine',
    );
    return '✓ $_temp0 hinzugefügt';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7-Tage-Schlafneustart';

  @override
  String get onboardingRecoProgramMorningReset21 => '21-Tage-Morgenneustart';

  @override
  String get onboardingRecoProgramHabit66 => '66 Tage für eine neue Gewohnheit';

  @override
  String get todayHydrationAddButton => 'Hinzufügen';

  @override
  String get healthInsightSleepDebtTitle => 'Angesammeltes Schlafdefizit';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'In der vergangenen Woche wurde ein Schlafdefizit von $hours Stunden erkannt. AASM empfiehlt mindestens 7 Stunden/Nacht.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Strebe in den nächsten Nächten 30–60 Minuten zusätzlichen Schlaf an';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Halte regelmäßige Schlafzeiten ein';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Begrenze die Bildschirmzeit 1 Stunde vor dem Schlafengehen';

  @override
  String get healthInsightLoadSpikeTitle => 'Spitze der Trainingsbelastung';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'Die wöchentliche Trainingsbelastung ist gegenüber letzter Woche um $percent % gestiegen. Schnelle Belastungssteigerungen können das Verletzungsrisiko erhöhen.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Erwäge eine leichtere Einheit oder einen aktiven Erholungstag';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Achte auf ungewöhnliche Müdigkeit oder Gelenkbeschwerden';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Steigere die Trainingsbelastung schrittweise um 10–15 % pro Woche';

  @override
  String get healthInsightStressHighTitle => 'Erhöhter Stress erkannt';

  @override
  String healthInsightStressHighReason(int score) {
    return 'Dein Stresswert beträgt $score/100.';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Versuche eine 5-minütige Atemübung';

  @override
  String get healthInsightStressHighStep2 =>
      'Mache nach Möglichkeit einen kurzen Spaziergang im Freien';

  @override
  String get healthInsightStressHighStep3 =>
      'Erwäge, die Stressursachen zur Bewusstwerdung zu erfassen';

  @override
  String get healthInsightNutritionTitle => 'Ernährung außerhalb des Ziels';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Dein Wert zur Einhaltung des Ernährungsplans beträgt $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Prüfe deine Kalorien- und Makronährstoffziele';

  @override
  String get healthInsightNutritionStep2 =>
      'Plane die Mahlzeiten für die nächsten 2–3 Tage voraus';

  @override
  String get healthInsightNutritionStep3 =>
      'Konzentriere dich zuerst auf die Eiweißaufnahme, wenn das Erfassen schwerfällt';

  @override
  String get healthInsightCardioTitle => 'Kardiometabolische Werte';

  @override
  String get healthInsightCardioReason =>
      'Einige kardiometabolische Indikatoren liegen außerhalb des Normalbereichs.';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return 'Dein durchschnittlicher Blutdruck von $systolic/$diastolic mmHg liegt außerhalb des Normalbereichs.';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'Dein HbA1c-Wert von $value liegt außerhalb des Normalbereichs.';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return 'Dein durchschnittlicher Blutdruck von $systolic/$diastolic mmHg und dein HbA1c-Wert von $hba1c liegen außerhalb des Normalbereichs.';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Besprich diese Trends mit deiner medizinischen Fachperson';

  @override
  String get healthInsightCardioStep2 =>
      'Beobachte die Werte weiter regelmäßig';

  @override
  String get healthInsightCardioDisclaimer =>
      'Dies ist keine medizinische Diagnose. Wende dich zur klinischen Einordnung an eine medizinische Fachperson.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'Hohe Gesamtbeanspruchung';

  @override
  String get healthInsightSystemStrainTitleElevated =>
      'Erhöhte Gesamtbeanspruchung';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Zusammengesetzter Beanspruchungswert: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Mehrere Stresssignale erkannt.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Gib heute Nacht mindestens 8 Stunden Schlaf Vorrang';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Erwäge einen Ruhe- oder aktiven Erholungstag';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Reduziere Koffein und andere anregende Stoffe';

  @override
  String get healthInsightAutonomicTitle => 'Erhöhte sympathische Aktivität';

  @override
  String get healthInsightAutonomicStep1 =>
      'Übe tiefes Atmen oder Boxatmung (4-7-8-Muster)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Begrenze hochintensives Training vorübergehend';

  @override
  String get healthInsightAutonomicStep3 =>
      'Konzentriere dich auf parasympathische Aktivierung: Spaziergänge in der Natur, Meditation';

  @override
  String get healthInsightCardioRiskTitle =>
      'Erhöhtes kardiometabolisches Risiko';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Risikowert: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Mehrere Risikofaktoren erkannt.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Besprich das Risikoprofil mit deiner medizinischen Fachperson';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Konzentriere dich auf beeinflussbare Faktoren: Bewegung, Ernährung, Stressbewältigung';

  @override
  String get healthInsightCrpSpikeTitle => 'Entzündungsspitze erkannt';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Achte auf Symptome und erfasse jede Erkrankung';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Sorge für ausreichend Ruhe und Erholung';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Erwäge einen CRP-Kontrolltest in 2–4 Wochen';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorsorgeuntersuchungen fällig',
      one: '1 Vorsorgeuntersuchung fällig',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Bei dir könnten $count Vorsorgeuntersuchungen zur Terminvereinbarung anstehen.',
      one:
          'Bei dir könnte 1 Vorsorgeuntersuchung zur Terminvereinbarung anstehen.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Prüfe deinen Vorsorgeplan im Gesundheitsverlauf';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Vereinbare überfällige Untersuchungen mit deiner Praxis';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Allgemeine Hinweise zur Aufmerksamkeit. Deine medizinische Fachperson legt den tatsächlichen Vorsorgeplan fest.';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return 'Wert: $score/100.';
  }

  @override
  String get healthInsightFitnessLowTitle => 'Fitness braucht Aufmerksamkeit';

  @override
  String get healthInsightFitnessModerateTitle =>
      'Fitness kann sich verbessern';

  @override
  String get healthInsightStrengthLowTitle => 'Kraft braucht Aufmerksamkeit';

  @override
  String get healthInsightStrengthModerateTitle => 'Kraft kann sich verbessern';

  @override
  String get healthInsightSleepLowTitle => 'Schlaf braucht Aufmerksamkeit';

  @override
  String get healthInsightSleepModerateTitle => 'Schlaf kann sich verbessern';

  @override
  String get healthInsightNutritionLowTitle =>
      'Ernährung braucht Aufmerksamkeit';

  @override
  String get healthInsightNutritionModerateTitle =>
      'Ernährung kann sich verbessern';

  @override
  String get healthInsightStressLowTitle => 'Stress braucht Aufmerksamkeit';

  @override
  String get healthInsightStressModerateTitle => 'Stress kann sich verbessern';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Kardiometabolik braucht Aufmerksamkeit';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Kardiometabolik kann sich verbessern';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Strebe mindestens 150 Min. mäßige Aktivität pro Woche an (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Beginne mit 10-minütigen Spaziergängen und steigere dich';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Strebe mindestens 2 Krafttrainingstage pro Woche an (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Konzentriere dich auf Mehrgelenksübungen für große Muskelgruppen';

  @override
  String get healthInsightSleepActionStep1 =>
      'Strebe mindestens 7 Stunden pro Nacht an (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Halte regelmäßige Schlafzeiten ein';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Erfasse Mahlzeiten regelmäßig für eine bessere Übersicht';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Konzentriere dich zuerst auf das Erreichen deiner Eiweißziele';

  @override
  String get healthInsightStressActionStep1 =>
      'Sieh dir deine letzten Stressaufzeichnungen an';

  @override
  String get healthInsightStressActionStep2 =>
      'Versuche täglich 5 Min. Atemübungen oder Meditation';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Beobachte die Werte weiter regelmäßig';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Wende dich zur Einordnung an eine medizinische Fachperson';

  @override
  String get screeningAnnualCheckupTitle => 'Jährliche Gesundheitsuntersuchung';

  @override
  String get screeningAnnualCheckupRationale =>
      'Für alle Erwachsenen jährlich empfohlen.';

  @override
  String get screeningBloodPanelTitle => 'Jährliches Blutprofil';

  @override
  String get screeningBloodPanelRationale =>
      'Jährliche umfassende Blutuntersuchung zur Erfassung von Ausgangswerten.';

  @override
  String get screeningDentalTitle => 'Zahnärztliche Kontrolle';

  @override
  String get screeningDentalRationale =>
      'Alle 6 Monate für die Mundgesundheit empfohlen.';

  @override
  String get screeningEyeExamTitle => 'Augenuntersuchung';

  @override
  String get screeningEyeExamRationale =>
      'Augenuntersuchungen werden alle 1–2 Jahre empfohlen.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Ab 60 Jahren werden jährliche Augenuntersuchungen empfohlen.';

  @override
  String get screeningBloodPressureTitle => 'Blutdruckkontrolle';

  @override
  String get screeningBloodPressureRationale =>
      'Regelmäßige Blutdruckkontrollen werden für alle Erwachsenen empfohlen.';

  @override
  String get screeningLipidPanelTitle => 'Lipidprofil';

  @override
  String get screeningLipidPanelRationale =>
      'Lipidkontrolle alle 4–6 Jahre für Erwachsene unter 40.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Ab 40 Jahren werden jährliche Lipidtests empfohlen.';

  @override
  String get screeningDiabetesTitle =>
      'Diabetes-Früherkennung (HbA1c/Nüchternglukose)';

  @override
  String get screeningDiabetesRationale =>
      'Ab 35 Jahren wird alle 3 Jahre eine Diabetes-Früherkennung empfohlen.';

  @override
  String get screeningColonTitle => 'Darmkrebsfrüherkennung';

  @override
  String get screeningColonRationale =>
      'Darmkrebsfrüherkennung wird ab 45 Jahren empfohlen.';

  @override
  String get screeningSkinTitle => 'Hautkrebsfrüherkennung';

  @override
  String get screeningSkinRationale => 'Jährliche Hautuntersuchung empfohlen.';

  @override
  String get healthAnalyticsEmpty =>
      'Noch nicht genug Gesundheitsdaten für Auswertungen. Sobald du Aktivität, Schlaf und Ernährung erfasst, erscheinen hier persönliche Erkenntnisse.';

  @override
  String get genericError =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get paywallUpgradeCta => 'Upgrade';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Monatsübersicht';

  @override
  String get paywallLabelHealthAnalytics => 'Gesundheitsauswertung';

  @override
  String get paywallLabelEducationAnalytics => 'Lernauswertung';

  @override
  String get appShellOfflineBanner =>
      'Offline — deine Änderungen werden lokal gespeichert';

  @override
  String get paywallLabelAiJournal => 'KI-Tagebuch';

  @override
  String get lifeJournalSaveFailed =>
      'Speichern fehlgeschlagen — dein Text steht noch im Feld. Versuche es erneut.';

  @override
  String get paywallLabelTrackers => 'Messungen';

  @override
  String get paywallLabelCrossDomain => 'Bereichsübergreifende Erkenntnisse';

  @override
  String get paywallLabelZReport => 'Z-Bericht';

  @override
  String unitMinutesShort(String value) {
    return '$value Min.';
  }

  @override
  String get unitHourShort => 'h';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target Min.';
  }

  @override
  String unitDaysShort(String value) {
    return '$value T.';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '$hours h $minutes Min.';
  }

  @override
  String get routineTypeAvoidLabel => 'Aufhören';

  @override
  String get bloodCategoryHematology => 'Hämatologie';

  @override
  String get bloodCategoryMetabolic => 'Stoffwechsel';

  @override
  String get bloodCategoryLipid => 'Blutfette';

  @override
  String get bloodCategoryLiver => 'Leber';

  @override
  String get bloodCategoryKidney => 'Niere';

  @override
  String get bloodCategoryThyroid => 'Schilddrüse';

  @override
  String get bloodCategoryHormone => 'Hormone';

  @override
  String get bloodCategoryVitamin => 'Vitamine';

  @override
  String get bloodCategoryMineral => 'Mineralstoffe';

  @override
  String get bloodCategoryInflammation => 'Entzündung';

  @override
  String get bloodCategoryCardiac => 'Herz';

  @override
  String get meditationLevelBeginner => 'Anfänger';

  @override
  String get meditationLevelIntermediate => 'Mittelstufe';

  @override
  String get meditationLevelAdvanced => 'Fortgeschritten';

  @override
  String get meditationProg1Title => '7 Tage Achtsamkeit';

  @override
  String get meditationProg1Style => 'Achtsamkeit';

  @override
  String get meditationProg1Duration => '7 Tage × 10 Min.';

  @override
  String get meditationProg1Desc =>
      'Zum Atem zurückkehren, den Körper wahrnehmen und den gegenwärtigen Moment bemerken.';

  @override
  String get meditationProg1S1 => 'Tag 1 — Einfach atmen (10 Min.)';

  @override
  String get meditationProg1S2 => 'Tag 2 — Körperreise (10 Min.)';

  @override
  String get meditationProg1S3 => 'Tag 3 — Gedanken beobachten (12 Min.)';

  @override
  String get meditationProg1S4 => 'Tag 4 — Geräusche wahrnehmen (10 Min.)';

  @override
  String get meditationProg1S5 => 'Tag 5 — Gehmeditation (15 Min.)';

  @override
  String get meditationProg1S6 => 'Tag 6 — Offenes Gewahrsein (15 Min.)';

  @override
  String get meditationProg1S7 => 'Tag 7 — Dankbarkeit und Absicht (12 Min.)';

  @override
  String get meditationProg2Title => 'Metta (Liebende Güte)';

  @override
  String get meditationProg2Style => 'Liebende Güte';

  @override
  String get meditationProg2Duration => '14 Tage × 12 Min.';

  @override
  String get meditationProg2Desc =>
      'Mitgefühl zuerst dir selbst, dann nahestehenden Menschen und schließlich allen senden.';

  @override
  String get meditationProg2S1 => 'Woche 1 — Liebe für dich selbst';

  @override
  String get meditationProg2S2 =>
      'Woche 2 — Für nahestehende Menschen, Fremde und alle';

  @override
  String get meditationProg3Title => 'Atemübungsprogramm';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 Tage × 15 Min.';

  @override
  String get meditationProg3Desc => '4-7-8, Boxatmung und Wechselatmung.';

  @override
  String get meditationProg3S1 => 'Woche 1 — 4-7-8-Atmung';

  @override
  String get meditationProg3S2 => 'Woche 2 — Boxatmung (4-4-4-4)';

  @override
  String get meditationProg3S3 => 'Woche 3 — Nadi Shodhana (Wechselatmung)';

  @override
  String get meditationProg4Title => 'Schlafmeditation';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Flexibel × 20 Min.';

  @override
  String get meditationProg4Desc =>
      'Ganzkörperentspannung im Bett, sanft in den Schlaf gleiten.';

  @override
  String get meditationProg4S1 => 'Körperreise (20 Min.)';

  @override
  String get meditationProg4S2 => 'Yoga-Nidra-Rotation (20 Min.)';

  @override
  String get meditationProg4S3 => 'Zählen und Atmen (15 Min.)';

  @override
  String get meditationProg5Title => 'Konzentration aufbauen';

  @override
  String get meditationProg5Style => 'Konzentration';

  @override
  String get meditationProg5Duration => '30 Tage × 12 Min.';

  @override
  String get meditationProg5Desc =>
      'Fokus auf einen Punkt und anhaltende Aufmerksamkeit.';

  @override
  String get meditationProg5S1 => 'Woche 1 — Eine Kerzenflamme betrachten';

  @override
  String get meditationProg5S2 => 'Woche 2 — Ein Mantra wiederholen';

  @override
  String get meditationProg5S3 => 'Woche 3 — Zählen (1–10)';

  @override
  String get meditationProg5S4 => 'Woche 4 — Offene Aufmerksamkeit';

  @override
  String get meditationProg6Title => 'Vipassana (Einsicht)';

  @override
  String get meditationProg6Style => 'Einsicht';

  @override
  String get meditationProg6Duration => '60 Tage × 30 Min.';

  @override
  String get meditationProg6Desc =>
      'Die Vergänglichkeit von Gedanken und Gefühlen beobachten.';

  @override
  String get meditationProg6S1 => 'Monat 1 — Anapana (Atembewusstsein)';

  @override
  String get meditationProg6S2 => 'Monat 2 — Vipassana (Körperempfindungen)';

  @override
  String legalLastUpdated(String date) {
    return 'Zuletzt aktualisiert: $date';
  }

  @override
  String get legalPrivacyTitle => 'Datenschutzerklärung';

  @override
  String get legalPrivacyUpdatedDate => '30. Dezember 2026';

  @override
  String get legalPrivacyContact =>
      'Anfragen zu Datenlöschung, Datenübertragbarkeit oder Widerspruch: support@yulalab.com — Beantwortung innerhalb von 30 Tagen gemäß DSGVO/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Von uns erhobene Daten';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS verarbeitet deine Gesundheits-, Finanz-, Bildungs- und Lebensdaten hauptsächlich auf deinem Gerät. Wenn du ein Konto erstellst, werden deine E-Mail-Adresse und Authentifizierungsdaten in Supabase gespeichert. Die App verwendet eine zufällig erzeugte Gerätekennung, um Installationen und Synchronisierungskonflikte zu unterscheiden.';

  @override
  String get legalPrivacyS1P2 => 'Möglicherweise erhobene Daten:';

  @override
  String get legalPrivacyS1P3 => '• Konto: E-Mail, Passwort-Hash';

  @override
  String get legalPrivacyS1P4 =>
      '• Gesundheit: Schlaf-, Trainings-, Ernährungs-, Medikamenten- und Vitalwerteinträge, die du selbst erfasst. Mit deiner Erlaubnis liest LifeOS aus Apple Health / Health Connect nur Schritte, Schlaf und Trainings; die Tage der Periode liest es nur, wenn du das in der Zyklusverfolgung gesondert erlaubst. LifeOS schreibt nichts in diese Apps.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finanzen: Buchungs-, Budget-, Ziel- und Abonnementaufzeichnungen';

  @override
  String get legalPrivacyS1P6 =>
      '• Leben: Gewohnheiten, Tagebuch, Dankbarkeit, Vision';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnose: Sentry-Fehlerberichte werden nur gesendet, wenn du Absturzberichte ausdrücklich aktivierst. Benutzer- und E-Mail-Felder werden vor der Übertragung entfernt; technischer Geräte-, Betriebssystem- und Fehlerkontext kann enthalten bleiben.';

  @override
  String get legalPrivacyS1P8 =>
      '• KI: Die Online-Textverarbeitung benötigt für jede Anfrage eine gesonderte Freigabe. Sie zeigt den ausgewählten Text, gegebenenfalls ein lokales Bezugsdatum, Anbieter und Modell. Die Zustimmung zur Cloud-Synchronisierung erlaubt keine KI-Weitergabe.';

  @override
  String get legalPrivacyS1P9 =>
      '• Technische Kennung: zufällig erzeugte Gerätekennung, App-Version und Synchronisierungsstatus';

  @override
  String get legalPrivacyS2Heading => '2. Datenspeicherung';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS speichert Aufzeichnungen im lokalen App-Speicher. Der Schutz hängt von Plattform und Speichertyp ab; die Brain-Einstellungen zeigen den aktuellen Speicherstatus. Die optionale Cloud-Synchronisierung bleibt aus, bis du sie aktivierst.';

  @override
  String get legalPrivacyS2P2 =>
      'Wenn du die Cloud-Synchronisierung ausdrücklich aktivierst, werden unterstützte Tracker-Inhalte, Gerätekennung und Zeitstempel an Supabase gesendet. Der Zugriff wird durch Kontoidentität und Row Level Security begrenzt; für ein Online-System wird keine absolute Zugriffs- oder Verfügbarkeitsgarantie gegeben.';

  @override
  String get legalPrivacyS3Heading => '3. Drittanbieterdienste';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (Konto und optionale Synchronisierung): verarbeitet E-Mail- und Authentifizierungsdaten sowie bei aktivierter Synchronisierung unterstützte Tracker-Inhalte und technische Synchronisierungsfelder.';

  @override
  String get legalPrivacyS3P2 =>
      '• Online-KI ist optional und benötigt für jede Anfrage die gesonderte Freigabe des genauen Texts. Manuelles Erfassen funktioniert ohne KI.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (optionale Diagnose): kann Fehler- und Leistungsereignisse nur senden, wenn du Absturzberichte ausdrücklich aktivierst. Automatische Sitzungserfassung ist aus; Benutzer- und E-Mail-Felder werden entfernt, technischer Kontext kann enthalten bleiben.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: Abonnementverwaltung.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: Lesezugriff nur mit deiner Erlaubnis.';

  @override
  String get legalPrivacyS4Heading => '4. KI-Datennutzung';

  @override
  String get legalPrivacyS4P1 =>
      'Wenn Online-KI verfügbar ist, wird freigegebener Text über das authentifizierte LifeOS-Gateway an den in der Freigabe genannten Anbieter geleitet. Nur der ausgewählte Text und das erforderliche Bezugsdatum werden gesendet; gespeicherte Aufzeichnungen, Audio und Fotos werden nicht automatisch angehängt. Anfragekennungen, Konto-/Sitzungskennungen, Kontingentzeitstempel sowie Token-/Kostenzähler werden vom Gateway für Zugriffs- und Nutzungskontrollen gespeichert; ursprüngliche Prompts und Modellantworten werden nicht in seinem Kontingentprotokoll gespeichert. Die Verarbeitung beim Anbieter unterliegt dessen geltenden Bedingungen. Lokales manuelles Erfassen erfordert weder KI noch Cloud-Synchronisierung.';

  @override
  String get legalPrivacyS5Heading => '5. Deine Rechte nach DSGVO / KVKK';

  @override
  String get legalPrivacyS5P1 =>
      'Nach DSGVO und KVKK hast du die folgenden Rechte:';

  @override
  String get legalPrivacyS5P2 =>
      '• Auf deine Daten zugreifen und eine Kopie anfordern (Ich → Exportieren)';

  @override
  String get legalPrivacyS5P3 => '• Deine Daten berichtigen';

  @override
  String get legalPrivacyS5P4 =>
      '• Die Löschung deines Kontos und deiner Daten anfordern (Einstellungen → Konto → Mein Konto dauerhaft löschen oder über die Web-Löschanleitung). Ein lokales Ergebnis beweist keine entfernte Löschung; warte auf eine gesonderte Bestätigung. Löschbelege, Dienstfehlerprotokolle, Sicherheits- oder Prüfaufzeichnungen und der Abrechnungsverlauf der Stores können aufbewahrt werden, soweit dies betrieblich oder rechtlich erforderlich ist.';

  @override
  String get legalPrivacyS5P5 => '• Der Verarbeitung widersprechen';

  @override
  String get legalPrivacyS5P6 =>
      '• Deine Daten zu einem anderen Dienst übertragen (JSON-Export)';

  @override
  String get legalPrivacyS6Heading => '6. Datenschutz für Kinder';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS ist nur für Erwachsene. Du musst mindestens 18 Jahre alt sein, um die App zu nutzen.';

  @override
  String get legalPrivacyS7Heading => '7. Änderungen';

  @override
  String get legalPrivacyS7P1 =>
      'Bei Änderungen dieser Erklärung senden wir eine Benachrichtigung in der App. Bei wesentlichen Änderungen holen wir deine Zustimmung erneut ein.';

  @override
  String get legalTermsTitle => 'Dienstbedingungen';

  @override
  String get legalTermsUpdatedDate => '20. Oktober 2026';

  @override
  String get legalTermsContact =>
      'Für rechtliche Fragen und Beschwerden: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Dienstbeschreibung';

  @override
  String get legalTermsS1P1 =>
      'LifeOS ist ein persönliches Lebensbetriebssystem, mit dem du Gesundheits-, Finanz-, Bildungs-, Lebens- und Fahrzeugdaten in einer App erfasst. Es dient nur der Information — es ist KEINE medizinische Beratung, Finanzberatung oder Rechtsberatung.';

  @override
  String get legalTermsS2Heading => '2. Verantwortung für das Konto';

  @override
  String get legalTermsS2P1 =>
      'Du bist für die Sicherheit deines Kontos verantwortlich. Halte dein Passwort geheim. Informiere uns so schnell wie möglich, wenn dein Konto unbefugt genutzt wird.';

  @override
  String get legalTermsS3Heading => '3. Abonnements und Gebühren';

  @override
  String get legalTermsS3P1 =>
      'Die Grundfunktionen von LifeOS sind kostenlos. Verfügbare Tarifnamen, Abrechnungszeiträume, Preise und Kaufmöglichkeiten entsprechen genau den Angaben der signierten Kaufoberfläche von App Store oder Google Play zum Kaufzeitpunkt. Frühere Käufe können auch zur Wiederherstellung oder Migration anerkannt werden; dieses Dokument ist kein Angebot für einen bestimmten Tarif.';

  @override
  String get legalTermsS3P2 =>
      'Abonnements verlängern sich automatisch zum Preis, Abrechnungszeitraum und unter den Verlängerungsbedingungen, die dein Store anzeigt. Verwalte oder kündige die Verlängerung vor dem nächsten Abrechnungstermin gemäß den Bedingungen dieses Stores. Die Deinstallation von LifeOS oder die Löschung deines LifeOS-Kontos kündigt ein Store-Abonnement nicht automatisch.';

  @override
  String get legalTermsS3P3 =>
      'Nutze den Store, in dem du gekauft hast, um dein Abonnement zu verwalten oder eine Erstattung anzufordern. Apple: https://support.apple.com/118428 und https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 und https://support.google.com/googleplay/answer/2479637. Erstattungsansprüche und Kündigungsregeln unterscheiden sich je nach Land oder Region. Deine zwingenden gesetzlichen Rechte bleiben unberührt.';

  @override
  String get legalTermsS4Heading => '4. Untersagte Nutzung';

  @override
  String get legalTermsS4P1 =>
      'Die Nutzung von LifeOS für Folgendes ist untersagt:';

  @override
  String get legalTermsS4P2 => '• Rechtswidrige Tätigkeiten';

  @override
  String get legalTermsS4P3 => '• Unbefugter Zugriff auf Daten anderer Nutzer';

  @override
  String get legalTermsS4P4 => '• Reverse Engineering des Dienstes';

  @override
  String get legalTermsS4P5 =>
      '• Spam, Erstellung gefälschter Konten, automatisiertes Auslesen von Daten';

  @override
  String get legalTermsS5Heading =>
      '5. Medizinischer und finanzieller Haftungsausschluss';

  @override
  String get legalTermsS5P1 =>
      'Gesundheitsvorschläge und KI-Erkenntnisse von LifeOS dienen nur der Information. Wende dich bei medizinischen Fragen an deine Ärztin oder deinen Arzt und bei Finanzentscheidungen an eine Finanzberatung.';

  @override
  String get legalTermsS6Heading => '6. Haftungsbeschränkung';

  @override
  String get legalTermsS6P1 =>
      'LifeOS wird „wie besehen“ bereitgestellt. Ein unterbrechungsfreier oder fehlerfreier Betrieb wird nicht garantiert. Wir übernehmen keine Haftung für Datenverlust oder direkte oder indirekte Schäden — regelmäßige Datensicherungen werden empfohlen.';

  @override
  String get legalTermsS7Heading => '7. Beendigung';

  @override
  String get legalTermsS7P1 =>
      'Bei einem Verstoß gegen diese Bedingungen behalten wir uns vor, dein Konto zu sperren oder zu schließen. Du kannst dein Konto auch jederzeit selbst löschen (Einstellungen → Konto → Mein Konto dauerhaft löschen).';

  @override
  String get legalTermsS8Heading => '8. Anwendbares Recht';

  @override
  String get legalTermsS8P1 =>
      'Diese Bedingungen unterliegen dem Recht der Republik Türkiye. Für Streitigkeiten sind die Gerichte in Istanbul zuständig.';

  @override
  String get routerMissingDateParam => 'Datumsparameter fehlt';

  @override
  String get routerMissingTrackerId => 'Messungs-ID fehlt';

  @override
  String get routerMissingTaskId => 'Aufgaben-ID fehlt';

  @override
  String get routerNotFoundTitle => 'Seite nicht gefunden';

  @override
  String routerNotFoundMessage(String location) {
    return 'Das Gesuchte konnte nicht gefunden werden.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Zur Startseite';

  @override
  String get homeDomainAssets => 'Sachwerte';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sachwerte',
      one: '1 Sachwert',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fällig',
      one: '1 fällig',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Sachwerte';

  @override
  String get assetsEmpty =>
      'Noch keine Sachwerte. Füge deinen ersten hinzu — ein Fahrzeug, ein Haushaltsgerät oder etwas anderes, das du erfassen möchtest.';

  @override
  String get assetsEmptyCta => 'Sachwert hinzufügen';

  @override
  String get assetsKindVehicle => 'Fahrzeug';

  @override
  String get assetsKindAppliance => 'Haushaltsgerät';

  @override
  String get assetsKindElectronics => 'Elektronik';

  @override
  String get assetsKindOther => 'Sonstiges';

  @override
  String get assetsFuelGasoline => 'Benzin';

  @override
  String get assetsFuelDiesel => 'Diesel';

  @override
  String get assetsFuelHybrid => 'Hybrid';

  @override
  String get assetsFuelEv => 'Elektrisch (EV)';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => 'Sonstiges';

  @override
  String get assetsFieldName => 'Name';

  @override
  String get assetsFieldPurchaseDate => 'Kaufdatum (optional)';

  @override
  String get assetsFieldPurchaseCost => 'Kaufpreis (optional)';

  @override
  String get assetsFieldWarrantyUntil => 'Garantie bis (optional)';

  @override
  String get assetsFieldInsuranceRenewal =>
      'Versicherungsverlängerung (optional)';

  @override
  String get assetsFieldSerialNo => 'Seriennummer (optional)';

  @override
  String get assetsFieldMake => 'Marke';

  @override
  String get assetsFieldModel => 'Modell';

  @override
  String get assetsFieldModelYear => 'Modelljahr';

  @override
  String get assetsFieldMileage => 'Kilometerstand (km)';

  @override
  String get assetsSectionVehicleDetails => 'Fahrzeugdetails';

  @override
  String get assetsSave => 'Speichern';

  @override
  String get assetsFormAddTitle => 'Sachwert hinzufügen';

  @override
  String get assetsFormEditTitle => 'Sachwert bearbeiten';

  @override
  String get assetsValidationNameRequired => 'Name ist erforderlich';

  @override
  String get assetsEditButton => 'Bearbeiten';

  @override
  String get assetsSectionReminders => 'ERINNERUNGEN';

  @override
  String get assetsSectionRecords => 'AUFZEICHNUNGEN';

  @override
  String get assetsReminderKindOilChange => 'Ölwechsel';

  @override
  String get assetsReminderKindInspection => 'Hauptuntersuchung';

  @override
  String get assetsReminderKindTireSeasonal => 'Saisonreifen';

  @override
  String get assetsReminderKindBattery12v => '12-V-Batterie';

  @override
  String get assetsReminderKindBrakeFluid => 'Bremsflüssigkeit';

  @override
  String get assetsReminderKindService => 'Wartung';

  @override
  String get assetsReminderKindCustom => 'Erinnerung';

  @override
  String get assetsReminderWarranty => 'Garantie läuft ab';

  @override
  String get assetsReminderInsurance => 'Versicherungsverlängerung';

  @override
  String get assetsDueBadge => 'jetzt fällig';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days Tagen',
      one: 'in 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: 'Noch $km km',
      one: 'Noch 1 km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Wartungsplan einrichten';

  @override
  String get assetsApplyTemplatesSub =>
      'Ergänzt Standarderinnerungen (Ölwechsel, Reifen, Hauptuntersuchung…) anhand der Antriebsart dieses Fahrzeugs.';

  @override
  String get assetsApplyTemplatesDone =>
      'Wartungserinnerungen geplant — sie erscheinen hier, sobald ihre Termine näher rücken.';

  @override
  String get assetsRemindersEmpty => 'Noch keine Erinnerungen.';

  @override
  String get assetsRecordsEmpty => 'Noch keine Aufzeichnungen.';

  @override
  String get assetsRecordAdd => 'Eintrag hinzufügen';

  @override
  String get assetsRecordTypeService => 'Wartung';

  @override
  String get assetsRecordTypeFuel => 'Kraftstoff';

  @override
  String get assetsRecordTypeCharge => 'Laden';

  @override
  String get assetsRecordTypeInsurance => 'Versicherung';

  @override
  String get assetsRecordTypeTax => 'Steuer';

  @override
  String get assetsRecordTypeRepair => 'Reparatur';

  @override
  String get assetsRecordTypeInspection => 'Hauptuntersuchung';

  @override
  String get assetsRecordTypeOther => 'Sonstiges';

  @override
  String get assetsRecordFieldAmount => 'Betrag (optional)';

  @override
  String get assetsRecordFieldDate => 'Datum';

  @override
  String get assetsRecordFieldOdometer => 'Kilometerstand (km, optional)';

  @override
  String get assetsRecordFieldEnergy => 'Energie (kWh, optional)';

  @override
  String get assetsRecordFieldNote => 'Notiz (optional)';

  @override
  String get assetsDeleteConfirmTitle => 'Sachwert löschen?';

  @override
  String get assetsDeleteConfirmBody =>
      'Dabei werden auch die zugehörigen Aufzeichnungen und Erinnerungen gelöscht. Dies lässt sich nicht rückgängig machen.';

  @override
  String get assetsDeleteConfirmConfirm => 'Löschen';

  @override
  String get assetsDeleteConfirmCancel => 'Abbrechen';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Eintrag löschen?';

  @override
  String get assetsRecordDeleteConfirmBody =>
      'Dies lässt sich nicht rückgängig machen.';

  @override
  String get assetsMileageUpdate => 'Kilometerstand aktualisieren';

  @override
  String get assetsMileageUpdateField => 'Aktueller Kilometerstand (km)';

  @override
  String get assetsRecordFinanceToggle =>
      'Auch als Ausgabe unter Finanzen erfassen';

  @override
  String get assetsRecordFinanceSnack =>
      'Eintrag hinzugefügt · Unter Finanzen erfasst';

  @override
  String get assetsRecordBridgedTag => 'Unter Finanzen';

  @override
  String get assetsDueNotifTitle =>
      'Für einen deiner Sachwerte steht ein Termin an';

  @override
  String get assetsDueNotifBody =>
      'Prüfe seine Erinnerungen — ohne dich wird nichts erfasst.';

  @override
  String get importTitle => 'Daten importieren';

  @override
  String get importIntro =>
      'Deine Daten gehören dir. Wähle eine Datei, die du aus einer anderen App exportiert hast — du siehst und bestätigst jede Zeile, bevor etwas in LifeOS übernommen wird.';

  @override
  String get importSupportedFormats =>
      'Unterstützte Formate: Fuelio · Drivvo · Daylio · Loop Habit Tracker · Allgemeine CSV';

  @override
  String get importPickFile => 'Datei wählen';

  @override
  String get importDrivvoUnsupported =>
      'Die Variante dieser Drivvo-Datei konnte nicht erkannt werden — teile sie mit uns, damit wir sie unterstützen können.';

  @override
  String get importGenericPreviewTitle => 'Erste 5 Zeilen';

  @override
  String get importHasHeader => 'Erste Zeile enthält Überschriften';

  @override
  String get importColumnDate => 'Datum *';

  @override
  String get importColumnAmount => 'Betrag *';

  @override
  String get importColumnType => 'Typ';

  @override
  String get importColumnCategory => 'Kategorie';

  @override
  String get importColumnNote => 'Notiz';

  @override
  String get importColumnNone => 'Keine';

  @override
  String importColumnGeneric(int index) {
    return 'Spalte $index';
  }

  @override
  String get importPreviewButton => 'Vorschau';

  @override
  String importPreviewCounts(int read, int errors) {
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read Zeilen',
      one: '$read Zeile',
    );
    String _temp1 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors',
      one: '$errors',
    );
    return '$_temp0 gelesen · $_temp1 Fehler';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Zeile $line: $reason';
  }

  @override
  String get importReasonBadDate => 'Datum konnte nicht gelesen werden';

  @override
  String get importReasonBadNumber => 'Zahl konnte nicht gelesen werden';

  @override
  String get importReasonMissingField => 'Ein Pflichtfeld fehlt';

  @override
  String get importReasonUnknownMood => 'Unbekannte Stimmungsbezeichnung';

  @override
  String get importReasonEmptyRow => 'Leere Zeile';

  @override
  String get importReasonTooFewColumns => 'Nicht genug Spalten';

  @override
  String get importWarnMultiVehicle =>
      'Diese Datei enthält mehrere Fahrzeuge — es wurden nur die Aufzeichnungen des ersten Fahrzeugs gelesen.';

  @override
  String importFormatDetected(String format) {
    return 'Format: $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => 'Allgemeine CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Zielfahrzeug';

  @override
  String get importTargetVehicleMissing =>
      'Füge zuerst unter Sachwerte ein Fahrzeug hinzu — Kraftstoff- und Kostenzeilen benötigen ein Ziel.';

  @override
  String get importTargetVehicleMissingCta => 'Zu Sachwerte';

  @override
  String get importTargetHabitsTitle => 'Gewohnheiten zuordnen';

  @override
  String get importSkipHabit => 'Überspringen';

  @override
  String get importIncludeDuplicates => 'Auch Duplikate hinzufügen';

  @override
  String get importIncludeDuplicatesWarn =>
      'Doppelte Zeilen werden ebenfalls geschrieben — Tagessummen können dadurch zu hoch ausfallen.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply zu schreiben · $duplicate doppelt · $noTarget ohne Ziel';
  }

  @override
  String get importDecisionApply => 'Anwenden';

  @override
  String get importDecisionDuplicate => 'Duplikat';

  @override
  String get importDecisionNoTarget => 'Kein Ziel';

  @override
  String get importApplyCta => 'Importieren';

  @override
  String get importResultTitle => 'Import abgeschlossen';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: '$written',
      one: '$written',
    );
    String _temp1 = intl.Intl.pluralLogic(
      duplicates,
      locale: localeName,
      other: '$duplicates Duplikate',
      one: '$duplicates Duplikat',
    );
    String _temp2 = intl.Intl.pluralLogic(
      noTarget,
      locale: localeName,
      other: '$noTarget Zeilen',
      one: '$noTarget Zeile',
    );
    return '$_temp0 geschrieben · $_temp1 übersprungen · $_temp2 ohne Ziel übersprungen';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts geschrieben';
  }

  @override
  String get importKindFinanceExpense => 'Ausgaben';

  @override
  String get importKindFinanceIncome => 'Einnahmeeinträge';

  @override
  String get importKindMood => 'Stimmungseinträge';

  @override
  String get importKindFuelRecord => 'Tankaufzeichnungen';

  @override
  String get importKindCostRecord => 'Ausgabeneinträge';

  @override
  String get importKindHabitCheck => 'Gewohnheitsabschlüsse';

  @override
  String get importDoneCta => 'Erledigt';

  @override
  String get importRestartCta => 'Weitere Datei importieren';

  @override
  String get settingsRowImportTitle => 'Daten importieren';

  @override
  String get settingsRowImportSub =>
      'Daten aus Fuelio, Daylio, Loop oder einer CSV-Datei übernehmen';

  @override
  String get yourDataNoLockIn =>
      'Deine Daten gehören dir: Exportiere sie jederzeit oder übernimm sie aus einer anderen App.';

  @override
  String get exportNoLockInIntro =>
      'Keine Bindung an die App: Alles, was du hier exportierst, kannst du behalten.';

  @override
  String get importMoodMapTitle => 'Deine Stimmungsbezeichnungen zuordnen';

  @override
  String get importMoodMapSub =>
      'Diese Datei verwendet eigene Stimmungsbezeichnungen, die wir nicht automatisch erkennen. Ordne jede einer Stufe zu oder überspringe sie.';

  @override
  String get importMoodMapSkip => 'Überspringen';

  @override
  String get importMoodLevel1 => '1 Furchtbar';

  @override
  String get importMoodLevel2 => '2 Schlecht';

  @override
  String get importMoodLevel3 => '3 Geht so';

  @override
  String get importMoodLevel4 => '4 Gut';

  @override
  String get importMoodLevel5 => '5 Großartig';

  @override
  String get importMoodMapContinue => 'Weiter';

  @override
  String get importDecimalSep => 'Dezimaltrennzeichen';

  @override
  String get importDecimalSepAuto => 'Automatisch';

  @override
  String get importDecimalSepDot => 'Punkt (1234.56)';

  @override
  String get importDecimalSepComma => 'Komma (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Mehrdeutige Zahl — wähle ein Dezimaltrennzeichen';

  @override
  String get importWarnMultiMood =>
      'Einige Tage enthielten mehrere Stimmungseinträge — nur der letzte Eintrag in der Datei wurde behalten.';

  @override
  String get coursesTitle => 'Kurse';

  @override
  String get coursesEmpty =>
      'Noch keine Kurse. Füge deinen ersten hinzu — Schule, einen Onlinekurs oder ein Buch, das du durcharbeitest.';

  @override
  String get coursesEmptyCta => 'Kurs hinzufügen';

  @override
  String get booksAddCta => 'Buch hinzufügen';

  @override
  String get booksEditTitle => 'Buch bearbeiten';

  @override
  String get courseFormAddTitle => 'Kurs hinzufügen';

  @override
  String get courseFormEditTitle => 'Kurs bearbeiten';

  @override
  String get courseFormFieldName => 'Name';

  @override
  String get courseFormFieldPlatform => 'Plattform (optional)';

  @override
  String get courseFormFieldStartDate => 'Startdatum';

  @override
  String get courseFormFieldEndDate => 'Enddatum (optional)';

  @override
  String get courseFormFieldProgress => 'Fortschritt (%)';

  @override
  String get courseFormFieldCertificateUrl => 'Zertifikat-URL (optional)';

  @override
  String get courseFormSave => 'Speichern';

  @override
  String get courseFormValidationNameRequired => 'Name ist erforderlich';

  @override
  String get courseFormValidationCertificateUrl =>
      'Gib einen gültigen Link ein (beginnend mit http:// oder https://)';

  @override
  String get courseFormValidationEndDate =>
      'Das Enddatum darf nicht vor dem Startdatum liegen';

  @override
  String get courseTypeSchool => 'Schule';

  @override
  String get courseTypeOnline => 'Online';

  @override
  String get courseTypeSelfStudy => 'Selbststudium';

  @override
  String get courseTypeBook => 'Buch';

  @override
  String coursesProgressPct(int pct) {
    return '$pct %';
  }

  @override
  String get coursesCertificateOpen => 'Zertifikat öffnen';

  @override
  String get coursesDeleteConfirmTitle => 'Kurs löschen?';

  @override
  String get coursesDeleteAlso =>
      'Dabei werden auch die Lerneinträge und das Wochenziel gelöscht.';

  @override
  String get coursesDeleteConfirmBody =>
      'Dies lässt sich nicht rückgängig machen.';

  @override
  String get coursesDeleteConfirmConfirm => 'Löschen';

  @override
  String get coursesDeleteConfirmCancel => 'Abbrechen';

  @override
  String get daySummaryPrefix => 'Heute:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Unterrichtseinheiten',
      one: '1 Unterrichtseinheit',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen',
      one: '1 Routine',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Trainings',
      one: '1 Training',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle =>
      'Dein Abonnement konnte nicht bestätigt werden';

  @override
  String get entitlementRepairBody =>
      'Dieses Abonnement konnte für dein Konto nicht verifiziert werden. Melde dich bei dem LifeOS-Konto an, mit dem du gekauft hast, und versuche es erneut. Wenn das Problem weiterhin besteht, kontaktiere den Support.';

  @override
  String get entitlementRepairAction => 'Verifizierung erneut versuchen';

  @override
  String get entitlementRepairBusy => 'Wird verifiziert…';

  @override
  String get providerKeysTitle => 'Anbieterschlüssel';

  @override
  String get providerKeysSubtitle =>
      'Auf dem Gerät sicher gespeicherten Anbieterzugriff verwalten';

  @override
  String get providerStateNotConfigured => 'Nicht konfiguriert';

  @override
  String get providerStateStoredUnverified => 'Ungeprüft gespeichert';

  @override
  String get providerStateActiveVerified => 'Aktiv und verifiziert';

  @override
  String get providerStateAccessDisabled => 'Zugriff deaktiviert';

  @override
  String get providerStateStorageUnavailable => 'Speicher nicht verfügbar';

  @override
  String get providerKeyFieldLabel => 'Anbieterschlüssel';

  @override
  String get providerSaveUnverified => 'Ungeprüft speichern';

  @override
  String get providerVerify => 'Verifizieren';

  @override
  String get providerRemoveKey => 'Schlüssel entfernen';

  @override
  String get providerKeyRemoved => 'Schlüssel entfernt';

  @override
  String get providerKeyRemovalIncomplete =>
      'Anbieterzugriff deaktiviert; sicheres Entfernen unvollständig';

  @override
  String get v6AppearanceTitle => 'Erscheinungsbild';

  @override
  String get v6ReduceGlass => 'Glaseffekt reduzieren';

  @override
  String get v6ReduceGlassHelp =>
      'Undurchsichtige Flächen für bessere Lesbarkeit verwenden.';

  @override
  String get v6ReduceMotion => 'Bewegung reduzieren';

  @override
  String get v6AppearanceSaveFailed =>
      'Die Einstellung konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get v6DailyFlow => 'Tagesablauf';

  @override
  String get v6Mood => 'Stimmung';

  @override
  String v6OpenArea(String area) {
    return 'Werkzeuge für $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'Eintrag in $area hinzufügen';
  }

  @override
  String get v6RecordsUnavailable =>
      'Aufzeichnungen konnten nicht geladen werden';

  @override
  String get v6TodayRecords => 'Heutige Aufzeichnungen';

  @override
  String get v6Pending => 'Fällige Erinnerungen';

  @override
  String get v6JournalFocus => 'Notiz hinzufügen';

  @override
  String get v6Tasks => 'Aufgaben';

  @override
  String get v6Inventory => 'Inventar';

  @override
  String get v6Study => 'Lernen';

  @override
  String get v6NoRecords => 'Noch keine Aufzeichnungen';

  @override
  String get nightBootPreparing => 'Dein Arbeitsbereich wird vorbereitet…';

  @override
  String get nightBootMigrating => 'Lokale Daten werden aktualisiert…';

  @override
  String get nightBootMigrationHint => 'Dies kann einige Sekunden dauern.';

  @override
  String get nightBootSecurity => 'Sicherer Speicher wird vorbereitet…';

  @override
  String get nightBootKeepOpen => 'Bitte lass LifeOS geöffnet.';

  @override
  String get todayCaptureUncertain =>
      'Einige Einträge könnten gespeichert worden sein. Prüfe deine Aufzeichnungen, bevor du eine korrigierte Erfassung eingibst. Dieser Entwurf wird nicht erneut gesendet.';

  @override
  String get todayCaptureBeforeWriteError =>
      'Die Bestätigung konnte nicht geöffnet werden. Nichts wurde gespeichert; dein Entwurf ist für einen erneuten Versuch bereit.';

  @override
  String get brainZReportPreviewTitle => 'Vor dem Speichern prüfen';

  @override
  String get brainZReportPreviewBody =>
      'Nichts wurde gespeichert. Prüfe die Mengen und wähle die neuen Messwerte zum Speichern aus. Vorhandene Messwerte und Heute-Einträge bleiben unverändert.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Für diesen Tag ist bereits ein Messwert erfasst. Er bleibt erhalten und wird nicht erneut hinzugefügt.';

  @override
  String get brainZReportRejected =>
      'Einige Messwerte haben nicht unterstützte Einheiten oder widersprüchliche Daten und wurden ausgelassen. Prüfe sie im ursprünglichen Eintrag.';

  @override
  String get brainZReportConfirmSelected => 'Ausgewählte Messwerte speichern';

  @override
  String get brainZReportDiscardPreview => 'Vorschau verwerfen';

  @override
  String get brainZReportUndoSaved => 'Diese Speicherung rückgängig machen';

  @override
  String get brainZReportUndoScope =>
      'Du kannst diese Speicherung rückgängig machen, solange diese Ansicht geöffnet bleibt und die Aufzeichnungen nicht verändert wurden.';

  @override
  String get brainZReportReviewFailed =>
      'Speichern oder Rückgängigmachen konnte nicht abgeschlossen werden. Vorhandene Daten blieben erhalten. Prüfe erneut; wenn Aufzeichnungen geändert wurden, sieh sie im ursprünglichen Eintrag nach.';

  @override
  String get brainZReportSaveUndone =>
      'Diese Speicherung wurde rückgängig gemacht. Deine früheren Aufzeichnungen sind unverändert.';

  @override
  String get aiGatewayTitle => 'ONLINE-KI';

  @override
  String get aiGatewayDescription =>
      'Online-KI benötigt für jeden Text eine gesonderte Freigabe. Nur der Text, den du freigibst, wird an den KI-Anbieter gesendet; ohne KI-Nutzung wird nichts geteilt. Der Server steuert tägliche Limits und Verfügbarkeit. Manuelles Erfassen funktioniert ohne KI.';

  @override
  String get aiGatewayStatusAvailable => 'Online-KI ist verfügbar.';

  @override
  String get aiGatewayStatusUnavailable =>
      'Online-KI ist derzeit nicht verfügbar.';

  @override
  String get aiGatewayUnavailable =>
      'KI ist nicht verfügbar oder deine Sitzung erfordert Aufmerksamkeit. Dein Text bleibt erhalten. Du kannst manuell erfassen.';

  @override
  String get aiGatewayPaused =>
      'KI ist bei uns für eine Weile pausiert. Dein Text wurde behalten und nichts wurde angerechnet. Du kannst die manuelle Eingabe nutzen.';

  @override
  String get aiGatewayLimit =>
      'Das KI-Nutzungslimit wurde erreicht. Dein Text bleibt erhalten. Manuelle Eingabe ist weiterhin möglich.';

  @override
  String get aiShareTitle => 'Diesen Text mit KI teilen?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'LifeOS sendet diesen Text über seinen Server an $provider, Modell $model, um daraus Einträge zu erstellen, die du prüfen kannst, oder um deine Frage zu beantworten. Der Text kann Gesundheitsdaten oder andere sensible persönliche Informationen enthalten, die du geschrieben hast, und wird in die Vereinigten Staaten übermittelt und dort verarbeitet. Andere Aufzeichnungen, Audio oder Fotos werden nicht ergänzt. LifeOS speichert den Text und die KI-Antwort nicht auf seinem Server; Anthropic speichert sie gemäß seinen kommerziellen Bedingungen. Gemäß den kommerziellen Bedingungen von Anthropic werden sie nicht zum Trainieren von Modellen verwendet. Nach dem Senden kann der Text nicht zurückgeholt werden. Tageslimit: $limit KI-Anfragen. Prüfe den Text unten.';
  }

  @override
  String get aiShareSend => 'Ich willige ein, senden';

  @override
  String get aiShareConsentLabel =>
      'Ich willige ausdrücklich ein, dass dieser Text, einschließlich etwaiger Gesundheitsdaten, für diese Anfrage von Anthropic in den USA verarbeitet wird.';

  @override
  String get aiSharePrivacyLink => 'Datenschutzerklärung';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (USA)';

  @override
  String get aiAnswerQuestionOnly =>
      'Nur auf Basis deiner Frage. Dein gespeicherter Verlauf wurde nicht geteilt.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Die Beträge in dieser Antwort stammen nicht aus deinen Aufzeichnungen und können falsch sein. Nutze „Meine Einträge fragen“ für deine eigenen Daten.';

  @override
  String get aiGatewayReviewRequired =>
      'Das Ergebnis der vorherigen KI-Anfrage ist unbekannt. Dein Text bleibt erhalten. In etwa zehn Minuten kannst du eine neue KI-Anfrage senden. Du kannst weiterhin manuell Einträge hinzufügen.';

  @override
  String get aiGatewayNotRetryable =>
      'Das vorherige Ergebnis für diesen Text ist unbekannt, daher kann er noch nicht erneut gesendet werden. Dein Text bleibt erhalten. Versuche es in etwa zehn Minuten noch einmal oder erfasse den Eintrag manuell.';

  @override
  String get aiGatewayModelRefused =>
      'Die KI hat diese Anfrage nicht beantwortet. Dein Text bleibt erhalten.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'Die Antwort der KI war nicht verwendbar. Dein Text bleibt erhalten; du kannst es später erneut versuchen.';

  @override
  String get supportSummaryTitle => 'Support-Zusammenfassung';

  @override
  String get supportSummaryDescription =>
      'Prüfe die Zusammenfassung vor dem Kopieren. Sie enthält App- und Build-Version, Betriebssystem, Zeitpunkt der Erstellung in UTC, Version des Datenschemas und gespeicherte Synchronisierungsstatuscodes. Fehlende Werte bleiben unbekannt. Protokolle und persönliche Inhalte werden nicht aufgenommen. Nichts wird automatisch gesendet.';

  @override
  String get supportSummaryGenerate => 'Zusammenfassung erstellen';

  @override
  String get supportSummaryRefresh => 'Zusammenfassung aktualisieren';

  @override
  String get supportSummaryCopy => 'Zusammenfassung kopieren';

  @override
  String get supportSummaryCopied => 'Zusammenfassung kopiert';

  @override
  String get supportSummaryCopyFailed =>
      'Die Zusammenfassung konnte nicht kopiert werden. Versuche es erneut.';

  @override
  String get supportSummaryGenerateFailed =>
      'Die Zusammenfassung konnte nicht erstellt werden. Versuche es erneut.';

  @override
  String get legalPrivacyS4P2 =>
      'Das Sprachtagebuch und Z-Report können die Spracherkennung des Betriebssystems nutzen. Je nach Gerät, Betriebssystem und Einstellungen kann der Anbieter des Spracherkennungsdienstes Audio über ein Netzwerk verarbeiten. Verfügbarkeit und Verarbeitung ausschließlich auf deinem Gerät sind nicht garantiert. Du kannst stattdessen Text eingeben.';

  @override
  String get healthPss10CollectionPaused =>
      'Neue PSS-10-Fragebögen sind vorübergehend nicht verfügbar, während die Nutzungsrechte und Sprachfassungen geprüft werden. Vorhandene Einträge bleiben unverändert. Die übrigen Funktionen zur Erfassung von Stress bleiben verfügbar.';

  @override
  String get financeManualPendingNotice =>
      'Ein früherer Eintrag ist möglicherweise unvollständig. Setze ihn fort oder wähle „Finanzen · Neue Buchung“, um einen separaten Eintrag zu beginnen.';

  @override
  String get financeManualResumeButton => 'Eintrag fortsetzen';

  @override
  String get settingsReauthTitle => 'Melde dich zu deiner Sicherheit erneut an';

  @override
  String get settingsReauthBody =>
      'Um dein Konto zu löschen, muss deine letzte Anmeldung innerhalb der letzten 10 Minuten erfolgt sein. Melde dich mit diesem Konto erneut an. Dein Konto wurde nicht gelöscht.';

  @override
  String get settingsReauthButton => 'Erneut anmelden';

  @override
  String get settingsReauthButtonSemantics =>
      'Erneut anmelden, um das Löschen deines Kontos fortzusetzen';

  @override
  String get settingsReauthCancelled =>
      'Die Anmeldung wurde nicht abgeschlossen. Dein Konto wurde nicht gelöscht.';

  @override
  String get settingsReauthOtherAccount =>
      'Du hast dich mit einem anderen Konto angemeldet, daher wurde das Löschen nicht fortgesetzt. Es wurde kein Konto gelöscht.';

  @override
  String get settingsReauthStillRequired =>
      'Deine Anmeldung konnte nicht als aktuell bestätigt werden. Dein Konto wurde nicht gelöscht. Bitte versuche es erneut.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'Eine sichere, auf dieses Konto beschränkte Löschung kann derzeit nicht bestätigt werden. Das Konto und die lokalen Einträge wurden nicht gelöscht.';

  @override
  String get todayStressComputationHeader =>
      'STRESSINDEX — SO WIRD ER BERECHNET\n\nWert = Σ (Gewicht × normalisierter Wert) × 100';

  @override
  String todayStressComputationFactor(
    String name,
    String suffix,
    String raw,
    String formula,
    String normalized,
    String weight,
    String contribution,
  ) {
    return '▸ $name$suffix\n   Rohwert: $raw\n   $formula\n   Normalisiert: $normalized\n   Gewicht: $weight\n   Beitrag: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Summe = $total\nWert = $score/100 ($level)\n\nQuellen\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Gesundheit: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value g Protein';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value ml Wasser';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value Std. Schlaf';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value Min. Ausdauer';
  }

  @override
  String get aiSummaryWorkoutDone => 'Training ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Investition';

  @override
  String get aiSummaryTxWithdraw => 'Abhebung';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Lernen: $minutes Min.';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Ausrichtung: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ Nicht verstanden: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'Ø: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Alter';

  @override
  String get healthCardioFactorSystolic => 'Systolischer Blutdruck';

  @override
  String get healthCardioFactorTotalCholesterol => 'Gesamtcholesterin';

  @override
  String get healthCardioFactorMaleSex => 'Männliches Geschlecht';

  @override
  String get healthCardioFactorSmoking => 'Aktuelles Rauchen';

  @override
  String get receiptScanAction => 'Beleg scannen';

  @override
  String get receiptScanRationaleTitle => 'Beleg scannen';

  @override
  String get receiptScanRationaleBody =>
      'Die Kamera öffnet sich nur für diesen Scan. Der Beleg wird auf deinem Gerät gelesen; das Bild wird weder gespeichert noch irgendwohin gesendet. Gefundener Betrag, Datum und Händler werden dir zur Bestätigung angezeigt.';

  @override
  String get receiptScanContinue => 'Weiter';

  @override
  String get receiptScanCancel => 'Abbrechen';

  @override
  String get receiptScanUnavailable =>
      'Belegscan ist gerade nicht verfügbar. Du kannst den Betrag stattdessen eintippen.';

  @override
  String get receiptScanNoTotal =>
      'Auf diesem Beleg wurde keine Summe gefunden. Versuch es noch einmal mit dem ganzen Beleg im Bild oder tippe den Betrag ein.';

  @override
  String get receiptScanFallbackLabel => 'Beleg';

  @override
  String receiptScanSheetDated(String date) {
    return 'Belegdatum: $date. Das Bild wurde auf deinem Gerät gelesen und nicht behalten.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'Kein eindeutiges Datum auf dem Beleg, daher wird der Eintrag am $date gespeichert. Das Bild wurde auf deinem Gerät gelesen und nicht behalten.';
  }

  @override
  String get mcpSettingsTitle => 'Mit deinem KI-Client verbinden';

  @override
  String get mcpSettingsSub => 'Nur-Lese-Zugriff für deine eigene KI-App';

  @override
  String get mcpIntro =>
      'Gib deiner eigenen KI-App (Claude, ChatGPT u. a.) Nur-Lese-Zugriff auf eine Zusammenfassung der gewählten Kategorien.';

  @override
  String get mcpConsent =>
      'Mit dieser Verbindung liegt eine Zusammenfassung der gewählten Kategorien verschlüsselt auf dem Server. Wenn dein KI-Client fragt, öffnet der Server sie nur in diesem Moment und speichert sie nicht. Wer den Token hat, kann die Zusammenfassung lesen; teile ihn nicht.';

  @override
  String get mcpLabelField => 'Name der Verbindung';

  @override
  String get mcpCategoriesLabel => 'Kategorien';

  @override
  String get mcpCategoryOffHint => 'Im Mentor-Gedächtnis ausgeschaltet';

  @override
  String get mcpDurationLabel => 'Dauer';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0';
  }

  @override
  String get mcpCreate => 'Verbindung erstellen';

  @override
  String get mcpNoCategory => 'Wähle mindestens eine Kategorie.';

  @override
  String get mcpTokenOnceTitle => 'Kopiere jetzt deinen Token';

  @override
  String get mcpTokenOnceBody =>
      'Dieser Token wird nicht noch einmal angezeigt. Wer ihn hat, kann die Zusammenfassung lesen; teile ihn nicht.';

  @override
  String get mcpCopy => 'Kopieren';

  @override
  String get mcpCopied => 'Kopiert';

  @override
  String get mcpDone => 'Fertig';

  @override
  String get mcpConnections => 'Deine Verbindungen';

  @override
  String mcpExpires(String date) {
    return 'Endet $date';
  }

  @override
  String get mcpRevoked => 'Widerrufen';

  @override
  String get mcpRevokeWaiting =>
      'Auf diesem Telefon beendet. Der Server erfährt es, sobald er erreichbar ist.';

  @override
  String get mcpRevoke => 'Widerrufen';

  @override
  String get mcpAccessLog => 'Zugriffsprotokoll';

  @override
  String get mcpAccessLogEmpty => 'Noch kein Zugriff.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$tool · $category · $_temp0';
  }

  @override
  String get mcpUnavailable => 'Der Verbindungsserver ist noch nicht bereit.';

  @override
  String get mcpApproveTitle => 'Zugriffsanfrage';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client möchte eine Zusammenfassung deiner Einträge lesen. Die Antwort geht an $host.';
  }

  @override
  String get mcpPeriodLabel => 'Daten der letzten';

  @override
  String get mcpApproveSample => 'Beispiel dessen, was es erhält';

  @override
  String get mcpApproveSampleEmpty =>
      'In diesen Bereichen gibt es für diesen Zeitraum nichts.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'Was Tag für Tag geteilt wird: $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'Dazu die Muster, die in diesem Zeitraum zwischen ihnen gefunden wurden.';

  @override
  String get mcpApproveSampleFailed =>
      'Die Zusammenfassung konnte nicht erstellt werden, daher kann jetzt nichts geteilt werden.';

  @override
  String mcpApproveEnds(String client) {
    return 'Der Zugriff endet 15 Minuten, nachdem $client ihn abgeholt hat, und sofort, wenn du ihn widerrufst.';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client hat den Bereich Gesundheit angefragt. Gesundheitsdaten werden nicht mit fremden Apps geteilt.';
  }

  @override
  String get mcpApproveHealthNote =>
      'Daten aus Apple Health oder Health Connect werden nie geteilt.';

  @override
  String get mcpApproveIrreversible =>
      'Was die App bereits gelesen hat, lässt sich nicht zurücknehmen.';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client sitzt in diesem Land: $country. Was du erlaubst, verlässt die App und geht dorthin.';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return 'Für das, was $client erhält, gelten die eigenen Bedingungen dieses Dienstes, nicht die von LifeOS.';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return 'Laut seinen Bedingungen trainiert $client keine KI-Modelle mit diesen Daten.';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return 'Laut seinen Bedingungen darf $client KI-Modelle mit diesen Daten trainieren.';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return 'Laut seinen Bedingungen entscheidest du in den Einstellungen von $client, ob KI-Modelle mit diesen Daten trainiert werden dürfen.';
  }

  @override
  String get mcpApproveTermsLink => 'Bedingungen lesen';

  @override
  String get mcpApproveAllow => 'Erlauben';

  @override
  String get mcpApproveDeny => 'Ablehnen';

  @override
  String mcpApproveDone(String client) {
    return 'Zugriff erteilt. Du kannst zu $client zurückkehren.';
  }

  @override
  String get mcpApproveRefused =>
      'Diese Anfrage kann nicht beantwortet werden: Die sendende App ist unbekannt oder der Link ist unvollständig.';

  @override
  String get mcpApproveConsent =>
      'Erlaube zuerst in deinen Datenschutzeinstellungen den Zugriff für externe Apps.';

  @override
  String get mcpServerAddress => 'Adresse für deine KI-App';

  @override
  String get mcpServerAddressHint =>
      'Füge diese Adresse in deiner KI-App hinzu. Sie bittet dann jedes Mal hier um deine Zustimmung.';

  @override
  String get aiReportEmailAction => 'Per E-Mail an den Support senden';

  @override
  String get aiReportIncludeAnswer => 'Antworttext anhängen';

  @override
  String get aiReportEmailSubject => 'Meldung einer LifeOS-KI-Antwort';

  @override
  String aiReportNoMail(String email) {
    return 'Keine Mail-App gefunden. Schreib an $email.';
  }

  @override
  String get crisisTitle => 'Du bist nicht allein';

  @override
  String get crisisBody =>
      'Danke, dass du das geschrieben hast. LifeOS kann in einem Notfall nicht helfen, und dieser Text wurde nicht an die KI gesendet. Wenn du in unmittelbarer Gefahr bist, ruf deine lokale Notrufnummer an. Unten findest du eine kostenlose, vertrauliche Hilfehotline in deinem Land.';

  @override
  String get crisisFindHelpline => 'Hilfehotline finden';

  @override
  String get crisisClose => 'Schließen';

  @override
  String get settingsRowCoachingTitle => 'Coaching';

  @override
  String get settingsRowCoachingSub => 'Wähle den Coaching-Ton';

  @override
  String get settingsRowMemoryTitle => 'Gedächtnis';

  @override
  String get settingsRowMemorySub =>
      'Was LifeOS aus deinen bestätigten Einträgen behält';

  @override
  String get settingsMemoryHeroNoAi => 'Was LifeOS behält.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'In deinen Einträgen gibt es noch keinen beständigen Zusammenhang zwischen $a und $b.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Temporärer Chat: Der LifeOS-Server speichert weder diesen Text noch einen Fingerabdruck davon. Für dein tägliches KI-Limit speichert er von dieser Anfrage nur Konto, ID, Anmeldesitzung, Zeit, Art, Tarif, Preisliste, Länge in Tokens, Kosten und ob sie abgeschlossen wurde.';

  @override
  String dataGoesTo(String places) {
    return 'Wohin es geht: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'dieses Telefon';

  @override
  String get dataPlaceLifeosServer => 'der LifeOS-Server (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, der Anbieter der Online-KI';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'über den LifeOS-Server an die Online-KI, nur in einem Text, den du jedes Mal freigibst';

  @override
  String get dataPlaceCrashService => 'Sentry, der Absturzbericht-Dienst';

  @override
  String get dataPlaceExternalTool =>
      'das externe KI-Werkzeug, das du verbindest';

  @override
  String get aiMadeTag => 'Von KI erstellt';

  @override
  String get dataPlaceSpeechService =>
      'der Spracherkennungsdienst des Telefons, der deine Stimme online verarbeiten kann';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'der Anbieter der Online-KI, vor jedem Senden genannt';

  @override
  String get mcpConsentNeeded =>
      'Der externe KI-Zugriff ist aus, daher wurde nichts gesendet. Schalte ihn zuerst unter Berechtigungen ein.';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die letzten $count Nachrichten dieses Chats (deine Fragen und die KI-Antworten) werden',
      one:
          'Die letzte Nachricht dieses Chats (deine Frage oder die KI-Antwort) wird',
    );
    return '$_temp0 als Kontext mitgesendet. LifeOS speichert sie nicht auf seinem Server.';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Nur auf Basis dieses Chats. Deine gespeicherten Einträge wurden nicht geteilt.';

  @override
  String get brainChatNew => 'Neuer Chat';

  @override
  String get brainChatDeviceOnly =>
      'Dieser Chat bleibt nur im Speicher dieses Geräts. Er wird weder gespeichert noch synchronisiert.';

  @override
  String get xferFeatureName => 'Ich wechsle das Telefon';

  @override
  String get xferNewPhoneEntry =>
      'Ich habe eine Sicherung von meinem alten Telefon';

  @override
  String get xferSettingsSub =>
      'Übertrage deine Daten mit einer verschlüsselten Datei auf ein neues Telefon';

  @override
  String get xferExportIntro =>
      'Dabei wird eine verschlüsselte Datei mit deinen Daten und ein Code erstellt. Übertrage die Datei auf dein neues Telefon und gib dort den Code ein. Nichts verlässt dieses Telefon, solange du die Datei nicht teilst.';

  @override
  String get xferExportCreate => 'Übertragungsdatei erstellen';

  @override
  String get xferExportWorking => 'Deine Datei wird vorbereitet…';

  @override
  String get xferExportCodeTitle => 'Dein Übertragungscode';

  @override
  String get xferExportCodeNote =>
      'Notiere dir diesen Code oder bewahre ihn an einem sicheren Ort auf. Ohne ihn lässt sich die Datei nicht öffnen, und die App speichert ihn nicht. Sende den Code nicht zusammen mit der Datei.';

  @override
  String get xferExportShare => 'Datei teilen';

  @override
  String xferExportErrKeys(String contact) {
    return 'Der Sicherheitsschlüssel auf diesem Telefon konnte nicht gelesen werden, daher wurde nichts gepackt. Es wurde nichts verändert. Versuche es erneut; wenn das Problem bestehen bleibt, wende dich an $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'Deine Daten konnten zum Packen nicht geöffnet werden. Es wurde nichts verändert. Versuche es erneut; wenn das Problem bestehen bleibt, wende dich an $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'Eine konsistente Kopie deiner Daten konnte gerade nicht erstellt werden. Es wurde nichts verändert. Schließe andere Apps und versuche es erneut.';

  @override
  String get xferExportErrVerify =>
      'Die Kopie konnte nicht überprüft werden, daher wurde keine Datei erstellt. Es wurde nichts verändert. Versuche es erneut.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Auf diesem Telefon befindet sich eine Datendatei, die diese Version nicht sicher packen kann, daher wurde die Übertragungsdatei nicht erstellt: Eine Datei mit fehlenden Daten wäre schlimmer als keine. Deine Daten auf diesem Telefon sind unangetastet. Bitte wende dich an $contact, dann helfen wir dir beim Übertragen.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'Die Übertragungsdatei konnte nicht erstellt werden. Es wurde nichts verändert. Versuche es erneut; wenn das Problem bestehen bleibt, wende dich an $contact.';
  }

  @override
  String get xferContactSupport => 'Support kontaktieren';

  @override
  String get xferRestoreIntro =>
      'Wähle die Übertragungsdatei, die du auf deinem alten Telefon erstellt hast, und gib den zugehörigen Code ein. Das funktioniert nur auf einem Telefon, auf dem noch keine LifeOS-Daten vorhanden sind.';

  @override
  String get xferRestorePickFile => 'Übertragungsdatei auswählen';

  @override
  String xferRestoreFileChosen(String name) {
    return 'Datei: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Übertragungscode';

  @override
  String get xferRestoreStart => 'Meine Daten auf dieses Telefon übertragen';

  @override
  String get xferRestoreWorking =>
      'Datei wird geprüft und deine Daten werden übertragen…';

  @override
  String get xferRestoreErrCodeFormat =>
      'Das sieht nicht wie ein Übertragungscode aus. Prüfe ihn und versuche es erneut.';

  @override
  String get xferRestoreErrWrong =>
      'Der Code ist falsch oder die Datei ist beschädigt. Auf diesem Telefon wurde nichts verändert. Prüfe den Code und die Datei.';

  @override
  String get xferRestoreErrNotPackage =>
      'Das ist keine LifeOS-Übertragungsdatei. Es wurde nichts verändert.';

  @override
  String get xferRestoreErrNewer =>
      'Diese Datei wurde mit einer neueren Version von LifeOS erstellt. Aktualisiere die App auf diesem Telefon und versuche es erneut. Es wurde nichts verändert.';

  @override
  String get xferRestoreErrDamaged =>
      'Die Datei ist unvollständig oder beschädigt. Kopiere sie erneut vom alten Telefon. Es wurde nichts verändert.';

  @override
  String get xferRestoreErrHasData =>
      'Auf diesem Telefon sind bereits LifeOS-Daten vorhanden, daher wurde nichts ersetzt. Die Übertragung funktioniert nur auf einem Telefon ohne Daten.';

  @override
  String get xferRestoreErrStorage =>
      'Der sichere Speicher des Telefons konnte gerade nicht gelesen werden. Es wurde nichts verändert. Versuche es gleich noch einmal.';

  @override
  String get xferRestoreErrPlacement =>
      'Die Übertragung deiner Daten wurde unterbrochen. Deine Dateien sind sicher. Schließe LifeOS vollständig und öffne es erneut; die Übertragung wird fortgesetzt.';

  @override
  String get xferRestoreErrPending =>
      'Eine Übertragung ist bereits im Gange. Schließe LifeOS vollständig und öffne es erneut, um sie fortzusetzen.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'Deine Daten konnten nicht übertragen werden. Es wurde nichts gelöscht. Versuche es erneut; wenn das Problem bestehen bleibt, wende dich an $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'Deine Daten sind auf diesem Telefon';

  @override
  String get xferRestoreDoneBody =>
      'Schließe LifeOS vollständig und öffne es erneut, um fortzufahren.';

  @override
  String get xferRestoreAsideNote =>
      'Dateien auf diesem Telefon, die nicht gelesen werden konnten, wurden beiseitegelegt, nicht gelöscht.';

  @override
  String get xferResumeFailedTitle => 'Die Übertragung wurde unterbrochen';

  @override
  String get xferResumeFailedBody =>
      'LifeOS konnte die Übertragung deiner Daten nicht abschließen. Es wurde nichts gelöscht. Du kannst es erneut versuchen oder diese Übertragung abbrechen und die App normal öffnen.';

  @override
  String get xferResumeAbandon => 'Diese Übertragung abbrechen';

  @override
  String get xferLegacyTitle => 'Alte unverschlüsselte Sicherungen';

  @override
  String xferLegacyBody(int count) {
    return 'Alte Sicherungsdateien aus früheren Versionen: $count. Sie liegen unverschlüsselt auf diesem Telefon und enthalten Einträge als Klartext.';
  }

  @override
  String get todayPriorityTitle => 'Das braucht Aufmerksamkeit';

  @override
  String get todayPriorityWhyNow => 'Warum jetzt';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: '1 Tag',
    );
    return '$kind: seit $_temp0 überfällig';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: heute';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: morgen';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: '1 Tag',
    );
    return '$kind: in $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'Garantie endet heute';

  @override
  String get todayPriorityWarrantyTomorrow => 'Garantie endet morgen';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: '1 Tag',
    );
    return 'Garantie endet in $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'Dein Text';

  @override
  String get todayPrioritySheetType => 'Art';

  @override
  String get todayPrioritySheetDate => 'Datum';

  @override
  String get todayPrioritySheetSource => 'Quelle';

  @override
  String get todayPrioritySheetConfirmed => 'Bestätigt am';

  @override
  String get todayPrioritySourceUserManual => 'Von dir eingegeben';

  @override
  String get todayPrioritySourceImportCsv => 'CSV-Import';

  @override
  String get todayPrioritySourceHealthkit => 'Gesundheitsdaten';

  @override
  String get todayPrioritySourceCalendar => 'Kalender';

  @override
  String get todayPrioritySourcePhotoOcr => 'Foto-Scan';

  @override
  String get todayPrioritySourceParsedAi => 'Aus deinem Text gelesen';

  @override
  String xferLegacyHint(String feature) {
    return 'Möchtest du eine Kopie behalten? Erstelle zuerst mit „$feature“ eine verschlüsselte Datei.';
  }

  @override
  String get xferLegacyDelete => 'Löschen';

  @override
  String get xferLegacyKeep => 'Vorerst behalten';

  @override
  String get xferLegacyConfirmTitle => 'Alte Sicherungsdateien löschen?';

  @override
  String get xferLegacyConfirmBody =>
      'Sie werden von diesem Telefon gelöscht und können nicht wiederhergestellt werden.';

  @override
  String get xferLegacyDeleted => 'Alte Sicherungsdateien gelöscht.';

  @override
  String get xferLegacyShared =>
      'Diese Dateien können auch Einträge anderer Personen enthalten, die die App auf diesem Telefon verwendet haben.';

  @override
  String get xferLegacyOnlyCopy =>
      'Eine dieser Dateien enthält möglicherweise Einträge, die nicht in der App sind. Wenn du sie löschst, sind diese Einträge endgültig weg.';

  @override
  String get xferLegacyReview => 'Ansehen';

  @override
  String get xferLegacyDeleteFailed =>
      'Die alten Sicherungsdateien konnten nicht gelöscht werden. Bitte versuche es erneut.';

  @override
  String get xferDeviceBackupNotice =>
      'Die Sicherung deines Telefons (iCloud oder Google) enthält deine LifeOS-Daten nicht. Erstelle vor einem Telefonwechsel hier eine Übertragungsdatei. Einträge des Dankbarkeitstagebuchs sind in dieser Datei noch nicht enthalten.';

  @override
  String xferBackupNotice(String feature) {
    return 'Neue Klartext-Sicherungen werden nicht mehr erstellt. Um deine Daten zu sichern oder zu übertragen, nutze „$feature“ in den Einstellungen.';
  }

  @override
  String get memoryAskEntry => 'Meine Einträge fragen';

  @override
  String get memoryAskHint =>
      'z. B. Welche Rechnungen waren letzten Monat fällig?';

  @override
  String get memoryAskSend => 'Fragen';

  @override
  String get memoryNotUnderstood =>
      'Das habe ich nicht verstanden. Du kannst zum Beispiel fragen:';

  @override
  String get memoryExampleBill =>
      'Welche Rechnungen waren letzten Monat fällig?';

  @override
  String get memoryExampleWarranty => 'Läuft bald eine Garantie ab?';

  @override
  String get memoryExampleAppointment => 'Habe ich diese Woche Termine?';

  @override
  String get memoryUnreadable =>
      'Ich konnte deine Einträge gerade nicht lesen und kann daher nicht antworten. Versuche es später erneut.';

  @override
  String get memoryUnsupported =>
      'Das kann ich aus deinen Einträgen noch nicht beantworten. Ausgaben, Einnahmen, Summen und Gesundheitsdaten sind nicht enthalten.';

  @override
  String get memoryTopicBill => 'Rechnungs';

  @override
  String get memoryTopicAppointment => 'Termin';

  @override
  String get memoryTopicWarranty => 'Garantie';

  @override
  String get memoryPeriodAll => 'Gesamter Zeitraum';

  @override
  String get memoryPeriodToday => 'Heute';

  @override
  String get memoryPeriodTomorrow => 'Morgen';

  @override
  String get memoryPeriodThisWeek => 'Diese Woche';

  @override
  String get memoryPeriodLastWeek => 'Letzte Woche';

  @override
  String get memoryPeriodThisMonth => 'Dieser Monat';

  @override
  String get memoryPeriodLastMonth => 'Letzter Monat';

  @override
  String get memoryPeriodUpcoming => 'Bevorstehend (heute bis 30 Tage voraus)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return 'Nächste $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return 'Letzte $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Zeitraum: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ${topic}einträge',
      one: '1 ${topic}eintrag',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Ja';

  @override
  String memoryNoneInRange(String topic) {
    return 'In diesem Zeitraum hast du keine bestätigten ${topic}einträge.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Du hast noch keine ${topic}einträge bestätigt, daher weiß ich es nicht.';
  }

  @override
  String get memoryLimitsTitle => 'Grenzen';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Nur Einträge, die du bestätigt hast, werden gezählt.';

  @override
  String get memoryLimitBillNoPayment =>
      'Rechnungen speichern keinen Zahlungsstatus, daher kann ich nicht sagen, welche bezahlt wurden.';

  @override
  String get memoryLimitWarrantyEnd =>
      'Das gespeicherte Datum einer Garantie gilt als ihr Enddatum.';

  @override
  String get memorySourcesTitle => 'Quelleinträge';

  @override
  String get memoryItemAmount => 'Betrag';

  @override
  String get settingsStreakShowTitle => 'Serien anzeigen';

  @override
  String get settingsStreakShowSub =>
      'Standardmäßig aus. Ein einzelner verpasster Tag unterbricht eine Serie nicht.';

  @override
  String get settingsStreakPauseTitle => 'Serien pausieren';

  @override
  String get settingsStreakPauseSub =>
      'Pausierte Tage unterbrechen deine Serie nicht und zählen nicht mit. Zum Fortsetzen ausschalten.';

  @override
  String get todayFocusTitle => 'Fokus für Heute';

  @override
  String get todayFocusSub => 'Lege fest, was Heute zuerst zeigt';

  @override
  String get todayFocusIntro =>
      'Wähle, was Heute zuerst zeigen soll. Bleibt die Auswahl leer, gilt die allgemeine Reihenfolge.';

  @override
  String get todayFocusAreaBills => 'Rechnungen';

  @override
  String get todayFocusAreaAppointments => 'Termine';

  @override
  String get todayFocusAreaWarranties => 'Garantien';

  @override
  String get todayFocusGeneralHint =>
      'Keine Auswahl: Heute nutzt die allgemeine Reihenfolge.';

  @override
  String get todayFocusSave => 'Speichern';

  @override
  String get todayFocusSaved => 'Fokus gespeichert';

  @override
  String get todayFocusOnbTitle => 'Was soll Heute zuerst zeigen? (optional)';

  @override
  String get nehirSensitiveShow => 'Sensible Einträge anzeigen';

  @override
  String get nehirSensitiveShowSub =>
      'Gesundheit, Geld und Persönliches in diesem Tagesfluss. Aus, bis du es einschaltest.';

  @override
  String get nehirSensitiveJournalHidden =>
      'Frühere Tagebucheinträge bleiben verborgen, solange sensible Einträge ausgeschaltet sind.';

  @override
  String get nehirAxisPast => 'Vergangen';

  @override
  String get nehirAxisNow => 'Jetzt';

  @override
  String get nehirAxisFuture => 'Anstehend';

  @override
  String get nehirAxisDayEnd => 'Tagesende';

  @override
  String get nehirAxisTimed => 'Mit Uhrzeit';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einträge',
      one: '$n Eintrag',
    );
    return 'Morgen · $_temp0';
  }

  @override
  String get nehirTomorrowNone => 'Morgen · nichts geplant';

  @override
  String get nehirEmptyPlan => 'Für heute ist nichts geplant.';

  @override
  String get nehirSaySomething => 'Du kannst sagen:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => 'Gibt es Geräte, deren Garantie bald abläuft?';

  @override
  String get nehirMood => 'Stimmung';

  @override
  String get nehirJournalHint =>
      'Tagebuch… was geht dir gerade durch den Kopf?';

  @override
  String get nehirJournalSave => 'Speichern';

  @override
  String get nehirJournalSaved => 'Tagebuch gespeichert';

  @override
  String get nehirJournalReadOnly =>
      'Das Tagebuch kann nur heute geschrieben werden; dieser Tag ist nur lesbar.';

  @override
  String get nehirJournalNone => 'Kein Tagebuch für diesen Tag.';

  @override
  String get nehirMore => 'Mehr';

  @override
  String get nehirArchive => 'Archiv — vergangene Tage';

  @override
  String get nehirPrograms => 'Programme';

  @override
  String get nehirAiJournal => 'KI-Tagebuch';

  @override
  String get nehirZReport => 'Z-Bericht';

  @override
  String get nehirQuickTooltip => 'Schnelleintrag';

  @override
  String get nehirQuickTitle => 'Schnelleintrag';

  @override
  String get nehirQuickNote =>
      'Manueller Eintrag. Hauptweg: Erzählen oder fragen.';

  @override
  String get nehirSummaryTitle => 'Tageszusammenfassung';

  @override
  String get nehirSummaryNone => 'Für diesen Tag ist nichts erfasst.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Routinen: $done von $total erledigt';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Bestätigte Einträge: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Wasser: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Wasser';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'Wasser kann nur heute hinzugefügt werden.';

  @override
  String get nehirJumpTomorrow => 'Morgen';

  @override
  String get nehirJumpNextWeek => 'Nächste Woche';

  @override
  String get nehirJumpNextMonth => 'Nächster Monat';

  @override
  String get nehirJumpClose => 'Schließen';

  @override
  String get nehirPrevMonth => 'Vorheriger Monat';

  @override
  String get nehirNextMonth => 'Nächster Monat';

  @override
  String get nehirPrevWeek => 'Vorherige Woche';

  @override
  String get nehirNextWeek => 'Nächste Woche';

  @override
  String get nehirWeeklySummary => 'Wochenübersicht';

  @override
  String get nehirMonthlyDigest => 'Monatsübersicht';

  @override
  String get nehirCellToday => 'heute';

  @override
  String get nehirAmendKeepsOld =>
      'Der alte Wert bleibt im Änderungsverlauf erhalten.';

  @override
  String get nehirAmendSaved =>
      'Korrektur gespeichert; der alte Wert steht im Verlauf.';

  @override
  String get nehirAmendFailed =>
      'Die Korrektur konnte nicht gespeichert werden; der Eintrag ist unverändert.';

  @override
  String get nehirAmendNotForKind =>
      'Mess- und Finanzeinträge werden auch auf andere Bildschirme geschrieben und können daher hier nicht korrigiert werden; bearbeite sie auf dem passenden Bildschirm.';

  @override
  String get nehirAmendFuture =>
      'Ein abgeschlossener Eintrag (Beleg) kann nicht auf ein zukünftiges Datum verschoben werden.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen heute',
      one: '1 Transaktion heute',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gesundheitseinträge heute',
      one: '1 Gesundheitseintrag heute',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Routinen',
      one: '1 aktive Routine',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Öffnet den bestehenden Bereichsbildschirm; deine Einträge bleiben, wo sie sind.';

  @override
  String get importPdfFormatNote =>
      'PDF-Kontoauszüge mit auswählbarem Text werden ebenfalls auf deinem Gerät gelesen; gescannte PDFs werden nicht unterstützt.';

  @override
  String get importPdfNoText =>
      'In diesem PDF wurde kein Text gefunden. Es könnte ein Scan sein, und LifeOS führt keine OCR durch.';

  @override
  String get importPdfNoRows =>
      'In diesem PDF wurden keine Zeilen mit Datum und Betrag gefunden.';

  @override
  String get importPdfEncrypted =>
      'Dieses PDF ist passwortgeschützt oder verschlüsselt; entferne den Schutz und versuche es erneut.';

  @override
  String get importPdfUnreadable =>
      'Dieses PDF konnte nicht gelesen werden; die Datei ist möglicherweise beschädigt.';

  @override
  String importPdfTooManyPages(int max) {
    return 'Dieses PDF hat mehr als $max Seiten; teile es auf und versuche es erneut.';
  }

  @override
  String get nehirChangesTitle => 'Veränderungen';

  @override
  String get nehirChangesPeriodLabel => 'Zeitraum';

  @override
  String get nehirChangesPeriodWeek => 'Letzte Woche';

  @override
  String get nehirChangesPeriodMonth => 'Dieser Monat';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage mit Einträgen in diesem Zeitraum',
      one: '1 Tag mit Einträgen in diesem Zeitraum',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Quelle: Messeinträge';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quelle: $count gemeinsame Tage',
      one: 'Quelle: 1 gemeinsamer Tag',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => 'Sicherheit: aus Einträgen gezählt';

  @override
  String get nehirChangesConfStrong => 'Sicherheit: hoch';

  @override
  String get nehirChangesConfCandidate => 'Sicherheit: Kandidat';

  @override
  String get nehirChangesRelationLabel =>
      'Mögliche Beziehung (nicht ursächlich)';

  @override
  String get nehirChangesNoDiff =>
      'Ein Vergleich mit dem vorherigen Zeitraum ist noch nicht verfügbar; hier wird nur gezeigt, was sich aus den Einträgen zählen lässt.';

  @override
  String get nehirChangesEmpty =>
      'In diesem Zeitraum gibt es keine Einträge. Sie erscheinen hier, sobald du Einträge hinzufügst.';

  @override
  String get nehirChangesMismatchLabel => 'Widerspruch';

  @override
  String get lifeStringsChatAdd => 'Im Chat hinzufügen';

  @override
  String get lifeStringsChatReply => 'Im Chat antworten';

  @override
  String get lifeStringsChatFix => 'Im Chat korrigieren';

  @override
  String get lifeStringsChatAsk => 'Im Chat fragen';

  @override
  String get lifeStringsNotMedical => 'Das ist keine medizinische Beratung.';

  @override
  String get lifeStringsNotInvestment => 'Das ist keine Anlageberatung.';

  @override
  String get lifeStringsCorrelationNote =>
      'Muster sind Korrelationen, keine Ursachen. Keine Diagnose und kein Rat, nur ein Signal, das man im Auge behalten sollte.';

  @override
  String get lifeStringsToday => 'Heute';

  @override
  String get lifeStringsGoalsLabel => 'Ziele für heute';

  @override
  String get lifeStringsSearch => 'Suchen';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Aufgaben erledigt: $pct %';
  }

  @override
  String get lifeStringsTasksName => 'Tägliche Aufgaben';

  @override
  String get lifeStringsWaterName => 'Wasser';

  @override
  String get lifeStringsCaloriesIn => 'Aufgenommene Kalorien';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Aufgaben',
      one: '$total Aufgabe',
    );
    return '$done / $_temp0';
  }

  @override
  String get lifeStringsRoutines => 'Routinen';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total erledigt';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Noch keine Routinen.';

  @override
  String get lifeStringsTasksTitle => 'Heutige Aufgaben';

  @override
  String get lifeStringsDiscover => 'Entdecken';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Bereiche',
      one: '$n Bereich',
    );
    return '$_temp0';
  }

  @override
  String get lifeStringsInsights => 'Einblicke';

  @override
  String get lifeStringsPatternsTag => 'Muster';

  @override
  String get lifeStringsInsightTag => 'Einblick';

  @override
  String get lifeStringsSuggestionTag => 'Vorschlag';

  @override
  String get yasamStringsSections => 'Bereiche';

  @override
  String get yasamStringsAlignmentBarLabel => 'Heutige Ausrichtung';

  @override
  String get yasamStringsGoalIntroTitle =>
      'Das Setzen von Zielen ist nicht mehr auf diesem Bildschirm';

  @override
  String get yasamStringsGoalIntroBody =>
      'Ziele per Chat zu setzen, kommt bald. Vorerst zeigt dieser Bildschirm deine gespeicherten Ziele.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'Ein Ziel zu setzen ist keine medizinische oder psychologische Beurteilung. Wenn du daran denkst, dir selbst etwas anzutun, verweist dich der Chat auf eine Hilfehotline; im Notfall wähle die Notrufnummer deines Landes.';

  @override
  String get yasamStringsGoalsSaved => 'Gespeicherte Ziele';

  @override
  String get yasamStringsGoalsNoneSaved => 'Noch keine gespeicherten Ziele.';

  @override
  String get yasamStringsHabitsTitle => 'Deine Gewohnheiten';

  @override
  String get yasamStringsHabitsEmpty => 'Noch keine Gewohnheiten.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n T';
  }

  @override
  String get yasamStringsHabitDoneToday => 'Heute erledigt';

  @override
  String get yasamStringsHabitNotYet => 'Heute noch nicht';

  @override
  String yasamStringsWeekOf(int w) {
    return 'Woche $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'Ziele';

  @override
  String get yasamStringsQpEmptyBody =>
      'Für dieses Quartal gibt es keinen Plan.';

  @override
  String get yasamStringsQpTimeline => 'Meilensteine';

  @override
  String get yasamStringsQpNoMilestones => 'Noch keine Meilensteine.';

  @override
  String get benStringsSettingsTitle => 'Ich';

  @override
  String get benStringsForget => 'Vergessen';

  @override
  String get benStringsAddFact => 'Hinzufügen';

  @override
  String get benStringsSelected => 'Ausgewählt';

  @override
  String get benStringsProfileSummaryLabel => 'Profilübersicht';

  @override
  String get benStringsSaving => 'Wird gespeichert';

  @override
  String get benStringsPlanSelected => 'ausgewählt';

  @override
  String get benStringsPlanNotSelected => 'nicht ausgewählt';

  @override
  String get benStringsLastBackup => 'Letztes Backup';

  @override
  String get benStringsNoBackupYet => 'Noch kein Backup';

  @override
  String get benStringsOnThisDevice => 'Auf diesem Gerät';

  @override
  String get benStringsDays7 => '7 Tage';

  @override
  String get benStringsDays30 => '30 Tage';

  @override
  String get benStringsArchivedSection => 'Archiviert';

  @override
  String get benStringsSupportSection => 'Support';

  @override
  String get benStringsExportSection => 'Export';

  @override
  String get benStringsLogsLevelSection => 'Stufe';

  @override
  String get benStringsLogsActionsSection => 'Aktionen';

  @override
  String get benStringsLogsEntriesSection => 'Einträge';

  @override
  String get yasamStringsGratitudeScreenTitle => 'Dankbarkeitstagebuch';

  @override
  String get yasamStringsGratitudeWeekLabel => 'Letzte 7 Tage';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Notizen',
      one: '$n Notiz',
    );
    return '$_temp0';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'Gestern';

  @override
  String get yasamStringsGratitudeEmpty => 'Noch keine Dankbarkeitsnotizen.';

  @override
  String get yasamStringsMeditationScreenTitle => 'Meditation';

  @override
  String get yasamStringsBreathingScreenTitle => 'Atmung';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'Lebensstil-Aktivitäten';

  @override
  String get yasamStringsStatusTodo => 'Zu erledigen';

  @override
  String get yasamStringsStatusInProgress => 'Läuft';

  @override
  String get yasamStringsStatusCompleted => 'Erledigt';

  @override
  String get yasamStringsStatusDropped => 'Aufgegeben';

  @override
  String get yasamStringsJournalNoEntry => 'Kein Eintrag für heute.';

  @override
  String get yasamStringsJournalRecent => 'Letzte Einträge';

  @override
  String get yasamStringsJournalCaffeine => 'Koffein (Tassen)';

  @override
  String get yasamStringsJournalAlcohol => 'Alkohol (Einheiten)';

  @override
  String get yasamStringsJournalScreen => 'Bildschirmzeit';

  @override
  String get yasamStringsJournalOutdoor => 'Zeit im Freien';

  @override
  String get yasamStringsJournalSocial => 'Soziale Kontakte';

  @override
  String get yasamStringsJournalStress => 'Stresslevel';

  @override
  String get yasamStringsJournalNotes => 'Notiz';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m min';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h h $r min';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$h Std.';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'Charakter';

  @override
  String get yasamStringsVisionScreenTitle => 'Vision';

  @override
  String get yasamStringsVisionEmpty => 'Noch keine Vision geschrieben.';

  @override
  String get yasamStringsAreaHealth => 'Gesundheit';

  @override
  String get yasamStringsAreaWealth => 'Geld';

  @override
  String get yasamStringsAreaRelationships => 'Beziehungen';

  @override
  String get yasamStringsAreaGrowth => 'Entwicklung';

  @override
  String get yasamStringsAreaContribution => 'Beitrag';

  @override
  String get yasamStringsAreaLifestyle => 'Lebensstil';

  @override
  String get yasamStringsProjectScreenTitle => 'Projekt';

  @override
  String get yasamStringsProjectNoSteps => 'Noch keine Schritte.';

  @override
  String get yasamStringsProjectSteps => 'Schritte';

  @override
  String get yasamStringsFreedomScreenTitle => 'Freiheitsrechner';

  @override
  String get yasamStringsTemplatesChatHint =>
      'Eine Vorlage per Chat anzuwenden, kommt bald.';

  @override
  String get financeForecastTitle => 'Nächste 30/90 Tage';

  @override
  String get financeForecastRowSub => 'Schätzung aus deinen Einträgen';

  @override
  String get financeForecastRange30 => '30 Tage';

  @override
  String get financeForecastRange90 => '90 Tage';

  @override
  String get financeForecastLoad => 'Abos und Rechnungen';

  @override
  String get financeForecastIncome => 'Erwartete Einnahmen';

  @override
  String get financeForecastVar => 'Geschätzte Alltagsausgaben';

  @override
  String get financeForecastNet => 'Netto';

  @override
  String financeForecastSkipped(int count) {
    return 'Nicht berücksichtigt: $count (kein nutzbares Datum oder Intervall)';
  }

  @override
  String get financeForecastEmptyTitle => 'Noch nichts zu schätzen';

  @override
  String get financeForecastEmptyBody =>
      'Füge Abos oder Einnahmen mit Fälligkeitsdatum und ein paar Tage Ausgaben hinzu, dann erscheint hier eine Schätzung.';

  @override
  String get financeForecastDisclaimer =>
      'Das ist eine Schätzung, keine Gewissheit. Sie beruht auf deinen gespeicherten Einträgen und früheren Ausgaben.';

  @override
  String get financeForecastError =>
      'Die Schätzung konnte nicht geladen werden.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Mögliche Spanne: $low bis $high';
  }

  @override
  String get financeForecastRangeNote =>
      'Eine Spanne auf Basis deiner Alltagsausgaben der letzten 90 Tage. Sie ist nur eine Schätzung, die Realität kann abweichen.';

  @override
  String get chatClose => 'Chat schließen';

  @override
  String get chatGuide =>
      'Schreibe, sprich oder fotografiere, was du heute getan hast; LifeOS speichert es. Hier kannst du auch Fragen zu deinen Einträgen stellen.';

  @override
  String get chatHint => 'Nachricht';

  @override
  String get chatHintAiOff => 'Jetzt schreiben, später verarbeitet';

  @override
  String get chatAiOffTitle => 'KI ist gerade aus';

  @override
  String get chatAiOffBody =>
      'Ich habe deinen Text als Notiz gespeichert. Sobald die KI an ist, wandle ich sie in einen Eintrag um und bitte um deine Bestätigung.';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ausstehende Notizen',
      one: '$n ausstehende Notiz',
    );
    return '$_temp0';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'deine $n ausstehenden Notizen in Einträge',
      one: 'deine $n ausstehende Notiz in einen Eintrag',
    );
    return 'Die KI ist an. Soll ich $_temp0 umwandeln?';
  }

  @override
  String get chatProcessNow => 'Jetzt verarbeiten';

  @override
  String get chatAdd => 'Hinzufügen';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatReceipt => 'Beleg';

  @override
  String get chatGallery => 'Galerie';

  @override
  String get chatPhotoReceived =>
      'Foto erhalten. Einträge aus Bildern zu lesen ist noch nicht angebunden; schreib mir, was darauf zu sehen ist, dann speichere ich es.';

  @override
  String get chatPhotoLost =>
      'Ein Foto, das du vor dem Schließen der App gewählt hast, konnte nicht behalten werden. Wähle es erneut, wenn du es noch brauchst.';

  @override
  String get chatTemporaryStart => 'Temporären Chat starten';

  @override
  String get chatTemporaryEnd => 'Temporären Chat beenden';

  @override
  String get chatTemporaryBanner =>
      'Temporärer Chat: Wenn du ihn verlässt, bleibt nichts davon auf diesem Telefon. Was du selbst speicherst, bleibt, ohne diese Worte.';

  @override
  String get chatTemporaryToPhone =>
      'Deine Worte gehen an niemanden: Sie werden nur auf diesem Telefon gelesen.';

  @override
  String get chatTemporaryToAi =>
      'Deine Worte gehen nur an die Online-KI, wenn du für jede Nachricht zustimmst. Der LifeOS-Server speichert weder Text noch einen Fingerabdruck davon; für dein Tageslimit speichert er von jeder Anfrage nur Konto, ID, Anmeldesitzung, Zeit, Art, Tarif, Preisliste, Länge in Tokens, Kosten und ob sie abgeschlossen wurde.';

  @override
  String get chatTemporaryNotKept =>
      'Nicht gespeichert: Ein temporärer Chat hebt nichts für später auf. Sag es in einem normalen Chat noch einmal, wenn es gespeichert werden soll.';

  @override
  String get chatVoiceStart => 'Diktieren';

  @override
  String get chatVoiceStop => 'Zuhören beenden';

  @override
  String get chatSend => 'Senden';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einträge gefunden. Ich speichere sie',
      one: '$n Eintrag gefunden. Ich speichere ihn',
    );
    return 'Ich habe $_temp0, sobald du bestätigst:';
  }

  @override
  String get chatApprove => 'Bestätigen';

  @override
  String get chatFix => 'Bearbeiten';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einträge',
      one: '$n Eintrag',
    );
    return '$_temp0 gespeichert.';
  }

  @override
  String get chatNothingApplied =>
      'Es konnte nichts gespeichert werden. Dein Text bleibt erhalten; versuche es erneut.';

  @override
  String get chatFixHint => 'Bearbeite die Nachricht und sende sie erneut.';

  @override
  String get chatFixKeptPending =>
      'Im Feld steht Text; deine ausstehende Notiz bleibt erhalten.';

  @override
  String get chatDeleteNote => 'Notiz löschen';

  @override
  String get chatNoRecords =>
      'Daraus konnte ich keinen Eintrag machen. Kannst du etwas mehr Details angeben?';

  @override
  String get chatThinking => 'Ich denke nach…';

  @override
  String get chatUnknownRow => 'Nicht verstanden';

  @override
  String get chatSaveFailed =>
      'Ich konnte die Notiz nicht speichern. Dein Text bleibt erhalten; versuche es erneut.';

  @override
  String get chatTwinSkipped =>
      'Ein ähnlicher Eintrag existiert bereits; nicht erneut hinzugefügt.';

  @override
  String get chatFailedBeforeWrite =>
      'Verarbeitung nicht möglich. Es wurde nichts gespeichert.';

  @override
  String get chatKindWater => 'Wasser';

  @override
  String get chatKindSleep => 'Schlaf';

  @override
  String get chatKindExpense => 'Ausgabe';

  @override
  String get chatKindIncome => 'Einnahme';

  @override
  String get chatKindMood => 'Stimmung';

  @override
  String get chatKindRecord => 'Eintrag';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '120 € Lebensmittel';

  @override
  String get chatExampleIncome => '3000 € salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'Für diesen Eintrag brauche ich die genaue Menge ($names). Es wurde nichts gespeichert; schreibst du es bitte noch einmal mit der Menge? Beispiel: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Du hast geschrieben: „$raw“';
  }

  @override
  String get chatHedgeNote =>
      'Die Formulierung wirkt unsicher (verneint, vergangen oder zukünftig?). Prüfe den Originaltext und bestätige nur, wenn er stimmt.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (keine Einheit angegeben; gespeichert als $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Laborwert: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: kein Wert angegeben';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: Die Zahl ist unklar (Dezimaltrennzeichen?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: Die Einheit ist nicht $unit; ich rechne keine Einheiten um';
  }

  @override
  String chatAskLab(String parts) {
    return 'Ein Laboreintrag braucht einen klaren Wert und eine Einheit. Es wurde nichts gespeichert. $parts. Beispiel: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'morgens';

  @override
  String get chatTimingNoon => 'mittags';

  @override
  String get chatTimingEvening => 'abends';

  @override
  String get chatMedKindSupplement => 'Nahrungsergänzung';

  @override
  String get chatMedKindMedication => 'Medikament';

  @override
  String get chatFreqWeekly => 'wöchentlich';

  @override
  String get chatFreqDaily => 'täglich';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'Plan ($kind): $name · $dose · $freq$timing · Beginn: heute';
  }

  @override
  String chatMedExists(String name) {
    return '$name ist bereits in deinem Plan; nicht erneut hinzugefügt.';
  }

  @override
  String get chatHabitFreqDaily => 'täglich';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '$n Tag',
    );
    return '$_temp0 pro Woche';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Neue Gewohnheit: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'Die Gewohnheit $name existiert bereits; nicht erneut hinzugefügt.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Gewohnheit erledigt: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name ist heute schon abgehakt; ich habe nichts geschrieben.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Neues Ziel: $title · Zielwert: $target · Bereich: Leben';
  }

  @override
  String chatGoalExists(String title) {
    return 'Das Ziel $title ist bereits im Plan; nicht erneut hinzugefügt.';
  }

  @override
  String get chatGoalNoPlan =>
      'Es gibt keinen aktiven Quartalsplan; lege zuerst einen an (z. B. create 2026 Q4 plan). Ich habe nichts geschrieben.';

  @override
  String get chatGoalPlanFull =>
      'Der aktive Plan hat bereits 4 Ziele; ich habe kein weiteres hinzugefügt.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Quartalsplan: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'Jan–Mär $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'Apr–Jun $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'Jul–Sep $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'Okt–Dez $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'Ein Plan für $title (oder ein überlappender) existiert bereits; nicht erneut hinzugefügt.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Dankbarkeitstagebuch (heute, Zeile $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'Das heutige Dankbarkeitstagebuch hat schon 3 Zeilen; ich habe nichts überschrieben.';

  @override
  String get chatGratitudeExists =>
      'Diese Zeile steht schon im heutigen Dankbarkeitstagebuch; nicht erneut hinzugefügt.';

  @override
  String chatMixedLife(String parts) {
    return 'In einer Nachricht stehen mehrere Einträge; ich habe keinen geschrieben. Bitte sende diese getrennt: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: keine Dosis angegeben';
  }

  @override
  String get chatAskMedNoName => 'kein Name angegeben';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: keine Häufigkeit angegeben (täglich / wöchentlich)';
  }

  @override
  String get chatAskHabitNoName => 'kein Name der Gewohnheit angegeben';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: an wie vielen Tagen pro Woche (1–7)?';
  }

  @override
  String get chatAskHabitNotFound =>
      'Ich habe keine Gewohnheit mit diesem Namen gefunden';

  @override
  String get chatAskGoalNoName => 'kein Name des Ziels angegeben';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: Der Zielwert ist keine einzelne Zahl (z. B. 12 Bücher)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      'welches Quartal? (z. B. create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'kein Dankbarkeitstext angegeben (z. B. gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Es fehlen Angaben. Es wurde nichts gespeichert. $parts. Beispiel: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: Denke an den letzten Monat. Ich stelle 10 Fragen; antworte jeweils mit einer Zahl von 0–4 oder mit den Worten ($scale). Schreibe \"cancel\", um abzubrechen. Das ist keine Diagnose und keine medizinische Deutung.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Frage $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'Das konnte ich nicht als Antwort lesen; es wurde nichts gespeichert. Schreibe eine Zahl von 0–4 oder eine der Optionen. Ich stelle dieselbe Frage noch einmal.';

  @override
  String get chatPssCancelled =>
      'PSS-10 abgebrochen. Es wurde nichts gespeichert.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 abgeschlossen. Summe: $total/40. Ich speichere es, sobald du bestätigst:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Aussage $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Summe: $total/40 (Aussagen 4, 5, 7 und 8 werden umgekehrt gewertet)';
  }

  @override
  String get chatEditKindMed => 'Medikamenten-/Supplement-Plan';

  @override
  String get chatEditKindHabit => 'Gewohnheit';

  @override
  String get chatEditKindGoal => 'Ziel';

  @override
  String get chatEditKindGratitude => 'Dankbarkeitszeile';

  @override
  String get chatEditKindWater => 'Wassereintrag';

  @override
  String get chatEditKindSleep => 'Schlafeintrag';

  @override
  String get chatEditKindExpense => 'Ausgabeneintrag';

  @override
  String get chatEditKindIncome => 'Einnahmeneintrag';

  @override
  String get chatEditKindMood => 'Stimmungseintrag';

  @override
  String get chatEditKindLab => 'Laboreintrag';

  @override
  String get chatEditKindPlan => 'Quartalsplan';

  @override
  String get chatEditAnyKind => 'bearbeitbarer Eintrag';

  @override
  String get chatEditBulk =>
      'Ich lösche nichts gesammelt. Nenne einen einzelnen Eintrag (z. B. “delete the last medication”) oder lösche alle Daten in den Einstellungen. Ich habe nichts gelöscht.';

  @override
  String get chatEditLastUntracked =>
      'Der zuletzt geschriebene Eintrag ist von einer Art, die ich im Chat nicht löschen kann (Wasser, Schlaf, Ausgaben, Stimmung, Labor…); ich habe nichts anderes gelöscht. Lösche ihn bitte auf seinem Bildschirm. Ich habe nichts geändert.';

  @override
  String get chatEditMulti =>
      'Du hast mehrere Arten genannt; welche? Nenne nur eine Art. Ich habe nichts geändert.';

  @override
  String get chatEditNeedKind =>
      'Was soll ich korrigieren? Nenne die Art (z. B. “make the goal 12”, “make the dose 10 mg”). Ich habe nichts geändert.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'Diese Art von Eintrag ($kind) kann ich nicht im Chat löschen: Sie wird an mehreren Stellen gespeichert und lässt sich nicht sicher rückgängig machen. Lösche den Eintrag bitte auf seinem Bildschirm. Ich habe nichts geändert.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'Diese Art von Eintrag ($kind) kann ich nicht im Chat korrigieren: Sie wird an mehreren Stellen gespeichert und lässt sich nicht sicher rückgängig machen. Korrigiere den Eintrag bitte auf seinem Bildschirm. Ich habe nichts geändert.';
  }

  @override
  String chatEditNone(String kind) {
    return 'Ich habe in dieser Sitzung keinen per Chat geschriebenen Eintrag gefunden ($kind). Ich habe nichts geändert.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Es gibt mehrere Einträge; welchen soll ich löschen? Antworte mit einer Nummer oder einem Namen (oder “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Es gibt mehrere Einträge; welchen soll ich korrigieren? Antworte mit einer Nummer oder einem Namen (oder “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'Die Auswahl habe ich nicht verstanden; ich habe nichts geändert. Sag es gern noch einmal.';

  @override
  String get chatEditCancelled =>
      'Okay, abgebrochen; ich habe nichts geändert.';

  @override
  String get chatEditChanged =>
      'Dieser Eintrag existiert nicht mehr oder wurde inzwischen geändert; ich habe ihn nicht angerührt.';

  @override
  String get chatEditHabitHasLogs =>
      'Diese Gewohnheit hat abgehakte Tage; Löschen würde sie unwiderruflich entfernen. Lösche sie im Bildschirm Gewohnheiten. Ich habe sie nicht angerührt.';

  @override
  String get chatEditGoalProgress =>
      'Dieses Ziel hat Fortschritt; Löschen würde ihn entfernen. Lösche es im Bildschirm Ziele. Ich habe es nicht angerührt.';

  @override
  String get chatEditNeedDose =>
      'Schreibe die neue Dosis mit Einheit (z. B. “make the dose 10 mg”). Ich habe nichts geändert.';

  @override
  String get chatEditNeedNumber =>
      'Schreibe den neuen Wert als einzelne Zahl (z. B. “make the goal 12”). Ich habe nichts geändert.';

  @override
  String get chatEditDeleteTitle =>
      'Bestätigst du das Löschen dieses Eintrags? Das lässt sich nicht rückgängig machen:';

  @override
  String get chatEditFixTitle => 'Bestätigst du diese Änderung?';

  @override
  String get chatConfirmDelete => 'Löschen';

  @override
  String get chatConfirmFix => 'Ändern';

  @override
  String get chatCancelEdit => 'Abbrechen';

  @override
  String get chatDeletedOk => 'Gelöscht.';

  @override
  String get chatFixedOk => 'Geändert.';

  @override
  String get chatEditNotDone =>
      'Nichts geändert: Der Eintrag existiert nicht mehr oder wurde inzwischen geändert.';

  @override
  String chatDelRow(String item) {
    return 'Wird gelöscht: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Gesundheitsdaten: werden dauerhaft aus deinem Medikamentenplan entfernt. Das ist keine medizinische Beratung; sprich mit deiner Ärztin oder deinem Arzt, bevor du ein Medikament absetzt.';

  @override
  String get chatDelTracesRow =>
      'Alles, was daraus abgeleitet wurde (Tagessummen, verknüpfte Einträge), wird zusammen gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get chatEditBlocked =>
      'Ich habe nichts gelöscht: Auf demselben Eintrag liegen deine eigene Notiz oder Faktoren. Bitte lösche ihn auf seinem Bildschirm.';

  @override
  String get chatEraseUnfinished =>
      'Das Löschen hat begonnen, ist aber nicht fertig. Der Rest wird beim nächsten Öffnen der App fortgesetzt.';

  @override
  String get chatEraseNotStarted =>
      'Das Löschen konnte nicht beginnen, es wurde nichts gelöscht. Du kannst es erneut versuchen.';

  @override
  String get chatEraseGone =>
      'Diesen Eintrag gibt es nicht mehr oder er wurde inzwischen geändert.';

  @override
  String chatFixRow(String item, String to) {
    return 'Wird geändert: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Film / Serie';

  @override
  String get chatLifestyleCatRead => 'Buch';

  @override
  String get chatLifestyleCatPlay => 'Spiel';

  @override
  String get chatLifestyleCatHobby => 'Hobby';

  @override
  String get chatLifestyleStatusDone => 'fertig';

  @override
  String get chatLifestyleStatusProgress => 'läuft';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Lebensstil-Liste: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '„$title“ steht schon in deiner Lebensstil-Liste; nicht erneut hinzugefügt.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'Den Titel habe ich nicht erkannt, deshalb wurde nichts gespeichert. Beispiel: Ich habe Severance gesehen · Ich habe angefangen, Dune zu lesen · Hobby: Schach';

  @override
  String get chatEditKindLifestyle => 'Lebensstil-Eintrag';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'Einen Lebensstil-Eintrag kann ich im Chat nicht ändern. Lösche ihn und füge ihn mit den richtigen Angaben neu hinzu. Ich habe nichts geändert.';

  @override
  String get backupFileUnusable =>
      'Diese Sicherungsdatei konnte nicht verwendet werden. Bitte prüfe die Datei und versuche es erneut.';

  @override
  String get fullExportRowTitle => 'Alle meine Daten herunterladen (lesbar)';

  @override
  String get fullExportIntro =>
      'Du erhältst eine ZIP-Datei mit allen deinen Daten in einfachen, lesbaren Dateien. Sie dient dazu, deine Daten zu lesen und woanders zu verwenden; sie lässt sich nicht in die App zurückspielen.';

  @override
  String get fullExportWarning =>
      'Diese Datei ist nicht verschlüsselt. Sie enthält deine Gesundheits- und Finanzdaten. Achte darauf, wo du sie speicherst und an wen du sie sendest.';

  @override
  String get fullExportButton => 'Datei erstellen und teilen';

  @override
  String get fullExportWorking => 'Deine Datei wird vorbereitet…';

  @override
  String get fullExportError =>
      'Die Datei konnte nicht erstellt werden. Es wurde nichts geändert. Bitte versuche es erneut.';

  @override
  String get fullExportReadme =>
      'LifeOS - lesbarer Export aller deiner Daten\n=========================================\nDiese ZIP-Datei ist eine einfache, UNVERSCHLÜSSELTE Kopie deiner Daten, damit du sie lesen und woanders verwenden kannst. Sie enthält Gesundheits- und Finanzdaten: Bewahre sie sorgfältig auf.\n- manifest.json listet jede Datei, ihre Zeilenzahl und auf, was weggelassen wurde und warum.\n- db/<Tabelle>.json: ein JSON-Array pro Datenbanktabelle.\n- boxes/<Box>.json: ein JSON-Array aus Schlüssel-Wert-Paaren pro App-Speicherbox.\n- Geheimnisse, Schlüssel, Caches und Systemeinträge sind NICHT enthalten (siehe Manifest).\n- Diese Datei lässt sich nicht in die App zurückspielen. Verwende dafür die verschlüsselte Übertragungsdatei.\n';

  @override
  String get consentTitle => 'Berechtigungen';

  @override
  String get consentRequiredBadge => 'Für diese Anfrage nötig';

  @override
  String get consentAiTitle => 'Senden an die KI';

  @override
  String get consentAiBody =>
      'Text, den du schreibst, wird über den LifeOS-Server an den KI-Anbieter gesendet, um dir zu antworten oder ihn in Einträge umzuwandeln. Er kann Gesundheitsangaben oder andere sensible Angaben enthalten, die du geschrieben hast, und wird in den USA verarbeitet. Nach dem Senden lässt er sich nicht zurückholen.';

  @override
  String get consentAiGrant => 'Senden an die KI erlauben';

  @override
  String get consentAiWithdraw => 'KI-Erlaubnis widerrufen';

  @override
  String get consentAiReconsent => 'KI-Erlaubnis erneut bestätigen';

  @override
  String get consentHealthTitle => 'Gesundheitsdaten';

  @override
  String get consentHealthBody =>
      'Du erlaubst, dass die Daten deiner Gesundheitsplattform in der App verarbeitet werden.';

  @override
  String get consentHealthGrant => 'Gesundheitsdaten erlauben';

  @override
  String get consentHealthWithdraw => 'Gesundheitserlaubnis widerrufen';

  @override
  String get consentHealthReconsent => 'Gesundheitserlaubnis erneut bestätigen';

  @override
  String get consentCrashTitle => 'Absturzberichte';

  @override
  String get consentCrashBody =>
      'Wenn die App abstürzt, wird ein technischer Bericht ohne persönliche Inhalte gesendet.';

  @override
  String get consentCrashGrant => 'Absturzberichte erlauben';

  @override
  String get consentCrashWithdraw => 'Erlaubnis für Absturzberichte widerrufen';

  @override
  String get consentCrashReconsent =>
      'Erlaubnis für Absturzberichte erneut bestätigen';

  @override
  String get consentExternalTitle => 'Externer KI-Zugriff';

  @override
  String get consentExternalBody =>
      'Du erlaubst einem externen KI-Tool den Zugriff auf die Zusammenfassungen, die du auswählst.';

  @override
  String get consentExternalGrant => 'Externen Zugriff erlauben';

  @override
  String get consentExternalWithdraw =>
      'Erlaubnis für externen Zugriff widerrufen';

  @override
  String get consentExternalReconsent =>
      'Erlaubnis für externen Zugriff erneut bestätigen';

  @override
  String get consentUsageTitle => 'Zählung des ersten Monats';

  @override
  String get consentUsageBody =>
      'Hilft uns zu sehen, ob LifeOS im ersten Monat nützlich ist. Nur vier Markierungen gehen an unseren Server: dein erster gespeicherter Eintrag und ob du die App am nächsten Tag, an den Tagen 7 bis 13 und an den Tagen 30 bis 36 wieder öffnest, jeweils mit der Woche deines Beginns und dem Tag, an dem sie bei uns ankommt. Sie sind mit deinem Konto verknüpft und bleiben höchstens 90 Tage. Gezählt wirst du nur, wenn du es spätestens am Tag deines ersten Eintrags erlaubst. Keine Inhalte, keine Beträge, keine Gesundheitsdaten. Schaltest du es aus, wird das Gesendete gelöscht, sobald die App unseren Server das nächste Mal erreicht, während du angemeldet bist, und dieses Konto wird nicht wieder gezählt. Die App funktioniert in beiden Fällen gleich.';

  @override
  String get consentUsageGrant => 'Zählung erlauben';

  @override
  String get consentUsageWithdraw => 'Zählung beenden';

  @override
  String get consentUsageReconsent => 'Zählung erneut bestätigen';

  @override
  String get consentNotNow => 'Jetzt nicht';

  @override
  String get consentStatusNotAsked => 'Aus';

  @override
  String get consentStatusGranted => 'An';

  @override
  String get consentStatusWithdrawn => 'Widerrufen';

  @override
  String get consentStatusNeedsReconsent =>
      'Der Text hat sich geändert, bitte erneut bestätigen';

  @override
  String get consentStatusOtherAccount => 'Für dieses Konto aus';

  @override
  String get consentScopeFinance => 'Finanztexte';

  @override
  String get consentScopeRelationships => 'Beziehungsnotizen';

  @override
  String get consentAiTasksTitle => 'KI-Funktionen';

  @override
  String get consentTaskAsk => 'Chat';

  @override
  String get consentTaskJournalExtract => 'Einträge aus dem Tagebuch';

  @override
  String get consentTaskMetricsExtract => 'Einträge aus Messwerten';

  @override
  String get consentTaskOpen => 'An';

  @override
  String get consentTaskClosed => 'Aus';

  @override
  String get consentExtractionNeedsBoth =>
      'Diese Funktion braucht die Gesundheits- und die Finanzerlaubnis zusammen; fehlt eine, bleibt sie aus.';

  @override
  String get consentGrantFinance => 'Finanztexte erlauben';

  @override
  String get consentGrantRelationships => 'Beziehungsnotizen erlauben';

  @override
  String get consentOutcomeSignedOut =>
      'Melde dich zuerst an, um diese Erlaubnis zu nutzen.';

  @override
  String get consentOutcomeStorageFailed =>
      'Die Entscheidung konnte nicht gespeichert werden; die Erlaubnis wurde nicht aktiviert.';

  @override
  String get consentOutcomeServerPending =>
      'Gespeichert, aber der Server war nicht erreichbar; es wird erneut versucht, wenn die App neu startet, du dich wieder anmeldest oder dieser Bildschirm geöffnet wird.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'Die Erlaubnis wurde ausgeschaltet, aber der Eintrag konnte nicht gespeichert werden; prüfe es nach dem nächsten App-Start erneut.';

  @override
  String get privacyConsentCardTitle => 'Berechtigungen';

  @override
  String get privacyConsentCardBody =>
      'Sieh und ändere, was LifeOS mit KI, Gesundheitsdaten, Absturzberichten und externem Zugriff tun darf. Jede Erlaubnis ist getrennt und bleibt aus, bis du sie einschaltest.';

  @override
  String get privacyConsentCardButton => 'Berechtigungen verwalten';

  @override
  String get appFailureNetworkWhat =>
      'Du bist offline, deshalb gab es keine Verbindung zum Internet.';

  @override
  String get appFailureNetworkSafe =>
      'Deine Daten sind auf diesem Gerät sicher.';

  @override
  String get appFailureNetworkAction =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get appFailureSessionWhat => 'Deine Sitzung ist abgelaufen.';

  @override
  String get appFailureSessionSafe =>
      'Nichts, was du hier gespeichert hast, ging verloren.';

  @override
  String get appFailureSessionAction =>
      'Melde dich erneut an, um fortzufahren.';

  @override
  String get appFailureRateLimitedWhat => 'Zu viele Anfragen in kurzer Zeit.';

  @override
  String get appFailureRateLimitedSafe =>
      'Deine Daten sind auf diesem Gerät sicher.';

  @override
  String get appFailureRateLimitedAction =>
      'Warte einen Moment und versuche es dann erneut.';

  @override
  String get appFailureConflictWhat =>
      'Das wurde gleichzeitig an anderer Stelle geändert.';

  @override
  String get appFailureConflictSafe =>
      'Die beiden Versionen widersprechen sich; die Version auf diesem Gerät ist noch da.';

  @override
  String get appFailureConflictAction =>
      'Lade neu, um die neueste Version zu sehen, und wiederhole deine Änderung bei Bedarf.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'Wir konnten nicht bestätigen, ob es geklappt hat.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'Dein Eintrag ist noch auf diesem Gerät.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Sieh in deiner Liste nach, bevor du es wiederholst; es ist vielleicht schon gespeichert.';

  @override
  String get appFailureStorageWhat =>
      'Dieses Gerät konnte den geschützten Speicher nicht lesen oder beschreiben.';

  @override
  String get appFailureStorageSafe => 'Wir haben nichts gelöscht.';

  @override
  String get appFailureStorageAction =>
      'Gib Speicherplatz frei oder starte die App neu und versuche es erneut.';

  @override
  String get appFailureValidationWhat => 'Einige Angaben sind ungültig.';

  @override
  String get appFailureValidationSafe =>
      'Noch nichts wurde gespeichert, und nichts ging verloren.';

  @override
  String get appFailureValidationAction =>
      'Korrigiere die Angaben und versuche es erneut.';

  @override
  String get appFailureUnknownWhat => 'Etwas Unerwartetes ist schiefgelaufen.';

  @override
  String get appFailureUnknownSafe =>
      'Nichts wurde gelöscht; deine letzte Änderung wurde vielleicht nicht gespeichert.';

  @override
  String get appFailureUnknownAction =>
      'Starte die App neu. Wenn es weiter auftritt, wende dich an den Support.';

  @override
  String get consentCardTitle => 'Erlaubnis nötig';

  @override
  String consentCardBody(String classes) {
    return 'Diese Anfrage enthält Daten aus diesen Bereichen: $classes. Zum Senden brauchst du vorher deine Erlaubnis.';
  }

  @override
  String get consentCardOpen => 'Berechtigungen öffnen';

  @override
  String get consentCardClassNormal => 'Alltag';

  @override
  String get consentCardClassHealth => 'Gesundheit';

  @override
  String get consentCardClassFinance => 'Finanzen';

  @override
  String get consentCardClassRelationships => 'Beziehungen';

  @override
  String get settingsGroupAccount => 'Konto';

  @override
  String get settingsGroupMyData => 'Meine Daten';

  @override
  String get settingsGroupPrivacyConsent => 'Datenschutz und Einwilligung';

  @override
  String get settingsGroupAppearanceLanguage => 'Darstellung und Sprache';

  @override
  String get settingsGroupSubscription => 'Abo';

  @override
  String get nehirTabToday => 'Heute';

  @override
  String get nehirTabDiscover => 'Entdecken';

  @override
  String get nehirTabInsights => 'Einblicke';

  @override
  String get nehirTabMe => 'Ich';

  @override
  String get nehirZoomLabel => 'Ansicht';

  @override
  String get nehirZoomDay => 'Tag';

  @override
  String get nehirZoomWeek => 'Woche';

  @override
  String get nehirZoomMonth => 'Monat';

  @override
  String get nehirTodayButton => 'Heute';

  @override
  String get nehirGoToDate => 'Zum Datum';

  @override
  String get nehirPastInfo =>
      'Vergangener Tag: nur Ansicht. Erledigen/Überspringen ist nur für heute möglich.';

  @override
  String get nehirFutureInfo =>
      'Kommender Tag: nur Ansicht. Erledigen/Überspringen ist nur für heute möglich.';

  @override
  String get nehirStatusPlanned => 'Geplant';

  @override
  String get nehirStatusDetected => 'Erkannt · wartet auf Bestätigung';

  @override
  String get nehirStatusConfirmed => 'Bestätigt';

  @override
  String get nehirStatusDone => 'Erledigt';

  @override
  String get nehirStatusDevice => 'Vom Gerät';

  @override
  String get nehirStatusSkipped => 'Übersprungen';

  @override
  String get nehirStatusPrefix => 'Status';

  @override
  String get nehirComplete => 'Erledigen';

  @override
  String get nehirSkip => 'Überspringen';

  @override
  String get nehirGroupUntimed => 'Ganztägig';

  @override
  String get nehirEmptyDay => 'Für diesen Tag ist nichts erfasst';

  @override
  String get nehirEmptyDayHint =>
      'Hier erscheint etwas, sobald du eine Routine hinzufügst oder einen Eintrag bestätigst.';

  @override
  String get nehirEmptyWeek => 'Für diese Woche ist nichts erfasst';

  @override
  String get nehirLoadError => 'Einträge konnten nicht gelesen werden';

  @override
  String get nehirSourceManual => 'Von dir eingegeben';

  @override
  String get nehirSourceImport => 'Importiert';

  @override
  String get nehirSourceHealth => 'Gesundheitsdaten';

  @override
  String get nehirSourceCalendar => 'Kalender';

  @override
  String get nehirSourcePhoto => 'Foto';

  @override
  String get nehirSourceAi => 'Aus Text erkannt';

  @override
  String get nehirSourcePrefix => 'Quelle';

  @override
  String get nehirRoutineSource => 'Deine Routine';

  @override
  String get nehirAreasTitle => 'Bereiche';

  @override
  String get nehirAreaFinance => 'Finanzen';

  @override
  String get nehirAreaHealth => 'Gesundheit';

  @override
  String get nehirAreaEducation => 'Bildung und Beruf';

  @override
  String get nehirAreaLife => 'Leben';

  @override
  String get nehirAreaAssets => 'Sachwerte';

  @override
  String get nehirKindExpense => 'Ausgabe';

  @override
  String get nehirKindIncome => 'Einnahme';

  @override
  String get nehirKindWater => 'Wasser';

  @override
  String get nehirKindSleep => 'Schlaf';

  @override
  String get nehirKindCaffeine => 'Koffein';

  @override
  String get nehirKindWorkout => 'Training';

  @override
  String get nehirKindSteps => 'Schritte';

  @override
  String get nehirKindMood => 'Stimmung';

  @override
  String get nehirKindBill => 'Rechnung';

  @override
  String get nehirKindAppointment => 'Termin';

  @override
  String get nehirKindWarranty => 'Garantie';

  @override
  String get nehirKindReceipt => 'Beleg';

  @override
  String get nehirKindUnknown => 'Nicht erkannt';

  @override
  String get nehirInputHint => 'Erzähl oder frag…';

  @override
  String get nehirSend => 'Senden';

  @override
  String get nehirNotUnderstood =>
      'Das habe ich nicht verstanden. Schreib einen Eintrag (z. B. \"450 TL at the market today\") oder eine Frage (z. B. \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'Das kann ich aus deinen lokalen Einträgen nicht beantworten. Du kannst nur nach bestätigten Rechnungen, Terminen und Garantien fragen.';

  @override
  String get nehirClose => 'Schließen';

  @override
  String get nehirAnswerSources => 'Quelleinträge';

  @override
  String get nehirAskedLabel => 'Deine Frage';

  @override
  String get nehirNoWriteNote => 'Die Frage wurde nicht gespeichert.';

  @override
  String nehirPendingTitle(int n) {
    return 'Wartet auf Bestätigung: $n';
  }

  @override
  String get nehirPendingNote =>
      'Entwürfe sind keine Einträge: Bis du sie bestätigst, fließen sie in keine Übersicht ein. Sie bleiben beim Schließen der App erhalten.';

  @override
  String get nehirUnderstood => 'Das habe ich verstanden';

  @override
  String get nehirFieldKind => 'Art';

  @override
  String get nehirFieldAmount => 'Betrag';

  @override
  String get nehirFieldDate => 'Datum';

  @override
  String get nehirDateMissing => 'Datum? (nicht gewählt)';

  @override
  String get nehirDateAskHint =>
      'Für diese Art ist ein Datum nötig; wähle es mit Korrigieren.';

  @override
  String get nehirDateIsSelectedDay => 'gewählter Tag';

  @override
  String get nehirTimeNote =>
      'Die Uhrzeit wird nicht separat gespeichert; sie bleibt im Rohtext.';

  @override
  String get nehirConfirm => 'Bestätigen';

  @override
  String get nehirFix => 'Korrigieren';

  @override
  String get nehirDiscard => 'Verwerfen';

  @override
  String get nehirCheckedLabel => 'Ich habe es geprüft, es stimmt';

  @override
  String get nehirLowConfidence =>
      'Geringe Sicherheit: Prüfe Betrag und Datum.';

  @override
  String get nehirDetectedNotDone =>
      'Nur erkannt; bis zur Bestätigung kein Eintrag.';

  @override
  String get nehirTwinTitle => 'Ein ähnlicher Eintrag existiert bereits.';

  @override
  String get nehirTwinAdd => 'Trotzdem hinzufügen';

  @override
  String get nehirSavedDuplicate =>
      'Diesen Eintrag gab es schon; er wurde nicht erneut geschrieben.';

  @override
  String get nehirRejectedWrite =>
      'Speichern nicht möglich (ungültiger Wert). Es wurde nichts gespeichert.';

  @override
  String get nehirCurrencyMismatch =>
      'Die Währung passt nicht zu deinem Profil; es wurde nichts gespeichert.';

  @override
  String nehirCurrencyUnclear(String button) {
    return 'Währung nicht erkannt (unterstützt: TRY, USD, EUR); es wird nichts gespeichert. Ändere den Text mit $button.';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'Im Text steht $textCode, dein Profil nutzt $profileCode; ohne Änderung der Einheit wird nicht gespeichert. Ändere Betrag oder Text mit $button.';
  }

  @override
  String get nehirWriteError =>
      'Beim Schreiben ist ein Fehler aufgetreten; der Eintrag wurde zurückgenommen.';

  @override
  String get nehirSavedOk => 'Gespeichert.';

  @override
  String get nehirFutureMeasureNote =>
      'Keine Einträge für kommende Tage, nur Pläne: Tatsächliche Ausgaben oder Messwerte werden nicht auf einen kommenden Tag gespeichert. Wähle heute oder einen vergangenen Tag.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Wird am $target gespeichert.';
  }

  @override
  String get nehirFixTitle => 'Eintrag korrigieren';

  @override
  String get nehirAmountField => 'Betrag / Wert';

  @override
  String get nehirPickDate => 'Datum wählen';

  @override
  String get nehirSave => 'Speichern';

  @override
  String get nehirInvalidAmount => 'Gib eine gültige Zahl ein.';

  @override
  String get nehirDetailTitle => 'Eintragsdetails';

  @override
  String get nehirDetailRaw => 'Rohtext';

  @override
  String get nehirDetailConfirmedAt => 'Bestätigt am';

  @override
  String get nehirDetailConfidence => 'Sicherheit';

  @override
  String get nehirDetailEdits => 'Änderungsverlauf';

  @override
  String get nehirDetailNoEdits => 'Keine Änderungen';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
      zero: 'keine Einträge',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Versuche es in etwa $seconds Sekunden erneut.',
      one: 'Versuche es in etwa 1 Sekunde erneut.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Versuche es in etwa $minutes Minuten erneut.',
      one: 'Versuche es in etwa 1 Minute erneut.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Eine Frage';

  @override
  String smartQuestionShift(String metric) {
    return 'Das heutige „$metric“ wirkt anders als sonst. Im Chat lässt sich eine Notiz ergänzen.';
  }

  @override
  String smartQuestionGap(String metric) {
    return '„$metric“ wurde heute noch nicht erfasst, an den meisten Tagen aber schon. Im Chat lässt es sich nachtragen.';
  }

  @override
  String get smartQuestionAnswer => 'Chat öffnen';

  @override
  String get smartQuestionDismiss => 'Jetzt nicht';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric heute';
  }

  @override
  String get guestMemoryTitle => 'Gast-Gedächtnis in dein Konto verschieben?';

  @override
  String get guestMemoryWhat =>
      'Während du dieses Telefon ohne Anmeldung genutzt hast, hat LifeOS im Gastbereich ein Gedächtnis aufgebaut: Notizen aus deinen Einträgen, ihre Verbindungen sowie Fakten und Erkenntnisse über dich.';

  @override
  String guestMemoryCount(int count) {
    return 'Einträge, die verschoben werden können: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Einträge, die im Gastbereich bleiben, weil dein Konto dafür schon einen eigenen Eintrag hat oder sein Gedächtnis voll ist: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Ziel: dieses Konto';

  @override
  String guestMemoryToAccount(String account) {
    return 'Ziel: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Wenn du sie verschiebst, gehören sie nur noch zu diesem Konto und verlassen den Gastbereich. Das lässt sich nicht rückgängig machen.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Wenn du sie getrennt lässt, ändert sich nichts. Du kannst sie später in den Einstellungen unter „$screen“ verschieben.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Geldeinträge bleiben in jedem Fall im Gastbereich. Fakten über Geld im Gedächtnis werden mit verschoben.';

  @override
  String get guestMemoryRecordsHere =>
      'Falls es im Gastbereich ein Profil, Tagebuch oder Gesundheitseinträge gab, gehören sie bereits zu diesem Konto.';

  @override
  String get guestMemoryRecordsStay =>
      'Profil, Tagebuch und Gesundheitseinträge des Gastbereichs bleiben im Gastbereich.';

  @override
  String get guestMemoryKeep => 'Getrennt lassen';

  @override
  String get guestMemoryMove => 'In mein Konto verschieben';

  @override
  String get guestMemoryMoved =>
      'Das Gast-Gedächtnis ist jetzt in deinem Konto.';

  @override
  String get guestMemoryUnfinished =>
      'Das Verschieben ist noch nicht fertig. LifeOS schließt es von selbst ab.';

  @override
  String get guestMemoryNotMoved =>
      'Es wurde nichts verschoben. Du kannst es in den Einstellungen erneut versuchen.';

  @override
  String get guestMemoryCardTitle => 'Gedächtnis im Gastbereich';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price pro Monat';
  }

  @override
  String get pw2TermsRenewal =>
      'Verlängert sich automatisch jeden Monat, bis du kündigst.';

  @override
  String get pw2TermsTrialEnd =>
      'Bietet dir der Store einen kostenlosen Testzeitraum an, wird daraus nach dem Ende ein kostenpflichtiges Monatsabonnement, wenn du nicht rechtzeitig kündigst: im App Store mindestens 24 Stunden vor dem Ende, bei Google Play vor dem Ende.';

  @override
  String get pw2TermsCancel =>
      'Du kannst jederzeit unter „Abonnements“ im App Store oder bei Google Play kündigen. Das Entfernen der App kündigt das Abonnement nicht.';

  @override
  String get pw2TermsImmediateStart =>
      'Mit dem Kauf verlangst du, dass Premium sofort beginnt. Soweit das Gesetz es vorsieht, kann dein Widerrufsrecht danach entfallen. Deine zwingenden Rechte bleiben unberührt.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Bis zu $count KI-Anfragen pro Tag.';
  }

  @override
  String get rk1Title => 'Dein Wiederherstellungscode';

  @override
  String get rk1Why =>
      'Mit diesem Code kannst du deine synchronisierten Daten auf einem neuen Telefon öffnen, auch wenn du das alte nicht mehr hast.';

  @override
  String get rk1Keep =>
      'Schreibe den Code auf Papier und bewahre ihn getrennt von deinem Telefon auf. Auch ein Passwortmanager, den du ohne dieses Telefon öffnen kannst, ist geeignet.';

  @override
  String get rk1Avoid =>
      'Mache keinen Screenshot, speichere den Code nicht in einer Notiz auf diesem Telefon und sende ihn niemandem. Niemand aus unserem Team wird dich je danach fragen.';

  @override
  String get rk1Lost =>
      'Wenn du den Code verlierst, deine Daten sich aber noch auf einem deiner Telefone öffnen lassen, erstelle dort einen neuen Code. Hast du auch kein solches Telefon mehr, kann niemand deine synchronisierten Daten öffnen, auch wir nicht.';

  @override
  String get rk1Seen =>
      'Jemand könnte deinen alten Code gesehen haben. Dieser neue Code ersetzt ihn: Was du ab jetzt synchronisierst, bleibt für den alten Code verschlossen. Mindestens eine Woche lang öffnet der alte Code zusammen mit der Anmeldung bei deinem Konto noch das, was vor heute synchronisiert wurde. Schütze also deine Anmeldung. Deine anderen Telefone werden abgemeldet und synchronisieren nicht mehr, bis du sie wieder bestätigst. Daten, die jemand bereits kopiert hat, lassen sich nicht zurückholen.';

  @override
  String get rk1Confirm =>
      'Gib den Code noch einmal ein, damit wir prüfen können, ob du ihn richtig notiert hast.';

  @override
  String get rk1Invalid =>
      'Das sieht nicht wie ein Wiederherstellungscode aus. Prüfe ihn und versuche es erneut.';

  @override
  String get rk1Newer =>
      'Dieser Code wurde mit einer neueren Version von LifeOS erstellt. Aktualisiere die App auf diesem Telefon und versuche es erneut.';

  @override
  String get syncNeedsPairing =>
      'Dein Konto hat bereits verschlüsselte Daten. Um sie auf diesem Telefon zu öffnen, bestätige dieses Telefon auf einem Telefon, das schon synchronisiert, oder gib deinen Wiederherstellungscode ein. Es wurde nichts geändert oder gesendet.';

  @override
  String get syncRootConflict =>
      'Dieses Telefon hat einen anderen Schlüssel als dein Konto. Die Synchronisierung wurde angehalten, damit nichts überschrieben wird. Deine Daten auf diesem Telefon bleiben erhalten.';

  @override
  String get pairingCompareTitle => 'Neues Telefon hinzufügen?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '„$device“ möchte deine synchronisierten Daten öffnen. Sag nur Ja, wenn das andere Telefon denselben Code zeigt: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Diese Anfrage wurde bereits verwendet. Beginne auf dem neuen Telefon von vorn.';

  @override
  String get pairingRefusedExpired =>
      'Diese Anfrage ist abgelaufen. Beginne auf dem neuen Telefon von vorn.';

  @override
  String get pairingRefusedChanged =>
      'An dieser Anfrage hat sich etwas geändert, deshalb wurde nichts geteilt. Beginne auf dem neuen Telefon von vorn.';

  @override
  String get pairingRefusedForeign =>
      'Diese Anfrage gehört zu einem anderen Konto.';

  @override
  String get pairingRefusedRepeated =>
      'Dieses Telefon hat bereits Zugriff auf deine synchronisierten Daten.';

  @override
  String get pairingRefusedNotConfirmed =>
      'Es wurde nichts geteilt, weil die Codes nicht bestätigt wurden.';

  @override
  String get aiSourceFieldAmount => 'Betrag';

  @override
  String get aiSourceFieldCurrency => 'Währung';

  @override
  String get aiSourceFieldUnit => 'Einheit';

  @override
  String get aiSourceFieldType => 'Art';

  @override
  String get aiSourceFieldPerson => 'Person';

  @override
  String get aiSourceFieldDay => 'Tag';

  @override
  String get aiSourceFieldTime => 'Uhrzeit';

  @override
  String aiSourceNotInText(String field) {
    return '$field: steht nicht in deinem Text';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return '$field bestätigen: $value';
  }

  @override
  String get aiSourceRefused =>
      'Wird nicht gespeichert: Dieser Teil gibt dem Assistenten Anweisungen';

  @override
  String get routePlanNotSaved =>
      'Das klingt nach einem Plan, daher wurde nichts gespeichert. Schreib es erneut, wenn es passiert ist.';

  @override
  String get routeNegationNotSaved =>
      'Du hast gesagt, dass es nicht passiert ist, daher wurde nichts gespeichert.';

  @override
  String get routeChangeAsk =>
      'Um einen früheren Eintrag zu ändern, öffne ihn und korrigiere oder lösche ihn dort. Es wurde nichts Neues gespeichert.';

  @override
  String get routeQuestionOffline =>
      'Solange die KI aus ist, kann ich keine Fragen beantworten. Aus der Frage wurde nichts gespeichert.';

  @override
  String get storyWorkoutCardio => 'Ausdauer';

  @override
  String get storyWorkoutStretch => 'Dehnen';

  @override
  String get storyWorkoutStrength => 'Kraft';

  @override
  String get storyWorkoutOther => 'Anderes Training';

  @override
  String get storyMealBreakfast => 'Frühstück';

  @override
  String get storyMealLunch => 'Mittagessen';

  @override
  String get storyMealDinner => 'Abendessen';

  @override
  String get storyMealSnack => 'Snack';

  @override
  String get storyBodyWeight => 'Gewicht';

  @override
  String get storyBodyFat => 'Körperfett';

  @override
  String get storyBodyWaist => 'Taille';

  @override
  String get storyBodyHips => 'Hüfte';

  @override
  String get storyBodyChest => 'Brust';

  @override
  String get storyBodyNeck => 'Hals';

  @override
  String get storyVitalsPulse => 'Puls';

  @override
  String get storyVitalsRestingPulse => 'Ruhepuls';

  @override
  String get storyVitalsPressure => 'Blutdruck';

  @override
  String get srcStateNotConnected => 'Nicht verbunden';

  @override
  String get srcStateReading => 'Wird gelesen…';

  @override
  String get srcStateOk => 'Gelesen';

  @override
  String get srcStatePartial =>
      'Teilweise gelesen: einige Arten sind nicht erlaubt';

  @override
  String get srcStateRefused => 'Zugriff abgelehnt';

  @override
  String get srcStateRevoked => 'Zugriff entzogen';

  @override
  String get srcStateCancelled => 'Abgebrochen';

  @override
  String get srcStateError => 'Konnte nicht gelesen werden';

  @override
  String get srcStatePaused => 'Pausiert';

  @override
  String get srcNeverRead => 'Noch nicht gelesen';

  @override
  String srcLastRead(String time) {
    return 'Zuletzt gelesen: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Neu $newCount · Schon gespeichert $known · Zu prüfen $conflicts · Nicht gelesen $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Von dir rückgängig gemacht: $count';
  }

  @override
  String get srcReadNow => 'Jetzt lesen';

  @override
  String get srcPause => 'Pausieren';

  @override
  String get srcForget => 'Vergessen';

  @override
  String get storyTrackerExists =>
      'Du hast bereits eine Messung mit diesem Namen. Es wird nichts Neues hinzugefügt.';

  @override
  String get storyTrackerUnitDiffers =>
      'Deine Messung mit diesem Namen verwendet eine andere Einheit. Prüfe die Einheit.';

  @override
  String get storyTrackerUnchecked =>
      'Deine Messungen konnten gerade nicht gelesen werden, daher kann diese noch nicht hinzugefügt werden.';

  @override
  String get storyTrackerLimit =>
      'Du hast die Anzahl aktiver Messungen erreicht. Archiviere eine, um eine weitere hinzuzufügen.';

  @override
  String storyBubbleExample(String text) {
    return 'Beispiel, nichts wird gespeichert: $text';
  }

  @override
  String get storyBubbleClose => 'Vorschlag schließen';

  @override
  String get storyOriginTitle => 'Aus deinen Worten';

  @override
  String get storyOriginSaid => 'In deinen Worten';

  @override
  String get storyOriginFromSource => 'Aus einer verbundenen Quelle';

  @override
  String get storyOriginInferred => 'Einige Werte hat die App ergänzt';

  @override
  String get storyOriginComputed =>
      'Von der App aus anderen Einträgen erstellt';

  @override
  String get storyOriginUnconfirmed => 'Ohne Nachfrage gespeichert';

  @override
  String get storyRoutineStateDone => 'Erledigt';

  @override
  String get storyRoutineStateSkipped => 'Übersprungen';

  @override
  String get storyRoutineFreqDaily => 'Jeden Tag';

  @override
  String get storyRoutineFreqWeekdays => 'Montag bis Freitag';

  @override
  String get storyRoutineFreqDays => 'Bestimmte Tage';

  @override
  String get storyRoutineMinutesRange =>
      'Minuten müssen eine ganze Zahl von 1 bis 1440 sein.';

  @override
  String get storyRoutineTimeNotATime => 'Das ist keine Uhrzeit.';

  @override
  String get storyRoutineDaysAsked => 'Welche Tage?';

  @override
  String get storyRoutineWhich =>
      'Welche Routine? Keine deiner Routinen passt zu diesen Worten.';

  @override
  String get stripSave => 'Speichern';

  @override
  String get stripDrop => 'Verwerfen';

  @override
  String get stripFix => 'Korrigieren';

  @override
  String get stripUndo => 'Rückgängig';

  @override
  String get stripSaveAgain => 'Erneut speichern';

  @override
  String get stripSaved => 'Gespeichert';

  @override
  String get stripSavedWithoutAsking => 'Ohne Nachfrage gespeichert';

  @override
  String get stripDropped => 'Verworfen, nichts gespeichert';

  @override
  String get stripUndone => 'Rückgängig gemacht';

  @override
  String get stripRefused =>
      'Nicht gespeichert: Diese Werte stammen aus Anweisungen, nicht aus deinen Worten.';

  @override
  String get stripFailed =>
      'Noch nicht gespeichert. Versuche es erneut; es kann nicht doppelt gespeichert werden.';

  @override
  String get stripAsked => 'nicht gesagt';

  @override
  String stripCheckField(String field) {
    return '$field prüfen';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Andere Lesart ($n von $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Bereits gespeichert: $summary';
  }

  @override
  String get stripKeepExisting => 'Gespeichertes behalten';

  @override
  String get stripKeepBoth => 'Beide behalten';

  @override
  String get stripReplace => 'Ersetzen';

  @override
  String get stripCurrencyUnclear =>
      'Die Währung ist nicht klar, daher wird dies nicht gespeichert.';

  @override
  String stripFromSource(String source) {
    return 'Aus $source';
  }

  @override
  String get stripNoteDuplicate =>
      'Bereits einmal gespeichert; nichts Neues gespeichert.';

  @override
  String get stripNoteForeignOwner =>
      'Gerade ist ein anderes Konto geöffnet; nichts wurde geändert.';

  @override
  String get stripNoteNoGate =>
      'Speichern ist hier auf diesem Telefon noch nicht bereit; nichts gespeichert.';

  @override
  String get stripNoteInterfered =>
      'Dieser Eintrag wurde nach dem Speichern geändert; nichts wurde rückgängig gemacht.';

  @override
  String get stripNoteExpired => 'Zum Rückgängigmachen ist es hier zu spät.';

  @override
  String get stripNoteRejected => 'Ein Wert ist ungültig; nichts gespeichert.';

  @override
  String get stripNoteNotUnderstood =>
      'Nicht verstanden; daraus wurde nichts gespeichert.';

  @override
  String get stripKindExpense => 'Ausgabe';

  @override
  String get stripKindMeasure => 'Messwert';

  @override
  String get stripKindPerson => 'Personenkarte';

  @override
  String get stripFieldPersonName => 'Genannt als';

  @override
  String get stripFieldPersonCard => 'Welche Person?';

  @override
  String get stripPersonNew => 'Eine neue Person';

  @override
  String get stripFieldAmount => 'Betrag';

  @override
  String get stripFieldDay => 'Tag';

  @override
  String get stripFieldTime => 'Uhrzeit';

  @override
  String get stripFieldValue => 'Wert';

  @override
  String get stripFieldNote => 'Notiz';

  @override
  String get stripCurrency => 'Währung';

  @override
  String get stripInvalid => 'Das ist kein gültiger Wert.';

  @override
  String get stripFixCancel => 'Abbrechen';

  @override
  String get stripFixDone => 'Fertig';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Rückgängig: $n Einträge wurden entfernt.',
      one: 'Rückgängig: 1 Eintrag wurde entfernt.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Erneut senden';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Diese Notiz ist vielleicht schon gespeichert (die App wurde beim Speichern geschlossen): „$text“. Prüfe sie, dann sende sie erneut oder lösche sie.';
  }

  @override
  String get stripKeepSeparately => 'Getrennt behalten';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Regel: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Gespeicherte Buchungen mit diesen Wörtern: $matching. Schon in dieser Kategorie: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'In einer anderen Kategorie, unverändert zum Prüfen: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Nur neue Buchungen bekommen diese Kategorie; gespeicherte bleiben gleich.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Noch nicht gespeichert: Sieh dir zuerst die Vorschau dieser Regel an.';

  @override
  String get storyFinanceRuleConflict =>
      'Diese Wörter gehen schon in eine andere Kategorie. Behalte zuerst nur eine Regel.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Nenne ein Geschäft oder ein Wort der Notiz; eine Regel für jede Buchung wird nicht angelegt.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Budget: $category · $amount pro Monat';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Nur das Limit wird gespeichert; deine Ausgaben werden aus deinen Buchungen berechnet.';

  @override
  String get storyBudgetMonthOnly =>
      'Budgets gelten pro Monat. Gib den Monatsbetrag an; nichts wird für dich umgerechnet.';

  @override
  String storyBudgetExists(String category) {
    return '$category hat schon ein Budget. Ersetze es oder behalte es; ein zweites wird nicht angelegt.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Sparziel: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Wird bei deinen Geldzielen gespeichert, nicht bei deinen Lebenszielen.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Dieses Ziel wird in $currency geführt. Eine Änderung in einer anderen Währung wird nicht gemacht, nichts wird umgerechnet.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return 'Für $name gibt es schon ein Sparziel. Ersetze es oder behalte es; ein zweites wird nicht angelegt.';
  }

  @override
  String get storyCategoryExists =>
      'Du hast bereits eine Kategorie mit diesem Namen. Es wird nichts Neues hinzugefügt.';

  @override
  String get storyCategoryUnchecked =>
      'Deine Kategorien konnten gerade nicht gelesen werden, daher kann diese noch nicht hinzugefügt werden.';

  @override
  String get storyCategoryLimit =>
      'Du hast die Anzahl aktiver Kategorien erreicht. Archiviere eine, um eine weitere hinzuzufügen.';

  @override
  String get storyPlanCategoryNotFound =>
      'Du hast keine Kategorie mit diesem Namen. Ein Plan wird nur zu einer vorhandenen Kategorie hinzugefügt.';

  @override
  String get storyPlanUnchecked =>
      'Deine Kategorien und Pläne konnten gerade nicht gelesen werden, daher kann dieser Plan noch nicht hinzugefügt werden.';

  @override
  String get storyPlanExists =>
      'Diesen Plan hast du bereits. Es wird nichts Neues hinzugefügt.';

  @override
  String get settingsDeleteNotDoneTitle => 'Kontolöschung nicht bestätigt';

  @override
  String get settingsDeleteNotDoneBody =>
      'Das Löschen auf unserem Server ist fehlgeschlagen oder konnte nicht bestätigt werden. Deine Einträge auf diesem Telefon wurden nicht gelöscht; entfernt wurden nur Schlüssel, die du selbst für externe Datendienste eingegeben hattest. Füge sie wieder hinzu, wenn du sie nutzt. Dein Konto und seine Daten auf unserem Server sind höchstwahrscheinlich ebenfalls noch da, außer der Server hatte sie ganz oder teilweise gelöscht, bevor die Verbindung abbrach oder seine Antwort ankam. Versuche es später erneut. Klappt es weiterhin nicht, schreib an den Support.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'Die Löschung konnte nicht bestätigt werden. Deine Daten auf diesem Telefon bleiben: Nichts wird gelöscht, bevor unser Server das Löschen bestätigt, und die App fragt beim nächsten Start erneut nach, solange du noch mit diesem Konto angemeldet bist. Versuche es erneut. Schlüssel, die du selbst für externe Datendienste eingegeben hast, sind möglicherweise schon entfernt.';

  @override
  String get ageGateEraseGuestData => 'Meine Daten auf diesem Telefon löschen';

  @override
  String get guestEraseDialogTitle => 'Daten auf diesem Telefon löschen';

  @override
  String get guestEraseDialogIntro =>
      'Du bist nicht angemeldet. Wenn du ein Konto hast, bleibt es bestehen. Um es zu löschen, melde dich zuerst an. Deine Einträge sind nur auf diesem Telefon. Wenn du sie löschst:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Deine Einträge in der App auf diesem Telefon werden gelöscht, ebenso Schlüssel, die du selbst für externe Datendienste eingegeben hast.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• Auch die eigenen Sicherungen der App auf diesem Telefon können gelöscht werden.';

  @override
  String get guestEraseButton => 'Löschen';

  @override
  String get guestErasedSnack =>
      'Deine Einträge auf diesem Telefon wurden gelöscht.';

  @override
  String get guestEraseFailedSnack =>
      'Das Löschen wurde nicht abgeschlossen. Ein Teil der Daten ist möglicherweise schon weg. Versuche es erneut.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Jetzt ist ein anderes Konto angemeldet, deshalb wurde das Löschen nicht fortgesetzt.';

  @override
  String get settingsDeleteStoppedBody =>
      'Dein Konto wurde von unserem Server gelöscht. Das Löschen deiner Einträge auf diesem Telefon wurde aber nicht abgeschlossen; einer davon ist vielleicht nicht lesbar. Versuche es zuerst erneut. Bleibt es wieder stehen, kannst du alles löschen, was die App auf diesem Telefon hat.';

  @override
  String get settingsEraseEverythingButton =>
      'Alles auf diesem Telefon löschen';

  @override
  String get settingsEraseEverythingIntro =>
      'Alles, was die App auf diesem Telefon speichert, wird gelöscht, und die App beginnt wieder mit der Einrichtung. Sonst wird auf dem Telefon nichts angerührt.';

  @override
  String get settingsEraseEverythingOthers =>
      '• Dazu gehören auch der Gastbereich und die Einträge anderer Konten, die auf diesem Telefon genutzt werden, falls es sie gibt. Einträge, die nur auf diesem Telefon liegen, lassen sich nicht zurückholen.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Abo: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Eine erwartete Verlängerung, keine Zahlung: Es wird nichts als ausgegeben gezählt.';

  @override
  String storySubscriptionExists(String name) {
    return '$name ist schon gespeichert. Ersetze Betrag und Tag oder behalte es; ein zweites wird nicht angelegt.';
  }

  @override
  String get storySubscriptionNoDay =>
      'Kein Abbuchungstag genannt; er bleibt leer, bis du ihn angibst.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Anlage: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'Das ist der Betrag, den du genannt hast. LifeOS sucht keinen Marktpreis.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Dein Portfolio wird in $currency geführt. Gib den Betrag in $currency an; nichts wird umgerechnet.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name ist schon in deinem Portfolio. Ersetze deine Angaben oder behalte sie; eine zweite wird nicht angelegt.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Neues Ding: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Garantie von $name bis $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Erinnerung für $name: $due';
  }

  @override
  String get storyAssetChooseThing =>
      'Welches deiner Dinge ist es? Nichts wird gespeichert, bis du eines wählst.';

  @override
  String get storyAssetNoThing =>
      'Keines deiner Dinge passt. Lege das Ding zuerst an; nichts wurde gespeichert.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name hat diese Erinnerung schon. Ersetze ihr Datum oder behalte es; eine zweite wird nicht angelegt.';
  }

  @override
  String get storyStudyTypeCourse => 'Kurs';

  @override
  String get storyStudyTypeBook => 'Buch';

  @override
  String get storyStudyNameTooLong =>
      'Dieser Name ist zu lang. Verwende höchstens 80 Zeichen.';

  @override
  String get srcErrSignRule =>
      'Wähle, wie dieser Auszug ausgehendes Geld zeigt: mit Minus oder mit Plus.';

  @override
  String get srcErrCurrency => 'Wähle die Währung dieses Auszugs.';

  @override
  String get srcErrEncrypted =>
      'Diese Datei ist mit einem Passwort geschützt. Nichts wurde gelesen.';

  @override
  String get srcErrNotStatement =>
      'Diese Datei konnte nicht als Auszug gelesen werden. Nichts wurde geändert.';

  @override
  String get srcErrNoTextPdf =>
      'Dieses PDF enthält keinen Text, es sieht wie ein Scan aus. Nichts wurde gelesen.';

  @override
  String get srcErrTooLarge => 'Diese Datei ist zu groß. Nichts wurde gelesen.';

  @override
  String get srcErrAccount => 'Wähle das Konto, zu dem dieser Auszug gehört.';

  @override
  String get srcErrDateOrder =>
      'Wähle, wie die Daten dieses Auszugs geschrieben sind: Tag zuerst oder Monat zuerst.';

  @override
  String get storyTaskStateOpen => 'Zu erledigen';

  @override
  String get storyTaskStateDone => 'Erledigt';

  @override
  String get storyTaskDayPast =>
      'Dieser Tag liegt vor dem Tag, an dem du es geschrieben hast. Wähle diesen Tag oder einen späteren.';

  @override
  String get storyTaskDayWeek =>
      'Dieser Tag liegt nicht in der genannten Woche. Wähle einen Tag dieser Woche.';

  @override
  String get storyTaskCloseOnly =>
      'Das wird nur gespeichert, wenn es eine deiner offenen Aufgaben erledigt.';

  @override
  String get recordsPdfButton => 'Lesbares PDF erstellen';

  @override
  String get recordsPdfHint =>
      'Oder hol dir alle deine Einträge als ein PDF zum Lesen oder Drucken: nach Art und Tag geordnet, kostenlos und unverschlüsselt.';

  @override
  String get recordsPdfExportRow =>
      'Lesbares PDF aller meiner Einträge (kostenlos)';

  @override
  String get recordsPdfTitle => 'Meine Einträge';

  @override
  String get recordsPdfFileIntro =>
      'Diese Datei enthält deine eigenen Einträge aus LifeOS. Sie ist nicht verschlüsselt: Bewahre sie sicher auf.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Erstellt am $date';
  }

  @override
  String get recordsPdfContents => 'Inhalt';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '$count Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'Profil';

  @override
  String get recordsPdfGroupToday => 'Tage, Notizen und Zusammenfassungen';

  @override
  String get recordsPdfGroupRoutines => 'Routinen und Gewohnheiten';

  @override
  String get recordsPdfGroupGoals => 'Ziele';

  @override
  String get recordsPdfGroupHealth => 'Gesundheit';

  @override
  String get recordsPdfGroupNutrition => 'Ernährung';

  @override
  String get recordsPdfGroupEducation => 'Lernen';

  @override
  String get recordsPdfGroupFinance => 'Geld';

  @override
  String get recordsPdfGroupBelongings => 'Besitz und Fahrzeuge';

  @override
  String get recordsPdfGroupMemory => 'Gedächtnis';

  @override
  String get recordsPdfGroupRecords => 'Einträge';

  @override
  String get recordsPdfGroupSettings => 'Einstellungen';

  @override
  String get recordsPdfGroupHistory => 'Verlauf und aufbewahrte Kopien';

  @override
  String get recordsPdfGroupOther => 'Weitere Einträge';

  @override
  String get recordsPdfNoDate => 'Kein Datum';

  @override
  String get recordsPdfDeleted => 'Gelöscht';

  @override
  String get recordsPdfNotInFile => 'nicht in dieser Datei';

  @override
  String get recordsPdfBinary => 'Dateiinhalt (im ZIP-Export)';

  @override
  String get recordsPdfUnreadableValue => 'nicht lesbar (im ZIP-Export)';

  @override
  String get recordsPdfUnmapped =>
      'Diese Arten haben noch keinen Platz; ihre Einträge stehen unter \"Weitere Einträge\":';

  @override
  String get recordsPdfIncomplete =>
      'Diese Arten konnten nicht gelesen werden und fehlen in dieser Datei:';

  @override
  String get recordsPdfYes => 'ja';

  @override
  String get recordsPdfNo => 'nein';

  @override
  String get recordsPdfScriptNote =>
      'Manche Texte nutzen eine Schrift, die dieses PDF nicht darstellen kann. Der lesbare ZIP-Export enthält sie genau.';

  @override
  String searchTabRecords(int count) {
    return 'Verlauf ($count)';
  }

  @override
  String get searchReadyTitle => 'Fertige Ansichten';

  @override
  String get searchReadyWeek => 'Letzte 7 Tage';

  @override
  String get searchReadyMoney => 'Finanzen, letzte 30 Tage';

  @override
  String get searchReadyHealth => 'Gesundheit, letzte 7 Tage';

  @override
  String get searchRecordGone =>
      'Dieser Eintrag kann nicht mehr angezeigt werden.';

  @override
  String get searchRecordRelated => 'Verwandte Einträge';

  @override
  String get searchRecordOpenPlace => 'Dort öffnen, wo es gespeichert ist';

  @override
  String searchAnswerTotal(String amount) {
    return 'Summe dieser Einträge: $amount';
  }

  @override
  String get storyHistoryOpen => 'Aus deinen Worten gespeichert';

  @override
  String get storyHistoryTitle => 'Aus deinen Worten gespeichert';

  @override
  String get storyHistoryEmpty =>
      'Aus deinen Worten wurde noch nichts gespeichert.';

  @override
  String get storyHistorySaved => 'Gespeichert';

  @override
  String get storyHistoryChanged => 'Korrigiert';

  @override
  String get storyHistoryDeleted => 'Gelöscht';

  @override
  String get storyHistoryCorrect => 'Korrigieren';

  @override
  String get storyHistoryDeleteAsk =>
      'Diesen Eintrag löschen? Du kannst es gleich danach rückgängig machen.';

  @override
  String get storyHistoryDone => 'Erledigt';

  @override
  String get storyHistoryNotDone =>
      'Das ließ sich nicht ändern. Nichts wurde gespeichert.';

  @override
  String get storyHistoryUndoLate =>
      'Es wurde seitdem erneut geändert. Nichts wurde zurückgenommen.';

  @override
  String get storyHistoryAmount => 'Betrag';

  @override
  String get storyHistoryNote => 'Notiz';

  @override
  String get storyHistoryWords => 'Oder schreib die Korrektur';

  @override
  String get storyHistoryValueOther => 'Ein weiteres Detail ist gespeichert';

  @override
  String get sickDayMark => 'Ich bin heute krank';

  @override
  String get sickDayMarked => 'Du hast heute als Krankheitstag markiert.';

  @override
  String get sickDayUnmark => 'Markierung entfernen';

  @override
  String get sickDayAsk =>
      'Möchtest du etwas davon verschieben? Ohne deine Antwort wird nichts verschoben.';

  @override
  String get sickDayHow =>
      'Aufgaben und Programme rücken auf morgen. Routinen entfallen nur heute.';

  @override
  String get sickDayPutOff => 'Ausgewählte verschieben';

  @override
  String get sickDayKeep => 'Alles so lassen';

  @override
  String sickDayCount(int count) {
    return 'Heute verschoben: $count';
  }

  @override
  String get sickDayNotAll =>
      'Nicht alles konnte verschoben werden. Der Rest steht weiterhin hier.';

  @override
  String get storyTasksOpen => 'Zu erledigen';

  @override
  String get storyTasksDone => 'Heute erledigt';

  @override
  String get storyTasksLater => 'Später';

  @override
  String get assistantSaveSettingTitle => 'Siri darf speichern';

  @override
  String get assistantSaveSettingSub =>
      'Was du Siri sagst, landet im Chatfeld. Ohne dein Ja wird nichts gespeichert.';

  @override
  String get assistantMemorySettingTitle => 'Siri darf dein Gedächtnis fragen';

  @override
  String get assistantMemorySettingSub =>
      'Öffnet die App mit deiner Frage. Antworten kommen nur aus deinen eigenen Einträgen, mit Quellen, und nie bei gesperrtem Telefon.';

  @override
  String get periodAiAsk => 'Höhepunkte von KI auswählen lassen';

  @override
  String get periodAiLabel =>
      'Von KI ausgewählt · jede Zahl aus deinen Einträgen berechnet';

  @override
  String get periodAiNothing => 'Hier lässt sich nichts mit Nachweis zeigen.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, Anzahl der Einträge: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: insgesamt $value';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: im Schnitt $value';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: niedrigster Wert $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: höchster Wert $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return 'Quellen: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'Umsätze';

  @override
  String get lifeTextFinUpcomingTitle => 'Anstehende Zahlungen';

  @override
  String get lifeTextFinTxDetailTitle => 'Umsatz';

  @override
  String get lifeTextFinLoadError => 'Konnte nicht geladen werden.';

  @override
  String get lifeTextFinSectionsLabel => 'Bereiche';

  @override
  String get lifeTextFinRulesRow => 'Kategorie-Regeln';

  @override
  String get lifeTextFinCashflowRow => 'Cashflow';

  @override
  String get lifeTextFinRemaining => 'Übrig';

  @override
  String get lifeTextFinOver => 'Überzogen';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · übrig';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'Letzter Monat, gleicher Tag';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ $amount weniger als im letzten Monat bisher';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ $amount mehr als im letzten Monat bisher';
  }

  @override
  String get lifeTextFinNoMonthActivity =>
      'In diesem Monat gibt es noch nichts.';

  @override
  String get lifeTextFinDueTitle => 'Jetzt fällig';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title wurde erfasst.';
  }

  @override
  String get lifeTextFinGoalsSection => 'Spar- und Anlageziele';

  @override
  String get lifeTextFinNoGoals => 'Noch keine Ziele.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'Letzter Monat · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'Wochenend-Rückblick';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'Diese Woche hast du $total ausgegeben; den größten Anteil hatte $top.';
  }

  @override
  String get lifeTextFinYesterday => 'Gestern';

  @override
  String get lifeTextFinNoTxToday => 'Heute noch keine Umsätze.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'Anstehende Zahlungen · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => 'Diesen Monat stehen keine Zahlungen an.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · verbleibende Zahlungen';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Zahlungen',
      one: '1 Zahlung',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'Fällig';

  @override
  String get lifeTextFinNoPayments => 'Noch keine Zahlungen.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'Einnahmen $income · übrig $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'Diesen Monat noch keine Umsätze.';

  @override
  String get lifeTextFinBudgetImpact => 'Wirkung aufs Budget';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'Noch $amount in diesem Monat';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return 'Um $amount überzogen';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return 'Budget $month';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return 'von $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct % ausgegeben · Tag $day des Monats ($dayPct %)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat liegt $amount über dem Budget.';
  }

  @override
  String get lifeTextFinNoBudgets => 'Noch keine Budgets.';

  @override
  String get lifeTextFinMethodFlat => 'Feste Limits';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'Budgetmethode';

  @override
  String get lifeTextFinNoIncomeNote =>
      'Diesen Monat wurden keine Einnahmen erfasst; es lässt sich kein Ziel berechnen.';

  @override
  String get lifeTextFinAllAssigned => 'Alle Einnahmen sind verteilt.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'Nicht verteilt: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'Um $amount zu viel verteilt';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct % · $amount drüber';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct %';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 'W$n';
  }

  @override
  String get lifeTextFinTopMerchants => 'Am meisten';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Käufe',
      one: '1 Kauf',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return 'Wochenausgaben $cat (Diagramm)';
  }

  @override
  String get lifeTextFinNoCategoryTx =>
      'In dieser Kategorie gibt es diesen Monat keine Umsätze.';

  @override
  String get lifeTextFinTotalGoalProgress => 'Gesamtfortschritt der Ziele';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Durchschnitt von $n Zielen',
      one: 'Durchschnitt von 1 Ziel',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'Ziel erreicht.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'In diesem Tempo voraussichtlich fertig: $when';
  }

  @override
  String get lifeTextFinEtaNone =>
      'Kein Monatsbeitrag; keine Schätzung möglich.';

  @override
  String get lifeTextFinEstimatedEnd => 'Voraussichtliches Ende';

  @override
  String get lifeTextFinTargetDate => 'Zieldatum';

  @override
  String get lifeTextFinNeededPerMonth =>
      'Pro Monat nötig, um das Datum zu halten';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Vermögenswerte',
      one: '1 Vermögenswert',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'Aufteilung';

  @override
  String get lifeTextFinHoldings => 'Bestände';

  @override
  String get lifeTextFinNoAssets => 'Noch keine Vermögenswerte.';

  @override
  String get lifeTextFinShare => 'Anteil am Portfolio';

  @override
  String get lifeTextFinQuantity => 'Menge';

  @override
  String get lifeTextFinAvgCost => 'Durchschnittskosten';

  @override
  String get lifeTextFinTotalCost => 'Gesamtkosten';

  @override
  String get lifeTextFinVsCost => 'Gegenüber den Kosten';

  @override
  String get lifeTextFinPricesDelayed => 'Kurse können verzögert sein.';

  @override
  String get lifeTextFinValuesUserEntered =>
      'Die Werte beruhen auf deinen Eingaben.';

  @override
  String get lifeTextFinMonthlyTotal => 'Monatssumme (ca.)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Abos · ≈ $yearly im Jahr',
      one: '1 Abo · ≈ $yearly im Jahr',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'Noch keine Abos.';

  @override
  String get lifeTextFinDueBadge => 'Fällig';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'nächste: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/Mon.';

  @override
  String get lifeTextFinPerYear => '/Jahr';

  @override
  String get lifeTextFinanceRecordTitle => 'Finanzeintrag';

  @override
  String get lifeTextFinanceRecordTag => 'So fügst du hinzu';

  @override
  String get lifeTextFinanceRecordHow =>
      'Schreib deine Ausgabe oder Einnahme in den Chat, zum Beispiel „640 für Lebensmittel ausgegeben“. Ein Foto des Belegs fügst du im Chat mit der +-Taste hinzu.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'Unfertige Einträge';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'Ein früherer Eintrag ist vielleicht unfertig. Mach weiter, um ihn abzuschließen.';

  @override
  String get lifeTextFinanceRecordResume => 'Eintrag abschließen';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'Kategorie-Regeln';

  @override
  String get lifeTextFinanceRulesIntro =>
      'Passt ein Umsatz zu einer Regel, kommt er automatisch in diese Kategorie. Die Regeln werden der Reihe nach geprüft; die erste passende gewinnt.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active von $total Regeln sind an',
      one: '$active von 1 Regel ist an',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'Noch keine Regeln.';

  @override
  String get lifeTextFinanceRulesOpContains => 'enthält';

  @override
  String get lifeTextFinanceRulesOpEquals => 'ist gleich';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'beginnt mit';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'entfernt die Kategorie';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'Priorität $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'Cashflow';

  @override
  String get lifeTextCashflowBeta => 'Test';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'Wöchentliche Ausgaben';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'Wo. $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'Säulendiagramm der voraussichtlichen Wochenausgaben. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'Die höchsten Ausgaben werden in Woche $week erwartet: $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'Deine Sachwerte';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anstehende Aufgaben',
      one: '1 anstehende Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'Keine anstehenden Aufgaben';

  @override
  String get lifeTextAssetsEmptyNeutral => 'Noch keine Sachwerte.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'Gekauft am';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'Kaufpreis';

  @override
  String get lifeTextAssetsKvWarranty => 'Garantie endet';

  @override
  String get lifeTextAssetsKvSerial => 'Seriennr.';

  @override
  String get lifeTextAssetsKvMileage => 'Kilometerstand';

  @override
  String get lifeTextAssetsInFinance => 'In Finanzen gebucht';

  @override
  String get lifeTextAssetsNotFound => 'Sachwert nicht gefunden.';

  @override
  String get lifeTextAssetsGateTitle => 'Sachwerte hinzufügen und bearbeiten';

  @override
  String get lifeTextAssetsGateBody =>
      'Sachwerte werden auf diesem Bildschirm nicht hinzugefügt oder bearbeitet. Du siehst sie hier; bei Fragen kannst du im Chat nachfragen.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'Tägliche Werteausrichtung · heute';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'Einträge von heute';

  @override
  String get lifeTextLifeCenterEntriesEmpty => 'Keine Einträge für heute.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Ergebnisse',
      one: '1 Ergebnis',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'So werden deine Einträge geordnet.';

  @override
  String get lifeTextCatEmpty => 'Noch keine Kategorien.';

  @override
  String get lifeTextCatNoMatch => 'Keine passende Kategorie.';

  @override
  String get lifeTextCatLoadFailed =>
      'Kategorien konnten nicht geladen werden.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kategorien',
      one: '1 Kategorie',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'Kategorie nicht gefunden.';

  @override
  String get lifeTextCatDelete => 'Kategorie löschen';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d T';
  }

  @override
  String get lifeTextArchivedIntro =>
      'Archivierte Kategorien sind ausgeblendet; ihre bisherigen Einträge bleiben erhalten.';

  @override
  String get lifeTextArchivedEmpty => 'Keine archivierten Kategorien.';

  @override
  String get lifeTextTrkIntro => 'Was du verfolgst und deine Ziele.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'Angeheftet · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'Optionen';

  @override
  String get lifeTextTrkDeletedTitle => 'Gelöschte Einträge';

  @override
  String get lifeTextTrkDeletedEmpty => 'Keine gelöschten Einträge.';

  @override
  String get lifeTextTrkTarget => 'Ziel';

  @override
  String get lifeTextTrkLoadFailed => 'Einträge konnten nicht geladen werden.';

  @override
  String get lifeTextEduWeekLabel => 'Diese Woche · Lernen';

  @override
  String get lifeTextEduWeekChartLabel => 'Letzte 7 Tage · Lernminuten pro Tag';

  @override
  String get lifeTextEduWeekHint =>
      'Deine Wochensumme und die Verteilung auf die Tage entstehen hier, sobald du Lernen erfasst.';

  @override
  String get lifeTextEduTodayTitle => 'Lernen heute';

  @override
  String get lifeTextEduTodayEmpty => 'Heute wurde noch nichts gelernt.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'Heute insgesamt $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'Lernwerkzeuge';

  @override
  String get lifeTextEduNavPlan => 'Wochenplan';

  @override
  String get lifeTextEduNavAnalytics => 'Auswertung';

  @override
  String get lifeTextEduLoadError => 'Die Daten konnten nicht geladen werden.';

  @override
  String get lifeTextEduCoursesEmpty => 'Noch keine Kurse.';

  @override
  String get lifeTextEduBooksEmpty => 'Noch keine Bücher.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In Arbeit · $n Kurse',
      one: 'In Arbeit · 1 Kurs',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Lese ich · $n Bücher',
      one: 'Lese ich · 1 Buch',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'Online-Kurs';

  @override
  String get lifeTextEduTypeSelfStudy => 'Selbststudium';

  @override
  String get lifeTextEduFocusNoCourses =>
      'Es gibt noch kein Fach, dem du Fokuszeit zuordnen könntest. Füge im Chat ein Lernprotokoll mit einem Fachnamen hinzu, dann kannst du es hier auswählen.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$done von $total Runden geschafft';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'Wochenplan';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Geplantes Lernen in $n Kursen',
      one: 'Geplantes Lernen in 1 Kurs',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => 'Es ist kein Wochenplan gespeichert.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '$done gelernt von $planned geplant';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done gelernt · kein Plan für die Woche';
  }

  @override
  String get lifeTextEduReviewStudied => 'Gelernt';

  @override
  String get lifeTextEduReviewSubjects => 'Nach Fach';

  @override
  String get lifeTextEduReviewEmpty =>
      'Diese Woche wurde noch kein Lernen erfasst.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ Ziel erreicht';

  @override
  String get lifeTextEduSubjectLow => '↓ Unter der Hälfte des Ziels';

  @override
  String get lifeTextEduSubjectOnTrack => '→ Im Plan';

  @override
  String get lifeTextEduAnalyticsTitle => 'Lernauswertung';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'Letzte 30 Tage · Lernen';

  @override
  String get lifeTextEduAnalyticsByWeekday =>
      'Durchschnitt nach Wochentag (Minuten)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'Durchschnittliche Lernminuten nach Wochentag. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'Am meisten lernst du am $day, etwa $minutes Min. pro Tag.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'Verteilung nach Fach';

  @override
  String get lifeTextEduAnalyticsEmpty =>
      'In den letzten 30 Tagen wurde kein Lernen erfasst.';

  @override
  String get lifeTextEduHistoryHeatmap => 'Regelmäßigkeits-Karte';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'An $days der letzten 90 Tage gelernt; aktivster Tag: $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'Letzte Wochen';

  @override
  String get lifeTextEduHistoryRecentDays => 'Letzte Lerntage';

  @override
  String get lifeTextEduHistoryYesterday => 'Gestern';

  @override
  String get lifeTextEduHistoryEmpty => 'Noch kein Lernen erfasst.';

  @override
  String get lifeTextEduRoutineTitle => 'Wochenroutine';

  @override
  String get lifeTextEduRoutineNone => 'Keine Wochenroutine gespeichert.';

  @override
  String get lifeTextEduRoutineDayEmpty => 'Keine Blöcke für diesen Tag.';

  @override
  String get lifeTextStudyChatAdd => 'Lernprotokoll im Chat hinzufügen';

  @override
  String get lifeTextProgramDaysSection => 'Tage';

  @override
  String get lifeTextProgramLoadFailed =>
      'Das Programm konnte nicht geladen werden.';

  @override
  String get lifeTextProgramNoneTitle => 'Noch keine Programme';

  @override
  String get lifeTextProgramNoneNote => 'Es sind keine Programme verfügbar.';

  @override
  String get lifeTextProgramChatNote =>
      'Fragen zu Programmen kannst du im Chat stellen.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'Tag $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total Tage geschafft',
      one: '$done/1 Tag geschafft',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'Tag $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'Woche $week · Dein Brief';
  }

  @override
  String get lifeTextProgramStart => 'Programm starten';

  @override
  String get lifeTextProgramStartedTag => 'Gestartet';

  @override
  String get lifeTextProgramAbandon => 'Programm verlassen';

  @override
  String get lifeTextProgramTodayDone => 'Heute ist erledigt';

  @override
  String get lifeTextProgramFinishedTag => 'Abgeschlossen';

  @override
  String get lifeTextProgramStatusPending => 'ausstehend';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '„$name“ wurde gestartet.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '„$name“ wurde fortgesetzt.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '„$name“ ist pausiert. Du kannst jederzeit weitermachen.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '„$name“ wurde neu gestartet.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '„$name“ wurde beendet.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'Tag $day erledigt.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tag $day erledigt · $count Routinen hinzugefügt.',
      one: 'Tag $day erledigt · 1 Routine hinzugefügt.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'Programm verlassen?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '„$name“ wird beendet. Dein Fortschritt bleibt erhalten und du kannst neu starten.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'Verlassen';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '„$name“ ist pausiert. Wenn du weitermachst, geht es dort weiter, wo du warst.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'Das Programm ist beendet. Fragen kannst du im Chat stellen.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed Tage übersprungen',
      one: '1 Tag übersprungen',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Ziele',
      one: '1 Ziel',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly pro Monat';
  }

  @override
  String get lifeTextAssetsNearestToday => 'Das nächste ist heute';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Das nächste in $days Tagen',
      one: 'Das nächste in 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'Alle';

  @override
  String get lifeTextFinTypeTransfer => 'Umbuchung';

  @override
  String get lifeTextFinMethodZero => 'Nullbasiert';

  @override
  String get lifeTextFinanceRecordRetry => 'Erneut versuchen';

  @override
  String get lifeTextFinanceRulesOn => 'An';

  @override
  String get lifeTextAssetsDetailInfo => 'Details';

  @override
  String get lifeTextCatStateArchived => 'Archiviert';

  @override
  String get lifeTextCatEntryCount => 'Anzahl Einträge';

  @override
  String get lifeTextTrkArchived => 'Archiviert';

  @override
  String get lifeTextTrkEmptyArchived => 'Keine archivierten Messungen.';

  @override
  String get lifeTextTrkNoTarget => 'Kein Ziel';

  @override
  String get lifeTextEduRetry => 'Erneut versuchen';

  @override
  String get lifeTextEduOngoing => 'In Arbeit';

  @override
  String get lifeTextEduFinished => 'Abgeschlossen';

  @override
  String get lifeTextEduPlanCoursesLabel => 'Kurse';

  @override
  String get lifeTextEduReviewPlanned => 'Geplant';

  @override
  String get lifeTextEduAnalyticsStreak => 'Serie';

  @override
  String get lifeTextProgramActiveSection => 'In Arbeit';

  @override
  String get crisisBodyOfficial =>
      'Danke, dass du das geschrieben hast. LifeOS kann in einem Notfall nicht helfen, und dieser Text wurde nicht an die KI gesendet. Wenn du in unmittelbarer Gefahr bist, ruf die örtliche Notrufnummer an.';

  @override
  String get crisisNoCheckedLine =>
      'Für dein Land haben wir hier keine geprüfte Hilfe-Hotline. Die örtliche Notrufnummer hilft jederzeit.';

  @override
  String crisisCallLine(String name, String number) {
    return '$name anrufen: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'Quelle: $host, gelesen am $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'Notrufnummer: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'Durchschnitt: $value · Einträge: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'Niedrigster: $low · höchster: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'Summe: $value';
  }

  @override
  String get searchHealthNote =>
      'Nur deine eigenen Einträge, zusammengerechnet. Das ist keine medizinische Bewertung.';

  @override
  String crisisLinesCountry(String country) {
    return 'Diese Nummern gelten für das Land, in dem dieses Telefon zu sein scheint ($country), nach Mobilfunknetz oder Zeitzone. Wenn du woanders bist, ruf die dortige Notrufnummer an.';
  }

  @override
  String get imageTextEntry => 'Text aus einem Foto lesen';

  @override
  String get imageTextTitle => 'Text aus einem Foto';

  @override
  String get imageTextIntro =>
      'Das Foto wird auf diesem Telefon gelesen. Es wird nirgendwohin gesendet. Wenn du diesen Bildschirm verlässt, wird es gelöscht. Nichts wird gespeichert, bis du den Text selbst sendest.';

  @override
  String get imageTextUnavailable =>
      'Dieses Telefon kann noch keinen Text aus einem Foto lesen. Du kannst den Text stattdessen eintippen.';

  @override
  String get imageTextLatinOnly =>
      'Auf diesem Telefon werden nur lateinische Buchstaben (A, B, C) gelesen. Andere Schriften können als falsche Buchstaben erscheinen.';

  @override
  String get imageTextOtherLetters =>
      'Auf diesem Telefon lassen sich aus einem Foto nur lateinische Buchstaben (A, B, C) lesen, nicht die Schrift deiner Sprache. Du kannst den Text stattdessen eintippen.';

  @override
  String get imageTextFromGallery => 'Foto auswählen';

  @override
  String get imageTextFromCamera => 'Foto aufnehmen';

  @override
  String get imageTextCropHint =>
      'Zieh über das Foto, um nur einen Teil zu lesen.';

  @override
  String get imageTextReadPart => 'Diesen Teil lesen';

  @override
  String get imageTextWholePhoto => 'Ganzes Foto';

  @override
  String get imageTextNothingFound =>
      'Hier wurde kein Text gefunden. Versuch einen anderen Teil oder ein anderes Foto.';

  @override
  String get imageTextFailed =>
      'Dieses Foto konnte nicht gelesen werden. Versuch ein anderes.';

  @override
  String get imageTextCheckFigures =>
      'Prüfe die markierten Zeilen: Lesefehler stecken meist in Zahlen. Du kannst jede Zeile korrigieren.';

  @override
  String get imageTextUse => 'Diesen Text verwenden';

  @override
  String get srcImportTitle => 'Aus einer anderen App importieren';

  @override
  String get srcImportAsk => 'Aus welcher App stammt diese Datei?';

  @override
  String get srcImportAskOther => 'Keine davon';

  @override
  String get srcImportHabits =>
      'Zu welcher deiner Routinen gehört jede Gewohnheit? Eine Gewohnheit ohne Routine wird nicht importiert.';

  @override
  String get srcImportMoods =>
      'Welche Stimmung ist jede dieser Bezeichnungen? Eine Bezeichnung ohne Stimmung wird nicht importiert.';

  @override
  String get srcImportSkip => 'Nicht importieren';

  @override
  String get srcImportShowPreview => 'Vorschau zeigen';

  @override
  String get srcImportPreviewNote =>
      'Nichts wird gespeichert, bevor du Ja sagst.';

  @override
  String srcImportToAdd(int count) {
    return 'Hinzuzufügen: $count';
  }

  @override
  String srcImportKnown(int count) {
    return 'Schon vorhanden: $count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'Vielleicht schon vorhanden, unverändert gelassen: $count';
  }

  @override
  String srcImportAttachments(int count) {
    return 'Anhänge gezählt, nicht importiert: $count';
  }

  @override
  String srcImportRefused(int count) {
    return 'Nicht übernommen: $count';
  }

  @override
  String srcImportSave(int count) {
    return 'Ja, speichern ($count)';
  }

  @override
  String get srcImportNothingNew => 'Nichts Neues hinzuzufügen.';

  @override
  String srcImportSaved(int count) {
    return 'Gespeichert: $count';
  }

  @override
  String get srcImportUndo => 'Diesen ganzen Import rückgängig machen';

  @override
  String srcImportUndone(int count) {
    return 'Zurückgenommen: $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return 'Seit dem Import geändert, daher behalten: $count';
  }

  @override
  String get srcImportOtherOwner =>
      'Das Konto hat gewechselt. Nichts wurde gespeichert.';

  @override
  String get srcImportFileError =>
      'Diese Datei konnte nicht gelesen werden. Nichts wurde gespeichert.';

  @override
  String get srcImportTooLarge =>
      'Diese Datei ist zu groß für den Import. Nichts wurde gespeichert.';

  @override
  String get srcImportReasonDate => 'Datum nicht lesbar';

  @override
  String get srcImportReasonMood => 'Stimmung unbekannt';

  @override
  String get srcImportReasonValue => 'Wert unbekannt';

  @override
  String get srcImportReasonPeriod =>
      'Datum außerhalb des importierbaren Bereichs';

  @override
  String get srcImportReasonNoTarget =>
      'kein Ort zum Speichern (keine Routine gewählt oder kein Text)';

  @override
  String get srcImportReasonEarlierMood =>
      'eine frühere Stimmung desselben Tages';

  @override
  String get srcImportReasonNotMarked =>
      'von der App ausgefüllt, nicht von dir';

  @override
  String get srcImportReasonMissed => 'als verpasst markiert';

  @override
  String get srcImportReasonOther => 'nicht in lesbarer Form';

  @override
  String get srcImportReasonSameDay =>
      'eine weitere Markierung desselben Tages';

  @override
  String srcImportNotSaved(int count) {
    return 'Nicht gespeichert: $count';
  }

  @override
  String get srcImportSaveStopped =>
      'Das Speichern wurde durch einen Fehler beendet. Gespeichertes bleibt; öffne die Datei erneut, um es zu sehen.';

  @override
  String get srcImportUndoStopped =>
      'Das Rückgängigmachen wurde durch einen Fehler beendet. Versuche es erneut.';

  @override
  String get srcImportUndoOtherOwner =>
      'Das Konto hat gewechselt. Nichts wurde zurückgenommen.';

  @override
  String get srcImportNothingUndone => 'Es gab nichts zurückzunehmen.';

  @override
  String srcImportUndoOpen(int count) {
    return 'Noch nicht zurückgenommen: $count. Versuche es erneut.';
  }

  @override
  String get srcStatementName => 'Bank- oder Kartenauszug';

  @override
  String get srcStatementAccount => 'Kontoname';

  @override
  String get srcStatementAccountHint =>
      'Verwende für dieses Konto immer denselben Namen, damit seine Bewegungen in jeder Datei erkannt werden.';

  @override
  String get srcStatementSignMinus => 'Ausgaben haben ein Minus';

  @override
  String get srcStatementSignPlus =>
      'Ausgaben haben ein Plus oder kein Zeichen';

  @override
  String get srcStatementSignAllIn => 'Keine Ausgaben, alles sind Eingänge';

  @override
  String get srcStatementDayFirst => 'Tag zuerst';

  @override
  String get srcStatementMonthFirst => 'Monat zuerst';

  @override
  String get srcStatementDecimal => 'Wie schreibt diese Datei Dezimalzahlen?';

  @override
  String srcStatementTotals(String income, String expense) {
    return 'Eingang: $income · Ausgang: $expense';
  }

  @override
  String get srcStatementCheck =>
      'Prüfe Beträge und Vorzeichen, bevor du Ja sagst.';

  @override
  String get srcStatementMaybe =>
      'Diese sind vielleicht schon in deinen Einträgen. Der gespeicherte bleibt; wähle „Beide behalten“ nur, wenn es eine andere Bewegung ist.';

  @override
  String get srcImportReasonCurrency =>
      'in einer anderen Währung als dein Finanzprofil';

  @override
  String get srcImportReasonTransfer =>
      'eine Umbuchung zwischen deinen eigenen Konten';

  @override
  String get srcMonarchNote =>
      'Umbuchungen zwischen deinen eigenen Konten werden ausgelassen, wenn sie die englischen Kategorienamen von Monarch tragen.';

  @override
  String get affordTitle => 'Kann ich mir das leisten?';

  @override
  String get affordIntro =>
      'Deine eigenen Geldeinträge der letzten drei vollen Monate neben dem Preis, den du eingibst. Das ist keine Finanzberatung; du entscheidest.';

  @override
  String get affordPriceLabel => 'Preis';

  @override
  String affordPriceLine(String price) {
    return 'Dein eingegebener Preis: $price';
  }

  @override
  String get affordPriceInvalid =>
      'Gib einen Betrag ein, etwa 120 oder 120,50.';

  @override
  String get affordMoneyIn => 'Eingänge';

  @override
  String get affordMoneyOut => 'Ausgaben';

  @override
  String get affordNoRecords => 'keine Einträge';

  @override
  String get affordNothing =>
      'Deine Einträge enthalten keine zeigbaren Geldeinträge der letzten drei vollen Monate, oder der Bereich Finanzen ist aus.';

  @override
  String get weeklySupportTitle => 'Was du Woche für Woche beobachtest';

  @override
  String get weeklySupportIntro =>
      'Für alles, was du gewählt hast, deine eigenen Einträge der letzten zwei vollen Wochen nebeneinander. Keine Vorgaben, keine Ratschläge; du entscheidest, was du tust.';

  @override
  String get weeklySupportNoneChosen =>
      'Wähle, was du jede Woche beobachten möchtest.';

  @override
  String get weeklySupportNothing =>
      'In dieser Woche keine zeigbaren Einträge.';

  @override
  String get weeklySupportChoose => 'Auswahl treffen';

  @override
  String get experimentTitle => 'Dein persönliches Experiment';

  @override
  String get experimentIntro =>
      'Wähle etwas, das du einträgst, und etwas, das du misst. Die App stellt die Tage mit dem Ersten neben die anderen Tage, nur aus deinen Einträgen und nur auf diesem Telefon.';

  @override
  String get experimentStart => 'Experiment starten';

  @override
  String get experimentConditionLabel => 'Tage mit';

  @override
  String get experimentOutcomeLabel => 'Ansehen';

  @override
  String get experimentConsent =>
      'Ab heute liest die App deine Gesundheitseinträge auf diesem Telefon, um diese beiden nebeneinanderzustellen. Nichts verlässt das Telefon. Das zeigt keine Ursache und ist kein medizinischer Rat. Du kannst jederzeit aufhören; dann bleibt vom Experiment nichts gespeichert.';

  @override
  String get experimentAgree => 'Ich stimme zu';

  @override
  String experimentDaysWith(String thing) {
    return 'Tage mit $thing';
  }

  @override
  String experimentDaysWithout(String thing) {
    return 'Tage ohne $thing';
  }

  @override
  String get experimentNoCause =>
      'Das zeigt keine Ursache: nur deine Einträge nebeneinander.';

  @override
  String get experimentStop => 'Experiment beenden';

  @override
  String get experimentTooEarly =>
      'Seit dem Start ist noch kein voller Tag vergangen.';

  @override
  String get experimentNothing => 'Für diese Tage keine zeigbaren Einträge.';

  @override
  String get decisionNotWhole =>
      'Hier nicht gezeigt: Diese Einträge sind ausgeschaltet oder nicht vollständig lesbar.';

  @override
  String get stripKindAsset => 'Deine Dinge';

  @override
  String get stripKindTracker => 'Neue Messung';

  @override
  String get stripKindCategory => 'Neue Kategorie';

  @override
  String get stripKindPlan => 'Plan';

  @override
  String get stripKindFinanceRule => 'Kategorieregel';

  @override
  String get stripKindBudget => 'Budget';

  @override
  String get stripKindFinanceGoal => 'Sparziel';

  @override
  String get stripKindSubscription => 'Abo';

  @override
  String get stripKindPortfolio => 'Anlage';

  @override
  String get stripKindStudy => 'Lernen';

  @override
  String get stripKindWorkout => 'Training';

  @override
  String get stripKindMeal => 'Mahlzeit';

  @override
  String get stripKindBody => 'Körpermaß';

  @override
  String get stripKindVitals => 'Puls und Blutdruck';

  @override
  String get stripKindTask => 'Aufgabe';

  @override
  String get stripKindRoutine => 'Routine';

  @override
  String get stripKindLifePlan => 'Lebensplan';

  @override
  String get stripKindLifePlanProgress => 'Fortschritt im Plan';

  @override
  String get stripKindHabitCheck => 'Gewohnheit';

  @override
  String get stripKindJournal => 'Tagebuch';

  @override
  String get stripKindOther => 'Eintrag';

  @override
  String get stripFieldEntity => 'Verknüpft mit';

  @override
  String get stripFieldName => 'Name';

  @override
  String get stripFieldTitle => 'Titel';

  @override
  String get stripFieldCategory => 'Kategorie';

  @override
  String get stripFieldPeriod => 'Zeitraum';

  @override
  String get stripFieldNextCharge => 'Nächste Abbuchung';

  @override
  String get stripFieldPattern => 'Wörter in der Notiz';

  @override
  String get stripFieldType => 'Art';

  @override
  String get stripFieldQuantity => 'Menge';

  @override
  String get stripFieldAmountTold => 'Genannter Betrag';

  @override
  String get stripFieldRole => 'Der Betrag ist';

  @override
  String get stripFieldThing => 'Ding';

  @override
  String get stripFieldThingKind => 'Art des Dings';

  @override
  String get stripFieldBoughtOn => 'Gekauft am';

  @override
  String get stripFieldWarranty => 'Garantie bis';

  @override
  String get stripFieldReminder => 'Erinnerung';

  @override
  String get stripFieldDue => 'Fällig am';

  @override
  String get stripFieldKm => 'Bei Kilometerstand';

  @override
  String get stripFieldCadence => 'Wie oft';

  @override
  String get stripFieldTarget => 'Ziel';

  @override
  String get stripFieldUnit => 'Einheit';

  @override
  String get stripFieldMinutes => 'Minuten';

  @override
  String get stripFieldFoods => 'Speisen';

  @override
  String get stripFieldCalories => 'Kalorien';

  @override
  String get stripFieldGrams => 'Gramm';

  @override
  String get stripFieldMeal => 'Mahlzeit';

  @override
  String get stripFieldMetric => 'Messwert';

  @override
  String get stripFieldLower => 'Unterer Wert';

  @override
  String get stripFieldUpper => 'Oberer Wert';

  @override
  String get stripFieldActivity => 'Aktivität';

  @override
  String get stripFieldState => 'Status';

  @override
  String get stripFieldCloses => 'Erledigt Aufgabe';

  @override
  String get stripFieldRoutine => 'Routine';

  @override
  String get stripFieldDays => 'Tage';

  @override
  String get stripFieldHorizon => 'Zeithorizont';

  @override
  String get stripFieldPlan => 'Plan';

  @override
  String get stripFieldPercent => 'Fortschritt';

  @override
  String get stripFieldText => 'Text';

  @override
  String get stripFieldPreview => 'Vorschau';

  @override
  String get stripFieldCourse => 'Kurs oder Buch';

  @override
  String get stripFieldOther => 'Angabe';

  @override
  String get stripEntityNone => 'Keiner davon';

  @override
  String get stripEntityChoose =>
      'Mehrere deiner Einträge haben diesen Namen. Wähle einen oder keinen.';

  @override
  String get stripValueUnreadable => 'unklar';

  @override
  String get stripPeriodQuarterly => 'Alle drei Monate';

  @override
  String get stripPortfolioTypeStock => 'Aktie';

  @override
  String get stripPortfolioTypeCrypto => 'Krypto';

  @override
  String get stripPortfolioTypeGold => 'Gold';

  @override
  String get stripPortfolioRoleUnit => 'Preis pro Stück';

  @override
  String get stripPortfolioRoleTotal => 'Insgesamt bezahlt';

  @override
  String get stripPortfolioRoleValue => 'Aktueller Wert laut dir';

  @override
  String stripProblemAsked(String field) {
    return '$field fehlt noch. Tippe darauf, um es anzugeben.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field ist kein Tag. Wähle einen Tag.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field liegt nach heute. Wähle heute oder einen früheren Tag.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field muss nach heute liegen.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field ist zu lang. Kürze es.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field muss größer als null sein.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field liegt außerhalb der speicherbaren Werte. Prüfe es.';
  }

  @override
  String get stripProblemMoodRange =>
      'Die Stimmung ist eine ganze Zahl von 1 bis 5.';

  @override
  String stripProblemUnit(String field) {
    return 'Die Einheit von $field passt nicht. Prüfe sie.';
  }

  @override
  String stripProblemChoose(String field) {
    return 'Wähle $field.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field steht nicht in deinen Worten. Prüfe es.';
  }

  @override
  String get stripProblemPressureOrder =>
      'Der untere Wert muss kleiner als der obere sein.';

  @override
  String get stripAlreadySavedThatDay =>
      'An diesem Tag hast du schon so einen Eintrag gespeichert.';

  @override
  String get storyFinanceRuleExists =>
      'Diese Regel hast du bereits. Es wird nichts Neues hinzugefügt.';

  @override
  String storyAssetThingExists(String name) {
    return '$name ist schon unter deinen Dingen. Es bleibt, wie es ist; ein zweites wird nicht angelegt.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value Min.';
  }

  @override
  String stripUnitHours(String value) {
    return '$value Std.';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Schritte',
      one: '1 Schritt',
    );
    return '$_temp0';
  }

  @override
  String stripUnitCups(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Tassen',
      one: '1 Tasse',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value von 5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value S/min';
  }

  @override
  String stripUnitPercent(String value) {
    return '$value %';
  }

  @override
  String stripUnitShares(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Stück',
      one: '1 Stück',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'Person';

  @override
  String get stripEntityKindAccount => 'Konto';

  @override
  String get stripEntityKindPlace => 'Ort';

  @override
  String get stripEntityKindThing => 'Ding';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'Dieses Abo wird in $currency geführt. Eine Änderung in einer anderen Währung wird nicht gemacht, nichts wird umgerechnet.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name ist als andere Art von Anlage gespeichert. Die Art wird nicht geändert; nichts wurde gespeichert.';
  }

  @override
  String get stripCurrencyKept =>
      'Das wird in einer anderen Währung geführt. Eine Änderung in einer anderen Währung wird nicht gemacht, nichts wird umgerechnet.';

  @override
  String get storyFinanceRuleNoMovements =>
      'Deine Buchungen können hier nicht gelesen werden, daher hat diese Regel keine Vorschau. Es wird nichts gespeichert.';

  @override
  String get stripSourceBank => 'deinem Kontoauszug';

  @override
  String get stripSourceFile => 'einer importierten Datei';

  @override
  String get searchWordOther => 'Sonstiges';

  @override
  String get searchWordAssetStock => 'Aktien';

  @override
  String get searchWordAssetCrypto => 'Krypto';

  @override
  String get searchWordAssetGold => 'Gold';

  @override
  String get searchWordAssetCash => 'Bargeld';

  @override
  String get searchWordBiweekly => 'Alle zwei Wochen';

  @override
  String get searchWordQuarterly => 'Alle drei Monate';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'Pausiert';

  @override
  String get searchWordStopped => 'Beendet';

  @override
  String get searchWordCompleted => 'Abgeschlossen';

  @override
  String get searchWordStudy => 'Lernen';

  @override
  String get meaningConsentTitle =>
      'Suche nach Bedeutung über einen externen Dienst';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'Damit Einträge nach ihrer Bedeutung und nicht nur nach ihren Wörtern gefunden werden, sendet LifeOS an $recipient (Land der Verarbeitung: $country): den Text der Einträge und der im Gedächtnis gespeicherten Fakten, die die Suche lesen darf (nur die Bereiche, die du eingeschaltet hast), die Wörter, nach denen du suchst, und einen Code für dein Konto (nicht deinen Namen oder deine E-Mail). Der Dienst wandelt die Texte in Zahlen um und sendet sie zurück. Bevor du hier zustimmst, wird nichts gesendet.';
  }

  @override
  String get meaningConsentHealth =>
      'Diese Texte können Gesundheitsangaben enthalten. Mit deiner Zustimmung willigst du ausdrücklich in diese Übermittlung ein. Sie ist von allen anderen Berechtigungen getrennt, und ein Nein ändert sonst nichts.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient nutzt die Texte nur, um diese Zahlen zu erstellen, und für nichts anderes. Der Dienst behält sie nicht länger als für die Antwort nötig und löscht alles, was er für dein Konto hält, spätestens 30 Tage nach deinem Widerruf. Auf diesem Telefon werden die Zahlen nur gehalten, solange die App läuft.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'Du kannst jederzeit widerrufen. Die Suche nutzt dann nur noch Wörter, die Zahlen auf diesem Telefon werden gelöscht und $recipient wird gebeten, alles zu löschen, was für dein Konto gespeichert ist.';
  }

  @override
  String get meaningConsentOn => 'Erlaubt';

  @override
  String get meaningConsentOff => 'Nicht erlaubt';

  @override
  String get meaningConsentGrant => 'Ich stimme zu';

  @override
  String get meaningConsentWithdraw => 'Widerrufen';

  @override
  String get meaningConsentFailed =>
      'Speichern nicht möglich. Deine Wahl ist unverändert.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'Widerrufen. $recipient hat die Löschung noch nicht bestätigt; LifeOS fragt jedes Mal erneut, wenn du diese Seite öffnest.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return '$value auch anderen Einträgen mit den Wörtern „$words“ geben?';
  }

  @override
  String get correctionLearnOnce => 'Nur dieses Mal';

  @override
  String get correctionLearnAlways => 'Immer';

  @override
  String get correctionLearnPreviewTitle => 'Bevor sich etwas ändert';

  @override
  String get correctionLearnPreviewSub =>
      'Diese gespeicherten Einträge haben dieselben Wörter. Entferne das Häkchen bei denen, die bleiben sollen. Jede Änderung lässt sich im Verlauf einzeln rückgängig machen.';

  @override
  String get correctionLearnPreviewNone =>
      'Kein anderer gespeicherter Eintrag würde sich ändern. Die Regel gilt für das, was du ab jetzt erzählst.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'Jetzt: $from · neu: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'Eine Regel für dieselben Wörter gibt schon $value. Nimm sie zuerst zurück.';
  }

  @override
  String get correctionLearnTakeBackOld => 'Diese Regel zurücknehmen';

  @override
  String get correctionLearnApply => 'Regel behalten';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'Regel behalten. Geändert: $changed · unverändert gelassen: $left';
  }

  @override
  String get correctionLearnNotKept =>
      'Die Regel wurde nicht behalten. Nichts wurde geändert.';

  @override
  String get correctionRulesTitle => 'Aus deinen Korrekturen gelernt';

  @override
  String get correctionRulesEmpty =>
      'Noch keine Regel. Nach einer Korrektur kannst du „Immer“ wählen.';

  @override
  String correctionRulesRule(String words, String value) {
    return '„$words“: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'Zurückgenommen';

  @override
  String get correctionRulesWithdraw => 'Zurücknehmen';

  @override
  String get correctionRulesWithdrawAsk =>
      'Diese Regel zurücknehmen? Sie ändert ab jetzt nichts mehr.';

  @override
  String get correctionRulesWithdrawUndo =>
      'Zurücknehmen und ihre Änderungen rückgängig machen';

  @override
  String get correctionRulesWithdrawKeep => 'Zurücknehmen, Änderungen behalten';

  @override
  String get correctionRulesErase => 'Löschen';

  @override
  String get correctionRulesEraseAsk =>
      'Diese Regel vom Telefon löschen? Was sie geändert hat, bleibt, wie es ist.';

  @override
  String correctionRulesLeft(int count) {
    return 'Seitdem erneut geändert, unverändert gelassen: $count';
  }

  @override
  String get correctionLearnWords =>
      'Die Regel gilt für Einträge mit all diesen Wörtern (tippe eins an, um es wegzulassen):';

  @override
  String get countryNameAT => 'Österreich';

  @override
  String get countryNameBE => 'Belgien';

  @override
  String get countryNameBG => 'Bulgarien';

  @override
  String get countryNameHR => 'Kroatien';

  @override
  String get countryNameCY => 'Zypern';

  @override
  String get countryNameCZ => 'Tschechien';

  @override
  String get countryNameDK => 'Dänemark';

  @override
  String get countryNameEE => 'Estland';

  @override
  String get countryNameFI => 'Finnland';

  @override
  String get countryNameFR => 'Frankreich';

  @override
  String get countryNameDE => 'Deutschland';

  @override
  String get countryNameGR => 'Griechenland';

  @override
  String get countryNameHU => 'Ungarn';

  @override
  String get countryNameIE => 'Irland';

  @override
  String get countryNameIT => 'Italien';

  @override
  String get countryNameLV => 'Lettland';

  @override
  String get countryNameLT => 'Litauen';

  @override
  String get countryNameLU => 'Luxemburg';

  @override
  String get countryNameMT => 'Malta';

  @override
  String get countryNameNL => 'Niederlande';

  @override
  String get countryNamePL => 'Polen';

  @override
  String get countryNamePT => 'Portugal';

  @override
  String get countryNameRO => 'Rumänien';

  @override
  String get countryNameSK => 'Slowakei';

  @override
  String get countryNameSI => 'Slowenien';

  @override
  String get countryNameES => 'Spanien';

  @override
  String get countryNameSE => 'Schweden';

  @override
  String get countryNameUS => 'Vereinigte Staaten';

  @override
  String get countryNameGB => 'Vereinigtes Königreich';

  @override
  String get countryNameBR => 'Brasilien';

  @override
  String get countryNameJP => 'Japan';

  @override
  String get countryNameKR => 'Südkorea';

  @override
  String get countryNameTR => 'Türkei';

  @override
  String get healthReadTypes => 'Was gelesen wird';

  @override
  String get healthTypeSleep => 'Schlaf';

  @override
  String get healthTypeWorkout => 'Trainings';

  @override
  String get healthTypeSteps => 'Schritte';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'letzte $count Tage',
      one: 'letzter $count Tag',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return 'Gelesen wird: $what, $period.';
  }

  @override
  String get healthReadNothing => 'Wähle mindestens eine Art.';

  @override
  String get healthPausedNote =>
      'Pausiert: Nichts wird gelesen, bis du „Jetzt lesen“ wählst.';

  @override
  String get healthReadCancelled =>
      'Lesen abgebrochen. Nichts davon wurde behalten.';

  @override
  String get healthForgetTitle => 'Diese Quelle vergessen?';

  @override
  String get healthForgetStays =>
      'Bleibt: die Einträge, die du schon gespeichert hast.';

  @override
  String get healthForgetGoes =>
      'Wird entfernt: die Verbindung, ihre Markierungen, deine Wahl von Arten und Zeitraum und was dieser Bildschirm gelesen, aber nicht gespeichert hat.';

  @override
  String get healthForgetSystem =>
      'Den Zugriff, den du im System erlaubt hast, kannst du nur in den Systemeinstellungen zurücknehmen.';

  @override
  String chatEntryFrom(String area) {
    return 'Aus dem Bereich $area';
  }

  @override
  String get chatEntryHide => 'Ausblenden';

  @override
  String get chatEntryExampleHealth =>
      'Zum Beispiel: 7 Stunden geschlafen, 2 Liter Wasser getrunken';

  @override
  String get chatEntryExampleFinance =>
      'Zum Beispiel: 40 fürs Mittagessen ausgegeben';

  @override
  String get chatEntryExampleEducation =>
      'Zum Beispiel: 30 Minuten Englisch gelernt';

  @override
  String get chatEntryExampleLife =>
      'Zum Beispiel: morgens laufen gewesen, Freitag Mama anrufen';

  @override
  String get chatEntryExampleVehicle =>
      'Zum Beispiel: Auto heute bei 45.000 km gewartet';

  @override
  String get rk1WroteDown => 'Ich habe ihn notiert';

  @override
  String get rk1Field => 'Wiederherstellungscode';

  @override
  String get rk1Check => 'Code prüfen';

  @override
  String get rk1ShowAgain => 'Code noch einmal zeigen';

  @override
  String get rk1Hidden =>
      'Der Code ist verborgen, solange LifeOS im Hintergrund ist.';

  @override
  String get rk1NotWritten =>
      'Der neue Code wurde nicht gespeichert. Versuche es erneut. Bis er gespeichert ist, bewahre jeden bisherigen Code auf.';

  @override
  String get syncKeysRowTitle =>
      'Schlüssel für verschlüsselte Synchronisierung';

  @override
  String get syncKeysRowSub =>
      'Wiederherstellungscode, deine Telefone, der Weg zurück';

  @override
  String get syncKeysTitle => 'Verschlüsselte Synchronisierung';

  @override
  String get syncKeysSignedOut =>
      'Die verschlüsselte Synchronisierung ist für dieses Konto auf diesem Telefon nicht aktiv.';

  @override
  String get syncKeysStartRowSub =>
      'Auf diesem Telefon aus. Hier startest du sie';

  @override
  String get syncKeysStartsWithCode =>
      'Die verschlüsselte Synchronisierung ist auf diesem Telefon aus. Sie startet hier von selbst, sobald du deinen Wiederherstellungscode erstellt hast. Was synchronisiert wird, verlässt dieses Telefon verschlüsselt.';

  @override
  String get syncKeysStartsWithPairing =>
      'Die verschlüsselte Synchronisierung ist auf diesem Telefon aus. Sie startet hier von selbst, sobald dieses Telefon bestätigt ist oder dein Wiederherstellungscode deine Daten öffnet.';

  @override
  String get syncKeysSignInAgain =>
      'Melde dich zu deiner Sicherheit erneut bei deinem Konto an und versuche es dann noch einmal.';

  @override
  String get syncKeysFailed =>
      'Das hat nicht geklappt. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get syncKeysTryAgain => 'Erneut versuchen';

  @override
  String get syncKeysCancel => 'Abbrechen';

  @override
  String get syncKeysCodeNoMatch =>
      'Dieser Code öffnet die synchronisierten Daten dieses Kontos nicht. Prüfe ihn und versuche es erneut.';

  @override
  String get syncKeysSignInNeeded =>
      'Auf einem neuen Telefon meldest du dich zuerst bei diesem Konto an, dann gibst du den Code ein. Der Code allein reicht nicht.';

  @override
  String get syncKeysSignInApple =>
      'Dieses Konto hat kein Passwort: Es meldet sich mit Apple an. Auf einem neuen Telefon meldest du dich zuerst mit demselben Apple-Konto an, dann gibst du den Code ein.';

  @override
  String get syncKeysSignInGoogle =>
      'Dieses Konto hat kein Passwort: Es meldet sich mit Google an. Auf einem neuen Telefon meldest du dich zuerst mit demselben Google-Konto an, dann gibst du den Code ein.';

  @override
  String syncKeysStartedOver(String date) {
    return 'Deine verschlüsselte Synchronisierung wurde am $date neu begonnen. Was davor synchronisiert wurde, lässt sich auf Telefonen, die seitdem eingerichtet wurden, nicht öffnen.';
  }

  @override
  String get syncKeysOwed =>
      'Deine Schlüssel haben sich geändert. Erstelle jetzt einen neuen Wiederherstellungscode, damit du immer wieder an deine Daten kommst.';

  @override
  String get syncKeysNoCode =>
      'Du hast noch keinen Wiederherstellungscode. Erstelle jetzt einen, damit du deine Daten auf einem neuen Telefon öffnen kannst.';

  @override
  String get syncKeysReady =>
      'Dieses Telefon synchronisiert verschlüsselt. Nur deine Telefone oder dein Wiederherstellungscode zusammen mit deinem Konto können deine Daten öffnen.';

  @override
  String get syncKeysNewCode => 'Neuen Wiederherstellungscode erstellen';

  @override
  String get syncKeysAddPhone => 'Telefon hinzufügen';

  @override
  String get syncKeysCodeSeen => 'Jemand könnte meinen Code gesehen haben';

  @override
  String get syncKeysRemoveOthers => 'Alle anderen Telefone entfernen';

  @override
  String get syncKeysRemoveOthersBody =>
      'Alle deine anderen Telefone synchronisieren nicht mehr und können nicht lesen, was du ab jetzt hinzufügst. Was sie schon haben, bleibt auf ihnen. Eventuell musst du dich erneut anmelden, danach erstellst du einen neuen Wiederherstellungscode.';

  @override
  String get syncKeysRemoveOthersYes => 'Entfernen';

  @override
  String get syncKeysOlderStays =>
      'Was vor diesem Schritt synchronisiert wurde, lässt sich weiterhin auf deinen Telefonen öffnen, die es hatten, und mit deinem neuen Wiederherstellungscode.';

  @override
  String get syncKeysPairThis =>
      'Dieses Telefon auf meinem anderen Telefon bestätigen';

  @override
  String get syncKeysEnterCode => 'Wiederherstellungscode eingeben';

  @override
  String get syncKeysEnterCodeBody =>
      'Gib den Wiederherstellungscode ein, den du notiert hast. Er wird geprüft, bevor etwas auf diesem Telefon gespeichert wird.';

  @override
  String get syncKeysOpen => 'Meine Daten öffnen';

  @override
  String get syncKeysOpened =>
      'Deine synchronisierten Daten lassen sich auf diesem Telefon wieder öffnen.';

  @override
  String get syncKeysOpenedOlder =>
      'Dein Code hat einen Teil deiner Daten geöffnet: das, was synchronisiert wurde, bevor sich deine Schlüssel geändert haben, nachdem dieser Code erstellt wurde. Für den Rest bestätige dieses Telefon auf einem anderen deiner Telefone. Hast du keins, geh zurück zu den anderen Wegen.';

  @override
  String get syncKeysTakeBack => 'Mein Konto zurückholen';

  @override
  String get syncKeysTakeBackBody =>
      'Dieses Telefon hat deine Schlüssel von vor dem Neubeginn. Beim Zurückholen werden sie wieder die Schlüssel deines Kontos. Alle deine anderen Telefone synchronisieren nicht mehr, bis du sie wieder bestätigst, und was die nach dem Neubeginn eingerichteten Telefone seitdem synchronisiert haben, lässt sich hier nicht öffnen. Eventuell musst du dich erneut anmelden, danach erstellst du einen neuen Wiederherstellungscode.';

  @override
  String get syncKeysTakeBackNo =>
      'Dieses Telefon kann dein Konto nicht zurückholen. Nutze ein anderes deiner Telefone, das vorher synchronisiert hat, oder deinen Wiederherstellungscode.';

  @override
  String get syncKeysStartOver => 'Neu beginnen';

  @override
  String get syncKeysStartOverFirst =>
      'Hast du noch deinen Wiederherstellungscode oder ein anderes Telefon mit deinen Daten? Versuche das zuerst; damit lassen sich deine Daten vielleicht öffnen, ohne neu zu beginnen.';

  @override
  String get syncKeysStartOverBody =>
      'Wenn du neu beginnst, bleibt alles bisher Synchronisierte verschlossen: Es lässt sich auf diesem Telefon nicht öffnen, und niemand kann es für dich öffnen, auch wir nicht. Die Daten auf diesem Telefon bleiben erhalten. Deine anderen Telefone synchronisieren nicht mehr, bis du sie wieder bestätigst.';

  @override
  String get syncKeysStartOverAgree =>
      'Ich verstehe, dass meine früher synchronisierten Daten hier nicht geöffnet werden können.';

  @override
  String get syncKeysStartedOverDone =>
      'Synchronisierung neu begonnen. Erstelle jetzt einen neuen Wiederherstellungscode.';

  @override
  String get syncKeysSetAside => 'Den Schlüssel meines Kontos verwenden';

  @override
  String get syncKeysSetAsideBody =>
      'Der Schlüssel dieses Telefons wird beiseitegelegt, nicht gelöscht. Bestätige dann dieses Telefon auf einem anderen deiner Telefone oder gib deinen Wiederherstellungscode ein.';

  @override
  String get syncKeysPairWaiting =>
      'Öffne auf einem Telefon, das schon synchronisiert, Einstellungen, Schlüssel für verschlüsselte Synchronisierung, Telefon hinzufügen. Lass diesen Bildschirm geöffnet.';

  @override
  String get syncKeysPairCompare =>
      'Dein anderes Telefon zeigt jetzt einen Code. Sag dort nur Ja, wenn er derselbe ist wie dieser:';

  @override
  String get syncKeysPaired =>
      'Dieses Telefon öffnet jetzt deine synchronisierten Daten.';

  @override
  String get syncKeysAddWaiting =>
      'Warten auf das neue Telefon. Lass diesen Bildschirm geöffnet.';

  @override
  String get syncKeysAddNone =>
      'Gerade fragt kein Telefon an. Melde dich auf dem neuen Telefon an und wähle „Dieses Telefon auf meinem anderen Telefon bestätigen“.';

  @override
  String get syncKeysAddWho =>
      'Diese Telefone möchten deine synchronisierten Daten öffnen. Wähle eines nur, wenn du es gerade selbst angefragt hast, auf einem Telefon, das du in der Hand hältst:';

  @override
  String get syncKeysLookAgain => 'Erneut nachsehen';

  @override
  String get syncKeysSameCode => 'Gleicher Code, Telefon hinzufügen';

  @override
  String get syncKeysNotSame => 'Die Codes sind verschieden';

  @override
  String get syncKeysAdded =>
      'Das neue Telefon wurde hinzugefügt. Es synchronisiert ab jetzt.';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '„$device“ möchte deine synchronisierten Daten öffnen. Sag nur Ja, wenn du es gerade selbst angefragt hast, auf einem Telefon, das du in der Hand hältst, und es denselben Code zeigt: $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      'Wenn du das nicht warst, ändere dein Passwort und bestätige kein Telefon, das du nicht kennst.';

  @override
  String get syncKeysNotYouApple =>
      'Wenn du das nicht warst, sichere dein Apple-Konto, zum Beispiel mit einem neuen Passwort dort, und bestätige kein Telefon, das du nicht kennst.';

  @override
  String get syncKeysNotYouGoogle =>
      'Wenn du das nicht warst, sichere dein Google-Konto, zum Beispiel mit einem neuen Passwort dort, und bestätige kein Telefon, das du nicht kennst.';

  @override
  String get syncKeysNotYouOther =>
      'Wenn du das nicht warst, sichere die Art, wie du dich anmeldest, und bestätige kein Telefon, das du nicht kennst.';

  @override
  String get syncKeysStartOverNotNeeded =>
      'Dieses Telefon öffnet deine synchronisierten Daten bereits. Nichts muss neu beginnen.';

  @override
  String get syncKeysStartOverNothing =>
      'Es gibt noch keine verschlüsselte Synchronisierung, die neu beginnen könnte.';

  @override
  String get syncKeysStartOverRaced =>
      'Ein anderes Telefon hat im selben Moment deine Schlüssel geändert. Hier wurde nichts geändert. Geh zurück und sieh erneut nach.';

  @override
  String get syncKeysStartOverOlderBody =>
      'Dieses Telefon öffnet noch, was synchronisiert wurde, solange es in Gebrauch war. Wenn du neu beginnst, bleibt verschlossen, was deine anderen Telefone synchronisiert haben, nachdem dieses Telefon aufgehört hat zu synchronisieren: Es lässt sich auf diesem Telefon nicht öffnen, und niemand kann es für dich öffnen, auch wir nicht. Deine anderen Telefone synchronisieren nicht mehr, bis du sie wieder bestätigst.';

  @override
  String get syncKeysStartOverOlderAgree =>
      'Ich verstehe, dass Daten, die meine anderen Telefone später synchronisiert haben, hier nicht geöffnet werden können.';

  @override
  String get syncKeysPairDiffer =>
      'Wenn die Codes nicht gleich sind, bestätige auf dem anderen Telefon nichts und beginne hier von vorn.';

  @override
  String get syncKeysStartAgain => 'Von vorn beginnen';

  @override
  String get syncKeysNotSameNext =>
      'Tippe auf dem neuen Telefon auf „Von vorn beginnen“ und wähle es dann hier noch einmal.';

  @override
  String get syncKeysChanged =>
      'Dein Konto oder dieses Telefon hat sich inzwischen geändert. Sieh erneut nach, bevor du es noch einmal versuchst.';

  @override
  String get searchClearTooltip => 'Suche löschen';

  @override
  String get zReportPhotoRemove => 'Foto entfernen';

  @override
  String get healthReadNoneHere =>
      'Dieses Telefon kann keine dieser Arten von Gesundheitsdaten liefern.';

  @override
  String get startSimpleIntro =>
      'Erzähl im Chat von deinem Tag. Je mehr du die App nutzt, desto mehr erscheint hier.';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Bereiche erscheinen hier, wenn du sie nutzt',
      one: '1 weiterer Bereich erscheint hier, wenn du ihn nutzt',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'Vollständigen Startbildschirm zeigen';

  @override
  String get startShowSimple => 'Einfacheren Startbildschirm nutzen';

  @override
  String get correctionValueGone => 'ein Eintrag, den es nicht mehr gibt';

  @override
  String get ritualTitleMorning => 'Dein Morgen';

  @override
  String get ritualTitleEvening => 'Dein Abend';

  @override
  String get ritualCardStart =>
      'Ein paar kurze Fragen, eine pro Bereich, den du nutzt.';

  @override
  String get ritualCardContinue => 'Mach dort weiter, wo du aufgehört hast.';

  @override
  String get ritualQuestionSleep => 'Wie hast du geschlafen?';

  @override
  String get ritualQuestionIntention => 'Was ist dir heute am wichtigsten?';

  @override
  String get ritualQuestionMood => 'Wie fühlst du dich heute Abend?';

  @override
  String get ritualQuestionSpend => 'Etwas ausgegeben oder bezahlt?';

  @override
  String get ritualQuestionLearn =>
      'Etwas gelernt oder möchtest du etwas lernen?';

  @override
  String get ritualQuestionDone => 'Was hast du heute erledigt?';

  @override
  String get ritualQuestionVehicle =>
      'Etwas zu deinem Fahrzeug, etwa Tanken oder Wartung?';

  @override
  String get ritualQuestionOpen => 'Möchtest du etwas notieren?';

  @override
  String ritualStep(int current, int total) {
    return 'Frage $current von $total';
  }

  @override
  String get ritualAnswerHint => 'Deine Antwort';

  @override
  String get ritualSend => 'Senden';

  @override
  String get ritualSkip => 'Überspringen';

  @override
  String get ritualNotToday => 'Heute nicht';

  @override
  String get ritualDoneMorning => 'Das war es für heute Morgen.';

  @override
  String get ritualDoneEvening => 'Das war es für heute Abend.';

  @override
  String get ritualNothingTaken =>
      'Hier gibt es nichts zu speichern. Du kannst es jederzeit im Chat erzählen.';

  @override
  String get ritualSettled => 'Im Moment gibt es nichts weiter zu fragen.';

  @override
  String get ritualSkipped => 'In Ordnung. Bis zum nächsten Mal.';

  @override
  String get ritualIsOff => 'Die Morgen- und Abendfragen sind ausgeschaltet.';

  @override
  String get ritualEnded =>
      'Dieses Ritual wurde vor einer Weile geöffnet und nimmt keine Antworten mehr an.';

  @override
  String get ritualOtherAccount =>
      'Jetzt ist ein anderes Konto angemeldet, daher wird hier nichts gespeichert.';

  @override
  String ritualDayNote(String day) {
    return 'Diese Antworten gehören zum $day.';
  }

  @override
  String get ritualTurnOff => 'Ausschalten';

  @override
  String get ritualTurnOn => 'Einschalten';

  @override
  String get ritualOffSaid =>
      'Die Morgen- und Abendfragen sind aus. Du kannst sie in den Einstellungen wieder einschalten.';

  @override
  String get ritualChoiceNotKept =>
      'Diese Wahl konnte nicht gespeichert werden. Bitte versuch es noch einmal.';

  @override
  String get ritualBackToToday => 'Zurück zu Heute';

  @override
  String get ritualSettingsTitle => 'Morgen- und Abendfragen';

  @override
  String get ritualSettingsSub =>
      'Morgens und abends ein paar kurze Fragen unter Heute. Überspringen ist immer in Ordnung.';

  @override
  String get settingsNoticesTitle => 'Benachrichtigungen';

  @override
  String get settingsNoticesSub =>
      'Erinnerungen, die du einstellst, kommen zu ihrer Zeit. Von sich aus schreibt LifeOS höchstens dreimal pro Woche und nicht nachts. Aus: Es kommt nichts.';

  @override
  String get settingsNoticesBlocked =>
      'Dein Telefon erlaubt keine Benachrichtigungen von LifeOS. Das kannst du in den Telefoneinstellungen ändern.';

  @override
  String get startShowRiver => 'Tagesfluss zeigen';

  @override
  String get healthNeedsSignIn =>
      'Melde dich zuerst an. Die Erlaubnis für Gesundheitsdaten gehört zu deinem Konto; ohne Konto wird nichts gefragt und nichts gelesen.';

  @override
  String healthNeedsPermission(String source) {
    return 'Erlaube zuerst Gesundheitsdaten in LifeOS. Danach fragt $source, was gelesen werden darf.';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source funktioniert auf diesem Telefon nicht. Du kannst LifeOS trotzdem von deinem Schlaf und deinen Trainings erzählen.';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source ist nicht installiert oder braucht ein Update. Erledige das zuerst und versuche es dann erneut.';
  }

  @override
  String get healthStoreGet => 'Store öffnen';

  @override
  String healthSheetFailed(String source) {
    return 'Der Berechtigungsbildschirm von $source wurde nicht geöffnet. Es wurde nichts gelesen.';
  }

  @override
  String get importPickerFailed =>
      'Das Dateifenster oder die Datei konnte nicht geöffnet werden. Es wurde nichts geändert. Versuche es erneut oder wähle eine andere Datei.';

  @override
  String get confirmSwitchTitle => 'Vor dem Speichern fragen';

  @override
  String get confirmSwitchSub =>
      'Wenn aus, wird eine eindeutige neue Ausgabe, die du im Chat schreibst, sofort gespeichert, als „Ohne Nachfrage gespeichert“ markiert und lässt sich rückgängig machen. Bei allem anderen wird weiter gefragt.';

  @override
  String get confirmSwitchCardOff =>
      'Eindeutige Ausgaben ohne Nachfrage speichern';

  @override
  String get confirmSwitchCardOn => 'Vor dem Speichern wieder fragen';

  @override
  String get confirmSwitchSaidOff =>
      'Ab jetzt speichere ich eine eindeutige neue Ausgabe ohne Nachfrage. Du kannst sie rückgängig machen, bei allem anderen frage ich weiter. Zum Zurückstellen schreibe „frag vor dem Speichern“.';

  @override
  String get confirmSwitchSaidOn => 'Ich frage vor dem Speichern.';

  @override
  String get openChoiceTitle => 'Eine Auswahl steht aus';

  @override
  String openChoiceLastCommon(String value) {
    return 'Letzter gemeinsamer Wert: $value';
  }

  @override
  String get openChoiceNoCommon => 'Noch kein gemeinsamer Wert';

  @override
  String get openChoiceKeepBoth => 'Beide behalten';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bei $count Einträgen steht eine Auswahl aus',
      one: 'Bei $count Eintrag steht eine Auswahl aus',
    );
    return '$_temp0; die Summe nutzt den letzten gemeinsamen Wert';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge sind nicht in der Summe',
      one: '$count Eintrag ist nicht in der Summe',
    );
    return '$_temp0: kein gemeinsamer Wert';
  }

  @override
  String get recordFieldDirection => 'Richtung';

  @override
  String get recordFieldTxType => 'Art der Buchung';

  @override
  String get recordFieldAvgPrice => 'Durchschnittspreis';

  @override
  String get recordFieldOdometerKm => 'Kilometerstand (km)';

  @override
  String get recordFieldEnergyKwh => 'Energie (kWh)';

  @override
  String get recordFieldSets => 'Sätze';

  @override
  String get recordFieldReps => 'Wiederholungen';

  @override
  String get recordFieldAvgHeartRate => 'Durchschnittlicher Puls';

  @override
  String get recordFieldMaxHeartRate => 'Höchster Puls';

  @override
  String get recordFieldHrZoneMinutes => 'Minuten je Pulszone';

  @override
  String get recordFieldDistanceKm => 'Strecke (km)';

  @override
  String get recordFieldZoneMinutes => 'Minuten je Zone';

  @override
  String get recordFieldSodiumMg => 'Natrium (mg)';

  @override
  String get recordFieldPotassiumMg => 'Kalium (mg)';

  @override
  String get recordFieldMagnesiumMg => 'Magnesium (mg)';

  @override
  String get recordFieldOmega3G => 'Omega-3 (g)';

  @override
  String get recordFieldIronMg => 'Eisen (mg)';

  @override
  String get recordFieldVitB12Mcg => 'Vitamin B12 (µg)';

  @override
  String get recordFieldVitDIu => 'Vitamin D (IE)';

  @override
  String get recordFieldZincMg => 'Zink (mg)';

  @override
  String get recordFieldGlycemicLoad => 'Glykämische Last';

  @override
  String get recordFieldPortionGrams => 'Portion (g)';

  @override
  String get recordFieldLeftArmCm => 'Linker Arm (cm)';

  @override
  String get recordFieldRightArmCm => 'Rechter Arm (cm)';

  @override
  String get recordFieldLeftThighCm => 'Linker Oberschenkel (cm)';

  @override
  String get recordFieldRightThighCm => 'Rechter Oberschenkel (cm)';

  @override
  String get recordFieldLeftCalfCm => 'Linke Wade (cm)';

  @override
  String get recordFieldRightCalfCm => 'Rechte Wade (cm)';

  @override
  String get recordFieldShouldersCm => 'Schultern (cm)';

  @override
  String get recordFieldLabName => 'Labor';

  @override
  String get recordFieldBurnoutScore => 'Burnout-Wert';

  @override
  String get recordFieldMentalClarity => 'Geistige Klarheit';

  @override
  String get recordFieldDeepWorkHours => 'Konzentrierte Arbeit (Stunden)';

  @override
  String get recordFieldBreathworkMinutes => 'Atemübungen (Min.)';

  @override
  String get recordFieldIntakeTiming => 'Einnahmezeit';

  @override
  String get recordFieldScheduledTimes => 'Geplante Uhrzeiten';

  @override
  String get recordFieldIsCyclic => 'Einnahme in Zyklen';

  @override
  String get recordFieldCycleDaysOn => 'Tage mit Einnahme';

  @override
  String get recordFieldCycleDaysOff => 'Tage Pause';

  @override
  String get recordFieldScheduledTime => 'Geplante Uhrzeit';

  @override
  String get recordFieldIsTaken => 'Eingenommen';

  @override
  String get recordFieldCompletedDaysJson => 'Erledigte Tage';

  @override
  String get recordFieldScore => 'Wert';
}
