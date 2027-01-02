// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'Avviso sulla privacy';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Alcuni permessi sono stati disattivati per la tua sicurezza.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'Non siamo riusciti a completare la disattivazione di alcuni permessi, quindi abbiamo smesso di riprovare.';

  @override
  String get pendingWithdrawalBannerOk => 'OK';

  @override
  String get pendingWithdrawalBannerReopen => 'Riattiva i permessi';

  @override
  String get bloodCatalogRangeTitle => 'Informazioni su questi intervalli';

  @override
  String get bloodCatalogRangeBody =>
      'Questi sono intervalli di catalogo, non quelli del tuo referto di laboratorio. Controlla le unità e l\'intervallo di riferimento riportati sul tuo referto.';

  @override
  String get bloodCatalogReviewTitle => 'Esamina i tuoi risultati';

  @override
  String get bloodCatalogReviewBody =>
      'Un valore all\'interno o all\'esterno di questi intervalli non può, da solo, diagnosticare o escludere una condizione. Discuti i risultati con un professionista sanitario qualificato.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Questa schermata non valuta le emergenze. In caso di sintomi urgenti, rivolgiti subito a un servizio di assistenza medica.';

  @override
  String get lifeGratitudeGuidance =>
      'Puoi lasciare delle righe vuote. Salva quando vuoi.';

  @override
  String get lifeBreathingGuidance =>
      'Scegli un ritmo e segui il timer. Puoi mettere in pausa in qualsiasi momento.';

  @override
  String get settingsMentorSampleLabel => 'STILE DI ESEMPIO';

  @override
  String get settingsMentorCalmSample1 =>
      'Scegli un piccolo passo che ti sembra fattibile oggi.';

  @override
  String get settingsMentorCalmSample2 =>
      'Puoi modificare il piano senza abbandonarlo.';

  @override
  String get settingsMentorToughSample1 =>
      'Scegli la prossima azione e decidi quando farla.';

  @override
  String get settingsMentorToughSample2 =>
      'Rendi il piano concreto: cosa, quando e dove?';

  @override
  String get settingsMentorStoicSample1 =>
      'Concentrati su ciò che puoi influenzare oggi.';

  @override
  String get settingsMentorStoicSample2 =>
      'Torna al prossimo passo che dipende da te.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'Nessuna nota salvata in questa categoria.';

  @override
  String get settingsMemoryEmpty =>
      'Nessuna nota salvata. Aggiungi una nota qui sopra per ricordare una preferenza o un dettaglio.';

  @override
  String get settingsMemoryExamples =>
      'Esempio: «Preferisco allenarmi al mattino» oppure «Studio meglio in una stanza tranquilla».';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Aggiunto il $date';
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
    return 'METRICHE DEL SONNO — COME SI CALCOLANO\n\n1) Tempo a letto (TIB)\n   = Ora del risveglio − Ora di coricarsi\n   = $wakeTime − $bedTime\n   = $tibMinutes min  (${tibHours}h)\n\n2) Tempo totale di sonno (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  (${tstHours}h)\n\n3) Efficienza del sonno (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\nDefinizioni\n  SOL  = Latenza di addormentamento (tempo necessario per addormentarsi)\n  WASO = Veglia dopo l\'inizio del sonno (tempo di veglia durante la notte)\n\nRif.: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — prova a inizio giornata';

  @override
  String get routinesSuggestMindRationale =>
      'Prova un momento tranquillo adatto alla tua mattina.';

  @override
  String get routinesSuggestSleepHeadline =>
      '22:00 — un\'ora prima di coricarti';

  @override
  String get routinesSuggestSleepRationale =>
      'Scegli un orario regolare prima di coricarti adatto a te.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — tardo pomeriggio';

  @override
  String get routinesSuggestMovementRationale =>
      'Prova questo orario e adattalo ai tuoi impegni.';

  @override
  String get routinesSuggestNutritionHeadline =>
      '08:00 — abbinalo alla colazione';

  @override
  String get routinesSuggestNutritionRationale =>
      'Usa la colazione come promemoria per la tua routine.';

  @override
  String get routinesSuggestFocusHeadline =>
      '09:30 — un blocco di concentrazione mattutino';

  @override
  String get routinesSuggestFocusRationale =>
      'Riserva un blocco di concentrazione adatto alla tua giornata.';

  @override
  String get rutinStringsRoutinesTitle => 'Le mie routine';

  @override
  String get rutinStringsRoutineScreenTitle => 'Routine';

  @override
  String get rutinStringsRoutinesTodayLabel => 'Oggi';

  @override
  String get rutinStringsRoutinesTodayCaption => 'routine completate';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => 'Nessuna routine per oggi';

  @override
  String get rutinStringsRoutineDoneToday => 'Fatta oggi';

  @override
  String get rutinStringsRoutineWaitingToday => 'In attesa oggi';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return 'ultimi 7 giorni $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'Completa oggi';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return 'Completa $name oggi';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'Completata';

  @override
  String get rutinStringsRoutinesInsightsLink => 'Analisi delle routine';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'Ancora nessuna routine';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'Non hai routine salvate. Compariranno qui appena esisteranno.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'routine';

  @override
  String get rutinStringsInsightsTitle => 'Analisi delle routine';

  @override
  String get rutinStringsInsightsConsistency => 'Costanza';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      'ultimi 30 giorni, media per routine';

  @override
  String get rutinStringsInsightsStatActive => 'Routine attive';

  @override
  String get rutinStringsInsightsStatLast30 => 'Ultimi 30 giorni';

  @override
  String get rutinStringsInsightsStatTotal => 'Totale';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni',
      one: '$n giorno',
    );
    return 'La tua routine completata più volte negli ultimi 30 giorni: $name ($_temp0).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'Il tuo giorno della settimana migliore: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'Per area';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completamenti',
      one: '$count completamento',
    );
    return '$_temp0 · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'Dati sulla salute';

  @override
  String get rutinStringsRoutineStreakCaption => 'giorni di fila';

  @override
  String get rutinStringsRoutineLongest => 'Più lunga';

  @override
  String get rutinStringsRoutineStrength => 'Forza dell’abitudine';

  @override
  String get rutinStringsRoutineLast30 => 'Ultimi 30 giorni';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n g';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'È stato usato un giorno di tolleranza; la serie continua.';

  @override
  String get rutinStringsRoutineTodayTitle => 'Oggi';

  @override
  String get rutinStringsRoutineDetailsTitle => 'Dettagli';

  @override
  String get rutinStringsRoutineKvArea => 'Area';

  @override
  String get rutinStringsRoutineKvFrequency => 'Frequenza';

  @override
  String get rutinStringsRoutineKvStreakType => 'Tipo di serie';

  @override
  String get rutinStringsRoutineKvCritical => 'Importante';

  @override
  String get rutinStringsRoutineKvReminder => 'Promemoria';

  @override
  String get rutinStringsRoutineKvTracking => 'Monitoraggio';

  @override
  String get rutinStringsRoutineKvIdentity => 'Frase di identità';

  @override
  String get rutinStringsRoutineKvTemplate => 'Origine del modello';

  @override
  String get rutinStringsRoutineYes => 'Sì';

  @override
  String get rutinStringsHeatmapTitle => 'Ultime 12 settimane';

  @override
  String get rutinStringsHeatmapLegendDone => 'Fatto';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'Saltato';

  @override
  String get rutinStringsHeatmapLegendNone => 'Nessun dato';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done giorni fatti',
      one: '$done giorno fatto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped saltati',
      one: '$skipped saltato',
    );
    return 'Nelle ultime 12 settimane: $_temp0, $_temp1.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'fatto';

  @override
  String get rutinStringsHeatmapStateSkipped => 'saltato';

  @override
  String get rutinStringsHeatmapStateNone => 'nessun dato';

  @override
  String get rutinStringsWeeklyTitle => 'Completamento settimanale';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'Giorni fatti per settimana: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total giorni fatti',
      one: '$total giorno fatto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: '$best giorni',
      one: '$best giorno',
    );
    return '$_temp0 in 12 settimane. Settimana migliore: $_temp1.';
  }

  @override
  String get rutinStringsWeeklyEmpty =>
      'Nessun giorno completato in questo periodo.';

  @override
  String get rutinStringsRoutineNotesTitle => 'Note';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'Domenica 20:00 — revisione settimanale';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Dedica un momento ogni settimana a rivedere le tue finanze.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Prova alle 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Scegli un orario regolare adatto alla tua giornata.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Valuta una revisione settimanale';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Prova una cadenza settimanale e adattala se necessario.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — una finestra di concentrazione mattutina';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Scegli un orario di studio adatto ai tuoi impegni.';

  @override
  String get financeMerchantLabel => 'Esercente';

  @override
  String get lifeJournalTemplatesSub =>
      'Gratitudine, stoicismo, pagine del mattino';

  @override
  String get brainInsightsRecordedData => 'DATI REGISTRATI';

  @override
  String get nightThemeSystem => 'Sistema';

  @override
  String get nightThemeLight => 'Chiaro';

  @override
  String get nightThemeDark => 'Scuro';

  @override
  String get nightThemeHelp => 'Sistema segue l\'aspetto del dispositivo.';

  @override
  String get ageGateTitle => 'Prima di iniziare';

  @override
  String get ageGateIntro =>
      'Indicaci anno e mese di nascita. Conserviamo solo l\'esito di questo controllo, mai la tua data di nascita.';

  @override
  String get ageGateYearLabel => 'Anno di nascita';

  @override
  String get ageGateMonthLabel => 'Mese di nascita';

  @override
  String get ageGateContinue => 'Continua';

  @override
  String get ageGateLockedTitle => 'LifeOS non è disponibile per te';

  @override
  String get ageGateLockedBody =>
      'Grazie per la sincerità. LifeOS è pensato per gli adulti, quindi non possiamo aprire l\'app per te. Su questo dispositivo non è stato eliminato nulla e puoi esportare i tuoi dati in qualsiasi momento.';

  @override
  String get ageGateExportData => 'Esporta i miei dati';

  @override
  String get health => 'Salute';

  @override
  String get finance => 'Finanze';

  @override
  String get education => 'Formazione';

  @override
  String get life => 'Vita';

  @override
  String get profile => 'Profilo';

  @override
  String get steps => 'Passi';

  @override
  String get sleep => 'Sonno';

  @override
  String get heartRate => 'Frequenza cardiaca';

  @override
  String get weight => 'Peso';

  @override
  String get budget => 'Budget';

  @override
  String get goals => 'Obiettivi';

  @override
  String get journal => 'Diario';

  @override
  String get vehicle => 'Veicolo';

  @override
  String get today => 'Oggi';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get edit => 'Modifica';

  @override
  String get add => 'Aggiungi';

  @override
  String get search => 'Cerca';

  @override
  String get loading => 'Caricamento...';

  @override
  String get error => 'Errore';

  @override
  String get success => 'Operazione riuscita';

  @override
  String get retry => 'Riprova';

  @override
  String get version => 'Versione';

  @override
  String get calories => 'Calorie';

  @override
  String get protein => 'Proteine';

  @override
  String get carbs => 'Carboidrati';

  @override
  String get fat => 'Grassi';

  @override
  String get fiber => 'Fibre';

  @override
  String get water => 'Acqua';

  @override
  String get medicalDisclaimerTitle => 'Avvertenza medica';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS è uno strumento pensato per aiutarti a monitorare parametri di salute personali. Non è destinato a diagnosticare, trattare o fornire consigli medici. I dati e le analisi dell\'app non sostituiscono un professionista sanitario qualificato.\n\nNon prendere decisioni sulla salute basandoti solo sui dati di LifeOS. Consulta un professionista sanitario abilitato prima di modificare farmaci o trattamenti o di iniziare un nuovo percorso.\n\nIn caso di emergenza, chiama immediatamente il numero di emergenza locale.\n\nUtilizzando LifeOS accetti questa avvertenza.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'Ho letto e accetto questa avvertenza';

  @override
  String get medicalDisclaimerAcceptButton => 'Continua';

  @override
  String get medicalDisclaimerCloseButton => 'Chiudi';

  @override
  String get close => 'Chiudi';

  @override
  String get restorePurchases => 'Ripristina';

  @override
  String get restoreCompleted =>
      'Ripristino richiesto. L\'accesso sarà disponibile dopo la verifica dell\'acquisto. Se non cambia nulla, controlla l\'account utilizzato nello store.';

  @override
  String get subscriptionActivated => 'Il tuo abbonamento è ora attivo.';

  @override
  String get addVehicle => 'Aggiungi veicolo';

  @override
  String get invalidNumber => 'Inserisci un numero valido';

  @override
  String get biologicalAge => 'Età biologica';

  @override
  String get brainTopBarLabel => 'Brain';

  @override
  String get brainCrossPatternsHero => 'Schemi incrociati.';

  @override
  String get appFailureDetailsLabel => 'Dettagli';

  @override
  String get brainAskSectionLabel => 'CHIEDI A BRAIN';

  @override
  String get brainAskHelper =>
      'Fai una domanda basata sui dati della tua vita, ad esempio: «Che cosa faccio nei giorni in cui dormo meglio?»';

  @override
  String get brainAskThinking => 'Brain sta elaborando…';

  @override
  String get brainAskButton => 'Chiedi a Brain';

  @override
  String get brainDisclaimerShort =>
      'I suggerimenti hanno solo scopo informativo; non costituiscono diagnosi né consigli di investimento.';

  @override
  String get brainInsightsEmpty =>
      'Ancora nessuno schema. L\'analisi richiede almeno 14 giorni di dati sovrapposti, ad esempio umore e sonno negli stessi giorni. Anche con dati sufficienti, non è garantito che emerga uno schema.';

  @override
  String get brainInsightsEmptyCta => 'Inizia da un modello';

  @override
  String get brainInsightActionCta => 'Trasformalo in una routine';

  @override
  String brainInsightsSummary(int total, int strong) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total relazioni',
      one: '$total relazione',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strong,
      locale: localeName,
      other: '$strong segnali forti',
      one: '$strong segnale forte',
    );
    return 'Ho trovato $_temp0, di cui $_temp1. Quale vuoi esaminare?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Tutte · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Forti · $count';
  }

  @override
  String get brainNoStrongInFilter => 'Nessuno schema forte con questo filtro.';

  @override
  String get brainCorrelationFootnote =>
      'Gli schemi sono correlazioni. Intensità ≥ 0,85: forte · 0,60–0,85: possibile · almeno 14 giorni in comune. Non implicano un rapporto di causa ed effetto: sono segnali che variano insieme.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Quando «$a» aumenta, anche «$b» tende ad aumentare.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Quando «$a» aumenta, «$b» tende a diminuire.';
  }

  @override
  String get brainVerdictStrong => 'forte';

  @override
  String get brainVerdictCandidate => 'possibile';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Misurata su $n giorni in comune',
      one: 'Misurata su $n giorno in comune',
    );
    return '$_temp0 (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Periodo: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Correlazione, non causalità: un segnale da osservare, non una diagnosi.';

  @override
  String get brainInsightConfHigh => 'Fiducia alta';

  @override
  String get brainInsightConfMedium => 'Fiducia media';

  @override
  String get brainInsightConfLow => 'Fiducia bassa';

  @override
  String get brainInsightConfUncertain => 'Incerto';

  @override
  String get periodSummaryTitle => 'Riepilogo del periodo';

  @override
  String get periodSummaryComputedNote =>
      'Calcolato su questo dispositivo a partire dai tuoi dati registrati.';

  @override
  String get periodSummaryWeek => 'Questa settimana';

  @override
  String get periodSummaryMonth => 'Questo mese';

  @override
  String get periodSummaryWeekSoFar =>
      'Questa settimana finora, confrontata con la stessa parte della settimana scorsa.';

  @override
  String get periodSummaryMonthSoFar =>
      'Questo mese finora, confrontato con la stessa parte del mese scorso.';

  @override
  String get periodSummaryEmpty =>
      'Ancora nessuna registrazione in quest’area per questo periodo.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      many: '$count registrazioni',
      one: '$count registrazione',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count giorni',
      many: 'in $count giorni',
      one: 'in $count giorno',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'Media $mean (minimo $min, massimo $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'Un solo valore: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci segnate come non avvenute, contate come 0',
      many: '$count voci segnate come non avvenute, contate come 0',
      one: '$count voce segnata come non avvenuta, contata come 0',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod =>
      'Nessuna registrazione in questo periodo';

  @override
  String periodSummaryPrevious(String records) {
    return 'Periodo precedente: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'Nessuna registrazione nel periodo precedente, quindi nessun confronto.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'Variazione della media: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'Media invariata';

  @override
  String get periodSummaryMeanTooLittle =>
      'Troppo pochi valori per confrontare le medie.';

  @override
  String get periodSummaryMeanNotComparable =>
      'Non è stato possibile confrontare le medie.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      many: '$count registrazioni',
      one: '$count registrazione',
    );
    return 'Fonti: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altre registrazioni non elencate',
      many: '$count altre registrazioni non elencate',
      one: '$count altra registrazione non elencata',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'non è avvenuto';

  @override
  String get periodSummaryHiddenNote =>
      'Le aree la cui categoria è disattivata nelle impostazioni della memoria non vengono mostrate qui.';

  @override
  String get periodSummaryNearZero => 'quasi 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni',
      one: '$n giorno',
    );
    return '$_temp0 di dati';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni',
      one: '$n giorno',
    );
    return 'Dati insufficienti ($_temp0): nessuna relazione affermata';
  }

  @override
  String get brainInsightConfNotCausationShort =>
      'Una relazione, non una causa';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'Dopo un giorno con \"$a\" più alto, \"$b\" tende a essere più alto il giorno dopo.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'Dopo un giorno con \"$a\" più alto, \"$b\" tende a essere più basso il giorno dopo.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'Intervallo al 95% per r: da $low a $high.';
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
    return 'Giorni con \"$a\" più alto (n=$highDays): \"$b\" in media $highMean · giorni più bassi (n=$lowDays): $lowMean.';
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
    return 'Dopo giorni con \"$a\" più alto (n=$highDays): \"$b\" il giorno dopo in media $highMean · dopo giorni più bassi (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'Dopo un giorno con \"$a\" più alto, \"$b\" tende a essere più alto $_temp0 dopo.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'Dopo un giorno con \"$a\" più alto, \"$b\" tende a essere più basso $_temp0 dopo.';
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
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'Dopo giorni con \"$a\" più alto (n=$highDays): \"$b\" $_temp0 dopo in media $highMean · dopo giorni più bassi (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": non ci sono ancora abbastanza giorni in comune — ne servono ancora: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS è bloccato';

  @override
  String get appLockSubtitle => 'Sblocca per continuare.';

  @override
  String get appLockUnlock => 'Sblocca';

  @override
  String get appLockReason => 'Sblocca LifeOS per vedere i tuoi dati';

  @override
  String get appLockUnavailable =>
      'Configura Face ID, Touch ID, impronta o un codice del dispositivo per usare il blocco app.';

  @override
  String get appLockSettingTitle => 'Blocco app';

  @override
  String get appLockSettingSub =>
      'Chiedi Face ID, impronta o il codice del dispositivo all’apertura di LifeOS.';

  @override
  String get brainStreakForgivenessNote =>
      'Saltare un giorno non interrompe un\'abitudine: le ricerche mostrano che una singola pausa non annulla i progressi. Riprendi da dove eri.';

  @override
  String get reengageChannelName => 'Promemoria gentili';

  @override
  String get reengageChannelDesc =>
      'Un invito occasionale e gentile a rivedere ciò che ha imparato il tuo gemello digitale, senza insistenza.';

  @override
  String get earlyWindowTitle =>
      'Seconda settimana: il passaggio più difficile';

  @override
  String get earlyWindowBody =>
      'Le abitudini si consolidano in media in circa 66 giorni e le settimane 2–3 sono quelle in cui più persone incontrano difficoltà. Saltare un giorno non annulla nulla: basta riprendere con piccoli passi.';

  @override
  String get reengageTitle => 'Una settimana tranquilla: va bene così';

  @override
  String get reengageBody =>
      'Bastano due minuti per vedere cosa ha imparato di te il tuo gemello digitale. Non serve registrare nulla.';

  @override
  String get routinesTodayCompleteAction => 'Completa';

  @override
  String get routinesSkipToday => 'Salta oggi per scelta';

  @override
  String get routinesSkipTodaySub =>
      'Non riduce la tua serie né la forza dell\'abitudine: è una scelta, non una mancanza.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '$name: oggi hai scelto di saltare, la tua serie resta intatta.';
  }

  @override
  String get todayFreshStartKicker => 'UN NUOVO INIZIO';

  @override
  String get todayFreshStartWeek =>
      'Una nuova settimana: un buon momento per iniziare qualcosa di piccolo.';

  @override
  String get todayFreshStartMonth =>
      'Un nuovo mese: un buon momento per iniziare qualcosa di piccolo.';

  @override
  String get todayFreshStartCta => 'Esplora i programmi';

  @override
  String get todayFreshStartDismiss => 'Non oggi';

  @override
  String get routinesStrengthLabel => 'FORZA DELL\'ABITUDINE';

  @override
  String get routinesStrengthHint =>
      'I giorni recenti pesano di più: un giorno saltato la riduce, ma non la azzera.';

  @override
  String get settingsRowYourDataTitle => 'Informazioni sui tuoi dati';

  @override
  String get settingsRowYourDataSub =>
      'Dove sono conservati, cosa vede l\'IA e cosa viene sincronizzato';

  @override
  String get yourDataTitle => 'I tuoi dati';

  @override
  String get yourDataHero =>
      'Registrazione locale. Le voci manuali funzionano offline.';

  @override
  String get yourDataWhereTitle => 'DOVE SONO CONSERVATI';

  @override
  String get yourDataWhereBody =>
      'LifeOS conserva i dati su questo dispositivo. Se attivi la sincronizzazione cloud, i dati delle misurazioni supportate vengono inviati anche al tuo account. La protezione dell\'archiviazione dipende dalla piattaforma e dal tipo di archivio.';

  @override
  String get yourDataAiTitle => 'COSA VEDE L\'IA';

  @override
  String get yourDataAiBody =>
      'L\'IA online riceve solo il testo mostrato in un\'approvazione separata per ogni richiesta, inclusa una data di riferimento locale quando necessaria. L\'approvazione indica il fornitore e il modello. La cronologia salvata, le foto e l\'audio non vengono allegati automaticamente. La registrazione manuale funziona offline senza IA.';

  @override
  String get yourDataSyncTitle =>
      'COSA VIENE SINCRONIZZATO — SOLO SE LO ATTIVI';

  @override
  String get yourDataSyncBody =>
      'La sincronizzazione cloud resta disattivata finché non la attivi per un account con accesso effettuato. Include le misurazioni e le registrazioni supportate; non è un backup completo di tutte le sezioni. Leggi i dettagli sulla privacy prima di attivare la sincronizzazione o fonti di dati esterne.';

  @override
  String get yourDataProofTitle => 'VERIFICA DI PERSONA';

  @override
  String get yourDataProofBody =>
      'La registrazione manuale e le analisi locali disponibili funzionano offline. L\'IA online facoltativa richiede una connessione, un servizio disponibile e l\'approvazione del testo esatto per ogni richiesta. La sincronizzazione cloud è una scelta separata; l\'inserimento manuale resta disponibile quando l\'IA non lo è.';

  @override
  String get yourDataYoursTitle => 'I DATI SONO TUOI';

  @override
  String get yourDataBackupCta => 'Esegui il backup dei tuoi dati';

  @override
  String get yourDataPolicyCta => 'Informativa sulla privacy';

  @override
  String get todayCaptureHint => 'Scrivi: «caffè 45, acqua 500, dormito 8 ore»';

  @override
  String get todayCaptureVoiceStart => 'Racconta la tua giornata';

  @override
  String get todayCaptureVoiceStop => 'Ferma e inserisci il testo';

  @override
  String get todayCaptureVoiceUnavailable =>
      'L’input vocale non è disponibile su questo dispositivo o in questa lingua. Puoi scrivere.';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni salvate',
      one: '$count registrazione salvata',
    );
    return '$_temp0';
  }

  @override
  String get captureSheetTitle => 'ECCO COSA HO CAPITO';

  @override
  String get captureSheetUnknown => 'non compreso — non verrà salvato';

  @override
  String get captureSheetUnknownLabel => 'Non compreso';

  @override
  String get captureSheetLowConfidence => 'controlla questo';

  @override
  String get captureSheetEdit => 'Correggi valore';

  @override
  String get captureSheetEditInvalid =>
      'Questo valore non è adatto a questo tipo di voce.';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '$count registrazione',
    );
    return 'Aggiungi $_temp0';
  }

  @override
  String get captureSheetCancel => 'Annulla';

  @override
  String get captureTypeExpense => 'Spesa';

  @override
  String get captureTypeIncome => 'Entrata';

  @override
  String get captureTypeWater => 'Acqua';

  @override
  String get captureTypeSleep => 'Sonno';

  @override
  String get captureTypeCaffeine => 'Caffeina';

  @override
  String get captureTypeWorkout => 'Attività fisica';

  @override
  String get captureTypeSteps => 'Passi';

  @override
  String get captureTypeMood => 'Umore';

  @override
  String get captureTypeBill => 'Bolletta';

  @override
  String get captureTypeAppointment => 'Appuntamento';

  @override
  String get captureTypeWarranty => 'Garanzia';

  @override
  String get captureTypeReceipt => 'Ricevuta';

  @override
  String get captureSheetDateNeeded => 'data necessaria';

  @override
  String get captureTwinTitle => 'Sembra un duplicato';

  @override
  String get captureTwinBody =>
      'Hai già salvato qualcosa di molto simile. Aggiungerlo comunque?';

  @override
  String get captureTwinAdd => 'Aggiungi comunque';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count già salvato/i: saltato/i';
  }

  @override
  String get financeDueTitle => 'IN SCADENZA ORA';

  @override
  String get financeDueConfirm => 'Registra';

  @override
  String get financeDueSkip => 'Salta';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title registrato';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / anno';
  }

  @override
  String get financeSubsDueBadge => 'in scadenza ora';

  @override
  String get financeSubKindSubscription => 'Abbonamento';

  @override
  String get financeSubKindBill => 'Bolletta';

  @override
  String get financeSubKindRent => 'Affitto';

  @override
  String get financeSubKindSalary => 'Stipendio';

  @override
  String get financeSubsFieldNextCharge => 'Prossima scadenza (facoltativa)';

  @override
  String get financeBudgetMethodFlat => 'Libero';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'A base zero';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Da assegnare: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Assegnazione in eccesso: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Ogni unità ha uno scopo.';

  @override
  String get financeBudgetNoIncomeNote =>
      'Nessuna entrata registrata questo mese: non è possibile ricavare obiettivi e non li inventiamo.';

  @override
  String get financeBudgetApply503020 => 'Applica dalle entrate effettive';

  @override
  String get financeBudget503020Applied =>
      '3 buste impostate dalle entrate effettive di questo mese';

  @override
  String get financeBudgetCatNeeds => 'Necessità';

  @override
  String get financeBudgetCatWants => 'Desideri';

  @override
  String get financeBudgetCatSavings => 'Risparmi';

  @override
  String get financeReflectTitle => 'RIFLESSIONE SETTIMANALE';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'Questa settimana hai speso $amount, soprattutto in $category.';
  }

  @override
  String get financeReflectQuestion =>
      'Quali spese ti hanno fatto stare bene e quali erano abitudine? Senza giudizi, solo per osservare.';

  @override
  String get financeReflectCta => 'Scrivi una nota';

  @override
  String get financeReflectJournalTitle => 'Riflessione settimanale sul denaro';

  @override
  String get financeReflectSaved => 'Salvato nel diario';

  @override
  String get financeDueNotifTitle => 'Una voce ricorrente è in scadenza';

  @override
  String get financeDueNotifBody =>
      'Confermala o saltala nella schermata Finanze: nulla viene registrato senza di te.';

  @override
  String get financeReflectNotifTitle =>
      '2 minuti per riflettere sulle finanze';

  @override
  String get financeReflectNotifBody =>
      'La settimana volge al termine: dai un\'occhiata a come hai speso.';

  @override
  String get brainInsightHideWrong => 'Errato · nascondi';

  @override
  String get brainMiniChartInsufficient => 'dati insufficienti';

  @override
  String get brainAskFieldHint => 'Fai una domanda a Brain…';

  @override
  String get brainAnswerNeedsModel =>
      'L\'IA non è disponibile. I dati salvati e gli schemi locali restano disponibili.';

  @override
  String get brainAnswerRoleTag => 'BRAIN';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count celle',
      one: '$count cella',
    );
    return 'Basato su $_temp0: solo i tuoi dati.';
  }

  @override
  String get brainSettingsTopBar => 'Impostazioni di Brain';

  @override
  String get brainSettingsSubtitle =>
      'Gestisci la disponibilità di Brain, l\'archiviazione locale e le scelte sulla privacy.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVACY';

  @override
  String get brainSettingsPreparing => 'Preparazione…';

  @override
  String get brainSettingsCycleSection => '🩸 MONITORAGGIO DEL CICLO MESTRUALE';

  @override
  String get brainSettingsCycleDesc =>
      'Resta interamente sul tuo dispositivo. Se lo attivi, nella schermata Oggi compare una scheda del ciclo; le informazioni sulle fasi si aggiungono alle analisi insieme a umore e sonno.';

  @override
  String get brainSettingsOpenCycleTracking =>
      'Attiva il monitoraggio del ciclo';

  @override
  String get brainSettingsCycleCardOpened =>
      'Scheda del ciclo attivata nella schermata Oggi.';

  @override
  String get brainSettingsStatsSection => '📊 STATISTICHE DI BRAIN';

  @override
  String get brainSettingsReportDesc =>
      'L\'IA ha prodotto qualcosa di errato o inappropriato? Segnalalo: la segnalazione resta privata su questo dispositivo.';

  @override
  String get aiReportTitle => 'Segnala una risposta dell\'IA';

  @override
  String get aiReportSubtitle =>
      'Segnala una risposta IA inesatta o inappropriata. La segnalazione resta su questo dispositivo; puoi anche inviarla tu stesso al supporto via e-mail.';

  @override
  String get aiReportReasonInaccurate => 'Inesatto';

  @override
  String get aiReportReasonInappropriate => 'Inappropriato';

  @override
  String get aiReportReasonUnhelpful => 'Non utile';

  @override
  String get aiReportReasonOther => 'Altro';

  @override
  String get aiReportNoteHint => 'Aggiungi dettagli (facoltativo)';

  @override
  String get aiReportSubmit => 'Salva segnalazione';

  @override
  String get aiReportSaved =>
      'Grazie: la segnalazione è salvata su questo dispositivo.';

  @override
  String get brainSettingsResetSection => '🗑 REIMPOSTA BRAIN';

  @override
  String get brainSettingsResetDesc =>
      'Elimina definitivamente tutte le celle di conoscenza di Brain. L\'operazione non è reversibile: procedi con attenzione.';

  @override
  String get brainSettingsResetting => 'Reimpostazione…';

  @override
  String get brainSettingsResetButton => 'Reimposta Brain';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Brain resta su questo dispositivo; l\'IA online riceve solo il testo che approvi per ogni richiesta. I suggerimenti sono informativi e non costituiscono consigli medici o di investimento.';

  @override
  String get brainSettingsDisclaimer =>
      'I suggerimenti di Brain utilizzano le informazioni disponibili nell\'app. Hanno solo scopo informativo e non costituiscono diagnosi né consigli di investimento.';

  @override
  String get brainSettingsPrivacyCard =>
      'I dati di Brain sono conservati su questo dispositivo. Qui è indicato lo stato di archiviazione, con un avviso se i dati sono temporanei. L\'IA online facoltativa invia solo il testo che approvi per ogni richiesta; la sincronizzazione cloud e le fonti esterne sono scelte separate.';

  @override
  String get brainStorageFallbackWarning =>
      'Impossibile aprire il database crittografato di Brain su questo dispositivo. Brain sta quindi utilizzando memoria temporanea: tutto ciò che viene scritto in questa sessione NON viene salvato e andrà perso alla chiusura dell\'app. Riavviare l\'app di solito risolve il problema.';

  @override
  String get brainSettingsModelLabel => 'Modello';

  @override
  String get brainSettingsTierLabel => 'Livello';

  @override
  String get brainSettingsStatusLabel => 'Stato';

  @override
  String get brainSettingsStatusLoaded => 'Caricato';

  @override
  String get brainSettingsCapabilitiesLabel => 'Funzionalità';

  @override
  String get brainTierBasic => 'Base (solo testo)';

  @override
  String get brainTierStandard => 'Standard (testo + RAG)';

  @override
  String get brainTierFull => 'Completo (multimodale)';

  @override
  String get brainTierNone => 'Nessuno';

  @override
  String get brainCapabilityGenerate => 'Generazione di testo';

  @override
  String get brainCapabilityEmbed => 'Ricerca semantica';

  @override
  String get brainCapabilityFunctionCall => 'Estrazione strutturata';

  @override
  String get brainCapabilityTranscribe => 'Trascrizione vocale';

  @override
  String get brainCapabilityVision => 'Comprensione visiva';

  @override
  String get brainSettingsCellCountEmpty =>
      'Brain non ha ancora celle di conoscenza. Inizializzalo con «Configurazione di Brain» oppure elabora la tua giornata con «Z-Report».';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count celle',
      one: '$count cella',
    );
    return 'Brain ha $_temp0 di conoscenza.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'Impossibile caricare il modello. Controlla la memoria disponibile sul dispositivo. I nuovi download richiedono una connessione, il consenso al download e una credenziale Hugging Face verificata. Puoi riprovare.';

  @override
  String get brainSettingsResetDone => 'Brain è stato reimpostato.';

  @override
  String get brainSettingsResetDialogBody =>
      'TUTTE le celle di conoscenza di Brain (profilo sanitario, obiettivi, giornate elaborate e schemi estratti) verranno eliminate definitivamente.';

  @override
  String get brainSettingsResetIrreversible =>
      'Questa operazione non può essere annullata.';

  @override
  String get brainSettingsCancel => 'Annulla';

  @override
  String get brainSetupTopBar => 'Configurazione di Brain';

  @override
  String get brainSetupTitle => 'Inizializza Brain';

  @override
  String get brainSetupSubtitle =>
      'Le informazioni che fornisci restano SUL TUO DISPOSITIVO e costruiscono il tuo Brain personale. Non vengono allegate automaticamente alle richieste di IA online: l\'IA facoltativa invia solo il testo che approvi ogni volta. Condividi quanto vuoi, è tutto facoltativo.';

  @override
  String get privacyHook3 =>
      'L\'IA online facoltativa richiede una connessione e la tua approvazione del testo esatto per ogni richiesta. L\'approvazione indica il fornitore e il modello. Gli inserimenti manuali funzionano senza IA.';

  @override
  String get brainSetupHealthSection => '🩺 PROFILO SANITARIO';

  @override
  String get brainSetupHealthDesc =>
      'Per aiutare Brain a formulare suggerimenti prudenti: ciò che aggiungi non è una diagnosi, ma solo un contesto.';

  @override
  String get brainSetupDiseasesLabel => 'Condizioni';

  @override
  String get brainSetupDiseasesHint => 'Ad es. diabete di tipo 2';

  @override
  String get brainSetupAllergiesLabel => 'Allergie';

  @override
  String get brainSetupAllergiesHint => 'Ad es. arachidi, polline';

  @override
  String get brainSetupMedicationsLabel => 'Farmaci';

  @override
  String get brainSetupMedicationsHint => 'Ad es. metformina';

  @override
  String get brainSetupSupplementsLabel => 'Integratori';

  @override
  String get brainSetupSupplementsHint => 'Ad es. vitamina D, omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 COME SONO ORA';

  @override
  String get brainSetupCurrentSelfHint =>
      'Come ti descriveresti in questo momento?';

  @override
  String get brainSetupDreamSelfSection => '✨ COME VORREI ESSERE';

  @override
  String get brainSetupDreamSelfHint => 'Chi vuoi diventare?';

  @override
  String get brainSetupGoalsSection => '🎯 OBIETTIVI';

  @override
  String get brainSetupGoalsDesc => 'Possono essere concreti o astratti.';

  @override
  String get brainSetupGoalsLabel => 'I tuoi obiettivi';

  @override
  String get brainSetupGoalsHint =>
      'Correre una maratona / Meno tempo davanti agli schermi…';

  @override
  String get brainSetupSeeding => 'Creazione di Brain…';

  @override
  String get brainSetupBuildButton => 'Crea il mio Brain';

  @override
  String get brainSetupSkipButton => 'Salta per ora';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Aggiungi almeno un\'informazione per creare Brain (una condizione, un obiettivo o «Come sono ora»).';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count informazioni',
      one: '$count informazione',
    );
    return 'Brain è stato creato con $_temp0.';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count informazioni',
      one: '$count informazione',
    );
    return 'Brain è stato creato con $_temp0. Ora è pronto a interpretare le tue giornate basandosi solo sui tuoi dati.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Non sono state trovate informazioni da aggiungere a Brain. Se vuoi, compila i campi e riprova.';

  @override
  String get brainSetupResultRoleTag => 'BRAIN · CREATO';

  @override
  String get brainSetupDisclaimer =>
      'Le informazioni che fornisci restano sul tuo dispositivo. I suggerimenti hanno solo scopo informativo e non costituiscono diagnosi né consigli di investimento.';

  @override
  String get brainSetupAddButton => 'Aggiungi';

  @override
  String get brainZReportMicFailed =>
      'Impossibile avviare il microfono: la registrazione non è iniziata e non è stato acquisito nulla. Controlla l\'autorizzazione del microfono oppure descrivi la tua giornata qui sotto.';

  @override
  String get brainZReportMicDenied =>
      'L\'accesso al microfono è stato negato, quindi la registrazione non è partita. Per consentirlo, apri Impostazioni, vai ai permessi di questa app e attiva il microfono — oppure scrivi la tua giornata qui sotto.';

  @override
  String get brainZReportMicOpenSettings => 'Apri impostazioni';

  @override
  String get brainZReportPhotoPrompt =>
      'Descrivi i cibi e le bevande che vedi in questa foto, con porzioni approssimative. Rispondi con una sola frase breve. Se non sei sicuro, dillo invece di tirare a indovinare.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Alcune foto non sono state analizzate e sono state escluse. Controlla il testo qui sopra prima di elaborarlo.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Le foto non sono state analizzate: l\'analisi delle foto non è disponibile al momento. Non sono state aggiunte al resoconto di oggi.';

  @override
  String get brainZReportAbsentValue => 'non è successo';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => 'Elabora la tua giornata con Brain';

  @override
  String get brainZReportSubtitle =>
      'La sera descrivi la tua giornata in poche frasi: Brain impara solo dai TUOI dati, che restano sul dispositivo. Se usi l\'IA online per elaborarli, viene inviato solo il testo che approvi.';

  @override
  String get brainZReportVoiceSection => '🎙 RESOCONTO VOCALE';

  @override
  String get brainZReportVoiceDesc =>
      'Avvia la registrazione, racconta la tua giornata e interrompila. Dopo la trascrizione puoi modificare il testo qui sotto, oppure scriverlo direttamente.';

  @override
  String get brainZReportFoodSection => '🍽 FOTO DEL PASTO';

  @override
  String get brainZReportFoodDesc =>
      'Fotografa i tuoi pasti: quando l\'IA è pronta, analizza automaticamente ogni scatto (tipo di cibo e porzione).';

  @override
  String get brainZReportTakePhoto => 'Scatta foto';

  @override
  String get brainZReportPickGallery => 'Scegli dalla galleria';

  @override
  String get brainZReportAutoAnalyzed =>
      'Analisi automatica quando l\'IA è pronta.';

  @override
  String get brainZReportProcessSection => '📝 ELABORA LA GIORNATA';

  @override
  String get brainZReportProcessing => 'Brain sta elaborando…';

  @override
  String get brainZReportEmptyNote =>
      'Per elaborare, descrivi prima la tua giornata in poche frasi oppure aggiungi una foto di un pasto.';

  @override
  String get brainZReportNoMetrics =>
      'Non è stato ancora possibile estrarre dati misurabili da questo resoconto.';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count misurazioni sono state elaborate',
      one: '$count misurazione è stata elaborata',
    );
    return '$_temp0 in Brain. La tua giornata ora fa parte degli schemi tra aree diverse.';
  }

  @override
  String get brainZReportResultRoleTag => 'BRAIN · ELABORATO';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Queste metriche attendono conferma (possibile doppio conteggio): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'Che cosa hai fatto oggi? Ad es. «Ho bevuto 2 litri d\'acqua, fatto 8000 passi, camminato per 30 minuti la sera…»';

  @override
  String get brainZReportTranscribing => 'Trascrizione…';

  @override
  String get brainZReportStopRecording => 'Interrompi registrazione';

  @override
  String get brainZReportStartRecording => 'Avvia registrazione';

  @override
  String get brainZReportRecordingPulse => 'Registrazione';

  @override
  String get brainZReportDisclaimer =>
      'I suggerimenti hanno solo scopo informativo e non costituiscono diagnosi né consigli di investimento.';

  @override
  String get brainCycleOptInQuestion =>
      'Vuoi monitorare le mestruazioni / il ciclo?';

  @override
  String get brainCycleOptInPrivacy =>
      'I dati restano interamente sul tuo dispositivo e non lo lasciano mai. Puoi disattivare la funzione ed eliminare tutti i dati in qualsiasi momento.';

  @override
  String get brainCycleOptInYes => 'Sì, configura';

  @override
  String get brainCycleOptInNo => 'No';

  @override
  String get brainCycleOptInSkip => 'Salta per ora';

  @override
  String get brainCycleSetupTitle => 'CONFIGURAZIONE DEL CICLO';

  @override
  String get brainCycleAvgLength => 'Durata media del ciclo';

  @override
  String get brainCycleLastPeriodStart => 'Inizio dell\'ultima mestruazione';

  @override
  String get brainCycleRegularityLabel => 'Regolarità';

  @override
  String get brainCycleStatusOptional => 'Stato (facoltativo)';

  @override
  String get brainCycleClear => 'cancella';

  @override
  String get brainCycleSaving => 'Salvataggio…';

  @override
  String get brainCycleSave => 'Salva';

  @override
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value giorni',
      one: '$value giorno',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleChange => 'modifica';

  @override
  String get brainCycleTodaysPhase => 'FASE DI OGGI';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'Ultimo test · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'valori';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'riferimento $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'Questo valore';

  @override
  String get saglikDetayStringsConsultTag => 'Parla con un medico';

  @override
  String get saglikDetayStringsRecoveryToday => 'Recupero · oggi';

  @override
  String get saglikDetayStringsFactors => 'Fattori';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'Il recupero compare qui appena sono disponibili dati su sonno, HRV o frequenza cardiaca.';

  @override
  String get saglikDetayStringsStressDailyEmpty =>
      'Ancora nessuna voce sullo stress.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'Analisi · ultima';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf prestazioni · $def alimentazione e metabolismo';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'analisi';

  @override
  String get saglikDetayStringsSeverityAlert => 'Allerta';

  @override
  String get saglikDetayStringsSeverityWarning => 'Attenzione';

  @override
  String get saglikDetayStringsSeverityNudge => 'Suggerimento';

  @override
  String get saglikDetayStringsSeverityInfo => 'Info';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'Allenamento';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'Alimentazione';

  @override
  String get saglikDetayStringsProgramMedsTab => 'Farmaci';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'Routine';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'Questa schermata mostra il tuo programma salvato. La modifica tramite chat arriverà presto.';

  @override
  String get saglikDetayStringsProgramActive => 'Attivo';

  @override
  String get saglikDetayStringsProgramPaused => 'In pausa';

  @override
  String get brainCycleEdit => 'Modifica';

  @override
  String get brainCycleLengthRow => 'Durata del ciclo';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleStatusRow => 'Stato';

  @override
  String get brainCycleRegularityRegular => 'Regolare';

  @override
  String get brainCycleRegularityIrregular => 'Irregolare';

  @override
  String get brainCycleStatusPregnancy => 'Gravidanza';

  @override
  String get brainCycleStatusBreastfeeding => 'Allattamento';

  @override
  String get brainCycleStatusBirthControl => 'Contraccezione';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopausa';

  @override
  String get brainCycleSyncAction => 'Aggiorna dai dati sanitari';

  @override
  String get brainCycleSyncDialogTitle =>
      'Aggiornare la data di riferimento del ciclo?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'I dati sanitari indicano il $date come inizio dell\'ultima mestruazione. Aggiornare la data di riferimento del ciclo a questa data?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Aggiorna';

  @override
  String get brainCycleSyncDialogCancel => 'Annulla';

  @override
  String get brainCycleSyncNoData =>
      'Nessuna mestruazione registrata nei dati sanitari.';

  @override
  String get brainCycleSyncDenied =>
      'Autorizzazione negata. Attiva l\'accesso nelle impostazioni di Salute per sincronizzare.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Legge direttamente da Apple Health / Health Connect. Nulla lascia il tuo dispositivo.';

  @override
  String get brainMoodErrorRead =>
      'Impossibile leggere i dati al momento. Sono al sicuro sul tuo dispositivo.';

  @override
  String get brainMoodRetry => 'Riprova';

  @override
  String get brainMoodTodayLabel => 'OGGI';

  @override
  String get brainMoodEditLink => 'modifica';

  @override
  String get brainMoodRow => 'Il tuo umore';

  @override
  String get brainEnergyRow => 'Energia';

  @override
  String get brainMoodFormTitle => 'COME STAI OGGI?';

  @override
  String get brainMoodLabel => 'Umore';

  @override
  String get brainMoodFactorsLabel => 'Fattori che influiscono';

  @override
  String get brainMoodFactorsHide => 'nascondi';

  @override
  String get brainMoodFactorsAdd => 'aggiungi';

  @override
  String get brainMoodSaving => 'Salvataggio…';

  @override
  String get brainMoodSave => 'Salva';

  @override
  String get brainMoodHistoryDisconnected =>
      'Impossibile connettersi. I dati sono al sicuro sul tuo dispositivo.';

  @override
  String get brainMoodHistoryEmpty =>
      'Non hai ancora registrato l\'umore. Aggiungi la prima registrazione.';

  @override
  String get brainMoodHistoryLast30 => 'Ultimi 30 giorni';

  @override
  String get brainMoodHistorySubtitle =>
      'Il tuo umore giorno per giorno. Più alto = migliore.';

  @override
  String get brainMoodHistoryRecentEntries => 'REGISTRAZIONI RECENTI';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · energia $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Serie attuale';

  @override
  String get brainStreakLongest => 'Più lunga';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'Ricomincia: il tuo record è di $_temp0 💪';
  }

  @override
  String get brainStreakOneDay => '1 giorno';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0';
  }

  @override
  String get brainStreakFreezeActive =>
      'Congelamento attivo: la tua serie è protetta';

  @override
  String get brainStreakHeatmapEmpty =>
      'Ancora nessun dato. Completa la tua prima giornata.';

  @override
  String get brainStreakLegendCompleted => 'completato';

  @override
  String get brainStreakLegendSkipped => 'saltato';

  @override
  String get brainStreakLegendMissed => 'mancato';

  @override
  String get brainStreakBadgeDay => 'giorni';

  @override
  String get brainDomainAddAction => '+ Aggiungi';

  @override
  String get brainDomainTodayLabel => 'OGGI';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Ancora nessun riepilogo per oggi. Si compilerà nel corso della giornata.';

  @override
  String get educationAreaTitle => 'Aree · Formazione';

  @override
  String get educationPillToday => 'Oggi';

  @override
  String get educationPillCourses => 'Corsi';

  @override
  String get educationPillBooks => 'Libri';

  @override
  String get educationCoursesEmpty => 'Non hai ancora aggiunto corsi.';

  @override
  String get educationBooksEmpty => 'Non hai ancora aggiunto libri.';

  @override
  String get lifeDailySummaryTitle => 'Riepilogo giornaliero';

  @override
  String get domainContentEmptyDefault =>
      'Ancora nessun dato. Aggiungi la prima registrazione.';

  @override
  String get healthRoleCoach => 'COACH';

  @override
  String get brainMetricWater => 'Acqua';

  @override
  String get brainMetricSleep => 'Sonno';

  @override
  String get brainMetricSteps => 'Passi';

  @override
  String get brainMetricMood => 'Umore';

  @override
  String get brainMetricWorkout => 'Allenamento';

  @override
  String get brainMetricWeight => 'Peso';

  @override
  String get brainMetricCaffeine => 'Caffeina';

  @override
  String get brainMetricScreenTime => 'Tempo davanti allo schermo';

  @override
  String get brainMetricMeditation => 'Meditazione';

  @override
  String get brainMetricReading => 'Lettura';

  @override
  String get brainMetricGratitude => 'Gratitudine';

  @override
  String get brainMetricEnergy => 'Energia';

  @override
  String get brainMetricCyclePhase => 'Fase del ciclo';

  @override
  String get brainMetricCalories => 'Calorie';

  @override
  String get brainMetricAnxiety => 'Ansia';

  @override
  String get brainMetricHeight => 'Altezza';

  @override
  String get brainMetricSpending => 'Spese';

  @override
  String get mcpApproveUnnamed =>
      'Alcuni dati non vengono condivisi: non è certo che li abbia inseriti tu, oppure l\'app non ha un nome per loro nella tua lingua.';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Piano';

  @override
  String get educationPillReview => 'Revisione';

  @override
  String get educationAddTaskTemplateChip => 'Aggiungi attività / modello';

  @override
  String get educationHubSheetTitle =>
      'Formazione · Aggiungi attività / modello';

  @override
  String get educationHubSheetSubtitle =>
      'Attività rapida, modello pronto o strumenti avanzati.';

  @override
  String get educationSectionQuickAdd => 'AGGIUNTA RAPIDA';

  @override
  String get educationHubNewTaskTitle => 'Nuova attività';

  @override
  String get educationHubNewTaskSub => 'Aggiungi corso, libro o compito';

  @override
  String get educationHubNewBookTitle => 'Nuovo libro';

  @override
  String get educationHubNewBookSub => 'Aggiungi alla lista di lettura';

  @override
  String get educationSectionStudyTemplates => 'MODELLI DI STUDIO';

  @override
  String get educationHubPomodoroVariantsTitle => 'Varianti Pomodoro';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Classico 25/5, 52/17, 90 min · 5 varianti';

  @override
  String get educationHubStudyTechniquesTitle => 'Tecniche di studio';

  @override
  String get educationHubStudyTechniquesSub =>
      'Ripetizione dilazionata, richiamo attivo, Feynman';

  @override
  String get educationSectionAdvancedTools => 'STRUMENTI AVANZATI';

  @override
  String get educationHubWeeklyPlanningTitle => 'Pianificazione settimanale';

  @override
  String get educationHubWeeklyPlanningSub =>
      'Obiettivi di studio settimanali per corso';

  @override
  String get educationHubWeeklyReviewTitle => 'Revisione settimanale';

  @override
  String get educationHubWeeklyReviewSub =>
      'Confronta il tempo di studio registrato con il piano settimanale';

  @override
  String get educationHubRoutineTemplatesTitle => 'Modelli di routine';

  @override
  String get educationHubRoutineTemplatesSub => 'Blocchi di studio mattutini';

  @override
  String get educationHubHistoryTitle => 'Cronologia';

  @override
  String get educationHubHistorySub => 'Cronologia dello studio registrato';

  @override
  String get educationHeroThisWeek => 'QUESTA SETTIMANA';

  @override
  String get educationHeroStudyLabel => 'di studio';

  @override
  String get educationPomodoroAppBar => 'Formazione · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuti rimanenti',
      one: '$minutes minuto rimanente',
    );
    return 'Sessione $session · $_temp0.';
  }

  @override
  String get educationPomodoroFocusMode => 'modalità concentrazione';

  @override
  String get educationPomodoroShortBreak => 'pausa breve';

  @override
  String get educationPomodoroLongBreak => 'pausa lunga';

  @override
  String get educationPomodoroPause => 'Pausa';

  @override
  String get educationPomodoroResume => 'Riprendi';

  @override
  String get educationPomodoroBreak => 'Intervallo';

  @override
  String get educationPomodoroReset => 'Reimposta';

  @override
  String get educationPomodoroTodaySessions =>
      'Registrazioni di studio di oggi';

  @override
  String get educationPomodoroTodayTotalFocus => 'Tempo di studio oggi';

  @override
  String get educationHistoryAppBar => 'Formazione · Cronologia';

  @override
  String get educationHistoryStudyHistory => 'CRONOLOGIA DELLO STUDIO';

  @override
  String get educationHistorySubtitle => 'Costanza e settimane recenti.';

  @override
  String get educationHistoryEmpty =>
      'Nessun tempo di studio registrato. Le sessioni Pomodoro completate e le registrazioni di studio che inserisci formeranno qui la tua cronologia.';

  @override
  String get educationHistoryRecentWeeks => 'SETTIMANE RECENTI';

  @override
  String get educationHistoryThisWeek => 'Questa settimana';

  @override
  String get educationHistoryLastWeek => 'Settimana scorsa';

  @override
  String get educationHistoryTwoWeeksAgo => '2 settimane fa';

  @override
  String get educationHistoryThreeWeeksAgo => '3 settimane fa';

  @override
  String get educationHistoryConsistencyHeatmap => 'Mappa della costanza';

  @override
  String get educationHistoryLast90Days => 'Ultimi 90 giorni';

  @override
  String get educationRoutineEditorAppBar => 'Formazione · Modifica orario';

  @override
  String get educationRoutineEditorNoBlocks =>
      'Nessun blocco per questo giorno';

  @override
  String get educationRoutineEditorAddBlock => 'Aggiungi blocco';

  @override
  String get educationRoutineEditorNewBlock => 'NUOVO BLOCCO';

  @override
  String get educationRoutineEditorAddStudyBlock =>
      'Aggiungi un blocco di studio';

  @override
  String get educationRoutineEditorTitleHint =>
      'Titolo (ad es. Studio mattutino)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Inizio: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Fine: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Materia (facoltativa)';

  @override
  String get educationTaskDetailTitleFallback => 'Attività';

  @override
  String get educationTaskDetailNotFound => 'Attività non trovata.';

  @override
  String get educationTaskDetailNoEstimate => 'Nessuna stima';

  @override
  String get educationTaskDetailCompleted => 'Completato';

  @override
  String get educationTaskDetailInProgress => 'In corso';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return '$minutes min di lavoro oggi';
  }

  @override
  String get educationTaskDetailProgress => 'AVANZAMENTO';

  @override
  String get educationTaskDetailAddSession => 'AGGIUNGI SESSIONE DI STUDIO';

  @override
  String get educationTaskDetailMinutesHint => 'Minuti';

  @override
  String get educationTaskDetailAddSessionButton => 'Aggiungi sessione';

  @override
  String get educationTaskDetailMarkCompleted => 'Segna come completato';

  @override
  String get educationTaskDetailTaskCompleted => 'Attività completata';

  @override
  String get educationTaskDetailTodayActivity => 'ATTIVITÀ DI OGGI';

  @override
  String get saglikStringsSleepDetail => 'Dettagli del sonno';

  @override
  String get saglikStringsWeek => 'Settimana';

  @override
  String get saglikStringsMonth => 'Mese';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ultime $days notti',
      one: 'Ultima notte',
    );
    return '$_temp0 · media';
  }

  @override
  String get saglikStringsSleepBest => 'Migliore';

  @override
  String get saglikStringsSleepShortest => 'Più breve';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ultime $days notti',
      one: 'Ultima notte',
    );
    return '$_temp0';
  }

  @override
  String get saglikStringsSleepTarget7 => 'obiettivo 7 h';

  @override
  String get saglikStringsLastNight => 'Ieri notte';

  @override
  String get saglikStringsSleepTotal => 'Tempo di sonno';

  @override
  String get saglikStringsSleepInBed => 'A letto';

  @override
  String get saglikStringsSleepScore => 'Punteggio del sonno';

  @override
  String get saglikStringsSleepScoreHow =>
      'Quanto hai dormito e, se è noto, per quanta parte del tempo a letto hai dormito. Ogni notte conta da sola.';

  @override
  String get saglikStringsSleepAwake => 'Sveglio';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'Ultima registrazione · $day/$month';
  }

  @override
  String get saglikStringsSleepEfficiency => 'Efficienza';

  @override
  String get saglikStringsSleepEmpty =>
      'Ancora nessuna registrazione del sonno. Puoi dirlo alla chat.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'Il tuo sonno medio in questo periodo è inferiore del $pct% rispetto al tuo obiettivo.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'La media delle $nights notti registrate è',
      one: 'La $nights notte registrata è',
    );
    return '$_temp0 pari o superiore al tuo obiettivo.';
  }

  @override
  String get saglikStringsHourUnit => 'h';

  @override
  String get saglikStringsMinUnit => 'min';

  @override
  String get saglikStringsNoData => 'Ancora nessun dato.';

  @override
  String get saglikStringsStressFactors => 'Fattori';

  @override
  String get saglikStringsStressNoInputsNote =>
      'Il punteggio usa solo i dati del tuo dispositivo e le tue registrazioni; i fattori mancanti vengono contati con un valore predefinito.';

  @override
  String get saglikStringsMedsTaken => 'Preso';

  @override
  String get saglikStringsMedsPending => 'In attesa';

  @override
  String get saglikStringsMedsEmpty =>
      'Nessun piano di farmaci o integratori per oggi.';

  @override
  String get saglikStringsMealsEmpty => 'Nessun piano pasti per oggi.';

  @override
  String get saglikStringsWaterToday => 'Acqua · oggi';

  @override
  String get saglikStringsWaterEmpty =>
      'Ancora nessuna registrazione di acqua per oggi.';

  @override
  String get saglikStringsWaterLogs => 'Registrazioni di oggi';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'Obiettivo $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => 'Oggi è un giorno di riposo.';

  @override
  String get saglikStringsProgramToday => 'Programma di oggi';

  @override
  String get saglikStringsCardioEmpty => 'Nessun piano cardio per oggi.';

  @override
  String get saglikStringsStretchEmpty =>
      'Nessun piano di stretching per oggi.';

  @override
  String get saglikStringsDone => 'Fatto';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes min di lavoro';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% salvato';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Formazione · Misurazione';

  @override
  String get educationTrackerDetailNotFound => 'Misurazione non trovata.';

  @override
  String get educationTrackerDetailCurrentProgress => 'AVANZAMENTO ATTUALE';

  @override
  String get educationTrackerDetailThisWeek => 'Questa settimana';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuti',
      one: '$minutes minuto',
    );
    return '$_temp0 sotto l\'obiettivo';
  }

  @override
  String get educationTrackerDetailOnPlan => 'In linea con il piano';

  @override
  String get educationTrackerDetailGoals => 'OBIETTIVI';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Obiettivo settimanale';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Obiettivo mensile';

  @override
  String get educationTrackerDetailDeadline => 'Scadenza';

  @override
  String get educationTrackerDetailHealthScore =>
      'PUNTEGGIO DI STATO DELLA MISURAZIONE';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Punteggio: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat =>
      '• Sembra andare tutto benissimo!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Punteggio: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Registrazioni costanti...';

  @override
  String get educationTrackerDetailForecast => 'PREVISIONE A LUNGO TERMINE';

  @override
  String get educationTrackerDetailForecastLocked =>
      'Al ritmo attuale (media di 140 min/settimana), raggiungerai circa il 78% dell\'obiettivo annuale.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Suggerimento per adattare l\'obiettivo';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Stai superando il tuo obiettivo settimanale ($percent%)! Vuoi aumentarlo del 10%?';
  }

  @override
  String get educationTrackerDetailApply => 'Applica';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Aggiungi al piano di domani (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Aggiungi al pacchetto settimanale';

  @override
  String get educationWeeklyReviewAppBar =>
      'Formazione · Revisione settimanale';

  @override
  String get educationWeeklyReviewExporting => 'Esportazione del resoconto...';

  @override
  String get educationWeeklyReviewThisWeek => 'QUESTA SETTIMANA';

  @override
  String get educationWeeklyReviewSubtitle => 'I tuoi risultati settimanali.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'RISULTATI SETTIMANALI';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours di studio';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Questa settimana hai completato il $score% dei tuoi obiettivi.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'PER MATERIA';

  @override
  String get educationWeeklyReviewAiCoachTag => 'COACH IA · PROSSIMA SETTIMANA';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Adatta automaticamente gli obiettivi';

  @override
  String get educationAnalyticsAppBar => 'Formazione · Analisi';

  @override
  String get educationAnalyticsSubtitle => 'La mappa dei tuoi 30 giorni.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Ore totali';

  @override
  String get educationAnalyticsKpiActiveDays => 'Giorni attivi';

  @override
  String get educationAnalyticsKpiStreak => 'Serie';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Concentrazione %';

  @override
  String get educationAnalyticsDailyHours => 'ULTIMI 30 GIORNI · ORE AL GIORNO';

  @override
  String get educationAnalyticsLegendLow => 'basso';

  @override
  String get educationAnalyticsLegendHigh => 'alto';

  @override
  String get educationAnalyticsLegendToday => 'oggi';

  @override
  String get educationAnalyticsFocusByHour =>
      'INTENSITÀ DI CONCENTRAZIONE PER ORA';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'DISTRIBUZIONE PER MATERIA';

  @override
  String get educationAnalyticsFootnote =>
      'La concentrazione % considera le interruzioni durante il Pomodoro e l\'uso del telefono. L\'intensità oraria si basa sugli ultimi 90 giorni.';

  @override
  String get educationWeeklyPlanAppBar => 'Formazione · Piano settimanale';

  @override
  String get educationWeeklyPlanGoalLabel => 'OBIETTIVO SETTIMANALE';

  @override
  String get educationWeeklyPlanSetGoal => 'Imposta il tuo obiettivo.';

  @override
  String get educationWeeklyPlanTotalHours => 'Ore settimanali totali';

  @override
  String get educationWeeklyPlanAllocate => 'DISTRIBUISCI IL TEMPO';

  @override
  String get educationWeeklyPlanDistribute =>
      'Distribuisci le ore del tuo obiettivo tra i corsi attivi.';

  @override
  String get educationWeeklyPlanNoCourses => 'Nessun corso da pianificare.';

  @override
  String get educationWeeklyPlanSave => 'Salva piano settimanale';

  @override
  String get educationWeeklyPlanSaved => 'Piano salvato!';

  @override
  String get financePillToday => 'Oggi';

  @override
  String get financePillPortfolio => 'Portafoglio';

  @override
  String get financePillBudget => 'Budget';

  @override
  String get financePillGoals => 'Obiettivi';

  @override
  String get financePillSubscriptions => 'Abbonamenti';

  @override
  String get financePillNews => 'Notizie';

  @override
  String get financeTopBarHome => 'Aree · Finanze';

  @override
  String get financeTopBarPortfolio => 'Finanze · Portafoglio';

  @override
  String get financeTopBarBudget => 'Finanze · Budget';

  @override
  String get financeTopBarGoals => 'Finanze · Obiettivi';

  @override
  String get financeTopBarNews => 'Finanze · Notizie';

  @override
  String get financeTopBarNewEntry => 'Finanze · Nuova transazione';

  @override
  String get financeRoleTagFinance => 'FINANZE';

  @override
  String get financeRoleTagPlanner => 'PIANIFICAZIONE';

  @override
  String get financeRoleTagGuide => 'GUIDA';

  @override
  String get financeRoleTagCommentator => 'ANALISI';

  @override
  String get financeAddTransactionTemplateChip =>
      'Aggiungi transazione / modello';

  @override
  String get financeHubSheetTitle => 'Finanze · Aggiungi transazione / modello';

  @override
  String get financeHubSheetSubtitle =>
      'Transazione rapida, modello finanziario pronto o gestione.';

  @override
  String get financeSectionQuickTransaction => 'TRANSAZIONE RAPIDA';

  @override
  String get financeHubQuickEntryTitle =>
      'Inserimento rapido di una transazione';

  @override
  String get financeHubQuickEntrySub =>
      'Entrata, spesa, trasferimento · in un solo modulo';

  @override
  String get financeSectionFinanceTemplates => 'MODELLI FINANZIARI';

  @override
  String get financeHubBudgetSystemsTitle => 'Sistemi di budget';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, a base zero, a buste · 4 sistemi';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Strategie di investimento';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Piani di rimborso dei debiti';

  @override
  String get financeHubDebtPlansSub => 'Palla di neve, valanga, consolidamento';

  @override
  String get financeSectionManagement => 'GESTIONE';

  @override
  String get financeHubPortfolioMgmtTitle => 'Gestione del portafoglio';

  @override
  String get financeHubPortfolioMgmtSub => 'Ripartizione degli investimenti';

  @override
  String get financeHubBudgetSub => 'Limiti per categoria';

  @override
  String get financeHubGoalsSub => 'Fondo di emergenza, casa, vacanze';

  @override
  String get financeHubSubscriptionsSub => 'Visualizza attivi e inutilizzati';

  @override
  String get financeHubNewsSub => 'Mercato e portafoglio';

  @override
  String get financeHubRulesTitle => 'Regole automatiche per le categorie';

  @override
  String get financeHubRulesSub => 'Esercente → categoria';

  @override
  String get financeHeroNetWorthLabel => 'PATRIMONIO NETTO';

  @override
  String get financeEntryAddIncomeTitle => 'Aggiungi entrata';

  @override
  String get financeEntryAddExpenseTitle => 'Aggiungi spesa';

  @override
  String get financeEntryAddSavingsTitle => 'Aggiungi risparmio';

  @override
  String get financeEntryDefaultTitle => 'Finanze';

  @override
  String get financeEntryNounIncome => 'Entrata';

  @override
  String get financeEntryNounExpense => 'Spesa';

  @override
  String get financeEntryNounSavings => 'Risparmi';

  @override
  String get financeEntryNounRecord => 'Registrazione';

  @override
  String get financeEntryTodaysTotal => 'Totale di oggi';

  @override
  String get financeEntryAmountLabel => 'IMPORTO';

  @override
  String get financeEntryCategoryLabel => 'CATEGORIA';

  @override
  String get financeEntryTargetInvestmentLabel =>
      'INVESTIMENTO DI DESTINAZIONE';

  @override
  String get financeEntryNoteHint => 'Nota (facoltativa)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Salva $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'REGISTRAZIONI DI OGGI: $noun';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Inserisci un importo valido';

  @override
  String get financeQuickSaveButton => 'Salva transazione';

  @override
  String get financeQuickSegmentExpense => 'Spesa';

  @override
  String get financeQuickSegmentIncome => 'Entrata';

  @override
  String get financeQuickSegmentTransfer => 'Trasferimento';

  @override
  String get financeQuickFieldDescription => 'Descrizione';

  @override
  String get financeQuickFieldDate => 'Data';

  @override
  String get financeQuickFieldAccount => 'Conto';

  @override
  String get financeQuickFieldTag => 'Etichetta';

  @override
  String get financeQuickAddTagPlaceholder => '+ aggiungi etichetta';

  @override
  String get financeQuickCategoryLabel => 'CATEGORIA';

  @override
  String get financeCategoryGroceries => 'Spesa alimentare';

  @override
  String get financeCategoryFood => 'Alimentazione';

  @override
  String get financeCategoryTransport => 'Trasporti';

  @override
  String get financeCategoryBills => 'Bollette';

  @override
  String get financeCategoryHealth => 'Salute';

  @override
  String get financeCategoryEntertainment => 'Svago';

  @override
  String get financeCategoryEducation => 'Formazione';

  @override
  String get financeCategoryOther => 'Altro';

  @override
  String get financeQuickAiCategorized =>
      'Ho assegnato la categoria «Spesa alimentare».';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Luogo + importo + orario → corrisponde allo schema di spesa Migros. Se è errato, modificalo qui sotto.';

  @override
  String get financeBudgetSectionCategories => 'CATEGORIE';

  @override
  String get financeBudgetSectionFixedExpenses => 'SPESE FISSE (automatiche)';

  @override
  String get financeRulesBackLabel => 'Finanze';

  @override
  String get financeRulesNewRuleLink => '+ Nuova regola';

  @override
  String get financeRulesHeroTitle => 'Regole automatiche\nper le categorie.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'REGOLE AUTOMATICHE · $count ATTIVE';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '«Quando arriva una transazione, queste regole vengono controllate in ordine; viene assegnata la prima categoria corrispondente.»';

  @override
  String get financeRulesStatActive => 'regole attive';

  @override
  String get financeRulesStatTotal => 'regole totali';

  @override
  String get financeRulesStatAccuracy => 'tasso di precisione';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Regola «$name» eliminata';
  }

  @override
  String get financeRulesFooterNote =>
      'Le regole vengono eseguite in ordine: vince la prima corrispondenza. Le nuove transazioni vengono categorizzate automaticamente; puoi sempre modificare la categoria a mano.';

  @override
  String get financeRulesDismissDelete => 'Elimina';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'priorità $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '«Ancora nessuna regola. Aggiungine una per categorizzare automaticamente le transazioni future.»';

  @override
  String get financeRulesCreateFirstButton => '+ Crea la prima regola';

  @override
  String get financeRulesEditorTitle => 'Nuova regola.';

  @override
  String get financeRulesEditorSubtitle =>
      '«Scrivi una condizione e scegli la categoria di destinazione. La proverò sulla prima transazione.»';

  @override
  String get financeRulesEditorIfLabel => 'SE';

  @override
  String get financeRulesFieldDescription => 'descrizione';

  @override
  String get financeRulesFieldAmount => 'importo';

  @override
  String get financeRulesFieldAccount => 'conto';

  @override
  String get financeRulesContainsLabel => 'CONTIENE';

  @override
  String get financeRulesValueHint => 'starbucks, caffetteria';

  @override
  String get financeRulesAssignCategoryLabel => 'ASSEGNA CATEGORIA';

  @override
  String get financeRulesCategoryHint => 'caffetterie';

  @override
  String get financeRulesApplyNote =>
      '«Da ora, le transazioni che corrispondono a questa regola vengono categorizzate automaticamente quando le aggiungi. Quelle esistenti conservano la categoria attuale.»';

  @override
  String get financeRulesCancelButton => 'Annulla';

  @override
  String get financeRulesSaveButton => 'Salva regola';

  @override
  String get financeGoalsSectionActive => 'OBIETTIVI ATTIVI';

  @override
  String get financeGoalsSectionCompleted => 'COMPLETATI';

  @override
  String get financeGoalsHeaderLabel => 'AVANZAMENTO TOTALE DEGLI OBIETTIVI';

  @override
  String get financeNewsSectionMarketSummary => 'RIEPILOGO DEL MERCATO';

  @override
  String get financeNewsHeroTitle => 'Le notizie di oggi.';

  @override
  String get financeNewsEmptyState => 'Nessuna notizia.';

  @override
  String get financeNewsSentimentPositive => 'Rialzista';

  @override
  String get financeNewsSentimentNegative => 'Ribassista';

  @override
  String get financeNewsSentimentNeutral => 'Neutrale';

  @override
  String get financePortfolioSectionAllocation => 'RIPARTIZIONE';

  @override
  String get financePortfolioSectionHoldings => 'POSIZIONI';

  @override
  String get financePortfolioSectionMonthlySummary => 'RIEPILOGO MENSILE';

  @override
  String get financePortfolioNetWorthLabel => 'PATRIMONIO NETTO';

  @override
  String get financePortfolioLast30Days => 'ultimi 30 giorni';

  @override
  String get financeSubsBackLabel => 'Finanze';

  @override
  String get financeSubsAddButton => '+ Aggiungi abbonamento';

  @override
  String get financeSubsCancelBothLink => 'Annulla entrambi →';

  @override
  String get financeSubsFooterNote =>
      'I dati di utilizzo vengono calcolati dagli estratti conto salvati e dalla frequenza con cui apri l\'app.';

  @override
  String get financeSubsUnusedBadge => 'Inutilizzato';

  @override
  String get healthTopBarLabel => 'Aree · Salute';

  @override
  String get healthPillToday => 'Oggi';

  @override
  String get healthPillTraining => 'Allenamento';

  @override
  String get healthPillNutrition => 'Alimentazione';

  @override
  String get healthPillSleep => 'Sonno';

  @override
  String get healthPillStress => 'Stress';

  @override
  String get healthPillMedication => 'Farmaci';

  @override
  String get healthPillMeasurement => 'Misurazione';

  @override
  String get healthPillBloodwork => 'Analisi del sangue';

  @override
  String get healthAddRoutineLog => 'Aggiungi routine / registrazione';

  @override
  String get healthStressNowLevel => 'LIVELLO DI STRESS ATTUALE';

  @override
  String get healthStressCalm => 'Calmo';

  @override
  String get healthStressVeryHigh => 'Molto alto';

  @override
  String get healthStressSaveNow => 'Registra ora';

  @override
  String get healthLast24Hours => 'ULTIME 24 ORE';

  @override
  String get healthStressLevelLabel => 'Livello di stress';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Stress $level/10 salvato';
  }

  @override
  String get healthNewMeasurement => 'NUOVA MISURAZIONE';

  @override
  String get healthMeasurementType => 'Tipo di misurazione';

  @override
  String get healthMeasureWeight => 'Peso (kg)';

  @override
  String get healthMeasureBodyFat => 'Grasso corporeo (%)';

  @override
  String get healthMeasureWaist => 'Vita (cm)';

  @override
  String get healthMeasureHip => 'Fianchi (cm)';

  @override
  String get healthMeasureChest => 'Torace (cm)';

  @override
  String get healthMeasureArm => 'Braccio (cm)';

  @override
  String get healthValueLabel => 'Valore';

  @override
  String get healthValueHintExample => 'Ad es. 75,5';

  @override
  String get healthSaveButton => 'Salva';

  @override
  String get healthRecentMeasurements => 'MISURAZIONI RECENTI';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value salvato';
  }

  @override
  String get healthHubSheetTitle => 'Salute · Aggiungi routine / registrazione';

  @override
  String get healthHubSheetSubtitle =>
      'Scegli una registrazione rapida, un modello pronto o il centro di gestione.';

  @override
  String get healthQuickLog => 'REGISTRAZIONE RAPIDA';

  @override
  String get healthAddActivity => 'Aggiungi attività';

  @override
  String get healthAddActivitySub =>
      'Allenamento, pasto, misurazione: in un solo modulo';

  @override
  String get healthReadyTemplates => 'MODELLI PRONTI';

  @override
  String get healthWorkoutPrograms => 'Programmi di allenamento';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programmi';

  @override
  String get healthNutritionPlans => 'Piani alimentari';

  @override
  String get healthNutritionPlansSub =>
      'Mediterranea, chetogenica, IF, definizione/massa · 9 piani';

  @override
  String get healthHubMedsTitle => 'Farmaci';

  @override
  String get healthHubMedsSub => 'Registra cosa assumi e quando';

  @override
  String get healthHubStretchTitle => 'Programma di stretching';

  @override
  String get healthHubStretchSub => 'Routine di mobilità, passo dopo passo';

  @override
  String get healthSupplementStacks => 'Combinazioni di integratori';

  @override
  String get healthSupplementStacksSub =>
      'Mattino, sera, prima dell\'allenamento · 8 combinazioni';

  @override
  String get healthManagement => 'GESTIONE';

  @override
  String get healthTrainingManagementMenu => 'Gestione degli allenamenti';

  @override
  String get healthTrainingManagementMenuSub => 'Piano, serie, progressi';

  @override
  String get healthNutritionManagementMenu => 'Gestione dell\'alimentazione';

  @override
  String get healthNutritionManagementMenuSub =>
      'Obiettivi dei macronutrienti, modello di pasto';

  @override
  String get healthMedsSupplementMenu => 'Farmaci e integratori';

  @override
  String get healthMedsSupplementMenuSub => 'Schema di assunzione attivo';

  @override
  String get healthRoutinesMenu => 'Routine';

  @override
  String get healthRoutinesMenuSub => 'Protocollo mattutino/serale';

  @override
  String get healthTimelineMenu => 'Cronologia della salute';

  @override
  String get healthTimelineMenuSub => 'Eventi, traguardi';

  @override
  String get healthRecoveryMenu => 'Analisi del recupero';

  @override
  String get healthRecoveryMenuSub => 'HRV, sonno, carico di stress';

  @override
  String get healthStressAnalyticsMenu => 'Analisi dello stress';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frequenza';

  @override
  String get healthIntegrationsMenu => 'Integrazioni per la salute';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Correlazioni, risultati e informazioni sulle carenze';

  @override
  String get healthBiologyMenu => 'Biologia e parametri vitali';

  @override
  String get healthBiologyMenuSub =>
      'Andamento dei parametri vitali, esami del sangue e nutrienti';

  @override
  String get healthBodyMenu => 'Misure corporee';

  @override
  String get healthBodyMenuSub => 'Vita, fianchi, torace e braccio';

  @override
  String get healthBloodworkMenu => 'Analisi del sangue';

  @override
  String get healthBloodworkMenuSub =>
      'Parametri, intervalli di riferimento e andamento';

  @override
  String get healthWellnessScoreMenu => 'Punteggio di benessere';

  @override
  String get healthWellnessScoreMenuSub =>
      'Prontezza giornaliera e dettaglio per area';

  @override
  String get healthReadinessLabel => 'PRONTEZZA';

  @override
  String get healthStringsHealthTitle => 'Salute';

  @override
  String get healthStringsHealthReadiness => 'Prontezza · oggi';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'Affidabilità $pct%';
  }

  @override
  String get healthStringsHealthNoScore =>
      'Ancora nessun punteggio. Viene calcolato man mano che si accumulano i dati.';

  @override
  String get healthStringsAreaTraining => 'Allenamento';

  @override
  String get healthStringsAreaTrainingSub => 'Sessioni e composizione corporea';

  @override
  String get healthStringsAreaNutrition => 'Alimentazione';

  @override
  String get healthStringsAreaNutritionSub => 'Pasti e macro';

  @override
  String get healthStringsAreaHydration => 'Idratazione';

  @override
  String get healthStringsAreaHydrationSub => 'Acqua di oggi e obiettivo';

  @override
  String get healthStringsAreaSleep => 'Sonno';

  @override
  String get healthStringsAreaSleepSub => 'Durata e regolarità';

  @override
  String get healthStringsAreaMeds => 'Farmaci';

  @override
  String get healthStringsAreaMedsSub => 'Programma di oggi';

  @override
  String get healthStringsAreaBiology => 'Biologia e parametri vitali';

  @override
  String get healthStringsAreaBiologySub =>
      'Frequenza cardiaca, pressione, ossigeno';

  @override
  String get healthStringsAreaBloodwork => 'Esami del sangue';

  @override
  String get healthStringsAreaBloodworkSub => 'Marcatori e pannelli';

  @override
  String get healthStringsAreaBody => 'Misure corporee';

  @override
  String get healthStringsAreaBodySub => 'Peso, grasso, circonferenze';

  @override
  String get healthStringsAreaStress => 'Stress e mente';

  @override
  String get healthStringsAreaStressSub => 'Livello di stress e respirazione';

  @override
  String get healthStringsAreaChronic => 'Monitoraggio continuativo';

  @override
  String get healthStringsAreaChronicSub =>
      'Farmaci, misurazioni ed esami in un unico posto';

  @override
  String get healthStringsAreaTimeline => 'Cronologia';

  @override
  String get healthStringsAreaTimelineSub => 'Flusso degli eventi di salute';

  @override
  String get healthStringsAreaHealthAnalytics => 'Analisi della salute';

  @override
  String get healthStringsAreaHealthAnalyticsSub =>
      'Tendenze e analisi dettagliata';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessioni',
      one: '$n sessione',
    );
    return '$_temp0';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n attivi';
  }

  @override
  String get healthStringsLoading => 'Caricamento';

  @override
  String get healthStringsLoadError => 'Impossibile caricare i dati.';

  @override
  String get healthStringsSeeAll => 'Tutte le misurazioni';

  @override
  String get healthStringsBloodworkLink => 'Esami del sangue';

  @override
  String get healthMetricMovement => 'Movimento';

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGIA E PARAMETRI VITALI';

  @override
  String get healthVitalTrendsTitle =>
      'Andamento dei parametri vitali ed esami.';

  @override
  String get healthVitalTrendsHeader => 'ANDAMENTO DEI PARAMETRI VITALI';

  @override
  String get healthBloodPanelHeader => 'ESAMI DEL SANGUE';

  @override
  String get healthLastBloodPanel => 'Ultimi esami del sangue';

  @override
  String get healthNutrientPanelHeader => 'PROFILO DEI NUTRIENTI';

  @override
  String get healthRecordsHeader => 'DATI SANITARI';

  @override
  String get healthAllergies => 'Allergie';

  @override
  String get healthNotRecorded => 'Non registrato';

  @override
  String get healthVitalHeartRate => 'Frequenza cardiaca';

  @override
  String get healthVitalBloodOxygen => 'Ossigeno nel sangue';

  @override
  String get healthVitalBodyTemp => 'Temperatura corporea';

  @override
  String get healthVitalBloodGlucose => 'Glicemia';

  @override
  String get healthBodyTopBarLabel => 'Salute · Corpo';

  @override
  String get healthBodyTrackingTitle => 'Monitoraggio del corpo.';

  @override
  String get healthWeightTrend90d => 'ANDAMENTO DEL PESO · 90 GIORNI';

  @override
  String get healthLast5Measurements => 'ULTIME 5 MISURAZIONI';

  @override
  String get healthNewMeasurementButton => '+ Nuova misurazione';

  @override
  String get healthFromSmartScale => 'Importa dalla bilancia intelligente';

  @override
  String get healthNutritionTopBarLabel => 'Salute · Alimentazione';

  @override
  String get healthDailyNutritionHeader => 'ALIMENTAZIONE GIORNALIERA';

  @override
  String get healthTodaysBalanceTitle => 'Il bilancio di oggi.';

  @override
  String get healthMealTimelineHeader => 'CRONOLOGIA DEI PASTI';

  @override
  String get healthLowProteinWarning =>
      'Apporto proteico basso: potresti valutare un frullato proteico.';

  @override
  String get healthMacroCalories => 'Calorie';

  @override
  String get healthMacroProtein => 'Proteine';

  @override
  String get healthMacroCarbs => 'Carboidrati';

  @override
  String get healthMacroFat => 'Grassi';

  @override
  String get healthTrainingTopBarLabel => 'Salute · Allenamento';

  @override
  String get healthFitnessBodyHeader => 'FORMA FISICA E CORPO';

  @override
  String get healthTrainingFormTitle => 'Allenamento e forma fisica.';

  @override
  String get healthWeeklyProgressHeader => 'PROGRESSI SETTIMANALI';

  @override
  String get healthSparklineSoon => 'Minigrafico (in arrivo)';

  @override
  String get healthTrainingProgramHeader => 'PROGRAMMA DI ALLENAMENTO';

  @override
  String get healthNoPlan => 'Nessun piano';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuti attivi',
      one: '$minutes minuto attivo',
    );
    return '$_temp0';
  }

  @override
  String get healthBodyCompositionHeader => 'COMPOSIZIONE CORPOREA';

  @override
  String get healthNoDataYet => 'Ancora nessun dato.';

  @override
  String get healthStatWeight => 'Peso';

  @override
  String get healthStatFat => 'Grasso';

  @override
  String get healthStatMuscle => 'Muscoli';

  @override
  String get healthWellnessTopBarLabel => 'Salute · Punteggio di benessere';

  @override
  String get healthWellnessScoreTitle => 'Punteggio di benessere';

  @override
  String get healthDailyReadinessSubtitle => 'Prontezza giornaliera';

  @override
  String get healthTotalWellness => 'Benessere complessivo';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Bassa attendibilità ($percent%). Mancano alcuni dati (sonno, HRV o attività).';
  }

  @override
  String get healthDomainDistribution => 'DETTAGLIO PER AREA';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'Ultimi 7 giorni · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'ATTENDIBILITÀ $percent%';
  }

  @override
  String get healthScoreLoadError =>
      'Al momento non è possibile calcolare il punteggio.';

  @override
  String get healthDimFitness => 'Forma fisica';

  @override
  String get healthDimStrength => 'Forza';

  @override
  String get healthDimSleep => 'Sonno';

  @override
  String get healthDimNutrition => 'Alimentazione';

  @override
  String get healthDimStress => 'Stress';

  @override
  String get healthDimCardio => 'Cardiometabolico';

  @override
  String get healthHowTitle => 'COME SI CALCOLA QUESTO PUNTEGGIO';

  @override
  String get healthHowShrinkage =>
      'Ogni area riceve un livello di attendibilità in base alla quantità di dati registrati. Le aree con bassa attendibilità vengono avvicinate al valore neutro di 70 e pesano meno: pochi dati non possono produrre un punteggio artificiosamente alto.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Peso $weight% · attendibilità $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: non inclusa, dati ancora insufficienti';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Correzione per carico sistemico: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Correzione per equilibrio del recupero: $delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active aree su $total',
      one: '$active area su $total',
    );
    return '$_temp0 hanno dati sufficienti · attendibilità media $percent%';
  }

  @override
  String get healthFactors => 'Fattori';

  @override
  String get healthSuggestion => 'Suggerimento';

  @override
  String get healthMedicalDisclaimer =>
      'A scopo informativo; non costituisce un consiglio medico.';

  @override
  String get healthMedTopBarLabel => 'Salute · Farmaci';

  @override
  String get healthMedSupplementHeader => 'FARMACI E INTEGRATORI';

  @override
  String get healthTodaysScheduleTitle => 'Il programma di oggi.';

  @override
  String get healthTodaysScheduleHeader => 'PROGRAMMA DI OGGI';

  @override
  String get healthNoMedsToday => 'Nessun farmaco previsto per oggi.';

  @override
  String get healthInteractionWarning => 'Avviso di interazione';

  @override
  String get healthInteractionWarningBody =>
      'Il magnesio e gli antibiotici possono interagire se assunti a meno di 2 ore di distanza.';

  @override
  String get healthSupplementStackHeader => 'COMBINAZIONE DI INTEGRATORI';

  @override
  String get healthVitalsTopBarLabel => 'Salute · Parametri vitali';

  @override
  String get healthVitalSignalsTitle => 'Segnali vitali.';

  @override
  String get healthBloodworkTopBarLabel =>
      'Salute · Biologia · Analisi del sangue';

  @override
  String get healthAllMarkersTitle => 'Tutti i parametri.';

  @override
  String get healthAddPanelButton => '+ Aggiungi esami';

  @override
  String get healthDownloadPdf => 'Scarica come PDF';

  @override
  String get healthShareWithDoctor => 'Condividi con il medico';

  @override
  String get healthBloodworkFooterHelp =>
      'Trascina i PDF degli esami o scatta una foto: l\'IA estrae automaticamente i parametri. Gli intervalli di riferimento vengono normalizzati per laboratorio.';

  @override
  String get healthMarkerLabel => 'Parametro';

  @override
  String get healthNoteOptionalHint => 'Nota (facoltativa)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker salvato';
  }

  @override
  String get healthMarkerSearchHint => 'Cerca parametro…';

  @override
  String get healthMarkerNotFound => 'Parametro non trovato';

  @override
  String get healthEnterNewValue => 'Inserisci un nuovo valore';

  @override
  String get healthReferenceRange => 'Intervallo di riferimento';

  @override
  String get bloodTrendTitle => 'Andamento';

  @override
  String get bloodTrendSingle =>
      'Servono almeno due esami per vedere un andamento: la curva apparirà qui dopo il prossimo esame.';

  @override
  String get bloodTrendLatest => 'Più recente';

  @override
  String get bloodTrendPrevious => 'Precedente';

  @override
  String get bloodTrendRising => 'In aumento';

  @override
  String get bloodTrendFalling => 'In diminuzione';

  @override
  String get bloodTrendStable => 'Stabile';

  @override
  String get bloodConsultPersistent =>
      'Questo valore è risultato fuori dall\'intervallo di riferimento negli ultimi due esami. Potresti valutare di parlarne con un professionista sanitario.';

  @override
  String get bloodConsultSevere =>
      'Questo valore è molto al di fuori dell\'intervallo di riferimento. Potresti valutare di parlarne con un professionista sanitario.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS non formula diagnosi: questo è solo un riepilogo dei tuoi dati. Parla con il medico prima di prendere decisioni.';

  @override
  String get healthTrainingManagementTitle => 'Gestione degli allenamenti';

  @override
  String get healthAddProgram => 'Aggiungi programma';

  @override
  String get healthMedsManagementTitle => 'Farmaci e integratori';

  @override
  String get healthNutritionLabTitle => 'Laboratorio alimentare';

  @override
  String get healthRoutinesManagementTitle =>
      'Routine giornaliere e settimanali';

  @override
  String get healthPss10ScreenTitle => 'Questionario PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Cronologia della salute';

  @override
  String get healthConnectScreenTitle => 'Integrazioni per la salute';

  @override
  String get healthAnalyticsScreenTitle => 'Analisi della salute';

  @override
  String homeTopBarAreas(Object date) {
    return '5 aree · $date';
  }

  @override
  String get homeDomainHealth => 'Salute';

  @override
  String get homeDomainFinance => 'Finanze';

  @override
  String get homeDomainEducation => 'Formazione';

  @override
  String get homeDomainLife => 'Vita';

  @override
  String get homeDomainVehicle => 'Veicolo';

  @override
  String homeVehicleWithName(Object name) {
    return 'Veicolo · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'nessun veicolo aggiunto';

  @override
  String homeVehicleService(Object date) {
    return 'manutenzione $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '${hours}h di sonno';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'Serie di $_temp0';
  }

  @override
  String get healthStringsTrainingSessions => 'Sessioni recenti';

  @override
  String get healthStringsTrainingEmpty => 'Ancora nessun allenamento.';

  @override
  String get healthStringsBodyComposition => 'Composizione corporea';

  @override
  String get healthStringsBodyEmpty => 'Ancora nessun dato corporeo.';

  @override
  String get healthStringsNutritionToday => 'Bilancio di oggi';

  @override
  String get healthStringsNutritionEmpty => 'Nessun pasto oggi.';

  @override
  String get healthStringsMeals => 'Pasti';

  @override
  String get healthStringsCalories => 'Calorie';

  @override
  String get healthStringsProtein => 'Proteine';

  @override
  String get healthStringsCarbs => 'Carboidrati';

  @override
  String get healthStringsFat => 'Grassi';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'Obiettivo $target kcal';
  }

  @override
  String get healthStringsVitals => 'Parametri vitali';

  @override
  String get healthStringsVitalsEmpty => 'Ancora nessun parametro vitale.';

  @override
  String get healthStringsMedsToday => 'Programma di oggi';

  @override
  String get healthStringsMedsEmpty => 'Nessun farmaco oggi.';

  @override
  String get healthStringsTaken => 'Preso';

  @override
  String get healthStringsPending => 'In attesa';

  @override
  String get healthStringsSupplementStack => 'Integratori';

  @override
  String get healthStringsChronicTitle => 'Monitoraggio continuativo';

  @override
  String get healthStringsChronicIntro =>
      'Il monitoraggio regolare di farmaci, misurazioni ed esami in un’unica schermata.';

  @override
  String get healthStringsBodyTitle => 'Misure corporee';

  @override
  String get healthStringsBodyRecords => 'Registrazioni';

  @override
  String get healthStringsBodyNone => 'Ancora nessuna misurazione.';

  @override
  String get healthStringsScoreTitle => 'Punteggio di salute';

  @override
  String get healthStringsComponents => 'Componenti';

  @override
  String get healthStringsHowTitle => 'Come viene calcolato il punteggio';

  @override
  String get healthStringsLowConfidence =>
      'L’affidabilità è bassa; il punteggio si basa su dati parziali.';

  @override
  String get healthStringsPssBody =>
      'Rispondi al PSS-10 in chat: ti faccio le 10 domande una per una e alla fine ti mostro il totale per la tua approvazione. Per iniziare, scrivi «facciamo il PSS-10» in chat. Questa non è una diagnosi né un’interpretazione medica.';

  @override
  String get healthStringsPssSafety =>
      'Se ti senti sopraffatto o non al sicuro, scrivi in chat e ti mostreremo le opzioni di supporto. In caso di emergenza chiama il numero di emergenza locale.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes min oggi';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$completed/$_temp0 attività';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Coerenza $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abitudini',
      one: '1 abitudine',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => 'Aree · Vita';

  @override
  String get lifeTopBarHabits => 'Vita · Abitudini';

  @override
  String get lifeTopBarQuarterlyPlan => 'Vita · Piano trimestrale';

  @override
  String get lifeTopBarGoals => 'Vita · Obiettivi';

  @override
  String get lifeTopBarCharacter => 'Vita · Carattere';

  @override
  String get lifeTopBarMeditation => 'Vita · Meditazione';

  @override
  String get lifeTopBarBreathing => 'Vita · Respirazione';

  @override
  String get lifeTopBarVision => 'Vita · Visione';

  @override
  String get lifeTopBarLifestyle => 'Vita · Stile di vita';

  @override
  String get lifeTopBarFreedom => 'Vita · Simulatore di libertà';

  @override
  String get lifeTopBarGratitude => 'Vita · Gratitudine';

  @override
  String get lifeCenterScreenTitle => 'Centro Vita';

  @override
  String get lifePillToday => 'Oggi';

  @override
  String get lifePillGoals => 'Obiettivi';

  @override
  String get lifePillAlignment => 'Coerenza con i valori';

  @override
  String get lifePillCharacter => 'Carattere';

  @override
  String get lifePillVision => 'Visione';

  @override
  String get lifeRoleTagPsychologist => 'PSICOLOGO';

  @override
  String get lifeAddLife => 'Aggiungi alla vita';

  @override
  String get lifeHeroAlignmentThisMonth => 'COERENZA QUESTO MESE';

  @override
  String get lifeTodayAlignmentQuestion =>
      'QUANTO SEI STATO COERENTE CON I TUOI VALORI OGGI?';

  @override
  String get lifeTodayHabits => 'ABITUDINI DI OGGI';

  @override
  String get lifeTodayJournal => 'DIARIO DI OGGI';

  @override
  String get lifeHabitsLoading => 'Caricamento delle abitudini…';

  @override
  String get lifeNoHabitsYet => 'Ancora nessuna abitudine.';

  @override
  String get lifeAddHabit => 'Aggiungi abitudine';

  @override
  String get lifeGoalsLoading => 'Caricamento degli obiettivi…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Nessun piano trimestrale attivo.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Crea piano trimestrale';

  @override
  String get lifeGoalTotal => 'TOTALE';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount obiettivi · media $average · settimana $week/12',
      one: '1 obiettivo · media $average · settimana $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Questo trimestre';

  @override
  String get lifeMonthlyAlignmentTrend => 'ANDAMENTO MENSILE DELLA COERENZA';

  @override
  String get lifeTrendThisWeek => 'Questa settimana';

  @override
  String get lifeTrendAverage => 'Media';

  @override
  String get lifeTrendLastWeek => 'Settimana scorsa';

  @override
  String get lifeTrendTwoWeeksAgo => '2 settimane fa';

  @override
  String get lifeTrendThreeWeeksAgo => '3 settimane fa';

  @override
  String get lifeTrendMonthly => 'Mensile';

  @override
  String get lifeTrendRising => 'in aumento';

  @override
  String get lifeTrendFalling => 'in diminuzione';

  @override
  String get lifeTrendNotEnoughData => 'Dati ancora insufficienti';

  @override
  String get lifeCharacterEmptyMessage =>
      'I tratti del tuo carattere appariranno qui quando avrai abbastanza dati del diario e delle abitudini.';

  @override
  String get lifeOpenCharacterFarm => 'Apri il giardino del carattere';

  @override
  String get lifeVisionEmptyMessage =>
      'Non hai ancora scritto la tua visione a 10 anni. Descrivi qui il futuro che desideri per ogni area della tua vita.';

  @override
  String get lifeOpenVisionNotebook => 'Apri il quaderno della visione';

  @override
  String get lifeJournalHint => 'Che cosa hai in mente oggi?';

  @override
  String get lifeSaveArrow => 'Salva →';

  @override
  String get lifeJournalDefaultTitle => 'Diario';

  @override
  String get lifeJournalSaved => 'Diario salvato';

  @override
  String get lifeHubTitle => 'Vita · Aggiungi';

  @override
  String get lifeHubSubtitle =>
      'Obiettivi, modelli e strumenti: tutto in un solo menu.';

  @override
  String get lifeHubSectionGoalMgmt => 'OBIETTIVI E GESTIONE';

  @override
  String get lifeHubNewGoal => 'Nuovo obiettivo';

  @override
  String get lifeHubNewGoalSub => 'Crea un obiettivo SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Piano trimestrale';

  @override
  String get lifeHubQuarterlyPlanSub => '12 settimane · visione → attività';

  @override
  String get lifeHubHabits => 'Abitudini';

  @override
  String get lifeHubHabitsSub => 'Monitoraggio e progressi';

  @override
  String get lifeHubLifeCenter => 'Centro Vita';

  @override
  String get lifeHubLifeCenterSub =>
      'Registra ciò che conta oggi: contribuisce al punteggio di coerenza';

  @override
  String get todayQuickChipLifeCenter => '+ centro Vita';

  @override
  String get lifeHubLifestyle => 'Stile di vita';

  @override
  String get lifeHubLifestyleSub =>
      'Film, serie, libri e giochi ricavati dal tuo diario';

  @override
  String get lifeHubTemplates => 'Esplora i modelli';

  @override
  String get lifeHubTemplatesSub => 'Programmi pronti per ogni area';

  @override
  String get lifeHubSectionTemplates => 'MODELLI PER LA VITA';

  @override
  String get lifeHubHabitFrameworks => 'Metodi per le abitudini';

  @override
  String get lifeHubMeditationPrograms => 'Programmi di meditazione';

  @override
  String get lifeHubBreathingExercises => 'Esercizi di respirazione';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratitudine e diario';

  @override
  String get lifeHubGoalFrameworks => 'Metodi per gli obiettivi';

  @override
  String get lifeHubSectionTools => 'STRUMENTI PER LA VITA';

  @override
  String get lifeHubProjects => 'Progetti';

  @override
  String get lifeHubProjectsSub => 'Progetti attivi del trimestre';

  @override
  String get lifeHubCharacterFarm => 'Giardino del carattere';

  @override
  String get lifeHubCharacterFarmSub => '6 tratti · abitudini a lungo termine';

  @override
  String get lifeHubVisionNotebook => 'Quaderno della visione';

  @override
  String get lifeHubVisionNotebookSub => 'Sogni a 1/3/5/10 anni';

  @override
  String get lifeHubFreedomSimulator => 'Simulatore di libertà';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Reddito passivo e autonomia rispetto alle spese';

  @override
  String get lifeHubLifeJournal => 'Diario di vita';

  @override
  String get lifeHubLifeJournalSub =>
      'Emozioni del momento e riflessione giornaliera';

  @override
  String get lifeHubBreathingSub => 'Schermata di pratica';

  @override
  String get lifeHubGratitudeJournal => 'Diario della gratitudine';

  @override
  String get lifeHubGratitudeJournalSub => '3 elementi · rituale serale';

  @override
  String get lifeHubMeditationProgramsSub => '6 programmi · 7–30 giorni';

  @override
  String get lifeHabitsTitle => 'Abitudini';

  @override
  String get lifeHabitsEmptyTitle => 'Nessuna abitudine aggiunta';

  @override
  String get lifeHabitsEmptyHint =>
      'Tocca il pulsante + qui sotto per iniziare';

  @override
  String get lifeHabitsAllDone => 'Ottimo! Tutte le abitudini completate!';

  @override
  String get lifeHabitsKeepGoing => 'Continua così, ci sei quasi!';

  @override
  String get lifeHabitChained => 'Concatenata';

  @override
  String get lifeNewHabit => 'Nuova abitudine';

  @override
  String get lifeHabitNameHint => 'Nome dell\'abitudine...';

  @override
  String get lifeChooseIcon => 'Scegli un\'icona';

  @override
  String get lifeFrequency => 'Frequenza';

  @override
  String get lifeFreqDaily => 'Ogni giorno';

  @override
  String get lifeFreqWeekdays => 'Giorni feriali';

  @override
  String get lifeFreqWeekends => 'Fine settimana';

  @override
  String get lifeFreqCustom => 'Personalizzata';

  @override
  String get lifeFreqFlexible => 'Flessibile';

  @override
  String get lifeWeeklyTargetLabel => 'Giorni alla settimana';

  @override
  String get lifeWeeklyTargetHint =>
      'Saltare un giorno non interrompe nulla: conta solo la settimana.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target questa settimana';
  }

  @override
  String get lifeAddHabitButton => 'Aggiungi abitudine';

  @override
  String get lifeQpEmptyTitle => 'Nessun piano trimestrale attivo';

  @override
  String get lifeQpEmptyBody =>
      'Crea un piano di 12 settimane e\ndedica le tue energie a ciò che conta.';

  @override
  String get lifeQpCreateButton => 'Crea piano trimestrale';

  @override
  String get lifeQpNotStarted => 'Il piano non è ancora iniziato';

  @override
  String get lifeQpCompleted => 'Piano completato';

  @override
  String get lifeQpVision => 'Visione';

  @override
  String get lifeQpVisionPlaceholder =>
      'Tocca per scrivere la tua visione trimestrale...';

  @override
  String get lifeQpAddFirstGoal =>
      'Tocca il pulsante + per aggiungere il primo obiettivo (fino a 4)';

  @override
  String get lifeQpTimelineTitle => 'Cronologia di 12 settimane';

  @override
  String get lifeQpVisionStatementTitle => 'Dichiarazione della visione';

  @override
  String get lifeQpVisionHint => 'Su cosa vuoi concentrarti questo trimestre?';

  @override
  String get lifeSave => 'Salva';

  @override
  String get lifeNewGoalTitle => 'Nuovo obiettivo';

  @override
  String get lifeEditGoalTitle => 'Modifica obiettivo';

  @override
  String get lifeGoalName => 'Nome dell\'obiettivo';

  @override
  String get lifeDescriptionOptional => 'Descrizione (facoltativa)';

  @override
  String get lifeModule => 'Modulo';

  @override
  String get lifeTargetValue => 'Valore obiettivo';

  @override
  String get lifeUnit => 'Unità';

  @override
  String get lifeCurrentValue => 'Valore attuale';

  @override
  String get lifePriorityRange => 'Priorità (1-4)';

  @override
  String get lifeAdd => 'Aggiungi';

  @override
  String get lifeUpdate => 'Aggiorna';

  @override
  String get lifeModuleHealth => 'Salute';

  @override
  String get lifeModuleEducation => 'Formazione';

  @override
  String get lifeModuleFinance => 'Finanze';

  @override
  String get lifeModuleLife => 'Vita';

  @override
  String get lifeDeleteGoalTitle => 'Elimina obiettivo';

  @override
  String get lifeCancel => 'Annulla';

  @override
  String get lifeDelete => 'Elimina';

  @override
  String get lifeDeletePlanTitle => 'Elimina piano';

  @override
  String get lifeDeletePlanConfirm =>
      'Vuoi davvero eliminare questo piano trimestrale?';

  @override
  String get lifeCenterDailyAlignment => 'COERENZA GIORNALIERA';

  @override
  String get lifeCenterScoreEducation => 'Formazione';

  @override
  String get lifeCenterScoreHealth => 'Salute';

  @override
  String get lifeCenterScoreFinance => 'Finanze';

  @override
  String get lifeCenterScoreLifeCenter => 'Centro Vita';

  @override
  String get lifeCenterScoreSleep => 'Sonno';

  @override
  String get lifeCenterLongTermQuestion =>
      'CHE COSA HAI FATTO OGGI PER I TUOI OBIETTIVI A LUNGO TERMINE?';

  @override
  String get lifeCenterEntryHint =>
      'Ad es. studiato 2 ore per l\'esame, inviato 3 candidature...';

  @override
  String get lifeCenterCategory => 'CATEGORIA';

  @override
  String get lifeCenterAddEntry => 'Aggiungi registrazione';

  @override
  String get lifeCenterNoEntries =>
      'Ancora nessuna registrazione. Rifletti sui tuoi progressi.';

  @override
  String get lifeCenterEmptyEntryWarning =>
      'Scrivi qualcosa sui tuoi progressi';

  @override
  String get lifeGoalCreateTitle => 'Crea obiettivo';

  @override
  String get lifeGoalCreateSubtitle => 'Definisci un obiettivo SMART';

  @override
  String get lifeGoalInfoSection => 'Dettagli dell\'obiettivo';

  @override
  String get lifeGoalFieldTitle => 'Titolo';

  @override
  String get lifeGoalTitleHint => 'Il nome del tuo obiettivo';

  @override
  String get lifeGoalFieldDescription => 'Descrizione';

  @override
  String get lifeGoalDescriptionHint =>
      'Descrivi il tuo obiettivo in dettaglio';

  @override
  String get lifeGoalCategory => 'Categoria';

  @override
  String get lifeGoalCatHealth => 'Salute';

  @override
  String get lifeGoalCatFinance => 'Finanze';

  @override
  String get lifeGoalCatEducation => 'Formazione';

  @override
  String get lifeGoalCatCareer => 'Carriera';

  @override
  String get lifeGoalCatRelationships => 'Relazioni';

  @override
  String get lifeGoalCatPersonalGrowth => 'Crescita personale';

  @override
  String get lifeGoalTermType => 'Orizzonte temporale';

  @override
  String get lifeGoalTermShort => 'Breve termine';

  @override
  String get lifeGoalTermShortRange => '1-3 mesi';

  @override
  String get lifeGoalTermMedium => 'Medio termine';

  @override
  String get lifeGoalTermMediumRange => '3-12 mesi';

  @override
  String get lifeGoalTermLong => 'Lungo termine';

  @override
  String get lifeGoalTermLongRange => '1-5 anni';

  @override
  String get lifeGoalMeasurable => 'Obiettivo misurabile';

  @override
  String get lifeGoalTargetValue => 'Valore obiettivo';

  @override
  String get lifeGoalUnit => 'Unità';

  @override
  String get lifeGoalUnitHint => 'km, \$, libri...';

  @override
  String get lifeGoalDeadline => 'Scadenza';

  @override
  String get lifeGoalPickDate => 'Scegli una data...';

  @override
  String get lifeGoalMilestones => 'Traguardi';

  @override
  String get lifeGoalAddMilestone => 'Aggiungi traguardo';

  @override
  String get lifeGoalPriority => 'Priorità';

  @override
  String get lifeGoalPriorityLow => 'Bassa';

  @override
  String get lifeGoalPriorityMedium => 'Media';

  @override
  String get lifeGoalPriorityHigh => 'Alta';

  @override
  String get lifeGoalPriorityCritical => 'Critica';

  @override
  String get lifeGoalCreateButton => 'Crea obiettivo';

  @override
  String get lifeGoalActiveGoals => 'Obiettivi attivi';

  @override
  String get lifeMilestoneDialogTitle => 'Traguardo';

  @override
  String get lifeMilestoneNameHint => 'Nome del sotto-obiettivo';

  @override
  String get lifeMilestoneDateOptional => 'Scegli una data (facoltativa)';

  @override
  String get lifeGoalEmptyTitleWarning =>
      'Inserisci un titolo per l\'obiettivo';

  @override
  String get lifeGoalCreated => 'Obiettivo creato';

  @override
  String get lifeLifestyleHubTitle => 'Centro Stile di vita';

  @override
  String get lifeLifestyleTabWatch => 'Film e serie';

  @override
  String get lifeLifestyleTabLibrary => 'Libreria';

  @override
  String get lifeLifestyleTabPlay => 'Giochi';

  @override
  String get lifeLifestyleAddComingSoon => 'In arrivo: aggiungi attività';

  @override
  String get lifeLifestyleEmptyWatch => 'Ancora nessun film o serie';

  @override
  String get lifeLifestyleEmptyRead => 'Ancora nessun libro';

  @override
  String get lifeLifestyleEmptyPlay => 'Ancora nessun gioco o hobby';

  @override
  String get lifeMeditationTitle => 'Programmi di meditazione';

  @override
  String get lifeMeditationSubtitle =>
      'Pratiche guidate dal livello iniziale a quello avanzato';

  @override
  String get lifeMeditationSessions => 'SESSIONI';

  @override
  String get lifeMeditationStart => 'AVVIA PROGRAMMA';

  @override
  String get lifeBreathingTitle => 'Timer di respirazione.';

  @override
  String get lifeBreathingPhaseInhale => 'inspira';

  @override
  String get lifeBreathingPhaseHold => 'trattieni';

  @override
  String get lifeBreathingPhaseExhale => 'espira';

  @override
  String get lifeBreathingRhythm => 'RITMO';

  @override
  String get lifeBreathingPatternBox => 'quadrata';

  @override
  String get lifeBreathingPatternCalm => 'calma';

  @override
  String get lifeBreathingPatternBalance => 'equilibrio';

  @override
  String get lifeBreathingPatternLong => 'lunga';

  @override
  String get lifeBreathingPause => 'Pausa';

  @override
  String get lifeBreathingResume => 'Riprendi';

  @override
  String get lifeCharacterTitle => 'Giardino del carattere.';

  @override
  String get lifeCharacterAvgLast30d => 'MEDIA · ULTIMI 30 GIORNI';

  @override
  String get lifeCharacterFooter =>
      'I punteggi dei tratti vengono calcolati automaticamente dalle correlazioni tra diario, abitudini, finanze e umore. Non sono modificabili manualmente: cambiano vivendo.';

  @override
  String get lifeFreedomTitle => 'Quanto manca alla libertà?';

  @override
  String get lifeFreedomNetWorth => 'Patrimonio netto';

  @override
  String get lifeFreedomPassiveIncome => 'Reddito passivo';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ mese · dividendi e interessi';

  @override
  String get lifeFreedomMonthlySpendLabel => 'Quanto vuoi spendere al mese';

  @override
  String get lifeFreedomAssumptions => 'IPOTESI';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'DCA mensile';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'Rendimento annuo atteso';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflazione';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Prelievo sostenibile';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Capitale obiettivo';

  @override
  String get lifeFreedomDisclaimer =>
      'Questa è una stima, non un consiglio di investimento. Puoi modificare il modello tramite le ipotesi.';

  @override
  String get lifeGratitudeTitle => 'La gratitudine di oggi.';

  @override
  String get lifeGratitudePrompt => '«3 cose per oggi...»';

  @override
  String get lifeGratitudeHint1 => 'Prima cosa...';

  @override
  String get lifeGratitudeHint2 => 'Seconda cosa...';

  @override
  String get lifeGratitudeHint3 => 'Terza cosa...';

  @override
  String get lifeGratitudeSkip => 'Salta';

  @override
  String get lifeGratitudeSaved => 'Gratitudine di oggi salvata.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'SCHEMA DEGLI ULTIMI 7 GIORNI';

  @override
  String get lifeVisionYear1 => 'Tra 1 anno.';

  @override
  String get lifeVisionYear3 => 'Tra 3 anni.';

  @override
  String get lifeVisionYear5 => 'Tra 5 anni.';

  @override
  String get lifeVisionYear10 => 'Tra 10 anni.';

  @override
  String get lifeVisionEdit => 'Modifica';

  @override
  String get lifeVisionChipFamily => '+ famiglia';

  @override
  String get lifeVisionChipPlace => '+ luogo';

  @override
  String get lifeVisionChipWork => '+ lavoro';

  @override
  String get lifeVisionChipHabit => '+ abitudine';

  @override
  String get lifeVisionChipRelationship => '+ relazione';

  @override
  String get lifeVisionFooter =>
      'La tua visione alimenta gli obiettivi e il pannello di coerenza. Vedi la coerenza degli obiettivi →';

  @override
  String get lifeProjectDetailHeader => 'DETTAGLI DEL PROGETTO';

  @override
  String get lifeProjectStatus => 'STATO';

  @override
  String get lifeProjectCompleted => 'Completato';

  @override
  String get lifeProjectInProgress => 'In corso';

  @override
  String get lifeProjectMilestones => 'TRAGUARDI';

  @override
  String get lifeProjectRequiredResources => 'RISORSE NECESSARIE';

  @override
  String get miscVehicleTopBarLabel => 'Aree · Veicolo';

  @override
  String get miscVehicleHubChip => '+ Carburante / Manutenzione / Modello';

  @override
  String get miscVehiclePillToday => 'Oggi';

  @override
  String get miscVehiclePillService => 'Manutenzione';

  @override
  String get miscVehiclePillInsurance => 'Assicurazione';

  @override
  String get miscVehiclePillFuel => 'Carburante';

  @override
  String get miscVehiclePillCost => 'Costo';

  @override
  String get miscVehiclePillVehicles => 'Veicoli';

  @override
  String get miscVehicleHubSheetTitle => 'Veicolo · Aggiungi';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Aggiungi carburante, manutenzione, una spesa o un modello di manutenzione.';

  @override
  String get miscVehicleSectionQuickAdd => 'AGGIUNTA RAPIDA';

  @override
  String get miscVehicleQuickFuelTitle => 'Rifornimento';

  @override
  String get miscVehicleQuickFuelSub => 'Litri, prezzo, distributore';

  @override
  String get miscVehicleQuickServiceTitle => 'Registrazione di manutenzione';

  @override
  String get miscVehicleQuickServiceSub => 'Olio, filtro, ricambi';

  @override
  String get miscVehicleQuickExpenseTitle => 'Spesa';

  @override
  String get miscVehicleQuickExpenseSub =>
      'Parcheggio, pedaggio, assicurazione';

  @override
  String get miscVehicleSectionTemplates => 'MODELLI DI MANUTENZIONE';

  @override
  String get miscVehicleTplScheduleTitle => 'Programma di manutenzione';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · standard';

  @override
  String get miscVehicleTplByFuelTitle => 'Per tipo di alimentazione';

  @override
  String get miscVehicleTplByFuelSub =>
      'Specifico per benzina, diesel, ibrido/elettrico';

  @override
  String get miscVehicleTplSeasonalTitle => 'Preparazione stagionale';

  @override
  String get miscVehicleTplSeasonalSub => 'Inverno (ottobre) · Estate (marzo)';

  @override
  String get miscVehicleKpiConsumption => 'CONSUMI';

  @override
  String get miscVehicleKpiConsumptionSub => 'media degli ultimi 30 giorni';

  @override
  String get miscVehicleKpiThisMonth => 'QUESTO MESE';

  @override
  String get miscVehicleKpiMonthly => 'MENSILE';

  @override
  String get miscVehicleKpiMonthlySub => 'carburante e manutenzione';

  @override
  String get miscProgramsTopBarLabel => 'Programmi';

  @override
  String get miscProgramsHeroSubtitle =>
      'Una struttura su più giorni, un\'evoluzione graduale. Un cambiamento molto più profondo di una singola abitudine.';

  @override
  String get miscSectionActive => 'ATTIVI';

  @override
  String get miscProgramUnknown => 'Sconosciuto';

  @override
  String get miscProgramsSectionLibrary => 'LIBRERIA';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Giorno $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return '$_temp0';
  }

  @override
  String get miscProgramCtaActive => 'Attivo';

  @override
  String get miscProgramStart => 'Avvia programma';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Hai iniziato il programma «$name»';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Programma';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Giorno $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '«$name» ripreso';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuove routine aggiunte',
      one: '$count nuova routine aggiunta',
    );
    return '✓ Giorno $day completato · $_temp0';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Giorno $day completato';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '«$name» riavviato';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Hai iniziato il programma «$name»';
  }

  @override
  String get miscProgramStartButton => 'Avvia programma';

  @override
  String get miscProgramSectionDays => 'GIORNI';

  @override
  String get miscProgramPauseButton => 'Metti in pausa il programma';

  @override
  String miscProgramPausedSnack(Object name) {
    return '«$name» in pausa: riprendi quando vuoi';
  }

  @override
  String get miscProgramAbandonTitle => 'Abbandonare il programma?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '«$name» verrà interrotto. I progressi vengono salvati e puoi ricominciare in qualsiasi momento.';
  }

  @override
  String get miscCancel => 'Annulla';

  @override
  String get miscProgramAbandonConfirm => 'Abbandona';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '«$name» interrotto';
  }

  @override
  String get miscProgramAbandonFooter => 'Abbandona programma';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Giorno $day';
  }

  @override
  String get miscProgramPausedBadge => 'IN PAUSA';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '«$name» è in pausa. Riprendi quando vuoi: ripartirai dal giorno in cui hai interrotto, senza perdere giorni.';
  }

  @override
  String get miscProgramResumeButton => 'Riprendi';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'OGGI — GIORNO $day';
  }

  @override
  String get miscProgramTodayDone => 'Completato oggi ✓';

  @override
  String get miscProgramCompleteToday => 'Completa oggi';

  @override
  String get miscProgramFinishedBadge => 'COMPLETATO';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni completati',
      one: '$days giorno completato',
    );
    return '$_temp0 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Crea la tua routine in Smart Builder';

  @override
  String get miscProgramRestartButton => 'Ricomincia il programma';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'SETTIMANA $week · LA TUA LETTERA';
  }

  @override
  String get miscProgramLetterPreparing => 'Preparazione della tua lettera…';

  @override
  String get miscZRaporuTopBarLabel => 'Vita · Z-Report';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resoconti',
      one: '$count resoconto',
    );
    return '$_temp0';
  }

  @override
  String get miscZRaporuTitle => 'Z-Report giornaliero';

  @override
  String get miscZRaporuSubtitle => 'Riassumi la tua giornata in 5 minuti';

  @override
  String get miscZRaporuMicroTip =>
      'Rendi più costante il tuo Z-Report giornaliero! Hai inviato 4 resoconti negli ultimi 7 giorni.';

  @override
  String get miscZRaporuRecording => 'Registrazione...';

  @override
  String get miscZRaporuTapToSpeak => 'Tocca per parlare';

  @override
  String get miscZRaporuTextHint => 'Oppure scrivi qui...';

  @override
  String get miscZRaporuExtractFields => 'Campi da estrarre';

  @override
  String get miscZRaporuModuleHealth => 'Salute';

  @override
  String get miscZRaporuModuleFinance => 'Finanze';

  @override
  String get miscZRaporuModuleEducation => 'Formazione';

  @override
  String get miscZRaporuModuleLife => 'Vita';

  @override
  String get miscZRaporuSubmit => 'Invia il mio resoconto';

  @override
  String get miscZRaporuExtractedData => 'Dati estratti';

  @override
  String get miscZRaporuPreviousReports => 'Resoconti precedenti';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dati estratti',
      one: '$count dato estratto',
    );
    return '$_temp0';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Inserisci del testo o registra';

  @override
  String get miscZRaporuProcessing => 'Elaborazione del resoconto...';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMATIVA';

  @override
  String get miscPaywallDisclaimerBody =>
      'L\'abbonamento si rinnova automaticamente alla fine di ogni periodo; puoi annullarlo in qualsiasi momento. Il pagamento viene addebitato tramite App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Diritto di recesso';

  @override
  String get miscPaywallTermsOfUse => 'Condizioni d\'uso';

  @override
  String get miscPaywallPrivacyNotice => 'Informativa sulla privacy';

  @override
  String get miscPaywallFree => 'Gratis';

  @override
  String get miscPaywallProductUnavailable =>
      'Al momento non è possibile recuperare il prodotto selezionato dallo store. Riprova tra qualche secondo.';

  @override
  String get miscPaywallPurchasePending =>
      'Il tuo acquisto è in attesa di approvazione. Riceverai una notifica dopo la conferma.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Ripristino non riuscito: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain è una funzione Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Attiva l\'abbonamento per sbloccare tutte le aree e accedere alle analisi avanzate.';

  @override
  String get miscPaywallUpgrade => 'Passa a Premium';

  @override
  String get miscWeeklyTopBarLabel => 'Vita · Riflessione';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => 'L\'ESSENZA DI QUESTA SETTIMANA';

  @override
  String get miscWeeklyAiRoleTag => 'RIFLESSIONE · IA';

  @override
  String get miscWeeklySectionRetreat => 'RIFLESSIONE SETTIMANALE';

  @override
  String get miscErrorStateTitle => 'Si è verificato un problema';

  @override
  String get onboardingConsentDialogTitle => 'Conferme finali';

  @override
  String get onboardingConsentIntro =>
      'Prima di iniziare a usare LifeOS, abbiamo bisogno delle seguenti conferme:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'Ho letto e accetto l\'informativa sulla privacy';

  @override
  String get onboardingConsentPrivacyLink =>
      'Leggi l\'informativa sulla privacy';

  @override
  String get onboardingConsentTermsTitle => 'Accetto le condizioni d\'uso';

  @override
  String get onboardingConsentTermsLink => 'Leggi le condizioni';

  @override
  String get onboardingConsentAiTitle =>
      'Attiva le funzioni IA (le tue richieste vengono elaborate da un servizio IA)';

  @override
  String get onboardingConsentAiHint =>
      'I tuoi dati passati NON vengono usati per addestrare l\'IA. Puoi disattivare questa funzione in seguito da Io → Privacy.';

  @override
  String get onboardingConsentSyncTitle =>
      'Sincronizzazione cloud (facoltativa)';

  @override
  String get onboardingConsentSyncHint =>
      'Per sincronizzare tra dispositivi. Lasciala disattivata se preferisci.';

  @override
  String get onboardingConsentCancelButton => 'Annulla';

  @override
  String get onboardingConsentConfirmButton => 'Conferma e inizia';

  @override
  String get onboardingRecoTopBar => 'Consigliati per te';

  @override
  String get onboardingRecoTitle => 'Da dove iniziamo?';

  @override
  String get onboardingRecoSubtitle =>
      'Scegli un\'area: ti proporrò un set iniziale basato su evidenze scientifiche.';

  @override
  String get onboardingRecoFocusSleep => 'Dormire meglio';

  @override
  String get onboardingRecoFocusFitness => 'Movimento';

  @override
  String get onboardingRecoFocusMind => 'Mente / stress';

  @override
  String get onboardingRecoFocusLearning => 'Apprendimento / concentrazione';

  @override
  String get onboardingRecoFocusNutrition => 'Alimentazione';

  @override
  String get onboardingRecoFocusNewHabit => 'Nuova abitudine';

  @override
  String get onboardingRecoSeededNote =>
      'Selezionato in base alle risposte iniziali: modificalo se vuoi.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TEMPO GIORNALIERO';

  @override
  String get onboardingRecoTimeLow => 'Poco · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Medio · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Molto · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Voglio un programma guidato';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Aggiunge un percorso graduale su più giorni.';

  @override
  String get onboardingRecoForYouLabel => 'PER TE';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMMA';

  @override
  String get onboardingRecoProgramSubtitle => 'Percorso guidato';

  @override
  String get onboardingRecoRoutinesLabel => 'ROUTINE';

  @override
  String get onboardingRecoAddAllButton => 'Aggiungi tutto';

  @override
  String get onboardingRecoSkip => 'Salta per ora';

  @override
  String get onboardingPersonaHeaderLabel => 'SCELTA DELL\'IDENTITÀ';

  @override
  String get onboardingPersonaTitle => 'Chi sei?';

  @override
  String get onboardingPersonaSubtitle =>
      'La tua scelta costruisce LifeOS attorno a te: schermate, obiettivi predefiniti e suggerimenti IA vengono adattati di conseguenza.';

  @override
  String get onboardingPersonaConfirmEmpty => 'SCEGLI UN\'IDENTITÀ';

  @override
  String get onboardingPersonaConfirmSelected => 'CONFERMA LA MIA IDENTITÀ →';

  @override
  String get onboardingPersonaAthleteTitle => 'Atleta';

  @override
  String get onboardingPersonaAthleteTagline =>
      'Prestazioni, recupero, allenamento';

  @override
  String get onboardingPersonaProfessionalTitle => 'Professionista';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Produttività, finanze, equilibrio';

  @override
  String get onboardingPersonaStudentTitle => 'Studente';

  @override
  String get onboardingPersonaStudentTagline =>
      'Studio, schede, concentrazione';

  @override
  String get onboardingPersonaParentTitle => 'Genitore';

  @override
  String get onboardingPersonaParentTagline =>
      'Famiglia, routine, pianificazione';

  @override
  String get onboardingPersonaRetireeTitle => 'Pensionato';

  @override
  String get onboardingPersonaRetireeTagline => 'Salute, socialità, hobby';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Imprenditore';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR, metriche, crescita';

  @override
  String get onboardingPersonaCustomTitle => 'Personalizzata';

  @override
  String get onboardingPersonaCustomTagline =>
      'Tutte le schermate attive, configura come preferisci';

  @override
  String get onboardingHealthAppBarTitle => 'Profilo sanitario';

  @override
  String get onboardingHealthStep1Title => 'Informazioni di base';

  @override
  String get onboardingHealthStep1Desc =>
      'Servono per calcolare con precisione BMR e TDEE.';

  @override
  String get onboardingHealthFillAllError => 'Compila tutti i campi';

  @override
  String get onboardingHealthGenderMale => 'Maschio';

  @override
  String get onboardingHealthGenderFemale => 'Femmina';

  @override
  String get onboardingHealthFieldAge => 'Età';

  @override
  String get onboardingHealthFieldHeight => 'Altezza';

  @override
  String get onboardingHealthFieldWeight => 'Peso';

  @override
  String get onboardingHealthStep2Title => 'Anamnesi';

  @override
  String get onboardingHealthStep2Desc =>
      'Hai condizioni attive, allergie o farmaci in uso?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Aggiungi informazione medica (facoltativo)';

  @override
  String get onboardingHealthStep3Title => 'Obiettivo principale';

  @override
  String get onboardingHealthStep3Desc => 'Che cosa vuoi ottenere?';

  @override
  String get onboardingHealthGoalCut => 'Perdita di grasso';

  @override
  String get onboardingHealthGoalBulk => 'Aumento di massa';

  @override
  String get onboardingHealthGoalMaintain => 'Mantenimento';

  @override
  String get onboardingHealthGoalRecomp => 'Ricomposizione corporea';

  @override
  String get onboardingHealthStep4Title => 'Livello di attività';

  @override
  String get onboardingHealthStep4Desc => 'Quanto sei attivo in media?';

  @override
  String get onboardingHealthActivitySedentary => 'Sedentario (1,2)';

  @override
  String get onboardingHealthActivityLight => 'Leggero (1,375)';

  @override
  String get onboardingHealthActivityModerate => 'Moderato (1,55)';

  @override
  String get onboardingHealthActivityActive => 'Attivo (1,725)';

  @override
  String get onboardingHealthStep5Title => 'Preferenza alimentare';

  @override
  String get onboardingHealthStep5Desc =>
      'Come preferisci distribuire i macronutrienti?';

  @override
  String get onboardingHealthDietBalanced => 'Equilibrata';

  @override
  String get onboardingHealthDietHighProtein => 'Ricca di proteine';

  @override
  String get onboardingHealthDietLowCarb => 'Povera di carboidrati';

  @override
  String get onboardingHealthStep6Title => 'Struttura degli allenamenti';

  @override
  String get onboardingHealthStep6Desc =>
      'Definisci la suddivisione settimanale degli allenamenti.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Bozza della suddivisione... Per ora tocca Avanti.';

  @override
  String get onboardingHealthStep7Title => 'Composizione degli esercizi';

  @override
  String get onboardingHealthStep7Desc =>
      'Scegli gli esercizi per ogni giorno.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Crea la tua routine... Tocca Avanti per passare al cardio';

  @override
  String get onboardingHealthStep8Title => 'Obiettivo cardio';

  @override
  String get onboardingHealthStep8Desc => 'Minuti obiettivo settimanali.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minuti / settimana';

  @override
  String get onboardingHealthStep9Title => 'Obiettivo acqua';

  @override
  String get onboardingHealthStep9Desc =>
      'Consigliamo 35 ml per kg di peso corporeo.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / giorno';

  @override
  String get onboardingHealthStep10Title => 'Obiettivo sonno';

  @override
  String get onboardingHealthStep10Desc => 'Punta a 7–9 ore a notte.';

  @override
  String get onboardingHealthFieldHours => 'Ore';

  @override
  String get onboardingHealthStep11Title => 'Rivedi e crea il motore';

  @override
  String get onboardingHealthStep11Desc =>
      'Ecco i tuoi valori di base calcolati.';

  @override
  String get onboardingHealthSummaryGoal => 'Obiettivo';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Calorie obiettivo';

  @override
  String get onboardingHealthSummaryProtein => 'Proteine';

  @override
  String get onboardingHealthSummaryFat => 'Grassi';

  @override
  String get onboardingHealthSummaryCarbs => 'Carboidrati';

  @override
  String get onboardingHealthSubmitBuilding => 'Creazione...';

  @override
  String get onboardingHealthSubmitButton => 'Completa la configurazione';

  @override
  String get onboardingWizardBack => 'Indietro';

  @override
  String get onboardingFinanceAppBarTitle => 'Configurazione delle finanze';

  @override
  String get onboardingFinanceSkip => 'Salta';

  @override
  String get onboardingFinanceStep1Title => 'Tipo di reddito';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'Da dove proviene il tuo reddito principale?';

  @override
  String get onboardingFinanceIncomeSalary => 'Stipendio';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Lavoro autonomo';

  @override
  String get onboardingFinanceIncomeMixed => 'Misto';

  @override
  String get onboardingFinancePayFreqLabel => 'FREQUENZA DI PAGAMENTO';

  @override
  String get onboardingFinancePayWeekly => 'Settimanale';

  @override
  String get onboardingFinancePayBiweekly => 'Ogni due settimane';

  @override
  String get onboardingFinancePayMonthly => 'Mensile';

  @override
  String get onboardingFinanceStep2Title => 'Importi mensili';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Inserisci gli importi mensili approssimativi.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Entrate mensili';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense => 'Spese fisse mensili';

  @override
  String get onboardingFinanceDailyNetBudget => 'Budget netto giornaliero';

  @override
  String get onboardingFinanceStep3Title => 'Impegni finanziari';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Hai debiti attivi o impegni finanziari ricorrenti?';

  @override
  String get onboardingFinanceDebtNo => 'Nessun debito';

  @override
  String get onboardingFinanceDebtYes => 'Con debiti';

  @override
  String get onboardingFinanceObligationLabel => 'LIVELLO DEGLI IMPEGNI';

  @override
  String get onboardingFinanceLevelLow => 'Basso';

  @override
  String get onboardingFinanceLevelMedium => 'Medio';

  @override
  String get onboardingFinanceLevelHigh => 'Alto';

  @override
  String get onboardingFinanceStep4Title => 'Profilo di rischio';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'Quanto ti senti a tuo agio con il rischio di investimento?';

  @override
  String get onboardingFinanceRiskConservative => 'Prudente';

  @override
  String get onboardingFinanceRiskBalanced => 'Equilibrato';

  @override
  String get onboardingFinanceRiskAggressive => 'Aggressivo';

  @override
  String get onboardingFinanceHorizonLabel => 'ORIZZONTE DI INVESTIMENTO';

  @override
  String get onboardingFinanceHorizonShort => 'Breve (< 2 anni)';

  @override
  String get onboardingFinanceHorizonMedium => 'Medio (2–5 anni)';

  @override
  String get onboardingFinanceHorizonLong => 'Lungo (5+ anni)';

  @override
  String get onboardingFinanceStep5Title => 'Portafoglio';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Se vuoi, aggiungi i beni che già possiedi. Puoi saltare questo passaggio.';

  @override
  String get onboardingFinanceAddAsset => 'Aggiungi bene';

  @override
  String get onboardingFinanceStep6Title => 'Obiettivi di risparmio';

  @override
  String get onboardingFinanceStep6Subtitle =>
      'Imposta i tuoi obiettivi finanziari.';

  @override
  String get onboardingFinanceSavingsRate => 'Tasso di risparmio';

  @override
  String get onboardingFinanceEmergencyFund => 'Fondo di emergenza';

  @override
  String get onboardingFinanceMonthlySavings => 'Risparmio mensile';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Obiettivo del fondo di emergenza';

  @override
  String get onboardingFinanceStep7Title => 'Rivedi e crea';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Il tuo ambiente finanziario è pronto.';

  @override
  String get onboardingFinanceSubmitButton => 'Termina la configurazione';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Tipo di reddito';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Frequenza di pagamento';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Spese fisse';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Profilo di rischio';

  @override
  String get onboardingFinanceSummaryHorizon => 'Orizzonte';

  @override
  String get onboardingFinanceSummaryAssets => 'Beni';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Risparmio obiettivo';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Aggiungi bene';

  @override
  String get onboardingFinanceAssetFieldType => 'Tipo';

  @override
  String get onboardingFinanceAssetFieldName => 'Nome (facoltativo)';

  @override
  String get onboardingFinanceDialogCancel => 'Annulla';

  @override
  String get onboardingFinanceDialogAdd => 'Aggiungi';

  @override
  String get routinesTopBarTitle => 'Le mie routine';

  @override
  String get routinesNewFab => 'Nuova routine';

  @override
  String get routinesModuleAll => 'Tutte';

  @override
  String get routinesModuleHealth => 'Salute';

  @override
  String get routinesModuleLife => 'Vita';

  @override
  String get routinesModuleEducation => 'Formazione';

  @override
  String get routinesModuleFinance => 'Finanze';

  @override
  String get routinesActiveHeading => 'Routine attive';

  @override
  String get routinesSearchHint => 'Cerca routine…';

  @override
  String get routinesNoFilterMatch => 'Nessuna routine corrisponde ai filtri';

  @override
  String get routinesEmptyTitle => 'Non hai ancora routine';

  @override
  String get routinesEmptySubtitle =>
      'Scegline una dalla libreria dei modelli oppure creala da zero.';

  @override
  String get routinesBrowseTemplates => 'Esplora i modelli';

  @override
  String get routinesDeleteDialogTitle => 'Eliminare la routine?';

  @override
  String get routinesCancel => 'Annulla';

  @override
  String get routinesDelete => 'Elimina';

  @override
  String get routinesGentleStreakTooltip =>
      'Serie flessibile: 1 giorno saltato consentito';

  @override
  String get routinesCompleteTodayTooltip => 'Completa oggi';

  @override
  String get routinesDetailTopBarTitle => 'Routine';

  @override
  String get routinesPillCritical => 'Essenziale';

  @override
  String get routinesPillGentleStreak => 'Serie flessibile';

  @override
  String get routinesPillStrictStreak => 'Serie rigorosa';

  @override
  String get routinesHeatmapSectionLabel => 'ULTIME 12 SETTIMANE';

  @override
  String get routinesConsistencySectionLabel => 'COSTANZA · MEDIA DI 7 GIORNI';

  @override
  String get routinesEditButton => 'Modifica';

  @override
  String get routinesCompleteTodayButton => 'Completa oggi';

  @override
  String get routinesDeleteRoutineButton => 'Elimina routine';

  @override
  String get routinesTemplateSourceLabel => 'MODELLO DI ORIGINE';

  @override
  String get routinesIdentityLabel => 'IDENTITÀ · PERCHÉ';

  @override
  String get routinesNotesLabel => 'NOTE';

  @override
  String get routinesConsistencyChartEmpty =>
      'La curva della tua costanza apparirà qui dopo alcuni giorni completati.';

  @override
  String get routinesBuilderEditTopBar => 'Modifica';

  @override
  String get routinesBuilderNewTopBar => 'Nuova routine';

  @override
  String get routinesBuilderEditHeading => 'Modifica routine';

  @override
  String get routinesBuilderNewHeading => 'Routine da zero';

  @override
  String get routinesBuilderEditSubtitle =>
      'Aggiorna i campi di questa routine. I completamenti passati vengono conservati.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Aggiungi una tua routine invece di un modello. Tutto in una schermata.';

  @override
  String get routinesBuilderNameLabel => 'Nome';

  @override
  String get routinesBuilderNameHint =>
      'Ad es. 10 min di meditazione mattutina';

  @override
  String get routinesBuilderIdentityLabel => 'Identità · Perché (facoltativo)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Chi diventi grazie a questa routine? Le abitudini basate sull\'identità durano più a lungo.';

  @override
  String get routinesBuilderIdentityHint =>
      'Ad es. voglio essere una persona sana e disciplinata';

  @override
  String get routinesBuilderTrackTypeLabel => 'Come la monitori?';

  @override
  String get routinesKindCheckbox => 'Spunta';

  @override
  String get routinesKindQuantity => 'Conteggio';

  @override
  String get routinesKindDuration => 'Durata (min)';

  @override
  String get routinesKindTargetByDate => 'Entro una data';

  @override
  String get routinesKindAvoid => 'Smettere';

  @override
  String get routinesHealthSourceSteps => 'Passi';

  @override
  String get routinesHealthSourceSleep => 'Sonno';

  @override
  String get routinesHealthSourceWorkout => 'Allenamento';

  @override
  String get routinesModuleLifeChip => 'Vita';

  @override
  String get routinesWeekdayMon => 'Lun';

  @override
  String get routinesWeekdayTue => 'Mar';

  @override
  String get routinesWeekdayWed => 'Mer';

  @override
  String get routinesWeekdayThu => 'Gio';

  @override
  String get routinesWeekdayFri => 'Ven';

  @override
  String get routinesWeekdaySat => 'Sab';

  @override
  String get routinesWeekdaySun => 'Dom';

  @override
  String get routinesBuilderNotFoundSnack => 'Routine non trovata';

  @override
  String get routinesBuilderNameRequiredSnack =>
      'La routine deve avere un nome';

  @override
  String get routinesBuilderPickDaySnack => 'Scegli almeno un giorno';

  @override
  String get routinesAvoidExplainer =>
      'Routine per smettere: eviti qualcosa che non vuoi fare (alcol, schermi, fumo…). Segna ogni giorno senza: la tua serie conta i «giorni senza».';

  @override
  String get routinesTargetHint3 => 'Obiettivo (ad es. 3)';

  @override
  String get routinesUnitHintGlass => 'Unità (ad es. bicchiere)';

  @override
  String get routinesDurationHint20 => 'Durata in minuti (ad es. 20)';

  @override
  String get routinesTargetHint5 => 'Obiettivo (ad es. 5)';

  @override
  String get routinesUnitHintKg => 'Unità (ad es. kg)';

  @override
  String get routinesPickEndDate => 'Scegli data di fine';

  @override
  String get routinesHealthAutoLabel =>
      'Completamento automatico dai dati sanitari (facoltativo)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect segna automaticamente questa routine quando i passi giornalieri superano 7000. L\'autorizzazione viene richiesta sul dispositivo.';

  @override
  String get routinesHealthSleepExplainer =>
      'Questa routine si completa automaticamente quando il sonno notturno supera 6 ore (360 min). L\'autorizzazione viene richiesta sul dispositivo.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Questa routine si completa automaticamente quando quel giorno è registrato un allenamento. L\'autorizzazione viene richiesta sul dispositivo.';

  @override
  String get routinesAreaLabel => 'Quale area?';

  @override
  String get routinesFrequencyLabel => 'Frequenza';

  @override
  String get routinesFreqDailySegment => 'Ogni giorno';

  @override
  String get routinesFreqSpecificDaysSegment => 'Giorni specifici';

  @override
  String get routinesDescriptionLabel => 'Descrizione (facoltativa)';

  @override
  String get routinesDescriptionHint =>
      'Ad es. ogni giorno subito dopo il risveglio';

  @override
  String get routinesReminderLabel => 'Promemoria';

  @override
  String get routinesReminderNone => 'Nessun promemoria (aggiungine uno)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Di solito registri verso le $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Usa';

  @override
  String get routinesCriticalLabel => 'Routine essenziale';

  @override
  String get routinesCriticalSub =>
      'Saltare questa routine assegna alla giornata un punteggio «completata a metà»';

  @override
  String get routinesGentleStreakLabel => 'Serie flessibile';

  @override
  String get routinesGentleStreakSub =>
      'Attivo: 1 giorno saltato consentito. Disattivo: rigorosa, una sola mancanza azzera la serie.';

  @override
  String get routinesSaveChangesButton => 'Salva modifiche';

  @override
  String get routinesSaveRoutineButton => 'Salva routine';

  @override
  String get routinesInsightsTopBar => 'Analisi';

  @override
  String get routinesInsightsEmpty =>
      'Ancora nessuna routine. Le analisi appariranno qui quando ne avrai aggiunte e completate alcune.';

  @override
  String get routinesInsightsHeading => 'Analisi delle routine';

  @override
  String get routinesStatActive => 'Routine attive';

  @override
  String get routinesStatTotalCompletions => 'Completamenti totali';

  @override
  String get routinesStatLast30 => 'Ultimi 30 giorni';

  @override
  String get routinesStatConsistency => 'Costanza';

  @override
  String get routinesInsightMostConsistent => 'Più costante';

  @override
  String get routinesInsightStrongestWeekday => 'Il tuo giorno migliore';

  @override
  String get routinesModuleBreakdownLabel => 'DETTAGLIO PER MODULO';

  @override
  String get routinesHealthSectionLabel => 'SALUTE';

  @override
  String get routinesHealthSyncDescription =>
      'Legge passi, sonno e allenamenti da Apple Health / Health Connect e completa automaticamente le routine corrispondenti. L\'autorizzazione viene richiesta sul dispositivo.';

  @override
  String get routinesHealthSyncFailed =>
      'Impossibile leggere i dati sanitari: è necessaria l\'autorizzazione sul dispositivo.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Nessun dato sanitario corrispondente per completare le routine.';

  @override
  String get routinesHealthSyncBusy => 'Sincronizzazione…';

  @override
  String get routinesHealthSyncButton => 'Sincronizza con i dati sanitari';

  @override
  String get routinesValueCheckInEnterValue => 'Inserisci il valore di oggi';

  @override
  String get routinesValueCheckInValueHint => 'Valore';

  @override
  String get routinesValueCheckInNoteHint => 'Nota (facoltativa)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Inserisci un numero valido';

  @override
  String get routinesValueCheckInCancel => 'Annulla';

  @override
  String get routinesSaveButton => 'Salva';

  @override
  String get routinesTodaySectionLabel => 'LE MIE ROUTINE';

  @override
  String get routinesTodaySeeAll => 'Vedi tutte';

  @override
  String get routinesTodayEmptyTitle => 'Non hai ancora routine';

  @override
  String get routinesTodayEmptySubtitle =>
      'Scegli dalla libreria dei modelli o crea la tua routine';

  @override
  String get routinesTodayGentleStreakTooltip => 'Serie flessibile';

  @override
  String get routinesTodayCompleteTooltip => 'Completa';

  @override
  String get routinesMonthJan => 'Gen';

  @override
  String get routinesMonthFeb => 'Feb';

  @override
  String get routinesMonthMar => 'Mar';

  @override
  String get routinesMonthApr => 'Apr';

  @override
  String get routinesMonthMay => 'Mag';

  @override
  String get routinesMonthJun => 'Giu';

  @override
  String get routinesMonthJul => 'Lug';

  @override
  String get routinesMonthAug => 'Ago';

  @override
  String get routinesMonthSep => 'Set';

  @override
  String get routinesMonthOct => 'Ott';

  @override
  String get routinesMonthNov => 'Nov';

  @override
  String get routinesMonthDec => 'Dic';

  @override
  String get settingsTopBarTitle => 'Impostazioni';

  @override
  String get settingsHeroTitle => 'Io.';

  @override
  String get settingsSectionProfile => 'PROFILO';

  @override
  String get settingsRowIdentityTitle => 'La tua identità';

  @override
  String get settingsRowIdentitySub =>
      'Dati biometrici, obiettivi, orari del sonno';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Categorie archiviate';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Visualizza e ripristina ciò che hai archiviato';

  @override
  String get settingsRowMentorPersonaTitle => 'Personalità del mentore';

  @override
  String get settingsRowMentorPersonaSub => 'Scegli il tono del coach IA';

  @override
  String get settingsRowAiMemoryTitle => 'Memoria dell\'IA';

  @override
  String get settingsRowAiMemorySub =>
      'Informazioni che l\'IA ricorda su di te';

  @override
  String get settingsRowRoutinesTitle => 'Le mie routine';

  @override
  String get settingsRowRoutinesSub =>
      'Visualizza, completa e modifica le routine attive';

  @override
  String get settingsRowInsightsTitle => 'Analisi';

  @override
  String get settingsRowInsightsSub =>
      'Costanza, routine più stabile, dettaglio per modulo';

  @override
  String get settingsRowBrainSetupTitle => 'Configurazione di Brain';

  @override
  String get settingsRowBrainSetupSub =>
      'Inizializza Brain con profilo sanitario, situazione attuale e desiderata, obiettivi';

  @override
  String get settingsRowBrainInsightsTitle => 'Analisi di Brain';

  @override
  String get settingsRowBrainInsightsSub =>
      'Schemi tra aree diverse e domande personali a Brain';

  @override
  String get settingsRowZReportTitle => 'Z-Report (giornaliero)';

  @override
  String get settingsRowZReportSub =>
      'Registra la tua giornata in Brain ogni sera, a voce o per iscritto';

  @override
  String get settingsRowBrainSettingsTitle => 'Impostazioni di Brain';

  @override
  String get settingsRowBrainSettingsSub => 'Privacy e reimpostazione di Brain';

  @override
  String get settingsRowProgramsTitle => 'Programmi';

  @override
  String get settingsRowProgramsSub =>
      'Programmi su più giorni: ripartenza mattutina di 21 giorni, ecc.';

  @override
  String get settingsSectionFinance => 'FINANZE';

  @override
  String get settingsRowCategoryRulesTitle =>
      'Regole automatiche per le categorie';

  @override
  String get settingsRowCategoryRulesSub =>
      'Assegnazione esercente → categoria';

  @override
  String get settingsRowSubscriptionsTitle => 'Abbonamenti';

  @override
  String get settingsRowSubscriptionsSub =>
      'Monitora abbonamenti attivi e inutilizzati';

  @override
  String get settingsSectionAccount => 'ACCOUNT';

  @override
  String get settingsRowSignInTitle => 'Accedi / Registrati';

  @override
  String get settingsRowSignInSub => 'Per la sincronizzazione cloud';

  @override
  String get settingsRowSignOutTitle => 'Esci';

  @override
  String get settingsRowSignOutSub =>
      'La sincronizzazione cloud si interrompe su questo dispositivo';

  @override
  String get settingsSignOutDialogTitle => 'Uscire?';

  @override
  String get settingsSignOutDialogBody =>
      'I dati locali restano su questo dispositivo. La sincronizzazione cloud si sospende finché non accedi di nuovo.';

  @override
  String get settingsSignedOutSnack => 'Disconnessione effettuata.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Disconnessione effettuata su questo dispositivo. Non è stato possibile confermare la revoca della sessione sul server.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'Impossibile rimuovere le credenziali del fornitore. Prova a uscire di nuovo.';

  @override
  String get settingsRowPlansTitle => 'Piani / Passa a Premium';

  @override
  String get settingsRowPlansSub => 'Gratis / Premium — opzioni dello store';

  @override
  String get settingsSectionData => 'DATI';

  @override
  String get settingsRowCategoriesTitle => 'Categorie';

  @override
  String get settingsRowCategoriesSub =>
      'Categorie di monitoraggio attive e archiviate';

  @override
  String get settingsRowTrackersTitle => 'Misurazioni personalizzate';

  @override
  String get settingsRowTrackersSub =>
      'Monitora qualsiasi cosa con le tue metriche giornaliere';

  @override
  String get settingsRowTemplateLibraryTitle => 'Libreria dei modelli';

  @override
  String get settingsRowTemplateLibrarySub =>
      '60+ piani pronti · allenamento, alimentazione, finanze, abitudini';

  @override
  String get settingsRowSyncNowTitle => 'Sincronizza ora';

  @override
  String get settingsRowSyncNowSub => 'Sincronizzazione manuale con il cloud';

  @override
  String get settingsSyncStartedSnack => 'Sincronizzazione avviata.';

  @override
  String get settingsSyncDoneSnack =>
      'Sincronizzazione completata: i tuoi dati sono aggiornati.';

  @override
  String get settingsSyncHeldSub =>
      'Alcune registrazioni sono trattenute — tocca per rivederle';

  @override
  String get settingsSyncHeldDialogTitle => 'Record trattenuti';

  @override
  String get settingsSyncHeldDialogBody =>
      'Questo dispositivo è rimasto offline per più di 30 giorni, quindi alcune registrazioni non più presenti sul server non sono state caricate — un altro dispositivo potrebbe averle eliminate. La risincronizzazione salva prima un backup su questo dispositivo, poi carica lo stato completo dal server (vale il server, ciò che è eliminato resta eliminato) e reinvia le tue modifiche non inviate. Le modifiche alle registrazioni eliminate altrove vengono scartate.';

  @override
  String get settingsSyncResyncAction => 'Risincronizza';

  @override
  String settingsSyncResyncDone(int requeued, int discarded) {
    String _temp0 = intl.Intl.pluralLogic(
      requeued,
      locale: localeName,
      other: '$requeued modifiche reinviate',
      one: '$requeued modifica reinviata',
    );
    String _temp1 = intl.Intl.pluralLogic(
      discarded,
      locale: localeName,
      other: '$discarded scartate perché la registrazione è stata eliminata',
      one: '$discarded scartata perché la registrazione è stata eliminata',
    );
    return 'Risincronizzazione completata: $_temp0, $_temp1 altrove. Il backup resta su questo dispositivo.';
  }

  @override
  String get syncBackupsTitle => 'Backup di sincronizzazione';

  @override
  String get syncBackupsIntro =>
      'Prima di ogni risincronizzazione, le modifiche non inviate e le registrazioni trattenute vengono salvate su questo dispositivo. Il ripristino le riscrive e le invia di nuovo; il backup resta.';

  @override
  String get syncBackupsEmpty =>
      'Nessun backup per ora. Ne comparirà uno alla prima risincronizzazione.';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'registrazioni: $count',
      one: 'registrazioni: $count',
    );
    return '$when · $_temp0';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count altri';
  }

  @override
  String get syncBackupsRestoreAction => 'Ripristina';

  @override
  String syncBackupsRestored(int restored, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored registrazioni ripristinate',
      one: '$restored registrazione ripristinata',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other:
          '$skipped saltate (eliminate definitivamente o senza la misurazione)',
      one:
          '$skipped saltata (eliminata definitivamente o senza la misurazione)',
    );
    return '$_temp0, $_temp1.';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Il ripristino sovrascrive la versione attuale di queste registrazioni su questo dispositivo e, dopo la sincronizzazione, sugli altri tuoi dispositivi. Continuare?';

  @override
  String get settingsSyncBackupsRowTitle => 'Backup di sincronizzazione';

  @override
  String get settingsSyncBackupsRowSub =>
      'Record salvati prima della risincronizzazione';

  @override
  String get settingsSyncQuotaSnack =>
      'Lo spazio cloud è pieno. I nuovi dati e le modifiche più lunghe restano solo su questo dispositivo. Per fare spazio, elimina definitivamente delle categorie nel Centro archivi. Le modifiche degli altri tuoi dispositivi continuano ad arrivare.';

  @override
  String get settingsSyncTooLargeSnack =>
      'Una voce è troppo grande per essere sincronizzata. Resta su questo dispositivo e non blocca le altre.';

  @override
  String get settingsSyncQuotaRowSub =>
      'Cloud pieno: i nuovi dati restano su questo dispositivo';

  @override
  String get settingsSyncPausedSub =>
      'La sincronizzazione è in pausa da parte nostra. I tuoi dati sono al sicuro su questo dispositivo';

  @override
  String get settingsSyncPausedSnack =>
      'La sincronizzazione è in pausa da parte nostra per un po\'. I tuoi dati sono al sicuro su questo dispositivo e non è andato perso nulla. Riprenderà da sola più tardi.';

  @override
  String get syncReviewTitle => 'Modificato su due dispositivi';

  @override
  String syncReviewRowSub(int count) {
    return 'Da guardare: $count';
  }

  @override
  String get syncReviewIntro =>
      'Due dei tuoi dispositivi hanno modificato la stessa voce, oppure questo dispositivo non è riuscito a leggere la propria versione. La versione che vale è la prima. L’altra resta qui e viene rimossa 30 giorni dopo che l’hai vista.';

  @override
  String get syncReviewClock =>
      'Sono gli orologi dei dispositivi a decidere qual è la più recente. Se uno è sbagliato, può valere la versione sbagliata.';

  @override
  String get syncReviewSeenBefore => 'Già viste';

  @override
  String get syncReviewMore =>
      'Le due versioni differiscono anche in qualcosa che qui non è mostrato, ad esempio icona, colore o frequenza.';

  @override
  String get syncReviewEmpty => 'Niente da guardare.';

  @override
  String get syncReviewCounts => 'Questa versione vale';

  @override
  String get syncReviewOther => 'Questa versione non vale';

  @override
  String get syncReviewThisDevice => 'Questo dispositivo';

  @override
  String get syncReviewOtherDevice => 'Altro dispositivo';

  @override
  String get syncReviewDeleted => 'Eliminato';

  @override
  String get syncReviewSeen => 'Ho visto';

  @override
  String syncReviewDropped(int count) {
    return 'Versioni vecchie non più presenti perché l’elenco era pieno: $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return 'Salvati con una versione più recente di LifeOS: $count. Aggiorna l’app per vederli.';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return 'Non leggibili: $count. Restano sul server; riproveremo.';
  }

  @override
  String get syncRefusedNotYours =>
      'Le voci di un altro account non sono state mostrate.';

  @override
  String get syncUpdateAppSnack =>
      'Sincronizzazione completata. Alcune voci richiedono una versione più recente di LifeOS: aggiorna l’app.';

  @override
  String get settingsRowExportTitle => 'Esporta';

  @override
  String get settingsRowExportSub => 'Scarica JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Resoconto per il medico (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Condividi un riepilogo chiaro dei dati sanitari';

  @override
  String get doctorReportPeriodTitle => 'Periodo del resoconto';

  @override
  String get doctorReportPeriod7 => 'Ultimi 7 giorni';

  @override
  String get doctorReportPeriod30 => 'Ultimi 30 giorni';

  @override
  String get doctorReportPeriod90 => 'Ultimi 90 giorni';

  @override
  String get doctorReportNote =>
      'Il PDF viene generato in inglese per facilitarne la condivisione con i professionisti sanitari. Nulla lascia il dispositivo se non scegli di condividerlo.';

  @override
  String get doctorReportGenerate => 'Genera e condividi';

  @override
  String get settingsRowBackupTitle => 'Backup';

  @override
  String get settingsRowBackupSub => 'Backup locale parziale';

  @override
  String get settingsRowArchiveTitle => 'Archivio';

  @override
  String get settingsRowArchiveSub => 'Tutti i resoconti mensili';

  @override
  String get settingsSectionDiagnostics => 'DIAGNOSTICA';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnostica';

  @override
  String get settingsRowDiagnosticsSub =>
      'Registri sullo stato dell\'app, segnalazioni di arresto anomalo';

  @override
  String get settingsRowHealthLogsTitle => 'Registri sullo stato';

  @override
  String get settingsRowHealthLogsSub =>
      'Registro dettagliato sullo stato dell\'app';

  @override
  String get settingsRowPrivacyTitle => 'Privacy';

  @override
  String get settingsRowPrivacySub =>
      'Controlli sui dati e segnalazioni facoltative di arresto anomalo';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Informativa sulla privacy';

  @override
  String get settingsRowPrivacyPolicySub => 'Utilizzo dei dati, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'Condizioni d\'uso';

  @override
  String get settingsRowTermsSub =>
      'Condizioni di servizio, regole sugli abbonamenti';

  @override
  String get settingsSectionAccountActions => 'AZIONI SULL\'ACCOUNT';

  @override
  String get settingsRowDeleteAccountTitle =>
      'Elimina definitivamente il mio account';

  @override
  String get settingsRowDeleteAccountSub =>
      'Richiede l\'eliminazione online e cancella i dati di questo account su questo dispositivo.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Sistema operativo personale per la vita, progettato per l\'uso offline.';

  @override
  String get settingsDeleteDialogTitle => 'Elimina account';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'Se elimini l\'account, succede questo:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• L’app chiede al nostro server di eliminare il tuo account online e le registrazioni sincronizzate. Solo dopo che il server ha confermato l\'eliminazione cancella i dati di questo account su questo dispositivo; l\'area ospite e gli altri account di questo telefono restano. Se nessun altro ha dati sul telefono, tutto ciò che contiene viene cancellato e l\'app riparte dalla configurazione. Se l\'app non riesce a verificarlo, cancella solo i dati di questo account. I file delle versioni precedenti dell\'app che non appartengono a nessun account restano finché qualcun altro usa il telefono. Se l’eliminazione non riesce o non può essere confermata, su questo dispositivo non viene cancellata alcuna registrazione (le chiavi che hai inserito tu per servizi di dati esterni vengono rimosse per prime); vedrai cosa è ancora presente e potrai riprovare.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Se hai un abbonamento attivo, devi annullarlo separatamente anche nell\'App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Questa operazione non può essere annullata.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Per confermare, scrivi «DELETE» qui sotto:';

  @override
  String get settingsCancelButton => 'Annulla';

  @override
  String get settingsDeleteAccountButton => 'Elimina il mio account';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'Eliminazione dell\'account online non confermata';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'I dati su questo dispositivo sono stati cancellati. Non abbiamo potuto confermare l\'eliminazione dell\'account online e dei dati cloud, che potrebbero ancora esistere. Accedi di nuovo per richiedere l\'eliminazione oppure contatta l\'assistenza tramite i recapiti nell\'informativa sulla privacy.';

  @override
  String get settingsAccountDeletedSnack =>
      'Il tuo account è stato eliminato. Disconnessione...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Impossibile eliminare l\'account: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Ignora';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsDomainFinance => 'Finanze';

  @override
  String get settingsDomainLife => 'Vita';

  @override
  String get settingsDomainHealth => 'Salute';

  @override
  String get settingsDomainVehicle => 'Veicolo';

  @override
  String get settingsDomainCalendar => 'Calendario';

  @override
  String get settingsDomainEducation => 'Formazione';

  @override
  String get settingsMemoryHero => 'Cosa ricorda l\'IA.';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count INFORMAZIONI SALVATE',
      one: '$count INFORMAZIONE SALVATA',
    );
    return '$_temp0';
  }

  @override
  String get settingsMemoryComposerHint => 'Aggiungi una nuova informazione...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'Non è stato possibile confermare il salvataggio. Il testo inserito non è stato cancellato.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'Non è stato possibile confermare l\'eliminazione.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Salverò il testo così come lo hai scritto, senza categoria.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Tutte · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Salute · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Finanze · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Formazione · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Vita · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Veicolo · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'Queste sono le note salvate. Puoi aggiungerle o rimuoverle qui.';

  @override
  String get settingsMemoryCategoriesTitle => 'Cosa può imparare la memoria';

  @override
  String get settingsMemoryCategoriesSub =>
      'Impara dalle voci che hai confermato. Disattivare una categoria elimina ciò che ne è stato appreso.';

  @override
  String get settingsMemoryCategoryRelationships => 'Relazioni';

  @override
  String get settingsMemoryLearning => 'Impara dai miei dati';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Non ancora risposto: non si impara nulla da qui finché non lo attivi.';

  @override
  String get settingsMemoryReset => 'Reimposta memoria';

  @override
  String get settingsMemoryResetConfirm =>
      'Dimenticare tutto ciò che la memoria ha salvato? Gli schemi appresi non torneranno da soli.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Appreso dalle tue voci · eliminato se quelle voci vengono eliminate';

  @override
  String get mentorNoticeTitle => 'Il tuo mentore';

  @override
  String get mentorNoticeBody =>
      'C’è un’osservazione dalle tue registrazioni. Apri l’app e guarda in «Analisi».';

  @override
  String get settingsMentorNoticeTitle => 'Nota del mentore';

  @override
  String get settingsMentorNoticeSub =>
      'Una breve nota quando c’è un’osservazione dai dati che hai confermato. L’osservazione e la fonte si leggono nell’app. Senza dati su cui basarsi non viene inviata. Se hai scelto «Giornaliera» e hai un promemoria di routine, arriva al suo interno invece che a parte.';

  @override
  String get settingsMentorNoticeDaily => 'Giornaliera';

  @override
  String get settingsMentorNoticeWeekly => 'Settimanale';

  @override
  String get settingsMentorNoticeOff => 'Disattivata';

  @override
  String get mentorAskSectionLabel => 'CHIEDI AI TUOI DATI';

  @override
  String get mentorAskHelper =>
      'Le risposte vengono solo dai dati confermati, con la fonte sotto. Funziona offline.';

  @override
  String get mentorAskHint => 'es. come va il mio sonno?';

  @override
  String get mentorAskButton => 'Chiedi';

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
      other: '$recentDays giorni',
      one: '$recentDays giorno',
    );
    String _temp1 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays giorni',
      one: '$baselineDays giorno',
    );
    return '$label: media $recent negli ultimi 7 giorni ($_temp0), $baseline nei 30 giorni precedenti ($_temp1).';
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
      other: '$recentDays giorni',
      one: '$recentDays giorno',
    );
    return '$label: media $recent negli ultimi 7 giorni ($_temp0); niente di precedente da confrontare.';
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
      other: '$baselineDays giorni',
      one: '$baselineDays giorno',
    );
    return '$label: nessun dato negli ultimi 7 giorni; media $baseline nei 30 giorni precedenti ($_temp0).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: nessun dato negli ultimi 37 giorni.';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'Fonte: $_temp0 dei tuoi dati. Un andamento non è una causa.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'Non ho collegato la domanda ai tuoi dati. Hai dati per: $list.';
  }

  @override
  String get mentorAnswerNoRecords => 'Non ci sono ancora dati per rispondere.';

  @override
  String get peopleSuggestLabel => 'Collega a una scheda persona (facoltativo)';

  @override
  String get peopleTitle => 'Persone';

  @override
  String get peopleSettingsSub => 'Schede persona, solo su questo dispositivo';

  @override
  String get peopleIntro =>
      'Quando scrivi di qualcuno, puoi collegarlo a una scheda nella schermata di conferma. Le schede restano su questo dispositivo e non vengono mai inviate.';

  @override
  String get peopleEmpty => 'Nessuna scheda persona ancora.';

  @override
  String get peopleOff =>
      'Le relazioni sono disattivate nelle impostazioni della memoria, quindi le schede sono nascoste e non vengono suggeriti nomi.';

  @override
  String peopleMentionCount(int count) {
    return 'Menzioni: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Ultima: $date';
  }

  @override
  String get peopleDeleteTitle => 'Eliminare questa scheda?';

  @override
  String get peopleDeleteBody =>
      'La scheda e i suoi collegamenti vengono rimossi. Le tue note restano.';

  @override
  String get relatedRecordsTitle => 'Voci correlate';

  @override
  String onThisDayTitle(String date) {
    return 'UN ANNO FA OGGI · $date';
  }

  @override
  String get onThisDaySource => 'Fonte: i tuoi dati confermati di quel giorno.';

  @override
  String get onThisDayShowFeelings => 'Mostra come mi sentivo quel giorno';

  @override
  String memoryAddedLine(String sentence) {
    return 'Aggiunto alla memoria: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Annulla';

  @override
  String memoryProposalLine(String sentence) {
    return 'Tenere in memoria? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Tieni';

  @override
  String get memoryProposalNo => 'No';

  @override
  String get memoryFactPending =>
      'Proposto, non in memoria finché non lo tieni';

  @override
  String get memoryFactUnsupported =>
      'I numeri non lo sostengono più · non usato';

  @override
  String get memoryFactKept =>
      'Appreso dalle tue voci · in memoria, puoi cancellarlo qui';

  @override
  String get memoryChatKnowsNothing =>
      'Non ho ancora imparato niente su di te.';

  @override
  String get memoryChatKnows => 'Ecco cosa so di te:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'Dimentico questo? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return 'Cambiare “$fact” in “$words”?';
  }

  @override
  String get memoryChatChoose => 'Corrispondono più elementi. Quale intendi?';

  @override
  String get memoryChatDone =>
      'Fatto. La modifica è visibile nella schermata della memoria.';

  @override
  String get memoryChatNotFound =>
      'Niente di ciò che so corrisponde a queste parole. Non è cambiato nulla.';

  @override
  String get memoryChatFailed =>
      'Non è stato possibile salvare. Non è cambiato nulla.';

  @override
  String get memoryChatUnchanged => 'Va bene, non è cambiato nulla.';

  @override
  String get memoryChatForget => 'Dimentica';

  @override
  String get memoryChatChange => 'Cambia';

  @override
  String get settingsMentorSaveButton => 'Seleziona uno stile';

  @override
  String get settingsMentorSectionLabel => 'PERSONALITÀ DEL MENTORE';

  @override
  String get settingsMentorIntroQuote =>
      'Scegli un tono. Gli esempi qui sotto mostrano ogni stile.';

  @override
  String get settingsMentorPersonaCalmName => 'Coach tranquillo';

  @override
  String get settingsMentorPersonaToughName => 'Coach esigente';

  @override
  String get settingsMentorPersonaStoicName => 'Saggio stoico';

  @override
  String get settingsMentorFooter =>
      'Tocca uno stile per selezionarlo. Puoi modificare la scelta qui.';

  @override
  String get settingsProfileAppBarTitle => 'Profilo';

  @override
  String get settingsProfileSectionPersonal => 'Informazioni personali';

  @override
  String get settingsProfileFieldFullName => 'Nome e cognome';

  @override
  String get settingsProfileFieldEmail => 'Email';

  @override
  String get settingsProfileFieldBirthDate => 'Data di nascita';

  @override
  String get settingsProfileFieldGender => 'Genere';

  @override
  String get settingsProfileFieldHeight => 'Altezza (cm)';

  @override
  String get settingsProfileFieldWeight => 'Peso (kg)';

  @override
  String get settingsProfileGenderMale => 'Maschio';

  @override
  String get settingsProfileGenderFemale => 'Femmina';

  @override
  String get settingsProfileGenderOther => 'Altro';

  @override
  String get settingsProfileFieldBloodType => 'Gruppo sanguigno';

  @override
  String get settingsProfileFieldChronicDiseases => 'Condizioni croniche';

  @override
  String get settingsProfileFieldAllergies => 'Allergie';

  @override
  String get settingsProfileAllergiesHint => 'Separa con virgole';

  @override
  String get settingsProfileSectionGoals => 'Obiettivi';

  @override
  String get settingsProfileGoalDailyCalories => 'Calorie giornaliere';

  @override
  String get settingsProfileGoalDailyWater => 'Acqua giornaliera';

  @override
  String get settingsProfileGoalSleep => 'Obiettivo sonno';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Attività fisica settimanale';

  @override
  String get settingsProfileGoalMonthlySavings => 'Risparmio mensile';

  @override
  String get settingsProfileGoalYearlyReading => 'Lettura annuale';

  @override
  String get settingsProfileUnitHours => 'ore';

  @override
  String get settingsProfileUnitDays => 'giorni';

  @override
  String get settingsProfileUnitBooks => 'libri';

  @override
  String get settingsProfileSectionPreferences => 'Preferenze';

  @override
  String get settingsProfileFieldLanguage => 'Lingua';

  @override
  String get settingsProfileFieldTheme => 'Tema';

  @override
  String get settingsProfileUpdateButton => 'Aggiorna profilo';

  @override
  String get settingsProfileUpdatedSnack => 'Profilo aggiornato';

  @override
  String get todayDomainFinance => 'Finanze';

  @override
  String get todayDomainEducation => 'Formazione';

  @override
  String get todayDomainLife => 'Vita';

  @override
  String get todayDomainVehicle => 'Veicolo';

  @override
  String get todayGreetingMorning => 'Buongiorno';

  @override
  String get todayGreetingAfternoon => 'Buon pomeriggio';

  @override
  String get todayGreetingEvening => 'Buonasera';

  @override
  String get todayGreetingNight => 'Buonanotte';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return '$_temp0';
  }

  @override
  String get todaySectionQuickAdd => 'AGGIUNTA RAPIDA';

  @override
  String get todayQuickChipWeight => '+ peso';

  @override
  String get todayQuickChipMeal => '+ pasto';

  @override
  String get todayQuickChipTransaction => '+ transazione';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ umore';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'DIARIO';

  @override
  String get todayJournalHint => 'Che cosa hai in mente oggi?';

  @override
  String get todayJournalSave => 'Salva →';

  @override
  String get todayJournalDefaultTitle => 'Diario';

  @override
  String get todayMonthJanuary => 'Gennaio';

  @override
  String get todayMonthFebruary => 'Febbraio';

  @override
  String get todayMonthMarch => 'Marzo';

  @override
  String get todayMonthApril => 'Aprile';

  @override
  String get todayMonthMay => 'Maggio';

  @override
  String get todayMonthJune => 'Giugno';

  @override
  String get todayMonthJuly => 'Luglio';

  @override
  String get todayMonthAugust => 'Agosto';

  @override
  String get todayMonthSeptember => 'Settembre';

  @override
  String get todayMonthOctober => 'Ottobre';

  @override
  String get todayMonthNovember => 'Novembre';

  @override
  String get todayMonthDecember => 'Dicembre';

  @override
  String get todayWeekdayMonday => 'Lunedì';

  @override
  String get todayWeekdayTuesday => 'Martedì';

  @override
  String get todayWeekdayWednesday => 'Mercoledì';

  @override
  String get todayWeekdayThursday => 'Giovedì';

  @override
  String get todayWeekdayFriday => 'Venerdì';

  @override
  String get todayWeekdaySaturday => 'Sabato';

  @override
  String get todayWeekdaySunday => 'Domenica';

  @override
  String get todayWeekdayShortMon => 'Lun';

  @override
  String get todayWeekdayShortTue => 'Mar';

  @override
  String get todayWeekdayShortWed => 'Mer';

  @override
  String get todayWeekdayShortThu => 'Gio';

  @override
  String get todayWeekdayShortFri => 'Ven';

  @override
  String get todayWeekdayShortSat => 'Sab';

  @override
  String get todayWeekdayShortSun => 'Dom';

  @override
  String get todayTabToday => 'Oggi';

  @override
  String get todayTabAreas => 'Esplora';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aree',
      one: '$count area',
    );
    return '$_temp0';
  }

  @override
  String get discoverAskInChat => 'Chiedi in chat';

  @override
  String get discoverNotMedical => 'Questo non è un parere medico.';

  @override
  String get discoverNotInvestment => 'Non è consulenza di investimento.';

  @override
  String get discoverLensesTitle => 'Prospettive da esplorare';

  @override
  String get discoverLensEducationWorkTitle => 'Formazione e lavoro';

  @override
  String get discoverLensLifeQuestion => 'Obiettivi, routine, date importanti';

  @override
  String get discoverLensFinanceQuestion =>
      'Dove vanno i tuoi soldi nei prossimi 30 giorni?';

  @override
  String get discoverLensHealthQuestion =>
      'Solo i segnali di salute che attivi';

  @override
  String get discoverLensEducationWorkQuestion =>
      'Il tuo piano di concentrazione e studio';

  @override
  String get discoverLensAssetsQuestion => 'Garanzie, polizze e manutenzione';

  @override
  String get todayTabInsights => 'Analisi';

  @override
  String get todayTabMe => 'Io';

  @override
  String get todayHowComputedHeader => 'COME VIENE CALCOLATO';

  @override
  String get todaySleepTitle => 'Sonno';

  @override
  String get todaySleepManualEntryHeader => 'INSERIMENTO MANUALE DEL SONNO';

  @override
  String get todaySleepBedtime => 'Ora di coricarsi';

  @override
  String get todaySleepWaketime => 'Ora del risveglio';

  @override
  String get todaySleepSol => 'Addormentamento (SOL)';

  @override
  String get todaySleepWaso => 'Risvegli notturni (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count min';
  }

  @override
  String get todaySleepSave => 'Salva dati del sonno';

  @override
  String get todaySaved => 'Salvato';

  @override
  String get todaySectionLast7Days => 'ULTIMI 7 GIORNI';

  @override
  String get todayStressTitle => 'Stress';

  @override
  String get todayStressFactorBreakdownHeader => 'DETTAGLIO DEI FATTORI';

  @override
  String get todayStressManualInputsHeader => 'DATI MANUALI (FACOLTATIVI)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'FC a riposo (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Salva punteggio di stress';

  @override
  String get todayStressFactorDefaultSuffix => ' (predefinito)';

  @override
  String get todayDietTitle => 'Alimentazione';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '$kcal kcal rimanenti';
  }

  @override
  String get todayDietCustomFoodHeader => 'AGGIUNGI ALIMENTO PERSONALIZZATO';

  @override
  String get todayDietFoodNameHint => 'Nome dell\'alimento';

  @override
  String get todayAddButton => 'Aggiungi';

  @override
  String get todayHydrationGoalTitle => 'Obiettivo giornaliero d\'acqua';

  @override
  String get todayHydrationTitle => 'Idratazione';

  @override
  String get todaySectionQuickAddShort => 'AGGIUNTA RAPIDA';

  @override
  String get todayHydrationCustomMlHint => 'ml personalizzati';

  @override
  String get todayHydrationTodaysLogHeader => 'REGISTRO DI OGGI';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '1 registrazione',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'Ancora nessuna registrazione.';

  @override
  String get todayMedsTitle => 'Farmaci e integratori';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total assunti';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count rimanenti';
  }

  @override
  String get todayMedsGroupMeds => 'FARMACI';

  @override
  String get todayMedsGroupSupplements => 'INTEGRATORI';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'NON ASSUNTI OGGI ($count)';
  }

  @override
  String get todayMedsTaken => 'Assunto';

  @override
  String get todayMedsTapToTake => 'Tocca per segnare l\'assunzione';

  @override
  String get todayMoodTitle => 'Monitoraggio dell\'umore';

  @override
  String get todayMoodEnergyLevel => 'Livello di energia';

  @override
  String get todayMoodAnxietyLevel => 'Livello di ansia';

  @override
  String get todayMoodEmotionsHeader => 'EMOZIONI';

  @override
  String get todayMoodStressTriggersHeader => 'FATTORI DI STRESS';

  @override
  String get todayMoodGratitudeHeader => 'PER COSA PROVI GRATITUDINE OGGI?';

  @override
  String get todayMoodGratitudeHint => 'La tua nota di gratitudine...';

  @override
  String get todayMoodJournalNoteHeader => 'NOTA DEL DIARIO';

  @override
  String get todayMoodJournalNoteHint => 'Com\'è andata la giornata...';

  @override
  String get todayMoodSelectorHeader => 'COME TI SENTI OGGI?';

  @override
  String get todayMoodLabelVeryBad => 'Molto male';

  @override
  String get todayMoodLabelBad => 'Male';

  @override
  String get todayMoodLabelNormal => 'Normale';

  @override
  String get todayMoodLabelGood => 'Bene';

  @override
  String get todayMoodLabelVeryGood => 'Molto bene';

  @override
  String get todayMoodSavedSnack => 'Il tuo umore è stato salvato';

  @override
  String get todaySaveButton => 'Salva';

  @override
  String get todayCardioTitle => 'Cardio';

  @override
  String get todayCardioCustomMinutesHint => 'Minuti personalizzati';

  @override
  String get todaySaveButtonAlt => 'Salva';

  @override
  String get todayWorkoutTitle => 'Allenamento';

  @override
  String get todayWorkoutRestDay => 'Giorno di riposo: nessun allenamento.';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total serie completate',
      one: '$total serie completata',
    );
    return '$done/$_temp0';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Serie $number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ripetizioni',
      one: '$count ripetizione',
    );
    return '$_temp0';
  }

  @override
  String get todayStretchTitle => 'Stretching e mobilità';

  @override
  String get todayLifestyleTitle => 'Diario dello stile di vita';

  @override
  String get todayLifestyleCaffeine => 'Caffeina';

  @override
  String get todayLifestyleCaffeineSub => 'tazze oggi';

  @override
  String get todayLifestyleAlcohol => 'Alcol';

  @override
  String get todayLifestyleAlcoholSub => 'unità oggi';

  @override
  String get todayLifestyleScreenTime => 'Tempo davanti allo schermo';

  @override
  String get todayLifestyleOutdoorTime => 'Tempo all\'aperto';

  @override
  String get todayLifestyleSocial => 'Interazioni sociali';

  @override
  String get todayLifestyleSocialSub => 'legami significativi';

  @override
  String get todayLifestyleStressLevel => 'Livello di stress';

  @override
  String get todayLifestyleStressCalm => 'Calmo';

  @override
  String get todayLifestyleStressMax => 'Max';

  @override
  String get todayLifestyleNotes => 'Note';

  @override
  String get todayLifestyleNotesHint => 'Qualcosa di rilevante oggi...';

  @override
  String get todayLifestyleSave => 'Salva diario';

  @override
  String get todayLifestyleSavedSnack => 'Diario dello stile di vita salvato';

  @override
  String authResetLinkSent(Object email) {
    return 'Se un account usa $email, un link di reimpostazione è in arrivo.';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Valore ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Formazione · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · limite superato';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other:
          '$habitCount abitudini attive · serie di $streak giorni con registrazioni',
      one: '1 abitudine attiva · serie di $streak giorni con registrazioni',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total completate oggi';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks settimane rimanenti',
      one: '$weeks settimana rimanente',
    );
    return '$_temp0';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Priorità $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Vuoi davvero eliminare l\'obiettivo «$title»?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · ciclo $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'Ciclo $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '«Al ritmo attuale, con DCA trimestrale e risparmio del 38%, sarai finanziariamente libero a $age anni.»';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years anni',
      one: '$years anno',
    );
    return 'tra $_temp0 · tasso di prelievo sostenibile del 4%';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'Programma $title avviato';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Vita · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragrafi sono ancora invariati',
      one: '$count paragrafo è ancora invariato',
    );
    return '«L\'hai scritto a dicembre 2025 e riletto 3 volte negli ultimi 4 mesi. $_temp0.»';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'REGISTRAZIONI DI OGGI ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '$count registrazione',
    );
    return '$value $unit • $_temp0';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '$count registrazione',
    );
    return '$_temp0';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Valore: $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '$count elemento',
    );
    return '$_temp0';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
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
      other: '$total giorni',
      one: '$total giorno',
    );
    return 'Il tuo percorso «$programName» è completo. Hai completato $completed/$_temp0 ($consistency% di costanza)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays giorni',
      one: '$missedDays giorno',
    );
    return ' · hai saltato $_temp0';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'La settimana $week è finita e hai completato quasi ogni giorno ($days/7). Stai prendendo il ritmo di «$program»: non dimenticare quanto prima ti sembrava difficile. La scorsa settimana poteva sembrarti lontano; ora sta diventando un\'abitudine. Questo ritmo è ottimo.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Hai fatto il tuo passo in $days/7 giorni nella settimana $week. Corpo e mente si stanno adattando: sei oltre la metà ed è un ritmo sostenibile. Che cosa avevano in comune i giorni in cui hai mantenuto l\'impegno? Prova a conservare quel contesto la prossima settimana.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 nella settimana $week. Non è poco: è più di zero. Non rimproverarti per i giorni saltati; il motivo non è la pigrizia, ma uno stimolo mancante o una difficoltà eccessiva. Riduci un passo: ad esempio prova 3 minuti invece di 10. Riparti la prossima settimana.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'La settimana $week è finita. L\'abitudine non ha ancora preso piede e va bene così. All\'inizio, molte persone cadono, si rialzano e riprovano. Il programma non ti mette fretta: puoi ricominciare dal giorno 1 quando vuoi. Che cosa mancava questa settimana? Sistema quel punto e torna al programma.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Ogni giorno alle $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volte',
      one: '$count volta',
    );
    return '$name · $_temp0 negli ultimi 30 giorni';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routine completate',
      one: '$count routine completata',
    );
    return '✓ $_temp0 dai dati sanitari.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ «$name» completata per oggi';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total routine salvate',
      one: '$total routine salvata',
    );
    return '$_temp0';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · da un modello o da zero';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown visualizzate';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '«$name» verrà eliminata. Questa operazione non può essere annullata.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Promemoria $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ «$name» aggiornata';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Routine «$name» creata';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Termine: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Obiettivo: $target · che cosa hai fatto oggi?';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proposte di esperti',
      one: '$count proposta di esperti',
    );
    return '$_temp0 · scegli → personalizza → usa';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelli',
      one: '$count modello',
    );
    return '$_temp0';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passaggi',
      one: '$count passaggio',
    );
    return '$_temp0';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Modello';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '$count elemento',
    );
    return '$_temp0';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Personalizzazione di «$title» in arrivo';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Nessun risultato per «$query»';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '«Email e password sono obbligatorie.»';

  @override
  String get authErrorPasswordPolicy =>
      '«La password non soddisfa i requisiti di sicurezza.»';

  @override
  String get authConfirmEmailNotice =>
      '«Controlla l\'email e conferma il tuo account.»';

  @override
  String get authErrorCredentialsMismatch =>
      '«Email o password non corrispondono. Vuoi riprovare?»';

  @override
  String get authForgotPasswordTitle => 'Reimposta password';

  @override
  String get authForgotPasswordBody =>
      'Verrà inviato un link di reimpostazione al tuo indirizzo email.';

  @override
  String get authEmailHint => 'Email';

  @override
  String get authCancel => 'Annulla';

  @override
  String get authSend => 'Invia';

  @override
  String get authErrorValidEmailRequired =>
      '«È necessario un indirizzo email valido.»';

  @override
  String get authWelcomeTitle => 'Ti diamo il benvenuto in\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '«I tuoi dati appartengono a te.»';

  @override
  String get authEmailLabel => 'EMAIL';

  @override
  String get authEmailSampleHint => 'nome@example.com';

  @override
  String get authPasswordLabel => 'PASSWORD';

  @override
  String get authForgotPasswordLink => 'Ho dimenticato la password';

  @override
  String get authPasswordMinHint => 'almeno 8 caratteri';

  @override
  String get authPasswordRuleMinLength => 'Almeno 8 caratteri';

  @override
  String get authPasswordRuleUppercase => 'Almeno 1 lettera maiuscola';

  @override
  String get authPasswordRuleLowercase => 'Almeno 1 lettera minuscola';

  @override
  String get authPasswordRuleDigit => 'Almeno 1 cifra';

  @override
  String get authPasswordRuleSpecial =>
      'Almeno 1 carattere speciale (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Potrebbe esistere già un account con questa e-mail. Prova ad accedere o a reimpostare la password.';

  @override
  String get authErrorLabel => 'ERRORE';

  @override
  String get authCreateAccount => 'Crea account';

  @override
  String get authSignIn => 'Accedi';

  @override
  String get authLegalPrefix => 'Continuando, accetti le ';

  @override
  String get authTermsOfUse => 'Condizioni d\'uso';

  @override
  String get authLegalAnd => ' e l\'';

  @override
  String get authPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Accedi';

  @override
  String get authSignUpTab => 'Registrati';

  @override
  String get routinesDeleteConfirmTitle => 'Eliminare la routine?';

  @override
  String get routinesDeleteCancel => 'Annulla';

  @override
  String get routinesDeleteConfirmButton => 'Elimina';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ «$name» completata oggi';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '«$name» eliminata';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ «$name» completata';
  }

  @override
  String get routineReminderChannelName => 'Promemoria delle routine';

  @override
  String get routineReminderChannelDesc =>
      'Promemoria giornalieri per le tue routine';

  @override
  String get routineReminderTitle => 'È ora di una routine';

  @override
  String get routineReminderBodyCalm =>
      'Un piccolo invito: la tua routine ti aspetta, quando vuoi.';

  @override
  String get routineReminderBodyTough =>
      'Niente scuse. Completa la routine di oggi, adesso.';

  @override
  String get routineReminderBodyStoic =>
      'Questa routine dipende da te. Prenditene cura.';

  @override
  String get routineReminderActionDone => 'Fatto';

  @override
  String get logEditTopBarLabel => 'Registro · Modifica';

  @override
  String get logEditTitle => 'Verifica giornaliera';

  @override
  String get logEditSearchHint => 'Cerca categoria';

  @override
  String get logEditNoValueYet => 'Ancora nessun valore';

  @override
  String get logEditNoRecordsYet => 'Ancora nessuna registrazione';

  @override
  String get logEditSaveButton => 'Salva';

  @override
  String get logEditCancelButton => 'Annulla';

  @override
  String get logEditTextLabel => 'Testo';

  @override
  String get lifeMilestoneCancelButton => 'Annulla';

  @override
  String get lifeMilestoneAddButton => 'Aggiungi';

  @override
  String get healthBodyLastMeasurementMeta =>
      'ULTIMA MISURAZIONE · STAMATTINA 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'ULTIMO AGGIORNAMENTO · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Valore';

  @override
  String get healthBloodworkSaveButton => 'Salva';

  @override
  String get financeBudgetMonthHeader => 'QUESTO MESE · APRILE';

  @override
  String get financeSubsRoleTagFinance => 'FINANZE';

  @override
  String get financeSubsSectionActive => 'ATTIVI · 5';

  @override
  String get financeSubsSectionUnused => 'INUTILIZZATI · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Configurazione Vita';

  @override
  String get onboardingFlowSkip => 'Salta';

  @override
  String get onboardingFlowNext => 'Avanti';

  @override
  String get onboardingFlowBuilding => 'Creazione...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Chi vuoi diventare?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Descrivi la persona che aspiri a diventare.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'Ad es. una persona creativa, disciplinata e finanziariamente indipendente che vive secondo le proprie scelte.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'ETICHETTE DELL\'IDENTITÀ';

  @override
  String get onboardingFlowLifeDomainTitle => 'Priorità nella vita';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Valuta quanto conta ogni area nella tua vita (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Salute';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finanze';

  @override
  String get onboardingFlowLifeDomainEducation => 'Formazione';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Relazioni';

  @override
  String get onboardingFlowLifeDomainMindset => 'Mentalità';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Libertà';

  @override
  String get onboardingFlowLifeVisionTitle => 'Visione a lungo termine';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Aggiungi obiettivi per diversi orizzonti temporali.';

  @override
  String get onboardingFlowLifeAddGoal => 'Aggiungi obiettivo';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Orizzonte';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Titolo';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Traguardo misurabile';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'Ad es. \$100k di patrimonio netto';

  @override
  String get onboardingFlowCancel => 'Annulla';

  @override
  String get onboardingFlowAdd => 'Aggiungi';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Direzione strategica';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'Che cosa guida le tue decisioni quest\'anno?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel =>
      'OBIETTIVO PRINCIPALE DI QUEST\'ANNO';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'Ad es. costruire l\'indipendenza finanziaria con la mia startup';

  @override
  String get onboardingFlowLifeChangeLabel => 'COSA DEVE CAMBIARE';

  @override
  String get onboardingFlowLifeChangeHint =>
      'Ad es. smettere di rimandare le sessioni di lavoro approfondito';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Regola di coerenza';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Quando una giornata deve essere considerata coerente con i tuoi obiettivi?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Completa almeno 1 attività essenziale';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Registra almeno 3 ore produttive';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Segui la tua routine giornaliera';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Regola personalizzata';

  @override
  String get onboardingFlowLifeFinishButton => 'Termina la configurazione Vita';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Configurazione Formazione';

  @override
  String get onboardingFlowEducationFocusTitle => 'Priorità attuale';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Qual è il tuo principale obiettivo di studio o carriera in questo momento?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSITÀ';

  @override
  String get onboardingFlowEducationFocusExam => 'ESAME';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'CAMBIO DI CARRIERA';

  @override
  String get onboardingFlowEducationFocusSkillBuilding =>
      'SVILUPPO DI COMPETENZE';

  @override
  String get onboardingFlowEducationInterestTagsLabel =>
      'Etichette degli interessi';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Obiettivo settimanale';

  @override
  String get onboardingFlowEducationItemsTitle => 'Argomenti di studio';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Aggiungi i corsi, i libri o i progetti a cui stai lavorando.';

  @override
  String get onboardingFlowEducationAddItem => 'Aggiungi argomento';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'Ad es. Analisi 101, corso intensivo di Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Disponibilità settimanale';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'In quali giorni puoi studiare?';

  @override
  String get onboardingFlowDayMonday => 'Lunedì';

  @override
  String get onboardingFlowDayTuesday => 'Martedì';

  @override
  String get onboardingFlowDayWednesday => 'Mercoledì';

  @override
  String get onboardingFlowDayThursday => 'Giovedì';

  @override
  String get onboardingFlowDayFriday => 'Venerdì';

  @override
  String get onboardingFlowDaySaturday => 'Sabato';

  @override
  String get onboardingFlowDaySunday => 'Domenica';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Creazione dell\'orario';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Abbiamo distribuito equamente i tuoi minuti settimanali. Modificali se necessario.';

  @override
  String get onboardingFlowEducationScheduleEmpty => 'Nessun orario creato.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Rivedi e crea';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Il tuo ambiente di apprendimento è pronto.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Concentrazione';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Argomenti attivi';

  @override
  String get onboardingFlowEducationFinishButton => 'Termina la configurazione';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Valore attuale (\$)';

  @override
  String get templatesLibraryTitle => 'Libreria dei modelli';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Modelli · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Routine da zero';

  @override
  String get templatesReadyHeading => 'Modelli pronti';

  @override
  String get templatesRecommendCta =>
      'Non sai da dove iniziare? Ti propongo un punto di partenza basato su evidenze scientifiche.';

  @override
  String get templatesSearchHint => 'Cerca modelli...';

  @override
  String get templatesDomainAll => 'Tutte';

  @override
  String get templatesNoMatch => 'Nessun modello corrispondente';

  @override
  String get templatesNotFoundTitle => 'Modello non trovato';

  @override
  String get templatesNotFoundHeading => 'Questo modello non esiste';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'DESCRIZIONE';

  @override
  String get templatesSectionWhy => 'PERCHÉ QUESTO?';

  @override
  String get templatesSectionContents => 'CONTENUTI';

  @override
  String get templatesSectionEvidence => 'BASI SCIENTIFICHE';

  @override
  String get templatesUseCta => 'Usa questo modello';

  @override
  String get templatesCustomizeFirst => 'Personalizza prima';

  @override
  String get templatesStartStepByStep => 'Inizia passo dopo passo';

  @override
  String templatesAddedToList(Object title) {
    return '✓ «$title» aggiunto alla lista delle routine';
  }

  @override
  String get templatesPlayerTitle => 'Passo dopo passo';

  @override
  String get templatesNoSteps => 'Questo modello non ha passaggi';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'PASSAGGIO $number';
  }

  @override
  String get templatesBack => 'Indietro';

  @override
  String get templatesFinishAddRoutine => 'Termina e aggiungi alla routine';

  @override
  String get templatesNextStep => 'Prossimo passaggio';

  @override
  String get templatesUniversalTitle => 'Libreria';

  @override
  String get templatesUniversalSearchHint =>
      'Cerca modelli, esami, protocolli…';

  @override
  String get templatesUniversalEmptyCategory =>
      'Nessun contenuto in questa categoria';

  @override
  String get categoriesTitle => 'Categorie';

  @override
  String get categoriesArchive => 'Archivio';

  @override
  String get categoriesEmptyTitle => 'Ancora nessuna categoria';

  @override
  String get categoriesEmptyMessage =>
      'Aggiungi la prima categoria per iniziare.';

  @override
  String get categoriesSearchHint => 'Cerca categorie';

  @override
  String get categoriesNoMatchTitle => 'Nessuna corrispondenza';

  @override
  String get categoriesNoMatchMessage => 'Prova una ricerca diversa.';

  @override
  String get categoriesInactive => 'Inattiva';

  @override
  String get categoriesBuiltIn => 'Predefinita';

  @override
  String get categoriesUnarchived => 'Categoria ripristinata dall\'archivio';

  @override
  String get categoriesArchived => 'Categoria archiviata';

  @override
  String get categoriesActionFailed => 'Operazione non riuscita';

  @override
  String get categoriesLoadFailedTitle => 'Impossibile caricare le categorie';

  @override
  String get categoriesTryAgain => 'Riprova.';

  @override
  String get categoriesNewCategory => 'Nuova categoria';

  @override
  String get categoriesFieldTitle => 'Titolo';

  @override
  String get categoriesFieldType => 'Tipo';

  @override
  String get categoriesTypeBoolean => 'Booleano (fatto / non fatto)';

  @override
  String get categoriesTypeNumeric => 'Numerico (kg, min, ₺, quantità)';

  @override
  String get categoriesTypeText => 'Testo';

  @override
  String get categoriesTypeScale => 'Scala (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Unità';

  @override
  String get categoriesFieldMin => 'Min';

  @override
  String get categoriesFieldMax => 'Max';

  @override
  String get categoriesFieldColor => 'Colore';

  @override
  String get categoriesFieldIcon => 'Icona';

  @override
  String get categoriesCancel => 'Annulla';

  @override
  String get categoriesCreate => 'Crea';

  @override
  String get categoriesNameRequired => 'Il nome è obbligatorio';

  @override
  String get categoriesNameTaken => 'Nome già in uso';

  @override
  String get categoriesCreated => 'Categoria creata';

  @override
  String get categoriesCreateFailed => 'Impossibile creare la categoria';

  @override
  String get categoriesTypeShortBoolean => 'Booleano';

  @override
  String get categoriesTypeShortScale => 'Scala';

  @override
  String get categoriesTypeShortNumeric => 'Numerico';

  @override
  String get categoriesDetailFallback => 'Categoria';

  @override
  String get categoriesNotFound => 'Categoria non trovata';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Categoria · $title';
  }

  @override
  String get categoriesSectionDetails => 'Dettagli';

  @override
  String get categoriesActive => 'Attiva';

  @override
  String get categoriesSave => 'Salva';

  @override
  String get categoriesSectionLogs => 'Registrazioni';

  @override
  String get categoriesNoEntries => 'Ancora nessuna registrazione.';

  @override
  String get categoriesSectionPlans => 'Piani';

  @override
  String get categoriesAddPlan => 'Aggiungi piano';

  @override
  String get categoriesNoPlans => 'Ancora nessun piano.';

  @override
  String get categoriesYes => 'Sì';

  @override
  String get categoriesNo => 'No';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Fonte: $source';
  }

  @override
  String get categoriesFilterAll => 'Tutte';

  @override
  String get categoriesCadenceDaily => 'Giornaliero';

  @override
  String get categoriesCadenceWeekly => 'Settimanale';

  @override
  String get categoriesCadenceMonthly => 'Mensile';

  @override
  String get categoriesCadenceYearly => 'Annuale';

  @override
  String get categoriesFilterWithNotes => 'Con note';

  @override
  String get categoriesFilterRecent => 'Recenti';

  @override
  String get categoriesFilter7d => '7g';

  @override
  String get categoriesFilter30d => '30g';

  @override
  String get categoriesFilter90d => '90g';

  @override
  String get categoriesSummaryCount => 'Registrazioni';

  @override
  String get categoriesSummaryTotal => 'Totale';

  @override
  String get categoriesSummaryAvg => 'Media';

  @override
  String get categoriesNewEntry => 'Nuova registrazione';

  @override
  String get categoriesEditEntry => 'Modifica registrazione';

  @override
  String get categoriesPickDate => 'Scegli data';

  @override
  String get categoriesCompleted => 'Completato';

  @override
  String get categoriesFieldNote => 'Nota';

  @override
  String get categoriesFieldSource => 'Fonte';

  @override
  String get categoriesDeleteConfirmTitle => 'Eliminare la categoria?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Tutte le registrazioni di questa categoria verranno eliminate.';

  @override
  String get categoriesDelete => 'Elimina';

  @override
  String get categoriesNewPlan => 'Nuovo piano';

  @override
  String get categoriesEditPlan => 'Modifica piano';

  @override
  String get categoriesFieldCadence => 'Frequenza';

  @override
  String get categoriesFieldDetailOptional => 'Dettagli (facoltativi)';

  @override
  String get categoriesDeletePlanTitle => 'Eliminare il piano?';

  @override
  String get categoriesDeletePlanBody =>
      'Questo piano verrà eliminato definitivamente.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'PASSAGGIO $step DI $total';
  }

  @override
  String get onboardingBack => 'Indietro';

  @override
  String get onboardingContinue => 'Continua';

  @override
  String get onboardingInitialize => 'Inizializza LifeOS';

  @override
  String get onboardingOptionalSuffix => '(facoltativo)';

  @override
  String get onboardingStepActorTitle => 'Il protagonista';

  @override
  String get onboardingStepActorSubtitle =>
      'I tuoi dati biometrici sono la base di ogni metrica calcolata da LifeOS.';

  @override
  String get onboardingGenderLabel => 'GENERE';

  @override
  String get onboardingGenderMale => 'Maschio';

  @override
  String get onboardingGenderFemale => 'Femmina';

  @override
  String get onboardingAgeLabel => 'Età';

  @override
  String get onboardingUnitYears => 'anni';

  @override
  String get onboardingHeightLabel => 'Altezza';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'Peso';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'Il motore';

  @override
  String get onboardingStepEngineSubtitle =>
      'Condizioni attive, farmaci e integratori: utilizzati per rendere i consigli dell\'IA prudenti e personalizzati.';

  @override
  String get onboardingConditionsLabel => 'Condizioni mediche';

  @override
  String get onboardingConditionsHint => 'Ad es. asma, ipertensione';

  @override
  String get onboardingMedicationsLabel => 'Farmaci in uso';

  @override
  String get onboardingMedicationNamePlaceholder => 'Nome del farmaco';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dose (ad es. 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder =>
      'Frequenza (ad es. 1×/giorno)';

  @override
  String get onboardingSupplementsLabel => 'Integratori';

  @override
  String get onboardingSupplementNamePlaceholder => 'Nome dell\'integratore';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Frequenza (ad es. ogni giorno)';

  @override
  String get onboardingAllergiesLabel => 'Allergie';

  @override
  String get onboardingAllergiesHint => 'Ad es. arachidi, penicillina';

  @override
  String get onboardingStepMotionTitle => 'Il movimento';

  @override
  String get onboardingStepMotionSubtitle =>
      'Imposta il livello di attività di base e i giorni in cui ti alleni regolarmente.';

  @override
  String get onboardingActivityLevelLabel => 'LIVELLO DI ATTIVITÀ';

  @override
  String get onboardingActivitySedentary => 'Sedentario';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Lavoro alla scrivania, prevalentemente seduto.';

  @override
  String get onboardingActivityLight => 'Leggermente attivo';

  @override
  String get onboardingActivityLightDesc => '1–3 sessioni leggere/settimana.';

  @override
  String get onboardingActivityModerate => 'Moderatamente attivo';

  @override
  String get onboardingActivityModerateDesc =>
      '3–5 sessioni moderate/settimana.';

  @override
  String get onboardingActivityVery => 'Molto attivo';

  @override
  String get onboardingActivityVeryDesc => '6+ sessioni intense/settimana.';

  @override
  String get onboardingActivitySuper => 'Estremamente attivo';

  @override
  String get onboardingActivitySuperDesc => 'Atleta / lavoro fisico.';

  @override
  String get onboardingWorkoutDaysLabel => 'GIORNI DI ALLENAMENTO';

  @override
  String get onboardingDayMon => 'L';

  @override
  String get onboardingDayTue => 'M';

  @override
  String get onboardingDayWed => 'M';

  @override
  String get onboardingDayThu => 'G';

  @override
  String get onboardingDayFri => 'V';

  @override
  String get onboardingDaySat => 'S';

  @override
  String get onboardingDaySun => 'D';

  @override
  String get onboardingStepRechargeTitle => 'La ricarica';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Un sonno di qualità è la base di ogni altra metrica.';

  @override
  String get onboardingSleepTargetLabel => 'Durata obiettivo del sonno';

  @override
  String get onboardingUnitHours => 'ore';

  @override
  String get onboardingScheduleLabel => 'ORARI';

  @override
  String get onboardingBedtimeLabel => 'Ora di coricarsi';

  @override
  String get onboardingWakeUpLabel => 'Risveglio';

  @override
  String get onboardingStepNorthStarTitle => 'La stella polare';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Scegli la direzione. Al resto pensiamo noi con i calcoli.';

  @override
  String get onboardingGoalLose => 'Perdere';

  @override
  String get onboardingGoalLoseDesc =>
      'Deficit calorico prolungato preservando la massa magra.';

  @override
  String get onboardingGoalMaintain => 'Mantenimento';

  @override
  String get onboardingGoalMaintainDesc =>
      'Peso stabile, attenzione a prestazioni e recupero.';

  @override
  String get onboardingGoalGain => 'Aumentare';

  @override
  String get onboardingGoalGainDesc =>
      'Surplus mirato all\'ipertrofia muscolare.';

  @override
  String get onboardingDailyFuelLabel => 'IL TUO CARBURANTE GIORNALIERO';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'PROTEINE';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Imposta una nuova password';

  @override
  String get resetPasswordBody =>
      'Inserisci una nuova password per il tuo account.';

  @override
  String get resetPasswordSubmit => 'Aggiorna password';

  @override
  String get resetPasswordSuccess => 'La password è stata aggiornata.';

  @override
  String get resetPasswordFailed =>
      'Impossibile aggiornare la password. Riprova.';

  @override
  String get authErrorOffline =>
      'Sei offline. Controlla la connessione e riprova.';

  @override
  String get authErrorRateLimited =>
      'Troppi tentativi in poco tempo. Per proteggere gli account sospendiamo i nuovi tentativi per qualche minuto. Controlla indirizzo e password, poi riprova; un\'email richiesta può impiegare fino a un\'ora.';

  @override
  String get authErrorRateLimitedMail =>
      'Sono state richieste troppe email in poco tempo. Per proteggere gli account sospendiamo le nuove richieste per un po\'. Controlla la posta in arrivo e lo spam; potrai chiedere una nuova email più tardi, al massimo entro un\'ora.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Conferma l\'email prima di accedere.';

  @override
  String get authErrorRecoveryExpired =>
      'Questo link di reimpostazione è scaduto o è già stato usato. Richiedine uno nuovo.';

  @override
  String get authErrorSessionExpired =>
      'La sessione è scaduta. Accedi di nuovo.';

  @override
  String get authErrorSessionEnded =>
      'La sessione è stata chiusa. I tuoi dati sono ancora su questo telefono. Accedi allo stesso account per vederli.';

  @override
  String get authErrorSessionChanged =>
      'La sessione è cambiata. Apri un nuovo link di reimpostazione per continuare.';

  @override
  String get authErrorUnavailable =>
      'Impossibile completare la richiesta. Riprova.';

  @override
  String get authErrorCaptchaFailed =>
      'Il controllo di sicurezza non è andato a buon fine. Riprova.';

  @override
  String get authCaptchaLabel => 'Controllo di sicurezza';

  @override
  String get authCheckEmailTitle => 'Controlla la tua email';

  @override
  String authCheckEmailBody(Object email) {
    return 'Se $email può essere usato per un nuovo account, un link di conferma è in arrivo. Aprilo per completare la creazione del tuo account. Hai già un account con questo indirizzo? Accedi o reimposta la password.';
  }

  @override
  String get authCheckEmailResend => 'Invia di nuovo l’email';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Reinvia tra $seconds s';
  }

  @override
  String get authCheckEmailResent =>
      'Se questo indirizzo può ricevere un link, è in arrivo.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Conferma prima $email: apri il link nell\'email che ti abbiamo inviato. Se non è arrivata o è scaduta, chiedine una nuova qui sotto.';
  }

  @override
  String get authCheckEmailChange => 'Usa un altro indirizzo';

  @override
  String get authLinkWorking => 'Apertura del link…';

  @override
  String get authLinkSwitchTitle => 'Cambiare account?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'Hai effettuato l’accesso come $email. Questo link apre l’account a cui è stato inviato e ti disconnette su questo telefono. Aprilo solo se hai richiesto tu questa e-mail.';
  }

  @override
  String get authLinkSwitchConfirm => 'Apri il link';

  @override
  String get authLinkConfirmedTitle => 'E-mail confermata';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'Hai effettuato l’accesso come $email.';
  }

  @override
  String get authLinkFailedTitle => 'Questo link non ha funzionato';

  @override
  String get authLinkExpired =>
      'È scaduto o è già stato usato. Se la tua e-mail è già confermata, ti basta accedere. Altrimenti inviati una nuova e-mail.';

  @override
  String get authLinkDamaged =>
      'È incompleto, danneggiato o non proviene da LifeOS. Aprilo direttamente dalla nostra e-mail oppure inviatene una nuova.';

  @override
  String get authLinkSendConfirmation => 'Invia una nuova e-mail di conferma';

  @override
  String get authLinkSendReset => 'Invia una nuova e-mail di reimpostazione';

  @override
  String authLinkSent(Object email) {
    return 'Se c’è un account in attesa per $email, una nuova e-mail è in arrivo.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'L’accesso con account non è disponibile in questa versione. I tuoi dati restano su questo telefono.';

  @override
  String get onb2HeroTitle => 'Un\'IA che vede tutta la tua vita.';

  @override
  String get onb2HeroTitleNoAi => 'Tutta la tua vita, in un unico posto.';

  @override
  String get onb2HeroQuote =>
      'Registrazione locale. Le voci manuali funzionano offline.';

  @override
  String get onb2Proof1T => 'Dati locali';

  @override
  String get onb2Proof1D =>
      'Conserva i dati giornalieri sul dispositivo. La sincronizzazione cloud è facoltativa.';

  @override
  String get onb2Proof2T => 'Nessun account';

  @override
  String get onb2Proof2D =>
      'Nessuna email. Utilizzo completo dal primo istante.';

  @override
  String get onb2Proof3T => 'IA con la tua approvazione';

  @override
  String get onb2Proof3D =>
      'Quando l\'IA online è disponibile, controlla il testo esatto e il fornitore indicato prima dell\'invio.';

  @override
  String get onb2Disclaimer =>
      'LifeOS non è un\'app medica: non formula diagnosi né tratta condizioni. Gli schemi mostrati sono correlazioni, non rapporti di causa ed effetto.';

  @override
  String get onb2DisclaimerAck => 'Ho capito';

  @override
  String get onb2Start => 'Inizia';

  @override
  String get onboardingPhoneEnough =>
      'Non serve uno smartwatch: LifeOS funziona completamente con i dati del telefono e ciò che registri a mano.';

  @override
  String get onboardingAhaExampleTag => 'ESEMPIO DI ANALISI';

  @override
  String get onboardingAhaExampleInsight =>
      'Nelle settimane in cui dormi meno di 6 ore, le tue spese aumentano del 23%.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS cerca relazioni nei dati che scegli di registrare. Questo è un esempio illustrativo, non una previsione; trovare uno schema richiede dati sovrapposti sufficienti e non è garantito.';

  @override
  String get onb2IntentTitle =>
      'Che cosa vuoi migliorare maggiormente in questo momento?';

  @override
  String get onb2IntentSub =>
      'Scegli una voce: il tuo gemello digitale parte da qui. Potrai sempre cambiarla in seguito.';

  @override
  String get onb2IntentSleep => 'Dormire meglio';

  @override
  String get onb2IntentSleepD => 'Ritmo e riposo';

  @override
  String get onb2IntentEnergy => 'Più energia';

  @override
  String get onb2IntentEnergyD => 'Movimento e alimentazione';

  @override
  String get onb2IntentMoney => 'Controllo delle finanze';

  @override
  String get onb2IntentMoneyD => 'Budget e risparmi';

  @override
  String get onb2IntentFocus => 'Concentrazione e apprendimento';

  @override
  String get onb2IntentFocusD => 'Lavoro approfondito';

  @override
  String get onb2IntentHabit => 'Costanza nelle abitudini';

  @override
  String get onb2IntentHabitD => 'Routine e serie';

  @override
  String get onb2IntentBalance => 'Equilibrio generale';

  @override
  String get onb2IntentBalanceD => 'Un po\' di tutto';

  @override
  String get onb2SkipForNow => 'Salta per ora';

  @override
  String get onb2Continue => 'Continua';

  @override
  String get onb2ContextTitle => 'Qualche domanda semplice.';

  @override
  String get onb2ContextSub =>
      'I dati più impegnativi (farmaci, biometria) verranno dopo, al primo utilizzo della relativa funzione.';

  @override
  String get onb2BedtimeQ => 'A che ora vai a dormire di solito?';

  @override
  String get onb2BedBefore22 => 'Prima delle 22:00';

  @override
  String get onb2BedAfter01 => 'Dopo l\'01:00';

  @override
  String get onb2WakeQ => 'Obiettivo di risveglio?';

  @override
  String get onb2WakeVariable => 'varia';

  @override
  String get onb2SleepTargetLabel => 'Sonno obiettivo';

  @override
  String get onb2SkipStep => 'Salta';

  @override
  String get onb2TwinForming => 'Il tuo gemello digitale sta prendendo forma.';

  @override
  String get onb2TwinFormingSub =>
      'Creiamo un punto di partenza concreto dalle tue scelte.';

  @override
  String get onb2SeedRoutineSub => '3 passaggi · ogni giorno';

  @override
  String get onb2SeedTrackingT => 'Il monitoraggio è pronto';

  @override
  String get onb2SeedTrackingD => 'Aggiunta rapida e inserimenti manuali';

  @override
  String get onb2SeedInsightT => 'Obiettivo della prima analisi';

  @override
  String get onb2SeedInsightD => 'Il primo schema con 14 giorni di dati';

  @override
  String get onb2Ready => 'Pronto';

  @override
  String get onb2RoutineSleep => 'Rilassamento serale';

  @override
  String get onb2RoutineEnergy => 'Routine di energia mattutina';

  @override
  String get onb2RoutineMoney => 'Registro serale delle spese';

  @override
  String get onb2RoutineFocus => 'Blocco di concentrazione profonda';

  @override
  String get onb2RoutineHabit => 'Routine giornaliera di riferimento';

  @override
  String get onb2RoutineBalance => 'Routine serale di equilibrio';

  @override
  String get onb2FirstTouchTitle => 'Un tocco per oggi.';

  @override
  String get onb2FirstTouchSub =>
      'Registra l\'acqua: è da qui che il tuo gemello digitale inizia a imparare.';

  @override
  String get onb2WaterCup => 'Un bicchiere d\'acqua';

  @override
  String get onb2WaterHint => 'Aggiorna mentre bevi · obiettivo 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'La quantità selezionata viene salvata quando tocchi Continua.';

  @override
  String get onb2WaterRecorded =>
      'Questa quantità è stata registrata. Continuare non la aggiungerà di nuovo.';

  @override
  String get onb2DoLater => 'Lo farò dopo';

  @override
  String get onb2NotifTitle => 'Vuoi un promemoria per la routine serale?';

  @override
  String get onb2NotifSub =>
      'Con la voce del tuo mentore, al massimo 1 al giorno. Disattivalo quando vuoi.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentore';

  @override
  String get onb2NotifFootnote =>
      'Niente spam. Un promemoria gentile, solo all\'orario della tua routine.';

  @override
  String get privacyHookPermissionMicro =>
      'I promemoria vengono programmati sul dispositivo: nessuna informazione al riguardo lo lascia.';

  @override
  String get onb2NotifDecline => 'Non ora';

  @override
  String get onb2NotifAccept => 'Ricordamelo';

  @override
  String get onb2PaywallTitle => 'Un\'app per tutte e tre le aree?';

  @override
  String get onb2PaywallSub =>
      'Salute, denaro e apprendimento in un unico posto. Inizia con il piano gratuito ed esplora le opzioni Premium.';

  @override
  String get onb2FreeFeatures =>
      '5 aree · aggiunta rapida · riepilogo settimanale · 5 routine attive';

  @override
  String get onb2ProFeatures =>
      'Più routine · IA online facoltativa quando disponibile, con approvazione del testo per ogni richiesta · schemi tra aree diverse · riepiloghi mensili';

  @override
  String get onb2ProFeaturesNoAi =>
      'Più routine · schemi tra aree diverse · riepiloghi mensili';

  @override
  String get onb2ContinueFree => 'Continua gratis';

  @override
  String get onb2TryPro => 'Scopri Premium';

  @override
  String get todayNowKickerRoutine => 'ORA · ROUTINE';

  @override
  String get todayNowKickerBreak => 'ORA · RESPIRA';

  @override
  String get todayNowKickerEvening => 'ORA · FINE GIORNATA';

  @override
  String get todayNowMoodSub => 'verifica di metà giornata · 10 secondi';

  @override
  String get todayNowEveningTitle => 'Racconta la tua giornata in 5 minuti.';

  @override
  String get todayNowEveningSub => 'Z-Report · voce o testo';

  @override
  String get todayNowStartZ => 'Avvia Z-Report';

  @override
  String get todayNowTomorrow => 'Domani';

  @override
  String get todayNowComplete => 'Completa';

  @override
  String get todayNowSnooze => 'Più tardi';

  @override
  String get todayNowAllDone => 'Tutto fatto per oggi: osserva il ritmo.';

  @override
  String get todayNowTodayTag => 'oggi';

  @override
  String get todaySectionPulse => 'Ritmo delle aree';

  @override
  String get todayArchiveRow => 'Archivio — giorni passati';

  @override
  String get pw2Hero =>
      'Salute, denaro e apprendimento: un solo gemello digitale.';

  @override
  String get pw2HeroSub =>
      'Il piano gratuito resta disponibile. Premium aggiunge funzioni di analisi e connessione.';

  @override
  String get pw2TableTitle => 'Confronto trasparente';

  @override
  String get pw2RowDomains => 'Monitoraggio di base in 5 aree';

  @override
  String get pw2RowQuickAdd => 'Aggiunta rapida';

  @override
  String get pw2RowWeekly => 'Riepilogo settimanale';

  @override
  String get pw2RowRoutines => 'Routine attive';

  @override
  String get pw2RowTrackers => 'Misurazioni personalizzate';

  @override
  String get pw2RowAiJournal =>
      'Analisi del diario con IA online facoltativa, quando disponibile';

  @override
  String get pw2RowCross => 'Correlazioni tra aree diverse';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Riepilogo mensile';

  @override
  String get pw2RowVoiceZ => 'Z-Report vocale';

  @override
  String get pw2RowAnalytics => 'Analisi avanzate';

  @override
  String get pw2RowExport => 'Esportazione dei dati';

  @override
  String get pw2TrialTitle => 'Prova di 14 giorni · cosa succede e quando';

  @override
  String get pw2TrialNoSurprise => 'Nessuna sorpresa. Date chiare.';

  @override
  String get pw2TrialN1T => 'Oggi · accesso completo';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · tutte le funzioni Pro';
  }

  @override
  String get pw2TrialN2T => 'Giorno 12 · ancora gratis';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 2 giorni rimanenti: annulla quando vuoi nello store';
  }

  @override
  String get pw2TrialN3T => 'Giorno 14 · inizia l\'addebito';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · lo store addebita il pagamento se non annulli';
  }

  @override
  String get pw2TrialCta => 'Prova gratis per 14 giorni';

  @override
  String get pw2OfferConfirmationNote =>
      'Prima della conferma, lo store mostra prezzo, condizioni di addebito ed eventuali offerte disponibili per te.';

  @override
  String get pw2GoPro => 'Passa a Premium';

  @override
  String get pw2AlreadyPremium => 'Sei già Premium';

  @override
  String get pw2CheckingAccount => 'Verifica degli acquisti di questo account…';

  @override
  String get pw2CheckFailed =>
      'Non è stato possibile verificare gli acquisti di questo account, quindi un diritto che possiedi potrebbe non apparire ancora qui. Controlla la connessione e riprova.';

  @override
  String get restoreRefusedOtherAccount =>
      'Questo acquisto appartiene a un altro account LifeOS. Accedi a quell\'account per usarlo.';

  @override
  String get restoreRefusedSignIn =>
      'Accedi al tuo account LifeOS, poi ripristina di nuovo.';

  @override
  String get restoreRefusedNotConfirmed =>
      'Lo store non ha confermato alcun acquisto attivo per questo account.';

  @override
  String get restoreRefusedUnreachable =>
      'Al momento non è stato possibile verificare l\'acquisto. Non è cambiato nulla. Riprova più tardi.';

  @override
  String get onb2PlusActive => 'Il tuo piano Plus è attivo';

  @override
  String get paywallPlusTitle => 'Hai il piano Plus. Include:';

  @override
  String get paywallPlusOther =>
      'Le altre funzioni fanno parte di Premium. Per cambiare, annulla Plus nel tuo store. Quando sarà scaduto, potrai avviare Premium qui.';

  @override
  String get paywallManageSubscription => 'Gestisci abbonamento';

  @override
  String get pw2GoPlus => 'Passa a Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mese · rinnovo automatico · annulla quando vuoi';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/anno · rinnovo automatico · annulla quando vuoi';
  }

  @override
  String get pw2PeriodMonthly => 'Mensile';

  @override
  String get pw2PeriodYearly => 'Annuale';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Risparmia il $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'La prova gratuita vale per i piani mensili: quello annuale inizia subito.';

  @override
  String get pw2NoTrialNote =>
      'Nessuna prova per questo prodotto, ma il piano gratuito resta completo e illimitato. Provalo prima se vuoi.';

  @override
  String get pw2StoreFailMsg =>
      'Impossibile raggiungere lo store. I prezzi non sono stati caricati: controlla la connessione.';

  @override
  String get pw2CtaWaitsPrice => 'si attiva al caricamento del prezzo';

  @override
  String get pw2FreeWorks =>
      'Il piano gratuito funziona sempre interamente, per sempre, anche se i prezzi non vengono caricati.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Il tuo piano non attiva la sincronizzazione cloud. Le connessioni facoltative si gestiscono separatamente nelle impostazioni.';

  @override
  String get paywallFreeTierPromise =>
      'Il piano gratuito non ti verrà mai tolto: ciò che oggi è gratuito resterà gratuito.';

  @override
  String get twinStateEmpty =>
      'Ci stiamo conoscendo. Migliorerò con i dati che mi darai.';

  @override
  String get twinStateSparse => 'Sto prendendo forma: ancora qualche giorno.';

  @override
  String get twinStateRich => 'Ora ti conosco bene. Vuoi chiedermi qualcosa?';

  @override
  String get twinStateDormant => 'Sono qui, ti aspetto. Torna quando vuoi.';

  @override
  String get twinLabel => 'IL TUO GEMELLO DIGITALE';

  @override
  String get healthConnectTitle => 'Collega i tuoi dati sanitari';

  @override
  String healthConnectBody(String source) {
    return 'Leggi da $source i passi, il sonno e gli allenamenti che autorizzi. Controlli l\'accesso nelle impostazioni sanitarie del dispositivo.';
  }

  @override
  String get healthConnectCta => 'Collega';

  @override
  String get healthConnectConnected => 'Collegato';

  @override
  String get healthConnectAppleRequestCompleted =>
      'Richiesta di accesso completata';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Gestisci l\'accesso in lettura in Apple Health. LifeOS non può verificare quali tipi di dati hai autorizzato.';

  @override
  String get healthConnectSyncNow => 'Sincronizza ora';

  @override
  String get healthConnectSyncing => 'Sincronizzazione…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps passi',
      one: '$steps passo',
    );
    return '$_temp0 oggi';
  }

  @override
  String get healthConnectDenied =>
      'Autorizzazione necessaria: attiva l\'accesso ai dati sanitari nelle Impostazioni.';

  @override
  String get healthPhoneEnough =>
      'Non hai un dispositivo indossabile? LifeOS funziona completamente anche solo con il telefono.';

  @override
  String get privacyHook2 =>
      'Monitora salute, abitudini e routine in un unico posto. L\'accesso ai dati sanitari e la sincronizzazione cloud sono facoltativi; le funzioni disponibili dipendono dal dispositivo e dalle autorizzazioni.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Completata automaticamente dai dati sanitari';

  @override
  String get healthCoachEmpty =>
      'Il tuo coach inizierà a parlare qui mentre registri i dati.';

  @override
  String get healthReadinessEmptyHint =>
      'Collega Apple Health o aggiungi una registrazione: il punteggio di prontezza e le metriche si formeranno qui dai tuoi dati reali.';

  @override
  String get healthEmptyToday =>
      'Nessuna registrazione oggi. I dati della giornata appariranno qui quando li aggiungi.';

  @override
  String get healthEmptyWorkout => 'Nessun allenamento registrato.';

  @override
  String get healthEmptyNutrition => 'Nessun pasto registrato.';

  @override
  String get healthEmptySleep => 'Nessun sonno registrato.';

  @override
  String get healthEmptyMedication =>
      'Nessun farmaco o integratore registrato.';

  @override
  String get healthEmptyBloodwork => 'Nessun esame del sangue registrato.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes min · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · C $c · G $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '${hours}h ${minutes}m di sonno';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Registra un allenamento';

  @override
  String get healthHubWorkoutLogSub =>
      'Sessione di forza o cardio con durata e calorie';

  @override
  String get healthHubNutritionLogTitle => 'Registra un pasto';

  @override
  String get healthHubNutritionLogSub =>
      'Pasto con calorie e macronutrienti: nessuna stima';

  @override
  String get healthEmptyMeasurementHistory => 'Nessuna misurazione registrata.';

  @override
  String get healthEmptyLogCta => 'Aggiungi registrazione';

  @override
  String get chronicTitle => 'Monitoraggio continuativo';

  @override
  String get chronicIntro =>
      'Per chi registra regolarmente farmaci, misurazioni o esami del sangue: tutto in un unico posto.';

  @override
  String chronicMedsCount(String count) {
    return 'Farmaci attivi: $count';
  }

  @override
  String get chronicEmptyMeds =>
      'Ancora nessun farmaco attivo. Tocca per aggiungerne uno.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Ultima misurazione: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Nessuna misurazione registrata. Tocca per aggiungerne una.';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pannelli di esami registrati',
      one: '$count pannello di esami registrato',
    );
    return '$_temp0 · ultimo: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Nessun esame del sangue registrato. Tocca per aggiungere il primo pannello.';

  @override
  String get healthChronicRowTitle => 'Monitoraggio continuativo';

  @override
  String get healthChronicRowSub =>
      'Monitora farmaci, misurazioni ed esami del sangue in un unico posto';

  @override
  String get educationMentorEmpty =>
      'Il tuo mentore inizierà a parlare qui mentre registri lo studio.';

  @override
  String get educationMentorRoleTag => 'MENTORE';

  @override
  String get educationHeroEmptyHint =>
      'Il totale settimanale e il dettaglio giornaliero si formeranno qui quando registri il tempo di studio.';

  @override
  String get educationEmptyToday => 'Nessuno studio registrato per oggi.';

  @override
  String get educationEmptyCourses => 'Non hai ancora aggiunto corsi.';

  @override
  String get educationEmptyBooks => 'Non hai ancora aggiunto libri.';

  @override
  String get educationEmptyPomodoro => 'Ancora nessuna sessione Pomodoro.';

  @override
  String get educationEmptyPlan => 'Ancora nessun piano settimanale.';

  @override
  String get educationEmptyReview =>
      'Per una revisione servono almeno alcuni giorni di dati di studio.';

  @override
  String get educationEmptyAddCta => 'Aggiungi attività / modello';

  @override
  String get miscVehicleEmpty =>
      'Non hai ancora aggiunto un veicolo. Aggiungine uno per monitorare carburante, manutenzione e costi in un unico posto.';

  @override
  String get miscVehicleEmptyCta => 'Aggiungi veicolo';

  @override
  String get healthBloodworkEmpty =>
      'Nessun esame del sangue aggiunto. Quando inserisci i risultati, qui appariranno parametri, intervalli di riferimento e andamento.';

  @override
  String get healthVitalsEmptyMessage =>
      'I parametri vitali appariranno qui quando colleghi Apple Health o Health Connect oppure registri dati.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Ancora nessuna misura corporea. Dopo la prima misurazione, qui appariranno gli andamenti di peso, vita, grasso corporeo e muscoli.';

  @override
  String get weeklyEssenceEmpty =>
      'Dati ancora insufficienti per il riepilogo settimanale. Monitorando umore, concentrazione e abitudini, qui apparirà l\'essenza della settimana.';

  @override
  String get weeklyReflectionEmpty =>
      'Ancora nessuna riflessione. Quando ci saranno abbastanza voci del diario, qui apparirà un riepilogo settimanale.';

  @override
  String get mealBreakfast => 'Colazione';

  @override
  String get mealLunch => 'Pranzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnack => 'Spuntino';

  @override
  String get mealPreWorkout => 'Prima dell\'allenamento';

  @override
  String get mealPostWorkout => 'Dopo l\'allenamento';

  @override
  String get healthLogWorkoutTitle => 'Registra allenamento';

  @override
  String get healthLogCardioTitle => 'Registra cardio';

  @override
  String get healthLogMealTitle => 'Registra pasto';

  @override
  String get healthLogVitalTitle => 'Registra misurazione';

  @override
  String get healthLogSheetSubtitle =>
      'Viene salvato solo ciò che inserisci: non viene stimato nulla.';

  @override
  String get healthFieldName => 'Nome (facoltativo)';

  @override
  String get healthFieldDurationMin => 'Durata (min)';

  @override
  String get healthFieldCaloriesKcal => 'Calorie (kcal)';

  @override
  String get healthFieldActivityName => 'Attività';

  @override
  String get healthFieldDistanceKm => 'Distanza (km, facoltativa)';

  @override
  String get healthFieldProteinG => 'Proteine (g)';

  @override
  String get healthFieldCarbsG => 'Carboidrati (g)';

  @override
  String get healthFieldFatG => 'Grassi (g)';

  @override
  String get healthFieldValue => 'Valore';

  @override
  String get healthLogSave => 'Salva';

  @override
  String get healthLogPositiveNumber => 'Inserisci un numero maggiore di 0';

  @override
  String get healthLogSavedSnack => 'Salvato';

  @override
  String get healthLogFailedSnack =>
      'Impossibile salvare: non è stato scritto nulla, riprova.';

  @override
  String get commonNotSavedSnack =>
      'Impossibile applicare: nulla è cambiato. Riprova.';

  @override
  String get healthVitalRestingHr => 'Frequenza cardiaca a riposo';

  @override
  String get healthVitalSystolic => 'Sistolica';

  @override
  String get healthVitalDiastolic => 'Diastolica';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Mobilità';

  @override
  String get healthTrainingTypeOther => 'Altro';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni',
      one: '$count sessione',
    );
    return '$_temp0 · $minutes min';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Tutte le misurazioni';

  @override
  String healthBodyCompLatest(String date) {
    return 'Più recente: $date';
  }

  @override
  String get healthStatWaist => 'Vita';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasti',
      one: '1 pasto',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Settimana precedente';

  @override
  String get weeklyNextWeek => 'Settimana successiva';

  @override
  String get weeklyMetricSleep => 'Sonno medio';

  @override
  String get weeklyMetricWater => 'Acqua';

  @override
  String get weeklyMetricFocus => 'Tempo di concentrazione';

  @override
  String get monthlySummarySection => 'RIEPILOGO DEL MESE';

  @override
  String get weeklyMetricHabits => 'Abitudini';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completamenti',
      one: '$count completamento',
    );
    return '$_temp0';
  }

  @override
  String get weeklyMetricRoutines => 'Completamento delle routine';

  @override
  String get weeklyMetricAlignment => 'Coerenza con i valori';

  @override
  String get weeklyMetricJournal => 'Voci del diario';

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
    return 'Dalle note tra $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'Il simulatore di libertà utilizza i tuoi dati reali di patrimonio netto e risparmio. Aggiungi beni e risparmio mensile in Finanze e qui vedrai quando raggiungerai la libertà finanziaria.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Ancora nessun traguardo. Modifica questo progetto per aggiungere gli obiettivi.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Ancora nessuna risorsa. Aggiungi risorse come budget e tempo per questo progetto.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Scadenza: $date';
  }

  @override
  String get alignSuggestPushTask => 'Porta avanti un\'attività essenziale.';

  @override
  String get alignSuggestFixPhysical => 'Sistema la tua routine fisica.';

  @override
  String get alignSuggestControlSpending => 'Controlla le tue spese.';

  @override
  String get alignSuggestLogGoals =>
      'Registra qualcosa per i tuoi obiettivi a lungo termine.';

  @override
  String get alignSuggestImproveSleep => 'Migliora la qualità del sonno.';

  @override
  String get alignSuggestSolidDiscipline => 'Ottima disciplina oggi.';

  @override
  String get alignSuggestStartLogging =>
      'Registra una cosa oggi: il tuo punteggio parte da ciò che registri davvero.';

  @override
  String get alignNoDataYet => 'ancora nessun dato';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — fuori rotta · 10 — pienamente coerente · oggi $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabete';

  @override
  String get profileChronicHypertension => 'Ipertensione';

  @override
  String get profileChronicAsthma => 'Asma';

  @override
  String get profileChronicHeart => 'Condizione cardiaca';

  @override
  String get profileChronicThyroid => 'Tiroide';

  @override
  String get profileChronicOther => 'Altro';

  @override
  String get profileFieldSelectPlaceholder => 'Seleziona...';

  @override
  String get backupTitle => 'Backup e ripristino';

  @override
  String get backupLoadingTitle => 'Caricamento';

  @override
  String get backupLoadingMessage =>
      'Preparazione degli strumenti di backup...';

  @override
  String get backupToolsUnavailable => 'Strumenti di backup non disponibili';

  @override
  String get backupSectionBackup => 'Backup';

  @override
  String get backupPartialScopeNotice =>
      'Include solo categorie, registrazioni e piani delle misurazioni, voci del diario e registri di eliminazione. I database dei moduli e gli altri dati dell\'app non sono inclusi. Non è un backup completo di LifeOS.';

  @override
  String get backupLocalFileNotice =>
      'Il file JSON esportato non è crittografato. Viene salvato all\'interno di LifeOS su questo dispositivo; questa schermata non condivide file né li trasferisce su iCloud o Google Drive. La disinstallazione dell\'app o la perdita del dispositivo può rimuovere questa copia.';

  @override
  String get backupExportToFile => 'Esporta backup in un file';

  @override
  String backupExportedTo(String path) {
    return 'Esportato in $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Ultima esportazione: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Esportato il: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Ripristina';

  @override
  String get backupRestoreMode => 'Modalità di ripristino';

  @override
  String get backupModeReplace => 'Sostituisci';

  @override
  String get backupFilePickerUnsupported =>
      'Selezione dei file non ancora supportata';

  @override
  String get backupChooseFile => 'Scegli file di backup';

  @override
  String get backupPasteFilePath => 'Incolla percorso del file';

  @override
  String get backupLoadPreview => 'Carica anteprima';

  @override
  String get backupReplaceWarning =>
      'La sostituzione sovrascriverà i dati locali.';

  @override
  String get backupRestoreButton => 'Ripristina backup';

  @override
  String get backupPreviewTitle => 'Anteprima';

  @override
  String backupPreviewSchema(String version) {
    return 'Schema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Esportato il: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Categorie: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Registrazioni: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Piani: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Voci del diario: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Elementi non validi ignorati: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Ripristinare il backup?';

  @override
  String get backupRestoreDialogBody =>
      'Questa operazione sostituirà i dati locali. Assicurati di avere un backup sicuro.';

  @override
  String get backupCancel => 'Annulla';

  @override
  String get backupRestoreConfirm => 'Ripristina';

  @override
  String get backupRestoreCompleted => 'Ripristino completato';

  @override
  String get privacyTitle => 'Privacy e dati';

  @override
  String get privacyYourDataTitle => 'I tuoi dati';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS conserva i dati principalmente sul tuo dispositivo.';

  @override
  String get privacyYourDataBody2 =>
      'Registrazioni, categorie, piani e note vengono salvati localmente nell\'archivio dell\'app.';

  @override
  String get privacyYourDataBody3 =>
      'La sincronizzazione facoltativa, l\'IA online, le fonti esterne e le segnalazioni di arresto anomalo possono inviare dati ai rispettivi fornitori secondo le proprie impostazioni o approvazioni.';

  @override
  String get privacySyncTitle => 'Sincronizzazione (facoltativa)';

  @override
  String get privacySyncBody1 =>
      'Se attivi la sincronizzazione cloud per un account con accesso effettuato, le misurazioni e le registrazioni supportate vengono copiate su quell\'account.';

  @override
  String get privacySyncBody2 =>
      'La sincronizzazione non è un backup completo. Aggiornamenti o eliminazioni possono sostituire dati su più dispositivi.';

  @override
  String get privacySyncBody3 =>
      'Puoi utilizzare LifeOS senza attivare la sincronizzazione.';

  @override
  String get privacyBackupTitle => 'Backup ed esportazione';

  @override
  String get privacyBackupBody1 =>
      'Gli strumenti di backup esportano i dati supportati indicati nella schermata di backup.';

  @override
  String get privacyBackupBody2 =>
      'La schermata di backup mostra l\'ambito e la posizione del file salvato. I file esportati sono separati dalla sincronizzazione cloud.';

  @override
  String get privacyBackupBody3 =>
      'I file esportati possono contenere informazioni sensibili.';

  @override
  String get privacyLogsTitle => 'Registri e diagnostica';

  @override
  String get privacyLogsBody1 =>
      'LifeOS conserva registri tecnici sul dispositivo per diagnosticare problemi.';

  @override
  String get privacyLogsBody2 =>
      'Il dettaglio dei registri locali e l\'invio delle segnalazioni di arresto anomalo sono impostazioni separate.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Registri diagnostici';

  @override
  String get privacyVerbosityQuiet => 'Essenziale';

  @override
  String get privacyVerbosityNormal => 'Normale';

  @override
  String get privacyVerbosityVerbose => 'Dettagliato';

  @override
  String get privacyVerbosityHelp =>
      'Essenziale registra solo avvisi ed errori. Dettagliato aggiunge informazioni per l\'assistenza.';

  @override
  String get privacyCrashReportsTitle => 'Segnalazioni di arresto anomalo';

  @override
  String get privacyCrashReportsBody =>
      'L\'invio di segnalazioni di arresto anomalo resta disattivato finché non lo attivi esplicitamente. I campi utente ed email vengono rimossi prima dell\'invio; il contesto tecnico dell\'errore può rimanere. Puoi disattivarlo di nuovo.';

  @override
  String get privacyCrashReportsToggle =>
      'Invia segnalazioni facoltative di arresto anomalo';

  @override
  String get privacyControlTitle => 'Il tuo controllo';

  @override
  String get privacyControlBody1 => 'Elimina o archivia dati quando vuoi';

  @override
  String get privacyControlBody2 => 'Esporta o ripristina i tuoi dati';

  @override
  String get privacyControlBody3 => 'Disattiva sincronizzazione';

  @override
  String get privacyControlBody4 => 'Cancella registri';

  @override
  String get privacyPolicyTitle => 'Informativa sulla privacy';

  @override
  String get privacyPolicyButton => 'Visualizza informativa sulla privacy';

  @override
  String get healthConnectAppleHealthDescription =>
      'Collegati ad Apple Health per la sincronizzazione automatica dei dati';

  @override
  String get healthConnectHealthConnectDescription =>
      'Collegati a Google Health Connect per la sincronizzazione automatica dei dati';

  @override
  String healthConnectLastSync(String time) {
    return 'Ultima sincronizzazione: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Autorizzazioni sui dati';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Autorizzazione negata per $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle =>
      'Risoluzione dei conflitti nei dati';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Quando esistono dati manuali e automatici per la stessa metrica:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Preferisci automatici (predefinito)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Usa i dati da dispositivi indossabili/API. Gli inserimenti manuali restano come riferimento.';

  @override
  String get healthConnectPreferManualLabel => 'Preferisci manuali';

  @override
  String get healthConnectPreferManualDescription =>
      'Quando esistono entrambi, gli inserimenti manuali prevalgono sui dati automatici.';

  @override
  String get healthConnectMetricSteps => 'Passi';

  @override
  String get healthConnectMetricWorkouts => 'Allenamenti';

  @override
  String get healthConnectMetricActiveMinutes => 'Minuti attivi';

  @override
  String get healthConnectMetricSleepDuration => 'Durata del sonno';

  @override
  String get healthConnectMetricSleepStages => 'Fasi del sonno';

  @override
  String get healthConnectMetricRestingHeartRate =>
      'Frequenza cardiaca a riposo';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Pressione arteriosa';

  @override
  String get quickAddTitle => 'Aggiunta rapida';

  @override
  String quickAddDateLabel(String date) {
    return 'Data: $date';
  }

  @override
  String get quickAddEmptyTitle => 'Nessuna categoria fissata';

  @override
  String get quickAddEmptyMessage =>
      'Fissa delle categorie per usare Aggiunta rapida.';

  @override
  String get quickAddAddAllFilled => 'Aggiungi tutti i campi compilati';

  @override
  String get quickAddNothingToAdd => 'Nulla da aggiungere';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiunte $count registrazioni',
      one: 'Aggiunta $count registrazione',
    );
    return '$_temp0';
  }

  @override
  String get quickAddInvalidNumber => 'Numero non valido';

  @override
  String get quickAddNoteTooltip => 'Nota';

  @override
  String get quickAddDone => 'Fatto';

  @override
  String get quickAddTextLabel => 'Testo';

  @override
  String get quickAddValueLabel => 'Valore';

  @override
  String get quickAddNoteLabel => 'Nota';

  @override
  String quickAddAddedSingle(String title) {
    return 'Aggiunto: $title';
  }

  @override
  String get quickAddAddButton => 'Aggiungi';

  @override
  String get quickAddUndo => 'ANNULLA';

  @override
  String get quickAddUndone => 'Annullato';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Man mano che registri lo studio, il tuo mentore inizierà a offrire suggerimenti personali basati su questi dati.';

  @override
  String get healthScoreEmptyMessage =>
      'Il punteggio di prontezza viene calcolato dai tuoi dati sanitari reali. Collega Apple Health o registra sonno, attività o HRV: il punteggio apparirà qui.';

  @override
  String get healthScoreEmptyCta => 'Collega dati sanitari';

  @override
  String get financeDeleteConfirmTitle => 'Eliminare?';

  @override
  String get financeDeleteConfirmBody =>
      'Vuoi davvero eliminare questo elemento? L\'operazione non può essere annullata.';

  @override
  String get financeDeleteCancel => 'Annulla';

  @override
  String get financeDeleteConfirm => 'Elimina';

  @override
  String get healthStressHistoryEmpty =>
      'Ancora nessuna registrazione dello stress';

  @override
  String get healthTrainingEmpty =>
      'Ancora nessun programma di allenamento. Aggiungi il primo per iniziare.';

  @override
  String get healthTrainingNewProgram => 'Nuovo programma';

  @override
  String get healthTrainingEditProgram => 'Modifica programma';

  @override
  String get healthTrainingProgramName => 'Nome del programma';

  @override
  String get healthTrainingTypeStrength => 'Forza';

  @override
  String get healthTrainingTypeCardio => 'Cardio';

  @override
  String get healthTrainingTypeStretch => 'Stretching';

  @override
  String get healthTrainingTypeSport => 'Sport';

  @override
  String get healthTrainingWeeklyFrequency => 'Frequenza settimanale';

  @override
  String get healthTrainingDurationMin => 'Durata (min)';

  @override
  String get healthTrainingIntensityLow => 'Bassa';

  @override
  String get healthTrainingIntensityModerate => 'Moderata';

  @override
  String get healthTrainingIntensityHigh => 'Alta';

  @override
  String get healthTrainingNotes => 'Note';

  @override
  String get healthTrainingActive => 'Attivo';

  @override
  String get healthTrainingCancel => 'Annulla';

  @override
  String get healthTrainingSave => 'Salva';

  @override
  String get healthTrainingUnnamed => 'Senza nome';

  @override
  String get healthTrainingPerWeekShort => 'volte/settimana';

  @override
  String get healthTrainingMinutesShort => 'min';

  @override
  String get healthNutritionEmpty =>
      'Ancora nessun piano alimentare. Aggiungi il primo per iniziare.';

  @override
  String get healthNutritionAddPlan => 'Aggiungi piano';

  @override
  String get healthNutritionNewPlan => 'Nuovo piano';

  @override
  String get healthNutritionEditPlan => 'Modifica piano';

  @override
  String get healthNutritionPlanName => 'Nome del piano';

  @override
  String get healthNutritionTypeDaily => 'Giornaliero';

  @override
  String get healthNutritionTypeWeekly => 'Settimanale';

  @override
  String get healthNutritionTargetCalories => 'Calorie obiettivo';

  @override
  String get healthNutritionProteinG => 'Proteine (g)';

  @override
  String get healthNutritionCarbsG => 'Carboidrati (g)';

  @override
  String get healthNutritionFatsG => 'Grassi (g)';

  @override
  String get healthNutritionMealsPerDay => 'Pasti al giorno';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasti',
      one: '$count pasto',
    );
    return '$_temp0';
  }

  @override
  String get healthNutritionNotes => 'Note';

  @override
  String get healthNutritionActive => 'Attivo';

  @override
  String get healthNutritionCancel => 'Annulla';

  @override
  String get healthNutritionSave => 'Salva';

  @override
  String get healthNutritionUnnamed => 'Senza nome';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Ancora nessun farmaco o integratore. Aggiungi il primo per iniziare.';

  @override
  String get healthMedsAddItem => 'Aggiungi farmaco / integratore';

  @override
  String get healthMedsNewItem => 'Nuovo elemento';

  @override
  String get healthMedsEditItem => 'Modifica elemento';

  @override
  String get healthMedsName => 'Nome';

  @override
  String get healthMedsTypeMedication => 'Farmaco';

  @override
  String get healthMedsTypeSupplement => 'Integratore';

  @override
  String get healthMedsDose => 'Dose';

  @override
  String get healthMedsFrequencyDaily => 'Giornaliero';

  @override
  String get healthMedsFrequencyWeekly => 'Settimanale';

  @override
  String get healthMedsNotes => 'Note';

  @override
  String get healthMedsActive => 'Attivo';

  @override
  String get healthMedsCancel => 'Annulla';

  @override
  String get healthMedsSave => 'Salva';

  @override
  String get healthMedsUnnamed => 'Senza nome';

  @override
  String get healthRoutineEmpty =>
      'Ancora nessuna routine. Aggiungi la prima per iniziare.';

  @override
  String get healthRoutineAddRoutine => 'Aggiungi routine';

  @override
  String get healthRoutineNewRoutine => 'Nuova routine';

  @override
  String get healthRoutineEditRoutine => 'Modifica routine';

  @override
  String get healthRoutineName => 'Nome della routine';

  @override
  String get healthRoutineTypeDaily => 'Giornaliero';

  @override
  String get healthRoutineTypeWeekly => 'Settimanale';

  @override
  String get healthRoutineCategoryHealth => 'Salute';

  @override
  String get healthRoutineCategoryMindset => 'Mentalità';

  @override
  String get healthRoutineCategoryMobility => 'Mobilità';

  @override
  String get healthRoutineCategoryRecovery => 'Recupero';

  @override
  String get healthRoutineNotes => 'Note';

  @override
  String get healthRoutineReminder => 'Promemoria';

  @override
  String get healthRoutineActive => 'Attiva';

  @override
  String get healthRoutineCancel => 'Annulla';

  @override
  String get healthRoutineSave => 'Salva';

  @override
  String get healthRoutineUnnamed => 'Senza nome';

  @override
  String get healthRecoveryScreenTitle => 'Centro di recupero';

  @override
  String get healthRecoveryLogTooltip => 'Registra dati del sonno';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Punteggio del sonno basato sulle raccomandazioni AASM. HRV e frequenza cardiaca a riposo utilizzano l\'andamento del riferimento personale, non soglie universali.';

  @override
  String get healthRecoveryEmpty =>
      'Ancora nessun dato di recupero. Registra sonno, HRV o frequenza cardiaca per vedere le analisi del recupero.';

  @override
  String get healthRecoveryEmptyCta => 'Registra dati del sonno';

  @override
  String get healthRecoverySleepError =>
      'Errore nel caricamento dei dati del sonno';

  @override
  String get healthRecoverySleepDurationTitle => 'Durata del sonno';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return 'Media di 7 giorni: ${hours}h';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Conforme ad AASM';

  @override
  String get healthRecoveryBelowAasm => 'Sotto AASM (7h+)';

  @override
  String get healthRecoverySleepDebtTitle => 'Debito di sonno (7 giorni)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours ore sotto l\'obiettivo AASM';
  }

  @override
  String get healthRecoveryHrvTitle => 'Riferimento HRV (RMSSD)';

  @override
  String get healthRecoveryHrvNote =>
      'Riferimento personale di 21 giorni. Non vengono applicate soglie universali.';

  @override
  String get healthRecoveryRhrTitle =>
      'Riferimento della frequenza cardiaca a riposo';

  @override
  String get healthRecoveryRhrNote =>
      'Una FC a riposo superiore al riferimento personale può indicare un recupero incompleto.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Attuale: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Riferimento: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Punteggio di prontezza';

  @override
  String get healthStressScreenTitle => 'Stress e mente';

  @override
  String get healthStressLogTooltip => 'Registra dati dello stress';

  @override
  String get healthStressPss10Title =>
      'Questionario PSS-10 sullo stress percepito';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Ultimo punteggio: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Completato il: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'Il PSS-10 misura lo stress percepito secondo quanto riferito dalla persona. Non fornisce una diagnosi né soglie di punteggio.';

  @override
  String get healthStressDailyLogTitle => 'Registro giornaliero dello stress';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '$count registrazione',
    );
    return 'Questa settimana: $_temp0, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Inserimento giornaliero rapido (0-10). Utilizzato quando PSS-10 non è disponibile.';

  @override
  String get healthStressLogToday => 'Registra lo stress di oggi';

  @override
  String get healthStressBreathworkTitle => 'Respirazione e meditazione';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni',
      one: '$count sessione',
    );
    return '$_temp0 questa settimana';
  }

  @override
  String get healthStressBreathworkNote =>
      'Correzione comportamentale: aggiunge fino a +5 al punteggio dello stress (limite)';

  @override
  String get healthStressMoodTitle => 'Umore e cognizione';

  @override
  String get healthStressMoodEmpty =>
      'Nessuna registrazione dell\'umore in questo periodo. Registra l\'umore dalla schermata Oggi.';

  @override
  String get healthStressMoodSummaryTitle => 'Riepilogo dell\'umore';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '$count registrazione',
    );
    return '$_temp0 dell\'umore in questo periodo';
  }

  @override
  String get healthStressCorrelationTitle => 'Analisi delle correlazioni';

  @override
  String get healthStressCorrelationEmpty =>
      'Le correlazioni tra stress, sonno e HRV appariranno qui quando saranno disponibili dati sufficienti.';

  @override
  String get healthStressCorrelationNote =>
      'La correlazione non implica causalità. Si tratta solo di schemi osservati.';

  @override
  String get healthPss10ResultDisclaimer =>
      'Questo punteggio riflette lo stress percepito nell\'ultimo mese. Non è una diagnosi clinica. Se stai vivendo uno stress significativo, valuta di parlarne con un professionista sanitario.';

  @override
  String get healthPss10Reference =>
      'Riferimento: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'Mai';

  @override
  String get healthPss10OptionAlmostNever => 'Quasi mai';

  @override
  String get healthPss10OptionSometimes => 'A volte';

  @override
  String get healthPss10OptionFairlyOften => 'Piuttosto spesso';

  @override
  String get healthPss10OptionVeryOften => 'Molto spesso';

  @override
  String get healthPss10Question1 =>
      'Nell\'ultimo mese, quanto spesso ti ha turbato un evento inaspettato?';

  @override
  String get healthPss10Question2 =>
      'Nell\'ultimo mese, quanto spesso hai sentito di non riuscire a controllare le cose importanti della tua vita?';

  @override
  String get healthPss10Question3 =>
      'Nell\'ultimo mese, quanto spesso ti sei sentito nervoso e stressato?';

  @override
  String get healthPss10Question4 =>
      'Nell\'ultimo mese, quanto spesso hai avuto fiducia nella tua capacità di gestire i problemi personali?';

  @override
  String get healthPss10Question5 =>
      'Nell\'ultimo mese, quanto spesso hai sentito che le cose andavano come volevi?';

  @override
  String get healthPss10Question6 =>
      'Nell\'ultimo mese, quanto spesso ti sei accorto di non riuscire a far fronte a tutte le cose da fare?';

  @override
  String get healthPss10Question7 =>
      'Nell\'ultimo mese, quanto spesso sei riuscito a controllare le irritazioni nella tua vita?';

  @override
  String get healthPss10Question8 =>
      'Nell\'ultimo mese, quanto spesso hai sentito di avere la situazione sotto controllo?';

  @override
  String get healthPss10Question9 =>
      'Nell\'ultimo mese, quanto spesso ti sei arrabbiato per cose che non potevi controllare?';

  @override
  String get healthPss10Question10 =>
      'Nell\'ultimo mese, quanto spesso hai sentito accumularsi difficoltà tali da non riuscire a superarle?';

  @override
  String get healthTimelinePreventiveTitle => 'Controlli preventivi';

  @override
  String get healthTimelineDueOverdue => 'In scadenza / Scaduti';

  @override
  String get healthTimelineUpcoming => 'In programma';

  @override
  String get healthTimelineHistory => 'Cronologia';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Promemoria generali di consapevolezza sulla salute. Consulta un professionista sanitario per raccomandazioni personalizzate.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Matrice delle correlazioni';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'Per l\'analisi servono almeno alcune settimane di dati';

  @override
  String get healthAnalyticsPerformanceTitle => 'Analisi delle prestazioni';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'Nessun problema di prestazioni rilevato';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Rilevamento delle carenze';

  @override
  String get healthAnalyticsNoDeficiencies => 'Nessuna carenza rilevata';

  @override
  String get healthAnalyticsInjuryTitle => 'Previsione degli infortuni';

  @override
  String get healthAnalyticsLoadError => 'Impossibile caricare i dati';

  @override
  String get healthFitnessLoadError => 'Impossibile caricare i dati';

  @override
  String get educationAnalyticsEmpty =>
      'Ancora nessuna attività di studio. Le analisi appariranno qui quando aggiungi materie e registri sessioni.';

  @override
  String get educationAnalyticsNoSubjects =>
      'Nessuno studio registrato in questo intervallo.';

  @override
  String get educationAnalyticsError => 'Impossibile caricare le analisi.';

  @override
  String get educationAnalyticsUnitHours => 'h';

  @override
  String get educationAnalyticsUnitDays => 'giorni';

  @override
  String get trackersTitle => 'Misurazioni';

  @override
  String get trackersAddTooltip => 'Aggiungi misurazione';

  @override
  String get trackersSegmentActive => 'Attive';

  @override
  String get trackersSegmentArchived => 'Archiviate';

  @override
  String get trackersEmptyActive => 'Ancora nessuna misurazione.';

  @override
  String get trackersEmptyArchived => 'Nessuna misurazione archiviata.';

  @override
  String get trackersMenuEdit => 'Modifica';

  @override
  String get trackersMenuPin => 'Fissa';

  @override
  String get trackersMenuUnpin => 'Rimuovi dai fissati';

  @override
  String get trackersMenuMoveUp => 'Sposta il fissato in alto';

  @override
  String get trackersMenuMoveDown => 'Sposta il fissato in basso';

  @override
  String get trackersMenuArchive => 'Archivia';

  @override
  String get trackersMenuUnarchive => 'Ripristina dall\'archivio';

  @override
  String get trackersMaxPinned => 'Massimo 6 fissate';

  @override
  String get trackersInvalidTarget => 'Valore obiettivo non valido';

  @override
  String get trackersSheetNewTitle => 'Nuova misurazione';

  @override
  String get trackersSheetEditTitle => 'Modifica misurazione';

  @override
  String get trackersFieldTitle => 'Titolo';

  @override
  String get trackersFieldValueType => 'Tipo di valore';

  @override
  String get trackersFieldUnit => 'Unità (facoltativa)';

  @override
  String get trackersFieldEnableTarget => 'Attiva obiettivo';

  @override
  String get trackersFieldTargetValue => 'Valore obiettivo';

  @override
  String get trackersFieldTargetDirection => 'Direzione dell\'obiettivo';

  @override
  String get trackersFieldAggregation => 'Aggregazione';

  @override
  String get trackersFieldScaleMin => 'Minimo della scala';

  @override
  String get trackersFieldScaleMax => 'Massimo della scala';

  @override
  String get trackersFieldIcon => 'Icona';

  @override
  String get trackersFieldColor => 'Colore';

  @override
  String get trackersDirectionAtLeast => 'Almeno';

  @override
  String get trackersDirectionAtMost => 'Al massimo';

  @override
  String get trackersDirectionExact => 'Esatto';

  @override
  String get trackersAggregationSum => 'Somma';

  @override
  String get trackersAggregationAverage => 'Media';

  @override
  String get trackersAggregationLast => 'Ultimo';

  @override
  String get trackersButtonCancel => 'Annulla';

  @override
  String get trackersButtonSave => 'Salva';

  @override
  String get trackersTypeBoolean => 'Booleano';

  @override
  String get trackersTypeText => 'Testo';

  @override
  String get trackersTypeScale => 'Scala';

  @override
  String get trackersTypeNumeric => 'Numerico';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numerico ($unit)';
  }

  @override
  String get trackersIconFitness => 'Forma fisica';

  @override
  String get trackersIconFood => 'Alimentazione';

  @override
  String get trackersIconMoney => 'Denaro';

  @override
  String get trackersIconRead => 'Lettura';

  @override
  String get trackersIconMood => 'Umore';

  @override
  String get trackersIconWater => 'Acqua';

  @override
  String get trackersIconSleep => 'Sonno';

  @override
  String get trackersIconCheck => 'Spunta';

  @override
  String get trackersIconStar => 'Stella';

  @override
  String get trackersColorDefault => 'Predefinito';

  @override
  String get trackersColorBlue => 'Blu';

  @override
  String get trackersColorGreen => 'Verde';

  @override
  String get trackersColorOrange => 'Arancione';

  @override
  String get trackersColorPurple => 'Viola';

  @override
  String get trackersColorPink => 'Rosa';

  @override
  String get trackersColorRed => 'Rosso';

  @override
  String get trackersColorTeal => 'Verde petrolio';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Registrazioni eliminate';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'Nessuna registrazione eliminata da ripristinare.';

  @override
  String get trackerDetailRestoreEntry => 'Ripristina';

  @override
  String get trackerDetailRestoreExplanation =>
      'Il ripristino aggiunge nuovamente a questa misurazione lo stesso valore, la stessa data e la stessa nota.';

  @override
  String get trackerDetailTitle => 'Misurazione';

  @override
  String get trackerDetailNotFound => 'Misurazione non trovata';

  @override
  String get trackerDetailAddEntryTooltip => 'Aggiungi registrazione';

  @override
  String get trackerDetailEmptyEntries => 'Ancora nessuna registrazione.';

  @override
  String get trackerDetailMenuEdit => 'Modifica';

  @override
  String get trackerDetailMenuDelete => 'Elimina';

  @override
  String get trackerDetailDeleteDialogTitle => 'Eliminare la registrazione?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Questa operazione rimuoverà la registrazione dalla misurazione.';

  @override
  String get trackerDetailButtonCancel => 'Annulla';

  @override
  String get trackerDetailButtonDelete => 'Elimina';

  @override
  String get trackerDetailButtonSave => 'Salva';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Nuova registrazione';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Modifica registrazione';

  @override
  String get trackerDetailPickDate => 'Scegli data';

  @override
  String get trackerDetailPickTime => 'Scegli ora';

  @override
  String get trackerDetailEntryDone => 'Fatto';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Valore ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Testo';

  @override
  String get trackerDetailEntryFieldValue => 'Valore';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Valore ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Nota (facoltativa)';

  @override
  String get trackerDetailValueDone => 'Fatto';

  @override
  String get trackerDetailValueNotDone => 'Non fatto';

  @override
  String get trackerDetailValueText => 'Testo';

  @override
  String get trackerDetailTypeBoolean => 'Booleano';

  @override
  String get trackerDetailTypeText => 'Testo';

  @override
  String get trackerDetailTypeScale => 'Scala';

  @override
  String get trackerDetailTypeNumeric => 'Numerico';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numerico ($unit)';
  }

  @override
  String get archiveTitle => 'Centro archivi';

  @override
  String get archiveActionCancel => 'Annulla';

  @override
  String get archiveActionSelect => 'Seleziona';

  @override
  String get archiveSearchLabel => 'Cerca categorie archiviate';

  @override
  String get archiveEmptyTitle => 'Nessuna categoria archiviata';

  @override
  String get archiveEmptyMessage => 'Le categorie archiviate compariranno qui.';

  @override
  String archiveArchivedOn(String date) {
    return 'Archiviata il $date';
  }

  @override
  String get archiveMenuUnarchive => 'Ripristina dall\'archivio';

  @override
  String get archiveMenuDeletePermanently => 'Elimina definitivamente';

  @override
  String archiveSelectedCount(int count) {
    return 'Selezionate: $count';
  }

  @override
  String get archiveBulkDelete => 'Elimina';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Ripristina dall\'archivio ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return 'Ripristinare «$title» dall\'archivio?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'Ripristinare le categorie selezionate dall\'archivio?';

  @override
  String get archiveDialogCancel => 'Annulla';

  @override
  String get archiveDialogUnarchive => 'Ripristina dall\'archivio';

  @override
  String get archiveDialogDeletePermanently => 'Elimina definitivamente';

  @override
  String archiveDeleteOneTitle(String title) {
    return 'Eliminare definitivamente «$title»?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Questa operazione non può essere annullata. La misurazione, le sue registrazioni e i suoi piani verranno eliminati. L\'eliminazione dal cloud richiede una connessione e resterà in attesa fino alla conferma.';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie',
      one: '$count categoria',
    );
    return 'Eliminare definitivamente $_temp0?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Questa operazione non può essere annullata. Queste misurazioni, le relative registrazioni e i piani verranno eliminati. L\'eliminazione dal cloud richiede una connessione e resterà in attesa fino alla conferma.';

  @override
  String get archiveRemotePending =>
      'L\'eliminazione dal cloud non è ancora confermata. Collegati a Internet e riprova.';

  @override
  String get archiveDeletedLocally =>
      'Eliminato da questo dispositivo. Eliminazione dal cloud in attesa.';

  @override
  String get archiveRemoteConfirmed => 'Eliminazione dal cloud confermata.';

  @override
  String get archiveSelectionChanged =>
      'L\'archivio è cambiato. Controlla la selezione e riprova.';

  @override
  String get archiveSnackRestored => 'Ripristinato';

  @override
  String get archiveSnackDeleted => 'Eliminato definitivamente';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie eliminate',
      one: '$count categoria eliminata',
    );
    return '$_temp0 definitivamente';
  }

  @override
  String get archiveDateToday => 'oggi';

  @override
  String get archiveDateYesterday => 'ieri';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0 fa';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'il $day/$month/$year';
  }

  @override
  String get exportTitle => 'Esporta';

  @override
  String get exportSectionFormat => 'Formato';

  @override
  String get exportSectionCategory => 'Categoria';

  @override
  String get exportSectionDateRange => 'Intervallo di date';

  @override
  String get exportSectionPreview => 'Anteprima';

  @override
  String get exportAllCategories => 'Tutte le categorie';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (archiviata)';
  }

  @override
  String get exportFieldCategory => 'Categoria';

  @override
  String get exportIncludeArchived => 'Includi categorie archiviate';

  @override
  String get exportRangeCustom => 'Personalizzato';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verranno esportate: $count registrazioni',
      one: 'Verrà esportata: $count registrazione',
    );
    return '$_temp0';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Elementi non validi ignorati: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Intervallo: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Categoria: $label';
  }

  @override
  String get exportButtonExport => 'Esporta in un file';

  @override
  String get exportButtonExporting => 'Esportazione...';

  @override
  String get exportLastPathTitle => 'Percorso dell\'ultima esportazione';

  @override
  String get exportCopyPath => 'Copia percorso';

  @override
  String get exportSnackPathCopied => 'Percorso copiato';

  @override
  String get exportErrorTitle => 'Esportazione non riuscita';

  @override
  String get exportSnackFailed => 'Esportazione non riuscita';

  @override
  String get exportSnackDone => 'Esportato';

  @override
  String get searchTitle => 'Cerca';

  @override
  String searchTabEntries(int count) {
    return 'Registrazioni ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Categorie ($count)';
  }

  @override
  String get searchLoadingTitle => 'Caricamento';

  @override
  String get searchLoadingMessage => 'Preparazione della ricerca…';

  @override
  String get searchTypeToSearchTitle => 'Scrivi per cercare';

  @override
  String get searchEntriesHint =>
      'Cerca registrazioni per nota, valore o categoria.';

  @override
  String get searchCategoriesHint => 'Cerca categorie per titolo.';

  @override
  String get searchNoResultsTitle => 'Nessun risultato';

  @override
  String get searchNoResultsMessage => 'Prova un\'altra ricerca.';

  @override
  String get searchAreasOffNote =>
      'Le registrazioni delle categorie di memoria disattivate non vengono cercate.';

  @override
  String get searchAreasOffOpen => 'Apri le impostazioni della memoria';

  @override
  String searchShowingLatest(int count) {
    return 'Ultimi $count risultati (affina la ricerca per vederne altri)';
  }

  @override
  String get searchFieldLabel => 'Cerca';

  @override
  String get searchFilterAll => 'Tutte';

  @override
  String get searchFilterCustom => 'Personalizzato';

  @override
  String get searchIncludeArchived => 'Includi archiviati';

  @override
  String get searchFieldCategory => 'Categoria';

  @override
  String get searchAllCategories => 'Tutte le categorie';

  @override
  String get searchCategoryArchived => 'Archiviata';

  @override
  String get searchCategoryActive => 'Attivo';

  @override
  String get searchErrorTitle => 'Impossibile caricare la ricerca';

  @override
  String get healthLogsTitle => 'Registri sullo stato';

  @override
  String get healthLogsLoadingTitle => 'Caricamento dei registri';

  @override
  String get healthLogsLoadingMessage =>
      'Recupero dei registri recenti sullo stato...';

  @override
  String get healthLogsErrorTitle => 'Impossibile caricare i registri';

  @override
  String get healthLogsRetry => 'Riprova';

  @override
  String get healthLogsFilterAll => 'Tutti';

  @override
  String get healthLogsFilterError => 'Errore';

  @override
  String get healthLogsFilterWarn => 'Avviso';

  @override
  String get healthLogsFilterInfo => 'Info';

  @override
  String get healthLogsCopy => 'Copia';

  @override
  String get healthLogsExport => 'Esporta';

  @override
  String get healthLogsClear => 'Cancella';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Ultimi $count risultati';
  }

  @override
  String get healthLogsEmptyTitle => 'Ancora nessun registro';

  @override
  String get healthLogsEmptyMessage =>
      'I registri sullo stato appariranno qui.';

  @override
  String get healthLogsEmptyFilterTitle => 'Nessun registro con questo filtro';

  @override
  String get healthLogsEmptyFilterMessage => 'Prova un altro filtro.';

  @override
  String get healthLogsSnackCopied => 'Copiato';

  @override
  String get healthLogsExportUnsupported =>
      'Esportazione non ancora supportata';

  @override
  String healthLogsExportedTo(String path) {
    return 'Esportato in $path';
  }

  @override
  String get healthLogsExportFailed => 'Esportazione non riuscita';

  @override
  String get healthLogsClearDialogTitle =>
      'Cancellare tutti i registri sullo stato?';

  @override
  String get healthLogsClearDialogBody =>
      'Questa operazione rimuoverà definitivamente tutti i registri.';

  @override
  String get healthLogsDialogCancel => 'Annulla';

  @override
  String get healthLogsDialogClear => 'Cancella';

  @override
  String get healthLogsSnackCleared => 'Registri cancellati';

  @override
  String get calendarTitle => 'Archivio';

  @override
  String get calendarEmptyDay => 'Nessuna registrazione per questo giorno.';

  @override
  String get calendarUnknownLabel => 'Sconosciuto';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Mensile • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Prec.';

  @override
  String get monthlyNextTooltip => 'Avanti';

  @override
  String monthlyBestStreak(int count) {
    return 'Serie migliore: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Lun';

  @override
  String get monthlyWeekdayTue => 'Mar';

  @override
  String get monthlyWeekdayWed => 'Mer';

  @override
  String get monthlyWeekdayThu => 'Gio';

  @override
  String get monthlyWeekdayFri => 'Ven';

  @override
  String get monthlyWeekdaySat => 'Sab';

  @override
  String get monthlyWeekdaySun => 'Dom';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Completati: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parametri',
      one: '$count parametro',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ore',
      one: '$hours ora',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks settimane',
      one: '$weeks settimana',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return '$_temp0 / settimana';
  }

  @override
  String get templatesMetaFastCycle => 'Ciclo rapido';

  @override
  String get templatesMetaSustainable => 'Sostenibile';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g di carboidrati';

  @override
  String get templatesMetaMinuteRange => '45-60 min';

  @override
  String get templatesMetaDaily => 'Giornaliero';

  @override
  String get templatesDomainBloodwork => 'Sangue';

  @override
  String get templatesDomainBreathing => 'Respirazione';

  @override
  String get templatesDomainRoutine => 'Routine';

  @override
  String get templatesDomainDiet => 'Dieta';

  @override
  String get templatesDomainWorkout => 'Allenamento';

  @override
  String get templatesDomainSleep => 'Sonno';

  @override
  String get templatesBreathingBoxTitle => 'Respirazione quadrata';

  @override
  String get templatesBreathingBoxTagline => 'Equilibrio e concentrazione';

  @override
  String get templatesBreathing478Title => 'Tecnica 4-7-8';

  @override
  String get templatesBreathing478Tagline => 'Calma prima del sonno';

  @override
  String get templatesBreathingCoherentTitle => 'Respirazione coerente';

  @override
  String get templatesBreathingCoherentTagline =>
      'Variabilità della frequenza cardiaca';

  @override
  String get templatesBreathingTriangleTitle => 'Respirazione triangolare';

  @override
  String get templatesBreathingTriangleTagline => 'Un inizio semplice';

  @override
  String get templatesBreathingExtendedTitle => 'Espirazione prolungata';

  @override
  String get templatesBreathingExtendedTagline => 'Attivazione parasimpatica';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energia e resilienza';

  @override
  String get templatesRoutineMorningTitle => 'Routine mattutina';

  @override
  String get templatesRoutineMorningTagline => 'Inizia una giornata ideale';

  @override
  String get templatesRoutineEveningTitle => 'Routine serale';

  @override
  String get templatesRoutineEveningTagline => 'Riposa e preparati';

  @override
  String get templatesRoutineDeepWorkTitle => 'Blocco di lavoro approfondito';

  @override
  String get templatesRoutineDeepWorkTagline =>
      'Sessione di concentrazione di 90 min';

  @override
  String get templatesDietMediterraneanTitle => 'Dieta mediterranea';

  @override
  String get templatesDietMediterraneanTagline => 'Equilibrio a lungo termine';

  @override
  String get templatesDietLowCarbTitle => 'Pochi carboidrati';

  @override
  String get templatesDietLowCarbTagline => 'Controllo della glicemia';

  @override
  String get templatesDietFasting168Title => 'Digiuno intermittente 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Flessibilità metabolica';

  @override
  String get templatesWorkoutPplTitle => 'Spinta / Trazione / Gambe';

  @override
  String get templatesWorkoutPplTagline => 'Ipertrofia classica';

  @override
  String get templatesWorkoutFullBodyTitle => 'Corpo intero';

  @override
  String get templatesWorkoutFullBodyTagline => 'Livello iniziale';

  @override
  String get templatesWorkoutZone2Title => 'Cardio in zona 2';

  @override
  String get templatesWorkoutZone2Tagline => 'Capacità mitocondriale';

  @override
  String get templatesSleepHygieneTitle => 'Protocollo di igiene del sonno';

  @override
  String get templatesSleepHygieneTagline => 'Reimpostazione circadiana';

  @override
  String get templatesSleepBlueLightTitle => 'Riduzione della luce blu';

  @override
  String get templatesSleepBlueLightTagline => 'Protezione della melatonina';

  @override
  String get todayMoodTrendEmpty =>
      'Ancora nessuna registrazione dell\'umore. Inizia registrando oggi.';

  @override
  String get todayMoodSaveError => 'Impossibile salvare. Riprova.';

  @override
  String get todayMoodEmotionHappy => 'Felice';

  @override
  String get todayMoodEmotionPeaceful => 'Sereno';

  @override
  String get todayMoodEmotionMotivated => 'Motivato';

  @override
  String get todayMoodEmotionWorried => 'Preoccupato';

  @override
  String get todayMoodEmotionStressed => 'Stressato';

  @override
  String get todayMoodEmotionTired => 'Stanco';

  @override
  String get todayMoodEmotionSad => 'Triste';

  @override
  String get todayMoodEmotionAngry => 'Arrabbiato';

  @override
  String get todayMoodEmotionFocused => 'Concentrato';

  @override
  String get todayMoodEmotionJoyful => 'Gioioso';

  @override
  String get todayMoodEmotionGrateful => 'Grato';

  @override
  String get todayMoodEmotionAnxious => 'Ansioso';

  @override
  String get todayMoodTriggerWork => 'Lavoro';

  @override
  String get todayMoodTriggerFamily => 'Famiglia';

  @override
  String get todayMoodTriggerHealth => 'Salute';

  @override
  String get todayMoodTriggerMoney => 'Denaro';

  @override
  String get todayMoodTriggerRelationship => 'Relazione';

  @override
  String get todayMoodTriggerSleep => 'Sonno';

  @override
  String get todayMoodTriggerOther => 'Altro';

  @override
  String get lifeMeditationOutlineNote =>
      'Questo è lo schema di un programma: segui i passaggi qui sopra al tuo ritmo.';

  @override
  String get financePortfolioEmptyTitle => 'Non hai ancora aggiunto beni.';

  @override
  String get financePortfolioEmptyBody =>
      'Inserisci il valore attuale dei beni che possiedi: qui appariranno patrimonio netto e ripartizione.';

  @override
  String get financePortfolioAddAssetButton => 'Aggiungi bene';

  @override
  String get financePortfolioFormAddTitle => 'Aggiungi bene';

  @override
  String get financePortfolioFormEditTitle => 'Modifica bene';

  @override
  String get financePortfolioFieldName => 'Nome del bene';

  @override
  String get financePortfolioFieldType => 'Tipo (ad es. liquidità, oro, fondo)';

  @override
  String get financePortfolioFieldValue => 'Valore attuale';

  @override
  String get financeFormSaveButton => 'Salva';

  @override
  String get financeFormDeleteButton => 'Elimina';

  @override
  String get financeAssetTypeOther => 'altro';

  @override
  String get financeBudgetEmptyTitle => 'Non hai ancora aggiunto budget.';

  @override
  String get financeBudgetEmptyBody =>
      'Imposta un limite mensile per categoria: le spese vengono calcolate automaticamente dalle transazioni reali.';

  @override
  String get financeBudgetAddButton => 'Aggiungi budget';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total di budget';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% utilizzato';
  }

  @override
  String get financeBudgetFormAddTitle => 'Aggiungi budget';

  @override
  String get financeBudgetFormEditTitle => 'Modifica budget';

  @override
  String get financeBudgetFieldCategory => 'Categoria';

  @override
  String get financeBudgetFieldLimit => 'Limite mensile';

  @override
  String get financeGoalsEmptyTitle => 'Non hai ancora aggiunto obiettivi.';

  @override
  String get financeGoalsEmptyBody =>
      'Imposta un obiettivo di risparmio: ne monitoreremo l\'avanzamento e il completamento stimato.';

  @override
  String get financeGoalsAddButton => 'Aggiungi obiettivo';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obiettivi attivi',
      one: '$count obiettivo attivo',
    );
    return '$_temp0 · media';
  }

  @override
  String get financeGoalsEtaCompleted => 'completato';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months mesi',
      one: '$months mese',
    );
    return '~$_temp0 · $amount/mese';
  }

  @override
  String get financeGoalsEtaNoContribution =>
      'nessun contributo mensile impostato';

  @override
  String get financeGoalsFormAddTitle => 'Aggiungi obiettivo';

  @override
  String get financeGoalsFormEditTitle => 'Modifica obiettivo';

  @override
  String get financeGoalsFieldName => 'Nome dell\'obiettivo';

  @override
  String get financeGoalsFieldTarget => 'Importo obiettivo';

  @override
  String get financeGoalsFieldCurrent => 'Importo attuale';

  @override
  String get financeGoalsFieldMonthly => 'Contributo mensile';

  @override
  String get financeSubsEmptyTitle => 'Non hai ancora aggiunto abbonamenti.';

  @override
  String get financeSubsEmptyBody =>
      'Aggiungi gli abbonamenti attivi e visualizza il costo mensile totale in un unico posto.';

  @override
  String get financeSubsAddSubscriptionButton => 'Aggiungi abbonamento';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abbonamenti attivi',
      one: '$count abbonamento attivo',
    );
    return '$_temp0';
  }

  @override
  String get financeSubsPerMonth => '/ mese';

  @override
  String get financeSubsPerYear => '/ anno';

  @override
  String get financeSubsFormAddTitle => 'Aggiungi abbonamento';

  @override
  String get financeSubsFormEditTitle => 'Modifica abbonamento';

  @override
  String get financeSubsFieldName => 'Nome';

  @override
  String get financeSubsFieldAmount => 'Importo';

  @override
  String get financeSubsFieldCategory => 'Categoria (ad es. svago)';

  @override
  String get financeSubsPeriodMonthly => 'Mensile';

  @override
  String get financeSubsPeriodYearly => 'Annuale';

  @override
  String get diagnosticsTopBarLabel => 'Impostazioni · Diagnostica';

  @override
  String get diagnosticsTitle => 'Diagnostica';

  @override
  String get diagnosticsIntro =>
      'Questo file contiene informazioni tecniche e registri recenti; viene usato per risolvere i problemi.';

  @override
  String get diagnosticsGenerating => 'Generazione...';

  @override
  String get diagnosticsGenerateExport => 'Genera ed esporta';

  @override
  String get diagnosticsExportFailed => 'Esportazione non riuscita';

  @override
  String get diagnosticsExportSuccess => 'Diagnostica esportata';

  @override
  String get diagnosticsLastGenerated => 'Ultima generazione';

  @override
  String get diagnosticsCopyPath => 'Copia percorso';

  @override
  String get diagnosticsPathCopied => 'Percorso copiato';

  @override
  String get aiJournalTitle => 'Inserimento rapido';

  @override
  String get aiJournalInstruction =>
      'Raccontami cosa hai fatto oggi e lo registrerò per te.';

  @override
  String get aiJournalHint =>
      'Ad es. «Mi sono allenato per 45min, ho mangiato un\'insalata di pollo ~500cal, bevuto 2L d\'acqua e studiato matematica per 30min»';

  @override
  String get aiJournalSubmitButton => 'Analizza e registra';

  @override
  String get aiJournalStatusAnalyzing => 'Analisi…';

  @override
  String get aiJournalStatusApplying => 'Applicazione…';

  @override
  String get aiJournalStatusCancelled => 'Annullato.';

  @override
  String get aiJournalNothingApplied =>
      'Impossibile salvare: il testo è ancora qui. Riprova oppure registra manualmente.';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count azioni applicate',
      one: '$count azione applicata',
    );
    return '$_temp0';
  }

  @override
  String get aiJournalCloudDisabled =>
      'L\'IA non è attiva. Il testo viene conservato; l\'inserimento manuale resta disponibile.';

  @override
  String get healthNoTrainingYet =>
      'Nessun allenamento registrato. Usa il pulsante Aggiungi per registrare la prima sessione.';

  @override
  String get healthNoBodyDataYet =>
      'Ancora nessun dato sulla composizione corporea.';

  @override
  String get healthNoNutritionYet =>
      'Nessun dato alimentare registrato. Usa il pulsante Aggiungi per registrare il primo pasto.';

  @override
  String get healthNoMealsLogged => 'Nessun pasto registrato per oggi.';

  @override
  String get healthBiologyTopBarLabel => 'Salute · Biologia';

  @override
  String get healthNoVitalsYet =>
      'Ancora nessuna misurazione dei parametri vitali. Usa il pulsante Aggiungi per registrare il primo valore.';

  @override
  String get healthNoBloodPanelYet => 'Nessun esame del sangue registrato.';

  @override
  String get healthNoNutrientPanelYet =>
      'Nessun profilo dei nutrienti registrato.';

  @override
  String get healthSupplementStackTitle => 'Integratori di oggi';

  @override
  String get archivedCatsTitle => 'Categorie archiviate';

  @override
  String get archivedCatsEmptyTitle => 'Nessun titolo archiviato';

  @override
  String get archivedCatsEmptyMessage =>
      'Archivia una categoria per vederla qui.';

  @override
  String get archivedCatsErrorTitle =>
      'Impossibile caricare le categorie archiviate';

  @override
  String get archivedCatsErrorMessage => 'Riprova.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Unità: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Ripristina dall\'archivio';

  @override
  String get archivedCatsUnarchivedSnack =>
      'Categoria ripristinata dall\'archivio';

  @override
  String get archivedCatsActionFailedSnack => 'Operazione non riuscita';

  @override
  String get archivedCatsTypeBoolean => 'Booleano';

  @override
  String get archivedCatsTypeText => 'Testo';

  @override
  String get archivedCatsTypeScale => 'Scala';

  @override
  String get archivedCatsTypeNumeric => 'Numerico';

  @override
  String get sysRecoverySecurityWarning => 'AVVISO DI SICUREZZA';

  @override
  String get sysRecoveryDbFailed => 'Impossibile aprire il database.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'Al momento l\'app non può accedere alla chiave di sicurezza dei dati. Riprova quando l\'archivio sicuro è disponibile oppure contatta l\'assistenza. Reimpostare i dati locali non ripristinerà l\'accesso alla chiave.';

  @override
  String get sysRecoveryTemporaryFault =>
      'I tuoi dati sono ancora su questo telefono. Libera spazio o attendi un momento, poi riprova. Se il problema continua, contatta l’assistenza.';

  @override
  String get sysRecoveryResetUnfinished =>
      'La reimpostazione non è terminata. Alcuni dati potrebbero essere già stati cancellati. Continuando verrà cancellato il resto.';

  @override
  String get sysRecoveryFaultPersists =>
      'L’app non è riuscita ad aprire i tuoi dati in diversi avvii. I dati sono ancora su questo telefono. Prima riavvia il telefono, aggiorna l’app e riprova. Se non basta, contatta l’assistenza oppure reimposta e ricomincia da zero.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'I tuoi dati sono ancora su questo telefono, ma la relativa chiave di sicurezza non è stata trasferita insieme a essi quando il telefono è stato sottoposto a backup o sostituito.\n\nSul vecchio telefono aggiorna l\'app e crea un file di trasferimento con “$feature” nelle Impostazioni. Oppure configura di nuovo questo telefono da un backup crittografato del computer.\n\nSe non hai più il vecchio telefono, questi dati non possono essere aperti. Puoi reimpostare e ricominciare da zero.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'I tuoi dati sono ancora su questo telefono, ma la relativa chiave di sicurezza non è stata trasferita insieme a essi quando il telefono è stato sottoposto a backup o sostituito.\n\nSul vecchio telefono aggiorna l\'app e crea un file di trasferimento con “$feature” nelle Impostazioni.\n\nSe non hai più il vecchio telefono, questi dati non possono essere aperti. Puoi reimpostare e ricominciare da zero.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'La reimpostazione cancella in modo permanente i dati di questo telefono. L\'operazione non può essere annullata.';

  @override
  String get sysRecoveryRetry => 'Riprova';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Reimposta dati locali (distruttivo)';

  @override
  String get sysRecoveryResetTitle => 'Reimpostare tutti i dati locali?';

  @override
  String get sysRecoveryResetWarning =>
      'Questa operazione eliminerà DEFINITIVAMENTE tutti i dati locali sanitari, finanziari e personali.';

  @override
  String get sysRecoveryResetIrreversible =>
      'Questa operazione non può essere annullata.';

  @override
  String get sysRecoveryCancel => 'Annulla';

  @override
  String get sysRecoveryResetEverything => 'REIMPOSTA TUTTO';

  @override
  String get sysRecoveryConfirmTitle => 'Conferma reimpostazione';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Scrivi «$token» per confermare:';
  }

  @override
  String get sysRecoveryConfirm => 'Conferma';

  @override
  String get safeRecoveryCriticalError => 'ERRORE CRITICO';

  @override
  String get safeRecoveryHeadline => 'Si è verificato un problema.';

  @override
  String get safeRecoveryQuote =>
      '«LifeOS non può continuare in sicurezza. Prova a riavviare l\'app.»';

  @override
  String get safeRecoveryRestart => 'Riavvia l\'app';

  @override
  String get safeRecoveryResetLocal => 'Reimposta dati locali';

  @override
  String get safeRecoveryResetDialogTitle => 'Reimpostare i dati?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Tutti i dati locali verranno eliminati. Questa operazione non può essere annullata.';

  @override
  String get safeRecoveryResetDialogCancel => 'Annulla';

  @override
  String get safeRecoveryResetDialogConfirm => 'Reimposta';

  @override
  String get backFabLabel => 'Indietro';

  @override
  String get dosedTagAdd => 'Aggiungi';

  @override
  String get aiConfirmReviewTitle => 'Esamina i risultati dell\'IA';

  @override
  String get aiConfirmActionsTitle => 'Conferma azioni';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Attendibilità: $percent%';
  }

  @override
  String get aiConfirmCancel => 'Annulla';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Applica $count azioni',
      one: 'Applica $count azione',
      zero: 'Applica azione',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Ancora nessun obiettivo attivo. Crea il primo qui sopra.';

  @override
  String get educationPomodoroFocusTip =>
      'Proteggi il tempo di concentrazione: affronta il compito più difficile in questa sessione e lascia le distrazioni per dopo.';

  @override
  String get educationPomodoroFocusLabel => 'Sessione di concentrazione';

  @override
  String get educationPomodoroBreakLabel => 'Intervallo';

  @override
  String get educationPomodoroSessionsEmpty =>
      'Nessuna registrazione di studio oggi.';

  @override
  String get educationPomodoroCourseLabel => 'MATERIA';

  @override
  String get educationPomodoroCoursePick => 'Scegli una materia';

  @override
  String get educationPomodoroNoCourses =>
      'Aggiungi prima una materia per salvare il tempo di concentrazione e visualizzarlo nelle analisi.';

  @override
  String get educationPomodoroAddCourse => 'Aggiungi materia';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile salvare $count blocchi di concentrazione completati.',
      one: 'Impossibile salvare 1 blocco di concentrazione completato.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'Salvato oggi';

  @override
  String get educationPomodoroStatusDone => 'fatto';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get stressLevelOptimal => 'Ottimale – Pronto';

  @override
  String get stressLevelLow => 'Stress basso';

  @override
  String get stressLevelModerate => 'Carico moderato';

  @override
  String get stressLevelHigh => 'Sollecitazione alta';

  @override
  String get stressLevelOverreached => 'Sovraccarico';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'FC a riposo';

  @override
  String get stressFactorSleepDebt => 'Debito di sonno';

  @override
  String get stressFactorTrainingLoad => 'Carico di allenamento';

  @override
  String get stressFactorNasaTlx => 'Soggettivo (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Pronto';

  @override
  String get recoveryLevelModerate => 'Moderato';

  @override
  String get recoveryLevelFatigued => 'Affaticato';

  @override
  String get recoveryLevelRest => 'Riposo';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV sotto il riferimento, valuta una giornata leggera';

  @override
  String get recoveryRecHrvSuppressed =>
      'HRV notevolmente ridotta, dai priorità al riposo';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'FC a riposo aumentata di $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Solo ${hours}h di sonno la scorsa notte';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Debito di sonno accumulato di ${hours}h';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Carico di allenamento recente alto, monitora il recupero';

  @override
  String get recoveryRecGood =>
      'Il recupero sembra buono, pronto per allenarti';

  @override
  String get financeTodayNoTransactions => 'Nessuna transazione oggi.';

  @override
  String get categoriesHeading => 'Categorie';

  @override
  String get brainMoodSaveFailed => 'Impossibile salvare. Riprova.';

  @override
  String get brainMoodScaleVeryBad => 'molto male';

  @override
  String get brainMoodScaleBad => 'male';

  @override
  String get brainMoodScaleOkay => 'discreto';

  @override
  String get brainMoodScaleGood => 'bene';

  @override
  String get brainMoodScaleVeryGood => 'molto bene';

  @override
  String get brainEnergyScaleVeryLow => 'molto basso';

  @override
  String get brainEnergyScaleLow => 'basso';

  @override
  String get brainEnergyScaleMedium => 'medio';

  @override
  String get brainEnergyScaleHigh => 'alto';

  @override
  String get brainEnergyScaleVeryHigh => 'molto alto';

  @override
  String get brainCycleSaveFailed => 'Impossibile salvare. Riprova.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Inizio del ciclo. Concediti spazio.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'L\'energia aumenta. Un buon momento per cose nuove.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Periodo di massima energia.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Una fase di rallentamento. Dai priorità al riposo.';

  @override
  String get brainCyclePhaseMenstrual => 'Mestruale';

  @override
  String get brainCyclePhaseFollicular => 'Follicolare';

  @override
  String get brainCyclePhaseOvulation => 'Ovulazione';

  @override
  String get brainCyclePhaseLuteal => 'Luteale';

  @override
  String get onboardingRecoAddFailed => 'Impossibile aggiungere. Riprova.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routine',
      one: '$count routine',
    );
    return '✓ $_temp0 + 1 programma aggiunti';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routine aggiunte',
      one: '$count routine aggiunta',
    );
    return '✓ $_temp0';
  }

  @override
  String get onboardingRecoProgramSleepReset7 =>
      'Ripartenza del sonno in 7 giorni';

  @override
  String get onboardingRecoProgramMorningReset21 =>
      'Ripartenza mattutina in 21 giorni';

  @override
  String get onboardingRecoProgramHabit66 => 'Una nuova abitudine in 66 giorni';

  @override
  String get todayHydrationAddButton => 'Aggiungi';

  @override
  String get healthInsightSleepDebtTitle => 'Debito di sonno accumulato';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Rilevato un debito di sonno di $hours ore nell\'ultima settimana. AASM raccomanda 7+ ore a notte.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Punta a 30-60 minuti di sonno in più nelle prossime notti';

  @override
  String get healthInsightSleepDebtStep2 => 'Mantieni orari di sonno regolari';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Limita gli schermi 1 ora prima di coricarti';

  @override
  String get healthInsightLoadSpikeTitle => 'Picco del carico di allenamento';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'Il carico settimanale di allenamento è aumentato del $percent% rispetto alla settimana scorsa. Aumenti rapidi del carico possono aumentare il rischio di infortunio.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Valuta una sessione più leggera o una giornata di recupero attivo';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Presta attenzione a stanchezza insolita o fastidi articolari';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Aumenta gradualmente il carico di allenamento del 10-15% alla settimana';

  @override
  String get healthInsightStressHighTitle => 'Rilevato stress elevato';

  @override
  String healthInsightStressHighReason(int score) {
    return 'Il tuo punteggio di stress è $score/100.';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Prova un esercizio di respirazione di 5 minuti';

  @override
  String get healthInsightStressHighStep2 =>
      'Se possibile, fai una breve passeggiata all\'aperto';

  @override
  String get healthInsightStressHighStep3 =>
      'Valuta di annotare ciò che causa stress per prenderne consapevolezza';

  @override
  String get healthInsightNutritionTitle => 'Alimentazione fuori obiettivo';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Il tuo punteggio di aderenza alimentare è $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Rivedi gli obiettivi di calorie e macronutrienti';

  @override
  String get healthInsightNutritionStep2 =>
      'Pianifica i pasti per i prossimi 2-3 giorni';

  @override
  String get healthInsightNutritionStep3 =>
      'Se monitorare è difficile, concentrati prima sull\'apporto proteico';

  @override
  String get healthInsightCardioTitle => 'Metriche cardiometaboliche';

  @override
  String get healthInsightCardioReason =>
      'Alcuni indicatori cardiometabolici sono fuori dall\'intervallo normale.';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return 'La tua pressione arteriosa media di $systolic/$diastolic mmHg è fuori dall\'intervallo normale.';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'Il tuo HbA1c di $value è fuori dall\'intervallo normale.';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return 'La tua pressione arteriosa media di $systolic/$diastolic mmHg e il tuo HbA1c di $hba1c sono fuori dall\'intervallo normale.';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Discuti questi andamenti con il tuo professionista sanitario';

  @override
  String get healthInsightCardioStep2 => 'Continua il monitoraggio regolare';

  @override
  String get healthInsightCardioDisclaimer =>
      'Non è una diagnosi medica. Consulta un professionista sanitario per l\'interpretazione clinica.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'Carico sistemico alto';

  @override
  String get healthInsightSystemStrainTitleElevated =>
      'Carico sistemico elevato';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Punteggio di carico complessivo: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Rilevati più segnali di stress.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Dai priorità a 8+ ore di sonno stanotte';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Valuta una giornata di riposo o recupero attivo';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Riduci l\'assunzione di caffeina e stimolanti';

  @override
  String get healthInsightAutonomicTitle => 'Attività simpatica elevata';

  @override
  String get healthInsightAutonomicStep1 =>
      'Pratica la respirazione profonda o quadrata (schema 4-7-8)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Limita temporaneamente l\'allenamento ad alta intensità';

  @override
  String get healthInsightAutonomicStep3 =>
      'Concentrati sull\'attivazione parasimpatica: passeggiate nella natura, meditazione';

  @override
  String get healthInsightCardioRiskTitle => 'Rischio cardiometabolico elevato';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Punteggio di rischio: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Identificati più fattori di rischio.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Discuti il profilo di rischio con il tuo professionista sanitario';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Concentrati sui fattori modificabili: attività fisica, alimentazione, gestione dello stress';

  @override
  String get healthInsightCrpSpikeTitle => 'Rilevato picco di infiammazione';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Monitora i sintomi e registra eventuali malattie';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Assicurati riposo e recupero adeguati';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Valuta un esame CRP di controllo tra 2-4 settimane';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count controlli in scadenza',
      one: '1 controllo in scadenza',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Potrebbe essere il momento di programmare $count controlli preventivi.',
      one: 'Potrebbe essere il momento di programmare 1 controllo preventivo.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Rivedi il calendario dei controlli nella Cronologia della salute';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Prenota i controlli scaduti con il tuo professionista sanitario';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Promemoria di consapevolezza generale. Il calendario effettivo dei controlli è stabilito dal tuo professionista sanitario.';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return 'Punteggio: $score/100.';
  }

  @override
  String get healthInsightFitnessLowTitle =>
      'La forma fisica richiede attenzione';

  @override
  String get healthInsightFitnessModerateTitle =>
      'La forma fisica può migliorare';

  @override
  String get healthInsightStrengthLowTitle => 'La forza richiede attenzione';

  @override
  String get healthInsightStrengthModerateTitle => 'La forza può migliorare';

  @override
  String get healthInsightSleepLowTitle => 'Il sonno richiede attenzione';

  @override
  String get healthInsightSleepModerateTitle => 'Il sonno può migliorare';

  @override
  String get healthInsightNutritionLowTitle =>
      'L\'alimentazione richiede attenzione';

  @override
  String get healthInsightNutritionModerateTitle =>
      'L\'alimentazione può migliorare';

  @override
  String get healthInsightStressLowTitle => 'Lo stress richiede attenzione';

  @override
  String get healthInsightStressModerateTitle => 'Lo stress può migliorare';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'La salute cardiometabolica richiede attenzione';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'La salute cardiometabolica può migliorare';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Punta a 150+ min di attività moderata alla settimana (OMS)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Inizia con passeggiate di 10 minuti e aumenta gradualmente';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Punta a 2+ giorni di allenamento di forza alla settimana (OMS)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Concentrati su movimenti multiarticolari per i principali gruppi muscolari';

  @override
  String get healthInsightSleepActionStep1 => 'Punta a 7+ ore a notte (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Mantieni orari di sonno regolari';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Registra i pasti con costanza per un monitoraggio migliore';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Concentrati prima sul raggiungimento degli obiettivi proteici';

  @override
  String get healthInsightStressActionStep1 =>
      'Rivedi le tue registrazioni recenti dello stress';

  @override
  String get healthInsightStressActionStep2 =>
      'Prova respirazione o meditazione per 5 min al giorno';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Continua il monitoraggio regolare';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Consulta un professionista sanitario per l\'interpretazione';

  @override
  String get screeningAnnualCheckupTitle => 'Controllo sanitario annuale';

  @override
  String get screeningAnnualCheckupRationale =>
      'Consigliato ogni anno per tutti gli adulti.';

  @override
  String get screeningBloodPanelTitle => 'Esami del sangue annuali';

  @override
  String get screeningBloodPanelRationale =>
      'Esami del sangue completi annuali per monitorare i valori di riferimento.';

  @override
  String get screeningDentalTitle => 'Controllo dentistico';

  @override
  String get screeningDentalRationale =>
      'Consigliato ogni 6 mesi per la salute orale.';

  @override
  String get screeningEyeExamTitle => 'Visita oculistica';

  @override
  String get screeningEyeExamRationale =>
      'Visite oculistiche consigliate ogni 1-2 anni.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Visite oculistiche annuali consigliate per gli adulti di 60+ anni.';

  @override
  String get screeningBloodPressureTitle =>
      'Controllo della pressione arteriosa';

  @override
  String get screeningBloodPressureRationale =>
      'Monitoraggio regolare della pressione consigliato per tutti gli adulti.';

  @override
  String get screeningLipidPanelTitle => 'Profilo lipidico';

  @override
  String get screeningLipidPanelRationale =>
      'Controllo dei lipidi ogni 4-6 anni per gli adulti sotto i 40 anni.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Esame annuale dei lipidi consigliato per gli adulti di 40+ anni.';

  @override
  String get screeningDiabetesTitle =>
      'Screening del diabete (HbA1c/glicemia a digiuno)';

  @override
  String get screeningDiabetesRationale =>
      'Screening del diabete consigliato ogni 3 anni per gli adulti di 35+ anni.';

  @override
  String get screeningColonTitle => 'Screening del tumore del colon-retto';

  @override
  String get screeningColonRationale =>
      'Screening del colon-retto consigliato a partire dai 45 anni.';

  @override
  String get screeningSkinTitle => 'Screening dei tumori cutanei';

  @override
  String get screeningSkinRationale => 'Esame annuale della pelle consigliato.';

  @override
  String get healthAnalyticsEmpty =>
      'Dati sanitari ancora insufficienti per le analisi. Quando inizi a registrare attività, sonno e alimentazione, qui appariranno analisi personalizzate.';

  @override
  String get genericError => 'Si è verificato un problema. Riprova.';

  @override
  String get paywallUpgradeCta => 'Passa a Premium';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Riepilogo mensile';

  @override
  String get paywallLabelHealthAnalytics => 'Analisi della salute';

  @override
  String get paywallLabelEducationAnalytics => 'Analisi della formazione';

  @override
  String get appShellOfflineBanner =>
      'Offline: le modifiche vengono salvate localmente';

  @override
  String get paywallLabelAiJournal => 'Diario IA';

  @override
  String get lifeJournalSaveFailed =>
      'Impossibile salvare: il testo è ancora nel campo, riprova.';

  @override
  String get paywallLabelTrackers => 'Misurazioni';

  @override
  String get paywallLabelCrossDomain => 'Analisi tra aree diverse';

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
    return '$value g';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get routineTypeAvoidLabel => 'Abbandona';

  @override
  String get bloodCategoryHematology => 'Ematologia';

  @override
  String get bloodCategoryMetabolic => 'Metabolismo';

  @override
  String get bloodCategoryLipid => 'Lipidi';

  @override
  String get bloodCategoryLiver => 'Fegato';

  @override
  String get bloodCategoryKidney => 'Reni';

  @override
  String get bloodCategoryThyroid => 'Tiroide';

  @override
  String get bloodCategoryHormone => 'Ormoni';

  @override
  String get bloodCategoryVitamin => 'Vitamine';

  @override
  String get bloodCategoryMineral => 'Minerali';

  @override
  String get bloodCategoryInflammation => 'Infiammazione';

  @override
  String get bloodCategoryCardiac => 'Cuore';

  @override
  String get meditationLevelBeginner => 'Principiante';

  @override
  String get meditationLevelIntermediate => 'Intermedio';

  @override
  String get meditationLevelAdvanced => 'Avanzato';

  @override
  String get meditationProg1Title => 'Consapevolezza in 7 giorni';

  @override
  String get meditationProg1Style => 'Consapevolezza';

  @override
  String get meditationProg1Duration => '7 giorni × 10 min';

  @override
  String get meditationProg1Desc =>
      'Tornare al respiro, scansione corporea, percepire il momento presente.';

  @override
  String get meditationProg1S1 => 'Giorno 1 — Solo respiro (10 min)';

  @override
  String get meditationProg1S2 => 'Giorno 2 — Scansione corporea (10 min)';

  @override
  String get meditationProg1S3 => 'Giorno 3 — Osservare i pensieri (12 min)';

  @override
  String get meditationProg1S4 =>
      'Giorno 4 — Consapevolezza dei suoni (10 min)';

  @override
  String get meditationProg1S5 => 'Giorno 5 — Meditazione camminata (15 min)';

  @override
  String get meditationProg1S6 => 'Giorno 6 — Consapevolezza aperta (15 min)';

  @override
  String get meditationProg1S7 =>
      'Giorno 7 — Gratitudine e intenzione (12 min)';

  @override
  String get meditationProg2Title => 'Metta (gentilezza amorevole)';

  @override
  String get meditationProg2Style => 'Gentilezza amorevole';

  @override
  String get meditationProg2Duration => '14 giorni × 12 min';

  @override
  String get meditationProg2Desc =>
      'Rivolgere compassione prima a te, poi ai tuoi cari e infine a tutti.';

  @override
  String get meditationProg2S1 => 'Settimana 1 — Amore per te';

  @override
  String get meditationProg2S2 =>
      'Settimana 2 — Ai tuoi cari, agli sconosciuti e a tutti';

  @override
  String get meditationProg3Title => 'Programma di respirazione';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 giorni × 15 min';

  @override
  String get meditationProg3Desc =>
      'Tecniche 4-7-8, respirazione quadrata e a narici alternate.';

  @override
  String get meditationProg3S1 => 'Settimana 1 — Respirazione 4-7-8';

  @override
  String get meditationProg3S2 =>
      'Settimana 2 — Respirazione quadrata (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'Settimana 3 — Nadi Shodhana (narici alternate)';

  @override
  String get meditationProg4Title => 'Meditazione per il sonno';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Flessibile × 20 min';

  @override
  String get meditationProg4Desc =>
      'Rilassamento di tutto il corpo a letto, lasciandosi andare al sonno.';

  @override
  String get meditationProg4S1 => 'Scansione corporea (20 min)';

  @override
  String get meditationProg4S2 => 'Rotazione Yoga Nidra (20 min)';

  @override
  String get meditationProg4S3 => 'Conteggio e respiro (15 min)';

  @override
  String get meditationProg5Title => 'Sviluppo della concentrazione';

  @override
  String get meditationProg5Style => 'Concentrazione';

  @override
  String get meditationProg5Duration => '30 giorni × 12 min';

  @override
  String get meditationProg5Desc =>
      'Concentrazione su un solo punto e attenzione prolungata.';

  @override
  String get meditationProg5S1 =>
      'Settimana 1 — Osservare la fiamma di una candela';

  @override
  String get meditationProg5S2 => 'Settimana 2 — Ripetizione del mantra';

  @override
  String get meditationProg5S3 => 'Settimana 3 — Conteggio (1-10)';

  @override
  String get meditationProg5S4 => 'Settimana 4 — Attenzione aperta';

  @override
  String get meditationProg6Title => 'Vipassana (visione profonda)';

  @override
  String get meditationProg6Style => 'Visione profonda';

  @override
  String get meditationProg6Duration => '60 giorni × 30 min';

  @override
  String get meditationProg6Desc =>
      'Osservare la natura transitoria di pensieri e sensazioni.';

  @override
  String get meditationProg6S1 =>
      'Mese 1 — Anapana (consapevolezza del respiro)';

  @override
  String get meditationProg6S2 => 'Mese 2 — Vipassana (sensazioni corporee)';

  @override
  String legalLastUpdated(String date) {
    return 'Ultimo aggiornamento: $date';
  }

  @override
  String get legalPrivacyTitle => 'Informativa sulla privacy';

  @override
  String get legalPrivacyUpdatedDate => '30 dicembre 2026';

  @override
  String get legalPrivacyContact =>
      'Per richieste di eliminazione, portabilità o opposizione al trattamento dei dati: support@yulalab.com — risposta entro 30 giorni ai sensi di GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Dati che raccogliamo';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS elabora principalmente sul dispositivo i tuoi dati sanitari, finanziari, formativi e di vita. Se crei un account, il tuo indirizzo email e il registro di autenticazione vengono conservati in Supabase. L\'app usa un identificatore del dispositivo generato casualmente per distinguere installazioni e conflitti di sincronizzazione.';

  @override
  String get legalPrivacyS1P2 => 'Dati che possono essere raccolti:';

  @override
  String get legalPrivacyS1P3 =>
      '• Account: email, password sottoposta a hashing';

  @override
  String get legalPrivacyS1P4 =>
      '• Salute: dati di sonno, allenamento, alimentazione, farmaci e parametri vitali che inserisci tu. Con la tua autorizzazione, LifeOS legge da Apple Health / Health Connect solo passi, sonno e allenamenti; legge i giorni delle mestruazioni solo se lo consenti a parte nel monitoraggio del ciclo. LifeOS non scrive nulla in queste app.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finanze: dati di transazioni, budget, obiettivi e abbonamenti';

  @override
  String get legalPrivacyS1P6 =>
      '• Vita: abitudini, diario, gratitudine, visione';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnostica: le segnalazioni di errore Sentry vengono inviate solo se attivi esplicitamente l\'invio di segnalazioni di arresto anomalo. I campi utente ed email vengono rimossi prima della trasmissione; possono rimanere informazioni tecniche sul dispositivo, sul sistema operativo e sull\'errore.';

  @override
  String get legalPrivacyS1P8 =>
      '• IA: l\'elaborazione di testo online richiede un\'approvazione separata per ogni richiesta. L\'approvazione mostra il testo selezionato, l\'eventuale data di riferimento locale, il fornitore e il modello. Il consenso alla sincronizzazione cloud non autorizza la condivisione con l\'IA.';

  @override
  String get legalPrivacyS1P9 =>
      '• Identificatore tecnico: identificatore del dispositivo generato casualmente, versione dell\'app e informazioni sullo stato della sincronizzazione';

  @override
  String get legalPrivacyS2Heading => '2. Conservazione dei dati';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS conserva i dati nell\'archivio locale dell\'app. La protezione dipende dalla piattaforma e dal tipo di archivio; le Impostazioni di Brain mostrano lo stato attuale. La sincronizzazione cloud facoltativa resta disattivata finché non la attivi.';

  @override
  String get legalPrivacyS2P2 =>
      'Se attivi esplicitamente la sincronizzazione cloud, i contenuti dei tracker supportati, l\'identificatore del dispositivo e i timestamp vengono inviati a Supabase. L\'accesso è limitato dall\'identità dell\'account e dalla Row Level Security; per un sistema online non viene fornita alcuna garanzia assoluta di accesso o disponibilità.';

  @override
  String get legalPrivacyS3Heading => '3. Servizi di terzi';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (account e sincronizzazione facoltativa): elabora email e registri di autenticazione, oltre ai contenuti dei tracker supportati e ai campi tecnici quando la sincronizzazione è attiva.';

  @override
  String get legalPrivacyS3P2 =>
      '• L\'IA online è facoltativa e richiede un\'approvazione separata del testo esatto per ogni richiesta. La registrazione manuale funziona senza IA.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (diagnostica facoltativa): può inviare eventi di errore e prestazioni solo se attivi esplicitamente le segnalazioni di arresto anomalo. Il monitoraggio automatico delle sessioni è disattivato; i campi utente ed email vengono rimossi, mentre il contesto tecnico può rimanere.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: gestione degli abbonamenti.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: sola lettura con la tua autorizzazione.';

  @override
  String get legalPrivacyS4Heading => '4. Utilizzo dei dati da parte dell\'IA';

  @override
  String get legalPrivacyS4P1 =>
      'Quando l\'IA online è disponibile, il testo approvato passa attraverso il gateway autenticato di LifeOS al fornitore indicato nell\'approvazione. Vengono inviati solo il testo selezionato e la data di riferimento necessaria; registrazioni salvate, audio e foto non vengono allegati automaticamente. Il gateway conserva identificativi delle richieste, identificativi di account/sessione, timestamp delle quote e contatori di token/costi per controllare accesso e utilizzo; i prompt originali e le risposte del modello non vengono conservati nel registro delle quote. L\'elaborazione del fornitore è soggetta alle sue condizioni applicabili. La registrazione manuale locale non richiede IA né sincronizzazione cloud.';

  @override
  String get legalPrivacyS5Heading =>
      '5. I tuoi diritti ai sensi di GDPR / KVKK';

  @override
  String get legalPrivacyS5P1 =>
      'Ai sensi di GDPR e KVKK hai i seguenti diritti:';

  @override
  String get legalPrivacyS5P2 =>
      '• Accedere ai dati e richiederne una copia (Io → Esporta)';

  @override
  String get legalPrivacyS5P3 => '• Rettificare i dati';

  @override
  String get legalPrivacyS5P4 =>
      '• Richiedere l\'eliminazione dell\'account e dei dati (Impostazioni → Account → Elimina definitivamente il mio account oppure le istruzioni di eliminazione sul web). Un risultato locale non dimostra l\'eliminazione remota: attendi una conferma separata. Ricevute di eliminazione, registri di errori del servizio, registri di sicurezza o audit e cronologia di fatturazione dello store possono essere conservati quando necessario per esigenze operative o legali.';

  @override
  String get legalPrivacyS5P5 => '• Opporsi al trattamento';

  @override
  String get legalPrivacyS5P6 =>
      '• Trasferire i dati a un altro servizio (esportazione JSON)';

  @override
  String get legalPrivacyS6Heading => '6. Privacy dei minori';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS è riservato agli adulti. Devi avere almeno 18 anni per usarlo.';

  @override
  String get legalPrivacyS7Heading => '7. Modifiche';

  @override
  String get legalPrivacyS7P1 =>
      'Quando questa informativa cambia, invieremo una notifica nell\'app. Per modifiche significative richiederemo nuovamente il consenso.';

  @override
  String get legalTermsTitle => 'Condizioni di servizio';

  @override
  String get legalTermsUpdatedDate => '20 ottobre 2026';

  @override
  String get legalTermsContact =>
      'Per domande legali e reclami: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Descrizione del servizio';

  @override
  String get legalTermsS1P1 =>
      'LifeOS è un sistema operativo personale per la vita che aiuta a monitorare dati di salute, finanze, formazione, vita e veicoli in un\'unica app. Ha solo scopo informativo: NON fornisce consigli medici, finanziari o legali.';

  @override
  String get legalTermsS2Heading => '2. Responsabilità dell\'account';

  @override
  String get legalTermsS2P1 =>
      'La sicurezza del tuo account è una tua responsabilità. Mantieni riservata la password. Avvisaci il prima possibile in caso di utilizzo non autorizzato dell\'account.';

  @override
  String get legalTermsS3Heading => '3. Abbonamenti e costi';

  @override
  String get legalTermsS3P1 =>
      'Le funzioni di base di LifeOS sono gratuite. I nomi dei piani disponibili, i periodi di fatturazione, i prezzi e la disponibilità alla vendita sono esattamente quelli mostrati nell\'interfaccia di acquisto firmata di App Store o Google Play al momento dell\'acquisto. Gli acquisti precedenti possono essere riconosciuti anche per il ripristino o la migrazione; questo documento non costituisce un\'offerta di un piano specifico.';

  @override
  String get legalTermsS3P2 =>
      'Gli abbonamenti si rinnovano automaticamente al prezzo, per il periodo di fatturazione e secondo le condizioni di rinnovo mostrati dallo store. Gestisci o annulla il rinnovo prima della prossima data di addebito, secondo le condizioni dello store. Disinstallare LifeOS o eliminare l\'account LifeOS non annulla automaticamente un abbonamento dello store.';

  @override
  String get legalTermsS3P3 =>
      'Usa lo store in cui hai effettuato l\'acquisto per gestire l\'abbonamento o richiedere un rimborso. Apple: https://support.apple.com/118428 e https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 e https://support.google.com/googleplay/answer/2479637. L\'idoneità al rimborso e le regole di annullamento variano in base al paese o alla regione. Restano impregiudicati i tuoi diritti inderogabili previsti dalla legge.';

  @override
  String get legalTermsS4Heading => '4. Utilizzi vietati';

  @override
  String get legalTermsS4P1 => 'È vietato utilizzare LifeOS per:';

  @override
  String get legalTermsS4P2 => '• Attività illegali';

  @override
  String get legalTermsS4P3 =>
      '• Accesso non autorizzato ai dati di altri utenti';

  @override
  String get legalTermsS4P4 => '• Ingegneria inversa del servizio';

  @override
  String get legalTermsS4P5 =>
      '• Spam, creazione di account falsi, estrazione automatizzata di dati';

  @override
  String get legalTermsS5Heading =>
      '5. Esclusione di consulenza medica / finanziaria';

  @override
  String get legalTermsS5P1 =>
      'I suggerimenti sanitari e le analisi IA di LifeOS hanno solo scopo informativo. Consulta il medico per condizioni mediche e un consulente finanziario per decisioni finanziarie.';

  @override
  String get legalTermsS6Heading => '6. Limitazione di responsabilità';

  @override
  String get legalTermsS6P1 =>
      'LifeOS viene fornito «così com\'è». Non è garantito un funzionamento ininterrotto o privo di errori. Non assumiamo responsabilità per perdita di dati o danni diretti o indiretti; si consigliano backup regolari.';

  @override
  String get legalTermsS7Heading => '7. Cessazione';

  @override
  String get legalTermsS7P1 =>
      'In caso di violazione di queste condizioni, ci riserviamo il diritto di sospendere o chiudere l\'account. Puoi anche eliminare il tuo account in qualsiasi momento (Impostazioni → Account → Elimina definitivamente il mio account).';

  @override
  String get legalTermsS8Heading => '8. Legge applicabile';

  @override
  String get legalTermsS8P1 =>
      'Queste condizioni sono disciplinate dalle leggi della Repubblica di Türkiye. Le controversie sono soggette alla giurisdizione dei tribunali di Istanbul.';

  @override
  String get routerMissingDateParam => 'Parametro data mancante';

  @override
  String get routerMissingTrackerId => 'ID misurazione mancante';

  @override
  String get routerMissingTaskId => 'ID attività mancante';

  @override
  String get routerNotFoundTitle => 'Pagina non trovata';

  @override
  String routerNotFoundMessage(String location) {
    return 'Non abbiamo trovato ciò che cercavi.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Vai alla Home';

  @override
  String get homeDomainAssets => 'Beni';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beni',
      one: '1 bene',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in scadenza',
      one: '1 in scadenza',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Beni';

  @override
  String get assetsEmpty =>
      'Ancora nessun bene. Aggiungi il primo: un veicolo, un elettrodomestico o qualsiasi altra cosa che vuoi monitorare.';

  @override
  String get assetsEmptyCta => 'Aggiungi bene';

  @override
  String get assetsKindVehicle => 'Veicolo';

  @override
  String get assetsKindAppliance => 'Elettrodomestico';

  @override
  String get assetsKindElectronics => 'Elettronica';

  @override
  String get assetsKindOther => 'Altro';

  @override
  String get assetsFuelGasoline => 'Benzina';

  @override
  String get assetsFuelDiesel => 'Diesel';

  @override
  String get assetsFuelHybrid => 'Ibrido';

  @override
  String get assetsFuelEv => 'Elettrico (EV)';

  @override
  String get assetsFuelLpg => 'GPL';

  @override
  String get assetsFuelOther => 'Altro';

  @override
  String get assetsFieldName => 'Nome';

  @override
  String get assetsFieldPurchaseDate => 'Data di acquisto (facoltativa)';

  @override
  String get assetsFieldPurchaseCost => 'Costo di acquisto (facoltativo)';

  @override
  String get assetsFieldWarrantyUntil => 'Garanzia fino al (facoltativo)';

  @override
  String get assetsFieldInsuranceRenewal =>
      'Rinnovo assicurazione (facoltativo)';

  @override
  String get assetsFieldSerialNo => 'Numero di serie (facoltativo)';

  @override
  String get assetsFieldMake => 'Marca';

  @override
  String get assetsFieldModel => 'Modello';

  @override
  String get assetsFieldModelYear => 'Anno del modello';

  @override
  String get assetsFieldMileage => 'Chilometraggio (km)';

  @override
  String get assetsSectionVehicleDetails => 'Dettagli del veicolo';

  @override
  String get assetsSave => 'Salva';

  @override
  String get assetsFormAddTitle => 'Aggiungi bene';

  @override
  String get assetsFormEditTitle => 'Modifica bene';

  @override
  String get assetsValidationNameRequired => 'Il nome è obbligatorio';

  @override
  String get assetsEditButton => 'Modifica';

  @override
  String get assetsSectionReminders => 'PROMEMORIA';

  @override
  String get assetsSectionRecords => 'REGISTRAZIONI';

  @override
  String get assetsReminderKindOilChange => 'Cambio olio';

  @override
  String get assetsReminderKindInspection => 'Revisione';

  @override
  String get assetsReminderKindTireSeasonal => 'Pneumatici stagionali';

  @override
  String get assetsReminderKindBattery12v => 'Batteria 12V';

  @override
  String get assetsReminderKindBrakeFluid => 'Liquido freni';

  @override
  String get assetsReminderKindService => 'Manutenzione';

  @override
  String get assetsReminderKindCustom => 'Promemoria';

  @override
  String get assetsReminderWarranty => 'Garanzia in scadenza';

  @override
  String get assetsReminderInsurance => 'Rinnovo assicurazione';

  @override
  String get assetsDueBadge => 'in scadenza ora';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'tra $days giorni',
      one: 'tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '$km km rimanenti',
      one: '1 km rimanente',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Imposta programma di manutenzione';

  @override
  String get assetsApplyTemplatesSub =>
      'Aggiunge promemoria standard (cambio olio, pneumatici, revisione…) in base all\'alimentazione del veicolo.';

  @override
  String get assetsApplyTemplatesDone =>
      'Promemoria di manutenzione programmati: appariranno qui all\'avvicinarsi delle scadenze.';

  @override
  String get assetsRemindersEmpty => 'Ancora nessun promemoria.';

  @override
  String get assetsRecordsEmpty => 'Ancora nessuna registrazione.';

  @override
  String get assetsRecordAdd => 'Aggiungi registrazione';

  @override
  String get assetsRecordTypeService => 'Manutenzione';

  @override
  String get assetsRecordTypeFuel => 'Carburante';

  @override
  String get assetsRecordTypeCharge => 'Ricarica';

  @override
  String get assetsRecordTypeInsurance => 'Assicurazione';

  @override
  String get assetsRecordTypeTax => 'Imposta';

  @override
  String get assetsRecordTypeRepair => 'Riparazione';

  @override
  String get assetsRecordTypeInspection => 'Revisione';

  @override
  String get assetsRecordTypeOther => 'Altro';

  @override
  String get assetsRecordFieldAmount => 'Importo (facoltativo)';

  @override
  String get assetsRecordFieldDate => 'Data';

  @override
  String get assetsRecordFieldOdometer => 'Contachilometri (km, facoltativo)';

  @override
  String get assetsRecordFieldEnergy => 'Energia (kWh, facoltativa)';

  @override
  String get assetsRecordFieldNote => 'Nota (facoltativa)';

  @override
  String get assetsDeleteConfirmTitle => 'Eliminare il bene?';

  @override
  String get assetsDeleteConfirmBody =>
      'Verranno eliminate anche le relative registrazioni e i promemoria. L\'operazione non può essere annullata.';

  @override
  String get assetsDeleteConfirmConfirm => 'Elimina';

  @override
  String get assetsDeleteConfirmCancel => 'Annulla';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Eliminare la registrazione?';

  @override
  String get assetsRecordDeleteConfirmBody =>
      'L\'operazione non può essere annullata.';

  @override
  String get assetsMileageUpdate => 'Aggiorna chilometraggio';

  @override
  String get assetsMileageUpdateField => 'Chilometraggio attuale (km)';

  @override
  String get assetsRecordFinanceToggle =>
      'Registra anche come spesa in Finanze';

  @override
  String get assetsRecordFinanceSnack =>
      'Registrazione aggiunta · Registrata in Finanze';

  @override
  String get assetsRecordBridgedTag => 'In Finanze';

  @override
  String get assetsDueNotifTitle => 'Uno dei tuoi beni ha una scadenza vicina';

  @override
  String get assetsDueNotifBody =>
      'Controlla i promemoria: nulla viene registrato senza di te.';

  @override
  String get importTitle => 'Importa dati';

  @override
  String get importIntro =>
      'I tuoi dati appartengono a te. Scegli un file esportato da un\'altra app: potrai vedere e approvare ogni riga prima che venga inserita in LifeOS.';

  @override
  String get importSupportedFormats =>
      'Formati supportati: Fuelio · Drivvo · Daylio · Loop Habit Tracker · CSV generico';

  @override
  String get importPickFile => 'Scegli file';

  @override
  String get importDrivvoUnsupported =>
      'Non siamo riusciti a verificare la variante di questo file Drivvo: condividilo con noi e ne aggiungeremo il supporto.';

  @override
  String get importGenericPreviewTitle => 'Prime 5 righe';

  @override
  String get importHasHeader => 'La prima riga è un\'intestazione';

  @override
  String get importColumnDate => 'Data *';

  @override
  String get importColumnAmount => 'Importo *';

  @override
  String get importColumnType => 'Tipo';

  @override
  String get importColumnCategory => 'Categoria';

  @override
  String get importColumnNote => 'Nota';

  @override
  String get importColumnNone => 'Nessuna';

  @override
  String importColumnGeneric(int index) {
    return 'Colonna $index';
  }

  @override
  String get importPreviewButton => 'Anteprima';

  @override
  String importPreviewCounts(int read, int errors) {
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read righe lette',
      one: '$read riga letta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors errori',
      one: '$errors errore',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Riga $line: $reason';
  }

  @override
  String get importReasonBadDate => 'Impossibile leggere la data';

  @override
  String get importReasonBadNumber => 'Impossibile leggere il numero';

  @override
  String get importReasonMissingField => 'Manca un campo obbligatorio';

  @override
  String get importReasonUnknownMood =>
      'Etichetta dell\'umore non riconosciuta';

  @override
  String get importReasonEmptyRow => 'Riga vuota';

  @override
  String get importReasonTooFewColumns => 'Colonne insufficienti';

  @override
  String get importWarnMultiVehicle =>
      'Questo file contiene più veicoli: sono state lette solo le registrazioni del primo.';

  @override
  String importFormatDetected(String format) {
    return 'Formato: $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => 'CSV generico';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Veicolo di destinazione';

  @override
  String get importTargetVehicleMissing =>
      'Aggiungi prima un veicolo in Beni: le righe di carburante e costi richiedono una destinazione.';

  @override
  String get importTargetVehicleMissingCta => 'Vai a Beni';

  @override
  String get importTargetHabitsTitle => 'Associazione delle abitudini';

  @override
  String get importSkipHabit => 'Salta';

  @override
  String get importIncludeDuplicates => 'Aggiungi anche i duplicati';

  @override
  String get importIncludeDuplicatesWarn =>
      'Verranno scritte anche le righe duplicate: i totali giornalieri potrebbero risultare gonfiati.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply da scrivere · $duplicate duplicati · $noTarget senza destinazione';
  }

  @override
  String get importDecisionApply => 'Applica';

  @override
  String get importDecisionDuplicate => 'Duplicato';

  @override
  String get importDecisionNoTarget => 'Nessuna destinazione';

  @override
  String get importApplyCta => 'Importa';

  @override
  String get importResultTitle => 'Importazione completata';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: '$written scritte',
      one: '$written scritta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      duplicates,
      locale: localeName,
      other: '$duplicates duplicati ignorati',
      one: '$duplicates duplicato ignorato',
    );
    String _temp2 = intl.Intl.pluralLogic(
      noTarget,
      locale: localeName,
      other: '$noTarget righe senza destinazione ignorate',
      one: '$noTarget riga senza destinazione ignorata',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts scritte';
  }

  @override
  String get importKindFinanceExpense => 'spese';

  @override
  String get importKindFinanceIncome => 'registrazioni di entrate';

  @override
  String get importKindMood => 'registrazioni dell\'umore';

  @override
  String get importKindFuelRecord => 'registrazioni di carburante';

  @override
  String get importKindCostRecord => 'registrazioni di spese';

  @override
  String get importKindHabitCheck => 'spunte delle abitudini';

  @override
  String get importDoneCta => 'Fatto';

  @override
  String get importRestartCta => 'Importa un altro file';

  @override
  String get settingsRowImportTitle => 'Importa dati';

  @override
  String get settingsRowImportSub =>
      'Importa dati da Fuelio, Daylio, Loop o da un file CSV';

  @override
  String get yourDataNoLockIn =>
      'I tuoi dati appartengono a te: esportali quando vuoi o importali da un\'altra app.';

  @override
  String get exportNoLockInIntro =>
      'Nessun vincolo: tutto ciò che esporti qui resta tuo.';

  @override
  String get importMoodMapTitle => 'Associa le etichette dell\'umore';

  @override
  String get importMoodMapSub =>
      'Questo file usa etichette dell\'umore personalizzate che non riconosciamo automaticamente. Associale a un livello oppure saltale.';

  @override
  String get importMoodMapSkip => 'Salta';

  @override
  String get importMoodLevel1 => '1 Pessimo';

  @override
  String get importMoodLevel2 => '2 Male';

  @override
  String get importMoodLevel3 => '3 Così così';

  @override
  String get importMoodLevel4 => '4 Bene';

  @override
  String get importMoodLevel5 => '5 Ottimo';

  @override
  String get importMoodMapContinue => 'Continua';

  @override
  String get importDecimalSep => 'Separatore decimale';

  @override
  String get importDecimalSepAuto => 'Automatico';

  @override
  String get importDecimalSepDot => 'Punto (1234.56)';

  @override
  String get importDecimalSepComma => 'Virgola (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Numero ambiguo: scegli un separatore decimale';

  @override
  String get importWarnMultiMood =>
      'Alcuni giorni contenevano più registrazioni dell\'umore: è stata conservata solo l\'ultima nel file.';

  @override
  String get coursesTitle => 'Corsi';

  @override
  String get coursesEmpty =>
      'Ancora nessun corso. Aggiungi il primo: scuola, un corso online o un libro che stai studiando.';

  @override
  String get coursesEmptyCta => 'Aggiungi corso';

  @override
  String get booksAddCta => 'Aggiungi libro';

  @override
  String get booksEditTitle => 'Modifica libro';

  @override
  String get courseFormAddTitle => 'Aggiungi corso';

  @override
  String get courseFormEditTitle => 'Modifica corso';

  @override
  String get courseFormFieldName => 'Nome';

  @override
  String get courseFormFieldPlatform => 'Piattaforma (facoltativa)';

  @override
  String get courseFormFieldStartDate => 'Data di inizio';

  @override
  String get courseFormFieldEndDate => 'Data di fine (facoltativa)';

  @override
  String get courseFormFieldProgress => 'Avanzamento (%)';

  @override
  String get courseFormFieldCertificateUrl =>
      'URL del certificato (facoltativo)';

  @override
  String get courseFormSave => 'Salva';

  @override
  String get courseFormValidationNameRequired => 'Il nome è obbligatorio';

  @override
  String get courseFormValidationCertificateUrl =>
      'Inserisci un link valido (che inizi con http:// o https://)';

  @override
  String get courseFormValidationEndDate =>
      'La data di fine non può precedere la data di inizio';

  @override
  String get courseTypeSchool => 'Scuola';

  @override
  String get courseTypeOnline => 'Online';

  @override
  String get courseTypeSelfStudy => 'Studio autonomo';

  @override
  String get courseTypeBook => 'Libro';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'Apri certificato';

  @override
  String get coursesDeleteConfirmTitle => 'Eliminare il corso?';

  @override
  String get coursesDeleteAlso =>
      'Verranno eliminati anche le registrazioni di studio e l\'obiettivo settimanale.';

  @override
  String get coursesDeleteConfirmBody =>
      'L\'operazione non può essere annullata.';

  @override
  String get coursesDeleteConfirmConfirm => 'Elimina';

  @override
  String get coursesDeleteConfirmCancel => 'Annulla';

  @override
  String get daySummaryPrefix => 'Oggi:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lezioni',
      one: '1 lezione',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routine',
      one: '1 routine',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allenamenti',
      one: '1 allenamento',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle =>
      'Non è stato possibile confermare l\'abbonamento';

  @override
  String get entitlementRepairBody =>
      'Non è stato possibile verificare questo abbonamento per il tuo account. Accedi all\'account LifeOS usato per l\'acquisto e riprova. Se il problema persiste, contatta l\'assistenza.';

  @override
  String get entitlementRepairAction => 'Riprova la verifica';

  @override
  String get entitlementRepairBusy => 'Verifica…';

  @override
  String get providerKeysTitle => 'Chiavi dei fornitori';

  @override
  String get providerKeysSubtitle =>
      'Gestisci l\'accesso ai fornitori nell\'archivio sicuro del dispositivo';

  @override
  String get providerStateNotConfigured => 'Non configurata';

  @override
  String get providerStateStoredUnverified => 'Salvata, non verificata';

  @override
  String get providerStateActiveVerified => 'Attiva e verificata';

  @override
  String get providerStateAccessDisabled => 'Accesso disattivato';

  @override
  String get providerStateStorageUnavailable => 'Archivio non disponibile';

  @override
  String get providerKeyFieldLabel => 'Chiave del fornitore';

  @override
  String get providerSaveUnverified => 'Salva senza verifica';

  @override
  String get providerVerify => 'Verifica';

  @override
  String get providerRemoveKey => 'Rimuovi chiave';

  @override
  String get providerKeyRemoved => 'Chiave rimossa';

  @override
  String get providerKeyRemovalIncomplete =>
      'Accesso al fornitore disattivato; rimozione dall\'archivio sicuro incompleta';

  @override
  String get v6AppearanceTitle => 'Aspetto';

  @override
  String get v6ReduceGlass => 'Riduci trasparenza';

  @override
  String get v6ReduceGlassHelp =>
      'Usa superfici opache per facilitare la lettura.';

  @override
  String get v6ReduceMotion => 'Riduci movimento';

  @override
  String get v6AppearanceSaveFailed =>
      'Impossibile salvare la preferenza. Riprova.';

  @override
  String get v6DailyFlow => 'Flusso giornaliero';

  @override
  String get v6Mood => 'Umore';

  @override
  String v6OpenArea(String area) {
    return 'Strumenti per $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'Aggiungi una registrazione in $area';
  }

  @override
  String get v6RecordsUnavailable => 'Impossibile caricare le registrazioni';

  @override
  String get v6TodayRecords => 'Registrazioni di oggi';

  @override
  String get v6Pending => 'Promemoria in scadenza';

  @override
  String get v6JournalFocus => 'Aggiungi una nota';

  @override
  String get v6Tasks => 'Attività';

  @override
  String get v6Inventory => 'Inventario';

  @override
  String get v6Study => 'Studio';

  @override
  String get v6NoRecords => 'Ancora nessuna registrazione';

  @override
  String get nightBootPreparing => 'Preparazione del tuo spazio di lavoro…';

  @override
  String get nightBootMigrating => 'Aggiornamento dei dati locali…';

  @override
  String get nightBootMigrationHint => 'Potrebbero servire alcuni secondi.';

  @override
  String get nightBootSecurity => 'Preparazione dell\'archivio sicuro…';

  @override
  String get nightBootKeepOpen => 'Tieni LifeOS aperto.';

  @override
  String get todayCaptureUncertain =>
      'Alcune registrazioni potrebbero essere state salvate. Controlla i dati prima di inserire una versione corretta. Questa bozza non verrà inviata di nuovo.';

  @override
  String get todayCaptureBeforeWriteError =>
      'Impossibile aprire la conferma. Non è stato salvato nulla; la bozza è pronta per un nuovo tentativo.';

  @override
  String get brainZReportPreviewTitle => 'Controlla prima di salvare';

  @override
  String get brainZReportPreviewBody =>
      'Non è stato salvato nulla. Controlla i valori e seleziona le nuove misurazioni da salvare. Le misurazioni esistenti e le registrazioni di Oggi restano invariate.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Una misurazione è già registrata per questo giorno. Viene conservata e non sarà aggiunta di nuovo.';

  @override
  String get brainZReportRejected =>
      'Alcune misurazioni hanno unità non supportate o dati in conflitto e sono state escluse. Controllale nella registrazione originale.';

  @override
  String get brainZReportConfirmSelected => 'Salva misurazioni selezionate';

  @override
  String get brainZReportDiscardPreview => 'Scarta anteprima';

  @override
  String get brainZReportUndoSaved => 'Annulla questo salvataggio';

  @override
  String get brainZReportUndoScope =>
      'Puoi annullare questo salvataggio finché la schermata resta aperta, purché le registrazioni non siano cambiate.';

  @override
  String get brainZReportReviewFailed =>
      'Impossibile completare il salvataggio o l\'annullamento. I dati esistenti sono stati conservati. Controlla di nuovo; se le registrazioni sono cambiate, verificale nella voce originale.';

  @override
  String get brainZReportSaveUndone =>
      'Questo salvataggio è stato annullato. Le registrazioni precedenti restano invariate.';

  @override
  String get aiGatewayTitle => 'IA ONLINE';

  @override
  String get aiGatewayDescription =>
      'L\'IA online richiede un\'approvazione separata per ogni testo. Al fornitore di IA viene inviato solo il testo che approvi; se non usi l\'IA, non viene condiviso nulla. Il server gestisce limiti giornalieri e disponibilità. La registrazione manuale funziona senza IA.';

  @override
  String get aiGatewayStatusAvailable => 'L\'IA online è disponibile.';

  @override
  String get aiGatewayStatusUnavailable =>
      'Al momento l\'IA online non è disponibile.';

  @override
  String get aiGatewayUnavailable =>
      'L\'IA non è disponibile oppure la sessione richiede attenzione. Il testo è stato conservato. Puoi usare l\'inserimento manuale.';

  @override
  String get aiGatewayPaused =>
      'L\'IA è in pausa da parte nostra per un po\'. Il tuo testo è stato conservato e non è stato conteggiato nulla. Puoi usare l\'inserimento manuale.';

  @override
  String get aiGatewayLimit =>
      'È stato raggiunto il limite di utilizzo dell\'IA. Il testo è stato conservato. L\'inserimento manuale resta disponibile.';

  @override
  String get aiShareTitle => 'Condividere questo testo con l\'IA?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'Questo testo verrà inviato tramite il server di LifeOS a $provider, modello $model, per trasformarlo in voci che puoi controllare o per rispondere alla tua domanda. Il testo può contenere dati sanitari o altre informazioni personali sensibili che hai scritto e verrà trasferito ed elaborato negli Stati Uniti. Non vengono aggiunte altre registrazioni, audio o foto. LifeOS non conserva il testo né la risposta dell\'IA sul proprio server; Anthropic li conserva secondo i propri termini commerciali. Secondo i termini commerciali di Anthropic, non vengono usati per addestrare modelli. Una volta inviato, il testo non può essere richiamato. Limite giornaliero: $limit richieste IA. Controlla il testo qui sotto.';
  }

  @override
  String get aiShareSend => 'Acconsento, invia';

  @override
  String get aiShareConsentLabel =>
      'Acconsento esplicitamente al trattamento di questo testo, compresi eventuali dati sanitari, da parte di Anthropic negli Stati Uniti per questa richiesta.';

  @override
  String get aiSharePrivacyLink => 'Informativa sulla privacy';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (USA)';

  @override
  String get aiAnswerQuestionOnly =>
      'Basato solo sulla tua domanda. La cronologia salvata non è stata condivisa.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Gli importi in questa risposta non provengono dai tuoi dati registrati e potrebbero essere errati. Usa «Chiedi alle mie registrazioni» per i tuoi dati.';

  @override
  String get aiGatewayReviewRequired =>
      'L\'esito della precedente richiesta IA è sconosciuto. Il testo è conservato. Potrai inviare una nuova richiesta IA tra circa dieci minuti. Puoi ancora aggiungere registrazioni manualmente.';

  @override
  String get aiGatewayNotRetryable =>
      'L\'esito precedente per questo testo è sconosciuto, quindi non può ancora essere inviato di nuovo. Il testo è conservato. Riprova tra circa dieci minuti oppure aggiungi la registrazione manualmente.';

  @override
  String get aiGatewayModelRefused =>
      'L\'IA non ha risposto a questa richiesta. Il testo è stato conservato.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'La risposta dell\'IA non è utilizzabile. Il testo è stato conservato; puoi riprovare più tardi.';

  @override
  String get supportSummaryTitle => 'Riepilogo per l\'assistenza';

  @override
  String get supportSummaryDescription =>
      'Controlla il riepilogo prima di copiarlo. Include versione dell\'app e della build, sistema operativo, ora UTC di generazione, versione dello schema dei dati e codici salvati dello stato di sincronizzazione. I valori mancanti restano sconosciuti. Registri e contenuti personali sono esclusi. Nulla viene inviato automaticamente.';

  @override
  String get supportSummaryGenerate => 'Crea riepilogo';

  @override
  String get supportSummaryRefresh => 'Aggiorna riepilogo';

  @override
  String get supportSummaryCopy => 'Copia riepilogo';

  @override
  String get supportSummaryCopied => 'Riepilogo copiato';

  @override
  String get supportSummaryCopyFailed =>
      'Impossibile copiare il riepilogo. Riprova.';

  @override
  String get supportSummaryGenerateFailed =>
      'Impossibile creare il riepilogo. Riprova.';

  @override
  String get legalPrivacyS4P2 =>
      'Il diario vocale e Z-Report possono usare il riconoscimento vocale del sistema. A seconda del dispositivo, del sistema operativo e delle impostazioni, il fornitore del servizio vocale può elaborare l\'audio tramite rete. La disponibilità e l\'elaborazione interamente sul dispositivo non sono garantite. Puoi scegliere di scrivere invece di parlare.';

  @override
  String get healthPss10CollectionPaused =>
      'I nuovi questionari PSS-10 sono temporaneamente indisponibili mentre si esaminano le autorizzazioni d\'uso e le versioni linguistiche. Le registrazioni esistenti restano invariate. Le altre funzioni per monitorare lo stress restano disponibili.';

  @override
  String get financeManualPendingNotice =>
      'Una registrazione precedente potrebbe essere incompleta. Riprendila oppure scegli «Finanze · Nuova transazione» per iniziare una registrazione separata.';

  @override
  String get financeManualResumeButton => 'Riprendi registrazione';

  @override
  String get settingsReauthTitle => 'Accedi di nuovo per la tua sicurezza';

  @override
  String get settingsReauthBody =>
      'Per eliminare l\'account, l\'ultimo accesso deve risalire agli ultimi 10 minuti. Accedi di nuovo con questo account. L\'account non è stato eliminato.';

  @override
  String get settingsReauthButton => 'Accedi di nuovo';

  @override
  String get settingsReauthButtonSemantics =>
      'Accedi di nuovo per continuare l\'eliminazione dell\'account';

  @override
  String get settingsReauthCancelled =>
      'L\'accesso non è stato completato. L\'account non è stato eliminato.';

  @override
  String get settingsReauthOtherAccount =>
      'Hai effettuato l\'accesso con un altro account, quindi l\'eliminazione non è proseguita. Nessun account è stato eliminato.';

  @override
  String get settingsReauthStillRequired =>
      'Non è stato possibile confermare che l\'accesso sia recente. L\'account non è stato eliminato. Riprova.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'Al momento non è possibile verificare una cancellazione sicura limitata a questo account. L’account e i dati locali non sono stati eliminati.';

  @override
  String get todayStressComputationHeader =>
      'INDICE DI STRESS — COME VIENE CALCOLATO\n\nPunteggio = Σ (peso × valore normalizzato) × 100';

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
    return '▸ $name$suffix\n   Valore grezzo: $raw\n   $formula\n   Normalizzato: $normalized\n   Peso: $weight\n   Contributo: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Totale = $total\nPunteggio = $score/100 ($level)\n\nRiferimenti\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Salute: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value g di proteine';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value ml d\'acqua';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value h di sonno';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value min di cardio';
  }

  @override
  String get aiSummaryWorkoutDone => 'allenamento ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Investimento';

  @override
  String get aiSummaryTxWithdraw => 'Prelievo';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Studio: $minutes min';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Allineamento: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ Non compreso: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'media: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Età';

  @override
  String get healthCardioFactorSystolic => 'Pressione arteriosa sistolica';

  @override
  String get healthCardioFactorTotalCholesterol => 'Colesterolo totale';

  @override
  String get healthCardioFactorMaleSex => 'Sesso maschile';

  @override
  String get healthCardioFactorSmoking => 'Fumo attuale';

  @override
  String get receiptScanAction => 'Scansiona scontrino';

  @override
  String get receiptScanRationaleTitle => 'Scansiona uno scontrino';

  @override
  String get receiptScanRationaleBody =>
      'La fotocamera si apre solo per questa scansione. Lo scontrino viene letto sul tuo dispositivo; l’immagine non viene salvata né inviata da nessuna parte. Importo, data ed esercente trovati ti vengono mostrati per la conferma.';

  @override
  String get receiptScanContinue => 'Continua';

  @override
  String get receiptScanCancel => 'Annulla';

  @override
  String get receiptScanUnavailable =>
      'La scansione degli scontrini non è disponibile al momento. Puoi scrivere l’importo.';

  @override
  String get receiptScanNoTotal =>
      'Nessun totale trovato su questo scontrino. Riprova inquadrando tutto lo scontrino, oppure scrivi l’importo.';

  @override
  String get receiptScanFallbackLabel => 'Scontrino';

  @override
  String receiptScanSheetDated(String date) {
    return 'Data dello scontrino: $date. L’immagine è stata letta sul tuo dispositivo e non è stata conservata.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'Nessuna data chiara sullo scontrino: la voce verrà salvata il $date. L’immagine è stata letta sul tuo dispositivo e non è stata conservata.';
  }

  @override
  String get mcpSettingsTitle => 'Collega il tuo client IA';

  @override
  String get mcpSettingsSub => 'Accesso in sola lettura per la tua app di IA';

  @override
  String get mcpIntro =>
      'Dai alla tua app di IA (Claude, ChatGPT e altre) accesso in sola lettura a un riepilogo delle categorie che scegli.';

  @override
  String get mcpConsent =>
      'Con questa connessione, un riepilogo delle categorie scelte è salvato cifrato sul server. Quando il tuo client IA lo chiede, il server lo apre solo in quel momento e non lo conserva. Chiunque abbia il token può leggere il riepilogo; non condividerlo.';

  @override
  String get mcpLabelField => 'Nome della connessione';

  @override
  String get mcpCategoriesLabel => 'Categorie';

  @override
  String get mcpCategoryOffHint => 'Disattivata nella memoria del mentore';

  @override
  String get mcpDurationLabel => 'Durata';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return '$_temp0';
  }

  @override
  String get mcpCreate => 'Crea connessione';

  @override
  String get mcpNoCategory => 'Scegli almeno una categoria.';

  @override
  String get mcpTokenOnceTitle => 'Copia ora il tuo token';

  @override
  String get mcpTokenOnceBody =>
      'Questo token non verrà mostrato di nuovo. Chiunque lo abbia può leggere il riepilogo; non condividerlo.';

  @override
  String get mcpCopy => 'Copia';

  @override
  String get mcpCopied => 'Copiato';

  @override
  String get mcpDone => 'Fatto';

  @override
  String get mcpConnections => 'Le tue connessioni';

  @override
  String mcpExpires(String date) {
    return 'Scade il $date';
  }

  @override
  String get mcpRevoked => 'Revocata';

  @override
  String get mcpRevokeWaiting =>
      'Interrotto su questo telefono. Il server verrà avvisato appena sarà raggiungibile.';

  @override
  String get mcpRevoke => 'Revoca';

  @override
  String get mcpAccessLog => 'Registro accessi';

  @override
  String get mcpAccessLogEmpty => 'Nessun accesso ancora.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '$count elemento',
    );
    return '$tool · $category · $_temp0';
  }

  @override
  String get mcpUnavailable => 'Il server di connessione non è ancora pronto.';

  @override
  String get mcpApproveTitle => 'Richiesta di accesso';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client chiede di leggere un riepilogo dei tuoi dati. La risposta va a $host.';
  }

  @override
  String get mcpPeriodLabel => 'Dati degli ultimi';

  @override
  String get mcpApproveSample => 'Esempio di ciò che riceve';

  @override
  String get mcpApproveSampleEmpty =>
      'Niente in queste aree per questo periodo.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'Cosa viene condiviso, giorno per giorno: $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'Anche gli schemi trovati tra loro in questo periodo.';

  @override
  String get mcpApproveSampleFailed =>
      'Non è stato possibile preparare il riepilogo, quindi ora non si può condividere nulla.';

  @override
  String mcpApproveEnds(String client) {
    return 'L\'accesso termina 15 minuti dopo che $client lo ha ritirato, e subito se lo revochi.';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client ha chiesto l\'area salute. I dati sulla salute non vengono condivisi con app esterne.';
  }

  @override
  String get mcpApproveHealthNote =>
      'I dati di Apple Health o Health Connect non vengono mai condivisi.';

  @override
  String get mcpApproveIrreversible =>
      'Ciò che l\'app ha già letto non può essere ripreso.';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client si trova in questo Paese: $country. Ciò che consenti esce dall\'app e va lì.';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return 'Ciò che $client riceve segue le condizioni di quel servizio, non quelle di LifeOS.';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return 'Secondo le sue condizioni, $client non addestra modelli di IA con questi dati.';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return 'Secondo le sue condizioni, $client può addestrare modelli di IA con questi dati.';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return 'Secondo le sue condizioni, scegli tu nelle impostazioni di $client se i modelli di IA possono essere addestrati con questi dati.';
  }

  @override
  String get mcpApproveTermsLink => 'Leggi le condizioni';

  @override
  String get mcpApproveAllow => 'Consenti';

  @override
  String get mcpApproveDeny => 'Rifiuta';

  @override
  String mcpApproveDone(String client) {
    return 'Accesso concesso. Puoi tornare a $client.';
  }

  @override
  String get mcpApproveRefused =>
      'Impossibile rispondere a questa richiesta: l\'app che l\'ha inviata non è nota o il link è incompleto.';

  @override
  String get mcpApproveConsent =>
      'Prima consenti l\'accesso alle app esterne nelle impostazioni della privacy.';

  @override
  String get mcpServerAddress => 'Indirizzo per la tua app di IA';

  @override
  String get mcpServerAddressHint =>
      'Aggiungi questo indirizzo nella tua app di IA. Ti chiederà qui l\'approvazione ogni volta.';

  @override
  String get aiReportEmailAction => 'Invia al supporto via e-mail';

  @override
  String get aiReportIncludeAnswer => 'Includi il testo della risposta';

  @override
  String get aiReportEmailSubject =>
      'Segnalazione di una risposta IA di LifeOS';

  @override
  String aiReportNoMail(String email) {
    return 'Nessuna app di posta trovata. Scrivi a $email.';
  }

  @override
  String get crisisTitle => 'Non sei solo';

  @override
  String get crisisBody =>
      'Grazie per averlo scritto. LifeOS non può aiutare in un\'emergenza e questo testo non è stato inviato all\'IA. Se sei in pericolo immediato, chiama il numero di emergenza locale. Qui sotto puoi trovare una linea di ascolto gratuita e riservata nel tuo paese.';

  @override
  String get crisisFindHelpline => 'Trova una linea di ascolto';

  @override
  String get crisisClose => 'Chiudi';

  @override
  String get settingsRowCoachingTitle => 'Coaching';

  @override
  String get settingsRowCoachingSub => 'Scegli il tono del coaching';

  @override
  String get settingsRowMemoryTitle => 'Memoria';

  @override
  String get settingsRowMemorySub =>
      'Ciò che LifeOS ricorda dai tuoi dati confermati';

  @override
  String get settingsMemoryHeroNoAi => 'Ciò che LifeOS ricorda.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'Nei tuoi dati non c\'è ancora un legame costante tra $a e $b.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Chat temporanea: il server di LifeOS non conserva né questo testo né una sua impronta. Per il tuo limite giornaliero di IA conserva solo, di questa richiesta, account, identificativo, sessione di accesso, ora, tipo, piano, listino prezzi, lunghezza in token, costo e se è terminata.';

  @override
  String dataGoesTo(String places) {
    return 'Dove va: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'questo telefono';

  @override
  String get dataPlaceLifeosServer => 'il server di LifeOS (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, il fornitore dell\'IA online';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'tramite il server di LifeOS all\'IA online, solo in un testo che approvi ogni volta';

  @override
  String get dataPlaceCrashService =>
      'Sentry, il servizio di segnalazione arresti anomali';

  @override
  String get dataPlaceExternalTool => 'lo strumento di IA esterno che colleghi';

  @override
  String get aiMadeTag => 'Creato dall\'IA';

  @override
  String get dataPlaceSpeechService =>
      'il servizio di riconoscimento vocale del telefono, che può elaborare la tua voce online';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'il fornitore dell\'IA online, indicato prima di ogni invio';

  @override
  String get mcpConsentNeeded =>
      'L\'accesso IA esterno è disattivato, quindi non è stato inviato nulla. Attivalo prima in Autorizzazioni.';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Anche gli ultimi $count messaggi di questa chat (le tue domande e le risposte dell’IA) vengono inviati come contesto. LifeOS non li conserva',
      one:
          'Anche l’ultimo messaggio di questa chat (la tua domanda o la risposta dell’IA) viene inviato come contesto. LifeOS non lo conserva',
    );
    return '$_temp0 sul suo server.';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Basato solo su questa chat. I tuoi dati salvati non sono stati condivisi.';

  @override
  String get brainChatNew => 'Nuova chat';

  @override
  String get brainChatDeviceOnly =>
      'Questa chat resta solo nella memoria di questo dispositivo. Non viene salvata né sincronizzata.';

  @override
  String get xferFeatureName => 'Cambio telefono';

  @override
  String get xferNewPhoneEntry => 'Ho un backup del mio vecchio telefono';

  @override
  String get xferSettingsSub =>
      'Trasferisci i tuoi dati su un nuovo telefono con un file crittografato';

  @override
  String get xferExportIntro =>
      'Verrà creato un file crittografato con i tuoi dati e un codice. Metti il file sul nuovo telefono e inserisci lì il codice. Nulla lascia questo telefono, a meno che tu non condivida il file.';

  @override
  String get xferExportCreate => 'Crea file di trasferimento';

  @override
  String get xferExportWorking => 'Preparazione del file in corso…';

  @override
  String get xferExportCodeTitle => 'Il tuo codice di trasferimento';

  @override
  String get xferExportCodeNote =>
      'Annota questo codice o conservalo in un luogo sicuro. Senza di esso il file non può essere aperto e l\'app non lo conserva. Non inviare il codice insieme al file.';

  @override
  String get xferExportShare => 'Condividi il file';

  @override
  String xferExportErrKeys(String contact) {
    return 'Non è stato possibile leggere la chiave di sicurezza di questo telefono, quindi non è stato impacchettato nulla. Non è stato modificato nulla. Riprova; se il problema persiste, contatta $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'Non è stato possibile aprire i tuoi dati per impacchettarli. Non è stato modificato nulla. Riprova; se il problema persiste, contatta $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'Al momento non è stato possibile creare una copia coerente dei tuoi dati. Non è stato modificato nulla. Chiudi le altre app e riprova.';

  @override
  String get xferExportErrVerify =>
      'Non è stato possibile verificare la copia, quindi non è stato creato alcun file. Non è stato modificato nulla. Riprova.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Questo telefono contiene un file di dati che questa versione non può impacchettare in modo sicuro, quindi il file di trasferimento non è stato creato: un file con dati mancanti sarebbe peggio di nessun file. I tuoi dati su questo telefono non sono stati toccati. Contatta $contact e ti aiuteremo a trasferirli.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'Non è stato possibile creare il file di trasferimento. Non è stato modificato nulla. Riprova; se il problema persiste, contatta $contact.';
  }

  @override
  String get xferContactSupport => 'Contatta l\'assistenza';

  @override
  String get xferRestoreIntro =>
      'Scegli il file di trasferimento creato sul tuo vecchio telefono e inserisci il relativo codice. Funziona solo su un telefono che non contiene ancora dati di LifeOS.';

  @override
  String get xferRestorePickFile => 'Scegli il file di trasferimento';

  @override
  String xferRestoreFileChosen(String name) {
    return 'File: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Codice di trasferimento';

  @override
  String get xferRestoreStart => 'Trasferisci i miei dati su questo telefono';

  @override
  String get xferRestoreWorking =>
      'Controllo del file e trasferimento dei tuoi dati in corso…';

  @override
  String get xferRestoreErrCodeFormat =>
      'Questo non sembra un codice di trasferimento. Controllalo e riprova.';

  @override
  String get xferRestoreErrWrong =>
      'Il codice è errato o il file è danneggiato. Su questo telefono non è stato modificato nulla. Controlla il codice e il file.';

  @override
  String get xferRestoreErrNotPackage =>
      'Questo non è un file di trasferimento di LifeOS. Non è stato modificato nulla.';

  @override
  String get xferRestoreErrNewer =>
      'Questo file è stato creato da una versione più recente di LifeOS. Aggiorna l\'app su questo telefono e riprova. Non è stato modificato nulla.';

  @override
  String get xferRestoreErrDamaged =>
      'Il file è incompleto o danneggiato. Copialo di nuovo dal vecchio telefono. Non è stato modificato nulla.';

  @override
  String get xferRestoreErrHasData =>
      'Questo telefono contiene già dati di LifeOS, quindi non è stato sostituito nulla. Il trasferimento dei dati funziona solo su un telefono senza dati.';

  @override
  String get xferRestoreErrStorage =>
      'Al momento non è stato possibile leggere l\'archivio sicuro del telefono. Non è stato modificato nulla. Riprova tra un momento.';

  @override
  String get xferRestoreErrPlacement =>
      'Il trasferimento dei tuoi dati è stato interrotto. I tuoi file sono al sicuro. Chiudi completamente LifeOS e riaprilo: il trasferimento proseguirà.';

  @override
  String get xferRestoreErrPending =>
      'Un trasferimento è già in corso. Chiudi completamente LifeOS e riaprilo per proseguirlo.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'Non è stato possibile trasferire i tuoi dati. Non è stato eliminato nulla. Riprova; se il problema persiste, contatta $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'I tuoi dati sono su questo telefono';

  @override
  String get xferRestoreDoneBody =>
      'Chiudi completamente LifeOS e riaprilo per continuare.';

  @override
  String get xferRestoreAsideNote =>
      'I file di questo telefono che non è stato possibile leggere sono stati messi da parte, non eliminati.';

  @override
  String get xferResumeFailedTitle => 'Il trasferimento è stato interrotto';

  @override
  String get xferResumeFailedBody =>
      'LifeOS non è riuscito a completare il trasferimento dei tuoi dati. Non è stato eliminato nulla. Puoi riprovare oppure rinunciare a questo trasferimento e aprire l\'app normalmente.';

  @override
  String get xferResumeAbandon => 'Rinuncia a questo trasferimento';

  @override
  String get xferLegacyTitle => 'Vecchi backup non crittografati';

  @override
  String xferLegacyBody(int count) {
    return 'Vecchi file di backup delle versioni precedenti: $count. Sono salvati su questo telefono senza crittografia e contengono voci come testo normale.';
  }

  @override
  String get todayPriorityTitle => 'Da non dimenticare';

  @override
  String get todayPriorityWhyNow => 'Perché adesso';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return '$kind: in ritardo di $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: oggi';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: domani';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return '$kind: tra $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'La garanzia scade oggi';

  @override
  String get todayPriorityWarrantyTomorrow => 'La garanzia scade domani';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return 'La garanzia scade tra $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'Cosa hai scritto';

  @override
  String get todayPrioritySheetType => 'Tipo';

  @override
  String get todayPrioritySheetDate => 'Data';

  @override
  String get todayPrioritySheetSource => 'Fonte';

  @override
  String get todayPrioritySheetConfirmed => 'Confermato il';

  @override
  String get todayPrioritySourceUserManual => 'Scritto da te';

  @override
  String get todayPrioritySourceImportCsv => 'Importazione CSV';

  @override
  String get todayPrioritySourceHealthkit => 'Dati di salute';

  @override
  String get todayPrioritySourceCalendar => 'Calendario';

  @override
  String get todayPrioritySourcePhotoOcr => 'Scansione foto';

  @override
  String get todayPrioritySourceParsedAi => 'Letto dal tuo testo';

  @override
  String xferLegacyHint(String feature) {
    return 'Vuoi conservare una copia? Prima crea un file crittografato con “$feature”.';
  }

  @override
  String get xferLegacyDelete => 'Elimina';

  @override
  String get xferLegacyKeep => 'Mantieni per ora';

  @override
  String get xferLegacyConfirmTitle => 'Eliminare i vecchi file di backup?';

  @override
  String get xferLegacyConfirmBody =>
      'Verranno eliminati da questo telefono e non potranno essere recuperati.';

  @override
  String get xferLegacyDeleted => 'Vecchi file di backup eliminati.';

  @override
  String get xferLegacyShared =>
      'Questi file possono contenere anche voci di altre persone che hanno usato l’app su questo telefono.';

  @override
  String get xferLegacyOnlyCopy =>
      'Uno di questi file potrebbe contenere voci che non sono nell’app. Se lo elimini, quelle voci andranno perse per sempre.';

  @override
  String get xferLegacyReview => 'Vedi';

  @override
  String get xferLegacyDeleteFailed =>
      'Non è stato possibile eliminare i vecchi file di backup. Riprova.';

  @override
  String get xferDeviceBackupNotice =>
      'Il backup del tuo telefono (iCloud o Google) non include i tuoi dati di LifeOS. Prima di cambiare telefono, crea qui un file di trasferimento. Le righe del diario della gratitudine non sono ancora in quel file.';

  @override
  String xferBackupNotice(String feature) {
    return 'Non vengono più creati nuovi backup in testo normale. Per eseguire il backup o trasferire i tuoi dati, usa “$feature” nelle Impostazioni.';
  }

  @override
  String get memoryAskEntry => 'Chiedi alle mie registrazioni';

  @override
  String get memoryAskHint => 'es. Quali bollette scadevano il mese scorso?';

  @override
  String get memoryAskSend => 'Chiedi';

  @override
  String get memoryNotUnderstood => 'Non ho capito. Puoi chiedere cose come:';

  @override
  String get memoryExampleBill => 'Quali bollette scadevano il mese scorso?';

  @override
  String get memoryExampleWarranty => 'Ho una garanzia in scadenza?';

  @override
  String get memoryExampleAppointment => 'Ho appuntamenti questa settimana?';

  @override
  String get memoryUnreadable =>
      'Al momento non sono riuscito a leggere le tue registrazioni, quindi non posso rispondere. Riprova più tardi.';

  @override
  String get memoryUnsupported =>
      'Non posso ancora rispondere con le tue registrazioni. Spese, entrate, totali e dati sulla salute non sono inclusi.';

  @override
  String get memoryTopicBill => 'bolletta';

  @override
  String get memoryTopicAppointment => 'appuntamento';

  @override
  String get memoryTopicWarranty => 'garanzia';

  @override
  String get memoryPeriodAll => 'Tutte le date';

  @override
  String get memoryPeriodToday => 'Oggi';

  @override
  String get memoryPeriodTomorrow => 'Domani';

  @override
  String get memoryPeriodThisWeek => 'Questa settimana';

  @override
  String get memoryPeriodLastWeek => 'Settimana scorsa';

  @override
  String get memoryPeriodThisMonth => 'Questo mese';

  @override
  String get memoryPeriodLastMonth => 'Mese scorso';

  @override
  String get memoryPeriodUpcoming => 'In arrivo (da oggi a 30 giorni dopo)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return 'Prossimi $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return 'Ultimi $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Periodo: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registrazioni: $topic',
      one: '1 registrazione: $topic',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Sì';

  @override
  String memoryNoneInRange(String topic) {
    return 'Non hai registrazioni confermate ($topic) in questo periodo.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Non hai ancora confermato registrazioni ($topic), quindi non lo so.';
  }

  @override
  String get memoryLimitsTitle => 'Limiti';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Vengono contate solo le registrazioni che hai confermato.';

  @override
  String get memoryLimitBillNoPayment =>
      'Le bollette non salvano lo stato di pagamento, quindi non so dire quali siano state pagate.';

  @override
  String get memoryLimitWarrantyEnd =>
      'La data salvata di una garanzia è considerata la sua data di scadenza.';

  @override
  String get memorySourcesTitle => 'Registrazioni di origine';

  @override
  String get memoryItemAmount => 'Importo';

  @override
  String get settingsStreakShowTitle => 'Mostra le serie';

  @override
  String get settingsStreakShowSub =>
      'Disattivato per impostazione predefinita. Un solo giorno saltato non interrompe una serie.';

  @override
  String get settingsStreakPauseTitle => 'Metti in pausa le serie';

  @override
  String get settingsStreakPauseSub =>
      'I giorni in pausa non interrompono la serie e non vengono contati. Disattiva per riprendere.';

  @override
  String get todayFocusTitle => 'Priorità di Oggi';

  @override
  String get todayFocusSub => 'Scegli cosa mostrare per primo';

  @override
  String get todayFocusIntro =>
      'Scegli cosa vuoi vedere per primo in Oggi. Se non scegli nulla, Oggi usa l\'ordine generale.';

  @override
  String get todayFocusAreaBills => 'Bollette';

  @override
  String get todayFocusAreaAppointments => 'Appuntamenti';

  @override
  String get todayFocusAreaWarranties => 'Garanzie';

  @override
  String get todayFocusGeneralHint =>
      'Nessuna scelta: Oggi usa l\'ordine generale.';

  @override
  String get todayFocusSave => 'Salva';

  @override
  String get todayFocusSaved => 'Priorità salvate';

  @override
  String get todayFocusOnbTitle =>
      'Cosa deve mettere in evidenza Oggi? (facoltativo)';

  @override
  String get nehirSensitiveShow => 'Mostra i dati sensibili';

  @override
  String get nehirSensitiveShowSub =>
      'Salute, denaro e informazioni personali in questo flusso del giorno. Disattivato finché non lo attivi.';

  @override
  String get nehirSensitiveJournalHidden =>
      'Le voci passate del diario restano nascoste finché i dati sensibili sono disattivati.';

  @override
  String get nehirAxisPast => 'Passato';

  @override
  String get nehirAxisNow => 'Adesso';

  @override
  String get nehirAxisFuture => 'In arrivo';

  @override
  String get nehirAxisDayEnd => 'Fine giornata';

  @override
  String get nehirAxisTimed => 'Con orario';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n elementi',
      one: '$n elemento',
    );
    return 'Domani · $_temp0';
  }

  @override
  String get nehirTomorrowNone => 'Domani · niente in programma';

  @override
  String get nehirEmptyPlan => 'Niente in programma oggi.';

  @override
  String get nehirSaySomething => 'Puoi dire:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 =>
      'C\'è qualche dispositivo con la garanzia in scadenza?';

  @override
  String get nehirMood => 'Umore';

  @override
  String get nehirJournalHint => 'Diario… cosa ti passa per la mente?';

  @override
  String get nehirJournalSave => 'Salva';

  @override
  String get nehirJournalSaved => 'Diario salvato';

  @override
  String get nehirJournalReadOnly =>
      'Il diario si scrive solo oggi; questo giorno è in sola lettura.';

  @override
  String get nehirJournalNone => 'Nessun diario per questo giorno.';

  @override
  String get nehirMore => 'Altro';

  @override
  String get nehirArchive => 'Archivio — giorni passati';

  @override
  String get nehirPrograms => 'Programmi';

  @override
  String get nehirAiJournal => 'Diario IA';

  @override
  String get nehirZReport => 'Z-Report';

  @override
  String get nehirQuickTooltip => 'Inserimento rapido';

  @override
  String get nehirQuickTitle => 'Inserimento rapido';

  @override
  String get nehirQuickNote =>
      'Inserimento manuale. Via principale: racconta o chiedi.';

  @override
  String get nehirSummaryTitle => 'Riepilogo del giorno';

  @override
  String get nehirSummaryNone => 'Niente di registrato per questo giorno.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Routine: $done di $total completate';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Registrazioni confermate: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Acqua: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Acqua';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'L’acqua si può aggiungere solo oggi.';

  @override
  String get nehirJumpTomorrow => 'Domani';

  @override
  String get nehirJumpNextWeek => 'Prossima settimana';

  @override
  String get nehirJumpNextMonth => 'Prossimo mese';

  @override
  String get nehirJumpClose => 'Chiudi';

  @override
  String get nehirPrevMonth => 'Mese precedente';

  @override
  String get nehirNextMonth => 'Mese successivo';

  @override
  String get nehirPrevWeek => 'Settimana precedente';

  @override
  String get nehirNextWeek => 'Settimana successiva';

  @override
  String get nehirWeeklySummary => 'Riepilogo settimanale';

  @override
  String get nehirMonthlyDigest => 'Riepilogo mensile';

  @override
  String get nehirCellToday => 'oggi';

  @override
  String get nehirAmendKeepsOld =>
      'Il vecchio valore resta nella cronologia delle modifiche.';

  @override
  String get nehirAmendSaved =>
      'Correzione salvata; il vecchio valore è nella cronologia.';

  @override
  String get nehirAmendFailed =>
      'Impossibile salvare la correzione; la registrazione non è cambiata.';

  @override
  String get nehirAmendNotForKind =>
      'Le registrazioni di misure e finanze vengono scritte anche in altre schermate, quindi qui non si possono correggere; modificale nella schermata corrispondente.';

  @override
  String get nehirAmendFuture =>
      'Una registrazione completata (ricevuta) non può essere spostata a una data futura.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni oggi',
      one: '1 transazione oggi',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni di salute oggi',
      one: '1 registrazione di salute oggi',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routine attive',
      one: '1 routine attiva',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Apre la schermata dell’area esistente; le tue registrazioni restano dove sono.';

  @override
  String get importPdfFormatNote =>
      'Anche gli estratti conto in PDF con testo selezionabile vengono letti sul tuo dispositivo; i PDF scansionati non sono supportati.';

  @override
  String get importPdfNoText =>
      'Nessun testo trovato in questo PDF. Potrebbe essere una scansione, e LifeOS non fa OCR.';

  @override
  String get importPdfNoRows =>
      'In questo PDF non sono state trovate righe con una data e un importo.';

  @override
  String get importPdfEncrypted =>
      'Questo PDF è protetto da password o cifrato; rimuovi la protezione e riprova.';

  @override
  String get importPdfUnreadable =>
      'Impossibile leggere questo PDF; il file potrebbe essere danneggiato.';

  @override
  String importPdfTooManyPages(int max) {
    return 'Questo PDF ha più di $max pagine; dividilo e riprova.';
  }

  @override
  String get nehirChangesTitle => 'Cambiamenti';

  @override
  String get nehirChangesPeriodLabel => 'Intervallo di tempo';

  @override
  String get nehirChangesPeriodWeek => 'Ultima settimana';

  @override
  String get nehirChangesPeriodMonth => 'Questo mese';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni con registrazioni in questo intervallo',
      one: '1 giorno con registrazioni in questo intervallo',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Fonte: registrazioni di misure';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fonte: $count giorni condivisi',
      one: 'Fonte: 1 giorno condiviso',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted =>
      'Affidabilità: calcolata dalle registrazioni';

  @override
  String get nehirChangesConfStrong => 'Affidabilità: alta';

  @override
  String get nehirChangesConfCandidate => 'Affidabilità: candidata';

  @override
  String get nehirChangesRelationLabel => 'Possibile relazione (non causale)';

  @override
  String get nehirChangesNoDiff =>
      'Il confronto con l’intervallo precedente non è ancora disponibile; qui compare solo ciò che si può contare dalle registrazioni.';

  @override
  String get nehirChangesEmpty =>
      'Nessuna registrazione da mostrare in questo intervallo. Compaiono qui man mano che ne aggiungi.';

  @override
  String get nehirChangesMismatchLabel => 'Incoerenza';

  @override
  String get lifeStringsChatAdd => 'Aggiungi in chat';

  @override
  String get lifeStringsChatReply => 'Rispondi in chat';

  @override
  String get lifeStringsChatFix => 'Correggi in chat';

  @override
  String get lifeStringsChatAsk => 'Chiedi in chat';

  @override
  String get lifeStringsNotMedical => 'Questo non è un parere medico.';

  @override
  String get lifeStringsNotInvestment =>
      'Questo non è un consiglio di investimento.';

  @override
  String get lifeStringsCorrelationNote =>
      'Gli schemi sono correlazioni, non cause. Non è una diagnosi né un consiglio, solo un segnale da tenere d’occhio.';

  @override
  String get lifeStringsToday => 'Oggi';

  @override
  String get lifeStringsGoalsLabel => 'Obiettivi di oggi';

  @override
  String get lifeStringsSearch => 'Cerca';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Attività completate: $pct%';
  }

  @override
  String get lifeStringsTasksName => 'Attività quotidiane';

  @override
  String get lifeStringsWaterName => 'Acqua';

  @override
  String get lifeStringsCaloriesIn => 'Calorie assunte';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done / $_temp0 attività';
  }

  @override
  String get lifeStringsRoutines => 'Routine';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total completate';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Ancora nessuna routine.';

  @override
  String get lifeStringsTasksTitle => 'Attività di oggi';

  @override
  String get lifeStringsDiscover => 'Scopri';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n aree',
      one: '$n area',
    );
    return '$_temp0';
  }

  @override
  String get lifeStringsInsights => 'Analisi';

  @override
  String get lifeStringsPatternsTag => 'Schema';

  @override
  String get lifeStringsInsightTag => 'Analisi';

  @override
  String get lifeStringsSuggestionTag => 'Suggerimento';

  @override
  String get yasamStringsSections => 'Sezioni';

  @override
  String get yasamStringsAlignmentBarLabel => 'Allineamento di oggi';

  @override
  String get yasamStringsGoalIntroTitle =>
      'L’impostazione degli obiettivi ha lasciato questa schermata';

  @override
  String get yasamStringsGoalIntroBody =>
      'L’impostazione degli obiettivi tramite chat arriverà presto. Per ora questa schermata mostra i tuoi obiettivi salvati.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'Fissare un obiettivo non è una valutazione medica o psicologica. Se stai pensando di farti del male, la chat ti indirizza a una linea di aiuto; in caso di emergenza chiama il numero di emergenza locale.';

  @override
  String get yasamStringsGoalsSaved => 'Obiettivi salvati';

  @override
  String get yasamStringsGoalsNoneSaved => 'Ancora nessun obiettivo salvato.';

  @override
  String get yasamStringsHabitsTitle => 'Le tue abitudini';

  @override
  String get yasamStringsHabitsEmpty => 'Ancora nessuna abitudine.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n g';
  }

  @override
  String get yasamStringsHabitDoneToday => 'Fatta oggi';

  @override
  String get yasamStringsHabitNotYet => 'Non ancora oggi';

  @override
  String yasamStringsWeekOf(int w) {
    return 'Settimana $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'Obiettivi';

  @override
  String get yasamStringsQpEmptyBody =>
      'Non c’è un piano per questo trimestre.';

  @override
  String get yasamStringsQpTimeline => 'Traguardi';

  @override
  String get yasamStringsQpNoMilestones => 'Ancora nessun traguardo.';

  @override
  String get benStringsSettingsTitle => 'Io';

  @override
  String get benStringsForget => 'Dimentica';

  @override
  String get benStringsAddFact => 'Aggiungi';

  @override
  String get benStringsSelected => 'Selezionato';

  @override
  String get benStringsProfileSummaryLabel => 'Riepilogo del profilo';

  @override
  String get benStringsSaving => 'Salvataggio';

  @override
  String get benStringsPlanSelected => 'selezionato';

  @override
  String get benStringsPlanNotSelected => 'non selezionato';

  @override
  String get benStringsLastBackup => 'Ultimo backup';

  @override
  String get benStringsNoBackupYet => 'Ancora nessun backup';

  @override
  String get benStringsOnThisDevice => 'Su questo dispositivo';

  @override
  String get benStringsDays7 => '7 giorni';

  @override
  String get benStringsDays30 => '30 giorni';

  @override
  String get benStringsArchivedSection => 'Archiviati';

  @override
  String get benStringsSupportSection => 'Supporto';

  @override
  String get benStringsExportSection => 'Esporta';

  @override
  String get benStringsLogsLevelSection => 'Livello';

  @override
  String get benStringsLogsActionsSection => 'Azioni';

  @override
  String get benStringsLogsEntriesSection => 'Voci';

  @override
  String get yasamStringsGratitudeScreenTitle => 'Diario della gratitudine';

  @override
  String get yasamStringsGratitudeWeekLabel => 'Ultimi 7 giorni';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n note',
      one: '$n nota',
    );
    return '$_temp0';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'Ieri';

  @override
  String get yasamStringsGratitudeEmpty =>
      'Ancora nessuna nota di gratitudine.';

  @override
  String get yasamStringsMeditationScreenTitle => 'Meditazione';

  @override
  String get yasamStringsBreathingScreenTitle => 'Respirazione';

  @override
  String get yasamStringsLifestyleActivitiesTitle =>
      'Attività di stile di vita';

  @override
  String get yasamStringsStatusTodo => 'Da fare';

  @override
  String get yasamStringsStatusInProgress => 'In corso';

  @override
  String get yasamStringsStatusCompleted => 'Completata';

  @override
  String get yasamStringsStatusDropped => 'Abbandonata';

  @override
  String get yasamStringsJournalNoEntry => 'Nessuna voce per oggi.';

  @override
  String get yasamStringsJournalRecent => 'Voci recenti';

  @override
  String get yasamStringsJournalCaffeine => 'Caffeina (tazze)';

  @override
  String get yasamStringsJournalAlcohol => 'Alcol (unità)';

  @override
  String get yasamStringsJournalScreen => 'Tempo davanti allo schermo';

  @override
  String get yasamStringsJournalOutdoor => 'Tempo all’aperto';

  @override
  String get yasamStringsJournalSocial => 'Contatti sociali';

  @override
  String get yasamStringsJournalStress => 'Livello di stress';

  @override
  String get yasamStringsJournalNotes => 'Nota';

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
    return '$h h';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'Carattere';

  @override
  String get yasamStringsVisionScreenTitle => 'Visione';

  @override
  String get yasamStringsVisionEmpty => 'Ancora nessuna visione scritta.';

  @override
  String get yasamStringsAreaHealth => 'Salute';

  @override
  String get yasamStringsAreaWealth => 'Denaro';

  @override
  String get yasamStringsAreaRelationships => 'Relazioni';

  @override
  String get yasamStringsAreaGrowth => 'Crescita';

  @override
  String get yasamStringsAreaContribution => 'Contributo';

  @override
  String get yasamStringsAreaLifestyle => 'Stile di vita';

  @override
  String get yasamStringsProjectScreenTitle => 'Progetto';

  @override
  String get yasamStringsProjectNoSteps => 'Ancora nessun passo.';

  @override
  String get yasamStringsProjectSteps => 'Passi';

  @override
  String get yasamStringsFreedomScreenTitle => 'Calcolatore della libertà';

  @override
  String get yasamStringsTemplatesChatHint =>
      'L’applicazione di un modello tramite chat arriverà presto.';

  @override
  String get financeForecastTitle => 'Prossimi 30/90 giorni';

  @override
  String get financeForecastRowSub => 'Stima dai tuoi dati';

  @override
  String get financeForecastRange30 => '30 giorni';

  @override
  String get financeForecastRange90 => '90 giorni';

  @override
  String get financeForecastLoad => 'Abbonamenti e bollette';

  @override
  String get financeForecastIncome => 'Entrate previste';

  @override
  String get financeForecastVar => 'Spese quotidiane stimate';

  @override
  String get financeForecastNet => 'Netto';

  @override
  String financeForecastSkipped(int count) {
    return 'Non incluse nella stima: $count (data o periodo non utilizzabile)';
  }

  @override
  String get financeForecastEmptyTitle => 'Ancora niente da stimare';

  @override
  String get financeForecastEmptyBody =>
      'Aggiungi abbonamenti o entrate con una data di scadenza e qualche giorno di spese: qui comparirà una stima.';

  @override
  String get financeForecastDisclaimer =>
      'È una stima, non una certezza. Si basa sui dati che hai salvato e sulle spese passate.';

  @override
  String get financeForecastError => 'Impossibile caricare la stima.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Intervallo probabile: da $low a $high';
  }

  @override
  String get financeForecastRangeNote =>
      'Un intervallo basato sulle tue spese quotidiane degli ultimi 90 giorni. È una stima, la realtà può variare.';

  @override
  String get chatClose => 'Chiudi chat';

  @override
  String get chatGuide =>
      'Scrivi, di’ o fotografa quello che hai fatto oggi; LifeOS lo registra. Qui puoi anche fare domande sulle tue registrazioni.';

  @override
  String get chatHint => 'Messaggio';

  @override
  String get chatHintAiOff => 'Scrivi ora; elaborato dopo';

  @override
  String get chatAiOffTitle => 'L’IA è disattivata al momento';

  @override
  String get chatAiOffBody =>
      'Ho salvato ciò che hai scritto come nota. Quando l’IA sarà attiva, la trasformerò in una registrazione e ti chiederò conferma.';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n note in sospeso',
      one: '$n nota in sospeso',
    );
    return '$_temp0';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Trasformo le tue $n note in sospeso in registrazioni',
      one: 'Trasformo la tua $n nota in sospeso in una registrazione',
    );
    return 'L’IA è attiva. $_temp0?';
  }

  @override
  String get chatProcessNow => 'Elabora ora';

  @override
  String get chatAdd => 'Aggiungi';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatReceipt => 'Scontrino';

  @override
  String get chatGallery => 'Galleria';

  @override
  String get chatPhotoReceived =>
      'Ho ricevuto la foto. La lettura delle registrazioni dalle immagini non è ancora collegata; scrivimi cosa mostra e la registro.';

  @override
  String get chatPhotoLost =>
      'Non è stato possibile conservare una foto scelta prima che l\'app si chiudesse. Sceglila di nuovo se ti serve ancora.';

  @override
  String get chatTemporaryStart => 'Avvia una chat temporanea';

  @override
  String get chatTemporaryEnd => 'Termina la chat temporanea';

  @override
  String get chatTemporaryBanner =>
      'Chat temporanea: quando la lasci, non ne resta nulla su questo telefono. Ciò che salvi tu resta, senza queste parole.';

  @override
  String get chatTemporaryToPhone =>
      'Le tue parole non vanno a nessuno: vengono lette solo su questo telefono.';

  @override
  String get chatTemporaryToAi =>
      'Le tue parole vanno all\'IA online solo quando accetti per ogni messaggio. Il server di LifeOS non conserva testo né una sua impronta; per il tuo limite giornaliero conserva solo, di ogni richiesta, account, identificativo, sessione di accesso, ora, tipo, piano, listino prezzi, lunghezza in token, costo e se è terminata.';

  @override
  String get chatTemporaryNotKept =>
      'Non conservato: una chat temporanea non tiene nulla per dopo. Ripetilo in una chat normale se vuoi salvarlo.';

  @override
  String get chatVoiceStart => 'Detta';

  @override
  String get chatVoiceStop => 'Interrompi l’ascolto';

  @override
  String get chatSend => 'Invia';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registrazioni. Le salvo',
      one: '$n registrazione. La salvo',
    );
    return 'Ho trovato $_temp0 appena confermi:';
  }

  @override
  String get chatApprove => 'Conferma';

  @override
  String get chatFix => 'Modifica';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registrazioni salvate',
      one: '$n registrazione salvata',
    );
    return '$_temp0.';
  }

  @override
  String get chatNothingApplied =>
      'Non è stato possibile salvare nulla. Il testo resta; puoi riprovare.';

  @override
  String get chatFixHint => 'Modifica il messaggio e invialo di nuovo.';

  @override
  String get chatFixKeptPending =>
      'Nel campo c’è del testo; la tua nota in sospeso è stata mantenuta.';

  @override
  String get chatDeleteNote => 'Elimina nota';

  @override
  String get chatNoRecords =>
      'Non sono riuscito a trasformarlo in una registrazione. Puoi aggiungere qualche dettaglio in più?';

  @override
  String get chatThinking => 'Sto pensando…';

  @override
  String get chatUnknownRow => 'Non compreso';

  @override
  String get chatSaveFailed =>
      'Non sono riuscito a salvare la nota. Il testo resta; riprova.';

  @override
  String get chatTwinSkipped =>
      'Esiste già una registrazione simile; non aggiunta di nuovo.';

  @override
  String get chatFailedBeforeWrite =>
      'Impossibile elaborare. Non è stato salvato nulla.';

  @override
  String get chatKindWater => 'acqua';

  @override
  String get chatKindSleep => 'sonno';

  @override
  String get chatKindExpense => 'spesa';

  @override
  String get chatKindIncome => 'entrata';

  @override
  String get chatKindMood => 'umore';

  @override
  String get chatKindRecord => 'registrazione';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '120 € spesa';

  @override
  String get chatExampleIncome => '3000 € salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'Mi serve la quantità esatta per registrarlo ($names). Non ho salvato nulla; puoi riscriverlo con la quantità? Esempio: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Hai scritto: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'La formulazione sembra incerta (negata, passata o futura?). Controlla il testo originale e conferma solo se è corretto.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (unità non indicata; salvato come $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Valore di laboratorio: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: valore non indicato';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: il numero non è chiaro (separatore decimale?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: l’unità non è $unit; non converto le unità';
  }

  @override
  String chatAskLab(String parts) {
    return 'Una registrazione di laboratorio richiede un valore e un’unità chiari. Non è stato salvato nulla. $parts. Esempio: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'mattina';

  @override
  String get chatTimingNoon => 'mezzogiorno';

  @override
  String get chatTimingEvening => 'sera';

  @override
  String get chatMedKindSupplement => 'Integratore';

  @override
  String get chatMedKindMedication => 'Farmaco';

  @override
  String get chatFreqWeekly => 'settimanale';

  @override
  String get chatFreqDaily => 'giornaliero';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'Piano ($kind): $name · $dose · $freq$timing · inizio: oggi';
  }

  @override
  String chatMedExists(String name) {
    return '$name è già nel tuo piano; non aggiunto di nuovo.';
  }

  @override
  String get chatHabitFreqDaily => 'ogni giorno';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni',
      one: '$n giorno',
    );
    return '$_temp0 a settimana';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Nuova abitudine: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'L’abitudine $name esiste già; non aggiunta di nuovo.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Abitudine fatta: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name è già spuntata oggi; non ho scritto nulla.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Nuovo obiettivo: $title · valore obiettivo: $target · area: vita';
  }

  @override
  String chatGoalExists(String title) {
    return 'L’obiettivo $title è già nel piano; non aggiunto di nuovo.';
  }

  @override
  String get chatGoalNoPlan =>
      'Non c’è un piano trimestrale attivo; creane uno prima (es. create 2026 Q4 plan). Non ho scritto nulla.';

  @override
  String get chatGoalPlanFull =>
      'Il piano attivo ha già 4 obiettivi; non ne ho aggiunto un altro.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Piano trimestrale: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'gen–mar $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'apr–giu $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'lug–set $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'ott–dic $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'Esiste già un piano per $title (o uno sovrapposto); non aggiunto di nuovo.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Diario della gratitudine (oggi, riga $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'Il diario della gratitudine di oggi ha già 3 righe; non ho sovrascritto.';

  @override
  String get chatGratitudeExists =>
      'Questa riga è già nel diario della gratitudine di oggi; non aggiunta di nuovo.';

  @override
  String chatMixedLife(String parts) {
    return 'Ci sono più voci in un solo messaggio; non ne ho scritta nessuna. Invia queste separatamente: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: dose non indicata';
  }

  @override
  String get chatAskMedNoName => 'nome non indicato';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: frequenza non indicata (giornaliera / settimanale)';
  }

  @override
  String get chatAskHabitNoName => 'nome dell’abitudine non indicato';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: quanti giorni a settimana (1-7)?';
  }

  @override
  String get chatAskHabitNotFound =>
      'non ho trovato un’abitudine con quel nome';

  @override
  String get chatAskGoalNoName => 'nome dell’obiettivo non indicato';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: il valore obiettivo non è scritto come un unico numero (es. 12 libri)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      'quale trimestre? (es. create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'testo di gratitudine non indicato (es. gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Mancano alcuni dettagli. Non è stato salvato nulla. $parts. Esempio: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: pensa all’ultimo mese. Ti farò 10 domande; rispondi a ciascuna con un numero da 0 a 4 o con le parole ($scale). Scrivi \"cancel\" per interrompere. Non è una diagnosi né un’interpretazione medica.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Domanda $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'Non ho potuto leggerlo come una risposta; non è stato salvato nulla. Scrivi un numero da 0 a 4 o una delle opzioni. Ripropongo la stessa domanda.';

  @override
  String get chatPssCancelled => 'PSS-10 annullato. Non è stato salvato nulla.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 completato. Totale: $total/40. Lo salvo appena confermi:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Voce $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Totale: $total/40 (gli item 4, 5, 7 e 8 hanno punteggio inverso)';
  }

  @override
  String get chatEditKindMed => 'piano farmaco/integratore';

  @override
  String get chatEditKindHabit => 'abitudine';

  @override
  String get chatEditKindGoal => 'obiettivo';

  @override
  String get chatEditKindGratitude => 'riga di gratitudine';

  @override
  String get chatEditKindWater => 'registrazione dell’acqua';

  @override
  String get chatEditKindSleep => 'registrazione del sonno';

  @override
  String get chatEditKindExpense => 'registrazione di spesa';

  @override
  String get chatEditKindIncome => 'registrazione di entrata';

  @override
  String get chatEditKindMood => 'registrazione dell’umore';

  @override
  String get chatEditKindLab => 'registrazione di laboratorio';

  @override
  String get chatEditKindPlan => 'piano trimestrale';

  @override
  String get chatEditAnyKind => 'registrazione modificabile';

  @override
  String get chatEditBulk =>
      'Non elimino in blocco. Indica una sola registrazione (es. “delete the last medication”) o cancella tutti i dati in Impostazioni. Non ho eliminato nulla.';

  @override
  String get chatEditLastUntracked =>
      'L’ultima registrazione che ho scritto è di un tipo che non posso eliminare dalla chat (acqua, sonno, spesa, umore, analisi…); non ho eliminato nient’altro. Eliminala dalla sua schermata. Non ho modificato nulla.';

  @override
  String get chatEditMulti =>
      'Hai indicato più di un tipo; quale? Indica un solo tipo. Non ho modificato nulla.';

  @override
  String get chatEditNeedKind =>
      'Cosa devo correggere? Indica il tipo (es. “make the goal 12”, “make the dose 10 mg”). Non ho modificato nulla.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'Non posso eliminare questo elemento ($kind) dalla chat: viene scritto in più posti e non può essere annullato in sicurezza. Eliminalo dalla sua schermata. Non ho modificato nulla.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'Non posso correggere questo elemento ($kind) dalla chat: viene scritto in più posti e non può essere annullato in sicurezza. Correggilo dalla sua schermata. Non ho modificato nulla.';
  }

  @override
  String chatEditNone(String kind) {
    return 'Non ho trovato nessun elemento ($kind) scritto dalla chat in questa sessione. Non ho modificato nulla.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Ci sono più registrazioni; quale devo eliminare? Rispondi con un numero o un nome (o “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Ci sono più registrazioni; quale devo correggere? Rispondi con un numero o un nome (o “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'Non ho capito la scelta; non ho modificato nulla. Ripetilo se vuoi.';

  @override
  String get chatEditCancelled => 'Ok, annullato; non ho modificato nulla.';

  @override
  String get chatEditChanged =>
      'Quella registrazione non esiste più o è cambiata nel frattempo; non l’ho toccata.';

  @override
  String get chatEditHabitHasLogs =>
      'Questa abitudine ha giorni spuntati; eliminarla li cancellerebbe in modo irreversibile. Eliminala dalla schermata Abitudini. Non l’ho toccata.';

  @override
  String get chatEditGoalProgress =>
      'Questo obiettivo ha dei progressi; eliminarlo li cancellerebbe. Eliminalo dalla schermata Obiettivi. Non l’ho toccato.';

  @override
  String get chatEditNeedDose =>
      'Scrivi la nuova dose con l’unità (es. “make the dose 10 mg”). Non ho modificato nulla.';

  @override
  String get chatEditNeedNumber =>
      'Scrivi il nuovo valore come un unico numero (es. “make the goal 12”). Non ho modificato nulla.';

  @override
  String get chatEditDeleteTitle =>
      'Confermi l’eliminazione di questa registrazione? Non si può annullare:';

  @override
  String get chatEditFixTitle => 'Confermi questa modifica?';

  @override
  String get chatConfirmDelete => 'Elimina';

  @override
  String get chatConfirmFix => 'Cambia';

  @override
  String get chatCancelEdit => 'Annulla';

  @override
  String get chatDeletedOk => 'Eliminato.';

  @override
  String get chatFixedOk => 'Modificato.';

  @override
  String get chatEditNotDone =>
      'Nulla è cambiato: la registrazione non esiste più o è cambiata nel frattempo.';

  @override
  String chatDelRow(String item) {
    return 'Da eliminare: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Dati sulla salute: rimossi in modo permanente dal tuo piano farmaci. Non è un consiglio medico; parla con il medico prima di interrompere un farmaco.';

  @override
  String get chatDelTracesRow =>
      'Tutto ciò che ne deriva (totali del giorno, voci collegate) viene eliminato insieme. Non si può annullare.';

  @override
  String get chatEditBlocked =>
      'Non ho eliminato nulla: sulla stessa voce ci sono una tua nota o dei fattori. Eliminala dalla sua schermata.';

  @override
  String get chatEraseUnfinished =>
      'L’eliminazione è iniziata ma non è finita. Il resto continuerà alla prossima apertura dell’app.';

  @override
  String get chatEraseNotStarted =>
      'Non ho potuto iniziare l’eliminazione, non è stato eliminato nulla. Puoi riprovare.';

  @override
  String get chatEraseGone =>
      'Questa voce non esiste più o è cambiata nel frattempo.';

  @override
  String chatFixRow(String item, String to) {
    return 'Cambierà: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Film / serie';

  @override
  String get chatLifestyleCatRead => 'Libro';

  @override
  String get chatLifestyleCatPlay => 'Gioco';

  @override
  String get chatLifestyleCatHobby => 'Hobby';

  @override
  String get chatLifestyleStatusDone => 'finito';

  @override
  String get chatLifestyleStatusProgress => 'in corso';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Elenco stile di vita: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '«$title» è già nel tuo elenco stile di vita; non l\'ho aggiunto di nuovo.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'Non ho capito il titolo, quindi non ho salvato nulla. Esempio: ho guardato Severance · ho iniziato a leggere Dune · hobby: scacchi';

  @override
  String get chatEditKindLifestyle => 'voce stile di vita';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'Non posso modificare una voce stile di vita dalla chat. Eliminala e aggiungila di nuovo con i dati giusti. Non ho cambiato nulla.';

  @override
  String get backupFileUnusable =>
      'Non è stato possibile usare questo file di backup. Controlla il file e riprova.';

  @override
  String get fullExportRowTitle => 'Scarica tutti i miei dati (leggibili)';

  @override
  String get fullExportIntro =>
      'Ottieni un unico file ZIP con tutti i tuoi dati in file semplici e leggibili. Serve per leggere i tuoi dati e portarli altrove; non può essere ripristinato nell\'app.';

  @override
  String get fullExportWarning =>
      'Questo file non è crittografato. Contiene i tuoi dati di salute e finanziari. Fai attenzione a dove lo salvi e a chi lo invii.';

  @override
  String get fullExportButton => 'Crea e condividi il file';

  @override
  String get fullExportWorking => 'Preparazione del file in corso…';

  @override
  String get fullExportError =>
      'Non è stato possibile creare il file. Non è stato modificato nulla. Riprova.';

  @override
  String get fullExportReadme =>
      'LifeOS - esportazione leggibile di tutti i tuoi dati\n====================================================\nQuesto ZIP è una copia semplice e NON CRITTOGRAFATA dei tuoi dati, creata perché tu li possa leggere e portare altrove. Contiene informazioni di salute e finanziarie: conservalo con cura.\n- manifest.json elenca ogni file, il numero di righe e ciò che è stato escluso, con il motivo.\n- db/<tabella>.json: un array JSON per ogni tabella del database.\n- boxes/<box>.json: un array JSON di coppie chiave e valore per ogni box di archiviazione dell\'app.\n- Segreti, chiavi, cache e registri di sistema NON sono inclusi (vedi il manifesto).\n- Questo file non può essere ripristinato nell\'app. Per questo usa il file di trasferimento crittografato.\n';

  @override
  String get consentTitle => 'Autorizzazioni';

  @override
  String get consentRequiredBadge => 'Necessario per questa richiesta';

  @override
  String get consentAiTitle => 'Invio all\'IA';

  @override
  String get consentAiBody =>
      'Il testo che scrivi viene inviato tramite il server di LifeOS al fornitore di IA per risponderti o trasformarlo in voci. Può includere dati sulla salute o altre informazioni sensibili che hai scritto e viene elaborato negli Stati Uniti. Una volta inviato, non può essere richiamato.';

  @override
  String get consentAiGrant => 'Consenti l\'invio all\'IA';

  @override
  String get consentAiWithdraw => 'Revoca l\'autorizzazione IA';

  @override
  String get consentAiReconsent => 'Conferma di nuovo l\'autorizzazione IA';

  @override
  String get consentHealthTitle => 'Dati sulla salute';

  @override
  String get consentHealthBody =>
      'Consenti che i dati della tua piattaforma salute siano elaborati nell\'app.';

  @override
  String get consentHealthGrant => 'Consenti i dati sulla salute';

  @override
  String get consentHealthWithdraw => 'Revoca l\'autorizzazione salute';

  @override
  String get consentHealthReconsent =>
      'Conferma di nuovo l\'autorizzazione salute';

  @override
  String get consentCrashTitle => 'Report di arresto anomalo';

  @override
  String get consentCrashBody =>
      'Quando l\'app si arresta, viene inviato un report tecnico senza contenuti personali.';

  @override
  String get consentCrashGrant => 'Consenti i report di arresto anomalo';

  @override
  String get consentCrashWithdraw =>
      'Revoca l\'autorizzazione ai report di arresto anomalo';

  @override
  String get consentCrashReconsent =>
      'Conferma di nuovo l\'autorizzazione ai report di arresto anomalo';

  @override
  String get consentExternalTitle => 'Accesso IA esterno';

  @override
  String get consentExternalBody =>
      'Consenti a uno strumento di IA esterno di accedere ai riepiloghi che scegli.';

  @override
  String get consentExternalGrant => 'Consenti l\'accesso esterno';

  @override
  String get consentExternalWithdraw =>
      'Revoca l\'autorizzazione all\'accesso esterno';

  @override
  String get consentExternalReconsent =>
      'Conferma di nuovo l\'autorizzazione all\'accesso esterno';

  @override
  String get consentUsageTitle => 'Conteggio del primo mese';

  @override
  String get consentUsageBody =>
      'Ci aiuta a capire se LifeOS è utile nel primo mese. Al nostro server arrivano solo quattro segni: la tua prima voce salvata e se riapri l\'app il giorno dopo, tra il giorno 7 e il 13 e tra il giorno 30 e il 36, ciascuno con la settimana in cui hai iniziato e il giorno in cui ci arriva. Sono legati al tuo account e conservati al massimo 90 giorni. Vieni contato solo se lo consenti entro il giorno della tua prima voce. Nessun contenuto, nessun importo, nessun dato sanitario. Se lo disattivi, ciò che è stato inviato viene eliminato la prossima volta che l\'app raggiunge il nostro server mentre hai effettuato l\'accesso, e questo account non viene più contato. L\'app funziona allo stesso modo in entrambi i casi.';

  @override
  String get consentUsageGrant => 'Consenti il conteggio';

  @override
  String get consentUsageWithdraw => 'Interrompi il conteggio';

  @override
  String get consentUsageReconsent => 'Conferma di nuovo il conteggio';

  @override
  String get consentNotNow => 'Non ora';

  @override
  String get consentStatusNotAsked => 'Disattivato';

  @override
  String get consentStatusGranted => 'Attivo';

  @override
  String get consentStatusWithdrawn => 'Revocato';

  @override
  String get consentStatusNeedsReconsent =>
      'Il testo è cambiato, conferma di nuovo';

  @override
  String get consentStatusOtherAccount => 'Disattivato per questo account';

  @override
  String get consentScopeFinance => 'Testi di finanza';

  @override
  String get consentScopeRelationships => 'Note sulle relazioni';

  @override
  String get consentAiTasksTitle => 'Funzioni IA';

  @override
  String get consentTaskAsk => 'Chat';

  @override
  String get consentTaskJournalExtract => 'Voci dal diario';

  @override
  String get consentTaskMetricsExtract => 'Voci dalle misurazioni';

  @override
  String get consentTaskOpen => 'Attivo';

  @override
  String get consentTaskClosed => 'Disattivato';

  @override
  String get consentExtractionNeedsBoth =>
      'Questa funzione richiede insieme l\'autorizzazione salute e quella finanza; se ne manca una, resta disattivata.';

  @override
  String get consentGrantFinance => 'Consenti i testi di finanza';

  @override
  String get consentGrantRelationships => 'Consenti le note sulle relazioni';

  @override
  String get consentOutcomeSignedOut =>
      'Accedi prima per usare questa autorizzazione.';

  @override
  String get consentOutcomeStorageFailed =>
      'Non è stato possibile salvare la scelta; l\'autorizzazione non è stata attivata.';

  @override
  String get consentOutcomeServerPending =>
      'Salvato, ma non ha raggiunto il server; si riproverà alla riapertura dell\'app, al nuovo accesso o all\'apertura di questa schermata.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'L\'autorizzazione è stata disattivata, ma non è stato possibile salvare questa modifica; ricontrolla alla riapertura dell\'app.';

  @override
  String get privacyConsentCardTitle => 'Autorizzazioni';

  @override
  String get privacyConsentCardBody =>
      'Vedi e modifica cosa può fare LifeOS con IA, dati sulla salute, report di arresto anomalo e accesso esterno. Ogni autorizzazione è separata e resta disattivata finché non la attivi.';

  @override
  String get privacyConsentCardButton => 'Gestisci le autorizzazioni';

  @override
  String get appFailureNetworkWhat =>
      'Sei offline, quindi non è stato possibile raggiungere internet.';

  @override
  String get appFailureNetworkSafe =>
      'I tuoi dati sono al sicuro su questo dispositivo.';

  @override
  String get appFailureNetworkAction => 'Controlla la connessione e riprova.';

  @override
  String get appFailureSessionWhat => 'La tua sessione è terminata.';

  @override
  String get appFailureSessionSafe =>
      'Nulla di ciò che hai salvato qui è andato perso.';

  @override
  String get appFailureSessionAction => 'Accedi di nuovo per continuare.';

  @override
  String get appFailureRateLimitedWhat => 'Troppe richieste in poco tempo.';

  @override
  String get appFailureRateLimitedSafe =>
      'I tuoi dati sono al sicuro su questo dispositivo.';

  @override
  String get appFailureRateLimitedAction => 'Aspetta un momento, poi riprova.';

  @override
  String get appFailureConflictWhat =>
      'Questo elemento è stato modificato altrove nello stesso momento.';

  @override
  String get appFailureConflictSafe =>
      'Le due versioni sono in conflitto; la versione su questo dispositivo è ancora lì.';

  @override
  String get appFailureConflictAction =>
      'Ricarica per vedere l\'ultima versione, poi rifai la modifica se serve.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'Non siamo riusciti a confermare se l\'operazione è andata a buon fine.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'La tua voce è ancora su questo dispositivo.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Controlla l\'elenco prima di rifarlo; potrebbe essere già salvato.';

  @override
  String get appFailureStorageWhat =>
      'Questo dispositivo non è riuscito a leggere o scrivere l\'archivio protetto.';

  @override
  String get appFailureStorageSafe => 'Non abbiamo eliminato nulla.';

  @override
  String get appFailureStorageAction =>
      'Libera spazio o riavvia l\'app, poi riprova.';

  @override
  String get appFailureValidationWhat => 'Alcuni dati non sono validi.';

  @override
  String get appFailureValidationSafe =>
      'Non è stato ancora salvato nulla e nulla è andato perso.';

  @override
  String get appFailureValidationAction => 'Correggi i dati e riprova.';

  @override
  String get appFailureUnknownWhat => 'Si è verificato un problema imprevisto.';

  @override
  String get appFailureUnknownSafe =>
      'Nulla è stato eliminato; l\'ultima modifica potrebbe non essere stata salvata.';

  @override
  String get appFailureUnknownAction =>
      'Riavvia l\'app. Se continua, contatta l\'assistenza.';

  @override
  String get consentCardTitle => 'Serve un\'autorizzazione';

  @override
  String consentCardBody(String classes) {
    return 'Questa richiesta include dati di queste aree: $classes. Per inviarla serve prima la tua autorizzazione.';
  }

  @override
  String get consentCardOpen => 'Apri autorizzazioni';

  @override
  String get consentCardClassNormal => 'generale';

  @override
  String get consentCardClassHealth => 'salute';

  @override
  String get consentCardClassFinance => 'finanze';

  @override
  String get consentCardClassRelationships => 'relazioni';

  @override
  String get settingsGroupAccount => 'Account';

  @override
  String get settingsGroupMyData => 'I miei dati';

  @override
  String get settingsGroupPrivacyConsent => 'Privacy e consenso';

  @override
  String get settingsGroupAppearanceLanguage => 'Aspetto e lingua';

  @override
  String get settingsGroupSubscription => 'Abbonamento';

  @override
  String get nehirTabToday => 'Oggi';

  @override
  String get nehirTabDiscover => 'Scopri';

  @override
  String get nehirTabInsights => 'Analisi';

  @override
  String get nehirTabMe => 'Io';

  @override
  String get nehirZoomLabel => 'Vista';

  @override
  String get nehirZoomDay => 'Giorno';

  @override
  String get nehirZoomWeek => 'Settimana';

  @override
  String get nehirZoomMonth => 'Mese';

  @override
  String get nehirTodayButton => 'Oggi';

  @override
  String get nehirGoToDate => 'Vai alla data';

  @override
  String get nehirPastInfo =>
      'Giorno passato: sola visualizzazione. Completa/Salta è disponibile solo per oggi.';

  @override
  String get nehirFutureInfo =>
      'Giorno futuro: sola visualizzazione. Completa/Salta è disponibile solo per oggi.';

  @override
  String get nehirStatusPlanned => 'Pianificato';

  @override
  String get nehirStatusDetected => 'Rilevato · in attesa di conferma';

  @override
  String get nehirStatusConfirmed => 'Confermato';

  @override
  String get nehirStatusDone => 'Fatto';

  @override
  String get nehirStatusDevice => 'Dal dispositivo';

  @override
  String get nehirStatusSkipped => 'Saltato';

  @override
  String get nehirStatusPrefix => 'Stato';

  @override
  String get nehirComplete => 'Completa';

  @override
  String get nehirSkip => 'Salta';

  @override
  String get nehirGroupUntimed => 'In qualsiasi momento';

  @override
  String get nehirEmptyDay => 'Niente registrato per questo giorno';

  @override
  String get nehirEmptyDayHint =>
      'Compare qui quando aggiungi una routine o confermi una voce.';

  @override
  String get nehirEmptyWeek => 'Niente registrato questa settimana';

  @override
  String get nehirLoadError => 'Impossibile leggere le registrazioni';

  @override
  String get nehirSourceManual => 'Inserito da te';

  @override
  String get nehirSourceImport => 'Importato';

  @override
  String get nehirSourceHealth => 'Dati di salute';

  @override
  String get nehirSourceCalendar => 'Calendario';

  @override
  String get nehirSourcePhoto => 'Foto';

  @override
  String get nehirSourceAi => 'Ricavato dal testo';

  @override
  String get nehirSourcePrefix => 'Fonte';

  @override
  String get nehirRoutineSource => 'La tua routine';

  @override
  String get nehirAreasTitle => 'Aree';

  @override
  String get nehirAreaFinance => 'Finanze';

  @override
  String get nehirAreaHealth => 'Salute';

  @override
  String get nehirAreaEducation => 'Studio e lavoro';

  @override
  String get nehirAreaLife => 'Vita';

  @override
  String get nehirAreaAssets => 'Beni';

  @override
  String get nehirKindExpense => 'Spesa';

  @override
  String get nehirKindIncome => 'Entrata';

  @override
  String get nehirKindWater => 'Acqua';

  @override
  String get nehirKindSleep => 'Sonno';

  @override
  String get nehirKindCaffeine => 'Caffeina';

  @override
  String get nehirKindWorkout => 'Allenamento';

  @override
  String get nehirKindSteps => 'Passi';

  @override
  String get nehirKindMood => 'Umore';

  @override
  String get nehirKindBill => 'Bolletta';

  @override
  String get nehirKindAppointment => 'Appuntamento';

  @override
  String get nehirKindWarranty => 'Garanzia';

  @override
  String get nehirKindReceipt => 'Ricevuta';

  @override
  String get nehirKindUnknown => 'Non riconosciuto';

  @override
  String get nehirInputHint => 'Racconta o chiedi…';

  @override
  String get nehirSend => 'Invia';

  @override
  String get nehirNotUnderstood =>
      'Non ho capito. Scrivi una voce (es. \"450 TL at the market today\") o una domanda (es. \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'Non posso rispondere con le tue registrazioni locali. Puoi chiedere solo di bollette, appuntamenti e garanzie confermati.';

  @override
  String get nehirClose => 'Chiudi';

  @override
  String get nehirAnswerSources => 'Registrazioni di origine';

  @override
  String get nehirAskedLabel => 'La tua domanda';

  @override
  String get nehirNoWriteNote => 'La domanda non è stata salvata.';

  @override
  String nehirPendingTitle(int n) {
    return '$n in attesa di conferma';
  }

  @override
  String get nehirPendingNote =>
      'Le bozze non sono registrazioni: finché non le confermi, non entrano in nessun riepilogo. Restano alla chiusura dell’app.';

  @override
  String get nehirUnderstood => 'Cosa ho capito';

  @override
  String get nehirFieldKind => 'Tipo';

  @override
  String get nehirFieldAmount => 'Importo';

  @override
  String get nehirFieldDate => 'Data';

  @override
  String get nehirDateMissing => 'Data? (non scelta)';

  @override
  String get nehirDateAskHint =>
      'Questo tipo richiede una data; sceglila con Correggi.';

  @override
  String get nehirDateIsSelectedDay => 'giorno selezionato';

  @override
  String get nehirTimeNote =>
      'L’ora non viene salvata a parte; resta nel testo originale.';

  @override
  String get nehirConfirm => 'Conferma';

  @override
  String get nehirFix => 'Correggi';

  @override
  String get nehirDiscard => 'Scarta';

  @override
  String get nehirCheckedLabel => 'Ho controllato, è giusto';

  @override
  String get nehirLowConfidence =>
      'Bassa affidabilità: controlla importo e data.';

  @override
  String get nehirDetectedNotDone =>
      'Solo rilevato; non è una registrazione finché non confermi.';

  @override
  String get nehirTwinTitle => 'Esiste già una registrazione simile.';

  @override
  String get nehirTwinAdd => 'Aggiungi comunque';

  @override
  String get nehirSavedDuplicate =>
      'Questa registrazione esisteva già; non è stata scritta di nuovo.';

  @override
  String get nehirRejectedWrite =>
      'Impossibile salvare (valore non valido). Non è stato salvato nulla.';

  @override
  String get nehirCurrencyMismatch =>
      'La valuta non corrisponde al tuo profilo; non è stato salvato nulla.';

  @override
  String nehirCurrencyUnclear(String button) {
    return 'Valuta non riconosciuta (supportate: TRY, USD, EUR); non verrà salvato. Usa $button per cambiare il testo.';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'Il testo indica $textCode, il tuo profilo è $profileCode; senza cambiare l’unità non viene salvato. Usa $button per cambiare importo o testo.';
  }

  @override
  String get nehirWriteError =>
      'Si è verificato un errore; la voce è stata annullata.';

  @override
  String get nehirSavedOk => 'Salvato.';

  @override
  String get nehirFutureMeasureNote =>
      'Nessuna voce in un giorno futuro, solo piani: una spesa o una misurazione reale non si salva in un giorno futuro. Scegli oggi o un giorno passato.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Verrà salvato il $target.';
  }

  @override
  String get nehirFixTitle => 'Correggi la voce';

  @override
  String get nehirAmountField => 'Importo / valore';

  @override
  String get nehirPickDate => 'Scegli la data';

  @override
  String get nehirSave => 'Salva';

  @override
  String get nehirInvalidAmount => 'Inserisci un numero valido.';

  @override
  String get nehirDetailTitle => 'Dettagli della voce';

  @override
  String get nehirDetailRaw => 'Testo originale';

  @override
  String get nehirDetailConfirmedAt => 'Confermato il';

  @override
  String get nehirDetailConfidence => 'Affidabilità';

  @override
  String get nehirDetailEdits => 'Cronologia delle correzioni';

  @override
  String get nehirDetailNoEdits => 'Nessuna correzione';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '1 registrazione',
      zero: 'nessuna registrazione',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Riprova tra circa $seconds secondi.',
      one: 'Riprova tra circa 1 secondo.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Riprova tra circa $minutes minuti.',
      one: 'Riprova tra circa 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Una domanda';

  @override
  String smartQuestionShift(String metric) {
    return 'Oggi «$metric» sembra diverso dal solito. In chat si può aggiungere una nota.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'Oggi non c\'è ancora nessuna registrazione di «$metric», mentre nella maggior parte dei giorni c\'è. In chat si può aggiungere.';
  }

  @override
  String get smartQuestionAnswer => 'Apri la chat';

  @override
  String get smartQuestionDismiss => 'Non ora';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric oggi';
  }

  @override
  String get guestMemoryTitle =>
      'Spostare la memoria dell\'area ospite nel tuo account?';

  @override
  String get guestMemoryWhat =>
      'Mentre usavi questo telefono senza accedere, LifeOS ha creato una memoria nell\'area ospite: note ricavate dalle tue voci, i collegamenti tra loro e informazioni e analisi su di te.';

  @override
  String guestMemoryCount(int count) {
    return 'Elementi che si possono spostare: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Elementi che restano nell\'area ospite, perché il tuo account ha già i propri per le stesse cose o la sua memoria è piena: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Destinazione: questo account';

  @override
  String guestMemoryToAccount(String account) {
    return 'Destinazione: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Se li sposti, apparterranno solo a questo account e lasceranno l\'area ospite. L\'operazione non si può annullare.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Se li tieni separati, non cambia nulla. Potrai spostarli più tardi nelle Impostazioni, in “$screen”.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'I dati sul denaro restano comunque nell\'area ospite. Le informazioni sul denaro presenti nella memoria si spostano con essa.';

  @override
  String get guestMemoryRecordsHere =>
      'Se nell\'area ospite c\'erano un profilo, un diario o dati sulla salute, appartengono già a questo account.';

  @override
  String get guestMemoryRecordsStay =>
      'Il profilo, il diario e i dati sulla salute dell\'area ospite restano nell\'area ospite.';

  @override
  String get guestMemoryKeep => 'Tieni separati';

  @override
  String get guestMemoryMove => 'Sposta nel mio account';

  @override
  String get guestMemoryMoved =>
      'La memoria dell\'area ospite ora è nel tuo account.';

  @override
  String get guestMemoryUnfinished =>
      'Lo spostamento non è ancora finito. LifeOS lo completerà da solo.';

  @override
  String get guestMemoryNotMoved =>
      'Non è stato spostato nulla. Puoi riprovare nelle Impostazioni.';

  @override
  String get guestMemoryCardTitle => 'Memoria nell\'area ospite';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price al mese';
  }

  @override
  String get pw2TermsRenewal =>
      'Si rinnova automaticamente ogni mese finché non annulli.';

  @override
  String get pw2TermsTrialEnd =>
      'Se lo store ti offre una prova gratuita, al termine diventa un abbonamento mensile a pagamento, a meno che tu non annulli in tempo: almeno 24 ore prima della fine su App Store, prima della fine su Google Play.';

  @override
  String get pw2TermsCancel =>
      'Puoi annullare in qualsiasi momento in Abbonamenti, su App Store o Google Play. Rimuovere l\'app non annulla l\'abbonamento.';

  @override
  String get pw2TermsImmediateStart =>
      'Con l\'acquisto chiedi che Premium inizi subito. Nei casi previsti dalla legge, potresti non poter più esercitare in seguito il diritto di recesso. Restano salvi i tuoi diritti inderogabili.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Fino a $count richieste di IA al giorno.';
  }

  @override
  String get rk1Title => 'Il tuo codice di recupero';

  @override
  String get rk1Why =>
      'Con questo codice puoi aprire i tuoi dati sincronizzati su un telefono nuovo, anche se non hai più quello vecchio.';

  @override
  String get rk1Keep =>
      'Scrivi il codice su carta e conservalo in un luogo diverso dal telefono. Va bene anche un gestore di password che tu possa aprire anche senza questo telefono.';

  @override
  String get rk1Avoid =>
      'Non fare screenshot, non conservare il codice in una nota su questo telefono e non inviarlo a nessuno. Nessuno del nostro team te lo chiederà mai.';

  @override
  String get rk1Lost =>
      'Se perdi il codice ma i tuoi dati si aprono ancora su uno dei tuoi telefoni, crea lì un nuovo codice. Se non hai più nemmeno un telefono così, nessuno può aprire i tuoi dati sincronizzati, nemmeno noi.';

  @override
  String get rk1Seen =>
      'Qualcuno potrebbe aver visto il tuo vecchio codice. Questo nuovo codice lo sostituisce: ciò che sincronizzi da ora in poi resta chiuso al vecchio codice. Per almeno una settimana, il vecchio codice insieme all\'accesso al tuo account apre ancora ciò che è stato sincronizzato prima di oggi, quindi tieni al sicuro il tuo accesso. Sugli altri tuoi telefoni viene effettuata la disconnessione e la sincronizzazione si ferma finché non li approvi di nuovo. I dati che qualcuno ha già copiato non possono essere ritirati.';

  @override
  String get rk1Confirm =>
      'Inserisci il codice ancora una volta, così possiamo verificare che tu lo abbia annotato correttamente.';

  @override
  String get rk1Invalid =>
      'Questo non sembra un codice di recupero. Controllalo e riprova.';

  @override
  String get rk1Newer =>
      'Questo codice è stato creato con una versione più recente di LifeOS. Aggiorna l\'app su questo telefono e riprova.';

  @override
  String get syncNeedsPairing =>
      'Il tuo account ha già dati cifrati. Per aprirli su questo telefono, approvalo da un telefono che si sincronizza già oppure inserisci il codice di recupero. Non è stato modificato né inviato nulla.';

  @override
  String get syncRootConflict =>
      'Questo telefono ha una chiave diversa da quella del tuo account. La sincronizzazione si è fermata perché nulla venga sovrascritto. I tuoi dati su questo telefono restano.';

  @override
  String get pairingCompareTitle => 'Aggiungere un nuovo telefono?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device” chiede di aprire i tuoi dati sincronizzati. Rispondi sì solo se quel telefono mostra lo stesso codice: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Questa richiesta è già stata usata. Ricomincia sul nuovo telefono.';

  @override
  String get pairingRefusedExpired =>
      'Questa richiesta è scaduta. Ricomincia sul nuovo telefono.';

  @override
  String get pairingRefusedChanged =>
      'Qualcosa in questa richiesta è cambiato, quindi non è stato condiviso nulla. Ricomincia sul nuovo telefono.';

  @override
  String get pairingRefusedForeign =>
      'Questa richiesta appartiene a un altro account.';

  @override
  String get pairingRefusedRepeated =>
      'Questo telefono ha già accesso ai tuoi dati sincronizzati.';

  @override
  String get pairingRefusedNotConfirmed =>
      'Non è stato condiviso nulla perché i codici non sono stati confermati.';

  @override
  String get aiSourceFieldAmount => 'Importo';

  @override
  String get aiSourceFieldCurrency => 'Valuta';

  @override
  String get aiSourceFieldUnit => 'Unità';

  @override
  String get aiSourceFieldType => 'Tipo';

  @override
  String get aiSourceFieldPerson => 'Persona';

  @override
  String get aiSourceFieldDay => 'Giorno';

  @override
  String get aiSourceFieldTime => 'Ora';

  @override
  String aiSourceNotInText(String field) {
    return '$field: non è nel tuo testo';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Conferma $field: $value';
  }

  @override
  String get aiSourceRefused =>
      'Non salvato: questa parte dà ordini all’assistente';

  @override
  String get routePlanNotSaved =>
      'Sembra un programma, quindi non è stato salvato nulla. Scrivilo di nuovo quando sarà successo.';

  @override
  String get routeNegationNotSaved =>
      'Hai detto che non è successo, quindi non è stato salvato nulla.';

  @override
  String get routeChangeAsk =>
      'Per cambiare una voce precedente, aprila e correggila o eliminala lì. Non è stato salvato nulla di nuovo.';

  @override
  String get routeQuestionOffline =>
      'Non posso rispondere alle domande mentre l\'IA è disattivata. Non è stato salvato nulla della domanda.';

  @override
  String get storyWorkoutCardio => 'Cardio';

  @override
  String get storyWorkoutStretch => 'Stretching';

  @override
  String get storyWorkoutStrength => 'Forza';

  @override
  String get storyWorkoutOther => 'Altro allenamento';

  @override
  String get storyMealBreakfast => 'Colazione';

  @override
  String get storyMealLunch => 'Pranzo';

  @override
  String get storyMealDinner => 'Cena';

  @override
  String get storyMealSnack => 'Spuntino';

  @override
  String get storyBodyWeight => 'Peso';

  @override
  String get storyBodyFat => 'Massa grassa';

  @override
  String get storyBodyWaist => 'Vita';

  @override
  String get storyBodyHips => 'Fianchi';

  @override
  String get storyBodyChest => 'Petto';

  @override
  String get storyBodyNeck => 'Collo';

  @override
  String get storyVitalsPulse => 'Battito';

  @override
  String get storyVitalsRestingPulse => 'Battito a riposo';

  @override
  String get storyVitalsPressure => 'Pressione sanguigna';

  @override
  String get srcStateNotConnected => 'Non collegato';

  @override
  String get srcStateReading => 'Lettura…';

  @override
  String get srcStateOk => 'Letto';

  @override
  String get srcStatePartial =>
      'Letto in parte: alcuni tipi non sono consentiti';

  @override
  String get srcStateRefused => 'Accesso rifiutato';

  @override
  String get srcStateRevoked => 'Accesso revocato';

  @override
  String get srcStateCancelled => 'Annullato';

  @override
  String get srcStateError => 'Impossibile leggere';

  @override
  String get srcStatePaused => 'In pausa';

  @override
  String get srcNeverRead => 'Non ancora letto';

  @override
  String srcLastRead(String time) {
    return 'Ultima lettura: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Nuovi $newCount · Già salvati $known · Da controllare $conflicts · Non letti $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Annullati da te: $count';
  }

  @override
  String get srcReadNow => 'Leggi ora';

  @override
  String get srcPause => 'Metti in pausa';

  @override
  String get srcForget => 'Dimentica';

  @override
  String get storyTrackerExists =>
      'Hai già una misurazione con questo nome. Non viene aggiunto nulla di nuovo.';

  @override
  String get storyTrackerUnitDiffers =>
      'La tua misurazione con questo nome usa un\'altra unità. Controlla l\'unità.';

  @override
  String get storyTrackerUnchecked =>
      'Non è stato possibile leggere le tue misurazioni ora, quindi questa non può ancora essere aggiunta.';

  @override
  String get storyTrackerLimit =>
      'Hai raggiunto il numero di misurazioni attive. Archiviane una per aggiungerne un\'altra.';

  @override
  String storyBubbleExample(String text) {
    return 'Esempio, non viene salvato nulla: $text';
  }

  @override
  String get storyBubbleClose => 'Chiudi suggerimento';

  @override
  String get storyOriginTitle => 'Dalle tue parole';

  @override
  String get storyOriginSaid => 'Con le tue parole';

  @override
  String get storyOriginFromSource => 'Da una fonte collegata';

  @override
  String get storyOriginInferred =>
      'Alcuni valori sono stati aggiunti dall\'app';

  @override
  String get storyOriginComputed => 'Creato dall\'app da altri elementi';

  @override
  String get storyOriginUnconfirmed => 'Salvato senza chiedere';

  @override
  String get storyRoutineStateDone => 'Fatto';

  @override
  String get storyRoutineStateSkipped => 'Saltato';

  @override
  String get storyRoutineFreqDaily => 'Ogni giorno';

  @override
  String get storyRoutineFreqWeekdays => 'Giorni feriali';

  @override
  String get storyRoutineFreqDays => 'Certi giorni';

  @override
  String get storyRoutineMinutesRange =>
      'I minuti devono essere un numero intero da 1 a 1440.';

  @override
  String get storyRoutineTimeNotATime => 'Non è un orario.';

  @override
  String get storyRoutineDaysAsked => 'Quali giorni?';

  @override
  String get storyRoutineWhich =>
      'Quale routine? Nessuna delle tue corrisponde a queste parole.';

  @override
  String get stripSave => 'Salva';

  @override
  String get stripDrop => 'Scarta';

  @override
  String get stripFix => 'Correggi';

  @override
  String get stripUndo => 'Annulla';

  @override
  String get stripSaveAgain => 'Salva di nuovo';

  @override
  String get stripSaved => 'Salvato';

  @override
  String get stripSavedWithoutAsking => 'Salvato senza chiedere';

  @override
  String get stripDropped => 'Scartato, nulla salvato';

  @override
  String get stripUndone => 'Annullato';

  @override
  String get stripRefused =>
      'Non salvato: questi valori vengono da istruzioni, non da ciò che hai detto.';

  @override
  String get stripFailed =>
      'Non ancora salvato. Riprova; non può essere salvato due volte.';

  @override
  String get stripAsked => 'non detto';

  @override
  String stripCheckField(String field) {
    return 'Controlla $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Altra lettura ($n di $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Già salvato: $summary';
  }

  @override
  String get stripKeepExisting => 'Tieni quello salvato';

  @override
  String get stripKeepBoth => 'Tienili entrambi';

  @override
  String get stripReplace => 'Sostituisci';

  @override
  String get stripCurrencyUnclear =>
      'La valuta non è chiara, quindi non è stato salvato.';

  @override
  String stripFromSource(String source) {
    return 'Da $source';
  }

  @override
  String get stripNoteDuplicate =>
      'Già salvato una volta; nulla di nuovo salvato.';

  @override
  String get stripNoteForeignOwner =>
      'Ora è aperto un altro account; nulla è cambiato.';

  @override
  String get stripNoteNoGate =>
      'Il salvataggio qui non è ancora pronto su questo telefono; nulla salvato.';

  @override
  String get stripNoteInterfered =>
      'Questa voce è cambiata dopo il salvataggio; nulla è stato annullato.';

  @override
  String get stripNoteExpired => 'È troppo tardi per annullare qui.';

  @override
  String get stripNoteRejected => 'Un valore non è valido; nulla salvato.';

  @override
  String get stripNoteNotUnderstood => 'Non capito; non è stato salvato nulla.';

  @override
  String get stripKindExpense => 'Spesa';

  @override
  String get stripKindMeasure => 'Misurazione';

  @override
  String get stripKindPerson => 'Persona';

  @override
  String get stripFieldPersonName => 'Nome';

  @override
  String get stripFieldPersonCard => 'Quale persona?';

  @override
  String get stripPersonNew => 'Una nuova persona';

  @override
  String get stripFieldAmount => 'Importo';

  @override
  String get stripFieldDay => 'Giorno';

  @override
  String get stripFieldTime => 'Ora';

  @override
  String get stripFieldValue => 'Valore';

  @override
  String get stripFieldNote => 'Nota';

  @override
  String get stripCurrency => 'Valuta';

  @override
  String get stripInvalid => 'Non è un valore valido.';

  @override
  String get stripFixCancel => 'Annulla';

  @override
  String get stripFixDone => 'Fatto';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Annullato: $n voci rimosse.',
      one: 'Annullato: 1 voce rimossa.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Invia di nuovo';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Questa nota potrebbe essere già salvata (l\'app si è chiusa durante il salvataggio): «$text». Controllala, poi inviala di nuovo o eliminala.';
  }

  @override
  String get stripKeepSeparately => 'Tieni separati';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Regola: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Movimenti salvati con queste parole: $matching. Già in questa categoria: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'In un\'altra categoria, lasciati così da controllare: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Solo i nuovi movimenti ricevono questa categoria; quelli salvati non cambiano.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Non ancora salvata: guarda prima l\'anteprima di questa regola.';

  @override
  String get storyFinanceRuleConflict =>
      'Queste parole vanno già in un\'altra categoria. Tieni prima una sola regola.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Indica un negozio o una parola della nota; non si crea una regola per tutti i movimenti.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Budget: $category · $amount al mese';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Viene salvato solo il limite; le tue spese sono contate dai tuoi movimenti.';

  @override
  String get storyBudgetMonthOnly =>
      'I budget sono mensili. Indica l\'importo del mese; nulla viene convertito al posto tuo.';

  @override
  String storyBudgetExists(String category) {
    return '$category ha già un budget. Sostituiscilo o tienilo; non ne viene creato un secondo.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Obiettivo di risparmio: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Salvato tra i tuoi obiettivi economici, non tra i tuoi obiettivi di vita.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Questo obiettivo è tenuto in $currency. Una modifica in un\'altra valuta non viene fatta e nulla viene convertito.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name ha già un obiettivo di risparmio. Sostituiscilo o tienilo; non ne viene creato un secondo.';
  }

  @override
  String get storyCategoryExists =>
      'Hai già una categoria con questo nome. Non viene aggiunto nulla di nuovo.';

  @override
  String get storyCategoryUnchecked =>
      'Non è stato possibile leggere le tue categorie ora, quindi questa non può ancora essere aggiunta.';

  @override
  String get storyCategoryLimit =>
      'Hai raggiunto il numero di categorie attive. Archiviane una per aggiungerne un\'altra.';

  @override
  String get storyPlanCategoryNotFound =>
      'Non hai nessuna categoria con questo nome. Un piano viene aggiunto solo a una categoria che hai già.';

  @override
  String get storyPlanUnchecked =>
      'Non è stato possibile leggere le tue categorie e i tuoi piani ora, quindi questo piano non può ancora essere aggiunto.';

  @override
  String get storyPlanExists =>
      'Hai già questo piano. Non viene aggiunto nulla di nuovo.';

  @override
  String get settingsDeleteNotDoneTitle =>
      'Eliminazione dell’account non confermata';

  @override
  String get settingsDeleteNotDoneBody =>
      'L’eliminazione sul nostro server non è riuscita o non è stata confermata. I tuoi dati su questo telefono non sono stati cancellati; sono state rimosse solo le chiavi che avevi inserito tu per servizi di dati esterni, quindi aggiungile di nuovo se le usi. Molto probabilmente anche il tuo account e i suoi dati sul nostro server sono ancora lì, a meno che il server non li avesse già eliminati in tutto o in parte prima che la connessione si interrompesse o arrivasse la sua risposta. Riprova più tardi. Se continua a non riuscire, scrivi all’assistenza.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'Non è stato possibile confermare l\'eliminazione. I tuoi dati su questo telefono restano: non viene cancellato nulla finché il nostro server non conferma l\'eliminazione, e l\'app lo chiede di nuovo al prossimo avvio, finché la sessione di questo account resta aperta. Riprova. Le chiavi che hai inserito tu per servizi di dati esterni potrebbero essere già state rimosse.';

  @override
  String get ageGateEraseGuestData => 'Cancella i miei dati su questo telefono';

  @override
  String get guestEraseDialogTitle => 'Cancella i dati su questo telefono';

  @override
  String get guestEraseDialogIntro =>
      'Non hai effettuato l\'accesso. Se hai un account, resta. Per eliminarlo, accedi prima. I tuoi dati sono solo su questo telefono. Se li cancelli:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• I tuoi dati nell\'app su questo telefono vengono cancellati, insieme alle chiavi che hai inserito tu per servizi di dati esterni.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• Anche i backup dell\'app su questo telefono potrebbero essere cancellati.';

  @override
  String get guestEraseButton => 'Cancella';

  @override
  String get guestErasedSnack =>
      'I tuoi dati su questo telefono sono stati cancellati.';

  @override
  String get guestEraseFailedSnack =>
      'La cancellazione non è stata completata. Parte dei dati potrebbe essere già stata rimossa. Riprova.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Ora è connesso un altro account, quindi l’eliminazione non è proseguita.';

  @override
  String get settingsDeleteStoppedBody =>
      'Il tuo account è stato eliminato dal nostro server. La cancellazione dei tuoi dati su questo telefono non è terminata; uno di essi potrebbe essere illeggibile. Prima riprova. Se si ferma di nuovo, puoi cancellare tutto ciò che l\'app ha su questo telefono.';

  @override
  String get settingsEraseEverythingButton =>
      'Cancella tutto su questo telefono';

  @override
  String get settingsEraseEverythingIntro =>
      'Tutto ciò che l\'app conserva su questo telefono viene cancellato e l\'app riparte dalla configurazione. Nient\'altro sul telefono viene toccato.';

  @override
  String get settingsEraseEverythingOthers =>
      '• Sono compresi l\'area ospite e i dati di altri account usati su questo telefono, se ce ne sono. I dati che si trovano solo su questo telefono non si possono recuperare.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Abbonamento: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Un rinnovo previsto, non un pagamento: non viene contato come spesa.';

  @override
  String storySubscriptionExists(String name) {
    return '$name è già salvato. Sostituisci importo e giorno o tienilo; non ne viene creato un secondo.';
  }

  @override
  String get storySubscriptionNoDay =>
      'Nessun giorno di addebito indicato; resta vuoto finché non lo inserisci.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Investimento: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'È l\'importo che hai indicato. LifeOS non cerca alcun prezzo di mercato.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Il tuo portafoglio è tenuto in $currency. Indica l\'importo in $currency; nulla viene convertito.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name è già nel tuo portafoglio. Sostituisci ciò che hai indicato o mantienilo; non ne viene creato un secondo.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Nuovo oggetto: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Garanzia di $name fino al $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Promemoria per $name: $due';
  }

  @override
  String get storyAssetChooseThing =>
      'Quale dei tuoi oggetti è? Non viene salvato nulla finché non ne scegli uno.';

  @override
  String get storyAssetNoThing =>
      'Nessuno dei tuoi oggetti corrisponde. Aggiungi prima l\'oggetto; non è stato salvato nulla.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name ha già questo promemoria. Sostituisci la data o mantienila; non ne viene creato un secondo.';
  }

  @override
  String get storyStudyTypeCourse => 'Corso';

  @override
  String get storyStudyTypeBook => 'Libro';

  @override
  String get storyStudyNameTooLong =>
      'Questo nome è troppo lungo. Usa al massimo 80 caratteri.';

  @override
  String get srcErrSignRule =>
      'Scegli come questo estratto mostra il denaro in uscita: con un meno o con un più.';

  @override
  String get srcErrCurrency => 'Scegli la valuta di questo estratto.';

  @override
  String get srcErrEncrypted =>
      'Questo file è protetto da password. Non è stato letto nulla.';

  @override
  String get srcErrNotStatement =>
      'Questo file non può essere letto come estratto. Non è cambiato nulla.';

  @override
  String get srcErrNoTextPdf =>
      'Questo PDF non contiene testo, sembra una scansione. Non è stato letto nulla.';

  @override
  String get srcErrTooLarge =>
      'Questo file è troppo grande. Non è stato letto nulla.';

  @override
  String get srcErrAccount =>
      'Scegli il conto a cui appartiene questo estratto.';

  @override
  String get srcErrDateOrder =>
      'Scegli come sono scritte le date di questo estratto: prima il giorno o prima il mese.';

  @override
  String get storyTaskStateOpen => 'Da fare';

  @override
  String get storyTaskStateDone => 'Fatto';

  @override
  String get storyTaskDayPast =>
      'Questo giorno è precedente a quello in cui l\'hai scritto. Scegli quel giorno o uno successivo.';

  @override
  String get storyTaskDayWeek =>
      'Questo giorno non è nella settimana indicata. Scegli un giorno di quella settimana.';

  @override
  String get storyTaskCloseOnly =>
      'Viene salvato solo se completa una delle tue attività aperte.';

  @override
  String get recordsPdfButton => 'Crea PDF leggibile';

  @override
  String get recordsPdfHint =>
      'Oppure ottieni tutte le tue registrazioni in un unico PDF da leggere o stampare: raggruppate per tipo e giorno, gratis e non cifrato.';

  @override
  String get recordsPdfExportRow =>
      'PDF leggibile di tutte le mie registrazioni (gratis)';

  @override
  String get recordsPdfTitle => 'Le mie registrazioni';

  @override
  String get recordsPdfFileIntro =>
      'Questo file contiene le tue registrazioni di LifeOS. Non è cifrato: conservalo in un luogo sicuro.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Creato il $date';
  }

  @override
  String get recordsPdfContents => 'Indice';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '$count registrazione',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'Profilo';

  @override
  String get recordsPdfGroupToday => 'Giorni, note e riepiloghi';

  @override
  String get recordsPdfGroupRoutines => 'Routine e abitudini';

  @override
  String get recordsPdfGroupGoals => 'Obiettivi';

  @override
  String get recordsPdfGroupHealth => 'Salute';

  @override
  String get recordsPdfGroupNutrition => 'Alimentazione';

  @override
  String get recordsPdfGroupEducation => 'Apprendimento';

  @override
  String get recordsPdfGroupFinance => 'Denaro';

  @override
  String get recordsPdfGroupBelongings => 'Beni e veicoli';

  @override
  String get recordsPdfGroupMemory => 'Memoria';

  @override
  String get recordsPdfGroupRecords => 'Registrazioni';

  @override
  String get recordsPdfGroupSettings => 'Impostazioni';

  @override
  String get recordsPdfGroupHistory => 'Cronologia e copie conservate';

  @override
  String get recordsPdfGroupOther => 'Altre registrazioni';

  @override
  String get recordsPdfNoDate => 'Senza data';

  @override
  String get recordsPdfDeleted => 'Eliminato';

  @override
  String get recordsPdfNotInFile => 'non presente in questo file';

  @override
  String get recordsPdfBinary => 'contenuto di file (nell\'esportazione ZIP)';

  @override
  String get recordsPdfUnreadableValue =>
      'non leggibile (nell\'esportazione ZIP)';

  @override
  String get recordsPdfUnmapped =>
      'Questi tipi non hanno ancora un posto; le loro registrazioni sono in \"Altre registrazioni\":';

  @override
  String get recordsPdfIncomplete =>
      'Questi tipi non sono stati letti e non sono in questo file:';

  @override
  String get recordsPdfYes => 'sì';

  @override
  String get recordsPdfNo => 'no';

  @override
  String get recordsPdfScriptNote =>
      'Alcuni testi usano una scrittura che questo PDF non può disegnare. L\'esportazione ZIP leggibile li contiene esattamente.';

  @override
  String searchTabRecords(int count) {
    return 'Cronologia ($count)';
  }

  @override
  String get searchReadyTitle => 'Viste pronte';

  @override
  String get searchReadyWeek => 'Ultimi 7 giorni';

  @override
  String get searchReadyMoney => 'Finanze, ultimi 30 giorni';

  @override
  String get searchReadyHealth => 'Salute, ultimi 7 giorni';

  @override
  String get searchRecordGone =>
      'Questa registrazione non può più essere mostrata.';

  @override
  String get searchRecordRelated => 'Registrazioni correlate';

  @override
  String get searchRecordOpenPlace => 'Apri dove è salvato';

  @override
  String searchAnswerTotal(String amount) {
    return 'Totale di queste registrazioni: $amount';
  }

  @override
  String get storyHistoryOpen => 'Salvato dalle tue parole';

  @override
  String get storyHistoryTitle => 'Salvato dalle tue parole';

  @override
  String get storyHistoryEmpty =>
      'Non è ancora stato salvato nulla dalle tue parole.';

  @override
  String get storyHistorySaved => 'Salvato';

  @override
  String get storyHistoryChanged => 'Corretto';

  @override
  String get storyHistoryDeleted => 'Eliminato';

  @override
  String get storyHistoryCorrect => 'Correggi';

  @override
  String get storyHistoryDeleteAsk =>
      'Eliminare questa registrazione? Puoi annullare subito dopo.';

  @override
  String get storyHistoryDone => 'Fatto';

  @override
  String get storyHistoryNotDone =>
      'Non è stato possibile modificarlo. Non è stato salvato nulla.';

  @override
  String get storyHistoryUndoLate =>
      'Nel frattempo è stato modificato di nuovo. Non è stato annullato nulla.';

  @override
  String get storyHistoryAmount => 'Importo';

  @override
  String get storyHistoryNote => 'Nota';

  @override
  String get storyHistoryWords => 'Oppure scrivi la correzione';

  @override
  String get storyHistoryValueOther => 'È salvato un altro dettaglio';

  @override
  String get sickDayMark => 'Oggi sto male';

  @override
  String get sickDayMarked => 'Hai segnato oggi come giorno di malattia.';

  @override
  String get sickDayUnmark => 'Togli il segno';

  @override
  String get sickDayAsk =>
      'Vuoi rimandare qualcosa? Senza la tua risposta non si sposta nulla.';

  @override
  String get sickDayHow =>
      'Le attività e i programmi passano a domani. Le routine si saltano solo oggi.';

  @override
  String get sickDayPutOff => 'Rimanda gli elementi scelti';

  @override
  String get sickDayKeep => 'Lascia tutto così';

  @override
  String sickDayCount(int count) {
    return 'Rimandati oggi: $count';
  }

  @override
  String get sickDayNotAll =>
      'Non è stato possibile rimandare tutto. Il resto è ancora qui.';

  @override
  String get storyTasksOpen => 'Da fare';

  @override
  String get storyTasksDone => 'Fatto oggi';

  @override
  String get storyTasksLater => 'Più avanti';

  @override
  String get assistantSaveSettingTitle => 'Siri può salvare';

  @override
  String get assistantSaveSettingSub =>
      'Quello che dici a Siri va nella casella della chat. Niente viene salvato senza il tuo sì.';

  @override
  String get assistantMemorySettingTitle =>
      'Siri può interrogare la tua memoria';

  @override
  String get assistantMemorySettingSub =>
      'Apre l\'app con la tua domanda. Le risposte arrivano solo dai tuoi dati, con le fonti, e mai a telefono bloccato.';

  @override
  String get periodAiAsk => 'Lascia che l\'IA scelga i punti salienti';

  @override
  String get periodAiLabel =>
      'Scelto dall\'IA · ogni numero calcolato dalle tue registrazioni';

  @override
  String get periodAiNothing =>
      'Qui non c\'è nulla da mostrare con la sua prova.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, numero di registrazioni: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: $value in totale';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: $value in media';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: minimo $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: massimo $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '1 registrazione',
    );
    return 'Fonti: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'Movimenti';

  @override
  String get lifeTextFinUpcomingTitle => 'Prossimi pagamenti';

  @override
  String get lifeTextFinTxDetailTitle => 'Movimento';

  @override
  String get lifeTextFinLoadError => 'Impossibile caricare.';

  @override
  String get lifeTextFinSectionsLabel => 'Sezioni';

  @override
  String get lifeTextFinRulesRow => 'Regole delle categorie';

  @override
  String get lifeTextFinCashflowRow => 'Flusso di cassa';

  @override
  String get lifeTextFinRemaining => 'Rimanente';

  @override
  String get lifeTextFinOver => 'Superato';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · rimanente';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'Il mese scorso, stesso giorno';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ $amount in meno rispetto al mese scorso finora';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ $amount in più rispetto al mese scorso finora';
  }

  @override
  String get lifeTextFinNoMonthActivity =>
      'Ancora nessuna attività questo mese.';

  @override
  String get lifeTextFinDueTitle => 'In scadenza ora';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title è stato registrato.';
  }

  @override
  String get lifeTextFinGoalsSection => 'Obiettivi di risparmio e investimento';

  @override
  String get lifeTextFinNoGoals => 'Ancora nessun obiettivo.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'Mese scorso · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'Riflessione del weekend';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'Questa settimana hai speso $total; la quota maggiore è andata a $top.';
  }

  @override
  String get lifeTextFinYesterday => 'Ieri';

  @override
  String get lifeTextFinNoTxToday => 'Ancora nessun movimento oggi.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'Prossimi pagamenti · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => 'Nessun pagamento in arrivo questo mese.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · pagamenti rimasti';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pagamenti',
      one: '1 pagamento',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'In scadenza';

  @override
  String get lifeTextFinNoPayments => 'Ancora nessun pagamento.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'Entrate $income · restano $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'Ancora nessun movimento questo mese.';

  @override
  String get lifeTextFinBudgetImpact => 'Effetto sul budget';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'Restano $amount questo mese';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return 'Superato di $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return 'Budget di $month';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return 'su $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct% speso · giorno $day del mese ($dayPct%)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat supera il budget di $amount.';
  }

  @override
  String get lifeTextFinNoBudgets => 'Ancora nessun budget.';

  @override
  String get lifeTextFinMethodFlat => 'Limiti fissi';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'Metodo di budget';

  @override
  String get lifeTextFinNoIncomeNote =>
      'Nessuna entrata registrata questo mese; non si può calcolare un obiettivo.';

  @override
  String get lifeTextFinAllAssigned => 'Tutte le entrate sono assegnate.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'Non assegnato: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'Assegnato in eccesso di $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct% · $amount in più';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct%';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 's$n';
  }

  @override
  String get lifeTextFinTopMerchants => 'Principali';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n acquisti',
      one: '1 acquisto',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return 'Grafico della spesa settimanale: $cat';
  }

  @override
  String get lifeTextFinNoCategoryTx =>
      'Nessun movimento in questa categoria questo mese.';

  @override
  String get lifeTextFinTotalGoalProgress =>
      'Avanzamento totale degli obiettivi';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Media di $n obiettivi',
      one: 'Media di 1 obiettivo',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'Obiettivo raggiunto.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'Con questo ritmo, completato intorno a $when';
  }

  @override
  String get lifeTextFinEtaNone => 'Nessun versamento mensile; nessuna stima.';

  @override
  String get lifeTextFinEstimatedEnd => 'Fine stimata';

  @override
  String get lifeTextFinTargetDate => 'Data obiettivo';

  @override
  String get lifeTextFinNeededPerMonth =>
      'Necessario al mese per rispettare la data';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n beni',
      one: '1 bene',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'Allocazione';

  @override
  String get lifeTextFinHoldings => 'Posizioni';

  @override
  String get lifeTextFinNoAssets => 'Ancora nessun bene.';

  @override
  String get lifeTextFinShare => 'Quota del portafoglio';

  @override
  String get lifeTextFinQuantity => 'Quantità';

  @override
  String get lifeTextFinAvgCost => 'Costo medio';

  @override
  String get lifeTextFinTotalCost => 'Costo totale';

  @override
  String get lifeTextFinVsCost => 'Rispetto al costo';

  @override
  String get lifeTextFinPricesDelayed => 'I prezzi possono essere in ritardo.';

  @override
  String get lifeTextFinValuesUserEntered =>
      'I valori si basano su quanto hai inserito.';

  @override
  String get lifeTextFinMonthlyTotal => 'Totale mensile (circa)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n abbonamenti · ≈ $yearly all\'anno',
      one: '1 abbonamento · ≈ $yearly all\'anno',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'Ancora nessun abbonamento.';

  @override
  String get lifeTextFinDueBadge => 'In scadenza';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'prossimo: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/mese';

  @override
  String get lifeTextFinPerYear => '/anno';

  @override
  String get lifeTextFinanceRecordTitle => 'Voce finanziaria';

  @override
  String get lifeTextFinanceRecordTag => 'Come aggiungere';

  @override
  String get lifeTextFinanceRecordHow =>
      'Scrivi la tua spesa o entrata in chat, ad esempio «Speso 640 per la spesa». Puoi aggiungere la foto dello scontrino con il pulsante + nella chat.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'Voci non completate';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'Una voce precedente potrebbe essere incompleta. Continua per completarla.';

  @override
  String get lifeTextFinanceRecordResume => 'Completa la voce';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'Regole delle categorie';

  @override
  String get lifeTextFinanceRulesIntro =>
      'Quando un movimento corrisponde a una regola, finisce automaticamente in quella categoria. Le regole vengono controllate in ordine; vince la prima che corrisponde.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active regole su $total sono attive',
      one: '$active regola su 1 è attiva',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'Ancora nessuna regola.';

  @override
  String get lifeTextFinanceRulesOpContains => 'contiene';

  @override
  String get lifeTextFinanceRulesOpEquals => 'è uguale a';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'inizia con';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'rimuove la categoria';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'priorità $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'Flusso di cassa';

  @override
  String get lifeTextCashflowBeta => 'Prova';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'Uscite settimanali';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'sett. $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'Grafico a colonne delle uscite settimanali previste. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'Le uscite previste sono più alte nella settimana $week: $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'I tuoi beni';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n attività in arrivo',
      one: '1 attività in arrivo',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'Nessuna attività in arrivo';

  @override
  String get lifeTextAssetsEmptyNeutral => 'Ancora nessun bene.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n attività',
      one: '1 attività',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'Acquistato';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'Costo di acquisto';

  @override
  String get lifeTextAssetsKvWarranty => 'Fine della garanzia';

  @override
  String get lifeTextAssetsKvSerial => 'N. di serie';

  @override
  String get lifeTextAssetsKvMileage => 'Chilometraggio';

  @override
  String get lifeTextAssetsInFinance => 'Registrato in Finanze';

  @override
  String get lifeTextAssetsNotFound => 'Bene non trovato.';

  @override
  String get lifeTextAssetsGateTitle => 'Aggiungere e modificare i beni';

  @override
  String get lifeTextAssetsGateBody =>
      'In questa schermata i beni non si aggiungono né si modificano. Qui li vedi; se hai una domanda, chiedi in chat.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'Allineamento giornaliero · oggi';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'Voci di oggi';

  @override
  String get lifeTextLifeCenterEntriesEmpty => 'Nessuna voce per oggi.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n voci',
      one: '1 voce',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n risultati',
      one: '1 risultato',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'Come vengono organizzati i tuoi dati.';

  @override
  String get lifeTextCatEmpty => 'Ancora nessuna categoria.';

  @override
  String get lifeTextCatNoMatch => 'Nessuna categoria corrispondente.';

  @override
  String get lifeTextCatLoadFailed => 'Impossibile caricare le categorie.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categorie',
      one: '1 categoria',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'Categoria non trovata.';

  @override
  String get lifeTextCatDelete => 'Elimina categoria';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d g';
  }

  @override
  String get lifeTextArchivedIntro =>
      'Le categorie archiviate sono nascoste; i loro dati passati restano.';

  @override
  String get lifeTextArchivedEmpty => 'Nessuna categoria archiviata.';

  @override
  String get lifeTextTrkIntro => 'Cosa monitori e i tuoi obiettivi.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'Fissati · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'Opzioni';

  @override
  String get lifeTextTrkDeletedTitle => 'Voci eliminate';

  @override
  String get lifeTextTrkDeletedEmpty => 'Nessuna voce eliminata.';

  @override
  String get lifeTextTrkTarget => 'Obiettivo';

  @override
  String get lifeTextTrkLoadFailed => 'Impossibile caricare le voci.';

  @override
  String get lifeTextEduWeekLabel => 'Questa settimana · studio';

  @override
  String get lifeTextEduWeekChartLabel =>
      'Ultimi 7 giorni · minuti di studio al giorno';

  @override
  String get lifeTextEduWeekHint =>
      'Il totale settimanale e la ripartizione per giorno si costruiscono qui man mano che registri lo studio.';

  @override
  String get lifeTextEduTodayTitle => 'Studio di oggi';

  @override
  String get lifeTextEduTodayEmpty => 'Nessuno studio registrato oggi.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'Totale di oggi: $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'Strumenti di studio';

  @override
  String get lifeTextEduNavPlan => 'Piano settimanale';

  @override
  String get lifeTextEduNavAnalytics => 'Analisi';

  @override
  String get lifeTextEduLoadError => 'Impossibile caricare i dati.';

  @override
  String get lifeTextEduCoursesEmpty => 'Ancora nessun corso.';

  @override
  String get lifeTextEduBooksEmpty => 'Ancora nessun libro.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In corso · $n corsi',
      one: 'In corso · 1 corso',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In lettura · $n libri',
      one: 'In lettura · 1 libro',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'Corso online';

  @override
  String get lifeTextEduTypeSelfStudy => 'Studio autonomo';

  @override
  String get lifeTextEduFocusNoCourses =>
      'Non c\'è ancora una materia a cui registrare il tempo di concentrazione. Aggiungi in chat una registrazione di studio con il nome di una materia e potrai sceglierla qui.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$done round su $total completati';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'Piano settimanale';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Studio pianificato in $n corsi',
      one: 'Studio pianificato in 1 corso',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty =>
      'Non c\'è nessun piano settimanale salvato.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '$done studiato su $planned pianificato';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done studiato · nessun piano per la settimana';
  }

  @override
  String get lifeTextEduReviewStudied => 'Studiato';

  @override
  String get lifeTextEduReviewSubjects => 'Per materia';

  @override
  String get lifeTextEduReviewEmpty =>
      'Nessuno studio registrato questa settimana.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ Obiettivo raggiunto';

  @override
  String get lifeTextEduSubjectLow => '↓ Meno della metà dell\'obiettivo';

  @override
  String get lifeTextEduSubjectOnTrack => '→ In linea';

  @override
  String get lifeTextEduAnalyticsTitle => 'Analisi dello studio';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'Ultimi 30 giorni · studio';

  @override
  String get lifeTextEduAnalyticsByWeekday =>
      'Media per giorno della settimana (minuti)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'Media dei minuti di studio per giorno della settimana. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'Il giorno in cui studi di più è $day, circa $minutes min al giorno.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'Ripartizione per materia';

  @override
  String get lifeTextEduAnalyticsEmpty =>
      'Nessuno studio registrato negli ultimi 30 giorni.';

  @override
  String get lifeTextEduHistoryHeatmap => 'Mappa della costanza';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'Hai studiato in $days degli ultimi 90 giorni; giorno più intenso: $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'Ultime settimane';

  @override
  String get lifeTextEduHistoryRecentDays => 'Ultimi giorni di studio';

  @override
  String get lifeTextEduHistoryYesterday => 'Ieri';

  @override
  String get lifeTextEduHistoryEmpty => 'Ancora nessuno studio registrato.';

  @override
  String get lifeTextEduRoutineTitle => 'Routine settimanale';

  @override
  String get lifeTextEduRoutineNone => 'Nessuna routine settimanale salvata.';

  @override
  String get lifeTextEduRoutineDayEmpty => 'Nessun blocco per questo giorno.';

  @override
  String get lifeTextStudyChatAdd =>
      'Aggiungi una registrazione di studio in chat';

  @override
  String get lifeTextProgramDaysSection => 'Giorni';

  @override
  String get lifeTextProgramLoadFailed => 'Impossibile caricare il programma.';

  @override
  String get lifeTextProgramNoneTitle => 'Ancora nessun programma';

  @override
  String get lifeTextProgramNoneNote => 'Nessun programma disponibile.';

  @override
  String get lifeTextProgramChatNote =>
      'Puoi fare domande sui programmi in chat.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'Giorno $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total giorni completati',
      one: '$done/1 giorno completato',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'Giorno $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'Settimana $week · La tua lettera';
  }

  @override
  String get lifeTextProgramStart => 'Avvia il programma';

  @override
  String get lifeTextProgramStartedTag => 'Avviato';

  @override
  String get lifeTextProgramAbandon => 'Lascia il programma';

  @override
  String get lifeTextProgramTodayDone => 'Oggi è fatto';

  @override
  String get lifeTextProgramFinishedTag => 'Concluso';

  @override
  String get lifeTextProgramStatusPending => 'in attesa';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '«$name» è stato avviato.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '«$name» è stato ripreso.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '«$name» è in pausa. Puoi riprenderlo quando vuoi.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '«$name» è stato riavviato.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '«$name» è stato interrotto.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'Giorno $day completato.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Giorno $day completato · $count routine aggiunte.',
      one: 'Giorno $day completato · 1 routine aggiunta.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'Lasciare il programma?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '«$name» verrà interrotto. I tuoi progressi restano e puoi ricominciare.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'Lascia';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '«$name» è in pausa. Quando riprendi, continua da dove eri rimasto.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'Il programma è finito. Puoi fare domande in chat.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed giorni saltati',
      one: '1 giorno saltato',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n obiettivi',
      one: '1 obiettivo',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly al mese';
  }

  @override
  String get lifeTextAssetsNearestToday => 'Il più vicino è oggi';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Il più vicino tra $days giorni',
      one: 'Il più vicino tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'Vedi tutto';

  @override
  String get lifeTextFinTypeTransfer => 'Trasferimento';

  @override
  String get lifeTextFinMethodZero => 'Base zero';

  @override
  String get lifeTextFinanceRecordRetry => 'Riprova';

  @override
  String get lifeTextFinanceRulesOn => 'Attiva';

  @override
  String get lifeTextAssetsDetailInfo => 'Dettagli';

  @override
  String get lifeTextCatStateArchived => 'Archiviato';

  @override
  String get lifeTextCatEntryCount => 'Numero di voci';

  @override
  String get lifeTextTrkArchived => 'Archiviato';

  @override
  String get lifeTextTrkEmptyArchived => 'Nessuna misurazione archiviata.';

  @override
  String get lifeTextTrkNoTarget => 'Nessun obiettivo';

  @override
  String get lifeTextEduRetry => 'Riprova';

  @override
  String get lifeTextEduOngoing => 'In corso';

  @override
  String get lifeTextEduFinished => 'Completati';

  @override
  String get lifeTextEduPlanCoursesLabel => 'Corsi';

  @override
  String get lifeTextEduReviewPlanned => 'Pianificato';

  @override
  String get lifeTextEduAnalyticsStreak => 'Serie';

  @override
  String get lifeTextProgramActiveSection => 'In corso';

  @override
  String get crisisBodyOfficial =>
      'Grazie per averlo scritto. LifeOS non può aiutare in un\'emergenza e questo testo non è stato inviato all\'IA. Se sei in pericolo immediato, chiama il numero di emergenza locale.';

  @override
  String get crisisNoCheckedLine =>
      'Qui non abbiamo una linea di aiuto verificata per il tuo paese. Il numero di emergenza locale aiuta in qualsiasi momento.';

  @override
  String crisisCallLine(String name, String number) {
    return 'Chiama $name: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'Fonte: $host, letta il $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'Numero di emergenza: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'Media: $value · registrazioni: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'Minimo: $low · massimo: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'Totale: $value';
  }

  @override
  String get searchHealthNote =>
      'Solo le tue registrazioni, sommate. Non è una valutazione medica.';

  @override
  String crisisLinesCountry(String country) {
    return 'Questi numeri valgono per il paese in cui sembra trovarsi questo telefono ($country), in base alla rete mobile o al fuso orario. Se ti trovi altrove, chiama il numero di emergenza del posto.';
  }

  @override
  String get imageTextEntry => 'Leggi il testo da una foto';

  @override
  String get imageTextTitle => 'Testo da una foto';

  @override
  String get imageTextIntro =>
      'La foto viene letta su questo telefono. Non viene inviata da nessuna parte e viene eliminata quando esci da questa schermata. Nulla viene salvato finché non invii tu il testo.';

  @override
  String get imageTextUnavailable =>
      'Questo telefono non può ancora leggere il testo di una foto. Puoi digitare il testo.';

  @override
  String get imageTextLatinOnly =>
      'Su questo telefono si leggono solo le lettere latine (A, B, C). Le altre scritture possono dare lettere sbagliate.';

  @override
  String get imageTextOtherLetters =>
      'Su questo telefono da una foto si possono leggere solo le lettere latine (A, B, C), non le lettere della tua lingua. Puoi digitare il testo.';

  @override
  String get imageTextFromGallery => 'Scegli una foto';

  @override
  String get imageTextFromCamera => 'Scatta una foto';

  @override
  String get imageTextCropHint =>
      'Trascina sulla foto per leggerne solo una parte.';

  @override
  String get imageTextReadPart => 'Leggi questa parte';

  @override
  String get imageTextWholePhoto => 'Foto intera';

  @override
  String get imageTextNothingFound =>
      'Nessun testo trovato qui. Prova un\'altra parte o un\'altra foto.';

  @override
  String get imageTextFailed =>
      'Non è stato possibile leggere questa foto. Provane un\'altra.';

  @override
  String get imageTextCheckFigures =>
      'Controlla le righe segnate: gli errori di lettura sono quasi sempre nei numeri. Puoi correggere ogni riga.';

  @override
  String get imageTextUse => 'Usa questo testo';

  @override
  String get srcImportTitle => 'Importa da un\'altra app';

  @override
  String get srcImportAsk => 'Da quale app viene questo file?';

  @override
  String get srcImportAskOther => 'Nessuna di queste';

  @override
  String get srcImportHabits =>
      'A quale delle tue routine corrisponde ogni abitudine? Un\'abitudine senza routine non viene importata.';

  @override
  String get srcImportMoods =>
      'Quale umore è ciascuna di queste etichette? Un\'etichetta senza umore non viene importata.';

  @override
  String get srcImportSkip => 'Non importare';

  @override
  String get srcImportShowPreview => 'Mostra l\'anteprima';

  @override
  String get srcImportPreviewNote =>
      'Non viene salvato nulla finché non dici sì.';

  @override
  String srcImportToAdd(int count) {
    return 'Da aggiungere: $count';
  }

  @override
  String srcImportKnown(int count) {
    return 'Già presenti: $count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'Forse già presenti, lasciati come sono: $count';
  }

  @override
  String srcImportAttachments(int count) {
    return 'Allegati contati, non importati: $count';
  }

  @override
  String srcImportRefused(int count) {
    return 'Non presi: $count';
  }

  @override
  String srcImportSave(int count) {
    return 'Sì, salva ($count)';
  }

  @override
  String get srcImportNothingNew => 'Niente di nuovo da aggiungere.';

  @override
  String srcImportSaved(int count) {
    return 'Salvati: $count';
  }

  @override
  String get srcImportUndo => 'Annulla tutta questa importazione';

  @override
  String srcImportUndone(int count) {
    return 'Annullati: $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return 'Modificati dopo l\'importazione, quindi tenuti: $count';
  }

  @override
  String get srcImportOtherOwner =>
      'L\'account è cambiato. Non è stato salvato nulla.';

  @override
  String get srcImportFileError =>
      'Impossibile leggere questo file. Non è stato salvato nulla.';

  @override
  String get srcImportTooLarge =>
      'Questo file è troppo grande da importare. Non è stato salvato nulla.';

  @override
  String get srcImportReasonDate => 'data illeggibile';

  @override
  String get srcImportReasonMood => 'umore sconosciuto';

  @override
  String get srcImportReasonValue => 'valore sconosciuto';

  @override
  String get srcImportReasonPeriod => 'data fuori dall\'intervallo importabile';

  @override
  String get srcImportReasonNoTarget =>
      'nessun posto dove salvarlo (nessuna routine scelta o nessun testo)';

  @override
  String get srcImportReasonEarlierMood =>
      'un umore precedente dello stesso giorno';

  @override
  String get srcImportReasonNotMarked => 'compilato dall\'app, non da te';

  @override
  String get srcImportReasonMissed => 'segnato come mancato';

  @override
  String get srcImportReasonOther => 'non in una forma leggibile';

  @override
  String get srcImportReasonSameDay => 'un altro segno dello stesso giorno';

  @override
  String srcImportNotSaved(int count) {
    return 'Non salvati: $count';
  }

  @override
  String get srcImportSaveStopped =>
      'Il salvataggio si è fermato per un errore. Ciò che è salvato resta; riapri il file per vederlo.';

  @override
  String get srcImportUndoStopped =>
      'L\'annullamento si è fermato per un errore. Riprova.';

  @override
  String get srcImportUndoOtherOwner =>
      'L\'account è cambiato. Non è stato annullato nulla.';

  @override
  String get srcImportNothingUndone => 'Non c\'era nulla da annullare.';

  @override
  String srcImportUndoOpen(int count) {
    return 'Non ancora annullati: $count. Riprova ad annullare.';
  }

  @override
  String get srcStatementName => 'Estratto conto bancario o della carta';

  @override
  String get srcStatementAccount => 'Nome del conto';

  @override
  String get srcStatementAccountHint =>
      'Usa sempre lo stesso nome per questo conto, così i suoi movimenti vengono riconosciuti in ogni file.';

  @override
  String get srcStatementSignMinus => 'Le uscite hanno il meno';

  @override
  String get srcStatementSignPlus => 'Le uscite hanno il più o nessun segno';

  @override
  String get srcStatementSignAllIn => 'Nessuna uscita, sono tutte entrate';

  @override
  String get srcStatementDayFirst => 'Prima il giorno';

  @override
  String get srcStatementMonthFirst => 'Prima il mese';

  @override
  String get srcStatementDecimal => 'Come scrive i decimali questo file?';

  @override
  String srcStatementTotals(String income, String expense) {
    return 'Entrate: $income · Uscite: $expense';
  }

  @override
  String get srcStatementCheck =>
      'Controlla importi e segni prima di dire di sì.';

  @override
  String get srcStatementMaybe =>
      'Questi potrebbero essere già tra i tuoi dati. Quello salvato resta; scegli «Tienili entrambi» solo se è un altro movimento.';

  @override
  String get srcImportReasonCurrency =>
      'in una valuta diversa dal tuo profilo finanziario';

  @override
  String get srcImportReasonTransfer => 'un trasferimento tra i tuoi conti';

  @override
  String get srcMonarchNote =>
      'I trasferimenti tra i tuoi conti vengono esclusi quando hanno i nomi di categoria inglesi di Monarch.';

  @override
  String get affordTitle => 'Posso permettermelo?';

  @override
  String get affordIntro =>
      'I tuoi movimenti di denaro degli ultimi tre mesi completi, accanto al prezzo che scrivi. Non è una consulenza finanziaria; decidi tu.';

  @override
  String get affordPriceLabel => 'Prezzo';

  @override
  String affordPriceLine(String price) {
    return 'Il prezzo che hai scritto: $price';
  }

  @override
  String get affordPriceInvalid => 'Scrivi un importo, come 120 o 120,50.';

  @override
  String get affordMoneyIn => 'Entrate';

  @override
  String get affordMoneyOut => 'Uscite';

  @override
  String get affordNoRecords => 'nessun movimento';

  @override
  String get affordNothing =>
      'I tuoi dati non contengono movimenti di denaro degli ultimi tre mesi completi da mostrare, oppure l\'area finanze è disattivata.';

  @override
  String get weeklySupportTitle => 'Ciò che segui, settimana per settimana';

  @override
  String get weeklySupportIntro =>
      'Per ogni cosa che hai scelto, i tuoi dati delle ultime due settimane complete affiancati. Nessun obiettivo, nessun consiglio; decidi tu cosa fare.';

  @override
  String get weeklySupportNoneChosen =>
      'Scegli cosa vuoi seguire ogni settimana.';

  @override
  String get weeklySupportNothing =>
      'Nessun dato da mostrare in questa settimana.';

  @override
  String get weeklySupportChoose => 'Scegli cosa seguire';

  @override
  String get experimentTitle => 'Il tuo esperimento personale';

  @override
  String get experimentIntro =>
      'Scegli una cosa che registri e una che misuri. L\'app mette i giorni con la prima accanto agli altri giorni, solo dai tuoi dati e su questo telefono.';

  @override
  String get experimentStart => 'Avvia un esperimento';

  @override
  String get experimentConditionLabel => 'Giorni con';

  @override
  String get experimentOutcomeLabel => 'Guarda';

  @override
  String get experimentConsent =>
      'Da oggi l\'app legge i tuoi dati sulla salute su questo telefono per mettere questi due fianco a fianco. Niente lascia il telefono. Questo non mostra una causa e non è un consiglio medico. Puoi fermarti quando vuoi; allora non resta salvato nulla dell\'esperimento.';

  @override
  String get experimentAgree => 'Accetto';

  @override
  String experimentDaysWith(String thing) {
    return 'Giorni con $thing';
  }

  @override
  String experimentDaysWithout(String thing) {
    return 'Giorni senza $thing';
  }

  @override
  String get experimentNoCause =>
      'Questo non mostra una causa: sono solo i tuoi dati fianco a fianco.';

  @override
  String get experimentStop => 'Ferma l\'esperimento';

  @override
  String get experimentTooEarly =>
      'Non è ancora passato un giorno intero dall\'inizio.';

  @override
  String get experimentNothing => 'Nessun dato da mostrare per questi giorni.';

  @override
  String get decisionNotWhole =>
      'Non mostrato qui: questi dati sono disattivati o non si possono leggere per intero.';

  @override
  String get stripKindAsset => 'Le tue cose';

  @override
  String get stripKindTracker => 'Nuova misurazione';

  @override
  String get stripKindCategory => 'Nuova categoria';

  @override
  String get stripKindPlan => 'Piano';

  @override
  String get stripKindFinanceRule => 'Regola di categoria';

  @override
  String get stripKindBudget => 'Budget';

  @override
  String get stripKindFinanceGoal => 'Obiettivo di risparmio';

  @override
  String get stripKindSubscription => 'Abbonamento';

  @override
  String get stripKindPortfolio => 'Investimento';

  @override
  String get stripKindStudy => 'Studio';

  @override
  String get stripKindWorkout => 'Allenamento';

  @override
  String get stripKindMeal => 'Pasto';

  @override
  String get stripKindBody => 'Misura corporea';

  @override
  String get stripKindVitals => 'Battito e pressione';

  @override
  String get stripKindTask => 'Attività';

  @override
  String get stripKindRoutine => 'Routine';

  @override
  String get stripKindLifePlan => 'Piano di vita';

  @override
  String get stripKindLifePlanProgress => 'Avanzamento del piano';

  @override
  String get stripKindHabitCheck => 'Abitudine';

  @override
  String get stripKindJournal => 'Diario';

  @override
  String get stripKindOther => 'Voce';

  @override
  String get stripFieldEntity => 'Collegato a';

  @override
  String get stripFieldName => 'Nome';

  @override
  String get stripFieldTitle => 'Titolo';

  @override
  String get stripFieldCategory => 'Categoria';

  @override
  String get stripFieldPeriod => 'Periodo';

  @override
  String get stripFieldNextCharge => 'Prossimo addebito';

  @override
  String get stripFieldPattern => 'Parole nella nota';

  @override
  String get stripFieldType => 'Tipo';

  @override
  String get stripFieldQuantity => 'Quantità';

  @override
  String get stripFieldAmountTold => 'Importo indicato';

  @override
  String get stripFieldRole => 'L\'importo è';

  @override
  String get stripFieldThing => 'Oggetto';

  @override
  String get stripFieldThingKind => 'Tipo di oggetto';

  @override
  String get stripFieldBoughtOn => 'Acquistato il';

  @override
  String get stripFieldWarranty => 'Garanzia fino al';

  @override
  String get stripFieldReminder => 'Promemoria';

  @override
  String get stripFieldDue => 'Scadenza';

  @override
  String get stripFieldKm => 'Ai chilometri';

  @override
  String get stripFieldCadence => 'Con che frequenza';

  @override
  String get stripFieldTarget => 'Obiettivo';

  @override
  String get stripFieldUnit => 'Unità';

  @override
  String get stripFieldMinutes => 'Minuti';

  @override
  String get stripFieldFoods => 'Alimenti';

  @override
  String get stripFieldCalories => 'Calorie';

  @override
  String get stripFieldGrams => 'Grammi';

  @override
  String get stripFieldMeal => 'Pasto';

  @override
  String get stripFieldMetric => 'Misurazione';

  @override
  String get stripFieldLower => 'Valore inferiore';

  @override
  String get stripFieldUpper => 'Valore superiore';

  @override
  String get stripFieldActivity => 'Attività';

  @override
  String get stripFieldState => 'Stato';

  @override
  String get stripFieldCloses => 'Chiude l\'attività';

  @override
  String get stripFieldRoutine => 'Routine';

  @override
  String get stripFieldDays => 'Giorni';

  @override
  String get stripFieldHorizon => 'Orizzonte';

  @override
  String get stripFieldPlan => 'Piano';

  @override
  String get stripFieldPercent => 'Avanzamento';

  @override
  String get stripFieldText => 'Testo';

  @override
  String get stripFieldPreview => 'Anteprima';

  @override
  String get stripFieldCourse => 'Corso o libro';

  @override
  String get stripFieldOther => 'Dettaglio';

  @override
  String get stripEntityNone => 'Nessuno di questi';

  @override
  String get stripEntityChoose =>
      'Diverse tue voci hanno questo nome. Scegline una, o nessuna.';

  @override
  String get stripValueUnreadable => 'non chiaro';

  @override
  String get stripPeriodQuarterly => 'Ogni tre mesi';

  @override
  String get stripPortfolioTypeStock => 'Azione';

  @override
  String get stripPortfolioTypeCrypto => 'Cripto';

  @override
  String get stripPortfolioTypeGold => 'Oro';

  @override
  String get stripPortfolioRoleUnit => 'Prezzo di uno';

  @override
  String get stripPortfolioRoleTotal => 'Totale pagato';

  @override
  String get stripPortfolioRoleValue => 'Valore attuale indicato';

  @override
  String stripProblemAsked(String field) {
    return '$field: non ancora detto. Tocca il campo per indicarlo.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field non è un giorno. Scegli un giorno.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field è dopo oggi. Scegli oggi o un giorno precedente.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field deve essere dopo oggi.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field: il testo è troppo lungo. Accorcialo.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field deve essere maggiore di zero.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field: valore fuori da quelli salvabili. Controllalo.';
  }

  @override
  String get stripProblemMoodRange => 'L\'umore è un numero intero da 1 a 5.';

  @override
  String stripProblemUnit(String field) {
    return 'L\'unità di $field non è adatta. Controllala.';
  }

  @override
  String stripProblemChoose(String field) {
    return 'Scegli $field.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field: non compare nelle tue parole. Controlla il campo.';
  }

  @override
  String get stripProblemPressureOrder =>
      'Il valore inferiore deve essere minore di quello superiore.';

  @override
  String get stripAlreadySavedThatDay =>
      'Quel giorno hai già salvato una voce simile.';

  @override
  String get storyFinanceRuleExists =>
      'Hai già questa regola. Non viene aggiunto nulla di nuovo.';

  @override
  String storyAssetThingExists(String name) {
    return '$name è già tra le tue cose. Resta com\'è; non ne viene creato un secondo.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value min';
  }

  @override
  String stripUnitHours(String value) {
    return '$value h';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString passi',
      one: '1 passo',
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
      other: '$countString tazze',
      one: '1 tazza',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value su 5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value bpm';
  }

  @override
  String stripUnitPercent(String value) {
    return '$value%';
  }

  @override
  String stripUnitShares(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString unità',
      one: '1 unità',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'Persona';

  @override
  String get stripEntityKindAccount => 'Conto';

  @override
  String get stripEntityKindPlace => 'Luogo';

  @override
  String get stripEntityKindThing => 'Oggetto';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'Questo abbonamento è tenuto in $currency. Una modifica in un\'altra valuta non viene fatta e nulla viene convertito.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name è salvato come un altro tipo di investimento. Il tipo non viene cambiato; non è stato salvato nulla.';
  }

  @override
  String get stripCurrencyKept =>
      'Questo è tenuto in un\'altra valuta. Una modifica in un\'altra valuta non viene fatta e nulla viene convertito.';

  @override
  String get storyFinanceRuleNoMovements =>
      'I tuoi movimenti non si possono leggere qui, quindi questa regola non ha un\'anteprima. Non viene salvato nulla.';

  @override
  String get stripSourceBank => 'il tuo estratto conto';

  @override
  String get stripSourceFile => 'un file che hai importato';

  @override
  String get searchWordOther => 'Altro';

  @override
  String get searchWordAssetStock => 'Azioni';

  @override
  String get searchWordAssetCrypto => 'Cripto';

  @override
  String get searchWordAssetGold => 'Oro';

  @override
  String get searchWordAssetCash => 'Contanti';

  @override
  String get searchWordBiweekly => 'Ogni due settimane';

  @override
  String get searchWordQuarterly => 'Ogni tre mesi';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'In pausa';

  @override
  String get searchWordStopped => 'Interrotto';

  @override
  String get searchWordCompleted => 'Completato';

  @override
  String get searchWordStudy => 'Studio';

  @override
  String get meaningConsentTitle =>
      'Ricerca per significato con un servizio esterno';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'Per trovare le tue voci in base al significato e non solo alle parole, LifeOS invia a $recipient (paese di trattamento: $country): il testo delle voci e dei ricordi conservati che la ricerca può leggere (solo le aree che hai attivato), le parole che cerchi e un codice del tuo account (non il tuo nome né la tua email). Il servizio trasforma i testi in numeri e li rimanda indietro. Nulla viene inviato prima che tu accetti qui.';
  }

  @override
  String get meaningConsentHealth =>
      'Questi testi possono contenere dati sulla salute. Accettando dai il tuo consenso esplicito a questo trasferimento. È separato da tutte le altre autorizzazioni e dire di no non cambia nient\'altro.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient usa i testi solo per creare questi numeri, per nient\'altro. Non li conserva più del necessario per rispondere e cancella tutto ciò che conserva per il tuo account entro 30 giorni dal ritiro del consenso. Su questo telefono i numeri restano solo mentre l\'app è in funzione.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'Puoi ritirare il consenso in qualsiasi momento. La ricerca usa allora solo le parole, i numeri su questo telefono vengono cancellati e a $recipient viene chiesto di cancellare ciò che conserva per il tuo account.';
  }

  @override
  String get meaningConsentOn => 'Consentito';

  @override
  String get meaningConsentOff => 'Non consentito';

  @override
  String get meaningConsentGrant => 'Accetto';

  @override
  String get meaningConsentWithdraw => 'Ritira';

  @override
  String get meaningConsentFailed =>
      'Impossibile salvare. La tua scelta è rimasta com\'era.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'Consenso ritirato. $recipient non ha ancora confermato la cancellazione; LifeOS lo chiede di nuovo ogni volta che apri questa pagina.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return 'Dare $value anche alle altre registrazioni con le parole «$words»?';
  }

  @override
  String get correctionLearnOnce => 'Solo questa volta';

  @override
  String get correctionLearnAlways => 'Sempre';

  @override
  String get correctionLearnPreviewTitle => 'Prima che cambi qualcosa';

  @override
  String get correctionLearnPreviewSub =>
      'Queste registrazioni salvate hanno le stesse parole. Togli la spunta a quelle da lasciare come sono. Ogni modifica si può annullare da sola nella cronologia.';

  @override
  String get correctionLearnPreviewNone =>
      'Nessun\'altra registrazione salvata cambierebbe. La regola vale per ciò che racconti da ora in poi.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'Ora: $from · nuovo: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'Una regola per le stesse parole dà già $value. Ritirala prima.';
  }

  @override
  String get correctionLearnTakeBackOld => 'Ritira quella regola';

  @override
  String get correctionLearnApply => 'Tieni la regola';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'Regola tenuta. Modificate: $changed · lasciate com\'erano: $left';
  }

  @override
  String get correctionLearnNotKept =>
      'La regola non è stata tenuta. Non è cambiato nulla.';

  @override
  String get correctionRulesTitle => 'Imparato dalle tue correzioni';

  @override
  String get correctionRulesEmpty =>
      'Nessuna regola per ora. Dopo una correzione puoi scegliere «Sempre».';

  @override
  String correctionRulesRule(String words, String value) {
    return '«$words»: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'Ritirata';

  @override
  String get correctionRulesWithdraw => 'Ritira';

  @override
  String get correctionRulesWithdrawAsk =>
      'Ritirare questa regola? Da ora in poi non cambierà più nulla.';

  @override
  String get correctionRulesWithdrawUndo => 'Ritira e annulla le sue modifiche';

  @override
  String get correctionRulesWithdrawKeep => 'Ritira, tieni le sue modifiche';

  @override
  String get correctionRulesErase => 'Cancella';

  @override
  String get correctionRulesEraseAsk =>
      'Cancellare questa regola dal telefono? Ciò che ha cambiato resta com\'è.';

  @override
  String correctionRulesLeft(int count) {
    return 'Modificate di nuovo da allora, lasciate come sono: $count';
  }

  @override
  String get correctionLearnWords =>
      'La regola vale per le registrazioni con tutte queste parole (toccane una per escluderla):';

  @override
  String get countryNameAT => 'Austria';

  @override
  String get countryNameBE => 'Belgio';

  @override
  String get countryNameBG => 'Bulgaria';

  @override
  String get countryNameHR => 'Croazia';

  @override
  String get countryNameCY => 'Cipro';

  @override
  String get countryNameCZ => 'Cechia';

  @override
  String get countryNameDK => 'Danimarca';

  @override
  String get countryNameEE => 'Estonia';

  @override
  String get countryNameFI => 'Finlandia';

  @override
  String get countryNameFR => 'Francia';

  @override
  String get countryNameDE => 'Germania';

  @override
  String get countryNameGR => 'Grecia';

  @override
  String get countryNameHU => 'Ungheria';

  @override
  String get countryNameIE => 'Irlanda';

  @override
  String get countryNameIT => 'Italia';

  @override
  String get countryNameLV => 'Lettonia';

  @override
  String get countryNameLT => 'Lituania';

  @override
  String get countryNameLU => 'Lussemburgo';

  @override
  String get countryNameMT => 'Malta';

  @override
  String get countryNameNL => 'Paesi Bassi';

  @override
  String get countryNamePL => 'Polonia';

  @override
  String get countryNamePT => 'Portogallo';

  @override
  String get countryNameRO => 'Romania';

  @override
  String get countryNameSK => 'Slovacchia';

  @override
  String get countryNameSI => 'Slovenia';

  @override
  String get countryNameES => 'Spagna';

  @override
  String get countryNameSE => 'Svezia';

  @override
  String get countryNameUS => 'Stati Uniti';

  @override
  String get countryNameGB => 'Regno Unito';

  @override
  String get countryNameBR => 'Brasile';

  @override
  String get countryNameJP => 'Giappone';

  @override
  String get countryNameKR => 'Corea del Sud';

  @override
  String get countryNameTR => 'Turchia';

  @override
  String get healthReadTypes => 'Cosa leggere';

  @override
  String get healthTypeSleep => 'Sonno';

  @override
  String get healthTypeWorkout => 'Allenamenti';

  @override
  String get healthTypeSteps => 'Passi';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ultimi $count giorni',
      one: 'ultimo $count giorno',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return 'Verrà letto: $what, $period.';
  }

  @override
  String get healthReadNothing => 'Scegli almeno un tipo.';

  @override
  String get healthPausedNote =>
      'In pausa: non si legge nulla finché non scegli Leggi ora.';

  @override
  String get healthReadCancelled =>
      'Lettura annullata. Non ne è stato tenuto nulla.';

  @override
  String get healthForgetTitle => 'Dimenticare questa fonte?';

  @override
  String get healthForgetStays => 'Resta: i dati che hai già salvato.';

  @override
  String get healthForgetGoes =>
      'Va via: il collegamento, i suoi segni, la tua scelta di tipi e periodo e ciò che questa schermata ha letto ma non salvato.';

  @override
  String get healthForgetSystem =>
      'L\'accesso dato nel sistema si può revocare solo nelle impostazioni di sistema.';

  @override
  String chatEntryFrom(String area) {
    return 'Da $area';
  }

  @override
  String get chatEntryHide => 'Nascondi';

  @override
  String get chatEntryExampleHealth =>
      'Per esempio: dormito 7 ore, bevuto 2 litri d\'acqua';

  @override
  String get chatEntryExampleFinance => 'Per esempio: speso 40 per il pranzo';

  @override
  String get chatEntryExampleEducation =>
      'Per esempio: studiato inglese per 30 minuti';

  @override
  String get chatEntryExampleLife =>
      'Per esempio: corsa stamattina, chiamare la mamma venerdì';

  @override
  String get chatEntryExampleVehicle =>
      'Per esempio: tagliando dell\'auto oggi a 45.000 km';

  @override
  String get rk1WroteDown => 'L’ho scritto';

  @override
  String get rk1Field => 'Codice di recupero';

  @override
  String get rk1Check => 'Controlla il codice';

  @override
  String get rk1ShowAgain => 'Mostra di nuovo il codice';

  @override
  String get rk1Hidden => 'Il codice è nascosto mentre LifeOS è in background.';

  @override
  String get rk1NotWritten =>
      'Il nuovo codice non è stato salvato. Riprova; finché non è salvato, conserva qualsiasi codice avessi prima.';

  @override
  String get syncKeysRowTitle => 'Chiavi della sincronizzazione cifrata';

  @override
  String get syncKeysRowSub =>
      'Codice di recupero, i tuoi telefoni, la via del ritorno';

  @override
  String get syncKeysTitle => 'Sincronizzazione cifrata';

  @override
  String get syncKeysSignedOut =>
      'La sincronizzazione cifrata non è attiva per questo account su questo telefono.';

  @override
  String get syncKeysStartRowSub =>
      'Non attiva su questo telefono. La avvii qui';

  @override
  String get syncKeysStartsWithCode =>
      'La sincronizzazione cifrata non è attiva su questo telefono. Si avvia qui da sola appena hai creato il tuo codice di recupero. Ciò che viene sincronizzato lascia questo telefono cifrato.';

  @override
  String get syncKeysStartsWithPairing =>
      'La sincronizzazione cifrata non è attiva su questo telefono. Si avvia qui da sola appena questo telefono viene approvato o il tuo codice di recupero apre i tuoi dati.';

  @override
  String get syncKeysSignInAgain =>
      'Per la tua sicurezza, accedi di nuovo al tuo account, poi riprova.';

  @override
  String get syncKeysFailed =>
      'Non ha funzionato. Controlla la connessione e riprova.';

  @override
  String get syncKeysTryAgain => 'Riprova';

  @override
  String get syncKeysCancel => 'Annulla';

  @override
  String get syncKeysCodeNoMatch =>
      'Questo codice non apre i dati sincronizzati di questo account. Controllalo e riprova.';

  @override
  String get syncKeysSignInNeeded =>
      'Su un nuovo telefono prima accedi a questo account, poi inserisci il codice. Il codice da solo non basta.';

  @override
  String get syncKeysSignInApple =>
      'Questo account non ha una password: accede con Apple. Su un nuovo telefono prima accedi con lo stesso account Apple, poi inserisci il codice.';

  @override
  String get syncKeysSignInGoogle =>
      'Questo account non ha una password: accede con Google. Su un nuovo telefono prima accedi con lo stesso account Google, poi inserisci il codice.';

  @override
  String syncKeysStartedOver(String date) {
    return 'La tua sincronizzazione cifrata è ripartita da zero il $date. Ciò che era stato sincronizzato prima non si apre sui telefoni configurati da allora.';
  }

  @override
  String get syncKeysOwed =>
      'Le tue chiavi sono cambiate. Crea ora un nuovo codice di recupero, così potrai sempre tornare ai tuoi dati.';

  @override
  String get syncKeysNoCode =>
      'Non hai ancora un codice di recupero. Creane uno ora, così potrai aprire i tuoi dati su un nuovo telefono.';

  @override
  String get syncKeysReady =>
      'Questo telefono si sincronizza in modo cifrato. Solo i tuoi telefoni, oppure il tuo codice di recupero insieme al tuo account, possono aprire i tuoi dati.';

  @override
  String get syncKeysNewCode => 'Crea un nuovo codice di recupero';

  @override
  String get syncKeysAddPhone => 'Aggiungi un telefono';

  @override
  String get syncKeysCodeSeen => 'Qualcuno potrebbe aver visto il mio codice';

  @override
  String get syncKeysRemoveOthers => 'Rimuovi tutti gli altri telefoni';

  @override
  String get syncKeysRemoveOthersBody =>
      'Tutti gli altri tuoi telefoni smettono di sincronizzarsi e non possono leggere ciò che aggiungi da ora in poi. Ciò che hanno già resta su di loro. Potrebbe esserti chiesto di accedere di nuovo; dopo, crei un nuovo codice di recupero.';

  @override
  String get syncKeysRemoveOthersYes => 'Rimuovili';

  @override
  String get syncKeysOlderStays =>
      'Ciò che è stato sincronizzato prima di questo passaggio si apre ancora sui tuoi telefoni che lo avevano, e con il tuo nuovo codice di recupero.';

  @override
  String get syncKeysPairThis =>
      'Approva questo telefono sul mio altro telefono';

  @override
  String get syncKeysEnterCode => 'Inserisci il codice di recupero';

  @override
  String get syncKeysEnterCodeBody =>
      'Scrivi il codice di recupero che hai annotato. Viene controllato prima che qualcosa venga salvato su questo telefono.';

  @override
  String get syncKeysOpen => 'Apri i miei dati';

  @override
  String get syncKeysOpened =>
      'I tuoi dati sincronizzati si aprono di nuovo su questo telefono.';

  @override
  String get syncKeysOpenedOlder =>
      'Il tuo codice ha aperto una parte dei tuoi dati: ciò che era stato sincronizzato prima che le tue chiavi cambiassero, dopo che questo codice era stato creato. Per il resto, approva questo telefono su un altro dei tuoi telefoni. Se non ne hai uno, torna indietro per le altre strade.';

  @override
  String get syncKeysTakeBack => 'Riprendi il mio account';

  @override
  String get syncKeysTakeBackBody =>
      'Questo telefono ha le tue chiavi di prima della ripartenza da zero. Riprendendo l\'account, tornano a essere le chiavi del tuo account. Tutti gli altri tuoi telefoni smettono di sincronizzarsi finché non li approvi di nuovo, e ciò che i telefoni configurati dopo la ripartenza hanno sincronizzato da allora non si apre qui. Potrebbe esserti chiesto di accedere di nuovo; dopo, crei un nuovo codice di recupero.';

  @override
  String get syncKeysTakeBackNo =>
      'Questo telefono non può riprendere il tuo account. Usa un altro dei tuoi telefoni che si sincronizzava prima, oppure il tuo codice di recupero.';

  @override
  String get syncKeysStartOver => 'Ricomincia da zero';

  @override
  String get syncKeysStartOverFirst =>
      'Hai ancora il tuo codice di recupero, o un altro telefono con i tuoi dati? Prova prima con quello; potrebbe aprire i tuoi dati senza ricominciare da zero.';

  @override
  String get syncKeysStartOverBody =>
      'Se ricominci da zero, tutto ciò che è stato sincronizzato finora resta bloccato: non può essere aperto su questo telefono e nessuno può aprirlo per te, nemmeno noi. I dati su questo telefono restano. Gli altri tuoi telefoni smettono di sincronizzarsi finché non li approvi di nuovo.';

  @override
  String get syncKeysStartOverAgree =>
      'Ho capito che i miei dati sincronizzati in precedenza non possono essere aperti qui.';

  @override
  String get syncKeysStartedOverDone =>
      'La sincronizzazione è ripartita da zero. Crea ora un nuovo codice di recupero.';

  @override
  String get syncKeysSetAside => 'Usa la chiave del mio account';

  @override
  String get syncKeysSetAsideBody =>
      'La chiave di questo telefono viene messa da parte, non eliminata. Poi approva questo telefono su un altro dei tuoi telefoni, oppure inserisci il tuo codice di recupero.';

  @override
  String get syncKeysPairWaiting =>
      'Su un telefono che si sincronizza già, apri Impostazioni, Chiavi della sincronizzazione cifrata, Aggiungi un telefono. Tieni aperta questa schermata.';

  @override
  String get syncKeysPairCompare =>
      'Il tuo altro telefono ora mostra un codice. Rispondi sì lì solo se è uguale a questo:';

  @override
  String get syncKeysPaired =>
      'Questo telefono ora apre i tuoi dati sincronizzati.';

  @override
  String get syncKeysAddWaiting =>
      'In attesa del nuovo telefono. Tieni aperta questa schermata.';

  @override
  String get syncKeysAddNone =>
      'In questo momento nessun telefono sta chiedendo. Sul nuovo telefono, accedi e scegli “Approva questo telefono sul mio altro telefono”.';

  @override
  String get syncKeysAddWho =>
      'Questi telefoni chiedono di aprire i tuoi dati sincronizzati. Scegline uno solo se l\'hai chiesto tu proprio adesso, su un telefono che hai in mano:';

  @override
  String get syncKeysLookAgain => 'Controlla di nuovo';

  @override
  String get syncKeysSameCode => 'Stesso codice, aggiungi questo telefono';

  @override
  String get syncKeysNotSame => 'I codici sono diversi';

  @override
  String get syncKeysAdded =>
      'Il nuovo telefono è stato aggiunto. Si sincronizza da ora in poi.';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '“$device” chiede di aprire i tuoi dati sincronizzati. Rispondi sì solo se l\'hai chiesto tu proprio adesso, su un telefono che hai in mano, e mostra lo stesso codice: $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      'Se non sei stato tu, cambia la password e non approvare nessun telefono che non conosci.';

  @override
  String get syncKeysNotYouApple =>
      'Se non sei stato tu, proteggi il tuo account Apple, ad esempio con una nuova password lì, e non approvare nessun telefono che non conosci.';

  @override
  String get syncKeysNotYouGoogle =>
      'Se non sei stato tu, proteggi il tuo account Google, ad esempio con una nuova password lì, e non approvare nessun telefono che non conosci.';

  @override
  String get syncKeysNotYouOther =>
      'Se non sei stato tu, proteggi il modo in cui accedi e non approvare nessun telefono che non conosci.';

  @override
  String get syncKeysStartOverNotNeeded =>
      'Questo telefono apre già i tuoi dati sincronizzati. Non serve ricominciare da zero.';

  @override
  String get syncKeysStartOverNothing =>
      'Non c\'è ancora una sincronizzazione cifrata da far ripartire da zero.';

  @override
  String get syncKeysStartOverRaced =>
      'Un altro telefono ha cambiato le tue chiavi nello stesso momento. Qui non è stato cambiato nulla. Torna indietro e controlla di nuovo.';

  @override
  String get syncKeysStartOverOlderBody =>
      'Questo telefono apre ancora ciò che è stato sincronizzato mentre era in uso. Se ricominci da zero, ciò che gli altri tuoi telefoni hanno sincronizzato dopo che questo telefono ha smesso di sincronizzarsi resta bloccato: non può essere aperto su questo telefono e nessuno può aprirlo per te, nemmeno noi. Gli altri tuoi telefoni smettono di sincronizzarsi finché non li approvi di nuovo.';

  @override
  String get syncKeysStartOverOlderAgree =>
      'Ho capito che i dati sincronizzati più tardi dai miei altri telefoni non possono essere aperti qui.';

  @override
  String get syncKeysPairDiffer =>
      'Se i codici non sono uguali, non approvare nulla sull\'altro telefono e ricomincia qui.';

  @override
  String get syncKeysStartAgain => 'Ricomincia';

  @override
  String get syncKeysNotSameNext =>
      'Sul nuovo telefono, tocca “Ricomincia”, poi sceglilo di nuovo qui.';

  @override
  String get syncKeysChanged =>
      'Il tuo account o questo telefono è cambiato nel frattempo. Controlla di nuovo prima di riprovare.';

  @override
  String get searchClearTooltip => 'Cancella ricerca';

  @override
  String get zReportPhotoRemove => 'Rimuovi foto';

  @override
  String get healthReadNoneHere =>
      'Questo telefono non può fornire nessuno di questi tipi di salute.';

  @override
  String get startSimpleIntro =>
      'Inizia raccontando la tua giornata nella chat. Qui apparirà altro man mano che usi l’app.';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Altre $count aree appariranno qui quando le userai',
      one: '1 altra area apparirà qui quando la userai',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'Mostra la schermata iniziale completa';

  @override
  String get startShowSimple => 'Usa la schermata iniziale più semplice';

  @override
  String get correctionValueGone => 'una voce che non c’è più';

  @override
  String get ritualTitleMorning => 'La tua mattina';

  @override
  String get ritualTitleEvening => 'La tua sera';

  @override
  String get ritualCardStart =>
      'Alcune domande brevi, una per ogni area che usi.';

  @override
  String get ritualCardContinue => 'Riprendi da dove avevi lasciato.';

  @override
  String get ritualQuestionSleep => 'Come hai dormito?';

  @override
  String get ritualQuestionIntention => 'Che cosa conta di più per te oggi?';

  @override
  String get ritualQuestionMood => 'Come ti senti stasera?';

  @override
  String get ritualQuestionSpend => 'Qualche spesa o pagamento?';

  @override
  String get ritualQuestionLearn =>
      'Qualcosa che hai imparato o vuoi imparare?';

  @override
  String get ritualQuestionDone => 'Che cosa hai portato a termine oggi?';

  @override
  String get ritualQuestionVehicle =>
      'Qualcosa sul tuo veicolo, come carburante o manutenzione?';

  @override
  String get ritualQuestionOpen => 'Qualcosa da annotare?';

  @override
  String ritualStep(int current, int total) {
    return 'Domanda $current di $total';
  }

  @override
  String get ritualAnswerHint => 'La tua risposta';

  @override
  String get ritualSend => 'Invia';

  @override
  String get ritualSkip => 'Salta';

  @override
  String get ritualNotToday => 'Non oggi';

  @override
  String get ritualDoneMorning => 'Per stamattina è tutto.';

  @override
  String get ritualDoneEvening => 'Per stasera è tutto.';

  @override
  String get ritualNothingTaken =>
      'Qui non c’è niente da salvare. Puoi raccontarlo nella chat quando vuoi.';

  @override
  String get ritualSettled => 'Per ora non c’è altro da chiedere.';

  @override
  String get ritualSkipped => 'Va bene. Alla prossima.';

  @override
  String get ritualIsOff =>
      'Le domande del mattino e della sera sono disattivate.';

  @override
  String get ritualEnded =>
      'Questo rituale è stato aperto un po’ di tempo fa, quindi non accetta più risposte.';

  @override
  String get ritualOtherAccount =>
      'Ora è connesso un altro account, quindi qui non viene salvato nulla.';

  @override
  String ritualDayNote(String day) {
    return 'Queste risposte vanno al giorno $day.';
  }

  @override
  String get ritualTurnOff => 'Disattiva';

  @override
  String get ritualTurnOn => 'Attiva';

  @override
  String get ritualOffSaid =>
      'Le domande del mattino e della sera sono disattivate. Puoi riattivarle nelle Impostazioni.';

  @override
  String get ritualChoiceNotKept =>
      'Non è stato possibile salvare questa scelta. Riprova.';

  @override
  String get ritualBackToToday => 'Torna a Oggi';

  @override
  String get ritualSettingsTitle => 'Domande del mattino e della sera';

  @override
  String get ritualSettingsSub =>
      'Alcune domande brevi in Oggi, al mattino e alla sera. Saltarle va sempre bene.';

  @override
  String get settingsNoticesTitle => 'Notifiche';

  @override
  String get settingsNoticesSub =>
      'I promemoria che imposti arrivano alla loro ora. Da solo, LifeOS scrive al massimo tre volte a settimana e non di notte. Disattivato: non arriva nulla.';

  @override
  String get settingsNoticesBlocked =>
      'Il tuo telefono non consente le notifiche di LifeOS. Puoi cambiarlo nelle impostazioni del telefono.';

  @override
  String get startShowRiver => 'Mostra il fiume della giornata';

  @override
  String get healthNeedsSignIn =>
      'Prima accedi. L\'autorizzazione per i dati sulla salute appartiene al tuo account: senza account non viene chiesto né letto nulla.';

  @override
  String healthNeedsPermission(String source) {
    return 'Prima consenti i dati sulla salute in LifeOS. Poi $source ti chiederà che cosa si può leggere.';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source non funziona su questo telefono. Puoi comunque raccontare a LifeOS il tuo sonno e i tuoi allenamenti.';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source non è installato o deve essere aggiornato. Fallo prima, poi riprova.';
  }

  @override
  String get healthStoreGet => 'Apri lo store';

  @override
  String healthSheetFailed(String source) {
    return 'La schermata delle autorizzazioni di $source non si è aperta. Non è stato letto nulla.';
  }

  @override
  String get importPickerFailed =>
      'Non è stato possibile aprire la finestra dei file o il file. Non è stato modificato nulla. Riprova o scegli un altro file.';

  @override
  String get confirmSwitchTitle => 'Chiedi prima di salvare';

  @override
  String get confirmSwitchSub =>
      'Se disattivato, una nuova spesa chiara che scrivi in chat viene salvata subito, segnata come “Salvato senza chiedere”, e puoi annullarla. Per tutto il resto la domanda resta.';

  @override
  String get confirmSwitchCardOff => 'Salva le spese chiare senza chiedere';

  @override
  String get confirmSwitchCardOn => 'Chiedi di nuovo prima di salvare';

  @override
  String get confirmSwitchSaidOff =>
      'D’ora in poi salvo una nuova spesa chiara senza chiedere. Puoi annullarla, e per tutto il resto chiedo ancora. Per tornare indietro scrivi “chiedi prima di salvare”.';

  @override
  String get confirmSwitchSaidOn => 'Chiedo prima di salvare.';

  @override
  String get openChoiceTitle => 'Una scelta è in attesa';

  @override
  String openChoiceLastCommon(String value) {
    return 'Ultimo valore comune: $value';
  }

  @override
  String get openChoiceNoCommon => 'Ancora nessun valore comune';

  @override
  String get openChoiceKeepBoth => 'Tieni entrambi';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci',
      one: '$count voce',
    );
    return 'Una scelta è in attesa su $_temp0; il totale usa l’ultimo valore comune';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci non sono nel totale',
      one: '$count voce non è nel totale',
    );
    return '$_temp0: nessun valore comune';
  }

  @override
  String get recordFieldDirection => 'Direzione';

  @override
  String get recordFieldTxType => 'Tipo di movimento';

  @override
  String get recordFieldAvgPrice => 'Prezzo medio';

  @override
  String get recordFieldOdometerKm => 'Contachilometri (km)';

  @override
  String get recordFieldEnergyKwh => 'Energia (kWh)';

  @override
  String get recordFieldSets => 'Serie';

  @override
  String get recordFieldReps => 'Ripetizioni';

  @override
  String get recordFieldAvgHeartRate => 'Battito medio';

  @override
  String get recordFieldMaxHeartRate => 'Battito massimo';

  @override
  String get recordFieldHrZoneMinutes => 'Minuti per zona di battito';

  @override
  String get recordFieldDistanceKm => 'Distanza (km)';

  @override
  String get recordFieldZoneMinutes => 'Minuti per zona';

  @override
  String get recordFieldSodiumMg => 'Sodio (mg)';

  @override
  String get recordFieldPotassiumMg => 'Potassio (mg)';

  @override
  String get recordFieldMagnesiumMg => 'Magnesio (mg)';

  @override
  String get recordFieldOmega3G => 'Omega-3 (g)';

  @override
  String get recordFieldIronMg => 'Ferro (mg)';

  @override
  String get recordFieldVitB12Mcg => 'Vitamina B12 (µg)';

  @override
  String get recordFieldVitDIu => 'Vitamina D (UI)';

  @override
  String get recordFieldZincMg => 'Zinco (mg)';

  @override
  String get recordFieldGlycemicLoad => 'Carico glicemico';

  @override
  String get recordFieldPortionGrams => 'Porzione (g)';

  @override
  String get recordFieldLeftArmCm => 'Braccio sinistro (cm)';

  @override
  String get recordFieldRightArmCm => 'Braccio destro (cm)';

  @override
  String get recordFieldLeftThighCm => 'Coscia sinistra (cm)';

  @override
  String get recordFieldRightThighCm => 'Coscia destra (cm)';

  @override
  String get recordFieldLeftCalfCm => 'Polpaccio sinistro (cm)';

  @override
  String get recordFieldRightCalfCm => 'Polpaccio destro (cm)';

  @override
  String get recordFieldShouldersCm => 'Spalle (cm)';

  @override
  String get recordFieldLabName => 'Laboratorio';

  @override
  String get recordFieldBurnoutScore => 'Punteggio di burnout';

  @override
  String get recordFieldMentalClarity => 'Lucidità mentale';

  @override
  String get recordFieldDeepWorkHours => 'Lavoro profondo (ore)';

  @override
  String get recordFieldBreathworkMinutes => 'Respirazione (min)';

  @override
  String get recordFieldIntakeTiming => 'Momento di assunzione';

  @override
  String get recordFieldScheduledTimes => 'Orari previsti';

  @override
  String get recordFieldIsCyclic => 'Assunzione a cicli';

  @override
  String get recordFieldCycleDaysOn => 'Giorni di assunzione';

  @override
  String get recordFieldCycleDaysOff => 'Giorni di pausa';

  @override
  String get recordFieldScheduledTime => 'Orario previsto';

  @override
  String get recordFieldIsTaken => 'Assunto';

  @override
  String get recordFieldCompletedDaysJson => 'Giorni completati';

  @override
  String get recordFieldScore => 'Punteggio';
}
