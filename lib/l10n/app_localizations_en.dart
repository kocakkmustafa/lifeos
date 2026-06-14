// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LifeOS';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get health => 'Health';

  @override
  String get finance => 'Finance';

  @override
  String get education => 'Education';

  @override
  String get life => 'Life';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get steps => 'Steps';

  @override
  String get sleep => 'Sleep';

  @override
  String get heartRate => 'Heart Rate';

  @override
  String get weight => 'Weight';

  @override
  String get budget => 'Budget';

  @override
  String get goals => 'Goals';

  @override
  String get journal => 'Journal';

  @override
  String get aiCompanion => 'AI Assistant';

  @override
  String get zReport => 'Z-Report';

  @override
  String get vehicle => 'Vehicle';

  @override
  String get today => 'Today';

  @override
  String get goodMorning => 'Good Morning';

  @override
  String get goodAfternoon => 'Good Afternoon';

  @override
  String get goodEvening => 'Good Evening';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get search => 'Search';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get noData => 'No data found';

  @override
  String get retry => 'Retry';

  @override
  String get letsStart => 'Let\'s Start';

  @override
  String get dailySummary => 'Daily Summary';

  @override
  String get weeklyReport => 'Weekly Report';

  @override
  String get notifications => 'Notifications';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get language => 'Language';

  @override
  String get dataSync => 'Data Sync';

  @override
  String get privacy => 'Privacy';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get calories => 'Calories';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Carbohydrates';

  @override
  String get fat => 'Fat';

  @override
  String get fiber => 'Fiber';

  @override
  String get water => 'Water';

  @override
  String get medicalDisclaimerTitle => 'Medical Disclaimer';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS is a tool designed to help you track personal health metrics. It is not intended to diagnose, treat, or provide medical advice. Data and insights in the app are not a substitute for a qualified healthcare professional.\n\nDo not make health decisions based solely on LifeOS data. Consult a licensed healthcare provider before changing any medication, treatment, or starting a new regimen.\n\nIn an emergency, call your local emergency number immediately.\n\nUsing LifeOS means you accept this disclaimer.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'I have read and accept this disclaimer';

  @override
  String get medicalDisclaimerAcceptButton => 'Continue';

  @override
  String get medicalDisclaimerCloseButton => 'Close';

  @override
  String get close => 'Close';

  @override
  String get restorePurchases => 'Restore';

  @override
  String get restoreCompleted => 'Restore completed.';

  @override
  String get subscriptionActivated => 'Your subscription is now active.';

  @override
  String get productsLoadError => 'Could not load products. Please try again.';

  @override
  String get continueFree => 'Continue with Free';

  @override
  String get startSubscription => 'Start subscription';

  @override
  String get premiumTagline =>
      'An AI-powered personal mentor that connects every part of your life.';

  @override
  String get deleteEntryTitle => 'Delete entry?';

  @override
  String get deleteEntryConfirm =>
      'Are you sure you want to delete this entry?';

  @override
  String get noVehiclesYet => 'You have not added any vehicles yet';

  @override
  String get addVehicle => 'Add Vehicle';

  @override
  String get vehicleMaintenanceTip =>
      'Your vehicle service date is approaching. Don\'t forget to book an appointment!';

  @override
  String get invalidNumber => 'Please enter a valid number';

  @override
  String get noSubscriptionsYet => 'No subscriptions added yet';

  @override
  String get addSubscriptionHint =>
      'Use the + button in the top right to add one';

  @override
  String get pleaseEnterSubscriptionName =>
      'Please enter the subscription name';

  @override
  String get pleaseEnterValidAmount => 'Please enter a valid amount';

  @override
  String get pleaseSelectCategory => 'Please select a category';

  @override
  String get searchMemoryFragments => 'Search memory fragments…';

  @override
  String get biologicalAge => 'Biological Age';

  @override
  String get lifeEnergyScore => 'Life Energy';

  @override
  String get mentorPersona => 'Mentor Persona';

  @override
  String get mentorCalm => 'Calm Coach';

  @override
  String get mentorTough => 'Tough Coach';

  @override
  String get mentorStoic => 'Stoic Sage';

  @override
  String get explainScore => 'How is this score computed?';

  @override
  String get lifetimeAccess => 'Lifetime';

  @override
  String get oneTimePayment => 'One-time payment';

  @override
  String get brainTopBarLabel => 'Brain';

  @override
  String get brainCrossPatternsHero => 'Cross patterns.';

  @override
  String brainInsightsLoadError(Object error) {
    return 'Couldn\'t load insights: $error';
  }

  @override
  String get brainAskSectionLabel => 'ASK THE BRAIN';

  @override
  String get brainAskHelper =>
      'Ask a question grounded in your own life data — e.g. \"what do I do on the days I sleep best?\"';

  @override
  String get brainAskThinking => 'Brain is thinking…';

  @override
  String get brainAskButton => 'Ask the brain';

  @override
  String get brainDisclaimerShort =>
      'Suggestions are for information only; not diagnostic or investment advice.';

  @override
  String get brainInsightsEmpty =>
      'No patterns yet — the brain needs at least 5 days of overlapping data.\nLog the same two things (e.g. mood + sleep) for 5 days, and your first cross-domain link will appear here.';

  @override
  String get brainInsightsEmptyCta => 'Start with a template';

  @override
  String get brainInsightActionCta => 'Turn this into a routine';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'I caught $total relationships — $strong strong signals. Which one do you want to look at?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'All · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Strong · $count';
  }

  @override
  String get brainInsightsLast90Days => 'LAST 90 DAYS';

  @override
  String get brainNoStrongInFilter => 'No strong patterns in this filter.';

  @override
  String get brainCorrelationFootnote =>
      'Patterns are correlations. Strength ≥ 0.7 solid · 0.5–0.7 possible. They don\'t imply causation — they\'re signals that move together.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'As \"$a\" rises, \"$b\" tends to rise too.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'As \"$a\" rises, \"$b\" tends to fall.';
  }

  @override
  String get brainInsightStrengthLabel => 'strength';

  @override
  String brainInsightDetailMeasured(Object note, Object n, Object r) {
    return '$note\nMeasured over $n shared days (r = $r).';
  }

  @override
  String get brainInsightHideWrong => 'Wrong · hide';

  @override
  String get brainMiniChartInsufficient => 'insufficient data';

  @override
  String get brainAskFieldHint => 'Ask your brain a question…';

  @override
  String get brainAnswerNeedsModel =>
      'Chat needs an on-device AI model (Settings → \"Download Brain AI\"). Until then, the patterns above show the links drawn from your data as you log your routines.';

  @override
  String get brainAnswerRoleTag => 'BRAIN';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'Based on $count cells — only your data.';
  }

  @override
  String get brainSettingsTopBar => 'Brain Settings';

  @override
  String get brainSettingsSubtitle =>
      'The status, privacy and management of your on-device brain — all under your control.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVACY';

  @override
  String get brainSettingsAiModelSection => '🧩 AI MODEL STATUS';

  @override
  String brainSettingsModelReadError(Object error) {
    return 'Couldn\'t read model status: $error';
  }

  @override
  String get brainSettingsPreparing => 'Preparing…';

  @override
  String get brainSettingsDownloadAi => 'Download Brain AI';

  @override
  String get brainModelDownloadConfirmTitle => 'Download the AI model?';

  @override
  String get brainModelDownloadConfirmBody =>
      'The on-device AI model is a large download (~2.4 GB). Wi-Fi is recommended — cellular data may incur charges. It\'s optional: everything else in LifeOS works without it, and your data never leaves the device.';

  @override
  String get brainModelDownloadConfirmCta => 'Download';

  @override
  String get brainSettingsCycleSection => '🩸 PERIOD / CYCLE TRACKING';

  @override
  String get brainSettingsCycleDesc =>
      'Stays entirely on your device. If you turn it on, a cycle card appears on the Today screen; phase info joins your insights alongside mood/sleep.';

  @override
  String get brainSettingsOpenCycleTracking => 'Turn on cycle tracking';

  @override
  String get brainSettingsCycleCardOpened =>
      'Cycle card enabled on the Today screen.';

  @override
  String get brainSettingsStatsSection => '📊 BRAIN STATISTICS';

  @override
  String brainSettingsCellCountReadError(Object error) {
    return 'Couldn\'t read cell count: $error';
  }

  @override
  String get brainSettingsResetSection => '🗑 RESET BRAIN';

  @override
  String get brainSettingsResetDesc =>
      'Permanently deletes all the knowledge cells in your brain. This can\'t be undone — be careful.';

  @override
  String get brainSettingsResetting => 'Resetting…';

  @override
  String get brainSettingsResetButton => 'Reset brain';

  @override
  String get brainSettingsDisclaimer =>
      'Your brain stays on your device, encrypted. Suggestions are for information only; not diagnostic or investment advice.';

  @override
  String get brainSettingsPrivacyCard =>
      'Your brain is 100% on your device, encrypted (sqlite3mc). No personal data leaves it. Only anonymous queries go out for prices/news/weather.';

  @override
  String get brainSettingsModelNotDownloaded =>
      'The AI brain isn\'t downloaded yet. Once you download it, it structures your days automatically and you can ask the brain personal questions. Until then, the brain only finds patterns from the information you enter manually.';

  @override
  String get brainSettingsModelLabel => 'Model';

  @override
  String get brainSettingsTierLabel => 'Tier';

  @override
  String get brainSettingsStatusLabel => 'Status';

  @override
  String get brainSettingsStatusLoaded => 'Loaded';

  @override
  String get brainSettingsStatusDownloaded => 'Downloaded';

  @override
  String get brainSettingsStatusNotDownloaded => 'Not downloaded';

  @override
  String get brainSettingsCapabilitiesLabel => 'Capabilities';

  @override
  String get brainTierBasic => 'Basic (text only)';

  @override
  String get brainTierStandard => 'Standard (text + RAG)';

  @override
  String get brainTierFull => 'Full (multimodal)';

  @override
  String get brainTierNone => 'None';

  @override
  String get brainCapabilityGenerate => 'Text generation';

  @override
  String get brainCapabilityEmbed => 'Semantic search';

  @override
  String get brainCapabilityFunctionCall => 'Structured extraction';

  @override
  String get brainCapabilityTranscribe => 'Speech-to-text';

  @override
  String get brainCapabilityVision => 'Visual understanding';

  @override
  String get brainSettingsCellCountEmpty =>
      'Your brain has no knowledge cells yet. Seed it with \"Brain Setup\" or process your day with \"Z-Report\".';

  @override
  String brainSettingsCellCount(Object count) {
    return 'Your brain has $count knowledge cells.';
  }

  @override
  String get brainSettingsDownloadSnack =>
      'Downloading/loading the AI model… The first model is large (~2.4GB) — Wi-Fi recommended. The status updates when it\'s done.';

  @override
  String get brainSettingsDownloadSuccess =>
      'AI brain ready ✅ — suggestions will now be generated on-device.';

  @override
  String get brainSettingsDownloadFailed =>
      'Couldn\'t load the model. Required: network + enough device memory (a HuggingFace token for embedder/1B). You can try again.';

  @override
  String get brainSettingsResetDone => 'Your brain has been reset.';

  @override
  String get brainSettingsResetDialogBody =>
      'ALL knowledge cells in your brain (health profile, goals, processed days, extracted patterns) will be permanently deleted.';

  @override
  String get brainSettingsResetIrreversible => 'This action can\'t be undone.';

  @override
  String get brainSettingsCancel => 'Cancel';

  @override
  String get brainSetupTopBar => 'Brain Setup';

  @override
  String get brainSetupTitle => 'Seed your brain';

  @override
  String get brainSetupSubtitle =>
      'The information you provide stays ON YOUR DEVICE and builds your personal brain. None of it is sent to the cloud — share as much as you like, it\'s all optional.';

  @override
  String get brainSetupHealthSection => '🩺 HEALTH PROFILE';

  @override
  String get brainSetupHealthDesc =>
      'So the brain keeps its suggestions safe — what you add isn\'t a diagnosis, just context.';

  @override
  String get brainSetupDiseasesLabel => 'Conditions';

  @override
  String get brainSetupDiseasesHint => 'e.g. Type 2 diabetes';

  @override
  String get brainSetupAllergiesLabel => 'Allergies';

  @override
  String get brainSetupAllergiesHint => 'e.g. Peanuts, pollen';

  @override
  String get brainSetupMedicationsLabel => 'Medications';

  @override
  String get brainSetupMedicationsHint => 'e.g. Metformin';

  @override
  String get brainSetupSupplementsLabel => 'Supplements';

  @override
  String get brainSetupSupplementsHint => 'e.g. Vitamin D, omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 MY CURRENT SELF';

  @override
  String get brainSetupCurrentSelfHint =>
      'How would you describe yourself right now?';

  @override
  String get brainSetupDreamSelfSection => '✨ MY DREAM SELF';

  @override
  String get brainSetupDreamSelfHint => 'Who do you want to become?';

  @override
  String get brainSetupGoalsSection => '🎯 GOALS';

  @override
  String get brainSetupGoalsDesc => 'Can be concrete or abstract.';

  @override
  String get brainSetupGoalsLabel => 'Your goals';

  @override
  String get brainSetupGoalsHint => 'Run a marathon / Less screen time…';

  @override
  String get brainSetupSeeding => 'Building brain…';

  @override
  String get brainSetupBuildButton => 'Build my brain';

  @override
  String get brainSetupSkipButton => 'Skip for now';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Add at least one piece of information to build your brain (a condition, a goal, or \"my current self\").';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Your brain was built with $count pieces of information.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Your brain was built with $count pieces of information. It\'s now ready to read your days from your data alone.';
  }

  @override
  String get brainSetupResultEmpty =>
      'No information was found to add to the brain. Fill in the fields and try again if you like.';

  @override
  String get brainSetupResultRoleTag => 'BRAIN · BUILT';

  @override
  String get brainSetupDisclaimer =>
      'The information you provide stays on your device. Suggestions are for information only; not diagnostic or investment advice.';

  @override
  String get brainSetupAddButton => 'Add';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => 'Process your day into the brain';

  @override
  String get brainZReportSubtitle =>
      'In the evening, describe your day in a few sentences — the brain learns only from YOUR data, staying private on your device.';

  @override
  String get brainZReportVoiceSection => '🎙 VOICE REPORT';

  @override
  String get brainZReportVoiceDesc =>
      'Start recording, talk through your day, stop. Once transcribed, you can edit the text below — or type it yourself.';

  @override
  String get brainZReportFoodSection => '🍽 FOOD PHOTO';

  @override
  String get brainZReportFoodDesc =>
      'Photograph your meals — once the AI is ready it analyzes each shot automatically (food type + portion).';

  @override
  String get brainZReportTakePhoto => 'Take photo';

  @override
  String get brainZReportPickGallery => 'Choose from gallery';

  @override
  String get brainZReportAutoAnalyzed =>
      'Analyzed automatically once the AI is ready.';

  @override
  String get brainZReportProcessSection => '📝 PROCESS THE DAY';

  @override
  String get brainZReportProcessing => 'Brain is processing…';

  @override
  String get brainZReportEmptyNote =>
      'To process, first describe your day in a few sentences or add a food photo.';

  @override
  String get brainZReportNoMetrics =>
      'Nothing measurable could be extracted from this report yet. Once your AI brain is downloaded, it structures your day automatically.';

  @override
  String brainZReportResultProcessed(Object count) {
    return '$count measurements were processed into the brain. Your day is now part of your cross-domain patterns.';
  }

  @override
  String get brainZReportResultRoleTag => 'BRAIN · PROCESSED';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'These metrics are awaiting confirmation (possible double-count): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'What did you do today? e.g. \"I drank 2 liters of water, took 8,000 steps, walked 30 minutes in the evening…\"';

  @override
  String get brainZReportTranscribing => 'Transcribing…';

  @override
  String get brainZReportStopRecording => 'Stop recording';

  @override
  String get brainZReportStartRecording => 'Start recording';

  @override
  String get brainZReportRecordingPulse => 'Recording';

  @override
  String get brainZReportDisclaimer =>
      'Captured data stays on your device. Suggestions are for information only; not diagnostic or investment advice.';

  @override
  String get brainPaywallTopBar => 'Plans';

  @override
  String get brainPaywallSubtitle =>
      'You choose how much of your brain to unlock. You can always upgrade or downgrade with one tap.';

  @override
  String get brainPaywallFootnote =>
      'Subscriptions are managed through the App Store / Google Play; you can cancel anytime. On every plan your brain stays 100% on your device and encrypted.';

  @override
  String get brainPaywallPlanFreeName => 'Free';

  @override
  String get brainPaywallPlanFreeTagline =>
      'Basic tracking in one area — start for free.';

  @override
  String get brainPaywallPlanFreeCta => 'Continue free';

  @override
  String get brainPaywallPlanMidName => 'Mid';

  @override
  String get brainPaywallPlanMidTagline =>
      'AI brain + all areas + cross-domain insights.';

  @override
  String get brainPaywallPlanMidCta => 'Switch to Mid';

  @override
  String get brainPaywallPlanFullName => 'Full';

  @override
  String get brainPaywallPlanFullTagline =>
      'Everything unlocked — including live data and unlimited history.';

  @override
  String get brainPaywallPlanFullCta => 'Upgrade to Full';

  @override
  String get brainPaywallCapMultiDomain => 'All life areas';

  @override
  String get brainPaywallCapAiBrain => 'AI brain (on-device Gemma)';

  @override
  String get brainPaywallCapCrossDomain => 'Cross-domain insights';

  @override
  String get brainPaywallCapVoiceZReport => 'Voice Z-report';

  @override
  String get brainPaywallCapPhotoAnalysis => 'Food photo analysis';

  @override
  String get brainPaywallCapExternalData => 'Live prices/news/weather';

  @override
  String get brainPaywallCapUnlimitedHistory => 'Unlimited history';

  @override
  String get brainPaywallTrialBannerBold => '1 month free trial';

  @override
  String get brainPaywallTrialBannerRest => ' — all areas unlocked.';

  @override
  String brainPaywallFreeLimitNote(Object days) {
    return 'One area · Last $days days';
  }

  @override
  String get brainPaywallRecommendedBadge => 'Recommended';

  @override
  String get brainPaywallPurchaseSoon =>
      'Subscription purchases coming soon — they go live once store setup is complete.';

  @override
  String get brainCycleOptInQuestion => 'Want to track your period / cycle?';

  @override
  String get brainCycleOptInPrivacy =>
      'It stays entirely on your device and never leaves. You can turn it off and delete all the data anytime.';

  @override
  String get brainCycleOptInYes => 'Yes, set it up';

  @override
  String get brainCycleOptInNo => 'No';

  @override
  String get brainCycleOptInSkip => 'Skip for now';

  @override
  String get brainCycleSetupTitle => 'CYCLE SETUP';

  @override
  String get brainCycleAvgLength => 'Average cycle length';

  @override
  String get brainCycleLastPeriodStart => 'Last period start';

  @override
  String get brainCycleRegularityLabel => 'Regularity';

  @override
  String get brainCycleStatusOptional => 'Status (optional)';

  @override
  String get brainCycleClear => 'clear';

  @override
  String get brainCycleSaving => 'Saving…';

  @override
  String get brainCycleSave => 'Save';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value days';
  }

  @override
  String get brainCycleChange => 'change';

  @override
  String get brainCycleTodaysPhase => 'TODAY\'S PHASE';

  @override
  String get brainCycleEdit => 'Edit';

  @override
  String get brainCycleLengthRow => 'Cycle length';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count days';
  }

  @override
  String get brainCycleStatusRow => 'Status';

  @override
  String get brainMoodErrorRead =>
      'Couldn\'t read right now. Your data is safe on your device.';

  @override
  String get brainMoodRetry => 'Try again';

  @override
  String get brainMoodTodayLabel => 'TODAY';

  @override
  String get brainMoodEditLink => 'edit';

  @override
  String get brainMoodRow => 'Your mood';

  @override
  String get brainEnergyRow => 'Energy';

  @override
  String get brainMoodFormTitle => 'HOW ARE YOU TODAY?';

  @override
  String get brainMoodLabel => 'Mood';

  @override
  String get brainMoodFactorsLabel => 'Contributing factors';

  @override
  String get brainMoodFactorsHide => 'hide';

  @override
  String get brainMoodFactorsAdd => 'add';

  @override
  String get brainMoodSaving => 'Saving…';

  @override
  String get brainMoodSave => 'Save';

  @override
  String get brainMoodHistoryDisconnected =>
      'Couldn\'t connect. Your data is safe on your device.';

  @override
  String get brainMoodHistoryEmpty =>
      'You have no mood entries yet. Make your first one.';

  @override
  String get brainMoodHistoryLast30 => 'Last 30 days';

  @override
  String get brainMoodHistorySubtitle =>
      'Your mood day by day. Higher = better.';

  @override
  String get brainMoodHistoryRecentEntries => 'RECENT ENTRIES';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · energy $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Current streak';

  @override
  String get brainStreakLongest => 'Longest';

  @override
  String brainStreakRestart(Object days) {
    return 'Start again — your best was $days days 💪';
  }

  @override
  String get brainStreakOneDay => '1 day';

  @override
  String brainStreakDays(Object count) {
    return '$count days';
  }

  @override
  String get brainStreakFreezeActive =>
      'Freeze active — your streak is protected';

  @override
  String get brainStreakHeatmapEmpty => 'No data yet. Complete your first day.';

  @override
  String get brainStreakLegendCompleted => 'completed';

  @override
  String get brainStreakLegendSkipped => 'skipped';

  @override
  String get brainStreakLegendMissed => 'missed';

  @override
  String get brainStreakBadgeDay => 'days';

  @override
  String get brainDomainDefaultEmpty => 'No data yet. Make your first entry.';

  @override
  String get brainDomainAddAction => '+ Add';

  @override
  String get brainDomainTodayLabel => 'TODAY';

  @override
  String get brainDomainDailySummaryEmpty =>
      'No summary for today yet. It fills in as the day goes on.';

  @override
  String get educationAreaTitle => 'Areas · Education';

  @override
  String get educationPillToday => 'Today';

  @override
  String get educationPillCourses => 'Courses';

  @override
  String get educationPillBooks => 'Books';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Review';

  @override
  String get educationAddTaskTemplateChip => '+ Add task / template';

  @override
  String get educationHubSheetTitle => 'Education · Add task / template';

  @override
  String get educationHubSheetSubtitle =>
      'Quick task, ready-made template, or advanced tools.';

  @override
  String get educationSectionQuickAdd => 'QUICK ADD';

  @override
  String get educationHubNewTaskTitle => 'New task';

  @override
  String get educationHubNewTaskSub => 'Add course, book, assignment';

  @override
  String get educationHubNewBookTitle => 'New book';

  @override
  String get educationHubNewBookSub => 'Add to reading list';

  @override
  String get educationSectionStudyTemplates => 'STUDY TEMPLATES';

  @override
  String get educationHubPomodoroVariantsTitle => 'Pomodoro variants';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Classic 25/5, 52/17, 90 min · 5 variants';

  @override
  String get educationHubStudyTechniquesTitle => 'Study techniques';

  @override
  String get educationHubStudyTechniquesSub =>
      'Spaced rep, Active recall, Feynman';

  @override
  String get educationSectionAdvancedTools => 'ADVANCED TOOLS';

  @override
  String get educationHubWeeklyPlanningTitle => 'Weekly planning';

  @override
  String get educationHubWeeklyPlanningSub => '12-hour distribution';

  @override
  String get educationHubWeeklyReviewTitle => 'Weekly review';

  @override
  String get educationHubWeeklyReviewSub => 'Hours, sessions, ROI summaries';

  @override
  String get educationHubRoutineTemplatesTitle => 'Routine templates';

  @override
  String get educationHubRoutineTemplatesSub => 'Morning study blocks';

  @override
  String get educationHubHistoryTitle => 'History';

  @override
  String get educationHubHistorySub => 'All completed tasks';

  @override
  String get educationHeroThisWeek => 'THIS WEEK';

  @override
  String get educationHeroStudyLabel => 'studied';

  @override
  String get educationPomodoroAppBar => 'Education · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return 'Session $session · $minutes minutes left.';
  }

  @override
  String get educationPomodoroFocusMode => 'focus mode';

  @override
  String get educationPomodoroShortBreak => 'short break';

  @override
  String get educationPomodoroLongBreak => 'long break';

  @override
  String get educationPomodoroPause => 'Pause';

  @override
  String get educationPomodoroResume => 'Resume';

  @override
  String get educationPomodoroBreak => 'Break';

  @override
  String get educationPomodoroReset => 'Reset';

  @override
  String get educationPomodoroTodaySessions => 'TODAY\'S SESSIONS';

  @override
  String get educationPomodoroTodayTotalFocus => 'Today\'s total focus';

  @override
  String get educationHistoryAppBar => 'Education · History';

  @override
  String get educationHistoryStudyHistory => 'STUDY HISTORY';

  @override
  String get educationHistorySubtitle => 'Consistency and recent weeks.';

  @override
  String get educationHistoryRecentWeeks => 'RECENT WEEKS';

  @override
  String get educationHistoryThisWeek => 'This Week';

  @override
  String get educationHistoryLastWeek => 'Last Week';

  @override
  String get educationHistoryTwoWeeksAgo => '2 Weeks Ago';

  @override
  String get educationHistoryThreeWeeksAgo => '3 Weeks Ago';

  @override
  String get educationHistoryConsistencyHeatmap => 'Consistency Heatmap';

  @override
  String get educationHistoryLast90Days => 'Last 90 days';

  @override
  String get educationRoutineEditorAppBar => 'Education · Edit Schedule';

  @override
  String get educationRoutineEditorNoBlocks => 'No blocks for this day';

  @override
  String get educationRoutineEditorAddBlock => 'Add Block';

  @override
  String get educationRoutineEditorNewBlock => 'NEW BLOCK';

  @override
  String get educationRoutineEditorAddStudyBlock => 'Add a study block';

  @override
  String get educationRoutineEditorTitleHint => 'Title (e.g. Morning Study)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Start: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'End: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Subject (Optional)';

  @override
  String get educationTaskDetailTitleFallback => 'Task';

  @override
  String get educationTaskDetailNotFound => 'Task not found.';

  @override
  String get educationTaskDetailNoEstimate => 'No estimate';

  @override
  String get educationTaskDetailCompleted => 'Completed';

  @override
  String get educationTaskDetailInProgress => 'In progress';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'Worked $minutes min today';
  }

  @override
  String get educationTaskDetailProgress => 'PROGRESS';

  @override
  String get educationTaskDetailAddSession => 'ADD STUDY SESSION';

  @override
  String get educationTaskDetailMinutesHint => 'Minutes';

  @override
  String get educationTaskDetailAddSessionButton => 'Add session';

  @override
  String get educationTaskDetailMarkCompleted => 'Mark as completed';

  @override
  String get educationTaskDetailTaskCompleted => 'Task completed';

  @override
  String get educationTaskDetailTodayActivity => 'TODAY\'S ACTIVITY';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes min worked';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% saved';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Education · Tracker';

  @override
  String get educationTrackerDetailNotFound => 'Tracker not found.';

  @override
  String get educationTrackerDetailCurrentProgress => 'CURRENT PROGRESS';

  @override
  String get educationTrackerDetailThisWeek => 'This week';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '$minutes minutes behind goal';
  }

  @override
  String get educationTrackerDetailOnPlan => 'On plan';

  @override
  String get educationTrackerDetailGoals => 'GOALS';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Weekly goal';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Monthly goal';

  @override
  String get educationTrackerDetailDeadline => 'Deadline';

  @override
  String get educationTrackerDetailHealthScore => 'TRACKER HEALTH SCORE';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Score: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat =>
      '• Everything looks great!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Score: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• Consistent logs...';

  @override
  String get educationTrackerDetailForecast => 'LONG-TERM FORECAST';

  @override
  String get educationTrackerDetailForecastLocked =>
      'At your current pace (avg. 140 min/week), you\'ll reach ~78% of your yearly goal.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Adaptive goal suggestion';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'You\'re crushing your weekly goal ($percent%)! Shall we raise it by 10%?';
  }

  @override
  String get educationTrackerDetailApply => 'Apply';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Add to tomorrow\'s plan (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Add to weekly package';

  @override
  String get educationWeeklyReviewAppBar => 'Education · Weekly Review';

  @override
  String get educationWeeklyReviewExporting => 'Exporting report...';

  @override
  String educationWeeklyReviewError(Object error) {
    return 'Error: $error';
  }

  @override
  String get educationWeeklyReviewThisWeek => 'THIS WEEK';

  @override
  String get educationWeeklyReviewSubtitle => 'Your weekly performance.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'WEEKLY PERFORMANCE';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours studied';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'You completed $score% of your goals this week.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'BY SUBJECT';

  @override
  String get educationWeeklyReviewAiCoachTag => 'AI COACH · NEXT WEEK';

  @override
  String get educationWeeklyReviewAutoAdjustGoals => 'Auto-Adjust Goals';

  @override
  String get educationTrackerSheetTitleRequired => 'Title required';

  @override
  String get educationTrackerSheetEditLabel => 'EDIT TRACKER';

  @override
  String get educationTrackerSheetAddLabel => 'ADD TRACKER';

  @override
  String get educationTrackerSheetUpdateTitle => 'Update Tracker';

  @override
  String get educationTrackerSheetNewTitle => 'New Tracker';

  @override
  String get educationTrackerSheetType => 'Type';

  @override
  String get educationTrackerSheetTitle => 'Title';

  @override
  String get educationTrackerSheetWeeklyHours => 'Weekly (hours)';

  @override
  String get educationTrackerSheetMonthlyHours => 'Monthly (hours)';

  @override
  String get educationTrackerSheetYearlyHours => 'Yearly (hours)';

  @override
  String get educationTrackerSheetDeadlineOptional => 'Deadline (optional)';

  @override
  String get educationTrackerSheetNone => 'None';

  @override
  String get educationTrackerSheetClear => 'Clear';

  @override
  String get educationTrackerSheetPick => 'Pick';

  @override
  String get educationTrackerSheetPriority => 'Priority';

  @override
  String get educationTrackerSheetLinkOptional => 'Link (optional)';

  @override
  String get educationTrackerSheetNotesOptional => 'Notes (optional)';

  @override
  String get educationTrackerSheetSave => 'Save';

  @override
  String get educationTrackerSheetAddTracker => 'Add Tracker';

  @override
  String get educationTrackerTypeUniversityCourse => 'University course';

  @override
  String get educationTrackerTypeOnlineCourse => 'Online course';

  @override
  String get educationTrackerTypeExamPrep => 'Exam prep';

  @override
  String get educationTrackerTypeReading => 'Reading';

  @override
  String get educationTrackerTypeProjectLearning => 'Project learning';

  @override
  String get educationTaskSheetNewTask => 'NEW TASK';

  @override
  String get educationTaskSheetAddTask => 'Add Task';

  @override
  String get educationTaskSheetDeadline => 'Deadline';

  @override
  String get educationTaskSheetOptional => 'Optional';

  @override
  String get educationTaskSheetEstimatedMinutesOptional =>
      'Estimated minutes (optional)';

  @override
  String get educationTaskSheetTrackerOptional => 'Tracker (optional)';

  @override
  String get educationInsightsLabel => 'INSIGHTS';

  @override
  String get educationInsightsTitle => 'Education Insights';

  @override
  String get educationInsightsThisPeriod => 'THIS PERIOD';

  @override
  String educationInsightsStudyVsGoal(Object hours, Object percent) {
    return '${hours}h studied · $percent% of goal';
  }

  @override
  String educationInsightsTasksCompleted(Object done, Object total) {
    return '$done/$total tasks completed';
  }

  @override
  String get educationInsightsTrackers => 'TRACKERS';

  @override
  String educationInsightsTopTracker(Object title) {
    return 'Most: $title';
  }

  @override
  String educationInsightsBehindTracker(Object title, Object minutes) {
    return 'Behind: $title ($minutes min)';
  }

  @override
  String get educationInsightsDeadlineRisk => 'DEADLINE RISK';

  @override
  String educationInsightsRiskCounts(
    Object overdue,
    Object dueSoon,
    Object ok,
  ) {
    return '$overdue overdue · $dueSoon due soon · $ok on track';
  }

  @override
  String get educationInsightsRecommendations => 'RECOMMENDATIONS';

  @override
  String educationInsightsRecAddHours(Object hours) {
    return 'Add ${hours}h to reach your goal this period.';
  }

  @override
  String educationInsightsRecFocusBehind(Object title, Object minutes) {
    return 'Focus on \"$title\" — $minutes min behind.';
  }

  @override
  String educationInsightsRecDeadlineSoon(Object title) {
    return '$title is due soon — make time.';
  }

  @override
  String educationInsightsRecBuildConsistency(Object percent) {
    return 'Build consistency by studying more days ($percent%).';
  }

  @override
  String get educationInsightsRecOnTrack => 'Keep going — you\'re on track.';

  @override
  String get educationInsightsCloudBackup => 'CLOUD BACKUP';

  @override
  String get educationInsightsSyncData => 'Sync education data';

  @override
  String educationInsightsLastSync(Object date) {
    return 'Last sync: $date';
  }

  @override
  String educationInsightsTodayAt(Object hour, Object minute) {
    return 'Today $hour:$minute';
  }

  @override
  String get educationInsightsWeekly => 'Weekly';

  @override
  String get educationInsightsCoach => 'Coach';

  @override
  String get educationInsightsRangeWeek => 'This week';

  @override
  String get educationInsightsRangeMonth => 'This month';

  @override
  String get educationInsightsRangeYear => 'This year';

  @override
  String get educationWeeklyReviewSheetLabel => 'WEEKLY REVIEW';

  @override
  String get educationWeeklyReviewSheetSummaryTitle => 'This week\'s summary';

  @override
  String educationWeeklyReviewSheetHighlights(Object hours, Object topFocus) {
    return 'Highlights: ${hours}h studied. $topFocus';
  }

  @override
  String educationWeeklyReviewSheetTopFocus(Object title) {
    return 'Top focus: $title.';
  }

  @override
  String educationWeeklyReviewSheetConsistency(
    Object percent,
    Object streak,
    Object best,
  ) {
    return 'Consistency: $percent% of days (streak $streak, best $best).';
  }

  @override
  String educationWeeklyReviewSheetProblem(Object title, Object minutes) {
    return 'Issue: $title $minutes min behind.';
  }

  @override
  String get educationWeeklyReviewSheetNextWeek =>
      'Next week: Keep the momentum. Make time for upcoming tasks.';

  @override
  String get educationStudyCoachLabel => 'STUDY COACH';

  @override
  String get educationStudyCoachTitle => 'Coach advice';

  @override
  String get educationStudyCoachWentWell => 'WENT WELL';

  @override
  String get educationStudyCoachMeetingGoal =>
      'You\'re meeting/exceeding your goal this period.';

  @override
  String educationStudyCoachStreak(Object days) {
    return 'You have a $days-day streak.';
  }

  @override
  String educationStudyCoachTasksDone(Object count) {
    return '$count tasks completed.';
  }

  @override
  String get educationStudyCoachLoggedTime =>
      'You logged study time — every bit counts.';

  @override
  String get educationStudyCoachToImprove => 'TO IMPROVE';

  @override
  String educationStudyCoachAddHoursToGoal(Object hours) {
    return 'Add ${hours}h to reach your goal.';
  }

  @override
  String educationStudyCoachCatchUp(Object title) {
    return 'Catch up on \"$title\".';
  }

  @override
  String educationStudyCoachOverdueTasks(Object count) {
    return 'You have $count overdue tasks.';
  }

  @override
  String get educationStudyCoachConsistencyMoreDays =>
      'Study more days for consistency.';

  @override
  String get educationStudyCoachNoBigIssues => 'No major issues — keep going.';

  @override
  String get educationStudyCoachNextActions => 'NEXT ACTIONS';

  @override
  String educationStudyCoachAddToplan(Object title) {
    return 'Add \"$title\" to your plan.';
  }

  @override
  String get educationStudyCoachAllocateTomorrow =>
      'Allocate time for your highest-priority tracker tomorrow.';

  @override
  String get educationStudyCoachReviewRoutine => 'Review your weekly routine.';

  @override
  String get educationGrowthProfileLabel => 'GROWTH PROFILE';

  @override
  String get educationGrowthProfileTitle => 'Personalize Profile';

  @override
  String get educationGrowthProfileSubtitle =>
      'Personalize your learning engine.';

  @override
  String get educationGrowthProfileCareerGoal => 'Career Goal';

  @override
  String get educationGrowthProfileCareerGoalHint => 'e.g. Senior ML Engineer';

  @override
  String get educationGrowthProfileInterests => 'Interests';

  @override
  String get educationGrowthProfileInterestsHint =>
      'Separate with commas (e.g. Python, System Design)';

  @override
  String get educationGrowthProfileLevel => 'Level';

  @override
  String get educationGrowthProfileLearningPreference => 'Learning Preference';

  @override
  String get educationGrowthProfileFocusIntensity => 'Focus Intensity';

  @override
  String get educationGrowthProfileSave => 'Save Profile';

  @override
  String get educationPlanGenLabel => 'PLAN GENERATOR';

  @override
  String get educationPlanGenTitle => 'Plan for tomorrow';

  @override
  String get educationPlanGenTimeBudget => 'Time budget';

  @override
  String get educationPlanGenFocus => 'Focus';

  @override
  String get educationPlanGenIncludeRoutineBlocks => 'Include routine blocks';

  @override
  String get educationPlanGenGenerate => 'Generate';

  @override
  String get educationPlanGenWhyThisPlan => 'Why this plan?';

  @override
  String educationPlanGenTotalMinutes(Object minutes) {
    return 'Total: $minutes min';
  }

  @override
  String get educationPlanGenSaveTomorrowPlan => 'Save tomorrow\'s plan';

  @override
  String get educationPlanFocusBalanced => 'Balanced';

  @override
  String get educationPlanFocusDeadlineFirst => 'Deadline first';

  @override
  String get educationPlanFocusGoalFirst => 'Goal first';

  @override
  String get educationWeeklyBudgetLabel => 'WEEKLY BUDGET';

  @override
  String get educationWeeklyBudgetTitle => 'Time Allocation';

  @override
  String get educationWeeklyBudgetPrompt => 'I have … minutes this week';

  @override
  String get educationWeeklyBudgetAutoAllocate => 'Auto-allocate';

  @override
  String get educationWeeklyBudgetSuggestedAllocation => 'SUGGESTED ALLOCATION';

  @override
  String educationHeatmapLastNDays(Object days) {
    return 'Last $days days';
  }

  @override
  String get educationDeadlineRadarHeader => 'DEADLINE TRACKING';

  @override
  String get educationDeadlineRadarOverdue => 'Overdue';

  @override
  String educationDeadlineRadarDaysLeft(Object days) {
    return '${days}d';
  }

  @override
  String get educationBadgesTitle => 'ACHIEVEMENTS';

  @override
  String educationBadgesError(Object error) {
    return 'Error: $error';
  }

  @override
  String get educationSettingsLabel => 'SETTINGS';

  @override
  String get educationSettingsTitle => 'Education Settings';

  @override
  String get educationSettingsCloudBackupSync => 'Cloud backup & sync';

  @override
  String get educationSettingsSyncActive => 'Active (last sync: today)';

  @override
  String get educationSettingsDisabled => 'Disabled';

  @override
  String get educationSettingsDailyStudyGoal => 'Daily study goal';

  @override
  String educationSettingsMinutesForStreak(Object minutes) {
    return '$minutes minutes for streak';
  }

  @override
  String get educationSettingsDeveloperDebug => 'DEVELOPER / DEBUG';

  @override
  String get educationSettingsSimulatePremium => 'Simulate Premium (Pro)';

  @override
  String get educationGrowthFeedTitle => 'GROWTH FEED';

  @override
  String get educationGrowthFeedArchivePremium =>
      'Feed archive is available with Premium.';

  @override
  String educationGrowthFeedLoadError(Object error) {
    return 'Couldn\'t load feed: $error';
  }

  @override
  String get educationGrowthFeedEmptyState =>
      'Complete your Growth Profile for personalized recommendations.';

  @override
  String educationGrowthFeedSource(Object source) {
    return 'Source: $source';
  }

  @override
  String get educationGrowthFeedReadNow => 'Read now';

  @override
  String get educationSkillRadarTitle => 'SKILL RADAR';

  @override
  String get educationSkillRadarDialogTitle => 'Skill Radar';

  @override
  String get educationSkillRadarDialogBody =>
      'Scores are based on activity difficulty, consistency and focus discipline across all the subjects you track. Historical trends are coming in a future update.';

  @override
  String get educationSkillRadarOk => 'OK';

  @override
  String get educationSkillRadarEmpty => 'No skill analysis yet.';

  @override
  String get educationSkillRadarFootnote =>
      'Based on activity difficulty, consistency and focus.';

  @override
  String get educationSrcTapToReveal => 'Tap the card to reveal';

  @override
  String educationSrcRepetitionInterval(Object count, Object days) {
    return 'Review #$count • Interval: ${days}d';
  }

  @override
  String get educationSrcNoDescription => 'No description';

  @override
  String get educationSrcResponseAgain => 'Again';

  @override
  String get educationSrcResponseHard => 'Hard';

  @override
  String get educationSrcResponseGood => 'Good';

  @override
  String get educationSrcResponseEasy => 'Easy';

  @override
  String get educationInsightsModalAcuteNoRisk => 'No urgent deadline risk.';

  @override
  String get educationInsightsModalDeadlineRiskWarning =>
      'Deadline Risk Warning';

  @override
  String educationInsightsModalDeadlineRiskBody(Object title) {
    return '\"$title\" is due soon. We\'re currently behind on it.';
  }

  @override
  String get educationInsightsModalRiskProbability => 'Risk Probability: 68%';

  @override
  String get educationInsightsModalStudyCoach => 'Study Coach';

  @override
  String get educationInsightsModalCoachTip1 =>
      '• Your Monday consistency is great! Keep up the momentum.';

  @override
  String get educationInsightsModalCoachTip2 =>
      '• You missed 2 Finance sessions. Consider rescheduling to the weekend.';

  @override
  String get educationInsightsModalFullWeeklyReview =>
      'Full Weekly Review (Premium)';

  @override
  String get educationInsightsModalThisPeriod => 'THIS PERIOD';

  @override
  String get educationInsightsModalThisWeek => 'THIS WEEK';

  @override
  String get educationInsightsModalThisMonth => 'THIS MONTH';

  @override
  String get educationInsightsModalStatTotal => 'Total';

  @override
  String get educationInsightsModalStatTasks => 'Tasks';

  @override
  String get educationInsightsModalStatCompletion => 'Completion';

  @override
  String get educationSmartPlanLabel => 'SMART PLAN';

  @override
  String get educationSmartPlanTitle => 'Create a plan for tomorrow';

  @override
  String educationSmartPlanTimeBudget(Object minutes) {
    return 'Time budget: $minutes min';
  }

  @override
  String get educationSmartPlanFocusMode => 'Focus mode';

  @override
  String get educationSmartPlanIncludeRoutineBlocks => 'Include routine blocks';

  @override
  String get educationSmartPlanGenerating => 'Generating…';

  @override
  String get educationSmartPlanGenerate => 'Generate Plan';

  @override
  String get educationSmartPlanCreated => 'Plan created!';

  @override
  String educationPomodoroMiniActive(Object time) {
    return 'Active — $time';
  }

  @override
  String get educationPomodoroMiniLabel => 'Pomodoro';

  @override
  String educationPomodoroMiniTodaySessions(Object sessions, Object minutes) {
    return 'Today: $sessions sessions ($minutes min)';
  }

  @override
  String get educationRangeLabel => 'RANGE';

  @override
  String get educationRangeSelectTitle => 'Select Range';

  @override
  String get educationRangeWeek => 'Week';

  @override
  String get educationRangeMonth => 'Month';

  @override
  String get educationRangeYear => 'Year';

  @override
  String get educationTomorrowPlanCardTitle => 'TOMORROW\'S PLAN';

  @override
  String educationTomorrowPlanLoadError(Object error) {
    return 'Couldn\'t load plan: $error';
  }

  @override
  String get educationTomorrowPlanEmpty => 'No plan for tomorrow.';

  @override
  String get educationTomorrowPlanGenerateSmart => 'Generate Smart Plan';

  @override
  String get educationTomorrowPlanBudgetHint =>
      'AI will budget your time based on goals and deadlines.';

  @override
  String educationTomorrowPlanFocus(Object mode) {
    return 'Focus: $mode';
  }

  @override
  String get educationTomorrowPlanWhyDeadlineFirst =>
      'Why? The exam was prioritized because focus mode is set to \"Deadline First\".';

  @override
  String get educationHeroPlanButton => 'Plan';

  @override
  String get educationAnalyticsAppBar => 'Education · Analytics';

  @override
  String get educationAnalyticsSubtitle => 'Map of your 30 days.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Total hours';

  @override
  String get educationAnalyticsKpiStreak => 'Streak';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Focus %';

  @override
  String get educationAnalyticsDailyHours => 'LAST 30 DAYS · DAILY HOURS';

  @override
  String get educationAnalyticsLegendLow => 'low';

  @override
  String get educationAnalyticsLegendHigh => 'high';

  @override
  String get educationAnalyticsLegendToday => 'today';

  @override
  String get educationAnalyticsFocusByHour => 'FOCUS INTENSITY BY HOUR';

  @override
  String get educationAnalyticsSubjectDistribution => 'SUBJECT DISTRIBUTION';

  @override
  String get educationAnalyticsFootnote =>
      'Focus % considers in-pomodoro interruptions and phone use. Hour intensity is a rolling 90 days.';

  @override
  String get educationWeeklyPlanAppBar => 'Education · Weekly Plan';

  @override
  String get educationWeeklyPlanGoalLabel => 'WEEKLY GOAL';

  @override
  String get educationWeeklyPlanSetGoal => 'Set your goal.';

  @override
  String get educationWeeklyPlanTotalHours => 'Total weekly hours';

  @override
  String get educationWeeklyPlanAllocate => 'ALLOCATE TIME';

  @override
  String get educationWeeklyPlanDistribute =>
      'Distribute your goal hours across active courses.';

  @override
  String get educationWeeklyPlanNoCourses => 'No courses to plan.';

  @override
  String get educationWeeklyPlanSave => 'Save Weekly Plan';

  @override
  String get educationWeeklyPlanSaved => 'Plan saved!';

  @override
  String get financePillToday => 'Today';

  @override
  String get financePillPortfolio => 'Portfolio';

  @override
  String get financePillBudget => 'Budget';

  @override
  String get financePillGoals => 'Goals';

  @override
  String get financePillSubscriptions => 'Subscriptions';

  @override
  String get financePillNews => 'News';

  @override
  String get financeTopBarHome => 'Areas · Finance';

  @override
  String get financeTopBarPortfolio => 'Finance · Portfolio';

  @override
  String get financeTopBarBudget => 'Finance · Budget';

  @override
  String get financeTopBarGoals => 'Finance · Goals';

  @override
  String get financeTopBarNews => 'Finance · News';

  @override
  String get financeTopBarNewEntry => 'Finance · New transaction';

  @override
  String get financeRoleTagFinance => 'FINANCE';

  @override
  String get financeRoleTagPlanner => 'PLANNER';

  @override
  String get financeRoleTagGuide => 'GUIDE';

  @override
  String get financeRoleTagCommentator => 'ANALYST';

  @override
  String get financeAddTransactionTemplateChip =>
      '+ Add transaction / template';

  @override
  String get financeHubSheetTitle => 'Finance · Add transaction / template';

  @override
  String get financeHubSheetSubtitle =>
      'Quick transaction, ready-made financial template, or management.';

  @override
  String get financeSectionQuickTransaction => 'QUICK TRANSACTION';

  @override
  String get financeHubQuickEntryTitle => 'Quick transaction entry';

  @override
  String get financeHubQuickEntrySub =>
      'Income, expense, transfer · in one form';

  @override
  String get financeSectionFinanceTemplates => 'FINANCE TEMPLATES';

  @override
  String get financeHubBudgetSystemsTitle => 'Budget systems';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, Zero-based, Envelope · 4 systems';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Investment strategies';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Debt payoff plans';

  @override
  String get financeHubDebtPlansSub => 'Snowball, Avalanche, Consolidation';

  @override
  String get financeSectionManagement => 'MANAGEMENT';

  @override
  String get financeHubPortfolioMgmtTitle => 'Portfolio management';

  @override
  String get financeHubPortfolioMgmtSub => 'Asset allocation';

  @override
  String get financeHubBudgetSub => 'Category limits';

  @override
  String get financeHubGoalsSub => 'Emergency fund, home, vacation';

  @override
  String get financeHubSubscriptionsSub => 'See active + unused';

  @override
  String get financeHubNewsSub => 'Market + portfolio';

  @override
  String get financeHubRulesTitle => 'Automatic category rules';

  @override
  String get financeHubRulesSub => 'Merchant → category';

  @override
  String get financeHeroNetWorthLabel => 'NET WORTH';

  @override
  String get financeEntryAddIncomeTitle => 'Add Income';

  @override
  String get financeEntryAddExpenseTitle => 'Add Expense';

  @override
  String get financeEntryAddSavingsTitle => 'Add Savings';

  @override
  String get financeEntryDefaultTitle => 'Finance';

  @override
  String get financeEntryNounIncome => 'Income';

  @override
  String get financeEntryNounExpense => 'Expense';

  @override
  String get financeEntryNounSavings => 'Savings';

  @override
  String get financeEntryNounRecord => 'Record';

  @override
  String get financeEntryTodaysTotal => 'Today\'s total';

  @override
  String get financeEntryAmountLabel => 'AMOUNT';

  @override
  String get financeEntryCategoryLabel => 'CATEGORY';

  @override
  String get financeEntryTargetInvestmentLabel => 'TARGET INVESTMENT';

  @override
  String get financeEntryNoteHint => 'Note (optional)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Save $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'TODAY\'S $noun RECORDS';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Enter a valid amount';

  @override
  String get financeQuickSaveButton => 'Save transaction';

  @override
  String get financeQuickSegmentExpense => 'Expense';

  @override
  String get financeQuickSegmentIncome => 'Income';

  @override
  String get financeQuickSegmentTransfer => 'Transfer';

  @override
  String get financeQuickFieldDescription => 'Description';

  @override
  String get financeQuickFieldDate => 'Date';

  @override
  String get financeQuickFieldAccount => 'Account';

  @override
  String get financeQuickFieldTag => 'Tag';

  @override
  String get financeQuickAddTagPlaceholder => '+ add tag';

  @override
  String get financeQuickCategoryLabel => 'CATEGORY';

  @override
  String get financeCategoryGroceries => 'Groceries';

  @override
  String get financeCategoryFood => 'Food';

  @override
  String get financeCategoryTransport => 'Transport';

  @override
  String get financeCategoryBills => 'Bills';

  @override
  String get financeCategoryHealth => 'Health';

  @override
  String get financeCategoryEntertainment => 'Entertainment';

  @override
  String get financeCategoryEducation => 'Education';

  @override
  String get financeCategoryOther => 'Other';

  @override
  String get financeQuickAiCategorized =>
      'I marked it as the \"Groceries\" category.';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Location + amount + time → matched the Migros grocery pattern. If wrong, change it below.';

  @override
  String get financeBudgetSectionCategories => 'CATEGORIES';

  @override
  String get financeBudgetSectionFixedExpenses => 'FIXED EXPENSES (automatic)';

  @override
  String get financeRulesBackLabel => 'Finance';

  @override
  String get financeRulesNewRuleLink => '+ New rule';

  @override
  String get financeRulesHeroTitle => 'Automatic category\nrules.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'AUTO-CATEGORY RULES · $count ACTIVE';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '\"When a transaction arrives, it checks these rules in order; the first matching category is assigned.\"';

  @override
  String get financeRulesStatActive => 'active rules';

  @override
  String get financeRulesStatTotal => 'total rules';

  @override
  String get financeRulesStatAccuracy => 'accuracy rate';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Rule \"$name\" deleted';
  }

  @override
  String get financeRulesFooterNote =>
      'Rules run in order. If there\'s no match, the AI suggests a category — approve or correct it, and it learns for next time.';

  @override
  String get financeRulesDismissDelete => 'Delete';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'priority $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"No rules yet. Add one so future transactions are categorized automatically.\"';

  @override
  String get financeRulesCreateFirstButton => '+ Create first rule';

  @override
  String get financeRulesEditorTitle => 'New rule.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"Write a condition, pick the target category. I\'ll test it on the first transaction.\"';

  @override
  String get financeRulesEditorIfLabel => 'IF';

  @override
  String get financeRulesFieldDescription => 'description';

  @override
  String get financeRulesFieldAmount => 'amount';

  @override
  String get financeRulesFieldAccount => 'account';

  @override
  String get financeRulesContainsLabel => 'CONTAINS';

  @override
  String get financeRulesValueHint => 'starbucks, coffee shop';

  @override
  String get financeRulesAssignCategoryLabel => 'ASSIGN CATEGORY';

  @override
  String get financeRulesCategoryHint => 'cafes';

  @override
  String get financeRulesApplyNote =>
      '\"I\'ll apply this rule to the last 30 days of transactions — matches are categorized automatically.\"';

  @override
  String get financeRulesCancelButton => 'Cancel';

  @override
  String get financeRulesSaveButton => 'Save rule';

  @override
  String get financeGoalsSectionActive => 'ACTIVE GOALS';

  @override
  String get financeGoalsSectionCompleted => 'COMPLETED';

  @override
  String get financeGoalsHeaderLabel => 'TOTAL GOAL PROGRESS';

  @override
  String get financeGoalsNewGoalChip => '+ new goal';

  @override
  String get financeGoalsArchiveChip => 'archive';

  @override
  String get financeNewsSectionMarketSummary => 'MARKET SUMMARY';

  @override
  String get financeNewsHeroTitle => 'Today\'s headlines.';

  @override
  String get financeNewsEmptyState => 'No news.';

  @override
  String financeNewsErrorPrefix(Object error) {
    return 'Error: $error';
  }

  @override
  String get financeNewsSentimentPositive => 'Bullish';

  @override
  String get financeNewsSentimentNegative => 'Bearish';

  @override
  String get financeNewsSentimentNeutral => 'Neutral';

  @override
  String get financePortfolioSectionAllocation => 'ALLOCATION';

  @override
  String get financePortfolioSectionHoldings => 'HOLDINGS';

  @override
  String get financePortfolioSectionMonthlySummary => 'MONTHLY SUMMARY';

  @override
  String get financePortfolioNetWorthLabel => 'NET WORTH';

  @override
  String get financePortfolioLast30Days => 'last 30 days';

  @override
  String get financeSubsBackLabel => 'Finance';

  @override
  String get financeSubsAddButton => '+ Add subscription';

  @override
  String get financeSubsCancelBothLink => 'Cancel both →';

  @override
  String get financeSubsFooterNote =>
      'Usage data is calculated from your saved bank statements + how often you open the app.';

  @override
  String get financeSubsUnusedBadge => 'Unused';

  @override
  String get healthTopBarLabel => 'Areas · Health';

  @override
  String get healthPillToday => 'Today';

  @override
  String get healthPillTraining => 'Training';

  @override
  String get healthPillNutrition => 'Nutrition';

  @override
  String get healthPillSleep => 'Sleep';

  @override
  String get healthPillStress => 'Stress';

  @override
  String get healthPillMedication => 'Medication';

  @override
  String get healthPillMeasurement => 'Measurement';

  @override
  String get healthPillBloodwork => 'Bloodwork';

  @override
  String get healthAddRoutineLog => '+ Add routine / log';

  @override
  String get healthStressNowLevel => 'CURRENT STRESS LEVEL';

  @override
  String get healthStressCalm => 'Calm';

  @override
  String get healthStressVeryHigh => 'Very high';

  @override
  String get healthStressSaveNow => 'Log now';

  @override
  String get healthLast24Hours => 'LAST 24 HOURS';

  @override
  String get healthStressLevelLabel => 'Stress level';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Stress $level/10 saved';
  }

  @override
  String get healthNewMeasurement => 'NEW MEASUREMENT';

  @override
  String get healthMeasurementType => 'Measurement type';

  @override
  String get healthMeasureWeight => 'Weight (kg)';

  @override
  String get healthMeasureBodyFat => 'Body fat (%)';

  @override
  String get healthMeasureWaist => 'Waist (cm)';

  @override
  String get healthMeasureHip => 'Hip (cm)';

  @override
  String get healthMeasureChest => 'Chest (cm)';

  @override
  String get healthMeasureArm => 'Arm (cm)';

  @override
  String get healthValueLabel => 'Value';

  @override
  String get healthValueHintExample => 'e.g. 75.5';

  @override
  String get healthSaveButton => 'Save';

  @override
  String get healthRecentMeasurements => 'RECENT MEASUREMENTS';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value saved';
  }

  @override
  String get healthHubSheetTitle => 'Health · Add routine / log';

  @override
  String get healthHubSheetSubtitle =>
      'Pick a quick log, a ready template, or the management hub.';

  @override
  String get healthQuickLog => 'QUICK LOG';

  @override
  String get healthAddActivity => 'Add activity';

  @override
  String get healthAddActivitySub => 'Workout, meal, measurement — in one form';

  @override
  String get healthReadyTemplates => 'READY TEMPLATES';

  @override
  String get healthWorkoutPrograms => 'Workout programs';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programs';

  @override
  String get healthNutritionPlans => 'Nutrition plans';

  @override
  String get healthNutritionPlansSub =>
      'Mediterranean, Keto, IF, Cut/Bulk · 9 plans';

  @override
  String get healthSupplementStacks => 'Supplement stacks';

  @override
  String get healthSupplementStacksSub =>
      'Morning, evening, pre-workout · 8 stacks';

  @override
  String get healthManagement => 'MANAGEMENT';

  @override
  String get healthTrainingManagementMenu => 'Training management';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, set, progress';

  @override
  String get healthNutritionManagementMenu => 'Nutrition management';

  @override
  String get healthNutritionManagementMenuSub => 'Macro target, meal template';

  @override
  String get healthMedsSupplementMenu => 'Medication & supplements';

  @override
  String get healthMedsSupplementMenuSub => 'Active regimen';

  @override
  String get healthRoutinesMenu => 'Routines';

  @override
  String get healthRoutinesMenuSub => 'Morning/evening protocol';

  @override
  String get healthTimelineMenu => 'Health timeline';

  @override
  String get healthTimelineMenuSub => 'Events, milestones';

  @override
  String get healthRecoveryMenu => 'Recovery analysis';

  @override
  String get healthRecoveryMenuSub => 'HRV, sleep, stress load';

  @override
  String get healthStressAnalyticsMenu => 'Stress analytics';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frequency';

  @override
  String get healthPss10Menu => 'PSS-10 scale';

  @override
  String get healthPss10MenuSub => '10 questions · perceived stress';

  @override
  String get healthIntegrationsMenu => 'Health integrations';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthReadinessLabel => 'READINESS';

  @override
  String get healthMetricMovement => 'Movement';

  @override
  String healthErrorWithDetail(Object error) {
    return 'Error: $error';
  }

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGY & VITALS';

  @override
  String get healthVitalTrendsTitle => 'Vital trends and panel.';

  @override
  String get healthVitalTrendsHeader => 'VITAL TRENDS';

  @override
  String get healthBloodPanelHeader => 'BLOOD PANEL';

  @override
  String get healthLastBloodPanel => 'Latest blood panel';

  @override
  String get healthStatusNormal => 'Normal';

  @override
  String get healthNutrientPanelHeader => 'NUTRIENT PANEL';

  @override
  String get healthStatusLow => 'Low';

  @override
  String get healthRecordsHeader => 'HEALTH RECORDS';

  @override
  String get healthAllergies => 'Allergies';

  @override
  String get healthNotRecorded => 'Not recorded';

  @override
  String get healthVitalHeartRate => 'Heart rate';

  @override
  String get healthVitalBloodOxygen => 'Blood oxygen';

  @override
  String get healthVitalBodyTemp => 'Body temperature';

  @override
  String get healthVitalBloodGlucose => 'Blood glucose';

  @override
  String get healthBodyTopBarLabel => 'Health · Body';

  @override
  String get healthBodyTrackingTitle => 'Body tracking.';

  @override
  String get healthKpiWeight => 'Weight';

  @override
  String get healthKpiWaist => 'Waist';

  @override
  String get healthKpiBodyFat => 'Fat %';

  @override
  String get healthKpiMuscle => 'Muscle %';

  @override
  String get healthWeightTrend90d => 'WEIGHT TREND · 90 DAYS';

  @override
  String get healthLast5Measurements => 'LAST 5 MEASUREMENTS';

  @override
  String get healthNewMeasurementButton => '+ New measurement';

  @override
  String get healthFromSmartScale => 'Get from smart scale';

  @override
  String get healthNutritionTopBarLabel => 'Health · Nutrition';

  @override
  String get healthDailyNutritionHeader => 'DAILY NUTRITION';

  @override
  String get healthTodaysBalanceTitle => 'Today\'s balance.';

  @override
  String get healthMealTimelineHeader => 'MEAL TIMELINE';

  @override
  String get healthLowProteinWarning =>
      'Low protein intake — you might consider a protein shake.';

  @override
  String get healthMacroCalories => 'Calories';

  @override
  String get healthMacroProtein => 'Protein';

  @override
  String get healthMacroCarbs => 'Carbs';

  @override
  String get healthMacroFat => 'Fat';

  @override
  String get healthTrainingTopBarLabel => 'Health · Training';

  @override
  String get healthFitnessBodyHeader => 'FITNESS & BODY';

  @override
  String get healthTrainingFormTitle => 'Training and fitness.';

  @override
  String get healthWeeklyProgressHeader => 'WEEKLY PROGRESS';

  @override
  String get healthSparklineSoon => 'Sparkline (soon)';

  @override
  String get healthTrainingProgramHeader => 'TRAINING PROGRAM';

  @override
  String get healthNoPlan => 'No plan';

  @override
  String healthActiveMinutes(Object minutes) {
    return '$minutes active minutes';
  }

  @override
  String get healthBodyCompositionHeader => 'BODY COMPOSITION';

  @override
  String get healthNoDataYet => 'No data yet.';

  @override
  String get healthStatWeight => 'Weight';

  @override
  String get healthStatFat => 'Fat';

  @override
  String get healthStatMuscle => 'Muscle';

  @override
  String get healthWellnessTopBarLabel => 'Health · Wellness Score';

  @override
  String get healthWellnessScoreTitle => 'Wellness Score';

  @override
  String get healthDailyReadinessSubtitle => 'Daily readiness';

  @override
  String get healthTotalWellness => 'Total Wellness';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Low confidence ($percent%). Some data is missing (Sleep, HRV or Activity).';
  }

  @override
  String get healthDomainDistribution => 'DOMAIN BREAKDOWN';

  @override
  String get healthFactors => 'Factors';

  @override
  String get healthSuggestion => 'Suggestion';

  @override
  String get healthMedicalDisclaimer =>
      'For informational purposes; not medical advice.';

  @override
  String get healthMedTopBarLabel => 'Health · Medication';

  @override
  String get healthMedSupplementHeader => 'MEDICATION & SUPPLEMENTS';

  @override
  String get healthTodaysScheduleTitle => 'Today\'s schedule.';

  @override
  String get healthTodaysScheduleHeader => 'TODAY\'S SCHEDULE';

  @override
  String get healthNoMedsToday => 'No medication scheduled for today.';

  @override
  String get healthInteractionWarning => 'Interaction warning';

  @override
  String get healthInteractionWarningBody =>
      'Magnesium and antibiotics may interact if taken within 2 hours.';

  @override
  String get healthSupplementStackHeader => 'SUPPLEMENT STACK';

  @override
  String healthMedSaveFailedSnack(Object error) {
    return 'Could not save medication: $error';
  }

  @override
  String get healthVitalsTopBarLabel => 'Health · Vitals';

  @override
  String get healthVitalSignalsTitle => 'Vital signals.';

  @override
  String get healthBloodworkTopBarLabel => 'Health · Biology · Bloodwork';

  @override
  String get healthLastBloodworkMeta => 'LATEST PANEL · 14 FEBRUARY · PANEL 3';

  @override
  String get healthAllMarkersTitle => 'All markers.';

  @override
  String healthMarkersOutOfRangeMeta(Object count) {
    return '$count MARKERS · 3 OUT OF RANGE';
  }

  @override
  String get healthAddPanelButton => '+ Add panel';

  @override
  String get healthDownloadPdf => 'Download as PDF';

  @override
  String get healthShareWithDoctor => 'Share with doctor';

  @override
  String get healthBloodworkFooterHelp =>
      'Drag and drop panel PDFs or take a photo — AI extracts the markers automatically. Reference ranges are normalized per lab.';

  @override
  String get healthBloodworkEntryTitle => 'New entry';

  @override
  String get healthMarkerLabel => 'Marker';

  @override
  String get healthNoteOptionalHint => 'Note (optional)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker saved';
  }

  @override
  String get healthMarkerSearchHint => 'Search marker…';

  @override
  String get healthStatusOutOfOptimal => 'Outside optimal';

  @override
  String get healthMarkerNotFound => 'Marker not found';

  @override
  String get healthEnterNewValue => 'Enter new value';

  @override
  String get healthReferenceRange => 'Reference range';

  @override
  String get healthStatusOptimal => 'Optimal';

  @override
  String get healthStatusBorderlineLong => 'Borderline';

  @override
  String get healthStatusHigh => 'High';

  @override
  String get healthWhenLow => 'When low';

  @override
  String get healthWhenHigh => 'When high';

  @override
  String get healthCategoryHematology => 'Hematology';

  @override
  String get healthCategoryMetabolic => 'Metabolic';

  @override
  String get healthCategoryLipid => 'Lipid';

  @override
  String get healthCategoryLiver => 'Liver';

  @override
  String get healthCategoryKidney => 'Kidney';

  @override
  String get healthCategoryThyroid => 'Thyroid';

  @override
  String get healthCategoryHormone => 'Hormone';

  @override
  String get healthCategoryVitamin => 'Vitamin';

  @override
  String get healthCategoryMineral => 'Mineral';

  @override
  String get healthCategoryInflammation => 'Inflammation';

  @override
  String get healthCategoryCardiac => 'Cardiac';

  @override
  String get healthStatusBorderlineShort => 'Borderline';

  @override
  String get healthTrainingManagementTitle => 'Training Management';

  @override
  String get healthAddProgram => 'Add program';

  @override
  String get healthMedsManagementTitle => 'Medication & Supplements';

  @override
  String get healthNutritionLabTitle => 'Nutrition Lab';

  @override
  String get healthRoutinesManagementTitle => 'Daily & Weekly Routines';

  @override
  String get healthPss10ScreenTitle => 'PSS-10 Assessment';

  @override
  String get healthTimelineScreenTitle => 'Health Timeline';

  @override
  String get healthConnectScreenTitle => 'Health Integrations';

  @override
  String get healthAnalyticsScreenTitle => 'Health Analytics';

  @override
  String homeTopBarAreas(Object date) {
    return '5 areas · $date';
  }

  @override
  String get homeDomainHealth => 'Health';

  @override
  String get homeDomainFinance => 'Finance';

  @override
  String get homeDomainEducation => 'Education';

  @override
  String get homeDomainLife => 'Life';

  @override
  String get homeDomainVehicle => 'Vehicle';

  @override
  String homeVehicleWithName(Object name) {
    return 'Vehicle · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'no vehicle added';

  @override
  String homeVehicleService(Object date) {
    return 'service $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '${hours}h sleep';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Streak $days days';
  }

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes min today';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total tasks';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Alignment $score/10';
  }

  @override
  String homeMetricHabits(Object count) {
    return '$count habits';
  }

  @override
  String get homeFocusAllGood => 'Everything\'s on track — enjoy your day!';

  @override
  String get homeFocusActionDashboard => 'Go to Dashboard';

  @override
  String get homeFocusHealthDeclining =>
      'Your health metrics are declining — make today a recovery day.';

  @override
  String get homeFocusActionHealthPanel => 'Health Panel';

  @override
  String get homeFocusSleepDebt =>
      'Your sleep debt is building up — go to bed early tonight.';

  @override
  String get homeFocusActionSleepTracking => 'Sleep Tracking';

  @override
  String get homeFocusFitnessStreakBroken =>
      'Your workout streak broke — start again today.';

  @override
  String get homeFocusActionWorkout => 'Workout';

  @override
  String homeFocusFitnessIdleDays(Object days) {
    return 'You haven\'t worked out for $days days.';
  }

  @override
  String get homeFocusLowAdherence =>
      'Your weekly health adherence is low — start with small steps.';

  @override
  String get homeFocusEducationDeclining =>
      'Your learning momentum is dropping — study 30 min today.';

  @override
  String get homeFocusActionLessonPlan => 'Study Plan';

  @override
  String get homeFocusEducationStreakBroken =>
      'Your study streak broke — start again today.';

  @override
  String homeFocusLowWeeklyHours(Object hours) {
    return 'You\'ve only studied $hours hours this week.';
  }

  @override
  String get homeFocusActionStartStudying => 'Start Studying';

  @override
  String get homeFocusLowCompletion =>
      'Your completion rate is below 50% — finish one task.';

  @override
  String get homeFocusActionTasks => 'Tasks';

  @override
  String get homeFocusFinanceDeclining =>
      'Your financial health is declining — review your spending.';

  @override
  String get homeFocusActionFinancePanel => 'Finance Panel';

  @override
  String get homeFocusLowSavings =>
      'Your savings rate is below 10% — check your budget.';

  @override
  String get homeFocusActionBudget => 'Budget';

  @override
  String homeFocusPortfolioLoss(Object percent) {
    return 'Your portfolio lost $percent% in value this month.';
  }

  @override
  String get homeFocusActionPortfolio => 'Portfolio';

  @override
  String get homeFocusLifeDeclining =>
      'Your life balance is slipping — review your priorities.';

  @override
  String get homeFocusActionLifePanel => 'Life Panel';

  @override
  String get homeFocusStrategicDrift =>
      'Strategic drift warning — realign with your goals.';

  @override
  String get homeFocusActionGoals => 'Goals';

  @override
  String get homeFocusLowAlignment =>
      'Your alignment score is low — update your vision.';

  @override
  String get homeFocusActionVision => 'Vision';

  @override
  String get lifeTopBarHome => 'Areas · Life';

  @override
  String get lifeTopBarHabits => 'Life · Habits';

  @override
  String get lifeTopBarQuarterlyPlan => 'Life · Quarterly Plan';

  @override
  String get lifeTopBarGoals => 'Life · Goals';

  @override
  String get lifeTopBarCharacter => 'Life · Character';

  @override
  String get lifeTopBarMeditation => 'Life · Meditation';

  @override
  String get lifeTopBarBreathing => 'Life · Breathing';

  @override
  String get lifeTopBarVision => 'Life · Vision';

  @override
  String get lifeTopBarLifestyle => 'Life · Lifestyle';

  @override
  String get lifeTopBarFreedom => 'Life · Freedom simulator';

  @override
  String get lifeTopBarGratitude => 'Life · Gratitude';

  @override
  String get lifeCenterScreenTitle => 'Life Center';

  @override
  String get lifePillToday => 'Today';

  @override
  String get lifePillGoals => 'Goals';

  @override
  String get lifePillAlignment => 'Alignment';

  @override
  String get lifePillCharacter => 'Character';

  @override
  String get lifePillVision => 'Vision';

  @override
  String get lifeRoleTagPsychologist => 'PSYCHOLOGIST';

  @override
  String get lifeAddLife => '+ Add life';

  @override
  String get lifeHeroAlignmentThisMonth => 'ALIGNMENT THIS MONTH';

  @override
  String get lifeTodayAlignmentQuestion =>
      'HOW ALIGNED WERE YOU WITH YOUR VALUES TODAY?';

  @override
  String get lifeTodayHabits => 'TODAY\'S HABITS';

  @override
  String get lifeTodayJournal => 'TODAY\'S JOURNAL';

  @override
  String get lifeHabitsLoading => 'Loading habits…';

  @override
  String get lifeNoHabitsYet => 'No habits yet.';

  @override
  String get lifeAddHabit => 'Add habit';

  @override
  String get lifeGoalsLoading => 'Loading goals…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'No active quarterly plan.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Create quarterly plan';

  @override
  String get lifeGoalTotal => 'TOTAL';

  @override
  String get lifeThisQuarter => 'This quarter';

  @override
  String get lifeMonthlyAlignmentTrend => 'MONTHLY ALIGNMENT TREND';

  @override
  String get lifeTrendThisWeek => 'This week';

  @override
  String get lifeTrendAverage => 'Average';

  @override
  String get lifeTrendLastWeek => 'Last week';

  @override
  String get lifeTrendTwoWeeksAgo => '2 weeks ago';

  @override
  String get lifeTrendThreeWeeksAgo => '3 weeks ago';

  @override
  String get lifeTrendMonthly => 'Monthly';

  @override
  String get lifeTrendRising => 'rising';

  @override
  String get lifeTrendFalling => 'falling';

  @override
  String get lifeTrendNotEnoughData => 'Not enough data yet';

  @override
  String get lifeCharacterEmptyMessage =>
      'Manage your character traits in the dedicated farm screen.';

  @override
  String get lifeOpenCharacterFarm => 'Open character farm';

  @override
  String get lifeVisionEmptyMessage =>
      'Write your 1/3/5/10-year visions in the dedicated notebook.';

  @override
  String get lifeOpenVisionNotebook => 'Open vision notebook';

  @override
  String get lifeJournalHint => 'What\'s on your mind today?';

  @override
  String get lifeSaveArrow => 'Save →';

  @override
  String get lifeJournalDefaultTitle => 'Journal';

  @override
  String get lifeJournalSaved => 'Journal saved';

  @override
  String get lifeHubTitle => 'Life · Add';

  @override
  String get lifeHubSubtitle => 'Goals, templates, tools — all in one menu.';

  @override
  String get lifeHubSectionGoalMgmt => 'GOALS & MANAGEMENT';

  @override
  String get lifeHubNewGoal => 'New goal';

  @override
  String get lifeHubNewGoalSub => 'Create a SMART goal';

  @override
  String get lifeHubQuarterlyPlan => 'Quarterly plan';

  @override
  String get lifeHubQuarterlyPlanSub => '12 weeks · vision → task';

  @override
  String get lifeHubHabits => 'Habits';

  @override
  String get lifeHubHabitsSub => 'Tracking + progress';

  @override
  String get lifeHubSectionTemplates => 'LIFE TEMPLATES';

  @override
  String get lifeHubHabitFrameworks => 'Habit frameworks';

  @override
  String get lifeHubMeditationPrograms => 'Meditation programs';

  @override
  String get lifeHubBreathingExercises => 'Breathing exercises';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratitude & journal';

  @override
  String get lifeHubGoalFrameworks => 'Goal frameworks';

  @override
  String get lifeHubSectionTools => 'LIFE TOOLS';

  @override
  String get lifeHubProjects => 'Projects';

  @override
  String get lifeHubProjectsSub => 'Active quarter projects';

  @override
  String get lifeHubCharacterFarm => 'Character farm';

  @override
  String get lifeHubCharacterFarmSub => '6 traits · long-term habits';

  @override
  String get lifeHubVisionNotebook => 'Vision notebook';

  @override
  String get lifeHubVisionNotebookSub => '1/3/5/10-year dreams';

  @override
  String get lifeHubFreedomSimulator => 'Freedom simulator';

  @override
  String get lifeHubFreedomSimulatorSub => 'Passive income vs expense runway';

  @override
  String get lifeHubLifeJournal => 'Life journal';

  @override
  String get lifeHubLifeJournalSub =>
      'In-the-moment feeling + daily reflection';

  @override
  String get lifeHubBreathingSub => 'Practice screen';

  @override
  String get lifeHubGratitudeJournal => 'Gratitude journal';

  @override
  String get lifeHubGratitudeJournalSub => '3 items · evening ritual';

  @override
  String get lifeHubMeditationProgramsSub => '6 programs · 7–30 days';

  @override
  String get lifeHabitsTitle => 'Habits';

  @override
  String get lifeHabitsEmptyTitle => 'No habits added yet';

  @override
  String get lifeHabitsEmptyHint => 'Tap the + button below to get started';

  @override
  String get lifeHabitsAllDone => 'Great! All habits done!';

  @override
  String get lifeHabitsKeepGoing => 'Keep going, you\'re almost there!';

  @override
  String get lifeHabitChained => 'Chained';

  @override
  String get lifeNewHabit => 'New Habit';

  @override
  String get lifeHabitNameHint => 'Habit name...';

  @override
  String get lifeChooseIcon => 'Choose icon';

  @override
  String get lifeFrequency => 'Frequency';

  @override
  String get lifeFreqDaily => 'Every day';

  @override
  String get lifeFreqWeekdays => 'Weekdays';

  @override
  String get lifeFreqWeekends => 'Weekends';

  @override
  String get lifeFreqCustom => 'Custom';

  @override
  String get lifeAddHabitButton => 'Add Habit';

  @override
  String get lifeQpEmptyTitle => 'No active quarterly plan';

  @override
  String get lifeQpEmptyBody =>
      'Create a 12-week plan and\ndirect your energy to what matters.';

  @override
  String get lifeQpCreateButton => 'Create Quarterly Plan';

  @override
  String get lifeQpNotStarted => 'Plan hasn\'t started yet';

  @override
  String get lifeQpCompleted => 'Plan completed';

  @override
  String get lifeQpVision => 'Vision';

  @override
  String get lifeQpVisionPlaceholder => 'Tap to write your quarterly vision...';

  @override
  String get lifeQpAddFirstGoal =>
      'Tap the + button to add your first goal (up to 4)';

  @override
  String get lifeQpTimelineTitle => '12-Week Timeline';

  @override
  String get lifeQpVisionStatementTitle => 'Vision Statement';

  @override
  String get lifeQpVisionHint => 'What do you want this quarter to be about?';

  @override
  String get lifeSave => 'Save';

  @override
  String get lifeNewGoalTitle => 'New Goal';

  @override
  String get lifeEditGoalTitle => 'Edit Goal';

  @override
  String get lifeGoalName => 'Goal Name';

  @override
  String get lifeDescriptionOptional => 'Description (optional)';

  @override
  String get lifeModule => 'Module';

  @override
  String get lifeTargetValue => 'Target Value';

  @override
  String get lifeUnit => 'Unit';

  @override
  String get lifeCurrentValue => 'Current Value';

  @override
  String get lifePriorityRange => 'Priority (1-4)';

  @override
  String get lifeAdd => 'Add';

  @override
  String get lifeUpdate => 'Update';

  @override
  String get lifeModuleHealth => 'Health';

  @override
  String get lifeModuleEducation => 'Education';

  @override
  String get lifeModuleFinance => 'Finance';

  @override
  String get lifeModuleLife => 'Life';

  @override
  String get lifeDeleteGoalTitle => 'Delete Goal';

  @override
  String get lifeCancel => 'Cancel';

  @override
  String get lifeDelete => 'Delete';

  @override
  String get lifeDeletePlanTitle => 'Delete Plan';

  @override
  String get lifeDeletePlanConfirm =>
      'Are you sure you want to delete this quarterly plan?';

  @override
  String get lifeCenterDailyAlignment => 'DAILY ALIGNMENT';

  @override
  String get lifeCenterScoreEducation => 'Education';

  @override
  String get lifeCenterScoreHealth => 'Health';

  @override
  String get lifeCenterScoreFinance => 'Finance';

  @override
  String get lifeCenterScoreLifeCenter => 'Life Center';

  @override
  String get lifeCenterScoreSleep => 'Sleep';

  @override
  String get lifeCenterLongTermQuestion =>
      'WHAT DID YOU DO TODAY FOR YOUR LONG-TERM GOALS?';

  @override
  String get lifeCenterEntryHint =>
      'E.g. studied 2 hours for the exam, sent 3 job applications...';

  @override
  String get lifeCenterCategory => 'CATEGORY';

  @override
  String get lifeCenterAddEntry => 'Add entry';

  @override
  String get lifeCenterNoEntries => 'No entries yet. Reflect on your progress.';

  @override
  String get lifeCenterEmptyEntryWarning =>
      'Write something about your progress';

  @override
  String get lifeGoalCreateTitle => 'Create Goal';

  @override
  String get lifeGoalCreateSubtitle => 'Define a SMART goal';

  @override
  String get lifeGoalInfoSection => 'Goal Details';

  @override
  String get lifeGoalFieldTitle => 'Title';

  @override
  String get lifeGoalTitleHint => 'Your goal\'s name';

  @override
  String get lifeGoalFieldDescription => 'Description';

  @override
  String get lifeGoalDescriptionHint => 'Describe your goal in detail';

  @override
  String get lifeGoalCategory => 'Category';

  @override
  String get lifeGoalCatHealth => 'Health';

  @override
  String get lifeGoalCatFinance => 'Finance';

  @override
  String get lifeGoalCatEducation => 'Education';

  @override
  String get lifeGoalCatCareer => 'Career';

  @override
  String get lifeGoalCatRelationships => 'Relationships';

  @override
  String get lifeGoalCatPersonalGrowth => 'Personal Growth';

  @override
  String get lifeGoalTermType => 'Term Type';

  @override
  String get lifeGoalTermShort => 'Short-Term';

  @override
  String get lifeGoalTermShortRange => '1-3 months';

  @override
  String get lifeGoalTermMedium => 'Medium-Term';

  @override
  String get lifeGoalTermMediumRange => '3-12 months';

  @override
  String get lifeGoalTermLong => 'Long-Term';

  @override
  String get lifeGoalTermLongRange => '1-5 years';

  @override
  String get lifeGoalMeasurable => 'Measurable Goal';

  @override
  String get lifeGoalTargetValue => 'Target Value';

  @override
  String get lifeGoalUnit => 'Unit';

  @override
  String get lifeGoalUnitHint => 'km, \$, books...';

  @override
  String get lifeGoalDeadline => 'Deadline';

  @override
  String get lifeGoalPickDate => 'Pick a date...';

  @override
  String get lifeGoalMilestones => 'Milestones';

  @override
  String get lifeGoalAddMilestone => 'Add Milestone';

  @override
  String get lifeGoalPriority => 'Priority';

  @override
  String get lifeGoalPriorityLow => 'Low';

  @override
  String get lifeGoalPriorityMedium => 'Medium';

  @override
  String get lifeGoalPriorityHigh => 'High';

  @override
  String get lifeGoalPriorityCritical => 'Critical';

  @override
  String get lifeGoalCreateButton => 'Create Goal';

  @override
  String get lifeGoalActiveGoals => 'Active Goals';

  @override
  String get lifeMilestoneDialogTitle => 'Milestone';

  @override
  String get lifeMilestoneNameHint => 'Sub-goal name';

  @override
  String get lifeMilestoneDateOptional => 'Pick a date (optional)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Please enter a goal title';

  @override
  String get lifeGoalCreated => 'Goal created';

  @override
  String get lifeLifestyleHubTitle => 'Lifestyle Hub';

  @override
  String get lifeLifestyleTabWatch => 'Watching';

  @override
  String get lifeLifestyleTabLibrary => 'Library';

  @override
  String get lifeLifestyleTabPlay => 'Games';

  @override
  String get lifeLifestyleAddComingSoon => 'Coming soon: Add activity';

  @override
  String get lifeLifestyleEmptyWatch => 'No movies or shows yet';

  @override
  String get lifeLifestyleEmptyRead => 'No books yet';

  @override
  String get lifeLifestyleEmptyPlay => 'No games or hobbies yet';

  @override
  String get lifeMeditationTitle => 'Meditation Programs';

  @override
  String get lifeMeditationSubtitle =>
      'Guided practices from beginner to advanced';

  @override
  String get lifeMeditationSessions => 'SESSIONS';

  @override
  String get lifeMeditationStart => 'START PROGRAM';

  @override
  String get lifeBreathingTitle => '4 minutes of breathing.';

  @override
  String get lifeBreathingPhaseInhale => 'inhale';

  @override
  String get lifeBreathingPhaseHold => 'hold';

  @override
  String get lifeBreathingPhaseExhale => 'exhale';

  @override
  String get lifeBreathingRhythm => 'RHYTHM';

  @override
  String get lifeBreathingPatternBox => 'box';

  @override
  String get lifeBreathingPatternCalm => 'calm';

  @override
  String get lifeBreathingPatternBalance => 'balance';

  @override
  String get lifeBreathingPatternLong => 'long';

  @override
  String get lifeBreathingPause => 'Pause';

  @override
  String get lifeBreathingResume => 'Resume';

  @override
  String get lifeCharacterTitle => 'Character farm.';

  @override
  String get lifeCharacterAvgLast30d => 'AVERAGE · LAST 30D';

  @override
  String get lifeCharacterFooter =>
      'Trait scores are computed automatically from the correlation of journal, habit, finance, and mood data. They can\'t be edited manually — they change by living.';

  @override
  String get lifeFreedomTitle => 'How far to freedom?';

  @override
  String get lifeFreedomNetWorth => 'Net worth';

  @override
  String get lifeFreedomPassiveIncome => 'Passive income';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ mo · dividends + interest';

  @override
  String get lifeFreedomMonthlySpendLabel => 'What you want to spend per month';

  @override
  String get lifeFreedomAssumptions => 'ASSUMPTIONS';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'Monthly DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'Expected annual return';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflation';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Safe withdrawal';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Target capital';

  @override
  String get lifeFreedomDisclaimer =>
      'This is an estimate, not investment advice. You can adjust the model from the assumptions.';

  @override
  String get lifeGratitudeTitle => 'Today\'s gratitude.';

  @override
  String get lifeGratitudePrompt => '\"3 things for today...\"';

  @override
  String get lifeGratitudeHint1 => 'First thing...';

  @override
  String get lifeGratitudeHint2 => 'Second thing...';

  @override
  String get lifeGratitudeHint3 => 'Third thing...';

  @override
  String get lifeGratitudeSkip => 'Skip';

  @override
  String get lifeGratitudeSaved => 'Today\'s gratitude saved.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'LAST 7 DAYS\' PATTERN';

  @override
  String get lifeVisionYear1 => '1 year from now.';

  @override
  String get lifeVisionYear3 => '3 years from now.';

  @override
  String get lifeVisionYear5 => '5 years from now.';

  @override
  String get lifeVisionYear10 => '10 years from now.';

  @override
  String get lifeVisionEdit => 'Edit';

  @override
  String get lifeVisionChipFamily => '+ family';

  @override
  String get lifeVisionChipPlace => '+ place';

  @override
  String get lifeVisionChipWork => '+ work';

  @override
  String get lifeVisionChipHabit => '+ habit';

  @override
  String get lifeVisionChipRelationship => '+ relationship';

  @override
  String get lifeVisionFooter =>
      'Your vision feeds your goals and the alignment panel. See goal alignment →';

  @override
  String get lifeProjectDetailHeader => 'PROJECT DETAILS';

  @override
  String get lifeProjectStatus => 'STATUS';

  @override
  String get lifeProjectCompleted => 'Completed';

  @override
  String get lifeProjectInProgress => 'In progress';

  @override
  String get lifeProjectMilestones => 'MILESTONES';

  @override
  String get lifeProjectRequiredResources => 'REQUIRED RESOURCES';

  @override
  String get lifeQpCardNoGoals => 'No goals added yet';

  @override
  String get miscVehicleTopBarLabel => 'Domains · Vehicle';

  @override
  String get miscVehicleHubChip => '+ Fuel / Service / Template';

  @override
  String get miscVehiclePillToday => 'Today';

  @override
  String get miscVehiclePillService => 'Service';

  @override
  String get miscVehiclePillInsurance => 'Insurance';

  @override
  String get miscVehiclePillFuel => 'Fuel';

  @override
  String get miscVehiclePillCost => 'Cost';

  @override
  String get miscVehiclePillVehicles => 'Vehicles';

  @override
  String get miscVehicleHubSheetTitle => 'Vehicle · Add';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Add fuel, service, an expense, or a maintenance template.';

  @override
  String get miscVehicleSectionQuickAdd => 'QUICK ADD';

  @override
  String get miscVehicleQuickFuelTitle => 'Fuel fill-up';

  @override
  String get miscVehicleQuickFuelSub => 'Litres, price, station';

  @override
  String get miscVehicleQuickServiceTitle => 'Service record';

  @override
  String get miscVehicleQuickServiceSub => 'Oil, filter, parts';

  @override
  String get miscVehicleQuickExpenseTitle => 'Expense';

  @override
  String get miscVehicleQuickExpenseSub => 'Parking, toll, insurance';

  @override
  String get miscVehicleSectionTemplates => 'MAINTENANCE TEMPLATES';

  @override
  String get miscVehicleTplScheduleTitle => 'Service schedule';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · standard';

  @override
  String get miscVehicleTplByFuelTitle => 'By fuel type';

  @override
  String get miscVehicleTplByFuelSub => 'Gasoline, diesel, hybrid/EV specific';

  @override
  String get miscVehicleTplSeasonalTitle => 'Seasonal prep';

  @override
  String get miscVehicleTplSeasonalSub => 'Winter (October) · Summer (March)';

  @override
  String get miscVehicleKpiConsumption => 'CONSUMPTION';

  @override
  String get miscVehicleKpiConsumptionSub => 'last 30 days avg.';

  @override
  String get miscVehicleKpiThisMonth => 'THIS MONTH';

  @override
  String get miscVehicleKpiMonthly => 'MONTHLY';

  @override
  String get miscVehicleKpiMonthlySub => 'fuel + service';

  @override
  String get miscExpenseDialogTitle => 'Add Expense';

  @override
  String get miscExpenseTypeLabel => 'Expense Type';

  @override
  String get miscExpenseTypeFuel => 'Fuel';

  @override
  String get miscExpenseTypeService => 'Service';

  @override
  String get miscExpenseTypeInsurance => 'Insurance';

  @override
  String get miscExpenseTypeTax => 'Tax';

  @override
  String get miscExpenseTypeOther => 'Other';

  @override
  String get miscExpenseAmountLabel => 'Amount (TRY)';

  @override
  String get miscDateLabel => 'Date';

  @override
  String get miscNoteLabel => 'Note';

  @override
  String get miscNoteOptionalHint => 'Optional note...';

  @override
  String get miscExpenseAmountRequired => 'Please enter an amount';

  @override
  String miscErrorWithDetail(Object error) {
    return 'Error: $error';
  }

  @override
  String get miscAddVehicleTitle => 'Add New Vehicle';

  @override
  String get miscVehicleNameLabel => 'Vehicle Name';

  @override
  String get miscVehicleMakeLabel => 'Make';

  @override
  String get miscVehicleModelLabel => 'Model';

  @override
  String get miscVehicleYearLabel => 'Year';

  @override
  String get miscVehicleMileageLabel => 'Mileage';

  @override
  String get miscVehicleFuelTypeLabel => 'Fuel Type';

  @override
  String get miscAddVehicleButton => 'Add Vehicle';

  @override
  String get miscVehicleAllFieldsRequired => 'Please fill in all fields';

  @override
  String get miscProgramsTopBarLabel => 'Programs';

  @override
  String get miscProgramsHeroSubtitle =>
      'A multi-day structure, gradual evolution. A far deeper change than a single habit.';

  @override
  String get miscSectionActive => 'ACTIVE';

  @override
  String get miscProgramUnknown => 'Unknown';

  @override
  String get miscProgramsSectionLibrary => 'LIBRARY';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Day $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(Object days) {
    return '$days days';
  }

  @override
  String get miscProgramCtaActive => 'Active';

  @override
  String get miscProgramStart => 'Start Program';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ You started the \"$name\" program';
  }

  @override
  String miscLoadFailed(Object error) {
    return 'Failed to load: $error';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Program';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Day $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '\"$name\" resumed';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ Day $day completed · $count new routines added';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Day $day completed';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '\"$name\" restarted';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ You started the \"$name\" program';
  }

  @override
  String get miscProgramStartButton => 'Start Program';

  @override
  String get miscProgramSectionDays => 'DAYS';

  @override
  String get miscProgramPauseButton => 'Pause program';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" paused — resume whenever you like';
  }

  @override
  String get miscProgramAbandonTitle => 'Quit program?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\" will be stopped. Your progress is saved and you can restart anytime.';
  }

  @override
  String get miscCancel => 'Cancel';

  @override
  String get miscProgramAbandonConfirm => 'Quit';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" stopped';
  }

  @override
  String get miscProgramAbandonFooter => 'Quit program';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Day $day';
  }

  @override
  String get miscProgramPausedBadge => 'PAUSED';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\" is currently paused. Resume whenever you like — you\'ll pick up from the day you left off, no days lost.';
  }

  @override
  String get miscProgramResumeButton => 'Resume';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'TODAY — DAY $day';
  }

  @override
  String get miscProgramTodayDone => 'Completed today ✓';

  @override
  String get miscProgramCompleteToday => 'Complete today';

  @override
  String get miscProgramFinishedBadge => 'COMPLETED';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days days completed 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Build your own routine in Smart Builder';

  @override
  String get miscProgramRestartButton => 'Restart program';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'WEEK $week · YOUR LETTER';
  }

  @override
  String get miscProgramLetterPreparing => 'Preparing your letter…';

  @override
  String get miscZRaporuTopBarLabel => 'Life · Z-Report';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count reports';
  }

  @override
  String get miscZRaporuTitle => 'Daily Z-Report';

  @override
  String get miscZRaporuSubtitle => 'Sum up your day in 5 minutes';

  @override
  String get miscZRaporuMicroTip =>
      'Boost the consistency of your daily Z-Report! You\'ve sent 4 reports in the last 7 days.';

  @override
  String get miscZRaporuRecording => 'Recording...';

  @override
  String get miscZRaporuTapToSpeak => 'Tap to speak';

  @override
  String get miscZRaporuTextHint => 'Or type here...';

  @override
  String get miscZRaporuExtractFields => 'Fields to extract';

  @override
  String get miscZRaporuModuleHealth => 'Health';

  @override
  String get miscZRaporuModuleFinance => 'Finance';

  @override
  String get miscZRaporuModuleEducation => 'Education';

  @override
  String get miscZRaporuModuleLife => 'Life';

  @override
  String get miscZRaporuSubmit => 'Submit My Report';

  @override
  String get miscZRaporuExtractedData => 'Extracted Data';

  @override
  String get miscZRaporuPreviousReports => 'Previous Reports';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count data points extracted';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Please enter text or record';

  @override
  String get miscZRaporuProcessing => 'Processing report...';

  @override
  String get miscZRaporuSpeechUnavailable =>
      'Speech recognition couldn\'t be loaded';

  @override
  String miscZRaporuProcessingError(Object error) {
    return 'Processing report: $error';
  }

  @override
  String get miscPaywallHero => 'Go deeper\nwith Premium.';

  @override
  String get miscPaywallTagline =>
      '\"On-device AI insights · cross-domain correlations · unlimited tracking.\"';

  @override
  String miscPaywallProductsLoadError(Object error) {
    return '$error';
  }

  @override
  String get miscPaywallDisclaimerHeader => 'DISCLOSURE';

  @override
  String get miscPaywallDisclaimerBody =>
      'The subscription renews automatically at the end of each period; you can cancel anytime. Payment is charged via the App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Right of withdrawal';

  @override
  String get miscPaywallTermsOfUse => 'Terms of use';

  @override
  String get miscPaywallPrivacyNotice => 'Privacy notice';

  @override
  String get miscPaywallTierFreeTagline => '\"Get to know the journal.\"';

  @override
  String get miscPaywallFreeFeature1 => 'All 5 life domains — basic tracking';

  @override
  String get miscPaywallFreeFeature2 => 'Quick add + manual logging';

  @override
  String get miscPaywallFreeFeature3 => 'Weekly digest';

  @override
  String get miscPaywallFreeFeature4 => 'Up to 5 active routines';

  @override
  String get miscPaywallFreeCta => 'Your current plan';

  @override
  String get miscPaywallTierPlusTagline => '\"Feed the journal.\"';

  @override
  String get miscPaywallPlusFeature1 => 'Unlimited trackers & routines';

  @override
  String get miscPaywallPlusFeature2 => 'On-device AI journal analysis';

  @override
  String get miscPaywallPlusFeature3 => 'Cross-domain correlation insights';

  @override
  String get miscPaywallPlusFeature4 => 'HealthKit / Health Connect sync';

  @override
  String get miscPaywallPlusFeature5 => 'Monthly digest';

  @override
  String get miscPaywallPlusCta => 'Go Plus';

  @override
  String get miscPaywallTierProTagline => '\"Let the journal speak.\"';

  @override
  String get miscPaywallProFeature1 => 'Everything in Plus';

  @override
  String get miscPaywallProFeature2 => 'Voice Z-Report — AI evening debrief';

  @override
  String get miscPaywallProFeature3 => 'Advanced analytics & trends';

  @override
  String get miscPaywallProFeature4 => 'Encrypted cloud sync & backup';

  @override
  String get miscPaywallProFeature5 => 'Data export (CSV/JSON)';

  @override
  String miscPaywallProCta(Object price) {
    return 'Go Pro · $price';
  }

  @override
  String get miscPaywallPeriodMonthly => '/mo';

  @override
  String get miscPaywallFree => 'Free';

  @override
  String get miscPaywallRecommended => 'RECOMMENDED';

  @override
  String get miscPaywallProductUnavailable =>
      'The selected product can\'t be fetched from the store right now. Please try again in a few seconds.';

  @override
  String get miscPaywallPurchasePending =>
      'Your purchase is awaiting approval. You\'ll be notified once it\'s confirmed.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Restore failed: $error';
  }

  @override
  String miscPaywallPurchaseFailed(Object error) {
    return 'Purchase failed: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain is a Premium feature';
  }

  @override
  String get miscPaywallLockedBody =>
      'Start your subscription to unlock all domains and access advanced analytics.';

  @override
  String get miscPaywallUpgrade => 'Upgrade';

  @override
  String get miscWeeklyTopBarLabel => 'Life · Reflection';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => 'THIS WEEK\'S ESSENCE';

  @override
  String get miscWeeklyCardMood => 'Average mood';

  @override
  String get miscWeeklyCardFocus => 'Focus hours';

  @override
  String get miscWeeklyCardHabit => 'Habits';

  @override
  String get miscWeeklyCardAlignment => 'Alignment';

  @override
  String get miscWeeklyAiRoleTag => 'REFLECTION · AI';

  @override
  String get miscWeeklySectionRetreat => '3-QUESTION RETREAT';

  @override
  String get miscWeeklyQuestion1Label => 'question 1';

  @override
  String get miscWeeklyQuestion2Label => 'question 2';

  @override
  String get miscWeeklyQuestion3Label => 'question 3';

  @override
  String get miscWeeklySectionThemes => 'THEME CLOUDS (LAST 30D)';

  @override
  String get miscWeeklySaveReport => 'Save weekly report';

  @override
  String get miscWeeklyPastReports => 'Past reports (28)';

  @override
  String miscPlaceholderModuleDisabledTitle(Object module) {
    return '$module disabled';
  }

  @override
  String get miscPlaceholderModuleDisabledSubtitle =>
      'Enable the module from Settings > Profile to start tracking.';

  @override
  String get miscPlaceholderGoToSettings => 'Go to Settings';

  @override
  String miscPlaceholderNoLogsTitle(Object module) {
    return 'No $module data yet';
  }

  @override
  String get miscPlaceholderNoLogsSubtitle =>
      'Once you log on the Today screen, analytics will appear here.';

  @override
  String get miscPlaceholderGoToToday => 'Go to Today';

  @override
  String get miscPlaceholderInsightsPreparingTitle =>
      'Insights are being prepared';

  @override
  String get miscPlaceholderInsightsPreparingSubtitle =>
      'After a few days of tracking, summaries will show up here. Keep logging!';

  @override
  String get miscPlaceholderDataCorruptedTitle => 'Something went wrong';

  @override
  String miscPlaceholderDataCorruptedSubtitle(Object module) {
    return '$module data couldn\'t be loaded. Please try again later.';
  }

  @override
  String get miscErrorStateTitle => 'Something went wrong';

  @override
  String get miscRetry => 'Try again';

  @override
  String get miscQuickAddTitle => 'Quick Add';

  @override
  String get miscQuickAddBack => 'Back';

  @override
  String get miscQuickAddWater => 'Water';

  @override
  String get miscQuickAddMeal => 'Meal';

  @override
  String get miscQuickAddMedication => 'Medication';

  @override
  String get miscQuickAddWeight => 'Weight';

  @override
  String get miscQuickAddMood => 'Mood';

  @override
  String get miscQuickAddSleep => 'Sleep';

  @override
  String get miscQuickAddExpense => 'Expense';

  @override
  String get miscQuickAddIncome => 'Income';

  @override
  String get miscQuickAddNote => 'Note';

  @override
  String get miscQuickAddExercise => 'Exercise';

  @override
  String get miscQuickAddSteps => 'Steps';

  @override
  String get miscQuickAddRoutine => 'Routine';

  @override
  String get miscQuickAddSave => 'Save';

  @override
  String get miscWaterFormTitle => 'Add Water';

  @override
  String get miscWaterFormSelectAmount => 'Select amount:';

  @override
  String get miscWeightFormTitle => 'Log Weight';

  @override
  String get miscWeightFormHint => 'Your weight (kg)';

  @override
  String get miscMoodFormTitle => 'How\'s your mood?';

  @override
  String get miscMoodVeryBad => 'Very Bad';

  @override
  String get miscMoodBad => 'Bad';

  @override
  String get miscMoodNormal => 'Okay';

  @override
  String get miscMoodGood => 'Good';

  @override
  String get miscMoodGreat => 'Great';

  @override
  String get miscExpenseFormTitle => 'Add Expense';

  @override
  String get miscAmountTryHint => 'Amount (TRY)';

  @override
  String get miscCategoryLabel => 'Category:';

  @override
  String get miscExpenseCatFood => 'Food';

  @override
  String get miscExpenseCatTransport => 'Transport';

  @override
  String get miscExpenseCatShopping => 'Shopping';

  @override
  String get miscExpenseCatBill => 'Bills';

  @override
  String get miscExpenseCatHealth => 'Health';

  @override
  String get miscExpenseCatEducation => 'Education';

  @override
  String get miscExpenseCatEntertainment => 'Entertainment';

  @override
  String get miscCategoryOther => 'Other';

  @override
  String get miscIncomeFormTitle => 'Add Income';

  @override
  String get miscIncomeCatSalary => 'Salary';

  @override
  String get miscIncomeCatFreelance => 'Freelance';

  @override
  String get miscIncomeCatInvestment => 'Investment';

  @override
  String get miscIncomeCatGift => 'Gift';

  @override
  String get miscIncomeCatRefund => 'Refund';

  @override
  String get miscNoteFormTitle => 'Quick Note';

  @override
  String get miscNoteFormHint => 'Write your note...';

  @override
  String get miscSleepFormTitle => 'Log Sleep';

  @override
  String get miscSleepDurationLabel => 'Duration:';

  @override
  String miscSleepHoursValue(Object hours) {
    return '$hours hours';
  }

  @override
  String get miscSleepQualityLabel => 'Quality:';

  @override
  String get miscMedicationFormTitle => 'Medication Tracker';

  @override
  String get miscMedicationTodayLabel => 'Today\'s medications:';

  @override
  String get miscMedVitaminD => 'Vitamin D';

  @override
  String get miscMedOmega3 => 'Omega 3';

  @override
  String get miscMedMultivitamin => 'Multivitamin';

  @override
  String get miscMedProbiotic => 'Probiotic';

  @override
  String get miscMedIron => 'Iron';

  @override
  String get miscMedMagnesium => 'Magnesium';

  @override
  String get miscExerciseFormTitle => 'Add Exercise';

  @override
  String get miscExerciseDurationHint => 'Duration (minutes)';

  @override
  String get miscExerciseTypeLabel => 'Type:';

  @override
  String get miscExerciseRunning => 'Running';

  @override
  String get miscExerciseWalking => 'Walking';

  @override
  String get miscExerciseWeights => 'Weights';

  @override
  String get miscExerciseYoga => 'Yoga';

  @override
  String get miscExerciseSwimming => 'Swimming';

  @override
  String get miscExerciseCycling => 'Cycling';

  @override
  String get miscExercisePilates => 'Pilates';

  @override
  String get miscStepsFormTitle => 'Step Count';

  @override
  String get miscStepsFormHint => 'Step count';

  @override
  String get miscMealFormTitle => 'Add Meal';

  @override
  String get miscMealNameHint => 'Meal name';

  @override
  String get miscMealCaloriesHint => 'Calories (kcal)';

  @override
  String get miscRoutineFormTitle => 'Daily Routines';

  @override
  String get miscRoutineTodayLabel => 'Today\'s routines:';

  @override
  String get miscRoutineMorningMeditation => 'Morning meditation';

  @override
  String get miscRoutineBreakfast => 'Breakfast';

  @override
  String get miscRoutineExercise => 'Exercise';

  @override
  String get miscRoutineReading => 'Reading';

  @override
  String get miscRoutineJournaling => 'Journaling';

  @override
  String get miscRoutineEarlySleep => 'Early to bed';

  @override
  String get onboardingConsentDialogTitle => 'Final confirmations';

  @override
  String get onboardingConsentIntro =>
      'Before you start using LifeOS, we need the following confirmations:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'I have read and accept the privacy policy';

  @override
  String get onboardingConsentPrivacyLink => 'Read the privacy policy';

  @override
  String get onboardingConsentTermsTitle => 'I accept the terms of use';

  @override
  String get onboardingConsentTermsLink => 'Read the terms';

  @override
  String get onboardingConsentAiTitle =>
      'Enable AI features (queries are sent to Google Gemini)';

  @override
  String get onboardingConsentAiHint =>
      'Your past data is NOT used to train AI. You can turn this off later from Me → Privacy.';

  @override
  String get onboardingConsentSyncTitle => 'Cloud sync (optional)';

  @override
  String get onboardingConsentSyncHint =>
      'For syncing across devices. Leave it off if you prefer.';

  @override
  String get onboardingConsentCancelButton => 'Cancel';

  @override
  String get onboardingConsentConfirmButton => 'Confirm & Start';

  @override
  String get onboardingRecoTopBar => 'Recommended for you';

  @override
  String get onboardingRecoTitle => 'Where shall we start?';

  @override
  String get onboardingRecoSubtitle =>
      'Pick an area — I\'ll suggest a science-backed starter set.';

  @override
  String get onboardingRecoFocusSleep => 'Better sleep';

  @override
  String get onboardingRecoFocusFitness => 'Movement';

  @override
  String get onboardingRecoFocusMind => 'Mind / stress';

  @override
  String get onboardingRecoFocusLearning => 'Learning / focus';

  @override
  String get onboardingRecoFocusNutrition => 'Nutrition';

  @override
  String get onboardingRecoFocusNewHabit => 'New habit';

  @override
  String get onboardingRecoSeededNote =>
      'Selected from your onboarding answers — change it if you like.';

  @override
  String get onboardingRecoDailyTimeLabel => 'DAILY TIME';

  @override
  String get onboardingRecoTimeLow => 'Light · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Medium · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Plenty · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'I want a guided program';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Adds a multi-day, step-by-step journey.';

  @override
  String get onboardingRecoForYouLabel => 'FOR YOU';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAM';

  @override
  String get onboardingRecoProgramSubtitle => 'Guided journey';

  @override
  String get onboardingRecoRoutinesLabel => 'ROUTINES';

  @override
  String get onboardingRecoAddAllButton => 'Add all';

  @override
  String get onboardingRecoSkip => 'Skip for now';

  @override
  String get onboardingPersonaHeaderLabel => 'IDENTITY SELECTION';

  @override
  String get onboardingPersonaTitle => 'Who are you?';

  @override
  String get onboardingPersonaSubtitle =>
      'Your choice builds LifeOS around you — dashboards, default goals, and AI suggestions are shaped accordingly.';

  @override
  String get onboardingPersonaConfirmEmpty => 'SELECT AN IDENTITY';

  @override
  String get onboardingPersonaConfirmSelected => 'CONFIRM MY IDENTITY →';

  @override
  String get onboardingPersonaAthleteTitle => 'Athlete';

  @override
  String get onboardingPersonaAthleteTagline =>
      'Performance, recovery, training';

  @override
  String get onboardingPersonaProfessionalTitle => 'Professional';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Productivity, finance, balance';

  @override
  String get onboardingPersonaStudentTitle => 'Student';

  @override
  String get onboardingPersonaStudentTagline => 'Study, flashcards, focus';

  @override
  String get onboardingPersonaParentTitle => 'Parent';

  @override
  String get onboardingPersonaParentTagline => 'Family, routine, planning';

  @override
  String get onboardingPersonaRetireeTitle => 'Retiree';

  @override
  String get onboardingPersonaRetireeTagline => 'Health, social, hobbies';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Entrepreneur';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKRs, metrics, growth';

  @override
  String get onboardingPersonaCustomTitle => 'Custom';

  @override
  String get onboardingPersonaCustomTagline =>
      'All dashboards on, set it up yourself';

  @override
  String get onboardingHealthAppBarTitle => 'Health Profile';

  @override
  String get onboardingHealthStep1Title => 'Basic Info';

  @override
  String get onboardingHealthStep1Desc =>
      'We need these to accurately calculate your BMR and TDEE.';

  @override
  String get onboardingHealthFillAllError => 'Please fill in all fields';

  @override
  String get onboardingHealthGenderMale => 'Male';

  @override
  String get onboardingHealthGenderFemale => 'Female';

  @override
  String get onboardingHealthFieldAge => 'Age';

  @override
  String get onboardingHealthFieldHeight => 'Height';

  @override
  String get onboardingHealthFieldWeight => 'Weight';

  @override
  String get onboardingHealthStep2Title => 'Medical History';

  @override
  String get onboardingHealthStep2Desc =>
      'Any active conditions, allergies, or medications?';

  @override
  String get onboardingHealthAddMedicalItem => 'Add Medical Item (Optional)';

  @override
  String get onboardingHealthStep3Title => 'Primary Goal';

  @override
  String get onboardingHealthStep3Desc => 'What are you trying to achieve?';

  @override
  String get onboardingHealthGoalCut => 'Fat Loss';

  @override
  String get onboardingHealthGoalBulk => 'Mass Gain';

  @override
  String get onboardingHealthGoalMaintain => 'Maintain';

  @override
  String get onboardingHealthGoalRecomp => 'Recomposition';

  @override
  String get onboardingHealthStep4Title => 'Activity Level';

  @override
  String get onboardingHealthStep4Desc => 'How active are you on average?';

  @override
  String get onboardingHealthActivitySedentary => 'Sedentary (1.2)';

  @override
  String get onboardingHealthActivityLight => 'Light (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'Moderate (1.55)';

  @override
  String get onboardingHealthActivityActive => 'Active (1.725)';

  @override
  String get onboardingHealthStep5Title => 'Diet Preference';

  @override
  String get onboardingHealthStep5Desc =>
      'How do you prefer to distribute your macronutrients?';

  @override
  String get onboardingHealthDietBalanced => 'Balanced';

  @override
  String get onboardingHealthDietHighProtein => 'High Protein';

  @override
  String get onboardingHealthDietLowCarb => 'Low Carb';

  @override
  String get onboardingHealthStep6Title => 'Workout Structure';

  @override
  String get onboardingHealthStep6Desc => 'Define your weekly workout split.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Split structure draft... Tap Next for now.';

  @override
  String get onboardingHealthStep7Title => 'Exercise Builder';

  @override
  String get onboardingHealthStep7Desc => 'Pick your exercises for each day.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Build your routine... Tap Next to move on to cardio';

  @override
  String get onboardingHealthStep8Title => 'Cardio Goal';

  @override
  String get onboardingHealthStep8Desc => 'Weekly target minutes.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minutes / Week';

  @override
  String get onboardingHealthStep9Title => 'Water Goal';

  @override
  String get onboardingHealthStep9Desc =>
      'We recommend 35 ml per kg of body weight.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / Day';

  @override
  String get onboardingHealthStep10Title => 'Sleep Goal';

  @override
  String get onboardingHealthStep10Desc => 'Aim for 7–9 hours per night.';

  @override
  String get onboardingHealthFieldHours => 'Hours';

  @override
  String get onboardingHealthStep11Title => 'Review & Build Engine';

  @override
  String get onboardingHealthStep11Desc =>
      'Here are your calculated baseline values.';

  @override
  String get onboardingHealthSummaryGoal => 'Goal';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Target Calories';

  @override
  String get onboardingHealthSummaryProtein => 'Protein';

  @override
  String get onboardingHealthSummaryFat => 'Fat';

  @override
  String get onboardingHealthSummaryCarbs => 'Carbs';

  @override
  String get onboardingHealthSubmitBuilding => 'Building...';

  @override
  String get onboardingHealthSubmitButton => 'Complete Setup';

  @override
  String get onboardingWizardBack => 'Back';

  @override
  String get onboardingWizardNext => 'Next';

  @override
  String get onboardingFinanceAppBarTitle => 'Finance Setup';

  @override
  String get onboardingFinanceSkip => 'Skip';

  @override
  String get onboardingFinanceStep1Title => 'Income Type';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'How do you earn your primary income?';

  @override
  String get onboardingFinanceIncomeSalary => 'Salary';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Self-employed';

  @override
  String get onboardingFinanceIncomeMixed => 'Mixed';

  @override
  String get onboardingFinancePayFreqLabel => 'PAY FREQUENCY';

  @override
  String get onboardingFinancePayWeekly => 'Weekly';

  @override
  String get onboardingFinancePayBiweekly => 'Bi-weekly';

  @override
  String get onboardingFinancePayMonthly => 'Monthly';

  @override
  String get onboardingFinanceStep2Title => 'Monthly Figures';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Enter your approximate monthly amounts.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Monthly Income';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Monthly Fixed Expenses';

  @override
  String get onboardingFinanceDailyNetBudget => 'Daily Net Budget';

  @override
  String get onboardingFinanceStep3Title => 'Obligations';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Do you have active debt or ongoing obligations?';

  @override
  String get onboardingFinanceDebtNo => 'No Debt';

  @override
  String get onboardingFinanceDebtYes => 'Has Debt';

  @override
  String get onboardingFinanceObligationLabel => 'OBLIGATION LEVEL';

  @override
  String get onboardingFinanceLevelLow => 'Low';

  @override
  String get onboardingFinanceLevelMedium => 'Medium';

  @override
  String get onboardingFinanceLevelHigh => 'High';

  @override
  String get onboardingFinanceStep4Title => 'Risk Profile';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'How comfortable are you with investment risk?';

  @override
  String get onboardingFinanceRiskConservative => 'Conservative';

  @override
  String get onboardingFinanceRiskBalanced => 'Balanced';

  @override
  String get onboardingFinanceRiskAggressive => 'Aggressive';

  @override
  String get onboardingFinanceHorizonLabel => 'INVESTMENT HORIZON';

  @override
  String get onboardingFinanceHorizonShort => 'Short (< 2 years)';

  @override
  String get onboardingFinanceHorizonMedium => 'Medium (2–5 years)';

  @override
  String get onboardingFinanceHorizonLong => 'Long (5+ years)';

  @override
  String get onboardingFinanceStep5Title => 'Portfolio';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Add your existing assets if you like. You can skip this step.';

  @override
  String get onboardingFinanceAddAsset => 'Add Asset';

  @override
  String get onboardingFinanceStep6Title => 'Savings Goals';

  @override
  String get onboardingFinanceStep6Subtitle => 'Set your financial goals.';

  @override
  String get onboardingFinanceSavingsRate => 'Savings Rate';

  @override
  String get onboardingFinanceEmergencyFund => 'Emergency Fund';

  @override
  String get onboardingFinanceMonthlySavings => 'Monthly Savings';

  @override
  String get onboardingFinanceEmergencyFundTarget => 'Emergency Fund Target';

  @override
  String get onboardingFinanceStep7Title => 'Review & Create';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Your finance environment is ready.';

  @override
  String get onboardingFinanceSubmitButton => 'Finish Setup';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Income Type';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Pay Frequency';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Fixed Expenses';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Risk Profile';

  @override
  String get onboardingFinanceSummaryHorizon => 'Horizon';

  @override
  String get onboardingFinanceSummaryAssets => 'Assets';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Target Savings';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Add Asset';

  @override
  String get onboardingFinanceAssetFieldType => 'Type';

  @override
  String get onboardingFinanceAssetFieldName => 'Name (optional)';

  @override
  String get onboardingFinanceDialogCancel => 'Cancel';

  @override
  String get onboardingFinanceDialogAdd => 'Add';

  @override
  String get routinesTopBarTitle => 'My Routines';

  @override
  String get routinesNewFab => 'New routine';

  @override
  String get routinesModuleAll => 'All';

  @override
  String get routinesModuleHealth => 'Health';

  @override
  String get routinesModuleLife => 'Life';

  @override
  String get routinesModuleEducation => 'Education';

  @override
  String get routinesModuleFinance => 'Finance';

  @override
  String get routinesActiveHeading => 'Active routines';

  @override
  String get routinesSearchHint => 'Search routines…';

  @override
  String get routinesNoFilterMatch => 'No routines match the filters';

  @override
  String get routinesEmptyTitle => 'You don\'t have any routines yet';

  @override
  String get routinesEmptySubtitle =>
      'Pick one from the template library or build your own from scratch.';

  @override
  String get routinesBrowseTemplates => 'Browse templates';

  @override
  String get routinesDeleteDialogTitle => 'Delete routine?';

  @override
  String get routinesCancel => 'Cancel';

  @override
  String get routinesDelete => 'Delete';

  @override
  String get routinesGentleStreakTooltip => 'Gentle streak: 1 skip allowed';

  @override
  String get routinesCompleteTodayTooltip => 'Complete today';

  @override
  String get routinesDetailTopBarTitle => 'Routine';

  @override
  String get routinesPillCritical => 'Critical';

  @override
  String get routinesPillGentleStreak => 'Gentle streak';

  @override
  String get routinesPillStrictStreak => 'Strict streak';

  @override
  String get routinesHeatmapSectionLabel => 'LAST 12 WEEKS';

  @override
  String get routinesConsistencySectionLabel => 'CONSISTENCY · 7-DAY AVERAGE';

  @override
  String get routinesEditButton => 'Edit';

  @override
  String get routinesCompleteTodayButton => 'Complete today';

  @override
  String get routinesDeleteRoutineButton => 'Delete routine';

  @override
  String get routinesTypeAvoidLabel => 'Quit';

  @override
  String get routinesTemplateSourceLabel => 'TEMPLATE SOURCE';

  @override
  String get routinesIdentityLabel => 'IDENTITY · WHY';

  @override
  String get routinesNotesLabel => 'NOTES';

  @override
  String get routinesConsistencyChartEmpty =>
      'Your consistency curve will appear here as you complete a few days.';

  @override
  String get routinesBuilderEditTopBar => 'Edit';

  @override
  String get routinesBuilderNewTopBar => 'New Routine';

  @override
  String get routinesBuilderEditHeading => 'Edit routine';

  @override
  String get routinesBuilderNewHeading => 'Routine from scratch';

  @override
  String get routinesBuilderEditSubtitle =>
      'Update this routine\'s fields. Past completions are preserved.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Add your own instead of a template. Everything on one screen.';

  @override
  String get routinesBuilderNameLabel => 'Name';

  @override
  String get routinesBuilderNameHint => 'e.g. 10 min morning meditation';

  @override
  String get routinesBuilderIdentityLabel => 'Identity · Why (optional)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Who does this routine make you? Identity-based habits last longer.';

  @override
  String get routinesBuilderIdentityHint =>
      'e.g. I want to be a healthy and disciplined person';

  @override
  String get routinesBuilderTrackTypeLabel => 'How do you track it?';

  @override
  String get routinesKindCheckbox => 'Check';

  @override
  String get routinesKindQuantity => 'Count';

  @override
  String get routinesKindDuration => 'Duration (min)';

  @override
  String get routinesKindTargetByDate => 'By date';

  @override
  String get routinesKindAvoid => 'Quit';

  @override
  String get routinesHealthSourceSteps => 'Steps';

  @override
  String get routinesHealthSourceSleep => 'Sleep';

  @override
  String get routinesHealthSourceWorkout => 'Workout';

  @override
  String get routinesModuleLifeChip => 'Life';

  @override
  String get routinesWeekdayMon => 'Mon';

  @override
  String get routinesWeekdayTue => 'Tue';

  @override
  String get routinesWeekdayWed => 'Wed';

  @override
  String get routinesWeekdayThu => 'Thu';

  @override
  String get routinesWeekdayFri => 'Fri';

  @override
  String get routinesWeekdaySat => 'Sat';

  @override
  String get routinesWeekdaySun => 'Sun';

  @override
  String get routinesBuilderNotFoundSnack => 'Routine not found';

  @override
  String get routinesBuilderNameRequiredSnack => 'The routine needs a name';

  @override
  String get routinesBuilderPickDaySnack => 'Pick at least one day';

  @override
  String get routinesBuilderFreqEveryDay => 'Every day';

  @override
  String get routinesBuilderFreqSpecificDaysValue => 'Specific days each week';

  @override
  String get routinesAvoidExplainer =>
      'Quit routine: you avoid something you don\'t want to do (alcohol, screen, smoking…). Mark every clean day — your streak counts \"clean days\".';

  @override
  String get routinesTargetHint3 => 'Target (e.g. 3)';

  @override
  String get routinesUnitHintGlass => 'Unit (e.g. glass)';

  @override
  String get routinesDurationHint20 => 'Duration in minutes (e.g. 20)';

  @override
  String get routinesTargetHint5 => 'Target (e.g. 5)';

  @override
  String get routinesUnitHintKg => 'Unit (e.g. kg)';

  @override
  String get routinesPickEndDate => 'Pick end date';

  @override
  String get routinesHealthAutoLabel => 'Auto-complete from Health (optional)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect auto-marks this routine once your daily steps pass 7,000. Permission is requested on the device.';

  @override
  String get routinesHealthSleepExplainer =>
      'This routine completes automatically once your night\'s sleep passes 6 hours (360 min). Permission is requested on the device.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'This routine completes automatically when there is a workout logged that day. Permission is requested on the device.';

  @override
  String get routinesAreaLabel => 'Which area?';

  @override
  String get routinesFrequencyLabel => 'Frequency';

  @override
  String get routinesFreqDailySegment => 'Every day';

  @override
  String get routinesFreqSpecificDaysSegment => 'Specific days';

  @override
  String get routinesDescriptionLabel => 'Description (optional)';

  @override
  String get routinesDescriptionHint => 'e.g. Every day right after waking up';

  @override
  String get routinesReminderLabel => 'Reminder';

  @override
  String get routinesReminderNone => 'No reminder (add one)';

  @override
  String get routinesReminderComingSoon =>
      'The notification system is coming in a future update; for now it\'s just saved.';

  @override
  String get routinesCriticalLabel => 'Critical routine';

  @override
  String get routinesCriticalSub =>
      'Skipping this routine gives the day a \"half-done\" score';

  @override
  String get routinesGentleStreakLabel => 'Gentle streak';

  @override
  String get routinesGentleStreakSub =>
      'On: 1 skip allowed. Off: strict — a single miss resets the streak.';

  @override
  String get routinesSaveChangesButton => 'Save Changes';

  @override
  String get routinesSaveRoutineButton => 'Save Routine';

  @override
  String get routinesNotifTrackerComingSoon =>
      'Notification and tracker linking are coming in a future update.';

  @override
  String get routinesInsightsTopBar => 'Insights';

  @override
  String get routinesInsightsEmpty =>
      'No routines yet. Your insights will appear here as you add and complete a few routines.';

  @override
  String get routinesInsightsHeading => 'Routine Insights';

  @override
  String get routinesStatActive => 'Active routines';

  @override
  String get routinesStatTotalCompletions => 'Total completions';

  @override
  String get routinesStatLast30 => 'Last 30 days';

  @override
  String get routinesStatConsistency => 'Consistency';

  @override
  String get routinesInsightMostConsistent => 'Most consistent';

  @override
  String get routinesInsightStrongestWeekday => 'Your strongest day';

  @override
  String get routinesModuleBreakdownLabel => 'MODULE BREAKDOWN';

  @override
  String get routinesHealthSectionLabel => 'HEALTH';

  @override
  String get routinesHealthSyncDescription =>
      'Reads step, sleep, and workout data from Apple Health / Health Connect and auto-completes matching routines. Permission is requested on the device.';

  @override
  String get routinesHealthSyncFailed =>
      'Couldn\'t read health data — permission required on the device.';

  @override
  String get routinesHealthSyncNoMatch =>
      'No matching health data found to complete.';

  @override
  String get routinesHealthSyncBusy => 'Syncing…';

  @override
  String get routinesHealthSyncButton => 'Sync with health data';

  @override
  String get routinesValueCheckInEnterValue => 'Enter today\'s value';

  @override
  String get routinesValueCheckInValueHint => 'Value';

  @override
  String get routinesValueCheckInNoteHint => 'Note (optional)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Enter a valid number';

  @override
  String get routinesValueCheckInCancel => 'Cancel';

  @override
  String get routinesSaveButton => 'Save';

  @override
  String get routinesTodaySectionLabel => 'MY ROUTINES';

  @override
  String get routinesTodaySeeAll => 'See all';

  @override
  String get routinesTodayEmptyTitle => 'You don\'t have any routines yet';

  @override
  String get routinesTodayEmptySubtitle =>
      'Pick one from the template library or create your own routine';

  @override
  String get routinesTodayGentleStreakTooltip => 'Gentle streak';

  @override
  String get routinesTodayCompleteTooltip => 'Complete';

  @override
  String get routinesMonthJan => 'Jan';

  @override
  String get routinesMonthFeb => 'Feb';

  @override
  String get routinesMonthMar => 'Mar';

  @override
  String get routinesMonthApr => 'Apr';

  @override
  String get routinesMonthMay => 'May';

  @override
  String get routinesMonthJun => 'Jun';

  @override
  String get routinesMonthJul => 'Jul';

  @override
  String get routinesMonthAug => 'Aug';

  @override
  String get routinesMonthSep => 'Sep';

  @override
  String get routinesMonthOct => 'Oct';

  @override
  String get routinesMonthNov => 'Nov';

  @override
  String get routinesMonthDec => 'Dec';

  @override
  String get routinesAnalyticsWeekdayMon => 'Mon';

  @override
  String get routinesAnalyticsWeekdayTue => 'Tue';

  @override
  String get routinesAnalyticsWeekdayWed => 'Wed';

  @override
  String get routinesAnalyticsWeekdayThu => 'Thu';

  @override
  String get routinesAnalyticsWeekdayFri => 'Fri';

  @override
  String get routinesAnalyticsWeekdaySat => 'Sat';

  @override
  String get routinesAnalyticsWeekdaySun => 'Sun';

  @override
  String get settingsTopBarTitle => 'Settings';

  @override
  String get settingsHeroTitle => 'Me.';

  @override
  String get settingsSectionAppearance => 'APPEARANCE';

  @override
  String get settingsSectionProfile => 'PROFILE';

  @override
  String get settingsRowIdentityTitle => 'Your identity';

  @override
  String get settingsRowIdentitySub => 'Biometrics, goals, sleep window';

  @override
  String get settingsRowMentorPersonaTitle => 'Mentor Persona';

  @override
  String get settingsRowMentorPersonaSub => 'Choose the AI coaching tone';

  @override
  String get settingsRowAiMemoryTitle => 'AI Memory';

  @override
  String get settingsRowAiMemorySub => 'Facts the AI remembers about you';

  @override
  String get settingsRowRoutinesTitle => 'My routines';

  @override
  String get settingsRowRoutinesSub =>
      'View, complete and edit active routines';

  @override
  String get settingsRowInsightsTitle => 'Insights';

  @override
  String get settingsRowInsightsSub =>
      'Consistency, most stable routine, module breakdown';

  @override
  String get settingsRowBrainSetupTitle => 'Brain Setup';

  @override
  String get settingsRowBrainSetupSub =>
      'Seed the brain with your health profile + current/dream self + goals';

  @override
  String get settingsRowBrainInsightsTitle => 'Brain Insights';

  @override
  String get settingsRowBrainInsightsSub =>
      'Cross-domain patterns + ask the brain personal questions';

  @override
  String get settingsRowZReportTitle => 'Z-Report (Daily)';

  @override
  String get settingsRowZReportSub =>
      'Log your day into the brain each evening by voice or text';

  @override
  String get settingsRowBrainSettingsTitle => 'Brain Settings';

  @override
  String get settingsRowBrainSettingsSub =>
      'Model status + download + privacy + reset the brain';

  @override
  String get settingsRowProgramsTitle => 'Programs';

  @override
  String get settingsRowProgramsSub =>
      'Multi-day programs — 21-day morning reset, etc.';

  @override
  String get settingsRowHouseholdTitle => 'Household';

  @override
  String get settingsRowHouseholdSub => 'Share data with family / partner';

  @override
  String get settingsSectionFinance => 'FINANCE';

  @override
  String get settingsRowCategoryRulesTitle => 'Automatic category rules';

  @override
  String get settingsRowCategoryRulesSub => 'Merchant → category assignment';

  @override
  String get settingsRowSubscriptionsTitle => 'Subscriptions';

  @override
  String get settingsRowSubscriptionsSub =>
      'Track active + unused subscriptions';

  @override
  String get settingsSectionAccount => 'ACCOUNT';

  @override
  String get settingsRowSignInTitle => 'Sign in / Sign up';

  @override
  String get settingsRowSignInSub => 'For cloud sync';

  @override
  String get settingsRowSignOutTitle => 'Sign out';

  @override
  String get settingsRowSignOutSub => 'Cloud sync stops on this device';

  @override
  String get settingsSignOutDialogTitle => 'Sign out?';

  @override
  String get settingsSignOutDialogBody =>
      'Your local data stays on this device. Cloud sync pauses until you sign in again.';

  @override
  String get settingsSignedOutSnack => 'Signed out.';

  @override
  String settingsSignOutFailedSnack(Object error) {
    return 'Sign out failed: $error';
  }

  @override
  String get settingsRowPlansTitle => 'Plans / Upgrade';

  @override
  String get settingsRowPlansSub => 'Free / Mid / Full — 1-month free trial';

  @override
  String get settingsSectionData => 'DATA';

  @override
  String get settingsRowCategoriesTitle => 'Categories';

  @override
  String get settingsRowCategoriesSub =>
      'Active + archived tracking categories';

  @override
  String get settingsRowTemplateLibraryTitle => 'Template library';

  @override
  String get settingsRowTemplateLibrarySub =>
      '60+ ready-made plans · training, nutrition, finance, habits';

  @override
  String get settingsRowSyncNowTitle => 'Sync now';

  @override
  String get settingsRowSyncNowSub => 'Manual sync with the cloud';

  @override
  String get settingsSyncStartedSnack => 'Sync started.';

  @override
  String get settingsRowExportTitle => 'Export';

  @override
  String get settingsRowExportSub => 'Download JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Doctor report (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Share a clean summary of your health data';

  @override
  String get doctorReportPeriodTitle => 'Report period';

  @override
  String get doctorReportPeriod7 => 'Last 7 days';

  @override
  String get doctorReportPeriod30 => 'Last 30 days';

  @override
  String get doctorReportPeriod90 => 'Last 90 days';

  @override
  String get doctorReportNote =>
      'The PDF is generated in English for easy sharing with clinicians. Nothing leaves your device unless you choose to share it.';

  @override
  String get doctorReportGenerate => 'Generate & share';

  @override
  String doctorReportFailed(Object error) {
    return 'Couldn\'t generate the report: $error';
  }

  @override
  String get settingsRowBackupTitle => 'Backup';

  @override
  String get settingsRowBackupSub => 'iCloud / Google Drive';

  @override
  String get settingsRowArchiveTitle => 'Archive';

  @override
  String get settingsRowArchiveSub => 'All monthly reports';

  @override
  String get settingsSectionDiagnostics => 'DIAGNOSTICS';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnostics';

  @override
  String get settingsRowDiagnosticsSub => 'App health logs, crash reports';

  @override
  String get settingsRowHealthLogsTitle => 'Health logs';

  @override
  String get settingsRowHealthLogsSub => 'Detailed app health journal';

  @override
  String get settingsRowPrivacyTitle => 'Privacy';

  @override
  String get settingsRowPrivacySub => 'GDPR & Sentry opt-out';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Privacy policy';

  @override
  String get settingsRowPrivacyPolicySub => 'Data usage, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'Terms of use';

  @override
  String get settingsRowTermsSub => 'Terms of service, subscription rules';

  @override
  String get settingsSectionAccountActions => 'ACCOUNT ACTIONS';

  @override
  String get settingsRowDeleteAccountTitle => 'Permanently delete my account';

  @override
  String get settingsRowDeleteAccountSub =>
      'All your data is deleted. This cannot be undone.';

  @override
  String get settingsAppFooter =>
      'LifeOS v1.5.0 · Offline-first personal life operating system.';

  @override
  String get settingsDeleteDialogTitle => 'Delete account';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'If you delete your account, this happens:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• All your data (habits, goals, logs) is deleted.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• If you have an active subscription, you must also cancel it separately in the App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• This action cannot be undone.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'To confirm, type \"DELETE\" below:';

  @override
  String get settingsCancelButton => 'Cancel';

  @override
  String get settingsDeleteAccountButton => 'Delete my account';

  @override
  String get settingsAccountDeletedSnack =>
      'Your account has been deleted. Signing out...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Could not delete account: $error';
  }

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsHouseholdCreateDialogTitle => 'Create household';

  @override
  String get settingsHouseholdCreateDialogHint => 'Home';

  @override
  String get settingsHouseholdJoinDialogTitle => 'Join by code';

  @override
  String get settingsHouseholdJoinedSnack => 'You joined the household.';

  @override
  String get settingsHouseholdOfflineSnack =>
      'To share a household, first create an account — Settings → Account.';

  @override
  String get settingsDialogDismissButton => 'Dismiss';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsHouseholdEmptyHero => 'Household.';

  @override
  String get settingsHouseholdEmptyLabel => 'NO HOUSEHOLD YET';

  @override
  String get settingsHouseholdEmptyQuote =>
      '\"Create a household — your partner, child or guest can share the areas you choose with you.\"';

  @override
  String get settingsHouseholdCreateButton => 'Create household';

  @override
  String get settingsHouseholdJoinButton => 'Join by code';

  @override
  String settingsHouseholdDetailHero(Object name) {
    return 'Household: $name.';
  }

  @override
  String settingsHouseholdMembersShares(Object count) {
    return '$count MEMBERS · 5 SHARES';
  }

  @override
  String get settingsHouseholdFooter =>
      'Sharing is real-time; a record made by one member appears instantly for everyone. The owner can always access all data.';

  @override
  String get settingsHouseholdSelf => 'You';

  @override
  String get settingsHouseholdRoleOwnerQuoted => '\"owner\"';

  @override
  String settingsHouseholdMemberSince(Object date) {
    return 'member\n$date';
  }

  @override
  String settingsHouseholdRoleQuoted(Object role) {
    return '\"$role\"';
  }

  @override
  String get settingsHouseholdRoleOwner => 'owner';

  @override
  String get settingsHouseholdRolePartner => 'partner';

  @override
  String get settingsHouseholdRoleGuest => 'guest';

  @override
  String get settingsHouseholdShareLevelFull => 'full access';

  @override
  String get settingsHouseholdShareLevelReadOnly => 'read-only';

  @override
  String get settingsHouseholdShareNotShared => 'not shared';

  @override
  String get settingsDomainFinance => 'Finance';

  @override
  String get settingsDomainLife => 'Life';

  @override
  String get settingsDomainHealth => 'Health';

  @override
  String get settingsDomainVehicle => 'Vehicle';

  @override
  String get settingsDomainCalendar => 'Calendar';

  @override
  String get settingsDomainEducation => 'Education';

  @override
  String get settingsHouseholdGenerateInviteLoading =>
      'Generating invite code…';

  @override
  String get settingsHouseholdGenerateInvite => 'Generate invite code';

  @override
  String get settingsHouseholdInviteHintQuote =>
      '\"The code is valid for 72 hours. A new member only sees the permissions you grant.\"';

  @override
  String get settingsHouseholdShareCodeQuote =>
      '\"Share this code — valid until one person joins.\"';

  @override
  String get settingsHouseholdCodeValid72h => 'Valid for 72 hours';

  @override
  String get settingsHouseholdCopyButton => 'Copy';

  @override
  String get settingsHouseholdShareButton => 'Share';

  @override
  String get settingsMemoryHero => 'What the AI remembers.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count FACTS SAVED';
  }

  @override
  String get settingsMemoryComposerHint => 'Add a new fact...';

  @override
  String get settingsMemoryAddPreviewQuote =>
      '\"I\'ll save this under the life category with 72% confidence. I\'ll take it into account in the next chat.\"';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'All · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Health · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Finance · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Education · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Life · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Vehicle · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'The AI reads these facts before every response and personalizes it for you.';

  @override
  String settingsMemoryFactMeta(Object date) {
    return 'added $date';
  }

  @override
  String get settingsMemoryEmptyCategoryQuote =>
      '\"Nothing has been saved in this category yet.\"';

  @override
  String get settingsMemoryEmptyAllQuote =>
      '\"I don\'t remember anything about you yet. I learn as you use the app — or you can type something in the box above.\"';

  @override
  String get settingsMemoryEmptyExamples =>
      'Example: \"I\'m lactose-sensitive\", \"My focus is high 9–11 in the morning\", \"My motivation is low on Mondays\".';

  @override
  String get settingsMentorSaveButton => 'Save';

  @override
  String get settingsMentorSectionLabel => 'MENTOR PERSONA';

  @override
  String get settingsMentorIntroQuote =>
      '\"Choose a tone. The AI will give all its answers in this voice.\"';

  @override
  String get settingsMentorPersonaCalmName => 'Calm Coach';

  @override
  String get settingsMentorPersonaToughName => 'Tough Coach';

  @override
  String get settingsMentorPersonaStoicName => 'Stoic Sage';

  @override
  String get settingsMentorFooter =>
      'The persona shapes the AI\'s daily phrasing, reflection questions and Z-report summaries. You can change it any time during a chat.';

  @override
  String get settingsProfileAppBarTitle => 'Profile';

  @override
  String get settingsProfileSectionPersonal => 'Personal Information';

  @override
  String get settingsProfileFieldFullName => 'Full Name';

  @override
  String get settingsProfileFieldEmail => 'Email';

  @override
  String get settingsProfileFieldBirthDate => 'Date of Birth';

  @override
  String get settingsProfilePickerPlaceholder => 'Select...';

  @override
  String get settingsProfileFieldGender => 'Gender';

  @override
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileOptionOther => 'Other';

  @override
  String get settingsProfileFieldHeight => 'Height (cm)';

  @override
  String get settingsProfileFieldWeight => 'Weight (kg)';

  @override
  String get settingsProfileFieldBloodType => 'Blood Type';

  @override
  String get settingsProfileFieldChronicDiseases => 'Chronic Conditions';

  @override
  String get settingsProfileChronicDiabetes => 'Diabetes';

  @override
  String get settingsProfileChronicHypertension => 'Hypertension';

  @override
  String get settingsProfileChronicAsthma => 'Asthma';

  @override
  String get settingsProfileChronicHeart => 'Heart';

  @override
  String get settingsProfileChronicThyroid => 'Thyroid';

  @override
  String get settingsProfileFieldAllergies => 'Allergies';

  @override
  String get settingsProfileAllergiesHint => 'Separate with commas';

  @override
  String get settingsProfileSectionGoals => 'Goals';

  @override
  String get settingsProfileGoalDailyCalories => 'Daily Calories';

  @override
  String get settingsProfileGoalDailyWater => 'Daily Water';

  @override
  String get settingsProfileGoalSleep => 'Sleep Goal';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Weekly Exercise';

  @override
  String get settingsProfileGoalMonthlySavings => 'Monthly Savings';

  @override
  String get settingsProfileGoalYearlyReading => 'Yearly Reading';

  @override
  String get settingsProfileUnitHours => 'hours';

  @override
  String get settingsProfileUnitDays => 'days';

  @override
  String get settingsProfileUnitBooks => 'books';

  @override
  String get settingsProfileSectionPreferences => 'Preferences';

  @override
  String get settingsProfileFieldLanguage => 'Language';

  @override
  String get settingsProfileFieldTheme => 'Theme';

  @override
  String get settingsProfileUpdateButton => 'Update Profile';

  @override
  String get settingsProfileUpdatedSnack => 'Profile updated';

  @override
  String get todaySectionDomains => 'TODAY ACROSS DOMAINS';

  @override
  String get todayDomainHealth => 'Health';

  @override
  String get todayDomainFinance => 'Finance';

  @override
  String get todayDomainEducation => 'Education';

  @override
  String get todayDomainLife => 'Life';

  @override
  String get todayDomainVehicle => 'Vehicle';

  @override
  String todayFinanceDailyNet(Object net) {
    return '$net today';
  }

  @override
  String todayEducationTasksPending(Object count) {
    return '$count tasks pending';
  }

  @override
  String todayLifeAlignment(Object score) {
    return 'alignment $score/10';
  }

  @override
  String todayHealthSleepMetric(Object hours, Object minutes) {
    return 'sleep ${hours}h ${minutes}m';
  }

  @override
  String get todayVehicleNoneAdded => 'no vehicle added';

  @override
  String todayVehicleService(Object date) {
    return 'service $date';
  }

  @override
  String get todayGreetingMorning => 'Good morning';

  @override
  String get todayGreetingAfternoon => 'Good afternoon';

  @override
  String get todayGreetingEvening => 'Good evening';

  @override
  String get todayGreetingNight => 'Good night';

  @override
  String todayStreakDays(Object days) {
    return '$days days';
  }

  @override
  String get todaySectionQuickAdd => 'QUICK ADD';

  @override
  String get todayQuickChipWeight => '+ weight';

  @override
  String get todayQuickChipMeal => '+ meal';

  @override
  String get todayQuickChipTransaction => '+ transaction';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ mood';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'JOURNAL';

  @override
  String get todayJournalHint => 'What\'s on your mind today?';

  @override
  String get todayJournalSave => 'Save →';

  @override
  String get todayJournalDefaultTitle => 'Journal';

  @override
  String get todayJournalSavedSnack => 'Journal saved';

  @override
  String get todayZReportTitle => 'Recap your day in 5 minutes';

  @override
  String get todayZReportSubtitle => 'Z-Report · end-of-day debrief';

  @override
  String get todayZReportStart => 'Start';

  @override
  String get todayMonthJanuary => 'January';

  @override
  String get todayMonthFebruary => 'February';

  @override
  String get todayMonthMarch => 'March';

  @override
  String get todayMonthApril => 'April';

  @override
  String get todayMonthMay => 'May';

  @override
  String get todayMonthJune => 'June';

  @override
  String get todayMonthJuly => 'July';

  @override
  String get todayMonthAugust => 'August';

  @override
  String get todayMonthSeptember => 'September';

  @override
  String get todayMonthOctober => 'October';

  @override
  String get todayMonthNovember => 'November';

  @override
  String get todayMonthDecember => 'December';

  @override
  String get todayWeekdayMonday => 'Monday';

  @override
  String get todayWeekdayTuesday => 'Tuesday';

  @override
  String get todayWeekdayWednesday => 'Wednesday';

  @override
  String get todayWeekdayThursday => 'Thursday';

  @override
  String get todayWeekdayFriday => 'Friday';

  @override
  String get todayWeekdaySaturday => 'Saturday';

  @override
  String get todayWeekdaySunday => 'Sunday';

  @override
  String get todayWeekdayShortMon => 'Mon';

  @override
  String get todayWeekdayShortTue => 'Tue';

  @override
  String get todayWeekdayShortWed => 'Wed';

  @override
  String get todayWeekdayShortThu => 'Thu';

  @override
  String get todayWeekdayShortFri => 'Fri';

  @override
  String get todayWeekdayShortSat => 'Sat';

  @override
  String get todayWeekdayShortSun => 'Sun';

  @override
  String get todayTabToday => 'Today';

  @override
  String get todayTabAreas => 'Areas';

  @override
  String get todayTabInsights => 'Insights';

  @override
  String get todayTabMe => 'Me';

  @override
  String get todayHowComputedHeader => 'HOW IT\'S CALCULATED';

  @override
  String get todaySleepTitle => 'Sleep';

  @override
  String get todaySleepManualEntryHeader => 'MANUAL SLEEP ENTRY';

  @override
  String get todaySleepBedtime => 'Bedtime';

  @override
  String get todaySleepWaketime => 'Wake time';

  @override
  String get todaySleepSol => 'Sleep onset (SOL)';

  @override
  String get todaySleepWaso => 'Night awakenings (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count min';
  }

  @override
  String get todaySleepSave => 'Save sleep data';

  @override
  String get todaySaved => 'Saved';

  @override
  String get todaySectionLast7Days => 'LAST 7 DAYS';

  @override
  String get todayStressTitle => 'Stress';

  @override
  String get todayStressFactorBreakdownHeader => 'FACTOR BREAKDOWN';

  @override
  String get todayStressManualInputsHeader => 'MANUAL INPUTS (OPTIONAL)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'Resting HR (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Save stress score';

  @override
  String get todayStressFactorDefaultSuffix => ' (default)';

  @override
  String get todayDietTitle => 'Nutrition';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '$kcal kcal left';
  }

  @override
  String get todayDietCustomFoodHeader => 'ADD CUSTOM FOOD';

  @override
  String get todayDietFoodNameHint => 'Food name';

  @override
  String get todayAddButton => 'Add';

  @override
  String get todayHydrationTitle => 'Hydration';

  @override
  String get todaySectionQuickAddShort => 'QUICK ADD';

  @override
  String get todayHydrationCustomMlHint => 'Custom ml';

  @override
  String get todayHydrationTodaysLogHeader => 'TODAY\'S LOG';

  @override
  String todayHydrationRecordCount(Object count) {
    return '$count records';
  }

  @override
  String get todayHydrationEmpty => 'No records yet.';

  @override
  String get todayMedsTitle => 'Medication & Supplements';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total Taken';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count remaining';
  }

  @override
  String get todayMedsGroupMeds => 'MEDICATIONS';

  @override
  String get todayMedsGroupSupplements => 'SUPPLEMENTS';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'MISSED TODAY ($count)';
  }

  @override
  String get todayMedsTaken => 'Taken';

  @override
  String get todayMedsTapToTake => 'Tap to take';

  @override
  String get todayMoodTitle => 'Mood tracking';

  @override
  String get todayMoodEnergyLevel => 'Energy level';

  @override
  String get todayMoodAnxietyLevel => 'Anxiety level';

  @override
  String get todayMoodEmotionsHeader => 'EMOTIONS';

  @override
  String get todayMoodStressTriggersHeader => 'STRESS TRIGGERS';

  @override
  String get todayMoodGratitudeHeader => 'WHAT ARE YOU GRATEFUL FOR TODAY?';

  @override
  String get todayMoodGratitudeHint => 'Your gratitude note...';

  @override
  String get todayMoodJournalNoteHeader => 'JOURNAL NOTE';

  @override
  String get todayMoodJournalNoteHint => 'How was your day...';

  @override
  String get todayMoodSelectorHeader => 'HOW ARE YOU FEELING TODAY?';

  @override
  String get todayMoodLabelVeryBad => 'Very Bad';

  @override
  String get todayMoodLabelBad => 'Bad';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'Good';

  @override
  String get todayMoodLabelVeryGood => 'Very Good';

  @override
  String get todayMoodSavedSnack => 'Your mood has been saved';

  @override
  String get todaySaveButton => 'Save';

  @override
  String get todayCardioTitle => 'Cardio';

  @override
  String get todayCardioCustomMinutesHint => 'Custom minutes';

  @override
  String get todaySaveButtonAlt => 'Save';

  @override
  String get todayWorkoutTitle => 'Workout';

  @override
  String get todayWorkoutRestDay => 'Rest day — no workout.';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return '$done/$total sets completed';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Set $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count reps';
  }

  @override
  String get todayStretchTitle => 'Stretching & Mobility';

  @override
  String get todayLifestyleTitle => 'Lifestyle Journal';

  @override
  String get todayLifestyleCaffeine => 'Caffeine';

  @override
  String get todayLifestyleCaffeineSub => 'cups today';

  @override
  String get todayLifestyleAlcohol => 'Alcohol';

  @override
  String get todayLifestyleAlcoholSub => 'units today';

  @override
  String get todayLifestyleScreenTime => 'Screen Time';

  @override
  String get todayLifestyleOutdoorTime => 'Time Outdoors';

  @override
  String get todayLifestyleSocial => 'Social Interaction';

  @override
  String get todayLifestyleSocialSub => 'meaningful connections';

  @override
  String get todayLifestyleStressLevel => 'Stress Level';

  @override
  String get todayLifestyleStressCalm => 'Calm';

  @override
  String get todayLifestyleStressMax => 'Max';

  @override
  String get todayLifestyleNotes => 'Notes';

  @override
  String get todayLifestyleNotesHint => 'Anything notable today...';

  @override
  String get todayLifestyleSave => 'Save journal';

  @override
  String get todayLifestyleSavedSnack => 'Lifestyle journal saved';

  @override
  String get todayAiParseTimeout =>
      'The AI service timed out. Please try again.';

  @override
  String authResetLinkSent(Object email) {
    return 'Reset link sent to $email';
  }

  @override
  String authResetFailed(Object error) {
    return 'Could not send reset: $error';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Value ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Education · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · limit exceeded';
  }

  @override
  String lifeDashboardGoalsStreak(Object habitCount, Object streak) {
    return '$habitCount goals active · $streak-day streak';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total completed today';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return '$weeks weeks left';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Priority $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Are you sure you want to delete the goal \"$title\"?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · cycle $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$total cycles · heartbeat 64 → 58 bpm';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"At your current pace — i.e. quarterly DCA, 38% savings — you\'re free at $age.\"';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'in $years years · 4% safe withdrawal rate';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return '$title program started';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Life · $title';
  }

  @override
  String lifeVisionReadQuote(Object count) {
    return '\"You wrote it in December 2025 and read it 3 times in the last 4 months. $count paragraphs are still unchanged.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'TODAY\'S ENTRIES ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, Object count) {
    return '$value $unit • $count records';
  }

  @override
  String logEditRecordsCount(Object count) {
    return '$count records';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Value: $value $unit';
  }

  @override
  String onboardingItemsCount(Object count) {
    return '$count items';
  }

  @override
  String onboardingSetupFailedRetry(Object error) {
    return 'Setup failed: $error. Try again.';
  }

  @override
  String onboardingSetupFailed(Object error) {
    return 'Setup failed: $error';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days days';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return 'Your \"$programName\" journey is complete. You checked off $completed/$total days ($consistency% consistency)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · you missed $missedDays days';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Week $week is done and you checked off almost every day ($days/7). You\'re settling into the rhythm of \"$program\" — don\'t forget how hard the thing you skipped this week used to feel. Last week it may have seemed far off; now it\'s becoming a habit. This pace is wonderful.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'You took the step on $days/7 days in week $week. Body and mind are adapting — you\'re above halfway and that\'s a sustainable rate. What did the days you didn\'t slip have in common? Try to preserve that environment next week.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 for week $week. That\'s not little — it beats zero. Don\'t beat yourself up over the missed days; the reason isn\'t laziness, it\'s a missing trigger or too much difficulty. Shrink one step: e.g. try 3 minutes instead of 10. Start next week.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'Week $week has closed. It didn\'t stick yet, and that\'s okay. Most people fall, get up, and try again at the start. The program isn\'t waiting on you — you can start from day 1 whenever you like. What was missing this week? Fix that and come back to the program.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Every day at $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · $count times in the last 30 days';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ $count routines completed from health data.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" completed for today';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total routines saved';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · from a template or from scratch';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown shown';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '\"$name\" will be deleted. This action cannot be undone.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Reminder $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ \"$name\" updated';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Routine \"$name\" created';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Ends: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Goal: $target · what did you do today?';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count expert designs · pick → customize → use';
  }

  @override
  String templatesCount(Object count) {
    return '$count templates';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count steps';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Template';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count items';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return '\"$title\" customization coming soon';
  }

  @override
  String templatesNoResults(Object query) {
    return 'No results for \"$query\"';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '\"Email and password are required.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"The password does not meet the security requirements.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"Check your email — confirm your account.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"The email or password doesn\'t match. Want to try again?\"';

  @override
  String get authForgotPasswordTitle => 'Reset password';

  @override
  String get authForgotPasswordBody =>
      'A reset link will be sent to your email address.';

  @override
  String get authEmailHint => 'Email';

  @override
  String get authCancel => 'Cancel';

  @override
  String get authSend => 'Send';

  @override
  String get authErrorValidEmailRequired => '\"A valid email is required.\"';

  @override
  String get authWelcomeTitle => 'Welcome to\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '\"Your data is yours.\"';

  @override
  String get authEmailLabel => 'EMAIL';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'PASSWORD';

  @override
  String get authForgotPasswordLink => 'Forgot my password';

  @override
  String get authPasswordMinHint => 'at least 8 characters';

  @override
  String get authErrorLabel => 'ERROR';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authContinueWithApple => 'Continue with Apple';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authLegalPrefix => 'By continuing, you accept the ';

  @override
  String get authTermsOfUse => 'Terms of Use';

  @override
  String get authLegalAnd => ' and ';

  @override
  String get authPrivacyPolicy => 'Privacy Policy';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Sign in';

  @override
  String get authSignUpTab => 'Sign up';

  @override
  String get routinesDeleteConfirmTitle => 'Delete routine?';

  @override
  String get routinesDeleteCancel => 'Cancel';

  @override
  String get routinesDeleteConfirmButton => 'Delete';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ \"$name\" completed today';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" deleted';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" completed';
  }

  @override
  String get routineReminderChannelName => 'Routine reminders';

  @override
  String get routineReminderChannelDesc => 'Daily reminders for your routines';

  @override
  String get routineReminderBodyCalm =>
      'A gentle nudge: your routine is waiting — whenever you\'re ready.';

  @override
  String get routineReminderBodyTough =>
      'No excuses. Knock out today\'s routine — now.';

  @override
  String get routineReminderBodyStoic =>
      'What is within your control: this routine. Tend to it.';

  @override
  String get routineReminderActionDone => 'Done';

  @override
  String get educationInsightsHeaderLabel => 'INSIGHTS';

  @override
  String educationInsightsLoadError(Object error) {
    return 'Error: $error';
  }

  @override
  String get educationTaskTitleRequiredSnack => 'Title required';

  @override
  String get educationTaskTitleLabel => 'Title';

  @override
  String get educationTaskPickDateButton => 'Pick';

  @override
  String get educationTaskPriorityLabel => 'Priority';

  @override
  String get educationTaskTrackerNone => 'None';

  @override
  String get logEditTopBarLabel => 'Log · Edit';

  @override
  String get logEditTitle => 'Daily Check-in';

  @override
  String get logEditSearchHint => 'Search category';

  @override
  String get logEditNoValueYet => 'No value yet';

  @override
  String get logEditNoRecordsYet => 'No records yet';

  @override
  String get logEditSaveButton => 'Save';

  @override
  String get logEditCancelButton => 'Cancel';

  @override
  String get logEditTextLabel => 'Text';

  @override
  String get lifeMilestoneCancelButton => 'Cancel';

  @override
  String get lifeMilestoneAddButton => 'Add';

  @override
  String get healthBodyLastMeasurementMeta =>
      'LAST MEASUREMENT · THIS MORNING 07:14';

  @override
  String get healthVitalsLastUpdatedMeta => 'LAST UPDATE · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Value';

  @override
  String get healthBloodworkSaveButton => 'Save';

  @override
  String get financeBudgetMonthHeader => 'THIS MONTH · APRIL';

  @override
  String get financeSubsRoleTagFinance => 'FINANCE';

  @override
  String get financeSubsSectionActive => 'ACTIVE · 5';

  @override
  String get financeSubsSectionUnused => 'UNUSED · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Life Setup';

  @override
  String get onboardingFlowSkip => 'Skip';

  @override
  String get onboardingFlowNext => 'Next';

  @override
  String get onboardingFlowBuilding => 'Building...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Who Do You Want to Be?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Describe the person you\'re striving to become.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'e.g. A disciplined, financially independent creator who lives on their own terms.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'IDENTITY TAGS';

  @override
  String get onboardingFlowLifeDomainTitle => 'Life Priorities';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Rate how important each area is in your life (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Health';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finance';

  @override
  String get onboardingFlowLifeDomainEducation => 'Education';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Relationships';

  @override
  String get onboardingFlowLifeDomainMindset => 'Mindset';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Freedom';

  @override
  String get onboardingFlowLifeVisionTitle => 'Long-Term Vision';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Add goals across different time horizons.';

  @override
  String get onboardingFlowLifeAddGoal => 'Add Goal';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Horizon';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Title';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Measurable Target';

  @override
  String get onboardingFlowLifeGoalTargetHint => 'e.g. \$100k net worth';

  @override
  String get onboardingFlowCancel => 'Cancel';

  @override
  String get onboardingFlowAdd => 'Add';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Strategic Direction';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'What is guiding your decisions this year?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'PRIMARY FOCUS THIS YEAR';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'e.g. Building financial independence through my startup';

  @override
  String get onboardingFlowLifeChangeLabel => 'WHAT MUST CHANGE';

  @override
  String get onboardingFlowLifeChangeHint =>
      'e.g. Stop procrastinating on deep work sessions';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Alignment Rule';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'When should a day count as aligned with your goals?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Complete at least 1 critical task';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Log 3+ productive hours';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Follow my daily routine';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Custom rule';

  @override
  String get onboardingFlowLifeFinishButton => 'Finish Life Setup';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Education Setup';

  @override
  String get onboardingFlowEducationFocusTitle => 'Current Focus';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'What is your primary education or career goal right now?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSITY';

  @override
  String get onboardingFlowEducationFocusExam => 'EXAM';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'CAREER SWITCH';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'SKILL BUILDING';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'Interest Tags';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Weekly Target';

  @override
  String get onboardingFlowEducationItemsTitle => 'Study Topics';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Add the courses, books, or projects you\'re currently working on.';

  @override
  String get onboardingFlowEducationAddItem => 'Add Topic';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'e.g. Calculus 101, Python Bootcamp';

  @override
  String get onboardingFlowEducationAvailabilityTitle => 'Weekly Availability';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'Which days are you available to study?';

  @override
  String get onboardingFlowDayMonday => 'Monday';

  @override
  String get onboardingFlowDayTuesday => 'Tuesday';

  @override
  String get onboardingFlowDayWednesday => 'Wednesday';

  @override
  String get onboardingFlowDayThursday => 'Thursday';

  @override
  String get onboardingFlowDayFriday => 'Friday';

  @override
  String get onboardingFlowDaySaturday => 'Saturday';

  @override
  String get onboardingFlowDaySunday => 'Sunday';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Schedule Builder';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'We\'ve split your weekly minutes evenly. Adjust if needed.';

  @override
  String get onboardingFlowEducationScheduleEmpty => 'No schedule created yet.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Review & Create';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Your learning environment is ready.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Focus';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Active Topics';

  @override
  String get onboardingFlowEducationFinishButton => 'Finish Setup';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Current Value (\$)';

  @override
  String get templatesLibraryTitle => 'Template Library';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Templates · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Routine from scratch';

  @override
  String get templatesReadyHeading => 'Ready-Made Templates';

  @override
  String get templatesRecommendCta =>
      'Not sure where to start? Let me suggest a science-backed starting point.';

  @override
  String get templatesSearchHint => 'Search templates...';

  @override
  String get templatesDomainAll => 'All';

  @override
  String get templatesNoMatch => 'No matching templates';

  @override
  String get templatesNotFoundTitle => 'Template not found';

  @override
  String get templatesNotFoundHeading => 'This template doesn\'t exist';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'DESCRIPTION';

  @override
  String get templatesSectionWhy => 'WHY THIS?';

  @override
  String get templatesSectionContents => 'CONTENTS';

  @override
  String get templatesSectionEvidence => 'SCIENTIFIC BASIS';

  @override
  String get templatesUseCta => 'Use This Template';

  @override
  String get templatesCustomizeFirst => 'Customize first';

  @override
  String get templatesStartStepByStep => 'Start step by step';

  @override
  String templatesSaveFailed(Object error) {
    return 'Could not save routine: $error';
  }

  @override
  String templatesAddedToList(Object title) {
    return '✓ \"$title\" added to your routine list';
  }

  @override
  String get templatesPlayerTitle => 'Step by step';

  @override
  String get templatesNoSteps => 'This template has no steps';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'STEP $number';
  }

  @override
  String get templatesBack => 'Back';

  @override
  String get templatesFinishAddRoutine => 'Finish and add to routine';

  @override
  String get templatesNextStep => 'Next step';

  @override
  String templatesAddFailed(Object error) {
    return 'Could not add: $error';
  }

  @override
  String get templatesUniversalTitle => 'Library';

  @override
  String get templatesUniversalSearchHint =>
      'Search templates, panels, protocols…';

  @override
  String get templatesUniversalEmptyCategory => 'No content in this category';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesArchive => 'Archive';

  @override
  String get categoriesEmptyTitle => 'No categories yet';

  @override
  String get categoriesEmptyMessage =>
      'Add your first category to get started.';

  @override
  String get categoriesSearchHint => 'Search categories';

  @override
  String get categoriesNoMatchTitle => 'No match';

  @override
  String get categoriesNoMatchMessage => 'Try a different search.';

  @override
  String get categoriesInactive => 'Inactive';

  @override
  String get categoriesBuiltIn => 'Built-in';

  @override
  String get categoriesUnarchived => 'Category unarchived';

  @override
  String get categoriesArchived => 'Category archived';

  @override
  String get categoriesActionFailed => 'Action failed';

  @override
  String get categoriesLoadFailedTitle => 'Couldn\'t load categories';

  @override
  String get categoriesTryAgain => 'Please try again.';

  @override
  String get categoriesNewCategory => 'New Category';

  @override
  String get categoriesFieldTitle => 'Title';

  @override
  String get categoriesFieldType => 'Type';

  @override
  String get categoriesTypeBoolean => 'Boolean (done / not done)';

  @override
  String get categoriesTypeNumeric => 'Numeric (kg, min, ₺, count)';

  @override
  String get categoriesTypeText => 'Text';

  @override
  String get categoriesTypeScale => 'Scale (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Unit';

  @override
  String get categoriesFieldMin => 'Min';

  @override
  String get categoriesFieldMax => 'Max';

  @override
  String get categoriesFieldColor => 'Color';

  @override
  String get categoriesFieldIcon => 'Icon';

  @override
  String get categoriesCancel => 'Cancel';

  @override
  String get categoriesCreate => 'Create';

  @override
  String get categoriesNameRequired => 'Name is required';

  @override
  String get categoriesNameTaken => 'Name is already in use';

  @override
  String get categoriesCreated => 'Category created';

  @override
  String get categoriesCreateFailed => 'Couldn\'t create category';

  @override
  String get categoriesTypeShortBoolean => 'Boolean';

  @override
  String get categoriesTypeShortScale => 'Scale';

  @override
  String get categoriesTypeShortNumeric => 'Numeric';

  @override
  String get categoriesDetailFallback => 'Category';

  @override
  String get categoriesNotFound => 'Category not found';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Category · $title';
  }

  @override
  String get categoriesSectionDetails => 'Details';

  @override
  String get categoriesActive => 'Active';

  @override
  String get categoriesSave => 'Save';

  @override
  String get categoriesSectionLogs => 'Log Entries';

  @override
  String get categoriesNoEntries => 'No entries yet.';

  @override
  String get categoriesSectionPlans => 'Plans';

  @override
  String get categoriesAddPlan => 'Add plan';

  @override
  String get categoriesNoPlans => 'No plans yet.';

  @override
  String get categoriesYes => 'Yes';

  @override
  String get categoriesNo => 'No';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Source: $source';
  }

  @override
  String get categoriesFilterAll => 'All';

  @override
  String get categoriesCadenceDaily => 'Daily';

  @override
  String get categoriesCadenceWeekly => 'Weekly';

  @override
  String get categoriesCadenceMonthly => 'Monthly';

  @override
  String get categoriesCadenceYearly => 'Yearly';

  @override
  String get categoriesFilterWithNotes => 'With notes';

  @override
  String get categoriesFilterRecent => 'Recent';

  @override
  String get categoriesFilter7d => '7d';

  @override
  String get categoriesFilter30d => '30d';

  @override
  String get categoriesFilter90d => '90d';

  @override
  String get categoriesSummaryCount => 'Entries';

  @override
  String get categoriesSummaryTotal => 'Total';

  @override
  String get categoriesSummaryAvg => 'Avg.';

  @override
  String get categoriesNewEntry => 'New Entry';

  @override
  String get categoriesEditEntry => 'Edit Entry';

  @override
  String get categoriesPickDate => 'Pick date';

  @override
  String get categoriesCompleted => 'Completed';

  @override
  String get categoriesFieldNote => 'Note';

  @override
  String get categoriesFieldSource => 'Source';

  @override
  String get categoriesDeleteConfirmTitle => 'Delete category?';

  @override
  String get categoriesDeleteConfirmBody =>
      'All entries under this category will be deleted.';

  @override
  String get categoriesDelete => 'Delete';

  @override
  String get categoriesNewPlan => 'New Plan';

  @override
  String get categoriesEditPlan => 'Edit Plan';

  @override
  String get categoriesFieldCadence => 'Frequency';

  @override
  String get categoriesFieldDetailOptional => 'Details (optional)';

  @override
  String get categoriesDeletePlanTitle => 'Delete plan?';

  @override
  String get categoriesDeletePlanBody =>
      'This plan will be permanently deleted.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'STEP $step OF $total';
  }

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingInitialize => 'Initialize LifeOS';

  @override
  String get onboardingOptionalSuffix => '(optional)';

  @override
  String get onboardingStepActorTitle => 'The Actor';

  @override
  String get onboardingStepActorSubtitle =>
      'Your biometrics are the baseline for every metric LifeOS computes.';

  @override
  String get onboardingGenderLabel => 'GENDER';

  @override
  String get onboardingGenderMale => 'Male';

  @override
  String get onboardingGenderFemale => 'Female';

  @override
  String get onboardingAgeLabel => 'Age';

  @override
  String get onboardingUnitYears => 'years';

  @override
  String get onboardingHeightLabel => 'Height';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'Weight';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'The Engine';

  @override
  String get onboardingStepEngineSubtitle =>
      'Active conditions, medications, and supplements — used to keep AI advice safe and tailored.';

  @override
  String get onboardingConditionsLabel => 'Medical conditions';

  @override
  String get onboardingConditionsHint => 'e.g. asthma, hypertension';

  @override
  String get onboardingMedicationsLabel => 'Active medications';

  @override
  String get onboardingMedicationNamePlaceholder => 'Medication name';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dose (e.g. 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'Frequency (e.g. 1×/day)';

  @override
  String get onboardingSupplementsLabel => 'Supplements';

  @override
  String get onboardingSupplementNamePlaceholder => 'Supplement name';

  @override
  String get onboardingSupplementDosePlaceholder => 'Dose (e.g. 1000 IU)';

  @override
  String get onboardingSupplementFreqPlaceholder => 'Frequency (e.g. daily)';

  @override
  String get onboardingAllergiesLabel => 'Allergies';

  @override
  String get onboardingAllergiesHint => 'e.g. peanuts, penicillin';

  @override
  String get onboardingStepMotionTitle => 'The Motion';

  @override
  String get onboardingStepMotionSubtitle =>
      'Set your activity baseline and the days you reliably train.';

  @override
  String get onboardingActivityLevelLabel => 'ACTIVITY LEVEL';

  @override
  String get onboardingActivitySedentary => 'Sedentary';

  @override
  String get onboardingActivitySedentaryDesc => 'Desk work, mostly seated.';

  @override
  String get onboardingActivityLight => 'Lightly active';

  @override
  String get onboardingActivityLightDesc => '1–3 light sessions/week.';

  @override
  String get onboardingActivityModerate => 'Moderately active';

  @override
  String get onboardingActivityModerateDesc => '3–5 moderate sessions/week.';

  @override
  String get onboardingActivityVery => 'Very active';

  @override
  String get onboardingActivityVeryDesc => '6+ intense sessions/week.';

  @override
  String get onboardingActivitySuper => 'Super active';

  @override
  String get onboardingActivitySuperDesc => 'Athlete / physical job.';

  @override
  String get onboardingWorkoutDaysLabel => 'WORKOUT DAYS';

  @override
  String get onboardingDayMon => 'M';

  @override
  String get onboardingDayTue => 'T';

  @override
  String get onboardingDayWed => 'W';

  @override
  String get onboardingDayThu => 'T';

  @override
  String get onboardingDayFri => 'F';

  @override
  String get onboardingDaySat => 'S';

  @override
  String get onboardingDaySun => 'S';

  @override
  String get onboardingStepRechargeTitle => 'The Recharge';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Quality sleep is the foundation of every other metric.';

  @override
  String get onboardingSleepTargetLabel => 'Target sleep duration';

  @override
  String get onboardingUnitHours => 'hrs';

  @override
  String get onboardingScheduleLabel => 'SCHEDULE';

  @override
  String get onboardingBedtimeLabel => 'Bedtime';

  @override
  String get onboardingWakeUpLabel => 'Wake up';

  @override
  String get onboardingStepNorthStarTitle => 'The North Star';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Pick your direction. We will compute the rest.';

  @override
  String get onboardingGoalLose => 'Lose';

  @override
  String get onboardingGoalLoseDesc =>
      'Sustained caloric deficit while preserving lean mass.';

  @override
  String get onboardingGoalMaintain => 'Maintain';

  @override
  String get onboardingGoalMaintainDesc =>
      'Steady weight, focus on performance and recovery.';

  @override
  String get onboardingGoalGain => 'Gain';

  @override
  String get onboardingGoalGainDesc => 'Surplus aimed at muscle hypertrophy.';

  @override
  String get onboardingDailyFuelLabel => 'YOUR DAILY FUEL';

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
  String get resetPasswordTitle => 'Set a new password';

  @override
  String get resetPasswordBody => 'Enter a new password for your account.';

  @override
  String get resetPasswordSubmit => 'Update password';

  @override
  String get resetPasswordSuccess => 'Your password has been updated.';

  @override
  String get resetPasswordFailed =>
      'Could not update the password. Please try again.';

  @override
  String get onb2HeroTitle => 'The only AI that sees your whole life.';

  @override
  String get onb2HeroQuote => 'Nothing leaves your device.';

  @override
  String get onb2Proof1T => 'Encrypted';

  @override
  String get onb2Proof1D =>
      'Locked on device with SQLCipher. Cloud is optional.';

  @override
  String get onb2Proof2T => 'No account';

  @override
  String get onb2Proof2D => 'No email. Full use from the first second.';

  @override
  String get onb2Proof3T => 'On-device AI';

  @override
  String get onb2Proof3D => 'Gemma runs on your phone — no server.';

  @override
  String get onb2Disclaimer =>
      'LifeOS is not a medical app; it does not diagnose or treat. Patterns shown are correlations, not causation.';

  @override
  String get onb2DisclaimerAck => 'Got it';

  @override
  String get onb2Start => 'Get started';

  @override
  String get onb2IntentTitle => 'What do you most want to improve right now?';

  @override
  String get onb2IntentSub =>
      'Pick one — your twin starts here. You can always change it later.';

  @override
  String get onb2IntentSleep => 'Better sleep';

  @override
  String get onb2IntentSleepD => 'Rhythm + rest';

  @override
  String get onb2IntentEnergy => 'More energy';

  @override
  String get onb2IntentEnergyD => 'Movement + nutrition';

  @override
  String get onb2IntentMoney => 'Money control';

  @override
  String get onb2IntentMoneyD => 'Budget + savings';

  @override
  String get onb2IntentFocus => 'Focus & learning';

  @override
  String get onb2IntentFocusD => 'Deep work';

  @override
  String get onb2IntentHabit => 'Habit consistency';

  @override
  String get onb2IntentHabitD => 'Routine + streak';

  @override
  String get onb2IntentBalance => 'Overall balance';

  @override
  String get onb2IntentBalanceD => 'A bit of everything';

  @override
  String get onb2SkipForNow => 'Skip for now';

  @override
  String get onb2Continue => 'Continue';

  @override
  String get onb2ContextTitle => 'A few light questions.';

  @override
  String get onb2ContextSub =>
      'Heavy stuff (meds, biometrics) comes later — when you first use that feature.';

  @override
  String get onb2BedtimeQ => 'When do you usually go to bed?';

  @override
  String get onb2BedBefore22 => 'Before 22:00';

  @override
  String get onb2BedAfter01 => 'After 01:00';

  @override
  String get onb2WakeQ => 'Wake-up goal?';

  @override
  String get onb2WakeVariable => 'varies';

  @override
  String get onb2SleepTargetLabel => 'Target sleep';

  @override
  String get onb2SkipStep => 'Skip';

  @override
  String get onb2TwinForming => 'Your twin is forming.';

  @override
  String get onb2TwinFormingSub => 'Weaving a real start from your choices.';

  @override
  String get onb2SeedRoutineSub => '3 steps · daily';

  @override
  String get onb2SeedTrackingT => 'Tracking is ready';

  @override
  String get onb2SeedTrackingD => 'Quick add + manual or HealthKit';

  @override
  String get onb2SeedInsightT => 'First insight goal';

  @override
  String get onb2SeedInsightD => 'Your first pattern with 5 days of data';

  @override
  String get onb2Ready => 'Ready';

  @override
  String get onb2RoutineSleep => 'Evening wind-down';

  @override
  String get onb2RoutineEnergy => 'Morning energy routine';

  @override
  String get onb2RoutineMoney => 'Evening spend log';

  @override
  String get onb2RoutineFocus => 'Deep focus block';

  @override
  String get onb2RoutineHabit => 'Daily anchor routine';

  @override
  String get onb2RoutineBalance => 'Evening balance routine';

  @override
  String get onb2FirstTouchTitle => 'One tap for today.';

  @override
  String get onb2FirstTouchSub =>
      'Log your water — this is where your twin starts learning.';

  @override
  String get onb2WaterCup => 'A glass of water';

  @override
  String get onb2WaterHint => 'Fill as you drink · goal 2.5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'Your first log landed. Your twin started learning — it\'ll show your first pattern with 5 days of data.';

  @override
  String get onb2DoLater => 'I\'ll do it later';

  @override
  String get onb2NotifTitle => 'Want a reminder for your evening routine?';

  @override
  String get onb2NotifSub =>
      'In your mentor\'s voice, at most 1 a day. Turn it off any time.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifPreviewBody =>
      '\"Evening wind-down is coming up. Ready to close the day?\"';

  @override
  String get onb2NotifFootnote =>
      'No spam. One gentle nudge, only at your routine\'s time.';

  @override
  String get onb2NotifDecline => 'Not now';

  @override
  String get onb2NotifAccept => 'Remind me';

  @override
  String get onb2PaywallTitle => 'Want your twin to go deeper?';

  @override
  String get onb2PaywallSub =>
      'Start unlimited with Free. Pro unlocks deeper analysis.';

  @override
  String get onb2FreeFeatures =>
      '5 domains · quick add · weekly digest · 5 active routines';

  @override
  String get onb2ProFeatures =>
      'Unlimited routines · on-device AI · cross-domain correlations · HealthKit · monthly digest · encrypted sync';

  @override
  String get onb2ContinueFree => 'Continue with Free';

  @override
  String get onb2TryPro => 'Try Pro';

  @override
  String get todayNowKickerRoutine => 'NOW · ROUTINE';

  @override
  String get todayNowKickerBreak => 'NOW · TAKE A BREATH';

  @override
  String get todayNowKickerEvening => 'NOW · END OF DAY';

  @override
  String get todayNowMoodSub => 'midday check-in · 10 seconds';

  @override
  String get todayNowEveningTitle => 'Tell your day in 5 minutes.';

  @override
  String get todayNowEveningSub => 'Z-Report · voice or text';

  @override
  String get todayNowStartZ => 'Start Z-Report';

  @override
  String get todayNowTomorrow => 'Tomorrow';

  @override
  String get todayNowComplete => 'Complete';

  @override
  String get todayNowSnooze => 'Later';

  @override
  String get todayNowAllDone => 'All done for today — just watch the pulse.';

  @override
  String get todayNowTodayTag => 'today';

  @override
  String get todaySectionPulse => 'Domain pulse';

  @override
  String get todayArchiveRow => 'Archive — past days';

  @override
  String get pw2Hero => 'Let your twin go deeper.';

  @override
  String get pw2HeroSub =>
      'Start unlimited with Free. Pro unlocks cross-domain correlations and daily on-device analysis.';

  @override
  String get pw2TableTitle => 'Honest comparison';

  @override
  String get pw2RowDomains => '5-domain basic tracking';

  @override
  String get pw2RowQuickAdd => 'Quick add';

  @override
  String get pw2RowWeekly => 'Weekly digest';

  @override
  String get pw2RowRoutines => 'Active routines';

  @override
  String get pw2RowAiJournal => 'On-device AI journal analysis';

  @override
  String get pw2RowCross => 'Cross-domain correlations';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Monthly digest';

  @override
  String get pw2RowVoiceZ => 'Voice Z-Report';

  @override
  String get pw2RowAnalytics => 'Advanced analytics';

  @override
  String get pw2RowSync => 'Encrypted cloud sync + backup';

  @override
  String get pw2RowExport => 'Data export';

  @override
  String get pw2TrialTitle => '14-day trial · what happens when';

  @override
  String get pw2TrialNoSurprise => 'No surprises. Dates are clear.';

  @override
  String get pw2TrialN1T => 'Today · full access';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · all Pro features';
  }

  @override
  String get pw2TrialN2T => 'Day 12 · reminder';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · \'billing in 2 days\' notice';
  }

  @override
  String get pw2TrialN3T => 'Day 14 · billing starts';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · the store charges unless you cancel';
  }

  @override
  String get pw2TrialCta => 'Try 14 days free';

  @override
  String get pw2GoPro => 'Go Pro';

  @override
  String get pw2GoPlus => 'Go Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mo · renews automatically · cancel anytime';
  }

  @override
  String get pw2NoTrialNote =>
      'No trial on this product — but Free is always full and unlimited. Try it first if you like.';

  @override
  String get pw2StoreFailMsg =>
      'Couldn\'t reach the store. Prices didn\'t load — check your connection.';

  @override
  String get pw2CtaWaitsPrice => 'activates once the price loads';

  @override
  String get pw2FreeWorks =>
      'Free always works in full, forever — even if prices fail to load.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get twinStateEmpty =>
      'We\'re just meeting. I\'ll sharpen as you feed me.';

  @override
  String get twinStateSparse => 'I\'m taking shape — a few more days.';

  @override
  String get twinStateRich => 'I know you well now. Anything you want to ask?';

  @override
  String get twinStateInsight => 'Two of your threads just touched.';

  @override
  String get twinStateDormant =>
      'I\'m here, I\'ll wait. Come back when you\'re ready.';

  @override
  String get twinStateReturn => 'Welcome back. Right where we left off.';

  @override
  String get twinLabel => 'YOUR TWIN';

  @override
  String get healthConnectTitle => 'Connect your health data';

  @override
  String healthConnectBody(String source) {
    return 'Pull steps, sleep, heart rate and workouts from $source automatically. Your data stays encrypted on your device.';
  }

  @override
  String get healthConnectCta => 'Connect';

  @override
  String get healthConnectConnected => 'Connected';

  @override
  String get healthConnectSyncNow => 'Sync now';

  @override
  String get healthConnectSyncing => 'Syncing…';

  @override
  String healthConnectStepsToday(String steps) {
    return '$steps steps today';
  }

  @override
  String get healthConnectDenied =>
      'Permission needed — enable health access in Settings.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Auto-completed from your health data';
}
