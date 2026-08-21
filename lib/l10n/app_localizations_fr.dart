// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get health => 'Santé';

  @override
  String get finance => 'Finance';

  @override
  String get education => 'Éducation';

  @override
  String get life => 'Vie';

  @override
  String get profile => 'Profil';

  @override
  String get steps => 'Pas';

  @override
  String get sleep => 'Sommeil';

  @override
  String get heartRate => 'Fréquence cardiaque';

  @override
  String get weight => 'Poids';

  @override
  String get budget => 'Budget';

  @override
  String get goals => 'Objectifs';

  @override
  String get journal => 'Journal';

  @override
  String get vehicle => 'Véhicule';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get add => 'Ajouter';

  @override
  String get search => 'Rechercher';

  @override
  String get loading => 'Chargement...';

  @override
  String get error => 'Erreur';

  @override
  String get success => 'Succès';

  @override
  String get retry => 'Réessayer';

  @override
  String get version => 'Version';

  @override
  String get calories => 'Calories';

  @override
  String get protein => 'Protéines';

  @override
  String get carbs => 'Glucides';

  @override
  String get fat => 'Lipides';

  @override
  String get fiber => 'Fibres';

  @override
  String get water => 'Eau';

  @override
  String get medicalDisclaimerTitle => 'Avis médical';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS est un outil conçu pour t\'aider à suivre tes indicateurs de santé personnels. L\'application n\'est pas destinée à diagnostiquer, traiter ou fournir des conseils médicaux. Les données et analyses de l\'application ne remplacent pas un professionnel de santé qualifié.\n\nNe prends pas de décisions de santé uniquement sur la base des données LifeOS. Consulte un professionnel de santé autorisé avant tout changement de traitement ou de routine.\n\nEn cas d\'urgence, appelle immédiatement le numéro d\'urgence local.\n\nL\'utilisation de LifeOS implique l\'acceptation de cet avis.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'J\'ai lu et j\'accepte cet avis';

  @override
  String get medicalDisclaimerAcceptButton => 'Continuer';

  @override
  String get medicalDisclaimerCloseButton => 'Fermer';

  @override
  String get close => 'Fermer';

  @override
  String get restorePurchases => 'Restaurer';

  @override
  String get restoreCompleted => 'Restauration terminée.';

  @override
  String get subscriptionActivated => 'Ton abonnement est maintenant actif.';

  @override
  String get addVehicle => 'Ajouter un véhicule';

  @override
  String get invalidNumber => 'Saisis un nombre valide';

  @override
  String get biologicalAge => 'Âge biologique';

  @override
  String get brainTopBarLabel => 'Cerveau';

  @override
  String get brainCrossPatternsHero => 'Schémas croisés.';

  @override
  String brainInsightsLoadError(Object error) {
    return 'Impossible de charger les analyses : $error';
  }

  @override
  String get brainAskSectionLabel => 'DEMANDER AU CERVEAU';

  @override
  String get brainAskHelper =>
      'Pose une question fondée sur tes propres données de vie — p. ex. \"que fais-je les jours où je dors le mieux ?\"';

  @override
  String get brainAskThinking => 'Le cerveau réfléchit…';

  @override
  String get brainAskButton => 'Demander au cerveau';

  @override
  String get brainDisclaimerShort =>
      'Les suggestions sont fournies à titre informatif uniquement ; elles ne constituent ni un diagnostic ni un conseil en investissement.';

  @override
  String get brainInsightsEmpty =>
      'Pas encore de motifs — le cerveau a besoin d\'au moins 5 jours de données qui se recoupent.\nNotez les deux mêmes éléments (ex. humeur + sommeil) pendant 5 jours, et votre premier lien inter-domaines apparaîtra ici.';

  @override
  String get brainInsightsEmptyCta => 'Commencer avec un modèle';

  @override
  String get brainInsightActionCta => 'En faire une routine';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'J\'ai repéré $total relations — $strong signaux forts. Lequel veux-tu examiner ?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Tous · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Forts · $count';
  }

  @override
  String get brainInsightsLast90Days => '90 DERNIERS JOURS';

  @override
  String get brainNoStrongInFilter => 'Aucun schéma fort dans ce filtre.';

  @override
  String get brainCorrelationFootnote =>
      'Les schémas sont des corrélations. Force ≥ 0,85 solide · 0,60–0,85 possible. Ils n\'impliquent pas de causalité — ce sont des signaux qui évoluent ensemble.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Quand \"$a\" augmente, \"$b\" a tendance à augmenter aussi.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Quand \"$a\" augmente, \"$b\" a tendance à diminuer.';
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
  String get brainInsightHideWrong => 'Faux · masquer';

  @override
  String get brainMiniChartInsufficient => 'données insuffisantes';

  @override
  String get brainAskFieldHint => 'Pose une question à ton cerveau…';

  @override
  String get brainAnswerNeedsModel =>
      'Le chat nécessite un modèle d\'IA sur l\'appareil (Réglages → \"Télécharger l\'IA du cerveau\"). En attendant, les schémas ci-dessus montrent les liens issus de tes données à mesure que tu enregistres tes routines.';

  @override
  String get brainAnswerRoleTag => 'CERVEAU';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'Basé sur $count cellules — uniquement tes données.';
  }

  @override
  String get brainSettingsTopBar => 'Réglages du cerveau';

  @override
  String get brainSettingsSubtitle =>
      'L\'état, la confidentialité et la gestion de ton cerveau sur l\'appareil — tout sous ton contrôle.';

  @override
  String get brainSettingsPrivacySection => '🔒 CONFIDENTIALITÉ';

  @override
  String get brainSettingsAiModelSection => '🧩 ÉTAT DU MODÈLE IA';

  @override
  String brainSettingsModelReadError(Object error) {
    return 'Impossible de lire l\'état du modèle : $error';
  }

  @override
  String get brainSettingsPreparing => 'Préparation…';

  @override
  String get brainSettingsDownloadAi => 'Télécharger l\'IA du cerveau';

  @override
  String get brainModelDownloadConfirmTitle => 'Télécharger le modèle d\'IA ?';

  @override
  String get brainModelDownloadConfirmBody =>
      'Le modèle d\'IA sur l\'appareil est un téléchargement volumineux (~2,4 Go). Le Wi-Fi est recommandé — des frais peuvent s\'appliquer en données mobiles. C\'est optionnel : tout le reste de LifeOS fonctionne sans, et vos données ne quittent jamais l\'appareil.';

  @override
  String get brainModelDownloadConfirmCta => 'Télécharger';

  @override
  String get brainSettingsCycleSection => '🩸 SUIVI DES RÈGLES / DU CYCLE';

  @override
  String get brainSettingsCycleDesc =>
      'Reste entièrement sur ton appareil. Si tu l\'actives, une carte de cycle apparaît sur l\'écran Aujourd\'hui ; l\'info de phase rejoint tes analyses avec l\'humeur et le sommeil.';

  @override
  String get brainSettingsOpenCycleTracking => 'Activer le suivi du cycle';

  @override
  String get brainSettingsCycleCardOpened =>
      'Carte de cycle activée sur l\'écran Aujourd\'hui.';

  @override
  String get brainSettingsStatsSection => '📊 STATISTIQUES DU CERVEAU';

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
    return 'Impossible de lire le nombre de cellules : $error';
  }

  @override
  String get brainSettingsResetSection => '🗑 RÉINITIALISER LE CERVEAU';

  @override
  String get brainSettingsResetDesc =>
      'Supprime définitivement toutes les cellules de connaissance de ton cerveau. C\'est irréversible — sois prudent.';

  @override
  String get brainSettingsResetting => 'Réinitialisation…';

  @override
  String get brainSettingsResetButton => 'Réinitialiser le cerveau';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Your brain stays on this device. Suggestions are informational; they are not medical or investment advice.';

  @override
  String get brainSettingsDisclaimer =>
      'Ton cerveau reste sur ton appareil, chiffré. Les suggestions sont fournies à titre informatif uniquement ; ni diagnostic ni conseil en investissement.';

  @override
  String get brainSettingsPrivacyCard =>
      'Ton cerveau est à 100 % sur ton appareil, chiffré (sqlite3mc). Aucune donnée personnelle n\'en sort. Seules des requêtes anonymes sont envoyées pour les prix/actus/météo.';

  @override
  String get brainStorageFallbackWarning =>
      'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.';

  @override
  String get brainSettingsModelNotDownloaded =>
      'L\'IA du cerveau n\'est pas encore téléchargée. Une fois téléchargée, elle structure tes journées automatiquement et tu peux poser des questions personnelles au cerveau. En attendant, le cerveau ne trouve des schémas qu\'à partir des informations que tu saisis manuellement.';

  @override
  String get brainSettingsModelLabel => 'Modèle';

  @override
  String get brainSettingsTierLabel => 'Niveau';

  @override
  String get brainSettingsStatusLabel => 'État';

  @override
  String get brainSettingsStatusLoaded => 'Chargé';

  @override
  String get brainSettingsStatusDownloaded => 'Téléchargé';

  @override
  String get brainSettingsStatusNotDownloaded => 'Non téléchargé';

  @override
  String get brainSettingsCapabilitiesLabel => 'Capacités';

  @override
  String get brainTierBasic => 'Basique (texte uniquement)';

  @override
  String get brainTierStandard => 'Standard (texte + RAG)';

  @override
  String get brainTierFull => 'Complet (multimodal)';

  @override
  String get brainTierNone => 'Aucun';

  @override
  String get brainCapabilityGenerate => 'Génération de texte';

  @override
  String get brainCapabilityEmbed => 'Recherche sémantique';

  @override
  String get brainCapabilityFunctionCall => 'Extraction structurée';

  @override
  String get brainCapabilityTranscribe => 'Voix en texte';

  @override
  String get brainCapabilityVision => 'Compréhension visuelle';

  @override
  String get brainSettingsCellCountEmpty =>
      'Ton cerveau n\'a pas encore de cellules de connaissance. Amorce-le avec « Configuration du cerveau » ou traite ta journée avec « Rapport Z ».';

  @override
  String brainSettingsCellCount(Object count) {
    return 'Ton cerveau compte $count cellules de connaissance.';
  }

  @override
  String get brainSettingsDownloadSnack =>
      'Téléchargement/chargement du modèle IA… Le premier modèle est volumineux (~2,4 Go) — Wi-Fi recommandé. L\'état se met à jour une fois terminé.';

  @override
  String get brainSettingsDownloadSuccess =>
      'IA du cerveau prête ✅ — les suggestions seront désormais générées sur l\'appareil.';

  @override
  String get brainSettingsDownloadFailed =>
      'Impossible de charger le modèle. Requis : réseau + mémoire suffisante de l\'appareil (un jeton HuggingFace pour embedder/1B). Tu peux réessayer.';

  @override
  String get brainSettingsResetDone => 'Ton cerveau a été réinitialisé.';

  @override
  String get brainSettingsResetDialogBody =>
      'TOUTES les cellules de connaissance de ton cerveau (profil de santé, objectifs, journées traitées, schémas extraits) seront définitivement supprimées.';

  @override
  String get brainSettingsResetIrreversible => 'Cette action est irréversible.';

  @override
  String get brainSettingsCancel => 'Annuler';

  @override
  String get brainSetupTopBar => 'Configuration du cerveau';

  @override
  String get brainSetupTitle => 'Amorce ton cerveau';

  @override
  String get brainSetupSubtitle =>
      'Les informations que tu fournis restent SUR TON APPAREIL et construisent ton cerveau personnel. Rien n\'est envoyé dans le cloud — partage autant que tu veux, tout est optionnel.';

  @override
  String get privacyHook3 =>
      'You\'re not asking a server — you\'re asking your own phone. LifeOS\'s AI thinks entirely on-device, without ever touching the internet.';

  @override
  String get brainSetupHealthSection => '🩺 PROFIL DE SANTÉ';

  @override
  String get brainSetupHealthDesc =>
      'Pour que le cerveau garde ses suggestions sûres — ce que tu ajoutes n\'est pas un diagnostic, juste du contexte.';

  @override
  String get brainSetupDiseasesLabel => 'Maladies';

  @override
  String get brainSetupDiseasesHint => 'p. ex. diabète de type 2';

  @override
  String get brainSetupAllergiesLabel => 'Allergies';

  @override
  String get brainSetupAllergiesHint => 'p. ex. arachides, pollen';

  @override
  String get brainSetupMedicationsLabel => 'Médicaments';

  @override
  String get brainSetupMedicationsHint => 'p. ex. metformine';

  @override
  String get brainSetupSupplementsLabel => 'Compléments';

  @override
  String get brainSetupSupplementsHint => 'p. ex. vitamine D, oméga-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 MON MOI ACTUEL';

  @override
  String get brainSetupCurrentSelfHint =>
      'Comment te décrirais-tu en ce moment ?';

  @override
  String get brainSetupDreamSelfSection => '✨ MON MOI IDÉAL';

  @override
  String get brainSetupDreamSelfHint => 'Qui veux-tu devenir ?';

  @override
  String get brainSetupGoalsSection => '🎯 OBJECTIFS';

  @override
  String get brainSetupGoalsDesc => 'Cela peut être concret ou abstrait.';

  @override
  String get brainSetupGoalsLabel => 'Tes objectifs';

  @override
  String get brainSetupGoalsHint => 'Courir un marathon / Moins d\'écran…';

  @override
  String get brainSetupSeeding => 'Création du cerveau…';

  @override
  String get brainSetupBuildButton => 'Créer mon cerveau';

  @override
  String get brainSetupSkipButton => 'Passer pour l\'instant';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Ajoute au moins une information pour créer ton cerveau (une maladie, un objectif ou « mon moi actuel »).';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Ton cerveau a été créé avec $count informations.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Ton cerveau a été créé avec $count informations. Il est maintenant prêt à lire tes journées uniquement à partir de tes données.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Aucune information à ajouter au cerveau n\'a été trouvée. Remplis les champs et réessaie si tu veux.';

  @override
  String get brainSetupResultRoleTag => 'CERVEAU · CRÉÉ';

  @override
  String get brainSetupDisclaimer =>
      'Les informations que tu fournis restent sur ton appareil. Les suggestions sont fournies à titre informatif uniquement ; ni diagnostic ni conseil en investissement.';

  @override
  String get brainSetupAddButton => 'Ajouter';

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
  String get brainZReportTopBar => 'Rapport Z';

  @override
  String get brainZReportTitle => 'Intègre ta journée dans le cerveau';

  @override
  String get brainZReportSubtitle =>
      'Le soir, décris ta journée en quelques phrases — le cerveau apprend uniquement à partir de TES données et reste privé sur ton appareil.';

  @override
  String get brainZReportVoiceSection => '🎙 RAPPORT VOCAL';

  @override
  String get brainZReportVoiceDesc =>
      'Lance l\'enregistrement, raconte ta journée, arrête. Une fois transcrit, tu peux modifier le texte ci-dessous — ou le saisir toi-même.';

  @override
  String get brainZReportFoodSection => '🍽 PHOTO DE REPAS';

  @override
  String get brainZReportFoodDesc =>
      'Photographie tes repas — dès que l\'IA est prête, elle analyse chaque cliché automatiquement (type d\'aliment + portion).';

  @override
  String get brainZReportTakePhoto => 'Prendre une photo';

  @override
  String get brainZReportPickGallery => 'Choisir dans la galerie';

  @override
  String get brainZReportAutoAnalyzed =>
      'Analysé automatiquement dès que l\'IA est prête.';

  @override
  String get brainZReportProcessSection => '📝 TRAITER LA JOURNÉE';

  @override
  String get brainZReportProcessing => 'Le cerveau traite…';

  @override
  String get brainZReportEmptyNote =>
      'Pour traiter, décris d\'abord ta journée en quelques phrases ou ajoute une photo de repas.';

  @override
  String get brainZReportNoMetrics =>
      'Rien de mesurable n\'a encore pu être extrait de ce rapport. Une fois ton IA du cerveau téléchargée, elle structure ta journée automatiquement.';

  @override
  String brainZReportResultProcessed(Object count) {
    return '$count mesures ont été intégrées dans le cerveau. Ta journée fait désormais partie de tes schémas inter-domaines.';
  }

  @override
  String get brainZReportResultRoleTag => 'CERVEAU · TRAITÉ';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Ces métriques attendent confirmation (double comptage possible) : $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'Qu\'as-tu fait aujourd\'hui ? p. ex. « J\'ai bu 2 litres d\'eau, fait 8 000 pas, marché 30 minutes le soir… »';

  @override
  String get brainZReportTranscribing => 'Transcription…';

  @override
  String get brainZReportStopRecording => 'Arrêter l\'enregistrement';

  @override
  String get brainZReportStartRecording => 'Démarrer l\'enregistrement';

  @override
  String get brainZReportRecordingPulse => 'Enregistrement';

  @override
  String get brainZReportDisclaimer =>
      'Les données capturées restent sur ton appareil. Les suggestions sont fournies à titre informatif uniquement ; ni diagnostic ni conseil en investissement.';

  @override
  String get brainCycleOptInQuestion =>
      'Veux-tu suivre tes règles / ton cycle ?';

  @override
  String get brainCycleOptInPrivacy =>
      'Cela reste entièrement sur ton appareil et n\'en sort jamais. Tu peux le désactiver et supprimer toutes les données à tout moment.';

  @override
  String get brainCycleOptInYes => 'Oui, configurer';

  @override
  String get brainCycleOptInNo => 'Non';

  @override
  String get brainCycleOptInSkip => 'Passer pour l\'instant';

  @override
  String get brainCycleSetupTitle => 'CONFIGURATION DU CYCLE';

  @override
  String get brainCycleAvgLength => 'Durée moyenne du cycle';

  @override
  String get brainCycleLastPeriodStart => 'Début des dernières règles';

  @override
  String get brainCycleRegularityLabel => 'Régularité';

  @override
  String get brainCycleStatusOptional => 'Statut (facultatif)';

  @override
  String get brainCycleClear => 'effacer';

  @override
  String get brainCycleSaving => 'Enregistrement…';

  @override
  String get brainCycleSave => 'Enregistrer';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value jours';
  }

  @override
  String get brainCycleChange => 'modifier';

  @override
  String get brainCycleTodaysPhase => 'PHASE DU JOUR';

  @override
  String get brainCycleEdit => 'Modifier';

  @override
  String get brainCycleLengthRow => 'Durée du cycle';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count jours';
  }

  @override
  String get brainCycleStatusRow => 'Statut';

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
      'Impossible de lire pour le moment. Tes données sont en sécurité sur ton appareil.';

  @override
  String get brainMoodRetry => 'Réessayer';

  @override
  String get brainMoodTodayLabel => 'AUJOURD\'HUI';

  @override
  String get brainMoodEditLink => 'modifier';

  @override
  String get brainMoodRow => 'Ton humeur';

  @override
  String get brainEnergyRow => 'Énergie';

  @override
  String get brainMoodFormTitle => 'COMMENT VAS-TU AUJOURD\'HUI ?';

  @override
  String get brainMoodLabel => 'Humeur';

  @override
  String get brainMoodFactorsLabel => 'Facteurs d\'influence';

  @override
  String get brainMoodFactorsHide => 'masquer';

  @override
  String get brainMoodFactorsAdd => 'ajouter';

  @override
  String get brainMoodSaving => 'Enregistrement…';

  @override
  String get brainMoodSave => 'Enregistrer';

  @override
  String get brainMoodHistoryDisconnected =>
      'Connexion impossible. Tes données sont en sécurité sur ton appareil.';

  @override
  String get brainMoodHistoryEmpty =>
      'Tu n\'as pas encore d\'entrées d\'humeur. Crée la première.';

  @override
  String get brainMoodHistoryLast30 => '30 derniers jours';

  @override
  String get brainMoodHistorySubtitle =>
      'Ton humeur jour après jour. Plus haut = mieux.';

  @override
  String get brainMoodHistoryRecentEntries => 'ENTRÉES RÉCENTES';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · énergie $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Série actuelle';

  @override
  String get brainStreakLongest => 'La plus longue';

  @override
  String brainStreakRestart(Object days) {
    return 'Recommence — ton record était de $days jours 💪';
  }

  @override
  String get brainStreakOneDay => '1 jour';

  @override
  String brainStreakDays(Object count) {
    return '$count jours';
  }

  @override
  String get brainStreakFreezeActive => 'Gel actif — ta série est protégée';

  @override
  String get brainStreakHeatmapEmpty =>
      'Pas encore de données. Termine ta première journée.';

  @override
  String get brainStreakLegendCompleted => 'terminé';

  @override
  String get brainStreakLegendSkipped => 'ignoré';

  @override
  String get brainStreakLegendMissed => 'manqué';

  @override
  String get brainStreakBadgeDay => 'jours';

  @override
  String get brainDomainAddAction => '+ Ajouter';

  @override
  String get brainDomainTodayLabel => 'AUJOURD\'HUI';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Pas encore de résumé pour aujourd\'hui. Il se remplit au fil de la journée.';

  @override
  String get educationAreaTitle => 'Domaines · Éducation';

  @override
  String get educationPillToday => 'Aujourd\'hui';

  @override
  String get educationPillCourses => 'Cours';

  @override
  String get educationPillBooks => 'Livres';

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
  String get educationPillReview => 'Évaluation';

  @override
  String get educationAddTaskTemplateChip => '+ Ajouter tâche / modèle';

  @override
  String get educationHubSheetTitle => 'Éducation · Ajouter tâche / modèle';

  @override
  String get educationHubSheetSubtitle =>
      'Tâche rapide, modèle prêt à l\'emploi ou outils avancés.';

  @override
  String get educationSectionQuickAdd => 'AJOUT RAPIDE';

  @override
  String get educationHubNewTaskTitle => 'Nouvelle tâche';

  @override
  String get educationHubNewTaskSub => 'Ajouter cours, livre, devoir';

  @override
  String get educationHubNewBookTitle => 'Nouveau livre';

  @override
  String get educationHubNewBookSub => 'Ajouter à la liste de lecture';

  @override
  String get educationSectionStudyTemplates => 'MODÈLES D\'ÉTUDE';

  @override
  String get educationHubPomodoroVariantsTitle => 'Variantes Pomodoro';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Classique 25/5, 52/17, 90 min · 5 variantes';

  @override
  String get educationHubStudyTechniquesTitle => 'Techniques d\'étude';

  @override
  String get educationHubStudyTechniquesSub =>
      'Répétition espacée, Rappel actif, Feynman';

  @override
  String get educationSectionAdvancedTools => 'OUTILS AVANCÉS';

  @override
  String get educationHubWeeklyPlanningTitle => 'Planification hebdomadaire';

  @override
  String get educationHubWeeklyPlanningSub => 'Répartition de 12 heures';

  @override
  String get educationHubWeeklyReviewTitle => 'Évaluation hebdomadaire';

  @override
  String get educationHubWeeklyReviewSub =>
      'Résumés des heures, séances et ROI';

  @override
  String get educationHubRoutineTemplatesTitle => 'Modèles de routine';

  @override
  String get educationHubRoutineTemplatesSub => 'Blocs d\'étude du matin';

  @override
  String get educationHubHistoryTitle => 'Historique';

  @override
  String get educationHubHistorySub => 'Toutes les tâches terminées';

  @override
  String get educationHeroThisWeek => 'CETTE SEMAINE';

  @override
  String get educationHeroStudyLabel => 'étudié';

  @override
  String get educationPomodoroAppBar => 'Éducation · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return 'Séance $session · $minutes minutes restantes.';
  }

  @override
  String get educationPomodoroFocusMode => 'mode focus';

  @override
  String get educationPomodoroShortBreak => 'courte pause';

  @override
  String get educationPomodoroLongBreak => 'longue pause';

  @override
  String get educationPomodoroPause => 'Pause';

  @override
  String get educationPomodoroResume => 'Reprendre';

  @override
  String get educationPomodoroBreak => 'Pause';

  @override
  String get educationPomodoroReset => 'Réinitialiser';

  @override
  String get educationPomodoroTodaySessions => 'SÉANCES DU JOUR';

  @override
  String get educationPomodoroTodayTotalFocus => 'Concentration totale du jour';

  @override
  String get educationHistoryAppBar => 'Éducation · Historique';

  @override
  String get educationHistoryStudyHistory => 'HISTORIQUE D\'ÉTUDE';

  @override
  String get educationHistorySubtitle => 'Régularité et semaines récentes.';

  @override
  String get educationHistoryEmpty =>
      'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.';

  @override
  String get educationHistoryRecentWeeks => 'SEMAINES RÉCENTES';

  @override
  String get educationHistoryThisWeek => 'Cette semaine';

  @override
  String get educationHistoryLastWeek => 'Semaine dernière';

  @override
  String get educationHistoryTwoWeeksAgo => 'Il y a 2 semaines';

  @override
  String get educationHistoryThreeWeeksAgo => 'Il y a 3 semaines';

  @override
  String get educationHistoryConsistencyHeatmap =>
      'Carte de chaleur de régularité';

  @override
  String get educationHistoryLast90Days => '90 derniers jours';

  @override
  String get educationRoutineEditorAppBar =>
      'Éducation · Modifier le programme';

  @override
  String get educationRoutineEditorNoBlocks => 'Aucun bloc pour ce jour';

  @override
  String get educationRoutineEditorAddBlock => 'Ajouter un bloc';

  @override
  String get educationRoutineEditorNewBlock => 'NOUVEAU BLOC';

  @override
  String get educationRoutineEditorAddStudyBlock => 'Ajouter un bloc d\'étude';

  @override
  String get educationRoutineEditorTitleHint => 'Titre (p. ex. Étude du matin)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Début : $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Fin : $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Sujet (facultatif)';

  @override
  String get educationTaskDetailTitleFallback => 'Tâche';

  @override
  String get educationTaskDetailNotFound => 'Tâche introuvable.';

  @override
  String get educationTaskDetailNoEstimate => 'Aucune estimation';

  @override
  String get educationTaskDetailCompleted => 'Terminé';

  @override
  String get educationTaskDetailInProgress => 'En cours';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return '$minutes min travaillées aujourd\'hui';
  }

  @override
  String get educationTaskDetailProgress => 'PROGRESSION';

  @override
  String get educationTaskDetailAddSession => 'AJOUTER UNE SÉANCE D\'ÉTUDE';

  @override
  String get educationTaskDetailMinutesHint => 'Minutes';

  @override
  String get educationTaskDetailAddSessionButton => 'Ajouter une séance';

  @override
  String get educationTaskDetailMarkCompleted => 'Marquer comme terminé';

  @override
  String get educationTaskDetailTaskCompleted => 'Tâche terminée';

  @override
  String get educationTaskDetailTodayActivity => 'ACTIVITÉ DU JOUR';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes min travaillées';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% enregistré';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Éducation · Suivi';

  @override
  String get educationTrackerDetailNotFound => 'Suivi introuvable.';

  @override
  String get educationTrackerDetailCurrentProgress => 'PROGRESSION ACTUELLE';

  @override
  String get educationTrackerDetailThisWeek => 'Cette semaine';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '$minutes minutes de retard sur l\'objectif';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Dans les temps';

  @override
  String get educationTrackerDetailGoals => 'OBJECTIFS';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Objectif hebdomadaire';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Objectif mensuel';

  @override
  String get educationTrackerDetailDeadline => 'Échéance';

  @override
  String get educationTrackerDetailHealthScore => 'SCORE DE SANTÉ DU SUIVI';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Score : $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• Tout semble parfait !';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Score : 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Saisies régulières...';

  @override
  String get educationTrackerDetailForecast => 'PRÉVISION À LONG TERME';

  @override
  String get educationTrackerDetailForecastLocked =>
      'À votre rythme actuel (moy. 140 min/semaine), vous atteindrez ~78 % de votre objectif annuel.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Suggestion d\'objectif adaptatif';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Vous dépassez votre objectif hebdomadaire ($percent%) ! On l\'augmente de 10 % ?';
  }

  @override
  String get educationTrackerDetailApply => 'Appliquer';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Ajouter au plan de demain (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Ajouter au pack hebdomadaire';

  @override
  String get educationWeeklyReviewAppBar =>
      'Éducation · Évaluation hebdomadaire';

  @override
  String get educationWeeklyReviewExporting => 'Exportation du rapport...';

  @override
  String educationWeeklyReviewError(Object error) {
    return 'Erreur : $error';
  }

  @override
  String get educationWeeklyReviewThisWeek => 'CETTE SEMAINE';

  @override
  String get educationWeeklyReviewSubtitle => 'Votre performance hebdomadaire.';

  @override
  String get educationWeeklyReviewWeeklyPerformance =>
      'PERFORMANCE HEBDOMADAIRE';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours étudié';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Vous avez atteint $score % de vos objectifs cette semaine.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'PAR SUJET';

  @override
  String get educationWeeklyReviewAiCoachTag => 'COACH IA · SEMAINE PROCHAINE';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ajuster les objectifs automatiquement';

  @override
  String get educationAnalyticsAppBar => 'Éducation · Analyses';

  @override
  String get educationAnalyticsSubtitle => 'Carte de vos 30 jours.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Heures totales';

  @override
  String get educationAnalyticsKpiActiveDays => 'Active days';

  @override
  String get educationAnalyticsKpiStreak => 'Série';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Focus %';

  @override
  String get educationAnalyticsDailyHours =>
      '30 DERNIERS JOURS · HEURES PAR JOUR';

  @override
  String get educationAnalyticsLegendLow => 'peu';

  @override
  String get educationAnalyticsLegendHigh => 'beaucoup';

  @override
  String get educationAnalyticsLegendToday => 'aujourd\'hui';

  @override
  String get educationAnalyticsFocusByHour =>
      'INTENSITÉ DE CONCENTRATION PAR HEURE';

  @override
  String get educationAnalyticsSubjectDistribution => 'RÉPARTITION PAR SUJET';

  @override
  String get educationAnalyticsFootnote =>
      'Le % de concentration prend en compte les interruptions pendant le pomodoro et l\'usage du téléphone. L\'intensité horaire est glissante sur 90 jours.';

  @override
  String get educationWeeklyPlanAppBar => 'Éducation · Plan hebdomadaire';

  @override
  String get educationWeeklyPlanGoalLabel => 'OBJECTIF HEBDOMADAIRE';

  @override
  String get educationWeeklyPlanSetGoal => 'Définissez votre objectif.';

  @override
  String get educationWeeklyPlanTotalHours => 'Total des heures hebdomadaires';

  @override
  String get educationWeeklyPlanAllocate => 'RÉPARTIR LE TEMPS';

  @override
  String get educationWeeklyPlanDistribute =>
      'Répartissez vos heures objectif entre les cours actifs.';

  @override
  String get educationWeeklyPlanNoCourses => 'Aucun cours à planifier.';

  @override
  String get educationWeeklyPlanSave => 'Enregistrer le plan hebdomadaire';

  @override
  String get educationWeeklyPlanSaved => 'Plan enregistré !';

  @override
  String get financePillToday => 'Aujourd\'hui';

  @override
  String get financePillPortfolio => 'Portefeuille';

  @override
  String get financePillBudget => 'Budget';

  @override
  String get financePillGoals => 'Objectifs';

  @override
  String get financePillSubscriptions => 'Abonnements';

  @override
  String get financePillNews => 'Actualités';

  @override
  String get financeTopBarHome => 'Domaines · Finances';

  @override
  String get financeTopBarPortfolio => 'Finances · Portefeuille';

  @override
  String get financeTopBarBudget => 'Finances · Budget';

  @override
  String get financeTopBarGoals => 'Finances · Objectifs';

  @override
  String get financeTopBarNews => 'Finances · Actualités';

  @override
  String get financeTopBarNewEntry => 'Finances · Nouvelle transaction';

  @override
  String get financeRoleTagFinance => 'FINANCES';

  @override
  String get financeRoleTagPlanner => 'PLANIFICATEUR';

  @override
  String get financeRoleTagGuide => 'GUIDE';

  @override
  String get financeRoleTagCommentator => 'ANALYSTE';

  @override
  String get financeAddTransactionTemplateChip =>
      '+ Ajouter une transaction / un modèle';

  @override
  String get financeHubSheetTitle =>
      'Finances · Ajouter une transaction / un modèle';

  @override
  String get financeHubSheetSubtitle =>
      'Transaction rapide, modèle financier prêt à l\'emploi ou gestion.';

  @override
  String get financeSectionQuickTransaction => 'TRANSACTION RAPIDE';

  @override
  String get financeHubQuickEntryTitle => 'Saisie rapide de transaction';

  @override
  String get financeHubQuickEntrySub =>
      'Revenus, dépenses, virement · dans un seul formulaire';

  @override
  String get financeSectionFinanceTemplates => 'MODÈLES FINANCIERS';

  @override
  String get financeHubBudgetSystemsTitle => 'Systèmes de budget';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, Base zéro, Enveloppes · 4 systèmes';

  @override
  String get financeHubInvestmentStrategiesTitle =>
      'Stratégies d\'investissement';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Plans de remboursement de dettes';

  @override
  String get financeHubDebtPlansSub =>
      'Boule de neige, Avalanche, Consolidation';

  @override
  String get financeSectionManagement => 'GESTION';

  @override
  String get financeHubPortfolioMgmtTitle => 'Gestion de portefeuille';

  @override
  String get financeHubPortfolioMgmtSub => 'Répartition des actifs';

  @override
  String get financeHubBudgetSub => 'Limites par catégorie';

  @override
  String get financeHubGoalsSub => 'Fonds d\'urgence, logement, vacances';

  @override
  String get financeHubSubscriptionsSub => 'Voir les actifs + inutilisés';

  @override
  String get financeHubNewsSub => 'Marché + portefeuille';

  @override
  String get financeHubRulesTitle => 'Règles de catégorie automatiques';

  @override
  String get financeHubRulesSub => 'Commerçant → catégorie';

  @override
  String get financeHeroNetWorthLabel => 'VALEUR NETTE';

  @override
  String get financeEntryAddIncomeTitle => 'Ajouter un revenu';

  @override
  String get financeEntryAddExpenseTitle => 'Ajouter une dépense';

  @override
  String get financeEntryAddSavingsTitle => 'Ajouter une épargne';

  @override
  String get financeEntryDefaultTitle => 'Finances';

  @override
  String get financeEntryNounIncome => 'Revenu';

  @override
  String get financeEntryNounExpense => 'Dépense';

  @override
  String get financeEntryNounSavings => 'Épargne';

  @override
  String get financeEntryNounRecord => 'Enregistrement';

  @override
  String get financeEntryTodaysTotal => 'Total du jour';

  @override
  String get financeEntryAmountLabel => 'MONTANT';

  @override
  String get financeEntryCategoryLabel => 'CATÉGORIE';

  @override
  String get financeEntryTargetInvestmentLabel => 'INVESTISSEMENT CIBLE';

  @override
  String get financeEntryNoteHint => 'Note (facultatif)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Enregistrer $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'ENREGISTREMENTS DE $noun DU JOUR';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Saisis un montant valide';

  @override
  String get financeQuickSaveButton => 'Enregistrer la transaction';

  @override
  String get financeQuickSegmentExpense => 'Dépense';

  @override
  String get financeQuickSegmentIncome => 'Revenu';

  @override
  String get financeQuickSegmentTransfer => 'Virement';

  @override
  String get financeQuickFieldDescription => 'Description';

  @override
  String get financeQuickFieldDate => 'Date';

  @override
  String get financeQuickFieldAccount => 'Compte';

  @override
  String get financeQuickFieldTag => 'Étiquette';

  @override
  String get financeQuickAddTagPlaceholder => '+ ajouter une étiquette';

  @override
  String get financeQuickCategoryLabel => 'CATÉGORIE';

  @override
  String get financeCategoryGroceries => 'Courses';

  @override
  String get financeCategoryFood => 'Restauration';

  @override
  String get financeCategoryTransport => 'Transport';

  @override
  String get financeCategoryBills => 'Factures';

  @override
  String get financeCategoryHealth => 'Santé';

  @override
  String get financeCategoryEntertainment => 'Divertissement';

  @override
  String get financeCategoryEducation => 'Éducation';

  @override
  String get financeCategoryOther => 'Autre';

  @override
  String get financeQuickAiCategorized =>
      'Je l\'ai marqué dans la catégorie « Courses ».';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Lieu + montant + heure → correspond au modèle du supermarché Migros. Si c\'est faux, modifie-le ci-dessous.';

  @override
  String get financeBudgetSectionCategories => 'CATÉGORIES';

  @override
  String get financeBudgetSectionFixedExpenses =>
      'DÉPENSES FIXES (automatiques)';

  @override
  String get financeRulesBackLabel => 'Finances';

  @override
  String get financeRulesNewRuleLink => '+ Nouvelle règle';

  @override
  String get financeRulesHeroTitle => 'Règles de catégorie\nautomatiques.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'RÈGLES D\'AUTO-CATÉGORIE · $count ACTIVES';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '« Lorsqu\'une transaction arrive, ces règles sont vérifiées dans l\'ordre ; la première catégorie correspondante est attribuée. »';

  @override
  String get financeRulesStatActive => 'règles actives';

  @override
  String get financeRulesStatTotal => 'règles au total';

  @override
  String get financeRulesStatAccuracy => 'taux de précision';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Règle « $name » supprimée';
  }

  @override
  String get financeRulesFooterNote =>
      'Les règles s\'exécutent dans l\'ordre. En l\'absence de correspondance, l\'IA propose une catégorie — valide-la ou corrige-la, et elle apprendra pour la prochaine fois.';

  @override
  String get financeRulesDismissDelete => 'Supprimer';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'priorité $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '« Aucune règle pour l\'instant. Ajoutes-en une pour que les transactions futures soient catégorisées automatiquement. »';

  @override
  String get financeRulesCreateFirstButton => '+ Créer la première règle';

  @override
  String get financeRulesEditorTitle => 'Nouvelle règle.';

  @override
  String get financeRulesEditorSubtitle =>
      '« Écris une condition, choisis la catégorie cible. Je la testerai sur la première transaction. »';

  @override
  String get financeRulesEditorIfLabel => 'SI';

  @override
  String get financeRulesFieldDescription => 'description';

  @override
  String get financeRulesFieldAmount => 'montant';

  @override
  String get financeRulesFieldAccount => 'compte';

  @override
  String get financeRulesContainsLabel => 'CONTIENT';

  @override
  String get financeRulesValueHint => 'starbucks, café';

  @override
  String get financeRulesAssignCategoryLabel => 'ATTRIBUER UNE CATÉGORIE';

  @override
  String get financeRulesCategoryHint => 'cafés';

  @override
  String get financeRulesApplyNote =>
      '« J\'appliquerai cette règle aux transactions des 30 derniers jours — les correspondances sont catégorisées automatiquement. »';

  @override
  String get financeRulesCancelButton => 'Annuler';

  @override
  String get financeRulesSaveButton => 'Enregistrer la règle';

  @override
  String get financeGoalsSectionActive => 'OBJECTIFS ACTIFS';

  @override
  String get financeGoalsSectionCompleted => 'TERMINÉS';

  @override
  String get financeGoalsHeaderLabel => 'PROGRESSION TOTALE DES OBJECTIFS';

  @override
  String get financeNewsSectionMarketSummary => 'RÉSUMÉ DU MARCHÉ';

  @override
  String get financeNewsHeroTitle => 'Les gros titres du jour.';

  @override
  String get financeNewsEmptyState => 'Aucune actualité.';

  @override
  String financeNewsErrorPrefix(Object error) {
    return 'Erreur : $error';
  }

  @override
  String get financeNewsSentimentPositive => 'Haussier';

  @override
  String get financeNewsSentimentNegative => 'Baissier';

  @override
  String get financeNewsSentimentNeutral => 'Neutre';

  @override
  String get financePortfolioSectionAllocation => 'RÉPARTITION';

  @override
  String get financePortfolioSectionHoldings => 'POSITIONS';

  @override
  String get financePortfolioSectionMonthlySummary => 'RÉSUMÉ MENSUEL';

  @override
  String get financePortfolioNetWorthLabel => 'VALEUR NETTE';

  @override
  String get financePortfolioLast30Days => '30 derniers jours';

  @override
  String get financeSubsBackLabel => 'Finances';

  @override
  String get financeSubsAddButton => '+ Ajouter un abonnement';

  @override
  String get financeSubsCancelBothLink => 'Annuler les deux →';

  @override
  String get financeSubsFooterNote =>
      'Les données d\'utilisation sont calculées à partir de tes relevés bancaires enregistrés + la fréquence d\'ouverture de l\'application.';

  @override
  String get financeSubsUnusedBadge => 'Inutilisé';

  @override
  String get healthTopBarLabel => 'Domaines · Santé';

  @override
  String get healthPillToday => 'Aujourd\'hui';

  @override
  String get healthPillTraining => 'Entraînement';

  @override
  String get healthPillNutrition => 'Nutrition';

  @override
  String get healthPillSleep => 'Sommeil';

  @override
  String get healthPillStress => 'Stress';

  @override
  String get healthPillMedication => 'Médicament';

  @override
  String get healthPillMeasurement => 'Mesure';

  @override
  String get healthPillBloodwork => 'Analyses de sang';

  @override
  String get healthAddRoutineLog => '+ Ajouter routine / journal';

  @override
  String get healthStressNowLevel => 'NIVEAU DE STRESS ACTUEL';

  @override
  String get healthStressCalm => 'Calme';

  @override
  String get healthStressVeryHigh => 'Très élevé';

  @override
  String get healthStressSaveNow => 'Enregistrer maintenant';

  @override
  String get healthLast24Hours => 'DERNIÈRES 24 HEURES';

  @override
  String get healthStressLevelLabel => 'Niveau de stress';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Stress $level/10 enregistré';
  }

  @override
  String get healthNewMeasurement => 'NOUVELLE MESURE';

  @override
  String get healthMeasurementType => 'Type de mesure';

  @override
  String get healthMeasureWeight => 'Poids (kg)';

  @override
  String get healthMeasureBodyFat => 'Masse grasse (%)';

  @override
  String get healthMeasureWaist => 'Tour de taille (cm)';

  @override
  String get healthMeasureHip => 'Hanches (cm)';

  @override
  String get healthMeasureChest => 'Poitrine (cm)';

  @override
  String get healthMeasureArm => 'Bras (cm)';

  @override
  String get healthValueLabel => 'Valeur';

  @override
  String get healthValueHintExample => 'ex. 75.5';

  @override
  String get healthSaveButton => 'Enregistrer';

  @override
  String get healthRecentMeasurements => 'MESURES RÉCENTES';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type : $value enregistré';
  }

  @override
  String get healthHubSheetTitle => 'Santé · Ajouter routine / journal';

  @override
  String get healthHubSheetSubtitle =>
      'Choisis un journal rapide, un modèle prêt ou le centre de gestion.';

  @override
  String get healthQuickLog => 'JOURNAL RAPIDE';

  @override
  String get healthAddActivity => 'Ajouter une activité';

  @override
  String get healthAddActivitySub =>
      'Entraînement, repas, mesure — dans un seul formulaire';

  @override
  String get healthReadyTemplates => 'MODÈLES PRÊTS';

  @override
  String get healthWorkoutPrograms => 'Programmes d\'entraînement';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programmes';

  @override
  String get healthNutritionPlans => 'Plans nutritionnels';

  @override
  String get healthNutritionPlansSub =>
      'Méditerranéen, Kéto, Jeûne intermittent, Sèche/Prise · 9 plans';

  @override
  String get healthHubMedsTitle => 'Medications';

  @override
  String get healthHubMedsSub => 'Track what you take and when';

  @override
  String get healthHubStretchTitle => 'Stretching program';

  @override
  String get healthHubStretchSub => 'Mobility routine, step by step';

  @override
  String get healthSupplementStacks => 'Piles de compléments';

  @override
  String get healthSupplementStacksSub =>
      'Matin, soir, pré-entraînement · 8 piles';

  @override
  String get healthManagement => 'GESTION';

  @override
  String get healthTrainingManagementMenu => 'Gestion de l\'entraînement';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, série, progression';

  @override
  String get healthNutritionManagementMenu => 'Gestion de la nutrition';

  @override
  String get healthNutritionManagementMenuSub =>
      'Objectif de macros, modèle de repas';

  @override
  String get healthMedsSupplementMenu => 'Médicaments et compléments';

  @override
  String get healthMedsSupplementMenuSub => 'Régime actif';

  @override
  String get healthRoutinesMenu => 'Routines';

  @override
  String get healthRoutinesMenuSub => 'Protocole matin/soir';

  @override
  String get healthTimelineMenu => 'Chronologie de santé';

  @override
  String get healthTimelineMenuSub => 'Événements, jalons';

  @override
  String get healthRecoveryMenu => 'Analyse de récupération';

  @override
  String get healthRecoveryMenuSub => 'VFC, sommeil, charge de stress';

  @override
  String get healthStressAnalyticsMenu => 'Analytique du stress';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, fréquence';

  @override
  String get healthPss10Menu => 'Échelle PSS-10';

  @override
  String get healthPss10MenuSub => '10 questions · stress perçu';

  @override
  String get healthIntegrationsMenu => 'Intégrations santé';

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
  String get healthReadinessLabel => 'PRÉPARATION';

  @override
  String get healthMetricMovement => 'Mouvement';

  @override
  String healthErrorWithDetail(Object error) {
    return 'Erreur : $error';
  }

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGIE ET CONSTANTES';

  @override
  String get healthVitalTrendsTitle => 'Tendances vitales et panel.';

  @override
  String get healthVitalTrendsHeader => 'TENDANCES VITALES';

  @override
  String get healthBloodPanelHeader => 'PANEL SANGUIN';

  @override
  String get healthLastBloodPanel => 'Dernier panel sanguin';

  @override
  String get healthStatusNormal => 'Normal';

  @override
  String get healthNutrientPanelHeader => 'PANEL NUTRITIONNEL';

  @override
  String get healthStatusLow => 'Bas';

  @override
  String get healthRecordsHeader => 'DOSSIERS DE SANTÉ';

  @override
  String get healthAllergies => 'Allergies';

  @override
  String get healthNotRecorded => 'Non enregistré';

  @override
  String get healthVitalHeartRate => 'Fréquence cardiaque';

  @override
  String get healthVitalBloodOxygen => 'Oxygène sanguin';

  @override
  String get healthVitalBodyTemp => 'Température corporelle';

  @override
  String get healthVitalBloodGlucose => 'Glycémie';

  @override
  String get healthBodyTopBarLabel => 'Santé · Corps';

  @override
  String get healthBodyTrackingTitle => 'Suivi corporel.';

  @override
  String get healthWeightTrend90d => 'TENDANCE DU POIDS · 90 JOURS';

  @override
  String get healthLast5Measurements => '5 DERNIÈRES MESURES';

  @override
  String get healthNewMeasurementButton => '+ Nouvelle mesure';

  @override
  String get healthFromSmartScale => 'Récupérer depuis la balance connectée';

  @override
  String get healthNutritionTopBarLabel => 'Santé · Nutrition';

  @override
  String get healthDailyNutritionHeader => 'NUTRITION QUOTIDIENNE';

  @override
  String get healthTodaysBalanceTitle => 'L\'équilibre du jour.';

  @override
  String get healthMealTimelineHeader => 'CHRONOLOGIE DES REPAS';

  @override
  String get healthLowProteinWarning =>
      'Faible apport en protéines — tu pourrais envisager un shake protéiné.';

  @override
  String get healthMacroCalories => 'Calories';

  @override
  String get healthMacroProtein => 'Protéines';

  @override
  String get healthMacroCarbs => 'Glucides';

  @override
  String get healthMacroFat => 'Lipides';

  @override
  String get healthTrainingTopBarLabel => 'Santé · Entraînement';

  @override
  String get healthFitnessBodyHeader => 'FITNESS ET CORPS';

  @override
  String get healthTrainingFormTitle => 'Entraînement et forme.';

  @override
  String get healthWeeklyProgressHeader => 'PROGRESSION HEBDOMADAIRE';

  @override
  String get healthSparklineSoon => 'Sparkline (bientôt)';

  @override
  String get healthTrainingProgramHeader => 'PROGRAMME D\'ENTRAÎNEMENT';

  @override
  String get healthNoPlan => 'Aucun plan';

  @override
  String healthActiveMinutes(Object minutes) {
    return '$minutes minutes actives';
  }

  @override
  String get healthBodyCompositionHeader => 'COMPOSITION CORPORELLE';

  @override
  String get healthNoDataYet => 'Pas encore de données.';

  @override
  String get healthStatWeight => 'Poids';

  @override
  String get healthStatFat => 'Graisse';

  @override
  String get healthStatMuscle => 'Muscle';

  @override
  String get healthWellnessTopBarLabel => 'Santé · Score de bien-être';

  @override
  String get healthWellnessScoreTitle => 'Score de bien-être';

  @override
  String get healthDailyReadinessSubtitle => 'Préparation quotidienne';

  @override
  String get healthTotalWellness => 'Bien-être total';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Faible confiance ($percent%). Certaines données manquent (Sommeil, VFC ou Activité).';
  }

  @override
  String get healthDomainDistribution => 'RÉPARTITION PAR DOMAINE';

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
  String get healthFactors => 'Facteurs';

  @override
  String get healthSuggestion => 'Suggestion';

  @override
  String get healthMedicalDisclaimer =>
      'À titre informatif ; ne constitue pas un avis médical.';

  @override
  String get healthMedTopBarLabel => 'Santé · Médicament';

  @override
  String get healthMedSupplementHeader => 'MÉDICAMENTS ET COMPLÉMENTS';

  @override
  String get healthTodaysScheduleTitle => 'Le programme du jour.';

  @override
  String get healthTodaysScheduleHeader => 'PROGRAMME DU JOUR';

  @override
  String get healthNoMedsToday => 'Aucun médicament prévu pour aujourd\'hui.';

  @override
  String get healthInteractionWarning => 'Avertissement d\'interaction';

  @override
  String get healthInteractionWarningBody =>
      'Le magnésium et les antibiotiques peuvent interagir s\'ils sont pris dans un intervalle de 2 heures.';

  @override
  String get healthSupplementStackHeader => 'PILE DE COMPLÉMENTS';

  @override
  String healthMedSaveFailedSnack(Object error) {
    return 'Impossible d\'enregistrer le médicament : $error';
  }

  @override
  String get healthVitalsTopBarLabel => 'Santé · Constantes';

  @override
  String get healthVitalSignalsTitle => 'Signaux vitaux.';

  @override
  String get healthBloodworkTopBarLabel =>
      'Santé · Biologie · Analyses de sang';

  @override
  String get healthAllMarkersTitle => 'Tous les marqueurs.';

  @override
  String healthMarkersOutOfRangeMeta(Object count) {
    return '$count MARQUEURS · 3 HORS PLAGE';
  }

  @override
  String get healthAddPanelButton => '+ Ajouter un panel';

  @override
  String get healthDownloadPdf => 'Télécharger en PDF';

  @override
  String get healthShareWithDoctor => 'Partager avec le médecin';

  @override
  String get healthBloodworkFooterHelp =>
      'Glisse-dépose les PDF de panels ou prends une photo — l\'IA extrait les marqueurs automatiquement. Les plages de référence sont normalisées selon le laboratoire.';

  @override
  String get healthBloodworkEntryTitle => 'Nouvelle entrée';

  @override
  String get healthMarkerLabel => 'Marqueur';

  @override
  String get healthNoteOptionalHint => 'Note (facultatif)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker enregistré';
  }

  @override
  String get healthMarkerSearchHint => 'Rechercher un marqueur…';

  @override
  String get healthStatusOutOfOptimal => 'Hors de l\'optimum';

  @override
  String get healthMarkerNotFound => 'Marqueur introuvable';

  @override
  String get healthEnterNewValue => 'Saisir une nouvelle valeur';

  @override
  String get healthReferenceRange => 'Plage de référence';

  @override
  String get healthStatusOptimal => 'Optimal';

  @override
  String get healthStatusBorderlineLong => 'Limite';

  @override
  String get healthStatusHigh => 'Élevé';

  @override
  String get healthWhenLow => 'Quand c\'est bas';

  @override
  String get healthWhenHigh => 'Quand c\'est élevé';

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
  String get healthTrainingManagementTitle => 'Gestion de l\'entraînement';

  @override
  String get healthAddProgram => 'Ajouter un programme';

  @override
  String get healthMedsManagementTitle => 'Médicaments et compléments';

  @override
  String get healthNutritionLabTitle => 'Labo de nutrition';

  @override
  String get healthRoutinesManagementTitle =>
      'Routines quotidiennes et hebdomadaires';

  @override
  String get healthPss10ScreenTitle => 'Évaluation PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Chronologie de santé';

  @override
  String get healthConnectScreenTitle => 'Intégrations santé';

  @override
  String get healthAnalyticsScreenTitle => 'Analytique de santé';

  @override
  String homeTopBarAreas(Object date) {
    return '5 domaines · $date';
  }

  @override
  String get homeDomainHealth => 'Santé';

  @override
  String get homeDomainFinance => 'Finances';

  @override
  String get homeDomainEducation => 'Éducation';

  @override
  String get homeDomainLife => 'Vie';

  @override
  String get homeDomainVehicle => 'Véhicule';

  @override
  String homeVehicleWithName(Object name) {
    return 'Véhicule · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'aucun véhicule ajouté';

  @override
  String homeVehicleService(Object date) {
    return 'entretien $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '$hours h de sommeil';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Série $days jours';
  }

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes min aujourd\'hui';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total tâches';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Alignement $score/10';
  }

  @override
  String homeMetricHabits(Object count) {
    return '$count habitudes';
  }

  @override
  String get lifeTopBarHome => 'Domaines · Vie';

  @override
  String get lifeTopBarHabits => 'Vie · Habitudes';

  @override
  String get lifeTopBarQuarterlyPlan => 'Vie · Plan trimestriel';

  @override
  String get lifeTopBarGoals => 'Vie · Objectifs';

  @override
  String get lifeTopBarCharacter => 'Vie · Caractère';

  @override
  String get lifeTopBarMeditation => 'Vie · Méditation';

  @override
  String get lifeTopBarBreathing => 'Vie · Respiration';

  @override
  String get lifeTopBarVision => 'Vie · Vision';

  @override
  String get lifeTopBarLifestyle => 'Vie · Mode de vie';

  @override
  String get lifeTopBarFreedom => 'Vie · Simulateur de liberté';

  @override
  String get lifeTopBarGratitude => 'Vie · Gratitude';

  @override
  String get lifeCenterScreenTitle => 'Centre de vie';

  @override
  String get lifePillToday => 'Aujourd\'hui';

  @override
  String get lifePillGoals => 'Objectifs';

  @override
  String get lifePillAlignment => 'Alignement';

  @override
  String get lifePillCharacter => 'Caractère';

  @override
  String get lifePillVision => 'Vision';

  @override
  String get lifeRoleTagPsychologist => 'PSYCHOLOGUE';

  @override
  String get lifeAddLife => '+ Ajouter à la vie';

  @override
  String get lifeHeroAlignmentThisMonth => 'ALIGNEMENT CE MOIS-CI';

  @override
  String get lifeTodayAlignmentQuestion =>
      'À QUEL POINT ÉTAIS-TU ALIGNÉ SUR TES VALEURS AUJOURD\'HUI ?';

  @override
  String get lifeTodayHabits => 'HABITUDES DU JOUR';

  @override
  String get lifeTodayJournal => 'JOURNAL DU JOUR';

  @override
  String get lifeHabitsLoading => 'Chargement des habitudes…';

  @override
  String get lifeNoHabitsYet => 'Pas encore d\'habitudes.';

  @override
  String get lifeAddHabit => 'Ajouter une habitude';

  @override
  String get lifeGoalsLoading => 'Chargement des objectifs…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Aucun plan trimestriel actif.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Créer un plan trimestriel';

  @override
  String get lifeGoalTotal => 'TOTAL';

  @override
  String get lifeThisQuarter => 'Ce trimestre';

  @override
  String get lifeMonthlyAlignmentTrend => 'TENDANCE D\'ALIGNEMENT MENSUELLE';

  @override
  String get lifeTrendThisWeek => 'Cette semaine';

  @override
  String get lifeTrendAverage => 'Moyenne';

  @override
  String get lifeTrendLastWeek => 'Semaine dernière';

  @override
  String get lifeTrendTwoWeeksAgo => 'Il y a 2 semaines';

  @override
  String get lifeTrendThreeWeeksAgo => 'Il y a 3 semaines';

  @override
  String get lifeTrendMonthly => 'Mensuel';

  @override
  String get lifeTrendRising => 'en hausse';

  @override
  String get lifeTrendFalling => 'en baisse';

  @override
  String get lifeTrendNotEnoughData => 'Pas encore assez de données';

  @override
  String get lifeCharacterEmptyMessage =>
      'Gère tes traits de caractère dans l\'écran dédié de la ferme.';

  @override
  String get lifeOpenCharacterFarm => 'Ouvrir la ferme de caractère';

  @override
  String get lifeVisionEmptyMessage =>
      'Écris tes visions à 1/3/5/10 ans dans le carnet dédié.';

  @override
  String get lifeOpenVisionNotebook => 'Ouvrir le carnet de vision';

  @override
  String get lifeJournalHint => 'À quoi penses-tu aujourd\'hui ?';

  @override
  String get lifeSaveArrow => 'Enregistrer →';

  @override
  String get lifeJournalDefaultTitle => 'Journal';

  @override
  String get lifeJournalSaved => 'Journal enregistré';

  @override
  String get lifeHubTitle => 'Vie · Ajouter';

  @override
  String get lifeHubSubtitle =>
      'Objectifs, modèles, outils — tout dans un seul menu.';

  @override
  String get lifeHubSectionGoalMgmt => 'OBJECTIFS ET GESTION';

  @override
  String get lifeHubNewGoal => 'Nouvel objectif';

  @override
  String get lifeHubNewGoalSub => 'Créer un objectif SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Plan trimestriel';

  @override
  String get lifeHubQuarterlyPlanSub => '12 semaines · vision → tâche';

  @override
  String get lifeHubHabits => 'Habitudes';

  @override
  String get lifeHubHabitsSub => 'Suivi + progression';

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
  String get lifeHubSectionTemplates => 'MODÈLES DE VIE';

  @override
  String get lifeHubHabitFrameworks => 'Cadres d\'habitudes';

  @override
  String get lifeHubMeditationPrograms => 'Programmes de méditation';

  @override
  String get lifeHubBreathingExercises => 'Exercices de respiration';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratitude et journal';

  @override
  String get lifeHubGoalFrameworks => 'Cadres d\'objectifs';

  @override
  String get lifeHubSectionTools => 'OUTILS DE VIE';

  @override
  String get lifeHubProjects => 'Projets';

  @override
  String get lifeHubProjectsSub => 'Projets du trimestre actif';

  @override
  String get lifeHubCharacterFarm => 'Ferme de caractère';

  @override
  String get lifeHubCharacterFarmSub => '6 traits · habitudes à long terme';

  @override
  String get lifeHubVisionNotebook => 'Carnet de vision';

  @override
  String get lifeHubVisionNotebookSub => 'Rêves à 1/3/5/10 ans';

  @override
  String get lifeHubFreedomSimulator => 'Simulateur de liberté';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Revenu passif vs autonomie des dépenses';

  @override
  String get lifeHubLifeJournal => 'Journal de vie';

  @override
  String get lifeHubLifeJournalSub =>
      'Ressenti du moment + réflexion quotidienne';

  @override
  String get lifeHubBreathingSub => 'Écran de pratique';

  @override
  String get lifeHubGratitudeJournal => 'Journal de gratitude';

  @override
  String get lifeHubGratitudeJournalSub => '3 éléments · rituel du soir';

  @override
  String get lifeHubMeditationProgramsSub => '6 programmes · 7-30 jours';

  @override
  String get lifeHabitsTitle => 'Habitudes';

  @override
  String get lifeHabitsEmptyTitle => 'Aucune habitude ajoutée pour l\'instant';

  @override
  String get lifeHabitsEmptyHint =>
      'Appuie sur le bouton + ci-dessous pour commencer';

  @override
  String get lifeHabitsAllDone => 'Génial ! Toutes les habitudes sont faites !';

  @override
  String get lifeHabitsKeepGoing => 'Continue, tu y es presque !';

  @override
  String get lifeHabitChained => 'Enchaîné';

  @override
  String get lifeNewHabit => 'Nouvelle habitude';

  @override
  String get lifeHabitNameHint => 'Nom de l\'habitude...';

  @override
  String get lifeChooseIcon => 'Choisir une icône';

  @override
  String get lifeFrequency => 'Fréquence';

  @override
  String get lifeFreqDaily => 'Chaque jour';

  @override
  String get lifeFreqWeekdays => 'En semaine';

  @override
  String get lifeFreqWeekends => 'Week-end';

  @override
  String get lifeFreqCustom => 'Personnalisé';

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
  String get lifeAddHabitButton => 'Ajouter une habitude';

  @override
  String get lifeQpEmptyTitle => 'Aucun plan trimestriel actif';

  @override
  String get lifeQpEmptyBody =>
      'Crée un plan de 12 semaines et\noriente ton énergie vers l\'essentiel.';

  @override
  String get lifeQpCreateButton => 'Créer un plan trimestriel';

  @override
  String get lifeQpNotStarted => 'Le plan n\'a pas encore commencé';

  @override
  String get lifeQpCompleted => 'Plan terminé';

  @override
  String get lifeQpVision => 'Vision';

  @override
  String get lifeQpVisionPlaceholder =>
      'Appuie pour écrire ta vision trimestrielle...';

  @override
  String get lifeQpAddFirstGoal =>
      'Appuie sur + pour ajouter ton premier objectif (4 max.)';

  @override
  String get lifeQpTimelineTitle => 'Chronologie de 12 semaines';

  @override
  String get lifeQpVisionStatementTitle => 'Énoncé de vision';

  @override
  String get lifeQpVisionHint => 'De quoi veux-tu que ce trimestre parle ?';

  @override
  String get lifeSave => 'Enregistrer';

  @override
  String get lifeNewGoalTitle => 'Nouvel objectif';

  @override
  String get lifeEditGoalTitle => 'Modifier l\'objectif';

  @override
  String get lifeGoalName => 'Nom de l\'objectif';

  @override
  String get lifeDescriptionOptional => 'Description (facultatif)';

  @override
  String get lifeModule => 'Module';

  @override
  String get lifeTargetValue => 'Valeur cible';

  @override
  String get lifeUnit => 'Unité';

  @override
  String get lifeCurrentValue => 'Valeur actuelle';

  @override
  String get lifePriorityRange => 'Priorité (1-4)';

  @override
  String get lifeAdd => 'Ajouter';

  @override
  String get lifeUpdate => 'Mettre à jour';

  @override
  String get lifeModuleHealth => 'Santé';

  @override
  String get lifeModuleEducation => 'Éducation';

  @override
  String get lifeModuleFinance => 'Finances';

  @override
  String get lifeModuleLife => 'Vie';

  @override
  String get lifeDeleteGoalTitle => 'Supprimer l\'objectif';

  @override
  String get lifeCancel => 'Annuler';

  @override
  String get lifeDelete => 'Supprimer';

  @override
  String get lifeDeletePlanTitle => 'Supprimer le plan';

  @override
  String get lifeDeletePlanConfirm =>
      'Veux-tu vraiment supprimer ce plan trimestriel ?';

  @override
  String get lifeCenterDailyAlignment => 'ALIGNEMENT QUOTIDIEN';

  @override
  String get lifeCenterScoreEducation => 'Éducation';

  @override
  String get lifeCenterScoreHealth => 'Santé';

  @override
  String get lifeCenterScoreFinance => 'Finances';

  @override
  String get lifeCenterScoreLifeCenter => 'Centre de vie';

  @override
  String get lifeCenterScoreSleep => 'Sommeil';

  @override
  String get lifeCenterLongTermQuestion =>
      'QU\'AS-TU FAIT AUJOURD\'HUI POUR TES OBJECTIFS À LONG TERME ?';

  @override
  String get lifeCenterEntryHint =>
      'Ex. : 2 h de révision pour l\'examen, 3 candidatures envoyées...';

  @override
  String get lifeCenterCategory => 'CATÉGORIE';

  @override
  String get lifeCenterAddEntry => 'Ajouter une entrée';

  @override
  String get lifeCenterNoEntries =>
      'Pas encore d\'entrées. Réfléchis à ta progression.';

  @override
  String get lifeCenterEmptyEntryWarning =>
      'Écris quelque chose sur ta progression';

  @override
  String get lifeGoalCreateTitle => 'Créer un objectif';

  @override
  String get lifeGoalCreateSubtitle => 'Définis un objectif SMART';

  @override
  String get lifeGoalInfoSection => 'Détails de l\'objectif';

  @override
  String get lifeGoalFieldTitle => 'Titre';

  @override
  String get lifeGoalTitleHint => 'Le nom de ton objectif';

  @override
  String get lifeGoalFieldDescription => 'Description';

  @override
  String get lifeGoalDescriptionHint => 'Décris ton objectif en détail';

  @override
  String get lifeGoalCategory => 'Catégorie';

  @override
  String get lifeGoalCatHealth => 'Santé';

  @override
  String get lifeGoalCatFinance => 'Finances';

  @override
  String get lifeGoalCatEducation => 'Éducation';

  @override
  String get lifeGoalCatCareer => 'Carrière';

  @override
  String get lifeGoalCatRelationships => 'Relations';

  @override
  String get lifeGoalCatPersonalGrowth => 'Développement personnel';

  @override
  String get lifeGoalTermType => 'Type d\'échéance';

  @override
  String get lifeGoalTermShort => 'Court terme';

  @override
  String get lifeGoalTermShortRange => '1-3 mois';

  @override
  String get lifeGoalTermMedium => 'Moyen terme';

  @override
  String get lifeGoalTermMediumRange => '3-12 mois';

  @override
  String get lifeGoalTermLong => 'Long terme';

  @override
  String get lifeGoalTermLongRange => '1-5 ans';

  @override
  String get lifeGoalMeasurable => 'Objectif mesurable';

  @override
  String get lifeGoalTargetValue => 'Valeur cible';

  @override
  String get lifeGoalUnit => 'Unité';

  @override
  String get lifeGoalUnitHint => 'km, €, livres...';

  @override
  String get lifeGoalDeadline => 'Échéance';

  @override
  String get lifeGoalPickDate => 'Choisir une date...';

  @override
  String get lifeGoalMilestones => 'Jalons';

  @override
  String get lifeGoalAddMilestone => 'Ajouter un jalon';

  @override
  String get lifeGoalPriority => 'Priorité';

  @override
  String get lifeGoalPriorityLow => 'Faible';

  @override
  String get lifeGoalPriorityMedium => 'Moyenne';

  @override
  String get lifeGoalPriorityHigh => 'Élevée';

  @override
  String get lifeGoalPriorityCritical => 'Critique';

  @override
  String get lifeGoalCreateButton => 'Créer l\'objectif';

  @override
  String get lifeGoalActiveGoals => 'Objectifs actifs';

  @override
  String get lifeMilestoneDialogTitle => 'Jalon';

  @override
  String get lifeMilestoneNameHint => 'Nom du sous-objectif';

  @override
  String get lifeMilestoneDateOptional => 'Choisir une date (facultatif)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Saisis un titre d\'objectif';

  @override
  String get lifeGoalCreated => 'Objectif créé';

  @override
  String get lifeLifestyleHubTitle => 'Hub style de vie';

  @override
  String get lifeLifestyleTabWatch => 'À regarder';

  @override
  String get lifeLifestyleTabLibrary => 'Bibliothèque';

  @override
  String get lifeLifestyleTabPlay => 'Jeux';

  @override
  String get lifeLifestyleAddComingSoon => 'Bientôt : ajout d\'activité';

  @override
  String get lifeLifestyleEmptyWatch => 'Pas encore de films ou de séries';

  @override
  String get lifeLifestyleEmptyRead => 'Pas encore de livres';

  @override
  String get lifeLifestyleEmptyPlay => 'Pas encore de jeux ou de loisirs';

  @override
  String get lifeMeditationTitle => 'Programmes de méditation';

  @override
  String get lifeMeditationSubtitle =>
      'Pratiques guidées du débutant à l\'avancé';

  @override
  String get lifeMeditationSessions => 'SÉANCES';

  @override
  String get lifeMeditationStart => 'DÉMARRER LE PROGRAMME';

  @override
  String get lifeBreathingTitle => '4 minutes de respiration.';

  @override
  String get lifeBreathingPhaseInhale => 'inspire';

  @override
  String get lifeBreathingPhaseHold => 'retiens';

  @override
  String get lifeBreathingPhaseExhale => 'expire';

  @override
  String get lifeBreathingRhythm => 'RYTHME';

  @override
  String get lifeBreathingPatternBox => 'box';

  @override
  String get lifeBreathingPatternCalm => 'calme';

  @override
  String get lifeBreathingPatternBalance => 'équilibre';

  @override
  String get lifeBreathingPatternLong => 'long';

  @override
  String get lifeBreathingPause => 'Pause';

  @override
  String get lifeBreathingResume => 'Reprendre';

  @override
  String get lifeCharacterTitle => 'Ferme de caractère.';

  @override
  String get lifeCharacterAvgLast30d => 'MOYENNE · 30 DERNIERS J';

  @override
  String get lifeCharacterFooter =>
      'Les scores de traits sont calculés automatiquement à partir de la corrélation des données de journal, d\'habitudes, de finances et d\'humeur. Ils ne peuvent pas être modifiés manuellement — ils évoluent en vivant.';

  @override
  String get lifeFreedomTitle => 'Combien de temps avant la liberté ?';

  @override
  String get lifeFreedomNetWorth => 'Valeur nette';

  @override
  String get lifeFreedomPassiveIncome => 'Revenu passif';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ mois · dividendes + intérêts';

  @override
  String get lifeFreedomMonthlySpendLabel => 'Ce que tu veux dépenser par mois';

  @override
  String get lifeFreedomAssumptions => 'HYPOTHÈSES';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'DCA mensuel';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'Rendement annuel attendu';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflation';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Retrait sûr';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Capital cible';

  @override
  String get lifeFreedomDisclaimer =>
      'Ceci est une estimation, pas un conseil en investissement. Tu peux ajuster le modèle via les hypothèses.';

  @override
  String get lifeGratitudeTitle => 'La gratitude du jour.';

  @override
  String get lifeGratitudePrompt => '« 3 choses pour aujourd\'hui... »';

  @override
  String get lifeGratitudeHint1 => 'Première chose...';

  @override
  String get lifeGratitudeHint2 => 'Deuxième chose...';

  @override
  String get lifeGratitudeHint3 => 'Troisième chose...';

  @override
  String get lifeGratitudeSkip => 'Passer';

  @override
  String get lifeGratitudeSaved => 'Gratitude du jour enregistrée.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'MOTIF DES 7 DERNIERS JOURS';

  @override
  String get lifeVisionYear1 => 'Dans 1 an.';

  @override
  String get lifeVisionYear3 => 'Dans 3 ans.';

  @override
  String get lifeVisionYear5 => 'Dans 5 ans.';

  @override
  String get lifeVisionYear10 => 'Dans 10 ans.';

  @override
  String get lifeVisionEdit => 'Modifier';

  @override
  String get lifeVisionChipFamily => '+ famille';

  @override
  String get lifeVisionChipPlace => '+ lieu';

  @override
  String get lifeVisionChipWork => '+ travail';

  @override
  String get lifeVisionChipHabit => '+ habitude';

  @override
  String get lifeVisionChipRelationship => '+ relation';

  @override
  String get lifeVisionFooter =>
      'Ta vision nourrit tes objectifs et le panneau d\'alignement. Voir l\'alignement des objectifs →';

  @override
  String get lifeProjectDetailHeader => 'DÉTAILS DU PROJET';

  @override
  String get lifeProjectStatus => 'STATUT';

  @override
  String get lifeProjectCompleted => 'Terminé';

  @override
  String get lifeProjectInProgress => 'En cours';

  @override
  String get lifeProjectMilestones => 'JALONS';

  @override
  String get lifeProjectRequiredResources => 'RESSOURCES REQUISES';

  @override
  String get miscVehicleTopBarLabel => 'Domaines · Véhicule';

  @override
  String get miscVehicleHubChip => '+ Carburant / Entretien / Modèle';

  @override
  String get miscVehiclePillToday => 'Aujourd\'hui';

  @override
  String get miscVehiclePillService => 'Entretien';

  @override
  String get miscVehiclePillInsurance => 'Assurance';

  @override
  String get miscVehiclePillFuel => 'Carburant';

  @override
  String get miscVehiclePillCost => 'Coût';

  @override
  String get miscVehiclePillVehicles => 'Véhicules';

  @override
  String get miscVehicleHubSheetTitle => 'Véhicule · Ajouter';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Ajoutez du carburant, un entretien, une dépense ou un modèle d\'entretien.';

  @override
  String get miscVehicleSectionQuickAdd => 'AJOUT RAPIDE';

  @override
  String get miscVehicleQuickFuelTitle => 'Plein de carburant';

  @override
  String get miscVehicleQuickFuelSub => 'Litres, prix, station';

  @override
  String get miscVehicleQuickServiceTitle => 'Enregistrement d\'entretien';

  @override
  String get miscVehicleQuickServiceSub => 'Huile, filtre, pièces';

  @override
  String get miscVehicleQuickExpenseTitle => 'Dépense';

  @override
  String get miscVehicleQuickExpenseSub => 'Stationnement, péage, assurance';

  @override
  String get miscVehicleSectionTemplates => 'MODÈLES D\'ENTRETIEN';

  @override
  String get miscVehicleTplScheduleTitle => 'Calendrier d\'entretien';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · standard';

  @override
  String get miscVehicleTplByFuelTitle => 'Par type de carburant';

  @override
  String get miscVehicleTplByFuelSub =>
      'Essence, diesel, spécifique hybride/VE';

  @override
  String get miscVehicleTplSeasonalTitle => 'Préparation saisonnière';

  @override
  String get miscVehicleTplSeasonalSub => 'Hiver (octobre) · Été (mars)';

  @override
  String get miscVehicleKpiConsumption => 'CONSOMMATION';

  @override
  String get miscVehicleKpiConsumptionSub => 'moy. 30 derniers jours';

  @override
  String get miscVehicleKpiThisMonth => 'CE MOIS-CI';

  @override
  String get miscVehicleKpiMonthly => 'MENSUEL';

  @override
  String get miscVehicleKpiMonthlySub => 'carburant + entretien';

  @override
  String get miscProgramsTopBarLabel => 'Programmes';

  @override
  String get miscProgramsHeroSubtitle =>
      'Une structure sur plusieurs jours, une évolution progressive. Un changement bien plus profond qu\'une simple habitude.';

  @override
  String get miscSectionActive => 'ACTIF';

  @override
  String get miscProgramUnknown => 'Inconnu';

  @override
  String get miscProgramsSectionLibrary => 'BIBLIOTHÈQUE';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Jour $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(Object days) {
    return '$days jours';
  }

  @override
  String get miscProgramCtaActive => 'Actif';

  @override
  String get miscProgramStart => 'Démarrer le programme';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Vous avez démarré le programme \"$name\"';
  }

  @override
  String miscLoadFailed(Object error) {
    return 'Échec du chargement : $error';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Programme';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Jour $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '\"$name\" repris';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ Jour $day terminé · $count nouvelles routines ajoutées';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Jour $day terminé';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '\"$name\" redémarré';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Vous avez démarré le programme \"$name\"';
  }

  @override
  String get miscProgramStartButton => 'Démarrer le programme';

  @override
  String get miscProgramSectionDays => 'JOURS';

  @override
  String get miscProgramPauseButton => 'Mettre le programme en pause';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" en pause — reprenez quand vous voulez';
  }

  @override
  String get miscProgramAbandonTitle => 'Quitter le programme ?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\" sera arrêté. Votre progression est enregistrée et vous pouvez recommencer à tout moment.';
  }

  @override
  String get miscCancel => 'Annuler';

  @override
  String get miscProgramAbandonConfirm => 'Quitter';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" arrêté';
  }

  @override
  String get miscProgramAbandonFooter => 'Quitter le programme';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Jour $day';
  }

  @override
  String get miscProgramPausedBadge => 'EN PAUSE';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\" est en pause. Reprenez quand vous voulez — vous repartirez du jour où vous vous êtes arrêté, aucun jour perdu.';
  }

  @override
  String get miscProgramResumeButton => 'Reprendre';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'AUJOURD\'HUI — JOUR $day';
  }

  @override
  String get miscProgramTodayDone => 'Terminé aujourd\'hui ✓';

  @override
  String get miscProgramCompleteToday => 'Terminer aujourd\'hui';

  @override
  String get miscProgramFinishedBadge => 'TERMINÉ';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days jours terminés 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Créez votre propre routine dans Smart Builder';

  @override
  String get miscProgramRestartButton => 'Redémarrer le programme';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'SEMAINE $week · TA LETTRE';
  }

  @override
  String get miscProgramLetterPreparing => 'Préparation de ta lettre…';

  @override
  String get miscZRaporuTopBarLabel => 'Vie · Rapport Z';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count rapports';
  }

  @override
  String get miscZRaporuTitle => 'Rapport Z quotidien';

  @override
  String get miscZRaporuSubtitle => 'Résumez votre journée en 5 minutes';

  @override
  String get miscZRaporuMicroTip =>
      'Améliorez la régularité de votre rapport Z quotidien ! Vous avez envoyé 4 rapports ces 7 derniers jours.';

  @override
  String get miscZRaporuRecording => 'Enregistrement...';

  @override
  String get miscZRaporuTapToSpeak => 'Appuyez pour parler';

  @override
  String get miscZRaporuTextHint => 'Ou écrivez ici...';

  @override
  String get miscZRaporuExtractFields => 'Domaines à extraire';

  @override
  String get miscZRaporuModuleHealth => 'Santé';

  @override
  String get miscZRaporuModuleFinance => 'Finances';

  @override
  String get miscZRaporuModuleEducation => 'Éducation';

  @override
  String get miscZRaporuModuleLife => 'Vie';

  @override
  String get miscZRaporuSubmit => 'Envoyer mon rapport';

  @override
  String get miscZRaporuExtractedData => 'Données extraites';

  @override
  String get miscZRaporuPreviousReports => 'Rapports précédents';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count données extraites';
  }

  @override
  String get miscZRaporuEnterTextOrRecord =>
      'Veuillez saisir du texte ou enregistrer';

  @override
  String get miscZRaporuProcessing => 'Traitement du rapport...';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMATION';

  @override
  String get miscPaywallDisclaimerBody =>
      'L\'abonnement se renouvelle automatiquement à la fin de chaque période ; vous pouvez annuler à tout moment. Le paiement est prélevé via l\'App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Droit de rétractation';

  @override
  String get miscPaywallTermsOfUse => 'Conditions d\'utilisation';

  @override
  String get miscPaywallPrivacyNotice => 'Avis de confidentialité';

  @override
  String get miscPaywallFree => 'Gratuit';

  @override
  String get miscPaywallProductUnavailable =>
      'Le produit sélectionné ne peut pas être récupéré depuis la boutique pour le moment. Réessayez dans quelques secondes.';

  @override
  String get miscPaywallPurchasePending =>
      'Votre achat est en attente d\'approbation. Vous serez prévenu une fois confirmé.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Échec de la restauration : $error';
  }

  @override
  String miscPaywallPurchaseFailed(Object error) {
    return 'Échec de l\'achat : $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain est une fonctionnalité Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Démarrez votre abonnement pour débloquer tous les domaines et accéder aux analyses avancées.';

  @override
  String get miscPaywallUpgrade => 'Améliorer';

  @override
  String get miscWeeklyTopBarLabel => 'Vie · Réflexion';

  @override
  String get miscWeeklyTitle => 'Rapport Z';

  @override
  String get miscWeeklySectionEssence => 'L\'ESSENCE DE CETTE SEMAINE';

  @override
  String get miscWeeklyAiRoleTag => 'RÉFLEXION · IA';

  @override
  String get miscWeeklySectionRetreat => 'RETRAITE EN 3 QUESTIONS';

  @override
  String get miscErrorStateTitle => 'Une erreur s\'est produite';

  @override
  String get onboardingConsentDialogTitle => 'Dernières confirmations';

  @override
  String get onboardingConsentIntro =>
      'Avant de commencer à utiliser LifeOS, nous avons besoin des confirmations suivantes :';

  @override
  String get onboardingConsentPrivacyTitle =>
      'J\'ai lu et j\'accepte la politique de confidentialité';

  @override
  String get onboardingConsentPrivacyLink =>
      'Lire la politique de confidentialité';

  @override
  String get onboardingConsentTermsTitle =>
      'J\'accepte les conditions d\'utilisation';

  @override
  String get onboardingConsentTermsLink => 'Lire les conditions';

  @override
  String get onboardingConsentAiTitle =>
      'Activer les fonctions d\'IA (les requêtes sont envoyées à Google Gemini)';

  @override
  String get onboardingConsentAiHint =>
      'Tes données passées ne sont PAS utilisées pour entraîner l\'IA. Tu peux désactiver cela plus tard dans Moi → Confidentialité.';

  @override
  String get onboardingConsentSyncTitle =>
      'Synchronisation cloud (optionnelle)';

  @override
  String get onboardingConsentSyncHint =>
      'Pour la synchronisation entre appareils. Laisse-le désactivé si tu préfères.';

  @override
  String get onboardingConsentCancelButton => 'Annuler';

  @override
  String get onboardingConsentConfirmButton => 'Confirmer et démarrer';

  @override
  String get onboardingRecoTopBar => 'Recommandé pour toi';

  @override
  String get onboardingRecoTitle => 'Par où commençons-nous ?';

  @override
  String get onboardingRecoSubtitle =>
      'Choisis un domaine — je te proposerai un ensemble de départ fondé sur la science.';

  @override
  String get onboardingRecoFocusSleep => 'Mieux dormir';

  @override
  String get onboardingRecoFocusFitness => 'Mouvement';

  @override
  String get onboardingRecoFocusMind => 'Esprit / stress';

  @override
  String get onboardingRecoFocusLearning => 'Apprentissage / concentration';

  @override
  String get onboardingRecoFocusNutrition => 'Nutrition';

  @override
  String get onboardingRecoFocusNewHabit => 'Nouvelle habitude';

  @override
  String get onboardingRecoSeededNote =>
      'Sélectionné à partir de tes réponses d\'intégration — modifie-le si tu veux.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TEMPS QUOTIDIEN';

  @override
  String get onboardingRecoTimeLow => 'Peu · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Moyen · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Beaucoup · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Je veux un programme guidé';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Ajoute un parcours progressif sur plusieurs jours.';

  @override
  String get onboardingRecoForYouLabel => 'POUR TOI';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMME';

  @override
  String get onboardingRecoProgramSubtitle => 'Parcours guidé';

  @override
  String get onboardingRecoRoutinesLabel => 'ROUTINES';

  @override
  String get onboardingRecoAddAllButton => 'Tout ajouter';

  @override
  String get onboardingRecoSkip => 'Passer pour l\'instant';

  @override
  String get onboardingPersonaHeaderLabel => 'CHOIX D\'IDENTITÉ';

  @override
  String get onboardingPersonaTitle => 'Qui es-tu ?';

  @override
  String get onboardingPersonaSubtitle =>
      'Ton choix construit LifeOS autour de toi — tableaux de bord, objectifs par défaut et suggestions d\'IA s\'adaptent en conséquence.';

  @override
  String get onboardingPersonaConfirmEmpty => 'CHOISIS UNE IDENTITÉ';

  @override
  String get onboardingPersonaConfirmSelected => 'CONFIRMER MON IDENTITÉ →';

  @override
  String get onboardingPersonaAthleteTitle => 'Sportif';

  @override
  String get onboardingPersonaAthleteTagline =>
      'Performance, récupération, entraînement';

  @override
  String get onboardingPersonaProfessionalTitle => 'Professionnel';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Productivité, finances, équilibre';

  @override
  String get onboardingPersonaStudentTitle => 'Étudiant';

  @override
  String get onboardingPersonaStudentTagline => 'Étude, fiches, concentration';

  @override
  String get onboardingPersonaParentTitle => 'Parent';

  @override
  String get onboardingPersonaParentTagline =>
      'Famille, routine, planification';

  @override
  String get onboardingPersonaRetireeTitle => 'Retraité';

  @override
  String get onboardingPersonaRetireeTagline => 'Santé, social, loisirs';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Entrepreneur';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKR, métriques, croissance';

  @override
  String get onboardingPersonaCustomTitle => 'Personnalisé';

  @override
  String get onboardingPersonaCustomTagline =>
      'Tous les tableaux de bord activés, configure-le toi-même';

  @override
  String get onboardingHealthAppBarTitle => 'Profil de santé';

  @override
  String get onboardingHealthStep1Title => 'Informations de base';

  @override
  String get onboardingHealthStep1Desc =>
      'Nous en avons besoin pour calculer précisément ton métabolisme de base et ta dépense énergétique.';

  @override
  String get onboardingHealthFillAllError => 'Veuillez remplir tous les champs';

  @override
  String get onboardingHealthGenderMale => 'Homme';

  @override
  String get onboardingHealthGenderFemale => 'Femme';

  @override
  String get onboardingHealthFieldAge => 'Âge';

  @override
  String get onboardingHealthFieldHeight => 'Taille';

  @override
  String get onboardingHealthFieldWeight => 'Poids';

  @override
  String get onboardingHealthStep2Title => 'Antécédents médicaux';

  @override
  String get onboardingHealthStep2Desc =>
      'As-tu des affections, allergies ou médicaments en cours ?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Ajouter un élément médical (facultatif)';

  @override
  String get onboardingHealthStep3Title => 'Objectif principal';

  @override
  String get onboardingHealthStep3Desc => 'Que cherches-tu à accomplir ?';

  @override
  String get onboardingHealthGoalCut => 'Perte de graisse';

  @override
  String get onboardingHealthGoalBulk => 'Prise de masse';

  @override
  String get onboardingHealthGoalMaintain => 'Maintien';

  @override
  String get onboardingHealthGoalRecomp => 'Recomposition';

  @override
  String get onboardingHealthStep4Title => 'Niveau d\'activité';

  @override
  String get onboardingHealthStep4Desc =>
      'À quel point es-tu actif en moyenne ?';

  @override
  String get onboardingHealthActivitySedentary => 'Sédentaire (1.2)';

  @override
  String get onboardingHealthActivityLight => 'Léger (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'Modéré (1.55)';

  @override
  String get onboardingHealthActivityActive => 'Actif (1.725)';

  @override
  String get onboardingHealthStep5Title => 'Préférence alimentaire';

  @override
  String get onboardingHealthStep5Desc =>
      'Comment préfères-tu répartir tes macronutriments ?';

  @override
  String get onboardingHealthDietBalanced => 'Équilibré';

  @override
  String get onboardingHealthDietHighProtein => 'Riche en protéines';

  @override
  String get onboardingHealthDietLowCarb => 'Faible en glucides';

  @override
  String get onboardingHealthStep6Title => 'Structure d\'entraînement';

  @override
  String get onboardingHealthStep6Desc =>
      'Définis ton split d\'entraînement hebdomadaire.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Brouillon de la structure du split... Appuie sur Suivant pour l\'instant.';

  @override
  String get onboardingHealthStep7Title => 'Générateur d\'exercices';

  @override
  String get onboardingHealthStep7Desc =>
      'Choisis tes exercices pour chaque jour.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Crée ta routine... Appuie sur Suivant pour passer au cardio';

  @override
  String get onboardingHealthStep8Title => 'Objectif cardio';

  @override
  String get onboardingHealthStep8Desc => 'Minutes cibles par semaine.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minutes / semaine';

  @override
  String get onboardingHealthStep9Title => 'Objectif d\'eau';

  @override
  String get onboardingHealthStep9Desc =>
      'Nous recommandons 35 ml par kg de poids corporel.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / jour';

  @override
  String get onboardingHealthStep10Title => 'Objectif de sommeil';

  @override
  String get onboardingHealthStep10Desc => 'Vise 7 à 9 heures par nuit.';

  @override
  String get onboardingHealthFieldHours => 'Heures';

  @override
  String get onboardingHealthStep11Title => 'Vérifier et créer le moteur';

  @override
  String get onboardingHealthStep11Desc =>
      'Voici tes valeurs de référence calculées.';

  @override
  String get onboardingHealthSummaryGoal => 'Objectif';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Calories cibles';

  @override
  String get onboardingHealthSummaryProtein => 'Protéines';

  @override
  String get onboardingHealthSummaryFat => 'Lipides';

  @override
  String get onboardingHealthSummaryCarbs => 'Glucides';

  @override
  String get onboardingHealthSubmitBuilding => 'Création...';

  @override
  String get onboardingHealthSubmitButton => 'Terminer la configuration';

  @override
  String get onboardingWizardBack => 'Retour';

  @override
  String get onboardingFinanceAppBarTitle => 'Configuration des finances';

  @override
  String get onboardingFinanceSkip => 'Passer';

  @override
  String get onboardingFinanceStep1Title => 'Type de revenu';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'Comment perçois-tu ton revenu principal ?';

  @override
  String get onboardingFinanceIncomeSalary => 'Salaire';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Indépendant';

  @override
  String get onboardingFinanceIncomeMixed => 'Mixte';

  @override
  String get onboardingFinancePayFreqLabel => 'FRÉQUENCE DE PAIEMENT';

  @override
  String get onboardingFinancePayWeekly => 'Hebdomadaire';

  @override
  String get onboardingFinancePayBiweekly => 'Bimensuel';

  @override
  String get onboardingFinancePayMonthly => 'Mensuel';

  @override
  String get onboardingFinanceStep2Title => 'Chiffres mensuels';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Saisis tes montants mensuels approximatifs.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Revenu mensuel';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Dépenses fixes mensuelles';

  @override
  String get onboardingFinanceDailyNetBudget => 'Budget net quotidien';

  @override
  String get onboardingFinanceStep3Title => 'Obligations';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'As-tu des dettes actives ou des obligations en cours ?';

  @override
  String get onboardingFinanceDebtNo => 'Aucune dette';

  @override
  String get onboardingFinanceDebtYes => 'Dette présente';

  @override
  String get onboardingFinanceObligationLabel => 'NIVEAU D\'OBLIGATION';

  @override
  String get onboardingFinanceLevelLow => 'Faible';

  @override
  String get onboardingFinanceLevelMedium => 'Moyen';

  @override
  String get onboardingFinanceLevelHigh => 'Élevé';

  @override
  String get onboardingFinanceStep4Title => 'Profil de risque';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'Quel est ton niveau de confort face au risque d\'investissement ?';

  @override
  String get onboardingFinanceRiskConservative => 'Conservateur';

  @override
  String get onboardingFinanceRiskBalanced => 'Équilibré';

  @override
  String get onboardingFinanceRiskAggressive => 'Agressif';

  @override
  String get onboardingFinanceHorizonLabel => 'HORIZON D\'INVESTISSEMENT';

  @override
  String get onboardingFinanceHorizonShort => 'Court (< 2 ans)';

  @override
  String get onboardingFinanceHorizonMedium => 'Moyen (2–5 ans)';

  @override
  String get onboardingFinanceHorizonLong => 'Long (5+ ans)';

  @override
  String get onboardingFinanceStep5Title => 'Portefeuille';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Ajoute tes actifs existants si tu veux. Tu peux passer cette étape.';

  @override
  String get onboardingFinanceAddAsset => 'Ajouter un actif';

  @override
  String get onboardingFinanceStep6Title => 'Objectifs d\'épargne';

  @override
  String get onboardingFinanceStep6Subtitle =>
      'Définis tes objectifs financiers.';

  @override
  String get onboardingFinanceSavingsRate => 'Taux d\'épargne';

  @override
  String get onboardingFinanceEmergencyFund => 'Fonds d\'urgence';

  @override
  String get onboardingFinanceMonthlySavings => 'Épargne mensuelle';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Objectif du fonds d\'urgence';

  @override
  String get onboardingFinanceStep7Title => 'Vérifier et créer';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Ton environnement financier est prêt.';

  @override
  String get onboardingFinanceSubmitButton => 'Terminer la configuration';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Type de revenu';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Fréquence de paiement';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Dépenses fixes';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Profil de risque';

  @override
  String get onboardingFinanceSummaryHorizon => 'Horizon';

  @override
  String get onboardingFinanceSummaryAssets => 'Actifs';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Épargne cible';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Ajouter un actif';

  @override
  String get onboardingFinanceAssetFieldType => 'Type';

  @override
  String get onboardingFinanceAssetFieldName => 'Nom (facultatif)';

  @override
  String get onboardingFinanceDialogCancel => 'Annuler';

  @override
  String get onboardingFinanceDialogAdd => 'Ajouter';

  @override
  String get routinesTopBarTitle => 'Mes routines';

  @override
  String get routinesNewFab => 'Nouvelle routine';

  @override
  String get routinesModuleAll => 'Toutes';

  @override
  String get routinesModuleHealth => 'Santé';

  @override
  String get routinesModuleLife => 'Vie';

  @override
  String get routinesModuleEducation => 'Éducation';

  @override
  String get routinesModuleFinance => 'Finance';

  @override
  String get routinesActiveHeading => 'Routines actives';

  @override
  String get routinesSearchHint => 'Rechercher des routines…';

  @override
  String get routinesNoFilterMatch =>
      'Aucune routine ne correspond aux filtres';

  @override
  String get routinesEmptyTitle => 'Vous n\'avez pas encore de routines';

  @override
  String get routinesEmptySubtitle =>
      'Choisissez-en une dans la bibliothèque de modèles ou créez la vôtre de zéro.';

  @override
  String get routinesBrowseTemplates => 'Parcourir les modèles';

  @override
  String get routinesDeleteDialogTitle => 'Supprimer la routine ?';

  @override
  String get routinesCancel => 'Annuler';

  @override
  String get routinesDelete => 'Supprimer';

  @override
  String get routinesGentleStreakTooltip =>
      'Série indulgente : 1 oubli autorisé';

  @override
  String get routinesCompleteTodayTooltip => 'Terminer aujourd\'hui';

  @override
  String get routinesDetailTopBarTitle => 'Routine';

  @override
  String get routinesPillCritical => 'Critique';

  @override
  String get routinesPillGentleStreak => 'Série indulgente';

  @override
  String get routinesPillStrictStreak => 'Série stricte';

  @override
  String get routinesHeatmapSectionLabel => '12 DERNIÈRES SEMAINES';

  @override
  String get routinesConsistencySectionLabel =>
      'RÉGULARITÉ · MOYENNE SUR 7 JOURS';

  @override
  String get routinesEditButton => 'Modifier';

  @override
  String get routinesCompleteTodayButton => 'Terminer aujourd\'hui';

  @override
  String get routinesDeleteRoutineButton => 'Supprimer la routine';

  @override
  String get routinesTemplateSourceLabel => 'SOURCE DU MODÈLE';

  @override
  String get routinesIdentityLabel => 'IDENTITÉ · POURQUOI';

  @override
  String get routinesNotesLabel => 'NOTES';

  @override
  String get routinesConsistencyChartEmpty =>
      'Votre courbe de régularité apparaîtra ici au fil des jours complétés.';

  @override
  String get routinesBuilderEditTopBar => 'Modifier';

  @override
  String get routinesBuilderNewTopBar => 'Nouvelle routine';

  @override
  String get routinesBuilderEditHeading => 'Modifier la routine';

  @override
  String get routinesBuilderNewHeading => 'Routine de zéro';

  @override
  String get routinesBuilderEditSubtitle =>
      'Mettez à jour les champs de cette routine. Les complétions passées sont conservées.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Ajoutez la vôtre au lieu d\'un modèle. Tout sur un seul écran.';

  @override
  String get routinesBuilderNameLabel => 'Nom';

  @override
  String get routinesBuilderNameHint => 'p. ex. 10 min de méditation matinale';

  @override
  String get routinesBuilderIdentityLabel => 'Identité · Pourquoi (facultatif)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Qui cette routine fait-elle de vous ? Les habitudes basées sur l\'identité durent plus longtemps.';

  @override
  String get routinesBuilderIdentityHint =>
      'p. ex. Je veux être une personne saine et disciplinée';

  @override
  String get routinesBuilderTrackTypeLabel => 'Comment la suivez-vous ?';

  @override
  String get routinesKindCheckbox => 'Coche';

  @override
  String get routinesKindQuantity => 'Nombre';

  @override
  String get routinesKindDuration => 'Durée (min)';

  @override
  String get routinesKindTargetByDate => 'Avec date';

  @override
  String get routinesKindAvoid => 'Arrêter';

  @override
  String get routinesHealthSourceSteps => 'Pas';

  @override
  String get routinesHealthSourceSleep => 'Sommeil';

  @override
  String get routinesHealthSourceWorkout => 'Entraînement';

  @override
  String get routinesModuleLifeChip => 'Vie';

  @override
  String get routinesWeekdayMon => 'Lun';

  @override
  String get routinesWeekdayTue => 'Mar';

  @override
  String get routinesWeekdayWed => 'Mer';

  @override
  String get routinesWeekdayThu => 'Jeu';

  @override
  String get routinesWeekdayFri => 'Ven';

  @override
  String get routinesWeekdaySat => 'Sam';

  @override
  String get routinesWeekdaySun => 'Dim';

  @override
  String get routinesBuilderNotFoundSnack => 'Routine introuvable';

  @override
  String get routinesBuilderNameRequiredSnack => 'La routine doit avoir un nom';

  @override
  String get routinesBuilderPickDaySnack => 'Choisissez au moins un jour';

  @override
  String get routinesAvoidExplainer =>
      'Routine d\'arrêt : vous évitez quelque chose que vous ne voulez pas faire (alcool, écran, tabac…). Marquez chaque jour sans écart — votre série compte les « jours propres ».';

  @override
  String get routinesTargetHint3 => 'Objectif (p. ex. 3)';

  @override
  String get routinesUnitHintGlass => 'Unité (p. ex. verre)';

  @override
  String get routinesDurationHint20 => 'Durée en minutes (p. ex. 20)';

  @override
  String get routinesTargetHint5 => 'Objectif (p. ex. 5)';

  @override
  String get routinesUnitHintKg => 'Unité (p. ex. kg)';

  @override
  String get routinesPickEndDate => 'Choisir la date de fin';

  @override
  String get routinesHealthAutoLabel =>
      'Compléter automatiquement depuis Santé (facultatif)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect coche automatiquement cette routine dès que vos pas quotidiens dépassent 7 000. L\'autorisation est demandée sur l\'appareil.';

  @override
  String get routinesHealthSleepExplainer =>
      'Cette routine se termine automatiquement dès que votre sommeil nocturne dépasse 6 heures (360 min). L\'autorisation est demandée sur l\'appareil.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Cette routine se termine automatiquement lorsqu\'un entraînement est enregistré ce jour-là. L\'autorisation est demandée sur l\'appareil.';

  @override
  String get routinesAreaLabel => 'Quel domaine ?';

  @override
  String get routinesFrequencyLabel => 'Fréquence';

  @override
  String get routinesFreqDailySegment => 'Tous les jours';

  @override
  String get routinesFreqSpecificDaysSegment => 'Jours précis';

  @override
  String get routinesDescriptionLabel => 'Description (facultatif)';

  @override
  String get routinesDescriptionHint => 'p. ex. Chaque jour au réveil';

  @override
  String get routinesReminderLabel => 'Rappel';

  @override
  String get routinesReminderNone => 'Aucun rappel (en ajouter un)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'You usually log around $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Use';

  @override
  String get routinesReminderComingSoon =>
      'Le système de notifications arrivera dans une future mise à jour ; pour l\'instant, il est simplement enregistré.';

  @override
  String get routinesCriticalLabel => 'Routine critique';

  @override
  String get routinesCriticalSub =>
      'Sauter cette routine attribue à la journée une note « à moitié faite »';

  @override
  String get routinesGentleStreakLabel => 'Série indulgente';

  @override
  String get routinesGentleStreakSub =>
      'Activé : 1 oubli autorisé. Désactivé : strict — un seul oubli réinitialise la série.';

  @override
  String get routinesSaveChangesButton => 'Enregistrer les modifications';

  @override
  String get routinesSaveRoutineButton => 'Enregistrer la routine';

  @override
  String get routinesNotifTrackerComingSoon =>
      'Les notifications et la liaison aux trackers arriveront dans une future mise à jour.';

  @override
  String get routinesInsightsTopBar => 'Analyses';

  @override
  String get routinesInsightsEmpty =>
      'Aucune routine pour l\'instant. Vos analyses apparaîtront ici au fur et à mesure que vous ajoutez et complétez des routines.';

  @override
  String get routinesInsightsHeading => 'Analyses des routines';

  @override
  String get routinesStatActive => 'Routines actives';

  @override
  String get routinesStatTotalCompletions => 'Complétions totales';

  @override
  String get routinesStatLast30 => '30 derniers jours';

  @override
  String get routinesStatConsistency => 'Régularité';

  @override
  String get routinesInsightMostConsistent => 'La plus régulière';

  @override
  String get routinesInsightStrongestWeekday => 'Votre jour le plus fort';

  @override
  String get routinesModuleBreakdownLabel => 'RÉPARTITION PAR MODULE';

  @override
  String get routinesHealthSectionLabel => 'SANTÉ';

  @override
  String get routinesHealthSyncDescription =>
      'Lit les données de pas, de sommeil et d\'entraînement depuis Apple Health / Health Connect et complète automatiquement les routines correspondantes. L\'autorisation est demandée sur l\'appareil.';

  @override
  String get routinesHealthSyncFailed =>
      'Impossible de lire les données de santé — autorisation requise sur l\'appareil.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Aucune donnée de santé correspondante trouvée à compléter.';

  @override
  String get routinesHealthSyncBusy => 'Synchronisation…';

  @override
  String get routinesHealthSyncButton =>
      'Synchroniser avec les données de santé';

  @override
  String get routinesValueCheckInEnterValue => 'Saisissez la valeur du jour';

  @override
  String get routinesValueCheckInValueHint => 'Valeur';

  @override
  String get routinesValueCheckInNoteHint => 'Note (facultatif)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Saisissez un nombre valide';

  @override
  String get routinesValueCheckInCancel => 'Annuler';

  @override
  String get routinesSaveButton => 'Enregistrer';

  @override
  String get routinesTodaySectionLabel => 'MES ROUTINES';

  @override
  String get routinesTodaySeeAll => 'Tout voir';

  @override
  String get routinesTodayEmptyTitle => 'Vous n\'avez pas encore de routines';

  @override
  String get routinesTodayEmptySubtitle =>
      'Choisissez-en une dans la bibliothèque de modèles ou créez votre propre routine';

  @override
  String get routinesTodayGentleStreakTooltip => 'Série indulgente';

  @override
  String get routinesTodayCompleteTooltip => 'Terminer';

  @override
  String get routinesMonthJan => 'Jan';

  @override
  String get routinesMonthFeb => 'Fév';

  @override
  String get routinesMonthMar => 'Mar';

  @override
  String get routinesMonthApr => 'Avr';

  @override
  String get routinesMonthMay => 'Mai';

  @override
  String get routinesMonthJun => 'Juin';

  @override
  String get routinesMonthJul => 'Juil';

  @override
  String get routinesMonthAug => 'Aoû';

  @override
  String get routinesMonthSep => 'Sep';

  @override
  String get routinesMonthOct => 'Oct';

  @override
  String get routinesMonthNov => 'Nov';

  @override
  String get routinesMonthDec => 'Déc';

  @override
  String get settingsTopBarTitle => 'Paramètres';

  @override
  String get settingsHeroTitle => 'Moi.';

  @override
  String get settingsSectionProfile => 'PROFIL';

  @override
  String get settingsRowIdentityTitle => 'Ton identité';

  @override
  String get settingsRowIdentitySub =>
      'Biométrie, objectifs, fenêtre de sommeil';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Archived categories';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'See and restore what you archived';

  @override
  String get settingsRowMentorPersonaTitle => 'Persona du mentor';

  @override
  String get settingsRowMentorPersonaSub => 'Choisis le ton du coaching IA';

  @override
  String get settingsRowAiMemoryTitle => 'Mémoire de l\'IA';

  @override
  String get settingsRowAiMemorySub => 'Faits que l\'IA retient sur toi';

  @override
  String get settingsRowRoutinesTitle => 'Mes routines';

  @override
  String get settingsRowRoutinesSub =>
      'Voir, compléter et modifier les routines actives';

  @override
  String get settingsRowInsightsTitle => 'Aperçus';

  @override
  String get settingsRowInsightsSub =>
      'Régularité, routine la plus stable, répartition des modules';

  @override
  String get settingsRowBrainSetupTitle => 'Configuration du cerveau';

  @override
  String get settingsRowBrainSetupSub =>
      'Alimente le cerveau avec ton profil santé + moi actuel/idéal + objectifs';

  @override
  String get settingsRowBrainInsightsTitle => 'Aperçus du cerveau';

  @override
  String get settingsRowBrainInsightsSub =>
      'Schémas inter-domaines + pose des questions personnelles au cerveau';

  @override
  String get settingsRowZReportTitle => 'Rapport Z (Quotidien)';

  @override
  String get settingsRowZReportSub =>
      'Consigne ta journée dans le cerveau chaque soir, à la voix ou par écrit';

  @override
  String get settingsRowBrainSettingsTitle => 'Paramètres du cerveau';

  @override
  String get settingsRowBrainSettingsSub =>
      'État du modèle + téléchargement + confidentialité + réinitialiser le cerveau';

  @override
  String get settingsRowProgramsTitle => 'Programmes';

  @override
  String get settingsRowProgramsSub =>
      'Programmes sur plusieurs jours — reset matinal de 21 jours, etc.';

  @override
  String get settingsRowHouseholdTitle => 'Foyer';

  @override
  String get settingsRowHouseholdSub =>
      'Partage des données avec la famille / le partenaire';

  @override
  String get settingsSectionFinance => 'FINANCES';

  @override
  String get settingsRowCategoryRulesTitle =>
      'Règles de catégorie automatiques';

  @override
  String get settingsRowCategoryRulesSub =>
      'Commerçant → attribution de catégorie';

  @override
  String get settingsRowSubscriptionsTitle => 'Abonnements';

  @override
  String get settingsRowSubscriptionsSub =>
      'Suivi des abonnements actifs et inutilisés';

  @override
  String get settingsSectionAccount => 'COMPTE';

  @override
  String get settingsRowSignInTitle => 'Se connecter / S\'inscrire';

  @override
  String get settingsRowSignInSub => 'Pour la synchronisation cloud';

  @override
  String get settingsRowSignOutTitle => 'Se déconnecter';

  @override
  String get settingsRowSignOutSub =>
      'La synchronisation cloud s\'arrête sur cet appareil';

  @override
  String get settingsSignOutDialogTitle => 'Se déconnecter ?';

  @override
  String get settingsSignOutDialogBody =>
      'Vos données locales restent sur cet appareil. La synchronisation cloud est suspendue jusqu\'à votre prochaine connexion.';

  @override
  String get settingsSignedOutSnack => 'Déconnecté.';

  @override
  String settingsSignOutFailedSnack(Object error) {
    return 'Échec de la déconnexion : $error';
  }

  @override
  String get settingsRowPlansTitle => 'Forfaits / Mettre à niveau';

  @override
  String get settingsRowPlansSub =>
      'Gratuit / Intermédiaire / Complet — 1 mois d\'essai gratuit';

  @override
  String get settingsSectionData => 'DONNÉES';

  @override
  String get settingsRowCategoriesTitle => 'Catégories';

  @override
  String get settingsRowCategoriesSub =>
      'Catégories de suivi actives et archivées';

  @override
  String get settingsRowTrackersTitle => 'Custom trackers';

  @override
  String get settingsRowTrackersSub =>
      'Track anything with your own daily metrics';

  @override
  String get settingsRowTemplateLibraryTitle => 'Bibliothèque de modèles';

  @override
  String get settingsRowTemplateLibrarySub =>
      'Plus de 60 plans prêts à l\'emploi · entraînement, nutrition, finances, habitudes';

  @override
  String get settingsRowSyncNowTitle => 'Synchroniser maintenant';

  @override
  String get settingsRowSyncNowSub => 'Synchronisation manuelle avec le cloud';

  @override
  String get settingsSyncStartedSnack => 'Synchronisation lancée.';

  @override
  String get settingsSyncDoneSnack =>
      'Sync complete — your data is up to date.';

  @override
  String settingsSyncFailedSnack(Object error) {
    return 'Sync failed: $error';
  }

  @override
  String get settingsRowExportTitle => 'Exporter';

  @override
  String get settingsRowExportSub => 'Télécharger JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Rapport médecin (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Partagez un résumé clair de vos données de santé';

  @override
  String get doctorReportPeriodTitle => 'Période du rapport';

  @override
  String get doctorReportPeriod7 => '7 derniers jours';

  @override
  String get doctorReportPeriod30 => '30 derniers jours';

  @override
  String get doctorReportPeriod90 => '90 derniers jours';

  @override
  String get doctorReportNote =>
      'Le PDF est généré en anglais pour faciliter le partage avec les cliniciens. Rien ne quitte votre appareil sauf si vous le partagez.';

  @override
  String get doctorReportGenerate => 'Générer et partager';

  @override
  String doctorReportFailed(Object error) {
    return 'Impossible de générer le rapport : $error';
  }

  @override
  String get settingsRowBackupTitle => 'Sauvegarde';

  @override
  String get settingsRowBackupSub => 'iCloud / Google Drive';

  @override
  String get settingsRowArchiveTitle => 'Archives';

  @override
  String get settingsRowArchiveSub => 'Tous les rapports mensuels';

  @override
  String get settingsSectionDiagnostics => 'DIAGNOSTIC';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnostic';

  @override
  String get settingsRowDiagnosticsSub =>
      'Journaux de santé de l\'app, rapports de plantage';

  @override
  String get settingsRowHealthLogsTitle => 'Journaux de santé';

  @override
  String get settingsRowHealthLogsSub => 'Journal détaillé de santé de l\'app';

  @override
  String get settingsRowPrivacyTitle => 'Confidentialité';

  @override
  String get settingsRowPrivacySub => 'RGPD et désactivation de Sentry';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get settingsRowPrivacyPolicySub =>
      'Utilisation des données, RGPD, KVKK';

  @override
  String get settingsRowTermsTitle => 'Conditions d\'utilisation';

  @override
  String get settingsRowTermsSub =>
      'Conditions de service, règles d\'abonnement';

  @override
  String get settingsSectionAccountActions => 'ACTIONS SUR LE COMPTE';

  @override
  String get settingsRowDeleteAccountTitle =>
      'Supprimer définitivement mon compte';

  @override
  String get settingsRowDeleteAccountSub =>
      'Toutes tes données sont supprimées. Action irréversible.';

  @override
  String get settingsAppFooter =>
      'LifeOS v1.5.0 · Système d\'exploitation de vie personnelle offline-first.';

  @override
  String get settingsDeleteDialogTitle => 'Supprimer le compte';

  @override
  String get settingsDeleteConfirmWord => 'SUPPRIMER';

  @override
  String get settingsDeleteDialogIntro =>
      'Si tu supprimes ton compte, voici ce qui se passe :';

  @override
  String get settingsDeleteDialogBulletData =>
      '• Toutes tes données (habitudes, objectifs, journaux) sont supprimées.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Si tu as un abonnement actif, tu dois aussi l\'annuler séparément sur l\'App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Cette action est irréversible.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Pour confirmer, tape « SUPPRIMER » ci-dessous :';

  @override
  String get settingsCancelButton => 'Annuler';

  @override
  String get settingsDeleteAccountButton => 'Supprimer mon compte';

  @override
  String get settingsAccountDeletedSnack =>
      'Ton compte a été supprimé. Déconnexion...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Impossible de supprimer le compte : $error';
  }

  @override
  String get settingsHouseholdCreateDialogTitle => 'Créer un foyer';

  @override
  String get settingsHouseholdCreateDialogHint => 'Maison';

  @override
  String get settingsHouseholdJoinDialogTitle => 'Rejoindre avec un code';

  @override
  String get settingsHouseholdJoinedSnack => 'Tu as rejoint le foyer.';

  @override
  String get settingsHouseholdOfflineSnack =>
      'Pour partager un foyer, crée d\'abord un compte — Paramètres → Compte.';

  @override
  String get settingsDialogDismissButton => 'Annuler';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsHouseholdEmptyHero => 'Foyer.';

  @override
  String get settingsHouseholdEmptyLabel => 'PAS ENCORE DE FOYER';

  @override
  String get settingsHouseholdEmptyQuote =>
      '\"Crée un foyer — ton partenaire, ton enfant ou un invité peut partager avec toi les domaines que tu choisis.\"';

  @override
  String get settingsHouseholdCreateButton => 'Créer un foyer';

  @override
  String get settingsHouseholdJoinButton => 'Rejoindre avec un code';

  @override
  String settingsHouseholdDetailHero(Object name) {
    return 'Foyer : $name.';
  }

  @override
  String settingsHouseholdMembersShares(Object count) {
    return '$count MEMBRES · 5 PARTAGES';
  }

  @override
  String get settingsHouseholdFooterPreview =>
      'Your choices are saved, but nothing is shared yet: cross-member sharing isn\'t switched on. When it goes live you\'ll be told exactly what becomes visible before anything leaves your device.';

  @override
  String get settingsHouseholdUnavailable =>
      'Shared household isn\'t available right now: this device can\'t reach the household service. Nothing has been saved or shared. Your own data is untouched.';

  @override
  String get settingsHouseholdFooter =>
      'Le partage est en temps réel ; un enregistrement fait par un membre apparaît instantanément pour tous. Le propriétaire peut toujours accéder à toutes les données.';

  @override
  String get settingsHouseholdSelf => 'Toi';

  @override
  String get settingsHouseholdRoleOwnerQuoted => '« propriétaire »';

  @override
  String settingsHouseholdMemberSince(Object date) {
    return 'membre\n$date';
  }

  @override
  String settingsHouseholdRoleQuoted(Object role) {
    return '« $role »';
  }

  @override
  String get settingsHouseholdRoleOwner => 'propriétaire';

  @override
  String get settingsHouseholdRolePartner => 'partenaire';

  @override
  String get settingsHouseholdRoleGuest => 'invité';

  @override
  String get settingsHouseholdShareLevelFull => 'accès complet';

  @override
  String get settingsHouseholdShareLevelReadOnly => 'lecture seule';

  @override
  String get settingsHouseholdShareNotShared => 'non partagé';

  @override
  String get settingsDomainFinance => 'Finances';

  @override
  String get settingsDomainLife => 'Vie';

  @override
  String get settingsDomainHealth => 'Santé';

  @override
  String get settingsDomainVehicle => 'Véhicule';

  @override
  String get settingsDomainCalendar => 'Calendrier';

  @override
  String get settingsDomainEducation => 'Éducation';

  @override
  String get settingsHouseholdGenerateInviteLoading =>
      'Génération du code d\'invitation…';

  @override
  String get settingsHouseholdGenerateInvite => 'Générer un code d\'invitation';

  @override
  String get settingsHouseholdInviteHintQuote =>
      '\"Le code est valable 72 heures. Un nouveau membre ne voit que les autorisations que tu accordes.\"';

  @override
  String get settingsHouseholdShareCodeQuote =>
      '\"Partage ce code — valable jusqu\'à ce qu\'une personne rejoigne.\"';

  @override
  String get settingsHouseholdCodeValid72h => 'Valable 72 heures';

  @override
  String get settingsHouseholdCopyButton => 'Copier';

  @override
  String get settingsHouseholdShareButton => 'Partager';

  @override
  String get settingsMemoryHero => 'Ce que l\'IA retient.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count FAITS ENREGISTRÉS';
  }

  @override
  String get settingsMemoryComposerHint => 'Ajoute un nouveau fait...';

  @override
  String get settingsMemoryAddPreviewAi =>
      '\"I\'ll categorise this on your device and save it with the confidence I actually compute. I\'ll take it into account in the next chat.\"';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      '\"The on-device AI isn\'t ready, so I\'ll save this exactly as you wrote it — without a category. I\'ll still take it into account.\"';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Tous · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Santé · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Finances · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Éducation · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Vie · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Véhicule · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'L\'IA lit ces faits avant chaque réponse et la personnalise pour toi.';

  @override
  String get settingsMentorSaveButton => 'Enregistrer';

  @override
  String get settingsMentorSectionLabel => 'PERSONA DU MENTOR';

  @override
  String get settingsMentorIntroQuote =>
      '\"Choisis un ton. L\'IA donnera toutes ses réponses avec cette voix.\"';

  @override
  String get settingsMentorPersonaCalmName => 'Coach calme';

  @override
  String get settingsMentorPersonaToughName => 'Coach exigeant';

  @override
  String get settingsMentorPersonaStoicName => 'Sage stoïque';

  @override
  String get settingsMentorFooter =>
      'La persona façonne les formulations quotidiennes de l\'IA, les questions de réflexion et les résumés du rapport Z. Tu peux la changer à tout moment pendant un échange.';

  @override
  String get settingsProfileAppBarTitle => 'Profil';

  @override
  String get settingsProfileSectionPersonal => 'Informations personnelles';

  @override
  String get settingsProfileFieldFullName => 'Nom complet';

  @override
  String get settingsProfileFieldEmail => 'E-mail';

  @override
  String get settingsProfileFieldBirthDate => 'Date de naissance';

  @override
  String get settingsProfileFieldGender => 'Sexe';

  @override
  String get settingsProfileFieldHeight => 'Taille (cm)';

  @override
  String get settingsProfileFieldWeight => 'Poids (kg)';

  @override
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileGenderOther => 'Other';

  @override
  String get settingsProfileFieldBloodType => 'Groupe sanguin';

  @override
  String get settingsProfileFieldChronicDiseases => 'Maladies chroniques';

  @override
  String get settingsProfileFieldAllergies => 'Allergies';

  @override
  String get settingsProfileAllergiesHint => 'Séparer par des virgules';

  @override
  String get settingsProfileSectionGoals => 'Objectifs';

  @override
  String get settingsProfileGoalDailyCalories => 'Calories quotidiennes';

  @override
  String get settingsProfileGoalDailyWater => 'Eau quotidienne';

  @override
  String get settingsProfileGoalSleep => 'Objectif de sommeil';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Exercice hebdomadaire';

  @override
  String get settingsProfileGoalMonthlySavings => 'Épargne mensuelle';

  @override
  String get settingsProfileGoalYearlyReading => 'Lecture annuelle';

  @override
  String get settingsProfileUnitHours => 'heures';

  @override
  String get settingsProfileUnitDays => 'jours';

  @override
  String get settingsProfileUnitBooks => 'livres';

  @override
  String get settingsProfileSectionPreferences => 'Préférences';

  @override
  String get settingsProfileFieldLanguage => 'Langue';

  @override
  String get settingsProfileFieldTheme => 'Thème';

  @override
  String get settingsProfileUpdateButton => 'Mettre à jour le profil';

  @override
  String get settingsProfileUpdatedSnack => 'Profil mis à jour';

  @override
  String get todayDomainFinance => 'Finances';

  @override
  String get todayDomainEducation => 'Éducation';

  @override
  String get todayDomainLife => 'Vie';

  @override
  String get todayDomainVehicle => 'Véhicule';

  @override
  String get todayGreetingMorning => 'Bonjour';

  @override
  String get todayGreetingAfternoon => 'Bon après-midi';

  @override
  String get todayGreetingEvening => 'Bonsoir';

  @override
  String get todayGreetingNight => 'Bonne nuit';

  @override
  String todayStreakDays(Object days) {
    return '$days jours';
  }

  @override
  String get todaySectionQuickAdd => 'AJOUT RAPIDE';

  @override
  String get todayQuickChipWeight => '+ poids';

  @override
  String get todayQuickChipMeal => '+ repas';

  @override
  String get todayQuickChipTransaction => '+ transaction';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ humeur';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'JOURNAL';

  @override
  String get todayJournalHint => 'À quoi penses-tu aujourd\'hui ?';

  @override
  String get todayJournalSave => 'Enregistrer →';

  @override
  String get todayJournalDefaultTitle => 'Journal';

  @override
  String get todayMonthJanuary => 'Janvier';

  @override
  String get todayMonthFebruary => 'Février';

  @override
  String get todayMonthMarch => 'Mars';

  @override
  String get todayMonthApril => 'Avril';

  @override
  String get todayMonthMay => 'Mai';

  @override
  String get todayMonthJune => 'Juin';

  @override
  String get todayMonthJuly => 'Juillet';

  @override
  String get todayMonthAugust => 'Août';

  @override
  String get todayMonthSeptember => 'Septembre';

  @override
  String get todayMonthOctober => 'Octobre';

  @override
  String get todayMonthNovember => 'Novembre';

  @override
  String get todayMonthDecember => 'Décembre';

  @override
  String get todayWeekdayMonday => 'Lundi';

  @override
  String get todayWeekdayTuesday => 'Mardi';

  @override
  String get todayWeekdayWednesday => 'Mercredi';

  @override
  String get todayWeekdayThursday => 'Jeudi';

  @override
  String get todayWeekdayFriday => 'Vendredi';

  @override
  String get todayWeekdaySaturday => 'Samedi';

  @override
  String get todayWeekdaySunday => 'Dimanche';

  @override
  String get todayWeekdayShortMon => 'Lun';

  @override
  String get todayWeekdayShortTue => 'Mar';

  @override
  String get todayWeekdayShortWed => 'Mer';

  @override
  String get todayWeekdayShortThu => 'Jeu';

  @override
  String get todayWeekdayShortFri => 'Ven';

  @override
  String get todayWeekdayShortSat => 'Sam';

  @override
  String get todayWeekdayShortSun => 'Dim';

  @override
  String get todayTabToday => 'Aujourd\'hui';

  @override
  String get todayTabAreas => 'Domaines';

  @override
  String get todayTabInsights => 'Aperçus';

  @override
  String get todayTabMe => 'Moi';

  @override
  String get todayHowComputedHeader => 'COMMENT C\'EST CALCULÉ';

  @override
  String get todaySleepTitle => 'Sommeil';

  @override
  String get todaySleepManualEntryHeader => 'SAISIE MANUELLE DU SOMMEIL';

  @override
  String get todaySleepBedtime => 'Heure du coucher';

  @override
  String get todaySleepWaketime => 'Heure du réveil';

  @override
  String get todaySleepSol => 'Endormissement (SOL)';

  @override
  String get todaySleepWaso => 'Réveils nocturnes (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count min';
  }

  @override
  String get todaySleepSave => 'Enregistrer les données de sommeil';

  @override
  String get todaySaved => 'Enregistré';

  @override
  String get todaySectionLast7Days => '7 DERNIERS JOURS';

  @override
  String get todayStressTitle => 'Stress';

  @override
  String get todayStressFactorBreakdownHeader => 'RÉPARTITION DES FACTEURS';

  @override
  String get todayStressManualInputsHeader => 'SAISIES MANUELLES (FACULTATIF)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'FC au repos (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Enregistrer le score de stress';

  @override
  String get todayStressFactorDefaultSuffix => ' (par défaut)';

  @override
  String get todayDietTitle => 'Nutrition';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '$kcal kcal restantes';
  }

  @override
  String get todayDietCustomFoodHeader => 'AJOUTER UN ALIMENT PERSONNALISÉ';

  @override
  String get todayDietFoodNameHint => 'Nom de l\'aliment';

  @override
  String get todayAddButton => 'Ajouter';

  @override
  String get todayHydrationGoalTitle => 'Daily water goal';

  @override
  String get todayHydrationTitle => 'Hydratation';

  @override
  String get todaySectionQuickAddShort => 'AJOUT RAPIDE';

  @override
  String get todayHydrationCustomMlHint => 'ml personnalisés';

  @override
  String get todayHydrationTodaysLogHeader => 'JOURNAL DU JOUR';

  @override
  String todayHydrationRecordCount(Object count) {
    return '$count entrées';
  }

  @override
  String get todayHydrationEmpty => 'Aucune entrée pour le moment.';

  @override
  String get todayMedsTitle => 'Médicaments et compléments';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total pris';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count restants';
  }

  @override
  String get todayMedsGroupMeds => 'MÉDICAMENTS';

  @override
  String get todayMedsGroupSupplements => 'COMPLÉMENTS';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'MANQUÉS AUJOURD\'HUI ($count)';
  }

  @override
  String get todayMedsTaken => 'Pris';

  @override
  String get todayMedsTapToTake => 'Appuyez pour prendre';

  @override
  String get todayMoodTitle => 'Suivi de l\'humeur';

  @override
  String get todayMoodEnergyLevel => 'Niveau d\'énergie';

  @override
  String get todayMoodAnxietyLevel => 'Niveau d\'anxiété';

  @override
  String get todayMoodEmotionsHeader => 'ÉMOTIONS';

  @override
  String get todayMoodStressTriggersHeader => 'SOURCES DE STRESS';

  @override
  String get todayMoodGratitudeHeader =>
      'DE QUOI ES-TU RECONNAISSANT AUJOURD\'HUI ?';

  @override
  String get todayMoodGratitudeHint => 'Ta note de gratitude...';

  @override
  String get todayMoodJournalNoteHeader => 'NOTE DU JOURNAL';

  @override
  String get todayMoodJournalNoteHint => 'Comment s\'est passée ta journée...';

  @override
  String get todayMoodSelectorHeader => 'COMMENT TE SENS-TU AUJOURD\'HUI ?';

  @override
  String get todayMoodLabelVeryBad => 'Très mauvais';

  @override
  String get todayMoodLabelBad => 'Mauvais';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'Bien';

  @override
  String get todayMoodLabelVeryGood => 'Très bien';

  @override
  String get todayMoodSavedSnack => 'Ton humeur a été enregistrée';

  @override
  String get todaySaveButton => 'Enregistrer';

  @override
  String get todayCardioTitle => 'Cardio';

  @override
  String get todayCardioCustomMinutesHint => 'Minutes personnalisées';

  @override
  String get todaySaveButtonAlt => 'Enregistrer';

  @override
  String get todayWorkoutTitle => 'Entraînement';

  @override
  String get todayWorkoutRestDay => 'Jour de repos — pas d\'entraînement.';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return '$done/$total séries terminées';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Série $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count répétitions';
  }

  @override
  String get todayStretchTitle => 'Étirements et mobilité';

  @override
  String get todayLifestyleTitle => 'Journal du mode de vie';

  @override
  String get todayLifestyleCaffeine => 'Caféine';

  @override
  String get todayLifestyleCaffeineSub => 'tasses aujourd\'hui';

  @override
  String get todayLifestyleAlcohol => 'Alcool';

  @override
  String get todayLifestyleAlcoholSub => 'unités aujourd\'hui';

  @override
  String get todayLifestyleScreenTime => 'Temps d\'écran';

  @override
  String get todayLifestyleOutdoorTime => 'Temps en plein air';

  @override
  String get todayLifestyleSocial => 'Interaction sociale';

  @override
  String get todayLifestyleSocialSub => 'contacts significatifs';

  @override
  String get todayLifestyleStressLevel => 'Niveau de stress';

  @override
  String get todayLifestyleStressCalm => 'Calme';

  @override
  String get todayLifestyleStressMax => 'Max';

  @override
  String get todayLifestyleNotes => 'Notes';

  @override
  String get todayLifestyleNotesHint =>
      'Quelque chose de notable aujourd\'hui...';

  @override
  String get todayLifestyleSave => 'Enregistrer le journal';

  @override
  String get todayLifestyleSavedSnack => 'Journal du mode de vie enregistré';

  @override
  String authResetLinkSent(Object email) {
    return 'Lien de réinitialisation envoyé à $email';
  }

  @override
  String authResetFailed(Object error) {
    return 'Impossible d\'envoyer la réinitialisation : $error';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Valeur ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Éducation · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · limite dépassée';
  }

  @override
  String lifeDashboardGoalsStreak(Object habitCount, Object streak) {
    return '$habitCount objectifs actifs · série de $streak jours';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total terminés aujourd\'hui';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return '$weeks semaines restantes';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Priorité $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Voulez-vous vraiment supprimer l\'objectif « $title » ?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · cycle $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$total cycles · rythme cardiaque 64 → 58 bpm';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '« À votre rythme actuel — soit un DCA trimestriel, 38 % d\'épargne — vous êtes libre à $age ans. »';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'dans $years ans · taux de retrait sûr de 4 %';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'Programme $title démarré';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Vie · $title';
  }

  @override
  String lifeVisionReadQuote(Object count) {
    return '« Tu l\'as écrit en décembre 2025 et relu 3 fois ces 4 derniers mois. $count paragraphes n\'ont toujours pas changé. »';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'ENTRÉES DU JOUR ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, Object count) {
    return '$value $unit • $count enregistrements';
  }

  @override
  String logEditRecordsCount(Object count) {
    return '$count enregistrements';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Valeur : $value $unit';
  }

  @override
  String onboardingItemsCount(Object count) {
    return '$count éléments';
  }

  @override
  String onboardingSetupFailedRetry(Object error) {
    return 'Échec de la configuration : $error. Réessayez.';
  }

  @override
  String onboardingSetupFailed(Object error) {
    return 'Échec de la configuration : $error';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days jours';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return 'Votre parcours « $programName » est terminé. Vous avez coché $completed/$total jours ($consistency % de régularité)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · vous avez manqué $missedDays jours';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'La semaine $week est terminée et vous avez coché presque chaque jour ($days/7). Vous entrez dans le rythme de « $program » — n\'oubliez pas à quel point ce que vous avez sauté cette semaine semblait difficile autrefois. La semaine dernière, cela paraissait peut-être loin ; maintenant cela devient une habitude. Ce rythme est formidable.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Vous avez franchi le pas $days/7 jours durant la semaine $week. Le corps et l\'esprit s\'adaptent — vous êtes au-dessus de la moitié, et c\'est un rythme tenable. Qu\'avaient en commun les jours où vous n\'avez pas flanché ? Essayez de préserver cet environnement la semaine prochaine.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 pour la semaine $week. Ce n\'est pas peu — c\'est mieux que zéro. Ne vous en voulez pas pour les jours manqués ; la raison n\'est pas la paresse, mais un déclencheur absent ou une difficulté excessive. Réduisez une étape : essayez par exemple 3 minutes au lieu de 10. Recommencez la semaine prochaine.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'La semaine $week est terminée. Ça n\'a pas encore pris, et ce n\'est pas grave. La plupart des gens tombent, se relèvent et réessaient au début. Le programme ne vous attend pas — vous pouvez recommencer au jour 1 quand vous voulez. Qu\'est-ce qui a manqué cette semaine ? Réglez cela et revenez au programme.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Chaque jour à $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · $count fois ces 30 derniers jours';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ $count routines complétées à partir des données de santé.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ « $name » terminée pour aujourd\'hui';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total routines enregistrées';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · à partir d\'un modèle ou de zéro';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown affichées';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '« $name » sera supprimée. Cette action est irréversible.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Rappel $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ « $name » mise à jour';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Routine « $name » créée';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Fin : $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Objectif : $target · qu\'avez-vous fait aujourd\'hui ?';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count modèles d\'experts · choisir → personnaliser → utiliser';
  }

  @override
  String templatesCount(Object count) {
    return '$count modèles';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count étapes';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Modèle';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count éléments';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Personnalisation de « $title » bientôt disponible';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '\"L\'e-mail et le mot de passe sont requis.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"Le mot de passe ne respecte pas les règles de sécurité.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"Vérifie ta boîte mail — confirme ton compte.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"L\'e-mail ou le mot de passe ne correspond pas. Veux-tu réessayer ?\"';

  @override
  String get authForgotPasswordTitle => 'Réinitialiser le mot de passe';

  @override
  String get authForgotPasswordBody =>
      'Un lien de réinitialisation sera envoyé à ton adresse e-mail.';

  @override
  String get authEmailHint => 'E-mail';

  @override
  String get authCancel => 'Annuler';

  @override
  String get authSend => 'Envoyer';

  @override
  String get authErrorValidEmailRequired =>
      '\"Une adresse e-mail valide est requise.\"';

  @override
  String get authWelcomeTitle => 'Bienvenue sur\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '\"Tes données t\'appartiennent.\"';

  @override
  String get authEmailLabel => 'E-MAIL';

  @override
  String get authEmailSampleHint => 'nom@exemple.com';

  @override
  String get authPasswordLabel => 'MOT DE PASSE';

  @override
  String get authForgotPasswordLink => 'Mot de passe oublié';

  @override
  String get authPasswordMinHint => 'au moins 8 caractères';

  @override
  String get authErrorLabel => 'ERREUR';

  @override
  String get authCreateAccount => 'Créer un compte';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authLegalPrefix => 'En continuant, tu acceptes les ';

  @override
  String get authTermsOfUse => 'Conditions d\'utilisation';

  @override
  String get authLegalAnd => ' et ';

  @override
  String get authPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Se connecter';

  @override
  String get authSignUpTab => 'S\'inscrire';

  @override
  String get routinesDeleteConfirmTitle => 'Supprimer la routine ?';

  @override
  String get routinesDeleteCancel => 'Annuler';

  @override
  String get routinesDeleteConfirmButton => 'Supprimer';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ \"$name\" terminée aujourd\'hui';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" supprimée';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" terminée';
  }

  @override
  String get routineReminderChannelName => 'Rappels de routine';

  @override
  String get routineReminderChannelDesc =>
      'Rappels quotidiens pour vos routines';

  @override
  String get routineReminderBodyCalm =>
      'Un petit rappel en douceur : votre routine vous attend — quand vous serez prêt.';

  @override
  String get routineReminderBodyTough =>
      'Pas d\'excuses. Bouclez la routine du jour — maintenant.';

  @override
  String get routineReminderBodyStoic =>
      'Ce qui dépend de vous : cette routine. Prenez-en soin.';

  @override
  String get routineReminderActionDone => 'Fait';

  @override
  String get logEditTopBarLabel => 'Journal · Modifier';

  @override
  String get logEditTitle => 'Bilan quotidien';

  @override
  String get logEditSearchHint => 'Rechercher une catégorie';

  @override
  String get logEditNoValueYet => 'Pas encore de valeur';

  @override
  String get logEditNoRecordsYet => 'Pas encore d\'enregistrement';

  @override
  String get logEditSaveButton => 'Enregistrer';

  @override
  String get logEditCancelButton => 'Annuler';

  @override
  String get logEditTextLabel => 'Texte';

  @override
  String get lifeMilestoneCancelButton => 'Annuler';

  @override
  String get lifeMilestoneAddButton => 'Ajouter';

  @override
  String get healthBodyLastMeasurementMeta =>
      'DERNIÈRE MESURE · CE MATIN 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'DERNIÈRE MISE À JOUR · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Valeur';

  @override
  String get healthBloodworkSaveButton => 'Enregistrer';

  @override
  String get financeBudgetMonthHeader => 'CE MOIS-CI · AVRIL';

  @override
  String get financeSubsRoleTagFinance => 'FINANCE';

  @override
  String get financeSubsSectionActive => 'ACTIFS · 5';

  @override
  String get financeSubsSectionUnused => 'INUTILISÉS · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Configuration de vie';

  @override
  String get onboardingFlowSkip => 'Passer';

  @override
  String get onboardingFlowNext => 'Suivant';

  @override
  String get onboardingFlowBuilding => 'Création...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Qui veux-tu devenir ?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Décris la personne que tu cherches à devenir.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'p. ex. Un créateur discipliné et financièrement indépendant qui vit selon ses propres règles.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'ÉTIQUETTES D\'IDENTITÉ';

  @override
  String get onboardingFlowLifeDomainTitle => 'Priorités de vie';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Évalue l\'importance de chaque domaine dans ta vie (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Santé';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finances';

  @override
  String get onboardingFlowLifeDomainEducation => 'Éducation';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Relations';

  @override
  String get onboardingFlowLifeDomainMindset => 'État d\'esprit';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Liberté';

  @override
  String get onboardingFlowLifeVisionTitle => 'Vision à long terme';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Ajoute des objectifs sur différents horizons temporels.';

  @override
  String get onboardingFlowLifeAddGoal => 'Ajouter un objectif';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Horizon';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Titre';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Objectif mesurable';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'p. ex. 100 k€ de valeur nette';

  @override
  String get onboardingFlowCancel => 'Annuler';

  @override
  String get onboardingFlowAdd => 'Ajouter';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Direction stratégique';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'Qu\'est-ce qui guide tes décisions cette année ?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel =>
      'PRIORITÉ PRINCIPALE CETTE ANNÉE';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'p. ex. Bâtir l\'indépendance financière grâce à ma startup';

  @override
  String get onboardingFlowLifeChangeLabel => 'CE QUI DOIT CHANGER';

  @override
  String get onboardingFlowLifeChangeHint =>
      'p. ex. Arrêter de repousser les sessions de travail en profondeur';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Règle d\'alignement';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Quand une journée doit-elle être considérée comme alignée sur tes objectifs ?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Accomplir au moins 1 tâche critique';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Enregistrer 3+ heures productives';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Suivre ma routine quotidienne';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Règle personnalisée';

  @override
  String get onboardingFlowLifeFinishButton =>
      'Terminer la configuration de vie';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Configuration éducative';

  @override
  String get onboardingFlowEducationFocusTitle => 'Focus actuel';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Quel est ton principal objectif éducatif ou professionnel en ce moment ?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSITÉ';

  @override
  String get onboardingFlowEducationFocusExam => 'EXAMEN';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'RECONVERSION';

  @override
  String get onboardingFlowEducationFocusSkillBuilding =>
      'DÉVELOPPEMENT DE COMPÉTENCES';

  @override
  String get onboardingFlowEducationInterestTagsLabel =>
      'Étiquettes d\'intérêt';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Objectif hebdomadaire';

  @override
  String get onboardingFlowEducationItemsTitle => 'Sujets d\'étude';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Ajoute les cours, livres ou projets sur lesquels tu travailles actuellement.';

  @override
  String get onboardingFlowEducationAddItem => 'Ajouter un sujet';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'p. ex. Calcul 101, Bootcamp Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Disponibilité hebdomadaire';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'Quels jours es-tu disponible pour étudier ?';

  @override
  String get onboardingFlowDayMonday => 'Lundi';

  @override
  String get onboardingFlowDayTuesday => 'Mardi';

  @override
  String get onboardingFlowDayWednesday => 'Mercredi';

  @override
  String get onboardingFlowDayThursday => 'Jeudi';

  @override
  String get onboardingFlowDayFriday => 'Vendredi';

  @override
  String get onboardingFlowDaySaturday => 'Samedi';

  @override
  String get onboardingFlowDaySunday => 'Dimanche';

  @override
  String get onboardingFlowEducationScheduleTitle =>
      'Créateur d\'emploi du temps';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Nous avons réparti tes minutes hebdomadaires équitablement. Ajuste si nécessaire.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Aucun emploi du temps créé pour l\'instant.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Vérifier et créer';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Ton environnement d\'apprentissage est prêt.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Focus';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Sujets actifs';

  @override
  String get onboardingFlowEducationFinishButton => 'Terminer la configuration';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Valeur actuelle (\$)';

  @override
  String get templatesLibraryTitle => 'Bibliothèque de modèles';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Modèles · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Routine à partir de zéro';

  @override
  String get templatesReadyHeading => 'Modèles prêts à l\'emploi';

  @override
  String get templatesRecommendCta =>
      'Vous ne savez pas par où commencer ? Laissez-moi vous suggérer un point de départ fondé sur la science.';

  @override
  String get templatesSearchHint => 'Rechercher des modèles...';

  @override
  String get templatesDomainAll => 'Tous';

  @override
  String get templatesNoMatch => 'Aucun modèle correspondant';

  @override
  String get templatesNotFoundTitle => 'Modèle introuvable';

  @override
  String get templatesNotFoundHeading => 'Ce modèle n\'existe pas';

  @override
  String templatesIdLabel(Object id) {
    return 'ID : $id';
  }

  @override
  String get templatesSectionDescription => 'DESCRIPTION';

  @override
  String get templatesSectionWhy => 'POURQUOI CELUI-CI ?';

  @override
  String get templatesSectionContents => 'CONTENU';

  @override
  String get templatesSectionEvidence => 'FONDEMENT SCIENTIFIQUE';

  @override
  String get templatesUseCta => 'Utiliser ce modèle';

  @override
  String get templatesCustomizeFirst => 'Personnaliser d\'abord';

  @override
  String get templatesStartStepByStep => 'Commencer étape par étape';

  @override
  String templatesSaveFailed(Object error) {
    return 'Impossible d\'enregistrer la routine : $error';
  }

  @override
  String templatesAddedToList(Object title) {
    return '✓ « $title » ajouté à votre liste de routines';
  }

  @override
  String get templatesPlayerTitle => 'Étape par étape';

  @override
  String get templatesNoSteps => 'Ce modèle n\'a aucune étape';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'ÉTAPE $number';
  }

  @override
  String get templatesBack => 'Retour';

  @override
  String get templatesFinishAddRoutine => 'Terminer et ajouter à la routine';

  @override
  String get templatesNextStep => 'Étape suivante';

  @override
  String templatesAddFailed(Object error) {
    return 'Impossible d\'ajouter : $error';
  }

  @override
  String get templatesUniversalTitle => 'Bibliothèque';

  @override
  String get templatesUniversalSearchHint =>
      'Rechercher modèles, panels, protocoles…';

  @override
  String get templatesUniversalEmptyCategory =>
      'Aucun contenu dans cette catégorie';

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String get categoriesArchive => 'Archives';

  @override
  String get categoriesEmptyTitle => 'Aucune catégorie pour l\'instant';

  @override
  String get categoriesEmptyMessage =>
      'Ajoutez votre première catégorie pour commencer.';

  @override
  String get categoriesSearchHint => 'Rechercher des catégories';

  @override
  String get categoriesNoMatchTitle => 'Aucune correspondance';

  @override
  String get categoriesNoMatchMessage => 'Essayez une autre recherche.';

  @override
  String get categoriesInactive => 'Inactive';

  @override
  String get categoriesBuiltIn => 'Intégrée';

  @override
  String get categoriesUnarchived => 'Catégorie désarchivée';

  @override
  String get categoriesArchived => 'Catégorie archivée';

  @override
  String get categoriesActionFailed => 'Échec de l\'action';

  @override
  String get categoriesLoadFailedTitle =>
      'Impossible de charger les catégories';

  @override
  String get categoriesTryAgain => 'Veuillez réessayer.';

  @override
  String get categoriesNewCategory => 'Nouvelle catégorie';

  @override
  String get categoriesFieldTitle => 'Titre';

  @override
  String get categoriesFieldType => 'Type';

  @override
  String get categoriesTypeBoolean => 'Booléen (fait / non fait)';

  @override
  String get categoriesTypeNumeric => 'Numérique (kg, min, ₺, unités)';

  @override
  String get categoriesTypeText => 'Texte';

  @override
  String get categoriesTypeScale => 'Échelle (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Unité';

  @override
  String get categoriesFieldMin => 'Min';

  @override
  String get categoriesFieldMax => 'Max';

  @override
  String get categoriesFieldColor => 'Couleur';

  @override
  String get categoriesFieldIcon => 'Icône';

  @override
  String get categoriesCancel => 'Annuler';

  @override
  String get categoriesCreate => 'Créer';

  @override
  String get categoriesNameRequired => 'Le nom est requis';

  @override
  String get categoriesNameTaken => 'Ce nom est déjà utilisé';

  @override
  String get categoriesCreated => 'Catégorie créée';

  @override
  String get categoriesCreateFailed => 'Impossible de créer la catégorie';

  @override
  String get categoriesTypeShortBoolean => 'Booléen';

  @override
  String get categoriesTypeShortScale => 'Échelle';

  @override
  String get categoriesTypeShortNumeric => 'Numérique';

  @override
  String get categoriesDetailFallback => 'Catégorie';

  @override
  String get categoriesNotFound => 'Catégorie introuvable';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Catégorie · $title';
  }

  @override
  String get categoriesSectionDetails => 'Détails';

  @override
  String get categoriesActive => 'Active';

  @override
  String get categoriesSave => 'Enregistrer';

  @override
  String get categoriesSectionLogs => 'Journaux';

  @override
  String get categoriesNoEntries => 'Aucune entrée pour l\'instant.';

  @override
  String get categoriesSectionPlans => 'Plans';

  @override
  String get categoriesAddPlan => 'Ajouter un plan';

  @override
  String get categoriesNoPlans => 'Aucun plan pour l\'instant.';

  @override
  String get categoriesYes => 'Oui';

  @override
  String get categoriesNo => 'Non';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Source : $source';
  }

  @override
  String get categoriesFilterAll => 'Tous';

  @override
  String get categoriesCadenceDaily => 'Quotidien';

  @override
  String get categoriesCadenceWeekly => 'Hebdomadaire';

  @override
  String get categoriesCadenceMonthly => 'Mensuel';

  @override
  String get categoriesCadenceYearly => 'Annuel';

  @override
  String get categoriesFilterWithNotes => 'Avec notes';

  @override
  String get categoriesFilterRecent => 'Récents';

  @override
  String get categoriesFilter7d => '7j';

  @override
  String get categoriesFilter30d => '30j';

  @override
  String get categoriesFilter90d => '90j';

  @override
  String get categoriesSummaryCount => 'Entrées';

  @override
  String get categoriesSummaryTotal => 'Total';

  @override
  String get categoriesSummaryAvg => 'Moy.';

  @override
  String get categoriesNewEntry => 'Nouvelle entrée';

  @override
  String get categoriesEditEntry => 'Modifier l\'entrée';

  @override
  String get categoriesPickDate => 'Choisir une date';

  @override
  String get categoriesCompleted => 'Terminé';

  @override
  String get categoriesFieldNote => 'Note';

  @override
  String get categoriesFieldSource => 'Source';

  @override
  String get categoriesDeleteConfirmTitle => 'Supprimer la catégorie ?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Toutes les entrées de cette catégorie seront supprimées.';

  @override
  String get categoriesDelete => 'Supprimer';

  @override
  String get categoriesNewPlan => 'Nouveau plan';

  @override
  String get categoriesEditPlan => 'Modifier le plan';

  @override
  String get categoriesFieldCadence => 'Fréquence';

  @override
  String get categoriesFieldDetailOptional => 'Détails (facultatif)';

  @override
  String get categoriesDeletePlanTitle => 'Supprimer le plan ?';

  @override
  String get categoriesDeletePlanBody =>
      'Ce plan sera définitivement supprimé.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'ÉTAPE $step SUR $total';
  }

  @override
  String get onboardingBack => 'Retour';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingInitialize => 'Initialiser LifeOS';

  @override
  String get onboardingOptionalSuffix => '(facultatif)';

  @override
  String get onboardingStepActorTitle => 'L\'Acteur';

  @override
  String get onboardingStepActorSubtitle =>
      'Vos données biométriques servent de base à chaque métrique calculée par LifeOS.';

  @override
  String get onboardingGenderLabel => 'SEXE';

  @override
  String get onboardingGenderMale => 'Homme';

  @override
  String get onboardingGenderFemale => 'Femme';

  @override
  String get onboardingAgeLabel => 'Âge';

  @override
  String get onboardingUnitYears => 'ans';

  @override
  String get onboardingHeightLabel => 'Taille';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'Poids';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'Le Moteur';

  @override
  String get onboardingStepEngineSubtitle =>
      'Affections actives, médicaments et compléments — utilisés pour des conseils IA sûrs et personnalisés.';

  @override
  String get onboardingConditionsLabel => 'Affections médicales';

  @override
  String get onboardingConditionsHint => 'p. ex. asthme, hypertension';

  @override
  String get onboardingMedicationsLabel => 'Médicaments en cours';

  @override
  String get onboardingMedicationNamePlaceholder => 'Nom du médicament';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dose (p. ex. 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder =>
      'Fréquence (p. ex. 1×/jour)';

  @override
  String get onboardingSupplementsLabel => 'Compléments';

  @override
  String get onboardingSupplementNamePlaceholder => 'Nom du complément';

  @override
  String get onboardingSupplementDosePlaceholder => 'Dose (p. ex. 1000 UI)';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Fréquence (p. ex. quotidien)';

  @override
  String get onboardingAllergiesLabel => 'Allergies';

  @override
  String get onboardingAllergiesHint => 'p. ex. arachides, pénicilline';

  @override
  String get onboardingStepMotionTitle => 'Le Mouvement';

  @override
  String get onboardingStepMotionSubtitle =>
      'Définissez votre niveau d\'activité et vos jours d\'entraînement réguliers.';

  @override
  String get onboardingActivityLevelLabel => 'NIVEAU D\'ACTIVITÉ';

  @override
  String get onboardingActivitySedentary => 'Sédentaire';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Travail de bureau, surtout assis.';

  @override
  String get onboardingActivityLight => 'Légèrement actif';

  @override
  String get onboardingActivityLightDesc => '1–3 séances légères/semaine.';

  @override
  String get onboardingActivityModerate => 'Modérément actif';

  @override
  String get onboardingActivityModerateDesc => '3–5 séances modérées/semaine.';

  @override
  String get onboardingActivityVery => 'Très actif';

  @override
  String get onboardingActivityVeryDesc =>
      '6 séances intenses ou plus/semaine.';

  @override
  String get onboardingActivitySuper => 'Extrêmement actif';

  @override
  String get onboardingActivitySuperDesc => 'Athlète / travail physique.';

  @override
  String get onboardingWorkoutDaysLabel => 'JOURS D\'ENTRAÎNEMENT';

  @override
  String get onboardingDayMon => 'L';

  @override
  String get onboardingDayTue => 'M';

  @override
  String get onboardingDayWed => 'M';

  @override
  String get onboardingDayThu => 'J';

  @override
  String get onboardingDayFri => 'V';

  @override
  String get onboardingDaySat => 'S';

  @override
  String get onboardingDaySun => 'D';

  @override
  String get onboardingStepRechargeTitle => 'La Recharge';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Un sommeil de qualité est la base de toutes les autres métriques.';

  @override
  String get onboardingSleepTargetLabel => 'Durée de sommeil cible';

  @override
  String get onboardingUnitHours => 'h';

  @override
  String get onboardingScheduleLabel => 'HORAIRES';

  @override
  String get onboardingBedtimeLabel => 'Coucher';

  @override
  String get onboardingWakeUpLabel => 'Réveil';

  @override
  String get onboardingStepNorthStarTitle => 'L\'Étoile Polaire';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Choisissez votre direction. Nous calculons le reste.';

  @override
  String get onboardingGoalLose => 'Perdre';

  @override
  String get onboardingGoalLoseDesc =>
      'Déficit calorique soutenu en préservant la masse maigre.';

  @override
  String get onboardingGoalMaintain => 'Maintenir';

  @override
  String get onboardingGoalMaintainDesc =>
      'Poids stable, accent sur la performance et la récupération.';

  @override
  String get onboardingGoalGain => 'Prendre';

  @override
  String get onboardingGoalGainDesc =>
      'Surplus visant l\'hypertrophie musculaire.';

  @override
  String get onboardingDailyFuelLabel => 'VOTRE CARBURANT QUOTIDIEN';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'PROTÉINES';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Définir un nouveau mot de passe';

  @override
  String get resetPasswordBody =>
      'Saisissez un nouveau mot de passe pour votre compte.';

  @override
  String get resetPasswordSubmit => 'Mettre à jour le mot de passe';

  @override
  String get resetPasswordSuccess => 'Votre mot de passe a été mis à jour.';

  @override
  String get resetPasswordFailed =>
      'Impossible de mettre à jour le mot de passe. Veuillez réessayer.';

  @override
  String get onb2HeroTitle => 'Une IA qui voit toute votre vie.';

  @override
  String get onb2HeroQuote =>
      'Rien ne quitte votre appareil, sauf si vous activez la synchronisation.';

  @override
  String get onb2Proof1T => 'Chiffré';

  @override
  String get onb2Proof1D =>
      'Verrouillé sur l\'appareil avec SQLCipher. Le cloud est optionnel.';

  @override
  String get onb2Proof2T => 'Sans compte';

  @override
  String get onb2Proof2D =>
      'Pas d\'e-mail. Usage complet dès la première seconde.';

  @override
  String get onb2Proof3T => 'IA sur l\'appareil';

  @override
  String get onb2Proof3D =>
      'Gemma tourne sur votre téléphone — pas de serveur.';

  @override
  String get onb2Disclaimer =>
      'LifeOS n\'est pas une app médicale ; elle ne diagnostique ni ne traite. Les motifs affichés sont des corrélations, pas de la causalité.';

  @override
  String get onb2DisclaimerAck => 'Compris';

  @override
  String get onb2Start => 'Commencer';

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
  String get onb2IntentTitle =>
      'Qu\'aimeriez-vous le plus améliorer maintenant ?';

  @override
  String get onb2IntentSub =>
      'Choisissez-en un — votre twin commence ici. Vous pourrez toujours changer.';

  @override
  String get onb2IntentSleep => 'Mieux dormir';

  @override
  String get onb2IntentSleepD => 'Rythme + repos';

  @override
  String get onb2IntentEnergy => 'Plus d\'énergie';

  @override
  String get onb2IntentEnergyD => 'Mouvement + nutrition';

  @override
  String get onb2IntentMoney => 'Maîtrise de l\'argent';

  @override
  String get onb2IntentMoneyD => 'Budget + épargne';

  @override
  String get onb2IntentFocus => 'Concentration & apprentissage';

  @override
  String get onb2IntentFocusD => 'Travail en profondeur';

  @override
  String get onb2IntentHabit => 'Habitudes régulières';

  @override
  String get onb2IntentHabitD => 'Routine + série';

  @override
  String get onb2IntentBalance => 'Équilibre global';

  @override
  String get onb2IntentBalanceD => 'Un peu de tout';

  @override
  String get onb2SkipForNow => 'Passer pour l\'instant';

  @override
  String get onb2Continue => 'Continuer';

  @override
  String get onb2ContextTitle => 'Quelques questions légères.';

  @override
  String get onb2ContextSub =>
      'Le plus lourd (médicaments, biométrie) viendra plus tard — à la première utilisation.';

  @override
  String get onb2BedtimeQ => 'À quelle heure vous couchez-vous d\'habitude ?';

  @override
  String get onb2BedBefore22 => 'Avant 22h';

  @override
  String get onb2BedAfter01 => 'Après 1h';

  @override
  String get onb2WakeQ => 'Objectif de réveil ?';

  @override
  String get onb2WakeVariable => 'variable';

  @override
  String get onb2SleepTargetLabel => 'Sommeil cible';

  @override
  String get onb2SkipStep => 'Passer';

  @override
  String get onb2TwinForming => 'Votre twin prend forme.';

  @override
  String get onb2TwinFormingSub =>
      'Un vrai départ tissé à partir de vos choix.';

  @override
  String get onb2SeedRoutineSub => '3 étapes · quotidien';

  @override
  String get onb2SeedTrackingT => 'Suivi prêt';

  @override
  String get onb2SeedTrackingD => 'Ajout rapide + manuel ou HealthKit';

  @override
  String get onb2SeedInsightT => 'Premier objectif d\'insight';

  @override
  String get onb2SeedInsightD => 'Votre premier motif avec 5 jours de données';

  @override
  String get onb2Ready => 'Prêt';

  @override
  String get onb2RoutineSleep => 'Routine du soir';

  @override
  String get onb2RoutineEnergy => 'Routine d\'énergie du matin';

  @override
  String get onb2RoutineMoney => 'Journal de dépenses du soir';

  @override
  String get onb2RoutineFocus => 'Bloc de concentration';

  @override
  String get onb2RoutineHabit => 'Routine d\'ancrage quotidienne';

  @override
  String get onb2RoutineBalance => 'Routine d\'équilibre du soir';

  @override
  String get onb2FirstTouchTitle => 'Un seul geste pour aujourd\'hui.';

  @override
  String get onb2FirstTouchSub =>
      'Notez votre eau — c\'est ici que votre twin commence à apprendre.';

  @override
  String get onb2WaterCup => 'Un verre d\'eau';

  @override
  String get onb2WaterHint => 'Remplissez en buvant · objectif 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'Votre premier enregistrement est arrivé. Votre twin apprend — il montrera votre premier motif avec 5 jours de données.';

  @override
  String get onb2DoLater => 'Je le ferai plus tard';

  @override
  String get onb2NotifTitle => 'Un rappel pour votre routine du soir ?';

  @override
  String get onb2NotifSub =>
      'Avec la voix de votre mentor, 1 par jour maximum. Désactivable à tout moment.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifPreviewBody =>
      '\"La routine du soir approche. Prêt à clore la journée ?\"';

  @override
  String get onb2NotifFootnote =>
      'Pas de spam. Un seul rappel doux, à l\'heure de votre routine.';

  @override
  String get privacyHookPermissionMicro =>
      'Reminders are scheduled on your device — nothing about them leaves it.';

  @override
  String get onb2NotifDecline => 'Pas maintenant';

  @override
  String get onb2NotifAccept => 'Me le rappeler';

  @override
  String get onb2PaywallTitle => 'Votre twin doit-il aller plus loin ?';

  @override
  String get onb2PaywallSub =>
      'Commencez librement avec Free. Pro débloque des analyses plus poussées.';

  @override
  String get onb2FreeFeatures =>
      '5 domaines · ajout rapide · résumé hebdo · 5 routines actives';

  @override
  String get onb2ProFeatures =>
      'Routines illimitées · IA sur l\'appareil · corrélations entre domaines · HealthKit · résumé mensuel · sync chiffrée';

  @override
  String get onb2ContinueFree => 'Continuer avec Free';

  @override
  String get onb2TryPro => 'Essayer Pro';

  @override
  String get todayNowKickerRoutine => 'MAINTENANT · ROUTINE';

  @override
  String get todayNowKickerBreak => 'MAINTENANT · PAUSE';

  @override
  String get todayNowKickerEvening => 'MAINTENANT · FIN DE JOURNÉE';

  @override
  String get todayNowMoodSub => 'check-in de midi · 10 secondes';

  @override
  String get todayNowEveningTitle => 'Racontez votre journée en 5 minutes.';

  @override
  String get todayNowEveningSub => 'Z-Report · voix ou texte';

  @override
  String get todayNowStartZ => 'Démarrer le Z-Report';

  @override
  String get todayNowTomorrow => 'Demain';

  @override
  String get todayNowComplete => 'Terminer';

  @override
  String get todayNowSnooze => 'Plus tard';

  @override
  String get todayNowAllDone =>
      'Tout est fait pour aujourd\'hui — surveillez juste le pouls.';

  @override
  String get todayNowTodayTag => 'aujourd\'hui';

  @override
  String get todaySectionPulse => 'Pouls des domaines';

  @override
  String get todayArchiveRow => 'Archives — jours passés';

  @override
  String get pw2Hero => 'Laissez votre twin aller plus loin.';

  @override
  String get pw2HeroSub =>
      'Commencez librement avec Free. Pro débloque les corrélations entre domaines et l\'analyse quotidienne sur l\'appareil.';

  @override
  String get pw2TableTitle => 'Comparaison honnête';

  @override
  String get pw2RowDomains => 'Suivi de base, 5 domaines';

  @override
  String get pw2RowQuickAdd => 'Ajout rapide';

  @override
  String get pw2RowWeekly => 'Résumé hebdomadaire';

  @override
  String get pw2RowRoutines => 'Routines actives';

  @override
  String get pw2RowTrackers => 'Custom trackers';

  @override
  String get pw2RowAiJournal => 'Analyse de journal par IA sur l\'appareil';

  @override
  String get pw2RowCross => 'Corrélations entre domaines';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Résumé mensuel';

  @override
  String get pw2RowVoiceZ => 'Z-Report vocal';

  @override
  String get pw2RowAnalytics => 'Analyses avancées';

  @override
  String get pw2RowSync => 'Synchronisation du suivi entre appareils';

  @override
  String get pw2RowExport => 'Export de données';

  @override
  String get pw2TrialTitle => 'Essai de 14 jours · quoi et quand';

  @override
  String get pw2TrialNoSurprise => 'Pas de surprise. Dates claires.';

  @override
  String get pw2TrialN1T => 'Aujourd\'hui · accès complet';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · toutes les fonctions Pro';
  }

  @override
  String get pw2TrialN2T => 'Jour 12 · toujours gratuit';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · encore 2 jours — annulable à tout moment dans le store';
  }

  @override
  String get pw2TrialN3T => 'Jour 14 · facturation';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · le store prélève sauf annulation';
  }

  @override
  String get pw2TrialCta => 'Essayer 14 jours gratuits';

  @override
  String get pw2GoPro => 'Passer à Pro';

  @override
  String get pw2GoPlus => 'Passer à Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mois · renouvellement auto · annulable à tout moment';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/an · renouvellement auto · annulable à tout moment';
  }

  @override
  String get pw2PeriodMonthly => 'Mensuel';

  @override
  String get pw2PeriodYearly => 'Annuel';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Économisez $percent %';
  }

  @override
  String get pw2YearlyTrialNote =>
      'L\'essai gratuit s\'applique aux formules mensuelles — la formule annuelle démarre immédiatement.';

  @override
  String get pw2NoTrialNote =>
      'Pas d\'essai sur ce produit — mais Free est toujours complet et illimité. Essayez-le d\'abord.';

  @override
  String get pw2StoreFailMsg =>
      'Impossible de joindre le store. Les prix n\'ont pas chargé — vérifiez la connexion.';

  @override
  String get pw2CtaWaitsPrice => 's\'active quand le prix charge';

  @override
  String get pw2FreeWorks =>
      'Free fonctionne toujours pleinement — même si les prix ne chargent pas.';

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
      'On fait connaissance. Je m\'affinerai à mesure que tu me nourris.';

  @override
  String get twinStateSparse => 'Je prends forme — encore quelques jours.';

  @override
  String get twinStateRich => 'Je te connais bien maintenant. Une question ?';

  @override
  String get twinStateDormant =>
      'Je suis là, j\'attendrai. Reviens quand tu seras prêt.';

  @override
  String get twinLabel => 'TON TWIN';

  @override
  String get healthConnectTitle => 'Connectez vos données de santé';

  @override
  String healthConnectBody(String source) {
    return 'Importez pas, sommeil, fréquence cardiaque et entraînements depuis $source automatiquement. Vos données restent chiffrées sur l\'appareil.';
  }

  @override
  String get healthConnectCta => 'Connecter';

  @override
  String get healthConnectConnected => 'Connecté';

  @override
  String get healthConnectSyncNow => 'Synchroniser';

  @override
  String get healthConnectSyncing => 'Synchronisation…';

  @override
  String healthConnectStepsToday(String steps) {
    return '$steps pas aujourd\'hui';
  }

  @override
  String get healthConnectDenied =>
      'Autorisation requise — activez l\'accès santé dans les Réglages.';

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
      'Complété automatiquement depuis vos données de santé';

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
  String get entitlementRepairTitle =>
      'Nous n\'avons pas pu confirmer ton abonnement';

  @override
  String get entitlementRepairBody =>
      'Ton achat est actif sur cet appareil, mais notre serveur n\'a pas pu l\'associer à ton compte. En cas de réinstallation ou de changement de téléphone, tu pourrais perdre l\'accès. La restauration prend quelques secondes.';

  @override
  String get entitlementRepairAction => 'Restaurer les achats';

  @override
  String get entitlementRepairBusy => 'Restauration…';
}
