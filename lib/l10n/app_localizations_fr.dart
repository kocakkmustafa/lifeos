// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'Avis de confidentialité';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Certaines autorisations ont été désactivées pour votre sécurité.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'Nous n\'avons pas pu terminer la désactivation de certaines autorisations, nous avons donc arrêté de réessayer.';

  @override
  String get pendingWithdrawalBannerOk => 'OK';

  @override
  String get pendingWithdrawalBannerReopen => 'Réactiver les autorisations';

  @override
  String get bloodCatalogRangeTitle => 'À propos de ces plages';

  @override
  String get bloodCatalogRangeBody =>
      'Il s’agit de plages du catalogue, et non de celles de votre bilan de laboratoire. Vérifiez les unités et l’intervalle de référence indiqués sur votre propre compte rendu.';

  @override
  String get bloodCatalogReviewTitle => 'Examiner vos résultats';

  @override
  String get bloodCatalogReviewBody =>
      'Une valeur comprise ou non dans ces plages ne permet pas, à elle seule, de diagnostiquer ou d’exclure une affection. Discutez de vos résultats avec un professionnel de santé qualifié.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Cet écran n’évalue pas les urgences. En cas de symptômes urgents, consultez sans attendre un service médical d’urgence.';

  @override
  String get lifeGratitudeGuidance =>
      'Vous pouvez laisser des lignes vides. Enregistrez quand vous le souhaitez.';

  @override
  String get lifeBreathingGuidance =>
      'Choisissez un rythme et suivez le minuteur. Vous pouvez faire une pause à tout moment.';

  @override
  String get settingsMentorSampleLabel => 'EXEMPLE DE STYLE';

  @override
  String get settingsMentorCalmSample1 =>
      'Choisissez un petit pas qui vous semble réalisable aujourd’hui.';

  @override
  String get settingsMentorCalmSample2 =>
      'Vous pouvez adapter votre plan sans y renoncer.';

  @override
  String get settingsMentorToughSample1 =>
      'Choisissez votre prochaine action et décidez quand vous la réaliserez.';

  @override
  String get settingsMentorToughSample2 =>
      'Précisez votre plan : quoi, quand et où ?';

  @override
  String get settingsMentorStoicSample1 =>
      'Concentrez-vous sur ce que vous pouvez influencer aujourd’hui.';

  @override
  String get settingsMentorStoicSample2 =>
      'Revenez à la prochaine étape qui dépend de vous.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'Aucune note enregistrée dans cette catégorie pour le moment.';

  @override
  String get settingsMemoryEmpty =>
      'Aucune note enregistrée. Ajoutez-en une ci-dessus pour retenir une préférence ou un détail.';

  @override
  String get settingsMemoryExamples =>
      'Exemple : « Je préfère m’entraîner le matin » ou « J’étudie mieux dans une pièce calme ».';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Ajouté le $date';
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
    return 'INDICATEURS DU SOMMEIL — CALCULS\n\n1) Temps au lit (TIB)\n   = Heure de réveil − Heure de coucher\n   = $wakeTime − $bedTime\n   = $tibMinutes min  (${tibHours}h)\n\n2) Temps total de sommeil (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  (${tstHours}h)\n\n3) Efficacité du sommeil (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent %\n\nDéfinitions\n  SOL  = Latence d’endormissement (temps nécessaire pour s’endormir)\n  WASO = Éveil après l’endormissement (temps d’éveil pendant la nuit)\n\nRéf. : Buysse et al. PSQI 1989 ; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline =>
      '07:00 — essayez en début de journée';

  @override
  String get routinesSuggestMindRationale =>
      'Essayez un moment calme adapté à votre matinée.';

  @override
  String get routinesSuggestSleepHeadline =>
      '22:00 — une heure avant le coucher';

  @override
  String get routinesSuggestSleepRationale =>
      'Choisissez un horaire régulier avant le coucher qui vous convient.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — en fin d’après-midi';

  @override
  String get routinesSuggestMovementRationale =>
      'Essayez cet horaire et adaptez-le à votre emploi du temps.';

  @override
  String get routinesSuggestNutritionHeadline =>
      '08:00 — associez-le au petit-déjeuner';

  @override
  String get routinesSuggestNutritionRationale =>
      'Utilisez le petit-déjeuner comme rappel de votre routine.';

  @override
  String get routinesSuggestFocusHeadline =>
      '09:30 — un créneau de concentration matinal';

  @override
  String get routinesSuggestFocusRationale =>
      'Réservez un créneau de concentration adapté à votre journée.';

  @override
  String get rutinStringsRoutinesTitle => 'Mes routines';

  @override
  String get rutinStringsRoutineScreenTitle => 'Routine';

  @override
  String get rutinStringsRoutinesTodayLabel => 'Aujourd’hui';

  @override
  String get rutinStringsRoutinesTodayCaption => 'routines terminées';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => 'Aucune routine aujourd’hui';

  @override
  String get rutinStringsRoutineDoneToday => 'Fait aujourd’hui';

  @override
  String get rutinStringsRoutineWaitingToday => 'En attente aujourd’hui';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return '7 derniers jours $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'Terminer aujourd’hui';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return 'Terminer $name aujourd’hui';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'Terminée';

  @override
  String get rutinStringsRoutinesInsightsLink => 'Analyses des routines';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'Aucune routine pour l’instant';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'Vous n’avez aucune routine enregistrée. Elles apparaîtront ici dès qu’elles existeront.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'routines';

  @override
  String get rutinStringsInsightsTitle => 'Analyses des routines';

  @override
  String get rutinStringsInsightsConsistency => 'Régularité';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      '30 derniers jours, moyenne par routine';

  @override
  String get rutinStringsInsightsStatActive => 'Routines actives';

  @override
  String get rutinStringsInsightsStatLast30 => '30 derniers jours';

  @override
  String get rutinStringsInsightsStatTotal => 'Total';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours',
      one: '$n jour',
    );
    return 'Votre routine la plus souvent terminée ces 30 derniers jours : $name ($_temp0).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'Votre meilleur jour de la semaine : $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'Par domaine';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réalisations',
      one: '$count réalisation',
    );
    return '$_temp0 · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'Données de santé';

  @override
  String get rutinStringsRoutineStreakCaption => 'jours d’affilée';

  @override
  String get rutinStringsRoutineLongest => 'Plus longue';

  @override
  String get rutinStringsRoutineStrength => 'Solidité de l’habitude';

  @override
  String get rutinStringsRoutineLast30 => '30 derniers jours';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n j';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'Un jour de grâce a été utilisé ; la série continue.';

  @override
  String get rutinStringsRoutineTodayTitle => 'Aujourd’hui';

  @override
  String get rutinStringsRoutineDetailsTitle => 'Détails';

  @override
  String get rutinStringsRoutineKvArea => 'Domaine';

  @override
  String get rutinStringsRoutineKvFrequency => 'Fréquence';

  @override
  String get rutinStringsRoutineKvStreakType => 'Type de série';

  @override
  String get rutinStringsRoutineKvCritical => 'Importante';

  @override
  String get rutinStringsRoutineKvReminder => 'Rappel';

  @override
  String get rutinStringsRoutineKvTracking => 'Suivi';

  @override
  String get rutinStringsRoutineKvIdentity => 'Énoncé d’identité';

  @override
  String get rutinStringsRoutineKvTemplate => 'Source du modèle';

  @override
  String get rutinStringsRoutineYes => 'Oui';

  @override
  String get rutinStringsHeatmapTitle => '12 dernières semaines';

  @override
  String get rutinStringsHeatmapLegendDone => 'Fait';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'Ignoré';

  @override
  String get rutinStringsHeatmapLegendNone => 'Aucune donnée';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done jours faits',
      one: '$done jour fait',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped ignorés',
      one: '$skipped ignoré',
    );
    return 'Au cours des 12 dernières semaines : $_temp0, $_temp1.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'fait';

  @override
  String get rutinStringsHeatmapStateSkipped => 'ignoré';

  @override
  String get rutinStringsHeatmapStateNone => 'aucune donnée';

  @override
  String get rutinStringsWeeklyTitle => 'Réalisation hebdomadaire';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'Jours faits par semaine : $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total jours faits',
      one: '$total jour fait',
    );
    String _temp1 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: '$best jours',
      one: '$best jour',
    );
    return '$_temp0 en 12 semaines. Meilleure semaine : $_temp1.';
  }

  @override
  String get rutinStringsWeeklyEmpty => 'Aucun jour terminé sur cette période.';

  @override
  String get rutinStringsRoutineNotesTitle => 'Notes';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'Dimanche 20:00 — bilan hebdomadaire';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Réservez chaque semaine un moment pour faire le point sur vos finances.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Essayez à 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Choisissez un horaire régulier adapté à votre journée.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Envisagez un bilan hebdomadaire';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Essayez un rythme hebdomadaire et adaptez-le au besoin.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — un créneau de concentration matinal';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Choisissez un horaire d’étude adapté à votre emploi du temps.';

  @override
  String get financeMerchantLabel => 'Commerçant';

  @override
  String get lifeJournalTemplatesSub => 'Gratitude, stoïcisme, pages du matin';

  @override
  String get brainInsightsRecordedData => 'DONNÉES ENREGISTRÉES';

  @override
  String get nightThemeSystem => 'Système';

  @override
  String get nightThemeLight => 'Clair';

  @override
  String get nightThemeDark => 'Sombre';

  @override
  String get nightThemeHelp =>
      'Le mode système suit l’apparence de votre appareil.';

  @override
  String get ageGateTitle => 'Avant de commencer';

  @override
  String get ageGateIntro =>
      'Indiquez votre année et votre mois de naissance. Nous ne conservons que le résultat de cette vérification, jamais votre date de naissance.';

  @override
  String get ageGateYearLabel => 'Année de naissance';

  @override
  String get ageGateMonthLabel => 'Mois de naissance';

  @override
  String get ageGateContinue => 'Continuer';

  @override
  String get ageGateLockedTitle => 'LifeOS n’est pas disponible pour vous';

  @override
  String get ageGateLockedBody =>
      'Merci pour votre franchise. LifeOS est conçu pour les adultes, nous ne pouvons donc pas ouvrir l’app pour vous. Rien n’a été supprimé sur cet appareil et vous pouvez exporter vos données à tout moment.';

  @override
  String get ageGateExportData => 'Exporter mes données';

  @override
  String get health => 'Santé';

  @override
  String get finance => 'Finances';

  @override
  String get education => 'Études';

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
  String get today => 'Aujourd’hui';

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
  String get loading => 'Chargement…';

  @override
  String get error => 'Erreur';

  @override
  String get success => 'Réussite';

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
  String get medicalDisclaimerTitle => 'Avertissement médical';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS est un outil conçu pour vous aider à suivre vos indicateurs de santé personnels. Il n’a pas vocation à établir un diagnostic, à traiter une affection ou à fournir des conseils médicaux. Les données et observations de l’application ne remplacent pas un professionnel de santé qualifié.\n\nNe prenez pas de décision de santé sur la seule base des données de LifeOS. Consultez un professionnel de santé habilité avant de modifier un médicament ou un traitement, ou de commencer un nouveau programme.\n\nEn cas d’urgence, appelez immédiatement le numéro d’urgence local.\n\nEn utilisant LifeOS, vous acceptez cet avertissement.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'J’ai lu et j’accepte cet avertissement';

  @override
  String get medicalDisclaimerAcceptButton => 'Continuer';

  @override
  String get medicalDisclaimerCloseButton => 'Fermer';

  @override
  String get close => 'Fermer';

  @override
  String get restorePurchases => 'Restaurer';

  @override
  String get restoreCompleted =>
      'Restauration demandée. L’accès apparaît après vérification de l’achat. Si rien ne change, vérifiez le compte utilisé dans votre boutique.';

  @override
  String get subscriptionActivated => 'Votre abonnement est désormais actif.';

  @override
  String get addVehicle => 'Ajouter un véhicule';

  @override
  String get invalidNumber => 'Veuillez saisir un nombre valide';

  @override
  String get biologicalAge => 'Âge biologique';

  @override
  String get brainTopBarLabel => 'Cerveau';

  @override
  String get brainCrossPatternsHero => 'Tendances croisées.';

  @override
  String get appFailureDetailsLabel => 'Détails';

  @override
  String get brainAskSectionLabel => 'INTERROGER LE CERVEAU';

  @override
  String get brainAskHelper =>
      'Posez une question fondée sur vos propres données de vie, par exemple : « Que fais-je les jours où je dors le mieux ? »';

  @override
  String get brainAskThinking => 'Le cerveau réfléchit…';

  @override
  String get brainAskButton => 'Interroger le cerveau';

  @override
  String get brainDisclaimerShort =>
      'Les suggestions sont fournies à titre informatif ; elles ne constituent ni un diagnostic ni un conseil en investissement.';

  @override
  String get brainInsightsEmpty =>
      'Aucune tendance pour le moment. L’analyse nécessite au moins 14 jours de données communes, par exemple l’humeur et le sommeil aux mêmes dates. Même avec suffisamment de données, aucune tendance n’est garantie.';

  @override
  String get brainInsightsEmptyCta => 'Commencer avec un modèle';

  @override
  String get brainInsightActionCta => 'Transformer en routine';

  @override
  String brainInsightsSummary(int total, int strong) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total relations',
      one: '$total relation',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strong,
      locale: localeName,
      other: '$strong signaux forts',
      one: '$strong signal fort',
    );
    return 'J’ai repéré $_temp0, dont $_temp1. Laquelle souhaitez-vous examiner ?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Toutes · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Fortes · $count';
  }

  @override
  String get brainNoStrongInFilter => 'Aucune tendance forte pour ce filtre.';

  @override
  String get brainCorrelationFootnote =>
      'Les tendances sont des corrélations. Intensité ≥ 0,85 : forte · 0,60–0,85 : possible · au moins 14 jours communs. Elles n’impliquent pas de causalité : ce sont des signaux qui évoluent ensemble.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Quand « $a » augmente, « $b » tend aussi à augmenter.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Quand « $a » augmente, « $b » tend à diminuer.';
  }

  @override
  String get brainVerdictStrong => 'forte';

  @override
  String get brainVerdictCandidate => 'possible';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours communs',
      one: '$n jour commun',
    );
    return 'Mesuré sur $_temp0 (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Période : $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Corrélation, et non causalité : un signal à observer, pas un diagnostic.';

  @override
  String get brainInsightConfHigh => 'Confiance élevée';

  @override
  String get brainInsightConfMedium => 'Confiance moyenne';

  @override
  String get brainInsightConfLow => 'Confiance faible';

  @override
  String get brainInsightConfUncertain => 'Incertain';

  @override
  String get periodSummaryTitle => 'Résumé de la période';

  @override
  String get periodSummaryComputedNote =>
      'Calculé sur cet appareil à partir de vos enregistrements.';

  @override
  String get periodSummaryWeek => 'Cette semaine';

  @override
  String get periodSummaryMonth => 'Ce mois-ci';

  @override
  String get periodSummaryWeekSoFar =>
      'Cette semaine jusqu’à présent, comparée à la même partie de la semaine dernière.';

  @override
  String get periodSummaryMonthSoFar =>
      'Ce mois-ci jusqu’à présent, comparé à la même partie du mois dernier.';

  @override
  String get periodSummaryEmpty =>
      'Aucun enregistrement dans ce domaine pour cette période.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      many: '$count enregistrements',
      one: '$count enregistrement',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sur $count jours',
      many: 'sur $count jours',
      one: 'sur $count jour',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'Moyenne $mean (minimum $min, maximum $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'Une seule valeur : $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entrées marquées comme n’ayant pas eu lieu, comptées comme 0',
      many:
          '$count entrées marquées comme n’ayant pas eu lieu, comptées comme 0',
      one: '$count entrée marquée comme n’ayant pas eu lieu, comptée comme 0',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod =>
      'Aucun enregistrement sur cette période';

  @override
  String periodSummaryPrevious(String records) {
    return 'Période précédente : $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'Aucun enregistrement sur la période précédente, donc aucune comparaison.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'Variation de la moyenne : $delta';
  }

  @override
  String get periodSummaryMeanSame => 'Moyenne inchangée';

  @override
  String get periodSummaryMeanTooLittle =>
      'Trop peu de valeurs pour comparer les moyennes.';

  @override
  String get periodSummaryMeanNotComparable =>
      'Les moyennes n’ont pas pu être comparées.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      many: '$count enregistrements',
      one: '$count enregistrement',
    );
    return 'Sources : $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements de plus non listés',
      many: '$count enregistrements de plus non listés',
      one: '$count enregistrement de plus non listé',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'n’a pas eu lieu';

  @override
  String get periodSummaryHiddenNote =>
      'Les domaines dont la catégorie est désactivée dans les réglages de la mémoire ne sont pas affichés ici.';

  @override
  String get periodSummaryNearZero => 'presque 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours',
      one: '$n jour',
    );
    return '$_temp0 de données';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours',
      one: '$n jour',
    );
    return 'Données insuffisantes ($_temp0) — aucune relation affirmée';
  }

  @override
  String get brainInsightConfNotCausationShort => 'Une relation, pas une cause';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'Après une journée où « $a » est plus élevé, « $b » tend à être plus élevé le lendemain.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'Après une journée où « $a » est plus élevé, « $b » tend à être plus bas le lendemain.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'Intervalle à 95 % pour r : $low à $high.';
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
    return 'Jours où « $a » est plus élevé (n=$highDays) : « $b » en moyenne $highMean · jours plus bas (n=$lowDays) : $lowMean.';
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
    return 'Après les jours où « $a » est plus élevé (n=$highDays) : « $b » le lendemain en moyenne $highMean · après les jours plus bas (n=$lowDays) : $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Après une journée où « $a » est plus élevé, « $b » tend à être plus élevé $_temp0 plus tard.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Après une journée où « $a » est plus élevé, « $b » tend à être plus bas $_temp0 plus tard.';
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
      other: '$days jours',
      one: '$days jour',
    );
    return 'Après les jours où « $a » est plus élevé (n=$highDays) : « $b » $_temp0 plus tard en moyenne $highMean · après les jours plus bas (n=$lowDays) : $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '« $a » × « $b » : pas encore assez de jours communs — encore nécessaires : $days.';
  }

  @override
  String get appLockTitle => 'LifeOS est verrouillé';

  @override
  String get appLockSubtitle => 'Déverrouillez pour continuer.';

  @override
  String get appLockUnlock => 'Déverrouiller';

  @override
  String get appLockReason => 'Déverrouillez LifeOS pour voir vos données';

  @override
  String get appLockUnavailable =>
      'Configurez Face ID, Touch ID, une empreinte ou un code de l’appareil pour utiliser le verrouillage.';

  @override
  String get appLockSettingTitle => 'Verrouillage de l’app';

  @override
  String get appLockSettingSub =>
      'Demander Face ID, une empreinte ou le code de l’appareil à l’ouverture de LifeOS.';

  @override
  String get brainStreakForgivenessNote =>
      'Manquer une journée ne brise pas une habitude : les recherches montrent qu’une seule omission ne vous fait pas repartir de zéro. Reprenez là où vous en étiez.';

  @override
  String get reengageChannelName => 'Rappels bienveillants';

  @override
  String get reengageChannelDesc =>
      'Une invitation rare et douce à découvrir ce que votre jumeau a appris, sans insistance.';

  @override
  String get earlyWindowTitle =>
      'Deuxième semaine — le passage le plus délicat';

  @override
  String get earlyWindowBody =>
      'Les habitudes s’installent en moyenne en 66 jours, et les semaines 2 et 3 sont celles où la plupart des personnes décrochent. Manquer une journée n’annule rien : de petits pas suffisent.';

  @override
  String get reengageTitle => 'Une semaine calme — ce n’est pas grave';

  @override
  String get reengageBody =>
      'Deux minutes suffisent pour voir ce que votre jumeau a appris sur vous. Aucune saisie nécessaire.';

  @override
  String get routinesTodayCompleteAction => 'Terminer';

  @override
  String get routinesSkipToday => 'Choisir de passer aujourd’hui';

  @override
  String get routinesSkipTodaySub =>
      'Votre série et la solidité de l’habitude sont préservées : c’est un choix, pas un oubli.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '$name passé aujourd’hui : votre série est préservée.';
  }

  @override
  String get todayFreshStartKicker => 'NOUVEAU DÉPART';

  @override
  String get todayFreshStartWeek =>
      'Une nouvelle semaine : le bon moment pour commencer quelque chose de petit.';

  @override
  String get todayFreshStartMonth =>
      'Un nouveau mois : le bon moment pour commencer quelque chose de petit.';

  @override
  String get todayFreshStartCta => 'Parcourir les programmes';

  @override
  String get todayFreshStartDismiss => 'Pas aujourd’hui';

  @override
  String get routinesStrengthLabel => 'SOLIDITÉ DE L’HABITUDE';

  @override
  String get routinesStrengthHint =>
      'Les jours récents comptent davantage ; une absence l’affaiblit sans jamais la remettre à zéro.';

  @override
  String get settingsRowYourDataTitle => 'À propos de vos données';

  @override
  String get settingsRowYourDataSub =>
      'Où elles résident, ce que voit l’IA, ce qui est synchronisé';

  @override
  String get yourDataTitle => 'Vos données';

  @override
  String get yourDataHero =>
      'Saisie locale. Les saisies manuelles fonctionnent hors ligne.';

  @override
  String get yourDataWhereTitle => 'OÙ ELLES RÉSIDENT';

  @override
  String get yourDataWhereBody =>
      'LifeOS conserve vos données sur cet appareil. Si vous activez la synchronisation cloud, les données de mesure prises en charge sont aussi envoyées vers votre compte. La protection du stockage dépend de la plateforme et du type de stockage.';

  @override
  String get yourDataAiTitle => 'CE QUE VOIT L’IA';

  @override
  String get yourDataAiBody =>
      'L’IA en ligne reçoit uniquement le texte présenté pour votre accord à chaque demande, avec une date de référence locale si nécessaire. Cet écran indique le fournisseur et le modèle. Votre historique, vos photos et vos enregistrements audio ne sont pas joints automatiquement. La saisie manuelle fonctionne hors ligne sans IA.';

  @override
  String get yourDataSyncTitle =>
      'CE QUI EST SYNCHRONISÉ — UNIQUEMENT SI VOUS L’ACTIVEZ';

  @override
  String get yourDataSyncBody =>
      'La synchronisation cloud reste désactivée tant que vous ne l’activez pas pour un compte connecté. Elle couvre les mesures et entrées pris en charge ; elle ne constitue pas une sauvegarde complète de tous les domaines. Consultez les informations de confidentialité avant d’activer la synchronisation ou des sources de données externes.';

  @override
  String get yourDataProofTitle => 'VÉRIFIEZ PAR VOUS-MÊME';

  @override
  String get yourDataProofBody =>
      'La saisie manuelle et les observations locales disponibles fonctionnent hors ligne. L’IA en ligne facultative nécessite une connexion, un service disponible et votre accord sur le texte exact de chaque demande. La synchronisation cloud est un choix distinct ; la saisie manuelle reste disponible lorsque l’IA ne l’est pas.';

  @override
  String get yourDataYoursTitle => 'VOS DONNÉES VOUS APPARTIENNENT';

  @override
  String get yourDataBackupCta => 'Sauvegarder vos données';

  @override
  String get yourDataPolicyCta => 'Politique de confidentialité';

  @override
  String get todayCaptureHint =>
      'Saisissez : « café 45, eau 500, dormi 8 heures »';

  @override
  String get todayCaptureVoiceStart => 'Racontez votre journée';

  @override
  String get todayCaptureVoiceStop => 'Arrêter et insérer le texte';

  @override
  String get todayCaptureVoiceUnavailable =>
      'La saisie vocale n’est pas disponible sur cet appareil ou dans cette langue. Vous pouvez écrire à la place.';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées enregistrées',
      one: '$count entrée enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get captureSheetTitle => 'VOICI CE QUE J’AI COMPRIS';

  @override
  String get captureSheetUnknown => 'non compris — ne sera pas enregistré';

  @override
  String get captureSheetUnknownLabel => 'Non compris';

  @override
  String get captureSheetLowConfidence => 'à vérifier';

  @override
  String get captureSheetEdit => 'Corriger la valeur';

  @override
  String get captureSheetEditInvalid =>
      'Cette valeur ne convient pas à ce type d’entrée.';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '$count entrée',
    );
    return 'Ajouter $_temp0';
  }

  @override
  String get captureSheetCancel => 'Annuler';

  @override
  String get captureTypeExpense => 'Dépense';

  @override
  String get captureTypeIncome => 'Revenu';

  @override
  String get captureTypeWater => 'Eau';

  @override
  String get captureTypeSleep => 'Sommeil';

  @override
  String get captureTypeCaffeine => 'Caféine';

  @override
  String get captureTypeWorkout => 'Exercice';

  @override
  String get captureTypeSteps => 'Pas';

  @override
  String get captureTypeMood => 'Humeur';

  @override
  String get captureTypeBill => 'Facture';

  @override
  String get captureTypeAppointment => 'Rendez-vous';

  @override
  String get captureTypeWarranty => 'Garantie';

  @override
  String get captureTypeReceipt => 'Reçu';

  @override
  String get captureSheetDateNeeded => 'date requise';

  @override
  String get captureTwinTitle => 'Ressemble à un doublon';

  @override
  String get captureTwinBody =>
      'Un enregistrement très similaire existe déjà. L’ajouter quand même ?';

  @override
  String get captureTwinAdd => 'Ajouter quand même';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count déjà enregistré(s) — ignoré(s)';
  }

  @override
  String get financeDueTitle => 'À ÉCHÉANCE';

  @override
  String get financeDueConfirm => 'Enregistrer';

  @override
  String get financeDueSkip => 'Passer';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title enregistré';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / an';
  }

  @override
  String get financeSubsDueBadge => 'à échéance';

  @override
  String get financeSubKindSubscription => 'Abonnement';

  @override
  String get financeSubKindBill => 'Facture';

  @override
  String get financeSubKindRent => 'Loyer';

  @override
  String get financeSubKindSalary => 'Salaire';

  @override
  String get financeSubsFieldNextCharge => 'Prochaine échéance (facultatif)';

  @override
  String get financeBudgetMethodFlat => 'Libre';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Base zéro';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Non affecté : $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Surallocation : $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Chaque unité a un rôle.';

  @override
  String get financeBudgetNoIncomeNote =>
      'Aucun revenu enregistré ce mois-ci : les objectifs ne peuvent pas être calculés, et nous ne les inventons pas.';

  @override
  String get financeBudgetApply503020 => 'Appliquer à partir des revenus réels';

  @override
  String get financeBudget503020Applied =>
      '3 enveloppes définies à partir des revenus réels du mois';

  @override
  String get financeBudgetCatNeeds => 'Besoins';

  @override
  String get financeBudgetCatWants => 'Envies';

  @override
  String get financeBudgetCatSavings => 'Épargne';

  @override
  String get financeReflectTitle => 'BILAN HEBDOMADAIRE';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'Cette semaine, vous avez dépensé $amount, principalement dans $category.';
  }

  @override
  String get financeReflectQuestion =>
      'Quelles dépenses vous ont semblé justes, lesquelles relevaient de l’habitude ? Aucun jugement : simplement observer.';

  @override
  String get financeReflectCta => 'Noter une réflexion';

  @override
  String get financeReflectJournalTitle => 'Bilan financier hebdomadaire';

  @override
  String get financeReflectSaved => 'Enregistré dans votre journal';

  @override
  String get financeDueNotifTitle => 'Un élément récurrent arrive à échéance';

  @override
  String get financeDueNotifBody =>
      'Confirmez-le ou passez-le sur l’écran Finances : rien n’est enregistré sans vous.';

  @override
  String get financeReflectNotifTitle => 'Bilan financier en 2 minutes';

  @override
  String get financeReflectNotifBody =>
      'La semaine se termine : un bref regard sur vos dépenses.';

  @override
  String get brainInsightHideWrong => 'Incorrect · masquer';

  @override
  String get brainMiniChartInsufficient => 'données insuffisantes';

  @override
  String get brainAskFieldHint => 'Posez une question à votre cerveau…';

  @override
  String get brainAnswerNeedsModel =>
      'L’IA est indisponible. Vos données enregistrées et vos tendances locales restent accessibles.';

  @override
  String get brainAnswerRoleTag => 'CERVEAU';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cellules',
      one: '$count cellule',
    );
    return 'Fondé sur $_temp0 — uniquement vos données.';
  }

  @override
  String get brainSettingsTopBar => 'Réglages du cerveau';

  @override
  String get brainSettingsSubtitle =>
      'Gérez la disponibilité du cerveau, le stockage local et vos choix de confidentialité.';

  @override
  String get brainSettingsPrivacySection => '🔒 CONFIDENTIALITÉ';

  @override
  String get brainSettingsPreparing => 'Préparation…';

  @override
  String get brainSettingsCycleSection => '🩸 SUIVI DES RÈGLES / DU CYCLE';

  @override
  String get brainSettingsCycleDesc =>
      'Ces données restent entièrement sur votre appareil. Si vous l’activez, une carte du cycle apparaît sur l’écran Aujourd’hui ; les informations de phase rejoignent vos observations, avec l’humeur et le sommeil.';

  @override
  String get brainSettingsOpenCycleTracking => 'Activer le suivi du cycle';

  @override
  String get brainSettingsCycleCardOpened =>
      'Carte du cycle activée sur l’écran Aujourd’hui.';

  @override
  String get brainSettingsStatsSection => '📊 STATISTIQUES DU CERVEAU';

  @override
  String get brainSettingsReportDesc =>
      'Une réponse de l’IA est erronée ou inappropriée ? Signalez-la : votre signalement reste privé sur cet appareil.';

  @override
  String get aiReportTitle => 'Signaler une réponse de l’IA';

  @override
  String get aiReportSubtitle =>
      'Signalez une réponse IA inexacte ou inappropriée. Votre signalement est enregistré sur cet appareil ; vous pouvez aussi l’envoyer vous-même au support par e-mail.';

  @override
  String get aiReportReasonInaccurate => 'Inexact';

  @override
  String get aiReportReasonInappropriate => 'Inapproprié';

  @override
  String get aiReportReasonUnhelpful => 'Inutile';

  @override
  String get aiReportReasonOther => 'Autre';

  @override
  String get aiReportNoteHint => 'Ajouter des précisions (facultatif)';

  @override
  String get aiReportSubmit => 'Enregistrer le signalement';

  @override
  String get aiReportSaved =>
      'Merci : votre signalement est enregistré sur cet appareil.';

  @override
  String get brainSettingsResetSection => '🗑 RÉINITIALISER LE CERVEAU';

  @override
  String get brainSettingsResetDesc =>
      'Supprime définitivement toutes les cellules de connaissances du cerveau. Cette action est irréversible : soyez prudent.';

  @override
  String get brainSettingsResetting => 'Réinitialisation…';

  @override
  String get brainSettingsResetButton => 'Réinitialiser le cerveau';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Votre cerveau reste sur cet appareil ; l’IA en ligne ne reçoit que le texte que vous approuvez pour chaque demande. Les suggestions sont informatives et ne constituent ni un conseil médical ni un conseil en investissement.';

  @override
  String get brainSettingsDisclaimer =>
      'Les suggestions du cerveau utilisent les informations disponibles dans l’application. Elles sont uniquement informatives et ne constituent ni un diagnostic ni un conseil en investissement.';

  @override
  String get brainSettingsPrivacyCard =>
      'Les données du cerveau sont stockées sur cet appareil. L’état du stockage est indiqué ici, avec un avertissement si les données sont temporaires. L’IA en ligne facultative envoie uniquement le texte que vous approuvez pour chaque demande ; la synchronisation cloud et les sources externes sont des choix distincts.';

  @override
  String get brainStorageFallbackWarning =>
      'La base chiffrée du cerveau n’a pas pu être ouverte sur cet appareil. Le cerveau fonctionne donc en mémoire temporaire : les données de cette session ne sont PAS enregistrées et seront perdues à la fermeture de l’application. Un redémarrage résout généralement le problème.';

  @override
  String get brainSettingsModelLabel => 'Modèle';

  @override
  String get brainSettingsTierLabel => 'Niveau';

  @override
  String get brainSettingsStatusLabel => 'État';

  @override
  String get brainSettingsStatusLoaded => 'Chargé';

  @override
  String get brainSettingsCapabilitiesLabel => 'Fonctionnalités';

  @override
  String get brainTierBasic => 'Basique (texte seul)';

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
  String get brainCapabilityTranscribe => 'Reconnaissance vocale';

  @override
  String get brainCapabilityVision => 'Compréhension visuelle';

  @override
  String get brainSettingsCellCountEmpty =>
      'Votre cerveau ne contient pas encore de cellules de connaissances. Initialisez-le avec « Configuration du cerveau » ou traitez votre journée avec « Z-Report ».';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cellules',
      one: '$count cellule',
    );
    return 'Votre cerveau contient $_temp0 de connaissances.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'Impossible de charger le modèle. Vérifiez la mémoire disponible sur l’appareil. Un nouveau téléchargement nécessite une connexion réseau, votre accord et des identifiants Hugging Face vérifiés. Vous pouvez réessayer.';

  @override
  String get brainSettingsResetDone => 'Votre cerveau a été réinitialisé.';

  @override
  String get brainSettingsResetDialogBody =>
      'TOUTES les cellules de connaissances du cerveau (profil de santé, objectifs, journées traitées et tendances extraites) seront définitivement supprimées.';

  @override
  String get brainSettingsResetIrreversible => 'Cette action est irréversible.';

  @override
  String get brainSettingsCancel => 'Annuler';

  @override
  String get brainSetupTopBar => 'Configuration du cerveau';

  @override
  String get brainSetupTitle => 'Initialiser votre cerveau';

  @override
  String get brainSetupSubtitle =>
      'Les informations fournies restent SUR VOTRE APPAREIL et constituent votre cerveau personnel. Elles ne sont pas jointes automatiquement aux demandes d’IA en ligne : l’IA facultative n’envoie que le texte que vous approuvez à chaque fois. Partagez ce que vous souhaitez, tout est facultatif.';

  @override
  String get privacyHook3 =>
      'L’IA en ligne facultative nécessite une connexion et votre accord sur le texte exact de chaque demande. L’écran d’accord indique le fournisseur et le modèle. Les saisies manuelles fonctionnent sans IA.';

  @override
  String get brainSetupHealthSection => '🩺 PROFIL DE SANTÉ';

  @override
  String get brainSetupHealthDesc =>
      'Pour que le cerveau adapte prudemment ses suggestions : vos informations servent de contexte, et non de diagnostic.';

  @override
  String get brainSetupDiseasesLabel => 'Affections';

  @override
  String get brainSetupDiseasesHint => 'Ex. : diabète de type 2';

  @override
  String get brainSetupAllergiesLabel => 'Allergies';

  @override
  String get brainSetupAllergiesHint => 'Ex. : arachides, pollen';

  @override
  String get brainSetupMedicationsLabel => 'Médicaments';

  @override
  String get brainSetupMedicationsHint => 'Ex. : metformine';

  @override
  String get brainSetupSupplementsLabel => 'Compléments';

  @override
  String get brainSetupSupplementsHint => 'Ex. : vitamine D, oméga-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 QUI JE SUIS AUJOURD’HUI';

  @override
  String get brainSetupCurrentSelfHint =>
      'Comment vous décririez-vous actuellement ?';

  @override
  String get brainSetupDreamSelfSection => '✨ QUI JE RÊVE DE DEVENIR';

  @override
  String get brainSetupDreamSelfHint => 'Qui souhaitez-vous devenir ?';

  @override
  String get brainSetupGoalsSection => '🎯 OBJECTIFS';

  @override
  String get brainSetupGoalsDesc => 'Ils peuvent être concrets ou abstraits.';

  @override
  String get brainSetupGoalsLabel => 'Vos objectifs';

  @override
  String get brainSetupGoalsHint =>
      'Courir un marathon / Réduire le temps d’écran…';

  @override
  String get brainSetupSeeding => 'Construction du cerveau…';

  @override
  String get brainSetupBuildButton => 'Construire mon cerveau';

  @override
  String get brainSetupSkipButton => 'Passer pour le moment';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Ajoutez au moins une information pour construire votre cerveau : une affection, un objectif ou une description de votre situation actuelle.';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count informations',
      one: '$count information',
    );
    return 'Votre cerveau a été construit avec $_temp0.';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count informations',
      one: '$count information',
    );
    return 'Votre cerveau a été construit avec $_temp0. Il est désormais prêt à lire vos journées à partir de vos seules données.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Aucune information à ajouter au cerveau n’a été trouvée. Remplissez les champs et réessayez si vous le souhaitez.';

  @override
  String get brainSetupResultRoleTag => 'CERVEAU · CONSTRUIT';

  @override
  String get brainSetupDisclaimer =>
      'Les informations fournies restent sur votre appareil. Les suggestions sont uniquement informatives ; elles ne constituent ni un diagnostic ni un conseil en investissement.';

  @override
  String get brainSetupAddButton => 'Ajouter';

  @override
  String get brainZReportMicFailed =>
      'Le microphone n’a pas pu démarrer : aucun enregistrement n’a commencé et rien n’a été capturé. Vérifiez l’autorisation du micro ou décrivez simplement votre journée ci-dessous.';

  @override
  String get brainZReportMicDenied =>
      'L’accès au microphone a été refusé, l’enregistrement n’a donc pas démarré. Pour l’autoriser, ouvrez les Réglages, allez dans les autorisations de cette app et activez le micro — ou écrivez simplement votre journée ci-dessous.';

  @override
  String get brainZReportMicOpenSettings => 'Ouvrir les réglages';

  @override
  String get brainZReportPhotoPrompt =>
      'Décrivez les aliments et boissons visibles sur cette photo, avec des portions approximatives. Répondez en une phrase courte. En cas de doute, dites-le au lieu de deviner.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Certaines photos n’ont pas pu être analysées et ont été exclues. Vérifiez le texte ci-dessus avant le traitement.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Vos photos n’ont pas été analysées : l’analyse des photos n’est pas disponible pour le moment. Elles n’ont pas été ajoutées au compte rendu du jour.';

  @override
  String get brainZReportAbsentValue => 'n\'a pas eu lieu';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => 'Intégrer votre journée au cerveau';

  @override
  String get brainZReportSubtitle =>
      'Le soir, décrivez votre journée en quelques phrases : le cerveau apprend uniquement de VOS données, conservées sur votre appareil. Si vous utilisez l’IA en ligne pour les traiter, seul le texte que vous approuvez est envoyé.';

  @override
  String get brainZReportVoiceSection => '🎙 COMPTE RENDU VOCAL';

  @override
  String get brainZReportVoiceDesc =>
      'Démarrez l’enregistrement, racontez votre journée, puis arrêtez. Après transcription, vous pourrez modifier le texte ci-dessous ou le saisir vous-même.';

  @override
  String get brainZReportFoodSection => '🍽 PHOTO DE REPAS';

  @override
  String get brainZReportFoodDesc =>
      'Photographiez vos repas : une fois prête, l’IA analyse automatiquement chaque photo (type d’aliment et portion).';

  @override
  String get brainZReportTakePhoto => 'Prendre une photo';

  @override
  String get brainZReportPickGallery => 'Choisir dans la galerie';

  @override
  String get brainZReportAutoAnalyzed =>
      'Analysé automatiquement une fois l’IA prête.';

  @override
  String get brainZReportProcessSection => '📝 TRAITER LA JOURNÉE';

  @override
  String get brainZReportProcessing => 'Le cerveau traite les données…';

  @override
  String get brainZReportEmptyNote =>
      'Pour commencer, décrivez votre journée en quelques phrases ou ajoutez une photo de repas.';

  @override
  String get brainZReportNoMetrics =>
      'Aucune mesure n’a encore pu être extraite de ce compte rendu.';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesures ont été intégrées',
      one: '$count mesure a été intégrée',
    );
    return '$_temp0 au cerveau. Votre journée contribue désormais à vos tendances croisées.';
  }

  @override
  String get brainZReportResultRoleTag => 'CERVEAU · TRAITÉ';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Ces mesures attendent confirmation (doublon possible) : $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'Qu’avez-vous fait aujourd’hui ? Ex. : « J’ai bu 2 litres d’eau, fait 8 000 pas et marché 30 minutes le soir… »';

  @override
  String get brainZReportTranscribing => 'Transcription…';

  @override
  String get brainZReportStopRecording => 'Arrêter l’enregistrement';

  @override
  String get brainZReportStartRecording => 'Démarrer l’enregistrement';

  @override
  String get brainZReportRecordingPulse => 'Enregistrement';

  @override
  String get brainZReportDisclaimer =>
      'Les suggestions sont uniquement informatives ; elles ne constituent ni un diagnostic ni un conseil en investissement.';

  @override
  String get brainCycleOptInQuestion =>
      'Souhaitez-vous suivre vos règles / votre cycle ?';

  @override
  String get brainCycleOptInPrivacy =>
      'Ces données restent entièrement sur votre appareil et ne le quittent jamais. Vous pouvez désactiver le suivi et supprimer toutes les données à tout moment.';

  @override
  String get brainCycleOptInYes => 'Oui, configurer';

  @override
  String get brainCycleOptInNo => 'Non';

  @override
  String get brainCycleOptInSkip => 'Passer pour le moment';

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
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value jours',
      one: '$value jour',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleChange => 'modifier';

  @override
  String get brainCycleTodaysPhase => 'PHASE DU JOUR';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'Dernier test · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'valeurs';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'référence $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'Cette valeur';

  @override
  String get saglikDetayStringsConsultTag => 'Parlez à un médecin';

  @override
  String get saglikDetayStringsRecoveryToday => 'Récupération · aujourd’hui';

  @override
  String get saglikDetayStringsFactors => 'Facteurs';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'La récupération apparaît ici dès que des données de sommeil, de VFC ou de fréquence cardiaque sont disponibles.';

  @override
  String get saglikDetayStringsStressDailyEmpty =>
      'Aucune entrée de stress pour l’instant.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'Analyse · dernière';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf performance · $def nutrition et métabolisme';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'analyses';

  @override
  String get saglikDetayStringsSeverityAlert => 'Alerte';

  @override
  String get saglikDetayStringsSeverityWarning => 'Attention';

  @override
  String get saglikDetayStringsSeverityNudge => 'Suggestion';

  @override
  String get saglikDetayStringsSeverityInfo => 'Info';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'Entraînement';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'Nutrition';

  @override
  String get saglikDetayStringsProgramMedsTab => 'Médicaments';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'Routine';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'Cet écran affiche votre programme enregistré. La modification par le chat arrive bientôt.';

  @override
  String get saglikDetayStringsProgramActive => 'Actif';

  @override
  String get saglikDetayStringsProgramPaused => 'En pause';

  @override
  String get brainCycleEdit => 'Modifier';

  @override
  String get brainCycleLengthRow => 'Durée du cycle';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleStatusRow => 'Statut';

  @override
  String get brainCycleRegularityRegular => 'Régulier';

  @override
  String get brainCycleRegularityIrregular => 'Irrégulier';

  @override
  String get brainCycleStatusPregnancy => 'Grossesse';

  @override
  String get brainCycleStatusBreastfeeding => 'Allaitement';

  @override
  String get brainCycleStatusBirthControl => 'Contraception';

  @override
  String get brainCycleStatusPerimenopause => 'Périménopause';

  @override
  String get brainCycleSyncAction => 'Actualiser depuis les données de santé';

  @override
  String get brainCycleSyncDialogTitle => 'Actualiser le début du cycle ?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Vos données de santé indiquent le $date comme début des dernières règles. Utiliser cette date comme début du cycle ?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Actualiser';

  @override
  String get brainCycleSyncDialogCancel => 'Annuler';

  @override
  String get brainCycleSyncNoData =>
      'Aucune donnée de règles trouvée dans vos données de santé.';

  @override
  String get brainCycleSyncDenied =>
      'Autorisation refusée. Activez l’accès dans les réglages Santé pour synchroniser.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Lecture directe depuis Apple Health / Health Connect. Rien ne quitte votre appareil.';

  @override
  String get brainMoodErrorRead =>
      'Lecture impossible pour le moment. Vos données restent en sécurité sur votre appareil.';

  @override
  String get brainMoodRetry => 'Réessayer';

  @override
  String get brainMoodTodayLabel => 'AUJOURD’HUI';

  @override
  String get brainMoodEditLink => 'modifier';

  @override
  String get brainMoodRow => 'Votre humeur';

  @override
  String get brainEnergyRow => 'Énergie';

  @override
  String get brainMoodFormTitle => 'COMMENT VOUS SENTEZ-VOUS AUJOURD’HUI ?';

  @override
  String get brainMoodLabel => 'Humeur';

  @override
  String get brainMoodFactorsLabel => 'Facteurs contributifs';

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
      'Connexion impossible. Vos données restent en sécurité sur votre appareil.';

  @override
  String get brainMoodHistoryEmpty =>
      'Aucune humeur enregistrée pour le moment. Ajoutez votre première entrée.';

  @override
  String get brainMoodHistoryLast30 => '30 derniers jours';

  @override
  String get brainMoodHistorySubtitle =>
      'Votre humeur au fil des jours. Plus la valeur est élevée, mieux c’est.';

  @override
  String get brainMoodHistoryRecentEntries => 'ENTRÉES RÉCENTES';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · énergie $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Série actuelle';

  @override
  String get brainStreakLongest => 'Plus longue série';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Recommencez : votre record était de $_temp0 💪';
  }

  @override
  String get brainStreakOneDay => '1 jour';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get brainStreakFreezeActive =>
      'Protection active — votre série est préservée';

  @override
  String get brainStreakHeatmapEmpty =>
      'Aucune donnée pour le moment. Terminez votre première journée.';

  @override
  String get brainStreakLegendCompleted => 'terminé';

  @override
  String get brainStreakLegendSkipped => 'passé';

  @override
  String get brainStreakLegendMissed => 'manqué';

  @override
  String get brainStreakBadgeDay => 'jours';

  @override
  String get brainDomainAddAction => '+ Ajouter';

  @override
  String get brainDomainTodayLabel => 'AUJOURD’HUI';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Pas encore de résumé aujourd’hui. Il se remplit au fil de la journée.';

  @override
  String get educationAreaTitle => 'Domaines · Études';

  @override
  String get educationPillToday => 'Aujourd’hui';

  @override
  String get educationPillCourses => 'Cours';

  @override
  String get educationPillBooks => 'Livres';

  @override
  String get educationCoursesEmpty => 'Vous n’avez pas encore ajouté de cours.';

  @override
  String get educationBooksEmpty => 'Vous n’avez pas encore ajouté de livre.';

  @override
  String get lifeDailySummaryTitle => 'Résumé quotidien';

  @override
  String get domainContentEmptyDefault =>
      'Aucune donnée pour le moment. Ajoutez votre première entrée.';

  @override
  String get healthRoleCoach => 'COACH';

  @override
  String get brainMetricWater => 'Eau';

  @override
  String get brainMetricSleep => 'Sommeil';

  @override
  String get brainMetricSteps => 'Pas';

  @override
  String get brainMetricMood => 'Humeur';

  @override
  String get brainMetricWorkout => 'Entraînement';

  @override
  String get brainMetricWeight => 'Poids';

  @override
  String get brainMetricCaffeine => 'Caféine';

  @override
  String get brainMetricScreenTime => 'Temps d’écran';

  @override
  String get brainMetricMeditation => 'Méditation';

  @override
  String get brainMetricReading => 'Lecture';

  @override
  String get brainMetricGratitude => 'Gratitude';

  @override
  String get brainMetricEnergy => 'Énergie';

  @override
  String get brainMetricCyclePhase => 'Phase du cycle';

  @override
  String get brainMetricCalories => 'Calories';

  @override
  String get brainMetricAnxiety => 'Anxiété';

  @override
  String get brainMetricHeight => 'Taille';

  @override
  String get brainMetricSpending => 'Dépenses';

  @override
  String get mcpApproveUnnamed =>
      'Certaines données ne sont pas partagées : il n’est pas certain que vous les ayez saisies vous-même, ou l’app n’a pas de nom pour elles dans votre langue.';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Bilan';

  @override
  String get educationAddTaskTemplateChip => 'Ajouter une tâche / un modèle';

  @override
  String get educationHubSheetTitle => 'Études · Ajouter une tâche / un modèle';

  @override
  String get educationHubSheetSubtitle =>
      'Tâche rapide, modèle prêt à l’emploi ou outils avancés.';

  @override
  String get educationSectionQuickAdd => 'AJOUT RAPIDE';

  @override
  String get educationHubNewTaskTitle => 'Nouvelle tâche';

  @override
  String get educationHubNewTaskSub =>
      'Ajouter un cours, un livre ou un devoir';

  @override
  String get educationHubNewBookTitle => 'Nouveau livre';

  @override
  String get educationHubNewBookSub => 'Ajouter à la liste de lecture';

  @override
  String get educationSectionStudyTemplates => 'MODÈLES D’ÉTUDE';

  @override
  String get educationHubPomodoroVariantsTitle => 'Variantes Pomodoro';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Classique 25/5, 52/17, 90 min · 5 variantes';

  @override
  String get educationHubStudyTechniquesTitle => 'Techniques d’étude';

  @override
  String get educationHubStudyTechniquesSub =>
      'Répétition espacée, rappel actif, Feynman';

  @override
  String get educationSectionAdvancedTools => 'OUTILS AVANCÉS';

  @override
  String get educationHubWeeklyPlanningTitle => 'Planification hebdomadaire';

  @override
  String get educationHubWeeklyPlanningSub =>
      'Objectifs d’étude hebdomadaires par cours';

  @override
  String get educationHubWeeklyReviewTitle => 'Bilan hebdomadaire';

  @override
  String get educationHubWeeklyReviewSub =>
      'Comparez le temps d’étude enregistré à votre plan hebdomadaire';

  @override
  String get educationHubRoutineTemplatesTitle => 'Modèles de routines';

  @override
  String get educationHubRoutineTemplatesSub => 'Créneaux d’étude matinaux';

  @override
  String get educationHubHistoryTitle => 'Historique';

  @override
  String get educationHubHistorySub => 'Historique d’étude enregistré';

  @override
  String get educationHeroThisWeek => 'CETTE SEMAINE';

  @override
  String get educationHeroStudyLabel => 'étudié';

  @override
  String get educationPomodoroAppBar => 'Études · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes restantes',
      one: '$minutes minute restante',
    );
    return 'Session $session · $_temp0.';
  }

  @override
  String get educationPomodoroFocusMode => 'mode concentration';

  @override
  String get educationPomodoroShortBreak => 'pause courte';

  @override
  String get educationPomodoroLongBreak => 'pause longue';

  @override
  String get educationPomodoroPause => 'Suspendre';

  @override
  String get educationPomodoroResume => 'Reprendre';

  @override
  String get educationPomodoroBreak => 'Pause';

  @override
  String get educationPomodoroReset => 'Réinitialiser';

  @override
  String get educationPomodoroTodaySessions =>
      'Études enregistrées aujourd’hui';

  @override
  String get educationPomodoroTodayTotalFocus => 'Temps d’étude aujourd’hui';

  @override
  String get educationHistoryAppBar => 'Études · Historique';

  @override
  String get educationHistoryStudyHistory => 'HISTORIQUE D’ÉTUDE';

  @override
  String get educationHistorySubtitle => 'Régularité et semaines récentes.';

  @override
  String get educationHistoryEmpty =>
      'Aucun temps d’étude enregistré. Les sessions Pomodoro terminées et vos saisies d’étude constitueront ici votre historique.';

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
  String get educationHistoryConsistencyHeatmap => 'Carte de régularité';

  @override
  String get educationHistoryLast90Days => '90 derniers jours';

  @override
  String get educationRoutineEditorAppBar =>
      'Études · Modifier l’emploi du temps';

  @override
  String get educationRoutineEditorNoBlocks => 'Aucun créneau pour ce jour';

  @override
  String get educationRoutineEditorAddBlock => 'Ajouter un créneau';

  @override
  String get educationRoutineEditorNewBlock => 'NOUVEAU CRÉNEAU';

  @override
  String get educationRoutineEditorAddStudyBlock =>
      'Ajouter un créneau d’étude';

  @override
  String get educationRoutineEditorTitleHint => 'Titre (ex. : Étude du matin)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Début : $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Fin : $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Matière (facultatif)';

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
    return '$minutes min travaillées aujourd’hui';
  }

  @override
  String get educationTaskDetailProgress => 'PROGRESSION';

  @override
  String get educationTaskDetailAddSession => 'AJOUTER UNE SESSION D’ÉTUDE';

  @override
  String get educationTaskDetailMinutesHint => 'Minutes';

  @override
  String get educationTaskDetailAddSessionButton => 'Ajouter une session';

  @override
  String get educationTaskDetailMarkCompleted => 'Marquer comme terminé';

  @override
  String get educationTaskDetailTaskCompleted => 'Tâche terminée';

  @override
  String get educationTaskDetailTodayActivity => 'ACTIVITÉ DU JOUR';

  @override
  String get saglikStringsSleepDetail => 'Détails du sommeil';

  @override
  String get saglikStringsWeek => 'Semaine';

  @override
  String get saglikStringsMonth => 'Mois';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dernières nuits',
      one: '$days dernière nuit',
    );
    return '$_temp0 · moyenne';
  }

  @override
  String get saglikStringsSleepBest => 'Meilleure';

  @override
  String get saglikStringsSleepShortest => 'Plus courte';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dernières nuits',
      one: '$days dernière nuit',
    );
    return '$_temp0';
  }

  @override
  String get saglikStringsSleepTarget7 => 'objectif 7 h';

  @override
  String get saglikStringsLastNight => 'Cette nuit';

  @override
  String get saglikStringsSleepTotal => 'Temps de sommeil';

  @override
  String get saglikStringsSleepInBed => 'Au lit';

  @override
  String get saglikStringsSleepScore => 'Score de sommeil';

  @override
  String get saglikStringsSleepScoreHow =>
      'La durée de votre sommeil et, si elle est connue, la part du temps passé au lit où vous dormiez. Chaque nuit compte à elle seule.';

  @override
  String get saglikStringsSleepAwake => 'Éveillé';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'Dernier enregistrement · $day/$month';
  }

  @override
  String get saglikStringsSleepEfficiency => 'Efficacité';

  @override
  String get saglikStringsSleepEmpty =>
      'Aucun enregistrement de sommeil pour l’instant. Vous pouvez le dire au chat.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'Votre sommeil moyen sur cette période est inférieur de $pct % à votre objectif.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'La moyenne des $nights nuits enregistrées',
      one: 'La moyenne de $nights nuit enregistrée',
    );
    return '$_temp0 atteint ou dépasse votre objectif.';
  }

  @override
  String get saglikStringsHourUnit => 'h';

  @override
  String get saglikStringsMinUnit => 'min';

  @override
  String get saglikStringsNoData => 'Aucune donnée pour l’instant.';

  @override
  String get saglikStringsStressFactors => 'Facteurs';

  @override
  String get saglikStringsStressNoInputsNote =>
      'Le score utilise uniquement les données de votre appareil et vos enregistrements ; les facteurs manquants sont comptés avec une valeur par défaut.';

  @override
  String get saglikStringsMedsTaken => 'Pris';

  @override
  String get saglikStringsMedsPending => 'En attente';

  @override
  String get saglikStringsMedsEmpty =>
      'Aucun plan de médicaments ou de compléments pour aujourd’hui.';

  @override
  String get saglikStringsMealsEmpty => 'Aucun plan de repas pour aujourd’hui.';

  @override
  String get saglikStringsWaterToday => 'Eau · aujourd’hui';

  @override
  String get saglikStringsWaterEmpty =>
      'Aucun enregistrement d’eau pour aujourd’hui.';

  @override
  String get saglikStringsWaterLogs => 'Enregistrements du jour';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'Objectif $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => 'Aujourd’hui est un jour de repos.';

  @override
  String get saglikStringsProgramToday => 'Programme du jour';

  @override
  String get saglikStringsCardioEmpty =>
      'Aucun plan de cardio pour aujourd’hui.';

  @override
  String get saglikStringsStretchEmpty =>
      'Aucun plan d’étirements pour aujourd’hui.';

  @override
  String get saglikStringsDone => 'Terminé';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent % · $minutes min travaillées';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent % enregistré';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Études · Mesure';

  @override
  String get educationTrackerDetailNotFound => 'Mesure introuvable.';

  @override
  String get educationTrackerDetailCurrentProgress => 'PROGRESSION ACTUELLE';

  @override
  String get educationTrackerDetailThisWeek => 'Cette semaine';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '$minutes minute',
    );
    return '$_temp0 de retard sur l’objectif';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Conforme au plan';

  @override
  String get educationTrackerDetailGoals => 'OBJECTIFS';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Objectif hebdomadaire';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Objectif mensuel';

  @override
  String get educationTrackerDetailDeadline => 'Échéance';

  @override
  String get educationTrackerDetailHealthScore => 'SCORE DE SANTÉ DE LA MESURE';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Score : $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat =>
      '• Tout semble très bien !';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Score : 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Saisies régulières…';

  @override
  String get educationTrackerDetailForecast => 'PRÉVISION À LONG TERME';

  @override
  String get educationTrackerDetailForecastLocked =>
      'À votre rythme actuel (140 min/semaine en moyenne), vous atteindrez environ 78 % de votre objectif annuel.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Suggestion d’objectif adaptatif';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Vous dépassez largement votre objectif hebdomadaire ($percent %) ! L’augmenter de 10 % ?';
  }

  @override
  String get educationTrackerDetailApply => 'Appliquer';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Ajouter au plan de demain (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Ajouter au programme hebdomadaire';

  @override
  String get educationWeeklyReviewAppBar => 'Études · Bilan hebdomadaire';

  @override
  String get educationWeeklyReviewExporting => 'Exportation du rapport…';

  @override
  String get educationWeeklyReviewThisWeek => 'CETTE SEMAINE';

  @override
  String get educationWeeklyReviewSubtitle => 'Votre performance hebdomadaire.';

  @override
  String get educationWeeklyReviewWeeklyPerformance =>
      'PERFORMANCE HEBDOMADAIRE';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours d’étude';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Vous avez atteint $score % de vos objectifs cette semaine.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'PAR MATIÈRE';

  @override
  String get educationWeeklyReviewAiCoachTag => 'COACH IA · SEMAINE PROCHAINE';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ajuster automatiquement les objectifs';

  @override
  String get educationAnalyticsAppBar => 'Études · Analyses';

  @override
  String get educationAnalyticsSubtitle => 'Une vue de vos 30 derniers jours.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Heures totales';

  @override
  String get educationAnalyticsKpiActiveDays => 'Jours actifs';

  @override
  String get educationAnalyticsKpiStreak => 'Série';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Concentration %';

  @override
  String get educationAnalyticsDailyHours =>
      '30 DERNIERS JOURS · HEURES PAR JOUR';

  @override
  String get educationAnalyticsLegendLow => 'faible';

  @override
  String get educationAnalyticsLegendHigh => 'élevé';

  @override
  String get educationAnalyticsLegendToday => 'aujourd’hui';

  @override
  String get educationAnalyticsFocusByHour =>
      'INTENSITÉ DE CONCENTRATION PAR HEURE';

  @override
  String get educationAnalyticsSubjectDistribution => 'RÉPARTITION PAR MATIÈRE';

  @override
  String get educationAnalyticsFootnote =>
      'Le pourcentage de concentration prend en compte les interruptions pendant les Pomodoro et l’utilisation du téléphone. L’intensité horaire porte sur les 90 derniers jours.';

  @override
  String get educationWeeklyPlanAppBar => 'Études · Plan hebdomadaire';

  @override
  String get educationWeeklyPlanGoalLabel => 'OBJECTIF HEBDOMADAIRE';

  @override
  String get educationWeeklyPlanSetGoal => 'Définissez votre objectif.';

  @override
  String get educationWeeklyPlanTotalHours => 'Heures hebdomadaires totales';

  @override
  String get educationWeeklyPlanAllocate => 'RÉPARTIR LE TEMPS';

  @override
  String get educationWeeklyPlanDistribute =>
      'Répartissez vos heures cibles entre les cours actifs.';

  @override
  String get educationWeeklyPlanNoCourses => 'Aucun cours à planifier.';

  @override
  String get educationWeeklyPlanSave => 'Enregistrer le plan hebdomadaire';

  @override
  String get educationWeeklyPlanSaved => 'Plan enregistré !';

  @override
  String get financePillToday => 'Aujourd’hui';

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
      'Ajouter une transaction / un modèle';

  @override
  String get financeHubSheetTitle =>
      'Finances · Ajouter une transaction / un modèle';

  @override
  String get financeHubSheetSubtitle =>
      'Transaction rapide, modèle financier prêt à l’emploi ou gestion.';

  @override
  String get financeSectionQuickTransaction => 'TRANSACTION RAPIDE';

  @override
  String get financeHubQuickEntryTitle => 'Saisie rapide de transaction';

  @override
  String get financeHubQuickEntrySub =>
      'Revenu, dépense, virement · dans un seul formulaire';

  @override
  String get financeSectionFinanceTemplates => 'MODÈLES FINANCIERS';

  @override
  String get financeHubBudgetSystemsTitle => 'Méthodes budgétaires';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, base zéro, enveloppes · 4 méthodes';

  @override
  String get financeHubInvestmentStrategiesTitle =>
      'Stratégies d’investissement';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3 fonds, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Plans de remboursement des dettes';

  @override
  String get financeHubDebtPlansSub =>
      'Boule de neige, avalanche, regroupement';

  @override
  String get financeSectionManagement => 'GESTION';

  @override
  String get financeHubPortfolioMgmtTitle => 'Gestion du portefeuille';

  @override
  String get financeHubPortfolioMgmtSub => 'Répartition des actifs';

  @override
  String get financeHubBudgetSub => 'Plafonds par catégorie';

  @override
  String get financeHubGoalsSub => 'Fonds d’urgence, logement, vacances';

  @override
  String get financeHubSubscriptionsSub => 'Voir les actifs et les inutilisés';

  @override
  String get financeHubNewsSub => 'Marché et portefeuille';

  @override
  String get financeHubRulesTitle => 'Règles de catégorisation automatique';

  @override
  String get financeHubRulesSub => 'Commerçant → catégorie';

  @override
  String get financeHeroNetWorthLabel => 'PATRIMOINE NET';

  @override
  String get financeEntryAddIncomeTitle => 'Ajouter un revenu';

  @override
  String get financeEntryAddExpenseTitle => 'Ajouter une dépense';

  @override
  String get financeEntryAddSavingsTitle => 'Ajouter de l’épargne';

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
    return 'Enregistrer : $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'ENREGISTREMENTS DU JOUR · $noun';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Saisissez un montant valide';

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
  String get financeCategoryFood => 'Alimentation';

  @override
  String get financeCategoryTransport => 'Transport';

  @override
  String get financeCategoryBills => 'Factures';

  @override
  String get financeCategoryHealth => 'Santé';

  @override
  String get financeCategoryEntertainment => 'Loisirs';

  @override
  String get financeCategoryEducation => 'Études';

  @override
  String get financeCategoryOther => 'Autre';

  @override
  String get financeQuickAiCategorized =>
      'J’ai choisi la catégorie « Courses ».';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Lieu + montant + heure → correspond au profil de courses Migros. Si c’est incorrect, modifiez la catégorie ci-dessous.';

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
  String get financeRulesHeroTitle => 'Règles de catégorisation\nautomatique.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'RÈGLES DE CATÉGORISATION · $count ACTIVES';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '« Lorsqu’une transaction arrive, ces règles sont vérifiées dans l’ordre ; la première catégorie correspondante lui est attribuée. »';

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
      'Les règles s’appliquent dans l’ordre : la première correspondance l’emporte. Les nouvelles transactions sont catégorisées automatiquement ; vous pouvez toujours modifier la catégorie manuellement.';

  @override
  String get financeRulesDismissDelete => 'Supprimer';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'priorité $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '« Aucune règle pour le moment. Ajoutez-en une pour catégoriser automatiquement les prochaines transactions. »';

  @override
  String get financeRulesCreateFirstButton => '+ Créer la première règle';

  @override
  String get financeRulesEditorTitle => 'Nouvelle règle.';

  @override
  String get financeRulesEditorSubtitle =>
      '« Définissez une condition, puis choisissez la catégorie cible. Je la testerai sur la première transaction. »';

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
  String get financeRulesAssignCategoryLabel => 'ATTRIBUER LA CATÉGORIE';

  @override
  String get financeRulesCategoryHint => 'cafés';

  @override
  String get financeRulesApplyNote =>
      '« Désormais, les transactions correspondant à cette règle seront catégorisées automatiquement lors de leur ajout. Les transactions existantes conserveront leur catégorie. »';

  @override
  String get financeRulesCancelButton => 'Annuler';

  @override
  String get financeRulesSaveButton => 'Enregistrer la règle';

  @override
  String get financeGoalsSectionActive => 'OBJECTIFS ACTIFS';

  @override
  String get financeGoalsSectionCompleted => 'TERMINÉS';

  @override
  String get financeGoalsHeaderLabel => 'PROGRESSION GLOBALE DES OBJECTIFS';

  @override
  String get financeNewsSectionMarketSummary => 'RÉSUMÉ DU MARCHÉ';

  @override
  String get financeNewsHeroTitle => 'Les titres du jour.';

  @override
  String get financeNewsEmptyState => 'Aucune actualité.';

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
  String get financePortfolioNetWorthLabel => 'PATRIMOINE NET';

  @override
  String get financePortfolioLast30Days => '30 derniers jours';

  @override
  String get financeSubsBackLabel => 'Finances';

  @override
  String get financeSubsAddButton => '+ Ajouter un abonnement';

  @override
  String get financeSubsCancelBothLink => 'Résilier les deux →';

  @override
  String get financeSubsFooterNote =>
      'Les données d’utilisation sont calculées à partir de vos relevés bancaires enregistrés et de la fréquence d’ouverture de l’application.';

  @override
  String get financeSubsUnusedBadge => 'Inutilisé';

  @override
  String get healthTopBarLabel => 'Domaines · Santé';

  @override
  String get healthPillToday => 'Aujourd’hui';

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
  String get healthPillBloodwork => 'Bilan sanguin';

  @override
  String get healthAddRoutineLog => 'Ajouter une routine / une entrée';

  @override
  String get healthStressNowLevel => 'NIVEAU DE STRESS ACTUEL';

  @override
  String get healthStressCalm => 'Calme';

  @override
  String get healthStressVeryHigh => 'Très élevé';

  @override
  String get healthStressSaveNow => 'Enregistrer maintenant';

  @override
  String get healthLast24Hours => '24 DERNIÈRES HEURES';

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
  String get healthMeasureHip => 'Tour de hanches (cm)';

  @override
  String get healthMeasureChest => 'Tour de poitrine (cm)';

  @override
  String get healthMeasureArm => 'Tour de bras (cm)';

  @override
  String get healthValueLabel => 'Valeur';

  @override
  String get healthValueHintExample => 'Ex. : 75,5';

  @override
  String get healthSaveButton => 'Enregistrer';

  @override
  String get healthRecentMeasurements => 'MESURES RÉCENTES';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type : $value enregistré';
  }

  @override
  String get healthHubSheetTitle => 'Santé · Ajouter une routine / une entrée';

  @override
  String get healthHubSheetSubtitle =>
      'Choisissez une saisie rapide, un modèle prêt à l’emploi ou le centre de gestion.';

  @override
  String get healthQuickLog => 'SAISIE RAPIDE';

  @override
  String get healthAddActivity => 'Ajouter une activité';

  @override
  String get healthAddActivitySub =>
      'Entraînement, repas, mesure — dans un seul formulaire';

  @override
  String get healthReadyTemplates => 'MODÈLES PRÊTS À L’EMPLOI';

  @override
  String get healthWorkoutPrograms => 'Programmes d’entraînement';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programmes';

  @override
  String get healthNutritionPlans => 'Plans nutritionnels';

  @override
  String get healthNutritionPlansSub =>
      'Méditerranéen, cétogène, jeûne intermittent, sèche/prise de masse · 9 plans';

  @override
  String get healthHubMedsTitle => 'Médicaments';

  @override
  String get healthHubMedsSub => 'Suivez vos prises et leurs horaires';

  @override
  String get healthHubStretchTitle => 'Programme d’étirements';

  @override
  String get healthHubStretchSub => 'Routine de mobilité, étape par étape';

  @override
  String get healthSupplementStacks => 'Combinaisons de compléments';

  @override
  String get healthSupplementStacksSub =>
      'Matin, soir, avant l’entraînement · 8 combinaisons';

  @override
  String get healthManagement => 'GESTION';

  @override
  String get healthTrainingManagementMenu => 'Gestion des entraînements';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, série, progression';

  @override
  String get healthNutritionManagementMenu => 'Gestion de la nutrition';

  @override
  String get healthNutritionManagementMenuSub =>
      'Objectif de macronutriments, modèle de repas';

  @override
  String get healthMedsSupplementMenu => 'Médicaments et compléments';

  @override
  String get healthMedsSupplementMenuSub => 'Programme de prise actif';

  @override
  String get healthRoutinesMenu => 'Routines';

  @override
  String get healthRoutinesMenuSub => 'Protocole du matin/du soir';

  @override
  String get healthTimelineMenu => 'Chronologie de santé';

  @override
  String get healthTimelineMenuSub => 'Événements, étapes importantes';

  @override
  String get healthRecoveryMenu => 'Analyse de la récupération';

  @override
  String get healthRecoveryMenuSub => 'VFC, sommeil, charge de stress';

  @override
  String get healthStressAnalyticsMenu => 'Analyse du stress';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, fréquence';

  @override
  String get healthIntegrationsMenu => 'Intégrations de santé';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Corrélations, performance et observations sur les carences';

  @override
  String get healthBiologyMenu => 'Biologie et constantes';

  @override
  String get healthBiologyMenuSub =>
      'Évolution des constantes, bilans sanguins et nutritionnels';

  @override
  String get healthBodyMenu => 'Mensurations';

  @override
  String get healthBodyMenuSub => 'Taille, hanches, poitrine et bras';

  @override
  String get healthBloodworkMenu => 'Bilan sanguin';

  @override
  String get healthBloodworkMenuSub =>
      'Marqueurs, intervalles de référence et tendances';

  @override
  String get healthWellnessScoreMenu => 'Score de bien-être';

  @override
  String get healthWellnessScoreMenuSub =>
      'État de forme du jour et détail par domaine';

  @override
  String get healthReadinessLabel => 'ÉTAT DE FORME';

  @override
  String get healthStringsHealthTitle => 'Santé';

  @override
  String get healthStringsHealthReadiness => 'État de forme · aujourd’hui';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'Confiance $pct %';
  }

  @override
  String get healthStringsHealthNoScore =>
      'Pas encore de score. Il est calculé au fur et à mesure que les données s’accumulent.';

  @override
  String get healthStringsAreaTraining => 'Entraînement';

  @override
  String get healthStringsAreaTrainingSub =>
      'Séances et composition corporelle';

  @override
  String get healthStringsAreaNutrition => 'Nutrition';

  @override
  String get healthStringsAreaNutritionSub => 'Repas et macros';

  @override
  String get healthStringsAreaHydration => 'Hydratation';

  @override
  String get healthStringsAreaHydrationSub => 'Eau du jour et objectif';

  @override
  String get healthStringsAreaSleep => 'Sommeil';

  @override
  String get healthStringsAreaSleepSub => 'Durée et régularité';

  @override
  String get healthStringsAreaMeds => 'Médicaments';

  @override
  String get healthStringsAreaMedsSub => 'Programme du jour';

  @override
  String get healthStringsAreaBiology => 'Biologie et constantes';

  @override
  String get healthStringsAreaBiologySub =>
      'Fréquence cardiaque, tension, oxygène';

  @override
  String get healthStringsAreaBloodwork => 'Analyses de sang';

  @override
  String get healthStringsAreaBloodworkSub => 'Marqueurs et bilans';

  @override
  String get healthStringsAreaBody => 'Mesures corporelles';

  @override
  String get healthStringsAreaBodySub => 'Poids, masse grasse, tours';

  @override
  String get healthStringsAreaStress => 'Stress et esprit';

  @override
  String get healthStringsAreaStressSub => 'Niveau de stress et respiration';

  @override
  String get healthStringsAreaChronic => 'Suivi chronique';

  @override
  String get healthStringsAreaChronicSub =>
      'Médicaments, mesures et analyses au même endroit';

  @override
  String get healthStringsAreaTimeline => 'Chronologie';

  @override
  String get healthStringsAreaTimelineSub => 'Déroulé des événements de santé';

  @override
  String get healthStringsAreaHealthAnalytics => 'Analyses de santé';

  @override
  String get healthStringsAreaHealthAnalyticsSub =>
      'Tendances et analyse détaillée';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n séances',
      one: '$n séance',
    );
    return '$_temp0';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n actifs';
  }

  @override
  String get healthStringsLoading => 'Chargement';

  @override
  String get healthStringsLoadError => 'Impossible de charger les données.';

  @override
  String get healthStringsSeeAll => 'Toutes les mesures';

  @override
  String get healthStringsBloodworkLink => 'Analyses de sang';

  @override
  String get healthMetricMovement => 'Mouvement';

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGIE ET CONSTANTES';

  @override
  String get healthVitalTrendsTitle => 'Évolution des constantes et bilan.';

  @override
  String get healthVitalTrendsHeader => 'ÉVOLUTION DES CONSTANTES';

  @override
  String get healthBloodPanelHeader => 'BILAN SANGUIN';

  @override
  String get healthLastBloodPanel => 'Dernier bilan sanguin';

  @override
  String get healthNutrientPanelHeader => 'BILAN NUTRITIONNEL';

  @override
  String get healthRecordsHeader => 'DONNÉES DE SANTÉ';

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
  String get healthWeightTrend90d => 'ÉVOLUTION DU POIDS · 90 JOURS';

  @override
  String get healthLast5Measurements => '5 DERNIÈRES MESURES';

  @override
  String get healthNewMeasurementButton => '+ Nouvelle mesure';

  @override
  String get healthFromSmartScale => 'Récupérer depuis une balance connectée';

  @override
  String get healthNutritionTopBarLabel => 'Santé · Nutrition';

  @override
  String get healthDailyNutritionHeader => 'NUTRITION QUOTIDIENNE';

  @override
  String get healthTodaysBalanceTitle => 'L’équilibre du jour.';

  @override
  String get healthMealTimelineHeader => 'CHRONOLOGIE DES REPAS';

  @override
  String get healthLowProteinWarning =>
      'Apport faible en protéines : vous pourriez envisager une boisson protéinée.';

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
  String get healthFitnessBodyHeader => 'FORME ET CORPS';

  @override
  String get healthTrainingFormTitle => 'Entraînement et condition physique.';

  @override
  String get healthWeeklyProgressHeader => 'PROGRESSION HEBDOMADAIRE';

  @override
  String get healthSparklineSoon => 'Mini-courbe (bientôt)';

  @override
  String get healthTrainingProgramHeader => 'PROGRAMME D’ENTRAÎNEMENT';

  @override
  String get healthNoPlan => 'Aucun plan';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes actives',
      one: '$minutes minute active',
    );
    return '$_temp0';
  }

  @override
  String get healthBodyCompositionHeader => 'COMPOSITION CORPORELLE';

  @override
  String get healthNoDataYet => 'Aucune donnée pour le moment.';

  @override
  String get healthStatWeight => 'Poids';

  @override
  String get healthStatFat => 'Masse grasse';

  @override
  String get healthStatMuscle => 'Muscle';

  @override
  String get healthWellnessTopBarLabel => 'Santé · Score de bien-être';

  @override
  String get healthWellnessScoreTitle => 'Score de bien-être';

  @override
  String get healthDailyReadinessSubtitle => 'État de forme du jour';

  @override
  String get healthTotalWellness => 'Bien-être global';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Confiance faible ($percent %). Certaines données sont absentes : sommeil, VFC ou activité.';
  }

  @override
  String get healthDomainDistribution => 'DÉTAIL PAR DOMAINE';

  @override
  String healthScoreWindow(Object start, Object end) {
    return '7 derniers jours · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'CONFIANCE $percent %';
  }

  @override
  String get healthScoreLoadError =>
      'Le score ne peut pas être calculé actuellement.';

  @override
  String get healthDimFitness => 'Condition physique';

  @override
  String get healthDimStrength => 'Force';

  @override
  String get healthDimSleep => 'Sommeil';

  @override
  String get healthDimNutrition => 'Nutrition';

  @override
  String get healthDimStress => 'Stress';

  @override
  String get healthDimCardio => 'Cardiométabolique';

  @override
  String get healthHowTitle => 'COMMENT CE SCORE EST CALCULÉ';

  @override
  String get healthHowShrinkage =>
      'Chaque domaine reçoit un niveau de confiance selon la quantité de données saisies. Les domaines peu documentés sont rapprochés de la valeur neutre de 70 et pèsent moins : des données rares ne peuvent pas créer artificiellement un score élevé.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Poids $weight % · confiance $confidence %';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim : non inclus — données encore insuffisantes';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Ajustement lié à la charge physiologique : $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Ajustement de l’équilibre de récupération : $delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active domaines sur $total',
      one: '$active domaine sur $total',
    );
    return '$_temp0 disposent de données suffisantes · confiance moyenne $percent %';
  }

  @override
  String get healthFactors => 'Facteurs';

  @override
  String get healthSuggestion => 'Suggestion';

  @override
  String get healthMedicalDisclaimer =>
      'À titre informatif ; ne constitue pas un conseil médical.';

  @override
  String get healthMedTopBarLabel => 'Santé · Médicaments';

  @override
  String get healthMedSupplementHeader => 'MÉDICAMENTS ET COMPLÉMENTS';

  @override
  String get healthTodaysScheduleTitle => 'Le programme du jour.';

  @override
  String get healthTodaysScheduleHeader => 'PROGRAMME DU JOUR';

  @override
  String get healthNoMedsToday => 'Aucun médicament prévu aujourd’hui.';

  @override
  String get healthInteractionWarning => 'Avertissement d’interaction';

  @override
  String get healthInteractionWarningBody =>
      'Le magnésium et les antibiotiques peuvent interagir s’ils sont pris à moins de 2 heures d’intervalle.';

  @override
  String get healthSupplementStackHeader => 'COMBINAISON DE COMPLÉMENTS';

  @override
  String get healthVitalsTopBarLabel => 'Santé · Constantes';

  @override
  String get healthVitalSignalsTitle => 'Signaux vitaux.';

  @override
  String get healthBloodworkTopBarLabel => 'Santé · Biologie · Bilan sanguin';

  @override
  String get healthAllMarkersTitle => 'Tous les marqueurs.';

  @override
  String get healthAddPanelButton => '+ Ajouter un bilan';

  @override
  String get healthDownloadPdf => 'Télécharger en PDF';

  @override
  String get healthShareWithDoctor => 'Partager avec le médecin';

  @override
  String get healthBloodworkFooterHelp =>
      'Déposez vos bilans PDF ou prenez une photo : l’IA extrait automatiquement les marqueurs. Les intervalles de référence sont normalisés par laboratoire.';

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
  String get healthMarkerNotFound => 'Marqueur introuvable';

  @override
  String get healthEnterNewValue => 'Saisir une nouvelle valeur';

  @override
  String get healthReferenceRange => 'Intervalle de référence';

  @override
  String get bloodTrendTitle => 'Tendance';

  @override
  String get bloodTrendSingle =>
      'Il faut au moins deux analyses pour afficher une tendance : votre courbe apparaîtra ici après la prochaine analyse.';

  @override
  String get bloodTrendLatest => 'Dernier';

  @override
  String get bloodTrendPrevious => 'Précédent';

  @override
  String get bloodTrendRising => 'En hausse';

  @override
  String get bloodTrendFalling => 'En baisse';

  @override
  String get bloodTrendStable => 'Stable';

  @override
  String get bloodConsultPersistent =>
      'Cette valeur se situe hors de l’intervalle de référence lors de vos deux dernières analyses. Vous pourriez en parler à un professionnel de santé.';

  @override
  String get bloodConsultSevere =>
      'Cette valeur se situe nettement hors de l’intervalle de référence. Vous pourriez en parler à un professionnel de santé.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS ne pose pas de diagnostic ; il s’agit seulement d’un résumé de vos données. Parlez à votre médecin avant toute décision.';

  @override
  String get healthTrainingManagementTitle => 'Gestion des entraînements';

  @override
  String get healthAddProgram => 'Ajouter un programme';

  @override
  String get healthMedsManagementTitle => 'Médicaments et compléments';

  @override
  String get healthNutritionLabTitle => 'Laboratoire nutritionnel';

  @override
  String get healthRoutinesManagementTitle =>
      'Routines quotidiennes et hebdomadaires';

  @override
  String get healthPss10ScreenTitle => 'Questionnaire PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Chronologie de santé';

  @override
  String get healthConnectScreenTitle => 'Intégrations de santé';

  @override
  String get healthAnalyticsScreenTitle => 'Analyses de santé';

  @override
  String homeTopBarAreas(Object date) {
    return '5 domaines · $date';
  }

  @override
  String get homeDomainHealth => 'Santé';

  @override
  String get homeDomainFinance => 'Finances';

  @override
  String get homeDomainEducation => 'Études';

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
    return 'entretien le $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '${hours}h de sommeil';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Série de $_temp0';
  }

  @override
  String get healthStringsTrainingSessions => 'Séances récentes';

  @override
  String get healthStringsTrainingEmpty => 'Aucun entraînement pour l’instant.';

  @override
  String get healthStringsBodyComposition => 'Composition corporelle';

  @override
  String get healthStringsBodyEmpty =>
      'Aucune donnée corporelle pour l’instant.';

  @override
  String get healthStringsNutritionToday => 'Bilan du jour';

  @override
  String get healthStringsNutritionEmpty => 'Aucun repas aujourd’hui.';

  @override
  String get healthStringsMeals => 'Repas';

  @override
  String get healthStringsCalories => 'Calories';

  @override
  String get healthStringsProtein => 'Protéines';

  @override
  String get healthStringsCarbs => 'Glucides';

  @override
  String get healthStringsFat => 'Lipides';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'Objectif $target kcal';
  }

  @override
  String get healthStringsVitals => 'Constantes';

  @override
  String get healthStringsVitalsEmpty => 'Aucune constante pour l’instant.';

  @override
  String get healthStringsMedsToday => 'Programme du jour';

  @override
  String get healthStringsMedsEmpty => 'Aucun médicament aujourd’hui.';

  @override
  String get healthStringsTaken => 'Pris';

  @override
  String get healthStringsPending => 'En attente';

  @override
  String get healthStringsSupplementStack => 'Compléments alimentaires';

  @override
  String get healthStringsChronicTitle => 'Suivi chronique';

  @override
  String get healthStringsChronicIntro =>
      'Le suivi de vos médicaments, mesures et analyses réguliers sur un seul écran.';

  @override
  String get healthStringsBodyTitle => 'Mesures corporelles';

  @override
  String get healthStringsBodyRecords => 'Enregistrements';

  @override
  String get healthStringsBodyNone => 'Aucune mesure pour l’instant.';

  @override
  String get healthStringsScoreTitle => 'Score de santé';

  @override
  String get healthStringsComponents => 'Composantes';

  @override
  String get healthStringsHowTitle => 'Comment le score est calculé';

  @override
  String get healthStringsLowConfidence =>
      'La confiance est faible ; le score repose sur des données partielles.';

  @override
  String get healthStringsPssBody =>
      'Vous répondez au PSS-10 dans le chat : je pose les 10 questions une par une et je vous montre le total pour validation à la fin. Pour commencer, écrivez « faisons le PSS-10 » dans le chat. Ce n’est ni un diagnostic ni une interprétation médicale.';

  @override
  String get healthStringsPssSafety =>
      'Si vous vous sentez dépassé(e) ou en danger, écrivez dans le chat et nous vous montrerons des options de soutien. En cas d’urgence, appelez votre numéro d’urgence local.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes min aujourd’hui';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total tâches',
      one: '$total tâche',
    );
    return '$completed/$_temp0';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Alignement $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitudes',
      one: '1 habitude',
      zero: '0 habitude',
    );
    return '$_temp0';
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
  String get lifeTopBarFreedom => 'Vie · Simulateur d’indépendance';

  @override
  String get lifeTopBarGratitude => 'Vie · Gratitude';

  @override
  String get lifeCenterScreenTitle => 'Centre de vie';

  @override
  String get lifePillToday => 'Aujourd’hui';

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
  String get lifeAddLife => 'Enrichir ma vie';

  @override
  String get lifeHeroAlignmentThisMonth => 'ALIGNEMENT CE MOIS-CI';

  @override
  String get lifeTodayAlignmentQuestion =>
      'AUJOURD’HUI, À QUEL POINT AVEZ-VOUS AGI SELON VOS VALEURS ?';

  @override
  String get lifeTodayHabits => 'HABITUDES DU JOUR';

  @override
  String get lifeTodayJournal => 'JOURNAL DU JOUR';

  @override
  String get lifeHabitsLoading => 'Chargement des habitudes…';

  @override
  String get lifeNoHabitsYet => 'Aucune habitude pour le moment.';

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
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount objectifs · moyenne $average · semaine $week/12',
      one: '1 objectif · moyenne $average · semaine $week/12',
      zero: '0 objectif · moyenne $average · semaine $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Ce trimestre';

  @override
  String get lifeMonthlyAlignmentTrend => 'ÉVOLUTION MENSUELLE DE L’ALIGNEMENT';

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
  String get lifeTrendNotEnoughData => 'Données encore insuffisantes';

  @override
  String get lifeCharacterEmptyMessage =>
      'Vos traits de caractère apparaîtront ici dès que vous aurez suffisamment de données de journal et d’habitudes.';

  @override
  String get lifeOpenCharacterFarm => 'Ouvrir le jardin du caractère';

  @override
  String get lifeVisionEmptyMessage =>
      'Vous n’avez pas encore rédigé votre vision à 10 ans. Décrivez ici l’avenir souhaité pour chaque domaine de votre vie.';

  @override
  String get lifeOpenVisionNotebook => 'Ouvrir le carnet de vision';

  @override
  String get lifeJournalHint => 'Qu’avez-vous en tête aujourd’hui ?';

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
      'Objectifs, modèles et outils — dans un seul menu.';

  @override
  String get lifeHubSectionGoalMgmt => 'OBJECTIFS ET GESTION';

  @override
  String get lifeHubNewGoal => 'Nouvel objectif';

  @override
  String get lifeHubNewGoalSub => 'Créer un objectif SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Plan trimestriel';

  @override
  String get lifeHubQuarterlyPlanSub => '12 semaines · de la vision aux tâches';

  @override
  String get lifeHubHabits => 'Habitudes';

  @override
  String get lifeHubHabitsSub => 'Suivi et progression';

  @override
  String get lifeHubLifeCenter => 'Centre de vie';

  @override
  String get lifeHubLifeCenterSub =>
      'Notez ce qui a compté aujourd’hui : cela alimente votre score d’alignement';

  @override
  String get todayQuickChipLifeCenter => '+ centre de vie';

  @override
  String get lifeHubLifestyle => 'Mode de vie';

  @override
  String get lifeHubLifestyleSub =>
      'Films, séries, livres et jeux repérés dans votre journal';

  @override
  String get lifeHubTemplates => 'Parcourir les modèles';

  @override
  String get lifeHubTemplatesSub =>
      'Programmes prêts à l’emploi dans tous les domaines';

  @override
  String get lifeHubSectionTemplates => 'MODÈLES DE VIE';

  @override
  String get lifeHubHabitFrameworks => 'Méthodes pour les habitudes';

  @override
  String get lifeHubMeditationPrograms => 'Programmes de méditation';

  @override
  String get lifeHubBreathingExercises => 'Exercices de respiration';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratitude et journal';

  @override
  String get lifeHubGoalFrameworks => 'Méthodes de définition d’objectifs';

  @override
  String get lifeHubSectionTools => 'OUTILS DE VIE';

  @override
  String get lifeHubProjects => 'Projets';

  @override
  String get lifeHubProjectsSub => 'Projets du trimestre en cours';

  @override
  String get lifeHubCharacterFarm => 'Jardin du caractère';

  @override
  String get lifeHubCharacterFarmSub => '6 traits · habitudes à long terme';

  @override
  String get lifeHubVisionNotebook => 'Carnet de vision';

  @override
  String get lifeHubVisionNotebookSub => 'Rêves à 1/3/5/10 ans';

  @override
  String get lifeHubFreedomSimulator => 'Simulateur d’indépendance';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Revenus passifs et autonomie face aux dépenses';

  @override
  String get lifeHubLifeJournal => 'Journal de vie';

  @override
  String get lifeHubLifeJournalSub =>
      'Ressenti du moment et réflexion quotidienne';

  @override
  String get lifeHubBreathingSub => 'Écran de pratique';

  @override
  String get lifeHubGratitudeJournal => 'Journal de gratitude';

  @override
  String get lifeHubGratitudeJournalSub => '3 éléments · rituel du soir';

  @override
  String get lifeHubMeditationProgramsSub => '6 programmes · 7 à 30 jours';

  @override
  String get lifeHabitsTitle => 'Habitudes';

  @override
  String get lifeHabitsEmptyTitle => 'Aucune habitude ajoutée';

  @override
  String get lifeHabitsEmptyHint =>
      'Appuyez sur le bouton + ci-dessous pour commencer';

  @override
  String get lifeHabitsAllDone => 'Bravo ! Toutes les habitudes sont faites !';

  @override
  String get lifeHabitsKeepGoing => 'Continuez, vous y êtes presque !';

  @override
  String get lifeHabitChained => 'Enchaînée';

  @override
  String get lifeNewHabit => 'Nouvelle habitude';

  @override
  String get lifeHabitNameHint => 'Nom de l’habitude…';

  @override
  String get lifeChooseIcon => 'Choisir une icône';

  @override
  String get lifeFrequency => 'Fréquence';

  @override
  String get lifeFreqDaily => 'Tous les jours';

  @override
  String get lifeFreqWeekdays => 'En semaine';

  @override
  String get lifeFreqWeekends => 'Le week-end';

  @override
  String get lifeFreqCustom => 'Personnalisé';

  @override
  String get lifeFreqFlexible => 'Flexible';

  @override
  String get lifeWeeklyTargetLabel => 'Jours par semaine';

  @override
  String get lifeWeeklyTargetHint =>
      'Manquer une journée ne brise rien : seule la semaine compte.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target cette semaine';
  }

  @override
  String get lifeAddHabitButton => 'Ajouter une habitude';

  @override
  String get lifeQpEmptyTitle => 'Aucun plan trimestriel actif';

  @override
  String get lifeQpEmptyBody =>
      'Créez un plan de 12 semaines et\nconsacrez votre énergie à l’essentiel.';

  @override
  String get lifeQpCreateButton => 'Créer un plan trimestriel';

  @override
  String get lifeQpNotStarted => 'Le plan n’a pas encore commencé';

  @override
  String get lifeQpCompleted => 'Plan terminé';

  @override
  String get lifeQpVision => 'Vision';

  @override
  String get lifeQpVisionPlaceholder =>
      'Appuyez pour rédiger votre vision trimestrielle…';

  @override
  String get lifeQpAddFirstGoal =>
      'Appuyez sur + pour ajouter votre premier objectif (4 maximum)';

  @override
  String get lifeQpTimelineTitle => 'Calendrier sur 12 semaines';

  @override
  String get lifeQpVisionStatementTitle => 'Énoncé de vision';

  @override
  String get lifeQpVisionHint =>
      'Quelle orientation souhaitez-vous donner à ce trimestre ?';

  @override
  String get lifeSave => 'Enregistrer';

  @override
  String get lifeNewGoalTitle => 'Nouvel objectif';

  @override
  String get lifeEditGoalTitle => 'Modifier l’objectif';

  @override
  String get lifeGoalName => 'Nom de l’objectif';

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
  String get lifePriorityRange => 'Priorité (1–4)';

  @override
  String get lifeAdd => 'Ajouter';

  @override
  String get lifeUpdate => 'Actualiser';

  @override
  String get lifeModuleHealth => 'Santé';

  @override
  String get lifeModuleEducation => 'Études';

  @override
  String get lifeModuleFinance => 'Finances';

  @override
  String get lifeModuleLife => 'Vie';

  @override
  String get lifeDeleteGoalTitle => 'Supprimer l’objectif';

  @override
  String get lifeCancel => 'Annuler';

  @override
  String get lifeDelete => 'Supprimer';

  @override
  String get lifeDeletePlanTitle => 'Supprimer le plan';

  @override
  String get lifeDeletePlanConfirm =>
      'Voulez-vous vraiment supprimer ce plan trimestriel ?';

  @override
  String get lifeCenterDailyAlignment => 'ALIGNEMENT QUOTIDIEN';

  @override
  String get lifeCenterScoreEducation => 'Études';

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
      'QU’AVEZ-VOUS FAIT AUJOURD’HUI POUR VOS OBJECTIFS À LONG TERME ?';

  @override
  String get lifeCenterEntryHint =>
      'Ex. : étudié 2 heures pour l’examen, envoyé 3 candidatures…';

  @override
  String get lifeCenterCategory => 'CATÉGORIE';

  @override
  String get lifeCenterAddEntry => 'Ajouter une entrée';

  @override
  String get lifeCenterNoEntries =>
      'Aucune entrée pour le moment. Faites le point sur votre progression.';

  @override
  String get lifeCenterEmptyEntryWarning =>
      'Écrivez quelques mots sur votre progression';

  @override
  String get lifeGoalCreateTitle => 'Créer un objectif';

  @override
  String get lifeGoalCreateSubtitle => 'Définir un objectif SMART';

  @override
  String get lifeGoalInfoSection => 'Détails de l’objectif';

  @override
  String get lifeGoalFieldTitle => 'Titre';

  @override
  String get lifeGoalTitleHint => 'Nom de votre objectif';

  @override
  String get lifeGoalFieldDescription => 'Description';

  @override
  String get lifeGoalDescriptionHint => 'Décrivez votre objectif en détail';

  @override
  String get lifeGoalCategory => 'Catégorie';

  @override
  String get lifeGoalCatHealth => 'Santé';

  @override
  String get lifeGoalCatFinance => 'Finances';

  @override
  String get lifeGoalCatEducation => 'Études';

  @override
  String get lifeGoalCatCareer => 'Carrière';

  @override
  String get lifeGoalCatRelationships => 'Relations';

  @override
  String get lifeGoalCatPersonalGrowth => 'Développement personnel';

  @override
  String get lifeGoalTermType => 'Horizon';

  @override
  String get lifeGoalTermShort => 'Court terme';

  @override
  String get lifeGoalTermShortRange => '1 à 3 mois';

  @override
  String get lifeGoalTermMedium => 'Moyen terme';

  @override
  String get lifeGoalTermMediumRange => '3 à 12 mois';

  @override
  String get lifeGoalTermLong => 'Long terme';

  @override
  String get lifeGoalTermLongRange => '1 à 5 ans';

  @override
  String get lifeGoalMeasurable => 'Objectif mesurable';

  @override
  String get lifeGoalTargetValue => 'Valeur cible';

  @override
  String get lifeGoalUnit => 'Unité';

  @override
  String get lifeGoalUnitHint => 'km, \$, livres…';

  @override
  String get lifeGoalDeadline => 'Échéance';

  @override
  String get lifeGoalPickDate => 'Choisir une date…';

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
  String get lifeGoalCreateButton => 'Créer un objectif';

  @override
  String get lifeGoalActiveGoals => 'Objectifs actifs';

  @override
  String get lifeMilestoneDialogTitle => 'Jalon';

  @override
  String get lifeMilestoneNameHint => 'Nom du sous-objectif';

  @override
  String get lifeMilestoneDateOptional => 'Choisir une date (facultatif)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Veuillez saisir un titre d’objectif';

  @override
  String get lifeGoalCreated => 'Objectif créé';

  @override
  String get lifeLifestyleHubTitle => 'Espace mode de vie';

  @override
  String get lifeLifestyleTabWatch => 'À l’écran';

  @override
  String get lifeLifestyleTabLibrary => 'Bibliothèque';

  @override
  String get lifeLifestyleTabPlay => 'Jeux';

  @override
  String get lifeLifestyleAddComingSoon => 'Bientôt : ajouter une activité';

  @override
  String get lifeLifestyleEmptyWatch => 'Aucun film ni série pour le moment';

  @override
  String get lifeLifestyleEmptyRead => 'Aucun livre pour le moment';

  @override
  String get lifeLifestyleEmptyPlay => 'Aucun jeu ni loisir pour le moment';

  @override
  String get lifeMeditationTitle => 'Programmes de méditation';

  @override
  String get lifeMeditationSubtitle =>
      'Pratiques guidées, du niveau débutant au niveau avancé';

  @override
  String get lifeMeditationSessions => 'SÉANCES';

  @override
  String get lifeMeditationStart => 'COMMENCER LE PROGRAMME';

  @override
  String get lifeBreathingTitle => 'Minuteur de respiration.';

  @override
  String get lifeBreathingPhaseInhale => 'inspirer';

  @override
  String get lifeBreathingPhaseHold => 'retenir';

  @override
  String get lifeBreathingPhaseExhale => 'expirer';

  @override
  String get lifeBreathingRhythm => 'RYTHME';

  @override
  String get lifeBreathingPatternBox => 'carrée';

  @override
  String get lifeBreathingPatternCalm => 'calme';

  @override
  String get lifeBreathingPatternBalance => 'équilibre';

  @override
  String get lifeBreathingPatternLong => 'longue';

  @override
  String get lifeBreathingPause => 'Pause';

  @override
  String get lifeBreathingResume => 'Reprendre';

  @override
  String get lifeCharacterTitle => 'Jardin du caractère.';

  @override
  String get lifeCharacterAvgLast30d => 'MOYENNE · 30 DERNIERS JOURS';

  @override
  String get lifeCharacterFooter =>
      'Les scores des traits sont calculés automatiquement à partir des corrélations entre journal, habitudes, finances et humeur. Ils ne sont pas modifiables manuellement : ils évoluent avec votre vie.';

  @override
  String get lifeFreedomTitle => 'À quelle distance de l’indépendance ?';

  @override
  String get lifeFreedomNetWorth => 'Patrimoine net';

  @override
  String get lifeFreedomPassiveIncome => 'Revenu passif';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ mois · dividendes et intérêts';

  @override
  String get lifeFreedomMonthlySpendLabel =>
      'Vos dépenses mensuelles souhaitées';

  @override
  String get lifeFreedomAssumptions => 'HYPOTHÈSES';

  @override
  String get lifeFreedomAssumptionMonthlyDca =>
      'Investissement programmé mensuel';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'Rendement annuel attendu';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflation';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Taux de retrait prudent';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Capital cible';

  @override
  String get lifeFreedomDisclaimer =>
      'Il s’agit d’une estimation, pas d’un conseil en investissement. Vous pouvez adapter le modèle dans les hypothèses.';

  @override
  String get lifeGratitudeTitle => 'Gratitude du jour.';

  @override
  String get lifeGratitudePrompt => '« 3 choses pour aujourd’hui… »';

  @override
  String get lifeGratitudeHint1 => 'Première chose…';

  @override
  String get lifeGratitudeHint2 => 'Deuxième chose…';

  @override
  String get lifeGratitudeHint3 => 'Troisième chose…';

  @override
  String get lifeGratitudeSkip => 'Passer';

  @override
  String get lifeGratitudeSaved => 'Gratitude du jour enregistrée.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'TENDANCE DES 7 DERNIERS JOURS';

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
      'Votre vision alimente vos objectifs et le panneau d’alignement. Voir l’alignement des objectifs →';

  @override
  String get lifeProjectDetailHeader => 'DÉTAILS DU PROJET';

  @override
  String get lifeProjectStatus => 'ÉTAT';

  @override
  String get lifeProjectCompleted => 'Terminé';

  @override
  String get lifeProjectInProgress => 'En cours';

  @override
  String get lifeProjectMilestones => 'JALONS';

  @override
  String get lifeProjectRequiredResources => 'RESSOURCES NÉCESSAIRES';

  @override
  String get miscVehicleTopBarLabel => 'Domaines · Véhicule';

  @override
  String get miscVehicleHubChip => '+ Carburant / Entretien / Modèle';

  @override
  String get miscVehiclePillToday => 'Aujourd’hui';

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
      'Ajoutez un plein, un entretien, une dépense ou un modèle de maintenance.';

  @override
  String get miscVehicleSectionQuickAdd => 'AJOUT RAPIDE';

  @override
  String get miscVehicleQuickFuelTitle => 'Plein de carburant';

  @override
  String get miscVehicleQuickFuelSub => 'Litres, prix, station';

  @override
  String get miscVehicleQuickServiceTitle => 'Fiche d’entretien';

  @override
  String get miscVehicleQuickServiceSub => 'Huile, filtre, pièces';

  @override
  String get miscVehicleQuickExpenseTitle => 'Dépense';

  @override
  String get miscVehicleQuickExpenseSub => 'Stationnement, péage, assurance';

  @override
  String get miscVehicleSectionTemplates => 'MODÈLES D’ENTRETIEN';

  @override
  String get miscVehicleTplScheduleTitle => 'Calendrier d’entretien';

  @override
  String get miscVehicleTplScheduleSub =>
      '10 000/20 000/40 000/60 000 km · standard';

  @override
  String get miscVehicleTplByFuelTitle => 'Par motorisation';

  @override
  String get miscVehicleTplByFuelSub =>
      'Spécifique essence, diesel, hybride/électrique';

  @override
  String get miscVehicleTplSeasonalTitle => 'Préparation saisonnière';

  @override
  String get miscVehicleTplSeasonalSub => 'Hiver (octobre) · Été (mars)';

  @override
  String get miscVehicleKpiConsumption => 'CONSOMMATION';

  @override
  String get miscVehicleKpiConsumptionSub => 'moyenne des 30 derniers jours';

  @override
  String get miscVehicleKpiThisMonth => 'CE MOIS-CI';

  @override
  String get miscVehicleKpiMonthly => 'MENSUEL';

  @override
  String get miscVehicleKpiMonthlySub => 'carburant et entretien';

  @override
  String get miscProgramsTopBarLabel => 'Programmes';

  @override
  String get miscProgramsHeroSubtitle =>
      'Une structure sur plusieurs jours, une évolution progressive. Un changement bien plus profond qu’une simple habitude.';

  @override
  String get miscSectionActive => 'ACTIFS';

  @override
  String get miscProgramUnknown => 'Inconnu';

  @override
  String get miscProgramsSectionLibrary => 'BIBLIOTHÈQUE';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Jour $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$_temp0';
  }

  @override
  String get miscProgramCtaActive => 'Actif';

  @override
  String get miscProgramStart => 'Commencer le programme';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Vous avez commencé le programme « $name »';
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
    return '« $name » repris';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles routines ajoutées',
      one: '$count nouvelle routine ajoutée',
    );
    return '✓ Jour $day terminé · $_temp0';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Jour $day terminé';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '« $name » recommencé';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Vous avez commencé le programme « $name »';
  }

  @override
  String get miscProgramStartButton => 'Commencer le programme';

  @override
  String get miscProgramSectionDays => 'JOURS';

  @override
  String get miscProgramPauseButton => 'Mettre le programme en pause';

  @override
  String miscProgramPausedSnack(Object name) {
    return '« $name » en pause — reprenez quand vous le souhaitez';
  }

  @override
  String get miscProgramAbandonTitle => 'Quitter le programme ?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '« $name » sera arrêté. Votre progression est conservée et vous pourrez recommencer à tout moment.';
  }

  @override
  String get miscCancel => 'Annuler';

  @override
  String get miscProgramAbandonConfirm => 'Quitter';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '« $name » arrêté';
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
    return '« $name » est actuellement en pause. Reprenez quand vous le souhaitez, au jour où vous vous étiez arrêté : aucun jour n’est perdu.';
  }

  @override
  String get miscProgramResumeButton => 'Reprendre';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'AUJOURD’HUI — JOUR $day';
  }

  @override
  String get miscProgramTodayDone => 'Terminé aujourd’hui ✓';

  @override
  String get miscProgramCompleteToday => 'Terminer aujourd’hui';

  @override
  String get miscProgramFinishedBadge => 'TERMINÉ';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours terminés',
      one: '$days jour terminé',
    );
    return '$_temp0 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Créez votre propre routine dans le générateur intelligent';

  @override
  String get miscProgramRestartButton => 'Recommencer le programme';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'SEMAINE $week · VOTRE LETTRE';
  }

  @override
  String get miscProgramLetterPreparing => 'Préparation de votre lettre…';

  @override
  String get miscZRaporuTopBarLabel => 'Vie · Z-Report';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comptes rendus',
      one: '$count compte rendu',
    );
    return '$_temp0';
  }

  @override
  String get miscZRaporuTitle => 'Z-Report quotidien';

  @override
  String get miscZRaporuSubtitle => 'Résumez votre journée en 5 minutes';

  @override
  String get miscZRaporuMicroTip =>
      'Renforcez la régularité de votre Z-Report quotidien ! Vous avez envoyé 4 comptes rendus au cours des 7 derniers jours.';

  @override
  String get miscZRaporuRecording => 'Enregistrement…';

  @override
  String get miscZRaporuTapToSpeak => 'Appuyez pour parler';

  @override
  String get miscZRaporuTextHint => 'Ou écrivez ici…';

  @override
  String get miscZRaporuExtractFields => 'Champs à extraire';

  @override
  String get miscZRaporuModuleHealth => 'Santé';

  @override
  String get miscZRaporuModuleFinance => 'Finances';

  @override
  String get miscZRaporuModuleEducation => 'Études';

  @override
  String get miscZRaporuModuleLife => 'Vie';

  @override
  String get miscZRaporuSubmit => 'Envoyer mon compte rendu';

  @override
  String get miscZRaporuExtractedData => 'Données extraites';

  @override
  String get miscZRaporuPreviousReports => 'Comptes rendus précédents';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points de données extraits',
      one: '$count point de données extrait',
    );
    return '$_temp0';
  }

  @override
  String get miscZRaporuEnterTextOrRecord =>
      'Saisissez du texte ou enregistrez votre voix';

  @override
  String get miscZRaporuProcessing => 'Traitement du compte rendu…';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMATIONS';

  @override
  String get miscPaywallDisclaimerBody =>
      'L’abonnement se renouvelle automatiquement à la fin de chaque période ; vous pouvez le résilier à tout moment. Le paiement est facturé via l’App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Droit de rétractation';

  @override
  String get miscPaywallTermsOfUse => 'Conditions d’utilisation';

  @override
  String get miscPaywallPrivacyNotice => 'Notice de confidentialité';

  @override
  String get miscPaywallFree => 'Gratuit';

  @override
  String get miscPaywallProductUnavailable =>
      'Le produit sélectionné ne peut pas être récupéré auprès de la boutique pour le moment. Réessayez dans quelques secondes.';

  @override
  String get miscPaywallPurchasePending =>
      'Votre achat est en attente d’approbation. Vous serez averti une fois l’achat confirmé.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Échec de la restauration : $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain est une fonctionnalité Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Abonnez-vous pour débloquer tous les domaines et accéder aux analyses avancées.';

  @override
  String get miscPaywallUpgrade => 'Mettre à niveau';

  @override
  String get miscWeeklyTopBarLabel => 'Vie · Réflexion';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => 'L’ESSENTIEL DE LA SEMAINE';

  @override
  String get miscWeeklyAiRoleTag => 'RÉFLEXION · IA';

  @override
  String get miscWeeklySectionRetreat => 'BILAN HEBDOMADAIRE';

  @override
  String get miscErrorStateTitle => 'Un problème est survenu';

  @override
  String get onboardingConsentDialogTitle => 'Dernières confirmations';

  @override
  String get onboardingConsentIntro =>
      'Avant de commencer à utiliser LifeOS, nous avons besoin des confirmations suivantes :';

  @override
  String get onboardingConsentPrivacyTitle =>
      'J’ai lu et j’accepte la politique de confidentialité';

  @override
  String get onboardingConsentPrivacyLink =>
      'Lire la politique de confidentialité';

  @override
  String get onboardingConsentTermsTitle =>
      'J’accepte les conditions d’utilisation';

  @override
  String get onboardingConsentTermsLink => 'Lire les conditions';

  @override
  String get onboardingConsentAiTitle =>
      'Activer les fonctions d’IA (vos requêtes sont traitées par un service d’IA)';

  @override
  String get onboardingConsentAiHint =>
      'Vos données passées ne servent PAS à entraîner l’IA. Vous pourrez désactiver cette option dans Moi → Confidentialité.';

  @override
  String get onboardingConsentSyncTitle => 'Synchronisation cloud (facultatif)';

  @override
  String get onboardingConsentSyncHint =>
      'Pour synchroniser entre vos appareils. Laissez cette option désactivée si vous préférez.';

  @override
  String get onboardingConsentCancelButton => 'Annuler';

  @override
  String get onboardingConsentConfirmButton => 'Confirmer et commencer';

  @override
  String get onboardingRecoTopBar => 'Recommandé pour vous';

  @override
  String get onboardingRecoTitle => 'Par où commencer ?';

  @override
  String get onboardingRecoSubtitle =>
      'Choisissez un domaine : je vous proposerai un ensemble de départ fondé sur des travaux scientifiques.';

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
      'Choisi selon vos réponses initiales ; modifiez-le si vous le souhaitez.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TEMPS QUOTIDIEN';

  @override
  String get onboardingRecoTimeLow => 'Léger · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Moyen · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Important · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Je souhaite un programme guidé';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Ajoute un parcours progressif sur plusieurs jours.';

  @override
  String get onboardingRecoForYouLabel => 'POUR VOUS';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMME';

  @override
  String get onboardingRecoProgramSubtitle => 'Parcours guidé';

  @override
  String get onboardingRecoRoutinesLabel => 'ROUTINES';

  @override
  String get onboardingRecoAddAllButton => 'Tout ajouter';

  @override
  String get onboardingRecoSkip => 'Passer pour le moment';

  @override
  String get onboardingPersonaHeaderLabel => 'CHOIX D’IDENTITÉ';

  @override
  String get onboardingPersonaTitle => 'Qui êtes-vous ?';

  @override
  String get onboardingPersonaSubtitle =>
      'Votre choix personnalise LifeOS : les tableaux de bord, les objectifs par défaut et les suggestions de l’IA s’y adaptent.';

  @override
  String get onboardingPersonaConfirmEmpty => 'CHOISISSEZ UNE IDENTITÉ';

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
  String get onboardingPersonaStudentTagline => 'Études, fiches, concentration';

  @override
  String get onboardingPersonaParentTitle => 'Parent';

  @override
  String get onboardingPersonaParentTagline => 'Famille, routine, organisation';

  @override
  String get onboardingPersonaRetireeTitle => 'Retraité';

  @override
  String get onboardingPersonaRetireeTagline => 'Santé, vie sociale, loisirs';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Entrepreneur';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKR, indicateurs, croissance';

  @override
  String get onboardingPersonaCustomTitle => 'Personnalisé';

  @override
  String get onboardingPersonaCustomTagline =>
      'Tous les tableaux de bord activés, à configurer vous-même';

  @override
  String get onboardingHealthAppBarTitle => 'Profil de santé';

  @override
  String get onboardingHealthStep1Title => 'Informations de base';

  @override
  String get onboardingHealthStep1Desc =>
      'Ces données nous sont nécessaires pour calculer précisément votre métabolisme de base et votre dépense énergétique quotidienne.';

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
      'Des affections, allergies ou traitements en cours ?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Ajouter une information médicale (facultatif)';

  @override
  String get onboardingHealthStep3Title => 'Objectif principal';

  @override
  String get onboardingHealthStep3Desc => 'Que souhaitez-vous atteindre ?';

  @override
  String get onboardingHealthGoalCut => 'Perte de graisse';

  @override
  String get onboardingHealthGoalBulk => 'Prise de masse';

  @override
  String get onboardingHealthGoalMaintain => 'Maintien';

  @override
  String get onboardingHealthGoalRecomp => 'Recomposition corporelle';

  @override
  String get onboardingHealthStep4Title => 'Niveau d’activité';

  @override
  String get onboardingHealthStep4Desc =>
      'Quel est votre niveau d’activité habituel ?';

  @override
  String get onboardingHealthActivitySedentary => 'Sédentaire (1,2)';

  @override
  String get onboardingHealthActivityLight => 'Léger (1,375)';

  @override
  String get onboardingHealthActivityModerate => 'Modéré (1,55)';

  @override
  String get onboardingHealthActivityActive => 'Actif (1,725)';

  @override
  String get onboardingHealthStep5Title => 'Préférence alimentaire';

  @override
  String get onboardingHealthStep5Desc =>
      'Comment préférez-vous répartir vos macronutriments ?';

  @override
  String get onboardingHealthDietBalanced => 'Équilibré';

  @override
  String get onboardingHealthDietHighProtein => 'Riche en protéines';

  @override
  String get onboardingHealthDietLowCarb => 'Pauvre en glucides';

  @override
  String get onboardingHealthStep6Title => 'Organisation des entraînements';

  @override
  String get onboardingHealthStep6Desc =>
      'Définissez la répartition de vos séances sur la semaine.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Ébauche de répartition… Appuyez sur Suivant pour le moment.';

  @override
  String get onboardingHealthStep7Title => 'Créateur de séances';

  @override
  String get onboardingHealthStep7Desc =>
      'Choisissez vos exercices pour chaque jour.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Composez votre routine… Appuyez sur Suivant pour passer au cardio';

  @override
  String get onboardingHealthStep8Title => 'Objectif cardio';

  @override
  String get onboardingHealthStep8Desc => 'Durée hebdomadaire cible.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minutes / semaine';

  @override
  String get onboardingHealthStep9Title => 'Objectif d’hydratation';

  @override
  String get onboardingHealthStep9Desc =>
      'Nous recommandons 35 ml par kg de poids corporel.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / jour';

  @override
  String get onboardingHealthStep10Title => 'Objectif de sommeil';

  @override
  String get onboardingHealthStep10Desc => 'Visez 7 à 9 heures par nuit.';

  @override
  String get onboardingHealthFieldHours => 'Heures';

  @override
  String get onboardingHealthStep11Title => 'Vérifier et construire le moteur';

  @override
  String get onboardingHealthStep11Desc =>
      'Voici vos valeurs de référence calculées.';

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
  String get onboardingHealthSubmitBuilding => 'Construction…';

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
      'Quelle est votre principale source de revenu ?';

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
  String get onboardingFinancePayBiweekly => 'Toutes les deux semaines';

  @override
  String get onboardingFinancePayMonthly => 'Mensuel';

  @override
  String get onboardingFinanceStep2Title => 'Montants mensuels';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Saisissez vos montants mensuels approximatifs.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Revenu mensuel';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Dépenses fixes mensuelles';

  @override
  String get onboardingFinanceDailyNetBudget => 'Budget net quotidien';

  @override
  String get onboardingFinanceStep3Title => 'Engagements';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Avez-vous des dettes ou des engagements en cours ?';

  @override
  String get onboardingFinanceDebtNo => 'Aucune dette';

  @override
  String get onboardingFinanceDebtYes => 'Avec dettes';

  @override
  String get onboardingFinanceObligationLabel => 'NIVEAU D’ENGAGEMENT';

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
      'Quel risque êtes-vous prêt à accepter pour vos investissements ?';

  @override
  String get onboardingFinanceRiskConservative => 'Prudent';

  @override
  String get onboardingFinanceRiskBalanced => 'Équilibré';

  @override
  String get onboardingFinanceRiskAggressive => 'Dynamique';

  @override
  String get onboardingFinanceHorizonLabel => 'HORIZON D’INVESTISSEMENT';

  @override
  String get onboardingFinanceHorizonShort => 'Court (< 2 ans)';

  @override
  String get onboardingFinanceHorizonMedium => 'Moyen (2 à 5 ans)';

  @override
  String get onboardingFinanceHorizonLong => 'Long (5 ans et plus)';

  @override
  String get onboardingFinanceStep5Title => 'Portefeuille';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Ajoutez vos actifs existants si vous le souhaitez. Vous pouvez passer cette étape.';

  @override
  String get onboardingFinanceAddAsset => 'Ajouter un actif';

  @override
  String get onboardingFinanceStep6Title => 'Objectifs d’épargne';

  @override
  String get onboardingFinanceStep6Subtitle =>
      'Définissez vos objectifs financiers.';

  @override
  String get onboardingFinanceSavingsRate => 'Taux d’épargne';

  @override
  String get onboardingFinanceEmergencyFund => 'Fonds d’urgence';

  @override
  String get onboardingFinanceMonthlySavings => 'Épargne mensuelle';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Objectif du fonds d’urgence';

  @override
  String get onboardingFinanceStep7Title => 'Vérifier et créer';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Votre espace financier est prêt.';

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
  String get routinesModuleAll => 'Tout';

  @override
  String get routinesModuleHealth => 'Santé';

  @override
  String get routinesModuleLife => 'Vie';

  @override
  String get routinesModuleEducation => 'Études';

  @override
  String get routinesModuleFinance => 'Finances';

  @override
  String get routinesActiveHeading => 'Routines actives';

  @override
  String get routinesSearchHint => 'Rechercher des routines…';

  @override
  String get routinesNoFilterMatch =>
      'Aucune routine ne correspond aux filtres';

  @override
  String get routinesEmptyTitle => 'Vous n’avez pas encore de routine';

  @override
  String get routinesEmptySubtitle =>
      'Choisissez-en une dans la bibliothèque de modèles ou créez la vôtre.';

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
      'Série souple : 1 omission autorisée';

  @override
  String get routinesCompleteTodayTooltip => 'Terminer aujourd’hui';

  @override
  String get routinesDetailTopBarTitle => 'Routine';

  @override
  String get routinesPillCritical => 'Essentielle';

  @override
  String get routinesPillGentleStreak => 'Série souple';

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
  String get routinesCompleteTodayButton => 'Terminer aujourd’hui';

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
      'Votre courbe de régularité apparaîtra ici après quelques jours accomplis.';

  @override
  String get routinesBuilderEditTopBar => 'Modifier';

  @override
  String get routinesBuilderNewTopBar => 'Nouvelle routine';

  @override
  String get routinesBuilderEditHeading => 'Modifier la routine';

  @override
  String get routinesBuilderNewHeading => 'Routine personnalisée';

  @override
  String get routinesBuilderEditSubtitle =>
      'Modifiez les champs de cette routine. Les réalisations passées sont conservées.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Créez votre routine sans modèle. Tout sur un seul écran.';

  @override
  String get routinesBuilderNameLabel => 'Nom';

  @override
  String get routinesBuilderNameHint => 'Ex. : 10 min de méditation matinale';

  @override
  String get routinesBuilderIdentityLabel => 'Identité · Pourquoi (facultatif)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Qui cette routine vous aide-t-elle à devenir ? Les habitudes liées à l’identité durent plus longtemps.';

  @override
  String get routinesBuilderIdentityHint =>
      'Ex. : je souhaite être une personne en bonne santé et disciplinée';

  @override
  String get routinesBuilderTrackTypeLabel => 'Comment la suivez-vous ?';

  @override
  String get routinesKindCheckbox => 'Cocher';

  @override
  String get routinesKindQuantity => 'Compter';

  @override
  String get routinesKindDuration => 'Durée (min)';

  @override
  String get routinesKindTargetByDate => 'Par date';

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
      'Routine d’arrêt : vous évitez un comportement indésirable (alcool, écrans, tabac…). Marquez chaque journée sans ce comportement : votre série compte les « jours sans ».';

  @override
  String get routinesTargetHint3 => 'Cible (ex. : 3)';

  @override
  String get routinesUnitHintGlass => 'Unité (ex. : verre)';

  @override
  String get routinesDurationHint20 => 'Durée en minutes (ex. : 20)';

  @override
  String get routinesTargetHint5 => 'Cible (ex. : 5)';

  @override
  String get routinesUnitHintKg => 'Unité (ex. : kg)';

  @override
  String get routinesPickEndDate => 'Choisir la date de fin';

  @override
  String get routinesHealthAutoLabel =>
      'Validation automatique depuis Santé (facultatif)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect valide automatiquement cette routine dès que vos pas quotidiens dépassent 7 000. L’autorisation est demandée sur l’appareil.';

  @override
  String get routinesHealthSleepExplainer =>
      'Cette routine se valide automatiquement dès que votre sommeil nocturne dépasse 6 heures (360 min). L’autorisation est demandée sur l’appareil.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Cette routine se valide automatiquement lorsqu’un entraînement est enregistré ce jour-là. L’autorisation est demandée sur l’appareil.';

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
  String get routinesDescriptionHint =>
      'Ex. : chaque jour juste après le réveil';

  @override
  String get routinesReminderLabel => 'Rappel';

  @override
  String get routinesReminderNone => 'Aucun rappel (en ajouter un)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Vous saisissez généralement vos données vers $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Utiliser';

  @override
  String get routinesCriticalLabel => 'Routine essentielle';

  @override
  String get routinesCriticalSub =>
      'Passer cette routine donne à la journée un score « à moitié accomplie »';

  @override
  String get routinesGentleStreakLabel => 'Série souple';

  @override
  String get routinesGentleStreakSub =>
      'Activé : 1 omission autorisée. Désactivé : mode strict, un seul oubli remet la série à zéro.';

  @override
  String get routinesSaveChangesButton => 'Enregistrer les modifications';

  @override
  String get routinesSaveRoutineButton => 'Enregistrer la routine';

  @override
  String get routinesInsightsTopBar => 'Observations';

  @override
  String get routinesInsightsEmpty =>
      'Aucune routine pour le moment. Vos observations apparaîtront ici après l’ajout et la réalisation de quelques routines.';

  @override
  String get routinesInsightsHeading => 'Observations sur les routines';

  @override
  String get routinesStatActive => 'Routines actives';

  @override
  String get routinesStatTotalCompletions => 'Réalisations totales';

  @override
  String get routinesStatLast30 => '30 derniers jours';

  @override
  String get routinesStatConsistency => 'Régularité';

  @override
  String get routinesInsightMostConsistent => 'La plus régulière';

  @override
  String get routinesInsightStrongestWeekday => 'Votre meilleur jour';

  @override
  String get routinesModuleBreakdownLabel => 'RÉPARTITION PAR MODULE';

  @override
  String get routinesHealthSectionLabel => 'SANTÉ';

  @override
  String get routinesHealthSyncDescription =>
      'Lit les données de pas, de sommeil et d’entraînement depuis Apple Health / Health Connect et valide les routines correspondantes. L’autorisation est demandée sur l’appareil.';

  @override
  String get routinesHealthSyncFailed =>
      'Impossible de lire les données de santé : une autorisation est nécessaire sur l’appareil.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Aucune donnée de santé correspondante pour valider les routines.';

  @override
  String get routinesHealthSyncBusy => 'Synchronisation…';

  @override
  String get routinesHealthSyncButton =>
      'Synchroniser avec les données de santé';

  @override
  String get routinesValueCheckInEnterValue => 'Saisir la valeur du jour';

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
  String get routinesTodayEmptyTitle => 'Vous n’avez pas encore de routine';

  @override
  String get routinesTodayEmptySubtitle =>
      'Choisissez un modèle dans la bibliothèque ou créez votre propre routine';

  @override
  String get routinesTodayGentleStreakTooltip => 'Série souple';

  @override
  String get routinesTodayCompleteTooltip => 'Terminer';

  @override
  String get routinesMonthJan => 'Janv.';

  @override
  String get routinesMonthFeb => 'Févr.';

  @override
  String get routinesMonthMar => 'Mars';

  @override
  String get routinesMonthApr => 'Avr.';

  @override
  String get routinesMonthMay => 'Mai';

  @override
  String get routinesMonthJun => 'Juin';

  @override
  String get routinesMonthJul => 'Juil.';

  @override
  String get routinesMonthAug => 'Août';

  @override
  String get routinesMonthSep => 'Sept.';

  @override
  String get routinesMonthOct => 'Oct.';

  @override
  String get routinesMonthNov => 'Nov.';

  @override
  String get routinesMonthDec => 'Déc.';

  @override
  String get settingsTopBarTitle => 'Réglages';

  @override
  String get settingsHeroTitle => 'Moi.';

  @override
  String get settingsSectionProfile => 'PROFIL';

  @override
  String get settingsRowIdentityTitle => 'Votre identité';

  @override
  String get settingsRowIdentitySub => 'Biométrie, objectifs, plage de sommeil';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Catégories archivées';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Consulter et restaurer les éléments archivés';

  @override
  String get settingsRowMentorPersonaTitle => 'Personnalité du mentor';

  @override
  String get settingsRowMentorPersonaSub => 'Choisir le ton du coaching IA';

  @override
  String get settingsRowAiMemoryTitle => 'Mémoire de l’IA';

  @override
  String get settingsRowAiMemorySub => 'Ce que l’IA retient à votre sujet';

  @override
  String get settingsRowRoutinesTitle => 'Mes routines';

  @override
  String get settingsRowRoutinesSub =>
      'Consulter, réaliser et modifier les routines actives';

  @override
  String get settingsRowInsightsTitle => 'Observations';

  @override
  String get settingsRowInsightsSub =>
      'Régularité, routine la plus stable, répartition par module';

  @override
  String get settingsRowBrainSetupTitle => 'Configuration du cerveau';

  @override
  String get settingsRowBrainSetupSub =>
      'Initialiser le cerveau avec votre profil de santé, votre identité actuelle et souhaitée, et vos objectifs';

  @override
  String get settingsRowBrainInsightsTitle => 'Observations du cerveau';

  @override
  String get settingsRowBrainInsightsSub =>
      'Tendances croisées et questions personnelles au cerveau';

  @override
  String get settingsRowZReportTitle => 'Z-Report (quotidien)';

  @override
  String get settingsRowZReportSub =>
      'Racontez chaque soir votre journée au cerveau, à l’oral ou à l’écrit';

  @override
  String get settingsRowBrainSettingsTitle => 'Réglages du cerveau';

  @override
  String get settingsRowBrainSettingsSub =>
      'Confidentialité et réinitialisation du cerveau';

  @override
  String get settingsRowProgramsTitle => 'Programmes';

  @override
  String get settingsRowProgramsSub =>
      'Programmes sur plusieurs jours — nouveau départ matinal en 21 jours, etc.';

  @override
  String get settingsSectionFinance => 'FINANCES';

  @override
  String get settingsRowCategoryRulesTitle =>
      'Règles de catégorisation automatique';

  @override
  String get settingsRowCategoryRulesSub =>
      'Attribution commerçant → catégorie';

  @override
  String get settingsRowSubscriptionsTitle => 'Abonnements';

  @override
  String get settingsRowSubscriptionsSub =>
      'Suivre les abonnements actifs et inutilisés';

  @override
  String get settingsSectionAccount => 'COMPTE';

  @override
  String get settingsRowSignInTitle => 'Connexion / Inscription';

  @override
  String get settingsRowSignInSub => 'Pour la synchronisation cloud';

  @override
  String get settingsRowSignOutTitle => 'Se déconnecter';

  @override
  String get settingsRowSignOutSub =>
      'La synchronisation cloud s’arrête sur cet appareil';

  @override
  String get settingsSignOutDialogTitle => 'Se déconnecter ?';

  @override
  String get settingsSignOutDialogBody =>
      'Vos données locales restent sur cet appareil. La synchronisation cloud est suspendue jusqu’à votre prochaine connexion.';

  @override
  String get settingsSignedOutSnack => 'Déconnecté.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Déconnecté sur cet appareil. Nous n’avons pas pu confirmer la révocation de la session serveur.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'Les identifiants du fournisseur n’ont pas pu être supprimés. Réessayez de vous déconnecter.';

  @override
  String get settingsRowPlansTitle => 'Offres / Mise à niveau';

  @override
  String get settingsRowPlansSub =>
      'Gratuit / Premium — options de la boutique';

  @override
  String get settingsSectionData => 'DONNÉES';

  @override
  String get settingsRowCategoriesTitle => 'Catégories';

  @override
  String get settingsRowCategoriesSub =>
      'Catégories de suivi actives et archivées';

  @override
  String get settingsRowTrackersTitle => 'Mesures personnalisées';

  @override
  String get settingsRowTrackersSub =>
      'Suivez ce que vous souhaitez avec vos propres mesures quotidiennes';

  @override
  String get settingsRowTemplateLibraryTitle => 'Bibliothèque de modèles';

  @override
  String get settingsRowTemplateLibrarySub =>
      'Plus de 60 plans prêts à l’emploi · entraînement, nutrition, finances, habitudes';

  @override
  String get settingsRowSyncNowTitle => 'Synchroniser maintenant';

  @override
  String get settingsRowSyncNowSub => 'Synchronisation manuelle avec le cloud';

  @override
  String get settingsSyncStartedSnack => 'Synchronisation démarrée.';

  @override
  String get settingsSyncDoneSnack =>
      'Synchronisation terminée : vos données sont à jour.';

  @override
  String get settingsSyncHeldSub =>
      'Certains enregistrements sont retenus — touchez pour examiner';

  @override
  String get settingsSyncHeldDialogTitle => 'Enregistrements retenus';

  @override
  String get settingsSyncHeldDialogBody =>
      'Cet appareil est resté hors ligne plus de 30 jours : des enregistrements absents du serveur n’ont pas été envoyés — un autre appareil les a peut-être supprimés. La resynchronisation crée d’abord une sauvegarde sur cet appareil, charge ensuite l’état complet du serveur (le serveur fait foi, ce qui est supprimé le reste) puis renvoie vos modifications non envoyées. Les modifications d’enregistrements supprimés ailleurs sont écartées.';

  @override
  String get settingsSyncResyncAction => 'Resynchroniser';

  @override
  String settingsSyncResyncDone(int requeued, int discarded) {
    String _temp0 = intl.Intl.pluralLogic(
      requeued,
      locale: localeName,
      other: '$requeued modifications renvoyées',
      one: '$requeued modification renvoyée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      discarded,
      locale: localeName,
      other: '$discarded écartées',
      one: '$discarded écartée',
    );
    return 'Resynchronisation terminée : $_temp0, $_temp1 car l\'enregistrement a été supprimé ailleurs. Une sauvegarde reste sur cet appareil.';
  }

  @override
  String get syncBackupsTitle => 'Sauvegardes de synchronisation';

  @override
  String get syncBackupsIntro =>
      'Avant chaque resynchronisation, les modifications non envoyées et les enregistrements retenus sont sauvegardés sur cet appareil. La restauration les réécrit et les renvoie ; la sauvegarde reste.';

  @override
  String get syncBackupsEmpty =>
      'Aucune sauvegarde pour l’instant. Une apparaîtra ici à la première resynchronisation.';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '$count enregistrement',
    );
    return '$when · $_temp0';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count de plus';
  }

  @override
  String get syncBackupsRestoreAction => 'Restaurer';

  @override
  String syncBackupsRestored(int restored, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored enregistrements restaurés',
      one: '$restored enregistrement restauré',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped ignorés (supprimés définitivement ou sans leur mesure)',
      one: '$skipped ignoré (supprimé définitivement ou sans sa mesure)',
    );
    return '$_temp0, $_temp1.';
  }

  @override
  String get syncBackupsConfirmBody =>
      'La restauration écrase la version actuelle de ces enregistrements sur cet appareil et, après synchronisation, sur vos autres appareils. Continuer ?';

  @override
  String get settingsSyncBackupsRowTitle => 'Sauvegardes de synchronisation';

  @override
  String get settingsSyncBackupsRowSub =>
      'Enregistrements sauvegardés avant la resynchronisation';

  @override
  String get settingsSyncQuotaSnack =>
      'Le stockage cloud est plein. Les nouveaux enregistrements et les modifications plus longues restent uniquement sur cet appareil. Pour libérer de la place, supprimez définitivement des catégories dans le Centre d’archives. Les modifications de vos autres appareils continuent d’arriver.';

  @override
  String get settingsSyncTooLargeSnack =>
      'Un enregistrement est trop volumineux pour être synchronisé. Il reste sur cet appareil et ne bloque pas les autres.';

  @override
  String get settingsSyncQuotaRowSub =>
      'Stockage cloud plein : les nouveaux enregistrements restent sur cet appareil';

  @override
  String get settingsSyncPausedSub =>
      'La synchronisation est en pause de notre côté. Vos données sont en sécurité sur cet appareil';

  @override
  String get settingsSyncPausedSnack =>
      'La synchronisation est en pause de notre côté pour un moment. Vos données sont en sécurité sur cet appareil et rien n\'a été perdu. Elle reprendra d\'elle-même plus tard.';

  @override
  String get syncReviewTitle => 'Modifié sur deux appareils';

  @override
  String syncReviewRowSub(int count) {
    return 'À regarder : $count';
  }

  @override
  String get syncReviewIntro =>
      'Deux de vos appareils ont modifié le même enregistrement, ou cet appareil n’a pas pu lire sa propre version. La version qui compte est en premier. L’autre reste ici et disparaît 30 jours après que vous l’avez vue.';

  @override
  String get syncReviewClock =>
      'Les horloges des appareils décident laquelle est la plus récente. Si l’une est fausse, la mauvaise version peut compter.';

  @override
  String get syncReviewSeenBefore => 'Déjà vues';

  @override
  String get syncReviewMore =>
      'Les deux versions diffèrent aussi par un élément non affiché ici, par exemple l’icône, la couleur ou le rythme.';

  @override
  String get syncReviewEmpty => 'Rien à regarder.';

  @override
  String get syncReviewCounts => 'Cette version compte';

  @override
  String get syncReviewOther => 'Cette version ne compte pas';

  @override
  String get syncReviewThisDevice => 'Cet appareil';

  @override
  String get syncReviewOtherDevice => 'Autre appareil';

  @override
  String get syncReviewDeleted => 'Supprimé';

  @override
  String get syncReviewSeen => 'J’ai vu';

  @override
  String syncReviewDropped(int count) {
    return 'Anciennes versions disparues parce que la liste était pleine : $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return 'Enregistrés avec une version plus récente de LifeOS : $count. Mettez l’app à jour pour les voir.';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return 'Illisibles : $count. Ils restent sur le serveur ; nous réessaierons.';
  }

  @override
  String get syncRefusedNotYours =>
      'Des entrées d’un autre compte n’ont pas été affichées.';

  @override
  String get syncUpdateAppSnack =>
      'Synchronisation terminée. Certains enregistrements demandent une version plus récente de LifeOS : mettez l’app à jour.';

  @override
  String get settingsRowExportTitle => 'Exporter';

  @override
  String get settingsRowExportSub => 'Télécharger en JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Rapport médical (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Partager un résumé clair de vos données de santé';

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
      'Le PDF est généré en anglais pour faciliter le partage avec les professionnels de santé. Rien ne quitte votre appareil sans votre décision de le partager.';

  @override
  String get doctorReportGenerate => 'Générer et partager';

  @override
  String get settingsRowBackupTitle => 'Sauvegarde';

  @override
  String get settingsRowBackupSub => 'Sauvegarde locale partielle';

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
      'Journaux de l’app, rapports de plantage';

  @override
  String get settingsRowHealthLogsTitle => 'Journaux de l’app';

  @override
  String get settingsRowHealthLogsSub => 'Journal technique détaillé de l’app';

  @override
  String get settingsRowPrivacyTitle => 'Confidentialité';

  @override
  String get settingsRowPrivacySub =>
      'Contrôle des données et rapports de plantage facultatifs';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get settingsRowPrivacyPolicySub =>
      'Utilisation des données, RGPD, KVKK';

  @override
  String get settingsRowTermsTitle => 'Conditions d’utilisation';

  @override
  String get settingsRowTermsSub =>
      'Conditions de service, règles d’abonnement';

  @override
  String get settingsSectionAccountActions => 'ACTIONS DU COMPTE';

  @override
  String get settingsRowDeleteAccountTitle =>
      'Supprimer définitivement mon compte';

  @override
  String get settingsRowDeleteAccountSub =>
      'Demande la suppression en ligne et efface les données de ce compte sur cet appareil.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Système d’exploitation personnel, utilisable d’abord hors ligne.';

  @override
  String get settingsDeleteDialogTitle => 'Supprimer le compte';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'Si vous supprimez votre compte, voici ce qui se passe :';

  @override
  String get settingsDeleteDialogBulletData =>
      '• L’app demande à notre serveur de supprimer votre compte en ligne et vos données synchronisées. Ce n\'est qu\'après la confirmation de la suppression par le serveur qu\'elle efface les données de ce compte sur cet appareil ; l\'espace invité et les autres comptes de ce téléphone restent. Si personne d\'autre n\'a de données sur le téléphone, tout ce qu\'il contient est effacé et l\'application redémarre à la configuration. Si l\'application ne peut pas le vérifier, elle n\'efface que les données de ce compte. Les fichiers d\'anciennes versions de l\'application qui n\'appartiennent à aucun compte restent tant que quelqu\'un d\'autre utilise le téléphone. Si la suppression échoue ou ne peut pas être confirmée, aucune donnée n’est effacée sur cet appareil (les clés que vous avez saisies vous-même pour des services de données externes sont retirées d’abord) ; vous verrez ce qui reste et pourrez réessayer.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Si vous avez un abonnement actif, vous devez aussi le résilier séparément dans l’App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Cette action est irréversible.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Pour confirmer, saisissez « DELETE » ci-dessous :';

  @override
  String get settingsCancelButton => 'Annuler';

  @override
  String get settingsDeleteAccountButton => 'Supprimer mon compte';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'Suppression du compte en ligne non confirmée';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'Les données de cet appareil ont été effacées. Nous n’avons pas pu confirmer la suppression de votre compte en ligne et de vos données cloud ; ils peuvent encore exister. Reconnectez-vous pour demander leur suppression ou contactez l’assistance aux coordonnées indiquées dans la politique de confidentialité.';

  @override
  String get settingsAccountDeletedSnack =>
      'Votre compte a été supprimé. Déconnexion…';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Impossible de supprimer le compte : $error';
  }

  @override
  String get settingsDialogDismissButton => 'Ignorer';

  @override
  String get settingsDialogConfirmButton => 'OK';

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
  String get settingsDomainEducation => 'Études';

  @override
  String get settingsMemoryHero => 'Ce que l’IA retient.';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count INFORMATIONS ENREGISTRÉES',
      one: '$count INFORMATION ENREGISTRÉE',
    );
    return '$_temp0';
  }

  @override
  String get settingsMemoryComposerHint => 'Ajouter une information…';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'Nous n’avons pas pu confirmer l’enregistrement. Votre saisie a été conservée.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'Nous n’avons pas pu confirmer la suppression.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Je conserverai votre texte tel quel, sans catégorie.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Toutes · $count';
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
    return 'Études · $count';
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
      'Voici vos notes enregistrées. Vous pouvez en ajouter ou en supprimer ici.';

  @override
  String get settingsMemoryCategoriesTitle =>
      'Ce que la mémoire peut apprendre';

  @override
  String get settingsMemoryCategoriesSub =>
      'Appris à partir de vos entrées confirmées. Désactiver une catégorie supprime ce qui en a été appris.';

  @override
  String get settingsMemoryCategoryRelationships => 'Relations';

  @override
  String get settingsMemoryLearning => 'Apprendre de mes entrées';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Pas encore répondu : rien n\'en est appris tant que vous ne l\'activez pas.';

  @override
  String get settingsMemoryReset => 'Réinitialiser la mémoire';

  @override
  String get settingsMemoryResetConfirm =>
      'Tout oublier ? Les tendances apprises ne reviendront pas d’elles-mêmes.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Appris de vos entrées · supprimé si ces entrées sont supprimées';

  @override
  String get mentorNoticeTitle => 'Votre mentor';

  @override
  String get mentorNoticeBody =>
      'Il y a une observation tirée de vos entrées. Ouvrez l’app et regardez sous « Observations ».';

  @override
  String get settingsMentorNoticeTitle => 'Note du mentor';

  @override
  String get settingsMentorNoticeSub =>
      'Une courte note quand il y a une observation tirée de vos entrées confirmées. Vous lisez l’observation et sa source dans l’app. Rien n’est envoyé sans base. Si vous avez choisi « Quotidienne » et que vous avez un rappel de routine, elle arrive dans ce rappel plutôt qu’à part.';

  @override
  String get settingsMentorNoticeDaily => 'Quotidienne';

  @override
  String get settingsMentorNoticeWeekly => 'Hebdomadaire';

  @override
  String get settingsMentorNoticeOff => 'Désactivée';

  @override
  String get mentorAskSectionLabel => 'INTERROGEZ VOS ENTRÉES';

  @override
  String get mentorAskHelper =>
      'Les réponses viennent uniquement des entrées confirmées, avec la source en dessous. Fonctionne hors ligne.';

  @override
  String get mentorAskHint => 'ex. : comment va mon sommeil ?';

  @override
  String get mentorAskButton => 'Demander';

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
      other: '$recentDays jours',
      one: '$recentDays jour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays jours',
      one: '$baselineDays jour',
    );
    return '$label : $recent en moyenne sur les 7 derniers jours ($_temp0), $baseline sur les 30 jours précédents ($_temp1).';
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
      other: '$recentDays jours',
      one: '$recentDays jour',
    );
    return '$label : $recent en moyenne sur les 7 derniers jours ($_temp0) ; rien d\'antérieur pour comparer.';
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
      other: '$baselineDays jours',
      one: '$baselineDays jour',
    );
    return '$label : aucune entrée sur les 7 derniers jours ; $baseline en moyenne sur les 30 jours précédents ($_temp0).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label : aucune entrée sur les 37 derniers jours.';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'Source : $_temp0 de vos entrées. Une tendance n’est pas une cause.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'Je n’ai pas pu relier cette question à vos entrées. Vous avez des entrées pour : $list.';
  }

  @override
  String get mentorAnswerNoRecords =>
      'Aucune entrée pour répondre pour l\'instant.';

  @override
  String get peopleSuggestLabel => 'Lier à une fiche de personne (facultatif)';

  @override
  String get peopleTitle => 'Personnes';

  @override
  String get peopleSettingsSub =>
      'Fiches de personnes, uniquement sur cet appareil';

  @override
  String get peopleIntro =>
      'Quand vous écrivez sur quelqu’un, vous pouvez le lier à une fiche sur l’écran de confirmation. Les fiches restent sur cet appareil et ne sont jamais envoyées.';

  @override
  String get peopleEmpty => 'Aucune fiche de personne pour l\'instant.';

  @override
  String get peopleOff =>
      'Les relations sont désactivées dans les réglages de mémoire : les fiches sont masquées et aucun nom n\'est suggéré.';

  @override
  String peopleMentionCount(int count) {
    return 'Mentions : $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Dernière : $date';
  }

  @override
  String get peopleDeleteTitle => 'Supprimer cette fiche ?';

  @override
  String get peopleDeleteBody =>
      'La fiche et ses liens sont supprimés. Vos notes restent.';

  @override
  String get relatedRecordsTitle => 'Entrées liées';

  @override
  String onThisDayTitle(String date) {
    return 'IL Y A UN AN AUJOURD\'HUI · $date';
  }

  @override
  String get onThisDaySource =>
      'Source : vos entrées confirmées de ce jour-là.';

  @override
  String get onThisDayShowFeelings =>
      'Montrer comment je me sentais ce jour-là';

  @override
  String memoryAddedLine(String sentence) {
    return 'Ajouté à la mémoire : $sentence';
  }

  @override
  String get memoryAddedUndo => 'Annuler';

  @override
  String memoryProposalLine(String sentence) {
    return 'Garder en mémoire ? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Garder';

  @override
  String get memoryProposalNo => 'Non';

  @override
  String get memoryFactPending =>
      'Proposé, pas en mémoire tant que vous ne le gardez pas';

  @override
  String get memoryFactUnsupported =>
      'Les chiffres ne le confirment plus · non utilisé';

  @override
  String get memoryFactKept =>
      'Appris de vos entrées · en mémoire, vous pouvez l’effacer ici';

  @override
  String get memoryChatKnowsNothing => 'Je n’ai encore rien appris sur vous.';

  @override
  String get memoryChatKnows => 'Voici ce que je sais de vous :';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'Oublier ceci ? « $fact »';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return 'Remplacer « $fact » par « $words » ?';
  }

  @override
  String get memoryChatChoose =>
      'Plusieurs éléments correspondent. Lequel voulez-vous dire ?';

  @override
  String get memoryChatDone =>
      'C\'est fait. La modification apparaît dans l\'écran de mémoire.';

  @override
  String get memoryChatNotFound =>
      'Rien de ce que je sais ne correspond à ces mots. Rien n\'a changé.';

  @override
  String get memoryChatFailed => 'Impossible d\'enregistrer. Rien n\'a changé.';

  @override
  String get memoryChatUnchanged => 'D\'accord, rien n\'a changé.';

  @override
  String get memoryChatForget => 'Oublier';

  @override
  String get memoryChatChange => 'Modifier';

  @override
  String get settingsMentorSaveButton => 'Choisir un style';

  @override
  String get settingsMentorSectionLabel => 'PERSONNALITÉ DU MENTOR';

  @override
  String get settingsMentorIntroQuote =>
      'Choisissez un ton. Les exemples ci-dessous présentent chaque style.';

  @override
  String get settingsMentorPersonaCalmName => 'Coach calme';

  @override
  String get settingsMentorPersonaToughName => 'Coach exigeant';

  @override
  String get settingsMentorPersonaStoicName => 'Sage stoïcien';

  @override
  String get settingsMentorFooter =>
      'Appuyez sur un style pour le choisir. Vous pouvez modifier votre choix ici.';

  @override
  String get settingsProfileAppBarTitle => 'Profil';

  @override
  String get settingsProfileSectionPersonal => 'Informations personnelles';

  @override
  String get settingsProfileFieldFullName => 'Nom complet';

  @override
  String get settingsProfileFieldEmail => 'Adresse e-mail';

  @override
  String get settingsProfileFieldBirthDate => 'Date de naissance';

  @override
  String get settingsProfileFieldGender => 'Genre';

  @override
  String get settingsProfileFieldHeight => 'Taille (cm)';

  @override
  String get settingsProfileFieldWeight => 'Poids (kg)';

  @override
  String get settingsProfileGenderMale => 'Homme';

  @override
  String get settingsProfileGenderFemale => 'Femme';

  @override
  String get settingsProfileGenderOther => 'Autre';

  @override
  String get settingsProfileFieldBloodType => 'Groupe sanguin';

  @override
  String get settingsProfileFieldChronicDiseases => 'Affections chroniques';

  @override
  String get settingsProfileFieldAllergies => 'Allergies';

  @override
  String get settingsProfileAllergiesHint => 'Séparez par des virgules';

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
  String get todayDomainEducation => 'Études';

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
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$_temp0';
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
  String get todayJournalHint => 'Qu’avez-vous en tête aujourd’hui ?';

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
  String get todayTabToday => 'Aujourd’hui';

  @override
  String get todayTabAreas => 'Découvrir';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count domaines',
      one: '$count domaine',
    );
    return '$_temp0';
  }

  @override
  String get discoverAskInChat => 'Demander dans le chat';

  @override
  String get discoverNotMedical => 'Ceci n\'est pas un avis médical.';

  @override
  String get discoverNotInvestment =>
      'Ceci n\'est pas un conseil en investissement.';

  @override
  String get discoverLensesTitle => 'Angles de découverte';

  @override
  String get discoverLensEducationWorkTitle => 'Éducation et travail';

  @override
  String get discoverLensLifeQuestion =>
      'Objectifs, routines, dates importantes';

  @override
  String get discoverLensFinanceQuestion =>
      'Où va l\'argent dans les 30 prochains jours ?';

  @override
  String get discoverLensHealthQuestion =>
      'Uniquement les signaux de santé activés';

  @override
  String get discoverLensEducationWorkQuestion =>
      'Plan de concentration et d\'apprentissage';

  @override
  String get discoverLensAssetsQuestion => 'Garanties, polices et entretien';

  @override
  String get todayTabInsights => 'Observations';

  @override
  String get todayTabMe => 'Moi';

  @override
  String get todayHowComputedHeader => 'MODE DE CALCUL';

  @override
  String get todaySleepTitle => 'Sommeil';

  @override
  String get todaySleepManualEntryHeader => 'SAISIE MANUELLE DU SOMMEIL';

  @override
  String get todaySleepBedtime => 'Heure du coucher';

  @override
  String get todaySleepWaketime => 'Heure du réveil';

  @override
  String get todaySleepSol => 'Latence d’endormissement (SOL)';

  @override
  String get todaySleepWaso => 'Éveils nocturnes (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count min';
  }

  @override
  String get todaySleepSave => 'Enregistrer le sommeil';

  @override
  String get todaySaved => 'Enregistré';

  @override
  String get todaySectionLast7Days => '7 DERNIERS JOURS';

  @override
  String get todayStressTitle => 'Stress';

  @override
  String get todayStressFactorBreakdownHeader => 'DÉTAIL DES FACTEURS';

  @override
  String get todayStressManualInputsHeader => 'SAISIES MANUELLES (FACULTATIF)';

  @override
  String get todayStressInputRmssd => 'VFC RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'FC au repos (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0–100)';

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
  String get todayDietFoodNameHint => 'Nom de l’aliment';

  @override
  String get todayAddButton => 'Ajouter';

  @override
  String get todayHydrationGoalTitle => 'Objectif d’hydratation quotidien';

  @override
  String get todayHydrationTitle => 'Hydratation';

  @override
  String get todaySectionQuickAddShort => 'AJOUT RAPIDE';

  @override
  String get todayHydrationCustomMlHint => 'Quantité personnalisée en ml';

  @override
  String get todayHydrationTodaysLogHeader => 'JOURNAL DU JOUR';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '1 enregistrement',
      zero: '0 enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'Aucun enregistrement pour le moment.';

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
    return 'OUBLIÉS AUJOURD’HUI ($count)';
  }

  @override
  String get todayMedsTaken => 'Pris';

  @override
  String get todayMedsTapToTake => 'Appuyer pour prendre';

  @override
  String get todayMoodTitle => 'Suivi de l’humeur';

  @override
  String get todayMoodEnergyLevel => 'Niveau d’énergie';

  @override
  String get todayMoodAnxietyLevel => 'Niveau d’anxiété';

  @override
  String get todayMoodEmotionsHeader => 'ÉMOTIONS';

  @override
  String get todayMoodStressTriggersHeader => 'DÉCLENCHEURS DU STRESS';

  @override
  String get todayMoodGratitudeHeader =>
      'POUR QUOI ÉPROUVEZ-VOUS DE LA GRATITUDE AUJOURD’HUI ?';

  @override
  String get todayMoodGratitudeHint => 'Votre note de gratitude…';

  @override
  String get todayMoodJournalNoteHeader => 'NOTE DE JOURNAL';

  @override
  String get todayMoodJournalNoteHint => 'Comment s’est passée votre journée…';

  @override
  String get todayMoodSelectorHeader =>
      'COMMENT VOUS SENTEZ-VOUS AUJOURD’HUI ?';

  @override
  String get todayMoodLabelVeryBad => 'Très mal';

  @override
  String get todayMoodLabelBad => 'Mal';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'Bien';

  @override
  String get todayMoodLabelVeryGood => 'Très bien';

  @override
  String get todayMoodSavedSnack => 'Votre humeur a été enregistrée';

  @override
  String get todaySaveButton => 'Enregistrer';

  @override
  String get todayCardioTitle => 'Cardio';

  @override
  String get todayCardioCustomMinutesHint => 'Durée personnalisée en minutes';

  @override
  String get todaySaveButtonAlt => 'Enregistrer';

  @override
  String get todayWorkoutTitle => 'Entraînement';

  @override
  String get todayWorkoutRestDay => 'Jour de repos — pas d’entraînement.';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total séries terminées',
      one: '$total série terminée',
    );
    return '$done/$_temp0';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Série $number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count répétitions',
      one: '$count répétition',
    );
    return '$_temp0';
  }

  @override
  String get todayStretchTitle => 'Étirements et mobilité';

  @override
  String get todayLifestyleTitle => 'Journal de mode de vie';

  @override
  String get todayLifestyleCaffeine => 'Caféine';

  @override
  String get todayLifestyleCaffeineSub => 'tasses aujourd’hui';

  @override
  String get todayLifestyleAlcohol => 'Alcool';

  @override
  String get todayLifestyleAlcoholSub => 'unités aujourd’hui';

  @override
  String get todayLifestyleScreenTime => 'Temps d’écran';

  @override
  String get todayLifestyleOutdoorTime => 'Temps dehors';

  @override
  String get todayLifestyleSocial => 'Interactions sociales';

  @override
  String get todayLifestyleSocialSub => 'liens significatifs';

  @override
  String get todayLifestyleStressLevel => 'Niveau de stress';

  @override
  String get todayLifestyleStressCalm => 'Calme';

  @override
  String get todayLifestyleStressMax => 'Max.';

  @override
  String get todayLifestyleNotes => 'Notes';

  @override
  String get todayLifestyleNotesHint => 'Un fait marquant aujourd’hui…';

  @override
  String get todayLifestyleSave => 'Enregistrer le journal';

  @override
  String get todayLifestyleSavedSnack => 'Journal de mode de vie enregistré';

  @override
  String authResetLinkSent(Object email) {
    return 'Si un compte utilise $email, un lien de réinitialisation est en route.';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Valeur ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Études · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent % · plafond dépassé';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other:
          '$habitCount habitudes actives · série de $streak jours avec des entrées',
      one: '1 habitude active · série de $streak jours avec des entrées',
      zero: '0 habitude active · série de $streak jours avec des entrées',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total terminées aujourd’hui';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semaines restantes',
      one: '$weeks semaine restante',
    );
    return '$_temp0';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Priorité $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Voulez-vous vraiment supprimer l’objectif « $title » ?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · cycle $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'Cycle $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '« À votre rythme actuel — investissement programmé trimestriel et 38 % d’épargne — vous atteignez l’indépendance à $age ans. »';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years ans',
      one: '$years an',
    );
    return 'dans $_temp0 · taux de retrait prudent de 4 %';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'Programme $title commencé';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Vie · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragraphes restent inchangés',
      one: '$count paragraphe reste inchangé',
    );
    return '« Vous l’avez écrit en décembre 2025 et relu 3 fois en 4 mois. $_temp0. »';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'ENTRÉES DU JOUR ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '$count enregistrement',
    );
    return '$value $unit • $_temp0';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '$count enregistrement',
    );
    return '$_temp0';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Valeur : $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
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
      other: '$total jours',
      one: '$total jour',
    );
    return 'Votre parcours « $programName » est terminé. Vous avez validé $completed/$_temp0 ($consistency % de régularité)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays jours',
      one: '$missedDays jour',
    );
    return ' · vous avez manqué $_temp0';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'La semaine $week est terminée et vous avez validé presque tous les jours ($days/7). Vous prenez le rythme de « $program » : souvenez-vous à quel point cela paraissait difficile auparavant. La semaine dernière, cela semblait peut-être encore loin ; cela devient maintenant une habitude. Ce rythme est formidable.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Vous avez franchi le pas $days jours sur 7 pendant la semaine $week. Le corps et l’esprit s’adaptent : vous dépassez la moitié, un rythme durable. Qu’avaient en commun les jours où vous avez tenu ? Essayez de préserver ce contexte la semaine prochaine.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 pour la semaine $week. Ce n’est pas rien : c’est mieux que zéro. Ne vous reprochez pas les jours manqués ; il s’agit d’un déclencheur absent ou d’une difficulté trop grande, pas de paresse. Réduisez une étape : essayez par exemple 3 minutes au lieu de 10. Reprenez la semaine prochaine.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'La semaine $week est terminée. Cela n’a pas encore pris, et ce n’est pas grave. Au début, la plupart des personnes tombent, se relèvent et réessaient. Le programme ne vous impose rien : vous pouvez repartir du jour 1 quand vous le souhaitez. Qu’a-t-il manqué cette semaine ? Ajustez cela, puis revenez au programme.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Tous les jours à $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$name · $_temp0 fois au cours des 30 derniers jours';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines validées',
      one: '$count routine validée',
    );
    return '✓ $_temp0 depuis les données de santé.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ « $name » terminé pour aujourd’hui';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total routines enregistrées',
      one: '$total routine enregistrée',
    );
    return '$_temp0';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · à partir d’un modèle ou de zéro';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown affichées';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '« $name » sera supprimé. Cette action est irréversible.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Rappel à $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ « $name » mis à jour';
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
    return 'Objectif : $target · qu’avez-vous fait aujourd’hui ?';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles conçus par des experts',
      one: '$count modèle conçu par des experts',
    );
    return '$_temp0 · choisir → personnaliser → utiliser';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles',
      one: '$count modèle',
    );
    return '$_temp0';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes',
      one: '$count étape',
    );
    return '$_temp0';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Modèle';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$_temp0';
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
      '« Une adresse e-mail et un mot de passe sont nécessaires. »';

  @override
  String get authErrorPasswordPolicy =>
      '« Le mot de passe ne respecte pas les exigences de sécurité. »';

  @override
  String get authConfirmEmailNotice =>
      '« Vérifiez vos e-mails et confirmez votre compte. »';

  @override
  String get authErrorCredentialsMismatch =>
      '« L’adresse e-mail ou le mot de passe est incorrect. Réessayer ? »';

  @override
  String get authForgotPasswordTitle => 'Réinitialiser le mot de passe';

  @override
  String get authForgotPasswordBody =>
      'Un lien de réinitialisation sera envoyé à votre adresse e-mail.';

  @override
  String get authEmailHint => 'Adresse e-mail';

  @override
  String get authCancel => 'Annuler';

  @override
  String get authSend => 'Envoyer';

  @override
  String get authErrorValidEmailRequired =>
      '« Une adresse e-mail valide est nécessaire. »';

  @override
  String get authWelcomeTitle => 'Bienvenue dans\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '« Vos données vous appartiennent. »';

  @override
  String get authEmailLabel => 'E-MAIL';

  @override
  String get authEmailSampleHint => 'nom@example.com';

  @override
  String get authPasswordLabel => 'MOT DE PASSE';

  @override
  String get authForgotPasswordLink => 'Mot de passe oublié';

  @override
  String get authPasswordMinHint => 'au moins 8 caractères';

  @override
  String get authPasswordRuleMinLength => 'Au moins 8 caractères';

  @override
  String get authPasswordRuleUppercase => 'Au moins 1 lettre majuscule';

  @override
  String get authPasswordRuleLowercase => 'Au moins 1 lettre minuscule';

  @override
  String get authPasswordRuleDigit => 'Au moins 1 chiffre';

  @override
  String get authPasswordRuleSpecial =>
      'Au moins 1 caractère spécial (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Un compte existe peut-être déjà avec cet e-mail. Essayez de vous connecter ou de réinitialiser votre mot de passe.';

  @override
  String get authErrorLabel => 'ERREUR';

  @override
  String get authCreateAccount => 'Créer un compte';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authLegalPrefix => 'En continuant, vous acceptez les ';

  @override
  String get authTermsOfUse => 'Conditions d’utilisation';

  @override
  String get authLegalAnd => ' et la ';

  @override
  String get authPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Se connecter';

  @override
  String get authSignUpTab => 'S’inscrire';

  @override
  String get routinesDeleteConfirmTitle => 'Supprimer la routine ?';

  @override
  String get routinesDeleteCancel => 'Annuler';

  @override
  String get routinesDeleteConfirmButton => 'Supprimer';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ « $name » terminé aujourd’hui';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '« $name » supprimé';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ « $name » terminé';
  }

  @override
  String get routineReminderChannelName => 'Rappels de routines';

  @override
  String get routineReminderChannelDesc => 'Rappels quotidiens de vos routines';

  @override
  String get routineReminderTitle => 'C’est l’heure d’une routine';

  @override
  String get routineReminderBodyCalm =>
      'Un petit rappel : votre routine vous attend, dès que vous serez prêt.';

  @override
  String get routineReminderBodyTough =>
      'Pas d’excuses. Réalisez votre routine du jour, maintenant.';

  @override
  String get routineReminderBodyStoic =>
      'Cette routine est à votre portée. Prenez-en soin.';

  @override
  String get routineReminderActionDone => 'Terminé';

  @override
  String get logEditTopBarLabel => 'Saisie · Modifier';

  @override
  String get logEditTitle => 'Point quotidien';

  @override
  String get logEditSearchHint => 'Rechercher une catégorie';

  @override
  String get logEditNoValueYet => 'Aucune valeur pour le moment';

  @override
  String get logEditNoRecordsYet => 'Aucun enregistrement pour le moment';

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
      'DERNIÈRE MESURE · CE MATIN À 07:14';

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
  String get financeSubsRoleTagFinance => 'FINANCES';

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
  String get onboardingFlowBuilding => 'Construction…';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Qui souhaitez-vous devenir ?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Décrivez la personne que vous aspirez à devenir.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'Ex. : une personne créative, disciplinée et financièrement indépendante, qui vit selon ses propres choix.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'ÉTIQUETTES D’IDENTITÉ';

  @override
  String get onboardingFlowLifeDomainTitle => 'Priorités de vie';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Évaluez l’importance de chaque domaine dans votre vie (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Santé';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finances';

  @override
  String get onboardingFlowLifeDomainEducation => 'Études';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Relations';

  @override
  String get onboardingFlowLifeDomainMindset => 'État d’esprit';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Indépendance';

  @override
  String get onboardingFlowLifeVisionTitle => 'Vision à long terme';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Ajoutez des objectifs à différents horizons.';

  @override
  String get onboardingFlowLifeAddGoal => 'Ajouter un objectif';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Horizon';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Titre';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Cible mesurable';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'Ex. : 100 000 \$ de patrimoine net';

  @override
  String get onboardingFlowCancel => 'Annuler';

  @override
  String get onboardingFlowAdd => 'Ajouter';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Orientation stratégique';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'Qu’est-ce qui guide vos décisions cette année ?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel =>
      'PRIORITÉ PRINCIPALE CETTE ANNÉE';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'Ex. : construire mon indépendance financière grâce à ma start-up';

  @override
  String get onboardingFlowLifeChangeLabel => 'CE QUI DOIT CHANGER';

  @override
  String get onboardingFlowLifeChangeHint =>
      'Ex. : arrêter de remettre mes séances de travail approfondi à plus tard';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Règle d’alignement';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Quand une journée doit-elle compter comme alignée avec vos objectifs ?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Accomplir au moins 1 tâche essentielle';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Enregistrer au moins 3 heures productives';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Suivre ma routine quotidienne';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Règle personnalisée';

  @override
  String get onboardingFlowLifeFinishButton =>
      'Terminer la configuration de vie';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Configuration des études';

  @override
  String get onboardingFlowEducationFocusTitle => 'Priorité actuelle';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Quel est actuellement votre principal objectif d’études ou de carrière ?';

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
  String get onboardingFlowEducationInterestTagsLabel => 'Centres d’intérêt';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Objectif hebdomadaire';

  @override
  String get onboardingFlowEducationItemsTitle => 'Sujets d’étude';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Ajoutez les cours, livres ou projets sur lesquels vous travaillez actuellement.';

  @override
  String get onboardingFlowEducationAddItem => 'Ajouter un sujet';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'Ex. : calcul différentiel 101, formation intensive Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Disponibilités hebdomadaires';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'Quels jours pouvez-vous étudier ?';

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
      'Créateur d’emploi du temps';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Nous avons réparti vos minutes hebdomadaires à parts égales. Ajustez si nécessaire.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Aucun emploi du temps créé.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Vérifier et créer';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Votre espace d’apprentissage est prêt.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Priorité';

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
  String get templatesScratchRoutine => 'Routine personnalisée';

  @override
  String get templatesReadyHeading => 'Modèles prêts à l’emploi';

  @override
  String get templatesRecommendCta =>
      'Vous ne savez pas par où commencer ? Laissez-moi vous proposer un point de départ fondé sur des travaux scientifiques.';

  @override
  String get templatesSearchHint => 'Rechercher des modèles…';

  @override
  String get templatesDomainAll => 'Tout';

  @override
  String get templatesNoMatch => 'Aucun modèle correspondant';

  @override
  String get templatesNotFoundTitle => 'Modèle introuvable';

  @override
  String get templatesNotFoundHeading => 'Ce modèle n’existe pas';

  @override
  String templatesIdLabel(Object id) {
    return 'ID : $id';
  }

  @override
  String get templatesSectionDescription => 'DESCRIPTION';

  @override
  String get templatesSectionWhy => 'POURQUOI CE CHOIX ?';

  @override
  String get templatesSectionContents => 'CONTENU';

  @override
  String get templatesSectionEvidence => 'FONDEMENT SCIENTIFIQUE';

  @override
  String get templatesUseCta => 'Utiliser ce modèle';

  @override
  String get templatesCustomizeFirst => 'Personnaliser d’abord';

  @override
  String get templatesStartStepByStep => 'Commencer étape par étape';

  @override
  String templatesAddedToList(Object title) {
    return '✓ « $title » ajouté à votre liste de routines';
  }

  @override
  String get templatesPlayerTitle => 'Étape par étape';

  @override
  String get templatesNoSteps => 'Ce modèle ne comporte aucune étape';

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
  String get templatesFinishAddRoutine => 'Terminer et ajouter aux routines';

  @override
  String get templatesNextStep => 'Étape suivante';

  @override
  String get templatesUniversalTitle => 'Bibliothèque';

  @override
  String get templatesUniversalSearchHint =>
      'Rechercher des modèles, bilans ou protocoles…';

  @override
  String get templatesUniversalEmptyCategory =>
      'Aucun contenu dans cette catégorie';

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String get categoriesArchive => 'Archives';

  @override
  String get categoriesEmptyTitle => 'Aucune catégorie pour le moment';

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
  String get categoriesInactive => 'Inactif';

  @override
  String get categoriesBuiltIn => 'Intégré';

  @override
  String get categoriesUnarchived => 'Catégorie désarchivée';

  @override
  String get categoriesArchived => 'Catégorie archivée';

  @override
  String get categoriesActionFailed => 'Échec de l’action';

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
  String get categoriesTypeNumeric => 'Numérique (kg, min, ₺, nombre)';

  @override
  String get categoriesTypeText => 'Texte';

  @override
  String get categoriesTypeScale => 'Échelle (1–10, 0–5)';

  @override
  String get categoriesFieldUnit => 'Unité';

  @override
  String get categoriesFieldMin => 'Min.';

  @override
  String get categoriesFieldMax => 'Max.';

  @override
  String get categoriesFieldColor => 'Couleur';

  @override
  String get categoriesFieldIcon => 'Icône';

  @override
  String get categoriesCancel => 'Annuler';

  @override
  String get categoriesCreate => 'Créer';

  @override
  String get categoriesNameRequired => 'Le nom est obligatoire';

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
  String get categoriesActive => 'Actif';

  @override
  String get categoriesSave => 'Enregistrer';

  @override
  String get categoriesSectionLogs => 'Entrées du journal';

  @override
  String get categoriesNoEntries => 'Aucune entrée pour le moment.';

  @override
  String get categoriesSectionPlans => 'Plans';

  @override
  String get categoriesAddPlan => 'Ajouter un plan';

  @override
  String get categoriesNoPlans => 'Aucun plan pour le moment.';

  @override
  String get categoriesYes => 'Oui';

  @override
  String get categoriesNo => 'Non';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Source : $source';
  }

  @override
  String get categoriesFilterAll => 'Tout';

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
  String get categoriesFilterRecent => 'Récent';

  @override
  String get categoriesFilter7d => '7 j';

  @override
  String get categoriesFilter30d => '30 j';

  @override
  String get categoriesFilter90d => '90 j';

  @override
  String get categoriesSummaryCount => 'Entrées';

  @override
  String get categoriesSummaryTotal => 'Total';

  @override
  String get categoriesSummaryAvg => 'Moy.';

  @override
  String get categoriesNewEntry => 'Nouvelle entrée';

  @override
  String get categoriesEditEntry => 'Modifier l’entrée';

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
  String get onboardingStepActorTitle => 'La personne';

  @override
  String get onboardingStepActorSubtitle =>
      'Vos données biométriques constituent la base de chaque indicateur calculé par LifeOS.';

  @override
  String get onboardingGenderLabel => 'GENRE';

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
  String get onboardingStepEngineTitle => 'Le moteur';

  @override
  String get onboardingStepEngineSubtitle =>
      'Affections, médicaments et compléments en cours : pour adapter les conseils de l’IA avec prudence.';

  @override
  String get onboardingConditionsLabel => 'Affections médicales';

  @override
  String get onboardingConditionsHint => 'Ex. : asthme, hypertension';

  @override
  String get onboardingMedicationsLabel => 'Médicaments en cours';

  @override
  String get onboardingMedicationNamePlaceholder => 'Nom du médicament';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dose (ex. : 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'Fréquence (ex. : 1×/jour)';

  @override
  String get onboardingSupplementsLabel => 'Compléments';

  @override
  String get onboardingSupplementNamePlaceholder => 'Nom du complément';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Fréquence (ex. : chaque jour)';

  @override
  String get onboardingAllergiesLabel => 'Allergies';

  @override
  String get onboardingAllergiesHint => 'Ex. : arachides, pénicilline';

  @override
  String get onboardingStepMotionTitle => 'Le mouvement';

  @override
  String get onboardingStepMotionSubtitle =>
      'Définissez votre niveau d’activité et les jours où vous vous entraînez régulièrement.';

  @override
  String get onboardingActivityLevelLabel => 'NIVEAU D’ACTIVITÉ';

  @override
  String get onboardingActivitySedentary => 'Sédentaire';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Travail de bureau, principalement assis.';

  @override
  String get onboardingActivityLight => 'Légèrement actif';

  @override
  String get onboardingActivityLightDesc => '1 à 3 séances légères/semaine.';

  @override
  String get onboardingActivityModerate => 'Modérément actif';

  @override
  String get onboardingActivityModerateDesc =>
      '3 à 5 séances modérées/semaine.';

  @override
  String get onboardingActivityVery => 'Très actif';

  @override
  String get onboardingActivityVeryDesc =>
      '6 séances intenses ou plus/semaine.';

  @override
  String get onboardingActivitySuper => 'Extrêmement actif';

  @override
  String get onboardingActivitySuperDesc => 'Sportif / travail physique.';

  @override
  String get onboardingWorkoutDaysLabel => 'JOURS D’ENTRAÎNEMENT';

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
  String get onboardingStepRechargeTitle => 'La recharge';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Un sommeil de qualité est le fondement de tous les autres indicateurs.';

  @override
  String get onboardingSleepTargetLabel => 'Durée de sommeil cible';

  @override
  String get onboardingUnitHours => 'h';

  @override
  String get onboardingScheduleLabel => 'HORAIRES';

  @override
  String get onboardingBedtimeLabel => 'Heure du coucher';

  @override
  String get onboardingWakeUpLabel => 'Réveil';

  @override
  String get onboardingStepNorthStarTitle => 'Le cap';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Choisissez votre direction. Nous calculerons le reste.';

  @override
  String get onboardingGoalLose => 'Perdre';

  @override
  String get onboardingGoalLoseDesc =>
      'Déficit calorique durable en préservant la masse maigre.';

  @override
  String get onboardingGoalMaintain => 'Maintien';

  @override
  String get onboardingGoalMaintainDesc =>
      'Poids stable, priorité à la performance et à la récupération.';

  @override
  String get onboardingGoalGain => 'Prendre';

  @override
  String get onboardingGoalGainDesc =>
      'Surplus visant l’hypertrophie musculaire.';

  @override
  String get onboardingDailyFuelLabel => 'VOTRE ÉNERGIE QUOTIDIENNE';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'Métabolisme de base';

  @override
  String get onboardingTdeeLabel => 'Dépense énergétique totale';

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
  String get authErrorOffline =>
      'Vous êtes hors ligne. Vérifiez votre connexion et réessayez.';

  @override
  String get authErrorRateLimited =>
      'Trop de tentatives en peu de temps. Pour protéger les comptes, nous suspendons les nouveaux essais pendant quelques minutes. Vérifiez l\'adresse et le mot de passe, puis réessayez ; un e-mail demandé peut mettre jusqu\'à une heure.';

  @override
  String get authErrorRateLimitedMail =>
      'Trop d\'e-mails ont été demandés en peu de temps. Pour protéger les comptes, nous suspendons les nouvelles demandes un moment. Vérifiez votre boîte de réception et vos spams ; vous pourrez demander un nouvel e-mail plus tard, au plus tard dans une heure.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Confirmez votre adresse e-mail avant de vous connecter.';

  @override
  String get authErrorRecoveryExpired =>
      'Ce lien de réinitialisation a expiré ou a déjà été utilisé. Demandez un nouveau lien.';

  @override
  String get authErrorSessionExpired =>
      'Votre session a expiré. Reconnectez-vous.';

  @override
  String get authErrorSessionEnded =>
      'Vous avez été déconnecté. Vos données sont toujours sur ce téléphone. Connectez-vous au même compte pour les voir.';

  @override
  String get authErrorSessionChanged =>
      'Votre session a changé. Ouvrez un nouveau lien de réinitialisation pour continuer.';

  @override
  String get authErrorUnavailable =>
      'Nous n’avons pas pu terminer cette demande. Réessayez.';

  @override
  String get authErrorCaptchaFailed =>
      'La vérification de sécurité a échoué. Réessayez.';

  @override
  String get authCaptchaLabel => 'Vérification de sécurité';

  @override
  String get authCheckEmailTitle => 'Vérifiez vos e-mails';

  @override
  String authCheckEmailBody(Object email) {
    return 'Si $email peut servir à un nouveau compte, un lien de confirmation est en route. Ouvrez-le pour terminer la création de votre compte. Vous avez déjà un compte avec cette adresse ? Connectez-vous ou réinitialisez votre mot de passe.';
  }

  @override
  String get authCheckEmailResend => 'Renvoyer l’e-mail';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get authCheckEmailResent =>
      'Si cette adresse peut recevoir un lien, il est en route.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Confirmez d\'abord $email : ouvrez le lien de l\'e-mail que nous avons envoyé. S\'il n\'est pas arrivé ou a expiré, demandez-en un nouveau ci-dessous.';
  }

  @override
  String get authCheckEmailChange => 'Utiliser une autre adresse';

  @override
  String get authLinkWorking => 'Ouverture de votre lien…';

  @override
  String get authLinkSwitchTitle => 'Changer de compte ?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'Vous êtes connecté avec $email. Ce lien ouvre le compte auquel il a été envoyé et vous déconnecte sur ce téléphone. Ouvrez-le seulement si vous avez demandé cet e-mail.';
  }

  @override
  String get authLinkSwitchConfirm => 'Ouvrir le lien';

  @override
  String get authLinkConfirmedTitle => 'E-mail confirmé';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'Vous êtes connecté avec $email.';
  }

  @override
  String get authLinkFailedTitle => 'Ce lien n’a pas fonctionné';

  @override
  String get authLinkExpired =>
      'Il a expiré ou a déjà été utilisé. Si votre e-mail est déjà confirmé, connectez-vous simplement. Sinon, envoyez-vous un nouvel e-mail.';

  @override
  String get authLinkDamaged =>
      'Il est incomplet, endommagé ou ne vient pas de LifeOS. Ouvrez-le directement depuis notre e-mail ou envoyez-vous-en un nouveau.';

  @override
  String get authLinkSendConfirmation =>
      'Envoyer un nouvel e-mail de confirmation';

  @override
  String get authLinkSendReset =>
      'Envoyer un nouvel e-mail de réinitialisation';

  @override
  String authLinkSent(Object email) {
    return 'Si un compte en attente correspond à $email, un nouvel e-mail est en route.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'La connexion à un compte n’est pas disponible dans cette version. Vos données restent sur ce téléphone.';

  @override
  String get onb2HeroTitle => 'Une IA qui voit l’ensemble de votre vie.';

  @override
  String get onb2HeroTitleNoAi => 'Toute votre vie, en un seul endroit.';

  @override
  String get onb2HeroQuote =>
      'Saisie locale. Les saisies manuelles fonctionnent hors ligne.';

  @override
  String get onb2Proof1T => 'Données locales';

  @override
  String get onb2Proof1D =>
      'Conservez vos données quotidiennes sur votre appareil. La synchronisation cloud est facultative.';

  @override
  String get onb2Proof2T => 'Sans compte';

  @override
  String get onb2Proof2D => 'Sans e-mail. Utilisation complète dès le départ.';

  @override
  String get onb2Proof3T => 'L’IA avec votre accord';

  @override
  String get onb2Proof3D =>
      'Lorsque l’IA en ligne est disponible, vérifiez le texte exact et le fournisseur indiqué avant l’envoi.';

  @override
  String get onb2Disclaimer =>
      'LifeOS n’est pas une application médicale : elle ne pose pas de diagnostic et ne traite pas de maladie. Les tendances présentées sont des corrélations, pas des relations de causalité.';

  @override
  String get onb2DisclaimerAck => 'Compris';

  @override
  String get onb2Start => 'Commencer';

  @override
  String get onboardingPhoneEnough =>
      'Aucune montre connectée n’est nécessaire : LifeOS fonctionne entièrement avec les données du téléphone et vos saisies manuelles.';

  @override
  String get onboardingAhaExampleTag => 'EXEMPLE D’OBSERVATION';

  @override
  String get onboardingAhaExampleInsight =>
      'Les semaines où vous dormez moins de 6 heures, vos dépenses augmentent de 23 %.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS recherche des relations dans les données que vous choisissez de saisir. Cet exemple est illustratif, pas une prévision ; la détection d’une tendance dépend de données communes suffisantes et n’est pas garantie.';

  @override
  String get onb2IntentTitle => 'Que souhaitez-vous améliorer en priorité ?';

  @override
  String get onb2IntentSub =>
      'Choisissez un domaine : votre jumeau commencera ici. Vous pourrez toujours le modifier ensuite.';

  @override
  String get onb2IntentSleep => 'Mieux dormir';

  @override
  String get onb2IntentSleepD => 'Rythme et repos';

  @override
  String get onb2IntentEnergy => 'Plus d’énergie';

  @override
  String get onb2IntentEnergyD => 'Mouvement et nutrition';

  @override
  String get onb2IntentMoney => 'Maîtrise des finances';

  @override
  String get onb2IntentMoneyD => 'Budget et épargne';

  @override
  String get onb2IntentFocus => 'Concentration et apprentissage';

  @override
  String get onb2IntentFocusD => 'Travail approfondi';

  @override
  String get onb2IntentHabit => 'Régularité des habitudes';

  @override
  String get onb2IntentHabitD => 'Routine et série';

  @override
  String get onb2IntentBalance => 'Équilibre global';

  @override
  String get onb2IntentBalanceD => 'Un peu de tout';

  @override
  String get onb2SkipForNow => 'Passer pour le moment';

  @override
  String get onb2Continue => 'Continuer';

  @override
  String get onb2ContextTitle => 'Quelques questions simples.';

  @override
  String get onb2ContextSub =>
      'Les sujets plus personnels (traitements, biométrie) viendront plus tard, lors de la première utilisation de la fonction correspondante.';

  @override
  String get onb2BedtimeQ =>
      'À quelle heure vous couchez-vous habituellement ?';

  @override
  String get onb2BedBefore22 => 'Avant 22:00';

  @override
  String get onb2BedAfter01 => 'Après 01:00';

  @override
  String get onb2WakeQ => 'Objectif de réveil ?';

  @override
  String get onb2WakeVariable => 'variable';

  @override
  String get onb2SleepTargetLabel => 'Sommeil cible';

  @override
  String get onb2SkipStep => 'Passer';

  @override
  String get onb2TwinForming => 'Votre jumeau prend forme.';

  @override
  String get onb2TwinFormingSub =>
      'Un véritable point de départ se dessine à partir de vos choix.';

  @override
  String get onb2SeedRoutineSub => '3 étapes · chaque jour';

  @override
  String get onb2SeedTrackingT => 'Le suivi est prêt';

  @override
  String get onb2SeedTrackingD => 'Ajout rapide et saisies manuelles';

  @override
  String get onb2SeedInsightT => 'Premier objectif d’observation';

  @override
  String get onb2SeedInsightD =>
      'Votre première tendance avec 14 jours de données';

  @override
  String get onb2Ready => 'Prêt';

  @override
  String get onb2RoutineSleep => 'Retour au calme du soir';

  @override
  String get onb2RoutineEnergy => 'Routine d’énergie matinale';

  @override
  String get onb2RoutineMoney => 'Journal des dépenses du soir';

  @override
  String get onb2RoutineFocus => 'Créneau de concentration profonde';

  @override
  String get onb2RoutineHabit => 'Routine quotidienne de référence';

  @override
  String get onb2RoutineBalance => 'Routine d’équilibre du soir';

  @override
  String get onb2FirstTouchTitle => 'Un geste pour aujourd’hui.';

  @override
  String get onb2FirstTouchSub =>
      'Enregistrez votre eau : c’est ici que votre jumeau commence à apprendre.';

  @override
  String get onb2WaterCup => 'Un verre d’eau';

  @override
  String get onb2WaterHint =>
      'Remplissez au fil de vos verres · objectif 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'La quantité choisie est enregistrée lorsque vous appuyez sur Continuer.';

  @override
  String get onb2WaterRecorded =>
      'Cette quantité a été enregistrée. Continuer ne l’ajoutera pas à nouveau.';

  @override
  String get onb2DoLater => 'Je le ferai plus tard';

  @override
  String get onb2NotifTitle => 'Un rappel pour votre routine du soir ?';

  @override
  String get onb2NotifSub =>
      'Avec le ton de votre mentor, au maximum 1 par jour. Désactivez-le à tout moment.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifFootnote =>
      'Aucun envoi intempestif. Un rappel discret, uniquement à l’heure de votre routine.';

  @override
  String get privacyHookPermissionMicro =>
      'Les rappels sont programmés sur votre appareil ; aucune information à leur sujet n’en sort.';

  @override
  String get onb2NotifDecline => 'Pas maintenant';

  @override
  String get onb2NotifAccept => 'Me rappeler';

  @override
  String get onb2PaywallTitle => 'Une seule application pour les trois ?';

  @override
  String get onb2PaywallSub =>
      'Santé, finances et apprentissage au même endroit. Commencez avec l’offre gratuite et découvrez les options Premium.';

  @override
  String get onb2FreeFeatures =>
      '5 domaines · ajout rapide · résumé hebdomadaire · 5 routines actives';

  @override
  String get onb2ProFeatures =>
      'Plus de routines · IA en ligne facultative lorsqu’elle est disponible, avec accord sur le texte de chaque demande · tendances croisées · résumés mensuels';

  @override
  String get onb2ProFeaturesNoAi =>
      'Plus de routines · tendances croisées · résumés mensuels';

  @override
  String get onb2ContinueFree => 'Continuer gratuitement';

  @override
  String get onb2TryPro => 'Découvrir Premium';

  @override
  String get todayNowKickerRoutine => 'MAINTENANT · ROUTINE';

  @override
  String get todayNowKickerBreak => 'MAINTENANT · RESPIREZ';

  @override
  String get todayNowKickerEvening => 'MAINTENANT · FIN DE JOURNÉE';

  @override
  String get todayNowMoodSub => 'point de mi-journée · 10 secondes';

  @override
  String get todayNowEveningTitle => 'Racontez votre journée en 5 minutes.';

  @override
  String get todayNowEveningSub => 'Z-Report · voix ou texte';

  @override
  String get todayNowStartZ => 'Démarrer Z-Report';

  @override
  String get todayNowTomorrow => 'Demain';

  @override
  String get todayNowComplete => 'Terminer';

  @override
  String get todayNowSnooze => 'Plus tard';

  @override
  String get todayNowAllDone =>
      'Tout est terminé pour aujourd’hui : observez simplement le rythme.';

  @override
  String get todayNowTodayTag => 'aujourd’hui';

  @override
  String get todaySectionPulse => 'Pouls des domaines';

  @override
  String get todayArchiveRow => 'Archives — jours passés';

  @override
  String get pw2Hero => 'Santé, finances et apprentissage — un seul jumeau.';

  @override
  String get pw2HeroSub =>
      'L’offre gratuite reste disponible. Premium ajoute des fonctions d’analyse et de connexion.';

  @override
  String get pw2TableTitle => 'Comparaison transparente';

  @override
  String get pw2RowDomains => 'Suivi de base dans 5 domaines';

  @override
  String get pw2RowQuickAdd => 'Ajout rapide';

  @override
  String get pw2RowWeekly => 'Résumé hebdomadaire';

  @override
  String get pw2RowRoutines => 'Routines actives';

  @override
  String get pw2RowTrackers => 'Mesures personnalisées';

  @override
  String get pw2RowAiJournal =>
      'Analyse du journal par IA en ligne facultative, lorsqu’elle est disponible';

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
  String get pw2RowExport => 'Exportation des données';

  @override
  String get pw2TrialTitle => 'Essai de 14 jours · les étapes';

  @override
  String get pw2TrialNoSurprise => 'Aucune surprise. Des dates claires.';

  @override
  String get pw2TrialN1T => 'Aujourd’hui · accès complet';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · toutes les fonctions Pro';
  }

  @override
  String get pw2TrialN2T => 'Jour 12 · toujours gratuit';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · encore 2 jours — résiliation possible dans la boutique';
  }

  @override
  String get pw2TrialN3T => 'Jour 14 · début de la facturation';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · la boutique facture sauf si vous résiliez';
  }

  @override
  String get pw2TrialCta => 'Essayer gratuitement pendant 14 jours';

  @override
  String get pw2OfferConfirmationNote =>
      'Avant votre confirmation, la boutique indique le prix, les conditions de facturation et toute offre à laquelle vous avez droit.';

  @override
  String get pw2GoPro => 'Passer à Premium';

  @override
  String get pw2AlreadyPremium => 'Vous êtes déjà Premium';

  @override
  String get pw2CheckingAccount => 'Vérification des achats de ce compte…';

  @override
  String get pw2CheckFailed =>
      'Les achats de ce compte n’ont pas pu être vérifiés : un droit que vous détenez peut ne pas encore apparaître ici. Vérifiez votre connexion et réessayez.';

  @override
  String get restoreRefusedOtherAccount =>
      'Cet achat est lié à un autre compte LifeOS. Connectez-vous à ce compte pour l\'utiliser.';

  @override
  String get restoreRefusedSignIn =>
      'Connectez-vous à votre compte LifeOS, puis relancez la restauration.';

  @override
  String get restoreRefusedNotConfirmed =>
      'La boutique n\'a confirmé aucun achat actif pour ce compte.';

  @override
  String get restoreRefusedUnreachable =>
      'Impossible de vérifier l\'achat pour le moment. Rien n\'a changé. Réessayez plus tard.';

  @override
  String get onb2PlusActive => 'Votre formule Plus est active';

  @override
  String get paywallPlusTitle => 'Vous avez la formule Plus. Elle comprend :';

  @override
  String get paywallPlusOther =>
      'Les autres fonctions font partie de Premium. Pour changer, résiliez Plus dans votre boutique. Une fois Plus arrivé à échéance, vous pourrez démarrer Premium ici.';

  @override
  String get paywallManageSubscription => 'Gérer l\'abonnement';

  @override
  String get pw2GoPlus => 'Passer à Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mois · renouvellement automatique · résiliation à tout moment';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/an · renouvellement automatique · résiliation à tout moment';
  }

  @override
  String get pw2PeriodMonthly => 'Mensuel';

  @override
  String get pw2PeriodYearly => 'Annuel';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Économisez $percent %';
  }

  @override
  String get pw2YearlyTrialNote =>
      'L’essai gratuit concerne les offres mensuelles ; l’offre annuelle commence immédiatement.';

  @override
  String get pw2NoTrialNote =>
      'Pas d’essai pour ce produit, mais l’offre gratuite reste complète et illimitée. Essayez-la d’abord si vous le souhaitez.';

  @override
  String get pw2StoreFailMsg =>
      'Impossible de joindre la boutique. Les prix n’ont pas été chargés : vérifiez votre connexion.';

  @override
  String get pw2CtaWaitsPrice => 's’active après le chargement du prix';

  @override
  String get pw2FreeWorks =>
      'L’offre gratuite reste entièrement utilisable, sans limite de durée, même si les prix ne se chargent pas.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Votre offre n’active pas la synchronisation cloud. Les connexions facultatives se gèrent séparément dans les réglages.';

  @override
  String get paywallFreeTierPromise =>
      'L’offre gratuite ne vous sera jamais retirée : ce qui est gratuit aujourd’hui le reste.';

  @override
  String get twinStateEmpty =>
      'Nous faisons connaissance. Je m’affinerai à mesure que vous m’alimenterez.';

  @override
  String get twinStateSparse => 'Je prends forme — encore quelques jours.';

  @override
  String get twinStateRich => 'Je vous connais bien maintenant. Une question ?';

  @override
  String get twinStateDormant =>
      'Je suis là, je peux attendre. Revenez quand vous le souhaitez.';

  @override
  String get twinLabel => 'VOTRE JUMEAU';

  @override
  String get healthConnectTitle => 'Connecter vos données de santé';

  @override
  String healthConnectBody(String source) {
    return 'Lire les pas, le sommeil et les entraînements autorisés depuis $source. Vous gérez les accès dans les réglages de santé de l’appareil.';
  }

  @override
  String get healthConnectCta => 'Connecter';

  @override
  String get healthConnectConnected => 'Connecté';

  @override
  String get healthConnectAppleRequestCompleted => 'Demande d’accès terminée';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Gérez les accès en lecture dans Apple Health. LifeOS ne peut pas vérifier quels types de données vous avez autorisés.';

  @override
  String get healthConnectSyncNow => 'Synchroniser maintenant';

  @override
  String get healthConnectSyncing => 'Synchronisation…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps pas',
      one: '$steps pas',
    );
    return '$_temp0 aujourd’hui';
  }

  @override
  String get healthConnectDenied =>
      'Autorisation nécessaire : activez l’accès aux données de santé dans Réglages.';

  @override
  String get healthPhoneEnough =>
      'Sans accessoire connecté ? LifeOS fonctionne entièrement avec votre téléphone seul.';

  @override
  String get privacyHook2 =>
      'Suivez santé, habitudes et routines au même endroit. L’accès aux données de santé et la synchronisation cloud sont facultatifs ; les fonctions disponibles dépendent de votre appareil et des autorisations.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Validé automatiquement depuis vos données de santé';

  @override
  String get healthCoachEmpty =>
      'Votre coach commencera à vous parler ici à mesure que vous enregistrerez des données.';

  @override
  String get healthReadinessEmptyHint =>
      'Connectez Apple Health ou ajoutez une entrée : votre score de forme et vos indicateurs se construiront ici à partir de vos données réelles.';

  @override
  String get healthEmptyToday =>
      'Aucune entrée aujourd’hui. Vos données apparaîtront ici au fil de vos ajouts.';

  @override
  String get healthEmptyWorkout => 'Aucun entraînement enregistré.';

  @override
  String get healthEmptyNutrition => 'Aucun repas enregistré.';

  @override
  String get healthEmptySleep => 'Aucun sommeil enregistré.';

  @override
  String get healthEmptyMedication =>
      'Aucun médicament ni complément enregistré.';

  @override
  String get healthEmptyBloodwork => 'Aucun bilan sanguin enregistré.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes min · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · G $c · L $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '${hours}h ${minutes}min de sommeil';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Enregistrer un entraînement';

  @override
  String get healthHubWorkoutLogSub =>
      'Séance de musculation ou de cardio avec durée et calories';

  @override
  String get healthHubNutritionLogTitle => 'Enregistrer un repas';

  @override
  String get healthHubNutritionLogSub =>
      'Repas avec calories et macronutriments : aucune estimation';

  @override
  String get healthEmptyMeasurementHistory => 'Aucune mesure enregistrée.';

  @override
  String get healthEmptyLogCta => 'Ajouter une entrée';

  @override
  String get chronicTitle => 'Suivi chronique';

  @override
  String get chronicIntro =>
      'Pour les personnes qui suivent régulièrement leurs médicaments, mesures ou bilans sanguins : tout au même endroit.';

  @override
  String chronicMedsCount(String count) {
    return 'Médicaments actifs : $count';
  }

  @override
  String get chronicEmptyMeds =>
      'Aucun médicament actif. Appuyez pour en ajouter un.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Dernière mesure : $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Aucune mesure enregistrée. Appuyez pour en ajouter une.';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bilans enregistrés',
      one: '$count bilan enregistré',
    );
    return '$_temp0 · dernier : $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Aucun bilan sanguin enregistré. Appuyez pour ajouter le premier.';

  @override
  String get healthChronicRowTitle => 'Suivi chronique';

  @override
  String get healthChronicRowSub =>
      'Suivez vos médicaments, mesures et bilans sanguins au même endroit';

  @override
  String get educationMentorEmpty =>
      'Votre mentor commencera à vous parler ici à mesure que vous enregistrerez vos études.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Vos totaux hebdomadaires et leur détail quotidien se construisent ici à partir de vos temps d’étude enregistrés.';

  @override
  String get educationEmptyToday => 'Aucune étude enregistrée aujourd’hui.';

  @override
  String get educationEmptyCourses => 'Vous n’avez pas encore ajouté de cours.';

  @override
  String get educationEmptyBooks => 'Vous n’avez pas encore ajouté de livre.';

  @override
  String get educationEmptyPomodoro =>
      'Aucune session Pomodoro pour le moment.';

  @override
  String get educationEmptyPlan => 'Aucun plan hebdomadaire pour le moment.';

  @override
  String get educationEmptyReview =>
      'Un bilan nécessite au moins quelques jours de données d’étude.';

  @override
  String get educationEmptyAddCta => 'Ajouter une tâche / un modèle';

  @override
  String get miscVehicleEmpty =>
      'Vous n’avez pas encore ajouté de véhicule. Ajoutez-en un pour suivre carburant, entretiens et coûts au même endroit.';

  @override
  String get miscVehicleEmptyCta => 'Ajouter un véhicule';

  @override
  String get healthBloodworkEmpty =>
      'Aucun bilan sanguin ajouté. Lorsque vous saisissez des résultats, les marqueurs, intervalles de référence et tendances apparaissent ici.';

  @override
  String get healthVitalsEmptyMessage =>
      'Vos constantes apparaîtront ici après la connexion d’Apple Health ou de Health Connect, ou au fil de vos saisies.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Aucune mensuration pour le moment. Après votre première mesure, les tendances de poids, tour de taille, masse grasse et muscle apparaîtront ici.';

  @override
  String get weeklyEssenceEmpty =>
      'Données encore insuffisantes pour le résumé hebdomadaire. Suivez votre humeur, votre concentration et vos habitudes : l’essentiel de la semaine apparaîtra ici.';

  @override
  String get weeklyReflectionEmpty =>
      'Aucune réflexion pour le moment. Un résumé hebdomadaire apparaîtra ici après suffisamment d’entrées dans le journal.';

  @override
  String get mealBreakfast => 'Petit-déjeuner';

  @override
  String get mealLunch => 'Déjeuner';

  @override
  String get mealDinner => 'Dîner';

  @override
  String get mealSnack => 'Collation';

  @override
  String get mealPreWorkout => 'Avant l’entraînement';

  @override
  String get mealPostWorkout => 'Après l’entraînement';

  @override
  String get healthLogWorkoutTitle => 'Enregistrer l’entraînement';

  @override
  String get healthLogCardioTitle => 'Enregistrer le cardio';

  @override
  String get healthLogMealTitle => 'Enregistrer le repas';

  @override
  String get healthLogVitalTitle => 'Enregistrer une mesure';

  @override
  String get healthLogSheetSubtitle =>
      'Seules vos saisies sont enregistrées : aucune valeur n’est estimée.';

  @override
  String get healthFieldName => 'Nom (facultatif)';

  @override
  String get healthFieldDurationMin => 'Durée (min)';

  @override
  String get healthFieldCaloriesKcal => 'Calories (kcal)';

  @override
  String get healthFieldActivityName => 'Activité';

  @override
  String get healthFieldDistanceKm => 'Distance (km, facultatif)';

  @override
  String get healthFieldProteinG => 'Protéines (g)';

  @override
  String get healthFieldCarbsG => 'Glucides (g)';

  @override
  String get healthFieldFatG => 'Lipides (g)';

  @override
  String get healthFieldValue => 'Valeur';

  @override
  String get healthLogSave => 'Enregistrer';

  @override
  String get healthLogPositiveNumber => 'Saisissez un nombre supérieur à 0';

  @override
  String get healthLogSavedSnack => 'Enregistré';

  @override
  String get healthLogFailedSnack =>
      'Impossible d’enregistrer : rien n’a été écrit. Réessayez.';

  @override
  String get commonNotSavedSnack =>
      'Impossible d’appliquer : rien n’a changé. Réessayez.';

  @override
  String get healthVitalRestingHr => 'Fréquence cardiaque au repos';

  @override
  String get healthVitalSystolic => 'Systolique';

  @override
  String get healthVitalDiastolic => 'Diastolique';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Mobilité';

  @override
  String get healthTrainingTypeOther => 'Autre';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '$count séance',
    );
    return '$_temp0 · $minutes min';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Toutes les mesures';

  @override
  String healthBodyCompLatest(String date) {
    return 'Dernière : $date';
  }

  @override
  String get healthStatWaist => 'Tour de taille';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repas',
      one: '$count repas',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Semaine précédente';

  @override
  String get weeklyNextWeek => 'Semaine suivante';

  @override
  String get weeklyMetricSleep => 'Sommeil moyen';

  @override
  String get weeklyMetricWater => 'Eau';

  @override
  String get weeklyMetricFocus => 'Temps de concentration';

  @override
  String get monthlySummarySection => 'RÉSUMÉ MENSUEL';

  @override
  String get weeklyMetricHabits => 'Habitudes';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réalisations',
      one: '$count réalisation',
    );
    return '$_temp0';
  }

  @override
  String get weeklyMetricRoutines => 'Réalisation des routines';

  @override
  String get weeklyMetricAlignment => 'Alignement';

  @override
  String get weeklyMetricJournal => 'Entrées du journal';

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
    return '$pct %';
  }

  @override
  String weeklyValueScore(int score) {
    return '$score/100';
  }

  @override
  String weeklyInsightRange(String start, String end) {
    return 'D’après les notes du $start au $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'Le simulateur d’indépendance utilise votre patrimoine net et votre épargne réels. Ajoutez vos actifs et votre épargne mensuelle dans Finances pour voir ici quand vous pourriez atteindre l’indépendance financière.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Aucun jalon pour le moment. Modifiez ce projet pour ajouter vos objectifs.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Aucune ressource pour le moment. Ajoutez des ressources comme un budget et du temps à ce projet.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Échéance : $date';
  }

  @override
  String get alignSuggestPushTask => 'Avancez sur une tâche essentielle.';

  @override
  String get alignSuggestFixPhysical => 'Ajustez votre routine physique.';

  @override
  String get alignSuggestControlSpending => 'Maîtrisez vos dépenses.';

  @override
  String get alignSuggestLogGoals =>
      'Notez une action pour vos objectifs à long terme.';

  @override
  String get alignSuggestImproveSleep =>
      'Améliorez la qualité de votre sommeil.';

  @override
  String get alignSuggestSolidDiscipline => 'Une belle discipline aujourd’hui.';

  @override
  String get alignSuggestStartLogging =>
      'Enregistrez une chose aujourd’hui : votre score part de vos données réelles.';

  @override
  String get alignNoDataYet => 'aucune donnée pour le moment';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — loin du cap · 10 — pleinement aligné · aujourd’hui $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabète';

  @override
  String get profileChronicHypertension => 'Hypertension';

  @override
  String get profileChronicAsthma => 'Asthme';

  @override
  String get profileChronicHeart => 'Affection cardiaque';

  @override
  String get profileChronicThyroid => 'Thyroïde';

  @override
  String get profileChronicOther => 'Autre';

  @override
  String get profileFieldSelectPlaceholder => 'Sélectionner…';

  @override
  String get backupTitle => 'Sauvegarde et restauration';

  @override
  String get backupLoadingTitle => 'Chargement';

  @override
  String get backupLoadingMessage => 'Préparation des outils de sauvegarde…';

  @override
  String get backupToolsUnavailable => 'Outils de sauvegarde indisponibles';

  @override
  String get backupSectionBackup => 'Sauvegarde';

  @override
  String get backupPartialScopeNotice =>
      'Inclut uniquement les catégories, entrées et plans de mesure, les entrées du journal et les données de suppression. Les bases de données des modules et les autres données de l’application sont exclues. Il ne s’agit pas d’une sauvegarde complète de LifeOS.';

  @override
  String get backupLocalFileNotice =>
      'Le fichier JSON exporté n’est pas chiffré. Il est enregistré dans LifeOS sur cet appareil ; cet écran ne partage pas de fichiers et ne les transfère ni vers iCloud ni vers Google Drive. La désinstallation de l’application ou la perte de l’appareil peut supprimer cette copie.';

  @override
  String get backupExportToFile => 'Exporter la sauvegarde dans un fichier';

  @override
  String backupExportedTo(String path) {
    return 'Exporté vers $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Dernier export : $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Exporté le : $dateTime';
  }

  @override
  String get backupSectionRestore => 'Restaurer';

  @override
  String get backupRestoreMode => 'Mode de restauration';

  @override
  String get backupModeReplace => 'Remplacer';

  @override
  String get backupFilePickerUnsupported =>
      'Sélection de fichier non encore prise en charge';

  @override
  String get backupChooseFile => 'Choisir un fichier de sauvegarde';

  @override
  String get backupPasteFilePath => 'Coller le chemin du fichier';

  @override
  String get backupLoadPreview => 'Charger l’aperçu';

  @override
  String get backupReplaceWarning =>
      'Le remplacement écrasera les données locales.';

  @override
  String get backupRestoreButton => 'Restaurer la sauvegarde';

  @override
  String get backupPreviewTitle => 'Aperçu';

  @override
  String backupPreviewSchema(String version) {
    return 'Schéma : $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Exporté le : $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Catégories : $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Entrées : $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Plans : $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Entrées du journal : $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Éléments invalides ignorés : $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Restaurer la sauvegarde ?';

  @override
  String get backupRestoreDialogBody =>
      'Cette action remplacera les données locales. Assurez-vous de disposer d’une sauvegarde sûre.';

  @override
  String get backupCancel => 'Annuler';

  @override
  String get backupRestoreConfirm => 'Restaurer';

  @override
  String get backupRestoreCompleted => 'Restauration terminée';

  @override
  String get privacyTitle => 'Confidentialité et données';

  @override
  String get privacyYourDataTitle => 'Vos données';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS stocke vos données principalement sur votre appareil.';

  @override
  String get privacyYourDataBody2 =>
      'Les entrées, catégories, plans et notes sont enregistrés localement dans le stockage de l’application.';

  @override
  String get privacyYourDataBody3 =>
      'La synchronisation facultative, l’IA en ligne, les sources externes et les rapports de plantage peuvent envoyer des données à leurs fournisseurs selon leurs réglages ou les accords demandés.';

  @override
  String get privacySyncTitle => 'Synchronisation (facultatif)';

  @override
  String get privacySyncBody1 =>
      'Si vous activez la synchronisation cloud pour un compte connecté, les mesures et entrées prises en charge sont copiées vers ce compte.';

  @override
  String get privacySyncBody2 =>
      'La synchronisation ne constitue pas une sauvegarde complète. Des mises à jour ou suppressions peuvent remplacer des données entre appareils.';

  @override
  String get privacySyncBody3 =>
      'Vous pouvez utiliser LifeOS sans activer la synchronisation.';

  @override
  String get privacyBackupTitle => 'Sauvegarde et exportation';

  @override
  String get privacyBackupBody1 =>
      'Les outils de sauvegarde exportent les données prises en charge indiquées sur l’écran de sauvegarde.';

  @override
  String get privacyBackupBody2 =>
      'L’écran de sauvegarde précise le périmètre et l’emplacement du fichier. Les fichiers exportés sont distincts de la synchronisation cloud.';

  @override
  String get privacyBackupBody3 =>
      'Les fichiers exportés peuvent contenir des informations sensibles.';

  @override
  String get privacyLogsTitle => 'Journaux et diagnostic';

  @override
  String get privacyLogsBody1 =>
      'LifeOS conserve des journaux techniques sur votre appareil pour aider au diagnostic des problèmes.';

  @override
  String get privacyLogsBody2 =>
      'Le niveau de détail des journaux locaux et l’envoi de rapports de plantage sont deux réglages distincts.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Journaux de diagnostic';

  @override
  String get privacyVerbosityQuiet => 'Discret';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Détaillé';

  @override
  String get privacyVerbosityHelp =>
      'Le mode discret enregistre uniquement les avertissements et erreurs. Le mode détaillé ajoute des informations utiles à l’assistance.';

  @override
  String get privacyCrashReportsTitle => 'Rapports de plantage';

  @override
  String get privacyCrashReportsBody =>
      'Les rapports de plantage restent désactivés jusqu’à votre activation explicite. Les champs utilisateur et e-mail sont retirés avant envoi ; un contexte technique d’erreur peut subsister. Vous pouvez les désactiver à nouveau.';

  @override
  String get privacyCrashReportsToggle =>
      'Envoyer des rapports de plantage facultatifs';

  @override
  String get privacyControlTitle => 'Vos choix';

  @override
  String get privacyControlBody1 =>
      'Supprimer ou archiver les données à tout moment';

  @override
  String get privacyControlBody2 => 'Exporter ou restaurer vos données';

  @override
  String get privacyControlBody3 => 'Désactiver la synchronisation';

  @override
  String get privacyControlBody4 => 'Effacer les journaux';

  @override
  String get privacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get privacyPolicyButton => 'Voir la politique de confidentialité';

  @override
  String get healthConnectAppleHealthDescription =>
      'Connecter Apple Health pour synchroniser automatiquement les données';

  @override
  String get healthConnectHealthConnectDescription =>
      'Connecter Google Health Connect pour synchroniser automatiquement les données';

  @override
  String healthConnectLastSync(String time) {
    return 'Dernière synchronisation : $time';
  }

  @override
  String get healthConnectDataPermissions => 'Autorisations des données';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Autorisation refusée pour $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle =>
      'Résolution des conflits de données';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Lorsque des données manuelles et automatiques existent pour le même indicateur :';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Privilégier les données automatiques (par défaut)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Utilise les données d’accessoires connectés ou d’API. Les saisies manuelles sont conservées comme référence.';

  @override
  String get healthConnectPreferManualLabel =>
      'Privilégier les données manuelles';

  @override
  String get healthConnectPreferManualDescription =>
      'Les saisies manuelles remplacent les données automatiques lorsque les deux existent.';

  @override
  String get healthConnectMetricSteps => 'Pas';

  @override
  String get healthConnectMetricWorkouts => 'Entraînements';

  @override
  String get healthConnectMetricActiveMinutes => 'Minutes actives';

  @override
  String get healthConnectMetricSleepDuration => 'Durée du sommeil';

  @override
  String get healthConnectMetricSleepStages => 'Phases du sommeil';

  @override
  String get healthConnectMetricRestingHeartRate =>
      'Fréquence cardiaque au repos';

  @override
  String get healthConnectMetricHrv => 'VFC (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Pression artérielle';

  @override
  String get quickAddTitle => 'Ajout rapide';

  @override
  String quickAddDateLabel(String date) {
    return 'Date : $date';
  }

  @override
  String get quickAddEmptyTitle => 'Aucune catégorie épinglée';

  @override
  String get quickAddEmptyMessage =>
      'Épinglez des catégories pour utiliser l’ajout rapide.';

  @override
  String get quickAddAddAllFilled => 'Ajouter tous les champs remplis';

  @override
  String get quickAddNothingToAdd => 'Rien à ajouter';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées ajoutées',
      one: '$count entrée ajoutée',
    );
    return '$_temp0';
  }

  @override
  String get quickAddInvalidNumber => 'Nombre invalide';

  @override
  String get quickAddNoteTooltip => 'Note';

  @override
  String get quickAddDone => 'Terminé';

  @override
  String get quickAddTextLabel => 'Texte';

  @override
  String get quickAddValueLabel => 'Valeur';

  @override
  String get quickAddNoteLabel => 'Note';

  @override
  String quickAddAddedSingle(String title) {
    return 'Ajouté : $title';
  }

  @override
  String get quickAddAddButton => 'Ajouter';

  @override
  String get quickAddUndo => 'ANNULER';

  @override
  String get quickAddUndone => 'Annulé';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'À mesure que vous enregistrerez vos études, votre mentor proposera des suggestions personnelles fondées sur ces données.';

  @override
  String get healthScoreEmptyMessage =>
      'Votre score de forme est calculé à partir de vos données de santé réelles. Connectez Apple Health ou saisissez sommeil, activité ou VFC : votre score apparaîtra ici.';

  @override
  String get healthScoreEmptyCta => 'Connecter les données de santé';

  @override
  String get financeDeleteConfirmTitle => 'Supprimer ?';

  @override
  String get financeDeleteConfirmBody =>
      'Voulez-vous vraiment supprimer cet élément ? Cette action est irréversible.';

  @override
  String get financeDeleteCancel => 'Annuler';

  @override
  String get financeDeleteConfirm => 'Supprimer';

  @override
  String get healthStressHistoryEmpty =>
      'Aucune donnée de stress pour le moment';

  @override
  String get healthTrainingEmpty =>
      'Aucun programme d’entraînement pour le moment. Ajoutez le premier pour commencer.';

  @override
  String get healthTrainingNewProgram => 'Nouveau programme';

  @override
  String get healthTrainingEditProgram => 'Modifier le programme';

  @override
  String get healthTrainingProgramName => 'Nom du programme';

  @override
  String get healthTrainingTypeStrength => 'Force';

  @override
  String get healthTrainingTypeCardio => 'Cardio';

  @override
  String get healthTrainingTypeStretch => 'Étirement';

  @override
  String get healthTrainingTypeSport => 'Sport';

  @override
  String get healthTrainingWeeklyFrequency => 'Fréquence hebdomadaire';

  @override
  String get healthTrainingDurationMin => 'Durée (min)';

  @override
  String get healthTrainingIntensityLow => 'Faible';

  @override
  String get healthTrainingIntensityModerate => 'Modérée';

  @override
  String get healthTrainingIntensityHigh => 'Élevée';

  @override
  String get healthTrainingNotes => 'Notes';

  @override
  String get healthTrainingActive => 'Actif';

  @override
  String get healthTrainingCancel => 'Annuler';

  @override
  String get healthTrainingSave => 'Enregistrer';

  @override
  String get healthTrainingUnnamed => 'Sans nom';

  @override
  String get healthTrainingPerWeekShort => 'fois/semaine';

  @override
  String get healthTrainingMinutesShort => 'min';

  @override
  String get healthNutritionEmpty =>
      'Aucun plan nutritionnel pour le moment. Ajoutez le premier pour commencer.';

  @override
  String get healthNutritionAddPlan => 'Ajouter un plan';

  @override
  String get healthNutritionNewPlan => 'Nouveau plan';

  @override
  String get healthNutritionEditPlan => 'Modifier le plan';

  @override
  String get healthNutritionPlanName => 'Nom du plan';

  @override
  String get healthNutritionTypeDaily => 'Quotidien';

  @override
  String get healthNutritionTypeWeekly => 'Hebdomadaire';

  @override
  String get healthNutritionTargetCalories => 'Calories cibles';

  @override
  String get healthNutritionProteinG => 'Protéines (g)';

  @override
  String get healthNutritionCarbsG => 'Glucides (g)';

  @override
  String get healthNutritionFatsG => 'Lipides (g)';

  @override
  String get healthNutritionMealsPerDay => 'Repas par jour';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repas',
      one: '$count repas',
    );
    return '$_temp0';
  }

  @override
  String get healthNutritionNotes => 'Notes';

  @override
  String get healthNutritionActive => 'Actif';

  @override
  String get healthNutritionCancel => 'Annuler';

  @override
  String get healthNutritionSave => 'Enregistrer';

  @override
  String get healthNutritionUnnamed => 'Sans nom';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Aucun médicament ni complément pour le moment. Ajoutez le premier pour commencer.';

  @override
  String get healthMedsAddItem => 'Ajouter un médicament / complément';

  @override
  String get healthMedsNewItem => 'Nouvel élément';

  @override
  String get healthMedsEditItem => 'Modifier l’élément';

  @override
  String get healthMedsName => 'Nom';

  @override
  String get healthMedsTypeMedication => 'Médicament';

  @override
  String get healthMedsTypeSupplement => 'Complément';

  @override
  String get healthMedsDose => 'Dose';

  @override
  String get healthMedsFrequencyDaily => 'Quotidien';

  @override
  String get healthMedsFrequencyWeekly => 'Hebdomadaire';

  @override
  String get healthMedsNotes => 'Notes';

  @override
  String get healthMedsActive => 'Actif';

  @override
  String get healthMedsCancel => 'Annuler';

  @override
  String get healthMedsSave => 'Enregistrer';

  @override
  String get healthMedsUnnamed => 'Sans nom';

  @override
  String get healthRoutineEmpty =>
      'Aucune routine pour le moment. Ajoutez la première pour commencer.';

  @override
  String get healthRoutineAddRoutine => 'Ajouter une routine';

  @override
  String get healthRoutineNewRoutine => 'Nouvelle routine';

  @override
  String get healthRoutineEditRoutine => 'Modifier la routine';

  @override
  String get healthRoutineName => 'Nom de la routine';

  @override
  String get healthRoutineTypeDaily => 'Quotidien';

  @override
  String get healthRoutineTypeWeekly => 'Hebdomadaire';

  @override
  String get healthRoutineCategoryHealth => 'Santé';

  @override
  String get healthRoutineCategoryMindset => 'État d’esprit';

  @override
  String get healthRoutineCategoryMobility => 'Mobilité';

  @override
  String get healthRoutineCategoryRecovery => 'Récupération';

  @override
  String get healthRoutineNotes => 'Notes';

  @override
  String get healthRoutineReminder => 'Rappel';

  @override
  String get healthRoutineActive => 'Actif';

  @override
  String get healthRoutineCancel => 'Annuler';

  @override
  String get healthRoutineSave => 'Enregistrer';

  @override
  String get healthRoutineUnnamed => 'Sans nom';

  @override
  String get healthRecoveryScreenTitle => 'Centre de récupération';

  @override
  String get healthRecoveryLogTooltip => 'Enregistrer le sommeil';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Le score du sommeil suit les recommandations de l’AASM. La VFC et la fréquence cardiaque au repos utilisent vos tendances de référence personnelles, et non des seuils universels.';

  @override
  String get healthRecoveryEmpty =>
      'Aucune donnée de récupération. Enregistrez le sommeil, la VFC ou la fréquence cardiaque pour voir vos observations de récupération.';

  @override
  String get healthRecoveryEmptyCta => 'Enregistrer le sommeil';

  @override
  String get healthRecoverySleepError => 'Erreur de chargement du sommeil';

  @override
  String get healthRecoverySleepDurationTitle => 'Durée du sommeil';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return 'Moyenne sur 7 jours : ${hours}h';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Conforme à l’AASM';

  @override
  String get healthRecoveryBelowAasm =>
      'Sous la recommandation AASM (7h et plus)';

  @override
  String get healthRecoverySleepDebtTitle => 'Dette de sommeil (7 jours)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours heures sous l’objectif AASM';
  }

  @override
  String get healthRecoveryHrvTitle => 'Référence VFC (RMSSD)';

  @override
  String get healthRecoveryHrvNote =>
      'Référence personnelle sur 21 jours. Aucun seuil universel appliqué.';

  @override
  String get healthRecoveryRhrTitle =>
      'Référence de fréquence cardiaque au repos';

  @override
  String get healthRecoveryRhrNote =>
      'Une fréquence au repos supérieure à votre référence personnelle peut indiquer une récupération incomplète.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Actuel : $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Référence : $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Score de forme';

  @override
  String get healthStressScreenTitle => 'Stress et esprit';

  @override
  String get healthStressLogTooltip => 'Enregistrer le stress';

  @override
  String get healthStressPss10Title =>
      'Questionnaire PSS-10 sur le stress perçu';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Dernier score : $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Terminé le : $date';
  }

  @override
  String get healthStressPss10Citation =>
      'Le PSS-10 mesure le stress perçu déclaré par la personne. Il ne fournit ni diagnostic ni seuils de score.';

  @override
  String get healthStressDailyLogTitle => 'Journal quotidien du stress';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '$count entrée',
    );
    return 'Cette semaine : $_temp0, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Saisie quotidienne rapide (0–10). Utilisée lorsque le PSS-10 est indisponible.';

  @override
  String get healthStressLogToday => 'Enregistrer le stress du jour';

  @override
  String get healthStressBreathworkTitle => 'Respiration et méditation';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '$count séance',
    );
    return '$_temp0 cette semaine';
  }

  @override
  String get healthStressBreathworkNote =>
      'Modificateur comportemental : ajoute jusqu’à +5 au score de stress (plafond)';

  @override
  String get healthStressMoodTitle => 'Humeur et cognition';

  @override
  String get healthStressMoodEmpty =>
      'Aucune humeur saisie sur cette période. Enregistrez-la depuis l’écran Aujourd’hui.';

  @override
  String get healthStressMoodSummaryTitle => 'Résumé de l’humeur';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '$count entrée',
    );
    return '$_temp0 d’humeur sur cette période';
  }

  @override
  String get healthStressCorrelationTitle => 'Observations de corrélation';

  @override
  String get healthStressCorrelationEmpty =>
      'Les corrélations entre stress, sommeil et VFC apparaîtront ici lorsque les données seront suffisantes.';

  @override
  String get healthStressCorrelationNote =>
      'Une corrélation n’implique pas de causalité. Il s’agit uniquement de tendances observées.';

  @override
  String get healthPss10ResultDisclaimer =>
      'Ce score reflète votre stress perçu au cours du mois écoulé. Il ne constitue pas un diagnostic clinique. Si vous ressentez un stress important, envisagez d’en parler à un professionnel de santé.';

  @override
  String get healthPss10Reference =>
      'Référence : Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'Jamais';

  @override
  String get healthPss10OptionAlmostNever => 'Presque jamais';

  @override
  String get healthPss10OptionSometimes => 'Parfois';

  @override
  String get healthPss10OptionFairlyOften => 'Assez souvent';

  @override
  String get healthPss10OptionVeryOften => 'Très souvent';

  @override
  String get healthPss10Question1 =>
      'Au cours du mois écoulé, à quelle fréquence avez-vous été contrarié par un événement inattendu ?';

  @override
  String get healthPss10Question2 =>
      'Au cours du mois écoulé, à quelle fréquence avez-vous eu le sentiment de ne pas pouvoir maîtriser les choses importantes de votre vie ?';

  @override
  String get healthPss10Question3 =>
      'Au cours du mois écoulé, à quelle fréquence vous êtes-vous senti nerveux et stressé ?';

  @override
  String get healthPss10Question4 =>
      'Au cours du mois écoulé, à quelle fréquence avez-vous eu confiance en votre capacité à gérer vos problèmes personnels ?';

  @override
  String get healthPss10Question5 =>
      'Au cours du mois écoulé, à quelle fréquence avez-vous eu le sentiment que les choses allaient dans votre sens ?';

  @override
  String get healthPss10Question6 =>
      'Au cours du mois écoulé, à quelle fréquence avez-vous trouvé que vous ne pouviez pas faire face à tout ce que vous aviez à faire ?';

  @override
  String get healthPss10Question7 =>
      'Au cours du mois écoulé, à quelle fréquence avez-vous pu maîtriser les contrariétés de votre vie ?';

  @override
  String get healthPss10Question8 =>
      'Au cours du mois écoulé, à quelle fréquence avez-vous eu le sentiment de bien maîtriser la situation ?';

  @override
  String get healthPss10Question9 =>
      'Au cours du mois écoulé, à quelle fréquence avez-vous été en colère à cause de choses qui échappaient à votre contrôle ?';

  @override
  String get healthPss10Question10 =>
      'Au cours du mois écoulé, à quelle fréquence avez-vous eu le sentiment que les difficultés s’accumulaient au point de ne pas pouvoir les surmonter ?';

  @override
  String get healthTimelinePreventiveTitle => 'Dépistages préventifs';

  @override
  String get healthTimelineDueOverdue => 'À faire / En retard';

  @override
  String get healthTimelineUpcoming => 'À venir';

  @override
  String get healthTimelineHistory => 'Historique';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Rappels généraux de prévention. Consultez votre professionnel de santé pour des recommandations personnalisées.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Matrice de corrélations';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'L’analyse nécessite au moins quelques semaines de données';

  @override
  String get healthAnalyticsPerformanceTitle => 'Analyse des performances';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'Aucun problème de performance détecté';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Détection de carences';

  @override
  String get healthAnalyticsNoDeficiencies => 'Aucune carence détectée';

  @override
  String get healthAnalyticsInjuryTitle => 'Prévision des blessures';

  @override
  String get healthAnalyticsLoadError => 'Impossible de charger les données';

  @override
  String get healthFitnessLoadError => 'Impossible de charger les données';

  @override
  String get educationAnalyticsEmpty =>
      'Aucune activité d’étude pour le moment. Les analyses apparaîtront ici après l’ajout de matières et l’enregistrement de sessions.';

  @override
  String get educationAnalyticsNoSubjects =>
      'Aucune étude enregistrée sur cette période.';

  @override
  String get educationAnalyticsError => 'Impossible de charger les analyses.';

  @override
  String get educationAnalyticsUnitHours => 'h';

  @override
  String get educationAnalyticsUnitDays => 'jours';

  @override
  String get trackersTitle => 'Mesures';

  @override
  String get trackersAddTooltip => 'Ajouter une mesure';

  @override
  String get trackersSegmentActive => 'Actives';

  @override
  String get trackersSegmentArchived => 'Archivées';

  @override
  String get trackersEmptyActive => 'Aucune mesure pour le moment.';

  @override
  String get trackersEmptyArchived => 'Aucune mesure archivée.';

  @override
  String get trackersMenuEdit => 'Modifier';

  @override
  String get trackersMenuPin => 'Épingler';

  @override
  String get trackersMenuUnpin => 'Désépingler';

  @override
  String get trackersMenuMoveUp => 'Monter l’élément épinglé';

  @override
  String get trackersMenuMoveDown => 'Descendre l’élément épinglé';

  @override
  String get trackersMenuArchive => 'Archiver';

  @override
  String get trackersMenuUnarchive => 'Désarchiver';

  @override
  String get trackersMaxPinned => '6 épinglés maximum';

  @override
  String get trackersInvalidTarget => 'Valeur cible invalide';

  @override
  String get trackersSheetNewTitle => 'Nouvelle mesure';

  @override
  String get trackersSheetEditTitle => 'Modifier la mesure';

  @override
  String get trackersFieldTitle => 'Titre';

  @override
  String get trackersFieldValueType => 'Type de valeur';

  @override
  String get trackersFieldUnit => 'Unité (facultatif)';

  @override
  String get trackersFieldEnableTarget => 'Activer une cible';

  @override
  String get trackersFieldTargetValue => 'Valeur cible';

  @override
  String get trackersFieldTargetDirection => 'Sens de la cible';

  @override
  String get trackersFieldAggregation => 'Agrégation';

  @override
  String get trackersFieldScaleMin => 'Minimum de l’échelle';

  @override
  String get trackersFieldScaleMax => 'Maximum de l’échelle';

  @override
  String get trackersFieldIcon => 'Icône';

  @override
  String get trackersFieldColor => 'Couleur';

  @override
  String get trackersDirectionAtLeast => 'Au moins';

  @override
  String get trackersDirectionAtMost => 'Au plus';

  @override
  String get trackersDirectionExact => 'Exactement';

  @override
  String get trackersAggregationSum => 'Somme';

  @override
  String get trackersAggregationAverage => 'Moyenne';

  @override
  String get trackersAggregationLast => 'Dernière';

  @override
  String get trackersButtonCancel => 'Annuler';

  @override
  String get trackersButtonSave => 'Enregistrer';

  @override
  String get trackersTypeBoolean => 'Booléen';

  @override
  String get trackersTypeText => 'Texte';

  @override
  String get trackersTypeScale => 'Échelle';

  @override
  String get trackersTypeNumeric => 'Numérique';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numérique ($unit)';
  }

  @override
  String get trackersIconFitness => 'Condition physique';

  @override
  String get trackersIconFood => 'Alimentation';

  @override
  String get trackersIconMoney => 'Argent';

  @override
  String get trackersIconRead => 'Lecture';

  @override
  String get trackersIconMood => 'Humeur';

  @override
  String get trackersIconWater => 'Eau';

  @override
  String get trackersIconSleep => 'Sommeil';

  @override
  String get trackersIconCheck => 'Cocher';

  @override
  String get trackersIconStar => 'Étoile';

  @override
  String get trackersColorDefault => 'Par défaut';

  @override
  String get trackersColorBlue => 'Bleu';

  @override
  String get trackersColorGreen => 'Vert';

  @override
  String get trackersColorOrange => 'Orange';

  @override
  String get trackersColorPurple => 'Violet';

  @override
  String get trackersColorPink => 'Rose';

  @override
  String get trackersColorRed => 'Rouge';

  @override
  String get trackersColorTeal => 'Bleu-vert';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Entrées supprimées';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'Aucune entrée supprimée à restaurer.';

  @override
  String get trackerDetailRestoreEntry => 'Restaurer';

  @override
  String get trackerDetailRestoreExplanation =>
      'La restauration réajoute la même valeur, date et note à cette mesure.';

  @override
  String get trackerDetailTitle => 'Mesure';

  @override
  String get trackerDetailNotFound => 'Mesure introuvable';

  @override
  String get trackerDetailAddEntryTooltip => 'Ajouter une entrée';

  @override
  String get trackerDetailEmptyEntries => 'Aucune entrée pour le moment.';

  @override
  String get trackerDetailMenuEdit => 'Modifier';

  @override
  String get trackerDetailMenuDelete => 'Supprimer';

  @override
  String get trackerDetailDeleteDialogTitle => 'Supprimer l’entrée ?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Cette action retirera l’entrée de votre mesure.';

  @override
  String get trackerDetailButtonCancel => 'Annuler';

  @override
  String get trackerDetailButtonDelete => 'Supprimer';

  @override
  String get trackerDetailButtonSave => 'Enregistrer';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Nouvelle entrée';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Modifier l’entrée';

  @override
  String get trackerDetailPickDate => 'Choisir une date';

  @override
  String get trackerDetailPickTime => 'Choisir une heure';

  @override
  String get trackerDetailEntryDone => 'Terminé';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Valeur ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Texte';

  @override
  String get trackerDetailEntryFieldValue => 'Valeur';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Valeur ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Note (facultatif)';

  @override
  String get trackerDetailValueDone => 'Terminé';

  @override
  String get trackerDetailValueNotDone => 'Non fait';

  @override
  String get trackerDetailValueText => 'Texte';

  @override
  String get trackerDetailTypeBoolean => 'Booléen';

  @override
  String get trackerDetailTypeText => 'Texte';

  @override
  String get trackerDetailTypeScale => 'Échelle';

  @override
  String get trackerDetailTypeNumeric => 'Numérique';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numérique ($unit)';
  }

  @override
  String get archiveTitle => 'Centre d’archives';

  @override
  String get archiveActionCancel => 'Annuler';

  @override
  String get archiveActionSelect => 'Sélectionner';

  @override
  String get archiveSearchLabel => 'Rechercher des catégories archivées';

  @override
  String get archiveEmptyTitle => 'Aucune catégorie archivée';

  @override
  String get archiveEmptyMessage =>
      'Les catégories archivées apparaîtront ici.';

  @override
  String archiveArchivedOn(String date) {
    return 'Archivée $date';
  }

  @override
  String get archiveMenuUnarchive => 'Désarchiver';

  @override
  String get archiveMenuDeletePermanently => 'Supprimer définitivement';

  @override
  String archiveSelectedCount(int count) {
    return 'Sélection : $count';
  }

  @override
  String get archiveBulkDelete => 'Supprimer';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Désarchiver ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return 'Désarchiver « $title » ?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'Désarchiver les catégories sélectionnées ?';

  @override
  String get archiveDialogCancel => 'Annuler';

  @override
  String get archiveDialogUnarchive => 'Désarchiver';

  @override
  String get archiveDialogDeletePermanently => 'Supprimer définitivement';

  @override
  String archiveDeleteOneTitle(String title) {
    return 'Supprimer définitivement « $title » ?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Cette action est irréversible. Cette mesure, ses entrées et ses plans seront supprimés. La suppression dans le cloud nécessite une connexion et reste en attente jusqu’à confirmation.';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catégories',
      one: '$count catégorie',
    );
    return 'Supprimer définitivement $_temp0 ?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Cette action est irréversible. Ces mesures, leurs entrées et leurs plans seront supprimés. La suppression dans le cloud nécessite une connexion et reste en attente jusqu’à confirmation.';

  @override
  String get archiveRemotePending =>
      'La suppression dans le cloud n’est pas encore confirmée. Connectez-vous à Internet et réessayez.';

  @override
  String get archiveDeletedLocally =>
      'Supprimé de cet appareil. Suppression dans le cloud en attente.';

  @override
  String get archiveRemoteConfirmed => 'Suppression dans le cloud confirmée.';

  @override
  String get archiveSelectionChanged =>
      'Les archives ont changé. Vérifiez votre sélection et réessayez.';

  @override
  String get archiveSnackRestored => 'Restauré';

  @override
  String get archiveSnackDeleted => 'Supprimé définitivement';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catégories supprimées',
      one: '$count catégorie supprimée',
    );
    return '$_temp0 définitivement';
  }

  @override
  String get archiveDateToday => 'aujourd’hui';

  @override
  String get archiveDateYesterday => 'hier';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return 'il y a $_temp0';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'le $day/$month/$year';
  }

  @override
  String get exportTitle => 'Exporter';

  @override
  String get exportSectionFormat => 'Format';

  @override
  String get exportSectionCategory => 'Catégorie';

  @override
  String get exportSectionDateRange => 'Période';

  @override
  String get exportSectionPreview => 'Aperçu';

  @override
  String get exportAllCategories => 'Toutes les catégories';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (archivée)';
  }

  @override
  String get exportFieldCategory => 'Catégorie';

  @override
  String get exportIncludeArchived => 'Inclure les catégories archivées';

  @override
  String get exportRangeCustom => 'Personnalisé';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '$count entrée',
    );
    return 'À exporter : $_temp0';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Éléments invalides ignorés : $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Période : $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Catégorie : $label';
  }

  @override
  String get exportButtonExport => 'Exporter dans un fichier';

  @override
  String get exportButtonExporting => 'Exportation…';

  @override
  String get exportLastPathTitle => 'Chemin du dernier export';

  @override
  String get exportCopyPath => 'Copier le chemin';

  @override
  String get exportSnackPathCopied => 'Chemin copié';

  @override
  String get exportErrorTitle => 'Échec de l’exportation';

  @override
  String get exportSnackFailed => 'Échec de l’exportation';

  @override
  String get exportSnackDone => 'Exporté';

  @override
  String get searchTitle => 'Rechercher';

  @override
  String searchTabEntries(int count) {
    return 'Entrées ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Catégories ($count)';
  }

  @override
  String get searchLoadingTitle => 'Chargement';

  @override
  String get searchLoadingMessage => 'Préparation de la recherche…';

  @override
  String get searchTypeToSearchTitle => 'Saisissez votre recherche';

  @override
  String get searchEntriesHint =>
      'Recherchez des entrées par note, valeur ou catégorie.';

  @override
  String get searchCategoriesHint => 'Recherchez des catégories par titre.';

  @override
  String get searchNoResultsTitle => 'Aucun résultat';

  @override
  String get searchNoResultsMessage => 'Essayez une autre recherche.';

  @override
  String get searchAreasOffNote =>
      'Les enregistrements des catégories de mémoire désactivées ne sont pas inclus dans la recherche.';

  @override
  String get searchAreasOffOpen => 'Ouvrir les réglages de la mémoire';

  @override
  String searchShowingLatest(int count) {
    return 'Les $count plus récents sont affichés (affinez pour en voir davantage)';
  }

  @override
  String get searchFieldLabel => 'Rechercher';

  @override
  String get searchFilterAll => 'Tout';

  @override
  String get searchFilterCustom => 'Personnalisé';

  @override
  String get searchIncludeArchived => 'Inclure les archives';

  @override
  String get searchFieldCategory => 'Catégorie';

  @override
  String get searchAllCategories => 'Toutes les catégories';

  @override
  String get searchCategoryArchived => 'Archivée';

  @override
  String get searchCategoryActive => 'Actif';

  @override
  String get searchErrorTitle => 'Échec du chargement de la recherche';

  @override
  String get healthLogsTitle => 'Journaux de l’app';

  @override
  String get healthLogsLoadingTitle => 'Chargement des journaux';

  @override
  String get healthLogsLoadingMessage =>
      'Récupération des journaux récents de l’app…';

  @override
  String get healthLogsErrorTitle => 'Échec du chargement des journaux';

  @override
  String get healthLogsRetry => 'Réessayer';

  @override
  String get healthLogsFilterAll => 'Tout';

  @override
  String get healthLogsFilterError => 'Erreur';

  @override
  String get healthLogsFilterWarn => 'Avertissement';

  @override
  String get healthLogsFilterInfo => 'Information';

  @override
  String get healthLogsCopy => 'Copier';

  @override
  String get healthLogsExport => 'Exporter';

  @override
  String get healthLogsClear => 'Effacer';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Les $count plus récents sont affichés';
  }

  @override
  String get healthLogsEmptyTitle => 'Aucun journal pour le moment';

  @override
  String get healthLogsEmptyMessage =>
      'Les journaux de l’app apparaîtront ici.';

  @override
  String get healthLogsEmptyFilterTitle => 'Aucun journal pour ce filtre';

  @override
  String get healthLogsEmptyFilterMessage => 'Essayez un autre filtre.';

  @override
  String get healthLogsSnackCopied => 'Copié';

  @override
  String get healthLogsExportUnsupported =>
      'Exportation non encore prise en charge';

  @override
  String healthLogsExportedTo(String path) {
    return 'Exporté vers $path';
  }

  @override
  String get healthLogsExportFailed => 'Échec de l’exportation';

  @override
  String get healthLogsClearDialogTitle =>
      'Effacer tous les journaux de l’app ?';

  @override
  String get healthLogsClearDialogBody =>
      'Cette action supprimera définitivement tous les journaux de l’app.';

  @override
  String get healthLogsDialogCancel => 'Annuler';

  @override
  String get healthLogsDialogClear => 'Effacer';

  @override
  String get healthLogsSnackCleared => 'Journaux effacés';

  @override
  String get calendarTitle => 'Archives';

  @override
  String get calendarEmptyDay => 'Aucune entrée pour ce jour.';

  @override
  String get calendarUnknownLabel => 'Inconnu';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Mensuel • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Préc.';

  @override
  String get monthlyNextTooltip => 'Suivant';

  @override
  String monthlyBestStreak(int count) {
    return 'Meilleure série : $count';
  }

  @override
  String get monthlyWeekdayMon => 'Lun';

  @override
  String get monthlyWeekdayTue => 'Mar';

  @override
  String get monthlyWeekdayWed => 'Mer';

  @override
  String get monthlyWeekdayThu => 'Jeu';

  @override
  String get monthlyWeekdayFri => 'Ven';

  @override
  String get monthlyWeekdaySat => 'Sam';

  @override
  String get monthlyWeekdaySun => 'Dim';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Réalisé : $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marqueurs',
      one: '$count marqueur',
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
      other: '$hours heures',
      one: '$hours heure',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semaines',
      one: '$weeks semaine',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$_temp0 / semaine';
  }

  @override
  String get templatesMetaFastCycle => 'Cycle rapide';

  @override
  String get templatesMetaSustainable => 'Durable';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g de glucides';

  @override
  String get templatesMetaMinuteRange => '45–60 min';

  @override
  String get templatesMetaDaily => 'Quotidien';

  @override
  String get templatesDomainBloodwork => 'Sang';

  @override
  String get templatesDomainBreathing => 'Respiration';

  @override
  String get templatesDomainRoutine => 'Routine';

  @override
  String get templatesDomainDiet => 'Alimentation';

  @override
  String get templatesDomainWorkout => 'Entraînement';

  @override
  String get templatesDomainSleep => 'Sommeil';

  @override
  String get templatesBreathingBoxTitle => 'Respiration carrée';

  @override
  String get templatesBreathingBoxTagline => 'Équilibre et concentration';

  @override
  String get templatesBreathing478Title => 'Technique 4-7-8';

  @override
  String get templatesBreathing478Tagline => 'Calme avant le sommeil';

  @override
  String get templatesBreathingCoherentTitle => 'Respiration cohérente';

  @override
  String get templatesBreathingCoherentTagline =>
      'Variabilité de la fréquence cardiaque';

  @override
  String get templatesBreathingTriangleTitle => 'Respiration triangulaire';

  @override
  String get templatesBreathingTriangleTagline => 'Un début simple';

  @override
  String get templatesBreathingExtendedTitle => 'Expiration prolongée';

  @override
  String get templatesBreathingExtendedTagline => 'Activation parasympathique';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Énergie et résilience';

  @override
  String get templatesRoutineMorningTitle => 'Routine du matin';

  @override
  String get templatesRoutineMorningTagline => 'Commencer une journée idéale';

  @override
  String get templatesRoutineEveningTitle => 'Routine du soir';

  @override
  String get templatesRoutineEveningTagline => 'Se reposer et se préparer';

  @override
  String get templatesRoutineDeepWorkTitle => 'Créneau de travail approfondi';

  @override
  String get templatesRoutineDeepWorkTagline =>
      'Session de concentration de 90 min';

  @override
  String get templatesDietMediterraneanTitle => 'Régime méditerranéen';

  @override
  String get templatesDietMediterraneanTagline => 'Équilibre à long terme';

  @override
  String get templatesDietLowCarbTitle => 'Pauvre en glucides';

  @override
  String get templatesDietLowCarbTagline => 'Contrôle de la glycémie';

  @override
  String get templatesDietFasting168Title => 'Jeûne intermittent 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Flexibilité métabolique';

  @override
  String get templatesWorkoutPplTitle => 'Poussée / Tirage / Jambes';

  @override
  String get templatesWorkoutPplTagline => 'Hypertrophie classique';

  @override
  String get templatesWorkoutFullBodyTitle => 'Corps entier';

  @override
  String get templatesWorkoutFullBodyTagline => 'Niveau débutant';

  @override
  String get templatesWorkoutZone2Title => 'Cardio en zone 2';

  @override
  String get templatesWorkoutZone2Tagline => 'Capacité mitochondriale';

  @override
  String get templatesSleepHygieneTitle => 'Protocole d’hygiène du sommeil';

  @override
  String get templatesSleepHygieneTagline => 'Réajustement circadien';

  @override
  String get templatesSleepBlueLightTitle => 'Réduction de la lumière bleue';

  @override
  String get templatesSleepBlueLightTagline => 'Protection de la mélatonine';

  @override
  String get todayMoodTrendEmpty =>
      'Aucune humeur saisie. Commencez par celle d’aujourd’hui.';

  @override
  String get todayMoodSaveError =>
      'Impossible d’enregistrer. Veuillez réessayer.';

  @override
  String get todayMoodEmotionHappy => 'Heureux';

  @override
  String get todayMoodEmotionPeaceful => 'Paisible';

  @override
  String get todayMoodEmotionMotivated => 'Motivé';

  @override
  String get todayMoodEmotionWorried => 'Inquiet';

  @override
  String get todayMoodEmotionStressed => 'Stressé';

  @override
  String get todayMoodEmotionTired => 'Fatigué';

  @override
  String get todayMoodEmotionSad => 'Triste';

  @override
  String get todayMoodEmotionAngry => 'En colère';

  @override
  String get todayMoodEmotionFocused => 'Concentré';

  @override
  String get todayMoodEmotionJoyful => 'Joyeux';

  @override
  String get todayMoodEmotionGrateful => 'Reconnaissant';

  @override
  String get todayMoodEmotionAnxious => 'Anxieux';

  @override
  String get todayMoodTriggerWork => 'Travail';

  @override
  String get todayMoodTriggerFamily => 'Famille';

  @override
  String get todayMoodTriggerHealth => 'Santé';

  @override
  String get todayMoodTriggerMoney => 'Argent';

  @override
  String get todayMoodTriggerRelationship => 'Relation';

  @override
  String get todayMoodTriggerSleep => 'Sommeil';

  @override
  String get todayMoodTriggerOther => 'Autre';

  @override
  String get lifeMeditationOutlineNote =>
      'Il s’agit d’un aperçu du programme : suivez les étapes ci-dessus à votre rythme.';

  @override
  String get financePortfolioEmptyTitle =>
      'Vous n’avez pas encore ajouté d’actifs.';

  @override
  String get financePortfolioEmptyBody =>
      'Saisissez la valeur actuelle des actifs que vous possédez ; votre patrimoine net et sa répartition apparaîtront ici.';

  @override
  String get financePortfolioAddAssetButton => 'Ajouter un actif';

  @override
  String get financePortfolioFormAddTitle => 'Ajouter un actif';

  @override
  String get financePortfolioFormEditTitle => 'Modifier l’actif';

  @override
  String get financePortfolioFieldName => 'Nom de l’actif';

  @override
  String get financePortfolioFieldType => 'Type (ex. : liquidités, or, fonds)';

  @override
  String get financePortfolioFieldValue => 'Valeur actuelle';

  @override
  String get financeFormSaveButton => 'Enregistrer';

  @override
  String get financeFormDeleteButton => 'Supprimer';

  @override
  String get financeAssetTypeOther => 'autre';

  @override
  String get financeBudgetEmptyTitle =>
      'Vous n’avez pas encore ajouté de budgets.';

  @override
  String get financeBudgetEmptyBody =>
      'Fixez un plafond mensuel par catégorie ; vos dépenses sont calculées automatiquement à partir des transactions réelles.';

  @override
  String get financeBudgetAddButton => 'Ajouter un budget';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total de budget';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent % utilisé';
  }

  @override
  String get financeBudgetFormAddTitle => 'Ajouter un budget';

  @override
  String get financeBudgetFormEditTitle => 'Modifier le budget';

  @override
  String get financeBudgetFieldCategory => 'Catégorie';

  @override
  String get financeBudgetFieldLimit => 'Plafond mensuel';

  @override
  String get financeGoalsEmptyTitle =>
      'Vous n’avez pas encore ajouté d’objectifs.';

  @override
  String get financeGoalsEmptyBody =>
      'Définissez un objectif d’épargne ; nous suivrons votre progression et la date de fin estimée.';

  @override
  String get financeGoalsAddButton => 'Ajouter un objectif';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objectifs actifs',
      one: '$count objectif actif',
    );
    return '$_temp0 · moyenne';
  }

  @override
  String get financeGoalsEtaCompleted => 'terminé';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months',
      one: '$months',
    );
    return '~$_temp0 mois · $amount/mois';
  }

  @override
  String get financeGoalsEtaNoContribution =>
      'aucune contribution mensuelle définie';

  @override
  String get financeGoalsFormAddTitle => 'Ajouter un objectif';

  @override
  String get financeGoalsFormEditTitle => 'Modifier l’objectif';

  @override
  String get financeGoalsFieldName => 'Nom de l’objectif';

  @override
  String get financeGoalsFieldTarget => 'Montant cible';

  @override
  String get financeGoalsFieldCurrent => 'Montant actuel';

  @override
  String get financeGoalsFieldMonthly => 'Contribution mensuelle';

  @override
  String get financeSubsEmptyTitle =>
      'Vous n’avez pas encore ajouté d’abonnements.';

  @override
  String get financeSubsEmptyBody =>
      'Ajoutez vos abonnements actifs pour voir leur coût mensuel total au même endroit.';

  @override
  String get financeSubsAddSubscriptionButton => 'Ajouter un abonnement';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements actifs',
      one: '$count abonnement actif',
    );
    return '$_temp0';
  }

  @override
  String get financeSubsPerMonth => '/ mois';

  @override
  String get financeSubsPerYear => '/ an';

  @override
  String get financeSubsFormAddTitle => 'Ajouter un abonnement';

  @override
  String get financeSubsFormEditTitle => 'Modifier l’abonnement';

  @override
  String get financeSubsFieldName => 'Nom';

  @override
  String get financeSubsFieldAmount => 'Montant';

  @override
  String get financeSubsFieldCategory => 'Catégorie (ex. : loisirs)';

  @override
  String get financeSubsPeriodMonthly => 'Mensuel';

  @override
  String get financeSubsPeriodYearly => 'Annuel';

  @override
  String get diagnosticsTopBarLabel => 'Réglages · Diagnostic';

  @override
  String get diagnosticsTitle => 'Diagnostic';

  @override
  String get diagnosticsIntro =>
      'Ce fichier contient des informations techniques et les journaux récents ; il sert à résoudre les problèmes.';

  @override
  String get diagnosticsGenerating => 'Génération…';

  @override
  String get diagnosticsGenerateExport => 'Générer et exporter';

  @override
  String get diagnosticsExportFailed => 'Échec de l’exportation';

  @override
  String get diagnosticsExportSuccess => 'Diagnostic exporté';

  @override
  String get diagnosticsLastGenerated => 'Dernière génération';

  @override
  String get diagnosticsCopyPath => 'Copier le chemin';

  @override
  String get diagnosticsPathCopied => 'Chemin copié';

  @override
  String get aiJournalTitle => 'Saisie rapide';

  @override
  String get aiJournalInstruction =>
      'Dites-moi ce que vous avez fait aujourd’hui, je l’enregistrerai pour vous.';

  @override
  String get aiJournalHint =>
      'Ex. : « Entraînement de 45 min, salade au poulet ~500 cal, bu 2 L d’eau, étudié les maths 30 min »';

  @override
  String get aiJournalSubmitButton => 'Analyser et enregistrer';

  @override
  String get aiJournalStatusAnalyzing => 'Analyse…';

  @override
  String get aiJournalStatusApplying => 'Application…';

  @override
  String get aiJournalStatusCancelled => 'Annulé.';

  @override
  String get aiJournalNothingApplied =>
      'Rien n’a pu être enregistré : votre texte est toujours ici. Réessayez ou saisissez les données manuellement.';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions appliquées',
      one: '$count action appliquée',
    );
    return '$_temp0';
  }

  @override
  String get aiJournalCloudDisabled =>
      'L’IA n’est pas activée. Votre texte est conservé ; la saisie manuelle reste disponible.';

  @override
  String get healthNoTrainingYet =>
      'Aucun entraînement enregistré. Utilisez le bouton d’ajout pour saisir votre première séance.';

  @override
  String get healthNoBodyDataYet => 'Aucune donnée de composition corporelle.';

  @override
  String get healthNoNutritionYet =>
      'Aucune donnée nutritionnelle enregistrée. Utilisez le bouton d’ajout pour saisir votre premier repas.';

  @override
  String get healthNoMealsLogged => 'Aucun repas enregistré aujourd’hui.';

  @override
  String get healthBiologyTopBarLabel => 'Santé · Biologie';

  @override
  String get healthNoVitalsYet =>
      'Aucune constante mesurée. Utilisez le bouton d’ajout pour saisir votre première valeur.';

  @override
  String get healthNoBloodPanelYet => 'Aucun bilan sanguin enregistré.';

  @override
  String get healthNoNutrientPanelYet => 'Aucun bilan nutritionnel enregistré.';

  @override
  String get healthSupplementStackTitle => 'Compléments du jour';

  @override
  String get archivedCatsTitle => 'Catégories archivées';

  @override
  String get archivedCatsEmptyTitle => 'Aucun titre archivé';

  @override
  String get archivedCatsEmptyMessage =>
      'Archivez une catégorie pour la voir ici.';

  @override
  String get archivedCatsErrorTitle =>
      'Échec du chargement des catégories archivées';

  @override
  String get archivedCatsErrorMessage => 'Veuillez réessayer.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Unité : $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Désarchiver';

  @override
  String get archivedCatsUnarchivedSnack => 'Catégorie désarchivée';

  @override
  String get archivedCatsActionFailedSnack => 'Échec de l’action';

  @override
  String get archivedCatsTypeBoolean => 'Booléen';

  @override
  String get archivedCatsTypeText => 'Texte';

  @override
  String get archivedCatsTypeScale => 'Échelle';

  @override
  String get archivedCatsTypeNumeric => 'Numérique';

  @override
  String get sysRecoverySecurityWarning => 'AVERTISSEMENT DE SÉCURITÉ';

  @override
  String get sysRecoveryDbFailed => 'Impossible d’ouvrir la base de données.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'L’application ne peut actuellement pas accéder à la clé de sécurité de vos données. Réessayez lorsque le stockage sécurisé sera disponible ou contactez l’assistance. La réinitialisation des données locales ne rétablira pas l’accès à la clé.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Vos données sont toujours sur ce téléphone. Libérez de l’espace ou patientez un instant, puis réessayez. Si le problème persiste, contactez l’assistance.';

  @override
  String get sysRecoveryResetUnfinished =>
      'La réinitialisation n’est pas terminée. Certaines données sont peut-être déjà supprimées. Continuer supprime le reste.';

  @override
  String get sysRecoveryFaultPersists =>
      'L’application n’a pas pu ouvrir vos données lors de plusieurs démarrages. Les données sont toujours sur ce téléphone. Redémarrez d’abord le téléphone, mettez l’application à jour, puis réessayez. Si cela ne suffit pas, contactez l’assistance ou réinitialisez et repartez de zéro.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Vos données sont toujours sur ce téléphone, mais leur clé de sécurité n’a pas suivi lors de la sauvegarde ou du changement de téléphone.\n\nSur votre ancien téléphone, mettez à jour l’application et créez un fichier de transfert avec « $feature » dans les Réglages. Ou reconfigurez ce téléphone à partir d’une sauvegarde chiffrée de l’ordinateur.\n\nSi vous n’avez plus l’ancien téléphone, ces données ne peuvent pas être ouvertes. Vous pouvez réinitialiser et repartir de zéro.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Vos données sont toujours sur ce téléphone, mais leur clé de sécurité n’a pas suivi lors de la sauvegarde ou du changement de téléphone.\n\nSur votre ancien téléphone, mettez à jour l’application et créez un fichier de transfert avec « $feature » dans les Réglages.\n\nSi vous n’avez plus l’ancien téléphone, ces données ne peuvent pas être ouvertes. Vous pouvez réinitialiser et repartir de zéro.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'La réinitialisation supprime définitivement les données de ce téléphone. Cette action est irréversible.';

  @override
  String get sysRecoveryRetry => 'Réessayer';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Réinitialiser les données locales (destructif)';

  @override
  String get sysRecoveryResetTitle =>
      'Réinitialiser toutes les données locales ?';

  @override
  String get sysRecoveryResetWarning =>
      'Cette action supprimera DÉFINITIVEMENT toutes vos données locales de santé, financières et personnelles.';

  @override
  String get sysRecoveryResetIrreversible => 'Cette action est irréversible.';

  @override
  String get sysRecoveryCancel => 'Annuler';

  @override
  String get sysRecoveryResetEverything => 'TOUT RÉINITIALISER';

  @override
  String get sysRecoveryConfirmTitle => 'Confirmer la réinitialisation';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Veuillez saisir « $token » pour confirmer :';
  }

  @override
  String get sysRecoveryConfirm => 'Confirmer';

  @override
  String get safeRecoveryCriticalError => 'ERREUR CRITIQUE';

  @override
  String get safeRecoveryHeadline => 'Un problème est survenu.';

  @override
  String get safeRecoveryQuote =>
      '« LifeOS ne peut pas continuer en sécurité. Essayez de redémarrer l’application. »';

  @override
  String get safeRecoveryRestart => 'Redémarrer l’application';

  @override
  String get safeRecoveryResetLocal => 'Réinitialiser les données locales';

  @override
  String get safeRecoveryResetDialogTitle => 'Réinitialiser les données ?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Toutes les données locales seront supprimées. Cette action est irréversible.';

  @override
  String get safeRecoveryResetDialogCancel => 'Annuler';

  @override
  String get safeRecoveryResetDialogConfirm => 'Réinitialiser';

  @override
  String get backFabLabel => 'Retour';

  @override
  String get dosedTagAdd => 'Ajouter';

  @override
  String get aiConfirmReviewTitle => 'Vérifier les résultats de l’IA';

  @override
  String get aiConfirmActionsTitle => 'Confirmer les actions';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Confiance : $percent %';
  }

  @override
  String get aiConfirmCancel => 'Annuler';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Appliquer $count actions',
      one: 'Appliquer $count action',
      zero: 'Appliquer l’action',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Aucun objectif actif. Créez votre premier objectif ci-dessus.';

  @override
  String get educationPomodoroFocusTip =>
      'Protégez votre créneau de concentration : abordez votre tâche la plus difficile pendant cette session et gardez les distractions pour plus tard.';

  @override
  String get educationPomodoroFocusLabel => 'Session de concentration';

  @override
  String get educationPomodoroBreakLabel => 'Pause';

  @override
  String get educationPomodoroSessionsEmpty =>
      'Aucune étude enregistrée aujourd’hui.';

  @override
  String get educationPomodoroCourseLabel => 'MATIÈRE';

  @override
  String get educationPomodoroCoursePick => 'Choisir une matière';

  @override
  String get educationPomodoroNoCourses =>
      'Ajoutez d’abord une matière pour enregistrer votre temps de concentration et le retrouver dans les analyses.';

  @override
  String get educationPomodoroAddCourse => 'Ajouter une matière';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count créneaux de concentration terminés n’ont pas pu être enregistrés.',
      one: '1 créneau de concentration terminé n’a pas pu être enregistré.',
      zero:
          'Aucun créneau de concentration terminé en attente d’enregistrement.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'Enregistré aujourd’hui';

  @override
  String get educationPomodoroStatusDone => 'fait';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get stressLevelOptimal => 'Optimal – Prêt';

  @override
  String get stressLevelLow => 'Stress faible';

  @override
  String get stressLevelModerate => 'Charge modérée';

  @override
  String get stressLevelHigh => 'Contrainte élevée';

  @override
  String get stressLevelOverreached => 'Surmenage';

  @override
  String get stressFactorHrv => 'VFC (RMSSD)';

  @override
  String get stressFactorRestingHr => 'FC au repos';

  @override
  String get stressFactorSleepDebt => 'Dette de sommeil';

  @override
  String get stressFactorTrainingLoad => 'Charge d’entraînement';

  @override
  String get stressFactorNasaTlx => 'Subjectif (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Prêt';

  @override
  String get recoveryLevelModerate => 'Modérée';

  @override
  String get recoveryLevelFatigued => 'Fatigué';

  @override
  String get recoveryLevelRest => 'Repos';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'VFC sous votre référence, envisagez une journée légère';

  @override
  String get recoveryRecHrvSuppressed =>
      'VFC nettement diminuée, donnez la priorité au repos';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'FC au repos augmentée de $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Seulement ${hours}h de sommeil la nuit dernière';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Dette de sommeil cumulée de ${hours}h';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Charge d’entraînement élevée récemment, surveillez la récupération';

  @override
  String get recoveryRecGood =>
      'La récupération semble bonne, vous êtes prêt à vous entraîner';

  @override
  String get financeTodayNoTransactions => 'Aucune transaction aujourd’hui.';

  @override
  String get categoriesHeading => 'Catégories';

  @override
  String get brainMoodSaveFailed =>
      'Impossible d’enregistrer. Veuillez réessayer.';

  @override
  String get brainMoodScaleVeryBad => 'très mal';

  @override
  String get brainMoodScaleBad => 'mal';

  @override
  String get brainMoodScaleOkay => 'correct';

  @override
  String get brainMoodScaleGood => 'bien';

  @override
  String get brainMoodScaleVeryGood => 'très bien';

  @override
  String get brainEnergyScaleVeryLow => 'très faible';

  @override
  String get brainEnergyScaleLow => 'faible';

  @override
  String get brainEnergyScaleMedium => 'moyen';

  @override
  String get brainEnergyScaleHigh => 'élevé';

  @override
  String get brainEnergyScaleVeryHigh => 'très élevé';

  @override
  String get brainCycleSaveFailed =>
      'Impossible d’enregistrer. Veuillez réessayer.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Début du cycle. Accordez-vous de l’espace.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'L’énergie augmente. Une bonne période pour essayer de nouvelles choses.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Période d’énergie maximale.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Une phase de ralentissement. Privilégiez le repos.';

  @override
  String get brainCyclePhaseMenstrual => 'Menstruelle';

  @override
  String get brainCyclePhaseFollicular => 'Folliculaire';

  @override
  String get brainCyclePhaseOvulation => 'Ovulation';

  @override
  String get brainCyclePhaseLuteal => 'Lutéale';

  @override
  String get onboardingRecoAddFailed =>
      'Impossible d’ajouter. Veuillez réessayer.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '$count routine',
    );
    return '✓ $_temp0 et 1 programme ajoutés';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines ajoutées',
      one: '$count routine ajoutée',
    );
    return '✓ $_temp0';
  }

  @override
  String get onboardingRecoProgramSleepReset7 =>
      'Nouveau départ sommeil en 7 jours';

  @override
  String get onboardingRecoProgramMorningReset21 =>
      'Nouveau départ matinal en 21 jours';

  @override
  String get onboardingRecoProgramHabit66 => 'Nouvelle habitude en 66 jours';

  @override
  String get todayHydrationAddButton => 'Ajouter';

  @override
  String get healthInsightSleepDebtTitle => 'Dette de sommeil cumulée';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Une dette de sommeil de $hours heures a été détectée sur la semaine écoulée. L’AASM recommande au moins 7 heures par nuit.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Visez 30 à 60 minutes de sommeil supplémentaires pendant les prochaines nuits';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Gardez des horaires de sommeil réguliers';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Limitez les écrans une heure avant le coucher';

  @override
  String get healthInsightLoadSpikeTitle =>
      'Hausse brutale de la charge d’entraînement';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'La charge d’entraînement hebdomadaire a augmenté de $percent % par rapport à la semaine précédente. Une hausse rapide peut augmenter le risque de blessure.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Envisagez une séance plus légère ou une journée de récupération active';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Surveillez toute fatigue inhabituelle ou gêne articulaire';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Augmentez progressivement la charge d’entraînement de 10 à 15 % par semaine';

  @override
  String get healthInsightStressHighTitle => 'Stress élevé détecté';

  @override
  String healthInsightStressHighReason(int score) {
    return 'Votre score de stress est de $score/100.';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Essayez un exercice de respiration de 5 minutes';

  @override
  String get healthInsightStressHighStep2 =>
      'Si possible, faites une courte marche dehors';

  @override
  String get healthInsightStressHighStep3 =>
      'Envisagez de noter les causes de votre stress pour mieux en prendre conscience';

  @override
  String get healthInsightNutritionTitle => 'Nutrition éloignée de l’objectif';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Votre score de conformité nutritionnelle est de $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Revoyez vos objectifs caloriques et de macronutriments';

  @override
  String get healthInsightNutritionStep2 =>
      'Planifiez vos repas pour les 2 à 3 prochains jours';

  @override
  String get healthInsightNutritionStep3 =>
      'Si le suivi est difficile, concentrez-vous d’abord sur les protéines';

  @override
  String get healthInsightCardioTitle => 'Indicateurs cardiométaboliques';

  @override
  String get healthInsightCardioReason =>
      'Certains indicateurs cardiométaboliques sont hors de l’intervalle normal.';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return 'Votre tension artérielle moyenne de $systolic/$diastolic mmHg est hors de l’intervalle normal.';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'Votre HbA1c de $value est hors de l’intervalle normal.';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return 'Votre tension artérielle moyenne de $systolic/$diastolic mmHg et votre HbA1c de $hba1c sont hors de l’intervalle normal.';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Discutez de ces tendances avec votre professionnel de santé';

  @override
  String get healthInsightCardioStep2 => 'Poursuivez un suivi régulier';

  @override
  String get healthInsightCardioDisclaimer =>
      'Il ne s’agit pas d’un diagnostic médical. Consultez un professionnel de santé pour une interprétation clinique.';

  @override
  String get healthInsightSystemStrainTitleHigh =>
      'Contrainte physiologique forte';

  @override
  String get healthInsightSystemStrainTitleElevated =>
      'Contrainte physiologique accrue';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Score composite de contrainte : $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Plusieurs signaux de stress détectés.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Privilégiez au moins 8 heures de sommeil cette nuit';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Envisagez une journée de repos ou de récupération active';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Réduisez la caféine et les stimulants';

  @override
  String get healthInsightAutonomicTitle => 'Activité sympathique accrue';

  @override
  String get healthInsightAutonomicStep1 =>
      'Pratiquez la respiration profonde ou carrée (rythme 4-7-8)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Limitez temporairement l’entraînement à haute intensité';

  @override
  String get healthInsightAutonomicStep3 =>
      'Favorisez l’activation parasympathique : balades dans la nature, méditation';

  @override
  String get healthInsightCardioRiskTitle => 'Risque cardiométabolique accru';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Score de risque : $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Plusieurs facteurs de risque identifiés.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Discutez de votre profil de risque avec votre professionnel de santé';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Concentrez-vous sur les facteurs modifiables : activité physique, alimentation, gestion du stress';

  @override
  String get healthInsightCrpSpikeTitle => 'Pic d’inflammation détecté';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Surveillez les symptômes et notez toute maladie';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Assurez-vous d’un repos et d’une récupération suffisants';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Envisagez un contrôle de la CRP dans 2 à 4 semaines';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépistages à prévoir',
      one: '$count dépistage à prévoir',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous avez $count dépistages préventifs qui pourraient être à programmer.',
      one:
          'Vous avez $count dépistage préventif qui pourrait être à programmer.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Consultez votre calendrier de dépistage dans la chronologie de santé';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Prenez rendez-vous pour les contrôles en retard avec votre professionnel de santé';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Rappels généraux de prévention. Votre professionnel de santé détermine le calendrier réel des dépistages.';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return 'Score : $score/100.';
  }

  @override
  String get healthInsightFitnessLowTitle => 'Condition physique à surveiller';

  @override
  String get healthInsightFitnessModerateTitle =>
      'Condition physique à améliorer';

  @override
  String get healthInsightStrengthLowTitle => 'Force à surveiller';

  @override
  String get healthInsightStrengthModerateTitle => 'Force à améliorer';

  @override
  String get healthInsightSleepLowTitle => 'Sommeil à surveiller';

  @override
  String get healthInsightSleepModerateTitle => 'Sommeil à améliorer';

  @override
  String get healthInsightNutritionLowTitle => 'Nutrition à surveiller';

  @override
  String get healthInsightNutritionModerateTitle => 'Nutrition à améliorer';

  @override
  String get healthInsightStressLowTitle => 'Stress à surveiller';

  @override
  String get healthInsightStressModerateTitle => 'Stress à améliorer';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Santé cardiométabolique à surveiller';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Santé cardiométabolique à améliorer';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Visez au moins 150 min d’activité modérée par semaine (OMS)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Commencez par des marches de 10 minutes et augmentez progressivement';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Visez au moins 2 jours de renforcement musculaire par semaine (OMS)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Privilégiez les mouvements polyarticulaires pour les grands groupes musculaires';

  @override
  String get healthInsightSleepActionStep1 =>
      'Visez au moins 7 heures par nuit (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Gardez des horaires de sommeil réguliers';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Enregistrez vos repas régulièrement pour améliorer le suivi';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Concentrez-vous d’abord sur vos objectifs de protéines';

  @override
  String get healthInsightStressActionStep1 =>
      'Consultez vos relevés récents de stress.';

  @override
  String get healthInsightStressActionStep2 =>
      'Essayez la respiration ou la méditation 5 min par jour';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Poursuivez un suivi régulier';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Consultez un professionnel de santé pour l’interprétation';

  @override
  String get screeningAnnualCheckupTitle => 'Bilan de santé annuel';

  @override
  String get screeningAnnualCheckupRationale =>
      'Recommandé chaque année pour tous les adultes.';

  @override
  String get screeningBloodPanelTitle => 'Bilan sanguin annuel';

  @override
  String get screeningBloodPanelRationale =>
      'Analyse sanguine complète annuelle pour le suivi de référence.';

  @override
  String get screeningDentalTitle => 'Contrôle dentaire';

  @override
  String get screeningDentalRationale =>
      'Recommandé tous les 6 mois pour la santé bucco-dentaire.';

  @override
  String get screeningEyeExamTitle => 'Examen de la vue';

  @override
  String get screeningEyeExamRationale =>
      'Un examen de la vue est recommandé tous les 1 à 2 ans.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Un examen annuel de la vue est recommandé à partir de 60 ans.';

  @override
  String get screeningBloodPressureTitle =>
      'Contrôle de la pression artérielle';

  @override
  String get screeningBloodPressureRationale =>
      'Un suivi régulier de la pression artérielle est recommandé pour tous les adultes.';

  @override
  String get screeningLipidPanelTitle => 'Bilan lipidique';

  @override
  String get screeningLipidPanelRationale =>
      'Dépistage lipidique tous les 4 à 6 ans pour les adultes de moins de 40 ans.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Un bilan lipidique annuel est recommandé à partir de 40 ans.';

  @override
  String get screeningDiabetesTitle =>
      'Dépistage du diabète (HbA1c/glycémie à jeun)';

  @override
  String get screeningDiabetesRationale =>
      'Un dépistage du diabète tous les 3 ans est recommandé à partir de 35 ans.';

  @override
  String get screeningColonTitle => 'Dépistage du cancer colorectal';

  @override
  String get screeningColonRationale =>
      'Le dépistage colorectal est recommandé à partir de 45 ans.';

  @override
  String get screeningSkinTitle => 'Dépistage du cancer de la peau';

  @override
  String get screeningSkinRationale =>
      'Un examen annuel de la peau est recommandé.';

  @override
  String get healthAnalyticsEmpty =>
      'Les données de santé sont encore insuffisantes pour les analyses. Au fil de vos saisies d’activité, de sommeil et de nutrition, des observations personnalisées apparaîtront ici.';

  @override
  String get genericError => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get paywallUpgradeCta => 'Mettre à niveau';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Résumé mensuel';

  @override
  String get paywallLabelHealthAnalytics => 'Analyses de santé';

  @override
  String get paywallLabelEducationAnalytics => 'Analyses des études';

  @override
  String get appShellOfflineBanner =>
      'Hors ligne — vos modifications sont enregistrées localement';

  @override
  String get paywallLabelAiJournal => 'Journal IA';

  @override
  String get lifeJournalSaveFailed =>
      'Impossible d’enregistrer : votre texte est toujours dans le champ. Réessayez.';

  @override
  String get paywallLabelTrackers => 'Mesures';

  @override
  String get paywallLabelCrossDomain => 'Observations entre domaines';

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
    return '$value j';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get routineTypeAvoidLabel => 'Arrêter';

  @override
  String get bloodCategoryHematology => 'Hématologie';

  @override
  String get bloodCategoryMetabolic => 'Métabolisme';

  @override
  String get bloodCategoryLipid => 'Lipides';

  @override
  String get bloodCategoryLiver => 'Foie';

  @override
  String get bloodCategoryKidney => 'Reins';

  @override
  String get bloodCategoryThyroid => 'Thyroïde';

  @override
  String get bloodCategoryHormone => 'Hormones';

  @override
  String get bloodCategoryVitamin => 'Vitamines';

  @override
  String get bloodCategoryMineral => 'Minéraux';

  @override
  String get bloodCategoryInflammation => 'Inflammation';

  @override
  String get bloodCategoryCardiac => 'Cardiaque';

  @override
  String get meditationLevelBeginner => 'Débutant';

  @override
  String get meditationLevelIntermediate => 'Intermédiaire';

  @override
  String get meditationLevelAdvanced => 'Avancé';

  @override
  String get meditationProg1Title => 'Pleine conscience en 7 jours';

  @override
  String get meditationProg1Style => 'Pleine conscience';

  @override
  String get meditationProg1Duration => '7 jours × 10 min';

  @override
  String get meditationProg1Desc =>
      'Revenir au souffle, parcourir le corps et observer le moment présent.';

  @override
  String get meditationProg1S1 => 'Jour 1 — Simplement respirer (10 min)';

  @override
  String get meditationProg1S2 => 'Jour 2 — Balayage corporel (10 min)';

  @override
  String get meditationProg1S3 => 'Jour 3 — Observer les pensées (12 min)';

  @override
  String get meditationProg1S4 => 'Jour 4 — Attention aux sons (10 min)';

  @override
  String get meditationProg1S5 => 'Jour 5 — Méditation en marchant (15 min)';

  @override
  String get meditationProg1S6 => 'Jour 6 — Attention ouverte (15 min)';

  @override
  String get meditationProg1S7 => 'Jour 7 — Gratitude et intention (12 min)';

  @override
  String get meditationProg2Title => 'Metta (bienveillance)';

  @override
  String get meditationProg2Style => 'Bienveillance';

  @override
  String get meditationProg2Duration => '14 jours × 12 min';

  @override
  String get meditationProg2Desc =>
      'Adresser de la compassion d’abord à soi-même, puis à ses proches et enfin à tous.';

  @override
  String get meditationProg2S1 => 'Semaine 1 — Bienveillance envers soi-même';

  @override
  String get meditationProg2S2 =>
      'Semaine 2 — Envers les proches, les inconnus et tout le monde';

  @override
  String get meditationProg3Title => 'Programme de respiration';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 jours × 15 min';

  @override
  String get meditationProg3Desc =>
      'Techniques 4-7-8, respiration carrée et respiration alternée.';

  @override
  String get meditationProg3S1 => 'Semaine 1 — Respiration 4-7-8';

  @override
  String get meditationProg3S2 => 'Semaine 2 — Respiration carrée (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'Semaine 3 — Nadi Shodhana (narines alternées)';

  @override
  String get meditationProg4Title => 'Méditation pour le sommeil';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Flexible × 20 min';

  @override
  String get meditationProg4Desc =>
      'Détendre tout le corps au lit et se laisser glisser vers le sommeil.';

  @override
  String get meditationProg4S1 => 'Balayage corporel (20 min)';

  @override
  String get meditationProg4S2 => 'Rotation Yoga Nidra (20 min)';

  @override
  String get meditationProg4S3 => 'Comptage et respiration (15 min)';

  @override
  String get meditationProg5Title => 'Développer la concentration';

  @override
  String get meditationProg5Style => 'Concentration';

  @override
  String get meditationProg5Duration => '30 jours × 12 min';

  @override
  String get meditationProg5Desc =>
      'Concentration sur un point unique et attention soutenue.';

  @override
  String get meditationProg5S1 => 'Semaine 1 — Observer la flamme d’une bougie';

  @override
  String get meditationProg5S2 => 'Semaine 2 — Répéter un mantra';

  @override
  String get meditationProg5S3 => 'Semaine 3 — Compter (1–10)';

  @override
  String get meditationProg5S4 => 'Semaine 4 — Attention ouverte';

  @override
  String get meditationProg6Title => 'Vipassana (vision pénétrante)';

  @override
  String get meditationProg6Style => 'Vision pénétrante';

  @override
  String get meditationProg6Duration => '60 jours × 30 min';

  @override
  String get meditationProg6Desc =>
      'Observer la nature changeante des pensées et des sensations.';

  @override
  String get meditationProg6S1 => 'Mois 1 — Anapana (attention au souffle)';

  @override
  String get meditationProg6S2 => 'Mois 2 — Vipassana (sensations corporelles)';

  @override
  String legalLastUpdated(String date) {
    return 'Dernière mise à jour : $date';
  }

  @override
  String get legalPrivacyTitle => 'Politique de confidentialité';

  @override
  String get legalPrivacyUpdatedDate => '30 décembre 2026';

  @override
  String get legalPrivacyContact =>
      'Pour toute demande de suppression, de portabilité ou d’opposition : support@yulalab.com — réponse sous 30 jours conformément au RGPD/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Données que nous collectons';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS traite principalement vos données de santé, financières, d’études et de vie sur votre appareil. Si vous créez un compte, votre adresse e-mail et vos données d’authentification sont stockées dans Supabase. L’application utilise un identifiant d’appareil aléatoire pour distinguer les installations et les conflits de synchronisation.';

  @override
  String get legalPrivacyS1P2 => 'Données susceptibles d’être collectées :';

  @override
  String get legalPrivacyS1P3 =>
      '• Compte : adresse e-mail, mot de passe haché';

  @override
  String get legalPrivacyS1P4 =>
      '• Santé : les données de sommeil, d\'entraînement, de nutrition, de médicaments et de constantes que vous saisissez vous-même. Avec votre autorisation, LifeOS lit dans Apple Health / Health Connect uniquement les pas, le sommeil et les entraînements ; il ne lit les jours de règles que si vous l\'autorisez séparément dans le suivi du cycle. LifeOS n\'écrit rien dans ces apps.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finances : transactions, budgets, objectifs et abonnements';

  @override
  String get legalPrivacyS1P6 =>
      '• Vie : habitudes, journal, gratitude, vision';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnostic : les rapports d’erreur Sentry ne sont envoyés que si vous activez explicitement les rapports de plantage. Les champs utilisateur et e-mail sont retirés avant l’envoi ; des informations techniques sur l’appareil, le système d’exploitation et l’erreur peuvent subsister.';

  @override
  String get legalPrivacyS1P8 =>
      '• IA : le traitement de texte en ligne nécessite un accord distinct pour chaque demande. L’écran d’accord présente le texte sélectionné, toute date de référence locale, le fournisseur et le modèle. Le consentement à la synchronisation cloud n’autorise pas le partage avec l’IA.';

  @override
  String get legalPrivacyS1P9 =>
      '• Identifiant technique : identifiant d’appareil aléatoire, version de l’application et informations d’état de synchronisation';

  @override
  String get legalPrivacyS2Heading => '2. Stockage des données';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS conserve les données dans le stockage local de l’application. La protection dépend de la plateforme et du type de stockage ; les réglages du cerveau indiquent l’état actuel du stockage. La synchronisation cloud facultative reste désactivée jusqu’à votre activation.';

  @override
  String get legalPrivacyS2P2 =>
      'Si vous activez explicitement la synchronisation cloud, les contenus de suivi pris en charge, l’identifiant d’appareil et les horodatages sont envoyés à Supabase. L’accès est limité par l’identité du compte et la sécurité au niveau des lignes ; aucune garantie absolue d’accès ou de disponibilité n’est donnée pour un système en ligne.';

  @override
  String get legalPrivacyS3Heading => '3. Services tiers';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (compte et synchronisation facultative) : traite l’adresse e-mail et les données d’authentification, ainsi que les contenus de suivi pris en charge et les champs techniques de synchronisation lorsque celle-ci est activée.';

  @override
  String get legalPrivacyS3P2 =>
      '• L’IA en ligne est facultative et nécessite un accord distinct sur le texte exact de chaque demande. La saisie manuelle fonctionne sans IA.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (diagnostic facultatif) : peut envoyer des événements d’erreur et de performance uniquement si vous activez explicitement les rapports de plantage. Le suivi automatique des sessions est désactivé ; les champs utilisateur et e-mail sont retirés, mais un contexte technique peut subsister.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing : gestion des abonnements.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect : lecture uniquement avec votre autorisation.';

  @override
  String get legalPrivacyS4Heading => '4. Utilisation des données par l’IA';

  @override
  String get legalPrivacyS4P1 =>
      'Lorsque l’IA en ligne est disponible, le texte approuvé passe par la passerelle LifeOS authentifiée vers le fournisseur nommé dans l’écran d’accord. Seuls le texte sélectionné et la date de référence nécessaire sont envoyés ; les données enregistrées, l’audio et les photos ne sont pas joints automatiquement. Les identifiants de demande, de compte et de session, les horodatages de quota et les compteurs de jetons et de coûts sont conservés par la passerelle pour contrôler les accès et l’utilisation ; les requêtes brutes et les réponses du modèle ne sont pas stockées dans son registre de quotas. Le traitement par le fournisseur est soumis à ses conditions applicables. La saisie manuelle locale ne nécessite ni IA ni synchronisation cloud.';

  @override
  String get legalPrivacyS5Heading => '5. Vos droits au titre du RGPD / KVKK';

  @override
  String get legalPrivacyS5P1 =>
      'Le RGPD et le KVKK vous accordent les droits suivants :';

  @override
  String get legalPrivacyS5P2 =>
      '• Accéder à vos données et en demander une copie (Moi → Exporter)';

  @override
  String get legalPrivacyS5P3 => '• Rectifier vos données';

  @override
  String get legalPrivacyS5P4 =>
      '• Demander la suppression de votre compte et de vos données (Réglages → Compte → Supprimer définitivement mon compte, ou les étapes de suppression sur le Web). Un résultat local ne prouve pas la suppression à distance ; attendez une confirmation distincte. Les reçus de suppression, journaux d’erreurs de service, données de sécurité ou d’audit et historiques de facturation des boutiques peuvent être conservés si le fonctionnement du service ou la loi l’exigent.';

  @override
  String get legalPrivacyS5P5 => '• Vous opposer au traitement';

  @override
  String get legalPrivacyS5P6 =>
      '• Transférer vos données vers un autre service (exportation JSON)';

  @override
  String get legalPrivacyS6Heading => '6. Confidentialité des enfants';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS est réservé aux adultes. Vous devez avoir 18 ans ou plus pour l’utiliser.';

  @override
  String get legalPrivacyS7Heading => '7. Modifications';

  @override
  String get legalPrivacyS7P1 =>
      'En cas de modification de cette politique, nous vous informerons dans l’application. Pour les changements importants, nous demanderons à nouveau votre consentement.';

  @override
  String get legalTermsTitle => 'Conditions de service';

  @override
  String get legalTermsUpdatedDate => '20 octobre 2026';

  @override
  String get legalTermsContact =>
      'Pour les questions juridiques et réclamations : support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Description du service';

  @override
  String get legalTermsS1P1 =>
      'LifeOS est un système d’exploitation personnel qui vous aide à suivre vos données de santé, financières, d’études, de vie et de véhicule dans une seule application. Il est fourni uniquement à titre informatif et ne constitue PAS un conseil médical, financier ou juridique.';

  @override
  String get legalTermsS2Heading => '2. Responsabilité du compte';

  @override
  String get legalTermsS2P1 =>
      'Vous êtes responsable de la sécurité de votre compte et de la confidentialité de votre mot de passe. Prévenez-nous dès que possible en cas d’utilisation non autorisée de votre compte.';

  @override
  String get legalTermsS3Heading => '3. Abonnements et frais';

  @override
  String get legalTermsS3P1 =>
      'Les fonctions essentielles de LifeOS sont gratuites. Les noms des offres disponibles, périodes de facturation, prix et disponibilités à la vente sont exactement ceux affichés par l’interface d’achat signée de l’App Store ou de Google Play au moment de l’achat. Les achats antérieurs peuvent aussi être reconnus pour une restauration ou une migration ; ce document ne constitue pas une proposition d’offre précise.';

  @override
  String get legalTermsS3P2 =>
      'Les abonnements se renouvellent automatiquement selon le prix, la période de facturation et les conditions de renouvellement affichés par votre boutique. Gérez ou résiliez le renouvellement avant la prochaine date de facturation, conformément aux conditions de cette boutique. Désinstaller LifeOS ou supprimer votre compte LifeOS ne résilie pas automatiquement un abonnement souscrit dans une boutique.';

  @override
  String get legalTermsS3P3 =>
      'Utilisez la boutique où vous avez effectué l’achat pour gérer votre abonnement ou demander un remboursement. Apple : https://support.apple.com/118428 et https://support.apple.com/118223. Google Play : https://support.google.com/googleplay/answer/7018481 et https://support.google.com/googleplay/answer/2479637. L’éligibilité au remboursement et les règles de résiliation varient selon le pays ou la région. Vos droits légaux impératifs restent inchangés.';

  @override
  String get legalTermsS4Heading => '4. Utilisations interdites';

  @override
  String get legalTermsS4P1 =>
      'Les utilisations suivantes de LifeOS sont interdites :';

  @override
  String get legalTermsS4P2 => '• Activités illégales';

  @override
  String get legalTermsS4P3 =>
      '• Accès non autorisé aux données d’autres utilisateurs';

  @override
  String get legalTermsS4P4 => '• Ingénierie inverse du service';

  @override
  String get legalTermsS4P5 =>
      '• Spam, création de faux comptes, collecte automatisée de données';

  @override
  String get legalTermsS5Heading => '5. Avertissement médical / financier';

  @override
  String get legalTermsS5P1 =>
      'Les suggestions de santé et observations de l’IA de LifeOS sont uniquement informatives. Consultez votre médecin pour toute question médicale et un conseiller financier pour vos décisions financières.';

  @override
  String get legalTermsS6Heading => '6. Limitation de responsabilité';

  @override
  String get legalTermsS6P1 =>
      'LifeOS est fourni « en l’état ». Son fonctionnement ininterrompu ou sans erreur n’est pas garanti. Nous déclinons toute responsabilité en cas de perte de données ou de dommages directs ou indirects ; des sauvegardes régulières sont recommandées.';

  @override
  String get legalTermsS7Heading => '7. Résiliation';

  @override
  String get legalTermsS7P1 =>
      'En cas de violation de ces conditions, nous nous réservons le droit de suspendre ou de fermer votre compte. Vous pouvez aussi le supprimer à tout moment (Réglages → Compte → Supprimer définitivement mon compte).';

  @override
  String get legalTermsS8Heading => '8. Droit applicable';

  @override
  String get legalTermsS8P1 =>
      'Ces conditions sont régies par le droit de la République de Türkiye. Les litiges relèvent de la compétence des tribunaux d’Istanbul.';

  @override
  String get routerMissingDateParam => 'Paramètre de date manquant';

  @override
  String get routerMissingTrackerId => 'Identifiant de mesure manquant';

  @override
  String get routerMissingTaskId => 'Identifiant de tâche manquant';

  @override
  String get routerNotFoundTitle => 'Page introuvable';

  @override
  String routerNotFoundMessage(String location) {
    return 'Nous n’avons pas trouvé ce que vous cherchiez.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Aller à l’accueil';

  @override
  String get homeDomainAssets => 'Biens';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count biens',
      one: '$count bien',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échéances',
      one: '$count échéance',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Biens';

  @override
  String get assetsEmpty =>
      'Aucun bien pour le moment. Ajoutez le premier : véhicule, appareil ou tout autre objet à suivre.';

  @override
  String get assetsEmptyCta => 'Ajouter un bien';

  @override
  String get assetsKindVehicle => 'Véhicule';

  @override
  String get assetsKindAppliance => 'Appareil électroménager';

  @override
  String get assetsKindElectronics => 'Électronique';

  @override
  String get assetsKindOther => 'Autre';

  @override
  String get assetsFuelGasoline => 'Essence';

  @override
  String get assetsFuelDiesel => 'Diesel';

  @override
  String get assetsFuelHybrid => 'Hybride';

  @override
  String get assetsFuelEv => 'Électrique (VE)';

  @override
  String get assetsFuelLpg => 'GPL';

  @override
  String get assetsFuelOther => 'Autre';

  @override
  String get assetsFieldName => 'Nom';

  @override
  String get assetsFieldPurchaseDate => 'Date d’achat (facultatif)';

  @override
  String get assetsFieldPurchaseCost => 'Coût d’achat (facultatif)';

  @override
  String get assetsFieldWarrantyUntil => 'Garantie jusqu’au (facultatif)';

  @override
  String get assetsFieldInsuranceRenewal =>
      'Renouvellement d’assurance (facultatif)';

  @override
  String get assetsFieldSerialNo => 'Numéro de série (facultatif)';

  @override
  String get assetsFieldMake => 'Marque';

  @override
  String get assetsFieldModel => 'Modèle';

  @override
  String get assetsFieldModelYear => 'Année du modèle';

  @override
  String get assetsFieldMileage => 'Kilométrage (km)';

  @override
  String get assetsSectionVehicleDetails => 'Détails du véhicule';

  @override
  String get assetsSave => 'Enregistrer';

  @override
  String get assetsFormAddTitle => 'Ajouter un bien';

  @override
  String get assetsFormEditTitle => 'Modifier le bien';

  @override
  String get assetsValidationNameRequired => 'Le nom est obligatoire';

  @override
  String get assetsEditButton => 'Modifier';

  @override
  String get assetsSectionReminders => 'RAPPELS';

  @override
  String get assetsSectionRecords => 'ENREGISTREMENTS';

  @override
  String get assetsReminderKindOilChange => 'Vidange';

  @override
  String get assetsReminderKindInspection => 'Contrôle technique';

  @override
  String get assetsReminderKindTireSeasonal => 'Pneus saisonniers';

  @override
  String get assetsReminderKindBattery12v => 'Batterie 12 V';

  @override
  String get assetsReminderKindBrakeFluid => 'Liquide de frein';

  @override
  String get assetsReminderKindService => 'Entretien';

  @override
  String get assetsReminderKindCustom => 'Rappel';

  @override
  String get assetsReminderWarranty => 'Fin de garantie';

  @override
  String get assetsReminderInsurance => 'Renouvellement d’assurance';

  @override
  String get assetsDueBadge => 'à échéance';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dans $days jours',
      one: 'dans $days jour',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '$km km restants',
      one: '$km km restant',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Configurer le calendrier d’entretien';

  @override
  String get assetsApplyTemplatesSub =>
      'Ajoute des rappels standard (vidange, pneus, contrôle technique…) selon la motorisation du véhicule.';

  @override
  String get assetsApplyTemplatesDone =>
      'Rappels d’entretien programmés : ils apparaîtront ici à l’approche des échéances.';

  @override
  String get assetsRemindersEmpty => 'Aucun rappel pour le moment.';

  @override
  String get assetsRecordsEmpty => 'Aucun enregistrement pour le moment.';

  @override
  String get assetsRecordAdd => 'Ajouter un enregistrement';

  @override
  String get assetsRecordTypeService => 'Entretien';

  @override
  String get assetsRecordTypeFuel => 'Carburant';

  @override
  String get assetsRecordTypeCharge => 'Recharge';

  @override
  String get assetsRecordTypeInsurance => 'Assurance';

  @override
  String get assetsRecordTypeTax => 'Taxe';

  @override
  String get assetsRecordTypeRepair => 'Réparation';

  @override
  String get assetsRecordTypeInspection => 'Contrôle technique';

  @override
  String get assetsRecordTypeOther => 'Autre';

  @override
  String get assetsRecordFieldAmount => 'Montant (facultatif)';

  @override
  String get assetsRecordFieldDate => 'Date';

  @override
  String get assetsRecordFieldOdometer =>
      'Compteur kilométrique (km, facultatif)';

  @override
  String get assetsRecordFieldEnergy => 'Énergie (kWh, facultatif)';

  @override
  String get assetsRecordFieldNote => 'Note (facultatif)';

  @override
  String get assetsDeleteConfirmTitle => 'Supprimer le bien ?';

  @override
  String get assetsDeleteConfirmBody =>
      'Ses enregistrements et rappels seront également supprimés. Cette action est irréversible.';

  @override
  String get assetsDeleteConfirmConfirm => 'Supprimer';

  @override
  String get assetsDeleteConfirmCancel => 'Annuler';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Supprimer l’enregistrement ?';

  @override
  String get assetsRecordDeleteConfirmBody => 'Cette action est irréversible.';

  @override
  String get assetsMileageUpdate => 'Actualiser le kilométrage';

  @override
  String get assetsMileageUpdateField => 'Kilométrage actuel (km)';

  @override
  String get assetsRecordFinanceToggle =>
      'Enregistrer aussi comme dépense dans Finances';

  @override
  String get assetsRecordFinanceSnack =>
      'Enregistrement ajouté · Saisi dans Finances';

  @override
  String get assetsRecordBridgedTag => 'Dans Finances';

  @override
  String get assetsDueNotifTitle =>
      'Une échéance approche pour l’un de vos biens';

  @override
  String get assetsDueNotifBody =>
      'Consultez ses rappels : rien n’est enregistré sans vous.';

  @override
  String get importTitle => 'Importer des données';

  @override
  String get importIntro =>
      'Vos données vous appartiennent. Importez un fichier exporté depuis une autre application : vous pourrez voir et approuver chaque ligne avant tout ajout dans LifeOS.';

  @override
  String get importSupportedFormats =>
      'Formats pris en charge : Fuelio · Drivvo · Daylio · Loop Habit Tracker · CSV générique';

  @override
  String get importPickFile => 'Choisir un fichier';

  @override
  String get importDrivvoUnsupported =>
      'Nous n’avons pas pu identifier la variante de ce fichier Drivvo. Partagez-le avec nous pour que nous puissions le prendre en charge.';

  @override
  String get importGenericPreviewTitle => '5 premières lignes';

  @override
  String get importHasHeader => 'La première ligne est un en-tête';

  @override
  String get importColumnDate => 'Date *';

  @override
  String get importColumnAmount => 'Montant *';

  @override
  String get importColumnType => 'Type';

  @override
  String get importColumnCategory => 'Catégorie';

  @override
  String get importColumnNote => 'Note';

  @override
  String get importColumnNone => 'Aucun';

  @override
  String importColumnGeneric(int index) {
    return 'Colonne $index';
  }

  @override
  String get importPreviewButton => 'Aperçu';

  @override
  String importPreviewCounts(int read, int errors) {
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read lignes lues',
      one: '$read ligne lue',
    );
    String _temp1 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors erreurs',
      one: '$errors erreur',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Ligne $line : $reason';
  }

  @override
  String get importReasonBadDate => 'Impossible de lire la date';

  @override
  String get importReasonBadNumber => 'Impossible de lire le nombre';

  @override
  String get importReasonMissingField => 'Un champ obligatoire est absent';

  @override
  String get importReasonUnknownMood => 'Libellé d’humeur non reconnu';

  @override
  String get importReasonEmptyRow => 'Ligne vide';

  @override
  String get importReasonTooFewColumns => 'Nombre de colonnes insuffisant';

  @override
  String get importWarnMultiVehicle =>
      'Ce fichier contient plusieurs véhicules : seuls les enregistrements du premier ont été lus.';

  @override
  String importFormatDetected(String format) {
    return 'Format : $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => 'CSV générique';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Véhicule cible';

  @override
  String get importTargetVehicleMissing =>
      'Ajoutez d’abord un véhicule dans Biens : les lignes de carburant et de coût nécessitent une cible.';

  @override
  String get importTargetVehicleMissingCta => 'Aller à Biens';

  @override
  String get importTargetHabitsTitle => 'Correspondance des habitudes';

  @override
  String get importSkipHabit => 'Passer';

  @override
  String get importIncludeDuplicates => 'Ajouter aussi les doublons';

  @override
  String get importIncludeDuplicatesWarn =>
      'Les lignes en double seront aussi ajoutées : les totaux quotidiens peuvent être gonflés.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply à écrire · $duplicate doublons · $noTarget sans cible';
  }

  @override
  String get importDecisionApply => 'Appliquer';

  @override
  String get importDecisionDuplicate => 'Doublon';

  @override
  String get importDecisionNoTarget => 'Sans cible';

  @override
  String get importApplyCta => 'Importer';

  @override
  String get importResultTitle => 'Importation terminée';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: '$written écrites',
      one: '$written écrite',
    );
    String _temp1 = intl.Intl.pluralLogic(
      duplicates,
      locale: localeName,
      other: '$duplicates doublons ignorés',
      one: '$duplicates doublon ignoré',
    );
    String _temp2 = intl.Intl.pluralLogic(
      noTarget,
      locale: localeName,
      other: '$noTarget lignes sans cible ignorées',
      one: '$noTarget ligne sans cible ignorée',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String importResultByKind(String parts) {
    return 'Importé : $parts';
  }

  @override
  String get importKindFinanceExpense => 'dépenses';

  @override
  String get importKindFinanceIncome => 'entrées de revenus';

  @override
  String get importKindMood => 'entrées d’humeur';

  @override
  String get importKindFuelRecord => 'pleins de carburant';

  @override
  String get importKindCostRecord => 'enregistrements de dépenses';

  @override
  String get importKindHabitCheck => 'validations d’habitudes';

  @override
  String get importDoneCta => 'Terminé';

  @override
  String get importRestartCta => 'Importer un autre fichier';

  @override
  String get settingsRowImportTitle => 'Importer des données';

  @override
  String get settingsRowImportSub =>
      'Importer des données de Fuelio, Daylio, Loop ou d’un fichier CSV';

  @override
  String get yourDataNoLockIn =>
      'Vos données vous appartiennent : exportez-les à tout moment ou importez-les depuis une autre application.';

  @override
  String get exportNoLockInIntro =>
      'Sans dépendance : tout ce que vous exportez ici vous appartient.';

  @override
  String get importMoodMapTitle => 'Associez vos libellés d’humeur';

  @override
  String get importMoodMapSub =>
      'Ce fichier utilise des libellés d’humeur personnalisés non reconnus par défaut. Associez chacun à un niveau ou ignorez-le.';

  @override
  String get importMoodMapSkip => 'Passer';

  @override
  String get importMoodLevel1 => '1 Très mal';

  @override
  String get importMoodLevel2 => '2 Mal';

  @override
  String get importMoodLevel3 => '3 Bof';

  @override
  String get importMoodLevel4 => '4 Bien';

  @override
  String get importMoodLevel5 => '5 Super';

  @override
  String get importMoodMapContinue => 'Continuer';

  @override
  String get importDecimalSep => 'Séparateur décimal';

  @override
  String get importDecimalSepAuto => 'Automatique';

  @override
  String get importDecimalSepDot => 'Point (1234.56)';

  @override
  String get importDecimalSepComma => 'Virgule (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Nombre ambigu — choisissez un séparateur décimal';

  @override
  String get importWarnMultiMood =>
      'Certains jours comportaient plusieurs humeurs : seule la dernière du fichier a été conservée.';

  @override
  String get coursesTitle => 'Cours';

  @override
  String get coursesEmpty =>
      'Aucun cours pour le moment. Ajoutez le premier : cours scolaire, formation en ligne ou livre étudié.';

  @override
  String get coursesEmptyCta => 'Ajouter un cours';

  @override
  String get booksAddCta => 'Ajouter un livre';

  @override
  String get booksEditTitle => 'Modifier le livre';

  @override
  String get courseFormAddTitle => 'Ajouter un cours';

  @override
  String get courseFormEditTitle => 'Modifier le cours';

  @override
  String get courseFormFieldName => 'Nom';

  @override
  String get courseFormFieldPlatform => 'Plateforme (facultatif)';

  @override
  String get courseFormFieldStartDate => 'Date de début';

  @override
  String get courseFormFieldEndDate => 'Date de fin (facultatif)';

  @override
  String get courseFormFieldProgress => 'Progression (%)';

  @override
  String get courseFormFieldCertificateUrl => 'URL du certificat (facultatif)';

  @override
  String get courseFormSave => 'Enregistrer';

  @override
  String get courseFormValidationNameRequired => 'Le nom est obligatoire';

  @override
  String get courseFormValidationCertificateUrl =>
      'Saisissez un lien valide (commençant par http:// ou https://)';

  @override
  String get courseFormValidationEndDate =>
      'La date de fin ne peut pas précéder la date de début';

  @override
  String get courseTypeSchool => 'École';

  @override
  String get courseTypeOnline => 'En ligne';

  @override
  String get courseTypeSelfStudy => 'Autoformation';

  @override
  String get courseTypeBook => 'Livre';

  @override
  String coursesProgressPct(int pct) {
    return '$pct %';
  }

  @override
  String get coursesCertificateOpen => 'Ouvrir le certificat';

  @override
  String get coursesDeleteConfirmTitle => 'Supprimer le cours ?';

  @override
  String get coursesDeleteAlso =>
      'Cela supprime aussi les études enregistrées et l’objectif hebdomadaire.';

  @override
  String get coursesDeleteConfirmBody => 'Cette action est irréversible.';

  @override
  String get coursesDeleteConfirmConfirm => 'Supprimer';

  @override
  String get coursesDeleteConfirmCancel => 'Annuler';

  @override
  String get daySummaryPrefix => 'Aujourd’hui :';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leçons',
      one: '$count leçon',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '$count routine',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entraînements',
      one: '$count entraînement',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle =>
      'Nous n’avons pas pu confirmer votre abonnement';

  @override
  String get entitlementRepairBody =>
      'Nous n’avons pas pu vérifier cet abonnement pour votre compte. Connectez-vous au compte LifeOS utilisé lors de l’achat et réessayez. Si le problème persiste, contactez l’assistance.';

  @override
  String get entitlementRepairAction => 'Réessayer la vérification';

  @override
  String get entitlementRepairBusy => 'Vérification…';

  @override
  String get providerKeysTitle => 'Clés des fournisseurs';

  @override
  String get providerKeysSubtitle =>
      'Gérer l’accès aux fournisseurs dans le stockage sécurisé de l’appareil';

  @override
  String get providerStateNotConfigured => 'Non configuré';

  @override
  String get providerStateStoredUnverified => 'Stocké, non vérifié';

  @override
  String get providerStateActiveVerified => 'Actif et vérifié';

  @override
  String get providerStateAccessDisabled => 'Accès désactivé';

  @override
  String get providerStateStorageUnavailable => 'Stockage indisponible';

  @override
  String get providerKeyFieldLabel => 'Clé du fournisseur';

  @override
  String get providerSaveUnverified => 'Enregistrer sans vérifier';

  @override
  String get providerVerify => 'Vérifier';

  @override
  String get providerRemoveKey => 'Retirer la clé';

  @override
  String get providerKeyRemoved => 'Clé retirée';

  @override
  String get providerKeyRemovalIncomplete =>
      'Accès au fournisseur désactivé ; suppression sécurisée incomplète';

  @override
  String get v6AppearanceTitle => 'Apparence';

  @override
  String get v6ReduceGlass => 'Réduire la transparence';

  @override
  String get v6ReduceGlassHelp =>
      'Utiliser des surfaces opaques pour faciliter la lecture.';

  @override
  String get v6ReduceMotion => 'Réduire les animations';

  @override
  String get v6AppearanceSaveFailed =>
      'Impossible d’enregistrer cette préférence. Réessayez.';

  @override
  String get v6DailyFlow => 'Déroulement quotidien';

  @override
  String get v6Mood => 'Humeur';

  @override
  String v6OpenArea(String area) {
    return 'Outils $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'Ajouter une entrée dans $area';
  }

  @override
  String get v6RecordsUnavailable =>
      'Impossible de charger les enregistrements';

  @override
  String get v6TodayRecords => 'Enregistrements du jour';

  @override
  String get v6Pending => 'Rappels à échéance';

  @override
  String get v6JournalFocus => 'Ajouter une note';

  @override
  String get v6Tasks => 'Tâches';

  @override
  String get v6Inventory => 'Inventaire';

  @override
  String get v6Study => 'Étudier';

  @override
  String get v6NoRecords => 'Aucun enregistrement pour le moment';

  @override
  String get nightBootPreparing => 'Préparation de votre espace…';

  @override
  String get nightBootMigrating => 'Mise à jour des données locales…';

  @override
  String get nightBootMigrationHint => 'Cela peut prendre quelques secondes.';

  @override
  String get nightBootSecurity => 'Préparation du stockage sécurisé…';

  @override
  String get nightBootKeepOpen => 'Veuillez garder LifeOS ouvert.';

  @override
  String get todayCaptureUncertain =>
      'Certaines entrées ont peut-être été enregistrées. Vérifiez vos données avant de saisir une version corrigée. Ce brouillon ne sera pas envoyé à nouveau.';

  @override
  String get todayCaptureBeforeWriteError =>
      'Impossible d’ouvrir la confirmation. Rien n’a été enregistré ; votre brouillon reste prêt pour un nouvel essai.';

  @override
  String get brainZReportPreviewTitle => 'Vérifier avant d’enregistrer';

  @override
  String get brainZReportPreviewBody =>
      'Rien n’a été enregistré. Vérifiez les quantités et sélectionnez les nouvelles mesures à enregistrer. Les mesures existantes et les entrées d’Aujourd’hui restent inchangées.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Une mesure est déjà enregistrée pour ce jour. Elle est conservée et ne sera pas ajoutée à nouveau.';

  @override
  String get brainZReportRejected =>
      'Certaines mesures utilisent des unités non prises en charge ou présentent des données contradictoires et ont été exclues. Vérifiez-les dans l’entrée d’origine.';

  @override
  String get brainZReportConfirmSelected =>
      'Enregistrer les mesures sélectionnées';

  @override
  String get brainZReportDiscardPreview => 'Abandonner l’aperçu';

  @override
  String get brainZReportUndoSaved => 'Annuler cet enregistrement';

  @override
  String get brainZReportUndoScope =>
      'Vous pouvez annuler cet enregistrement tant que cet écran reste ouvert, à condition que les données n’aient pas changé.';

  @override
  String get brainZReportReviewFailed =>
      'L’enregistrement ou son annulation n’a pas pu aboutir. Les données existantes ont été conservées. Vérifiez à nouveau ; si des données ont changé, consultez leur entrée d’origine.';

  @override
  String get brainZReportSaveUndone =>
      'Cet enregistrement a été annulé. Vos données précédentes restent inchangées.';

  @override
  String get aiGatewayTitle => 'IA EN LIGNE';

  @override
  String get aiGatewayDescription =>
      'L’IA en ligne demande un accord distinct pour chaque texte. Seul le texte que vous approuvez est envoyé au fournisseur d’IA ; rien n’est partagé si vous n’utilisez pas l’IA. Le serveur contrôle les limites quotidiennes et la disponibilité. La saisie manuelle fonctionne sans IA.';

  @override
  String get aiGatewayStatusAvailable => 'L’IA en ligne est disponible.';

  @override
  String get aiGatewayStatusUnavailable =>
      'L’IA en ligne est actuellement indisponible.';

  @override
  String get aiGatewayUnavailable =>
      'L’IA est indisponible ou votre session nécessite une intervention. Votre texte est conservé. Vous pouvez utiliser la saisie manuelle.';

  @override
  String get aiGatewayPaused =>
      'L\'IA est en pause de notre côté pour un moment. Votre texte a été conservé et rien n\'a été décompté. Vous pouvez utiliser la saisie manuelle.';

  @override
  String get aiGatewayLimit =>
      'La limite d’utilisation de l’IA est atteinte. Votre texte est conservé. La saisie manuelle reste disponible.';

  @override
  String get aiShareTitle => 'Partager ce texte avec l’IA ?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'LifeOS enverra ce texte, via son serveur, à $provider, modèle $model, pour le transformer en entrées que vous pourrez vérifier ou pour répondre à votre question. Le texte peut contenir des informations de santé ou d’autres informations personnelles sensibles que vous avez écrites ; il sera transféré et traité aux États-Unis. Aucune autre donnée, aucun audio ni aucune photo n’est ajouté. LifeOS ne conserve ni le texte ni la réponse de l’IA sur son serveur ; Anthropic les conserve conformément à ses conditions commerciales. Selon les conditions commerciales d’Anthropic, ils ne sont pas utilisés pour entraîner des modèles. Une fois envoyé, le texte ne peut pas être récupéré. Limite quotidienne : $limit demandes d’IA. Vérifiez le texte ci-dessous.';
  }

  @override
  String get aiShareSend => 'J’accepte, envoyer';

  @override
  String get aiShareConsentLabel =>
      'Je consens explicitement à ce que ce texte, y compris les éventuelles informations de santé, soit traité par Anthropic aux États-Unis pour cette demande.';

  @override
  String get aiSharePrivacyLink => 'Politique de confidentialité';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (États-Unis)';

  @override
  String get aiAnswerQuestionOnly =>
      'Fondé uniquement sur votre question. Votre historique enregistré n’a pas été partagé.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Les montants de cette réponse ne proviennent pas de vos enregistrements et peuvent être faux. Utilisez « Interroger mes enregistrements » pour vos propres données.';

  @override
  String get aiGatewayReviewRequired =>
      'Le résultat précédent de l’IA est inconnu. Votre texte est conservé. Vous pourrez envoyer une nouvelle demande d’IA dans une dizaine de minutes. Vous pouvez toujours ajouter des données manuellement.';

  @override
  String get aiGatewayNotRetryable =>
      'Le résultat précédent de ce texte est inconnu : il ne peut donc pas encore être envoyé à nouveau. Votre texte est conservé. Réessayez dans une dizaine de minutes ou ajoutez l’entrée manuellement.';

  @override
  String get aiGatewayModelRefused =>
      'L’IA n’a pas répondu à cette demande. Votre texte est conservé.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'La réponse de l’IA n’a pas pu être utilisée. Votre texte est conservé ; vous pouvez réessayer plus tard.';

  @override
  String get supportSummaryTitle => 'Résumé pour l’assistance';

  @override
  String get supportSummaryDescription =>
      'Vérifiez le résumé avant de le copier. Il comprend la version de l’application et son numéro de compilation, le système d’exploitation, la date et l’heure de création en UTC, la version du schéma de données et les codes d’état de synchronisation enregistrés. Les valeurs manquantes restent inconnues. Les journaux et le contenu personnel sont exclus. Rien n’est envoyé automatiquement.';

  @override
  String get supportSummaryGenerate => 'Créer le résumé';

  @override
  String get supportSummaryRefresh => 'Actualiser le résumé';

  @override
  String get supportSummaryCopy => 'Copier le résumé';

  @override
  String get supportSummaryCopied => 'Résumé copié';

  @override
  String get supportSummaryCopyFailed =>
      'Impossible de copier le résumé. Réessayez.';

  @override
  String get supportSummaryGenerateFailed =>
      'Impossible de créer le résumé. Réessayez.';

  @override
  String get legalPrivacyS4P2 =>
      'Le journal vocal et Z-Report peuvent utiliser la reconnaissance vocale du système. Selon votre appareil, votre système d’exploitation et vos réglages, le fournisseur du service vocal peut traiter l’audio via un réseau. La disponibilité et le traitement entièrement sur l’appareil ne sont pas garantis. Vous pouvez choisir de saisir le texte à la place.';

  @override
  String get healthPss10CollectionPaused =>
      'Les nouveaux questionnaires PSS-10 sont temporairement indisponibles pendant l’examen des autorisations d’utilisation et des versions linguistiques. Les enregistrements existants restent inchangés. Les autres fonctions de suivi du stress restent disponibles.';

  @override
  String get financeManualPendingNotice =>
      'Une entrée précédente est peut-être incomplète. Reprenez-la ou choisissez « Finances · Nouvelle transaction » pour commencer une entrée distincte.';

  @override
  String get financeManualResumeButton => 'Reprendre l’entrée';

  @override
  String get settingsReauthTitle => 'Reconnectez-vous pour votre sécurité';

  @override
  String get settingsReauthBody =>
      'Pour supprimer votre compte, votre dernière connexion doit dater de moins de 10 minutes. Reconnectez-vous avec ce compte. Votre compte n’a pas été supprimé.';

  @override
  String get settingsReauthButton => 'Se reconnecter';

  @override
  String get settingsReauthButtonSemantics =>
      'Se reconnecter pour poursuivre la suppression de votre compte';

  @override
  String get settingsReauthCancelled =>
      'La connexion n’a pas été effectuée. Votre compte n’a pas été supprimé.';

  @override
  String get settingsReauthOtherAccount =>
      'Vous vous êtes connecté avec un autre compte, la suppression n’a donc pas continué. Aucun compte n’a été supprimé.';

  @override
  String get settingsReauthStillRequired =>
      'Votre connexion n’a pas pu être confirmée comme récente. Votre compte n’a pas été supprimé. Veuillez réessayer.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'La suppression sécurisée des seules données de ce compte ne peut pas être vérifiée pour le moment. Le compte et les données locales n’ont pas été supprimés.';

  @override
  String get todayStressComputationHeader =>
      'INDICE DE STRESS — MODE DE CALCUL\n\nScore = Σ (poids × valeur normalisée) × 100';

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
    return '▸ $name$suffix\n   Valeur brute : $raw\n   $formula\n   Normalisée : $normalized\n   Poids : $weight\n   Contribution : $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Total = $total\nScore = $score/100 ($level)\n\nRéférences\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Santé : $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value g de protéines';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value ml d\'eau';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value h de sommeil';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value min de cardio';
  }

  @override
  String get aiSummaryWorkoutDone => 'entraînement ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type : $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Investissement';

  @override
  String get aiSummaryTxWithdraw => 'Retrait';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Étude : $minutes min';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Alignement : $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ Non compris : $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'moy. : $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label : $value';
  }

  @override
  String get healthCardioFactorAge => 'Âge';

  @override
  String get healthCardioFactorSystolic => 'Pression artérielle systolique';

  @override
  String get healthCardioFactorTotalCholesterol => 'Cholestérol total';

  @override
  String get healthCardioFactorMaleSex => 'Sexe masculin';

  @override
  String get healthCardioFactorSmoking => 'Tabagisme actuel';

  @override
  String get receiptScanAction => 'Scanner un ticket';

  @override
  String get receiptScanRationaleTitle => 'Scanner un ticket';

  @override
  String get receiptScanRationaleBody =>
      'L’appareil photo s’ouvre uniquement pour ce scan. Le ticket est lu sur votre appareil ; l’image n’est ni enregistrée ni envoyée nulle part. Le montant, la date et le commerçant trouvés vous sont présentés pour confirmation.';

  @override
  String get receiptScanContinue => 'Continuer';

  @override
  String get receiptScanCancel => 'Annuler';

  @override
  String get receiptScanUnavailable =>
      'Le scan de ticket n’est pas disponible pour le moment. Vous pouvez saisir le montant à la place.';

  @override
  String get receiptScanNoTotal =>
      'Aucun total trouvé sur ce ticket. Réessayez avec le ticket entier dans le cadre, ou saisissez le montant.';

  @override
  String get receiptScanFallbackLabel => 'Ticket';

  @override
  String receiptScanSheetDated(String date) {
    return 'Date du ticket : $date. L’image a été lue sur votre appareil et n’a pas été conservée.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'Pas de date claire sur le ticket : l’entrée sera enregistrée au $date. L’image a été lue sur votre appareil et n’a pas été conservée.';
  }

  @override
  String get mcpSettingsTitle => 'Connectez votre client IA';

  @override
  String get mcpSettingsSub =>
      'Accès en lecture seule pour votre propre app d\'IA';

  @override
  String get mcpIntro =>
      'Donnez à votre propre app d\'IA (Claude, ChatGPT, etc.) un accès en lecture seule à un résumé des catégories que vous choisissez.';

  @override
  String get mcpConsent =>
      'Avec cette connexion, un résumé des catégories que vous choisissez est stocké chiffré sur le serveur. Quand votre client IA le demande, le serveur ne l\'ouvre qu\'à ce moment-là et ne le conserve pas. Toute personne ayant le jeton peut lire ce résumé ; ne le partagez pas.';

  @override
  String get mcpLabelField => 'Nom de la connexion';

  @override
  String get mcpCategoriesLabel => 'Catégories';

  @override
  String get mcpCategoryOffHint => 'Désactivée dans la mémoire du mentor';

  @override
  String get mcpDurationLabel => 'Durée';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$_temp0';
  }

  @override
  String get mcpCreate => 'Créer la connexion';

  @override
  String get mcpNoCategory => 'Choisissez au moins une catégorie.';

  @override
  String get mcpTokenOnceTitle => 'Copiez votre jeton maintenant';

  @override
  String get mcpTokenOnceBody =>
      'Ce jeton ne sera plus affiché. Toute personne qui l\'a peut lire le résumé ; ne le partagez pas.';

  @override
  String get mcpCopy => 'Copier';

  @override
  String get mcpCopied => 'Copié';

  @override
  String get mcpDone => 'Terminé';

  @override
  String get mcpConnections => 'Vos connexions';

  @override
  String mcpExpires(String date) {
    return 'Fin le $date';
  }

  @override
  String get mcpRevoked => 'Révoquée';

  @override
  String get mcpRevokeWaiting =>
      'Arrêtée sur ce téléphone. Le serveur sera prévenu dès qu\'il sera joignable.';

  @override
  String get mcpRevoke => 'Révoquer';

  @override
  String get mcpAccessLog => 'Journal d\'accès';

  @override
  String get mcpAccessLogEmpty => 'Aucun accès pour l\'instant.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '$count élément',
    );
    return '$tool · $category · $_temp0';
  }

  @override
  String get mcpUnavailable =>
      'Le serveur de connexion n\'est pas encore prêt.';

  @override
  String get mcpApproveTitle => 'Demande d\'accès';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client demande à lire un résumé de vos données. La réponse va à $host.';
  }

  @override
  String get mcpPeriodLabel => 'Données des derniers';

  @override
  String get mcpApproveSample => 'Exemple de ce qu\'elle reçoit';

  @override
  String get mcpApproveSampleEmpty =>
      'Rien dans ces domaines pour cette période.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'Ce qui est partagé, jour par jour : $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'Ainsi que les liens trouvés entre eux sur cette période.';

  @override
  String get mcpApproveSampleFailed =>
      'Le résumé n\'a pas pu être préparé, rien ne peut donc être partagé pour l\'instant.';

  @override
  String mcpApproveEnds(String client) {
    return 'L\'accès prend fin 15 minutes après que $client l\'a récupéré, et immédiatement si vous le révoquez.';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client a demandé le domaine Santé. Les données de santé ne sont pas partagées avec des applis externes.';
  }

  @override
  String get mcpApproveHealthNote =>
      'Les données d\'Apple Health ou de Health Connect ne sont jamais partagées.';

  @override
  String get mcpApproveIrreversible =>
      'Ce que l\'app a déjà lu ne peut pas être repris.';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client se trouve dans ce pays : $country. Ce que vous autorisez quitte l\'app et y est envoyé.';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return 'Ce que $client reçoit relève de ses propres conditions, pas de celles de LifeOS.';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return 'Selon ses conditions, $client n\'entraîne pas de modèles d\'IA avec ces données.';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return 'Selon ses conditions, $client peut entraîner des modèles d\'IA avec ces données.';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return 'Selon ses conditions, vous choisissez dans les réglages de $client si des modèles d\'IA peuvent être entraînés avec ces données.';
  }

  @override
  String get mcpApproveTermsLink => 'Lire ses conditions';

  @override
  String get mcpApproveAllow => 'Autoriser';

  @override
  String get mcpApproveDeny => 'Refuser';

  @override
  String mcpApproveDone(String client) {
    return 'Accès accordé. Vous pouvez revenir à $client.';
  }

  @override
  String get mcpApproveRefused =>
      'Impossible de répondre à cette demande : l\'app qui l\'a envoyée est inconnue ou le lien est incomplet.';

  @override
  String get mcpApproveConsent =>
      'Autorisez d\'abord l\'accès des apps externes dans vos réglages de confidentialité.';

  @override
  String get mcpServerAddress => 'Adresse pour votre app d\'IA';

  @override
  String get mcpServerAddressHint =>
      'Ajoutez cette adresse dans votre app d\'IA. Elle demandera ensuite ici votre accord à chaque fois.';

  @override
  String get aiReportEmailAction => 'Envoyer au support par e-mail';

  @override
  String get aiReportIncludeAnswer => 'Joindre le texte de la réponse';

  @override
  String get aiReportEmailSubject => 'Signalement d\'une réponse IA de LifeOS';

  @override
  String aiReportNoMail(String email) {
    return 'Aucune app de messagerie trouvée. Écrivez à $email.';
  }

  @override
  String get crisisTitle => 'Vous n\'êtes pas seul';

  @override
  String get crisisBody =>
      'Merci d\'avoir écrit cela. LifeOS ne peut pas aider en cas d\'urgence, et ce texte n\'a pas été envoyé à l\'IA. Si vous êtes en danger immédiat, appelez le numéro d\'urgence local. Vous pouvez trouver ci-dessous une ligne d\'écoute gratuite et confidentielle dans votre pays.';

  @override
  String get crisisFindHelpline => 'Trouver une ligne d\'écoute';

  @override
  String get crisisClose => 'Fermer';

  @override
  String get settingsRowCoachingTitle => 'Coaching';

  @override
  String get settingsRowCoachingSub => 'Choisissez le ton du coaching';

  @override
  String get settingsRowMemoryTitle => 'Mémoire';

  @override
  String get settingsRowMemorySub =>
      'Ce que LifeOS retient de vos entrées confirmées';

  @override
  String get settingsMemoryHeroNoAi => 'Ce que LifeOS retient.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'Pas encore de lien régulier entre $a et $b dans vos entrées.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Discussion temporaire : le serveur LifeOS ne garde ni ce texte ni son empreinte. Pour votre limite quotidienne d\'IA, il garde seulement, pour cette requête, le compte, l\'identifiant, la session de connexion, l\'heure, le type, la formule, la grille de prix, la longueur en jetons, le coût et si elle a abouti.';

  @override
  String dataGoesTo(String places) {
    return 'Où cela va : $places.';
  }

  @override
  String get dataPlaceThisPhone => 'ce téléphone';

  @override
  String get dataPlaceLifeosServer => 'le serveur LifeOS (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, le fournisseur de l\'IA en ligne';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'via le serveur LifeOS vers l\'IA en ligne, seulement dans un texte que vous approuvez à chaque fois';

  @override
  String get dataPlaceCrashService =>
      'Sentry, le service de rapports de plantage';

  @override
  String get dataPlaceExternalTool =>
      'l\'outil d\'IA externe que vous connectez';

  @override
  String get aiMadeTag => 'Créé par l\'IA';

  @override
  String get dataPlaceSpeechService =>
      'le service de reconnaissance vocale du téléphone, qui peut traiter votre voix en ligne';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'le fournisseur de l\'IA en ligne, nommé avant chaque envoi';

  @override
  String get mcpConsentNeeded =>
      'L\'accès IA externe est désactivé, rien n\'a été envoyé. Activez-le d\'abord dans Autorisations.';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les $count derniers messages de cette conversation (vos questions et les réponses de l’IA) sont aussi envoyés comme contexte. LifeOS ne les conserve pas',
      one:
          'Le dernier message de cette conversation (votre question ou la réponse de l’IA) est aussi envoyé comme contexte. LifeOS ne le conserve pas',
    );
    return '$_temp0 sur son serveur.';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Fondé uniquement sur cette conversation. Vos données enregistrées n’ont pas été partagées.';

  @override
  String get brainChatNew => 'Nouvelle conversation';

  @override
  String get brainChatDeviceOnly =>
      'Cette conversation reste uniquement dans la mémoire de cet appareil. Elle n’est ni enregistrée ni synchronisée.';

  @override
  String get xferFeatureName => 'Je change de téléphone';

  @override
  String get xferNewPhoneEntry => 'J’ai une sauvegarde de mon ancien téléphone';

  @override
  String get xferSettingsSub =>
      'Transférez vos données vers un nouveau téléphone avec un fichier chiffré';

  @override
  String get xferExportIntro =>
      'Cela crée un fichier chiffré contenant vos données, ainsi qu’un code. Copiez le fichier sur votre nouveau téléphone et saisissez-y le code. Rien ne quitte ce téléphone tant que vous ne partagez pas le fichier.';

  @override
  String get xferExportCreate => 'Créer le fichier de transfert';

  @override
  String get xferExportWorking => 'Préparation de votre fichier…';

  @override
  String get xferExportCodeTitle => 'Votre code de transfert';

  @override
  String get xferExportCodeNote =>
      'Notez ce code ou conservez-le en lieu sûr. Le fichier ne peut pas être ouvert sans lui, et l’application ne le conserve pas. N’envoyez pas le code avec le fichier.';

  @override
  String get xferExportShare => 'Partager le fichier';

  @override
  String xferExportErrKeys(String contact) {
    return 'La clé de sécurité de ce téléphone n’a pas pu être lue, donc rien n’a été empaqueté. Rien n’a été modifié. Réessayez ; si le problème persiste, contactez $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'Vos données n’ont pas pu être ouvertes pour être empaquetées. Rien n’a été modifié. Réessayez ; si le problème persiste, contactez $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'Une copie cohérente de vos données n’a pas pu être réalisée pour le moment. Rien n’a été modifié. Fermez les autres applications et réessayez.';

  @override
  String get xferExportErrVerify =>
      'La copie n’a pas pu être vérifiée, donc aucun fichier n’a été créé. Rien n’a été modifié. Réessayez.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Ce téléphone contient un fichier de données que cette version ne peut pas empaqueter en toute sécurité, donc le fichier de transfert n’a pas été créé : un fichier aux données manquantes serait pire que pas de fichier. Vos données sur ce téléphone sont intactes. Veuillez contacter $contact et nous vous aiderons à les transférer.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'Le fichier de transfert n’a pas pu être créé. Rien n’a été modifié. Réessayez ; si le problème persiste, contactez $contact.';
  }

  @override
  String get xferContactSupport => 'Contacter le support';

  @override
  String get xferRestoreIntro =>
      'Choisissez le fichier de transfert créé sur votre ancien téléphone et saisissez son code. Cela ne fonctionne que sur un téléphone qui ne contient pas encore de données LifeOS.';

  @override
  String get xferRestorePickFile => 'Choisir le fichier de transfert';

  @override
  String xferRestoreFileChosen(String name) {
    return 'Fichier : $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Code de transfert';

  @override
  String get xferRestoreStart => 'Transférer mes données vers ce téléphone';

  @override
  String get xferRestoreWorking =>
      'Vérification du fichier et transfert de vos données…';

  @override
  String get xferRestoreErrCodeFormat =>
      'Cela ne ressemble pas à un code de transfert. Vérifiez-le et réessayez.';

  @override
  String get xferRestoreErrWrong =>
      'Le code est incorrect ou le fichier est endommagé. Rien n’a été modifié sur ce téléphone. Vérifiez le code et le fichier.';

  @override
  String get xferRestoreErrNotPackage =>
      'Ceci n’est pas un fichier de transfert LifeOS. Rien n’a été modifié.';

  @override
  String get xferRestoreErrNewer =>
      'Ce fichier a été créé par une version plus récente de LifeOS. Mettez à jour l’application sur ce téléphone et réessayez. Rien n’a été modifié.';

  @override
  String get xferRestoreErrDamaged =>
      'Le fichier est incomplet ou endommagé. Copiez-le à nouveau depuis l’ancien téléphone. Rien n’a été modifié.';

  @override
  String get xferRestoreErrHasData =>
      'Ce téléphone contient déjà des données LifeOS, donc rien n’a été remplacé. Le transfert de données ne fonctionne que vers un téléphone sans données.';

  @override
  String get xferRestoreErrStorage =>
      'Le stockage sécurisé du téléphone n’a pas pu être lu à l’instant. Rien n’a été modifié. Réessayez dans un instant.';

  @override
  String get xferRestoreErrPlacement =>
      'Le transfert de vos données a été interrompu. Vos fichiers sont en sécurité. Fermez complètement LifeOS puis rouvrez-le ; le transfert reprendra.';

  @override
  String get xferRestoreErrPending =>
      'Un transfert est déjà en cours. Fermez complètement LifeOS puis rouvrez-le pour le poursuivre.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'Vos données n’ont pas pu être transférées. Rien n’a été supprimé. Réessayez ; si le problème persiste, contactez $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'Vos données sont sur ce téléphone';

  @override
  String get xferRestoreDoneBody =>
      'Fermez complètement LifeOS puis rouvrez-le pour continuer.';

  @override
  String get xferRestoreAsideNote =>
      'Les fichiers de ce téléphone qui n’ont pas pu être lus ont été mis de côté, pas supprimés.';

  @override
  String get xferResumeFailedTitle => 'Le transfert a été interrompu';

  @override
  String get xferResumeFailedBody =>
      'LifeOS n’a pas pu terminer le transfert de vos données. Rien n’a été supprimé. Vous pouvez réessayer, ou abandonner ce transfert et ouvrir l’application normalement.';

  @override
  String get xferResumeAbandon => 'Abandonner ce transfert';

  @override
  String get xferLegacyTitle => 'Anciennes sauvegardes non chiffrées';

  @override
  String xferLegacyBody(int count) {
    return 'Anciens fichiers de sauvegarde issus de versions précédentes : $count. Ils sont stockés sur ce téléphone sans chiffrement et contiennent des entrées en texte brut.';
  }

  @override
  String get todayPriorityTitle => 'À traiter en priorité';

  @override
  String get todayPriorityWhyNow => 'Pourquoi maintenant';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$kind : en retard de $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind : aujourd’hui';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind : demain';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$kind : dans $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'La garantie se termine aujourd’hui';

  @override
  String get todayPriorityWarrantyTomorrow => 'La garantie se termine demain';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return 'La garantie se termine dans $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'Ce que vous avez écrit';

  @override
  String get todayPrioritySheetType => 'Type';

  @override
  String get todayPrioritySheetDate => 'Date';

  @override
  String get todayPrioritySheetSource => 'Source';

  @override
  String get todayPrioritySheetConfirmed => 'Confirmé le';

  @override
  String get todayPrioritySourceUserManual => 'Saisi par vous';

  @override
  String get todayPrioritySourceImportCsv => 'Import CSV';

  @override
  String get todayPrioritySourceHealthkit => 'Données de santé';

  @override
  String get todayPrioritySourceCalendar => 'Calendrier';

  @override
  String get todayPrioritySourcePhotoOcr => 'Scan de photo';

  @override
  String get todayPrioritySourceParsedAi => 'Lu dans votre texte';

  @override
  String xferLegacyHint(String feature) {
    return 'Vous voulez garder une copie ? Créez d’abord un fichier chiffré avec « $feature ».';
  }

  @override
  String get xferLegacyDelete => 'Les supprimer';

  @override
  String get xferLegacyKeep => 'Garder pour l’instant';

  @override
  String get xferLegacyConfirmTitle =>
      'Supprimer les anciens fichiers de sauvegarde ?';

  @override
  String get xferLegacyConfirmBody =>
      'Ils seront supprimés de ce téléphone et ne pourront pas être récupérés.';

  @override
  String get xferLegacyDeleted => 'Anciens fichiers de sauvegarde supprimés.';

  @override
  String get xferLegacyShared =>
      'Ces fichiers peuvent aussi contenir des entrées d’autres personnes ayant utilisé l’application sur ce téléphone.';

  @override
  String get xferLegacyOnlyCopy =>
      'L’un de ces fichiers contient peut-être des entrées absentes de l’app. Si vous le supprimez, ces entrées seront perdues définitivement.';

  @override
  String get xferLegacyReview => 'Voir';

  @override
  String get xferLegacyDeleteFailed =>
      'Les anciens fichiers de sauvegarde n’ont pas pu être supprimés. Veuillez réessayer.';

  @override
  String get xferDeviceBackupNotice =>
      'La sauvegarde de votre téléphone (iCloud ou Google) ne contient pas vos données LifeOS. Avant de changer de téléphone, créez ici un fichier de transfert. Les lignes du journal de gratitude ne figurent pas encore dans ce fichier.';

  @override
  String xferBackupNotice(String feature) {
    return 'Les nouvelles sauvegardes en texte brut ne sont plus créées. Pour sauvegarder ou transférer vos données, utilisez « $feature » dans les Réglages.';
  }

  @override
  String get memoryAskEntry => 'Interroger mes enregistrements';

  @override
  String get memoryAskHint =>
      'p. ex. Quelles factures étaient dues le mois dernier ?';

  @override
  String get memoryAskSend => 'Demander';

  @override
  String get memoryNotUnderstood =>
      'Je n\'ai pas compris. Vous pouvez demander par exemple :';

  @override
  String get memoryExampleBill =>
      'Quelles factures étaient dues le mois dernier ?';

  @override
  String get memoryExampleWarranty =>
      'Une garantie arrive-t-elle bientôt à échéance ?';

  @override
  String get memoryExampleAppointment =>
      'Ai-je des rendez-vous cette semaine ?';

  @override
  String get memoryUnreadable =>
      'Je n\'ai pas pu lire vos enregistrements pour l\'instant, donc je ne peux pas répondre. Réessayez plus tard.';

  @override
  String get memoryUnsupported =>
      'Je ne peux pas encore répondre à cela avec vos enregistrements. Les dépenses, revenus, totaux et données de santé ne sont pas inclus.';

  @override
  String get memoryTopicBill => 'facture';

  @override
  String get memoryTopicAppointment => 'rendez-vous';

  @override
  String get memoryTopicWarranty => 'garantie';

  @override
  String get memoryPeriodAll => 'Toutes les dates';

  @override
  String get memoryPeriodToday => 'Aujourd\'hui';

  @override
  String get memoryPeriodTomorrow => 'Demain';

  @override
  String get memoryPeriodThisWeek => 'Cette semaine';

  @override
  String get memoryPeriodLastWeek => 'La semaine dernière';

  @override
  String get memoryPeriodThisMonth => 'Ce mois-ci';

  @override
  String get memoryPeriodLastMonth => 'Le mois dernier';

  @override
  String get memoryPeriodUpcoming =>
      'À venir (d\'aujourd\'hui à 30 jours plus tard)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days prochains jours',
      one: 'Prochain jour',
    );
    return '$_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days derniers jours',
      one: 'Dernier jour',
    );
    return '$_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Période : $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n enregistrements de $topic',
      one: '$n enregistrement de $topic',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Oui';

  @override
  String memoryNoneInRange(String topic) {
    return 'Vous n\'avez aucun enregistrement de $topic confirmé sur cette période.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Vous n\'avez encore confirmé aucun enregistrement de $topic, donc je ne sais pas.';
  }

  @override
  String get memoryLimitsTitle => 'Limites';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Seuls les enregistrements que vous avez confirmés sont comptés.';

  @override
  String get memoryLimitBillNoPayment =>
      'Les factures ne conservent pas l\'état du paiement, je ne peux donc pas dire lesquelles ont été payées.';

  @override
  String get memoryLimitWarrantyEnd =>
      'La date enregistrée d\'une garantie est considérée comme sa date de fin.';

  @override
  String get memorySourcesTitle => 'Enregistrements sources';

  @override
  String get memoryItemAmount => 'Montant';

  @override
  String get settingsStreakShowTitle => 'Afficher les séries';

  @override
  String get settingsStreakShowSub =>
      'Désactivé par défaut. Un seul jour manqué ne brise pas une série.';

  @override
  String get settingsStreakPauseTitle => 'Mettre les séries en pause';

  @override
  String get settingsStreakPauseSub =>
      'Les jours en pause ne brisent pas votre série et ne comptent pas. Désactivez pour reprendre.';

  @override
  String get todayFocusTitle => 'Priorités d\'Aujourd\'hui';

  @override
  String get todayFocusSub => 'Choisissez ce qui passe en premier';

  @override
  String get todayFocusIntro =>
      'Choisissez ce qu\'Aujourd\'hui doit mettre en avant. Si vous ne choisissez rien, l\'ordre général s\'applique.';

  @override
  String get todayFocusAreaBills => 'Factures';

  @override
  String get todayFocusAreaAppointments => 'Rendez-vous';

  @override
  String get todayFocusAreaWarranties => 'Garanties';

  @override
  String get todayFocusGeneralHint =>
      'Aucun choix : Aujourd\'hui suit l\'ordre général.';

  @override
  String get todayFocusSave => 'Enregistrer';

  @override
  String get todayFocusSaved => 'Priorités enregistrées';

  @override
  String get todayFocusOnbTitle =>
      'Que mettre en avant dans Aujourd\'hui ? (facultatif)';

  @override
  String get nehirSensitiveShow => 'Afficher les données sensibles';

  @override
  String get nehirSensitiveShowSub =>
      'Santé, argent et vie personnelle dans ce fil du jour. Désactivé tant que vous ne l’activez pas.';

  @override
  String get nehirSensitiveJournalHidden =>
      'Les anciennes entrées du journal restent masquées tant que les données sensibles sont désactivées.';

  @override
  String get nehirAxisPast => 'Passé';

  @override
  String get nehirAxisNow => 'Maintenant';

  @override
  String get nehirAxisFuture => 'À venir';

  @override
  String get nehirAxisDayEnd => 'Fin de journée';

  @override
  String get nehirAxisTimed => 'À heure fixe';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n éléments',
      one: '$n élément',
    );
    return 'Demain · $_temp0';
  }

  @override
  String get nehirTomorrowNone => 'Demain · rien de prévu';

  @override
  String get nehirEmptyPlan => 'Rien de prévu aujourd’hui.';

  @override
  String get nehirSaySomething => 'Vous pouvez dire :';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 =>
      'Y a-t-il un appareil dont la garantie expire bientôt ?';

  @override
  String get nehirMood => 'Humeur';

  @override
  String get nehirJournalHint => 'Journal… à quoi pensez-vous ?';

  @override
  String get nehirJournalSave => 'Enregistrer';

  @override
  String get nehirJournalSaved => 'Journal enregistré';

  @override
  String get nehirJournalReadOnly =>
      'Le journal ne peut être écrit qu’aujourd’hui ; ce jour est en lecture seule.';

  @override
  String get nehirJournalNone => 'Aucun journal pour ce jour.';

  @override
  String get nehirMore => 'Plus';

  @override
  String get nehirArchive => 'Archives — jours passés';

  @override
  String get nehirPrograms => 'Programmes';

  @override
  String get nehirAiJournal => 'Journal IA';

  @override
  String get nehirZReport => 'Z-Report';

  @override
  String get nehirQuickTooltip => 'Saisie rapide';

  @override
  String get nehirQuickTitle => 'Saisie rapide';

  @override
  String get nehirQuickNote =>
      'Saisie manuelle. Voie principale : raconter ou demander.';

  @override
  String get nehirSummaryTitle => 'Résumé de la journée';

  @override
  String get nehirSummaryNone => 'Rien d’enregistré pour ce jour.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Routines : $done sur $total terminées';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Enregistrements confirmés : $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Eau : $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Eau';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly =>
      'L’eau ne peut être ajoutée qu’aujourd’hui.';

  @override
  String get nehirJumpTomorrow => 'Demain';

  @override
  String get nehirJumpNextWeek => 'Semaine prochaine';

  @override
  String get nehirJumpNextMonth => 'Mois prochain';

  @override
  String get nehirJumpClose => 'Fermer';

  @override
  String get nehirPrevMonth => 'Mois précédent';

  @override
  String get nehirNextMonth => 'Mois suivant';

  @override
  String get nehirPrevWeek => 'Semaine précédente';

  @override
  String get nehirNextWeek => 'Semaine suivante';

  @override
  String get nehirWeeklySummary => 'Résumé hebdomadaire';

  @override
  String get nehirMonthlyDigest => 'Synthèse mensuelle';

  @override
  String get nehirCellToday => 'aujourd’hui';

  @override
  String get nehirAmendKeepsOld =>
      'L’ancienne valeur reste dans l’historique des modifications.';

  @override
  String get nehirAmendSaved =>
      'Correction enregistrée ; l’ancienne valeur est dans l’historique.';

  @override
  String get nehirAmendFailed =>
      'Impossible d’enregistrer la correction ; l’enregistrement est inchangé.';

  @override
  String get nehirAmendNotForKind =>
      'Les enregistrements de mesures et de finances sont aussi écrits sur d’autres écrans ; ils ne peuvent donc pas être corrigés ici. Modifiez-les sur l’écran correspondant.';

  @override
  String get nehirAmendFuture =>
      'Un enregistrement terminé (reçu) ne peut pas être déplacé vers une date future.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions aujourd’hui',
      one: '$count transaction aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count données de santé aujourd’hui',
      one: '$count donnée de santé aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines actives',
      one: '$count routine active',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Ouvre l’écran du domaine existant ; vos enregistrements restent où ils sont.';

  @override
  String get importPdfFormatNote =>
      'Les relevés PDF contenant du texte sélectionnable sont eux aussi lus sur votre appareil ; les PDF numérisés ne sont pas pris en charge.';

  @override
  String get importPdfNoText =>
      'Aucun texte trouvé dans ce PDF. Il s’agit peut-être d’une numérisation, et LifeOS ne fait pas d’OCR.';

  @override
  String get importPdfNoRows =>
      'Aucune ligne contenant une date et un montant n’a été trouvée dans ce PDF.';

  @override
  String get importPdfEncrypted =>
      'Ce PDF est protégé par mot de passe ou chiffré ; supprimez la protection et réessayez.';

  @override
  String get importPdfUnreadable =>
      'Ce PDF n’a pas pu être lu ; le fichier est peut-être endommagé.';

  @override
  String importPdfTooManyPages(int max) {
    return 'Ce PDF compte plus de $max pages ; divisez-le et réessayez.';
  }

  @override
  String get nehirChangesTitle => 'Évolutions';

  @override
  String get nehirChangesPeriodLabel => 'Période';

  @override
  String get nehirChangesPeriodWeek => 'Semaine dernière';

  @override
  String get nehirChangesPeriodMonth => 'Ce mois-ci';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours avec des enregistrements sur cette période',
      one: '$count jour avec des enregistrements sur cette période',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Source : enregistrements de mesures';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Source : $count jours communs',
      one: 'Source : $count jour commun',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted =>
      'Confiance : comptée à partir des enregistrements';

  @override
  String get nehirChangesConfStrong => 'Confiance : élevée';

  @override
  String get nehirChangesConfCandidate => 'Confiance : candidate';

  @override
  String get nehirChangesRelationLabel => 'Relation possible (non causale)';

  @override
  String get nehirChangesNoDiff =>
      'La comparaison avec la période précédente n’est pas encore disponible ; seul ce qui peut être compté à partir des enregistrements s’affiche ici.';

  @override
  String get nehirChangesEmpty =>
      'Aucun enregistrement à afficher sur cette période. Ils apparaissent ici au fur et à mesure que vous en ajoutez.';

  @override
  String get nehirChangesMismatchLabel => 'Incohérence';

  @override
  String get lifeStringsChatAdd => 'Ajouter dans le chat';

  @override
  String get lifeStringsChatReply => 'Répondre dans le chat';

  @override
  String get lifeStringsChatFix => 'Corriger dans le chat';

  @override
  String get lifeStringsChatAsk => 'Demander dans le chat';

  @override
  String get lifeStringsNotMedical => 'Ceci n’est pas un avis médical.';

  @override
  String get lifeStringsNotInvestment =>
      'Ceci n’est pas un conseil en investissement.';

  @override
  String get lifeStringsCorrelationNote =>
      'Les tendances sont des corrélations, pas des causes. Ni diagnostic ni conseil, simplement un signal à surveiller.';

  @override
  String get lifeStringsToday => 'Aujourd’hui';

  @override
  String get lifeStringsGoalsLabel => 'Objectifs du jour';

  @override
  String get lifeStringsSearch => 'Rechercher';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Tâches terminées : $pct %';
  }

  @override
  String get lifeStringsTasksName => 'Tâches quotidiennes';

  @override
  String get lifeStringsWaterName => 'Eau';

  @override
  String get lifeStringsCaloriesIn => 'Calories consommées';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total tâches',
      one: '$total tâche',
    );
    return '$done / $_temp0';
  }

  @override
  String get lifeStringsRoutines => 'Routines';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total terminées';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Pas encore de routines.';

  @override
  String get lifeStringsTasksTitle => 'Tâches du jour';

  @override
  String get lifeStringsDiscover => 'Découvrir';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n domaines',
      one: '$n domaine',
    );
    return '$_temp0';
  }

  @override
  String get lifeStringsInsights => 'Observations';

  @override
  String get lifeStringsPatternsTag => 'Tendance';

  @override
  String get lifeStringsInsightTag => 'Observation';

  @override
  String get lifeStringsSuggestionTag => 'Suggestion';

  @override
  String get yasamStringsSections => 'Rubriques';

  @override
  String get yasamStringsAlignmentBarLabel => 'Alignement du jour';

  @override
  String get yasamStringsGoalIntroTitle =>
      'La définition des objectifs a quitté cet écran';

  @override
  String get yasamStringsGoalIntroBody =>
      'La définition d’objectifs par le chat arrive bientôt. Pour l’instant, cet écran affiche vos objectifs enregistrés.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'Définir un objectif n’est pas une évaluation médicale ou psychologique. Si vous pensez à vous faire du mal, le chat vous oriente vers une ligne d’écoute ; en cas d’urgence, appelez votre numéro d’urgence local.';

  @override
  String get yasamStringsGoalsSaved => 'Objectifs enregistrés';

  @override
  String get yasamStringsGoalsNoneSaved =>
      'Aucun objectif enregistré pour l’instant.';

  @override
  String get yasamStringsHabitsTitle => 'Vos habitudes';

  @override
  String get yasamStringsHabitsEmpty => 'Aucune habitude pour l’instant.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n j';
  }

  @override
  String get yasamStringsHabitDoneToday => 'Fait aujourd’hui';

  @override
  String get yasamStringsHabitNotYet => 'Pas encore aujourd’hui';

  @override
  String yasamStringsWeekOf(int w) {
    return 'Semaine $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'Objectifs';

  @override
  String get yasamStringsQpEmptyBody =>
      'Il n’y a pas de plan pour ce trimestre.';

  @override
  String get yasamStringsQpTimeline => 'Étapes clés';

  @override
  String get yasamStringsQpNoMilestones => 'Aucune étape clé pour l’instant.';

  @override
  String get benStringsSettingsTitle => 'Moi';

  @override
  String get benStringsForget => 'Oublier';

  @override
  String get benStringsAddFact => 'Ajouter';

  @override
  String get benStringsSelected => 'Sélectionné';

  @override
  String get benStringsProfileSummaryLabel => 'Résumé du profil';

  @override
  String get benStringsSaving => 'Enregistrement';

  @override
  String get benStringsPlanSelected => 'sélectionné';

  @override
  String get benStringsPlanNotSelected => 'non sélectionné';

  @override
  String get benStringsLastBackup => 'Dernière sauvegarde';

  @override
  String get benStringsNoBackupYet => 'Aucune sauvegarde pour l’instant';

  @override
  String get benStringsOnThisDevice => 'Sur cet appareil';

  @override
  String get benStringsDays7 => '7 jours';

  @override
  String get benStringsDays30 => '30 jours';

  @override
  String get benStringsArchivedSection => 'Archivés';

  @override
  String get benStringsSupportSection => 'Assistance';

  @override
  String get benStringsExportSection => 'Export';

  @override
  String get benStringsLogsLevelSection => 'Niveau';

  @override
  String get benStringsLogsActionsSection => 'Actions';

  @override
  String get benStringsLogsEntriesSection => 'Entrées';

  @override
  String get yasamStringsGratitudeScreenTitle => 'Journal de gratitude';

  @override
  String get yasamStringsGratitudeWeekLabel => '7 derniers jours';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n notes',
      one: '$n note',
    );
    return '$_temp0';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'Hier';

  @override
  String get yasamStringsGratitudeEmpty =>
      'Aucune note de gratitude pour l’instant.';

  @override
  String get yasamStringsMeditationScreenTitle => 'Méditation';

  @override
  String get yasamStringsBreathingScreenTitle => 'Respiration';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'Activités de mode de vie';

  @override
  String get yasamStringsStatusTodo => 'À faire';

  @override
  String get yasamStringsStatusInProgress => 'En cours';

  @override
  String get yasamStringsStatusCompleted => 'Terminée';

  @override
  String get yasamStringsStatusDropped => 'Abandonnée';

  @override
  String get yasamStringsJournalNoEntry => 'Aucune entrée pour aujourd’hui.';

  @override
  String get yasamStringsJournalRecent => 'Entrées récentes';

  @override
  String get yasamStringsJournalCaffeine => 'Caféine (tasses)';

  @override
  String get yasamStringsJournalAlcohol => 'Alcool (unités)';

  @override
  String get yasamStringsJournalScreen => 'Temps d’écran';

  @override
  String get yasamStringsJournalOutdoor => 'Temps en plein air';

  @override
  String get yasamStringsJournalSocial => 'Contacts sociaux';

  @override
  String get yasamStringsJournalStress => 'Niveau de stress';

  @override
  String get yasamStringsJournalNotes => 'Note';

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
  String get yasamStringsCharacterScreenTitle => 'Caractère';

  @override
  String get yasamStringsVisionScreenTitle => 'Vision';

  @override
  String get yasamStringsVisionEmpty => 'Aucune vision écrite pour l’instant.';

  @override
  String get yasamStringsAreaHealth => 'Santé';

  @override
  String get yasamStringsAreaWealth => 'Argent';

  @override
  String get yasamStringsAreaRelationships => 'Relations';

  @override
  String get yasamStringsAreaGrowth => 'Épanouissement';

  @override
  String get yasamStringsAreaContribution => 'Contribution';

  @override
  String get yasamStringsAreaLifestyle => 'Mode de vie';

  @override
  String get yasamStringsProjectScreenTitle => 'Projet';

  @override
  String get yasamStringsProjectNoSteps => 'Aucune étape pour l’instant.';

  @override
  String get yasamStringsProjectSteps => 'Étapes';

  @override
  String get yasamStringsFreedomScreenTitle => 'Calculateur de liberté';

  @override
  String get yasamStringsTemplatesChatHint =>
      'L’application d’un modèle par le chat arrive bientôt.';

  @override
  String get financeForecastTitle => '30/90 prochains jours';

  @override
  String get financeForecastRowSub => 'Estimation à partir de vos données';

  @override
  String get financeForecastRange30 => '30 jours';

  @override
  String get financeForecastRange90 => '90 jours';

  @override
  String get financeForecastLoad => 'Abonnements et factures';

  @override
  String get financeForecastIncome => 'Revenus attendus';

  @override
  String get financeForecastVar => 'Dépenses courantes estimées';

  @override
  String get financeForecastNet => 'Net';

  @override
  String financeForecastSkipped(int count) {
    return 'Non pris en compte : $count (date ou période inutilisable)';
  }

  @override
  String get financeForecastEmptyTitle => 'Rien à estimer pour l\'instant';

  @override
  String get financeForecastEmptyBody =>
      'Ajoutez des abonnements ou des revenus avec une date d\'échéance, ainsi que quelques jours de dépenses : une estimation apparaîtra ici.';

  @override
  String get financeForecastDisclaimer =>
      'Il s\'agit d\'une estimation, pas d\'une certitude. Elle repose sur vos données enregistrées et vos dépenses passées.';

  @override
  String get financeForecastError => 'L\'estimation n\'a pas pu être chargée.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Fourchette probable : de $low à $high';
  }

  @override
  String get financeForecastRangeNote =>
      'Une fourchette fondée sur vos dépenses courantes des 90 derniers jours. C\'est une estimation, la réalité peut différer.';

  @override
  String get chatClose => 'Fermer le chat';

  @override
  String get chatGuide =>
      'Écrivez, dites ou photographiez ce que vous avez fait aujourd’hui ; LifeOS l’enregistre. Vous pouvez aussi poser des questions sur vos enregistrements ici.';

  @override
  String get chatHint => 'Message';

  @override
  String get chatHintAiOff => 'Écrivez maintenant ; traité plus tard';

  @override
  String get chatAiOffTitle => 'L’IA est désactivée pour le moment';

  @override
  String get chatAiOffBody =>
      'J’ai enregistré ce que vous avez écrit comme note. Quand l’IA sera activée, je la transformerai en enregistrement et vous demanderai votre accord.';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n notes en attente',
      one: '$n note en attente',
    );
    return '$_temp0';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'vos $n notes en attente en enregistrements',
      one: 'votre $n note en attente en enregistrement',
    );
    return 'L’IA est activée. Dois-je transformer $_temp0 ?';
  }

  @override
  String get chatProcessNow => 'Traiter maintenant';

  @override
  String get chatAdd => 'Ajouter';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get chatReceipt => 'Reçu';

  @override
  String get chatGallery => 'Galerie';

  @override
  String get chatPhotoReceived =>
      'J’ai reçu votre photo. La lecture d’enregistrements à partir d’images n’est pas encore connectée ; dites-moi ce qu’elle montre et je l’enregistre.';

  @override
  String get chatPhotoLost =>
      'Une photo choisie avant la fermeture de l\'app n\'a pas pu être gardée. Choisissez-la à nouveau si vous en avez encore besoin.';

  @override
  String get chatTemporaryStart => 'Démarrer une discussion temporaire';

  @override
  String get chatTemporaryEnd => 'Terminer la discussion temporaire';

  @override
  String get chatTemporaryBanner =>
      'Discussion temporaire : quand vous la quittez, rien n\'en reste sur ce téléphone. Ce que vous enregistrez vous-même reste, sans ces mots.';

  @override
  String get chatTemporaryToPhone =>
      'Vos mots ne vont à personne : ils sont lus sur ce téléphone uniquement.';

  @override
  String get chatTemporaryToAi =>
      'Vos mots vont à l\'IA en ligne seulement quand vous l\'acceptez pour chaque message. Le serveur LifeOS ne garde ni texte ni empreinte de celui-ci ; pour votre limite quotidienne, il garde seulement, pour chaque requête, le compte, l\'identifiant, la session de connexion, l\'heure, le type, la formule, la grille de prix, la longueur en jetons, le coût et si elle a abouti.';

  @override
  String get chatTemporaryNotKept =>
      'Non conservé : une discussion temporaire ne garde rien pour plus tard. Redites-le dans une discussion normale si vous voulez l\'enregistrer.';

  @override
  String get chatVoiceStart => 'Dicter';

  @override
  String get chatVoiceStop => 'Arrêter l’écoute';

  @override
  String get chatSend => 'Envoyer';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n enregistrements. Je les enregistre',
      one: '$n enregistrement. Je l’enregistre',
    );
    return 'J’ai trouvé $_temp0 dès que vous validez :';
  }

  @override
  String get chatApprove => 'Valider';

  @override
  String get chatFix => 'Modifier';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n enregistrements enregistrés',
      one: '$n enregistrement enregistré',
    );
    return '$_temp0.';
  }

  @override
  String get chatNothingApplied =>
      'Rien n’a pu être enregistré. Votre texte est conservé ; vous pouvez réessayer.';

  @override
  String get chatFixHint => 'Modifiez le message et renvoyez-le.';

  @override
  String get chatFixKeptPending =>
      'La zone contient du texte ; votre note en attente a été conservée.';

  @override
  String get chatDeleteNote => 'Supprimer la note';

  @override
  String get chatNoRecords =>
      'Je n’ai pas pu en faire un enregistrement. Pouvez-vous ajouter un peu plus de détails ?';

  @override
  String get chatThinking => 'Je réfléchis…';

  @override
  String get chatUnknownRow => 'Non compris';

  @override
  String get chatSaveFailed =>
      'Je n’ai pas pu enregistrer la note. Votre texte est conservé ; réessayez.';

  @override
  String get chatTwinSkipped =>
      'Un enregistrement similaire existe déjà ; non ajouté à nouveau.';

  @override
  String get chatFailedBeforeWrite =>
      'Traitement impossible. Rien n’a été enregistré.';

  @override
  String get chatKindWater => 'eau';

  @override
  String get chatKindSleep => 'sommeil';

  @override
  String get chatKindExpense => 'dépense';

  @override
  String get chatKindIncome => 'revenu';

  @override
  String get chatKindMood => 'humeur';

  @override
  String get chatKindRecord => 'enregistrement';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '120 € courses';

  @override
  String get chatExampleIncome => '3000 € salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'J’ai besoin de la quantité exacte pour l’enregistrer ($names). Rien n’a été enregistré ; pouvez-vous le réécrire avec la quantité ? Exemple : $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Vous avez écrit : « $raw »';
  }

  @override
  String get chatHedgeNote =>
      'La formulation semble incertaine (négation, passé ou futur ?). Vérifiez le texte d’origine et ne validez que s’il est correct.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (aucune unité indiquée ; enregistré en $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Valeur de laboratoire : $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker : aucune valeur indiquée';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker : le nombre n’est pas clair (séparateur décimal ?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker : l’unité n’est pas $unit ; je ne convertis pas les unités';
  }

  @override
  String chatAskLab(String parts) {
    return 'Un enregistrement de laboratoire nécessite une valeur et une unité claires. Rien n’a été enregistré. $parts. Exemple : hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'matin';

  @override
  String get chatTimingNoon => 'midi';

  @override
  String get chatTimingEvening => 'soir';

  @override
  String get chatMedKindSupplement => 'Complément';

  @override
  String get chatMedKindMedication => 'Médicament';

  @override
  String get chatFreqWeekly => 'hebdomadaire';

  @override
  String get chatFreqDaily => 'quotidien';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'Plan ($kind) : $name · $dose · $freq$timing · début : aujourd’hui';
  }

  @override
  String chatMedExists(String name) {
    return '$name est déjà dans votre plan ; non ajouté à nouveau.';
  }

  @override
  String get chatHabitFreqDaily => 'tous les jours';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours',
      one: '$n jour',
    );
    return '$_temp0 par semaine';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Nouvelle habitude : $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'L’habitude $name existe déjà ; non ajoutée à nouveau.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Habitude faite : $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name est déjà coché aujourd’hui ; je n’ai rien écrit.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Nouvel objectif : $title · valeur cible : $target · domaine : vie';
  }

  @override
  String chatGoalExists(String title) {
    return 'L’objectif $title est déjà dans le plan ; non ajouté à nouveau.';
  }

  @override
  String get chatGoalNoPlan =>
      'Il n’y a pas de plan trimestriel actif ; créez-en un d’abord (p. ex. create 2026 Q4 plan). Je n’ai rien écrit.';

  @override
  String get chatGoalPlanFull =>
      'Le plan actif contient déjà 4 objectifs ; je n’en ai pas ajouté.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Plan trimestriel : $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'janv.–mars $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'avr.–juin $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'juil.–sept. $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'oct.–déc. $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'Un plan pour $title (ou un plan qui chevauche) existe déjà ; non ajouté à nouveau.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Journal de gratitude (aujourd’hui, ligne $line) : $text';
  }

  @override
  String get chatGratitudeFull =>
      'Le journal de gratitude d’aujourd’hui contient déjà 3 lignes ; je n’ai rien écrasé.';

  @override
  String get chatGratitudeExists =>
      'Cette ligne figure déjà dans le journal de gratitude d’aujourd’hui ; non ajoutée à nouveau.';

  @override
  String chatMixedLife(String parts) {
    return 'Il y a plusieurs entrées dans un seul message ; je n’en ai écrit aucune. Envoyez-les séparément : $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name : aucune dose indiquée';
  }

  @override
  String get chatAskMedNoName => 'aucun nom indiqué';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name : aucune fréquence indiquée (quotidien / hebdomadaire)';
  }

  @override
  String get chatAskHabitNoName => 'aucun nom d’habitude indiqué';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name : combien de jours par semaine (1-7) ?';
  }

  @override
  String get chatAskHabitNotFound =>
      'je n’ai pas trouvé d’habitude portant ce nom';

  @override
  String get chatAskGoalNoName => 'aucun nom d’objectif indiqué';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name : la valeur cible n’est pas écrite comme un seul nombre (p. ex. 12 livres)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      'quel trimestre ? (p. ex. create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'aucun texte de gratitude indiqué (p. ex. gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Il manque des informations. Rien n’a été enregistré. $parts. Exemple : add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10 : pensez au dernier mois. Je vais poser 10 questions ; répondez à chacune par un nombre de 0 à 4 ou avec les mots ($scale). Écrivez \"cancel\" pour arrêter. Ce n’est ni un diagnostic ni une interprétation médicale.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Question $n/10 : $text';
  }

  @override
  String get chatPssInvalid =>
      'Je n’ai pas pu lire cela comme une réponse ; rien n’a été enregistré. Écrivez un nombre de 0 à 4 ou l’une des options. Je repose la même question.';

  @override
  String get chatPssCancelled => 'PSS-10 annulé. Rien n’a été enregistré.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 terminé. Total : $total/40. Je l’enregistre dès que vous validez :';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Item $n : $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Total : $total/40 (les items 4, 5, 7 et 8 sont cotés en sens inverse)';
  }

  @override
  String get chatEditKindMed => 'plan de médicament/complément';

  @override
  String get chatEditKindHabit => 'habitude';

  @override
  String get chatEditKindGoal => 'objectif';

  @override
  String get chatEditKindGratitude => 'ligne de gratitude';

  @override
  String get chatEditKindWater => 'enregistrement d’eau';

  @override
  String get chatEditKindSleep => 'enregistrement de sommeil';

  @override
  String get chatEditKindExpense => 'enregistrement de dépense';

  @override
  String get chatEditKindIncome => 'enregistrement de revenu';

  @override
  String get chatEditKindMood => 'enregistrement d’humeur';

  @override
  String get chatEditKindLab => 'enregistrement de laboratoire';

  @override
  String get chatEditKindPlan => 'plan trimestriel';

  @override
  String get chatEditAnyKind => 'enregistrement modifiable';

  @override
  String get chatEditBulk =>
      'Je ne supprime pas en masse. Indiquez un seul enregistrement (p. ex. “delete the last medication”) ou effacez toutes les données dans Réglages. Je n’ai rien supprimé.';

  @override
  String get chatEditLastUntracked =>
      'Le dernier enregistrement que j’ai écrit est d’un type que je ne peux pas supprimer depuis le chat (eau, sommeil, dépense, humeur, analyses…) ; je n’en ai supprimé aucun autre. Supprimez-le depuis son écran. Je n’ai rien modifié.';

  @override
  String get chatEditMulti =>
      'Vous avez mentionné plusieurs types ; lequel ? Indiquez un seul type. Je n’ai rien modifié.';

  @override
  String get chatEditNeedKind =>
      'Que dois-je corriger ? Indiquez le type (p. ex. “make the goal 12”, “make the dose 10 mg”). Je n’ai rien modifié.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'Je ne peux pas supprimer cet élément ($kind) depuis le chat : il est écrit à plusieurs endroits et ne peut pas être annulé en toute sécurité. Supprimez-le depuis son écran. Je n’ai rien modifié.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'Je ne peux pas corriger cet élément ($kind) depuis le chat : il est écrit à plusieurs endroits et ne peut pas être annulé en toute sécurité. Corrigez-le depuis son écran. Je n’ai rien modifié.';
  }

  @override
  String chatEditNone(String kind) {
    return 'Je n’ai trouvé aucun élément ($kind) que j’aie écrit depuis le chat dans cette session. Je n’ai rien modifié.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Il y a plusieurs enregistrements ; lequel dois-je supprimer ? Répondez par un numéro ou un nom (ou “cancel”) :\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Il y a plusieurs enregistrements ; lequel dois-je corriger ? Répondez par un numéro ou un nom (ou “cancel”) :\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'Je n’ai pas compris le choix ; je n’ai rien modifié. Redites-le si vous voulez.';

  @override
  String get chatEditCancelled => 'D’accord, annulé ; je n’ai rien modifié.';

  @override
  String get chatEditChanged =>
      'Cet enregistrement n’existe plus ou a changé depuis ; je n’y ai pas touché.';

  @override
  String get chatEditHabitHasLogs =>
      'Cette habitude a des jours cochés ; la supprimer les effacerait de façon irréversible. Supprimez-la depuis l’écran Habitudes. Je n’y ai pas touché.';

  @override
  String get chatEditGoalProgress =>
      'Cet objectif a une progression ; le supprimer l’effacerait. Supprimez-le depuis l’écran Objectifs. Je n’y ai pas touché.';

  @override
  String get chatEditNeedDose =>
      'Écrivez la nouvelle dose avec son unité (p. ex. “make the dose 10 mg”). Je n’ai rien modifié.';

  @override
  String get chatEditNeedNumber =>
      'Écrivez la nouvelle valeur sous la forme d’un seul nombre (p. ex. “make the goal 12”). Je n’ai rien modifié.';

  @override
  String get chatEditDeleteTitle =>
      'Confirmez-vous la suppression de cet enregistrement ? Cette action est irréversible :';

  @override
  String get chatEditFixTitle => 'Confirmez-vous cette modification ?';

  @override
  String get chatConfirmDelete => 'Supprimer';

  @override
  String get chatConfirmFix => 'Modifier';

  @override
  String get chatCancelEdit => 'Annuler';

  @override
  String get chatDeletedOk => 'Supprimé.';

  @override
  String get chatFixedOk => 'Modifié.';

  @override
  String get chatEditNotDone =>
      'Rien n’a changé : l’enregistrement n’existe plus ou a changé depuis.';

  @override
  String chatDelRow(String item) {
    return 'À supprimer : $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Données de santé : supprimées définitivement de votre plan de médicaments. Ce n’est pas un avis médical ; parlez-en à votre médecin avant d’arrêter un médicament.';

  @override
  String get chatDelTracesRow =>
      'Tout ce qui en découle (totaux du jour, entrées liées) est supprimé en même temps. Action irréversible.';

  @override
  String get chatEditBlocked =>
      'Je n\'ai rien supprimé : votre propre note ou vos facteurs figurent sur la même entrée. Supprimez-la depuis son écran.';

  @override
  String get chatEraseUnfinished =>
      'La suppression a commencé mais n’est pas terminée. Le reste reprendra à la prochaine ouverture de l’application.';

  @override
  String get chatEraseNotStarted =>
      'Je n’ai pas pu commencer la suppression, rien n’a été supprimé. Vous pouvez réessayer.';

  @override
  String get chatEraseGone =>
      'Cette entrée n’existe plus ou a été modifiée depuis.';

  @override
  String chatFixRow(String item, String to) {
    return 'Sera modifié : $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Film / série';

  @override
  String get chatLifestyleCatRead => 'Livre';

  @override
  String get chatLifestyleCatPlay => 'Jeu';

  @override
  String get chatLifestyleCatHobby => 'Loisir';

  @override
  String get chatLifestyleStatusDone => 'terminé';

  @override
  String get chatLifestyleStatusProgress => 'en cours';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Liste mode de vie : $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '« $title » figure déjà dans votre liste mode de vie ; je ne l\'ai pas rajouté.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'Je n\'ai pas compris le titre, rien n\'a été enregistré. Exemple : j\'ai regardé Severance · j\'ai commencé à lire Dune · loisir : échecs';

  @override
  String get chatEditKindLifestyle => 'entrée mode de vie';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'Je ne peux pas modifier une entrée mode de vie depuis le chat. Supprimez-la et ajoutez-la de nouveau avec les bonnes informations. Je n\'ai rien changé.';

  @override
  String get backupFileUnusable =>
      'Ce fichier de sauvegarde n\'a pas pu être utilisé. Veuillez vérifier le fichier et réessayer.';

  @override
  String get fullExportRowTitle => 'Télécharger toutes mes données (lisibles)';

  @override
  String get fullExportIntro =>
      'Obtenez un fichier ZIP contenant toutes vos données dans des fichiers simples et lisibles. Il sert à lire vos données et à les emporter ailleurs ; il ne peut pas être restauré dans l\'application.';

  @override
  String get fullExportWarning =>
      'Ce fichier n\'est pas chiffré. Il contient vos données de santé et de finances. Faites attention à l\'endroit où vous l\'enregistrez et à qui vous l\'envoyez.';

  @override
  String get fullExportButton => 'Créer et partager le fichier';

  @override
  String get fullExportWorking => 'Préparation de votre fichier…';

  @override
  String get fullExportError =>
      'Le fichier n\'a pas pu être créé. Rien n\'a été modifié. Veuillez réessayer.';

  @override
  String get fullExportReadme =>
      'LifeOS - export lisible de toutes vos données\n=============================================\nCe ZIP est une copie simple et NON CHIFFRÉE de vos données, faite pour que vous puissiez les lire et les emporter ailleurs. Il contient des informations de santé et de finances : conservez-le avec soin.\n- manifest.json liste chaque fichier, son nombre de lignes et ce qui a été exclu, avec la raison.\n- db/<table>.json : un tableau JSON par table de base de données.\n- boxes/<boîte>.json : un tableau JSON de paires clé et valeur par boîte de stockage de l\'application.\n- Les secrets, clés, caches et enregistrements système ne sont PAS inclus (voir le manifeste).\n- Ce fichier ne peut pas être restauré dans l\'application. Utilisez pour cela le fichier de transfert chiffré.\n';

  @override
  String get consentTitle => 'Autorisations';

  @override
  String get consentRequiredBadge => 'Nécessaire pour cette demande';

  @override
  String get consentAiTitle => 'Envoi à l\'IA';

  @override
  String get consentAiBody =>
      'Le texte que vous écrivez est envoyé via le serveur LifeOS au fournisseur d\'IA pour vous répondre ou le transformer en entrées. Il peut contenir des informations de santé ou d\'autres informations sensibles que vous avez écrites, et il est traité aux États-Unis. Une fois envoyé, il ne peut pas être rappelé.';

  @override
  String get consentAiGrant => 'Autoriser l\'envoi à l\'IA';

  @override
  String get consentAiWithdraw => 'Retirer l\'autorisation IA';

  @override
  String get consentAiReconsent => 'Confirmer à nouveau l\'autorisation IA';

  @override
  String get consentHealthTitle => 'Données de santé';

  @override
  String get consentHealthBody =>
      'Vous autorisez le traitement dans l\'app des données de votre plateforme de santé.';

  @override
  String get consentHealthGrant => 'Autoriser les données de santé';

  @override
  String get consentHealthWithdraw => 'Retirer l\'autorisation santé';

  @override
  String get consentHealthReconsent =>
      'Confirmer à nouveau l\'autorisation santé';

  @override
  String get consentCrashTitle => 'Rapports de plantage';

  @override
  String get consentCrashBody =>
      'Quand l\'app plante, un rapport technique sans contenu personnel est envoyé.';

  @override
  String get consentCrashGrant => 'Autoriser les rapports de plantage';

  @override
  String get consentCrashWithdraw =>
      'Retirer l\'autorisation des rapports de plantage';

  @override
  String get consentCrashReconsent =>
      'Confirmer à nouveau l\'autorisation des rapports de plantage';

  @override
  String get consentExternalTitle => 'Accès IA externe';

  @override
  String get consentExternalBody =>
      'Vous autorisez un outil d\'IA externe à accéder aux résumés que vous choisissez.';

  @override
  String get consentExternalGrant => 'Autoriser l\'accès externe';

  @override
  String get consentExternalWithdraw =>
      'Retirer l\'autorisation d\'accès externe';

  @override
  String get consentExternalReconsent =>
      'Confirmer à nouveau l\'autorisation d\'accès externe';

  @override
  String get consentUsageTitle => 'Comptage du premier mois';

  @override
  String get consentUsageBody =>
      'Nous aide à voir si LifeOS est utile le premier mois. Seules quatre marques vont sur notre serveur : votre première entrée enregistrée, et si vous rouvrez l\'app le lendemain, entre les jours 7 et 13 et entre les jours 30 et 36, chacune avec la semaine de votre début et le jour où elle nous parvient. Elles sont liées à votre compte et conservées 90 jours au plus. Vous n\'êtes compté que si vous l\'autorisez au plus tard le jour de votre première entrée. Aucun contenu, aucun montant, aucune donnée de santé. Si vous le désactivez, ce qui a été envoyé est supprimé la prochaine fois que l\'app joint notre serveur alors que votre session est ouverte, et ce compte n\'est plus compté. L\'app fonctionne de la même façon dans les deux cas.';

  @override
  String get consentUsageGrant => 'Autoriser le comptage';

  @override
  String get consentUsageWithdraw => 'Arrêter le comptage';

  @override
  String get consentUsageReconsent => 'Confirmer à nouveau le comptage';

  @override
  String get consentNotNow => 'Pas maintenant';

  @override
  String get consentStatusNotAsked => 'Désactivé';

  @override
  String get consentStatusGranted => 'Activé';

  @override
  String get consentStatusWithdrawn => 'Retiré';

  @override
  String get consentStatusNeedsReconsent =>
      'Le texte a changé, confirmez à nouveau';

  @override
  String get consentStatusOtherAccount => 'Désactivé pour ce compte';

  @override
  String get consentScopeFinance => 'Textes de finances';

  @override
  String get consentScopeRelationships => 'Notes de relations';

  @override
  String get consentAiTasksTitle => 'Fonctions IA';

  @override
  String get consentTaskAsk => 'Chat';

  @override
  String get consentTaskJournalExtract => 'Entrées issues du journal';

  @override
  String get consentTaskMetricsExtract => 'Entrées issues des mesures';

  @override
  String get consentTaskOpen => 'Activé';

  @override
  String get consentTaskClosed => 'Désactivé';

  @override
  String get consentExtractionNeedsBoth =>
      'Cette fonction demande à la fois l\'autorisation santé et l\'autorisation finances ; s\'il en manque une, elle reste désactivée.';

  @override
  String get consentGrantFinance => 'Autoriser les textes de finances';

  @override
  String get consentGrantRelationships => 'Autoriser les notes de relations';

  @override
  String get consentOutcomeSignedOut =>
      'Connectez-vous d\'abord pour utiliser cette autorisation.';

  @override
  String get consentOutcomeStorageFailed =>
      'Le choix n\'a pas pu être enregistré ; l\'autorisation n\'a pas été activée.';

  @override
  String get consentOutcomeServerPending =>
      'Enregistré, mais le serveur n\'a pas pu être joint ; nouvel essai à la réouverture de l\'app, à la reconnexion ou à l\'ouverture de cet écran.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'L\'autorisation a été désactivée mais l\'enregistrement n\'a pas pu être conservé ; vérifiez à nouveau à la réouverture de l\'app.';

  @override
  String get privacyConsentCardTitle => 'Autorisations';

  @override
  String get privacyConsentCardBody =>
      'Consultez et modifiez ce que LifeOS peut faire avec l\'IA, les données de santé, les rapports de plantage et l\'accès externe. Chaque autorisation est séparée et reste désactivée tant que vous ne l\'activez pas.';

  @override
  String get privacyConsentCardButton => 'Gérer les autorisations';

  @override
  String get appFailureNetworkWhat =>
      'Vous êtes hors ligne, la connexion à Internet a échoué.';

  @override
  String get appFailureNetworkSafe =>
      'Vos données sont en sécurité sur cet appareil.';

  @override
  String get appFailureNetworkAction =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get appFailureSessionWhat => 'Votre session a expiré.';

  @override
  String get appFailureSessionSafe =>
      'Rien de ce que vous avez enregistré ici n\'a été perdu.';

  @override
  String get appFailureSessionAction => 'Reconnectez-vous pour continuer.';

  @override
  String get appFailureRateLimitedWhat => 'Trop de requêtes en peu de temps.';

  @override
  String get appFailureRateLimitedSafe =>
      'Vos données sont en sécurité sur cet appareil.';

  @override
  String get appFailureRateLimitedAction =>
      'Patientez un instant, puis réessayez.';

  @override
  String get appFailureConflictWhat =>
      'Ceci a été modifié ailleurs en même temps.';

  @override
  String get appFailureConflictSafe =>
      'Les deux versions sont en conflit ; la version de cet appareil est toujours là.';

  @override
  String get appFailureConflictAction =>
      'Rechargez pour voir la dernière version, puis refaites votre modification si besoin.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'Nous n\'avons pas pu confirmer si l\'opération a abouti.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'Votre entrée est toujours sur cet appareil.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Vérifiez votre liste avant de recommencer ; l\'entrée est peut-être déjà enregistrée.';

  @override
  String get appFailureStorageWhat =>
      'Cet appareil n\'a pas pu lire ou écrire son stockage protégé.';

  @override
  String get appFailureStorageSafe => 'Nous n\'avons rien supprimé.';

  @override
  String get appFailureStorageAction =>
      'Libérez de l\'espace ou redémarrez l\'app, puis réessayez.';

  @override
  String get appFailureValidationWhat =>
      'Certaines informations ne sont pas valides.';

  @override
  String get appFailureValidationSafe =>
      'Rien n\'a encore été enregistré, et rien n\'a été perdu.';

  @override
  String get appFailureValidationAction =>
      'Corrigez les informations et réessayez.';

  @override
  String get appFailureUnknownWhat => 'Un problème inattendu est survenu.';

  @override
  String get appFailureUnknownSafe =>
      'Rien n\'a été supprimé ; votre dernière modification n\'a peut-être pas été enregistrée.';

  @override
  String get appFailureUnknownAction =>
      'Redémarrez l\'app. Si cela continue, contactez l\'assistance.';

  @override
  String get consentCardTitle => 'Autorisation requise';

  @override
  String consentCardBody(String classes) {
    return 'Cette demande contient des données de ces domaines : $classes. Il faut l\'autoriser avant l\'envoi.';
  }

  @override
  String get consentCardOpen => 'Ouvrir les autorisations';

  @override
  String get consentCardClassNormal => 'général';

  @override
  String get consentCardClassHealth => 'santé';

  @override
  String get consentCardClassFinance => 'finances';

  @override
  String get consentCardClassRelationships => 'relations';

  @override
  String get settingsGroupAccount => 'Compte';

  @override
  String get settingsGroupMyData => 'Mes données';

  @override
  String get settingsGroupPrivacyConsent => 'Confidentialité et consentement';

  @override
  String get settingsGroupAppearanceLanguage => 'Apparence et langue';

  @override
  String get settingsGroupSubscription => 'Abonnement';

  @override
  String get nehirTabToday => 'Aujourd’hui';

  @override
  String get nehirTabDiscover => 'Découvrir';

  @override
  String get nehirTabInsights => 'Observations';

  @override
  String get nehirTabMe => 'Moi';

  @override
  String get nehirZoomLabel => 'Affichage';

  @override
  String get nehirZoomDay => 'Jour';

  @override
  String get nehirZoomWeek => 'Semaine';

  @override
  String get nehirZoomMonth => 'Mois';

  @override
  String get nehirTodayButton => 'Aujourd’hui';

  @override
  String get nehirGoToDate => 'Aller à la date';

  @override
  String get nehirPastInfo =>
      'Jour passé : lecture seule. Terminer/Ignorer n’est disponible que pour aujourd’hui.';

  @override
  String get nehirFutureInfo =>
      'Jour à venir : lecture seule. Terminer/Ignorer n’est disponible que pour aujourd’hui.';

  @override
  String get nehirStatusPlanned => 'Prévu';

  @override
  String get nehirStatusDetected => 'Détecté · en attente de confirmation';

  @override
  String get nehirStatusConfirmed => 'Confirmé';

  @override
  String get nehirStatusDone => 'Fait';

  @override
  String get nehirStatusDevice => 'Depuis l’appareil';

  @override
  String get nehirStatusSkipped => 'Ignoré';

  @override
  String get nehirStatusPrefix => 'Statut';

  @override
  String get nehirComplete => 'Terminer';

  @override
  String get nehirSkip => 'Ignorer';

  @override
  String get nehirGroupUntimed => 'À tout moment';

  @override
  String get nehirEmptyDay => 'Rien d’enregistré pour ce jour';

  @override
  String get nehirEmptyDayHint =>
      'Cela apparaît ici quand vous ajoutez une routine ou confirmez une entrée.';

  @override
  String get nehirEmptyWeek => 'Rien d’enregistré cette semaine';

  @override
  String get nehirLoadError => 'Impossible de lire les enregistrements';

  @override
  String get nehirSourceManual => 'Saisi par vous';

  @override
  String get nehirSourceImport => 'Importé';

  @override
  String get nehirSourceHealth => 'Données de santé';

  @override
  String get nehirSourceCalendar => 'Calendrier';

  @override
  String get nehirSourcePhoto => 'Photo';

  @override
  String get nehirSourceAi => 'Extrait du texte';

  @override
  String get nehirSourcePrefix => 'Source';

  @override
  String get nehirRoutineSource => 'Routine';

  @override
  String get nehirAreasTitle => 'Domaines';

  @override
  String get nehirAreaFinance => 'Finances';

  @override
  String get nehirAreaHealth => 'Santé';

  @override
  String get nehirAreaEducation => 'Études et travail';

  @override
  String get nehirAreaLife => 'Vie';

  @override
  String get nehirAreaAssets => 'Biens';

  @override
  String get nehirKindExpense => 'Dépense';

  @override
  String get nehirKindIncome => 'Revenu';

  @override
  String get nehirKindWater => 'Eau';

  @override
  String get nehirKindSleep => 'Sommeil';

  @override
  String get nehirKindCaffeine => 'Caféine';

  @override
  String get nehirKindWorkout => 'Séance de sport';

  @override
  String get nehirKindSteps => 'Pas';

  @override
  String get nehirKindMood => 'Humeur';

  @override
  String get nehirKindBill => 'Facture';

  @override
  String get nehirKindAppointment => 'Rendez-vous';

  @override
  String get nehirKindWarranty => 'Garantie';

  @override
  String get nehirKindReceipt => 'Reçu';

  @override
  String get nehirKindUnknown => 'Non reconnu';

  @override
  String get nehirInputHint => 'Racontez ou demandez…';

  @override
  String get nehirSend => 'Envoyer';

  @override
  String get nehirNotUnderstood =>
      'Je n’ai pas compris. Écrivez une entrée (p. ex. \"450 TL at the market today\") ou une question (p. ex. \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'Je ne peux pas répondre à partir de vos enregistrements locaux. Vous pouvez seulement poser des questions sur les factures, rendez-vous et garanties confirmés.';

  @override
  String get nehirClose => 'Fermer';

  @override
  String get nehirAnswerSources => 'Enregistrements sources';

  @override
  String get nehirAskedLabel => 'Votre question';

  @override
  String get nehirNoWriteNote => 'La question n’a pas été enregistrée.';

  @override
  String nehirPendingTitle(int n) {
    return '$n en attente de confirmation';
  }

  @override
  String get nehirPendingNote =>
      'Les brouillons ne sont pas des enregistrements : tant que vous ne les confirmez pas, ils n’entrent dans aucun récapitulatif. Ils restent à la fermeture de l’app.';

  @override
  String get nehirUnderstood => 'Ce que j’ai compris';

  @override
  String get nehirFieldKind => 'Type';

  @override
  String get nehirFieldAmount => 'Montant';

  @override
  String get nehirFieldDate => 'Date';

  @override
  String get nehirDateMissing => 'Date ? (non choisie)';

  @override
  String get nehirDateAskHint =>
      'Ce type exige une date ; choisissez-la avec Corriger.';

  @override
  String get nehirDateIsSelectedDay => 'jour sélectionné';

  @override
  String get nehirTimeNote =>
      'L’heure n’est pas stockée séparément ; elle reste dans le texte brut.';

  @override
  String get nehirConfirm => 'Confirmer';

  @override
  String get nehirFix => 'Corriger';

  @override
  String get nehirDiscard => 'Abandonner';

  @override
  String get nehirCheckedLabel => 'J’ai vérifié, c’est correct';

  @override
  String get nehirLowConfidence =>
      'Confiance faible : vérifiez le montant et la date.';

  @override
  String get nehirDetectedNotDone =>
      'Simplement détecté ; ce n’est un enregistrement qu’après votre confirmation.';

  @override
  String get nehirTwinTitle => 'Un enregistrement similaire existe déjà.';

  @override
  String get nehirTwinAdd => 'Ajouter quand même';

  @override
  String get nehirSavedDuplicate =>
      'Cet enregistrement existait déjà ; il n’a pas été réécrit.';

  @override
  String get nehirRejectedWrite =>
      'Enregistrement impossible (valeur invalide). Rien n’a été enregistré.';

  @override
  String get nehirCurrencyMismatch =>
      'La devise ne correspond pas à votre profil ; rien n’a été enregistré.';

  @override
  String nehirCurrencyUnclear(String button) {
    return 'Devise non reconnue (prises en charge : TRY, USD, EUR) ; rien ne sera enregistré. Modifiez le texte avec $button.';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'Votre texte indique $textCode, votre profil est en $profileCode ; rien n’est enregistré sans changer l’unité. Modifiez le montant ou le texte avec $button.';
  }

  @override
  String get nehirWriteError =>
      'Une erreur est survenue ; l’entrée a été annulée.';

  @override
  String get nehirSavedOk => 'Enregistré.';

  @override
  String get nehirFutureMeasureNote =>
      'Pas d’entrées sur un jour à venir, seulement des plans : une dépense ou une mesure réelle ne s’enregistre pas sur un jour à venir. Choisissez aujourd’hui ou un jour passé.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Sera enregistré le $target.';
  }

  @override
  String get nehirFixTitle => 'Corriger l’entrée';

  @override
  String get nehirAmountField => 'Montant / valeur';

  @override
  String get nehirPickDate => 'Choisir la date';

  @override
  String get nehirSave => 'Enregistrer';

  @override
  String get nehirInvalidAmount => 'Saisissez un nombre valide.';

  @override
  String get nehirDetailTitle => 'Détails de l’entrée';

  @override
  String get nehirDetailRaw => 'Texte brut';

  @override
  String get nehirDetailConfirmedAt => 'Confirmé le';

  @override
  String get nehirDetailConfidence => 'Confiance';

  @override
  String get nehirDetailEdits => 'Historique des corrections';

  @override
  String get nehirDetailNoEdits => 'Aucune correction';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '1 enregistrement',
      zero: 'aucun enregistrement',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Réessayez dans environ $seconds secondes.',
      one: 'Réessayez dans environ $seconds seconde.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Réessayez dans environ $minutes minutes.',
      one: 'Réessayez dans environ $minutes minute.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Une question';

  @override
  String smartQuestionShift(String metric) {
    return '« $metric » semble différent de d\'habitude aujourd\'hui. Une note peut être ajoutée dans le chat.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'Rien de noté aujourd\'hui pour « $metric », contrairement à la plupart des jours. Cela peut s\'ajouter dans le chat.';
  }

  @override
  String get smartQuestionAnswer => 'Ouvrir le chat';

  @override
  String get smartQuestionDismiss => 'Pas maintenant';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric aujourd’hui';
  }

  @override
  String get guestMemoryTitle =>
      'Déplacer la mémoire de l’espace invité vers votre compte ?';

  @override
  String get guestMemoryWhat =>
      'Pendant que vous utilisiez ce téléphone sans vous connecter, LifeOS a constitué une mémoire dans l’espace invité : des notes issues de vos saisies, les liens entre elles, ainsi que des informations et des observations sur vous.';

  @override
  String guestMemoryCount(int count) {
    return 'Éléments pouvant être déplacés : $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Éléments qui restent dans l’espace invité, car votre compte a déjà les siens pour la même chose ou sa mémoire est pleine : $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Vers : ce compte';

  @override
  String guestMemoryToAccount(String account) {
    return 'Vers : $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Si vous les déplacez, ils n’appartiennent plus qu’à ce compte et quittent l’espace invité. Cette action est irréversible.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Si vous les gardez séparés, rien ne change. Vous pourrez les déplacer plus tard dans les Réglages, sous « $screen ».';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Les données d’argent restent dans l’espace invité dans tous les cas. Les informations sur l’argent gardées en mémoire sont déplacées avec elle.';

  @override
  String get guestMemoryRecordsHere =>
      'Si l’espace invité contenait un profil, un journal ou des données de santé, ils appartiennent déjà à ce compte.';

  @override
  String get guestMemoryRecordsStay =>
      'Le profil, le journal et les données de santé de l’espace invité y restent.';

  @override
  String get guestMemoryKeep => 'Garder séparés';

  @override
  String get guestMemoryMove => 'Déplacer vers mon compte';

  @override
  String get guestMemoryMoved =>
      'La mémoire de l’espace invité est maintenant dans votre compte.';

  @override
  String get guestMemoryUnfinished =>
      'Le déplacement n’est pas encore terminé. LifeOS le terminera tout seul.';

  @override
  String get guestMemoryNotMoved =>
      'Rien n’a été déplacé. Vous pouvez réessayer dans les Réglages.';

  @override
  String get guestMemoryCardTitle => 'Mémoire de l’espace invité';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price par mois';
  }

  @override
  String get pw2TermsRenewal =>
      'Renouvellement automatique chaque mois jusqu’à la résiliation.';

  @override
  String get pw2TermsTrialEnd =>
      'Si la boutique vous propose un essai gratuit, il devient à la fin un abonnement mensuel payant, sauf si vous résiliez à temps : au moins 24 heures avant la fin sur l’App Store, avant la fin sur Google Play.';

  @override
  String get pw2TermsCancel =>
      'Vous pouvez résilier à tout moment dans Abonnements, sur l’App Store ou Google Play. Désinstaller l’application ne résilie pas l’abonnement.';

  @override
  String get pw2TermsImmediateStart =>
      'En achetant, vous demandez que Premium commence immédiatement. Dans les cas prévus par la loi, il se peut que vous ne puissiez plus exercer ensuite votre droit de rétractation. Vos droits impératifs sont réservés.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Jusqu’à $count requêtes d’IA par jour.';
  }

  @override
  String get rk1Title => 'Votre code de récupération';

  @override
  String get rk1Why =>
      'Avec ce code, vous pouvez ouvrir vos données synchronisées sur un nouveau téléphone, même si vous n’avez plus l’ancien.';

  @override
  String get rk1Keep =>
      'Notez le code sur papier et conservez-le ailleurs que dans votre téléphone. Un gestionnaire de mots de passe que vous pouvez aussi ouvrir sans ce téléphone convient également.';

  @override
  String get rk1Avoid =>
      'Ne faites pas de capture d’écran, ne gardez pas le code dans une note sur ce téléphone et ne l’envoyez à personne. Personne de notre équipe ne vous le demandera jamais.';

  @override
  String get rk1Lost =>
      'Si vous perdez le code mais que vos données s’ouvrent encore sur l’un de vos téléphones, créez-y un nouveau code. Si vous n’avez pas non plus de tel téléphone, personne ne peut ouvrir vos données synchronisées, pas même nous.';

  @override
  String get rk1Seen =>
      'Quelqu’un a peut-être vu votre ancien code. Ce nouveau code le remplace : ce que vous synchronisez à partir de maintenant reste fermé à l’ancien code. Pendant au moins une semaine, l’ancien code, avec la connexion à votre compte, ouvre encore ce qui a été synchronisé avant aujourd’hui ; protégez donc bien votre connexion. Vos autres téléphones sont déconnectés et ne se synchronisent plus tant que vous ne les approuvez pas à nouveau. Les données que quelqu’un a déjà copiées ne peuvent pas être reprises.';

  @override
  String get rk1Confirm =>
      'Saisissez le code encore une fois pour que nous puissions vérifier que vous l’avez bien noté.';

  @override
  String get rk1Invalid =>
      'Cela ne ressemble pas à un code de récupération. Vérifiez-le et réessayez.';

  @override
  String get rk1Newer =>
      'Ce code a été créé par une version plus récente de LifeOS. Mettez à jour l’application sur ce téléphone et réessayez.';

  @override
  String get syncNeedsPairing =>
      'Votre compte contient déjà des données chiffrées. Pour les ouvrir sur ce téléphone, approuvez-le depuis un téléphone qui se synchronise déjà, ou saisissez votre code de récupération. Rien n’a été modifié ni envoyé.';

  @override
  String get syncRootConflict =>
      'Ce téléphone détient une autre clé que votre compte. La synchronisation est arrêtée pour que rien ne soit écrasé. Vos données sur ce téléphone restent intactes.';

  @override
  String get pairingCompareTitle => 'Ajouter un nouveau téléphone ?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '« $device » demande à ouvrir vos données synchronisées. Ne dites oui que si ce téléphone affiche le même code : $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Cette demande a déjà été utilisée. Recommencez sur le nouveau téléphone.';

  @override
  String get pairingRefusedExpired =>
      'Cette demande a expiré. Recommencez sur le nouveau téléphone.';

  @override
  String get pairingRefusedChanged =>
      'Quelque chose a changé dans cette demande, donc rien n’a été partagé. Recommencez sur le nouveau téléphone.';

  @override
  String get pairingRefusedForeign =>
      'Cette demande appartient à un autre compte.';

  @override
  String get pairingRefusedRepeated =>
      'Ce téléphone a déjà accès à vos données synchronisées.';

  @override
  String get pairingRefusedNotConfirmed =>
      'Rien n’a été partagé, car les codes n’ont pas été confirmés.';

  @override
  String get aiSourceFieldAmount => 'Montant';

  @override
  String get aiSourceFieldCurrency => 'Devise';

  @override
  String get aiSourceFieldUnit => 'Unité';

  @override
  String get aiSourceFieldType => 'Type';

  @override
  String get aiSourceFieldPerson => 'Personne';

  @override
  String get aiSourceFieldDay => 'Jour';

  @override
  String get aiSourceFieldTime => 'Heure';

  @override
  String aiSourceNotInText(String field) {
    return '$field : absent de votre texte';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Confirmer $field : $value';
  }

  @override
  String get aiSourceRefused =>
      'Non enregistré : cette partie donne des ordres à l’assistant';

  @override
  String get routePlanNotSaved =>
      'Cela ressemble à un projet, rien n\'a donc été enregistré. Écrivez-le à nouveau une fois que c\'est fait.';

  @override
  String get routeNegationNotSaved =>
      'Vous avez dit que cela n\'a pas eu lieu, rien n\'a donc été enregistré.';

  @override
  String get routeChangeAsk =>
      'Pour modifier une entrée précédente, ouvrez-la et corrigez-la ou supprimez-la. Rien de nouveau n\'a été enregistré.';

  @override
  String get routeQuestionOffline =>
      'Je ne peux pas répondre aux questions tant que l\'IA est désactivée. Rien de la question n\'a été enregistré.';

  @override
  String get storyWorkoutCardio => 'Cardio';

  @override
  String get storyWorkoutStretch => 'Étirements';

  @override
  String get storyWorkoutStrength => 'Renforcement';

  @override
  String get storyWorkoutOther => 'Autre séance';

  @override
  String get storyMealBreakfast => 'Petit-déjeuner';

  @override
  String get storyMealLunch => 'Déjeuner';

  @override
  String get storyMealDinner => 'Dîner';

  @override
  String get storyMealSnack => 'En-cas';

  @override
  String get storyBodyWeight => 'Poids';

  @override
  String get storyBodyFat => 'Masse grasse';

  @override
  String get storyBodyWaist => 'Tour de taille';

  @override
  String get storyBodyHips => 'Hanches';

  @override
  String get storyBodyChest => 'Poitrine';

  @override
  String get storyBodyNeck => 'Cou';

  @override
  String get storyVitalsPulse => 'Pouls';

  @override
  String get storyVitalsRestingPulse => 'Pouls au repos';

  @override
  String get storyVitalsPressure => 'Tension artérielle';

  @override
  String get srcStateNotConnected => 'Non connecté';

  @override
  String get srcStateReading => 'Lecture…';

  @override
  String get srcStateOk => 'Lu';

  @override
  String get srcStatePartial =>
      'Lu en partie : certains types ne sont pas autorisés';

  @override
  String get srcStateRefused => 'Accès refusé';

  @override
  String get srcStateRevoked => 'Accès retiré';

  @override
  String get srcStateCancelled => 'Annulé';

  @override
  String get srcStateError => 'Lecture impossible';

  @override
  String get srcStatePaused => 'En pause';

  @override
  String get srcNeverRead => 'Pas encore lu';

  @override
  String srcLastRead(String time) {
    return 'Dernière lecture : $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Nouveaux $newCount · Déjà enregistrés $known · À vérifier $conflicts · Non lus $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Annulés par vous : $count';
  }

  @override
  String get srcReadNow => 'Lire maintenant';

  @override
  String get srcPause => 'Mettre en pause';

  @override
  String get srcForget => 'Oublier';

  @override
  String get storyTrackerExists =>
      'Vous avez déjà une mesure portant ce nom. Rien de nouveau n\'est ajouté.';

  @override
  String get storyTrackerUnitDiffers =>
      'Votre mesure portant ce nom utilise une autre unité. Vérifiez l\'unité.';

  @override
  String get storyTrackerUnchecked =>
      'Vos mesures n\'ont pas pu être lues pour le moment, celle-ci ne peut donc pas encore être ajoutée.';

  @override
  String get storyTrackerLimit =>
      'Vous avez atteint le nombre de mesures actives. Archivez-en une pour en ajouter une autre.';

  @override
  String storyBubbleExample(String text) {
    return 'Exemple, rien n’est enregistré : $text';
  }

  @override
  String get storyBubbleClose => 'Fermer la suggestion';

  @override
  String get storyOriginTitle => 'D\'après vos mots';

  @override
  String get storyOriginSaid => 'Dans vos mots';

  @override
  String get storyOriginFromSource => 'D\'une source connectée';

  @override
  String get storyOriginInferred =>
      'Certaines valeurs ont été complétées par l\'app';

  @override
  String get storyOriginComputed =>
      'Créé par l\'app à partir d\'autres entrées';

  @override
  String get storyOriginUnconfirmed => 'Enregistré sans demander';

  @override
  String get storyRoutineStateDone => 'Fait';

  @override
  String get storyRoutineStateSkipped => 'Ignoré';

  @override
  String get storyRoutineFreqDaily => 'Tous les jours';

  @override
  String get storyRoutineFreqWeekdays => 'En semaine';

  @override
  String get storyRoutineFreqDays => 'Certains jours';

  @override
  String get storyRoutineMinutesRange =>
      'Les minutes doivent être un nombre entier de 1 à 1440.';

  @override
  String get storyRoutineTimeNotATime => 'Ce n\'est pas une heure.';

  @override
  String get storyRoutineDaysAsked => 'Quels jours ?';

  @override
  String get storyRoutineWhich =>
      'Quelle routine ? Aucune des vôtres ne correspond à ces mots.';

  @override
  String get stripSave => 'Enregistrer';

  @override
  String get stripDrop => 'Écarter';

  @override
  String get stripFix => 'Corriger';

  @override
  String get stripUndo => 'Annuler';

  @override
  String get stripSaveAgain => 'Enregistrer à nouveau';

  @override
  String get stripSaved => 'Enregistré';

  @override
  String get stripSavedWithoutAsking => 'Enregistré sans demander';

  @override
  String get stripDropped => 'Écarté, rien n\'a été enregistré';

  @override
  String get stripUndone => 'Annulé';

  @override
  String get stripRefused =>
      'Non enregistré : ces valeurs viennent d\'instructions, pas de ce que vous avez dit.';

  @override
  String get stripFailed =>
      'Pas encore enregistré. Réessayez ; cela ne peut pas être enregistré deux fois.';

  @override
  String get stripAsked => 'non précisé';

  @override
  String stripCheckField(String field) {
    return 'Vérifiez $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Autre lecture ($n sur $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Déjà enregistré : $summary';
  }

  @override
  String get stripKeepExisting => 'Garder l\'enregistré';

  @override
  String get stripKeepBoth => 'Garder les deux';

  @override
  String get stripReplace => 'Remplacer';

  @override
  String get stripCurrencyUnclear =>
      'La devise n\'est pas claire, donc rien n\'est enregistré.';

  @override
  String stripFromSource(String source) {
    return 'Depuis $source';
  }

  @override
  String get stripNoteDuplicate =>
      'Déjà enregistré une fois ; rien de nouveau n\'a été enregistré.';

  @override
  String get stripNoteForeignOwner =>
      'Un autre compte est ouvert ; rien n\'a été modifié.';

  @override
  String get stripNoteNoGate =>
      'L\'enregistrement ici n\'est pas encore prêt sur ce téléphone ; rien n\'a été enregistré.';

  @override
  String get stripNoteInterfered =>
      'Cette entrée a été modifiée après l\'enregistrement ; rien n\'a été annulé.';

  @override
  String get stripNoteExpired => 'Il est trop tard pour annuler ici.';

  @override
  String get stripNoteRejected =>
      'Une valeur n\'est pas valide ; rien n\'a été enregistré.';

  @override
  String get stripNoteNotUnderstood =>
      'Non compris ; rien n\'en a été enregistré.';

  @override
  String get stripKindExpense => 'Dépense';

  @override
  String get stripKindMeasure => 'Mesure';

  @override
  String get stripKindPerson => 'Personne';

  @override
  String get stripFieldPersonName => 'Nom';

  @override
  String get stripFieldPersonCard => 'Quelle personne ?';

  @override
  String get stripPersonNew => 'Une nouvelle personne';

  @override
  String get stripFieldAmount => 'Montant';

  @override
  String get stripFieldDay => 'Jour';

  @override
  String get stripFieldTime => 'Heure';

  @override
  String get stripFieldValue => 'Valeur';

  @override
  String get stripFieldNote => 'Note';

  @override
  String get stripCurrency => 'Devise';

  @override
  String get stripInvalid => 'Ce n\'est pas une valeur valide.';

  @override
  String get stripFixCancel => 'Annuler';

  @override
  String get stripFixDone => 'OK';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Annulé : $n entrées ont été retirées.',
      one: 'Annulé : $n entrée a été retirée.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Renvoyer';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Cette note est peut-être déjà enregistrée (l\'app s\'est fermée pendant l\'enregistrement) : « $text ». Vérifiez-la, puis renvoyez-la ou supprimez-la.';
  }

  @override
  String get stripKeepSeparately => 'Garder séparément';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Règle : $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Mouvements enregistrés avec ces mots : $matching. Déjà dans cette catégorie : $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'Dans une autre catégorie, laissés tels quels pour vérification : $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Seuls les nouveaux mouvements reçoivent cette catégorie ; ceux enregistrés ne changent pas.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Pas encore enregistrée : regardez d\'abord l\'aperçu de cette règle.';

  @override
  String get storyFinanceRuleConflict =>
      'Ces mots vont déjà dans une autre catégorie. Gardez d\'abord une seule règle.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Indiquez un magasin ou un mot de la note ; aucune règle n\'est créée pour tous les mouvements.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Budget : $category · $amount par mois';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Seule la limite est enregistrée ; vos dépenses sont comptées à partir de vos mouvements.';

  @override
  String get storyBudgetMonthOnly =>
      'Les budgets sont mensuels. Indiquez le montant du mois ; rien n\'est converti à votre place.';

  @override
  String storyBudgetExists(String category) {
    return '$category a déjà un budget. Remplacez-le ou gardez-le ; un second n\'est pas créé.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Objectif d\'épargne : $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Enregistré dans vos objectifs financiers, pas dans vos objectifs de vie.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Cet objectif est tenu en $currency. Une modification dans une autre devise n\'est pas faite, rien n\'est converti.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name a déjà un objectif d\'épargne. Remplacez-le ou gardez-le ; un second n\'est pas créé.';
  }

  @override
  String get storyCategoryExists =>
      'Vous avez déjà une catégorie portant ce nom. Rien de nouveau n\'est ajouté.';

  @override
  String get storyCategoryUnchecked =>
      'Vos catégories n\'ont pas pu être lues pour le moment, celle-ci ne peut donc pas encore être ajoutée.';

  @override
  String get storyCategoryLimit =>
      'Vous avez atteint le nombre de catégories actives. Archivez-en une pour en ajouter une autre.';

  @override
  String get storyPlanCategoryNotFound =>
      'Vous n\'avez aucune catégorie portant ce nom. Un plan n\'est ajouté qu\'à une catégorie existante.';

  @override
  String get storyPlanUnchecked =>
      'Vos catégories et vos plans n\'ont pas pu être lus pour le moment, ce plan ne peut donc pas encore être ajouté.';

  @override
  String get storyPlanExists =>
      'Vous avez déjà ce plan. Rien de nouveau n\'est ajouté.';

  @override
  String get settingsDeleteNotDoneTitle =>
      'Suppression du compte non confirmée';

  @override
  String get settingsDeleteNotDoneBody =>
      'La suppression sur notre serveur a échoué ou n’a pas pu être confirmée. Vos données sur ce téléphone n’ont pas été effacées ; seules les clés que vous aviez saisies vous-même pour des services de données externes ont été retirées, ajoutez-les à nouveau si vous les utilisez. Votre compte et ses données sur notre serveur sont très probablement toujours là aussi, sauf si le serveur les avait déjà supprimés en tout ou en partie avant que la connexion ne soit coupée ou que sa réponse n’arrive. Réessayez plus tard. Si cela échoue encore, écrivez au support.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'La suppression n\'a pas pu être confirmée. Vos données sur ce téléphone restent : rien n\'est effacé tant que notre serveur n\'a pas confirmé la suppression, et l\'application le lui redemande au prochain démarrage, tant que la session de ce compte reste ouverte. Réessayez. Les clés que vous avez saisies vous-même pour des services de données externes ont peut-être déjà été supprimées.';

  @override
  String get ageGateEraseGuestData => 'Effacer mes données sur ce téléphone';

  @override
  String get guestEraseDialogTitle => 'Effacer les données de ce téléphone';

  @override
  String get guestEraseDialogIntro =>
      'Vous n\'êtes pas connecté. Si vous avez un compte, il est conservé. Pour le supprimer, connectez-vous d\'abord. Vos données ne sont que sur ce téléphone. Si vous les effacez :';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Vos données dans l\'app sur ce téléphone sont effacées, ainsi que les clés que vous avez saisies vous-même pour des services de données externes.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• Les sauvegardes propres à l\'app sur ce téléphone peuvent aussi être effacées.';

  @override
  String get guestEraseButton => 'Effacer';

  @override
  String get guestErasedSnack =>
      'Vos données sur ce téléphone ont été effacées.';

  @override
  String get guestEraseFailedSnack =>
      'L\'effacement n\'est pas allé au bout. Une partie des données a peut-être déjà disparu. Réessayez.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Un autre compte est maintenant connecté, la suppression n’a donc pas continué.';

  @override
  String get settingsDeleteStoppedBody =>
      'Votre compte a été supprimé de notre serveur. L\'effacement de vos données sur ce téléphone n\'est pas terminé ; l\'une d\'elles est peut-être illisible. Réessayez d\'abord. Si l\'effacement s\'arrête encore, vous pouvez effacer tout ce que l\'app conserve sur ce téléphone.';

  @override
  String get settingsEraseEverythingButton => 'Tout effacer sur ce téléphone';

  @override
  String get settingsEraseEverythingIntro =>
      'Tout ce que l\'app conserve sur ce téléphone est effacé et l\'app redémarre à la configuration. Rien d\'autre sur le téléphone n\'est touché.';

  @override
  String get settingsEraseEverythingOthers =>
      '• Cela comprend l\'espace invité et les données des autres comptes utilisés sur ce téléphone, s\'il y en a. Les données qui ne sont que sur ce téléphone ne peuvent pas être récupérées.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Abonnement : $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Un renouvellement prévu, pas un paiement : rien n\'est compté comme dépensé.';

  @override
  String storySubscriptionExists(String name) {
    return '$name est déjà enregistré. Remplacez son montant et son jour ou gardez-le ; aucun second n\'est créé.';
  }

  @override
  String get storySubscriptionNoDay =>
      'Aucun jour de prélèvement indiqué ; il reste vide jusqu\'à ce que vous le donniez.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Placement : $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'C\'est le montant que vous avez indiqué. LifeOS ne cherche aucun prix du marché.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Votre portefeuille est tenu en $currency. Indiquez le montant en $currency ; rien n\'est converti.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name est déjà dans votre portefeuille. Remplacez ce que vous avez indiqué ou gardez-le ; aucun second n\'est créé.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Nouvel objet : $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Garantie de $name jusqu\'au $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Rappel pour $name : $due';
  }

  @override
  String get storyAssetChooseThing =>
      'Lequel de vos objets est-ce ? Rien n\'est enregistré tant que vous n\'en choisissez pas un.';

  @override
  String get storyAssetNoThing =>
      'Aucun de vos objets ne correspond. Ajoutez d\'abord l\'objet ; rien n\'a été enregistré.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name a déjà ce rappel. Remplacez sa date ou gardez-la ; un second n\'est pas créé.';
  }

  @override
  String get storyStudyTypeCourse => 'Cours';

  @override
  String get storyStudyTypeBook => 'Livre';

  @override
  String get storyStudyNameTooLong =>
      'Ce nom est trop long. Utilisez 80 caractères au maximum.';

  @override
  String get srcErrSignRule =>
      'Choisissez comment ce relevé montre l\'argent sortant : avec un moins ou avec un plus.';

  @override
  String get srcErrCurrency => 'Choisissez la devise de ce relevé.';

  @override
  String get srcErrEncrypted =>
      'Ce fichier est protégé par un mot de passe. Rien n\'a été lu.';

  @override
  String get srcErrNotStatement =>
      'Ce fichier n\'a pas pu être lu comme relevé. Rien n\'a changé.';

  @override
  String get srcErrNoTextPdf =>
      'Ce PDF ne contient pas de texte, il ressemble à un scan. Rien n\'a été lu.';

  @override
  String get srcErrTooLarge =>
      'Ce fichier est trop volumineux. Rien n\'a été lu.';

  @override
  String get srcErrAccount =>
      'Choisissez le compte auquel appartient ce relevé.';

  @override
  String get srcErrDateOrder =>
      'Choisissez comment les dates de ce relevé sont écrites : le jour d\'abord ou le mois d\'abord.';

  @override
  String get storyTaskStateOpen => 'À faire';

  @override
  String get storyTaskStateDone => 'Fait';

  @override
  String get storyTaskDayPast =>
      'Ce jour est antérieur au jour où vous l\'avez écrit. Choisissez ce jour ou un jour suivant.';

  @override
  String get storyTaskDayWeek =>
      'Ce jour n\'est pas dans la semaine indiquée. Choisissez un jour de cette semaine.';

  @override
  String get storyTaskCloseOnly =>
      'Ceci n\'est enregistré que s\'il termine une de vos tâches ouvertes.';

  @override
  String get recordsPdfButton => 'Créer un PDF lisible';

  @override
  String get recordsPdfHint =>
      'Ou obtenez tous vos enregistrements dans un seul PDF à lire ou imprimer : classés par type et par jour, gratuit et non chiffré.';

  @override
  String get recordsPdfExportRow =>
      'PDF lisible de tous mes enregistrements (gratuit)';

  @override
  String get recordsPdfTitle => 'Mes enregistrements';

  @override
  String get recordsPdfFileIntro =>
      'Ce fichier contient vos propres enregistrements de LifeOS. Il n\'est pas chiffré : gardez-le en lieu sûr.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Créé le $date';
  }

  @override
  String get recordsPdfContents => 'Sommaire';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '$count enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'Profil';

  @override
  String get recordsPdfGroupToday => 'Jours, notes et résumés';

  @override
  String get recordsPdfGroupRoutines => 'Routines et habitudes';

  @override
  String get recordsPdfGroupGoals => 'Objectifs';

  @override
  String get recordsPdfGroupHealth => 'Santé';

  @override
  String get recordsPdfGroupNutrition => 'Nutrition';

  @override
  String get recordsPdfGroupEducation => 'Apprentissage';

  @override
  String get recordsPdfGroupFinance => 'Argent';

  @override
  String get recordsPdfGroupBelongings => 'Biens et véhicules';

  @override
  String get recordsPdfGroupMemory => 'Mémoire';

  @override
  String get recordsPdfGroupRecords => 'Enregistrements';

  @override
  String get recordsPdfGroupSettings => 'Réglages';

  @override
  String get recordsPdfGroupHistory => 'Historique et copies conservées';

  @override
  String get recordsPdfGroupOther => 'Autres enregistrements';

  @override
  String get recordsPdfNoDate => 'Sans date';

  @override
  String get recordsPdfDeleted => 'Supprimé';

  @override
  String get recordsPdfNotInFile => 'absent de ce fichier';

  @override
  String get recordsPdfBinary => 'contenu de fichier (dans l\'export ZIP)';

  @override
  String get recordsPdfUnreadableValue => 'illisible (dans l\'export ZIP)';

  @override
  String get recordsPdfUnmapped =>
      'Ces types n\'ont pas encore de place ; leurs enregistrements sont sous « Autres enregistrements » :';

  @override
  String get recordsPdfIncomplete =>
      'Ces types n\'ont pas pu être lus et ne sont pas dans ce fichier :';

  @override
  String get recordsPdfYes => 'oui';

  @override
  String get recordsPdfNo => 'non';

  @override
  String get recordsPdfScriptNote =>
      'Certains textes utilisent une écriture que ce PDF ne peut pas afficher. L\'export ZIP lisible les contient à l\'identique.';

  @override
  String searchTabRecords(int count) {
    return 'Historique ($count)';
  }

  @override
  String get searchReadyTitle => 'Vues prêtes';

  @override
  String get searchReadyWeek => '7 derniers jours';

  @override
  String get searchReadyMoney => 'Finances, 30 derniers jours';

  @override
  String get searchReadyHealth => 'Santé, 7 derniers jours';

  @override
  String get searchRecordGone =>
      'Cet enregistrement ne peut plus être affiché.';

  @override
  String get searchRecordRelated => 'Enregistrements liés';

  @override
  String get searchRecordOpenPlace => 'Ouvrir là où il est enregistré';

  @override
  String searchAnswerTotal(String amount) {
    return 'Total de ces entrées : $amount';
  }

  @override
  String get storyHistoryOpen => 'Enregistré à partir de vos mots';

  @override
  String get storyHistoryTitle => 'Enregistré à partir de vos mots';

  @override
  String get storyHistoryEmpty =>
      'Rien n’a encore été enregistré à partir de vos mots.';

  @override
  String get storyHistorySaved => 'Enregistré';

  @override
  String get storyHistoryChanged => 'Corrigé';

  @override
  String get storyHistoryDeleted => 'Supprimé';

  @override
  String get storyHistoryCorrect => 'Corriger';

  @override
  String get storyHistoryDeleteAsk =>
      'Supprimer cet enregistrement ? Vous pourrez l’annuler juste après.';

  @override
  String get storyHistoryDone => 'Fait';

  @override
  String get storyHistoryNotDone =>
      'Impossible de modifier. Rien n’a été enregistré.';

  @override
  String get storyHistoryUndoLate =>
      'Il a été modifié depuis. Rien n’a été annulé.';

  @override
  String get storyHistoryAmount => 'Montant';

  @override
  String get storyHistoryNote => 'Note';

  @override
  String get storyHistoryWords => 'Ou écrivez la correction';

  @override
  String get storyHistoryValueOther => 'Un autre détail est enregistré';

  @override
  String get sickDayMark => 'Je suis malade aujourd’hui';

  @override
  String get sickDayMarked =>
      'Vous avez noté aujourd’hui comme jour de maladie.';

  @override
  String get sickDayUnmark => 'Retirer la mention';

  @override
  String get sickDayAsk =>
      'Voulez-vous reporter certains de ces éléments ? Rien ne bouge sans votre réponse.';

  @override
  String get sickDayHow =>
      'Les tâches et les programmes passent à demain. Les routines sont ignorées aujourd’hui seulement.';

  @override
  String get sickDayPutOff => 'Reporter les éléments cochés';

  @override
  String get sickDayKeep => 'Tout garder';

  @override
  String sickDayCount(int count) {
    return 'Reportés aujourd’hui : $count';
  }

  @override
  String get sickDayNotAll =>
      'Tout n’a pas pu être reporté. Le reste est toujours affiché ici.';

  @override
  String get storyTasksOpen => 'À faire';

  @override
  String get storyTasksDone => 'Fait aujourd’hui';

  @override
  String get storyTasksLater => 'Plus tard';

  @override
  String get assistantSaveSettingTitle => 'Siri peut enregistrer';

  @override
  String get assistantSaveSettingSub =>
      'Ce que vous dites à Siri va dans le champ du chat. Rien n\'est enregistré sans votre accord.';

  @override
  String get assistantMemorySettingTitle =>
      'Siri peut interroger votre mémoire';

  @override
  String get assistantMemorySettingSub =>
      'Ouvre l\'app avec votre question. Les réponses viennent seulement de vos propres données, avec leurs sources, et jamais quand le téléphone est verrouillé.';

  @override
  String get periodAiAsk => 'Laisser l\'IA choisir l\'essentiel';

  @override
  String get periodAiLabel =>
      'Choisi par l\'IA · chaque nombre calculé à partir de vos entrées';

  @override
  String get periodAiNothing => 'Rien ici ne peut être montré avec sa preuve.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, nombre d\'entrées : $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label : $value au total';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label : $value en moyenne';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label : minimum $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label : maximum $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '$count entrée',
    );
    return 'Sources : $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'Opérations';

  @override
  String get lifeTextFinUpcomingTitle => 'Paiements à venir';

  @override
  String get lifeTextFinTxDetailTitle => 'Opération';

  @override
  String get lifeTextFinLoadError => 'Chargement impossible.';

  @override
  String get lifeTextFinSectionsLabel => 'Rubriques';

  @override
  String get lifeTextFinRulesRow => 'Règles de catégories';

  @override
  String get lifeTextFinCashflowRow => 'Flux de trésorerie';

  @override
  String get lifeTextFinRemaining => 'Reste';

  @override
  String get lifeTextFinOver => 'Dépassé';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · reste';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'Le mois dernier, même jour';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ $amount de moins que le mois dernier à ce stade';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ $amount de plus que le mois dernier à ce stade';
  }

  @override
  String get lifeTextFinNoMonthActivity =>
      'Aucune activité ce mois-ci pour le moment.';

  @override
  String get lifeTextFinDueTitle => 'À régler maintenant';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title a été enregistré.';
  }

  @override
  String get lifeTextFinGoalsSection =>
      'Objectifs d\'épargne et d\'investissement';

  @override
  String get lifeTextFinNoGoals => 'Pas encore d\'objectifs.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'Mois dernier · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'Bilan du week-end';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'Cette semaine, vous avez dépensé $total ; la plus grosse part allait à $top.';
  }

  @override
  String get lifeTextFinYesterday => 'Hier';

  @override
  String get lifeTextFinNoTxToday => 'Pas encore d\'opérations aujourd\'hui.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'Paiements à venir · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => 'Aucun paiement à venir ce mois-ci.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · paiements restants';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n paiements',
      one: '$n paiement',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'Échu';

  @override
  String get lifeTextFinNoPayments => 'Pas encore de paiements.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'Revenus $income · reste $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'Pas encore d\'opérations ce mois-ci.';

  @override
  String get lifeTextFinBudgetImpact => 'Effet sur le budget';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'Il reste $amount ce mois-ci';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return 'Dépassé de $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return 'Budget · $month';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return 'sur $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct % dépensé · jour $day du mois ($dayPct %)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat dépasse le budget de $amount.';
  }

  @override
  String get lifeTextFinNoBudgets => 'Pas encore de budgets.';

  @override
  String get lifeTextFinMethodFlat => 'Plafonds fixes';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'Méthode de budget';

  @override
  String get lifeTextFinNoIncomeNote =>
      'Aucun revenu enregistré ce mois-ci ; impossible de calculer un objectif.';

  @override
  String get lifeTextFinAllAssigned => 'Tous les revenus sont répartis.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'Non réparti : $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'Sur-réparti de $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct % · $amount de trop';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct %';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 's$n';
  }

  @override
  String get lifeTextFinTopMerchants => 'Le plus';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n achats',
      one: '$n achat',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return 'Graphique des dépenses hebdomadaires : $cat';
  }

  @override
  String get lifeTextFinNoCategoryTx =>
      'Aucune opération dans cette catégorie ce mois-ci.';

  @override
  String get lifeTextFinTotalGoalProgress => 'Progression totale des objectifs';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Moyenne de $n objectifs',
      one: 'Moyenne de $n objectif',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'Objectif atteint.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'À ce rythme, terminé vers $when';
  }

  @override
  String get lifeTextFinEtaNone =>
      'Pas de versement mensuel ; pas d\'estimation.';

  @override
  String get lifeTextFinEstimatedEnd => 'Fin estimée';

  @override
  String get lifeTextFinTargetDate => 'Date cible';

  @override
  String get lifeTextFinNeededPerMonth =>
      'Nécessaire par mois pour tenir la date';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n actifs',
      one: '$n actif',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'Répartition';

  @override
  String get lifeTextFinHoldings => 'Positions';

  @override
  String get lifeTextFinNoAssets => 'Pas encore d\'actifs.';

  @override
  String get lifeTextFinShare => 'Part du portefeuille';

  @override
  String get lifeTextFinQuantity => 'Quantité';

  @override
  String get lifeTextFinAvgCost => 'Coût moyen';

  @override
  String get lifeTextFinTotalCost => 'Coût total';

  @override
  String get lifeTextFinVsCost => 'Par rapport au coût';

  @override
  String get lifeTextFinPricesDelayed => 'Les prix peuvent être différés.';

  @override
  String get lifeTextFinValuesUserEntered =>
      'Les valeurs reposent sur ce que vous avez saisi.';

  @override
  String get lifeTextFinMonthlyTotal => 'Total mensuel (approx.)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n abonnements · ≈ $yearly par an',
      one: '$n abonnement · ≈ $yearly par an',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'Pas encore d\'abonnements.';

  @override
  String get lifeTextFinDueBadge => 'Échu';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'prochain : $date';
  }

  @override
  String get lifeTextFinPerMonth => '/mois';

  @override
  String get lifeTextFinPerYear => '/an';

  @override
  String get lifeTextFinanceRecordTitle => 'Saisie financière';

  @override
  String get lifeTextFinanceRecordTag => 'Comment ajouter';

  @override
  String get lifeTextFinanceRecordHow =>
      'Écrivez votre dépense ou votre revenu dans le chat, par exemple « Dépensé 640 pour les courses ». Vous pouvez ajouter une photo du ticket avec le bouton + du chat.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'Saisies inachevées';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'Une saisie précédente est peut-être inachevée. Continuez pour la terminer.';

  @override
  String get lifeTextFinanceRecordResume => 'Terminer la saisie';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'Règles de catégories';

  @override
  String get lifeTextFinanceRulesIntro =>
      'Quand une opération correspond à une règle, elle est classée automatiquement dans cette catégorie. Les règles sont vérifiées dans l\'ordre ; la première qui correspond l\'emporte.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Règles actives : $active sur $total',
      one: 'Règles actives : $active sur $total',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'Pas encore de règles.';

  @override
  String get lifeTextFinanceRulesOpContains => 'contient';

  @override
  String get lifeTextFinanceRulesOpEquals => 'est égal à';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'commence par';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'efface la catégorie';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'priorité $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'Flux de trésorerie';

  @override
  String get lifeTextCashflowBeta => 'Essai';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'Sorties hebdomadaires';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'sem. $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'Histogramme des sorties hebdomadaires prévues. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'Les sorties prévues sont les plus élevées en semaine $week : $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'Vos biens';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tâches à venir',
      one: '$n tâche à venir',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'Aucune tâche à venir';

  @override
  String get lifeTextAssetsEmptyNeutral => 'Pas encore de biens.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tâches',
      one: '$n tâche',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'Acheté le';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'Prix d\'achat';

  @override
  String get lifeTextAssetsKvWarranty => 'Fin de la garantie';

  @override
  String get lifeTextAssetsKvSerial => 'N° de série';

  @override
  String get lifeTextAssetsKvMileage => 'Kilométrage';

  @override
  String get lifeTextAssetsInFinance => 'Enregistré dans Finances';

  @override
  String get lifeTextAssetsNotFound => 'Bien introuvable.';

  @override
  String get lifeTextAssetsGateTitle => 'Ajouter et modifier des biens';

  @override
  String get lifeTextAssetsGateBody =>
      'Les biens ne s\'ajoutent ni ne se modifient sur cet écran. Vous les voyez ici ; pour une question, demandez dans le chat.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'Alignement du jour · aujourd\'hui';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'Entrées d\'aujourd\'hui';

  @override
  String get lifeTextLifeCenterEntriesEmpty =>
      'Aucune entrée pour aujourd\'hui.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entrées',
      one: '$n entrée',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n résultats',
      one: '$n résultat',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'Comment vos enregistrements sont classés.';

  @override
  String get lifeTextCatEmpty => 'Pas encore de catégories.';

  @override
  String get lifeTextCatNoMatch => 'Aucune catégorie correspondante.';

  @override
  String get lifeTextCatLoadFailed => 'Impossible de charger les catégories.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n catégories',
      one: '$n catégorie',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'Catégorie introuvable.';

  @override
  String get lifeTextCatDelete => 'Supprimer la catégorie';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d j';
  }

  @override
  String get lifeTextArchivedIntro =>
      'Les catégories archivées sont masquées ; leurs anciens enregistrements restent.';

  @override
  String get lifeTextArchivedEmpty => 'Aucune catégorie archivée.';

  @override
  String get lifeTextTrkIntro => 'Ce que vous suivez et vos objectifs.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'Épinglées · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'Options';

  @override
  String get lifeTextTrkDeletedTitle => 'Enregistrements supprimés';

  @override
  String get lifeTextTrkDeletedEmpty => 'Aucun enregistrement supprimé.';

  @override
  String get lifeTextTrkTarget => 'Objectif';

  @override
  String get lifeTextTrkLoadFailed =>
      'Impossible de charger les enregistrements.';

  @override
  String get lifeTextEduWeekLabel => 'Cette semaine · étude';

  @override
  String get lifeTextEduWeekChartLabel =>
      'Les 7 derniers jours · minutes d’étude par jour';

  @override
  String get lifeTextEduWeekHint =>
      'Votre total de la semaine et sa répartition par jour se construisent ici au fil de vos séances.';

  @override
  String get lifeTextEduTodayTitle => 'Étude d\'aujourd\'hui';

  @override
  String get lifeTextEduTodayEmpty => 'Aucune étude enregistrée aujourd\'hui.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'Total d\'aujourd\'hui : $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'Outils d\'étude';

  @override
  String get lifeTextEduNavPlan => 'Plan hebdomadaire';

  @override
  String get lifeTextEduNavAnalytics => 'Analyses';

  @override
  String get lifeTextEduLoadError => 'Impossible de charger les données.';

  @override
  String get lifeTextEduCoursesEmpty => 'Pas encore de cours.';

  @override
  String get lifeTextEduBooksEmpty => 'Pas encore de livres.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'En cours · $n cours',
      one: 'En cours · $n cours',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'En lecture · $n livres',
      one: 'En lecture · $n livre',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'Cours en ligne';

  @override
  String get lifeTextEduTypeSelfStudy => 'Autoformation';

  @override
  String get lifeTextEduFocusNoCourses =>
      'Il n\'y a pas encore de matière à laquelle rattacher du temps de concentration. Ajoutez dans le chat une séance d\'étude avec un nom de matière et vous pourrez la choisir ici.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$done tours sur $total terminés';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours',
      one: '$n jour',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'Plan hebdomadaire';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Étude prévue dans $n cours',
      one: 'Étude prévue dans $n cours',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty =>
      'Aucun plan hebdomadaire n\'est enregistré.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '$done étudié sur $planned prévu';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done étudié · pas de plan pour la semaine';
  }

  @override
  String get lifeTextEduReviewStudied => 'Étudié';

  @override
  String get lifeTextEduReviewSubjects => 'Par matière';

  @override
  String get lifeTextEduReviewEmpty =>
      'Aucune étude enregistrée cette semaine.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ Objectif atteint';

  @override
  String get lifeTextEduSubjectLow => '↓ Moins de la moitié de l\'objectif';

  @override
  String get lifeTextEduSubjectOnTrack => '→ Dans les temps';

  @override
  String get lifeTextEduAnalyticsTitle => 'Analyses d\'étude';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'Les 30 derniers jours · étude';

  @override
  String get lifeTextEduAnalyticsByWeekday =>
      'Moyenne par jour de la semaine (minutes)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'Minutes d\'étude moyennes par jour de la semaine. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'Vous étudiez le plus le $day, environ $minutes min par jour.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'Répartition par matière';

  @override
  String get lifeTextEduAnalyticsEmpty =>
      'Aucune étude enregistrée ces 30 derniers jours.';

  @override
  String get lifeTextEduHistoryHeatmap => 'Carte de régularité';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'Étudié $days jours sur les 90 derniers ; jour le plus actif : $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'Semaines récentes';

  @override
  String get lifeTextEduHistoryRecentDays => 'Jours d\'étude récents';

  @override
  String get lifeTextEduHistoryYesterday => 'Hier';

  @override
  String get lifeTextEduHistoryEmpty =>
      'Aucune étude enregistrée pour l\'instant.';

  @override
  String get lifeTextEduRoutineTitle => 'Routine hebdomadaire';

  @override
  String get lifeTextEduRoutineNone =>
      'Aucune routine hebdomadaire enregistrée.';

  @override
  String get lifeTextEduRoutineDayEmpty => 'Aucun bloc pour ce jour.';

  @override
  String get lifeTextStudyChatAdd => 'Ajouter une séance d\'étude dans le chat';

  @override
  String get lifeTextProgramDaysSection => 'Jours';

  @override
  String get lifeTextProgramLoadFailed => 'Impossible de charger le programme.';

  @override
  String get lifeTextProgramNoneTitle => 'Pas encore de programmes';

  @override
  String get lifeTextProgramNoneNote => 'Aucun programme disponible.';

  @override
  String get lifeTextProgramChatNote =>
      'Vous pouvez poser des questions sur les programmes dans le chat.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'Jour $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total jours terminés',
      one: '$done/$total jour terminé',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'Jour $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'Semaine $week · Votre lettre';
  }

  @override
  String get lifeTextProgramStart => 'Démarrer le programme';

  @override
  String get lifeTextProgramStartedTag => 'Démarré';

  @override
  String get lifeTextProgramAbandon => 'Quitter le programme';

  @override
  String get lifeTextProgramTodayDone => 'C\'est fait pour aujourd\'hui';

  @override
  String get lifeTextProgramFinishedTag => 'Terminé';

  @override
  String get lifeTextProgramStatusPending => 'en attente';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '« $name » a démarré.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '« $name » a repris.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '« $name » est en pause. Vous pouvez reprendre quand vous voulez.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '« $name » a redémarré.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '« $name » a été arrêté.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'Jour $day terminé.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jour $day terminé · $count routines ajoutées.',
      one: 'Jour $day terminé · $count routine ajoutée.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'Quitter le programme ?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '« $name » va s’arrêter. Votre progression est conservée et vous pouvez recommencer.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'Quitter';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '« $name » est en pause. En reprenant, vous repartirez là où vous vous étiez arrêté.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'Le programme est terminé. Vous pouvez poser des questions dans le chat.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed jours sautés',
      one: '$missed jour sauté',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n objectifs',
      one: '$n objectif',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly par mois';
  }

  @override
  String get lifeTextAssetsNearestToday => 'Le plus proche est aujourd\'hui';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Le plus proche dans $days jours',
      one: 'Le plus proche dans $days jour',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'Tout voir';

  @override
  String get lifeTextFinTypeTransfer => 'Virement';

  @override
  String get lifeTextFinMethodZero => 'Base zéro';

  @override
  String get lifeTextFinanceRecordRetry => 'Réessayer';

  @override
  String get lifeTextFinanceRulesOn => 'Activée';

  @override
  String get lifeTextAssetsDetailInfo => 'Détails';

  @override
  String get lifeTextCatStateArchived => 'Archivée';

  @override
  String get lifeTextCatEntryCount => 'Nombre d\'enregistrements';

  @override
  String get lifeTextTrkArchived => 'Archivée';

  @override
  String get lifeTextTrkEmptyArchived => 'Aucune mesure archivée.';

  @override
  String get lifeTextTrkNoTarget => 'Aucun objectif';

  @override
  String get lifeTextEduRetry => 'Réessayer';

  @override
  String get lifeTextEduOngoing => 'En cours';

  @override
  String get lifeTextEduFinished => 'Terminés';

  @override
  String get lifeTextEduPlanCoursesLabel => 'Cours';

  @override
  String get lifeTextEduReviewPlanned => 'Prévu';

  @override
  String get lifeTextEduAnalyticsStreak => 'Série';

  @override
  String get lifeTextProgramActiveSection => 'En cours';

  @override
  String get crisisBodyOfficial =>
      'Merci d\'avoir écrit ceci. LifeOS ne peut pas aider en cas d\'urgence, et ce texte n\'a pas été envoyé à l\'IA. Si vous êtes en danger immédiat, appelez le numéro d\'urgence local.';

  @override
  String get crisisNoCheckedLine =>
      'Nous n\'avons ici aucune ligne d\'écoute vérifiée pour votre pays. Le numéro d\'urgence local aide à tout moment.';

  @override
  String crisisCallLine(String name, String number) {
    return 'Appeler $name : $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'Source : $host, lue le $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'Numéro d\'urgence : $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'Moyenne : $value · entrées : $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'Minimum : $low · maximum : $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'Total : $value';
  }

  @override
  String get searchHealthNote =>
      'Uniquement vos propres entrées, additionnées. Ce n\'est pas une évaluation médicale.';

  @override
  String crisisLinesCountry(String country) {
    return 'Ces numéros concernent le pays où ce téléphone semble se trouver ($country), d\'après son réseau mobile ou son fuseau horaire. Si vous êtes ailleurs, appelez le numéro d\'urgence de cet endroit.';
  }

  @override
  String get imageTextEntry => 'Lire le texte d\'une photo';

  @override
  String get imageTextTitle => 'Texte d\'une photo';

  @override
  String get imageTextIntro =>
      'La photo est lue sur ce téléphone. Elle n\'est envoyée nulle part et elle est supprimée quand vous quittez cet écran. Rien n\'est enregistré tant que vous n\'envoyez pas le texte vous-même.';

  @override
  String get imageTextUnavailable =>
      'Ce téléphone ne peut pas encore lire le texte d\'une photo. Vous pouvez saisir le texte à la place.';

  @override
  String get imageTextLatinOnly =>
      'Sur ce téléphone, seules les lettres latines (A, B, C) sont lues. Les autres écritures peuvent donner de fausses lettres.';

  @override
  String get imageTextOtherLetters =>
      'Sur ce téléphone, seules les lettres latines (A, B, C) peuvent être lues sur une photo, pas les lettres de votre langue. Vous pouvez saisir le texte à la place.';

  @override
  String get imageTextFromGallery => 'Choisir une photo';

  @override
  String get imageTextFromCamera => 'Prendre une photo';

  @override
  String get imageTextCropHint =>
      'Faites glisser le doigt sur la photo pour n\'en lire qu\'une partie.';

  @override
  String get imageTextReadPart => 'Lire cette partie';

  @override
  String get imageTextWholePhoto => 'Photo entière';

  @override
  String get imageTextNothingFound =>
      'Aucun texte trouvé ici. Essayez une autre partie ou une autre photo.';

  @override
  String get imageTextFailed =>
      'Cette photo n\'a pas pu être lue. Essayez-en une autre.';

  @override
  String get imageTextCheckFigures =>
      'Vérifiez les lignes marquées : les erreurs de lecture touchent surtout les chiffres. Vous pouvez corriger chaque ligne.';

  @override
  String get imageTextUse => 'Utiliser ce texte';

  @override
  String get srcImportTitle => 'Importer depuis une autre app';

  @override
  String get srcImportAsk => 'De quelle app vient ce fichier ?';

  @override
  String get srcImportAskOther => 'Aucune de celles-ci';

  @override
  String get srcImportHabits =>
      'À quelle routine correspond chaque habitude ? Une habitude sans routine n\'est pas importée.';

  @override
  String get srcImportMoods =>
      'Quelle humeur correspond à chacun de ces libellés ? Un libellé sans humeur n\'est pas importé.';

  @override
  String get srcImportSkip => 'Ne pas importer';

  @override
  String get srcImportShowPreview => 'Afficher l\'aperçu';

  @override
  String get srcImportPreviewNote =>
      'Rien n\'est enregistré tant que vous ne dites pas oui.';

  @override
  String srcImportToAdd(int count) {
    return 'À ajouter : $count';
  }

  @override
  String srcImportKnown(int count) {
    return 'Déjà présents : $count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'Peut-être déjà présents, laissés tels quels : $count';
  }

  @override
  String srcImportAttachments(int count) {
    return 'Pièces jointes comptées, non importées : $count';
  }

  @override
  String srcImportRefused(int count) {
    return 'Non repris : $count';
  }

  @override
  String srcImportSave(int count) {
    return 'Oui, enregistrer ($count)';
  }

  @override
  String get srcImportNothingNew => 'Rien de nouveau à ajouter.';

  @override
  String srcImportSaved(int count) {
    return 'Enregistrés : $count';
  }

  @override
  String get srcImportUndo => 'Annuler tout cet import';

  @override
  String srcImportUndone(int count) {
    return 'Retirés : $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return 'Modifiés depuis l\'import, donc conservés : $count';
  }

  @override
  String get srcImportOtherOwner =>
      'Le compte a changé. Rien n\'a été enregistré.';

  @override
  String get srcImportFileError =>
      'Ce fichier n\'a pas pu être lu. Rien n\'a été enregistré.';

  @override
  String get srcImportTooLarge =>
      'Ce fichier est trop volumineux pour être importé. Rien n\'a été enregistré.';

  @override
  String get srcImportReasonDate => 'date illisible';

  @override
  String get srcImportReasonMood => 'humeur inconnue';

  @override
  String get srcImportReasonValue => 'valeur inconnue';

  @override
  String get srcImportReasonPeriod => 'date hors de la période importable';

  @override
  String get srcImportReasonNoTarget =>
      'aucun endroit où l\'enregistrer (pas de routine choisie, ou pas de texte)';

  @override
  String get srcImportReasonEarlierMood => 'une humeur antérieure du même jour';

  @override
  String get srcImportReasonNotMarked => 'rempli par l\'app, pas par vous';

  @override
  String get srcImportReasonMissed => 'marqué comme manqué';

  @override
  String get srcImportReasonOther => 'pas sous une forme lisible';

  @override
  String get srcImportReasonSameDay => 'une autre marque du même jour';

  @override
  String srcImportNotSaved(int count) {
    return 'Non enregistrés : $count';
  }

  @override
  String get srcImportSaveStopped =>
      'L\'enregistrement s\'est arrêté sur une erreur. Ce qui est enregistré reste ; rouvrez le fichier pour le voir.';

  @override
  String get srcImportUndoStopped =>
      'L\'annulation s\'est arrêtée sur une erreur. Réessayez.';

  @override
  String get srcImportUndoOtherOwner =>
      'Le compte a changé. Rien n\'a été retiré.';

  @override
  String get srcImportNothingUndone => 'Il n\'y avait rien à retirer.';

  @override
  String srcImportUndoOpen(int count) {
    return 'Pas encore retirés : $count. Réessayez d\'annuler.';
  }

  @override
  String get srcStatementName => 'Relevé bancaire ou de carte';

  @override
  String get srcStatementAccount => 'Nom du compte';

  @override
  String get srcStatementAccountHint =>
      'Utilisez toujours le même nom pour ce compte, afin que ses opérations soient reconnues dans chaque fichier.';

  @override
  String get srcStatementSignMinus => 'Les sorties ont un moins';

  @override
  String get srcStatementSignPlus => 'Les sorties ont un plus ou aucun signe';

  @override
  String get srcStatementSignAllIn =>
      'Aucune sortie, tout est de l\'argent reçu';

  @override
  String get srcStatementDayFirst => 'Jour en premier';

  @override
  String get srcStatementMonthFirst => 'Mois en premier';

  @override
  String get srcStatementDecimal =>
      'Comment ce fichier écrit-il les décimales ?';

  @override
  String srcStatementTotals(String income, String expense) {
    return 'Entrées : $income · Sorties : $expense';
  }

  @override
  String get srcStatementCheck =>
      'Vérifiez les montants et les signes avant de dire oui.';

  @override
  String get srcStatementMaybe =>
      'Ces opérations sont peut-être déjà enregistrées. Celle qui est enregistrée reste ; choisissez « Garder les deux » seulement s\'il s\'agit d\'une autre opération.';

  @override
  String get srcImportReasonCurrency =>
      'dans une autre devise que votre profil financier';

  @override
  String get srcImportReasonTransfer => 'un virement entre vos propres comptes';

  @override
  String get srcMonarchNote =>
      'Les virements entre vos propres comptes sont laissés de côté lorsqu\'ils portent les noms de catégorie anglais de Monarch.';

  @override
  String get affordTitle => 'Puis-je me le permettre ?';

  @override
  String get affordIntro =>
      'Vos propres entrées d\'argent des trois derniers mois complets, à côté du prix que vous saisissez. Ce n\'est pas un conseil financier ; c\'est vous qui décidez.';

  @override
  String get affordPriceLabel => 'Prix';

  @override
  String affordPriceLine(String price) {
    return 'Le prix saisi : $price';
  }

  @override
  String get affordPriceInvalid =>
      'Saisissez un montant, par exemple 120 ou 120,50.';

  @override
  String get affordMoneyIn => 'Entrées';

  @override
  String get affordMoneyOut => 'Sorties';

  @override
  String get affordNoRecords => 'aucune entrée';

  @override
  String get affordNothing =>
      'Vos données ne contiennent aucune entrée d\'argent affichable des trois derniers mois complets, ou le domaine finances est désactivé.';

  @override
  String get weeklySupportTitle => 'Ce que vous suivez, semaine après semaine';

  @override
  String get weeklySupportIntro =>
      'Pour chaque élément choisi, vos propres données des deux dernières semaines complètes côte à côte. Pas d\'objectif, pas de conseil ; c\'est vous qui décidez.';

  @override
  String get weeklySupportNoneChosen =>
      'Choisissez ce que vous voulez suivre chaque semaine.';

  @override
  String get weeklySupportNothing =>
      'Aucune donnée à afficher pour cette semaine.';

  @override
  String get weeklySupportChoose => 'Choisir quoi suivre';

  @override
  String get experimentTitle => 'Votre expérience personnelle';

  @override
  String get experimentIntro =>
      'Choisissez une chose que vous notez et une chose que vous mesurez. L\'app place les jours avec la première à côté des autres jours, uniquement à partir de vos données, sur ce téléphone.';

  @override
  String get experimentStart => 'Lancer une expérience';

  @override
  String get experimentConditionLabel => 'Jours avec';

  @override
  String get experimentOutcomeLabel => 'Regarder';

  @override
  String get experimentConsent =>
      'À partir d\'aujourd\'hui, l\'app lit vos données de santé sur ce téléphone pour placer ces deux éléments côte à côte. Rien ne quitte le téléphone. Cela ne montre pas une cause et n\'est pas un avis médical. Vous pouvez arrêter à tout moment ; rien de l\'expérience n\'est alors conservé.';

  @override
  String get experimentAgree => 'J\'accepte';

  @override
  String experimentDaysWith(String thing) {
    return 'Jours avec $thing';
  }

  @override
  String experimentDaysWithout(String thing) {
    return 'Jours sans $thing';
  }

  @override
  String get experimentNoCause =>
      'Cela ne montre pas une cause : ce sont seulement vos données côte à côte.';

  @override
  String get experimentStop => 'Arrêter l\'expérience';

  @override
  String get experimentTooEarly =>
      'Aucune journée complète ne s\'est encore écoulée depuis le début.';

  @override
  String get experimentNothing => 'Aucune donnée à afficher pour ces jours.';

  @override
  String get decisionNotWhole =>
      'Non affiché ici : ces données sont désactivées ou ne peuvent pas être lues en entier.';

  @override
  String get stripKindAsset => 'Vos objets';

  @override
  String get stripKindTracker => 'Nouvelle mesure';

  @override
  String get stripKindCategory => 'Nouvelle catégorie';

  @override
  String get stripKindPlan => 'Plan';

  @override
  String get stripKindFinanceRule => 'Règle de catégorie';

  @override
  String get stripKindBudget => 'Budget';

  @override
  String get stripKindFinanceGoal => 'Objectif d\'épargne';

  @override
  String get stripKindSubscription => 'Abonnement';

  @override
  String get stripKindPortfolio => 'Placement';

  @override
  String get stripKindStudy => 'Étude';

  @override
  String get stripKindWorkout => 'Entraînement';

  @override
  String get stripKindMeal => 'Repas';

  @override
  String get stripKindBody => 'Mesure corporelle';

  @override
  String get stripKindVitals => 'Pouls et tension';

  @override
  String get stripKindTask => 'Tâche';

  @override
  String get stripKindRoutine => 'Routine';

  @override
  String get stripKindLifePlan => 'Plan de vie';

  @override
  String get stripKindLifePlanProgress => 'Avancement du plan';

  @override
  String get stripKindHabitCheck => 'Habitude';

  @override
  String get stripKindJournal => 'Journal';

  @override
  String get stripKindOther => 'Entrée';

  @override
  String get stripFieldEntity => 'Lié à';

  @override
  String get stripFieldName => 'Nom';

  @override
  String get stripFieldTitle => 'Titre';

  @override
  String get stripFieldCategory => 'Catégorie';

  @override
  String get stripFieldPeriod => 'Période';

  @override
  String get stripFieldNextCharge => 'Prochain prélèvement';

  @override
  String get stripFieldPattern => 'Mots de la note';

  @override
  String get stripFieldType => 'Type';

  @override
  String get stripFieldQuantity => 'Quantité';

  @override
  String get stripFieldAmountTold => 'Montant indiqué';

  @override
  String get stripFieldRole => 'Le montant est';

  @override
  String get stripFieldThing => 'Objet';

  @override
  String get stripFieldThingKind => 'Type d\'objet';

  @override
  String get stripFieldBoughtOn => 'Acheté le';

  @override
  String get stripFieldWarranty => 'Garantie jusqu\'au';

  @override
  String get stripFieldReminder => 'Rappel';

  @override
  String get stripFieldDue => 'Échéance';

  @override
  String get stripFieldKm => 'Au kilométrage';

  @override
  String get stripFieldCadence => 'Fréquence';

  @override
  String get stripFieldTarget => 'Objectif';

  @override
  String get stripFieldUnit => 'Unité';

  @override
  String get stripFieldMinutes => 'Minutes';

  @override
  String get stripFieldFoods => 'Aliments';

  @override
  String get stripFieldCalories => 'Calories';

  @override
  String get stripFieldGrams => 'Grammes';

  @override
  String get stripFieldMeal => 'Repas';

  @override
  String get stripFieldMetric => 'Mesure';

  @override
  String get stripFieldLower => 'Valeur basse';

  @override
  String get stripFieldUpper => 'Valeur haute';

  @override
  String get stripFieldActivity => 'Activité';

  @override
  String get stripFieldState => 'État';

  @override
  String get stripFieldCloses => 'Termine la tâche';

  @override
  String get stripFieldRoutine => 'Routine';

  @override
  String get stripFieldDays => 'Jours';

  @override
  String get stripFieldHorizon => 'Horizon';

  @override
  String get stripFieldPlan => 'Plan';

  @override
  String get stripFieldPercent => 'Avancement';

  @override
  String get stripFieldText => 'Texte';

  @override
  String get stripFieldPreview => 'Aperçu';

  @override
  String get stripFieldCourse => 'Cours ou livre';

  @override
  String get stripFieldOther => 'Détail';

  @override
  String get stripEntityNone => 'Aucun de ceux-ci';

  @override
  String get stripEntityChoose =>
      'Plusieurs de vos entrées portent ce nom. Choisissez-en une, ou aucune.';

  @override
  String get stripValueUnreadable => 'pas clair';

  @override
  String get stripPeriodQuarterly => 'Tous les trois mois';

  @override
  String get stripPortfolioTypeStock => 'Action';

  @override
  String get stripPortfolioTypeCrypto => 'Crypto';

  @override
  String get stripPortfolioTypeGold => 'Or';

  @override
  String get stripPortfolioRoleUnit => 'Prix d\'une unité';

  @override
  String get stripPortfolioRoleTotal => 'Total payé';

  @override
  String get stripPortfolioRoleValue => 'Valeur actuelle indiquée';

  @override
  String stripProblemAsked(String field) {
    return '$field : pas encore indiqué. Touchez pour le faire.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field n\'est pas un jour. Choisissez un jour.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field est après aujourd\'hui. Choisissez aujourd\'hui ou un jour antérieur.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field doit être après aujourd\'hui.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field : texte trop long. Raccourcissez-le.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field doit être supérieur à zéro.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field est hors des valeurs enregistrables. Vérifiez cette valeur.';
  }

  @override
  String get stripProblemMoodRange =>
      'L\'humeur est un nombre entier de 1 à 5.';

  @override
  String stripProblemUnit(String field) {
    return 'L\'unité de $field ne convient pas. Vérifiez-la.';
  }

  @override
  String stripProblemChoose(String field) {
    return 'Choisissez $field.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field n\'apparaît pas dans vos mots. Vérifiez cette valeur.';
  }

  @override
  String get stripProblemPressureOrder =>
      'La valeur basse doit être inférieure à la valeur haute.';

  @override
  String get stripAlreadySavedThatDay =>
      'Vous avez déjà enregistré une entrée semblable ce jour-là.';

  @override
  String get storyFinanceRuleExists =>
      'Vous avez déjà cette règle. Rien de nouveau n\'est ajouté.';

  @override
  String storyAssetThingExists(String name) {
    return '$name fait déjà partie de vos objets. Il reste tel quel ; un second n\'est pas créé.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '$count an',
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
      other: '$countString pas',
      one: '$countString pas',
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
      other: '$countString tasses',
      one: '$countString tasse',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value sur 5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value bpm';
  }

  @override
  String stripUnitPercent(String value) {
    return '$value %';
  }

  @override
  String stripUnitShares(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString unités',
      one: '$countString unité',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'Personne';

  @override
  String get stripEntityKindAccount => 'Compte';

  @override
  String get stripEntityKindPlace => 'Lieu';

  @override
  String get stripEntityKindThing => 'Objet';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'Cet abonnement est tenu en $currency. Une modification dans une autre devise n\'est pas faite, rien n\'est converti.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name est enregistré comme un autre type de placement. Le type n\'est pas changé ; rien n\'a été enregistré.';
  }

  @override
  String get stripCurrencyKept =>
      'Ceci est tenu dans une autre devise. Une modification dans une autre devise n\'est pas faite, rien n\'est converti.';

  @override
  String get storyFinanceRuleNoMovements =>
      'Vos mouvements ne peuvent pas être lus ici, donc cette règle n\'a pas d\'aperçu. Rien n\'est enregistré.';

  @override
  String get stripSourceBank => 'votre relevé bancaire';

  @override
  String get stripSourceFile => 'un fichier importé';

  @override
  String get searchWordOther => 'Autre';

  @override
  String get searchWordAssetStock => 'Actions';

  @override
  String get searchWordAssetCrypto => 'Crypto';

  @override
  String get searchWordAssetGold => 'Or';

  @override
  String get searchWordAssetCash => 'Espèces';

  @override
  String get searchWordBiweekly => 'Toutes les deux semaines';

  @override
  String get searchWordQuarterly => 'Tous les trois mois';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '$count an',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'En pause';

  @override
  String get searchWordStopped => 'Abandonné';

  @override
  String get searchWordCompleted => 'Terminé';

  @override
  String get searchWordStudy => 'Études';

  @override
  String get meaningConsentTitle =>
      'Recherche par le sens avec un service externe';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'Pour retrouver vos entrées par leur sens et pas seulement par leurs mots, LifeOS envoie à $recipient (pays de traitement : $country) : le texte des entrées et des souvenirs conservés que la recherche peut lire (uniquement les domaines que vous avez activés), les mots que vous recherchez et un code pour votre compte (ni votre nom ni votre e-mail). Le service transforme les textes en nombres et les renvoie. Rien n\'est envoyé avant votre accord ici.';
  }

  @override
  String get meaningConsentHealth =>
      'Ces textes peuvent contenir des informations de santé. En acceptant, vous donnez votre consentement explicite à ce transfert. Il est distinct de toutes les autres autorisations, et refuser ne change rien d\'autre.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient utilise les textes uniquement pour produire ces nombres, et pour rien d\'autre. Il ne les garde pas plus longtemps que nécessaire pour répondre et supprime tout ce qu\'il détient pour votre compte au plus tard 30 jours après votre retrait. Sur ce téléphone, les nombres ne sont gardés que pendant que l\'app fonctionne.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'Vous pouvez retirer votre accord à tout moment. La recherche n\'utilise alors que les mots, les nombres sur ce téléphone sont supprimés et $recipient est invité à supprimer ce qu\'il détient pour votre compte.';
  }

  @override
  String get meaningConsentOn => 'Autorisé';

  @override
  String get meaningConsentOff => 'Non autorisé';

  @override
  String get meaningConsentGrant => 'J\'accepte';

  @override
  String get meaningConsentWithdraw => 'Retirer';

  @override
  String get meaningConsentFailed =>
      'Enregistrement impossible. Votre choix reste tel qu\'il était.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'Accord retiré. $recipient n\'a pas encore confirmé la suppression ; LifeOS redemande à chaque ouverture de cette page.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return 'Donner $value aussi aux autres entrées avec les mots « $words » ?';
  }

  @override
  String get correctionLearnOnce => 'Seulement cette fois';

  @override
  String get correctionLearnAlways => 'Toujours';

  @override
  String get correctionLearnPreviewTitle => 'Avant tout changement';

  @override
  String get correctionLearnPreviewSub =>
      'Ces entrées enregistrées contiennent les mêmes mots. Décochez celles qui doivent rester telles quelles. Chaque changement peut être annulé seul dans l\'historique.';

  @override
  String get correctionLearnPreviewNone =>
      'Aucune autre entrée enregistrée ne changerait. La règle vaut pour ce que vous racontez à partir de maintenant.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'Maintenant : $from · nouveau : $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'Une règle pour les mêmes mots donne déjà $value. Retirez-la d\'abord.';
  }

  @override
  String get correctionLearnTakeBackOld => 'Retirer cette règle';

  @override
  String get correctionLearnApply => 'Garder la règle';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'Règle gardée. Modifiées : $changed · laissées telles quelles : $left';
  }

  @override
  String get correctionLearnNotKept =>
      'La règle n\'a pas été gardée. Rien n\'a été modifié.';

  @override
  String get correctionRulesTitle => 'Appris de vos corrections';

  @override
  String get correctionRulesEmpty =>
      'Aucune règle pour l\'instant. Après une correction, vous pouvez choisir « Toujours ».';

  @override
  String correctionRulesRule(String words, String value) {
    return '« $words » : $value';
  }

  @override
  String get correctionRulesWithdrawn => 'Retirée';

  @override
  String get correctionRulesWithdraw => 'Retirer';

  @override
  String get correctionRulesWithdrawAsk =>
      'Retirer cette règle ? Elle ne changera plus rien à partir de maintenant.';

  @override
  String get correctionRulesWithdrawUndo =>
      'Retirer et annuler ses changements';

  @override
  String get correctionRulesWithdrawKeep => 'Retirer, garder ses changements';

  @override
  String get correctionRulesErase => 'Effacer';

  @override
  String get correctionRulesEraseAsk =>
      'Effacer cette règle du téléphone ? Ce qu\'elle a changé reste tel quel.';

  @override
  String correctionRulesLeft(int count) {
    return 'Modifiées à nouveau depuis, laissées telles quelles : $count';
  }

  @override
  String get correctionLearnWords =>
      'La règle vaut pour les entrées contenant tous ces mots (touchez-en un pour l\'exclure) :';

  @override
  String get countryNameAT => 'Autriche';

  @override
  String get countryNameBE => 'Belgique';

  @override
  String get countryNameBG => 'Bulgarie';

  @override
  String get countryNameHR => 'Croatie';

  @override
  String get countryNameCY => 'Chypre';

  @override
  String get countryNameCZ => 'Tchéquie';

  @override
  String get countryNameDK => 'Danemark';

  @override
  String get countryNameEE => 'Estonie';

  @override
  String get countryNameFI => 'Finlande';

  @override
  String get countryNameFR => 'France';

  @override
  String get countryNameDE => 'Allemagne';

  @override
  String get countryNameGR => 'Grèce';

  @override
  String get countryNameHU => 'Hongrie';

  @override
  String get countryNameIE => 'Irlande';

  @override
  String get countryNameIT => 'Italie';

  @override
  String get countryNameLV => 'Lettonie';

  @override
  String get countryNameLT => 'Lituanie';

  @override
  String get countryNameLU => 'Luxembourg';

  @override
  String get countryNameMT => 'Malte';

  @override
  String get countryNameNL => 'Pays-Bas';

  @override
  String get countryNamePL => 'Pologne';

  @override
  String get countryNamePT => 'Portugal';

  @override
  String get countryNameRO => 'Roumanie';

  @override
  String get countryNameSK => 'Slovaquie';

  @override
  String get countryNameSI => 'Slovénie';

  @override
  String get countryNameES => 'Espagne';

  @override
  String get countryNameSE => 'Suède';

  @override
  String get countryNameUS => 'États-Unis';

  @override
  String get countryNameGB => 'Royaume-Uni';

  @override
  String get countryNameBR => 'Brésil';

  @override
  String get countryNameJP => 'Japon';

  @override
  String get countryNameKR => 'Corée du Sud';

  @override
  String get countryNameTR => 'Turquie';

  @override
  String get healthReadTypes => 'Ce qui est lu';

  @override
  String get healthTypeSleep => 'Sommeil';

  @override
  String get healthTypeWorkout => 'Entraînements';

  @override
  String get healthTypeSteps => 'Pas';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count derniers jours',
      one: '$count dernier jour',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return 'Sera lu : $what, $period.';
  }

  @override
  String get healthReadNothing => 'Choisissez au moins un type.';

  @override
  String get healthPausedNote =>
      'En pause : rien n\'est lu tant que vous ne choisissez pas Lire maintenant.';

  @override
  String get healthReadCancelled => 'Lecture annulée. Rien n\'en a été gardé.';

  @override
  String get healthForgetTitle => 'Oublier cette source ?';

  @override
  String get healthForgetStays =>
      'Reste : les données que vous avez déjà enregistrées.';

  @override
  String get healthForgetGoes =>
      'Part : la connexion, ses marques, votre choix de types et de période, et ce que cet écran a lu sans l\'enregistrer.';

  @override
  String get healthForgetSystem =>
      'L\'accès donné dans le système ne peut être retiré que dans les réglages du système.';

  @override
  String chatEntryFrom(String area) {
    return 'Depuis $area';
  }

  @override
  String get chatEntryHide => 'Masquer';

  @override
  String get chatEntryExampleHealth =>
      'Par exemple : dormi 7 heures, bu 2 litres d\'eau';

  @override
  String get chatEntryExampleFinance =>
      'Par exemple : dépensé 40 pour le déjeuner';

  @override
  String get chatEntryExampleEducation =>
      'Par exemple : étudié l\'anglais 30 minutes';

  @override
  String get chatEntryExampleLife =>
      'Par exemple : course à pied ce matin, appeler maman vendredi';

  @override
  String get chatEntryExampleVehicle =>
      'Par exemple : entretien de la voiture aujourd\'hui à 45 000 km';

  @override
  String get rk1WroteDown => 'Je l’ai noté';

  @override
  String get rk1Field => 'Code de récupération';

  @override
  String get rk1Check => 'Vérifier le code';

  @override
  String get rk1ShowAgain => 'Afficher à nouveau le code';

  @override
  String get rk1Hidden =>
      'Le code est masqué tant que LifeOS est en arrière-plan.';

  @override
  String get rk1NotWritten =>
      'Le nouveau code n’a pas été enregistré. Réessayez ; tant qu’il n’est pas enregistré, gardez tout code que vous aviez avant.';

  @override
  String get syncKeysRowTitle => 'Clés de synchronisation chiffrée';

  @override
  String get syncKeysRowSub =>
      'Code de récupération, vos téléphones, le chemin du retour';

  @override
  String get syncKeysTitle => 'Synchronisation chiffrée';

  @override
  String get syncKeysSignedOut =>
      'La synchronisation chiffrée n’est pas activée pour ce compte sur ce téléphone.';

  @override
  String get syncKeysStartRowSub =>
      'Désactivée sur ce téléphone. Vous la démarrez ici';

  @override
  String get syncKeysStartsWithCode =>
      'La synchronisation chiffrée est désactivée sur ce téléphone. Elle démarre ici d’elle-même dès que vous avez créé votre code de récupération. Ce qui est synchronisé quitte ce téléphone chiffré.';

  @override
  String get syncKeysStartsWithPairing =>
      'La synchronisation chiffrée est désactivée sur ce téléphone. Elle démarre ici d’elle-même dès que ce téléphone est approuvé ou que votre code de récupération ouvre vos données.';

  @override
  String get syncKeysSignInAgain =>
      'Pour votre sécurité, reconnectez-vous à votre compte, puis réessayez.';

  @override
  String get syncKeysFailed =>
      'Cela n’a pas fonctionné. Vérifiez votre connexion et réessayez.';

  @override
  String get syncKeysTryAgain => 'Réessayer';

  @override
  String get syncKeysCancel => 'Annuler';

  @override
  String get syncKeysCodeNoMatch =>
      'Ce code n’ouvre pas les données synchronisées de ce compte. Vérifiez-le et réessayez.';

  @override
  String get syncKeysSignInNeeded =>
      'Sur un nouveau téléphone, vous vous connectez d’abord à ce compte, puis vous saisissez le code. Le code seul ne suffit pas.';

  @override
  String get syncKeysSignInApple =>
      'Ce compte n’a pas de mot de passe : il se connecte avec Apple. Sur un nouveau téléphone, vous vous connectez d’abord avec le même compte Apple, puis vous saisissez le code.';

  @override
  String get syncKeysSignInGoogle =>
      'Ce compte n’a pas de mot de passe : il se connecte avec Google. Sur un nouveau téléphone, vous vous connectez d’abord avec le même compte Google, puis vous saisissez le code.';

  @override
  String syncKeysStartedOver(String date) {
    return 'Votre synchronisation chiffrée est repartie de zéro le $date. Ce qui a été synchronisé avant cette date ne s’ouvre pas sur les téléphones configurés depuis.';
  }

  @override
  String get syncKeysOwed =>
      'Vos clés ont changé. Créez maintenant un nouveau code de récupération, pour pouvoir toujours retrouver vos données.';

  @override
  String get syncKeysNoCode =>
      'Vous n’avez pas encore de code de récupération. Créez-en un maintenant, pour pouvoir ouvrir vos données sur un nouveau téléphone.';

  @override
  String get syncKeysReady =>
      'Ce téléphone se synchronise de façon chiffrée. Seuls vos téléphones, ou votre code de récupération avec votre compte, peuvent ouvrir vos données.';

  @override
  String get syncKeysNewCode => 'Créer un nouveau code de récupération';

  @override
  String get syncKeysAddPhone => 'Ajouter un téléphone';

  @override
  String get syncKeysCodeSeen => 'Quelqu’un a peut-être vu mon code';

  @override
  String get syncKeysRemoveOthers => 'Retirer tous les autres téléphones';

  @override
  String get syncKeysRemoveOthersBody =>
      'Tous vos autres téléphones arrêtent de se synchroniser et ne peuvent pas lire ce que vous ajoutez à partir de maintenant. Ce qu’ils ont déjà reste sur eux. Il se peut que vous deviez vous reconnecter ; ensuite, vous créez un nouveau code de récupération.';

  @override
  String get syncKeysRemoveOthersYes => 'Les retirer';

  @override
  String get syncKeysOlderStays =>
      'Ce qui a été synchronisé avant cette étape s’ouvre encore sur vos téléphones qui l’avaient, et avec votre nouveau code de récupération.';

  @override
  String get syncKeysPairThis =>
      'Approuver ce téléphone sur mon autre téléphone';

  @override
  String get syncKeysEnterCode => 'Saisir le code de récupération';

  @override
  String get syncKeysEnterCodeBody =>
      'Saisissez le code de récupération que vous avez noté. Il est vérifié avant que quoi que ce soit soit enregistré sur ce téléphone.';

  @override
  String get syncKeysOpen => 'Ouvrir mes données';

  @override
  String get syncKeysOpened =>
      'Vos données synchronisées s’ouvrent de nouveau sur ce téléphone.';

  @override
  String get syncKeysOpenedOlder =>
      'Votre code a ouvert une partie de vos données : ce qui a été synchronisé avant que vos clés changent, après la création de ce code. Pour le reste, approuvez ce téléphone sur un autre de vos téléphones. Si vous n’en avez pas, revenez en arrière pour les autres solutions.';

  @override
  String get syncKeysTakeBack => 'Reprendre mon compte';

  @override
  String get syncKeysTakeBackBody =>
      'Ce téléphone détient vos clés d’avant le nouveau départ. En reprenant votre compte, elles redeviennent les clés de votre compte. Tous vos autres téléphones arrêtent de se synchroniser tant que vous ne les approuvez pas à nouveau, et ce que les téléphones configurés après le nouveau départ ont synchronisé depuis ne s’ouvre pas ici. Il se peut que vous deviez vous reconnecter ; ensuite, vous créez un nouveau code de récupération.';

  @override
  String get syncKeysTakeBackNo =>
      'Ce téléphone ne peut pas reprendre votre compte. Utilisez un autre de vos téléphones qui se synchronisait avant, ou votre code de récupération.';

  @override
  String get syncKeysStartOver => 'Repartir de zéro';

  @override
  String get syncKeysStartOverFirst =>
      'Avez-vous encore votre code de récupération, ou un autre téléphone avec vos données ? Essayez d’abord cela ; cela peut ouvrir vos données sans repartir de zéro.';

  @override
  String get syncKeysStartOverBody =>
      'Si vous repartez de zéro, tout ce qui a été synchronisé jusqu’ici reste verrouillé : il ne peut pas être ouvert sur ce téléphone, et personne ne peut l’ouvrir pour vous, pas même nous. Les données sur ce téléphone restent. Vos autres téléphones arrêtent de se synchroniser tant que vous ne les approuvez pas à nouveau.';

  @override
  String get syncKeysStartOverAgree =>
      'Je comprends que mes données synchronisées auparavant ne peuvent pas être ouvertes ici.';

  @override
  String get syncKeysStartedOverDone =>
      'La synchronisation est repartie de zéro. Créez maintenant un nouveau code de récupération.';

  @override
  String get syncKeysSetAside => 'Utiliser la clé de mon compte';

  @override
  String get syncKeysSetAsideBody =>
      'La clé de ce téléphone est mise de côté, pas supprimée. Ensuite, approuvez ce téléphone sur un autre de vos téléphones, ou saisissez votre code de récupération.';

  @override
  String get syncKeysPairWaiting =>
      'Sur un téléphone qui se synchronise déjà, ouvrez Réglages, Clés de synchronisation chiffrée, Ajouter un téléphone. Gardez cet écran ouvert.';

  @override
  String get syncKeysPairCompare =>
      'Votre autre téléphone affiche maintenant un code. Ne dites oui là-bas que s’il est identique à celui-ci :';

  @override
  String get syncKeysPaired =>
      'Ce téléphone ouvre maintenant vos données synchronisées.';

  @override
  String get syncKeysAddWaiting =>
      'En attente du nouveau téléphone. Gardez cet écran ouvert.';

  @override
  String get syncKeysAddNone =>
      'Aucun téléphone ne fait de demande en ce moment. Sur le nouveau téléphone, connectez-vous et choisissez « Approuver ce téléphone sur mon autre téléphone ».';

  @override
  String get syncKeysAddWho =>
      'Ces téléphones demandent à ouvrir vos données synchronisées. N’en choisissez un que si vous l’avez demandé vous-même à l’instant, sur un téléphone que vous avez en main :';

  @override
  String get syncKeysLookAgain => 'Vérifier à nouveau';

  @override
  String get syncKeysSameCode => 'Même code, ajouter ce téléphone';

  @override
  String get syncKeysNotSame => 'Les codes sont différents';

  @override
  String get syncKeysAdded =>
      'Le nouveau téléphone a été ajouté. Il se synchronise à partir de maintenant.';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '« $device » demande à ouvrir vos données synchronisées. Ne dites oui que si vous l’avez demandé vous-même à l’instant, sur un téléphone que vous avez en main, et qu’il affiche le même code : $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      'Si ce n’était pas vous, changez votre mot de passe et n’approuvez aucun téléphone que vous ne connaissez pas.';

  @override
  String get syncKeysNotYouApple =>
      'Si ce n’était pas vous, sécurisez votre compte Apple, par exemple avec un nouveau mot de passe sur ce compte, et n’approuvez aucun téléphone que vous ne connaissez pas.';

  @override
  String get syncKeysNotYouGoogle =>
      'Si ce n’était pas vous, sécurisez votre compte Google, par exemple avec un nouveau mot de passe sur ce compte, et n’approuvez aucun téléphone que vous ne connaissez pas.';

  @override
  String get syncKeysNotYouOther =>
      'Si ce n’était pas vous, sécurisez votre moyen de connexion et n’approuvez aucun téléphone que vous ne connaissez pas.';

  @override
  String get syncKeysStartOverNotNeeded =>
      'Ce téléphone ouvre déjà vos données synchronisées. Il n’y a pas besoin de repartir de zéro.';

  @override
  String get syncKeysStartOverNothing =>
      'Il n’y a pas encore de synchronisation chiffrée à faire repartir de zéro.';

  @override
  String get syncKeysStartOverRaced =>
      'Un autre téléphone a changé vos clés au même moment. Rien n’a été modifié ici. Revenez en arrière et vérifiez à nouveau.';

  @override
  String get syncKeysStartOverOlderBody =>
      'Ce téléphone ouvre encore ce qui a été synchronisé pendant qu’il était utilisé. Si vous repartez de zéro, ce que vos autres téléphones ont synchronisé après que ce téléphone a cessé de se synchroniser reste verrouillé : il ne peut pas être ouvert sur ce téléphone, et personne ne peut l’ouvrir pour vous, pas même nous. Vos autres téléphones arrêtent de se synchroniser tant que vous ne les approuvez pas à nouveau.';

  @override
  String get syncKeysStartOverOlderAgree =>
      'Je comprends que les données synchronisées plus tard par mes autres téléphones ne peuvent pas être ouvertes ici.';

  @override
  String get syncKeysPairDiffer =>
      'Si les codes ne sont pas identiques, n’approuvez rien sur l’autre téléphone et recommencez ici.';

  @override
  String get syncKeysStartAgain => 'Recommencer';

  @override
  String get syncKeysNotSameNext =>
      'Sur le nouveau téléphone, touchez « Recommencer », puis choisissez-le ici encore une fois.';

  @override
  String get syncKeysChanged =>
      'Votre compte ou ce téléphone a changé entre-temps. Vérifiez à nouveau avant de réessayer.';

  @override
  String get searchClearTooltip => 'Effacer la recherche';

  @override
  String get zReportPhotoRemove => 'Retirer la photo';

  @override
  String get healthReadNoneHere =>
      'Ce téléphone ne peut fournir aucun de ces types de santé.';

  @override
  String get startSimpleIntro =>
      'Commencez par raconter votre journée dans le chat. D’autres éléments apparaîtront ici au fil de votre utilisation.';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count autres domaines apparaîtront ici quand vous les utiliserez',
      one: '$count autre domaine apparaîtra ici quand vous l’utiliserez',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'Afficher l’écran d’accueil complet';

  @override
  String get startShowSimple => 'Utiliser l’écran d’accueil simplifié';

  @override
  String get correctionValueGone => 'un élément qui n’existe plus';

  @override
  String get ritualTitleMorning => 'Votre matinée';

  @override
  String get ritualTitleEvening => 'Votre soirée';

  @override
  String get ritualCardStart =>
      'Quelques questions courtes, une par domaine que vous utilisez.';

  @override
  String get ritualCardContinue => 'Reprenez là où vous vous êtes arrêté.';

  @override
  String get ritualQuestionSleep => 'Comment avez-vous dormi ?';

  @override
  String get ritualQuestionIntention =>
      'Qu’est-ce qui compte le plus pour vous aujourd’hui ?';

  @override
  String get ritualQuestionMood => 'Comment vous sentez-vous ce soir ?';

  @override
  String get ritualQuestionSpend => 'Une dépense ou un paiement ?';

  @override
  String get ritualQuestionLearn => 'Quelque chose appris ou à apprendre ?';

  @override
  String get ritualQuestionDone => 'Qu’avez-vous terminé aujourd’hui ?';

  @override
  String get ritualQuestionVehicle =>
      'Quelque chose concernant votre véhicule, comme le carburant ou un entretien ?';

  @override
  String get ritualQuestionOpen => 'Quelque chose à noter ?';

  @override
  String ritualStep(int current, int total) {
    return 'Question $current sur $total';
  }

  @override
  String get ritualAnswerHint => 'Votre réponse';

  @override
  String get ritualSend => 'Envoyer';

  @override
  String get ritualSkip => 'Passer';

  @override
  String get ritualNotToday => 'Pas aujourd’hui';

  @override
  String get ritualDoneMorning => 'C’est tout pour ce matin.';

  @override
  String get ritualDoneEvening => 'C’est tout pour ce soir.';

  @override
  String get ritualNothingTaken =>
      'Rien à enregistrer ici. Vous pouvez le dire dans le chat à tout moment.';

  @override
  String get ritualSettled => 'Plus rien à demander pour l’instant.';

  @override
  String get ritualSkipped => 'D’accord. À la prochaine.';

  @override
  String get ritualIsOff =>
      'Les questions du matin et du soir sont désactivées.';

  @override
  String get ritualEnded =>
      'Ce rituel a été ouvert il y a un moment, il n’accepte plus de réponses.';

  @override
  String get ritualOtherAccount =>
      'Un autre compte est connecté, rien n’est donc enregistré ici.';

  @override
  String ritualDayNote(String day) {
    return 'Ces réponses vont au $day.';
  }

  @override
  String get ritualTurnOff => 'Désactiver';

  @override
  String get ritualTurnOn => 'Activer';

  @override
  String get ritualOffSaid =>
      'Les questions du matin et du soir sont désactivées. Vous pouvez les réactiver dans les Réglages.';

  @override
  String get ritualChoiceNotKept =>
      'Ce choix n’a pas pu être enregistré. Veuillez réessayer.';

  @override
  String get ritualBackToToday => 'Retour à Aujourd’hui';

  @override
  String get ritualSettingsTitle => 'Questions du matin et du soir';

  @override
  String get ritualSettingsSub =>
      'Quelques questions courtes dans Aujourd’hui, le matin et le soir. Passer est toujours possible.';

  @override
  String get settingsNoticesTitle => 'Notifications de LifeOS';

  @override
  String get settingsNoticesSub =>
      'Les rappels que vous réglez arrivent à leur heure. De lui-même, LifeOS écrit au plus trois fois par semaine et pas la nuit. Désactivé : rien n’arrive.';

  @override
  String get settingsNoticesBlocked =>
      'Votre téléphone n’autorise pas les notifications de LifeOS. Vous pouvez changer cela dans les réglages du téléphone.';

  @override
  String get startShowRiver => 'Afficher la rivière du jour';

  @override
  String get healthNeedsSignIn =>
      'Connectez-vous d\'abord. L\'autorisation pour les données de santé est liée à votre compte ; sans compte, rien n\'est demandé ni lu.';

  @override
  String healthNeedsPermission(String source) {
    return 'Autorisez d\'abord les données de santé dans LifeOS. Ensuite, $source vous demandera ce qui peut être lu.';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source ne fonctionne pas sur ce téléphone. Vous pouvez quand même parler à LifeOS de votre sommeil et de vos entraînements.';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source n\'est pas installé ou doit être mis à jour. Faites-le d\'abord, puis réessayez.';
  }

  @override
  String get healthStoreGet => 'Ouvrir la boutique';

  @override
  String healthSheetFailed(String source) {
    return 'L\'écran d\'autorisation de $source ne s\'est pas ouvert. Rien n\'a été lu.';
  }

  @override
  String get importPickerFailed =>
      'La fenêtre des fichiers ou le fichier n\'a pas pu être ouvert. Rien n\'a été modifié. Réessayez ou choisissez un autre fichier.';

  @override
  String get confirmSwitchTitle => 'Demander avant d’enregistrer';

  @override
  String get confirmSwitchSub =>
      'Si désactivé, une nouvelle dépense claire écrite dans le chat est enregistrée aussitôt, marquée « Enregistré sans demander », et tu peux l’annuler. Pour tout le reste, la question est toujours posée.';

  @override
  String get confirmSwitchCardOff =>
      'Enregistrer les dépenses claires sans demander';

  @override
  String get confirmSwitchCardOn => 'Redemander avant d’enregistrer';

  @override
  String get confirmSwitchSaidOff =>
      'Désormais, j’enregistre une nouvelle dépense claire sans demander. Tu peux l’annuler, et je demande toujours pour tout le reste. Pour revenir en arrière, écris « demande avant d’enregistrer ».';

  @override
  String get confirmSwitchSaidOn => 'Je demande avant d’enregistrer.';

  @override
  String get openChoiceTitle => 'Un choix est en attente';

  @override
  String openChoiceLastCommon(String value) {
    return 'Dernière valeur commune : $value';
  }

  @override
  String get openChoiceNoCommon => 'Pas encore de valeur commune';

  @override
  String get openChoiceKeepBoth => 'Garder les deux';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '$count entrée',
    );
    return 'Un choix est en attente pour $_temp0 ; le total utilise la dernière valeur commune';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées ne sont pas dans le total',
      one: '$count entrée n’est pas dans le total',
    );
    return '$_temp0 : pas de valeur commune';
  }

  @override
  String get recordFieldDirection => 'Sens';

  @override
  String get recordFieldTxType => 'Type d’opération';

  @override
  String get recordFieldAvgPrice => 'Prix moyen';

  @override
  String get recordFieldOdometerKm => 'Compteur kilométrique (km)';

  @override
  String get recordFieldEnergyKwh => 'Énergie (kWh)';

  @override
  String get recordFieldSets => 'Séries';

  @override
  String get recordFieldReps => 'Répétitions';

  @override
  String get recordFieldAvgHeartRate => 'Pouls moyen';

  @override
  String get recordFieldMaxHeartRate => 'Pouls maximal';

  @override
  String get recordFieldHrZoneMinutes => 'Minutes par zone de pouls';

  @override
  String get recordFieldDistanceKm => 'Distance (km)';

  @override
  String get recordFieldZoneMinutes => 'Minutes par zone';

  @override
  String get recordFieldSodiumMg => 'Sodium (mg)';

  @override
  String get recordFieldPotassiumMg => 'Potassium (mg)';

  @override
  String get recordFieldMagnesiumMg => 'Magnésium (mg)';

  @override
  String get recordFieldOmega3G => 'Oméga-3 (g)';

  @override
  String get recordFieldIronMg => 'Fer (mg)';

  @override
  String get recordFieldVitB12Mcg => 'Vitamine B12 (µg)';

  @override
  String get recordFieldVitDIu => 'Vitamine D (UI)';

  @override
  String get recordFieldZincMg => 'Zinc (mg)';

  @override
  String get recordFieldGlycemicLoad => 'Charge glycémique';

  @override
  String get recordFieldPortionGrams => 'Portion (g)';

  @override
  String get recordFieldLeftArmCm => 'Bras gauche (cm)';

  @override
  String get recordFieldRightArmCm => 'Bras droit (cm)';

  @override
  String get recordFieldLeftThighCm => 'Cuisse gauche (cm)';

  @override
  String get recordFieldRightThighCm => 'Cuisse droite (cm)';

  @override
  String get recordFieldLeftCalfCm => 'Mollet gauche (cm)';

  @override
  String get recordFieldRightCalfCm => 'Mollet droit (cm)';

  @override
  String get recordFieldShouldersCm => 'Épaules (cm)';

  @override
  String get recordFieldLabName => 'Laboratoire';

  @override
  String get recordFieldBurnoutScore => 'Score d’épuisement';

  @override
  String get recordFieldMentalClarity => 'Clarté mentale';

  @override
  String get recordFieldDeepWorkHours => 'Travail en profondeur (heures)';

  @override
  String get recordFieldBreathworkMinutes => 'Exercices de respiration (min)';

  @override
  String get recordFieldIntakeTiming => 'Moment de la prise';

  @override
  String get recordFieldScheduledTimes => 'Heures prévues';

  @override
  String get recordFieldIsCyclic => 'Prise par cycles';

  @override
  String get recordFieldCycleDaysOn => 'Jours de prise';

  @override
  String get recordFieldCycleDaysOff => 'Jours de pause';

  @override
  String get recordFieldScheduledTime => 'Heure prévue';

  @override
  String get recordFieldIsTaken => 'Pris';

  @override
  String get recordFieldCompletedDaysJson => 'Jours terminés';

  @override
  String get recordFieldScore => 'Score';
}
