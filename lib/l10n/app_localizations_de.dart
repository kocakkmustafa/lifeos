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
      'Muster sind Korrelationen. Stärke ≥ 0,85 belastbar · 0,60–0,85 möglich. Sie implizieren keine Kausalität – es sind Signale, die sich gemeinsam verändern.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Wenn \"$a\" steigt, neigt auch \"$b\" dazu zu steigen.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Wenn \"$a\" steigt, neigt \"$b\" dazu zu sinken.';
  }

  @override
  String get brainVerdictStrong => 'strong';

  @override
  String get brainVerdictCandidate => 'possible';

  @override
  String brainInsightDetailStats(Object n, Object r) {
    return 'Measured over $n shared days (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Window: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Correlation, not causation — a signal worth watching, not a diagnosis.';

  @override
  String get brainStreakForgivenessNote =>
      'Missing a day doesn\'t break a habit — research shows a single skip doesn\'t set you back. Pick up where you left off.';

  @override
  String get reengageChannelName => 'Gentle check-ins';

  @override
  String get reengageChannelDesc =>
      'A rare, kind invitation to look back at what your twin learned — never a nag.';

  @override
  String get earlyWindowTitle => 'Week two — the trickiest bend';

  @override
  String get earlyWindowBody =>
      'Habits settle in about 66 days on average, and weeks 2–3 are where most people slip. Missing a day doesn\'t undo anything — small continues are enough.';

  @override
  String get reengageTitle => 'A quiet week — that\'s okay';

  @override
  String get reengageBody =>
      'Two minutes is enough to look at what your twin learned about you. No logging required.';

  @override
  String get routinesTodayCompleteAction => 'Complete';

  @override
  String get routinesSkipToday => 'Skip today on purpose';

  @override
  String get routinesSkipTodaySub =>
      'Doesn\'t hurt your streak or strength — it\'s a choice, not a miss.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '$name skipped today — your streak is safe.';
  }

  @override
  String get todayFreshStartKicker => 'FRESH START';

  @override
  String get todayFreshStartWeek =>
      'New week — a good moment to start something small.';

  @override
  String get todayFreshStartMonth =>
      'New month — a good moment to start something small.';

  @override
  String get todayFreshStartCta => 'Browse programs';

  @override
  String get todayFreshStartDismiss => 'Not today';

  @override
  String get routinesStrengthLabel => 'HABIT STRENGTH';

  @override
  String get routinesStrengthHint =>
      'Recent days weigh more — a miss dents it, never resets it.';

  @override
  String get settingsRowYourDataTitle => 'About your data';

  @override
  String get settingsRowYourDataSub =>
      'Where it lives, what the AI sees, what syncs';

  @override
  String get yourDataTitle => 'Your Data';

  @override
  String get yourDataHero =>
      'Nothing leaves your device unless you turn on sync.';

  @override
  String get yourDataWhereTitle => 'WHERE IT LIVES';

  @override
  String get yourDataWhereBody =>
      'Everything you log is stored on this device, in an encrypted database (SQLCipher). There is no LifeOS server keeping a copy of your life.';

  @override
  String get yourDataAiTitle => 'WHAT THE AI SEES';

  @override
  String get yourDataAiBody =>
      'The AI runs entirely on your phone as a local model. Your questions and your data are processed on-device and are never sent to a cloud AI — the cloud path is switched off at build time.';

  @override
  String get yourDataSyncTitle => 'WHAT SYNCS — ONLY IF YOU TURN IT ON';

  @override
  String get yourDataSyncBody =>
      'If you create an account and enable sync, only your trackers and their entries travel between your devices. Health, finance, journal and AI data never leave this device. Anonymous crash reports help us fix bugs — you can turn them off in Settings → Privacy.';

  @override
  String get yourDataProofTitle => 'SEE IT FOR YOURSELF';

  @override
  String get yourDataProofBody =>
      'Turn on airplane mode and keep using LifeOS — logging, insights and the on-device AI keep working. An app that needed your data somewhere else couldn\'t do that.';

  @override
  String get yourDataYoursTitle => 'IT\'S YOURS TO TAKE';

  @override
  String get yourDataBackupCta => 'Back up your data';

  @override
  String get yourDataPolicyCta => 'Privacy policy';

  @override
  String get todayCaptureHint =>
      'Type it: \"coffee 45, water 500, slept 8 hours\"';

  @override
  String todayCaptureSaved(Object count) {
    return '$count entries saved';
  }

  @override
  String get captureSheetTitle => 'HERE\'S WHAT I UNDERSTOOD';

  @override
  String get captureSheetUnknown => 'not understood — won\'t be saved';

  @override
  String get captureSheetUnknownLabel => 'Not understood';

  @override
  String get captureSheetLowConfidence => 'check this';

  @override
  String captureSheetApply(Object count) {
    return 'Add $count entries';
  }

  @override
  String get captureSheetCancel => 'Cancel';

  @override
  String get captureTypeExpense => 'Expense';

  @override
  String get captureTypeIncome => 'Income';

  @override
  String get captureTypeWater => 'Water';

  @override
  String get captureTypeSleep => 'Sleep';

  @override
  String get captureTypeCaffeine => 'Caffeine';

  @override
  String get captureTypeWorkout => 'Exercise';

  @override
  String get captureTypeSteps => 'Steps';

  @override
  String get captureTypeMood => 'Mood';

  @override
  String get financeDueTitle => 'DUE NOW';

  @override
  String get financeDueConfirm => 'Log it';

  @override
  String get financeDueSkip => 'Skip';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title logged';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / year';
  }

  @override
  String get financeSubsDueBadge => 'due now';

  @override
  String get financeSubKindSubscription => 'Subscription';

  @override
  String get financeSubKindBill => 'Bill';

  @override
  String get financeSubKindRent => 'Rent';

  @override
  String get financeSubKindSalary => 'Salary';

  @override
  String get financeSubsFieldNextCharge => 'Next due date (optional)';

  @override
  String get financeBudgetMethodFlat => 'Free-form';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Zero-based';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Unassigned: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Over-assigned: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Every unit has a job.';

  @override
  String get financeBudgetNoIncomeNote =>
      'No income logged this month — targets can\'t be derived, and we don\'t invent them.';

  @override
  String get financeBudgetApply503020 => 'Apply from real income';

  @override
  String get financeBudget503020Applied =>
      '3 envelopes set from this month\'s real income';

  @override
  String get financeBudgetCatNeeds => 'Needs';

  @override
  String get financeBudgetCatWants => 'Wants';

  @override
  String get financeBudgetCatSavings => 'Savings';

  @override
  String get financeReflectTitle => 'WEEKLY REFLECTION';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'This week you spent $amount — $category led.';
  }

  @override
  String get financeReflectQuestion =>
      'Which of it felt right, which was habit? No judgment — just noticing.';

  @override
  String get financeReflectCta => 'Jot a note';

  @override
  String get financeReflectJournalTitle => 'Weekly money reflection';

  @override
  String get financeReflectSaved => 'Saved to your journal';

  @override
  String get financeDueNotifTitle => 'A recurring item is due';

  @override
  String get financeDueNotifBody =>
      'Confirm or skip it on the Finance screen — nothing is logged without you.';

  @override
  String get financeReflectNotifTitle => '2-minute money reflection';

  @override
  String get financeReflectNotifBody =>
      'The week is closing — a quick look at where it went.';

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
  String get brainSettingsReportDesc =>
      'See something the on-device AI got wrong or inappropriate? Flag it — your report stays private on this device.';

  @override
  String get aiReportTitle => 'Report an AI response';

  @override
  String get aiReportSubtitle =>
      'Flag an inaccurate or inappropriate AI output. Your report is kept on this device only.';

  @override
  String get aiReportReasonInaccurate => 'Inaccurate';

  @override
  String get aiReportReasonInappropriate => 'Inappropriate';

  @override
  String get aiReportReasonUnhelpful => 'Unhelpful';

  @override
  String get aiReportReasonOther => 'Other';

  @override
  String get aiReportNoteHint => 'Add details (optional)';

  @override
  String get aiReportSubmit => 'Submit report';

  @override
  String get aiReportSaved => 'Thanks — your report is saved on this device.';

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
  String get brainSettingsDisclaimerPlain =>
      'Your brain stays on this device. Suggestions are informational; they are not medical or investment advice.';

  @override
  String get brainSettingsDisclaimer =>
      'Dein Gehirn bleibt verschlüsselt auf deinem Gerät. Vorschläge dienen nur zur Information; keine Diagnose- oder Anlageberatung.';

  @override
  String get brainSettingsPrivacyCard =>
      'Dein Gehirn ist zu 100 % auf deinem Gerät, verschlüsselt (sqlite3mc). Keine persönlichen Daten verlassen es. Nur anonyme Abfragen für Preise/Nachrichten/Wetter gehen hinaus.';

  @override
  String get brainStorageFallbackWarning =>
      'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.';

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
  String get privacyHook3 =>
      'You\'re not asking a server — you\'re asking your own phone. LifeOS\'s AI thinks entirely on-device, without ever touching the internet.';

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
  String get brainZReportMicFailed =>
      'The microphone couldn\'t be started — recording did not begin and nothing was captured. Check the mic permission, or just type your day below.';

  @override
  String get brainZReportPhotoPrompt =>
      'Describe what food and drink you see in this photo, with rough portion sizes. Answer in one short sentence. If you are not sure, say so instead of guessing.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Some photos could not be analysed and were left out. Check the text above before processing.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Your photos could not be analysed: the on-device AI isn\'t ready (or this model can\'t read images). They were not added to today\'s report.';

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
  String get brainCycleRegularityRegular => 'Regular';

  @override
  String get brainCycleRegularityIrregular => 'Irregular';

  @override
  String get brainCycleStatusPregnancy => 'Pregnancy';

  @override
  String get brainCycleStatusBreastfeeding => 'Breastfeeding';

  @override
  String get brainCycleStatusBirthControl => 'Birth control';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopause';

  @override
  String get brainCycleSyncAction => 'Update from health data';

  @override
  String get brainCycleSyncDialogTitle => 'Update cycle anchor?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Your health data shows the last period start as $date. Update the cycle anchor to this date?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Update';

  @override
  String get brainCycleSyncDialogCancel => 'Cancel';

  @override
  String get brainCycleSyncNoData =>
      'No period record found in your health data.';

  @override
  String get brainCycleSyncDenied =>
      'Permission denied. Enable access in Health settings to sync.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Reads directly from Apple Health / Health Connect. Nothing leaves your device.';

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
  String get educationCoursesEmpty => 'You haven\'t added any courses yet.';

  @override
  String get educationBooksEmpty => 'You haven\'t added any books yet.';

  @override
  String get lifeDailySummaryTitle => 'Daily Summary';

  @override
  String get domainContentEmptyDefault => 'No data yet. Make your first entry.';

  @override
  String get healthRoleCoach => 'COACH';

  @override
  String get brainMetricWater => 'Water';

  @override
  String get brainMetricSleep => 'Sleep';

  @override
  String get brainMetricSteps => 'Steps';

  @override
  String get brainMetricMood => 'Mood';

  @override
  String get brainMetricWorkout => 'Workout';

  @override
  String get brainMetricWeight => 'Weight';

  @override
  String get brainMetricCaffeine => 'Caffeine';

  @override
  String get brainMetricScreenTime => 'Screen time';

  @override
  String get brainMetricMeditation => 'Meditation';

  @override
  String get brainMetricReading => 'Reading';

  @override
  String get brainMetricGratitude => 'Gratitude';

  @override
  String get brainMetricEnergy => 'Energy';

  @override
  String get brainMetricCyclePhase => 'Cycle phase';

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
  String get educationHistoryEmpty =>
      'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.';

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
  String get educationAnalyticsKpiActiveDays => 'Active days';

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
  String get healthHubMedsTitle => 'Medications';

  @override
  String get healthHubMedsSub => 'Track what you take and when';

  @override
  String get healthHubStretchTitle => 'Stretching program';

  @override
  String get healthHubStretchSub => 'Mobility routine, step by step';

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
  String get healthAnalyticsMenuSub =>
      'Correlations, performance & deficiency insights';

  @override
  String get healthBiologyMenu => 'Biology & vitals';

  @override
  String get healthBiologyMenuSub => 'Vital trends, blood & nutrient panels';

  @override
  String get healthBodyMenu => 'Body measurements';

  @override
  String get healthBodyMenuSub => 'Waist, hips, chest & arm';

  @override
  String get healthBloodworkMenu => 'Bloodwork';

  @override
  String get healthBloodworkMenuSub => 'Markers, reference ranges & trends';

  @override
  String get healthWellnessScoreMenu => 'Wellness score';

  @override
  String get healthWellnessScoreMenuSub => 'Daily readiness & domain breakdown';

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
  String healthScoreWindow(Object start, Object end) {
    return 'Last 7 days · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'CONFIDENCE $percent%';
  }

  @override
  String get healthScoreLoadError => 'The score can\'t be computed right now.';

  @override
  String get healthDimFitness => 'Fitness';

  @override
  String get healthDimStrength => 'Strength';

  @override
  String get healthDimSleep => 'Sleep';

  @override
  String get healthDimNutrition => 'Nutrition';

  @override
  String get healthDimStress => 'Stress';

  @override
  String get healthDimCardio => 'Cardiometabolic';

  @override
  String get healthHowTitle => 'HOW THIS SCORE IS CALCULATED';

  @override
  String get healthHowShrinkage =>
      'Each area gets a confidence level based on how much data you\'ve logged. Low-confidence areas are pulled toward the neutral 70 and carry less weight — sparse data can\'t fake a strong score.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Weight $weight% · confidence $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: not included — not enough data yet';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'System-strain adjustment: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Recovery-balance adjustment: $delta';
  }

  @override
  String healthHowDataQuality(Object active, Object total, Object percent) {
    return '$active of $total areas have enough data · average confidence $percent%';
  }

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
  String get healthImpactDisclaimer =>
      'Possible associations, not a diagnosis — discuss any result with a clinician.';

  @override
  String get bloodTrendTitle => 'Trend';

  @override
  String get bloodTrendSingle =>
      'You need at least two tests to see a trend — your curve will appear here after your next test.';

  @override
  String get bloodTrendLatest => 'Latest';

  @override
  String get bloodTrendPrevious => 'Previous';

  @override
  String get bloodTrendRising => 'Rising';

  @override
  String get bloodTrendFalling => 'Falling';

  @override
  String get bloodTrendStable => 'Stable';

  @override
  String get bloodConsultPersistent =>
      'This value has shown up outside the reference range in your last two tests. You might consider talking to a healthcare professional.';

  @override
  String get bloodConsultSevere =>
      'This value is well outside the reference range. You might consider talking to a healthcare professional.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS doesn\'t diagnose; this is only a summary of your own data. Talk to your doctor about decisions.';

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
  String get lifeHubLifeCenter => 'Life center';

  @override
  String get lifeHubLifeCenterSub =>
      'Log what mattered today — it feeds your alignment score';

  @override
  String get todayQuickChipLifeCenter => '+ life center';

  @override
  String get lifeHubLifestyle => 'Lifestyle';

  @override
  String get lifeHubLifestyleSub =>
      'Films, series, books and games captured from your journal';

  @override
  String get lifeHubTemplates => 'Template browser';

  @override
  String get lifeHubTemplatesSub => 'Ready-made programs across every domain';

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
  String get lifeFreqFlexible => 'Flexible';

  @override
  String get lifeWeeklyTargetLabel => 'Days per week';

  @override
  String get lifeWeeklyTargetHint =>
      'Missing a day won\'t break anything — only the week counts.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target this week';
  }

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
  String get miscWeeklyAiRoleTag => 'REFLEXION · KI';

  @override
  String get miscWeeklySectionRetreat => 'RÜCKZUG MIT 3 FRAGEN';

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
  String routinesReminderSuggestion(Object time) {
    return 'You usually log around $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Use';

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
  String get settingsRowArchivedCategoriesTitle => 'Archived categories';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'See and restore what you archived';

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
  String get settingsRowTrackersTitle => 'Custom trackers';

  @override
  String get settingsRowTrackersSub =>
      'Track anything with your own daily metrics';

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
  String get settingsSyncDoneSnack =>
      'Sync complete — your data is up to date.';

  @override
  String settingsSyncFailedSnack(Object error) {
    return 'Sync failed: $error';
  }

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
  String get settingsHouseholdFooterPreview =>
      'Your choices are saved, but nothing is shared yet: cross-member sharing isn\'t switched on. When it goes live you\'ll be told exactly what becomes visible before anything leaves your device.';

  @override
  String get settingsHouseholdUnavailable =>
      'Shared household isn\'t available right now: this device can\'t reach the household service. Nothing has been saved or shared. Your own data is untouched.';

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
  String get settingsMemoryAddPreviewAi =>
      '\"I\'ll categorise this on your device and save it with the confidence I actually compute. I\'ll take it into account in the next chat.\"';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      '\"The on-device AI isn\'t ready, so I\'ll save this exactly as you wrote it — without a category. I\'ll still take it into account.\"';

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
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileGenderOther => 'Other';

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
  String get todayHydrationGoalTitle => 'Daily water goal';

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
  String get onb2HeroTitle => 'Eine KI, die dein ganzes Leben sieht.';

  @override
  String get onb2HeroQuote =>
      'Nichts verlässt dein Gerät – es sei denn, du schaltest die Sync ein.';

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
  String get onboardingPhoneEnough =>
      'A smartwatch isn\'t required — LifeOS works fully with your phone\'s data and what you log by hand.';

  @override
  String get onboardingAhaExampleTag => 'EXAMPLE INSIGHT';

  @override
  String get onboardingAhaExampleInsight =>
      'In weeks your sleep drops below 6 hours, your spending rises by 23%.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'After 2 weeks of data, LifeOS calculates this from YOUR own data — it doesn\'t make it up, it shows you the evidence.';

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
  String get privacyHookPermissionMicro =>
      'Reminders are scheduled on your device — nothing about them leaves it.';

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
  String get pw2RowTrackers => 'Custom trackers';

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
  String get pw2RowSync => 'Geräteübergreifender Tracker-Sync';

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
  String get pw2TrialN2T => 'Tag 12 · weiterhin kostenlos';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · noch 2 Tage — jederzeit im Store kündbar';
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
  String pw2PriceCaptionYearly(Object price) {
    return '$price/Jahr · verlängert sich automatisch · jederzeit kündbar';
  }

  @override
  String get pw2PeriodMonthly => 'Monatlich';

  @override
  String get pw2PeriodYearly => 'Jährlich';

  @override
  String pw2YearlySavings(Object percent) {
    return '$percent % sparen';
  }

  @override
  String get pw2YearlyTrialNote =>
      'Der Gratis-Test gilt für Monatspläne — der Jahresplan startet sofort.';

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
  String get privacyHook5 =>
      'The one thing that doesn\'t change when you upgrade: your data still stays on your phone — nothing leaves unless you turn on sync.';

  @override
  String get paywallFreeTierPromise =>
      'The free tier will never be pulled out from under you — what\'s free today stays free.';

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
  String get healthPhoneEnough =>
      'No wearable? LifeOS works fully with just your phone.';

  @override
  String get privacyHook2 =>
      'LifeOS isn\'t a cloud service — it\'s a private mind in your pocket. Your health, habits, and routines live encrypted, only on your device.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Automatisch aus deinen Gesundheitsdaten erledigt';

  @override
  String get healthCoachEmpty =>
      'Your coach starts speaking here as you log data.';

  @override
  String get healthReadinessEmptyHint =>
      'Connect Apple Health or add a log — your readiness score and metrics build here from your real data.';

  @override
  String get healthEmptyToday =>
      'No entries today. Your day\'s logs will appear here as you add them.';

  @override
  String get healthEmptyWorkout => 'No workouts logged yet.';

  @override
  String get healthEmptyNutrition => 'No meals logged yet.';

  @override
  String get healthEmptySleep => 'No sleep logged yet.';

  @override
  String get healthEmptyMedication =>
      'No medication or supplements logged yet.';

  @override
  String get healthEmptyBloodwork => 'No bloodwork logged yet.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes min · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · C $c · F $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '${hours}h ${minutes}m sleep';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Log a workout';

  @override
  String get healthHubWorkoutLogSub =>
      'Strength or cardio session with duration and calories';

  @override
  String get healthHubNutritionLogTitle => 'Log a meal';

  @override
  String get healthHubNutritionLogSub =>
      'Meal with calories and macros — nothing is estimated';

  @override
  String get healthEmptyMeasurementHistory => 'No measurements logged yet.';

  @override
  String get healthEmptyLogCta => 'Add log';

  @override
  String get chronicTitle => 'Chronic tracking';

  @override
  String get chronicIntro =>
      'For anyone who tracks medication, measurements or bloodwork regularly — everything in one place.';

  @override
  String chronicMedsCount(String count) {
    return 'Active medications: $count';
  }

  @override
  String get chronicEmptyMeds => 'No active medications yet. Tap to add one.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Last measurement: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'No measurements logged yet. Tap to add one.';

  @override
  String chronicBloodworkSummary(String count, String date) {
    return '$count recorded panel(s) · last: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'No bloodwork logged yet. Tap to add your first panel.';

  @override
  String get healthChronicRowTitle => 'Chronic tracking';

  @override
  String get healthChronicRowSub =>
      'Track your medication, measurements and bloodwork in one place';

  @override
  String get educationMentorEmpty =>
      'Your mentor starts speaking here as you log your study.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Your weekly total and daily breakdown build here as you log study time.';

  @override
  String get educationEmptyToday => 'No study logged for today.';

  @override
  String get educationEmptyCourses => 'You haven\'t added any courses yet.';

  @override
  String get educationEmptyBooks => 'You haven\'t added any books yet.';

  @override
  String get educationEmptyPomodoro => 'No pomodoro sessions yet.';

  @override
  String get educationEmptyPlan => 'No weekly plan yet.';

  @override
  String get educationEmptyReview =>
      'A review needs at least a few days of study data.';

  @override
  String get educationEmptyAddCta => 'Add task / template';

  @override
  String get miscVehicleEmpty =>
      'You haven\'t added a vehicle yet. Add one to track fuel, service and costs in one place.';

  @override
  String get miscVehicleEmptyCta => 'Add vehicle';

  @override
  String get healthBloodworkEmpty =>
      'No bloodwork added yet. When you enter panel results, your markers, reference ranges and trends appear here.';

  @override
  String get healthVitalsEmptyMessage =>
      'Your vital signs will appear here once Apple Health or Health Connect is connected, or as you log data.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'No body measurements yet. Once you record your first measurement, your weight, waist, body-fat and muscle trends will appear here.';

  @override
  String get weeklyEssenceEmpty =>
      'Not enough data yet for your weekly summary. As you track mood, focus and habits, this week\'s essence will appear here.';

  @override
  String get weeklyReflectionEmpty =>
      'No reflection yet. Once enough journal entries pile up, a weekly summary appears here.';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snack';

  @override
  String get mealPreWorkout => 'Pre-workout';

  @override
  String get mealPostWorkout => 'Post-workout';

  @override
  String get healthLogWorkoutTitle => 'Log workout';

  @override
  String get healthLogCardioTitle => 'Log cardio';

  @override
  String get healthLogMealTitle => 'Log meal';

  @override
  String get healthLogVitalTitle => 'Log measurement';

  @override
  String get healthLogSheetSubtitle =>
      'Only what you enter is saved — nothing is estimated.';

  @override
  String get healthFieldName => 'Name (optional)';

  @override
  String get healthFieldDurationMin => 'Duration (min)';

  @override
  String get healthFieldCaloriesKcal => 'Calories (kcal)';

  @override
  String get healthFieldActivityName => 'Activity';

  @override
  String get healthFieldDistanceKm => 'Distance (km, optional)';

  @override
  String get healthFieldProteinG => 'Protein (g)';

  @override
  String get healthFieldCarbsG => 'Carbs (g)';

  @override
  String get healthFieldFatG => 'Fat (g)';

  @override
  String get healthFieldValue => 'Value';

  @override
  String get healthLogSave => 'Save';

  @override
  String get healthLogPositiveNumber => 'Enter a number greater than 0';

  @override
  String get healthLogSavedSnack => 'Saved';

  @override
  String get healthLogFailedSnack =>
      'Couldn\'t save — nothing was written, try again.';

  @override
  String get commonNotSavedSnack =>
      'Couldn\'t apply — nothing changed. Try again.';

  @override
  String get healthVitalRestingHr => 'Resting heart rate';

  @override
  String get healthVitalSystolic => 'Systolic';

  @override
  String get healthVitalDiastolic => 'Diastolic';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Mobility';

  @override
  String get healthTrainingTypeOther => 'Other';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    return '$count sessions · $minutes min';
  }

  @override
  String get healthBodyCompAllMeasurements => 'All measurements';

  @override
  String healthBodyCompLatest(String date) {
    return 'Latest: $date';
  }

  @override
  String get healthStatWaist => 'Waist';

  @override
  String healthMealsCount(int count) {
    return '$count meals';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Previous week';

  @override
  String get weeklyNextWeek => 'Next week';

  @override
  String get weeklyMetricSleep => 'Avg sleep';

  @override
  String get weeklyMetricWater => 'Water';

  @override
  String get weeklyMetricFocus => 'Focus time';

  @override
  String get monthlySummarySection => 'MONTH SUMMARY';

  @override
  String get weeklyMetricHabits => 'Habits';

  @override
  String weeklyValueCompletions(int count) {
    return '$count completions';
  }

  @override
  String get weeklyMetricRoutines => 'Routine completion';

  @override
  String get weeklyMetricAlignment => 'Alignment';

  @override
  String get weeklyMetricJournal => 'Journal entries';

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
    return '$pct%';
  }

  @override
  String weeklyValueScore(int score) {
    return '$score/100';
  }

  @override
  String weeklyInsightRange(String start, String end) {
    return 'From notes between $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'The freedom simulator runs on your real net-worth and savings data. Add your assets and monthly savings in Finance, and you\'ll see when you reach financial freedom here.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'No milestones yet. Edit this project to add your goals.';

  @override
  String get lifeProjectResourcesEmpty =>
      'No resources yet. Add resources like budget and time for this project.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Deadline: $date';
  }

  @override
  String get alignSuggestPushTask => 'Push one critical task.';

  @override
  String get alignSuggestFixPhysical => 'Fix your physical routine.';

  @override
  String get alignSuggestControlSpending => 'Control your spending.';

  @override
  String get alignSuggestLogGoals => 'Log something for your long-term goals.';

  @override
  String get alignSuggestImproveSleep => 'Improve your sleep quality.';

  @override
  String get alignSuggestSolidDiscipline => 'Solid discipline today.';

  @override
  String get alignSuggestStartLogging =>
      'Log one thing today — your score starts from what you actually record.';

  @override
  String get alignNoDataYet => 'no data yet';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — off track · 10 — fully aligned · today $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabetes';

  @override
  String get profileChronicHypertension => 'Hypertension';

  @override
  String get profileChronicAsthma => 'Asthma';

  @override
  String get profileChronicHeart => 'Heart condition';

  @override
  String get profileChronicThyroid => 'Thyroid';

  @override
  String get profileChronicOther => 'Other';

  @override
  String get profileFieldSelectPlaceholder => 'Select...';

  @override
  String get backupTitle => 'Backup & Restore';

  @override
  String get backupLoadingTitle => 'Loading';

  @override
  String get backupLoadingMessage => 'Preparing backup tools...';

  @override
  String get backupToolsUnavailable => 'Backup tools unavailable';

  @override
  String get backupSectionBackup => 'Backup';

  @override
  String get backupExportToFile => 'Export backup to file';

  @override
  String backupExportedTo(String path) {
    return 'Exported to $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Last export: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Exported at: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Restore';

  @override
  String get backupRestoreMode => 'Restore mode';

  @override
  String get backupModeReplace => 'Replace';

  @override
  String get backupModeMerge => 'Merge';

  @override
  String get backupMergeComingSoon => 'Merge is coming soon.';

  @override
  String get backupFilePickerUnsupported => 'File picker not supported yet';

  @override
  String get backupChooseFile => 'Choose backup file';

  @override
  String get backupPasteFilePath => 'Paste file path';

  @override
  String get backupLoadPreview => 'Load preview';

  @override
  String get backupReplaceWarning => 'Replace will overwrite local data.';

  @override
  String get backupRestoreButton => 'Restore backup';

  @override
  String get backupPreviewTitle => 'Preview';

  @override
  String backupPreviewSchema(String version) {
    return 'Schema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Exported at: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Categories: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Entries: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Plans: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Journal entries: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Skipped invalid: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Restore backup?';

  @override
  String get backupRestoreDialogBody =>
      'This will replace local data. Make sure you have a safe backup.';

  @override
  String get backupCancel => 'Cancel';

  @override
  String get backupRestoreConfirm => 'Restore';

  @override
  String get backupRestoreCompleted => 'Restore completed';

  @override
  String get privacyTitle => 'Privacy & Data';

  @override
  String get privacyYourDataTitle => 'Your Data';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS stores your data primarily on your device.';

  @override
  String get privacyYourDataBody2 =>
      'Entries, categories, plans, and notes are saved locally using app storage.';

  @override
  String get privacyYourDataBody3 =>
      'No data is sold or shared with third parties.';

  @override
  String get privacySyncTitle => 'Sync (Optional)';

  @override
  String get privacySyncBody1 =>
      'If you enable sync, your data is copied to your cloud account to keep devices in sync.';

  @override
  String get privacySyncBody2 =>
      'Sync conflicts are resolved safely to avoid data loss.';

  @override
  String get privacySyncBody3 => 'You can use LifeOS without enabling sync.';

  @override
  String get privacyBackupTitle => 'Backup & Export';

  @override
  String get privacyBackupBody1 => 'You can export your data at any time.';

  @override
  String get privacyBackupBody2 =>
      'Backup files are saved locally and fully controlled by you.';

  @override
  String get privacyBackupBody3 =>
      'Exported files may contain sensitive information.';

  @override
  String get privacyLogsTitle => 'Logs & Diagnostics';

  @override
  String get privacyLogsBody1 =>
      'LifeOS keeps technical logs on your device to help diagnose issues.';

  @override
  String get privacyLogsBody2 =>
      'Logs do not include personal content unless required for debugging.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Diagnostics logs';

  @override
  String get privacyVerbosityQuiet => 'Quiet';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Verbose';

  @override
  String get privacyVerbosityHelp =>
      'Quiet logs only warnings and errors. Verbose adds more detail for support.';

  @override
  String get privacyCrashReportsTitle => 'Crash reports';

  @override
  String get privacyCrashReportsBody =>
      'Anonymous crash reports help us fix bugs. They never include your personal data. Turn this off to opt out.';

  @override
  String get privacyCrashReportsToggle => 'Send anonymous crash reports';

  @override
  String get privacyControlTitle => 'Your Control';

  @override
  String get privacyControlBody1 => 'Delete or archive data anytime';

  @override
  String get privacyControlBody2 => 'Export or restore your data';

  @override
  String get privacyControlBody3 => 'Disable sync';

  @override
  String get privacyControlBody4 => 'Clear logs';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get privacyPolicyButton => 'View Privacy Policy';

  @override
  String get healthConnectAppleHealthDescription =>
      'Connect to Apple Health for automatic data syncing';

  @override
  String get healthConnectHealthConnectDescription =>
      'Connect to Google Health Connect for automatic data syncing';

  @override
  String healthConnectLastSync(String time) {
    return 'Last sync: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Data Permissions';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Permission denied for $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle => 'Data Conflict Resolution';

  @override
  String get healthConnectConflictResolutionDescription =>
      'When both manual and automatic data exist for the same metric:';

  @override
  String get healthConnectPreferAutomaticLabel => 'Prefer automatic (default)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Uses wearable/API data. Manual entries kept as reference.';

  @override
  String get healthConnectPreferManualLabel => 'Prefer manual';

  @override
  String get healthConnectPreferManualDescription =>
      'Manual entries override automatic data when both exist.';

  @override
  String get healthConnectPrivacyNote =>
      'Your health data is stored locally on your device and encrypted before any cloud sync. We never share your health data with third parties.';

  @override
  String get healthConnectMetricSteps => 'Steps';

  @override
  String get healthConnectMetricWorkouts => 'Workouts';

  @override
  String get healthConnectMetricActiveMinutes => 'Active Minutes';

  @override
  String get healthConnectMetricSleepDuration => 'Sleep Duration';

  @override
  String get healthConnectMetricSleepStages => 'Sleep Stages';

  @override
  String get healthConnectMetricRestingHeartRate => 'Resting Heart Rate';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Blood Pressure';

  @override
  String get quickAddTitle => 'Quick Add';

  @override
  String quickAddDateLabel(String date) {
    return 'Date: $date';
  }

  @override
  String get quickAddEmptyTitle => 'No pinned categories';

  @override
  String get quickAddEmptyMessage => 'Pin categories to use Quick Add.';

  @override
  String get quickAddAddAllFilled => 'Add All Filled';

  @override
  String get quickAddNothingToAdd => 'Nothing to add';

  @override
  String quickAddAddedEntries(int count) {
    return 'Added $count entries';
  }

  @override
  String get quickAddInvalidNumber => 'Invalid number';

  @override
  String get quickAddNoteTooltip => 'Note';

  @override
  String get quickAddDone => 'Done';

  @override
  String get quickAddTextLabel => 'Text';

  @override
  String get quickAddValueLabel => 'Value';

  @override
  String get quickAddNoteLabel => 'Note';

  @override
  String quickAddAddedSingle(String title) {
    return 'Added: $title';
  }

  @override
  String get quickAddAddButton => 'Add';

  @override
  String get quickAddUndo => 'UNDO';

  @override
  String get quickAddUndone => 'Undone';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'As you log more study, your mentor will start offering personal suggestions based on this data.';

  @override
  String get healthScoreEmptyMessage =>
      'Your readiness score is computed from your real health data. Connect Apple Health or log sleep/activity/HRV — your score will appear here.';

  @override
  String get healthScoreEmptyCta => 'Connect health data';

  @override
  String get financeDeleteConfirmTitle => 'Delete?';

  @override
  String get financeDeleteConfirmBody =>
      'Are you sure you want to delete this item? This cannot be undone.';

  @override
  String get financeDeleteCancel => 'Cancel';

  @override
  String get financeDeleteConfirm => 'Delete';

  @override
  String get healthStressHistoryEmpty => 'No stress entries yet';

  @override
  String get healthTrainingEmpty =>
      'No training programs yet. Add your first to get started.';

  @override
  String get healthTrainingNewProgram => 'New program';

  @override
  String get healthTrainingEditProgram => 'Edit program';

  @override
  String get healthTrainingProgramName => 'Program name';

  @override
  String get healthTrainingTypeStrength => 'Strength';

  @override
  String get healthTrainingTypeCardio => 'Cardio';

  @override
  String get healthTrainingTypeStretch => 'Stretch';

  @override
  String get healthTrainingTypeSport => 'Sport';

  @override
  String get healthTrainingWeeklyFrequency => 'Weekly frequency';

  @override
  String get healthTrainingDurationMin => 'Duration (min)';

  @override
  String get healthTrainingIntensityLow => 'Low';

  @override
  String get healthTrainingIntensityModerate => 'Moderate';

  @override
  String get healthTrainingIntensityHigh => 'High';

  @override
  String get healthTrainingNotes => 'Notes';

  @override
  String get healthTrainingActive => 'Active';

  @override
  String get healthTrainingCancel => 'Cancel';

  @override
  String get healthTrainingSave => 'Save';

  @override
  String get healthTrainingUnnamed => 'Unnamed';

  @override
  String get healthTrainingPerWeekShort => 'x/week';

  @override
  String get healthTrainingMinutesShort => 'min';

  @override
  String get healthNutritionEmpty =>
      'No nutrition plans yet. Add your first to get started.';

  @override
  String get healthNutritionAddPlan => 'Add plan';

  @override
  String get healthNutritionNewPlan => 'New plan';

  @override
  String get healthNutritionEditPlan => 'Edit plan';

  @override
  String get healthNutritionPlanName => 'Plan name';

  @override
  String get healthNutritionTypeDaily => 'Daily';

  @override
  String get healthNutritionTypeWeekly => 'Weekly';

  @override
  String get healthNutritionTargetCalories => 'Target calories';

  @override
  String get healthNutritionProteinG => 'Protein (g)';

  @override
  String get healthNutritionCarbsG => 'Carbs (g)';

  @override
  String get healthNutritionFatsG => 'Fats (g)';

  @override
  String get healthNutritionMealsPerDay => 'Meals per day';

  @override
  String healthNutritionMealsCount(int count) {
    return '$count meals';
  }

  @override
  String get healthNutritionNotes => 'Notes';

  @override
  String get healthNutritionActive => 'Active';

  @override
  String get healthNutritionCancel => 'Cancel';

  @override
  String get healthNutritionSave => 'Save';

  @override
  String get healthNutritionUnnamed => 'Unnamed';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'No medications or supplements yet. Add your first to get started.';

  @override
  String get healthMedsAddItem => 'Add medication / supplement';

  @override
  String get healthMedsNewItem => 'New item';

  @override
  String get healthMedsEditItem => 'Edit item';

  @override
  String get healthMedsName => 'Name';

  @override
  String get healthMedsTypeMedication => 'Medication';

  @override
  String get healthMedsTypeSupplement => 'Supplement';

  @override
  String get healthMedsDose => 'Dose';

  @override
  String get healthMedsFrequencyDaily => 'Daily';

  @override
  String get healthMedsFrequencyWeekly => 'Weekly';

  @override
  String get healthMedsNotes => 'Notes';

  @override
  String get healthMedsActive => 'Active';

  @override
  String get healthMedsCancel => 'Cancel';

  @override
  String get healthMedsSave => 'Save';

  @override
  String get healthMedsUnnamed => 'Unnamed';

  @override
  String get healthRoutineEmpty =>
      'No routines yet. Add your first to get started.';

  @override
  String get healthRoutineAddRoutine => 'Add routine';

  @override
  String get healthRoutineNewRoutine => 'New routine';

  @override
  String get healthRoutineEditRoutine => 'Edit routine';

  @override
  String get healthRoutineName => 'Routine name';

  @override
  String get healthRoutineTypeDaily => 'Daily';

  @override
  String get healthRoutineTypeWeekly => 'Weekly';

  @override
  String get healthRoutineCategoryHealth => 'Health';

  @override
  String get healthRoutineCategoryMindset => 'Mindset';

  @override
  String get healthRoutineCategoryMobility => 'Mobility';

  @override
  String get healthRoutineCategoryRecovery => 'Recovery';

  @override
  String get healthRoutineNotes => 'Notes';

  @override
  String get healthRoutineReminder => 'Reminder';

  @override
  String get healthRoutineActive => 'Active';

  @override
  String get healthRoutineCancel => 'Cancel';

  @override
  String get healthRoutineSave => 'Save';

  @override
  String get healthRoutineUnnamed => 'Unnamed';

  @override
  String get healthRecoveryScreenTitle => 'Recovery Center';

  @override
  String get healthRecoveryLogTooltip => 'Log sleep data';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Sleep scoring based on AASM recommendations. HRV and Resting HR use personal baseline trends, not universal thresholds.';

  @override
  String get healthRecoveryEmpty =>
      'No recovery data yet. Log sleep, HRV, or heart-rate data to see your recovery insights.';

  @override
  String get healthRecoveryEmptyCta => 'Log sleep data';

  @override
  String get healthRecoverySleepError => 'Error loading sleep data';

  @override
  String get healthRecoverySleepDurationTitle => 'Sleep Duration';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7-day avg: ${hours}h';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Meets AASM';

  @override
  String get healthRecoveryBelowAasm => 'Below AASM (7h+)';

  @override
  String get healthRecoverySleepDebtTitle => 'Sleep Debt (7-day)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours hours below AASM target';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV (RMSSD) Baseline';

  @override
  String get healthRecoveryHrvNote =>
      'Personal 21-day baseline. No universal thresholds applied.';

  @override
  String get healthRecoveryRhrTitle => 'Resting Heart Rate Baseline';

  @override
  String get healthRecoveryRhrNote =>
      'Elevated RHR above personal baseline may indicate incomplete recovery.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Current: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Baseline: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Readiness Score';

  @override
  String get healthStressScreenTitle => 'Stress & Mind';

  @override
  String get healthStressLogTooltip => 'Log stress data';

  @override
  String get healthStressPss10Title => 'PSS-10 Stress Assessment';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Latest Score: $score/40';
  }

  @override
  String get healthStressPss10InterpretLow => 'Low perceived stress';

  @override
  String get healthStressPss10InterpretModerate => 'Moderate perceived stress';

  @override
  String get healthStressPss10InterpretHigh => 'High perceived stress';

  @override
  String healthStressPss10Completed(String date) {
    return 'Completed: $date';
  }

  @override
  String get healthStressPss10NotTaken =>
      'No PSS-10 assessment completed yet. Complete it for accurate stress scoring.';

  @override
  String get healthStressPss10Retake => 'Retake PSS-10';

  @override
  String get healthStressPss10Take => 'Take PSS-10';

  @override
  String get healthStressPss10Citation =>
      'PSS-10: Validated 10-item perceived stress scale (Cohen et al., 1983)';

  @override
  String get healthStressDailyLogTitle => 'Daily Stress Log';

  @override
  String healthStressDailySummary(int count, String average) {
    return 'This week: $count entries, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Quick daily input (0-10). Used when PSS-10 is unavailable.';

  @override
  String get healthStressLogToday => 'Log Today\'s Stress';

  @override
  String get healthStressBreathworkTitle => 'Breathwork & Meditation';

  @override
  String healthStressBreathworkSessions(int count) {
    return '$count sessions this week';
  }

  @override
  String get healthStressBreathworkNote =>
      'Behavioral modifier: adds up to +5 to stress score (cap)';

  @override
  String get healthStressMoodTitle => 'Mood & Cognitive';

  @override
  String get healthStressMoodEmpty =>
      'No mood entries this period. Log your mood from the Today screen.';

  @override
  String get healthStressMoodSummaryTitle => 'Mood Summary';

  @override
  String healthStressMoodCount(int count) {
    return '$count mood entries this period';
  }

  @override
  String get healthStressCorrelationTitle => 'Correlation Insights';

  @override
  String get healthStressCorrelationEmpty =>
      'Stress vs Sleep vs HRV correlations will appear here when sufficient data is available.';

  @override
  String get healthStressCorrelationNote =>
      'Correlation does not imply causation. These are observational patterns only.';

  @override
  String get healthPss10ResultTitle => 'Your PSS-10 Score';

  @override
  String get healthPss10InterpretLow => 'Low perceived stress';

  @override
  String get healthPss10InterpretModerate => 'Moderate perceived stress';

  @override
  String get healthPss10InterpretHigh => 'High perceived stress';

  @override
  String get healthPss10ResultDisclaimer =>
      'This score reflects your perceived stress over the past month. It is not a clinical diagnosis. If you are experiencing significant stress, consider speaking with a healthcare professional.';

  @override
  String get healthPss10Done => 'Done';

  @override
  String get healthPss10Reference =>
      'Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10Heading => 'Perceived Stress Scale (PSS-10)';

  @override
  String get healthPss10Instructions =>
      'For each question, select how often you have felt or thought a certain way during the last month.';

  @override
  String get healthPss10ReverseScored => '(reverse scored)';

  @override
  String get healthPss10Submit => 'Submit';

  @override
  String healthPss10AnsweredCount(int count) {
    return '$count/10 Answered';
  }

  @override
  String get healthPss10OptionNever => 'Never';

  @override
  String get healthPss10OptionAlmostNever => 'Almost Never';

  @override
  String get healthPss10OptionSometimes => 'Sometimes';

  @override
  String get healthPss10OptionFairlyOften => 'Fairly Often';

  @override
  String get healthPss10OptionVeryOften => 'Very Often';

  @override
  String get healthPss10Question1 =>
      'In the last month, how often have you been upset because of something that happened unexpectedly?';

  @override
  String get healthPss10Question2 =>
      'In the last month, how often have you felt that you were unable to control the important things in your life?';

  @override
  String get healthPss10Question3 =>
      'In the last month, how often have you felt nervous and stressed?';

  @override
  String get healthPss10Question4 =>
      'In the last month, how often have you felt confident about your ability to handle your personal problems?';

  @override
  String get healthPss10Question5 =>
      'In the last month, how often have you felt that things were going your way?';

  @override
  String get healthPss10Question6 =>
      'In the last month, how often have you found that you could not cope with all the things that you had to do?';

  @override
  String get healthPss10Question7 =>
      'In the last month, how often have you been able to control irritations in your life?';

  @override
  String get healthPss10Question8 =>
      'In the last month, how often have you felt that you were on top of things?';

  @override
  String get healthPss10Question9 =>
      'In the last month, how often have you been angered because of things that were outside of your control?';

  @override
  String get healthPss10Question10 =>
      'In the last month, how often have you felt difficulties were piling up so high that you could not overcome them?';

  @override
  String get healthTimelineMilestonesHeading => 'Health Milestones';

  @override
  String get healthTimelineEmpty =>
      'No milestones yet. Continue tracking to build your health timeline.';

  @override
  String get healthTimelineLoadError => 'Error loading timeline';

  @override
  String get healthTimelinePreventiveTitle => 'Preventive Screenings';

  @override
  String get healthTimelineDueOverdue => 'Due / Overdue';

  @override
  String get healthTimelineUpcoming => 'Upcoming';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'General health awareness reminders. Consult your healthcare provider for personalized recommendations.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Correlation Matrix';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'Analysis needs at least a few weeks of data';

  @override
  String get healthAnalyticsPerformanceTitle => 'Performance Analysis';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'No performance issues detected';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Deficiency Detection';

  @override
  String get healthAnalyticsNoDeficiencies => 'No deficiencies detected';

  @override
  String get healthAnalyticsInjuryTitle => 'Injury Prediction';

  @override
  String get healthAnalyticsLoadError => 'Couldn\'t load data';

  @override
  String get healthFitnessLoadError => 'Couldn\'t load data';

  @override
  String get educationAnalyticsEmpty =>
      'No study activity yet. Your analytics appear here once you add subjects and log sessions.';

  @override
  String get educationAnalyticsNoSubjects => 'No logged study in this range.';

  @override
  String get educationAnalyticsError => 'Couldn\'t load analytics.';

  @override
  String get educationAnalyticsUnitHours => 'h';

  @override
  String get educationAnalyticsUnitDays => 'days';

  @override
  String get trackersTitle => 'Trackers';

  @override
  String get trackersAddTooltip => 'Add tracker';

  @override
  String get trackersSegmentActive => 'Active';

  @override
  String get trackersSegmentArchived => 'Archived';

  @override
  String get trackersEmptyActive => 'No trackers yet.';

  @override
  String get trackersEmptyArchived => 'No archived trackers.';

  @override
  String get trackersMenuEdit => 'Edit';

  @override
  String get trackersMenuPin => 'Pin';

  @override
  String get trackersMenuUnpin => 'Unpin';

  @override
  String get trackersMenuMoveUp => 'Move pinned up';

  @override
  String get trackersMenuMoveDown => 'Move pinned down';

  @override
  String get trackersMenuArchive => 'Archive';

  @override
  String get trackersMenuUnarchive => 'Unarchive';

  @override
  String get trackersMaxPinned => 'Max 6 pinned';

  @override
  String get trackersInvalidTarget => 'Invalid target value';

  @override
  String get trackersSheetNewTitle => 'New Tracker';

  @override
  String get trackersSheetEditTitle => 'Edit Tracker';

  @override
  String get trackersFieldTitle => 'Title';

  @override
  String get trackersFieldValueType => 'Value type';

  @override
  String get trackersFieldUnit => 'Unit (optional)';

  @override
  String get trackersFieldEnableTarget => 'Enable target';

  @override
  String get trackersFieldTargetValue => 'Target value';

  @override
  String get trackersFieldTargetDirection => 'Target direction';

  @override
  String get trackersFieldAggregation => 'Aggregation';

  @override
  String get trackersFieldScaleMin => 'Scale min';

  @override
  String get trackersFieldScaleMax => 'Scale max';

  @override
  String get trackersFieldIcon => 'Icon';

  @override
  String get trackersFieldColor => 'Color';

  @override
  String get trackersDirectionAtLeast => 'At least';

  @override
  String get trackersDirectionAtMost => 'At most';

  @override
  String get trackersDirectionExact => 'Exact';

  @override
  String get trackersAggregationSum => 'Sum';

  @override
  String get trackersAggregationAverage => 'Average';

  @override
  String get trackersAggregationLast => 'Last';

  @override
  String get trackersButtonCancel => 'Cancel';

  @override
  String get trackersButtonSave => 'Save';

  @override
  String get trackersTypeBoolean => 'Boolean';

  @override
  String get trackersTypeText => 'Text';

  @override
  String get trackersTypeScale => 'Scale';

  @override
  String get trackersTypeNumeric => 'Numeric';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numeric ($unit)';
  }

  @override
  String get trackersIconFitness => 'Fitness';

  @override
  String get trackersIconFood => 'Food';

  @override
  String get trackersIconMoney => 'Money';

  @override
  String get trackersIconRead => 'Read';

  @override
  String get trackersIconMood => 'Mood';

  @override
  String get trackersIconWater => 'Water';

  @override
  String get trackersIconSleep => 'Sleep';

  @override
  String get trackersIconCheck => 'Check';

  @override
  String get trackersColorDefault => 'Default';

  @override
  String get trackersColorBlue => 'Blue';

  @override
  String get trackersColorGreen => 'Green';

  @override
  String get trackersColorOrange => 'Orange';

  @override
  String get trackersColorPurple => 'Purple';

  @override
  String get trackersColorPink => 'Pink';

  @override
  String get trackerDetailTitle => 'Tracker';

  @override
  String get trackerDetailNotFound => 'Tracker not found';

  @override
  String get trackerDetailAddEntryTooltip => 'Add entry';

  @override
  String get trackerDetailEmptyEntries => 'No entries yet.';

  @override
  String get trackerDetailMenuEdit => 'Edit';

  @override
  String get trackerDetailMenuDelete => 'Delete';

  @override
  String get trackerDetailDeleteDialogTitle => 'Delete entry?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'This will remove the entry from your tracker.';

  @override
  String get trackerDetailButtonCancel => 'Cancel';

  @override
  String get trackerDetailButtonDelete => 'Delete';

  @override
  String get trackerDetailButtonSave => 'Save';

  @override
  String get trackerDetailEntrySheetNewTitle => 'New Entry';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Edit Entry';

  @override
  String get trackerDetailPickDate => 'Pick date';

  @override
  String get trackerDetailPickTime => 'Pick time';

  @override
  String get trackerDetailEntryDone => 'Done';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Value ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Text';

  @override
  String get trackerDetailEntryFieldValue => 'Value';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Value ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Note (optional)';

  @override
  String get trackerDetailValueDone => 'Done';

  @override
  String get trackerDetailValueNotDone => 'Not done';

  @override
  String get trackerDetailValueText => 'Text';

  @override
  String get trackerDetailTypeBoolean => 'Boolean';

  @override
  String get trackerDetailTypeText => 'Text';

  @override
  String get trackerDetailTypeScale => 'Scale';

  @override
  String get trackerDetailTypeNumeric => 'Numeric';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numeric ($unit)';
  }

  @override
  String get archiveTitle => 'Archive Center';

  @override
  String get archiveActionCancel => 'Cancel';

  @override
  String get archiveActionSelect => 'Select';

  @override
  String get archiveSearchLabel => 'Search archived categories';

  @override
  String get archiveEmptyTitle => 'No archived categories';

  @override
  String get archiveEmptyMessage => 'Archived categories will show up here.';

  @override
  String archiveArchivedOn(String date) {
    return 'Archived $date';
  }

  @override
  String get archiveMenuUnarchive => 'Unarchive';

  @override
  String get archiveMenuDeletePermanently => 'Delete Permanently';

  @override
  String archiveSelectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get archiveBulkDelete => 'Delete';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Unarchive ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return 'Unarchive \"$title\"?';
  }

  @override
  String get archiveUnarchiveManyTitle => 'Unarchive selected categories?';

  @override
  String get archiveDialogCancel => 'Cancel';

  @override
  String get archiveDialogUnarchive => 'Unarchive';

  @override
  String get archiveDialogDeletePermanently => 'Delete Permanently';

  @override
  String archiveDeleteOneTitle(String title) {
    return 'Delete \"$title\" permanently?';
  }

  @override
  String get archiveDeleteOneBody =>
      'This action cannot be undone. All entries for this tracker will be permanently deleted.';

  @override
  String archiveDeleteManyTitle(int count) {
    return 'Delete $count categories permanently?';
  }

  @override
  String get archiveDeleteManyBody =>
      'This action cannot be undone. All entries for these trackers will be permanently deleted.';

  @override
  String get archiveSnackRestored => 'Restored';

  @override
  String get archiveSnackDeleted => 'Deleted permanently';

  @override
  String archiveSnackDeletedMany(int count) {
    return '$count categories deleted permanently';
  }

  @override
  String get archiveDateToday => 'today';

  @override
  String get archiveDateYesterday => 'yesterday';

  @override
  String archiveDateDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'on $month/$day/$year';
  }

  @override
  String get exportTitle => 'Export';

  @override
  String get exportSectionFormat => 'Format';

  @override
  String get exportSectionCategory => 'Category';

  @override
  String get exportSectionDateRange => 'Date range';

  @override
  String get exportSectionPreview => 'Preview';

  @override
  String get exportAllCategories => 'All categories';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (archived)';
  }

  @override
  String get exportFieldCategory => 'Category';

  @override
  String get exportIncludeArchived => 'Include archived categories';

  @override
  String get exportRangeCustom => 'Custom';

  @override
  String exportPreviewWillExport(int count) {
    return 'Will export: $count entries';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Skipped invalid: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Range: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Category: $label';
  }

  @override
  String get exportButtonExport => 'Export to file';

  @override
  String get exportButtonExporting => 'Exporting...';

  @override
  String get exportLastPathTitle => 'Last export path';

  @override
  String get exportCopyPath => 'Copy path';

  @override
  String get exportSnackPathCopied => 'Path copied';

  @override
  String get exportErrorTitle => 'Export failed';

  @override
  String get exportSnackFailed => 'Export failed';

  @override
  String get exportSnackDone => 'Exported';

  @override
  String get searchTitle => 'Search';

  @override
  String searchTabEntries(int count) {
    return 'Entries ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Categories ($count)';
  }

  @override
  String get searchLoadingTitle => 'Loading';

  @override
  String get searchLoadingMessage => 'Preparing search…';

  @override
  String get searchTypeToSearchTitle => 'Type to search';

  @override
  String get searchEntriesHint => 'Search entries by note, value, or category.';

  @override
  String get searchCategoriesHint => 'Search categories by title.';

  @override
  String get searchNoResultsTitle => 'No results';

  @override
  String get searchNoResultsMessage => 'Try another search.';

  @override
  String searchShowingLatest(int count) {
    return 'Showing latest $count (refine to see more)';
  }

  @override
  String get searchFieldLabel => 'Search';

  @override
  String get searchFilterAll => 'All';

  @override
  String get searchFilterCustom => 'Custom';

  @override
  String get searchIncludeArchived => 'Include archived';

  @override
  String get searchFieldCategory => 'Category';

  @override
  String get searchAllCategories => 'All categories';

  @override
  String get searchCategoryArchived => 'Archived';

  @override
  String get searchCategoryActive => 'Active';

  @override
  String get searchErrorTitle => 'Failed to load search';

  @override
  String get healthLogsTitle => 'Health Logs';

  @override
  String get healthLogsLoadingTitle => 'Loading logs';

  @override
  String get healthLogsLoadingMessage => 'Fetching recent health logs...';

  @override
  String get healthLogsErrorTitle => 'Failed to load logs';

  @override
  String get healthLogsRetry => 'Retry';

  @override
  String get healthLogsFilterAll => 'All';

  @override
  String get healthLogsFilterError => 'Error';

  @override
  String get healthLogsFilterWarn => 'Warn';

  @override
  String get healthLogsFilterInfo => 'Info';

  @override
  String get healthLogsCopy => 'Copy';

  @override
  String get healthLogsExport => 'Export';

  @override
  String get healthLogsClear => 'Clear';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Showing latest $count';
  }

  @override
  String get healthLogsEmptyTitle => 'No logs yet';

  @override
  String get healthLogsEmptyMessage => 'Health logs will appear here.';

  @override
  String get healthLogsEmptyFilterTitle => 'No logs for this filter';

  @override
  String get healthLogsEmptyFilterMessage => 'Try another filter.';

  @override
  String get healthLogsSnackCopied => 'Copied';

  @override
  String get healthLogsExportUnsupported => 'Export not supported yet';

  @override
  String healthLogsExportedTo(String path) {
    return 'Exported to $path';
  }

  @override
  String get healthLogsExportFailed => 'Export failed';

  @override
  String get healthLogsClearDialogTitle => 'Clear all health logs?';

  @override
  String get healthLogsClearDialogBody =>
      'This will permanently remove all logs.';

  @override
  String get healthLogsDialogCancel => 'Cancel';

  @override
  String get healthLogsDialogClear => 'Clear';

  @override
  String get healthLogsSnackCleared => 'Logs cleared';

  @override
  String get calendarTitle => 'Archive';

  @override
  String get calendarEmptyDay => 'No entries for this day.';

  @override
  String get calendarUnknownLabel => 'Unknown';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Monthly • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Prev';

  @override
  String get monthlyNextTooltip => 'Next';

  @override
  String monthlyBestStreak(int count) {
    return 'Best streak: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Mon';

  @override
  String get monthlyWeekdayTue => 'Tue';

  @override
  String get monthlyWeekdayWed => 'Wed';

  @override
  String get monthlyWeekdayThu => 'Thu';

  @override
  String get monthlyWeekdayFri => 'Fri';

  @override
  String get monthlyWeekdaySat => 'Sat';

  @override
  String get monthlyWeekdaySun => 'Sun';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Done: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    return '$count markers';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String templatesMetaHours(int hours) {
    return '$hours hours';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    return '$weeks weeks';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    return '$days days / week';
  }

  @override
  String get templatesMetaFastCycle => 'Fast cycle';

  @override
  String get templatesMetaSustainable => 'Sustainable';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g carbs';

  @override
  String get templatesMetaMinuteRange => '45-60 min';

  @override
  String get templatesMetaDaily => 'Daily';

  @override
  String get templatesDomainBloodwork => 'Blood';

  @override
  String get templatesDomainBreathing => 'Breathing';

  @override
  String get templatesDomainRoutine => 'Routine';

  @override
  String get templatesDomainDiet => 'Diet';

  @override
  String get templatesDomainWorkout => 'Workout';

  @override
  String get templatesDomainSleep => 'Sleep';

  @override
  String get templatesBreathingBoxTitle => 'Box breathing';

  @override
  String get templatesBreathingBoxTagline => 'Balance and focus';

  @override
  String get templatesBreathing478Title => '4-7-8 technique';

  @override
  String get templatesBreathing478Tagline => 'Calm before sleep';

  @override
  String get templatesBreathingCoherentTitle => 'Coherent breathing';

  @override
  String get templatesBreathingCoherentTagline => 'Heart rate variability';

  @override
  String get templatesBreathingTriangleTitle => 'Triangle breathing';

  @override
  String get templatesBreathingTriangleTagline => 'A simple start';

  @override
  String get templatesBreathingExtendedTitle => 'Extended exhale';

  @override
  String get templatesBreathingExtendedTagline => 'Parasympathetic activation';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energy and resilience';

  @override
  String get templatesRoutineMorningTitle => 'Morning routine';

  @override
  String get templatesRoutineMorningTagline => 'Start to an ideal day';

  @override
  String get templatesRoutineEveningTitle => 'Evening routine';

  @override
  String get templatesRoutineEveningTagline => 'Rest and prepare';

  @override
  String get templatesRoutineDeepWorkTitle => 'Deep work block';

  @override
  String get templatesRoutineDeepWorkTagline => '90 min focus session';

  @override
  String get templatesDietMediterraneanTitle => 'Mediterranean diet';

  @override
  String get templatesDietMediterraneanTagline => 'Balanced long term';

  @override
  String get templatesDietLowCarbTitle => 'Low carb';

  @override
  String get templatesDietLowCarbTagline => 'Blood sugar control';

  @override
  String get templatesDietFasting168Title => 'Intermittent fasting 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Metabolic flexibility';

  @override
  String get templatesWorkoutPplTitle => 'Push / Pull / Legs';

  @override
  String get templatesWorkoutPplTagline => 'Classic hypertrophy';

  @override
  String get templatesWorkoutFullBodyTitle => 'Full body';

  @override
  String get templatesWorkoutFullBodyTagline => 'Beginner level';

  @override
  String get templatesWorkoutZone2Title => 'Zone 2 cardio';

  @override
  String get templatesWorkoutZone2Tagline => 'Mitochondrial capacity';

  @override
  String get templatesSleepHygieneTitle => 'Sleep hygiene protocol';

  @override
  String get templatesSleepHygieneTagline => 'Circadian reset';

  @override
  String get templatesSleepBlueLightTitle => 'Blue light diet';

  @override
  String get templatesSleepBlueLightTagline => 'Melatonin protection';

  @override
  String get todayMoodTrendEmpty =>
      'No mood entries yet. Start by logging today.';

  @override
  String get todayMoodSaveError => 'Couldn\'t save. Please try again.';

  @override
  String get todayMoodEmotionHappy => 'Happy';

  @override
  String get todayMoodEmotionPeaceful => 'Peaceful';

  @override
  String get todayMoodEmotionMotivated => 'Motivated';

  @override
  String get todayMoodEmotionWorried => 'Worried';

  @override
  String get todayMoodEmotionStressed => 'Stressed';

  @override
  String get todayMoodEmotionTired => 'Tired';

  @override
  String get todayMoodEmotionSad => 'Sad';

  @override
  String get todayMoodEmotionAngry => 'Angry';

  @override
  String get todayMoodEmotionFocused => 'Focused';

  @override
  String get todayMoodEmotionJoyful => 'Joyful';

  @override
  String get todayMoodEmotionGrateful => 'Grateful';

  @override
  String get todayMoodEmotionAnxious => 'Anxious';

  @override
  String get todayMoodTriggerWork => 'Work';

  @override
  String get todayMoodTriggerFamily => 'Family';

  @override
  String get todayMoodTriggerHealth => 'Health';

  @override
  String get todayMoodTriggerMoney => 'Money';

  @override
  String get todayMoodTriggerRelationship => 'Relationship';

  @override
  String get todayMoodTriggerSleep => 'Sleep';

  @override
  String get todayMoodTriggerOther => 'Other';

  @override
  String get lifeMeditationOutlineNote =>
      'This is a program outline — work through the steps above at your own pace.';

  @override
  String get financePortfolioEmptyTitle => 'You haven\'t added any assets yet.';

  @override
  String get financePortfolioEmptyBody =>
      'Enter the current value of the assets you own; your net worth and allocation appear here.';

  @override
  String get financePortfolioAddAssetButton => 'Add asset';

  @override
  String get financePortfolioFormAddTitle => 'Add asset';

  @override
  String get financePortfolioFormEditTitle => 'Edit asset';

  @override
  String get financePortfolioFieldName => 'Asset name';

  @override
  String get financePortfolioFieldType => 'Type (e.g. cash, gold, fund)';

  @override
  String get financePortfolioFieldValue => 'Current value';

  @override
  String get financeFormSaveButton => 'Save';

  @override
  String get financeFormDeleteButton => 'Delete';

  @override
  String get financeAssetTypeOther => 'other';

  @override
  String get financeBudgetEmptyTitle => 'You haven\'t added any budgets yet.';

  @override
  String get financeBudgetEmptyBody =>
      'Set a monthly limit per category; your spending is calculated automatically from real transactions.';

  @override
  String get financeBudgetAddButton => 'Add budget';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total budget';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% used';
  }

  @override
  String get financeBudgetFormAddTitle => 'Add budget';

  @override
  String get financeBudgetFormEditTitle => 'Edit budget';

  @override
  String get financeBudgetFieldCategory => 'Category';

  @override
  String get financeBudgetFieldLimit => 'Monthly limit';

  @override
  String get financeGoalsEmptyTitle => 'You haven\'t added any goals yet.';

  @override
  String get financeGoalsEmptyBody =>
      'Set a savings goal; we\'ll track your progress and estimated finish.';

  @override
  String get financeGoalsAddButton => 'Add goal';

  @override
  String financeGoalsActiveAverage(int count) {
    return '$count active goals · average';
  }

  @override
  String get financeGoalsEtaCompleted => 'completed';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    return '~$months months · $amount/month';
  }

  @override
  String get financeGoalsEtaNoContribution => 'no monthly contribution set';

  @override
  String get financeGoalsFormAddTitle => 'Add goal';

  @override
  String get financeGoalsFormEditTitle => 'Edit goal';

  @override
  String get financeGoalsFieldName => 'Goal name';

  @override
  String get financeGoalsFieldTarget => 'Target amount';

  @override
  String get financeGoalsFieldCurrent => 'Current amount';

  @override
  String get financeGoalsFieldMonthly => 'Monthly contribution';

  @override
  String get financeSubsEmptyTitle =>
      'You haven\'t added any subscriptions yet.';

  @override
  String get financeSubsEmptyBody =>
      'Add your active subscriptions; see your total monthly cost in one place.';

  @override
  String get financeSubsAddSubscriptionButton => 'Add subscription';

  @override
  String financeSubsActiveCount(int count) {
    return '$count active subscriptions';
  }

  @override
  String get financeSubsPerMonth => '/ mo';

  @override
  String get financeSubsPerYear => '/ yr';

  @override
  String get financeSubsFormAddTitle => 'Add subscription';

  @override
  String get financeSubsFormEditTitle => 'Edit subscription';

  @override
  String get financeSubsFieldName => 'Name';

  @override
  String get financeSubsFieldAmount => 'Amount';

  @override
  String get financeSubsFieldCategory => 'Category (e.g. entertainment)';

  @override
  String get financeSubsPeriodMonthly => 'Monthly';

  @override
  String get financeSubsPeriodYearly => 'Yearly';

  @override
  String get diagnosticsTopBarLabel => 'Settings · Diagnostics';

  @override
  String get diagnosticsTitle => 'Diagnostics';

  @override
  String get diagnosticsIntro =>
      'This file contains technical info and recent logs; it\'s used for troubleshooting.';

  @override
  String get diagnosticsGenerating => 'Generating...';

  @override
  String get diagnosticsGenerateExport => 'Generate & Export';

  @override
  String get diagnosticsExportFailed => 'Export failed';

  @override
  String get diagnosticsExportSuccess => 'Diagnostics exported';

  @override
  String get diagnosticsLastGenerated => 'Last generated';

  @override
  String get diagnosticsCopyPath => 'Copy path';

  @override
  String get diagnosticsPathCopied => 'Path copied';

  @override
  String get settingsHouseholdBackToSettings => 'Settings';

  @override
  String get settingsHouseholdCodeCopiedSnack => 'Code copied to clipboard';

  @override
  String get aiJournalTitle => 'Quick Entry';

  @override
  String get aiJournalInstruction =>
      'Tell me what you did today and I\'ll log it for you.';

  @override
  String get aiJournalHint =>
      'e.g. \"Worked out for 45min, ate chicken salad ~500cal, drank 2L water, studied math for 30min\"';

  @override
  String get aiJournalSubmitButton => 'Analyze & Log';

  @override
  String get aiJournalStatusAnalyzing => 'Analyzing…';

  @override
  String get aiJournalStatusApplying => 'Applying…';

  @override
  String get aiJournalStatusCancelled => 'Cancelled.';

  @override
  String get aiJournalNothingApplied =>
      'Nothing could be saved — your text is still here. Try again or log it manually.';

  @override
  String aiJournalStatusApplied(int count) {
    return 'Applied $count actions';
  }

  @override
  String get aiJournalCloudDisabled =>
      'On-device AI isn\'t set up yet — download the model in Brain Setup and this works fully offline. Nothing is ever sent anywhere.';

  @override
  String aiJournalStatusError(String error) {
    return 'Error: $error';
  }

  @override
  String routinesBuilderSaveFailedSnack(String error) {
    return 'Couldn\'t save: $error';
  }

  @override
  String get healthNoTrainingYet =>
      'No training logged yet. Use the add button to log your first session.';

  @override
  String get healthNoBodyDataYet => 'No body composition data yet.';

  @override
  String get healthNoNutritionYet =>
      'No nutrition logged yet. Use the add button to log your first meal.';

  @override
  String get healthNoMealsLogged => 'No meals logged for today.';

  @override
  String get healthBiologyTopBarLabel => 'Health · Biology';

  @override
  String get healthNoVitalsYet =>
      'No vital measurements yet. Use the add button to log your first reading.';

  @override
  String get healthNoBloodPanelYet => 'No blood panel recorded yet.';

  @override
  String get healthNoNutrientPanelYet => 'No nutrient panel recorded yet.';

  @override
  String get healthSupplementStackTitle => 'Today\'s supplements';

  @override
  String get archivedCatsTitle => 'Archived Categories';

  @override
  String get archivedCatsEmptyTitle => 'No archived titles';

  @override
  String get archivedCatsEmptyMessage => 'Archive a category to see it here.';

  @override
  String get archivedCatsErrorTitle => 'Failed to load archived categories';

  @override
  String get archivedCatsErrorMessage => 'Please try again.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Unit: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Unarchive';

  @override
  String get archivedCatsUnarchivedSnack => 'Category unarchived';

  @override
  String get archivedCatsActionFailedSnack => 'Action failed';

  @override
  String get archivedCatsTypeBoolean => 'Boolean';

  @override
  String get archivedCatsTypeText => 'Text';

  @override
  String get archivedCatsTypeScale => 'Scale';

  @override
  String get archivedCatsTypeNumeric => 'Numeric';

  @override
  String get sysRecoverySecurityWarning => 'SECURITY WARNING';

  @override
  String get sysRecoveryDbFailed => 'The database could not be opened.';

  @override
  String get sysRecoveryRetry => 'Try again';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Reset local data (destructive)';

  @override
  String get sysRecoveryResetTitle => 'Reset All Local Data?';

  @override
  String get sysRecoveryResetWarning =>
      'This will PERMANENTLY delete all your local health, finance, and personal data.';

  @override
  String get sysRecoveryResetIrreversible => 'This action cannot be undone.';

  @override
  String get sysRecoveryCancel => 'Cancel';

  @override
  String get sysRecoveryResetEverything => 'RESET EVERYTHING';

  @override
  String get sysRecoveryConfirmTitle => 'Confirm Reset';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Please type \"$token\" to confirm:';
  }

  @override
  String get sysRecoveryConfirm => 'Confirm';

  @override
  String sysRecoveryResetFailed(String error) {
    return 'Failed to reset: $error';
  }

  @override
  String get safeRecoveryCriticalError => 'CRITICAL ERROR';

  @override
  String get safeRecoveryHeadline => 'Something went wrong.';

  @override
  String get safeRecoveryQuote =>
      '\"LifeOS cannot continue safely. Try restarting the app.\"';

  @override
  String get safeRecoveryRestart => 'Restart the app';

  @override
  String get safeRecoveryResetLocal => 'Reset local data';

  @override
  String get safeRecoveryResetDialogTitle => 'Reset data?';

  @override
  String get safeRecoveryResetDialogBody =>
      'All local data will be deleted. This action cannot be undone.';

  @override
  String get safeRecoveryResetDialogCancel => 'Cancel';

  @override
  String get safeRecoveryResetDialogConfirm => 'Reset';

  @override
  String get backFabLabel => 'Back';

  @override
  String get dosedTagAdd => 'Add';

  @override
  String get aiConfirmReviewTitle => 'Review AI Results';

  @override
  String get aiConfirmActionsTitle => 'Confirm Actions';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Confidence: $percent%';
  }

  @override
  String get aiConfirmCancel => 'Cancel';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply $count actions',
      one: 'Apply $count action',
      zero: 'Apply action',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'No active goals yet. Create your first goal above.';

  @override
  String get educationPomodoroFocusTip =>
      'Protect your focus window — take on your hardest task this session and save distractions for later.';

  @override
  String get educationPomodoroFocusLabel => 'Focus session';

  @override
  String get educationPomodoroBreakLabel => 'Break';

  @override
  String get educationPomodoroSessionsEmpty =>
      'No completed sessions yet today. Your first finished focus session will appear here.';

  @override
  String get educationPomodoroCourseLabel => 'SUBJECT';

  @override
  String get educationPomodoroCoursePick => 'Pick a subject';

  @override
  String get educationPomodoroNoCourses =>
      'Add a subject first so your focus time is saved and shows up in your analytics.';

  @override
  String get educationPomodoroAddCourse => 'Add subject';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    return '$count finished focus block(s) were NOT saved because no subject was selected.';
  }

  @override
  String get educationPomodoroSavedToday => 'Saved today';

  @override
  String get educationPomodoroStatusDone => 'done';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get stressLevelOptimal => 'Optimal – Ready';

  @override
  String get stressLevelLow => 'Low Stress';

  @override
  String get stressLevelModerate => 'Moderate Load';

  @override
  String get stressLevelHigh => 'High Strain';

  @override
  String get stressLevelOverreached => 'Overreached';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'Resting HR';

  @override
  String get stressFactorSleepDebt => 'Sleep Debt';

  @override
  String get stressFactorTrainingLoad => 'Training Load';

  @override
  String get stressFactorNasaTlx => 'Subjective (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Ready';

  @override
  String get recoveryLevelModerate => 'Moderate';

  @override
  String get recoveryLevelFatigued => 'Fatigued';

  @override
  String get recoveryLevelRest => 'Rest';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV below baseline, consider a light day';

  @override
  String get recoveryRecHrvSuppressed =>
      'HRV significantly suppressed, prioritize rest';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'Resting HR elevated by $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Only ${hours}h sleep last night';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Accumulated sleep debt of ${hours}h';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'High training load recently, monitor recovery';

  @override
  String get recoveryRecGood => 'Recovery looks good, ready to train';

  @override
  String get financeTodayNoTransactions => 'No transactions today.';

  @override
  String get categoriesHeading => 'Categories';

  @override
  String get brainMoodSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get brainMoodScaleVeryBad => 'very bad';

  @override
  String get brainMoodScaleBad => 'bad';

  @override
  String get brainMoodScaleOkay => 'okay';

  @override
  String get brainMoodScaleGood => 'good';

  @override
  String get brainMoodScaleVeryGood => 'very good';

  @override
  String get brainEnergyScaleVeryLow => 'very low';

  @override
  String get brainEnergyScaleLow => 'low';

  @override
  String get brainEnergyScaleMedium => 'medium';

  @override
  String get brainEnergyScaleHigh => 'high';

  @override
  String get brainEnergyScaleVeryHigh => 'very high';

  @override
  String get brainCycleSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Start of the cycle. Give yourself space.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'Energy rises. A good time for new things.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Peak energy window.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'A slowing-down phase. Prioritize rest.';

  @override
  String get brainCyclePhaseMenstrual => 'Menstrual';

  @override
  String get brainCyclePhaseFollicular => 'Follicular';

  @override
  String get brainCyclePhaseOvulation => 'Ovulation';

  @override
  String get brainCyclePhaseLuteal => 'Luteal';

  @override
  String get onboardingRecoAddFailed => 'Couldn\'t add. Please try again.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    return '✓ $count routines + 1 program added';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    return '✓ $count routines added';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7-Day Sleep Reset';

  @override
  String get onboardingRecoProgramMorningReset21 => '21-Day Morning Reset';

  @override
  String get onboardingRecoProgramHabit66 => '66-Day New Habit';

  @override
  String get todayHydrationAddButton => 'Add';

  @override
  String get healthInsightSleepDebtTitle => 'Accumulated Sleep Debt';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Sleep debt of $hours hours detected over the past week. AASM recommends 7+ hours/night.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Aim for 30-60 minutes of extra sleep over the next few nights';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Maintain a consistent sleep schedule';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Limit screen time 1 hour before bed';

  @override
  String get healthInsightLoadSpikeTitle => 'Training Load Spike';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'Weekly training load increased by $percent% vs last week. Rapid load increases may increase injury risk.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Consider a lighter session or active recovery day';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Monitor for unusual fatigue or joint discomfort';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Gradually increase training load by 10-15% per week';

  @override
  String get healthInsightStressHighTitle => 'Elevated Stress Detected';

  @override
  String healthInsightStressHighReason(int score, String detail) {
    return 'Your stress score is $score/100. $detail';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Try a 5-minute breathing exercise';

  @override
  String get healthInsightStressHighStep2 =>
      'Take a short walk outdoors if possible';

  @override
  String get healthInsightStressHighStep3 =>
      'Consider logging what is causing stress for awareness';

  @override
  String get healthInsightNutritionTitle => 'Nutrition Off Target';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Your nutrition compliance score is $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Review your calorie and macro targets';

  @override
  String get healthInsightNutritionStep2 =>
      'Plan meals ahead for the next 2-3 days';

  @override
  String get healthInsightNutritionStep3 =>
      'Focus on protein intake first if tracking is difficult';

  @override
  String get healthInsightCardioTitle => 'Cardiometabolic Metrics';

  @override
  String healthInsightCardioReason(String detail) {
    return 'Some cardiometabolic indicators are outside the normal range. $detail';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Discuss these trends with your healthcare provider';

  @override
  String get healthInsightCardioStep2 => 'Continue regular monitoring';

  @override
  String get healthInsightCardioDisclaimer =>
      'This is not a medical diagnosis. Please consult a healthcare professional for clinical interpretation.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'System Strain High';

  @override
  String get healthInsightSystemStrainTitleElevated => 'System Strain Elevated';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Composite strain score: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Multiple stress signals detected.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Prioritize 8+ hours of sleep tonight';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Consider a rest or active recovery day';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Reduce caffeine and stimulant intake';

  @override
  String get healthInsightAutonomicTitle => 'Sympathetic Activity Elevated';

  @override
  String get healthInsightAutonomicStep1 =>
      'Practice deep breathing or box breathing (4-7-8 pattern)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Limit high-intensity training temporarily';

  @override
  String get healthInsightAutonomicStep3 =>
      'Focus on parasympathetic activation: nature walks, meditation';

  @override
  String get healthInsightCardioRiskTitle => 'Cardiometabolic Risk Elevated';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Risk score: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Multiple risk factors identified.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Discuss risk profile with your healthcare provider';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Focus on modifiable factors: exercise, diet, stress management';

  @override
  String get healthInsightCrpSpikeTitle => 'Inflammation Spike Detected';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Monitor for symptoms and log any illness';

  @override
  String get healthInsightCrpSpikeStep2 => 'Ensure adequate rest and recovery';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Consider follow-up CRP test in 2-4 weeks';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Screenings Due',
      one: '1 Screening Due',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You have $count preventive screenings that may be due for scheduling.',
      one: 'You have 1 preventive screening that may be due for scheduling.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Review your screening schedule in Health Timeline';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Schedule overdue checkups with your provider';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'General awareness reminders. Your provider determines actual screening schedule.';

  @override
  String healthInsightDimensionScoreReason(int score, String detail) {
    return 'Score: $score/100. $detail';
  }

  @override
  String get healthInsightFitnessLowTitle => 'Fitness Needs Attention';

  @override
  String get healthInsightFitnessModerateTitle => 'Fitness Can Improve';

  @override
  String get healthInsightStrengthLowTitle => 'Strength Needs Attention';

  @override
  String get healthInsightStrengthModerateTitle => 'Strength Can Improve';

  @override
  String get healthInsightSleepLowTitle => 'Sleep Needs Attention';

  @override
  String get healthInsightSleepModerateTitle => 'Sleep Can Improve';

  @override
  String get healthInsightNutritionLowTitle => 'Nutrition Needs Attention';

  @override
  String get healthInsightNutritionModerateTitle => 'Nutrition Can Improve';

  @override
  String get healthInsightStressLowTitle => 'Stress Needs Attention';

  @override
  String get healthInsightStressModerateTitle => 'Stress Can Improve';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Cardiometabolic Needs Attention';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Cardiometabolic Can Improve';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Aim for 150+ min moderate activity per week (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Start with 10-minute walking sessions and build up';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Target 2+ strength training days per week (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Focus on compound movements for major muscle groups';

  @override
  String get healthInsightSleepActionStep1 =>
      'Aim for 7+ hours per night (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Keep a consistent sleep schedule';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Log meals consistently for better tracking';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Focus on hitting protein targets first';

  @override
  String get healthInsightStressActionStep1 =>
      'Consider completing PSS-10 for accurate assessment';

  @override
  String get healthInsightStressActionStep2 =>
      'Try breathwork or meditation for 5 min daily';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Continue regular monitoring';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Consult healthcare provider for interpretation';

  @override
  String get screeningAnnualCheckupTitle => 'Annual Health Checkup';

  @override
  String get screeningAnnualCheckupRationale =>
      'Recommended annually for all adults.';

  @override
  String get screeningBloodPanelTitle => 'Annual Blood Panel';

  @override
  String get screeningBloodPanelRationale =>
      'Annual comprehensive blood work for baseline tracking.';

  @override
  String get screeningDentalTitle => 'Dental Checkup';

  @override
  String get screeningDentalRationale =>
      'Recommended every 6 months for oral health.';

  @override
  String get screeningEyeExamTitle => 'Eye Examination';

  @override
  String get screeningEyeExamRationale =>
      'Eye exams recommended every 1-2 years.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Annual eye exams recommended for adults 60+.';

  @override
  String get screeningBloodPressureTitle => 'Blood Pressure Check';

  @override
  String get screeningBloodPressureRationale =>
      'Regular BP monitoring recommended for all adults.';

  @override
  String get screeningLipidPanelTitle => 'Lipid Panel';

  @override
  String get screeningLipidPanelRationale =>
      'Lipid screening every 4-6 years for adults under 40.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Annual lipid testing recommended for adults 40+.';

  @override
  String get screeningDiabetesTitle =>
      'Diabetes Screening (HbA1c/Fasting Glucose)';

  @override
  String get screeningDiabetesRationale =>
      'Diabetes screening recommended every 3 years for adults 35+.';

  @override
  String get screeningColonTitle => 'Colorectal Cancer Screening';

  @override
  String get screeningColonRationale =>
      'Colorectal screening recommended starting at age 45.';

  @override
  String get screeningSkinTitle => 'Skin Cancer Screening';

  @override
  String get screeningSkinRationale => 'Annual skin examination recommended.';

  @override
  String get healthAnalyticsEmpty =>
      'Not enough health data yet for analytics. As you start logging your activity, sleep, and nutrition, personalized insights will appear here.';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get paywallUpgradeCta => 'Upgrade';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Monthly Summary';

  @override
  String get paywallLabelHealthAnalytics => 'Health Analytics';

  @override
  String get paywallLabelEducationAnalytics => 'Education Analytics';

  @override
  String get appShellOfflineBanner =>
      'Offline — your changes are being saved locally';

  @override
  String get paywallLabelAiJournal => 'AI Journal';

  @override
  String get lifeJournalSaveFailed =>
      'Couldn\'t save — your text is still in the box, try again.';

  @override
  String get paywallLabelTrackers => 'Trackers';

  @override
  String get paywallLabelCrossDomain => 'Cross-Domain Insights';

  @override
  String get paywallLabelZReport => 'Z-Report';

  @override
  String unitMinutesShort(String value) {
    return '$value min';
  }

  @override
  String get unitHourShort => 'h';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target min';
  }

  @override
  String unitDaysShort(String value) {
    return '$value d';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get routineTypeAvoidLabel => 'Quit';

  @override
  String get bloodCategoryHematology => 'Hematology';

  @override
  String get bloodCategoryMetabolic => 'Metabolic';

  @override
  String get bloodCategoryLipid => 'Lipid';

  @override
  String get bloodCategoryLiver => 'Liver';

  @override
  String get bloodCategoryKidney => 'Kidney';

  @override
  String get bloodCategoryThyroid => 'Thyroid';

  @override
  String get bloodCategoryHormone => 'Hormone';

  @override
  String get bloodCategoryVitamin => 'Vitamin';

  @override
  String get bloodCategoryMineral => 'Mineral';

  @override
  String get bloodCategoryInflammation => 'Inflammation';

  @override
  String get bloodCategoryCardiac => 'Cardiac';

  @override
  String get meditationLevelBeginner => 'Beginner';

  @override
  String get meditationLevelIntermediate => 'Intermediate';

  @override
  String get meditationLevelAdvanced => 'Advanced';

  @override
  String get meditationProg1Title => '7-Day Mindfulness';

  @override
  String get meditationProg1Style => 'Mindfulness';

  @override
  String get meditationProg1Duration => '7 days × 10 min';

  @override
  String get meditationProg1Desc =>
      'Returning to the breath, body scan, noticing the present moment.';

  @override
  String get meditationProg1S1 => 'Day 1 — Just breathing (10 min)';

  @override
  String get meditationProg1S2 => 'Day 2 — Body scan (10 min)';

  @override
  String get meditationProg1S3 => 'Day 3 — Observing thoughts (12 min)';

  @override
  String get meditationProg1S4 => 'Day 4 — Sound awareness (10 min)';

  @override
  String get meditationProg1S5 => 'Day 5 — Walking meditation (15 min)';

  @override
  String get meditationProg1S6 => 'Day 6 — Open awareness (15 min)';

  @override
  String get meditationProg1S7 => 'Day 7 — Gratitude + intention (12 min)';

  @override
  String get meditationProg2Title => 'Metta (Loving-Kindness)';

  @override
  String get meditationProg2Style => 'Loving-Kindness';

  @override
  String get meditationProg2Duration => '14 days × 12 min';

  @override
  String get meditationProg2Desc =>
      'Sending compassion first to yourself, then to loved ones, then to everyone.';

  @override
  String get meditationProg2S1 => 'Week 1 — Love for yourself';

  @override
  String get meditationProg2S2 =>
      'Week 2 — To loved ones, strangers, and everyone';

  @override
  String get meditationProg3Title => 'Breathwork Program';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 days × 15 min';

  @override
  String get meditationProg3Desc =>
      '4-7-8, box breathing, and alternate-nostril techniques.';

  @override
  String get meditationProg3S1 => 'Week 1 — 4-7-8 breathing';

  @override
  String get meditationProg3S2 => 'Week 2 — Box breathing (4-4-4-4)';

  @override
  String get meditationProg3S3 => 'Week 3 — Nadi Shodhana (alternate nostril)';

  @override
  String get meditationProg4Title => 'Sleep Meditation';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Flexible × 20 min';

  @override
  String get meditationProg4Desc =>
      'Full-body relaxation in bed, drifting into sleep.';

  @override
  String get meditationProg4S1 => 'Body scan (20 min)';

  @override
  String get meditationProg4S2 => 'Yoga Nidra rotation (20 min)';

  @override
  String get meditationProg4S3 => 'Counting + breath (15 min)';

  @override
  String get meditationProg5Title => 'Focus Building';

  @override
  String get meditationProg5Style => 'Concentration';

  @override
  String get meditationProg5Duration => '30 days × 12 min';

  @override
  String get meditationProg5Desc =>
      'Single-pointed focus and sustained attention.';

  @override
  String get meditationProg5S1 => 'Week 1 — Candle-flame gazing';

  @override
  String get meditationProg5S2 => 'Week 2 — Mantra repetition';

  @override
  String get meditationProg5S3 => 'Week 3 — Counting (1-10)';

  @override
  String get meditationProg5S4 => 'Week 4 — Open attention';

  @override
  String get meditationProg6Title => 'Vipassana (Insight)';

  @override
  String get meditationProg6Style => 'Insight';

  @override
  String get meditationProg6Duration => '60 days × 30 min';

  @override
  String get meditationProg6Desc =>
      'Observing the impermanent nature of thoughts and feelings.';

  @override
  String get meditationProg6S1 => 'Month 1 — Anapana (breath awareness)';

  @override
  String get meditationProg6S2 => 'Month 2 — Vipassana (body sensation)';

  @override
  String legalLastUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get legalPrivacyTitle => 'Privacy Policy';

  @override
  String get legalPrivacyUpdatedDate => '14 May 2026';

  @override
  String get legalPrivacyContact =>
      'For data deletion, portability, or objection requests: privacy@yulalab.com — answered within 30 days under GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Data we collect';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS processes your health, finance, education, and life data on your device. If you create an account, your email and a hash of your password are stored in Supabase.';

  @override
  String get legalPrivacyS1P2 => 'Data that may be collected:';

  @override
  String get legalPrivacyS1P3 => '• Account: email, hashed password';

  @override
  String get legalPrivacyS1P4 =>
      '• Health: sleep, workout, nutrition, medication, and vital records (including data read from Apple Health / Google Fit)';

  @override
  String get legalPrivacyS1P5 =>
      '• Finance: transaction, budget, goal, and subscription records';

  @override
  String get legalPrivacyS1P6 => '• Life: habits, journal, gratitude, vision';

  @override
  String get legalPrivacyS1P7 =>
      '• Usage: session durations, crash reports (Sentry, opt-out available)';

  @override
  String get legalPrivacyS1P8 =>
      '• AI: all AI analysis runs on-device — cloud AI is disabled in this version, and your questions and journals never leave the device';

  @override
  String get legalPrivacyS2Heading => '2. Data storage';

  @override
  String get legalPrivacyS2P1 =>
      'All your health and finance data is stored encrypted with AES-256 on the device (SQLCipher + Hive). Cloud synchronization is optional.';

  @override
  String get legalPrivacyS2P2 =>
      'When you enable cloud sync, data is protected on Supabase (EU servers) with Row Level Security policies — no other user can access your data.';

  @override
  String get legalPrivacyS3Heading => '3. Third-party services';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (auth + sync): EU/Germany region, GDPR compliant.';

  @override
  String get legalPrivacyS3P2 =>
      '• Cloud AI: disabled at build level in this version — the AI assistant and mentor run on an on-device model (Gemma).';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry: crash tracking (contains no personal data, can be opted out).';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: subscription management.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Google Fit: read only with your permission.';

  @override
  String get legalPrivacyS4Heading => '4. AI data usage';

  @override
  String get legalPrivacyS4P1 =>
      'AI analysis runs on an on-device model (Gemma); your journals and questions never leave the device. Cloud AI is disabled in this version — if enabled in the future, your separate and explicit consent will be requested before any data is sent. Your data is NEVER used for AI training. To turn AI off completely: Me → Privacy → Disable AI.';

  @override
  String get legalPrivacyS5Heading => '5. Your GDPR / KVKK rights';

  @override
  String get legalPrivacyS5P1 =>
      'Under GDPR and KVKK you have the following rights:';

  @override
  String get legalPrivacyS5P2 =>
      '• Access your data and request a copy (Me → Export)';

  @override
  String get legalPrivacyS5P3 => '• Correct your data';

  @override
  String get legalPrivacyS5P4 =>
      '• Delete your account and all your data (Me → Delete account)';

  @override
  String get legalPrivacyS5P5 => '• Object to processing';

  @override
  String get legalPrivacyS5P6 =>
      '• Port your data to another service (JSON export)';

  @override
  String get legalPrivacyS6Heading => '6. Children\'s privacy';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS is not intended for users under 13. Parental consent is recommended for use between ages 13 and 18.';

  @override
  String get legalPrivacyS7Heading => '7. Changes';

  @override
  String get legalPrivacyS7P1 =>
      'When this policy changes, we will send an in-app notification. For significant changes, we will request your consent again.';

  @override
  String get legalTermsTitle => 'Terms of Service';

  @override
  String get legalTermsUpdatedDate => '14 May 2026';

  @override
  String get legalTermsContact =>
      'For legal questions and complaints: legal@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Service description';

  @override
  String get legalTermsS1P1 =>
      'LifeOS is a personal life operating system that helps you track your health, finance, education, life, and vehicle data in a single app. It is for informational purposes only — it is NOT medical, financial, or legal advice.';

  @override
  String get legalTermsS2Heading => '2. Account responsibility';

  @override
  String get legalTermsS2P1 =>
      'Your account security is your responsibility. You keep your password confidential. Notify us as soon as possible if your account is used without authorization.';

  @override
  String get legalTermsS3Heading => '3. Subscriptions and fees';

  @override
  String get legalTermsS3P1 =>
      'LifeOS core features are free. Plus / Pro subscriptions are charged monthly or annually.';

  @override
  String get legalTermsS3P2 =>
      'Subscriptions renew automatically through your App Store / Google Play account. Unless you cancel at least 24 hours before renewal, you will be charged for the next period.';

  @override
  String get legalTermsS3P3 =>
      'Cancellation: you can cancel anytime via App Store → Settings → Subscriptions or Google Play → Subscriptions.';

  @override
  String get legalTermsS4Heading => '4. Prohibited uses';

  @override
  String get legalTermsS4P1 => 'Using LifeOS for the following is prohibited:';

  @override
  String get legalTermsS4P2 => '• Illegal activities';

  @override
  String get legalTermsS4P3 => '• Unauthorized access to other users\' data';

  @override
  String get legalTermsS4P4 => '• Reverse engineering of the service';

  @override
  String get legalTermsS4P5 =>
      '• Spam, fake account creation, automated data scraping';

  @override
  String get legalTermsS5Heading => '5. Medical / financial disclaimer';

  @override
  String get legalTermsS5P1 =>
      'LifeOS health suggestions and AI insights are for informational purposes only. Consult your doctor for medical conditions and a financial advisor for financial decisions.';

  @override
  String get legalTermsS6Heading => '6. Limitation of liability';

  @override
  String get legalTermsS6P1 =>
      'LifeOS is provided \"as is\". It is not guaranteed to operate uninterrupted or error-free. We accept no liability for data loss or direct or indirect damages — regular backups are recommended.';

  @override
  String get legalTermsS7Heading => '7. Termination';

  @override
  String get legalTermsS7P1 =>
      'If you violate these terms, we reserve the right to suspend or close your account. You may also delete your account anytime (Me → Delete account).';

  @override
  String get legalTermsS8Heading => '8. Governing law';

  @override
  String get legalTermsS8P1 =>
      'These terms are governed by the laws of the Republic of Türkiye. Disputes are subject to the jurisdiction of the Istanbul courts.';

  @override
  String get routerMissingDateParam => 'Missing date parameter';

  @override
  String get routerMissingTrackerId => 'Missing tracker id';

  @override
  String get routerMissingTaskId => 'Missing task id';

  @override
  String get routerNotFoundTitle => 'Page not found';

  @override
  String routerNotFoundMessage(String location) {
    return 'We couldn\'t find what you were looking for.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Go home';

  @override
  String get homeDomainAssets => 'Assets';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assets',
      one: '1 asset',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due',
      one: '1 due',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Assets';

  @override
  String get assetsEmpty =>
      'No assets yet. Add your first one — a vehicle, appliance, or anything else you want to track.';

  @override
  String get assetsEmptyCta => 'Add asset';

  @override
  String get assetsKindVehicle => 'Vehicle';

  @override
  String get assetsKindAppliance => 'Appliance';

  @override
  String get assetsKindElectronics => 'Electronics';

  @override
  String get assetsKindOther => 'Other';

  @override
  String get assetsFuelGasoline => 'Gasoline';

  @override
  String get assetsFuelDiesel => 'Diesel';

  @override
  String get assetsFuelHybrid => 'Hybrid';

  @override
  String get assetsFuelEv => 'Electric (EV)';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => 'Other';

  @override
  String get assetsFieldName => 'Name';

  @override
  String get assetsFieldPurchaseDate => 'Purchase date (optional)';

  @override
  String get assetsFieldPurchaseCost => 'Purchase cost (optional)';

  @override
  String get assetsFieldWarrantyUntil => 'Warranty until (optional)';

  @override
  String get assetsFieldInsuranceRenewal => 'Insurance renewal (optional)';

  @override
  String get assetsFieldSerialNo => 'Serial number (optional)';

  @override
  String get assetsFieldMake => 'Make';

  @override
  String get assetsFieldModel => 'Model';

  @override
  String get assetsFieldModelYear => 'Model year';

  @override
  String get assetsFieldMileage => 'Mileage (km)';

  @override
  String get assetsSectionVehicleDetails => 'Vehicle details';

  @override
  String get assetsSave => 'Save';

  @override
  String get assetsFormAddTitle => 'Add asset';

  @override
  String get assetsFormEditTitle => 'Edit asset';

  @override
  String get assetsValidationNameRequired => 'Name is required';

  @override
  String get assetsEditButton => 'Edit';

  @override
  String get assetsSectionReminders => 'REMINDERS';

  @override
  String get assetsSectionRecords => 'RECORDS';

  @override
  String get assetsReminderKindOilChange => 'Oil change';

  @override
  String get assetsReminderKindInspection => 'Inspection';

  @override
  String get assetsReminderKindTireSeasonal => 'Seasonal tires';

  @override
  String get assetsReminderKindBattery12v => '12V battery';

  @override
  String get assetsReminderKindBrakeFluid => 'Brake fluid';

  @override
  String get assetsReminderKindService => 'Service';

  @override
  String get assetsReminderKindCustom => 'Reminder';

  @override
  String get assetsReminderWarranty => 'Warranty expiring';

  @override
  String get assetsReminderInsurance => 'Insurance renewal';

  @override
  String get assetsDueBadge => 'due now';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '$km km remaining',
      one: '1 km remaining',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Set up maintenance schedule';

  @override
  String get assetsApplyTemplatesSub =>
      'Adds standard reminders (oil change, tires, inspection…) based on this vehicle\'s fuel type.';

  @override
  String get assetsApplyTemplatesDone =>
      'Maintenance reminders scheduled — they\'ll appear here as their dates approach.';

  @override
  String get assetsRemindersEmpty => 'No reminders yet.';

  @override
  String get assetsRecordsEmpty => 'No records yet.';

  @override
  String get assetsRecordAdd => 'Add record';

  @override
  String get assetsRecordTypeService => 'Service';

  @override
  String get assetsRecordTypeFuel => 'Fuel';

  @override
  String get assetsRecordTypeCharge => 'Charge';

  @override
  String get assetsRecordTypeInsurance => 'Insurance';

  @override
  String get assetsRecordTypeTax => 'Tax';

  @override
  String get assetsRecordTypeRepair => 'Repair';

  @override
  String get assetsRecordTypeInspection => 'Inspection';

  @override
  String get assetsRecordTypeOther => 'Other';

  @override
  String get assetsRecordFieldAmount => 'Amount (optional)';

  @override
  String get assetsRecordFieldDate => 'Date';

  @override
  String get assetsRecordFieldOdometer => 'Odometer (km, optional)';

  @override
  String get assetsRecordFieldEnergy => 'Energy (kWh, optional)';

  @override
  String get assetsRecordFieldNote => 'Note (optional)';

  @override
  String get assetsDeleteConfirmTitle => 'Delete asset?';

  @override
  String get assetsDeleteConfirmBody =>
      'This will also delete its records and reminders. This cannot be undone.';

  @override
  String get assetsDeleteConfirmConfirm => 'Delete';

  @override
  String get assetsDeleteConfirmCancel => 'Cancel';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Delete record?';

  @override
  String get assetsRecordDeleteConfirmBody => 'This cannot be undone.';

  @override
  String get assetsMileageUpdate => 'Update mileage';

  @override
  String get assetsMileageUpdateField => 'Current mileage (km)';

  @override
  String get assetsRecordFinanceToggle => 'Also record as expense in Finance';

  @override
  String get assetsRecordFinanceSnack => 'Record added · Logged in Finance';

  @override
  String get assetsRecordBridgedTag => 'In Finance';

  @override
  String get assetsDueNotifTitle => 'One of your assets has an upcoming date';

  @override
  String get assetsDueNotifBody =>
      'Check its reminders — nothing is logged without you.';

  @override
  String get importTitle => 'Import data';

  @override
  String get importIntro =>
      'Your data is yours. Bring a file you exported from another app — you\'ll see and approve every row before anything lands in LifeOS.';

  @override
  String get importSupportedFormats =>
      'Supported formats: Fuelio · Drivvo · Daylio · Loop Habit Tracker · Generic CSV';

  @override
  String get importPickFile => 'Choose file';

  @override
  String get importDrivvoUnsupported =>
      'We couldn\'t verify this Drivvo file\'s variant — share it with us and we\'ll add support for it.';

  @override
  String get importGenericPreviewTitle => 'First 5 rows';

  @override
  String get importHasHeader => 'First row is a header';

  @override
  String get importColumnDate => 'Date *';

  @override
  String get importColumnAmount => 'Amount *';

  @override
  String get importColumnType => 'Type';

  @override
  String get importColumnCategory => 'Category';

  @override
  String get importColumnNote => 'Note';

  @override
  String get importColumnNone => 'None';

  @override
  String importColumnGeneric(int index) {
    return 'Column $index';
  }

  @override
  String get importPreviewButton => 'Preview';

  @override
  String importPreviewCounts(int read, int errors) {
    return '$read rows read · $errors errors';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Line $line: $reason';
  }

  @override
  String get importReasonBadDate => 'Could not read the date';

  @override
  String get importReasonBadNumber => 'Could not read the number';

  @override
  String get importReasonMissingField => 'A required field is missing';

  @override
  String get importReasonUnknownMood => 'Unrecognized mood label';

  @override
  String get importReasonEmptyRow => 'Empty row';

  @override
  String get importReasonTooFewColumns => 'Not enough columns';

  @override
  String get importWarnMultiVehicle =>
      'This file has more than one vehicle — only the first vehicle\'s records were read.';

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
  String get importFormatGenericFinance => 'Generic CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Target vehicle';

  @override
  String get importTargetVehicleMissing =>
      'Add a vehicle in Assets first — fuel and cost rows need a target.';

  @override
  String get importTargetVehicleMissingCta => 'Go to Assets';

  @override
  String get importTargetHabitsTitle => 'Habit mapping';

  @override
  String get importSkipHabit => 'Skip';

  @override
  String get importIncludeDuplicates => 'Also add duplicates';

  @override
  String get importIncludeDuplicatesWarn =>
      'Duplicate rows will also be written — daily totals may be inflated.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply to write · $duplicate duplicate · $noTarget no target';
  }

  @override
  String get importDecisionApply => 'Apply';

  @override
  String get importDecisionDuplicate => 'Duplicate';

  @override
  String get importDecisionNoTarget => 'No target';

  @override
  String get importApplyCta => 'Import';

  @override
  String get importResultTitle => 'Import complete';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    return '$written written · $duplicates duplicates skipped · $noTarget no-target rows skipped';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts written';
  }

  @override
  String get importKindFinanceExpense => 'expenses';

  @override
  String get importKindFinanceIncome => 'income entries';

  @override
  String get importKindMood => 'mood entries';

  @override
  String get importKindFuelRecord => 'fuel records';

  @override
  String get importKindCostRecord => 'expense records';

  @override
  String get importKindHabitCheck => 'habit checks';

  @override
  String get importDoneCta => 'Done';

  @override
  String get importRestartCta => 'Import another file';

  @override
  String get settingsRowImportTitle => 'Import data';

  @override
  String get settingsRowImportSub =>
      'Bring in data from Fuelio, Daylio, Loop, or a CSV file';

  @override
  String get yourDataNoLockIn =>
      'Your data is yours: export it any time, or bring it in from another app.';

  @override
  String get exportNoLockInIntro =>
      'No lock-in: everything you export here is yours to keep.';

  @override
  String get importMoodMapTitle => 'Match your mood labels';

  @override
  String get importMoodMapSub =>
      'This file uses custom mood labels we don\'t recognize by default. Match each one to a level, or skip it.';

  @override
  String get importMoodMapSkip => 'Skip';

  @override
  String get importMoodLevel1 => '1 Awful';

  @override
  String get importMoodLevel2 => '2 Bad';

  @override
  String get importMoodLevel3 => '3 Meh';

  @override
  String get importMoodLevel4 => '4 Good';

  @override
  String get importMoodLevel5 => '5 Rad';

  @override
  String get importMoodMapContinue => 'Continue';

  @override
  String get importDecimalSep => 'Decimal separator';

  @override
  String get importDecimalSepAuto => 'Automatic';

  @override
  String get importDecimalSepDot => 'Dot (1234.56)';

  @override
  String get importDecimalSepComma => 'Comma (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Ambiguous number — choose a decimal separator';

  @override
  String get importWarnMultiMood =>
      'Some days had more than one mood entry — only the last one in the file was kept.';

  @override
  String importErrorRead(String error) {
    return 'Could not read the file: $error';
  }

  @override
  String get coursesTitle => 'Courses';

  @override
  String get coursesEmpty =>
      'No courses yet. Add your first one — school, an online course, or a book you\'re studying.';

  @override
  String get coursesEmptyCta => 'Add course';

  @override
  String get booksAddCta => 'Add book';

  @override
  String get courseFormAddTitle => 'Add course';

  @override
  String get courseFormEditTitle => 'Edit course';

  @override
  String get courseFormFieldName => 'Name';

  @override
  String get courseFormFieldPlatform => 'Platform (optional)';

  @override
  String get courseFormFieldStartDate => 'Start date';

  @override
  String get courseFormFieldEndDate => 'End date (optional)';

  @override
  String get courseFormFieldProgress => 'Progress (%)';

  @override
  String get courseFormFieldCertificateUrl => 'Certificate URL (optional)';

  @override
  String get courseFormSave => 'Save';

  @override
  String get courseFormValidationNameRequired => 'Name is required';

  @override
  String get courseFormValidationCertificateUrl =>
      'Enter a valid link (starting with http:// or https://)';

  @override
  String get courseFormValidationEndDate =>
      'End date can\'t be before the start date';

  @override
  String get courseTypeSchool => 'School';

  @override
  String get courseTypeOnline => 'Online';

  @override
  String get courseTypeSelfStudy => 'Self-study';

  @override
  String get courseTypeBook => 'Book';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'Open certificate';

  @override
  String get coursesDeleteConfirmTitle => 'Delete course?';

  @override
  String get coursesDeleteConfirmBody => 'This cannot be undone.';

  @override
  String get coursesDeleteConfirmConfirm => 'Delete';

  @override
  String get coursesDeleteConfirmCancel => 'Cancel';

  @override
  String get daySummaryPrefix => 'Today:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => 'Wir konnten dein Abo nicht bestätigen';

  @override
  String get entitlementRepairBody =>
      'Dein Kauf ist auf diesem Gerät aktiv, aber unser Server konnte ihn deinem Konto nicht zuordnen. Bei einer Neuinstallation oder einem Gerätewechsel könntest du den Zugriff verlieren. Die Wiederherstellung dauert nur Sekunden.';

  @override
  String get entitlementRepairAction => 'Käufe wiederherstellen';

  @override
  String get entitlementRepairBusy => 'Wird wiederhergestellt…';
}
