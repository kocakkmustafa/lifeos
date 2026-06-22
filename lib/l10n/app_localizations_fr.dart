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
      'Les schémas sont des corrélations. Force ≥ 0,7 solide · 0,5–0,7 possible. Ils n\'impliquent pas de causalité — ce sont des signaux qui évoluent ensemble.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Quand \"$a\" augmente, \"$b\" a tendance à augmenter aussi.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Quand \"$a\" augmente, \"$b\" a tendance à diminuer.';
  }

  @override
  String get brainInsightStrengthLabel => 'force';

  @override
  String brainInsightDetailMeasured(Object note, Object n, Object r) {
    return '$note\nMesuré sur $n jours communs (r = $r).';
  }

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
  String get brainSettingsDisclaimer =>
      'Ton cerveau reste sur ton appareil, chiffré. Les suggestions sont fournies à titre informatif uniquement ; ni diagnostic ni conseil en investissement.';

  @override
  String get brainSettingsPrivacyCard =>
      'Ton cerveau est à 100 % sur ton appareil, chiffré (sqlite3mc). Aucune donnée personnelle n\'en sort. Seules des requêtes anonymes sont envoyées pour les prix/actus/météo.';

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
  String get healthLastBloodworkMeta =>
      'DERNIÈRE ANALYSE · 14 FÉVRIER · PANEL 3';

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
  String get miscWeeklyCardMood => 'Humeur moyenne';

  @override
  String get miscWeeklyCardFocus => 'Heures de concentration';

  @override
  String get miscWeeklyCardHabit => 'Habitudes';

  @override
  String get miscWeeklyCardAlignment => 'Alignement';

  @override
  String get miscWeeklyAiRoleTag => 'RÉFLEXION · IA';

  @override
  String get miscWeeklySectionRetreat => 'RETRAITE EN 3 QUESTIONS';

  @override
  String get miscWeeklyQuestion1Label => 'question 1';

  @override
  String get miscWeeklyQuestion2Label => 'question 2';

  @override
  String get miscWeeklyQuestion3Label => 'question 3';

  @override
  String get miscWeeklySectionThemes => 'NUAGES DE THÈMES (30 DERNIERS J)';

  @override
  String get miscWeeklySaveReport => 'Enregistrer le rapport hebdomadaire';

  @override
  String get miscWeeklyPastReports => 'Rapports passés (28)';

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
  String get settingsMemoryAddPreviewQuote =>
      '\"Je vais enregistrer ceci dans la catégorie vie avec 72 % de confiance. J\'en tiendrai compte lors du prochain échange.\"';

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
  String get onb2HeroTitle => 'La seule IA qui voit toute votre vie.';

  @override
  String get onb2HeroQuote => 'Rien ne quitte votre appareil.';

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
  String get pw2RowSync => 'Sync et sauvegarde chiffrées';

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
  String get pw2TrialN2T => 'Jour 12 · rappel';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · avis « facturation dans 2 jours »';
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
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Complété automatiquement depuis vos données de santé';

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
