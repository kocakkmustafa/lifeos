// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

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
  String get retry => 'Wiederholen';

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
      'LifeOS ist ein Werkzeug zur Erfassung persönlicher Gesundheitsdaten. Die App ist nicht dafür vorgesehen, Krankheiten zu diagnostizieren, zu behandeln oder medizinische Ratschläge zu geben. Die Daten und Erkenntnisse ersetzen keinen qualifizierten Arzt oder Therapeuten.\n\nTreffe keine Gesundheitsentscheidungen ausschließlich auf Basis von LifeOS-Daten. Konsultiere vor der Änderung von Medikamenten oder Therapien stets eine medizinische Fachkraft.\n\nWähle im Notfall sofort die örtliche Notrufnummer.\n\nMit der Nutzung von LifeOS akzeptierst du diesen Haftungsausschluss.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'Ich habe den Haftungsausschluss gelesen und akzeptiere ihn';

  @override
  String get medicalDisclaimerAcceptButton => 'Weiter';

  @override
  String get medicalDisclaimerCloseButton => 'Schließen';

  @override
  String get close => 'Schließen';

  @override
  String get restorePurchases => 'Wiederherstellen';

  @override
  String get restoreCompleted => 'Wiederherstellung abgeschlossen.';

  @override
  String get subscriptionActivated => 'Dein Abonnement ist jetzt aktiv.';

  @override
  String get addVehicle => 'Fahrzeug hinzufügen';

  @override
  String get invalidNumber => 'Bitte eine gültige Zahl eingeben';

  @override
  String get biologicalAge => 'Biologisches Alter';

  @override
  String get brainTopBarLabel => 'Gehirn';

  @override
  String get brainCrossPatternsHero => 'Übergreifende Muster.';

  @override
  String brainInsightsLoadError(Object error) {
    return 'Erkenntnisse konnten nicht geladen werden: $error';
  }

  @override
  String get brainAskSectionLabel => 'DAS GEHIRN FRAGEN';

  @override
  String get brainAskHelper =>
      'Stell eine Frage auf Basis deiner eigenen Lebensdaten – z. B. \"Was mache ich an den Tagen, an denen ich am besten schlafe?\"';

  @override
  String get brainAskThinking => 'Gehirn denkt nach …';

  @override
  String get brainAskButton => 'Gehirn fragen';

  @override
  String get brainDisclaimerShort =>
      'Vorschläge dienen nur zur Information; keine Diagnose- oder Anlageberatung.';

  @override
  String get brainInsightsEmpty =>
      'Noch keine Muster — das Gehirn braucht mindestens 5 Tage überlappende Daten.\nErfasse dieselben zwei Dinge (z. B. Stimmung + Schlaf) 5 Tage lang, und deine erste bereichsübergreifende Verbindung erscheint hier.';

  @override
  String get brainInsightsEmptyCta => 'Mit einer Vorlage starten';

  @override
  String get brainInsightActionCta => 'Daraus eine Routine machen';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'Ich habe $total Zusammenhänge erfasst – $strong starke Signale. Welchen möchtest du dir ansehen?';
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
  String get brainInsightsLast90Days => 'LETZTE 90 TAGE';

  @override
  String get brainNoStrongInFilter => 'Keine starken Muster in diesem Filter.';

  @override
  String get brainCorrelationFootnote =>
      'Muster sind Korrelationen. Stärke ≥ 0,7 belastbar · 0,5–0,7 möglich. Sie implizieren keine Kausalität – es sind Signale, die sich gemeinsam verändern.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Wenn \"$a\" steigt, neigt auch \"$b\" dazu zu steigen.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Wenn \"$a\" steigt, neigt \"$b\" dazu zu sinken.';
  }

  @override
  String get brainInsightStrengthLabel => 'Stärke';

  @override
  String brainInsightDetailMeasured(Object note, Object n, Object r) {
    return '$note\nÜber $n gemeinsame Tage gemessen (r = $r).';
  }

  @override
  String get brainInsightHideWrong => 'Falsch · ausblenden';

  @override
  String get brainMiniChartInsufficient => 'unzureichende Daten';

  @override
  String get brainAskFieldHint => 'Stell deinem Gehirn eine Frage …';

  @override
  String get brainAnswerNeedsModel =>
      'Der Chat benötigt ein KI-Modell auf dem Gerät (Einstellungen → \"Gehirn-KI herunterladen\"). Bis dahin zeigen die Muster oben die Zusammenhänge aus deinen Daten, sobald du deine Routinen erfasst.';

  @override
  String get brainAnswerRoleTag => 'GEHIRN';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'Basiert auf $count Zellen – nur deine Daten.';
  }

  @override
  String get brainSettingsTopBar => 'Gehirn-Einstellungen';

  @override
  String get brainSettingsSubtitle =>
      'Status, Datenschutz und Verwaltung deines Gehirns auf dem Gerät – alles unter deiner Kontrolle.';

  @override
  String get brainSettingsPrivacySection => '🔒 DATENSCHUTZ';

  @override
  String get brainSettingsAiModelSection => '🧩 KI-MODELLSTATUS';

  @override
  String brainSettingsModelReadError(Object error) {
    return 'Modellstatus konnte nicht gelesen werden: $error';
  }

  @override
  String get brainSettingsPreparing => 'Wird vorbereitet …';

  @override
  String get brainSettingsDownloadAi => 'Gehirn-KI herunterladen';

  @override
  String get brainModelDownloadConfirmTitle => 'KI-Modell herunterladen?';

  @override
  String get brainModelDownloadConfirmBody =>
      'Das On-Device-KI-Modell ist ein großer Download (~2,4 GB). WLAN wird empfohlen — im Mobilfunknetz können Kosten entstehen. Es ist optional: Alles andere in LifeOS funktioniert auch ohne, und deine Daten verlassen das Gerät nicht.';

  @override
  String get brainModelDownloadConfirmCta => 'Herunterladen';

  @override
  String get brainSettingsCycleSection => '🩸 PERIODEN-/ZYKLUSTRACKING';

  @override
  String get brainSettingsCycleDesc =>
      'Bleibt vollständig auf deinem Gerät. Wenn du es aktivierst, erscheint auf dem Heute-Bildschirm eine Zykluskarte; die Phaseninfo fließt zusammen mit Stimmung/Schlaf in die Erkenntnisse ein.';

  @override
  String get brainSettingsOpenCycleTracking => 'Zyklustracking aktivieren';

  @override
  String get brainSettingsCycleCardOpened =>
      'Zykluskarte auf dem Heute-Bildschirm aktiviert.';

  @override
  String get brainSettingsStatsSection => '📊 GEHIRN-STATISTIK';

  @override
  String brainSettingsCellCountReadError(Object error) {
    return 'Zellenanzahl konnte nicht gelesen werden: $error';
  }

  @override
  String get brainSettingsResetSection => '🗑 GEHIRN ZURÜCKSETZEN';

  @override
  String get brainSettingsResetDesc =>
      'Löscht dauerhaft alle Wissenszellen in deinem Gehirn. Das lässt sich nicht rückgängig machen – sei vorsichtig.';

  @override
  String get brainSettingsResetting => 'Wird zurückgesetzt …';

  @override
  String get brainSettingsResetButton => 'Gehirn zurücksetzen';

  @override
  String get brainSettingsDisclaimer =>
      'Dein Gehirn bleibt verschlüsselt auf deinem Gerät. Vorschläge dienen nur zur Information; keine Diagnose- oder Anlageberatung.';

  @override
  String get brainSettingsPrivacyCard =>
      'Dein Gehirn ist zu 100 % auf deinem Gerät, verschlüsselt (sqlite3mc). Keine persönlichen Daten verlassen es. Nur anonyme Abfragen für Preise/Nachrichten/Wetter gehen hinaus.';

  @override
  String get brainSettingsModelNotDownloaded =>
      'Das KI-Gehirn ist noch nicht heruntergeladen. Sobald du es lädst, strukturiert es deine Tage automatisch und du kannst dem Gehirn persönliche Fragen stellen. Bis dahin findet das Gehirn nur Muster aus den Informationen, die du manuell eingibst.';

  @override
  String get brainSettingsModelLabel => 'Modell';

  @override
  String get brainSettingsTierLabel => 'Stufe';

  @override
  String get brainSettingsStatusLabel => 'Status';

  @override
  String get brainSettingsStatusLoaded => 'Geladen';

  @override
  String get brainSettingsStatusDownloaded => 'Heruntergeladen';

  @override
  String get brainSettingsStatusNotDownloaded => 'Nicht heruntergeladen';

  @override
  String get brainSettingsCapabilitiesLabel => 'Fähigkeiten';

  @override
  String get brainTierBasic => 'Basis (nur Text)';

  @override
  String get brainTierStandard => 'Standard (Text + RAG)';

  @override
  String get brainTierFull => 'Voll (multimodal)';

  @override
  String get brainTierNone => 'Keine';

  @override
  String get brainCapabilityGenerate => 'Textgenerierung';

  @override
  String get brainCapabilityEmbed => 'Semantische Suche';

  @override
  String get brainCapabilityFunctionCall => 'Strukturierte Extraktion';

  @override
  String get brainCapabilityTranscribe => 'Sprache-zu-Text';

  @override
  String get brainCapabilityVision => 'Visuelles Verständnis';

  @override
  String get brainSettingsCellCountEmpty =>
      'Dein Gehirn hat noch keine Wissenszellen. Befülle es mit \"Gehirn-Einrichtung\" oder verarbeite deinen Tag mit \"Z-Bericht\".';

  @override
  String brainSettingsCellCount(Object count) {
    return 'Dein Gehirn hat $count Wissenszellen.';
  }

  @override
  String get brainSettingsDownloadSnack =>
      'KI-Modell wird heruntergeladen/geladen … Das erste Modell ist groß (~2,4 GB) – WLAN empfohlen. Der Status wird nach Abschluss aktualisiert.';

  @override
  String get brainSettingsDownloadSuccess =>
      'KI-Gehirn bereit ✅ – Vorschläge werden jetzt auf dem Gerät erzeugt.';

  @override
  String get brainSettingsDownloadFailed =>
      'Modell konnte nicht geladen werden. Erforderlich: Netzwerk + genügend Gerätespeicher (HuggingFace-Token für Embedder/1B). Du kannst es erneut versuchen.';

  @override
  String get brainSettingsResetDone => 'Dein Gehirn wurde zurückgesetzt.';

  @override
  String get brainSettingsResetDialogBody =>
      'ALLE Wissenszellen in deinem Gehirn (Gesundheitsprofil, Ziele, verarbeitete Tage, abgeleitete Muster) werden dauerhaft gelöscht.';

  @override
  String get brainSettingsResetIrreversible =>
      'Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get brainSettingsCancel => 'Abbrechen';

  @override
  String get brainSetupTopBar => 'Gehirn-Einrichtung';

  @override
  String get brainSetupTitle => 'Befülle dein Gehirn';

  @override
  String get brainSetupSubtitle =>
      'Die Informationen, die du angibst, bleiben AUF DEINEM GERÄT und bilden dein persönliches Gehirn. Nichts davon wird in die Cloud gesendet – teile so viel du möchtest, alles ist optional.';

  @override
  String get brainSetupHealthSection => '🩺 GESUNDHEITSPROFIL';

  @override
  String get brainSetupHealthDesc =>
      'Damit das Gehirn seine Vorschläge sicher hält – was du hinzufügst, ist keine Diagnose, sondern nur Kontext.';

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
      'Wie würdest du dich gerade beschreiben?';

  @override
  String get brainSetupDreamSelfSection => '✨ MEIN TRAUM-ICH';

  @override
  String get brainSetupDreamSelfHint => 'Wer möchtest du werden?';

  @override
  String get brainSetupGoalsSection => '🎯 ZIELE';

  @override
  String get brainSetupGoalsDesc => 'Kann konkret oder abstrakt sein.';

  @override
  String get brainSetupGoalsLabel => 'Deine Ziele';

  @override
  String get brainSetupGoalsHint =>
      'Marathon laufen / Weniger Bildschirmzeit …';

  @override
  String get brainSetupSeeding => 'Gehirn wird aufgebaut …';

  @override
  String get brainSetupBuildButton => 'Mein Gehirn aufbauen';

  @override
  String get brainSetupSkipButton => 'Vorerst überspringen';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Füge mindestens eine Information hinzu, um dein Gehirn aufzubauen (eine Erkrankung, ein Ziel oder \"mein jetziges Ich\").';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Dein Gehirn wurde mit $count Informationen aufgebaut.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Dein Gehirn wurde mit $count Informationen aufgebaut. Es ist jetzt bereit, deine Tage allein aus deinen Daten zu lesen.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Es wurden keine Informationen gefunden, die dem Gehirn hinzugefügt werden konnten. Fülle die Felder aus und versuche es erneut, wenn du möchtest.';

  @override
  String get brainSetupResultRoleTag => 'GEHIRN · AUFGEBAUT';

  @override
  String get brainSetupDisclaimer =>
      'Die Informationen, die du angibst, bleiben auf deinem Gerät. Vorschläge dienen nur zur Information; keine Diagnose- oder Anlageberatung.';

  @override
  String get brainSetupAddButton => 'Hinzufügen';

  @override
  String get brainZReportTopBar => 'Z-Bericht';

  @override
  String get brainZReportTitle => 'Verarbeite deinen Tag ins Gehirn';

  @override
  String get brainZReportSubtitle =>
      'Beschreibe abends deinen Tag in ein paar Sätzen – das Gehirn lernt nur aus DEINEN Daten und bleibt privat auf deinem Gerät.';

  @override
  String get brainZReportVoiceSection => '🎙 SPRACHBERICHT';

  @override
  String get brainZReportVoiceDesc =>
      'Starte die Aufnahme, erzähl deinen Tag, stoppe. Nach der Transkription kannst du den Text unten bearbeiten – oder ihn selbst eintippen.';

  @override
  String get brainZReportFoodSection => '🍽 ESSENSFOTO';

  @override
  String get brainZReportFoodDesc =>
      'Fotografiere deine Mahlzeiten – sobald die KI bereit ist, analysiert sie jede Aufnahme automatisch (Speiseart + Portion).';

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
  String get brainZReportProcessing => 'Gehirn verarbeitet …';

  @override
  String get brainZReportEmptyNote =>
      'Um zu verarbeiten, beschreibe zuerst deinen Tag in ein paar Sätzen oder füge ein Essensfoto hinzu.';

  @override
  String get brainZReportNoMetrics =>
      'Aus diesem Bericht konnte noch nichts Messbares extrahiert werden. Sobald dein KI-Gehirn heruntergeladen ist, strukturiert es deinen Tag automatisch.';

  @override
  String brainZReportResultProcessed(Object count) {
    return '$count Messungen wurden ins Gehirn verarbeitet. Dein Tag ist jetzt Teil deiner bereichsübergreifenden Muster.';
  }

  @override
  String get brainZReportResultRoleTag => 'GEHIRN · VERARBEITET';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Diese Messwerte warten auf Bestätigung (möglicher Doppelzähler): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'Was hast du heute gemacht? z. B. \"Ich habe 2 Liter Wasser getrunken, 8.000 Schritte gemacht, abends 30 Minuten spazieren gegangen …\"';

  @override
  String get brainZReportTranscribing => 'Wird transkribiert …';

  @override
  String get brainZReportStopRecording => 'Aufnahme stoppen';

  @override
  String get brainZReportStartRecording => 'Aufnahme starten';

  @override
  String get brainZReportRecordingPulse => 'Aufnahme läuft';

  @override
  String get brainZReportDisclaimer =>
      'Erfasste Daten bleiben auf deinem Gerät. Vorschläge dienen nur zur Information; keine Diagnose- oder Anlageberatung.';

  @override
  String get brainCycleOptInQuestion =>
      'Möchtest du deine Periode / deinen Zyklus verfolgen?';

  @override
  String get brainCycleOptInPrivacy =>
      'Es bleibt vollständig auf deinem Gerät und verlässt es nie. Du kannst es jederzeit ausschalten und alle Daten löschen.';

  @override
  String get brainCycleOptInYes => 'Ja, einrichten';

  @override
  String get brainCycleOptInNo => 'Nein';

  @override
  String get brainCycleOptInSkip => 'Vorerst überspringen';

  @override
  String get brainCycleSetupTitle => 'ZYKLUS-EINRICHTUNG';

  @override
  String get brainCycleAvgLength => 'Durchschnittliche Zykluslänge';

  @override
  String get brainCycleLastPeriodStart => 'Letzter Periodenbeginn';

  @override
  String get brainCycleRegularityLabel => 'Regelmäßigkeit';

  @override
  String get brainCycleStatusOptional => 'Status (optional)';

  @override
  String get brainCycleClear => 'löschen';

  @override
  String get brainCycleSaving => 'Wird gespeichert …';

  @override
  String get brainCycleSave => 'Speichern';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value Tage';
  }

  @override
  String get brainCycleChange => 'ändern';

  @override
  String get brainCycleTodaysPhase => 'HEUTIGE PHASE';

  @override
  String get brainCycleEdit => 'Bearbeiten';

  @override
  String get brainCycleLengthRow => 'Zykluslänge';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count Tage';
  }

  @override
  String get brainCycleStatusRow => 'Status';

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
  String get brainMoodSaving => 'Wird gespeichert …';

  @override
  String get brainMoodSave => 'Speichern';

  @override
  String get brainMoodHistoryDisconnected =>
      'Verbindung nicht möglich. Deine Daten sind sicher auf deinem Gerät.';

  @override
  String get brainMoodHistoryEmpty =>
      'Du hast noch keine Stimmungseinträge. Lege deinen ersten an.';

  @override
  String get brainMoodHistoryLast30 => 'Letzte 30 Tage';

  @override
  String get brainMoodHistorySubtitle =>
      'Deine Stimmung Tag für Tag. Höher = besser.';

  @override
  String get brainMoodHistoryRecentEntries => 'LETZTE EINTRÄGE';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · Energie $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Aktuelle Serie';

  @override
  String get brainStreakLongest => 'Längste';

  @override
  String brainStreakRestart(Object days) {
    return 'Fang neu an – dein Bestwert waren $days Tage 💪';
  }

  @override
  String get brainStreakOneDay => '1 Tag';

  @override
  String brainStreakDays(Object count) {
    return '$count Tage';
  }

  @override
  String get brainStreakFreezeActive =>
      'Einfrieren aktiv – deine Serie ist geschützt';

  @override
  String get brainStreakHeatmapEmpty =>
      'Noch keine Daten. Schließe deinen ersten Tag ab.';

  @override
  String get brainStreakLegendCompleted => 'abgeschlossen';

  @override
  String get brainStreakLegendSkipped => 'übersprungen';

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
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Auswertung';

  @override
  String get educationAddTaskTemplateChip => '+ Aufgabe / Vorlage hinzufügen';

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
  String get educationHubNewTaskSub => 'Kurs, Buch, Aufgabe hinzufügen';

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
      'Klassisch 25/5, 52/17, 90 Min · 5 Varianten';

  @override
  String get educationHubStudyTechniquesTitle => 'Lerntechniken';

  @override
  String get educationHubStudyTechniquesSub =>
      'Spaced Repetition, Active Recall, Feynman';

  @override
  String get educationSectionAdvancedTools => 'ERWEITERTE WERKZEUGE';

  @override
  String get educationHubWeeklyPlanningTitle => 'Wochenplanung';

  @override
  String get educationHubWeeklyPlanningSub => 'Verteilung von 12 Stunden';

  @override
  String get educationHubWeeklyReviewTitle => 'Wochenauswertung';

  @override
  String get educationHubWeeklyReviewSub =>
      'Stunden-, Sitzungs-, ROI-Zusammenfassungen';

  @override
  String get educationHubRoutineTemplatesTitle => 'Routinevorlagen';

  @override
  String get educationHubRoutineTemplatesSub => 'Lernblöcke am Morgen';

  @override
  String get educationHubHistoryTitle => 'Verlauf';

  @override
  String get educationHubHistorySub => 'Alle abgeschlossenen Aufgaben';

  @override
  String get educationHeroThisWeek => 'DIESE WOCHE';

  @override
  String get educationHeroStudyLabel => 'gelernt';

  @override
  String get educationPomodoroAppBar => 'Bildung · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return 'Sitzung $session · $minutes Minuten übrig.';
  }

  @override
  String get educationPomodoroFocusMode => 'Fokusmodus';

  @override
  String get educationPomodoroShortBreak => 'kurze Pause';

  @override
  String get educationPomodoroLongBreak => 'lange Pause';

  @override
  String get educationPomodoroPause => 'Pause';

  @override
  String get educationPomodoroResume => 'Fortsetzen';

  @override
  String get educationPomodoroBreak => 'Pause';

  @override
  String get educationPomodoroReset => 'Zurücksetzen';

  @override
  String get educationPomodoroTodaySessions => 'HEUTIGE SITZUNGEN';

  @override
  String get educationPomodoroTodayTotalFocus => 'Heutiger Gesamtfokus';

  @override
  String get educationHistoryAppBar => 'Bildung · Verlauf';

  @override
  String get educationHistoryStudyHistory => 'LERNVERLAUF';

  @override
  String get educationHistorySubtitle => 'Beständigkeit und letzte Wochen.';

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
  String get educationHistoryConsistencyHeatmap => 'Beständigkeits-Heatmap';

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
  String get educationRoutineEditorAddStudyBlock =>
      'Einen Lernblock hinzufügen';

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
  String get educationRoutineEditorSubjectOptional => 'Thema (optional)';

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
    return 'Heute $minutes Min gearbeitet';
  }

  @override
  String get educationTaskDetailProgress => 'FORTSCHRITT';

  @override
  String get educationTaskDetailAddSession => 'LERNSITZUNG HINZUFÜGEN';

  @override
  String get educationTaskDetailMinutesHint => 'Minuten';

  @override
  String get educationTaskDetailAddSessionButton => 'Sitzung hinzufügen';

  @override
  String get educationTaskDetailMarkCompleted => 'Als abgeschlossen markieren';

  @override
  String get educationTaskDetailTaskCompleted => 'Aufgabe abgeschlossen';

  @override
  String get educationTaskDetailTodayActivity => 'HEUTIGE AKTIVITÄT';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes Min gearbeitet';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes Min · $percent% gespeichert';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Bildung · Tracker';

  @override
  String get educationTrackerDetailNotFound => 'Tracker nicht gefunden.';

  @override
  String get educationTrackerDetailCurrentProgress => 'AKTUELLER FORTSCHRITT';

  @override
  String get educationTrackerDetailThisWeek => 'Diese Woche';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '$minutes Minuten hinter dem Ziel';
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
  String get educationTrackerDetailHealthScore => 'TRACKER-GESUNDHEITSWERT';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Wert: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat =>
      '• Alles sieht großartig aus!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Wert: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Beständige Einträge...';

  @override
  String get educationTrackerDetailForecast => 'LANGFRISTIGE PROGNOSE';

  @override
  String get educationTrackerDetailForecastLocked =>
      'Bei deinem aktuellen Tempo (Ø 140 Min/Woche) erreichst du ~78 % deines Jahresziels.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Adaptiver Zielvorschlag';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Du übertriffst dein Wochenziel ($percent%)! Sollen wir es um 10 % erhöhen?';
  }

  @override
  String get educationTrackerDetailApply => 'Anwenden';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Zum morgigen Plan hinzufügen (+30 Min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Zum Wochenpaket hinzufügen';

  @override
  String get educationWeeklyReviewAppBar => 'Bildung · Wochenauswertung';

  @override
  String get educationWeeklyReviewExporting => 'Bericht wird exportiert...';

  @override
  String educationWeeklyReviewError(Object error) {
    return 'Fehler: $error';
  }

  @override
  String get educationWeeklyReviewThisWeek => 'DIESE WOCHE';

  @override
  String get educationWeeklyReviewSubtitle => 'Deine Wochenleistung.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'WOCHENLEISTUNG';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours gelernt';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Du hast diese Woche $score % deiner Ziele erreicht.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'NACH THEMA';

  @override
  String get educationWeeklyReviewAiCoachTag => 'KI-COACH · NÄCHSTE WOCHE';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ziele automatisch anpassen';

  @override
  String get educationAnalyticsAppBar => 'Bildung · Analytics';

  @override
  String get educationAnalyticsSubtitle => 'Karte deiner 30 Tage.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Gesamtstunden';

  @override
  String get educationAnalyticsKpiStreak => 'Serie';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Fokus %';

  @override
  String get educationAnalyticsDailyHours =>
      'LETZTE 30 TAGE · TÄGLICHE STUNDEN';

  @override
  String get educationAnalyticsLegendLow => 'wenig';

  @override
  String get educationAnalyticsLegendHigh => 'viel';

  @override
  String get educationAnalyticsLegendToday => 'heute';

  @override
  String get educationAnalyticsFocusByHour => 'FOKUSINTENSITÄT NACH STUNDE';

  @override
  String get educationAnalyticsSubjectDistribution => 'THEMENVERTEILUNG';

  @override
  String get educationAnalyticsFootnote =>
      'Fokus % berücksichtigt Unterbrechungen während des Pomodoro und Handynutzung. Die Stundenintensität ist ein gleitender Wert über 90 Tage.';

  @override
  String get educationWeeklyPlanAppBar => 'Bildung · Wochenplan';

  @override
  String get educationWeeklyPlanGoalLabel => 'WOCHENZIEL';

  @override
  String get educationWeeklyPlanSetGoal => 'Lege dein Ziel fest.';

  @override
  String get educationWeeklyPlanTotalHours => 'Wöchentliche Gesamtstunden';

  @override
  String get educationWeeklyPlanAllocate => 'ZEIT ZUWEISEN';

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
  String get financeTopBarNewEntry => 'Finanzen · Neue Transaktion';

  @override
  String get financeRoleTagFinance => 'FINANZEN';

  @override
  String get financeRoleTagPlanner => 'PLANER';

  @override
  String get financeRoleTagGuide => 'RATGEBER';

  @override
  String get financeRoleTagCommentator => 'KOMMENTATOR';

  @override
  String get financeAddTransactionTemplateChip =>
      '+ Transaktion / Vorlage hinzufügen';

  @override
  String get financeHubSheetTitle =>
      'Finanzen · Transaktion / Vorlage hinzufügen';

  @override
  String get financeHubSheetSubtitle =>
      'Schnelle Transaktion, fertige Finanzvorlage oder Verwaltung.';

  @override
  String get financeSectionQuickTransaction => 'SCHNELLE TRANSAKTION';

  @override
  String get financeHubQuickEntryTitle => 'Schnelle Transaktionseingabe';

  @override
  String get financeHubQuickEntrySub =>
      'Einnahmen, Ausgaben, Überweisung · in einem Formular';

  @override
  String get financeSectionFinanceTemplates => 'FINANZVORLAGEN';

  @override
  String get financeHubBudgetSystemsTitle => 'Budgetsysteme';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, Zero-based, Umschlag · 4 Systeme';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Anlagestrategien';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Schuldentilgungspläne';

  @override
  String get financeHubDebtPlansSub => 'Snowball, Avalanche, Konsolidierung';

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
  String get financeHubSubscriptionsSub => 'Aktive + ungenutzte anzeigen';

  @override
  String get financeHubNewsSub => 'Markt + Portfolio';

  @override
  String get financeHubRulesTitle => 'Automatische Kategorienregeln';

  @override
  String get financeHubRulesSub => 'Händler → Kategorie';

  @override
  String get financeHeroNetWorthLabel => 'NETTOVERMÖGEN';

  @override
  String get financeEntryAddIncomeTitle => 'Einnahme hinzufügen';

  @override
  String get financeEntryAddExpenseTitle => 'Ausgabe hinzufügen';

  @override
  String get financeEntryAddSavingsTitle => 'Ersparnis hinzufügen';

  @override
  String get financeEntryDefaultTitle => 'Finanzen';

  @override
  String get financeEntryNounIncome => 'Einnahme';

  @override
  String get financeEntryNounExpense => 'Ausgabe';

  @override
  String get financeEntryNounSavings => 'Ersparnis';

  @override
  String get financeEntryNounRecord => 'Eintrag';

  @override
  String get financeEntryTodaysTotal => 'Heutige Summe';

  @override
  String get financeEntryAmountLabel => 'BETRAG';

  @override
  String get financeEntryCategoryLabel => 'KATEGORIE';

  @override
  String get financeEntryTargetInvestmentLabel => 'ZIELINVESTITION';

  @override
  String get financeEntryNoteHint => 'Notiz (optional)';

  @override
  String financeEntrySaveButton(Object noun) {
    return '$noun speichern';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'HEUTIGE $noun-EINTRÄGE';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Gib einen gültigen Betrag ein';

  @override
  String get financeQuickSaveButton => 'Transaktion speichern';

  @override
  String get financeQuickSegmentExpense => 'Ausgabe';

  @override
  String get financeQuickSegmentIncome => 'Einnahme';

  @override
  String get financeQuickSegmentTransfer => 'Überweisung';

  @override
  String get financeQuickFieldDescription => 'Beschreibung';

  @override
  String get financeQuickFieldDate => 'Datum';

  @override
  String get financeQuickFieldAccount => 'Konto';

  @override
  String get financeQuickFieldTag => 'Tag';

  @override
  String get financeQuickAddTagPlaceholder => '+ Tag hinzufügen';

  @override
  String get financeQuickCategoryLabel => 'KATEGORIE';

  @override
  String get financeCategoryGroceries => 'Lebensmittel';

  @override
  String get financeCategoryFood => 'Essen';

  @override
  String get financeCategoryTransport => 'Transport';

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
      'Ich habe es als Kategorie \"Lebensmittel\" markiert.';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Standort + Betrag + Uhrzeit → stimmte mit dem Migros-Supermarkt-Muster überein. Falls falsch, unten ändern.';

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
  String get financeRulesHeroTitle => 'Automatische\nKategorienregeln.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'AUTO-KATEGORIE-REGELN · $count AKTIV';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '\"Wenn eine Transaktion eintrifft, werden diese Regeln der Reihe nach geprüft; die erste passende Kategorie wird zugewiesen.\"';

  @override
  String get financeRulesStatActive => 'aktive Regeln';

  @override
  String get financeRulesStatTotal => 'Regeln insgesamt';

  @override
  String get financeRulesStatAccuracy => 'Genauigkeitsrate';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Regel \"$name\" gelöscht';
  }

  @override
  String get financeRulesFooterNote =>
      'Regeln werden der Reihe nach ausgeführt. Gibt es keine Übereinstimmung, schlägt die KI eine Kategorie vor – bestätige oder korrigiere sie, und sie lernt fürs nächste Mal.';

  @override
  String get financeRulesDismissDelete => 'Löschen';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'Priorität $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"Noch keine Regeln. Füge eine hinzu, damit künftige Transaktionen automatisch kategorisiert werden.\"';

  @override
  String get financeRulesCreateFirstButton => '+ Erste Regel erstellen';

  @override
  String get financeRulesEditorTitle => 'Neue Regel.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"Schreibe eine Bedingung, wähle die Zielkategorie. Ich teste es bei der ersten Transaktion.\"';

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
      '\"Ich wende diese Regel auf die Transaktionen der letzten 30 Tage an – Übereinstimmungen werden automatisch kategorisiert.\"';

  @override
  String get financeRulesCancelButton => 'Abbrechen';

  @override
  String get financeRulesSaveButton => 'Regel speichern';

  @override
  String get financeGoalsSectionActive => 'AKTIVE ZIELE';

  @override
  String get financeGoalsSectionCompleted => 'ABGESCHLOSSEN';

  @override
  String get financeGoalsHeaderLabel => 'GESAMTER ZIELFORTSCHRITT';

  @override
  String get financeNewsSectionMarketSummary => 'MARKTÜBERSICHT';

  @override
  String get financeNewsHeroTitle => 'Die heutigen Schlagzeilen.';

  @override
  String get financeNewsEmptyState => 'Keine Nachrichten.';

  @override
  String financeNewsErrorPrefix(Object error) {
    return 'Fehler: $error';
  }

  @override
  String get financeNewsSentimentPositive => 'Aufwärts';

  @override
  String get financeNewsSentimentNegative => 'Abwärts';

  @override
  String get financeNewsSentimentNeutral => 'Neutral';

  @override
  String get financePortfolioSectionAllocation => 'ALLOKATION';

  @override
  String get financePortfolioSectionHoldings => 'POSITIONEN';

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
      'Nutzungsdaten werden aus deinen gespeicherten Kontoauszügen + der Häufigkeit der App-Öffnungen berechnet.';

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
  String get healthPillMedication => 'Medikament';

  @override
  String get healthPillMeasurement => 'Messung';

  @override
  String get healthPillBloodwork => 'Blutwerte';

  @override
  String get healthAddRoutineLog => '+ Routine / Eintrag hinzufügen';

  @override
  String get healthStressNowLevel => 'AKTUELLES STRESSNIVEAU';

  @override
  String get healthStressCalm => 'Ruhig';

  @override
  String get healthStressVeryHigh => 'Sehr hoch';

  @override
  String get healthStressSaveNow => 'Jetzt speichern';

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
  String get healthMeasurementType => 'Messungstyp';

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
  String get healthValueHintExample => 'z. B. 75.5';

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
      'Wähle einen Schnelleintrag, eine fertige Vorlage oder das Verwaltungscenter.';

  @override
  String get healthQuickLog => 'SCHNELLEINTRAG';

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
      'Mediterran, Keto, IF, Cut/Bulk · 9 Pläne';

  @override
  String get healthSupplementStacks => 'Supplement-Stacks';

  @override
  String get healthSupplementStacksSub =>
      'Morgens, abends, Pre-Workout · 8 Stacks';

  @override
  String get healthManagement => 'VERWALTUNG';

  @override
  String get healthTrainingManagementMenu => 'Trainingsverwaltung';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, Satz, Fortschritt';

  @override
  String get healthNutritionManagementMenu => 'Ernährungsverwaltung';

  @override
  String get healthNutritionManagementMenuSub => 'Makroziel, Mahlzeitenvorlage';

  @override
  String get healthMedsSupplementMenu => 'Medikamente & Supplements';

  @override
  String get healthMedsSupplementMenuSub => 'Aktives Schema';

  @override
  String get healthRoutinesMenu => 'Routinen';

  @override
  String get healthRoutinesMenuSub => 'Morgen-/Abendprotokoll';

  @override
  String get healthTimelineMenu => 'Gesundheits-Zeitleiste';

  @override
  String get healthTimelineMenuSub => 'Ereignisse, Meilensteine';

  @override
  String get healthRecoveryMenu => 'Erholungsanalyse';

  @override
  String get healthRecoveryMenuSub => 'HRV, Schlaf, Stressbelastung';

  @override
  String get healthStressAnalyticsMenu => 'Stress-Analytik';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, Häufigkeit';

  @override
  String get healthPss10Menu => 'PSS-10-Skala';

  @override
  String get healthPss10MenuSub => '10 Fragen · wahrgenommener Stress';

  @override
  String get healthIntegrationsMenu => 'Gesundheits-Integrationen';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthReadinessLabel => 'BEREITSCHAFT';

  @override
  String get healthMetricMovement => 'Bewegung';

  @override
  String healthErrorWithDetail(Object error) {
    return 'Fehler: $error';
  }

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGIE & VITALWERTE';

  @override
  String get healthVitalTrendsTitle => 'Vitaltrends und Panel.';

  @override
  String get healthVitalTrendsHeader => 'VITALTRENDS';

  @override
  String get healthBloodPanelHeader => 'BLUTPANEL';

  @override
  String get healthLastBloodPanel => 'Letztes Blutpanel';

  @override
  String get healthStatusNormal => 'Normal';

  @override
  String get healthNutrientPanelHeader => 'NÄHRSTOFFPANEL';

  @override
  String get healthStatusLow => 'Niedrig';

  @override
  String get healthRecordsHeader => 'GESUNDHEITSAKTEN';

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
  String get healthBodyTrackingTitle => 'Körper-Tracking.';

  @override
  String get healthWeightTrend90d => 'GEWICHTSTREND · 90 TAGE';

  @override
  String get healthLast5Measurements => 'LETZTE 5 MESSUNGEN';

  @override
  String get healthNewMeasurementButton => '+ Neue Messung';

  @override
  String get healthFromSmartScale => 'Von Smart-Waage abrufen';

  @override
  String get healthNutritionTopBarLabel => 'Gesundheit · Ernährung';

  @override
  String get healthDailyNutritionHeader => 'TÄGLICHE ERNÄHRUNG';

  @override
  String get healthTodaysBalanceTitle => 'Die heutige Balance.';

  @override
  String get healthMealTimelineHeader => 'MAHLZEITEN-VERLAUF';

  @override
  String get healthLowProteinWarning =>
      'Geringe Proteinzufuhr — du könntest einen Protein-Shake in Betracht ziehen.';

  @override
  String get healthMacroCalories => 'Kalorien';

  @override
  String get healthMacroProtein => 'Protein';

  @override
  String get healthMacroCarbs => 'Kohlenhydrate';

  @override
  String get healthMacroFat => 'Fett';

  @override
  String get healthTrainingTopBarLabel => 'Gesundheit · Training';

  @override
  String get healthFitnessBodyHeader => 'FITNESS & KÖRPER';

  @override
  String get healthTrainingFormTitle => 'Training und Form.';

  @override
  String get healthWeeklyProgressHeader => 'WÖCHENTLICHER FORTSCHRITT';

  @override
  String get healthSparklineSoon => 'Sparkline (bald)';

  @override
  String get healthTrainingProgramHeader => 'TRAININGSPROGRAMM';

  @override
  String get healthNoPlan => 'Kein Plan';

  @override
  String healthActiveMinutes(Object minutes) {
    return '$minutes aktive Minuten';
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
  String get healthStatMuscle => 'Muskel';

  @override
  String get healthWellnessTopBarLabel => 'Gesundheit · Wellness-Score';

  @override
  String get healthWellnessScoreTitle => 'Wellness-Score';

  @override
  String get healthDailyReadinessSubtitle => 'Tägliche Bereitschaft';

  @override
  String get healthTotalWellness => 'Gesamt-Wellness';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Geringe Konfidenz ($percent%). Einige Daten fehlen (Schlaf, HRV oder Aktivität).';
  }

  @override
  String get healthDomainDistribution => 'BEREICHSAUFTEILUNG';

  @override
  String get healthFactors => 'Faktoren';

  @override
  String get healthSuggestion => 'Empfehlung';

  @override
  String get healthMedicalDisclaimer =>
      'Zu Informationszwecken; keine medizinische Beratung.';

  @override
  String get healthMedTopBarLabel => 'Gesundheit · Medikament';

  @override
  String get healthMedSupplementHeader => 'MEDIKAMENTE & SUPPLEMENTS';

  @override
  String get healthTodaysScheduleTitle => 'Der heutige Plan.';

  @override
  String get healthTodaysScheduleHeader => 'HEUTIGER PLAN';

  @override
  String get healthNoMedsToday => 'Für heute sind keine Medikamente geplant.';

  @override
  String get healthInteractionWarning => 'Wechselwirkungswarnung';

  @override
  String get healthInteractionWarningBody =>
      'Magnesium und Antibiotika können sich beeinflussen, wenn sie innerhalb von 2 Stunden eingenommen werden.';

  @override
  String get healthSupplementStackHeader => 'SUPPLEMENT-STACK';

  @override
  String healthMedSaveFailedSnack(Object error) {
    return 'Medikament konnte nicht gespeichert werden: $error';
  }

  @override
  String get healthVitalsTopBarLabel => 'Gesundheit · Vitalwerte';

  @override
  String get healthVitalSignalsTitle => 'Vitalsignale.';

  @override
  String get healthBloodworkTopBarLabel => 'Gesundheit · Biologie · Blutwerte';

  @override
  String get healthLastBloodworkMeta => 'LETZTE WERTE · 14. FEBRUAR · PANEL 3';

  @override
  String get healthAllMarkersTitle => 'Alle Marker.';

  @override
  String healthMarkersOutOfRangeMeta(Object count) {
    return '$count MARKER · 3 AUSSERHALB';
  }

  @override
  String get healthAddPanelButton => '+ Panel hinzufügen';

  @override
  String get healthDownloadPdf => 'Als PDF herunterladen';

  @override
  String get healthShareWithDoctor => 'Mit Arzt teilen';

  @override
  String get healthBloodworkFooterHelp =>
      'Panel-PDFs per Drag & Drop ablegen oder ein Foto machen — die KI extrahiert die Marker automatisch. Referenzbereiche werden je Labor normalisiert.';

  @override
  String get healthBloodworkEntryTitle => 'Neuer Eintrag';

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
  String get healthStatusOutOfOptimal => 'Außerhalb des Optimums';

  @override
  String get healthMarkerNotFound => 'Marker nicht gefunden';

  @override
  String get healthEnterNewValue => 'Neuen Wert eingeben';

  @override
  String get healthReferenceRange => 'Referenzbereich';

  @override
  String get healthStatusOptimal => 'Optimal';

  @override
  String get healthStatusBorderlineLong => 'Grenzwertig';

  @override
  String get healthStatusHigh => 'Hoch';

  @override
  String get healthWhenLow => 'Wenn niedrig';

  @override
  String get healthWhenHigh => 'Wenn hoch';

  @override
  String get healthTrainingManagementTitle => 'Trainingsverwaltung';

  @override
  String get healthAddProgram => 'Programm hinzufügen';

  @override
  String get healthMedsManagementTitle => 'Medikamente & Supplements';

  @override
  String get healthNutritionLabTitle => 'Ernährungslabor';

  @override
  String get healthRoutinesManagementTitle =>
      'Tägliche & wöchentliche Routinen';

  @override
  String get healthPss10ScreenTitle => 'PSS-10-Bewertung';

  @override
  String get healthTimelineScreenTitle => 'Gesundheits-Zeitleiste';

  @override
  String get healthConnectScreenTitle => 'Gesundheits-Integrationen';

  @override
  String get healthAnalyticsScreenTitle => 'Gesundheits-Analytik';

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
    return 'Service $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '$hours Std. Schlaf';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Serie $days Tage';
  }

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes Min. heute';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total Aufgaben';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Ausrichtung $score/10';
  }

  @override
  String homeMetricHabits(Object count) {
    return '$count Gewohnheiten';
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
  String get lifePillAlignment => 'Ausrichtung';

  @override
  String get lifePillCharacter => 'Charakter';

  @override
  String get lifePillVision => 'Vision';

  @override
  String get lifeRoleTagPsychologist => 'PSYCHOLOGE';

  @override
  String get lifeAddLife => '+ Leben hinzufügen';

  @override
  String get lifeHeroAlignmentThisMonth => 'AUSRICHTUNG DIESEN MONAT';

  @override
  String get lifeTodayAlignmentQuestion =>
      'WIE GUT WARST DU HEUTE MIT DEINEN WERTEN IM EINKLANG?';

  @override
  String get lifeTodayHabits => 'HEUTIGE GEWOHNHEITEN';

  @override
  String get lifeTodayJournal => 'HEUTIGES TAGEBUCH';

  @override
  String get lifeHabitsLoading => 'Gewohnheiten werden geladen …';

  @override
  String get lifeNoHabitsYet => 'Noch keine Gewohnheiten.';

  @override
  String get lifeAddHabit => 'Gewohnheit hinzufügen';

  @override
  String get lifeGoalsLoading => 'Ziele werden geladen …';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Kein aktiver Quartalsplan.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Quartalsplan erstellen';

  @override
  String get lifeGoalTotal => 'GESAMT';

  @override
  String get lifeThisQuarter => 'Dieses Quartal';

  @override
  String get lifeMonthlyAlignmentTrend => 'MONATLICHER AUSRICHTUNGSTREND';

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
      'Verwalte deine Charaktereigenschaften im eigenen Farm-Bildschirm.';

  @override
  String get lifeOpenCharacterFarm => 'Charakter-Farm öffnen';

  @override
  String get lifeVisionEmptyMessage =>
      'Schreibe deine 1-/3-/5-/10-Jahres-Visionen ins eigene Notizbuch.';

  @override
  String get lifeOpenVisionNotebook => 'Visions-Notizbuch öffnen';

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
      'Ziele, Vorlagen, Werkzeuge – alles in einem Menü.';

  @override
  String get lifeHubSectionGoalMgmt => 'ZIELE & VERWALTUNG';

  @override
  String get lifeHubNewGoal => 'Neues Ziel';

  @override
  String get lifeHubNewGoalSub => 'SMART-Ziel erstellen';

  @override
  String get lifeHubQuarterlyPlan => 'Quartalsplan';

  @override
  String get lifeHubQuarterlyPlanSub => '12 Wochen · Vision → Aufgabe';

  @override
  String get lifeHubHabits => 'Gewohnheiten';

  @override
  String get lifeHubHabitsSub => 'Tracking + Fortschritt';

  @override
  String get lifeHubSectionTemplates => 'LEBENSVORLAGEN';

  @override
  String get lifeHubHabitFrameworks => 'Gewohnheits-Frameworks';

  @override
  String get lifeHubMeditationPrograms => 'Meditationsprogramme';

  @override
  String get lifeHubBreathingExercises => 'Atemübungen';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Dankbarkeit & Tagebuch';

  @override
  String get lifeHubGoalFrameworks => 'Ziel-Frameworks';

  @override
  String get lifeHubSectionTools => 'LEBENS-WERKZEUGE';

  @override
  String get lifeHubProjects => 'Projekte';

  @override
  String get lifeHubProjectsSub => 'Aktive Quartalsprojekte';

  @override
  String get lifeHubCharacterFarm => 'Charakter-Farm';

  @override
  String get lifeHubCharacterFarmSub =>
      '6 Eigenschaften · langfristige Gewohnheiten';

  @override
  String get lifeHubVisionNotebook => 'Visions-Notizbuch';

  @override
  String get lifeHubVisionNotebookSub => 'Träume für 1/3/5/10 Jahre';

  @override
  String get lifeHubFreedomSimulator => 'Freiheitssimulator';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Passives Einkommen vs. Ausgaben-Runway';

  @override
  String get lifeHubLifeJournal => 'Lebenstagebuch';

  @override
  String get lifeHubLifeJournalSub => 'Gefühl im Moment + tägliche Reflexion';

  @override
  String get lifeHubBreathingSub => 'Übungsbildschirm';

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
  String get lifeHabitsEmptyHint =>
      'Tippe unten auf die +-Schaltfläche, um zu beginnen';

  @override
  String get lifeHabitsAllDone => 'Super! Alle Gewohnheiten erledigt!';

  @override
  String get lifeHabitsKeepGoing => 'Weiter so, du bist fast da!';

  @override
  String get lifeHabitChained => 'Verkettet';

  @override
  String get lifeNewHabit => 'Neue Gewohnheit';

  @override
  String get lifeHabitNameHint => 'Name der Gewohnheit …';

  @override
  String get lifeChooseIcon => 'Symbol wählen';

  @override
  String get lifeFrequency => 'Häufigkeit';

  @override
  String get lifeFreqDaily => 'Jeden Tag';

  @override
  String get lifeFreqWeekdays => 'Wochentags';

  @override
  String get lifeFreqWeekends => 'Wochenende';

  @override
  String get lifeFreqCustom => 'Benutzerdefiniert';

  @override
  String get lifeAddHabitButton => 'Gewohnheit hinzufügen';

  @override
  String get lifeQpEmptyTitle => 'Kein aktiver Quartalsplan';

  @override
  String get lifeQpEmptyBody =>
      'Erstelle einen 12-Wochen-Plan und\nlenke deine Energie auf das Wesentliche.';

  @override
  String get lifeQpCreateButton => 'Quartalsplan erstellen';

  @override
  String get lifeQpNotStarted => 'Plan hat noch nicht begonnen';

  @override
  String get lifeQpCompleted => 'Plan abgeschlossen';

  @override
  String get lifeQpVision => 'Vision';

  @override
  String get lifeQpVisionPlaceholder =>
      'Tippe, um deine Quartalsvision zu schreiben …';

  @override
  String get lifeQpAddFirstGoal =>
      'Tippe auf +, um dein erstes Ziel hinzuzufügen (max. 4)';

  @override
  String get lifeQpTimelineTitle => '12-Wochen-Zeitleiste';

  @override
  String get lifeQpVisionStatementTitle => 'Visionsbekenntnis';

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
  String get lifePriorityRange => 'Priorität (1-4)';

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
  String get lifeCenterDailyAlignment => 'TÄGLICHE AUSRICHTUNG';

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
      'Z. B. 2 Stunden für die Prüfung gelernt, 3 Bewerbungen verschickt …';

  @override
  String get lifeCenterCategory => 'KATEGORIE';

  @override
  String get lifeCenterAddEntry => 'Eintrag hinzufügen';

  @override
  String get lifeCenterNoEntries =>
      'Noch keine Einträge. Reflektiere deinen Fortschritt.';

  @override
  String get lifeCenterEmptyEntryWarning =>
      'Schreibe etwas über deinen Fortschritt';

  @override
  String get lifeGoalCreateTitle => 'Ziel erstellen';

  @override
  String get lifeGoalCreateSubtitle => 'SMART-Ziel definieren';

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
  String get lifeGoalTermType => 'Fristart';

  @override
  String get lifeGoalTermShort => 'Kurzfristig';

  @override
  String get lifeGoalTermShortRange => '1-3 Monate';

  @override
  String get lifeGoalTermMedium => 'Mittelfristig';

  @override
  String get lifeGoalTermMediumRange => '3-12 Monate';

  @override
  String get lifeGoalTermLong => 'Langfristig';

  @override
  String get lifeGoalTermLongRange => '1-5 Jahre';

  @override
  String get lifeGoalMeasurable => 'Messbares Ziel';

  @override
  String get lifeGoalTargetValue => 'Zielwert';

  @override
  String get lifeGoalUnit => 'Einheit';

  @override
  String get lifeGoalUnitHint => 'km, €, Bücher …';

  @override
  String get lifeGoalDeadline => 'Frist';

  @override
  String get lifeGoalPickDate => 'Datum wählen …';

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
  String get lifeLifestyleHubTitle => 'Lifestyle-Hub';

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
      'Geführte Übungen vom Anfänger bis Fortgeschrittenen';

  @override
  String get lifeMeditationSessions => 'SITZUNGEN';

  @override
  String get lifeMeditationStart => 'PROGRAMM STARTEN';

  @override
  String get lifeBreathingTitle => '4 Minuten Atmung.';

  @override
  String get lifeBreathingPhaseInhale => 'einatmen';

  @override
  String get lifeBreathingPhaseHold => 'halten';

  @override
  String get lifeBreathingPhaseExhale => 'ausatmen';

  @override
  String get lifeBreathingRhythm => 'RHYTHMUS';

  @override
  String get lifeBreathingPatternBox => 'Box';

  @override
  String get lifeBreathingPatternCalm => 'ruhig';

  @override
  String get lifeBreathingPatternBalance => 'Gleichgewicht';

  @override
  String get lifeBreathingPatternLong => 'lang';

  @override
  String get lifeBreathingPause => 'Pause';

  @override
  String get lifeBreathingResume => 'Fortsetzen';

  @override
  String get lifeCharacterTitle => 'Charakter-Farm.';

  @override
  String get lifeCharacterAvgLast30d => 'DURCHSCHNITT · LETZTE 30 T';

  @override
  String get lifeCharacterFooter =>
      'Eigenschaftswerte werden automatisch aus der Korrelation von Tagebuch-, Gewohnheits-, Finanz- und Stimmungsdaten berechnet. Sie können nicht manuell geändert werden – sie ändern sich durch das Leben.';

  @override
  String get lifeFreedomTitle => 'Wie weit bis zur Freiheit?';

  @override
  String get lifeFreedomNetWorth => 'Nettovermögen';

  @override
  String get lifeFreedomPassiveIncome => 'Passives Einkommen';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ Mon. · Dividenden + Zinsen';

  @override
  String get lifeFreedomMonthlySpendLabel =>
      'Was du pro Monat ausgeben möchtest';

  @override
  String get lifeFreedomAssumptions => 'ANNAHMEN';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'Monatlicher DCA';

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
  String get lifeGratitudeTitle => 'Die Dankbarkeit von heute.';

  @override
  String get lifeGratitudePrompt => '„3 Dinge für heute …“';

  @override
  String get lifeGratitudeHint1 => 'Erste Sache …';

  @override
  String get lifeGratitudeHint2 => 'Zweite Sache …';

  @override
  String get lifeGratitudeHint3 => 'Dritte Sache …';

  @override
  String get lifeGratitudeSkip => 'Überspringen';

  @override
  String get lifeGratitudeSaved =>
      'Die Dankbarkeit von heute wurde gespeichert.';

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
      'Deine Vision speist deine Ziele und das Ausrichtungs-Panel. Zielausrichtung ansehen →';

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
  String get lifeProjectRequiredResources => 'ERFORDERLICHE RESSOURCEN';

  @override
  String get miscVehicleTopBarLabel => 'Bereiche · Fahrzeug';

  @override
  String get miscVehicleHubChip => '+ Kraftstoff / Service / Vorlage';

  @override
  String get miscVehiclePillToday => 'Heute';

  @override
  String get miscVehiclePillService => 'Service';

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
      'Kraftstoff, Service, Ausgabe oder Wartungsvorlage hinzufügen.';

  @override
  String get miscVehicleSectionQuickAdd => 'SCHNELL HINZUFÜGEN';

  @override
  String get miscVehicleQuickFuelTitle => 'Tankfüllung';

  @override
  String get miscVehicleQuickFuelSub => 'Liter, Preis, Tankstelle';

  @override
  String get miscVehicleQuickServiceTitle => 'Serviceeintrag';

  @override
  String get miscVehicleQuickServiceSub => 'Öl, Filter, Teile';

  @override
  String get miscVehicleQuickExpenseTitle => 'Ausgabe';

  @override
  String get miscVehicleQuickExpenseSub => 'Parken, Maut, Versicherung';

  @override
  String get miscVehicleSectionTemplates => 'WARTUNGSVORLAGEN';

  @override
  String get miscVehicleTplScheduleTitle => 'Serviceplan';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · Standard';

  @override
  String get miscVehicleTplByFuelTitle => 'Nach Kraftstoffart';

  @override
  String get miscVehicleTplByFuelSub => 'Benzin, Diesel, Hybrid/EV-spezifisch';

  @override
  String get miscVehicleTplSeasonalTitle => 'Saisonvorbereitung';

  @override
  String get miscVehicleTplSeasonalSub => 'Winter (Oktober) · Sommer (März)';

  @override
  String get miscVehicleKpiConsumption => 'VERBRAUCH';

  @override
  String get miscVehicleKpiConsumptionSub => 'Ø letzte 30 Tage';

  @override
  String get miscVehicleKpiThisMonth => 'DIESER MONAT';

  @override
  String get miscVehicleKpiMonthly => 'MONATLICH';

  @override
  String get miscVehicleKpiMonthlySub => 'Kraftstoff + Service';

  @override
  String get miscProgramsTopBarLabel => 'Programme';

  @override
  String get miscProgramsHeroSubtitle =>
      'Eine mehrtägige Struktur, schrittweise Entwicklung. Eine viel tiefere Veränderung als eine einzelne Gewohnheit.';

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
  String miscProgramDurationDays(Object days) {
    return '$days Tage';
  }

  @override
  String get miscProgramCtaActive => 'Aktiv';

  @override
  String get miscProgramStart => 'Programm starten';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Du hast das Programm \"$name\" gestartet';
  }

  @override
  String miscLoadFailed(Object error) {
    return 'Laden fehlgeschlagen: $error';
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
    return '\"$name\" wird fortgesetzt';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ Tag $day abgeschlossen · $count neue Routinen hinzugefügt';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Tag $day abgeschlossen';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '\"$name\" neu gestartet';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Du hast das Programm \"$name\" gestartet';
  }

  @override
  String get miscProgramStartButton => 'Programm starten';

  @override
  String get miscProgramSectionDays => 'TAGE';

  @override
  String get miscProgramPauseButton => 'Programm pausieren';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" pausiert — setze jederzeit fort';
  }

  @override
  String get miscProgramAbandonTitle => 'Programm beenden?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\" wird gestoppt. Dein Fortschritt bleibt gespeichert, du kannst neu starten.';
  }

  @override
  String get miscCancel => 'Abbrechen';

  @override
  String get miscProgramAbandonConfirm => 'Beenden';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" gestoppt';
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
    return '\"$name\" ist derzeit pausiert. Setze jederzeit fort — du machst an dem Tag weiter, an dem du aufgehört hast, kein Tag geht verloren.';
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
  String miscProgramDaysCompleted(Object days) {
    return '$days Tage abgeschlossen 🎉';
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
  String miscZRaporuReportCount(Object count) {
    return '$count Berichte';
  }

  @override
  String get miscZRaporuTitle => 'Täglicher Z-Bericht';

  @override
  String get miscZRaporuSubtitle => 'Fasse deinen Tag in 5 Minuten zusammen';

  @override
  String get miscZRaporuMicroTip =>
      'Steigere die Beständigkeit deines täglichen Z-Berichts! Du hast in den letzten 7 Tagen 4 Berichte gesendet.';

  @override
  String get miscZRaporuRecording => 'Aufnahme läuft...';

  @override
  String get miscZRaporuTapToSpeak => 'Zum Sprechen tippen';

  @override
  String get miscZRaporuTextHint => 'Oder hier tippen...';

  @override
  String get miscZRaporuExtractFields => 'Zu extrahierende Bereiche';

  @override
  String get miscZRaporuModuleHealth => 'Gesundheit';

  @override
  String get miscZRaporuModuleFinance => 'Finanzen';

  @override
  String get miscZRaporuModuleEducation => 'Bildung';

  @override
  String get miscZRaporuModuleLife => 'Leben';

  @override
  String get miscZRaporuSubmit => 'Bericht absenden';

  @override
  String get miscZRaporuExtractedData => 'Extrahierte Daten';

  @override
  String get miscZRaporuPreviousReports => 'Frühere Berichte';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count Daten extrahiert';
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
      'Das Abo verlängert sich am Ende jedes Zeitraums automatisch; du kannst jederzeit kündigen. Die Zahlung erfolgt über den App Store / Google Play. ';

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
      'Das ausgewählte Produkt kann derzeit nicht aus dem Store geladen werden. Bitte versuche es in ein paar Sekunden erneut.';

  @override
  String get miscPaywallPurchasePending =>
      'Dein Kauf wartet auf Bestätigung. Du wirst benachrichtigt, sobald er bestätigt ist.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Wiederherstellung fehlgeschlagen: $error';
  }

  @override
  String miscPaywallPurchaseFailed(Object error) {
    return 'Kauf fehlgeschlagen: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain ist eine Premium-Funktion';
  }

  @override
  String get miscPaywallLockedBody =>
      'Starte dein Abo, um alle Bereiche freizuschalten und auf erweiterte Analysen zuzugreifen.';

  @override
  String get miscPaywallUpgrade => 'Upgrade';

  @override
  String get miscWeeklyTopBarLabel => 'Leben · Reflexion';

  @override
  String get miscWeeklyTitle => 'Z-Bericht';

  @override
  String get miscWeeklySectionEssence => 'DIE ESSENZ DIESER WOCHE';

  @override
  String get miscWeeklyCardMood => 'Durchschnittliche Stimmung';

  @override
  String get miscWeeklyCardFocus => 'Fokusstunden';

  @override
  String get miscWeeklyCardHabit => 'Gewohnheiten';

  @override
  String get miscWeeklyCardAlignment => 'Ausrichtung';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEXION · KI';

  @override
  String get miscWeeklySectionRetreat => 'RÜCKZUG MIT 3 FRAGEN';

  @override
  String get miscWeeklyQuestion1Label => 'Frage 1';

  @override
  String get miscWeeklyQuestion2Label => 'Frage 2';

  @override
  String get miscWeeklyQuestion3Label => 'Frage 3';

  @override
  String get miscWeeklySectionThemes => 'THEMENWOLKEN (LETZTE 30T)';

  @override
  String get miscWeeklySaveReport => 'Wochenbericht speichern';

  @override
  String get miscWeeklyPastReports => 'Frühere Berichte (28)';

  @override
  String get miscErrorStateTitle => 'Etwas ist schiefgelaufen';

  @override
  String get onboardingConsentDialogTitle => 'Letzte Bestätigungen';

  @override
  String get onboardingConsentIntro =>
      'Bevor du LifeOS nutzt, benötigen wir die folgenden Zustimmungen:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'Ich habe die Datenschutzrichtlinie gelesen und akzeptiere sie';

  @override
  String get onboardingConsentPrivacyLink => 'Datenschutzrichtlinie lesen';

  @override
  String get onboardingConsentTermsTitle =>
      'Ich akzeptiere die Nutzungsbedingungen';

  @override
  String get onboardingConsentTermsLink => 'Bedingungen lesen';

  @override
  String get onboardingConsentAiTitle =>
      'KI-Funktionen aktivieren (Anfragen werden an Google Gemini gesendet)';

  @override
  String get onboardingConsentAiHint =>
      'Deine bisherigen Daten werden NICHT zum Training der KI verwendet. Du kannst dies später unter Ich → Datenschutz deaktivieren.';

  @override
  String get onboardingConsentSyncTitle => 'Cloud-Synchronisierung (optional)';

  @override
  String get onboardingConsentSyncHint =>
      'Für die Synchronisierung zwischen Geräten. Lass es aus, wenn du möchtest.';

  @override
  String get onboardingConsentCancelButton => 'Abbrechen';

  @override
  String get onboardingConsentConfirmButton => 'Bestätigen & Starten';

  @override
  String get onboardingRecoTopBar => 'Für dich empfohlen';

  @override
  String get onboardingRecoTitle => 'Womit fangen wir an?';

  @override
  String get onboardingRecoSubtitle =>
      'Wähle einen Bereich – ich schlage dir ein wissenschaftlich fundiertes Starterset vor.';

  @override
  String get onboardingRecoFocusSleep => 'Besserer Schlaf';

  @override
  String get onboardingRecoFocusFitness => 'Bewegung';

  @override
  String get onboardingRecoFocusMind => 'Geist / Stress';

  @override
  String get onboardingRecoFocusLearning => 'Lernen / Fokus';

  @override
  String get onboardingRecoFocusNutrition => 'Ernährung';

  @override
  String get onboardingRecoFocusNewHabit => 'Neue Gewohnheit';

  @override
  String get onboardingRecoSeededNote =>
      'Anhand deiner Onboarding-Antworten ausgewählt – ändere es bei Bedarf.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TÄGLICHE ZEIT';

  @override
  String get onboardingRecoTimeLow => 'Wenig · 5 Min';

  @override
  String get onboardingRecoTimeMedium => 'Mittel · 15 Min';

  @override
  String get onboardingRecoTimeHigh => 'Viel · 45 Min';

  @override
  String get onboardingRecoStructureTitle =>
      'Ich möchte ein geführtes Programm';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Fügt eine mehrtägige, schrittweise Reise hinzu.';

  @override
  String get onboardingRecoForYouLabel => 'FÜR DICH';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMM';

  @override
  String get onboardingRecoProgramSubtitle => 'Geführte Reise';

  @override
  String get onboardingRecoRoutinesLabel => 'ROUTINEN';

  @override
  String get onboardingRecoAddAllButton => 'Alle hinzufügen';

  @override
  String get onboardingRecoSkip => 'Vorerst überspringen';

  @override
  String get onboardingPersonaHeaderLabel => 'IDENTITÄTSAUSWAHL';

  @override
  String get onboardingPersonaTitle => 'Wer bist du?';

  @override
  String get onboardingPersonaSubtitle =>
      'Deine Wahl baut LifeOS um dich herum auf – Dashboards, Standardziele und KI-Vorschläge richten sich danach.';

  @override
  String get onboardingPersonaConfirmEmpty => 'WÄHLE EINE IDENTITÄT';

  @override
  String get onboardingPersonaConfirmSelected => 'MEINE IDENTITÄT BESTÄTIGEN →';

  @override
  String get onboardingPersonaAthleteTitle => 'Sportler:in';

  @override
  String get onboardingPersonaAthleteTagline => 'Leistung, Erholung, Training';

  @override
  String get onboardingPersonaProfessionalTitle => 'Berufstätige:r';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Produktivität, Finanzen, Balance';

  @override
  String get onboardingPersonaStudentTitle => 'Student:in';

  @override
  String get onboardingPersonaStudentTagline => 'Lernen, Karteikarten, Fokus';

  @override
  String get onboardingPersonaParentTitle => 'Elternteil';

  @override
  String get onboardingPersonaParentTagline => 'Familie, Routine, Planung';

  @override
  String get onboardingPersonaRetireeTitle => 'Rentner:in';

  @override
  String get onboardingPersonaRetireeTagline => 'Gesundheit, Soziales, Hobbys';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Unternehmer:in';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKRs, Kennzahlen, Wachstum';

  @override
  String get onboardingPersonaCustomTitle => 'Individuell';

  @override
  String get onboardingPersonaCustomTagline =>
      'Alle Dashboards aktiv, richte es selbst ein';

  @override
  String get onboardingHealthAppBarTitle => 'Gesundheitsprofil';

  @override
  String get onboardingHealthStep1Title => 'Grundlegende Angaben';

  @override
  String get onboardingHealthStep1Desc =>
      'Wir benötigen diese, um deinen Grundumsatz und Gesamtenergiebedarf genau zu berechnen.';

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
      'Gibt es aktive Erkrankungen, Allergien oder Medikamente?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Medizinischen Eintrag hinzufügen (optional)';

  @override
  String get onboardingHealthStep3Title => 'Hauptziel';

  @override
  String get onboardingHealthStep3Desc => 'Was möchtest du erreichen?';

  @override
  String get onboardingHealthGoalCut => 'Fettabbau';

  @override
  String get onboardingHealthGoalBulk => 'Masseaufbau';

  @override
  String get onboardingHealthGoalMaintain => 'Halten';

  @override
  String get onboardingHealthGoalRecomp => 'Rekomposition';

  @override
  String get onboardingHealthStep4Title => 'Aktivitätsniveau';

  @override
  String get onboardingHealthStep4Desc => 'Wie aktiv bist du im Durchschnitt?';

  @override
  String get onboardingHealthActivitySedentary => 'Sitzend (1.2)';

  @override
  String get onboardingHealthActivityLight => 'Leicht (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'Mäßig (1.55)';

  @override
  String get onboardingHealthActivityActive => 'Aktiv (1.725)';

  @override
  String get onboardingHealthStep5Title => 'Ernährungspräferenz';

  @override
  String get onboardingHealthStep5Desc =>
      'Wie möchtest du deine Makronährstoffe verteilen?';

  @override
  String get onboardingHealthDietBalanced => 'Ausgewogen';

  @override
  String get onboardingHealthDietHighProtein => 'Proteinreich';

  @override
  String get onboardingHealthDietLowCarb => 'Kohlenhydratarm';

  @override
  String get onboardingHealthStep6Title => 'Trainingsstruktur';

  @override
  String get onboardingHealthStep6Desc =>
      'Lege deinen wöchentlichen Trainingssplit fest.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Entwurf der Split-Struktur... Tippe vorerst auf Weiter.';

  @override
  String get onboardingHealthStep7Title => 'Übungs-Builder';

  @override
  String get onboardingHealthStep7Desc => 'Wähle deine Übungen für jeden Tag.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Erstelle deine Routine... Tippe auf Weiter, um zum Cardio zu gelangen';

  @override
  String get onboardingHealthStep8Title => 'Cardio-Ziel';

  @override
  String get onboardingHealthStep8Desc => 'Wöchentliche Zielminuten.';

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
  String get onboardingHealthStep11Title => 'Überprüfen & Engine aufbauen';

  @override
  String get onboardingHealthStep11Desc =>
      'Hier sind deine berechneten Basiswerte.';

  @override
  String get onboardingHealthSummaryGoal => 'Ziel';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Zielkalorien';

  @override
  String get onboardingHealthSummaryProtein => 'Protein';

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
  String get onboardingFinanceAppBarTitle => 'Finanz-Einrichtung';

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
  String get onboardingFinancePayFreqLabel => 'ZAHLUNGSHÄUFIGKEIT';

  @override
  String get onboardingFinancePayWeekly => 'Wöchentlich';

  @override
  String get onboardingFinancePayBiweekly => 'Zweiwöchentlich';

  @override
  String get onboardingFinancePayMonthly => 'Monatlich';

  @override
  String get onboardingFinanceStep2Title => 'Monatliche Zahlen';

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
      'Hast du aktive Schulden oder laufende Verpflichtungen?';

  @override
  String get onboardingFinanceDebtNo => 'Keine Schulden';

  @override
  String get onboardingFinanceDebtYes => 'Schulden vorhanden';

  @override
  String get onboardingFinanceObligationLabel => 'VERPFLICHTUNGSGRAD';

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
      'Wie wohl fühlst du dich mit Anlagerisiko?';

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
      'Füge bei Bedarf deine vorhandenen Vermögenswerte hinzu. Du kannst diesen Schritt überspringen.';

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
  String get onboardingFinanceMonthlySavings => 'Monatliche Ersparnisse';

  @override
  String get onboardingFinanceEmergencyFundTarget => 'Notgroschen-Ziel';

  @override
  String get onboardingFinanceStep7Title => 'Überprüfen & Erstellen';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Deine Finanzumgebung ist bereit.';

  @override
  String get onboardingFinanceSubmitButton => 'Einrichtung beenden';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Einkommensart';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Zahlungshäufigkeit';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Fixkosten';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Risikoprofil';

  @override
  String get onboardingFinanceSummaryHorizon => 'Horizont';

  @override
  String get onboardingFinanceSummaryAssets => 'Vermögenswerte';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Zielersparnis';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Vermögenswert hinzufügen';

  @override
  String get onboardingFinanceAssetFieldType => 'Art';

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
  String get routinesBrowseTemplates => 'Vorlagen durchsuchen';

  @override
  String get routinesDeleteDialogTitle => 'Routine löschen?';

  @override
  String get routinesCancel => 'Abbrechen';

  @override
  String get routinesDelete => 'Löschen';

  @override
  String get routinesGentleStreakTooltip => 'Sanfte Serie: 1 Auslassen erlaubt';

  @override
  String get routinesCompleteTodayTooltip => 'Heute erledigen';

  @override
  String get routinesDetailTopBarTitle => 'Routine';

  @override
  String get routinesPillCritical => 'Kritisch';

  @override
  String get routinesPillGentleStreak => 'Sanfte Serie';

  @override
  String get routinesPillStrictStreak => 'Strenge Serie';

  @override
  String get routinesHeatmapSectionLabel => 'LETZTE 12 WOCHEN';

  @override
  String get routinesConsistencySectionLabel =>
      'BESTÄNDIGKEIT · 7-TAGE-DURCHSCHNITT';

  @override
  String get routinesEditButton => 'Bearbeiten';

  @override
  String get routinesCompleteTodayButton => 'Heute erledigen';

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
      'Deine Beständigkeitskurve erscheint hier, sobald du einige Tage abgeschlossen hast.';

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
      'Füge deine eigene statt einer Vorlage hinzu. Alles auf einem Bildschirm.';

  @override
  String get routinesBuilderNameLabel => 'Name';

  @override
  String get routinesBuilderNameHint => 'z. B. 10 Min. Morgenmeditation';

  @override
  String get routinesBuilderIdentityLabel => 'Identität · Warum (optional)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Wer wirst du durch diese Routine? Identitätsbasierte Gewohnheiten halten länger.';

  @override
  String get routinesBuilderIdentityHint =>
      'z. B. Ich möchte ein gesunder und disziplinierter Mensch sein';

  @override
  String get routinesBuilderTrackTypeLabel => 'Wie verfolgst du es?';

  @override
  String get routinesKindCheckbox => 'Häkchen';

  @override
  String get routinesKindQuantity => 'Anzahl';

  @override
  String get routinesKindDuration => 'Dauer (Min.)';

  @override
  String get routinesKindTargetByDate => 'Mit Frist';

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
      'Aufhör-Routine: Du vermeidest etwas, das du nicht tun willst (Alkohol, Bildschirm, Rauchen…). Markiere jeden sauberen Tag — deine Serie zählt „saubere Tage“.';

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
      'Automatisch aus Gesundheit abschließen (optional)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect markiert diese Routine automatisch, sobald deine Tagesschritte 7.000 überschreiten. Die Berechtigung wird auf dem Gerät angefragt.';

  @override
  String get routinesHealthSleepExplainer =>
      'Diese Routine wird automatisch abgeschlossen, sobald dein Nachtschlaf 6 Stunden (360 Min.) überschreitet. Die Berechtigung wird auf dem Gerät angefragt.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Diese Routine wird automatisch abgeschlossen, wenn an diesem Tag ein Training aufgezeichnet ist. Die Berechtigung wird auf dem Gerät angefragt.';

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
      'z. B. Jeden Tag direkt nach dem Aufwachen';

  @override
  String get routinesReminderLabel => 'Erinnerung';

  @override
  String get routinesReminderNone => 'Keine Erinnerung (hinzufügen)';

  @override
  String get routinesReminderComingSoon =>
      'Das Benachrichtigungssystem kommt in einem zukünftigen Update; vorerst wird es nur gespeichert.';

  @override
  String get routinesCriticalLabel => 'Kritische Routine';

  @override
  String get routinesCriticalSub =>
      'Diese Routine auszulassen gibt dem Tag eine „halb erledigt“-Wertung';

  @override
  String get routinesGentleStreakLabel => 'Sanfte Serie';

  @override
  String get routinesGentleStreakSub =>
      'An: 1 Auslassen erlaubt. Aus: streng — ein einziges Verpassen setzt die Serie zurück.';

  @override
  String get routinesSaveChangesButton => 'Änderungen speichern';

  @override
  String get routinesSaveRoutineButton => 'Routine speichern';

  @override
  String get routinesNotifTrackerComingSoon =>
      'Benachrichtigungen und Tracker-Verknüpfung kommen in einem zukünftigen Update.';

  @override
  String get routinesInsightsTopBar => 'Einblicke';

  @override
  String get routinesInsightsEmpty =>
      'Noch keine Routinen. Deine Einblicke erscheinen hier, sobald du einige Routinen hinzufügst und abschließt.';

  @override
  String get routinesInsightsHeading => 'Routine-Einblicke';

  @override
  String get routinesStatActive => 'Aktive Routinen';

  @override
  String get routinesStatTotalCompletions => 'Abschlüsse gesamt';

  @override
  String get routinesStatLast30 => 'Letzte 30 Tage';

  @override
  String get routinesStatConsistency => 'Beständigkeit';

  @override
  String get routinesInsightMostConsistent => 'Am beständigsten';

  @override
  String get routinesInsightStrongestWeekday => 'Dein stärkster Tag';

  @override
  String get routinesModuleBreakdownLabel => 'MODUL-AUFSCHLÜSSELUNG';

  @override
  String get routinesHealthSectionLabel => 'GESUNDHEIT';

  @override
  String get routinesHealthSyncDescription =>
      'Liest Schritt-, Schlaf- und Trainingsdaten aus Apple Health / Health Connect und schließt passende Routinen automatisch ab. Die Berechtigung wird auf dem Gerät angefragt.';

  @override
  String get routinesHealthSyncFailed =>
      'Gesundheitsdaten konnten nicht gelesen werden — Berechtigung auf dem Gerät erforderlich.';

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
  String get routinesTodaySeeAll => 'Alle anzeigen';

  @override
  String get routinesTodayEmptyTitle => 'Du hast noch keine Routinen';

  @override
  String get routinesTodayEmptySubtitle =>
      'Wähle eine aus der Vorlagenbibliothek oder erstelle deine eigene Routine';

  @override
  String get routinesTodayGentleStreakTooltip => 'Sanfte Serie';

  @override
  String get routinesTodayCompleteTooltip => 'Erledigen';

  @override
  String get routinesMonthJan => 'Jan';

  @override
  String get routinesMonthFeb => 'Feb';

  @override
  String get routinesMonthMar => 'Mär';

  @override
  String get routinesMonthApr => 'Apr';

  @override
  String get routinesMonthMay => 'Mai';

  @override
  String get routinesMonthJun => 'Jun';

  @override
  String get routinesMonthJul => 'Jul';

  @override
  String get routinesMonthAug => 'Aug';

  @override
  String get routinesMonthSep => 'Sep';

  @override
  String get routinesMonthOct => 'Okt';

  @override
  String get routinesMonthNov => 'Nov';

  @override
  String get routinesMonthDec => 'Dez';

  @override
  String get settingsTopBarTitle => 'Einstellungen';

  @override
  String get settingsHeroTitle => 'Ich.';

  @override
  String get settingsSectionProfile => 'PROFIL';

  @override
  String get settingsRowIdentityTitle => 'Deine Identität';

  @override
  String get settingsRowIdentitySub => 'Biometrie, Ziele, Schlaffenster';

  @override
  String get settingsRowMentorPersonaTitle => 'Mentor-Persona';

  @override
  String get settingsRowMentorPersonaSub => 'Wähle den KI-Coaching-Ton';

  @override
  String get settingsRowAiMemoryTitle => 'KI-Gedächtnis';

  @override
  String get settingsRowAiMemorySub =>
      'Fakten, die sich die KI über dich merkt';

  @override
  String get settingsRowRoutinesTitle => 'Meine Routinen';

  @override
  String get settingsRowRoutinesSub =>
      'Aktive Routinen ansehen, abschließen, bearbeiten';

  @override
  String get settingsRowInsightsTitle => 'Einblicke';

  @override
  String get settingsRowInsightsSub =>
      'Konsistenz, stabilste Routine, Modulverteilung';

  @override
  String get settingsRowBrainSetupTitle => 'Gehirn-Einrichtung';

  @override
  String get settingsRowBrainSetupSub =>
      'Versorge das Gehirn mit Gesundheitsprofil + aktuellem/Traum-Ich + Zielen';

  @override
  String get settingsRowBrainInsightsTitle => 'Gehirn-Einblicke';

  @override
  String get settingsRowBrainInsightsSub =>
      'Bereichsübergreifende Muster + stelle dem Gehirn persönliche Fragen';

  @override
  String get settingsRowZReportTitle => 'Z-Bericht (Täglich)';

  @override
  String get settingsRowZReportSub =>
      'Verarbeite den Tag abends per Sprache/Text ins Gehirn';

  @override
  String get settingsRowBrainSettingsTitle => 'Gehirn-Einstellungen';

  @override
  String get settingsRowBrainSettingsSub =>
      'Modellstatus + Download + Datenschutz + Gehirn zurücksetzen';

  @override
  String get settingsRowProgramsTitle => 'Programme';

  @override
  String get settingsRowProgramsSub =>
      'Mehrtägige Programme — 21-Tage-Morgenreset usw.';

  @override
  String get settingsRowHouseholdTitle => 'Haushalt';

  @override
  String get settingsRowHouseholdSub => 'Daten mit Familie / Partner teilen';

  @override
  String get settingsSectionFinance => 'FINANZEN';

  @override
  String get settingsRowCategoryRulesTitle => 'Automatische Kategorieregeln';

  @override
  String get settingsRowCategoryRulesSub => 'Händler → Kategoriezuordnung';

  @override
  String get settingsRowSubscriptionsTitle => 'Abonnements';

  @override
  String get settingsRowSubscriptionsSub =>
      'Aktive + ungenutzte Abos verfolgen';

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
      'Cloud-Synchronisierung stoppt auf diesem Gerät';

  @override
  String get settingsSignOutDialogTitle => 'Abmelden?';

  @override
  String get settingsSignOutDialogBody =>
      'Deine lokalen Daten bleiben auf diesem Gerät. Die Cloud-Synchronisierung pausiert, bis du dich erneut anmeldest.';

  @override
  String get settingsSignedOutSnack => 'Abgemeldet.';

  @override
  String settingsSignOutFailedSnack(Object error) {
    return 'Abmelden fehlgeschlagen: $error';
  }

  @override
  String get settingsRowPlansTitle => 'Tarife / Upgrade';

  @override
  String get settingsRowPlansSub =>
      'Free / Mittel / Voll — 1 Monat kostenlos testen';

  @override
  String get settingsSectionData => 'DATEN';

  @override
  String get settingsRowCategoriesTitle => 'Kategorien';

  @override
  String get settingsRowCategoriesSub =>
      'Aktive + archivierte Tracking-Kategorien';

  @override
  String get settingsRowTemplateLibraryTitle => 'Vorlagenbibliothek';

  @override
  String get settingsRowTemplateLibrarySub =>
      '60+ fertige Pläne · Training, Ernährung, Finanzen, Gewohnheiten';

  @override
  String get settingsRowSyncNowTitle => 'Jetzt synchronisieren';

  @override
  String get settingsRowSyncNowSub => 'Manuelle Synchronisierung mit der Cloud';

  @override
  String get settingsSyncStartedSnack => 'Synchronisierung gestartet.';

  @override
  String get settingsRowExportTitle => 'Exportieren';

  @override
  String get settingsRowExportSub => 'JSON / CSV herunterladen';

  @override
  String get settingsRowDoctorReportTitle => 'Arztbericht (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Teile eine klare Zusammenfassung deiner Gesundheitsdaten';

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
      'Das PDF wird zur einfachen Weitergabe an Fachpersonal auf Englisch erstellt. Nichts verlässt dein Gerät, es sei denn, du teilst es.';

  @override
  String get doctorReportGenerate => 'Erstellen & teilen';

  @override
  String doctorReportFailed(Object error) {
    return 'Bericht konnte nicht erstellt werden: $error';
  }

  @override
  String get settingsRowBackupTitle => 'Sicherung';

  @override
  String get settingsRowBackupSub => 'iCloud / Google Drive';

  @override
  String get settingsRowArchiveTitle => 'Archiv';

  @override
  String get settingsRowArchiveSub => 'Alle Monatsberichte';

  @override
  String get settingsSectionDiagnostics => 'DIAGNOSE';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnose';

  @override
  String get settingsRowDiagnosticsSub => 'App-Health-Logs, Absturzberichte';

  @override
  String get settingsRowHealthLogsTitle => 'Health-Logs';

  @override
  String get settingsRowHealthLogsSub => 'Detailliertes App-Health-Journal';

  @override
  String get settingsRowPrivacyTitle => 'Datenschutz';

  @override
  String get settingsRowPrivacySub => 'DSGVO & Sentry-Opt-out';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String get settingsRowPrivacyPolicySub => 'Datennutzung, DSGVO, KVKK';

  @override
  String get settingsRowTermsTitle => 'Nutzungsbedingungen';

  @override
  String get settingsRowTermsSub => 'Servicebedingungen, Abo-Regeln';

  @override
  String get settingsSectionAccountActions => 'KONTOAKTIONEN';

  @override
  String get settingsRowDeleteAccountTitle => 'Mein Konto dauerhaft löschen';

  @override
  String get settingsRowDeleteAccountSub =>
      'Alle deine Daten werden gelöscht. Nicht rückgängig zu machen.';

  @override
  String get settingsAppFooter =>
      'LifeOS v1.5.0 · Offline-first persönliches Lebens-Betriebssystem.';

  @override
  String get settingsDeleteDialogTitle => 'Konto löschen';

  @override
  String get settingsDeleteConfirmWord => 'LÖSCHEN';

  @override
  String get settingsDeleteDialogIntro =>
      'Wenn du dein Konto löschst, passiert Folgendes:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• Alle deine Daten (Gewohnheiten, Ziele, Logs) werden gelöscht.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Falls du ein aktives Abo hast, musst du es separat im App Store/Play kündigen.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Gib zur Bestätigung unten \"LÖSCHEN\" ein:';

  @override
  String get settingsCancelButton => 'Abbrechen';

  @override
  String get settingsDeleteAccountButton => 'Mein Konto löschen';

  @override
  String get settingsAccountDeletedSnack =>
      'Dein Konto wurde gelöscht. Du wirst abgemeldet ...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Konto konnte nicht gelöscht werden: $error';
  }

  @override
  String get settingsHouseholdCreateDialogTitle => 'Haushalt erstellen';

  @override
  String get settingsHouseholdCreateDialogHint => 'Zuhause';

  @override
  String get settingsHouseholdJoinDialogTitle => 'Mit Code beitreten';

  @override
  String get settingsHouseholdJoinedSnack =>
      'Du bist dem Haushalt beigetreten.';

  @override
  String get settingsHouseholdOfflineSnack =>
      'Um einen Haushalt zu teilen, erstelle zuerst ein Konto — Einstellungen → Konto.';

  @override
  String get settingsDialogDismissButton => 'Verwerfen';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsHouseholdEmptyHero => 'Haushalt.';

  @override
  String get settingsHouseholdEmptyLabel => 'NOCH KEIN HAUSHALT';

  @override
  String get settingsHouseholdEmptyQuote =>
      '\"Erstelle einen Haushalt — Partner, Kind oder Gast kann die von dir gewählten Bereiche mit dir teilen.\"';

  @override
  String get settingsHouseholdCreateButton => 'Haushalt erstellen';

  @override
  String get settingsHouseholdJoinButton => 'Mit Code beitreten';

  @override
  String settingsHouseholdDetailHero(Object name) {
    return 'Haushalt: $name.';
  }

  @override
  String settingsHouseholdMembersShares(Object count) {
    return '$count MITGLIEDER · 5 FREIGABEN';
  }

  @override
  String get settingsHouseholdFooter =>
      'Die Freigabe erfolgt in Echtzeit; ein Eintrag eines Mitglieds erscheint sofort bei allen. Der Eigentümer kann jederzeit auf alle Daten zugreifen.';

  @override
  String get settingsHouseholdSelf => 'Du';

  @override
  String get settingsHouseholdRoleOwnerQuoted => '\"Eigentümer\"';

  @override
  String settingsHouseholdMemberSince(Object date) {
    return 'Mitglied\n$date';
  }

  @override
  String settingsHouseholdRoleQuoted(Object role) {
    return '\"$role\"';
  }

  @override
  String get settingsHouseholdRoleOwner => 'Eigentümer';

  @override
  String get settingsHouseholdRolePartner => 'Partner';

  @override
  String get settingsHouseholdRoleGuest => 'Gast';

  @override
  String get settingsHouseholdShareLevelFull => 'Vollzugriff';

  @override
  String get settingsHouseholdShareLevelReadOnly => 'schreibgeschützt';

  @override
  String get settingsHouseholdShareNotShared => 'nicht geteilt';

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
  String get settingsHouseholdGenerateInviteLoading =>
      'Einladungscode wird generiert …';

  @override
  String get settingsHouseholdGenerateInvite => 'Einladungscode generieren';

  @override
  String get settingsHouseholdInviteHintQuote =>
      '\"Der Code ist 72 Stunden gültig. Ein neues Mitglied sieht nur die von dir erteilten Berechtigungen.\"';

  @override
  String get settingsHouseholdShareCodeQuote =>
      '\"Teile diesen Code — gültig, bis eine Person beitritt.\"';

  @override
  String get settingsHouseholdCodeValid72h => '72 Stunden gültig';

  @override
  String get settingsHouseholdCopyButton => 'Kopieren';

  @override
  String get settingsHouseholdShareButton => 'Teilen';

  @override
  String get settingsMemoryHero => 'Woran sich die KI erinnert.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count FAKTEN GESPEICHERT';
  }

  @override
  String get settingsMemoryComposerHint => 'Neuen Fakt hinzufügen ...';

  @override
  String get settingsMemoryAddPreviewQuote =>
      '\"Ich speichere das in der Kategorie Leben mit 72 % Sicherheit. Im nächsten Chat berücksichtige ich es.\"';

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
      'Die KI liest diese Fakten vor jeder Antwort und passt sie für dich an.';

  @override
  String get settingsMentorSaveButton => 'Speichern';

  @override
  String get settingsMentorSectionLabel => 'MENTOR-PERSONA';

  @override
  String get settingsMentorIntroQuote =>
      '\"Wähle einen Ton. Die KI gibt all ihre Antworten in dieser Stimme.\"';

  @override
  String get settingsMentorPersonaCalmName => 'Ruhiger Coach';

  @override
  String get settingsMentorPersonaToughName => 'Harter Coach';

  @override
  String get settingsMentorPersonaStoicName => 'Stoischer Weiser';

  @override
  String get settingsMentorFooter =>
      'Die Persona bestimmt die täglichen Formulierungen der KI, Reflexionsfragen und Z-Bericht-Zusammenfassungen. Du kannst sie jederzeit im Chat ändern.';

  @override
  String get settingsProfileAppBarTitle => 'Profil';

  @override
  String get settingsProfileSectionPersonal => 'Persönliche Daten';

  @override
  String get settingsProfileFieldFullName => 'Vor- und Nachname';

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
  String get settingsProfileGoalDailyWater => 'Tägliches Wasser';

  @override
  String get settingsProfileGoalSleep => 'Schlafziel';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Wöchentliches Training';

  @override
  String get settingsProfileGoalMonthlySavings => 'Monatliche Ersparnis';

  @override
  String get settingsProfileGoalYearlyReading => 'Jährliches Lesen';

  @override
  String get settingsProfileUnitHours => 'Std.';

  @override
  String get settingsProfileUnitDays => 'Tage';

  @override
  String get settingsProfileUnitBooks => 'Bücher';

  @override
  String get settingsProfileSectionPreferences => 'Einstellungen';

  @override
  String get settingsProfileFieldLanguage => 'Sprache';

  @override
  String get settingsProfileFieldTheme => 'Design';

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
  String todayStreakDays(Object days) {
    return '$days Tage';
  }

  @override
  String get todaySectionQuickAdd => 'SCHNELLEINGABE';

  @override
  String get todayQuickChipWeight => '+ Gewicht';

  @override
  String get todayQuickChipMeal => '+ Mahlzeit';

  @override
  String get todayQuickChipTransaction => '+ Transaktion';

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
  String get todayTabAreas => 'Bereiche';

  @override
  String get todayTabInsights => 'Einblicke';

  @override
  String get todayTabMe => 'Ich';

  @override
  String get todayHowComputedHeader => 'WIE ES BERECHNET WIRD';

  @override
  String get todaySleepTitle => 'Schlaf';

  @override
  String get todaySleepManualEntryHeader => 'MANUELLE SCHLAFEINGABE';

  @override
  String get todaySleepBedtime => 'Schlafenszeit';

  @override
  String get todaySleepWaketime => 'Aufwachzeit';

  @override
  String get todaySleepSol => 'Einschlafphase (SOL)';

  @override
  String get todaySleepWaso => 'Nächtliches Erwachen (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count Min';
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
  String get todayStressFactorBreakdownHeader => 'FAKTORAUFSCHLÜSSELUNG';

  @override
  String get todayStressManualInputsHeader => 'MANUELLE EINGABEN (OPTIONAL)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'Ruhe-HF (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Stresswert speichern';

  @override
  String get todayStressFactorDefaultSuffix => ' (Standard)';

  @override
  String get todayDietTitle => 'Ernährung';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '$kcal kcal übrig';
  }

  @override
  String get todayDietCustomFoodHeader => 'EIGENES GERICHT HINZUFÜGEN';

  @override
  String get todayDietFoodNameHint => 'Name des Gerichts';

  @override
  String get todayAddButton => 'Hinzufügen';

  @override
  String get todayHydrationTitle => 'Flüssigkeitszufuhr';

  @override
  String get todaySectionQuickAddShort => 'SCHNELL HINZUFÜGEN';

  @override
  String get todayHydrationCustomMlHint => 'Eigene ml';

  @override
  String get todayHydrationTodaysLogHeader => 'HEUTIGE EINTRÄGE';

  @override
  String todayHydrationRecordCount(Object count) {
    return '$count Einträge';
  }

  @override
  String get todayHydrationEmpty => 'Noch keine Einträge.';

  @override
  String get todayMedsTitle => 'Medikamente & Nahrungsergänzung';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total eingenommen';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count übrig';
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
  String get todayMoodTitle => 'Stimmungs-Tracking';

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
  String get todayMoodGratitudeHint => 'Deine Dankbarkeitsnotiz ...';

  @override
  String get todayMoodJournalNoteHeader => 'TAGEBUCHNOTIZ';

  @override
  String get todayMoodJournalNoteHint => 'Wie war dein Tag ...';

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
  String get todayCardioTitle => 'Cardio';

  @override
  String get todayCardioCustomMinutesHint => 'Eigene Minuten';

  @override
  String get todaySaveButtonAlt => 'Speichern';

  @override
  String get todayWorkoutTitle => 'Training';

  @override
  String get todayWorkoutRestDay => 'Ruhetag – kein Training.';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return '$done/$total Sätze abgeschlossen';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Satz $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count Wdh.';
  }

  @override
  String get todayStretchTitle => 'Dehnen & Mobilität';

  @override
  String get todayLifestyleTitle => 'Lebensstil-Tagebuch';

  @override
  String get todayLifestyleCaffeine => 'Koffein';

  @override
  String get todayLifestyleCaffeineSub => 'Tassen heute';

  @override
  String get todayLifestyleAlcohol => 'Alkohol';

  @override
  String get todayLifestyleAlcoholSub => 'Einheiten heute';

  @override
  String get todayLifestyleScreenTime => 'Bildschirmzeit';

  @override
  String get todayLifestyleOutdoorTime => 'Zeit im Freien';

  @override
  String get todayLifestyleSocial => 'Soziale Interaktion';

  @override
  String get todayLifestyleSocialSub => 'bedeutsame Kontakte';

  @override
  String get todayLifestyleStressLevel => 'Stressniveau';

  @override
  String get todayLifestyleStressCalm => 'Ruhig';

  @override
  String get todayLifestyleStressMax => 'Max';

  @override
  String get todayLifestyleNotes => 'Notizen';

  @override
  String get todayLifestyleNotesHint => 'Etwas Bemerkenswertes heute ...';

  @override
  String get todayLifestyleSave => 'Tagebuch speichern';

  @override
  String get todayLifestyleSavedSnack => 'Lebensstil-Tagebuch gespeichert';

  @override
  String authResetLinkSent(Object email) {
    return 'Zurücksetzungslink an $email gesendet';
  }

  @override
  String authResetFailed(Object error) {
    return 'Zurücksetzung konnte nicht gesendet werden: $error';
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
    return '$percent% · Grenze überschritten';
  }

  @override
  String lifeDashboardGoalsStreak(Object habitCount, Object streak) {
    return '$habitCount Ziele aktiv · $streak-Tage-Serie';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return 'Heute $completed/$total abgeschlossen';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return 'Noch $weeks Wochen';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Priorität $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Möchtest du das Ziel \"$title\" wirklich löschen?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · Zyklus $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$total Zyklen · Herzschlag 64 → 58 bpm';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"In deinem aktuellen Tempo – also vierteljährliches DCA, 38 % Sparquote – bist du mit $age frei.\"';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'in $years Jahren · 4 % sichere Entnahmerate';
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
  String lifeVisionReadQuote(Object count) {
    return '\"Du hast es im Dezember 2025 geschrieben und in den letzten 4 Monaten 3-mal gelesen. $count Absätze sind noch unverändert.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'HEUTIGE EINTRÄGE ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, Object count) {
    return '$value $unit • $count Einträge';
  }

  @override
  String logEditRecordsCount(Object count) {
    return '$count Einträge';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Wert: $value $unit';
  }

  @override
  String onboardingItemsCount(Object count) {
    return '$count Elemente';
  }

  @override
  String onboardingSetupFailedRetry(Object error) {
    return 'Einrichtung fehlgeschlagen: $error. Versuch es erneut.';
  }

  @override
  String onboardingSetupFailed(Object error) {
    return 'Einrichtung fehlgeschlagen: $error';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days Tage';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return 'Deine \"$programName\"-Reise ist abgeschlossen. Du hast $completed/$total Tage markiert ($consistency% Beständigkeit)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · $missedDays Tage verpasst';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Woche $week ist vorbei und du hast fast jeden Tag markiert ($days/7). Du kommst in den Rhythmus von \"$program\" — vergiss nicht, wie schwer sich das, was du diese Woche ausgelassen hast, einmal anfühlte. Letzte Woche war es vielleicht noch fern; jetzt wird es zur Gewohnheit. Dieses Tempo ist großartig.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'In Woche $week hast du an $days/7 Tagen den Schritt gemacht. Körper und Geist passen sich an — du bist über der Hälfte, und das ist eine nachhaltige Rate. Was hatten die Tage gemeinsam, an denen du nicht ausgelassen hast? Versuche, dieses Umfeld nächste Woche beizubehalten.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 für Woche $week. Das ist nicht wenig — besser als null. Mach dir wegen der verpassten Tage keine Vorwürfe; der Grund ist nicht Faulheit, sondern ein fehlender Auslöser oder zu viel Schwierigkeit. Verkleinere einen Schritt: Versuch z. B. 3 statt 10 Minuten. Fang nächste Woche an.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'Woche $week ist abgeschlossen. Es hat noch nicht geklappt, und das ist in Ordnung. Die meisten Menschen fallen am Anfang, stehen auf und versuchen es erneut. Das Programm wartet nicht auf dich — du kannst jederzeit bei Tag 1 anfangen. Was hat diese Woche gefehlt? Behebe das und komm zum Programm zurück.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Täglich um $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · $count Mal in den letzten 30 Tagen';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ $count Routinen aus Gesundheitsdaten abgeschlossen.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" für heute abgeschlossen';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total Routinen gespeichert';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · aus einer Vorlage oder von Grund auf';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown angezeigt';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '\"$name\" wird gelöscht. Diese Aktion kann nicht rückgängig gemacht werden.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Erinnerung $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ \"$name\" aktualisiert';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Routine \"$name\" erstellt';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Ende: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Ziel: $target · was hast du heute gemacht?';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count Expertenvorlagen · auswählen → anpassen → verwenden';
  }

  @override
  String templatesCount(Object count) {
    return '$count Vorlagen';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count Schritte';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Vorlage';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count Elemente';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Anpassung von \"$title\" bald verfügbar';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Keine Ergebnisse für \"$query\"';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '\"E-Mail und Passwort sind erforderlich.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"Das Passwort erfüllt die Sicherheitsanforderungen nicht.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"Sieh in deinen E-Mails nach — bestätige dein Konto.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"E-Mail oder Passwort stimmen nicht überein. Möchtest du es noch einmal versuchen?\"';

  @override
  String get authForgotPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get authForgotPasswordBody =>
      'An deine E-Mail-Adresse wird ein Link zum Zurücksetzen gesendet.';

  @override
  String get authEmailHint => 'E-Mail';

  @override
  String get authCancel => 'Abbrechen';

  @override
  String get authSend => 'Senden';

  @override
  String get authErrorValidEmailRequired =>
      '\"Eine gültige E-Mail-Adresse ist erforderlich.\"';

  @override
  String get authWelcomeTitle => 'Willkommen bei\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '\"Deine Daten gehören dir.\"';

  @override
  String get authEmailLabel => 'E-MAIL';

  @override
  String get authEmailSampleHint => 'name@beispiel.com';

  @override
  String get authPasswordLabel => 'PASSWORT';

  @override
  String get authForgotPasswordLink => 'Passwort vergessen';

  @override
  String get authPasswordMinHint => 'mindestens 8 Zeichen';

  @override
  String get authErrorLabel => 'FEHLER';

  @override
  String get authCreateAccount => 'Konto erstellen';

  @override
  String get authSignIn => 'Anmelden';

  @override
  String get authLegalPrefix => 'Indem du fortfährst, akzeptierst du die ';

  @override
  String get authTermsOfUse => 'Nutzungsbedingungen';

  @override
  String get authLegalAnd => ' und ';

  @override
  String get authPrivacyPolicy => 'Datenschutzrichtlinie';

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
    return '✓ \"$name\" heute erledigt';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" gelöscht';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" erledigt';
  }

  @override
  String get routineReminderChannelName => 'Routine-Erinnerungen';

  @override
  String get routineReminderChannelDesc =>
      'Tägliche Erinnerungen für deine Routinen';

  @override
  String get routineReminderBodyCalm =>
      'Ein sanfter Anstoß: deine Routine wartet — wann immer du bereit bist.';

  @override
  String get routineReminderBodyTough =>
      'Keine Ausreden. Zieh die heutige Routine durch — jetzt.';

  @override
  String get routineReminderBodyStoic =>
      'Was in deiner Macht liegt: diese Routine. Kümmere dich darum.';

  @override
  String get routineReminderActionDone => 'Erledigt';

  @override
  String get logEditTopBarLabel => 'Log · Bearbeiten';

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
  String get financeBudgetMonthHeader => 'DIESER MONAT · APRIL';

  @override
  String get financeSubsRoleTagFinance => 'FINANZEN';

  @override
  String get financeSubsSectionActive => 'AKTIV · 5';

  @override
  String get financeSubsSectionUnused => 'UNGENUTZT · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Lebens-Setup';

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
      'Beschreibe die Person, die du werden möchtest.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'z. B. Ein disziplinierter, finanziell unabhängiger Schöpfer, der nach eigenen Regeln lebt.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'IDENTITÄTS-TAGS';

  @override
  String get onboardingFlowLifeDomainTitle => 'Lebensprioritäten';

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
  String get onboardingFlowLifeGoalHorizonLabel => 'Horizont';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Titel';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Messbares Ziel';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'z. B. 100.000 € Nettovermögen';

  @override
  String get onboardingFlowCancel => 'Abbrechen';

  @override
  String get onboardingFlowAdd => 'Hinzufügen';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Strategische Ausrichtung';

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
      'z. B. Aufschieben von Deep-Work-Sitzungen beenden';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Ausrichtungsregel';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Wann soll ein Tag als auf deine Ziele ausgerichtet gelten?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Mindestens 1 kritische Aufgabe abschließen';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      '3+ produktive Stunden erfassen';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Meiner täglichen Routine folgen';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Eigene Regel';

  @override
  String get onboardingFlowLifeFinishButton => 'Lebens-Setup abschließen';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Bildungs-Setup';

  @override
  String get onboardingFlowEducationFocusTitle => 'Aktueller Fokus';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Was ist derzeit dein wichtigstes Bildungs- oder Karriereziel?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSITÄT';

  @override
  String get onboardingFlowEducationFocusExam => 'PRÜFUNG';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'BERUFSWECHSEL';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'KOMPETENZAUFBAU';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'Interessen-Tags';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Wöchentliches Ziel';

  @override
  String get onboardingFlowEducationItemsTitle => 'Lernthemen';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Füge die Kurse, Bücher oder Projekte hinzu, an denen du gerade arbeitest.';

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
  String get onboardingFlowEducationScheduleTitle => 'Zeitplan-Ersteller';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Wir haben deine wöchentlichen Minuten gleichmäßig verteilt. Bei Bedarf anpassen.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Noch kein Zeitplan erstellt.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Überprüfen & Erstellen';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Deine Lernumgebung ist bereit.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Fokus';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Aktive Themen';

  @override
  String get onboardingFlowEducationFinishButton => 'Setup abschließen';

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
      'Du weißt nicht, wo du anfangen sollst? Ich schlage dir einen wissenschaftlich fundierten Einstieg vor.';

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
  String get templatesSectionWhy => 'WARUM DIESE?';

  @override
  String get templatesSectionContents => 'INHALT';

  @override
  String get templatesSectionEvidence => 'WISSENSCHAFTLICHE GRUNDLAGE';

  @override
  String get templatesUseCta => 'Diese Vorlage verwenden';

  @override
  String get templatesCustomizeFirst => 'Zuerst anpassen';

  @override
  String get templatesStartStepByStep => 'Schritt für Schritt starten';

  @override
  String templatesSaveFailed(Object error) {
    return 'Routine konnte nicht gespeichert werden: $error';
  }

  @override
  String templatesAddedToList(Object title) {
    return '✓ \"$title\" zu deiner Routineliste hinzugefügt';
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
  String get templatesFinishAddRoutine => 'Beenden und zur Routine hinzufügen';

  @override
  String get templatesNextStep => 'Nächster Schritt';

  @override
  String templatesAddFailed(Object error) {
    return 'Konnte nicht hinzugefügt werden: $error';
  }

  @override
  String get templatesUniversalTitle => 'Bibliothek';

  @override
  String get templatesUniversalSearchHint =>
      'Vorlagen, Panels, Protokolle suchen…';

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
      'Füge deine erste Kategorie hinzu, um zu beginnen.';

  @override
  String get categoriesSearchHint => 'Kategorien suchen';

  @override
  String get categoriesNoMatchTitle => 'Keine Übereinstimmung';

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
  String get categoriesTypeScale => 'Skala (1-10, 0-5)';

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
  String get categoriesNameRequired => 'Name erforderlich';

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
  String get categoriesFilterRecent => 'Neu';

  @override
  String get categoriesFilter7d => '7T';

  @override
  String get categoriesFilter30d => '30T';

  @override
  String get categoriesFilter90d => '90T';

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
  String get onboardingInitialize => 'LifeOS starten';

  @override
  String get onboardingOptionalSuffix => '(optional)';

  @override
  String get onboardingStepActorTitle => 'Der Akteur';

  @override
  String get onboardingStepActorSubtitle =>
      'Deine Biometrie ist die Grundlage für jede Metrik, die LifeOS berechnet.';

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
  String get onboardingStepEngineTitle => 'Der Motor';

  @override
  String get onboardingStepEngineSubtitle =>
      'Bestehende Erkrankungen, Medikamente und Nahrungsergänzungen — damit KI-Ratschläge sicher und passend bleiben.';

  @override
  String get onboardingConditionsLabel => 'Erkrankungen';

  @override
  String get onboardingConditionsHint => 'z. B. Asthma, Bluthochdruck';

  @override
  String get onboardingMedicationsLabel => 'Aktuelle Medikamente';

  @override
  String get onboardingMedicationNamePlaceholder => 'Name des Medikaments';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dosis (z. B. 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'Häufigkeit (z. B. 1×/Tag)';

  @override
  String get onboardingSupplementsLabel => 'Nahrungsergänzungen';

  @override
  String get onboardingSupplementNamePlaceholder => 'Name der Ergänzung';

  @override
  String get onboardingSupplementDosePlaceholder => 'Dosis (z. B. 1000 IE)';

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
      'Lege dein Aktivitätsniveau und deine festen Trainingstage fest.';

  @override
  String get onboardingActivityLevelLabel => 'AKTIVITÄTSNIVEAU';

  @override
  String get onboardingActivitySedentary => 'Sitzend';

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
  String get onboardingActivityModerateDesc => '3–5 moderate Einheiten/Woche.';

  @override
  String get onboardingActivityVery => 'Sehr aktiv';

  @override
  String get onboardingActivityVeryDesc => '6+ intensive Einheiten/Woche.';

  @override
  String get onboardingActivitySuper => 'Extrem aktiv';

  @override
  String get onboardingActivitySuperDesc => 'Sportler / körperliche Arbeit.';

  @override
  String get onboardingWorkoutDaysLabel => 'TRAININGSTAGE';

  @override
  String get onboardingDayMon => 'Mo';

  @override
  String get onboardingDayTue => 'Di';

  @override
  String get onboardingDayWed => 'Mi';

  @override
  String get onboardingDayThu => 'Do';

  @override
  String get onboardingDayFri => 'Fr';

  @override
  String get onboardingDaySat => 'Sa';

  @override
  String get onboardingDaySun => 'So';

  @override
  String get onboardingStepRechargeTitle => 'Die Erholung';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Guter Schlaf ist die Grundlage aller anderen Metriken.';

  @override
  String get onboardingSleepTargetLabel => 'Ziel-Schlafdauer';

  @override
  String get onboardingUnitHours => 'Std.';

  @override
  String get onboardingScheduleLabel => 'ZEITPLAN';

  @override
  String get onboardingBedtimeLabel => 'Schlafenszeit';

  @override
  String get onboardingWakeUpLabel => 'Aufwachen';

  @override
  String get onboardingStepNorthStarTitle => 'Der Nordstern';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Wähle deine Richtung. Den Rest berechnen wir.';

  @override
  String get onboardingGoalLose => 'Abnehmen';

  @override
  String get onboardingGoalLoseDesc =>
      'Anhaltendes Kaloriendefizit bei Erhalt der Magermasse.';

  @override
  String get onboardingGoalMaintain => 'Halten';

  @override
  String get onboardingGoalMaintainDesc =>
      'Stabiles Gewicht, Fokus auf Leistung und Erholung.';

  @override
  String get onboardingGoalGain => 'Zunehmen';

  @override
  String get onboardingGoalGainDesc => 'Kalorienüberschuss für Muskelaufbau.';

  @override
  String get onboardingDailyFuelLabel => 'DEIN TAGESBEDARF';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'PROTEIN';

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
      'Passwort konnte nicht aktualisiert werden. Bitte erneut versuchen.';

  @override
  String get onb2HeroTitle => 'Die einzige KI, die dein ganzes Leben sieht.';

  @override
  String get onb2HeroQuote => 'Nichts verlässt dein Gerät.';

  @override
  String get onb2Proof1T => 'Verschlüsselt';

  @override
  String get onb2Proof1D =>
      'Mit SQLCipher auf dem Gerät gesichert. Cloud optional.';

  @override
  String get onb2Proof2T => 'Ohne Konto';

  @override
  String get onb2Proof2D =>
      'Keine E-Mail. Volle Nutzung ab der ersten Sekunde.';

  @override
  String get onb2Proof3T => 'On-Device-KI';

  @override
  String get onb2Proof3D => 'Gemma läuft auf deinem Telefon — kein Server.';

  @override
  String get onb2Disclaimer =>
      'LifeOS ist keine medizinische App; sie diagnostiziert und behandelt nicht. Gezeigte Muster sind Korrelationen, keine Kausalität.';

  @override
  String get onb2DisclaimerAck => 'Verstanden';

  @override
  String get onb2Start => 'Loslegen';

  @override
  String get onb2IntentTitle => 'Was möchtest du gerade am meisten verbessern?';

  @override
  String get onb2IntentSub =>
      'Wähle eins — dein Twin beginnt hier. Du kannst es später jederzeit ändern.';

  @override
  String get onb2IntentSleep => 'Besserer Schlaf';

  @override
  String get onb2IntentSleepD => 'Rhythmus + Erholung';

  @override
  String get onb2IntentEnergy => 'Mehr Energie';

  @override
  String get onb2IntentEnergyD => 'Bewegung + Ernährung';

  @override
  String get onb2IntentMoney => 'Geld im Griff';

  @override
  String get onb2IntentMoneyD => 'Budget + Sparen';

  @override
  String get onb2IntentFocus => 'Fokus & Lernen';

  @override
  String get onb2IntentFocusD => 'Deep Work';

  @override
  String get onb2IntentHabit => 'Konsequente Gewohnheiten';

  @override
  String get onb2IntentHabitD => 'Routine + Serie';

  @override
  String get onb2IntentBalance => 'Gesamtbalance';

  @override
  String get onb2IntentBalanceD => 'Von allem etwas';

  @override
  String get onb2SkipForNow => 'Vorerst überspringen';

  @override
  String get onb2Continue => 'Weiter';

  @override
  String get onb2ContextTitle => 'Ein paar leichte Fragen.';

  @override
  String get onb2ContextSub =>
      'Schweres (Medikamente, Biometrie) kommt später — bei der ersten Nutzung der Funktion.';

  @override
  String get onb2BedtimeQ => 'Wann gehst du normalerweise ins Bett?';

  @override
  String get onb2BedBefore22 => 'Vor 22:00';

  @override
  String get onb2BedAfter01 => 'Nach 01:00';

  @override
  String get onb2WakeQ => 'Aufsteh-Ziel?';

  @override
  String get onb2WakeVariable => 'variabel';

  @override
  String get onb2SleepTargetLabel => 'Schlafziel';

  @override
  String get onb2SkipStep => 'Überspringen';

  @override
  String get onb2TwinForming => 'Dein Twin entsteht.';

  @override
  String get onb2TwinFormingSub =>
      'Aus deinen Antworten entsteht ein echter Start.';

  @override
  String get onb2SeedRoutineSub => '3 Schritte · täglich';

  @override
  String get onb2SeedTrackingT => 'Tracking ist bereit';

  @override
  String get onb2SeedTrackingD => 'Schnelleingabe + manuell oder HealthKit';

  @override
  String get onb2SeedInsightT => 'Erstes Insight-Ziel';

  @override
  String get onb2SeedInsightD => 'Dein erstes Muster mit 5 Tagen Daten';

  @override
  String get onb2Ready => 'Bereit';

  @override
  String get onb2RoutineSleep => 'Abend-Ausklang';

  @override
  String get onb2RoutineEnergy => 'Morgenenergie-Routine';

  @override
  String get onb2RoutineMoney => 'Abendliches Ausgaben-Log';

  @override
  String get onb2RoutineFocus => 'Deep-Focus-Block';

  @override
  String get onb2RoutineHabit => 'Tägliche Anker-Routine';

  @override
  String get onb2RoutineBalance => 'Abend-Balance-Routine';

  @override
  String get onb2FirstTouchTitle => 'Ein Tipp für heute.';

  @override
  String get onb2FirstTouchSub =>
      'Erfasse dein Wasser — hier beginnt dein Twin zu lernen.';

  @override
  String get onb2WaterCup => 'Ein Glas Wasser';

  @override
  String get onb2WaterHint => 'Beim Trinken füllen · Ziel 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'Dein erster Eintrag ist da. Dein Twin lernt jetzt — mit 5 Tagen Daten zeigt er dein erstes Muster.';

  @override
  String get onb2DoLater => 'Mach ich später';

  @override
  String get onb2NotifTitle => 'Erinnerung an deine Abendroutine?';

  @override
  String get onb2NotifSub =>
      'In der Stimme deines Mentors, höchstens 1 pro Tag. Jederzeit abschaltbar.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifPreviewBody =>
      '\"Der Abend-Ausklang naht. Bereit, den Tag abzuschließen?\"';

  @override
  String get onb2NotifFootnote =>
      'Kein Spam. Ein sanfter Anstoß, nur zur Zeit deiner Routine.';

  @override
  String get onb2NotifDecline => 'Jetzt nicht';

  @override
  String get onb2NotifAccept => 'Erinnere mich';

  @override
  String get onb2PaywallTitle => 'Soll dein Twin tiefer gehen?';

  @override
  String get onb2PaywallSub =>
      'Mit Free startest du unbegrenzt. Pro schaltet tiefere Analysen frei.';

  @override
  String get onb2FreeFeatures =>
      '5 Bereiche · Schnelleingabe · Wochenüberblick · 5 aktive Routinen';

  @override
  String get onb2ProFeatures =>
      'Unbegrenzte Routinen · On-Device-KI · bereichsübergreifende Korrelationen · HealthKit · Monatsüberblick · verschlüsselte Sync';

  @override
  String get onb2ContinueFree => 'Mit Free fortfahren';

  @override
  String get onb2TryPro => 'Pro testen';

  @override
  String get todayNowKickerRoutine => 'JETZT · ROUTINE';

  @override
  String get todayNowKickerBreak => 'JETZT · KURZE PAUSE';

  @override
  String get todayNowKickerEvening => 'JETZT · TAGESABSCHLUSS';

  @override
  String get todayNowMoodSub => 'Mittags-Check-in · 10 Sekunden';

  @override
  String get todayNowEveningTitle => 'Erzähl deinen Tag in 5 Minuten.';

  @override
  String get todayNowEveningSub => 'Z-Report · Sprache oder Text';

  @override
  String get todayNowStartZ => 'Z-Report starten';

  @override
  String get todayNowTomorrow => 'Morgen';

  @override
  String get todayNowComplete => 'Erledigen';

  @override
  String get todayNowSnooze => 'Später';

  @override
  String get todayNowAllDone =>
      'Heute alles erledigt — beobachte nur den Puls.';

  @override
  String get todayNowTodayTag => 'heute';

  @override
  String get todaySectionPulse => 'Bereichspuls';

  @override
  String get todayArchiveRow => 'Archiv — vergangene Tage';

  @override
  String get pw2Hero => 'Lass deinen Twin tiefer gehen.';

  @override
  String get pw2HeroSub =>
      'Mit Free startest du unbegrenzt. Pro schaltet bereichsübergreifende Korrelationen und tägliche On-Device-Analysen frei.';

  @override
  String get pw2TableTitle => 'Ehrlicher Vergleich';

  @override
  String get pw2RowDomains => 'Basis-Tracking, 5 Bereiche';

  @override
  String get pw2RowQuickAdd => 'Schnelleingabe';

  @override
  String get pw2RowWeekly => 'Wochenüberblick';

  @override
  String get pw2RowRoutines => 'Aktive Routinen';

  @override
  String get pw2RowAiJournal => 'On-Device-KI-Journalanalyse';

  @override
  String get pw2RowCross => 'Bereichsübergreifende Korrelationen';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Monatsüberblick';

  @override
  String get pw2RowVoiceZ => 'Sprach-Z-Report';

  @override
  String get pw2RowAnalytics => 'Erweiterte Analysen';

  @override
  String get pw2RowSync => 'Verschlüsselte Cloud-Sync + Backup';

  @override
  String get pw2RowExport => 'Datenexport';

  @override
  String get pw2TrialTitle => '14-Tage-Test · was wann passiert';

  @override
  String get pw2TrialNoSurprise => 'Keine Überraschungen. Klare Daten.';

  @override
  String get pw2TrialN1T => 'Heute · voller Zugriff';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · alle Pro-Funktionen';
  }

  @override
  String get pw2TrialN2T => 'Tag 12 · Erinnerung';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · Hinweis \'Abbuchung in 2 Tagen\'';
  }

  @override
  String get pw2TrialN3T => 'Tag 14 · Abrechnung beginnt';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · Store bucht ab, falls du nicht kündigst';
  }

  @override
  String get pw2TrialCta => '14 Tage gratis testen';

  @override
  String get pw2GoPro => 'Zu Pro wechseln';

  @override
  String get pw2GoPlus => 'Zu Plus wechseln';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/Monat · verlängert sich automatisch · jederzeit kündbar';
  }

  @override
  String get pw2NoTrialNote =>
      'Kein Test bei diesem Produkt — aber Free ist immer voll und unbegrenzt. Probier es zuerst.';

  @override
  String get pw2StoreFailMsg =>
      'Store nicht erreichbar. Preise wurden nicht geladen — prüfe deine Verbindung.';

  @override
  String get pw2CtaWaitsPrice => 'wird aktiv, sobald der Preis lädt';

  @override
  String get pw2FreeWorks =>
      'Free funktioniert immer vollständig — auch wenn Preise nicht laden.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get twinStateEmpty =>
      'Wir lernen uns gerade kennen. Ich werde schärfer, je mehr du mich fütterst.';

  @override
  String get twinStateSparse => 'Ich nehme Form an — noch ein paar Tage.';

  @override
  String get twinStateRich =>
      'Ich kenne dich jetzt gut. Möchtest du etwas fragen?';

  @override
  String get twinStateDormant =>
      'Ich bin hier und warte. Komm zurück, wann du bereit bist.';

  @override
  String get twinLabel => 'DEIN TWIN';

  @override
  String get healthConnectTitle => 'Gesundheitsdaten verbinden';

  @override
  String healthConnectBody(String source) {
    return 'Hole Schritte, Schlaf, Herzfrequenz und Workouts automatisch aus $source. Deine Daten bleiben verschlüsselt auf dem Gerät.';
  }

  @override
  String get healthConnectCta => 'Verbinden';

  @override
  String get healthConnectConnected => 'Verbunden';

  @override
  String get healthConnectSyncNow => 'Jetzt synchronisieren';

  @override
  String get healthConnectSyncing => 'Synchronisiere…';

  @override
  String healthConnectStepsToday(String steps) {
    return '$steps Schritte heute';
  }

  @override
  String get healthConnectDenied =>
      'Berechtigung nötig — Gesundheitszugriff in den Einstellungen aktivieren.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Automatisch aus deinen Gesundheitsdaten erledigt';

  @override
  String get healthCoachEmpty =>
      'Verilerini logladıkça koçun burada konuşmaya başlar.';

  @override
  String get healthReadinessEmptyHint =>
      'Apple Health bağla ya da gün içi log ekle — hazırlık skorun ve metriklerin gerçek verinle burada oluşur.';

  @override
  String get healthEmptyToday =>
      'Bugün için kayıt yok. Gün içi loglarını ekledikçe burada görünür.';

  @override
  String get healthEmptyWorkout => 'Henüz antrenman kaydı yok.';

  @override
  String get healthEmptyNutrition => 'Henüz öğün kaydı yok.';

  @override
  String get healthEmptySleep => 'Henüz uyku kaydı yok.';

  @override
  String get healthEmptyMedication => 'Henüz ilaç veya supplement kaydı yok.';

  @override
  String get healthEmptyBloodwork => 'Henüz tahlil kaydı yok.';

  @override
  String get healthEmptyMeasurementHistory => 'Henüz ölçüm kaydı yok.';

  @override
  String get healthEmptyLogCta => 'Log ekle';

  @override
  String get educationMentorEmpty =>
      'Çalışmalarını logladıkça mentorun burada konuşmaya başlar.';

  @override
  String get educationHeroEmptyHint =>
      'Çalışma logladıkça haftalık toplamın ve günlük dağılımın burada oluşur.';

  @override
  String get educationEmptyToday => 'Bugün için çalışma kaydı yok.';

  @override
  String get educationEmptyCourses => 'Henüz kurs eklemedin.';

  @override
  String get educationEmptyBooks => 'Henüz kitap eklemedin.';

  @override
  String get educationEmptyPomodoro => 'Henüz pomodoro seansı yok.';

  @override
  String get educationEmptyPlan => 'Henüz haftalık plan yok.';

  @override
  String get educationEmptyReview =>
      'Değerlendirme için en az birkaç günlük çalışma verisi gerekir.';

  @override
  String get educationEmptyAddCta => 'Görev / şablon ekle';

  @override
  String get miscVehicleEmpty =>
      'Henüz araç eklemedin. Yakıt, servis ve maliyetlerini tek yerde takip etmek için aracını ekle.';

  @override
  String get miscVehicleEmptyCta => 'Araç ekle';

  @override
  String get healthBloodworkEmpty =>
      'Henüz tahlil eklemedin. Panel sonuçlarını girdiğinde marker\'ların, referans aralıkların ve trendlerin burada görünür.';

  @override
  String get healthVitalsEmptyMessage =>
      'Yaşamsal sinyaller, Apple Health veya Health Connect bağlandığında ya da veri girdikçe burada görünür.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Henüz vücut ölçümü yok. İlk ölçümünü kaydettiğinde kilo, bel, yağ ve kas trendlerin burada görünecek.';

  @override
  String get weeklyEssenceEmpty =>
      'Haftalık özetin için henüz yeterli veri yok. Ruh hâli, odak ve alışkanlıklarını takip ettikçe bu haftanın özü burada belirir.';

  @override
  String get weeklyReflectionEmpty =>
      'Henüz refleksiyon yok. Hafta boyunca notlar ve girdiler biriktikçe rehberli sorular ve içgörüler burada görünür.';

  @override
  String get weeklyThemesEmpty =>
      'Tema bulutu için henüz yeterli kayıt yok. Daha fazla girdi ekledikçe son 30 gününün öne çıkan temaları burada belirir.';

  @override
  String get lifeFreedomEmptyMessage =>
      'Özgürlük simülatörü gerçek net değer ve birikim verilerinle çalışır. Finans bölümüne varlıklarını ve aylık birikimini ekledikçe ne zaman finansal özgürlüğe ulaşacağını burada görürsün.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Henüz kilometre taşı eklenmedi. Bu projeyi düzenleyerek hedeflerini ekle.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Henüz kaynak eklenmedi. Bu proje için bütçe ve zaman gibi kaynakları ekle.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Son tarih: $date';
  }

  @override
  String get alignSuggestPushTask => 'Bugün bir kritik görevi tamamla.';

  @override
  String get alignSuggestFixPhysical => 'Fiziksel rutinini toparla.';

  @override
  String get alignSuggestControlSpending => 'Harcamanı kontrol et.';

  @override
  String get alignSuggestLogGoals =>
      'Uzun vadeli hedeflerin için bir şey kaydet.';

  @override
  String get alignSuggestImproveSleep => 'Uyku kaliteni yükselt.';

  @override
  String get alignSuggestSolidDiscipline => 'Bugün disiplinin sağlam.';

  @override
  String get backupTitle => 'Yedekle ve Geri Yükle';

  @override
  String get backupLoadingTitle => 'Yükleniyor';

  @override
  String get backupLoadingMessage => 'Yedekleme araçları hazırlanıyor...';

  @override
  String get backupToolsUnavailable => 'Yedekleme araçları kullanılamıyor';

  @override
  String get backupSectionBackup => 'Yedekle';

  @override
  String get backupExportToFile => 'Yedeği dosyaya aktar';

  @override
  String backupExportedTo(String path) {
    return 'Şuraya aktarıldı: $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Son aktarım: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Aktarım zamanı: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Geri Yükle';

  @override
  String get backupRestoreMode => 'Geri yükleme modu';

  @override
  String get backupModeReplace => 'Değiştir';

  @override
  String get backupModeMerge => 'Birleştir';

  @override
  String get backupMergeComingSoon => 'Birleştirme yakında geliyor.';

  @override
  String get backupFilePickerUnsupported => 'Dosya seçici henüz desteklenmiyor';

  @override
  String get backupChooseFile => 'Yedek dosyası seç';

  @override
  String get backupPasteFilePath => 'Dosya yolunu yapıştır';

  @override
  String get backupLoadPreview => 'Önizlemeyi yükle';

  @override
  String get backupReplaceWarning =>
      'Değiştirme yerel verilerin üzerine yazar.';

  @override
  String get backupRestoreButton => 'Yedeği geri yükle';

  @override
  String get backupPreviewTitle => 'Önizleme';

  @override
  String backupPreviewSchema(String version) {
    return 'Şema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Aktarım zamanı: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Kategoriler: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Kayıtlar: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Planlar: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Notlar: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Atlanan geçersiz: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Yedek geri yüklensin mi?';

  @override
  String get backupRestoreDialogBody =>
      'Bu işlem yerel verileri değiştirir. Güvenli bir yedeğinizin olduğundan emin olun.';

  @override
  String get backupCancel => 'İptal';

  @override
  String get backupRestoreConfirm => 'Geri Yükle';

  @override
  String get backupRestoreCompleted => 'Geri yükleme tamamlandı';

  @override
  String get privacyTitle => 'Gizlilik ve Veriler';

  @override
  String get privacyYourDataTitle => 'Verileriniz';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS verilerinizi öncelikli olarak cihazınızda saklar.';

  @override
  String get privacyYourDataBody2 =>
      'Kayıtlar, kategoriler, planlar ve notlar uygulama deposu kullanılarak yerel olarak saklanır.';

  @override
  String get privacyYourDataBody3 =>
      'Hiçbir veri satılmaz veya üçüncü taraflarla paylaşılmaz.';

  @override
  String get privacySyncTitle => 'Senkronizasyon (İsteğe Bağlı)';

  @override
  String get privacySyncBody1 =>
      'Senkronizasyonu etkinleştirirseniz, cihazlarınızı eşitli tutmak için verileriniz bulut hesabınıza kopyalanır.';

  @override
  String get privacySyncBody2 =>
      'Senkronizasyon çakışmaları, veri kaybını önlemek için güvenli bir şekilde çözülür.';

  @override
  String get privacySyncBody3 =>
      'LifeOS\'u senkronizasyonu etkinleştirmeden de kullanabilirsiniz.';

  @override
  String get privacyBackupTitle => 'Yedekleme ve Dışa Aktarma';

  @override
  String get privacyBackupBody1 =>
      'Verilerinizi istediğiniz zaman dışa aktarabilirsiniz.';

  @override
  String get privacyBackupBody2 =>
      'Yedek dosyaları yerel olarak saklanır ve tamamen sizin kontrolünüzdedir.';

  @override
  String get privacyBackupBody3 =>
      'Dışa aktarılan dosyalar hassas bilgiler içerebilir.';

  @override
  String get privacyLogsTitle => 'Günlükler ve Tanılama';

  @override
  String get privacyLogsBody1 =>
      'LifeOS, sorunları tanılamaya yardımcı olmak için cihazınızda teknik günlükler tutar.';

  @override
  String get privacyLogsBody2 =>
      'Günlükler, hata ayıklama için gerekmedikçe kişisel içerik içermez.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Tanılama günlükleri';

  @override
  String get privacyVerbosityQuiet => 'Sessiz';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Ayrıntılı';

  @override
  String get privacyVerbosityHelp =>
      'Sessiz yalnızca uyarıları ve hataları günlüğe kaydeder. Ayrıntılı, destek için daha fazla ayrıntı ekler.';

  @override
  String get privacyControlTitle => 'Kontrol Sizde';

  @override
  String get privacyControlBody1 =>
      'Verileri istediğiniz zaman silin veya arşivleyin';

  @override
  String get privacyControlBody2 =>
      'Verilerinizi dışa aktarın veya geri yükleyin';

  @override
  String get privacyControlBody3 => 'Senkronizasyonu devre dışı bırakın';

  @override
  String get privacyControlBody4 => 'Günlükleri temizleyin';

  @override
  String get privacyPolicyTitle => 'Gizlilik Politikası';

  @override
  String get privacyPolicyButton => 'Gizlilik Politikasını Görüntüle';

  @override
  String get healthConnectAppleHealthDescription =>
      'Otomatik veri senkronizasyonu için Apple Health\'e bağlanın';

  @override
  String get healthConnectHealthConnectDescription =>
      'Otomatik veri senkronizasyonu için Google Health Connect\'e bağlanın';

  @override
  String healthConnectLastSync(String time) {
    return 'Son senkronizasyon: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Veri İzinleri';

  @override
  String healthConnectPermissionDenied(String metric) {
    return '$metric için izin reddedildi';
  }

  @override
  String get healthConnectConflictResolutionTitle => 'Veri Çakışması Çözümü';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Aynı metrik için hem manuel hem otomatik veri bulunduğunda:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Otomatiği tercih et (varsayılan)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Giyilebilir cihaz/API verisini kullanır. Manuel girişler referans olarak saklanır.';

  @override
  String get healthConnectPreferManualLabel => 'Manueli tercih et';

  @override
  String get healthConnectPreferManualDescription =>
      'İkisi de varken manuel girişler otomatik veriyi geçersiz kılar.';

  @override
  String get healthConnectPrivacyNote =>
      'Sağlık verileriniz cihazınızda yerel olarak saklanır ve herhangi bir bulut senkronizasyonundan önce şifrelenir. Sağlık verilerinizi asla üçüncü taraflarla paylaşmayız.';

  @override
  String get healthConnectMetricSteps => 'Adımlar';

  @override
  String get healthConnectMetricWorkouts => 'Antrenmanlar';

  @override
  String get healthConnectMetricActiveMinutes => 'Aktif Dakikalar';

  @override
  String get healthConnectMetricSleepDuration => 'Uyku Süresi';

  @override
  String get healthConnectMetricSleepStages => 'Uyku Evreleri';

  @override
  String get healthConnectMetricRestingHeartRate => 'Dinlenme Kalp Atışı';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Kan Basıncı';

  @override
  String get quickAddTitle => 'Hızlı Ekle';

  @override
  String quickAddDateLabel(String date) {
    return 'Tarih: $date';
  }

  @override
  String get quickAddEmptyTitle => 'Sabitlenmiş kategori yok';

  @override
  String get quickAddEmptyMessage =>
      'Hızlı Ekle\'yi kullanmak için kategori sabitleyin.';

  @override
  String get quickAddAddAllFilled => 'Doldurulanları Ekle';

  @override
  String get quickAddNothingToAdd => 'Eklenecek bir şey yok';

  @override
  String quickAddAddedEntries(int count) {
    return '$count kayıt eklendi';
  }

  @override
  String get quickAddInvalidNumber => 'Geçersiz sayı';

  @override
  String get quickAddNoteTooltip => 'Not';

  @override
  String get quickAddDone => 'Tamamlandı';

  @override
  String get quickAddTextLabel => 'Metin';

  @override
  String get quickAddValueLabel => 'Değer';

  @override
  String get quickAddNoteLabel => 'Not';

  @override
  String quickAddAddedSingle(String title) {
    return 'Eklendi: $title';
  }

  @override
  String get quickAddAddButton => 'Ekle';

  @override
  String get quickAddUndo => 'GERİ AL';

  @override
  String get quickAddUndone => 'Geri alındı';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Daha fazla çalışma logladıkça mentorun bu verilere dayalı kişisel öneriler sunmaya başlar.';

  @override
  String get healthScoreEmptyMessage =>
      'Hazırlık skorun gerçek sağlık verinle hesaplanır. Apple Health bağla ya da uyku/aktivite/HRV logla — skorun burada oluşur.';

  @override
  String get healthScoreEmptyCta => 'Sağlık verisi bağla';

  @override
  String get financeDeleteConfirmTitle => 'Sil?';

  @override
  String get financeDeleteConfirmBody =>
      'Bu kalemi silmek istediğine emin misin? Geri alınamaz.';

  @override
  String get financeDeleteCancel => 'Vazgeç';

  @override
  String get financeDeleteConfirm => 'Sil';

  @override
  String get healthStressHistoryEmpty => 'Henüz stres kaydı yok';

  @override
  String get healthTrainingEmpty =>
      'Henüz antrenman programı yok. İlkini ekleyerek başla.';

  @override
  String get healthTrainingNewProgram => 'Yeni program';

  @override
  String get healthTrainingEditProgram => 'Programı düzenle';

  @override
  String get healthTrainingProgramName => 'Program adı';

  @override
  String get healthTrainingTypeStrength => 'Kuvvet';

  @override
  String get healthTrainingTypeCardio => 'Kardiyo';

  @override
  String get healthTrainingTypeStretch => 'Esneme';

  @override
  String get healthTrainingTypeSport => 'Spor';

  @override
  String get healthTrainingWeeklyFrequency => 'Haftalık sıklık';

  @override
  String get healthTrainingDurationMin => 'Süre (dk)';

  @override
  String get healthTrainingIntensityLow => 'Düşük';

  @override
  String get healthTrainingIntensityModerate => 'Orta';

  @override
  String get healthTrainingIntensityHigh => 'Yüksek';

  @override
  String get healthTrainingNotes => 'Notlar';

  @override
  String get healthTrainingActive => 'Aktif';

  @override
  String get healthTrainingCancel => 'İptal';

  @override
  String get healthTrainingSave => 'Kaydet';

  @override
  String get healthTrainingUnnamed => 'İsimsiz';

  @override
  String get healthTrainingPerWeekShort => 'x/hafta';

  @override
  String get healthTrainingMinutesShort => 'dk';

  @override
  String get healthNutritionEmpty =>
      'Henüz beslenme planı yok. İlkini ekleyerek başla.';

  @override
  String get healthNutritionAddPlan => 'Plan ekle';

  @override
  String get healthNutritionNewPlan => 'Yeni plan';

  @override
  String get healthNutritionEditPlan => 'Planı düzenle';

  @override
  String get healthNutritionPlanName => 'Plan adı';

  @override
  String get healthNutritionTypeDaily => 'Günlük';

  @override
  String get healthNutritionTypeWeekly => 'Haftalık';

  @override
  String get healthNutritionTargetCalories => 'Hedef kalori';

  @override
  String get healthNutritionProteinG => 'Protein (g)';

  @override
  String get healthNutritionCarbsG => 'Karbonhidrat (g)';

  @override
  String get healthNutritionFatsG => 'Yağ (g)';

  @override
  String get healthNutritionMealsPerDay => 'Günlük öğün';

  @override
  String healthNutritionMealsCount(int count) {
    return '$count öğün';
  }

  @override
  String get healthNutritionNotes => 'Notlar';

  @override
  String get healthNutritionActive => 'Aktif';

  @override
  String get healthNutritionCancel => 'İptal';

  @override
  String get healthNutritionSave => 'Kaydet';

  @override
  String get healthNutritionUnnamed => 'İsimsiz';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Henüz ilaç veya takviye yok. İlkini ekleyerek başla.';

  @override
  String get healthMedsAddItem => 'İlaç / takviye ekle';

  @override
  String get healthMedsNewItem => 'Yeni öğe';

  @override
  String get healthMedsEditItem => 'Öğeyi düzenle';

  @override
  String get healthMedsName => 'Ad';

  @override
  String get healthMedsTypeMedication => 'İlaç';

  @override
  String get healthMedsTypeSupplement => 'Takviye';

  @override
  String get healthMedsDose => 'Doz';

  @override
  String get healthMedsFrequencyDaily => 'Günlük';

  @override
  String get healthMedsFrequencyWeekly => 'Haftalık';

  @override
  String get healthMedsNotes => 'Notlar';

  @override
  String get healthMedsActive => 'Aktif';

  @override
  String get healthMedsCancel => 'İptal';

  @override
  String get healthMedsSave => 'Kaydet';

  @override
  String get healthMedsUnnamed => 'İsimsiz';

  @override
  String get healthRoutineEmpty => 'Henüz rutin yok. İlkini ekleyerek başla.';

  @override
  String get healthRoutineAddRoutine => 'Rutin ekle';

  @override
  String get healthRoutineNewRoutine => 'Yeni rutin';

  @override
  String get healthRoutineEditRoutine => 'Rutini düzenle';

  @override
  String get healthRoutineName => 'Rutin adı';

  @override
  String get healthRoutineTypeDaily => 'Günlük';

  @override
  String get healthRoutineTypeWeekly => 'Haftalık';

  @override
  String get healthRoutineCategoryHealth => 'Sağlık';

  @override
  String get healthRoutineCategoryMindset => 'Zihniyet';

  @override
  String get healthRoutineCategoryMobility => 'Mobilite';

  @override
  String get healthRoutineCategoryRecovery => 'Toparlanma';

  @override
  String get healthRoutineNotes => 'Notlar';

  @override
  String get healthRoutineReminder => 'Hatırlatıcı';

  @override
  String get healthRoutineActive => 'Aktif';

  @override
  String get healthRoutineCancel => 'İptal';

  @override
  String get healthRoutineSave => 'Kaydet';

  @override
  String get healthRoutineUnnamed => 'İsimsiz';

  @override
  String get healthRecoveryScreenTitle => 'Toparlanma Merkezi';

  @override
  String get healthRecoveryLogTooltip => 'Uyku verisi gir';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Uyku puanlaması AASM önerilerine dayanır. HRV ve Dinlenme Kalp Atışı evrensel eşikler yerine kişisel referans eğilimlerini kullanır.';

  @override
  String get healthRecoveryEmpty =>
      'Henüz toparlanma verisi yok. Toparlanma içgörülerini görmek için uyku, HRV veya kalp atışı verisi kaydet.';

  @override
  String get healthRecoveryEmptyCta => 'Uyku verisi gir';

  @override
  String get healthRecoverySleepError => 'Uyku verisi yüklenemedi';

  @override
  String get healthRecoverySleepDurationTitle => 'Uyku Süresi';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7 günlük ort.: ${hours}sa';
  }

  @override
  String get healthRecoveryMeetsAasm => 'AASM\'yi karşılıyor';

  @override
  String get healthRecoveryBelowAasm => 'AASM altında (7sa+)';

  @override
  String get healthRecoverySleepDebtTitle => 'Uyku Borcu (7 gün)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return 'AASM hedefinin $hours saat altında';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV (RMSSD) Referansı';

  @override
  String get healthRecoveryHrvNote =>
      'Kişisel 21 günlük referans. Evrensel eşik uygulanmaz.';

  @override
  String get healthRecoveryRhrTitle => 'Dinlenme Kalp Atışı Referansı';

  @override
  String get healthRecoveryRhrNote =>
      'Kişisel referansın üzerindeki yüksek dinlenme kalp atışı eksik toparlanmaya işaret edebilir.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Şu an: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Referans: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Hazırlık Puanı';

  @override
  String get healthStressScreenTitle => 'Stres & Zihin';

  @override
  String get healthStressLogTooltip => 'Stres verisi gir';

  @override
  String get healthStressPss10Title => 'PSS-10 Stres Değerlendirmesi';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Son Puan: $score/40';
  }

  @override
  String get healthStressPss10InterpretLow => 'Düşük algılanan stres';

  @override
  String get healthStressPss10InterpretModerate => 'Orta algılanan stres';

  @override
  String get healthStressPss10InterpretHigh => 'Yüksek algılanan stres';

  @override
  String healthStressPss10Completed(String date) {
    return 'Tamamlandı: $date';
  }

  @override
  String get healthStressPss10NotTaken =>
      'Henüz PSS-10 değerlendirmesi yapılmadı. Doğru stres puanlaması için tamamlayın.';

  @override
  String get healthStressPss10Retake => 'PSS-10\'u Tekrar Yap';

  @override
  String get healthStressPss10Take => 'PSS-10\'u Yap';

  @override
  String get healthStressPss10Citation =>
      'PSS-10: Doğrulanmış 10 maddelik algılanan stres ölçeği (Cohen ve diğ., 1983)';

  @override
  String get healthStressDailyLogTitle => 'Günlük Stres Kaydı';

  @override
  String healthStressDailySummary(int count, String average) {
    return 'Bu hafta: $count kayıt, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Hızlı günlük giriş (0-10). PSS-10 yoksa kullanılır.';

  @override
  String get healthStressLogToday => 'Bugünkü Stresi Kaydet';

  @override
  String get healthStressBreathworkTitle => 'Nefes Çalışması & Meditasyon';

  @override
  String healthStressBreathworkSessions(int count) {
    return 'Bu hafta $count seans';
  }

  @override
  String get healthStressBreathworkNote =>
      'Davranışsal değiştirici: stres puanına en fazla +5 ekler (üst sınır)';

  @override
  String get healthStressMoodTitle => 'Ruh Hali & Bilişsel';

  @override
  String get healthStressMoodEmpty =>
      'Bu dönemde ruh hali kaydı yok. Ruh halini Bugün ekranından kaydet.';

  @override
  String get healthStressMoodSummaryTitle => 'Ruh Hali Özeti';

  @override
  String healthStressMoodCount(int count) {
    return 'Bu dönemde $count ruh hali kaydı';
  }

  @override
  String get healthStressCorrelationTitle => 'Korelasyon İçgörüleri';

  @override
  String get healthStressCorrelationEmpty =>
      'Yeterli veri olduğunda Stres / Uyku / HRV korelasyonları burada görünecek.';

  @override
  String get healthStressCorrelationNote =>
      'Korelasyon nedensellik anlamına gelmez. Bunlar yalnızca gözlemsel örüntülerdir.';

  @override
  String get healthPss10ResultTitle => 'PSS-10 Puanın';

  @override
  String get healthPss10InterpretLow => 'Düşük algılanan stres';

  @override
  String get healthPss10InterpretModerate => 'Orta algılanan stres';

  @override
  String get healthPss10InterpretHigh => 'Yüksek algılanan stres';

  @override
  String get healthPss10ResultDisclaimer =>
      'Bu puan geçen aydaki algılanan stresini yansıtır. Klinik bir tanı değildir. Belirgin stres yaşıyorsan bir sağlık uzmanına başvurmayı düşün.';

  @override
  String get healthPss10Done => 'Tamam';

  @override
  String get healthPss10Reference =>
      'Kaynak: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10Heading => 'Algılanan Stres Ölçeği (PSS-10)';

  @override
  String get healthPss10Instructions =>
      'Her soru için, son bir ayda ne sıklıkla belirli bir şekilde hissettiğini veya düşündüğünü seç.';

  @override
  String get healthPss10ReverseScored => '(ters puanlanır)';

  @override
  String get healthPss10Submit => 'Gönder';

  @override
  String healthPss10AnsweredCount(int count) {
    return '$count/10 Yanıtlandı';
  }

  @override
  String get healthPss10OptionNever => 'Hiçbir zaman';

  @override
  String get healthPss10OptionAlmostNever => 'Neredeyse hiç';

  @override
  String get healthPss10OptionSometimes => 'Bazen';

  @override
  String get healthPss10OptionFairlyOften => 'Oldukça sık';

  @override
  String get healthPss10OptionVeryOften => 'Çok sık';

  @override
  String get healthPss10Question1 =>
      'Son bir ayda, beklenmedik bir olay yüzünden ne sıklıkla üzüldün?';

  @override
  String get healthPss10Question2 =>
      'Son bir ayda, hayatındaki önemli şeyleri kontrol edemediğini ne sıklıkla hissettin?';

  @override
  String get healthPss10Question3 =>
      'Son bir ayda, ne sıklıkla gergin ve stresli hissettin?';

  @override
  String get healthPss10Question4 =>
      'Son bir ayda, kişisel sorunlarınla başa çıkma yeteneğine ne sıklıkla güvendin?';

  @override
  String get healthPss10Question5 =>
      'Son bir ayda, işlerin yolunda gittiğini ne sıklıkla hissettin?';

  @override
  String get healthPss10Question6 =>
      'Son bir ayda, yapman gereken her şeyle başa çıkamadığını ne sıklıkla fark ettin?';

  @override
  String get healthPss10Question7 =>
      'Son bir ayda, hayatındaki sinirlilikleri ne sıklıkla kontrol edebildin?';

  @override
  String get healthPss10Question8 =>
      'Son bir ayda, işlerin üstesinden geldiğini ne sıklıkla hissettin?';

  @override
  String get healthPss10Question9 =>
      'Son bir ayda, kontrolün dışındaki şeyler yüzünden ne sıklıkla öfkelendin?';

  @override
  String get healthPss10Question10 =>
      'Son bir ayda, zorlukların üstesinden gelemeyeceğin kadar biriktiğini ne sıklıkla hissettin?';

  @override
  String get healthTimelineMilestonesHeading => 'Sağlık Kilometre Taşları';

  @override
  String get healthTimelineEmpty =>
      'Henüz kilometre taşı yok. Sağlık zaman çizelgeni oluşturmak için takibe devam et.';

  @override
  String get healthTimelineLoadError => 'Zaman çizelgesi yüklenemedi';

  @override
  String get healthTimelinePreventiveTitle => 'Önleyici Taramalar';

  @override
  String get healthTimelineDueOverdue => 'Zamanı Gelen / Gecikmiş';

  @override
  String get healthTimelineUpcoming => 'Yaklaşan';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Genel sağlık farkındalığı hatırlatmaları. Kişiselleştirilmiş öneriler için sağlık uzmanına danış.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Korelasyon Matrisi';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'Analiz için en az birkaç hafta veri gerekir';

  @override
  String get healthAnalyticsPerformanceTitle => 'Performans Analizi';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'Performans sorunu tespit edilmedi';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Eksiklik Tespiti';

  @override
  String get healthAnalyticsNoDeficiencies => 'Eksiklik tespit edilmedi';

  @override
  String get healthAnalyticsInjuryTitle => 'Sakatlanma Tahmini';

  @override
  String get healthAnalyticsLoadError => 'Veriler yüklenemedi';

  @override
  String get healthFitnessLoadError => 'Veriler yüklenemedi';

  @override
  String get educationAnalyticsEmpty =>
      'Henüz çalışma kaydın yok. Ders ve oturum ekledikçe analizlerin burada belirir.';

  @override
  String get educationAnalyticsNoSubjects => 'Bu aralıkta kayıtlı çalışma yok.';

  @override
  String get educationAnalyticsError => 'Analizler yüklenemedi.';

  @override
  String get educationAnalyticsUnitHours => 'sa';

  @override
  String get educationAnalyticsUnitDays => 'gün';

  @override
  String get trackersTitle => 'İzleyiciler';

  @override
  String get trackersAddTooltip => 'İzleyici ekle';

  @override
  String get trackersSegmentActive => 'Etkin';

  @override
  String get trackersSegmentArchived => 'Arşivlenmiş';

  @override
  String get trackersEmptyActive => 'Henüz izleyici yok.';

  @override
  String get trackersEmptyArchived => 'Arşivlenmiş izleyici yok.';

  @override
  String get trackersMenuEdit => 'Düzenle';

  @override
  String get trackersMenuPin => 'Sabitle';

  @override
  String get trackersMenuUnpin => 'Sabitlemeyi kaldır';

  @override
  String get trackersMenuMoveUp => 'Sabitleneni yukarı taşı';

  @override
  String get trackersMenuMoveDown => 'Sabitleneni aşağı taşı';

  @override
  String get trackersMenuArchive => 'Arşivle';

  @override
  String get trackersMenuUnarchive => 'Arşivden çıkar';

  @override
  String get trackersMaxPinned => 'En fazla 6 sabitlenebilir';

  @override
  String get trackersInvalidTarget => 'Geçersiz hedef değeri';

  @override
  String get trackersSheetNewTitle => 'Yeni İzleyici';

  @override
  String get trackersSheetEditTitle => 'İzleyiciyi Düzenle';

  @override
  String get trackersFieldTitle => 'Başlık';

  @override
  String get trackersFieldValueType => 'Değer türü';

  @override
  String get trackersFieldUnit => 'Birim (isteğe bağlı)';

  @override
  String get trackersFieldEnableTarget => 'Hedefi etkinleştir';

  @override
  String get trackersFieldTargetValue => 'Hedef değeri';

  @override
  String get trackersFieldTargetDirection => 'Hedef yönü';

  @override
  String get trackersFieldAggregation => 'Toplama';

  @override
  String get trackersFieldScaleMin => 'Ölçek min';

  @override
  String get trackersFieldScaleMax => 'Ölçek maks';

  @override
  String get trackersFieldIcon => 'Simge';

  @override
  String get trackersFieldColor => 'Renk';

  @override
  String get trackersDirectionAtLeast => 'En az';

  @override
  String get trackersDirectionAtMost => 'En fazla';

  @override
  String get trackersDirectionExact => 'Tam olarak';

  @override
  String get trackersAggregationSum => 'Toplam';

  @override
  String get trackersAggregationAverage => 'Ortalama';

  @override
  String get trackersAggregationLast => 'Son';

  @override
  String get trackersButtonCancel => 'İptal';

  @override
  String get trackersButtonSave => 'Kaydet';

  @override
  String get trackersTypeBoolean => 'Evet/Hayır';

  @override
  String get trackersTypeText => 'Metin';

  @override
  String get trackersTypeScale => 'Ölçek';

  @override
  String get trackersTypeNumeric => 'Sayısal';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Sayısal ($unit)';
  }

  @override
  String get trackersIconFitness => 'Fitness';

  @override
  String get trackersIconFood => 'Yemek';

  @override
  String get trackersIconMoney => 'Para';

  @override
  String get trackersIconRead => 'Okuma';

  @override
  String get trackersIconMood => 'Ruh hâli';

  @override
  String get trackersIconWater => 'Su';

  @override
  String get trackersIconSleep => 'Uyku';

  @override
  String get trackersIconCheck => 'Onay';

  @override
  String get trackersColorDefault => 'Varsayılan';

  @override
  String get trackersColorBlue => 'Mavi';

  @override
  String get trackersColorGreen => 'Yeşil';

  @override
  String get trackersColorOrange => 'Turuncu';

  @override
  String get trackersColorPurple => 'Mor';

  @override
  String get trackersColorPink => 'Pembe';

  @override
  String get trackerDetailTitle => 'İzleyici';

  @override
  String get trackerDetailNotFound => 'İzleyici bulunamadı';

  @override
  String get trackerDetailAddEntryTooltip => 'Kayıt ekle';

  @override
  String get trackerDetailEmptyEntries => 'Henüz kayıt yok.';

  @override
  String get trackerDetailMenuEdit => 'Düzenle';

  @override
  String get trackerDetailMenuDelete => 'Sil';

  @override
  String get trackerDetailDeleteDialogTitle => 'Kayıt silinsin mi?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Bu, kaydı izleyicinizden kaldıracak.';

  @override
  String get trackerDetailButtonCancel => 'İptal';

  @override
  String get trackerDetailButtonDelete => 'Sil';

  @override
  String get trackerDetailButtonSave => 'Kaydet';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Yeni Kayıt';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Kaydı Düzenle';

  @override
  String get trackerDetailPickDate => 'Tarih seç';

  @override
  String get trackerDetailPickTime => 'Saat seç';

  @override
  String get trackerDetailEntryDone => 'Tamamlandı';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Değer ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Metin';

  @override
  String get trackerDetailEntryFieldValue => 'Değer';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Değer ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Not (isteğe bağlı)';

  @override
  String get trackerDetailValueDone => 'Tamamlandı';

  @override
  String get trackerDetailValueNotDone => 'Tamamlanmadı';

  @override
  String get trackerDetailValueText => 'Metin';

  @override
  String get trackerDetailTypeBoolean => 'Evet/Hayır';

  @override
  String get trackerDetailTypeText => 'Metin';

  @override
  String get trackerDetailTypeScale => 'Ölçek';

  @override
  String get trackerDetailTypeNumeric => 'Sayısal';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Sayısal ($unit)';
  }

  @override
  String get archiveTitle => 'Arşiv Merkezi';

  @override
  String get archiveActionCancel => 'İptal';

  @override
  String get archiveActionSelect => 'Seç';

  @override
  String get archiveSearchLabel => 'Arşivlenmiş kategorilerde ara';

  @override
  String get archiveEmptyTitle => 'Arşivlenmiş kategori yok';

  @override
  String get archiveEmptyMessage => 'Arşivlenmiş kategoriler burada görünecek.';

  @override
  String archiveArchivedOn(String date) {
    return 'Arşivlenme: $date';
  }

  @override
  String get archiveMenuUnarchive => 'Arşivden çıkar';

  @override
  String get archiveMenuDeletePermanently => 'Kalıcı Olarak Sil';

  @override
  String archiveSelectedCount(int count) {
    return 'Seçili: $count';
  }

  @override
  String get archiveBulkDelete => 'Sil';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Arşivden çıkar ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '\"$title\" arşivden çıkarılsın mı?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'Seçili kategoriler arşivden çıkarılsın mı?';

  @override
  String get archiveDialogCancel => 'İptal';

  @override
  String get archiveDialogUnarchive => 'Arşivden çıkar';

  @override
  String get archiveDialogDeletePermanently => 'Kalıcı Olarak Sil';

  @override
  String archiveDeleteOneTitle(String title) {
    return '\"$title\" kalıcı olarak silinsin mi?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Bu işlem geri alınamaz. Bu izleyiciye ait tüm kayıtlar kalıcı olarak silinecek.';

  @override
  String archiveDeleteManyTitle(int count) {
    return '$count kategori kalıcı olarak silinsin mi?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Bu işlem geri alınamaz. Bu izleyicilere ait tüm kayıtlar kalıcı olarak silinecek.';

  @override
  String get archiveSnackRestored => 'Geri yüklendi';

  @override
  String get archiveSnackDeleted => 'Kalıcı olarak silindi';

  @override
  String archiveSnackDeletedMany(int count) {
    return '$count kategori kalıcı olarak silindi';
  }

  @override
  String get archiveDateToday => 'bugün';

  @override
  String get archiveDateYesterday => 'dün';

  @override
  String archiveDateDaysAgo(int count) {
    return '$count gün önce';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return '$day.$month.$year';
  }

  @override
  String get exportTitle => 'Dışa Aktar';

  @override
  String get exportSectionFormat => 'Biçim';

  @override
  String get exportSectionCategory => 'Kategori';

  @override
  String get exportSectionDateRange => 'Tarih aralığı';

  @override
  String get exportSectionPreview => 'Önizleme';

  @override
  String get exportAllCategories => 'Tüm kategoriler';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (arşivlenmiş)';
  }

  @override
  String get exportFieldCategory => 'Kategori';

  @override
  String get exportIncludeArchived => 'Arşivlenmiş kategorileri dahil et';

  @override
  String get exportRangeCustom => 'Özel';

  @override
  String exportPreviewWillExport(int count) {
    return 'Dışa aktarılacak: $count kayıt';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Atlanan geçersiz: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Aralık: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Kategori: $label';
  }

  @override
  String get exportButtonExport => 'Dosyaya aktar';

  @override
  String get exportButtonExporting => 'Dışa aktarılıyor...';

  @override
  String get exportLastPathTitle => 'Son dışa aktarma yolu';

  @override
  String get exportCopyPath => 'Yolu kopyala';

  @override
  String get exportSnackPathCopied => 'Yol kopyalandı';

  @override
  String get exportErrorTitle => 'Dışa aktarma başarısız';

  @override
  String get exportSnackFailed => 'Dışa aktarma başarısız';

  @override
  String get exportSnackDone => 'Dışa aktarıldı';

  @override
  String get searchTitle => 'Ara';

  @override
  String searchTabEntries(int count) {
    return 'Kayıtlar ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Kategoriler ($count)';
  }

  @override
  String get searchLoadingTitle => 'Yükleniyor';

  @override
  String get searchLoadingMessage => 'Arama hazırlanıyor…';

  @override
  String get searchTypeToSearchTitle => 'Aramak için yazın';

  @override
  String get searchEntriesHint =>
      'Kayıtları not, değer veya kategoriye göre arayın.';

  @override
  String get searchCategoriesHint => 'Kategorileri başlığa göre arayın.';

  @override
  String get searchNoResultsTitle => 'Sonuç yok';

  @override
  String get searchNoResultsMessage => 'Başka bir arama deneyin.';

  @override
  String searchShowingLatest(int count) {
    return 'En son $count gösteriliyor (daha fazlası için daraltın)';
  }

  @override
  String get searchFieldLabel => 'Ara';

  @override
  String get searchFilterAll => 'Tümü';

  @override
  String get searchFilterCustom => 'Özel';

  @override
  String get searchIncludeArchived => 'Arşivlenenleri dahil et';

  @override
  String get searchFieldCategory => 'Kategori';

  @override
  String get searchAllCategories => 'Tüm kategoriler';

  @override
  String get searchCategoryArchived => 'Arşivlenmiş';

  @override
  String get searchCategoryActive => 'Etkin';

  @override
  String get searchErrorTitle => 'Arama yüklenemedi';

  @override
  String get healthLogsTitle => 'Sağlık Günlükleri';

  @override
  String get healthLogsLoadingTitle => 'Günlükler yükleniyor';

  @override
  String get healthLogsLoadingMessage => 'Son sağlık günlükleri getiriliyor...';

  @override
  String get healthLogsErrorTitle => 'Günlükler yüklenemedi';

  @override
  String get healthLogsRetry => 'Yeniden dene';

  @override
  String get healthLogsFilterAll => 'Tümü';

  @override
  String get healthLogsFilterError => 'Hata';

  @override
  String get healthLogsFilterWarn => 'Uyarı';

  @override
  String get healthLogsFilterInfo => 'Bilgi';

  @override
  String get healthLogsCopy => 'Kopyala';

  @override
  String get healthLogsExport => 'Dışa aktar';

  @override
  String get healthLogsClear => 'Temizle';

  @override
  String healthLogsShowingLatest(int count) {
    return 'En son $count gösteriliyor';
  }

  @override
  String get healthLogsEmptyTitle => 'Henüz günlük yok';

  @override
  String get healthLogsEmptyMessage => 'Sağlık günlükleri burada görünecek.';

  @override
  String get healthLogsEmptyFilterTitle => 'Bu filtre için günlük yok';

  @override
  String get healthLogsEmptyFilterMessage => 'Başka bir filtre deneyin.';

  @override
  String get healthLogsSnackCopied => 'Kopyalandı';

  @override
  String get healthLogsExportUnsupported => 'Dışa aktarma henüz desteklenmiyor';

  @override
  String healthLogsExportedTo(String path) {
    return 'Şuraya aktarıldı: $path';
  }

  @override
  String get healthLogsExportFailed => 'Dışa aktarma başarısız';

  @override
  String get healthLogsClearDialogTitle =>
      'Tüm sağlık günlükleri temizlensin mi?';

  @override
  String get healthLogsClearDialogBody =>
      'Bu, tüm günlükleri kalıcı olarak kaldıracak.';

  @override
  String get healthLogsDialogCancel => 'İptal';

  @override
  String get healthLogsDialogClear => 'Temizle';

  @override
  String get healthLogsSnackCleared => 'Günlükler temizlendi';

  @override
  String get calendarTitle => 'Arşiv';

  @override
  String get calendarEmptyDay => 'Bu gün için kayıt yok.';

  @override
  String get calendarUnknownLabel => 'Bilinmeyen';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Aylık • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Önceki';

  @override
  String get monthlyNextTooltip => 'Sonraki';

  @override
  String monthlyBestStreak(int count) {
    return 'En iyi seri: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Pzt';

  @override
  String get monthlyWeekdayTue => 'Sal';

  @override
  String get monthlyWeekdayWed => 'Çar';

  @override
  String get monthlyWeekdayThu => 'Per';

  @override
  String get monthlyWeekdayFri => 'Cum';

  @override
  String get monthlyWeekdaySat => 'Cmt';

  @override
  String get monthlyWeekdaySun => 'Paz';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Yapıldı: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    return '$count belirteç';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String templatesMetaHours(int hours) {
    return '$hours saat';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    return '$weeks hafta';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    return '$days gün / hafta';
  }

  @override
  String get templatesMetaFastCycle => 'Hızlı döngü';

  @override
  String get templatesMetaSustainable => 'Sürdürülebilir';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g karb';

  @override
  String get templatesMetaMinuteRange => '45-60 dk';

  @override
  String get templatesMetaDaily => 'Günlük';

  @override
  String get templatesDomainBloodwork => 'Kan';

  @override
  String get templatesDomainBreathing => 'Nefes';

  @override
  String get templatesDomainRoutine => 'Rutin';

  @override
  String get templatesDomainDiet => 'Beslenme';

  @override
  String get templatesDomainWorkout => 'Antrenman';

  @override
  String get templatesDomainSleep => 'Uyku';

  @override
  String get templatesBreathingBoxTitle => 'Kutu nefes';

  @override
  String get templatesBreathingBoxTagline => 'Denge ve odaklanma';

  @override
  String get templatesBreathing478Title => '4-7-8 tekniği';

  @override
  String get templatesBreathing478Tagline => 'Uyku öncesi sakinleşme';

  @override
  String get templatesBreathingCoherentTitle => 'Tutarlı solunum';

  @override
  String get templatesBreathingCoherentTagline => 'Kalp atış hızı değişkenliği';

  @override
  String get templatesBreathingTriangleTitle => 'Üçgen nefes';

  @override
  String get templatesBreathingTriangleTagline => 'Basit başlangıç';

  @override
  String get templatesBreathingExtendedTitle => 'Uzatılmış nefes';

  @override
  String get templatesBreathingExtendedTagline => 'Parasempatik aktivasyon';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Enerji ve dayanıklılık';

  @override
  String get templatesRoutineMorningTitle => 'Sabah rutini';

  @override
  String get templatesRoutineMorningTagline => 'İdeal bir güne başlangıç';

  @override
  String get templatesRoutineEveningTitle => 'Akşam rutini';

  @override
  String get templatesRoutineEveningTagline => 'Dinlenme ve hazırlık';

  @override
  String get templatesRoutineDeepWorkTitle => 'Derin iş bloğu';

  @override
  String get templatesRoutineDeepWorkTagline => '90 dk odak seansı';

  @override
  String get templatesDietMediterraneanTitle => 'Akdeniz diyeti';

  @override
  String get templatesDietMediterraneanTagline => 'Dengeli uzun vade';

  @override
  String get templatesDietLowCarbTitle => 'Düşük karbonhidrat';

  @override
  String get templatesDietLowCarbTagline => 'Kan şekeri kontrolü';

  @override
  String get templatesDietFasting168Title => 'Aralıklı oruç 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Metabolik fleksibilite';

  @override
  String get templatesWorkoutPplTitle => 'Push / Pull / Legs';

  @override
  String get templatesWorkoutPplTagline => 'Klasik hipertrofi';

  @override
  String get templatesWorkoutFullBodyTitle => 'Tüm vücut';

  @override
  String get templatesWorkoutFullBodyTagline => 'Başlangıç düzeyi';

  @override
  String get templatesWorkoutZone2Title => 'Zone 2 kardiyo';

  @override
  String get templatesWorkoutZone2Tagline => 'Mitokondriyal kapasite';

  @override
  String get templatesSleepHygieneTitle => 'Uyku hijyeni protokolü';

  @override
  String get templatesSleepHygieneTagline => 'Sirkadiyen sıfırlama';

  @override
  String get templatesSleepBlueLightTitle => 'Mavi ışık diyeti';

  @override
  String get templatesSleepBlueLightTagline => 'Melatonin koruması';

  @override
  String get todayMoodTrendEmpty =>
      'Henüz ruh hali kaydın yok. Bugünü kaydederek başla.';

  @override
  String get todayMoodSaveError => 'Kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get todayMoodEmotionHappy => 'Mutlu';

  @override
  String get todayMoodEmotionPeaceful => 'Huzurlu';

  @override
  String get todayMoodEmotionMotivated => 'Motive';

  @override
  String get todayMoodEmotionWorried => 'Endişeli';

  @override
  String get todayMoodEmotionStressed => 'Stresli';

  @override
  String get todayMoodEmotionTired => 'Yorgun';

  @override
  String get todayMoodEmotionSad => 'Üzgün';

  @override
  String get todayMoodEmotionAngry => 'Sinirli';

  @override
  String get todayMoodEmotionFocused => 'Odaklı';

  @override
  String get todayMoodEmotionJoyful => 'Neşeli';

  @override
  String get todayMoodEmotionGrateful => 'Minnettar';

  @override
  String get todayMoodEmotionAnxious => 'Kaygılı';

  @override
  String get todayMoodTriggerWork => 'İş';

  @override
  String get todayMoodTriggerFamily => 'Aile';

  @override
  String get todayMoodTriggerHealth => 'Sağlık';

  @override
  String get todayMoodTriggerMoney => 'Para';

  @override
  String get todayMoodTriggerRelationship => 'İlişki';

  @override
  String get todayMoodTriggerSleep => 'Uyku';

  @override
  String get todayMoodTriggerOther => 'Diğer';

  @override
  String get lifeMeditationOutlineNote =>
      'Bu bir program taslağıdır — seanslar için yukarıdaki adımları kendi temponda uygula.';

  @override
  String get financePortfolioEmptyTitle => 'Henüz varlık eklemedin.';

  @override
  String get financePortfolioEmptyBody =>
      'Sahip olduğun varlıkların güncel değerini gir; net değerin ve dağılımın burada görünür.';

  @override
  String get financePortfolioAddAssetButton => 'Varlık ekle';

  @override
  String get financePortfolioFormAddTitle => 'Varlık ekle';

  @override
  String get financePortfolioFormEditTitle => 'Varlığı düzenle';

  @override
  String get financePortfolioFieldName => 'Varlık adı';

  @override
  String get financePortfolioFieldType => 'Tür (örn. nakit, altın, fon)';

  @override
  String get financePortfolioFieldValue => 'Güncel değer';

  @override
  String get financeFormSaveButton => 'Kaydet';

  @override
  String get financeFormDeleteButton => 'Sil';

  @override
  String get financeAssetTypeOther => 'diğer';

  @override
  String get financeBudgetEmptyTitle => 'Henüz bütçe eklemedin.';

  @override
  String get financeBudgetEmptyBody =>
      'Kategori başına aylık limit belirle; harcaman gerçek işlemlerden otomatik hesaplanır.';

  @override
  String get financeBudgetAddButton => 'Bütçe ekle';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total bütçe';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '%$percent tüketildi';
  }

  @override
  String get financeBudgetFormAddTitle => 'Bütçe ekle';

  @override
  String get financeBudgetFormEditTitle => 'Bütçeyi düzenle';

  @override
  String get financeBudgetFieldCategory => 'Kategori';

  @override
  String get financeBudgetFieldLimit => 'Aylık limit';

  @override
  String get financeGoalsEmptyTitle => 'Henüz hedef eklemedin.';

  @override
  String get financeGoalsEmptyBody =>
      'Bir tasarruf hedefi belirle; ilerlemeni ve tahmini bitişini takip edelim.';

  @override
  String get financeGoalsAddButton => 'Hedef ekle';

  @override
  String financeGoalsActiveAverage(int count) {
    return '$count aktif hedef · ortalama';
  }

  @override
  String get financeGoalsEtaCompleted => 'tamamlandı';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    return '~$months ay · ayda $amount';
  }

  @override
  String get financeGoalsEtaNoContribution => 'aylık katkı belirlenmedi';

  @override
  String get financeGoalsFormAddTitle => 'Hedef ekle';

  @override
  String get financeGoalsFormEditTitle => 'Hedefi düzenle';

  @override
  String get financeGoalsFieldName => 'Hedef adı';

  @override
  String get financeGoalsFieldTarget => 'Hedef tutar';

  @override
  String get financeGoalsFieldCurrent => 'Mevcut tutar';

  @override
  String get financeGoalsFieldMonthly => 'Aylık katkı';

  @override
  String get financeSubsEmptyTitle => 'Henüz abonelik eklemedin.';

  @override
  String get financeSubsEmptyBody =>
      'Aktif aboneliklerini ekle; aylık toplam maliyetini tek yerde gör.';

  @override
  String get financeSubsAddSubscriptionButton => 'Abonelik ekle';

  @override
  String financeSubsActiveCount(int count) {
    return '$count aktif abonelik';
  }

  @override
  String get financeSubsPerMonth => '/ ay';

  @override
  String get financeSubsPerYear => '/ yıl';

  @override
  String get financeSubsFormAddTitle => 'Abonelik ekle';

  @override
  String get financeSubsFormEditTitle => 'Aboneliği düzenle';

  @override
  String get financeSubsFieldName => 'Ad';

  @override
  String get financeSubsFieldAmount => 'Tutar';

  @override
  String get financeSubsFieldCategory => 'Kategori (örn. eğlence)';

  @override
  String get financeSubsPeriodMonthly => 'Aylık';

  @override
  String get financeSubsPeriodYearly => 'Yıllık';

  @override
  String get diagnosticsTopBarLabel => 'Ayar · Tanılama';

  @override
  String get diagnosticsTitle => 'Tanılama';

  @override
  String get diagnosticsIntro =>
      'Bu dosya teknik bilgiyi ve son log\'ları içerir; sorun giderme için kullanılır.';

  @override
  String get diagnosticsGenerating => 'Üretiliyor...';

  @override
  String get diagnosticsGenerateExport => 'Oluştur ve Dışa Aktar';

  @override
  String get diagnosticsExportFailed => 'Dışa aktarma başarısız';

  @override
  String get diagnosticsExportSuccess => 'Tanılama dışa aktarıldı';

  @override
  String get diagnosticsLastGenerated => 'Son üretilen';

  @override
  String get diagnosticsCopyPath => 'Yolu kopyala';

  @override
  String get diagnosticsPathCopied => 'Yol kopyalandı';

  @override
  String get settingsHouseholdBackToSettings => 'Ayarlar';

  @override
  String get settingsHouseholdCodeCopiedSnack => 'Kod panoya kopyalandı';

  @override
  String get aiJournalTitle => 'Hızlı Giriş';

  @override
  String get aiJournalInstruction =>
      'Bugün ne yaptığını anlat, senin için kaydedeyim.';

  @override
  String get aiJournalHint =>
      'örn. \"45 dk antrenman yaptım, ~500 kalori tavuklu salata yedim, 2 L su içtim, 30 dk matematik çalıştım\"';

  @override
  String get aiJournalSubmitButton => 'Analiz Et ve Kaydet';

  @override
  String get aiJournalStatusAnalyzing => 'Analiz ediliyor…';

  @override
  String get aiJournalStatusApplying => 'Uygulanıyor…';

  @override
  String get aiJournalStatusCancelled => 'İptal edildi.';

  @override
  String aiJournalStatusApplied(int count) {
    return '$count işlem uygulandı';
  }

  @override
  String aiJournalStatusError(String error) {
    return 'Hata: $error';
  }

  @override
  String routinesBuilderSaveFailedSnack(String error) {
    return 'Kaydedilemedi: $error';
  }

  @override
  String get healthNoTrainingYet =>
      'Henüz antrenman kaydı yok. Egzersizini ekleyince burada görünecek.';

  @override
  String get healthNoBodyDataYet => 'Henüz vücut kompozisyonu verisi yok.';

  @override
  String get healthNoNutritionYet =>
      'Henüz beslenme kaydı yok. Öğünlerini ekleyince burada görünecek.';

  @override
  String get healthNoMealsLogged => 'Bugün için kayıtlı öğün yok.';

  @override
  String get healthBiologyTopBarLabel => 'Sağlık · Biyoloji';

  @override
  String get healthNoVitalsYet => 'Henüz vital ölçümü yok.';

  @override
  String get healthNoBloodPanelYet => 'Henüz kan paneli kaydı yok.';

  @override
  String get healthNoNutrientPanelYet => 'Henüz besin paneli kaydı yok.';

  @override
  String get healthSupplementStackTitle => 'Bugünün takviyeleri';

  @override
  String get archivedCatsTitle => 'Arşivlenmiş Kategoriler';

  @override
  String get archivedCatsEmptyTitle => 'Arşivlenmiş başlık yok';

  @override
  String get archivedCatsEmptyMessage =>
      'Burada görmek için bir kategoriyi arşivle.';

  @override
  String get archivedCatsErrorTitle => 'Arşivlenmiş kategoriler yüklenemedi';

  @override
  String get archivedCatsErrorMessage => 'Lütfen tekrar dene.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Birim: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Arşivden çıkar';

  @override
  String get archivedCatsUnarchivedSnack => 'Kategori arşivden çıkarıldı';

  @override
  String get archivedCatsActionFailedSnack => 'İşlem başarısız';

  @override
  String get archivedCatsTypeBoolean => 'Evet/Hayır';

  @override
  String get archivedCatsTypeText => 'Metin';

  @override
  String get archivedCatsTypeScale => 'Ölçek';

  @override
  String get archivedCatsTypeNumeric => 'Sayısal';

  @override
  String get sysRecoverySecurityWarning => 'GÜVENLİK UYARISI';

  @override
  String get sysRecoveryDbFailed => 'Veritabanı açılamadı.';

  @override
  String get sysRecoveryRetry => 'Tekrar dene';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Yerel veriyi sıfırla (yıkıcı)';

  @override
  String get sysRecoveryResetTitle => 'Tüm Yerel Veriler Sıfırlansın mı?';

  @override
  String get sysRecoveryResetWarning =>
      'Bu işlem tüm yerel sağlık, finans ve kişisel verilerini KALICI olarak silecek.';

  @override
  String get sysRecoveryResetIrreversible => 'Bu işlem geri alınamaz.';

  @override
  String get sysRecoveryCancel => 'Vazgeç';

  @override
  String get sysRecoveryResetEverything => 'HER ŞEYİ SIFIRLA';

  @override
  String get sysRecoveryConfirmTitle => 'Sıfırlamayı Onayla';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Onaylamak için \"$token\" yaz:';
  }

  @override
  String get sysRecoveryConfirm => 'Onayla';

  @override
  String sysRecoveryResetFailed(String error) {
    return 'Sıfırlama başarısız: $error';
  }

  @override
  String get safeRecoveryCriticalError => 'KRİTİK HATA';

  @override
  String get safeRecoveryHeadline => 'Bir şey ters gitti.';

  @override
  String get safeRecoveryQuote =>
      '\"LifeOS güvenle devam edemiyor. Uygulamayı yeniden başlatmayı dene.\"';

  @override
  String get safeRecoveryRestart => 'Uygulamayı yeniden başlat';

  @override
  String get safeRecoveryResetLocal => 'Yerel veriyi sıfırla';

  @override
  String get safeRecoveryResetDialogTitle => 'Veriyi sıfırla?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Tüm yerel veriler silinecek. Bu işlem geri alınamaz.';

  @override
  String get safeRecoveryResetDialogCancel => 'Vazgeç';

  @override
  String get safeRecoveryResetDialogConfirm => 'Sıfırla';

  @override
  String get backFabLabel => 'Geri';

  @override
  String get dosedTagAdd => 'Ekle';

  @override
  String get aiConfirmReviewTitle => 'Yapay Zeka Sonuçlarını İncele';

  @override
  String get aiConfirmActionsTitle => 'Eylemleri Onayla';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Güven: %$percent';
  }

  @override
  String get aiConfirmCancel => 'İptal';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eylemi uygula',
      zero: 'Eylemi uygula',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Henüz aktif hedef yok. Yukarıdan ilk hedefini oluştur.';

  @override
  String get educationPomodoroFocusTip =>
      'Odak penceresini koru — en zorlu işi bu seansa al, dikkat dağıtanları sonraya bırak.';

  @override
  String get educationPomodoroFocusLabel => 'Odak seansı';

  @override
  String get educationPomodoroBreakLabel => 'Mola';

  @override
  String get educationPomodoroSessionsEmpty =>
      'Bugün henüz tamamlanan seans yok. İlk odak seansını bitirince burada görünecek.';

  @override
  String get educationPomodoroStatusDone => 'tamam';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}sa ${minutes}dk';
  }

  @override
  String get stressLevelOptimal => 'İyi durumda – Hazır';

  @override
  String get stressLevelLow => 'Düşük Stres';

  @override
  String get stressLevelModerate => 'Orta Düzey Yük';

  @override
  String get stressLevelHigh => 'Yüksek Zorlanma';

  @override
  String get stressLevelOverreached => 'Aşırı Yüklenme';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'İstirahat Nabzı';

  @override
  String get stressFactorSleepDebt => 'Uyku Borcu';

  @override
  String get stressFactorTrainingLoad => 'Antrenman Yükü';

  @override
  String get stressFactorNasaTlx => 'Öznel (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Hazır';

  @override
  String get recoveryLevelModerate => 'Orta';

  @override
  String get recoveryLevelFatigued => 'Yorgun';

  @override
  String get recoveryLevelRest => 'Dinlenme';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV temel seviyenin altında, hafif bir gün düşünün';

  @override
  String get recoveryRecHrvSuppressed =>
      'HRV belirgin şekilde baskılanmış, dinlenmeye öncelik verin';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'İstirahat nabzı $bpm bpm yükselmiş';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Dün gece yalnızca $hours saat uyku';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return '$hours saatlik birikmiş uyku borcu';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Son zamanlarda yüksek antrenman yükü, toparlanmayı izleyin';

  @override
  String get recoveryRecGood =>
      'Toparlanma iyi görünüyor, antrenmana hazırsınız';

  @override
  String get financeTodayNoTransactions => 'Bugün için işlem yok.';

  @override
  String get categoriesHeading => 'Kategoriler';

  @override
  String get brainMoodSaveFailed => 'Kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get brainMoodScaleVeryBad => 'çok kötü';

  @override
  String get brainMoodScaleBad => 'kötü';

  @override
  String get brainMoodScaleOkay => 'orta';

  @override
  String get brainMoodScaleGood => 'iyi';

  @override
  String get brainMoodScaleVeryGood => 'çok iyi';

  @override
  String get brainEnergyScaleVeryLow => 'çok düşük';

  @override
  String get brainEnergyScaleLow => 'düşük';

  @override
  String get brainEnergyScaleMedium => 'orta';

  @override
  String get brainEnergyScaleHigh => 'yüksek';

  @override
  String get brainEnergyScaleVeryHigh => 'çok yüksek';

  @override
  String get brainCycleSaveFailed => 'Kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Döngünün başı. Kendine alan tanı.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'Enerji yükselir. Yeni şeylere iyi zaman.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Tepe enerji penceresi.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Yavaşlama dönemi. Dinlenmeye öncelik.';

  @override
  String get onboardingRecoAddFailed => 'Eklenemedi. Lütfen tekrar dene.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    return '✓ $count rutin + 1 program eklendi';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    return '✓ $count rutin eklendi';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7 Günlük Uyku Reset';

  @override
  String get onboardingRecoProgramMorningReset21 => '21 Günlük Sabah Reset';

  @override
  String get onboardingRecoProgramHabit66 => '66 Günlük Yeni Habit';

  @override
  String get todayHydrationAddButton => 'Ekle';

  @override
  String get healthInsightSleepDebtTitle => 'Birikmiş Uyku Borcu';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Geçtiğimiz haftada $hours saatlik uyku borcu tespit edildi. AASM gecede 7+ saat önerir.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Önümüzdeki birkaç gece 30-60 dakika ekstra uyumayı hedefleyin';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Tutarlı bir uyku programı sürdürün';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Yatmadan 1 saat önce ekran süresini sınırlayın';

  @override
  String get healthInsightLoadSpikeTitle => 'Antrenman Yükü Sıçraması';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'Haftalık antrenman yükü geçen haftaya göre %$percent arttı. Hızlı yük artışları yaralanma riskini yükseltebilir.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Daha hafif bir seans veya aktif toparlanma günü düşünün';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Olağandışı yorgunluk veya eklem rahatsızlığı için kendinizi izleyin';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Antrenman yükünü haftada %10-15 oranında kademeli artırın';

  @override
  String get healthInsightStressHighTitle => 'Yüksek Stres Tespit Edildi';

  @override
  String healthInsightStressHighReason(int score, String detail) {
    return 'Stres puanınız $score/100. $detail';
  }

  @override
  String get healthInsightStressHighStep1 =>
      '5 dakikalık bir nefes egzersizi deneyin';

  @override
  String get healthInsightStressHighStep2 =>
      'Mümkünse dışarıda kısa bir yürüyüş yapın';

  @override
  String get healthInsightStressHighStep3 =>
      'Farkındalık için stresinize neyin yol açtığını not etmeyi düşünün';

  @override
  String get healthInsightNutritionTitle => 'Beslenme Hedef Dışı';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Beslenme uyum puanınız $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Kalori ve makro hedeflerinizi gözden geçirin';

  @override
  String get healthInsightNutritionStep2 =>
      'Önümüzdeki 2-3 gün için öğünlerinizi önceden planlayın';

  @override
  String get healthInsightNutritionStep3 =>
      'Takip zorsa önce protein alımına odaklanın';

  @override
  String get healthInsightCardioTitle => 'Kardiyometabolik Metrikler';

  @override
  String healthInsightCardioReason(String detail) {
    return 'Bazı kardiyometabolik göstergeler normal aralığın dışında. $detail';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Bu eğilimleri sağlık uzmanınızla görüşün';

  @override
  String get healthInsightCardioStep2 => 'Düzenli takibi sürdürün';

  @override
  String get healthInsightCardioDisclaimer =>
      'Bu bir tıbbi teşhis değildir. Klinik yorum için lütfen bir sağlık uzmanına danışın.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'Sistem Yükü Yüksek';

  @override
  String get healthInsightSystemStrainTitleElevated => 'Sistem Yükü Artmış';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Bileşik yük puanı: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Birden fazla stres sinyali tespit edildi.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Bu gece 8+ saat uykuya öncelik verin';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Bir dinlenme veya aktif toparlanma günü düşünün';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Kafein ve uyarıcı alımını azaltın';

  @override
  String get healthInsightAutonomicTitle => 'Sempatik Aktivite Artmış';

  @override
  String get healthInsightAutonomicStep1 =>
      'Derin nefes veya kutu nefesi (4-7-8 düzeni) uygulayın';

  @override
  String get healthInsightAutonomicStep2 =>
      'Yüksek yoğunluklu antrenmanı geçici olarak sınırlayın';

  @override
  String get healthInsightAutonomicStep3 =>
      'Parasempatik aktivasyona odaklanın: doğa yürüyüşleri, meditasyon';

  @override
  String get healthInsightCardioRiskTitle => 'Kardiyometabolik Risk Artmış';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Risk puanı: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Birden fazla risk faktörü belirlendi.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Risk profilinizi sağlık uzmanınızla görüşün';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Değiştirilebilir faktörlere odaklanın: egzersiz, beslenme, stres yönetimi';

  @override
  String get healthInsightCrpSpikeTitle =>
      'İltihaplanma Sıçraması Tespit Edildi';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Belirtileri izleyin ve herhangi bir hastalığı kaydedin';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Yeterli dinlenme ve toparlanma sağlayın';

  @override
  String get healthInsightCrpSpikeStep3 =>
      '2-4 hafta içinde takip CRP testi düşünün';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    return '$count Tarama Zamanı Geldi';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Planlanması gerekebilecek $count koruyucu taramanız var.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Sağlık Zaman Tüneli\'nde tarama programınızı gözden geçirin';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Zamanı geçmiş kontrolleri sağlık uzmanınızla planlayın';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Genel farkındalık hatırlatıcıları. Gerçek tarama programınızı sağlık uzmanınız belirler.';

  @override
  String healthInsightDimensionScoreReason(int score, String detail) {
    return 'Puan: $score/100. $detail';
  }

  @override
  String get healthInsightFitnessLowTitle => 'Fitness Dikkat Gerektiriyor';

  @override
  String get healthInsightFitnessModerateTitle => 'Fitness Geliştirilebilir';

  @override
  String get healthInsightStrengthLowTitle => 'Kuvvet Dikkat Gerektiriyor';

  @override
  String get healthInsightStrengthModerateTitle => 'Kuvvet Geliştirilebilir';

  @override
  String get healthInsightSleepLowTitle => 'Uyku Dikkat Gerektiriyor';

  @override
  String get healthInsightSleepModerateTitle => 'Uyku Geliştirilebilir';

  @override
  String get healthInsightNutritionLowTitle => 'Beslenme Dikkat Gerektiriyor';

  @override
  String get healthInsightNutritionModerateTitle => 'Beslenme Geliştirilebilir';

  @override
  String get healthInsightStressLowTitle => 'Stres Dikkat Gerektiriyor';

  @override
  String get healthInsightStressModerateTitle => 'Stres Geliştirilebilir';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Kardiyometabolik Dikkat Gerektiriyor';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Kardiyometabolik Geliştirilebilir';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Haftada 150+ dakika orta yoğunlukta aktivite hedefleyin (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      '10 dakikalık yürüyüş seanslarıyla başlayıp kademeli artırın';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Haftada 2+ kuvvet antrenmanı gününü hedefleyin (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Büyük kas grupları için bileşik hareketlere odaklanın';

  @override
  String get healthInsightSleepActionStep1 =>
      'Gecede 7+ saat uykuyu hedefleyin (AASM)';

  @override
  String get healthInsightSleepActionStep2 => 'Tutarlı bir uyku programı tutun';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Daha iyi takip için öğünleri tutarlı şekilde kaydedin';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Önce protein hedeflerine ulaşmaya odaklanın';

  @override
  String get healthInsightStressActionStep1 =>
      'Doğru değerlendirme için PSS-10\'u tamamlamayı düşünün';

  @override
  String get healthInsightStressActionStep2 =>
      'Her gün 5 dakika nefes çalışması veya meditasyon deneyin';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Düzenli takibi sürdürün';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Yorum için sağlık uzmanınıza danışın';

  @override
  String get screeningAnnualCheckupTitle => 'Yıllık Sağlık Kontrolü';

  @override
  String get screeningAnnualCheckupRationale =>
      'Tüm yetişkinler için yılda bir önerilir.';

  @override
  String get screeningBloodPanelTitle => 'Yıllık Kan Paneli';

  @override
  String get screeningBloodPanelRationale =>
      'Temel değerlerin takibi için yıllık kapsamlı kan tahlili.';

  @override
  String get screeningDentalTitle => 'Diş Kontrolü';

  @override
  String get screeningDentalRationale =>
      'Ağız sağlığı için 6 ayda bir önerilir.';

  @override
  String get screeningEyeExamTitle => 'Göz Muayenesi';

  @override
  String get screeningEyeExamRationale =>
      'Göz muayeneleri 1-2 yılda bir önerilir.';

  @override
  String get screeningEyeExamRationaleSenior =>
      '60 yaş üstü yetişkinler için yıllık göz muayenesi önerilir.';

  @override
  String get screeningBloodPressureTitle => 'Tansiyon Ölçümü';

  @override
  String get screeningBloodPressureRationale =>
      'Tüm yetişkinler için düzenli tansiyon takibi önerilir.';

  @override
  String get screeningLipidPanelTitle => 'Lipit Paneli';

  @override
  String get screeningLipidPanelRationale =>
      '40 yaş altı yetişkinler için 4-6 yılda bir lipit taraması.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      '40 yaş üstü yetişkinler için yıllık lipit testi önerilir.';

  @override
  String get screeningDiabetesTitle => 'Diyabet Taraması (HbA1c/Açlık Glukozu)';

  @override
  String get screeningDiabetesRationale =>
      '35 yaş üstü yetişkinler için 3 yılda bir diyabet taraması önerilir.';

  @override
  String get screeningColonTitle => 'Kolorektal Kanser Taraması';

  @override
  String get screeningColonRationale =>
      'Kolorektal tarama 45 yaşından itibaren önerilir.';

  @override
  String get screeningSkinTitle => 'Cilt Kanseri Taraması';

  @override
  String get screeningSkinRationale => 'Yıllık cilt muayenesi önerilir.';

  @override
  String get healthAnalyticsEmpty =>
      'Sağlık analitiği için henüz yeterli veri yok. Egzersiz, uyku ve beslenme verilerinizi kaydetmeye başladıkça kişisel içgörüler burada görünecek.';
}
