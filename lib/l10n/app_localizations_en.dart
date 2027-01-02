// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'Privacy notice';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Some permissions were turned off for your safety.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'We couldn\'t finish turning off some permissions, so we stopped retrying.';

  @override
  String get pendingWithdrawalBannerOk => 'OK';

  @override
  String get pendingWithdrawalBannerReopen => 'Turn permissions back on';

  @override
  String get bloodCatalogRangeTitle => 'About these ranges';

  @override
  String get bloodCatalogRangeBody =>
      'These are catalog ranges, not ranges from your laboratory report. Check the units and reference interval on your own report.';

  @override
  String get bloodCatalogReviewTitle => 'Review your results';

  @override
  String get bloodCatalogReviewBody =>
      'A value inside or outside these ranges cannot, by itself, diagnose or rule out a condition. Discuss your results with a qualified clinician.';

  @override
  String get bloodCatalogUrgentNotice =>
      'This screen does not assess emergencies. For urgent symptoms, seek urgent medical care.';

  @override
  String get lifeGratitudeGuidance =>
      'You can leave lines empty. Save when you are ready.';

  @override
  String get lifeBreathingGuidance =>
      'Choose a rhythm and follow the timer. You can pause at any time.';

  @override
  String get settingsMentorSampleLabel => 'EXAMPLE STYLE';

  @override
  String get settingsMentorCalmSample1 =>
      'Choose one small step that feels manageable today.';

  @override
  String get settingsMentorCalmSample2 =>
      'You can adjust your plan without abandoning it.';

  @override
  String get settingsMentorToughSample1 =>
      'Choose your next action and decide when you will do it.';

  @override
  String get settingsMentorToughSample2 =>
      'Make the plan specific: what, when and where?';

  @override
  String get settingsMentorStoicSample1 =>
      'Focus on what you can influence today.';

  @override
  String get settingsMentorStoicSample2 =>
      'Return to the next step within your control.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'No notes saved in this category yet.';

  @override
  String get settingsMemoryEmpty =>
      'No saved notes yet. Add a note above to remember a preference or detail.';

  @override
  String get settingsMemoryExamples =>
      'Example: “I prefer morning workouts” or “I study best in a quiet room”.';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Added $date';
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
    return 'SLEEP METRICS — HOW COMPUTED\n\n1) Time In Bed (TIB)\n   = Wake Time − Bed Time\n   = $wakeTime − $bedTime\n   = $tibMinutes min  (${tibHours}h)\n\n2) Total Sleep Time (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  (${tstHours}h)\n\n3) Sleep Efficiency (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\nDefinitions\n  SOL  = Sleep Onset Latency (time to fall asleep)\n  WASO = Wake After Sleep Onset (awake time during night)\n\nRef: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — try the start of the day';

  @override
  String get routinesSuggestMindRationale =>
      'Try a quiet time that fits your morning.';

  @override
  String get routinesSuggestSleepHeadline => '22:00 — one hour before bedtime';

  @override
  String get routinesSuggestSleepRationale =>
      'Choose a consistent time before bed that suits you.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — late afternoon';

  @override
  String get routinesSuggestMovementRationale =>
      'Try this time and adjust it to your schedule.';

  @override
  String get routinesSuggestNutritionHeadline =>
      '08:00 — pair it with breakfast';

  @override
  String get routinesSuggestNutritionRationale =>
      'Use breakfast as a reminder for your routine.';

  @override
  String get routinesSuggestFocusHeadline => '09:30 — a morning focus block';

  @override
  String get routinesSuggestFocusRationale =>
      'Reserve a focus block that works for your day.';

  @override
  String get rutinStringsRoutinesTitle => 'My routines';

  @override
  String get rutinStringsRoutineScreenTitle => 'Routine';

  @override
  String get rutinStringsRoutinesTodayLabel => 'Today';

  @override
  String get rutinStringsRoutinesTodayCaption => 'routines completed';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => 'No routines for today';

  @override
  String get rutinStringsRoutineDoneToday => 'Done today';

  @override
  String get rutinStringsRoutineWaitingToday => 'Waiting today';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return 'last 7 days $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'Complete today';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return 'Complete $name today';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'Completed';

  @override
  String get rutinStringsRoutinesInsightsLink => 'Routine insights';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'No routines yet';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'You have no saved routines. They will be listed here once they exist.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'routines';

  @override
  String get rutinStringsInsightsTitle => 'Routine insights';

  @override
  String get rutinStringsInsightsConsistency => 'Consistency';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      'last 30 days, average per routine';

  @override
  String get rutinStringsInsightsStatActive => 'Active routines';

  @override
  String get rutinStringsInsightsStatLast30 => 'Last 30 days';

  @override
  String get rutinStringsInsightsStatTotal => 'Total';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return 'Your most completed routine in the last 30 days: $name ($_temp0).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'Your strongest weekday: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'By area';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completions',
      one: '$count completion',
    );
    return '$_temp0 · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'Health data';

  @override
  String get rutinStringsRoutineStreakCaption => 'day streak';

  @override
  String get rutinStringsRoutineLongest => 'Longest';

  @override
  String get rutinStringsRoutineStrength => 'Habit strength';

  @override
  String get rutinStringsRoutineLast30 => 'Last 30 days';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n d';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'A grace day was used; the streak continues.';

  @override
  String get rutinStringsRoutineTodayTitle => 'Today';

  @override
  String get rutinStringsRoutineDetailsTitle => 'Details';

  @override
  String get rutinStringsRoutineKvArea => 'Area';

  @override
  String get rutinStringsRoutineKvFrequency => 'Frequency';

  @override
  String get rutinStringsRoutineKvStreakType => 'Streak type';

  @override
  String get rutinStringsRoutineKvCritical => 'Important';

  @override
  String get rutinStringsRoutineKvReminder => 'Reminder';

  @override
  String get rutinStringsRoutineKvTracking => 'Tracking';

  @override
  String get rutinStringsRoutineKvIdentity => 'Identity statement';

  @override
  String get rutinStringsRoutineKvTemplate => 'Template source';

  @override
  String get rutinStringsRoutineYes => 'Yes';

  @override
  String get rutinStringsHeatmapTitle => 'Last 12 weeks';

  @override
  String get rutinStringsHeatmapLegendDone => 'Done';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'Skipped';

  @override
  String get rutinStringsHeatmapLegendNone => 'No record';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done days',
      one: '$done day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped skipped',
      one: '$skipped skipped',
    );
    return 'In the last 12 weeks: $_temp0 done, $_temp1.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'done';

  @override
  String get rutinStringsHeatmapStateSkipped => 'skipped';

  @override
  String get rutinStringsHeatmapStateNone => 'no record';

  @override
  String get rutinStringsWeeklyTitle => 'Weekly completion';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'Days done per week: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total days',
      one: '$total day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: '$best days',
      one: '$best day',
    );
    return '$_temp0 done in 12 weeks. Best week: $_temp1.';
  }

  @override
  String get rutinStringsWeeklyEmpty => 'No completed days in this period.';

  @override
  String get rutinStringsRoutineNotesTitle => 'Notes';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'Sunday 20:00 — weekly review';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Set aside a weekly time to review your finances.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Try 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Pick a regular time that fits your day.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Consider a weekly review';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Try a weekly schedule and adjust it as needed.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — a morning focus window';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Choose a study time that suits your schedule.';

  @override
  String get financeMerchantLabel => 'Merchant';

  @override
  String get lifeJournalTemplatesSub => 'Gratitude, Stoic, Morning Pages';

  @override
  String get brainInsightsRecordedData => 'RECORDED DATA';

  @override
  String get nightThemeSystem => 'System';

  @override
  String get nightThemeLight => 'Light';

  @override
  String get nightThemeDark => 'Dark';

  @override
  String get nightThemeHelp => 'System follows your device appearance.';

  @override
  String get ageGateTitle => 'Before we begin';

  @override
  String get ageGateIntro =>
      'Tell us your birth year and month. We only keep the outcome of this check, never your birth date.';

  @override
  String get ageGateYearLabel => 'Birth year';

  @override
  String get ageGateMonthLabel => 'Birth month';

  @override
  String get ageGateContinue => 'Continue';

  @override
  String get ageGateLockedTitle => 'LifeOS isn\'t available for you';

  @override
  String get ageGateLockedBody =>
      'Thank you for being straightforward. LifeOS is made for adults, so we can\'t open the app for you. Nothing on this device has been deleted, and you can export your data at any time.';

  @override
  String get ageGateExportData => 'Export my data';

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
  String get vehicle => 'Vehicle';

  @override
  String get today => 'Today';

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
  String get retry => 'Retry';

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
  String get restoreCompleted =>
      'Restore requested. Access appears after purchase verification. If nothing changes, check the account used in your store.';

  @override
  String get subscriptionActivated => 'Your subscription is now active.';

  @override
  String get addVehicle => 'Add Vehicle';

  @override
  String get invalidNumber => 'Please enter a valid number';

  @override
  String get biologicalAge => 'Biological Age';

  @override
  String get brainTopBarLabel => 'Brain';

  @override
  String get brainCrossPatternsHero => 'Cross patterns.';

  @override
  String get appFailureDetailsLabel => 'Details';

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
      'No patterns yet. Analysis needs at least 14 days of overlapping data, for example mood and sleep on the same days. A pattern is not guaranteed, even when there is enough data.';

  @override
  String get brainInsightsEmptyCta => 'Start with a template';

  @override
  String get brainInsightActionCta => 'Turn this into a routine';

  @override
  String brainInsightsSummary(int total, int strong) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total relationships',
      one: '$total relationship',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strong,
      locale: localeName,
      other: '$strong strong signals',
      one: '$strong strong signal',
    );
    return 'I caught $_temp0 — $_temp1. Which one do you want to look at?';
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
  String get brainNoStrongInFilter => 'No strong patterns in this filter.';

  @override
  String get brainCorrelationFootnote =>
      'Patterns are correlations. Strength ≥ 0.85 strong · 0.60–0.85 possible · at least 14 shared days. They don\'t imply causation — they\'re signals that move together.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'As \"$a\" rises, \"$b\" tends to rise too.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'As \"$a\" rises, \"$b\" tends to fall.';
  }

  @override
  String get brainVerdictStrong => 'strong';

  @override
  String get brainVerdictCandidate => 'possible';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n shared days',
      one: '$n shared day',
    );
    return 'Measured over $_temp0 (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Window: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Correlation, not causation — a signal worth watching, not a diagnosis.';

  @override
  String get brainInsightConfHigh => 'High confidence';

  @override
  String get brainInsightConfMedium => 'Medium confidence';

  @override
  String get brainInsightConfLow => 'Low confidence';

  @override
  String get brainInsightConfUncertain => 'Uncertain';

  @override
  String get periodSummaryTitle => 'Period summary';

  @override
  String get periodSummaryComputedNote =>
      'Calculated on this device from your records.';

  @override
  String get periodSummaryWeek => 'This week';

  @override
  String get periodSummaryMonth => 'This month';

  @override
  String get periodSummaryWeekSoFar =>
      'This week so far, compared with the same part of last week.';

  @override
  String get periodSummaryMonthSoFar =>
      'This month so far, compared with the same part of last month.';

  @override
  String get periodSummaryEmpty =>
      'No records in this area for this period yet.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'on $count days',
      one: 'on 1 day',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'Average $mean (lowest $min, highest $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'One value: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries marked as did not happen, counted as 0',
      one: '1 entry marked as did not happen, counted as 0',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => 'No records this period';

  @override
  String periodSummaryPrevious(String records) {
    return 'Previous period: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'No records in the previous period, so no comparison.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'Average change: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'Average unchanged';

  @override
  String get periodSummaryMeanTooLittle =>
      'Too few values to compare averages.';

  @override
  String get periodSummaryMeanNotComparable =>
      'Averages could not be compared.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return 'Sources: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more records not listed',
      one: '1 more record not listed',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'did not happen';

  @override
  String get periodSummaryHiddenNote =>
      'Areas whose category is turned off in memory settings are not shown here.';

  @override
  String get periodSummaryNearZero => 'almost 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return '$_temp0 of data';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return 'Not enough data ($_temp0) — no relationship claimed';
  }

  @override
  String get brainInsightConfNotCausationShort => 'A relationship, not a cause';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'After a day with higher \"$a\", \"$b\" tends to be higher the next day.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'After a day with higher \"$a\", \"$b\" tends to be lower the next day.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return '95% range for r: $low to $high.';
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
    return 'Higher \"$a\" days (n=$highDays): \"$b\" averaged $highMean · lower days (n=$lowDays): $lowMean.';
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
    return 'After higher \"$a\" days (n=$highDays): next-day \"$b\" averaged $highMean · after lower days (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'After a day with higher \"$a\", \"$b\" tends to be higher $_temp0 later.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'After a day with higher \"$a\", \"$b\" tends to be lower $_temp0 later.';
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
      other: '$days days',
      one: '$days day',
    );
    return 'After higher \"$a\" days (n=$highDays): \"$b\" $_temp0 later averaged $highMean · after lower days (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": not enough shared days yet — more needed: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS is locked';

  @override
  String get appLockSubtitle => 'Unlock to continue.';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get appLockReason => 'Unlock LifeOS to see your data';

  @override
  String get appLockUnavailable =>
      'Set up Face ID, Touch ID, fingerprint or a device passcode to use App lock.';

  @override
  String get appLockSettingTitle => 'App lock';

  @override
  String get appLockSettingSub =>
      'Ask for Face ID, fingerprint or your device passcode when LifeOS opens.';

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
  String get yourDataHero => 'Local logging. Manual entries work offline.';

  @override
  String get yourDataWhereTitle => 'WHERE IT LIVES';

  @override
  String get yourDataWhereBody =>
      'LifeOS keeps records on this device. If you enable cloud sync, supported measurement records are also sent to your account. Storage protection depends on the platform and storage type.';

  @override
  String get yourDataAiTitle => 'WHAT THE AI SEES';

  @override
  String get yourDataAiBody =>
      'Online AI receives only the text shown in a separate approval for each request, including a local reference date when needed. The approval names the provider and model. Your saved history, photos and audio are not automatically attached. Manual logging works offline without AI.';

  @override
  String get yourDataSyncTitle => 'WHAT SYNCS — ONLY IF YOU TURN IT ON';

  @override
  String get yourDataSyncBody =>
      'Cloud sync is off until you enable it for a signed-in account. It covers supported measurements and entries; it is not a complete backup of every area. Review the privacy details before enabling sync or external data sources.';

  @override
  String get yourDataProofTitle => 'SEE IT FOR YOURSELF';

  @override
  String get yourDataProofBody =>
      'Manual logging and available local insights work offline. Optional online AI needs a connection, an available service and your approval of the exact text for each request. Cloud sync is a separate choice; manual entry remains available when AI is unavailable.';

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
  String get todayCaptureVoiceStart => 'Speak your day';

  @override
  String get todayCaptureVoiceStop => 'Stop and insert the text';

  @override
  String get todayCaptureVoiceUnavailable =>
      'Voice input isn\'t available on this device or language. You can type instead.';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '$count entry',
    );
    return '$_temp0 saved';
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
  String get captureSheetEdit => 'Fix value';

  @override
  String get captureSheetEditInvalid =>
      'This value doesn\'t fit this entry type.';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '$count entry',
    );
    return 'Add $_temp0';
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
  String get captureTypeBill => 'Bill';

  @override
  String get captureTypeAppointment => 'Appointment';

  @override
  String get captureTypeWarranty => 'Warranty';

  @override
  String get captureTypeReceipt => 'Receipt';

  @override
  String get captureSheetDateNeeded => 'date needed';

  @override
  String get captureTwinTitle => 'Looks like a duplicate';

  @override
  String get captureTwinBody =>
      'You already saved something very similar. Add it again anyway?';

  @override
  String get captureTwinAdd => 'Add anyway';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count already saved — skipped';
  }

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
  String get brainInsightHideWrong => 'Wrong · hide';

  @override
  String get brainMiniChartInsufficient => 'insufficient data';

  @override
  String get brainAskFieldHint => 'Ask your brain a question…';

  @override
  String get brainAnswerNeedsModel =>
      'AI is unavailable. Your saved data and local patterns remain available.';

  @override
  String get brainAnswerRoleTag => 'BRAIN';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cells',
      one: '$count cell',
    );
    return 'Based on $_temp0 — only your data.';
  }

  @override
  String get brainSettingsTopBar => 'Brain Settings';

  @override
  String get brainSettingsSubtitle =>
      'Manage Brain availability, local storage and privacy choices.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVACY';

  @override
  String get brainSettingsPreparing => 'Preparing…';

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
  String get brainSettingsReportDesc =>
      'See something the AI got wrong or inappropriate? Flag it — your report stays private on this device.';

  @override
  String get aiReportTitle => 'Report an AI response';

  @override
  String get aiReportSubtitle =>
      'Flag an inaccurate or inappropriate AI output. Your report is saved on this device; you can also email it to support yourself.';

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
  String get aiReportSubmit => 'Save report';

  @override
  String get aiReportSaved => 'Thanks — your report is saved on this device.';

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
  String get brainSettingsDisclaimerPlain =>
      'Your brain stays on this device; online AI receives only the text you approve for each request. Suggestions are informational; they are not medical or investment advice.';

  @override
  String get brainSettingsDisclaimer =>
      'Brain suggestions use the information available in the app. They are for information only, not diagnostic or investment advice.';

  @override
  String get brainSettingsPrivacyCard =>
      'Brain records are stored on this device. Storage status is shown here, including a warning if records are temporary. Optional online AI sends only the text you approve for each request; cloud sync and external data sources are separate choices.';

  @override
  String get brainStorageFallbackWarning =>
      'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.';

  @override
  String get brainSettingsModelLabel => 'Model';

  @override
  String get brainSettingsTierLabel => 'Tier';

  @override
  String get brainSettingsStatusLabel => 'Status';

  @override
  String get brainSettingsStatusLoaded => 'Loaded';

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
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count knowledge cells',
      one: '$count knowledge cell',
    );
    return 'Your brain has $_temp0.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'Couldn\'t load the model. Check available device memory. New downloads need a network connection, download consent, and a verified Hugging Face credential. You can try again.';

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
      'The information you provide stays ON YOUR DEVICE and builds your personal brain. It is not attached to online AI requests automatically — optional AI sends only the text you approve each time. Share as much as you like; it\'s all optional.';

  @override
  String get privacyHook3 =>
      'Optional online AI needs a connection and your approval of the exact text for each request. The approval names the provider and model. Manual entries work without AI.';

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
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '$count piece',
    );
    return 'Your brain was built with $_temp0 of information.';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '$count piece',
    );
    return 'Your brain was built with $_temp0 of information. It\'s now ready to read your days from your data alone.';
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
  String get brainZReportMicFailed =>
      'The microphone couldn\'t be started — recording did not begin and nothing was captured. Check the mic permission, or just type your day below.';

  @override
  String get brainZReportMicDenied =>
      'Microphone access was denied, so recording did not start. To allow it, open Settings, go to this app\'s permissions and turn on Microphone — or just type your day below.';

  @override
  String get brainZReportMicOpenSettings => 'Open settings';

  @override
  String get brainZReportPhotoPrompt =>
      'Describe what food and drink you see in this photo, with rough portion sizes. Answer in one short sentence. If you are not sure, say so instead of guessing.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Some photos could not be analysed and were left out. Check the text above before processing.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Your photos were not analysed: photo analysis isn\'t available right now. They were not added to today\'s report.';

  @override
  String get brainZReportAbsentValue => 'didn\'t happen';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => 'Process your day into the brain';

  @override
  String get brainZReportSubtitle =>
      'In the evening, describe your day in a few sentences — the brain learns only from YOUR data, kept on your device. If you use online AI to process it, only the text you approve is sent.';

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
      'Nothing measurable could be extracted from this report yet.';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count measurements were',
      one: '$count measurement was',
    );
    return '$_temp0 processed into the brain. Your day is now part of your cross-domain patterns.';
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
      'Suggestions are for information only; not diagnostic or investment advice.';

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
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value days',
      one: '$value day',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleChange => 'change';

  @override
  String get brainCycleTodaysPhase => 'TODAY\'S PHASE';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'Latest test · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'values';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'reference $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'This value';

  @override
  String get saglikDetayStringsConsultTag => 'Talk to a doctor';

  @override
  String get saglikDetayStringsRecoveryToday => 'Recovery · today';

  @override
  String get saglikDetayStringsFactors => 'Factors';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'Recovery appears here once sleep, HRV or heart-rate data is available.';

  @override
  String get saglikDetayStringsStressDailyEmpty => 'No stress entries yet.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'Analysis · latest';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf performance · $def nutrition and metabolic';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'insights';

  @override
  String get saglikDetayStringsSeverityAlert => 'Alert';

  @override
  String get saglikDetayStringsSeverityWarning => 'Attention';

  @override
  String get saglikDetayStringsSeverityNudge => 'Suggestion';

  @override
  String get saglikDetayStringsSeverityInfo => 'Info';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'Training';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'Nutrition';

  @override
  String get saglikDetayStringsProgramMedsTab => 'Meds';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'Routine';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'This screen shows your saved program. Changing it by chat is coming soon.';

  @override
  String get saglikDetayStringsProgramActive => 'Active';

  @override
  String get saglikDetayStringsProgramPaused => 'Paused';

  @override
  String get brainCycleEdit => 'Edit';

  @override
  String get brainCycleLengthRow => 'Cycle length';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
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
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'Start again — your best was $_temp0 💪';
  }

  @override
  String get brainStreakOneDay => '1 day';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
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
  String get brainMetricCalories => 'Calories';

  @override
  String get brainMetricAnxiety => 'Anxiety';

  @override
  String get brainMetricHeight => 'Height';

  @override
  String get brainMetricSpending => 'Spending';

  @override
  String get mcpApproveUnnamed =>
      'Some records are not shared: it is not certain that you entered them yourself, or the app has no name for them in your language.';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Review';

  @override
  String get educationAddTaskTemplateChip => 'Add task / template';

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
  String get educationHubWeeklyPlanningSub => 'Weekly study targets by course';

  @override
  String get educationHubWeeklyReviewTitle => 'Weekly review';

  @override
  String get educationHubWeeklyReviewSub =>
      'Compare recorded study time with your weekly plan';

  @override
  String get educationHubRoutineTemplatesTitle => 'Routine templates';

  @override
  String get educationHubRoutineTemplatesSub => 'Morning study blocks';

  @override
  String get educationHubHistoryTitle => 'History';

  @override
  String get educationHubHistorySub => 'Recorded study history';

  @override
  String get educationHeroThisWeek => 'THIS WEEK';

  @override
  String get educationHeroStudyLabel => 'studied';

  @override
  String get educationPomodoroAppBar => 'Education · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '$minutes minute',
    );
    return 'Session $session · $_temp0 left.';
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
  String get educationPomodoroTodaySessions => 'Today’s study records';

  @override
  String get educationPomodoroTodayTotalFocus => 'Study time today';

  @override
  String get educationHistoryAppBar => 'Education · History';

  @override
  String get educationHistoryStudyHistory => 'STUDY HISTORY';

  @override
  String get educationHistorySubtitle => 'Consistency and recent weeks.';

  @override
  String get educationHistoryEmpty =>
      'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.';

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
  String get saglikStringsSleepDetail => 'Sleep details';

  @override
  String get saglikStringsWeek => 'Week';

  @override
  String get saglikStringsMonth => 'Month';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last $days nights',
      one: 'Last night',
    );
    return '$_temp0 · average';
  }

  @override
  String get saglikStringsSleepBest => 'Best';

  @override
  String get saglikStringsSleepShortest => 'Shortest';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last $days nights',
      one: 'Last night',
    );
    return '$_temp0';
  }

  @override
  String get saglikStringsSleepTarget7 => 'target 7 h';

  @override
  String get saglikStringsLastNight => 'Last night';

  @override
  String get saglikStringsSleepTotal => 'Time asleep';

  @override
  String get saglikStringsSleepInBed => 'In bed';

  @override
  String get saglikStringsSleepScore => 'Sleep score';

  @override
  String get saglikStringsSleepScoreHow =>
      'How long you slept and, where it is known, how much of your time in bed you were asleep. Each night counts by itself.';

  @override
  String get saglikStringsSleepAwake => 'Awake';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'Last record · $month/$day';
  }

  @override
  String get saglikStringsSleepEfficiency => 'Efficiency';

  @override
  String get saglikStringsSleepEmpty =>
      'No sleep records yet. You can tell the chat.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'Your average sleep this period is $pct% below your target.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'The average of $nights recorded nights is',
      one: 'The $nights recorded night is',
    );
    return '$_temp0 at or above your target.';
  }

  @override
  String get saglikStringsHourUnit => 'h';

  @override
  String get saglikStringsMinUnit => 'min';

  @override
  String get saglikStringsNoData => 'No data yet.';

  @override
  String get saglikStringsStressFactors => 'Factors';

  @override
  String get saglikStringsStressNoInputsNote =>
      'The score uses data from your device and records only; missing factors count with a default value.';

  @override
  String get saglikStringsMedsTaken => 'Taken';

  @override
  String get saglikStringsMedsPending => 'Pending';

  @override
  String get saglikStringsMedsEmpty =>
      'No medication or supplement plan for today.';

  @override
  String get saglikStringsMealsEmpty => 'No meal plan for today.';

  @override
  String get saglikStringsWaterToday => 'Water · today';

  @override
  String get saglikStringsWaterEmpty => 'No water records for today yet.';

  @override
  String get saglikStringsWaterLogs => 'Today\'s records';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'Goal $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => 'Today is a rest day.';

  @override
  String get saglikStringsProgramToday => 'Today\'s program';

  @override
  String get saglikStringsCardioEmpty => 'No cardio plan for today.';

  @override
  String get saglikStringsStretchEmpty => 'No stretch plan for today.';

  @override
  String get saglikStringsDone => 'Done';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes min worked';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% saved';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Education · Measurement';

  @override
  String get educationTrackerDetailNotFound => 'Measurement not found.';

  @override
  String get educationTrackerDetailCurrentProgress => 'CURRENT PROGRESS';

  @override
  String get educationTrackerDetailThisWeek => 'This week';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '$minutes minute',
    );
    return '$_temp0 behind goal';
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
  String get educationTrackerDetailHealthScore => 'MEASUREMENT HEALTH SCORE';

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
  String get educationAnalyticsAppBar => 'Education · Analytics';

  @override
  String get educationAnalyticsSubtitle => 'Map of your 30 days.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Total hours';

  @override
  String get educationAnalyticsKpiActiveDays => 'Active days';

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
  String get financeAddTransactionTemplateChip => 'Add transaction / template';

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
      'Rules run in order — the first match wins. New transactions are categorised automatically; you can always override the category by hand.';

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
      '\"From now on, transactions matching this rule are categorised automatically as you add them. Existing transactions keep the category they already have.\"';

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
  String get financeNewsSectionMarketSummary => 'MARKET SUMMARY';

  @override
  String get financeNewsHeroTitle => 'Today\'s headlines.';

  @override
  String get financeNewsEmptyState => 'No news.';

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
  String get healthAddRoutineLog => 'Add routine / log';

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
  String get healthHubMedsTitle => 'Medications';

  @override
  String get healthHubMedsSub => 'Track what you take and when';

  @override
  String get healthHubStretchTitle => 'Stretching program';

  @override
  String get healthHubStretchSub => 'Mobility routine, step by step';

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
  String get healthIntegrationsMenu => 'Health integrations';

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
  String get healthReadinessLabel => 'READINESS';

  @override
  String get healthStringsHealthTitle => 'Health';

  @override
  String get healthStringsHealthReadiness => 'Readiness · today';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'Confidence $pct%';
  }

  @override
  String get healthStringsHealthNoScore =>
      'No score yet. It is calculated as data builds up.';

  @override
  String get healthStringsAreaTraining => 'Training';

  @override
  String get healthStringsAreaTrainingSub => 'Sessions and body composition';

  @override
  String get healthStringsAreaNutrition => 'Nutrition';

  @override
  String get healthStringsAreaNutritionSub => 'Meals and macros';

  @override
  String get healthStringsAreaHydration => 'Hydration';

  @override
  String get healthStringsAreaHydrationSub => 'Today\'s water and target';

  @override
  String get healthStringsAreaSleep => 'Sleep';

  @override
  String get healthStringsAreaSleepSub => 'Duration and regularity';

  @override
  String get healthStringsAreaMeds => 'Medications';

  @override
  String get healthStringsAreaMedsSub => 'Today\'s schedule';

  @override
  String get healthStringsAreaBiology => 'Biology and vitals';

  @override
  String get healthStringsAreaBiologySub =>
      'Heart rate, blood pressure, oxygen';

  @override
  String get healthStringsAreaBloodwork => 'Bloodwork';

  @override
  String get healthStringsAreaBloodworkSub => 'Markers and panels';

  @override
  String get healthStringsAreaBody => 'Body measurements';

  @override
  String get healthStringsAreaBodySub => 'Weight, fat, circumferences';

  @override
  String get healthStringsAreaStress => 'Stress and mind';

  @override
  String get healthStringsAreaStressSub => 'Stress level and breathing';

  @override
  String get healthStringsAreaChronic => 'Chronic care';

  @override
  String get healthStringsAreaChronicSub =>
      'Meds, measurements and labs in one place';

  @override
  String get healthStringsAreaTimeline => 'Timeline';

  @override
  String get healthStringsAreaTimelineSub => 'Flow of health events';

  @override
  String get healthStringsAreaHealthAnalytics => 'Health analytics';

  @override
  String get healthStringsAreaHealthAnalyticsSub =>
      'Trends and detailed analysis';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions',
      one: '$n session',
    );
    return '$_temp0';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n active';
  }

  @override
  String get healthStringsLoading => 'Loading';

  @override
  String get healthStringsLoadError => 'Could not load data.';

  @override
  String get healthStringsSeeAll => 'All measurements';

  @override
  String get healthStringsBloodworkLink => 'Bloodwork';

  @override
  String get healthMetricMovement => 'Movement';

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
  String get healthNutrientPanelHeader => 'NUTRIENT PANEL';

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
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes active minutes',
      one: '$minutes active minute',
    );
    return '$_temp0';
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
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total areas have',
      one: '$total area has',
    );
    return '$active of $_temp0 enough data · average confidence $percent%';
  }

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
  String get healthVitalsTopBarLabel => 'Health · Vitals';

  @override
  String get healthVitalSignalsTitle => 'Vital signals.';

  @override
  String get healthBloodworkTopBarLabel => 'Health · Biology · Bloodwork';

  @override
  String get healthAllMarkersTitle => 'All markers.';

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
  String get healthMarkerNotFound => 'Marker not found';

  @override
  String get healthEnterNewValue => 'Enter new value';

  @override
  String get healthReferenceRange => 'Reference range';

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
  String get healthPss10ScreenTitle => 'PSS-10 questionnaire';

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
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'Streak $_temp0';
  }

  @override
  String get healthStringsTrainingSessions => 'Recent sessions';

  @override
  String get healthStringsTrainingEmpty => 'No training yet.';

  @override
  String get healthStringsBodyComposition => 'Body composition';

  @override
  String get healthStringsBodyEmpty => 'No body data yet.';

  @override
  String get healthStringsNutritionToday => 'Today\'s balance';

  @override
  String get healthStringsNutritionEmpty => 'No meals today.';

  @override
  String get healthStringsMeals => 'Meals';

  @override
  String get healthStringsCalories => 'Calories';

  @override
  String get healthStringsProtein => 'Protein';

  @override
  String get healthStringsCarbs => 'Carbs';

  @override
  String get healthStringsFat => 'Fat';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'Target $target kcal';
  }

  @override
  String get healthStringsVitals => 'Vitals';

  @override
  String get healthStringsVitalsEmpty => 'No vitals yet.';

  @override
  String get healthStringsMedsToday => 'Today\'s schedule';

  @override
  String get healthStringsMedsEmpty => 'No medications today.';

  @override
  String get healthStringsTaken => 'Taken';

  @override
  String get healthStringsPending => 'Pending';

  @override
  String get healthStringsSupplementStack => 'Supplement stack';

  @override
  String get healthStringsChronicTitle => 'Chronic care';

  @override
  String get healthStringsChronicIntro =>
      'Your regular medication, measurement and lab tracking in one screen.';

  @override
  String get healthStringsBodyTitle => 'Body measurements';

  @override
  String get healthStringsBodyRecords => 'Records';

  @override
  String get healthStringsBodyNone => 'No measurements yet.';

  @override
  String get healthStringsScoreTitle => 'Health score';

  @override
  String get healthStringsComponents => 'Components';

  @override
  String get healthStringsHowTitle => 'How the score is calculated';

  @override
  String get healthStringsLowConfidence =>
      'Confidence is low; the score rests on partial data.';

  @override
  String get healthStringsPssBody =>
      'You answer PSS-10 in chat: I ask the 10 questions one by one and show the total for your approval at the end. To start, write \"let\'s do PSS-10\" in chat. This is not a diagnosis or medical interpretation.';

  @override
  String get healthStringsPssSafety =>
      'If you feel overwhelmed or unsafe, write in chat and we will show support options. In an emergency call your local emergency number.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes min today';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total tasks',
      one: '$total task',
    );
    return '$completed/$_temp0';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Alignment $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits',
      one: '1 habit',
    );
    return '$_temp0';
  }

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
  String get lifeAddLife => 'Add life';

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
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount goals · average $average · week $week/12',
      one: '1 goal · average $average · week $week/12',
    );
    return '$_temp0';
  }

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
      'Your character traits will appear here once you have enough journal and habit data.';

  @override
  String get lifeOpenCharacterFarm => 'Open character farm';

  @override
  String get lifeVisionEmptyMessage =>
      'You haven\'t written your 10-year vision yet. Describe the future you want for each area of your life here.';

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
  String get lifeBreathingTitle => 'Breathing timer.';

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
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return '$_temp0';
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
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new routines',
      one: '$count new routine',
    );
    return '✓ Day $day completed · $_temp0 added';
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
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return '$_temp0 completed 🎉';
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
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '$count report',
    );
    return '$_temp0';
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
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count data points',
      one: '$count data point',
    );
    return '$_temp0 extracted';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Please enter text or record';

  @override
  String get miscZRaporuProcessing => 'Processing report...';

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
  String get miscPaywallFree => 'Free';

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
  String get miscWeeklyAiRoleTag => 'REFLECTION · AI';

  @override
  String get miscWeeklySectionRetreat => 'WEEKLY REFLECTION';

  @override
  String get miscErrorStateTitle => 'Something went wrong';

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
      'Enable AI features (your queries are processed by an AI service)';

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
  String routinesReminderSuggestion(Object time) {
    return 'You usually log around $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Use';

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
  String get settingsTopBarTitle => 'Settings';

  @override
  String get settingsHeroTitle => 'Me.';

  @override
  String get settingsSectionProfile => 'PROFILE';

  @override
  String get settingsRowIdentityTitle => 'Your identity';

  @override
  String get settingsRowIdentitySub => 'Biometrics, goals, sleep window';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Archived categories';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'See and restore what you archived';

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
  String get settingsRowBrainSettingsSub => 'Privacy + reset the brain';

  @override
  String get settingsRowProgramsTitle => 'Programs';

  @override
  String get settingsRowProgramsSub =>
      'Multi-day programs — 21-day morning reset, etc.';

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
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Signed out on this device. We couldn\'t confirm server session revocation.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'Provider credentials could not be removed. Try signing out again.';

  @override
  String get settingsRowPlansTitle => 'Plans / Upgrade';

  @override
  String get settingsRowPlansSub => 'Free / Premium — store options';

  @override
  String get settingsSectionData => 'DATA';

  @override
  String get settingsRowCategoriesTitle => 'Categories';

  @override
  String get settingsRowCategoriesSub =>
      'Active + archived tracking categories';

  @override
  String get settingsRowTrackersTitle => 'Custom measurements';

  @override
  String get settingsRowTrackersSub =>
      'Track anything with your own daily metrics';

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
  String get settingsSyncDoneSnack =>
      'Sync complete — your data is up to date.';

  @override
  String get settingsSyncHeldSub => 'Some records are on hold — tap to review';

  @override
  String get settingsSyncHeldDialogTitle => 'Records on hold';

  @override
  String get settingsSyncHeldDialogBody =>
      'This device was offline for over 30 days, so some records that are no longer on the server were not uploaded — another device may have deleted them. Re-sync saves a backup on this device first, then loads the full state from the server (the server wins and deleted records stay deleted), and sends your unsent changes again. Changes to records deleted elsewhere are discarded.';

  @override
  String get settingsSyncResyncAction => 'Re-sync';

  @override
  String settingsSyncResyncDone(int requeued, int discarded) {
    String _temp0 = intl.Intl.pluralLogic(
      requeued,
      locale: localeName,
      other: '$requeued changes',
      one: '$requeued change',
    );
    String _temp1 = intl.Intl.pluralLogic(
      discarded,
      locale: localeName,
      other: '$discarded discarded',
      one: '$discarded discarded',
    );
    return 'Re-sync complete: $_temp0 sent again, $_temp1 because the record was deleted elsewhere. A backup stays on this device.';
  }

  @override
  String get syncBackupsTitle => 'Sync backups';

  @override
  String get syncBackupsIntro =>
      'Before each re-sync, unsent changes and held records are saved on this device. Restoring writes them back and sends them again; the backup stays.';

  @override
  String get syncBackupsEmpty =>
      'No backups yet. One appears here the first time you re-sync.';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$when · $_temp0';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count more';
  }

  @override
  String get syncBackupsRestoreAction => 'Restore';

  @override
  String syncBackupsRestored(int restored, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored records',
      one: '$restored record',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped skipped',
      one: '$skipped skipped',
    );
    return '$_temp0 restored, $_temp1 (deleted for good or missing their measurement).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Restoring overwrites the current version of these records on this device and, after sync, on your other devices. Continue?';

  @override
  String get settingsSyncBackupsRowTitle => 'Sync backups';

  @override
  String get settingsSyncBackupsRowSub => 'Records saved before re-syncing';

  @override
  String get settingsSyncQuotaSnack =>
      'Cloud storage is full. New records and longer changes stay only on this device. To make room, permanently delete categories in the Archive Center. Changes from your other devices still arrive.';

  @override
  String get settingsSyncTooLargeSnack =>
      'An entry is too large to be synced. It stays on this device and does not hold up the others.';

  @override
  String get settingsSyncQuotaRowSub =>
      'Cloud storage full: new records stay on this device';

  @override
  String get settingsSyncPausedSub =>
      'Sync is paused on our side. Your data is safe on this device';

  @override
  String get settingsSyncPausedSnack =>
      'Sync is paused on our side for a while. Your data is safe on this device and nothing was lost. It will continue by itself later.';

  @override
  String get syncReviewTitle => 'Changed on two devices';

  @override
  String syncReviewRowSub(int count) {
    return 'To look at: $count';
  }

  @override
  String get syncReviewIntro =>
      'Two of your devices changed the same record, or this device could not read its own version. The version that counts stands first. The other one stays here and goes 30 days after you have seen it.';

  @override
  String get syncReviewClock =>
      'The clocks of the devices decide what is later. If one of them is wrong, the wrong version may count.';

  @override
  String get syncReviewSeenBefore => 'Already seen';

  @override
  String get syncReviewMore =>
      'The two versions also differ in something not shown here, such as the icon, the colour or the rhythm.';

  @override
  String get syncReviewEmpty => 'Nothing to look at.';

  @override
  String get syncReviewCounts => 'This version counts';

  @override
  String get syncReviewOther => 'This version does not count';

  @override
  String get syncReviewThisDevice => 'This device';

  @override
  String get syncReviewOtherDevice => 'Other device';

  @override
  String get syncReviewDeleted => 'Deleted';

  @override
  String get syncReviewSeen => 'I have seen it';

  @override
  String syncReviewDropped(int count) {
    return 'Older versions that are gone because the list was full: $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return 'Saved by a newer version of LifeOS: $count. Update the app to see them.';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return 'Could not be read: $count. They stay on the server; we try again.';
  }

  @override
  String get syncRefusedNotYours =>
      'Records of another account were not shown.';

  @override
  String get syncUpdateAppSnack =>
      'Sync complete. Some records need a newer version of LifeOS: update the app.';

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
  String get settingsRowBackupTitle => 'Backup';

  @override
  String get settingsRowBackupSub => 'Local partial backup';

  @override
  String get settingsRowArchiveTitle => 'Archive';

  @override
  String get settingsRowArchiveSub => 'All monthly reports';

  @override
  String get settingsSectionDiagnostics => 'DIAGNOSTICS';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnostics';

  @override
  String get settingsRowDiagnosticsSub => 'App logs, crash reports';

  @override
  String get settingsRowHealthLogsTitle => 'App logs';

  @override
  String get settingsRowHealthLogsSub => 'Detailed technical log of the app';

  @override
  String get settingsRowPrivacyTitle => 'Privacy';

  @override
  String get settingsRowPrivacySub =>
      'Data controls and optional crash reports';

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
      'Requests online deletion and erases this account\'s data on this device.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Offline-first personal life operating system.';

  @override
  String get settingsDeleteDialogTitle => 'Delete account';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'If you delete your account, this happens:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• The app requests deletion of your online account and synced records on our server. Only after the server confirms the deletion does it erase this account\'s data on this device; the guest area and other accounts on this phone stay. If nobody else has data on the phone, everything on it is erased and the app restarts from setup. If the app cannot check this, it erases only this account\'s data. Files from older app versions that belong to no account stay as long as someone else uses the phone. If the deletion fails or cannot be confirmed, no record on this device is erased (keys you entered yourself for outside data services are removed first); you will see what is still there and can try again.';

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
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'Online account deletion not confirmed';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'The data on this device has been cleared. We couldn’t confirm deletion of your online account and cloud data; they may still exist. Sign in again to request deletion, or contact support using the details in the privacy policy.';

  @override
  String get settingsAccountDeletedSnack =>
      'Your account has been deleted. Signing out...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Could not delete account: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Dismiss';

  @override
  String get settingsDialogConfirmButton => 'OK';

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
  String get settingsMemoryHero => 'What the AI remembers.';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count FACTS',
      one: '$count FACT',
    );
    return '$_temp0 SAVED';
  }

  @override
  String get settingsMemoryComposerHint => 'Add a new fact...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'We couldn’t confirm the save. We haven’t cleared your input.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'We couldn’t confirm the deletion.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'I will save this as you wrote it, without a category.';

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
      'These are your saved notes. You can add or remove them here.';

  @override
  String get settingsMemoryCategoriesTitle => 'What memory may learn';

  @override
  String get settingsMemoryCategoriesSub =>
      'Learned from your confirmed records. Turning a category off removes what was learned from it.';

  @override
  String get settingsMemoryCategoryRelationships => 'Relationships';

  @override
  String get settingsMemoryLearning => 'Learn from my records';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Not answered yet: nothing is learned from it until you turn it on.';

  @override
  String get settingsMemoryReset => 'Reset memory';

  @override
  String get settingsMemoryResetConfirm =>
      'Forget everything memory has stored? Learned patterns won\'t come back on their own.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Learned from your records · removed if those records are deleted';

  @override
  String get mentorNoticeTitle => 'Your mentor';

  @override
  String get mentorNoticeBody =>
      'There is an observation from your records. Open the app and look under “Insights”.';

  @override
  String get settingsMentorNoticeTitle => 'Mentor notice';

  @override
  String get settingsMentorNoticeSub =>
      'A short note when there is an observation from your confirmed records. You read the observation and its source in the app. Nothing is sent when there is nothing to base it on. If you chose “Daily” and have a routine reminder, it arrives inside that reminder instead of separately.';

  @override
  String get settingsMentorNoticeDaily => 'Daily';

  @override
  String get settingsMentorNoticeWeekly => 'Weekly';

  @override
  String get settingsMentorNoticeOff => 'Off';

  @override
  String get mentorAskSectionLabel => 'ASK YOUR RECORDS';

  @override
  String get mentorAskHelper =>
      'Answers come only from records you confirmed, with the source below. Works offline.';

  @override
  String get mentorAskHint => 'e.g. how is my sleep going?';

  @override
  String get mentorAskButton => 'Ask';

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
      other: '$recentDays days',
      one: '$recentDays day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays days',
      one: '$baselineDays day',
    );
    return '$label: $recent on average over the last 7 days ($_temp0), $baseline over the 30 days before ($_temp1).';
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
      other: '$recentDays days',
      one: '$recentDays day',
    );
    return '$label: $recent on average over the last 7 days ($_temp0); nothing earlier to compare.';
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
      other: '$baselineDays days',
      one: '$baselineDays day',
    );
    return '$label: no entries in the last 7 days; $baseline on average over the 30 days before ($_temp0).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: no entries in the last 37 days.';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'Source: $_temp0 of your records. A pattern is not a cause.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'I couldn\'t link this question to your records. You have records for: $list.';
  }

  @override
  String get mentorAnswerNoRecords =>
      'There are no records yet to answer from.';

  @override
  String get peopleSuggestLabel => 'Link to a person card (optional)';

  @override
  String get peopleTitle => 'People';

  @override
  String get peopleSettingsSub => 'Person cards, only on this device';

  @override
  String get peopleIntro =>
      'When you write about someone, you can link them to a card on the confirm screen. Cards stay on this device and are never sent.';

  @override
  String get peopleEmpty => 'No person cards yet.';

  @override
  String get peopleOff =>
      'Relationships are turned off in memory settings, so person cards are hidden and no names are suggested.';

  @override
  String peopleMentionCount(int count) {
    return 'Mentions: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Last: $date';
  }

  @override
  String get peopleDeleteTitle => 'Delete this card?';

  @override
  String get peopleDeleteBody =>
      'The card and its links are removed. Your notes stay.';

  @override
  String get relatedRecordsTitle => 'Related records';

  @override
  String onThisDayTitle(String date) {
    return 'ONE YEAR AGO TODAY · $date';
  }

  @override
  String get onThisDaySource => 'Source: your confirmed records from that day.';

  @override
  String get onThisDayShowFeelings => 'Show how I felt that day';

  @override
  String memoryAddedLine(String sentence) {
    return 'Added to memory: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Undo';

  @override
  String memoryProposalLine(String sentence) {
    return 'Keep in memory? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Keep';

  @override
  String get memoryProposalNo => 'No';

  @override
  String get memoryFactPending => 'Offered, not in memory until you keep it';

  @override
  String get memoryFactUnsupported =>
      'The numbers no longer carry this · not used';

  @override
  String get memoryFactKept =>
      'Learned from your records · in memory, you can erase it here';

  @override
  String get memoryChatKnowsNothing =>
      'I have not learned anything about you yet.';

  @override
  String get memoryChatKnows => 'What I know about you:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'Forget this? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return 'Change “$fact” to “$words”?';
  }

  @override
  String get memoryChatChoose => 'Several things fit. Which one do you mean?';

  @override
  String get memoryChatDone => 'Done. The memory screen shows the change.';

  @override
  String get memoryChatNotFound =>
      'Nothing I know fits these words. Nothing changed.';

  @override
  String get memoryChatFailed => 'That could not be saved. Nothing changed.';

  @override
  String get memoryChatUnchanged => 'All right, nothing changed.';

  @override
  String get memoryChatForget => 'Forget';

  @override
  String get memoryChatChange => 'Change';

  @override
  String get settingsMentorSaveButton => 'Select a style';

  @override
  String get settingsMentorSectionLabel => 'MENTOR PERSONA';

  @override
  String get settingsMentorIntroQuote =>
      'Choose a tone. The examples below show each style.';

  @override
  String get settingsMentorPersonaCalmName => 'Calm Coach';

  @override
  String get settingsMentorPersonaToughName => 'Tough Coach';

  @override
  String get settingsMentorPersonaStoicName => 'Stoic Sage';

  @override
  String get settingsMentorFooter =>
      'Tap a style to select it. You can change your selection here.';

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
  String get settingsProfileFieldGender => 'Gender';

  @override
  String get settingsProfileFieldHeight => 'Height (cm)';

  @override
  String get settingsProfileFieldWeight => 'Weight (kg)';

  @override
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileGenderOther => 'Other';

  @override
  String get settingsProfileFieldBloodType => 'Blood Type';

  @override
  String get settingsProfileFieldChronicDiseases => 'Chronic Conditions';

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
  String get todayDomainFinance => 'Finance';

  @override
  String get todayDomainEducation => 'Education';

  @override
  String get todayDomainLife => 'Life';

  @override
  String get todayDomainVehicle => 'Vehicle';

  @override
  String get todayGreetingMorning => 'Good morning';

  @override
  String get todayGreetingAfternoon => 'Good afternoon';

  @override
  String get todayGreetingEvening => 'Good evening';

  @override
  String get todayGreetingNight => 'Good night';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return '$_temp0';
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
  String get todayTabAreas => 'Discover';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas',
      one: '$count area',
    );
    return '$_temp0';
  }

  @override
  String get discoverAskInChat => 'Ask in chat';

  @override
  String get discoverNotMedical => 'This is not medical advice.';

  @override
  String get discoverNotInvestment => 'Not investment advice.';

  @override
  String get discoverLensesTitle => 'Discover lenses';

  @override
  String get discoverLensEducationWorkTitle => 'Education & Work';

  @override
  String get discoverLensLifeQuestion => 'Goals, routines, important dates';

  @override
  String get discoverLensFinanceQuestion =>
      'Where is your money going over the next 30 days?';

  @override
  String get discoverLensHealthQuestion =>
      'Only the health signals you turn on';

  @override
  String get discoverLensEducationWorkQuestion =>
      'Your focus and learning plan';

  @override
  String get discoverLensAssetsQuestion =>
      'Warranties, policies and maintenance';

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
  String get todayHydrationGoalTitle => 'Daily water goal';

  @override
  String get todayHydrationTitle => 'Hydration';

  @override
  String get todaySectionQuickAddShort => 'QUICK ADD';

  @override
  String get todayHydrationCustomMlHint => 'Custom ml';

  @override
  String get todayHydrationTodaysLogHeader => 'TODAY\'S LOG';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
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
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total sets',
      one: '$total set',
    );
    return '$done/$_temp0 completed';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Set $number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reps',
      one: '$count rep',
    );
    return '$_temp0';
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
  String authResetLinkSent(Object email) {
    return 'If an account uses $email, a reset link is on its way.';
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
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '$habitCount habits active · $streak-day logging streak',
      one: '1 habit active · $streak-day logging streak',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total completed today';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '$weeks week',
    );
    return '$_temp0 left';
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
    return 'Cycle $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"At your current pace — i.e. quarterly DCA, 38% savings — you\'re free at $age.\"';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '$years year',
    );
    return 'in $_temp0 · 4% safe withdrawal rate';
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
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragraphs are',
      one: '$count paragraph is',
    );
    return '\"You wrote it in December 2025 and read it 3 times in the last 4 months. $_temp0 still unchanged.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'TODAY\'S ENTRIES ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$value $unit • $_temp0';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$_temp0';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Value: $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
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
      other: '$total days',
      one: '$total day',
    );
    return 'Your \"$programName\" journey is complete. You checked off $completed/$_temp0 ($consistency% consistency)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays days',
      one: '$missedDays day',
    );
    return ' · you missed $_temp0';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Week $week is done and you checked off almost every day ($days/7). You\'re settling into the rhythm of \"$program\" — don\'t forget how hard this used to feel. Last week it may have seemed far off; now it\'s becoming a habit. This pace is wonderful.';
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
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '$count time',
    );
    return '$name · $_temp0 in the last 30 days';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '$count routine',
    );
    return '✓ $_temp0 completed from health data.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" completed for today';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total routines',
      one: '$total routine',
    );
    return '$_temp0 saved';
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
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expert designs',
      one: '$count expert design',
    );
    return '$_temp0 · pick → customize → use';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count templates',
      one: '$count template',
    );
    return '$_temp0';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '$count step',
    );
    return '$_temp0';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Template';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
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
  String get authPasswordRuleMinLength => 'At least 8 characters';

  @override
  String get authPasswordRuleUppercase => 'At least 1 uppercase letter';

  @override
  String get authPasswordRuleLowercase => 'At least 1 lowercase letter';

  @override
  String get authPasswordRuleDigit => 'At least 1 digit';

  @override
  String get authPasswordRuleSpecial =>
      'At least 1 special character (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'An account may already exist for this email. Try signing in or resetting your password.';

  @override
  String get authErrorLabel => 'ERROR';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authSignIn => 'Sign in';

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
  String get routineReminderTitle => 'Time for a routine';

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
  String get authErrorOffline =>
      'You\'re offline. Check your connection and try again.';

  @override
  String get authErrorRateLimited =>
      'Too many attempts in a short time. To protect accounts we pause new tries for a few minutes. Check the address and password, then try again; a mail that was asked for may take up to an hour.';

  @override
  String get authErrorRateLimitedMail =>
      'Too many mails were asked for in a short time. To protect accounts we pause new requests for a while. Check your inbox and spam folder; you can ask for a new mail later, at the latest in an hour.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Confirm your email before signing in.';

  @override
  String get authErrorRecoveryExpired =>
      'This reset link has expired or was already used. Request a new link.';

  @override
  String get authErrorSessionExpired =>
      'Your session has expired. Sign in again.';

  @override
  String get authErrorSessionEnded =>
      'You were signed out. Your records are still on this phone. Sign in to the same account to see them.';

  @override
  String get authErrorSessionChanged =>
      'Your session changed. Open a new reset link to continue.';

  @override
  String get authErrorUnavailable =>
      'We couldn\'t complete this request. Try again.';

  @override
  String get authErrorCaptchaFailed =>
      'The security check didn\'t pass. Try again.';

  @override
  String get authCaptchaLabel => 'Security check';

  @override
  String get authCheckEmailTitle => 'Check your email';

  @override
  String authCheckEmailBody(Object email) {
    return 'If $email can be used for a new account, a confirmation link is on its way. Open it to finish setting up your account. Already have an account with this address? Sign in or reset your password.';
  }

  @override
  String get authCheckEmailResend => 'Resend email';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get authCheckEmailResent =>
      'If this address can receive a link, it is on its way.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Confirm $email first: open the link in the mail we sent. If it did not come or has expired, ask for a new one below.';
  }

  @override
  String get authCheckEmailChange => 'Use a different address';

  @override
  String get authLinkWorking => 'Opening your link…';

  @override
  String get authLinkSwitchTitle => 'Switch accounts?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'You\'re signed in as $email. This link signs in the account it was sent to and signs you out on this phone. Only open it if you asked for this email.';
  }

  @override
  String get authLinkSwitchConfirm => 'Open the link';

  @override
  String get authLinkConfirmedTitle => 'Email confirmed';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'You\'re signed in as $email.';
  }

  @override
  String get authLinkFailedTitle => 'This link didn\'t work';

  @override
  String get authLinkExpired =>
      'It has expired or was already used. If your email is already confirmed, just sign in. Otherwise, send yourself a new email.';

  @override
  String get authLinkDamaged =>
      'It is incomplete, damaged or not from LifeOS. Open it straight from our email, or send yourself a new one.';

  @override
  String get authLinkSendConfirmation => 'Send a new confirmation email';

  @override
  String get authLinkSendReset => 'Send a new reset email';

  @override
  String authLinkSent(Object email) {
    return 'If $email has an account that needs it, a new email is on its way.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'Account sign-in isn\'t available in this version. Your data stays on this phone.';

  @override
  String get onb2HeroTitle => 'An AI that sees your whole life.';

  @override
  String get onb2HeroTitleNoAi => 'Your whole life, in one place.';

  @override
  String get onb2HeroQuote => 'Local logging. Manual entries work offline.';

  @override
  String get onb2Proof1T => 'Local records';

  @override
  String get onb2Proof1D =>
      'Keep daily records on your device. Cloud sync is optional.';

  @override
  String get onb2Proof2T => 'No account';

  @override
  String get onb2Proof2D => 'No email. Full use from the first second.';

  @override
  String get onb2Proof3T => 'AI with your approval';

  @override
  String get onb2Proof3D =>
      'When online AI is available, review the exact text and named provider before sending.';

  @override
  String get onb2Disclaimer =>
      'LifeOS is not a medical app; it does not diagnose or treat. Patterns shown are correlations, not causation.';

  @override
  String get onb2DisclaimerAck => 'Got it';

  @override
  String get onb2Start => 'Get started';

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
      'LifeOS looks for relationships in the data you choose to log. This is an illustrative example, not a prediction; finding a pattern depends on sufficient overlapping data and is not guaranteed.';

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
  String get onb2SeedTrackingD => 'Quick add and manual entries';

  @override
  String get onb2SeedInsightT => 'First insight goal';

  @override
  String get onb2SeedInsightD => 'Your first pattern with 14 days of data';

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
      'Your selected amount is saved when you tap Continue.';

  @override
  String get onb2WaterRecorded =>
      'This amount has been recorded. Continuing won\'t add it again.';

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
  String get onb2NotifFootnote =>
      'No spam. One gentle nudge, only at your routine\'s time.';

  @override
  String get privacyHookPermissionMicro =>
      'Reminders are scheduled on your device — nothing about them leaves it.';

  @override
  String get onb2NotifDecline => 'Not now';

  @override
  String get onb2NotifAccept => 'Remind me';

  @override
  String get onb2PaywallTitle => 'One app for all three?';

  @override
  String get onb2PaywallSub =>
      'Health, money and learning in one place. Start with Free and explore Premium options.';

  @override
  String get onb2FreeFeatures =>
      '5 domains · quick add · weekly digest · 5 active routines';

  @override
  String get onb2ProFeatures =>
      'More routines · optional online AI when available, with per-request text approval · cross-domain patterns · monthly summaries';

  @override
  String get onb2ProFeaturesNoAi =>
      'More routines · cross-domain patterns · monthly summaries';

  @override
  String get onb2ContinueFree => 'Continue with Free';

  @override
  String get onb2TryPro => 'Explore Premium';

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
  String get pw2Hero => 'Health, money and learning — one twin.';

  @override
  String get pw2HeroSub =>
      'The free tier remains available. Premium adds analysis and connection features.';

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
  String get pw2RowTrackers => 'Custom measurements';

  @override
  String get pw2RowAiJournal =>
      'Optional online AI journal analysis, when available';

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
  String get pw2TrialN2T => 'Day 12 · still free';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 2 days left — cancel any time in the store';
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
  String get pw2OfferConfirmationNote =>
      'Before you confirm, the store shows the price, billing terms and any offer available to you.';

  @override
  String get pw2GoPro => 'Go Premium';

  @override
  String get pw2AlreadyPremium => 'You\'re already Premium';

  @override
  String get pw2CheckingAccount => 'Checking the purchases of this account…';

  @override
  String get pw2CheckFailed =>
      'The purchases of this account could not be checked, so a right you hold may not show here yet. Check your connection and try again.';

  @override
  String get restoreRefusedOtherAccount =>
      'This purchase belongs to another LifeOS account. Sign in to that account to use it.';

  @override
  String get restoreRefusedSignIn =>
      'Sign in to your LifeOS account, then restore again.';

  @override
  String get restoreRefusedNotConfirmed =>
      'The store did not confirm an active purchase for this account.';

  @override
  String get restoreRefusedUnreachable =>
      'We couldn\'t check the purchase right now. Nothing has changed. Try again later.';

  @override
  String get onb2PlusActive => 'Your Plus plan is active';

  @override
  String get paywallPlusTitle => 'You have the Plus plan. It includes:';

  @override
  String get paywallPlusOther =>
      'The other functions are part of Premium. To switch, cancel Plus in your store. When it has run out, you can start Premium here.';

  @override
  String get paywallManageSubscription => 'Manage subscription';

  @override
  String get pw2GoPlus => 'Go Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mo · renews automatically · cancel anytime';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/yr · renews automatically · cancel anytime';
  }

  @override
  String get pw2PeriodMonthly => 'Monthly';

  @override
  String get pw2PeriodYearly => 'Yearly';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Save $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'The free trial applies to monthly plans — the yearly plan starts right away.';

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
  String get privacyHook5 =>
      'Your plan does not turn on cloud sync. Optional connections are managed separately in your settings.';

  @override
  String get paywallFreeTierPromise =>
      'The free tier will never be pulled out from under you — what\'s free today stays free.';

  @override
  String get twinStateEmpty =>
      'We\'re just meeting. I\'ll sharpen as you feed me.';

  @override
  String get twinStateSparse => 'I\'m taking shape — a few more days.';

  @override
  String get twinStateRich => 'I know you well now. Anything you want to ask?';

  @override
  String get twinStateDormant =>
      'I\'m here, I\'ll wait. Come back when you\'re ready.';

  @override
  String get twinLabel => 'YOUR TWIN';

  @override
  String get healthConnectTitle => 'Connect your health data';

  @override
  String healthConnectBody(String source) {
    return 'Read the steps, sleep and workouts you allow from $source. You control access in your device\'s health settings.';
  }

  @override
  String get healthConnectCta => 'Connect';

  @override
  String get healthConnectConnected => 'Connected';

  @override
  String get healthConnectAppleRequestCompleted => 'Access request completed';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Manage read access in Apple Health. LifeOS cannot check which data types you allowed.';

  @override
  String get healthConnectSyncNow => 'Sync now';

  @override
  String get healthConnectSyncing => 'Syncing…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps steps',
      one: '$steps step',
    );
    return '$_temp0 today';
  }

  @override
  String get healthConnectDenied =>
      'Permission needed — enable health access in Settings.';

  @override
  String get healthPhoneEnough =>
      'No wearable? LifeOS works fully with just your phone.';

  @override
  String get privacyHook2 =>
      'Track health, habits and routines in one place. Health access and cloud sync are optional; available features depend on your device and permissions.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Auto-completed from your health data';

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
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recorded panels',
      one: '$count recorded panel',
    );
    return '$_temp0 · last: $date';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '$count session',
    );
    return '$_temp0 · $minutes min';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '1 meal',
    );
    return '$_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completions',
      one: '$count completion',
    );
    return '$_temp0';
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
  String get backupPartialScopeNotice =>
      'Includes measurement categories, measurement entries, measurement plans, journal entries and deletion records only. Module databases and other app data are not included. This is not a complete LifeOS backup.';

  @override
  String get backupLocalFileNotice =>
      'The exported JSON file is not encrypted. It is saved inside LifeOS on this device; this screen does not share files or transfer them to iCloud or Google Drive. Uninstalling the app or losing the device can remove this copy.';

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
      'Optional sync, online AI, external data sources and crash reporting can send data to their providers under their own settings or approvals.';

  @override
  String get privacySyncTitle => 'Sync (Optional)';

  @override
  String get privacySyncBody1 =>
      'If you enable cloud sync for a signed-in account, supported measurements and entries are copied to that account.';

  @override
  String get privacySyncBody2 =>
      'Sync is not a complete backup. Updates or deletions can replace records across devices.';

  @override
  String get privacySyncBody3 => 'You can use LifeOS without enabling sync.';

  @override
  String get privacyBackupTitle => 'Backup & Export';

  @override
  String get privacyBackupBody1 =>
      'Backup tools export the supported data shown on the backup screen.';

  @override
  String get privacyBackupBody2 =>
      'The backup screen shows its scope and saved file location. Exported files are separate from cloud sync.';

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
      'Local log detail and sending crash reports are separate settings.';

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
      'Crash reporting is off until you explicitly enable it. User and email fields are removed before sending; technical error context may remain. You can turn it off again.';

  @override
  String get privacyCrashReportsToggle => 'Send optional crash reports';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '$count entry',
    );
    return 'Added $_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '$count meal',
    );
    return '$_temp0';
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
  String get healthStressPss10Title => 'PSS-10 perceived stress questionnaire';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Latest Score: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Completed: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'PSS-10 measures self-reported perceived stress. It does not provide a diagnosis or score cutoffs.';

  @override
  String get healthStressDailyLogTitle => 'Daily Stress Log';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '$count entry',
    );
    return 'This week: $_temp0, $average';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '$count session',
    );
    return '$_temp0 this week';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mood entries',
      one: '$count mood entry',
    );
    return '$_temp0 this period';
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
  String get healthPss10ResultDisclaimer =>
      'This score reflects your perceived stress over the past month. It is not a clinical diagnosis. If you are experiencing significant stress, consider speaking with a healthcare professional.';

  @override
  String get healthPss10Reference =>
      'Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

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
  String get healthTimelinePreventiveTitle => 'Preventive Screenings';

  @override
  String get healthTimelineDueOverdue => 'Due / Overdue';

  @override
  String get healthTimelineUpcoming => 'Upcoming';

  @override
  String get healthTimelineHistory => 'History';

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
  String get trackersTitle => 'Measurements';

  @override
  String get trackersAddTooltip => 'Add measurement';

  @override
  String get trackersSegmentActive => 'Active';

  @override
  String get trackersSegmentArchived => 'Archived';

  @override
  String get trackersEmptyActive => 'No measurements yet.';

  @override
  String get trackersEmptyArchived => 'No archived measurements.';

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
  String get trackersSheetNewTitle => 'New Measurement';

  @override
  String get trackersSheetEditTitle => 'Edit Measurement';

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
  String get trackersIconStar => 'Star';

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
  String get trackersColorRed => 'Red';

  @override
  String get trackersColorTeal => 'Teal';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Deleted entries';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'No deleted entries to restore.';

  @override
  String get trackerDetailRestoreEntry => 'Restore';

  @override
  String get trackerDetailRestoreExplanation =>
      'Restoring adds the same value, date and note back to this measurement.';

  @override
  String get trackerDetailTitle => 'Measurement';

  @override
  String get trackerDetailNotFound => 'Measurement not found';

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
      'This will remove the entry from your measurement.';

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
      'This action cannot be undone. This measurement, its entries and plans will be deleted. Cloud deletion requires a connection and will remain pending until confirmed.';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '$count category',
    );
    return 'Delete $_temp0 permanently?';
  }

  @override
  String get archiveDeleteManyBody =>
      'This action cannot be undone. These measurements, their entries and plans will be deleted. Cloud deletion requires a connection and will remain pending until confirmed.';

  @override
  String get archiveRemotePending =>
      'Cloud deletion is not yet confirmed. Connect to the internet and retry.';

  @override
  String get archiveDeletedLocally =>
      'Deleted from this device. Cloud deletion is pending.';

  @override
  String get archiveRemoteConfirmed => 'Cloud deletion confirmed.';

  @override
  String get archiveSelectionChanged =>
      'The archive has changed. Review your selection and try again.';

  @override
  String get archiveSnackRestored => 'Restored';

  @override
  String get archiveSnackDeleted => 'Deleted permanently';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '$count category',
    );
    return '$_temp0 deleted permanently';
  }

  @override
  String get archiveDateToday => 'today';

  @override
  String get archiveDateYesterday => 'yesterday';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0 ago';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '$count entry',
    );
    return 'Will export: $_temp0';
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
  String get searchAreasOffNote =>
      'Records in memory categories that are off are not searched.';

  @override
  String get searchAreasOffOpen => 'Open memory settings';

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
  String get healthLogsTitle => 'App logs';

  @override
  String get healthLogsLoadingTitle => 'Loading logs';

  @override
  String get healthLogsLoadingMessage => 'Fetching recent app logs...';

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
  String get healthLogsEmptyMessage => 'App logs will appear here.';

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
  String get healthLogsClearDialogTitle => 'Clear all app logs?';

  @override
  String get healthLogsClearDialogBody =>
      'This will permanently remove all app logs.';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count markers',
      one: '$count marker',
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
      other: '$hours hours',
      one: '$hours hour',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '$weeks week',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return '$_temp0 / week';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active goals',
      one: '$count active goal',
    );
    return '$_temp0 · average';
  }

  @override
  String get financeGoalsEtaCompleted => 'completed';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '$months month',
    );
    return '~$_temp0 · $amount/month';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active subscriptions',
      one: '$count active subscription',
    );
    return '$_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions',
      one: '$count action',
    );
    return 'Applied $_temp0';
  }

  @override
  String get aiJournalCloudDisabled =>
      'AI is not enabled. Your text is kept; manual entry remains available.';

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
  String get sysRecoveryKeyAccessUnavailable =>
      'The app cannot access the security key for your data right now. Retry when secure storage is available, or contact support. Resetting local data will not restore key access.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Your data is still on this phone. Free up storage or wait a moment, then try again. If this keeps happening, contact support.';

  @override
  String get sysRecoveryResetUnfinished =>
      'The reset is not finished. Some data may already be deleted. Continuing deletes the rest.';

  @override
  String get sysRecoveryFaultPersists =>
      'The app could not open your data on several starts. The data is still on this phone. First restart the phone, update the app and try again. If that does not help, contact support, or reset and start fresh.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Your data is still on this phone, but its security key did not come over with it when the phone was backed up or switched.\n\nOn your old phone, update the app and create a transfer file with “$feature” in Settings. Or set this phone up again from an encrypted computer backup.\n\nIf you no longer have the old phone, this data cannot be opened. You can reset and start fresh.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Your data is still on this phone, but its security key did not come over with it when the phone was backed up or switched.\n\nOn your old phone, update the app and create a transfer file with “$feature” in Settings.\n\nIf you no longer have the old phone, this data cannot be opened. You can reset and start fresh.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'Resetting permanently deletes the data stored on this phone. It cannot be undone.';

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
  String get educationPomodoroSessionsEmpty => 'No study records today.';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed focus blocks could not be saved.',
      one: '1 completed focus block could not be saved.',
    );
    return '$_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '$count routine',
    );
    return '✓ $_temp0 + 1 program added';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '$count routine',
    );
    return '✓ $_temp0 added';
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
  String healthInsightStressHighReason(int score) {
    return 'Your stress score is $score/100.';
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
  String get healthInsightCardioReason =>
      'Some cardiometabolic indicators are outside the normal range.';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return 'Your average blood pressure of $systolic/$diastolic mmHg is outside the normal range.';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'Your HbA1c of $value is outside the normal range.';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return 'Your average blood pressure of $systolic/$diastolic mmHg and your HbA1c of $hba1c are outside the normal range.';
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
  String healthInsightDimensionScoreReason(int score) {
    return 'Score: $score/100.';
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
      'Review your recent stress records';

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
  String get paywallLabelTrackers => 'Measurements';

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
  String get legalPrivacyUpdatedDate => '30 December 2026';

  @override
  String get legalPrivacyContact =>
      'For data deletion, portability, or objection requests: support@yulalab.com — answered within 30 days under GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Data we collect';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS primarily processes your health, finance, education, and life data on your device. If you create an account, your email address and authentication record are stored in Supabase. The app uses a randomly generated device identifier to distinguish installations and sync conflicts.';

  @override
  String get legalPrivacyS1P2 => 'Data that may be collected:';

  @override
  String get legalPrivacyS1P3 => '• Account: email, hashed password';

  @override
  String get legalPrivacyS1P4 =>
      '• Health: sleep, workout, nutrition, medication and vital-sign records you enter yourself. With your permission, LifeOS reads only steps, sleep and workouts from Apple Health / Health Connect; it reads period days only if you allow that separately in cycle tracking. LifeOS writes nothing to these apps.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finance: transaction, budget, goal, and subscription records';

  @override
  String get legalPrivacyS1P6 => '• Life: habits, journal, gratitude, vision';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnostics: Sentry error reports are sent only if you explicitly enable crash reporting. User and email fields are removed before transmission; technical device, operating-system, and error context may remain.';

  @override
  String get legalPrivacyS1P8 =>
      '• AI: online text processing requires separate approval for each request. The approval shows the selected text, any local reference date, provider and model. Cloud sync consent does not authorize AI sharing.';

  @override
  String get legalPrivacyS1P9 =>
      '• Technical identifier: randomly generated device identifier, app version, and synchronization status information';

  @override
  String get legalPrivacyS2Heading => '2. Data storage';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS keeps records in local app storage. Protection depends on the platform and storage type; Brain Settings shows the current storage status. Optional cloud sync is off until you enable it.';

  @override
  String get legalPrivacyS2P2 =>
      'If you explicitly enable cloud sync, supported tracker content, the device identifier, and timestamps are sent to Supabase. Access is limited by account identity and Row Level Security; no absolute access or availability guarantee is made for an online system.';

  @override
  String get legalPrivacyS3Heading => '3. Third-party services';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (account + optional sync): processes email and authentication records, plus supported tracker content and technical sync fields when sync is enabled.';

  @override
  String get legalPrivacyS3P2 =>
      '• Online AI is optional and requires separate approval of the exact text for each request. Manual logging works without AI.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (optional diagnostics): may send error and performance events only if you explicitly enable crash reporting. Automatic session tracking is off; user and email fields are removed, while technical context may remain.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: subscription management.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: read only with your permission.';

  @override
  String get legalPrivacyS4Heading => '4. AI data usage';

  @override
  String get legalPrivacyS4P1 =>
      'When online AI is available, approved text passes through the authenticated LifeOS gateway to the provider named in the approval. Only the selected text and required reference date are sent; saved records, audio and photos are not automatically attached. Request identifiers, account/session identifiers, quota timestamps and token/cost counters are retained by the gateway for access and usage controls; raw prompts and model replies are not stored in its quota ledger. Provider processing is subject to that provider’s applicable terms. Local manual logging does not require AI or cloud sync.';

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
      '• Request deletion of your account and data (Settings → Account → Permanently delete my account or the web deletion steps). A local result does not prove remote deletion; wait for a separate confirmation. Deletion receipts, service-error logs, security or audit records, and store billing history may be retained where operationally or legally required.';

  @override
  String get legalPrivacyS5P5 => '• Object to processing';

  @override
  String get legalPrivacyS5P6 =>
      '• Port your data to another service (JSON export)';

  @override
  String get legalPrivacyS6Heading => '6. Children\'s privacy';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS is for adults only. You must be 18 or older to use it.';

  @override
  String get legalPrivacyS7Heading => '7. Changes';

  @override
  String get legalPrivacyS7P1 =>
      'When this policy changes, we will send an in-app notification. For significant changes, we will request your consent again.';

  @override
  String get legalTermsTitle => 'Terms of Service';

  @override
  String get legalTermsUpdatedDate => '20 October 2026';

  @override
  String get legalTermsContact =>
      'For legal questions and complaints: support@yulalab.com';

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
      'LifeOS core features are free. Available plan names, billing periods, prices, and sale availability are exactly those shown by the signed App Store or Google Play purchase surface at purchase time. Legacy purchases may also be recognized for restore or migration; this document is not an offer of any specific plan.';

  @override
  String get legalTermsS3P2 =>
      'Subscriptions renew automatically under the price, billing period and renewal terms shown by your store. Manage or cancel renewal before the next billing date according to that store’s terms. Uninstalling LifeOS or deleting your LifeOS account does not automatically cancel a store subscription.';

  @override
  String get legalTermsS3P3 =>
      'Use the store where you purchased to manage your subscription or request a refund. Apple: https://support.apple.com/118428 and https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 and https://support.google.com/googleplay/answer/2479637. Refund eligibility and cancellation rules vary by country or region. Your mandatory statutory rights remain unaffected.';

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
      'If you violate these terms, we reserve the right to suspend or close your account. You may also delete your account anytime (Settings → Account → Permanently delete my account).';

  @override
  String get legalTermsS8Heading => '8. Governing law';

  @override
  String get legalTermsS8P1 =>
      'These terms are governed by the laws of the Republic of Türkiye. Disputes are subject to the jurisdiction of the Istanbul courts.';

  @override
  String get routerMissingDateParam => 'Missing date parameter';

  @override
  String get routerMissingTrackerId => 'Missing measurement id';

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
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read rows',
      one: '$read row',
    );
    String _temp1 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors errors',
      one: '$errors error',
    );
    return '$_temp0 read · $_temp1';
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
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: '$written written',
      one: '$written written',
    );
    String _temp1 = intl.Intl.pluralLogic(
      duplicates,
      locale: localeName,
      other: '$duplicates duplicates',
      one: '$duplicates duplicate',
    );
    String _temp2 = intl.Intl.pluralLogic(
      noTarget,
      locale: localeName,
      other: '$noTarget no-target rows',
      one: '$noTarget no-target row',
    );
    return '$_temp0 · $_temp1 skipped · $_temp2 skipped';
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
  String get coursesTitle => 'Courses';

  @override
  String get coursesEmpty =>
      'No courses yet. Add your first one — school, an online course, or a book you\'re studying.';

  @override
  String get coursesEmptyCta => 'Add course';

  @override
  String get booksAddCta => 'Add book';

  @override
  String get booksEditTitle => 'Edit book';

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
  String get coursesDeleteAlso =>
      'This also deletes its study records and its weekly goal.';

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
  String get entitlementRepairTitle => 'We couldn\'t confirm your subscription';

  @override
  String get entitlementRepairBody =>
      'We couldn\'t verify this subscription for your account. Sign in to the LifeOS account you used for the purchase and try again. If the problem continues, contact support.';

  @override
  String get entitlementRepairAction => 'Retry verification';

  @override
  String get entitlementRepairBusy => 'Verifying…';

  @override
  String get providerKeysTitle => 'Provider keys';

  @override
  String get providerKeysSubtitle => 'Manage device-secure provider access';

  @override
  String get providerStateNotConfigured => 'Not configured';

  @override
  String get providerStateStoredUnverified => 'Stored unverified';

  @override
  String get providerStateActiveVerified => 'Active verified';

  @override
  String get providerStateAccessDisabled => 'Access disabled';

  @override
  String get providerStateStorageUnavailable => 'Storage unavailable';

  @override
  String get providerKeyFieldLabel => 'Provider key';

  @override
  String get providerSaveUnverified => 'Save unverified';

  @override
  String get providerVerify => 'Verify';

  @override
  String get providerRemoveKey => 'Remove key';

  @override
  String get providerKeyRemoved => 'Key removed';

  @override
  String get providerKeyRemovalIncomplete =>
      'Provider access disabled; secure removal incomplete';

  @override
  String get v6AppearanceTitle => 'Appearance';

  @override
  String get v6ReduceGlass => 'Reduce glass';

  @override
  String get v6ReduceGlassHelp => 'Use opaque surfaces for easier reading.';

  @override
  String get v6ReduceMotion => 'Reduce motion';

  @override
  String get v6AppearanceSaveFailed =>
      'The preference could not be saved. Try again.';

  @override
  String get v6DailyFlow => 'Daily flow';

  @override
  String get v6Mood => 'Mood';

  @override
  String v6OpenArea(String area) {
    return '$area tools';
  }

  @override
  String v6AddRecord(String area) {
    return 'Add a record in $area';
  }

  @override
  String get v6RecordsUnavailable => 'Records could not be loaded';

  @override
  String get v6TodayRecords => 'Today\'s records';

  @override
  String get v6Pending => 'Due reminders';

  @override
  String get v6JournalFocus => 'Add a note';

  @override
  String get v6Tasks => 'Tasks';

  @override
  String get v6Inventory => 'Inventory';

  @override
  String get v6Study => 'Study';

  @override
  String get v6NoRecords => 'No records yet';

  @override
  String get nightBootPreparing => 'Preparing your workspace…';

  @override
  String get nightBootMigrating => 'Updating local data…';

  @override
  String get nightBootMigrationHint => 'This may take a few seconds.';

  @override
  String get nightBootSecurity => 'Preparing secure storage…';

  @override
  String get nightBootKeepOpen => 'Please keep LifeOS open.';

  @override
  String get todayCaptureUncertain =>
      'Some entries may have been saved. Check your records before entering a corrected capture. This draft will not be submitted again.';

  @override
  String get todayCaptureBeforeWriteError =>
      'Confirmation could not open. Nothing was saved; your draft is ready to try again.';

  @override
  String get brainZReportPreviewTitle => 'Review before saving';

  @override
  String get brainZReportPreviewBody =>
      'Nothing has been saved. Check the amounts and select the new measurements to save. Existing measurements and Today entries stay unchanged.';

  @override
  String get brainZReportAlreadyRecorded =>
      'A measurement is already recorded for this day. It is preserved and will not be added again.';

  @override
  String get brainZReportRejected =>
      'Some measurements have unsupported units or conflicting data and were left out. Check them in the original entry.';

  @override
  String get brainZReportConfirmSelected => 'Save selected measurements';

  @override
  String get brainZReportDiscardPreview => 'Discard preview';

  @override
  String get brainZReportUndoSaved => 'Undo this save';

  @override
  String get brainZReportUndoScope =>
      'You can undo this save while this screen remains open, provided the records have not changed.';

  @override
  String get brainZReportReviewFailed =>
      'The save or undo could not complete. Existing data was preserved. Review again; if records changed, check them in their original entry.';

  @override
  String get brainZReportSaveUndone =>
      'This save was undone. Your earlier records are unchanged.';

  @override
  String get aiGatewayTitle => 'ONLINE AI';

  @override
  String get aiGatewayDescription =>
      'Online AI uses a separate approval for each text. Only the text you approve is sent to the AI provider; nothing is shared if you don\'t use AI. The server controls daily limits and availability. Manual logging works without AI.';

  @override
  String get aiGatewayStatusAvailable => 'Online AI is available.';

  @override
  String get aiGatewayStatusUnavailable =>
      'Online AI is currently unavailable.';

  @override
  String get aiGatewayUnavailable =>
      'AI is unavailable or your session needs attention. Your text has been kept. You can use manual entry.';

  @override
  String get aiGatewayPaused =>
      'AI is paused on our side for a while. Your text has been kept and nothing was counted. You can use manual entry.';

  @override
  String get aiGatewayLimit =>
      'The AI usage limit was reached. Your text has been kept. Manual entry remains available.';

  @override
  String get aiShareTitle => 'Share this text with AI?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'LifeOS will send this text through its server to $provider, model $model, to turn it into entries you can review or to answer your question. The text may include health or other sensitive personal information you wrote, and it will be transferred to and processed in the United States. No other records, audio or photos are added. LifeOS does not store the text or the AI reply on its server; Anthropic retains them according to its commercial terms. According to Anthropic\'s commercial terms, they are not used to train models. Once sent, the text cannot be recalled. Daily limit: $limit AI requests. Review the text below.';
  }

  @override
  String get aiShareSend => 'I consent, send';

  @override
  String get aiShareConsentLabel =>
      'I explicitly consent to this text, including any health information, being processed by Anthropic in the USA for this request.';

  @override
  String get aiSharePrivacyLink => 'Privacy policy';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (USA)';

  @override
  String get aiAnswerQuestionOnly =>
      'Based only on your question. Your saved history was not shared.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'The amounts in this answer don\'t come from your records and may be wrong. Use “Ask my records” for your own data.';

  @override
  String get aiGatewayReviewRequired =>
      'The previous AI result is unknown. Your text is kept. You can send a new AI request in about ten minutes. You can still add records manually.';

  @override
  String get aiGatewayNotRetryable =>
      'The previous result for this text is unknown, so it cannot be sent again yet. Your text is kept. Try again in about ten minutes or add the record manually.';

  @override
  String get aiGatewayModelRefused =>
      'AI did not answer this request. Your text is kept.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'The AI\'s reply could not be used. Your text is kept; you can try again later.';

  @override
  String get supportSummaryTitle => 'Support summary';

  @override
  String get supportSummaryDescription =>
      'Review the summary before copying. It includes app and build version, operating system, UTC generation time, data schema version and saved sync status codes. Missing values stay unknown. Logs and personal content are excluded. Nothing is sent automatically.';

  @override
  String get supportSummaryGenerate => 'Create summary';

  @override
  String get supportSummaryRefresh => 'Refresh summary';

  @override
  String get supportSummaryCopy => 'Copy summary';

  @override
  String get supportSummaryCopied => 'Summary copied';

  @override
  String get supportSummaryCopyFailed =>
      'Couldn\'t copy the summary. Try again.';

  @override
  String get supportSummaryGenerateFailed =>
      'Couldn\'t create the summary. Try again.';

  @override
  String get legalPrivacyS4P2 =>
      'Voice journaling and Z-Report may use system speech recognition. Depending on your device, operating system and settings, the speech service provider may process audio over a network. Availability and processing entirely on your device are not guaranteed. You can choose to type instead.';

  @override
  String get healthPss10CollectionPaused =>
      'New PSS-10 questionnaires are temporarily unavailable while usage permissions and language versions are reviewed. Existing records are unchanged. Other stress tracking remains available.';

  @override
  String get financeManualPendingNotice =>
      'An earlier entry may be incomplete. Resume it, or choose “Finance · New transaction” to start a separate entry.';

  @override
  String get financeManualResumeButton => 'Resume entry';

  @override
  String get settingsReauthTitle => 'Sign in again for your security';

  @override
  String get settingsReauthBody =>
      'To delete your account, your last sign-in must be from the past 10 minutes. Sign in again with this account. Your account has not been deleted.';

  @override
  String get settingsReauthButton => 'Sign in again';

  @override
  String get settingsReauthButtonSemantics =>
      'Sign in again to continue deleting your account';

  @override
  String get settingsReauthCancelled =>
      'Sign-in was not completed. Your account has not been deleted.';

  @override
  String get settingsReauthOtherAccount =>
      'You signed in with a different account, so deletion did not continue. No account was deleted.';

  @override
  String get settingsReauthStillRequired =>
      'Your sign-in could not be confirmed as recent. Your account has not been deleted. Please try again.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'Safe deletion limited to this account cannot be verified right now. The account and local records have not been deleted.';

  @override
  String get todayStressComputationHeader =>
      'STRESS INDEX — HOW COMPUTED\n\nScore = Σ (weight × normalized value) × 100';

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
    return '▸ $name$suffix\n   Raw: $raw\n   $formula\n   Normalized: $normalized\n   Weight: $weight\n   Contribution: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Total = $total\nScore = $score/100 ($level)\n\nReferences\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Health: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value g protein';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value ml water';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value h sleep';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value min cardio';
  }

  @override
  String get aiSummaryWorkoutDone => 'workout ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Investment';

  @override
  String get aiSummaryTxWithdraw => 'Withdrawal';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Study: $minutes min';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Alignment: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ Not understood: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'avg: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Age';

  @override
  String get healthCardioFactorSystolic => 'Systolic blood pressure';

  @override
  String get healthCardioFactorTotalCholesterol => 'Total cholesterol';

  @override
  String get healthCardioFactorMaleSex => 'Male sex';

  @override
  String get healthCardioFactorSmoking => 'Current smoking';

  @override
  String get receiptScanAction => 'Scan receipt';

  @override
  String get receiptScanRationaleTitle => 'Scan a receipt';

  @override
  String get receiptScanRationaleBody =>
      'The camera opens only for this scan. The receipt is read on your device; the image is not saved or sent anywhere. The amount, date and merchant it finds are shown for your confirmation.';

  @override
  String get receiptScanContinue => 'Continue';

  @override
  String get receiptScanCancel => 'Cancel';

  @override
  String get receiptScanUnavailable =>
      'Receipt scanning isn\'t available right now. You can type the amount instead.';

  @override
  String get receiptScanNoTotal =>
      'No total found on this receipt. Try again with the whole receipt in view, or type the amount.';

  @override
  String get receiptScanFallbackLabel => 'Receipt';

  @override
  String receiptScanSheetDated(String date) {
    return 'Receipt date: $date. The image was read on your device and not kept.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'No clear date on the receipt, so it will be saved to $date. The image was read on your device and not kept.';
  }

  @override
  String get mcpSettingsTitle => 'Connect your AI client';

  @override
  String get mcpSettingsSub => 'Read-only access for your own AI app';

  @override
  String get mcpIntro =>
      'Give your own AI app (Claude, ChatGPT and others) read-only access to a summary of the categories you choose.';

  @override
  String get mcpConsent =>
      'With this connection, a summary of the categories you choose is stored encrypted on the server. When your AI client asks, the server opens it only for that moment and does not keep it. Anyone with the token can read this summary; do not share it.';

  @override
  String get mcpLabelField => 'Connection name';

  @override
  String get mcpCategoriesLabel => 'Categories';

  @override
  String get mcpCategoryOffHint => 'Turned off in mentor memory';

  @override
  String get mcpDurationLabel => 'Duration';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return '$_temp0';
  }

  @override
  String get mcpCreate => 'Create connection';

  @override
  String get mcpNoCategory => 'Choose at least one category.';

  @override
  String get mcpTokenOnceTitle => 'Copy your token now';

  @override
  String get mcpTokenOnceBody =>
      'This token will not be shown again. Anyone who has it can read the summary; do not share it.';

  @override
  String get mcpCopy => 'Copy';

  @override
  String get mcpCopied => 'Copied';

  @override
  String get mcpDone => 'Done';

  @override
  String get mcpConnections => 'Your connections';

  @override
  String mcpExpires(String date) {
    return 'Ends $date';
  }

  @override
  String get mcpRevoked => 'Revoked';

  @override
  String get mcpRevokeWaiting =>
      'Ended on this phone. The server will be told as soon as it can be reached.';

  @override
  String get mcpRevoke => 'Revoke';

  @override
  String get mcpAccessLog => 'Access log';

  @override
  String get mcpAccessLogEmpty => 'No access yet.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$tool · $category · $_temp0';
  }

  @override
  String get mcpUnavailable => 'The connection server is not ready yet.';

  @override
  String get mcpApproveTitle => 'Access request';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client asks to read a summary of your records. The answer goes to $host.';
  }

  @override
  String get mcpPeriodLabel => 'Data from the last';

  @override
  String get mcpApproveSample => 'Sample of what it gets';

  @override
  String get mcpApproveSampleEmpty => 'Nothing in these areas for this period.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'What goes, day by day: $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'Also the patterns found between them in this period.';

  @override
  String get mcpApproveSampleFailed =>
      'The summary could not be made, so nothing can be shared now.';

  @override
  String mcpApproveEnds(String client) {
    return 'The access ends 15 minutes after $client picks it up, and at once when you revoke it.';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client asked for the health area. Health records are not shared with outside apps.';
  }

  @override
  String get mcpApproveHealthNote =>
      'Data from Apple Health or Health Connect is never shared.';

  @override
  String get mcpApproveIrreversible =>
      'What the app has already read cannot be taken back.';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client is in this country: $country. What you allow leaves the app and goes there.';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return 'What $client receives falls under its own terms, not those of LifeOS.';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return 'By its terms, $client does not train AI models on this data.';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return 'By its terms, $client may train AI models on this data.';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return 'By its terms, you choose in the settings of $client whether AI models may be trained on this data.';
  }

  @override
  String get mcpApproveTermsLink => 'Read its terms';

  @override
  String get mcpApproveAllow => 'Allow';

  @override
  String get mcpApproveDeny => 'Deny';

  @override
  String mcpApproveDone(String client) {
    return 'Access given. You can go back to $client.';
  }

  @override
  String get mcpApproveRefused =>
      'This request cannot be answered: the app that sent it is not known, or the link is incomplete.';

  @override
  String get mcpApproveConsent =>
      'First allow access for outside apps in your privacy settings.';

  @override
  String get mcpServerAddress => 'Address for your AI app';

  @override
  String get mcpServerAddressHint =>
      'Add this address in your AI app. It then asks here for your approval each time.';

  @override
  String get aiReportEmailAction => 'Send to support by email';

  @override
  String get aiReportIncludeAnswer => 'Include the answer text';

  @override
  String get aiReportEmailSubject => 'LifeOS AI answer report';

  @override
  String aiReportNoMail(String email) {
    return 'No mail app found. Write to $email.';
  }

  @override
  String get crisisTitle => 'You\'re not alone';

  @override
  String get crisisBody =>
      'Thank you for writing this. LifeOS can\'t help in an emergency, and this text was not sent to the AI. If you are in immediate danger, call your local emergency number. You can find a free, confidential helpline in your country below.';

  @override
  String get crisisFindHelpline => 'Find a helpline';

  @override
  String get crisisClose => 'Close';

  @override
  String get settingsRowCoachingTitle => 'Coaching';

  @override
  String get settingsRowCoachingSub => 'Choose the coaching tone';

  @override
  String get settingsRowMemoryTitle => 'Memory';

  @override
  String get settingsRowMemorySub =>
      'What LifeOS remembers from your confirmed records';

  @override
  String get settingsMemoryHeroNoAi => 'What LifeOS remembers.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'No consistent link between $a and $b in your records yet.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Temporary chat: the LifeOS server keeps neither this text nor a fingerprint of it. For your daily AI limit it keeps only this request\'s account, id, sign-in session, time, kind, plan, price list, length in tokens, cost and whether it finished.';

  @override
  String dataGoesTo(String places) {
    return 'Where it goes: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'this phone';

  @override
  String get dataPlaceLifeosServer => 'the LifeOS server (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, the online AI provider';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'through the LifeOS server to the online AI, only in a text you approve each time';

  @override
  String get dataPlaceCrashService => 'Sentry, the crash report service';

  @override
  String get dataPlaceExternalTool => 'the external AI tool you connect';

  @override
  String get aiMadeTag => 'Made by AI';

  @override
  String get dataPlaceSpeechService =>
      'the phone\'s speech recognition service, which may process your voice online';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'the online AI provider, named before each sending';

  @override
  String get mcpConsentNeeded =>
      'External AI access is off, so nothing was sent. Turn it on in Permissions first.';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The last $count messages of this chat (your questions and the AI replies) are',
      one: 'The last message of this chat (your question or the AI reply) is',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'store them on its server',
      one: 'store that message on its server',
    );
    return '$_temp0 also sent as context. LifeOS does not $_temp1.';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Based only on this chat. Your saved records were not shared.';

  @override
  String get brainChatNew => 'New chat';

  @override
  String get brainChatDeviceOnly =>
      'This chat stays only in this device\'s memory. It is not saved or synced.';

  @override
  String get xferFeatureName => 'I\'m changing phones';

  @override
  String get xferNewPhoneEntry => 'I have a backup from my old phone';

  @override
  String get xferSettingsSub =>
      'Move your data to a new phone with an encrypted file';

  @override
  String get xferExportIntro =>
      'This creates an encrypted file with your data and a code. Put the file on your new phone and enter the code there. Nothing leaves this phone unless you share the file.';

  @override
  String get xferExportCreate => 'Create transfer file';

  @override
  String get xferExportWorking => 'Preparing your file…';

  @override
  String get xferExportCodeTitle => 'Your transfer code';

  @override
  String get xferExportCodeNote =>
      'Write this code down or keep it somewhere safe. The file cannot be opened without it, and the app does not keep it. Do not send the code together with the file.';

  @override
  String get xferExportShare => 'Share the file';

  @override
  String xferExportErrKeys(String contact) {
    return 'The security key on this phone could not be read, so nothing was packed. Nothing was changed. Try again; if it keeps happening, contact $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'Your data could not be opened for packing. Nothing was changed. Try again; if it keeps happening, contact $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'A consistent copy of your data could not be made right now. Nothing was changed. Close other apps and try again.';

  @override
  String get xferExportErrVerify =>
      'The copy could not be verified, so no file was made. Nothing was changed. Try again.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'This phone holds a data file that this version cannot pack safely, so the transfer file was not created: a file with missing data would be worse than none. Your data on this phone is untouched. Please contact $contact and we will help you move it.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'The transfer file could not be created. Nothing was changed. Try again; if it keeps happening, contact $contact.';
  }

  @override
  String get xferContactSupport => 'Contact support';

  @override
  String get xferRestoreIntro =>
      'Choose the transfer file you made on your old phone and enter its code. This only works on a phone that has no LifeOS data yet.';

  @override
  String get xferRestorePickFile => 'Choose transfer file';

  @override
  String xferRestoreFileChosen(String name) {
    return 'File: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Transfer code';

  @override
  String get xferRestoreStart => 'Move my data to this phone';

  @override
  String get xferRestoreWorking => 'Checking the file and moving your data…';

  @override
  String get xferRestoreErrCodeFormat =>
      'That does not look like a transfer code. Check it and try again.';

  @override
  String get xferRestoreErrWrong =>
      'The code is wrong or the file is damaged. Nothing was changed on this phone. Check the code and the file.';

  @override
  String get xferRestoreErrNotPackage =>
      'This is not a LifeOS transfer file. Nothing was changed.';

  @override
  String get xferRestoreErrNewer =>
      'This file was made by a newer version of LifeOS. Update the app on this phone and try again. Nothing was changed.';

  @override
  String get xferRestoreErrDamaged =>
      'The file is incomplete or damaged. Copy it again from the old phone. Nothing was changed.';

  @override
  String get xferRestoreErrHasData =>
      'This phone already holds LifeOS data, so nothing was replaced. Moving data only works onto a phone without data.';

  @override
  String get xferRestoreErrStorage =>
      'The phone\'s secure storage could not be read just now. Nothing was changed. Try again in a moment.';

  @override
  String get xferRestoreErrPlacement =>
      'Moving your data was interrupted. Your files are kept safe. Close LifeOS completely and open it again; it will continue.';

  @override
  String get xferRestoreErrPending =>
      'A move is already in progress. Close LifeOS completely and open it again to continue it.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'Your data could not be moved. Nothing was deleted. Try again; if it keeps happening, contact $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'Your data is on this phone';

  @override
  String get xferRestoreDoneBody =>
      'Close LifeOS completely and open it again to continue.';

  @override
  String get xferRestoreAsideNote =>
      'Files on this phone that could not be read were kept aside, not deleted.';

  @override
  String get xferResumeFailedTitle => 'The move was interrupted';

  @override
  String get xferResumeFailedBody =>
      'LifeOS could not finish moving your data. Nothing was deleted. You can try again, or give up this move and open the app normally.';

  @override
  String get xferResumeAbandon => 'Give up this move';

  @override
  String get xferLegacyTitle => 'Old unencrypted backups';

  @override
  String xferLegacyBody(int count) {
    return 'Old backup files from earlier versions: $count. They are stored on this phone without encryption and contain entries as plain text.';
  }

  @override
  String get todayPriorityTitle => 'Needs attention';

  @override
  String get todayPriorityWhyNow => 'Why now';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$kind: overdue by $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: today';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: tomorrow';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$kind: in $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'Warranty ends today';

  @override
  String get todayPriorityWarrantyTomorrow => 'Warranty ends tomorrow';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Warranty ends in $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'What you wrote';

  @override
  String get todayPrioritySheetType => 'Type';

  @override
  String get todayPrioritySheetDate => 'Date';

  @override
  String get todayPrioritySheetSource => 'Source';

  @override
  String get todayPrioritySheetConfirmed => 'Confirmed on';

  @override
  String get todayPrioritySourceUserManual => 'Typed by you';

  @override
  String get todayPrioritySourceImportCsv => 'CSV import';

  @override
  String get todayPrioritySourceHealthkit => 'Health data';

  @override
  String get todayPrioritySourceCalendar => 'Calendar';

  @override
  String get todayPrioritySourcePhotoOcr => 'Photo scan';

  @override
  String get todayPrioritySourceParsedAi => 'Read from your text';

  @override
  String xferLegacyHint(String feature) {
    return 'Want to keep a copy? First create an encrypted file with “$feature”.';
  }

  @override
  String get xferLegacyDelete => 'Delete them';

  @override
  String get xferLegacyKeep => 'Keep for now';

  @override
  String get xferLegacyConfirmTitle => 'Delete the old backup files?';

  @override
  String get xferLegacyConfirmBody =>
      'They will be deleted from this phone and cannot be brought back.';

  @override
  String get xferLegacyDeleted => 'Old backup files deleted.';

  @override
  String get xferLegacyShared =>
      'These files may also hold entries of other people who used the app on this phone.';

  @override
  String get xferLegacyOnlyCopy =>
      'One of these files may hold entries that are not in the app. If you delete it, those entries are gone for good.';

  @override
  String get xferLegacyReview => 'Review';

  @override
  String get xferLegacyDeleteFailed =>
      'The old backup files could not be deleted. Please try again.';

  @override
  String get xferDeviceBackupNotice =>
      'Your phone\'s own backup (iCloud or Google) does not include your LifeOS data. Before you change phones, make a transfer file here. Gratitude journal lines are not in that file yet.';

  @override
  String xferBackupNotice(String feature) {
    return 'New plain-text backups are no longer created. To back up or move your data, use “$feature” in Settings.';
  }

  @override
  String get memoryAskEntry => 'Ask my records';

  @override
  String get memoryAskHint => 'e.g. Which bills were due last month?';

  @override
  String get memoryAskSend => 'Ask';

  @override
  String get memoryNotUnderstood =>
      'I couldn\'t understand that. You can ask things like:';

  @override
  String get memoryExampleBill => 'Which bills were due last month?';

  @override
  String get memoryExampleWarranty => 'Do I have a warranty ending soon?';

  @override
  String get memoryExampleAppointment => 'Any appointments this week?';

  @override
  String get memoryUnreadable =>
      'I couldn\'t read your records right now, so I can\'t answer. Try again later.';

  @override
  String get memoryUnsupported =>
      'I can\'t answer that from your records yet. Spending, income, totals and health records aren\'t included.';

  @override
  String get memoryTopicBill => 'bill';

  @override
  String get memoryTopicAppointment => 'appointment';

  @override
  String get memoryTopicWarranty => 'warranty';

  @override
  String get memoryPeriodAll => 'All dates';

  @override
  String get memoryPeriodToday => 'Today';

  @override
  String get memoryPeriodTomorrow => 'Tomorrow';

  @override
  String get memoryPeriodThisWeek => 'This week';

  @override
  String get memoryPeriodLastWeek => 'Last week';

  @override
  String get memoryPeriodThisMonth => 'This month';

  @override
  String get memoryPeriodLastMonth => 'Last month';

  @override
  String get memoryPeriodUpcoming => 'Upcoming (today through 30 days ahead)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Next $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Last $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Period: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n $topic records',
      one: '1 $topic record',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Yes';

  @override
  String memoryNoneInRange(String topic) {
    return 'You have no confirmed $topic records in this period.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'You haven\'t confirmed any $topic records yet, so I don\'t know.';
  }

  @override
  String get memoryLimitsTitle => 'Limits';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Only records you confirmed are counted.';

  @override
  String get memoryLimitBillNoPayment =>
      'Bills don\'t store payment status, so I can\'t tell which ones were paid.';

  @override
  String get memoryLimitWarrantyEnd =>
      'A warranty\'s saved date is treated as its end date.';

  @override
  String get memorySourcesTitle => 'Source records';

  @override
  String get memoryItemAmount => 'Amount';

  @override
  String get settingsStreakShowTitle => 'Show streaks';

  @override
  String get settingsStreakShowSub =>
      'Off by default. A single missed day does not break a streak.';

  @override
  String get settingsStreakPauseTitle => 'Pause streaks';

  @override
  String get settingsStreakPauseSub =>
      'Paused days neither break nor count toward your streak. Turn off to resume.';

  @override
  String get todayFocusTitle => 'Today focus areas';

  @override
  String get todayFocusSub => 'Choose what Today puts first';

  @override
  String get todayFocusIntro =>
      'Pick what you want Today to put first. Leave it empty and Today keeps its general order.';

  @override
  String get todayFocusAreaBills => 'Bills';

  @override
  String get todayFocusAreaAppointments => 'Appointments';

  @override
  String get todayFocusAreaWarranties => 'Warranties';

  @override
  String get todayFocusGeneralHint =>
      'Nothing selected: Today uses the general order.';

  @override
  String get todayFocusSave => 'Save';

  @override
  String get todayFocusSaved => 'Focus areas saved';

  @override
  String get todayFocusOnbTitle => 'What should Today put first? (optional)';

  @override
  String get nehirSensitiveShow => 'Show sensitive records';

  @override
  String get nehirSensitiveShowSub =>
      'Health, money and personal records in this day flow. Off unless you turn it on.';

  @override
  String get nehirSensitiveJournalHidden =>
      'Past journal entries stay hidden while sensitive records are off.';

  @override
  String get nehirAxisPast => 'Past';

  @override
  String get nehirAxisNow => 'Now';

  @override
  String get nehirAxisFuture => 'Upcoming';

  @override
  String get nehirAxisDayEnd => 'End of day';

  @override
  String get nehirAxisTimed => 'Timed';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '$n item',
    );
    return 'Tomorrow · $_temp0';
  }

  @override
  String get nehirTomorrowNone => 'Tomorrow · nothing planned';

  @override
  String get nehirEmptyPlan => 'Nothing planned today.';

  @override
  String get nehirSaySomething => 'You can say:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => 'Any device with a warranty ending soon?';

  @override
  String get nehirMood => 'Mood';

  @override
  String get nehirJournalHint => 'Journal… what is on your mind?';

  @override
  String get nehirJournalSave => 'Save';

  @override
  String get nehirJournalSaved => 'Journal saved';

  @override
  String get nehirJournalReadOnly =>
      'Journal can only be written today; this day is view-only.';

  @override
  String get nehirJournalNone => 'No journal for this day.';

  @override
  String get nehirMore => 'More';

  @override
  String get nehirArchive => 'Archive — past days';

  @override
  String get nehirPrograms => 'Programs';

  @override
  String get nehirAiJournal => 'AI journal';

  @override
  String get nehirZReport => 'Z-report';

  @override
  String get nehirQuickTooltip => 'Quick entry';

  @override
  String get nehirQuickTitle => 'Quick entry';

  @override
  String get nehirQuickNote => 'Manual entry. Main way: Tell or ask.';

  @override
  String get nehirSummaryTitle => 'Day summary';

  @override
  String get nehirSummaryNone => 'Nothing recorded for this day.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Routines: $done of $total done';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Confirmed records: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Water: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Water';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'Water can only be added today.';

  @override
  String get nehirJumpTomorrow => 'Tomorrow';

  @override
  String get nehirJumpNextWeek => 'Next week';

  @override
  String get nehirJumpNextMonth => 'Next month';

  @override
  String get nehirJumpClose => 'Close';

  @override
  String get nehirPrevMonth => 'Previous month';

  @override
  String get nehirNextMonth => 'Next month';

  @override
  String get nehirPrevWeek => 'Previous week';

  @override
  String get nehirNextWeek => 'Next week';

  @override
  String get nehirWeeklySummary => 'Weekly summary';

  @override
  String get nehirMonthlyDigest => 'Monthly digest';

  @override
  String get nehirCellToday => 'today';

  @override
  String get nehirAmendKeepsOld => 'The old value stays in the edit history.';

  @override
  String get nehirAmendSaved =>
      'Correction saved; the old value is in the history.';

  @override
  String get nehirAmendFailed =>
      'Could not save the correction; the record is unchanged.';

  @override
  String get nehirAmendNotForKind =>
      'Measurement and finance records are also written to other screens, so they can\'t be corrected here; edit them on the matching screen.';

  @override
  String get nehirAmendFuture =>
      'A completed record (receipt) can\'t be moved to a future date.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions today',
      one: '1 transaction today',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count health records today',
      one: '1 health record today',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active routines',
      one: '1 active routine',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Opens the existing area screen; your records stay where they are.';

  @override
  String get importPdfFormatNote =>
      'PDF statements with selectable text are read on your device too; scanned PDFs are not supported.';

  @override
  String get importPdfNoText =>
      'No text found in this PDF. It may be a scan, and LifeOS does not do OCR.';

  @override
  String get importPdfNoRows =>
      'No lines with a date and an amount were found in this PDF.';

  @override
  String get importPdfEncrypted =>
      'This PDF is password-protected or encrypted; remove the protection and try again.';

  @override
  String get importPdfUnreadable =>
      'This PDF could not be read; the file may be damaged.';

  @override
  String importPdfTooManyPages(int max) {
    return 'This PDF has more than $max pages; split it and try again.';
  }

  @override
  String get nehirChangesTitle => 'Changes';

  @override
  String get nehirChangesPeriodLabel => 'Time range';

  @override
  String get nehirChangesPeriodWeek => 'Last week';

  @override
  String get nehirChangesPeriodMonth => 'This month';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days with records in this range',
      one: '1 day with records in this range',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Source: measurement records';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Source: $count shared days',
      one: 'Source: 1 shared day',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => 'Confidence: counted from records';

  @override
  String get nehirChangesConfStrong => 'Confidence: high';

  @override
  String get nehirChangesConfCandidate => 'Confidence: candidate';

  @override
  String get nehirChangesRelationLabel => 'Possible relation (not causal)';

  @override
  String get nehirChangesNoDiff =>
      'Comparison with the previous range is not available yet; only what can be counted from records is shown here.';

  @override
  String get nehirChangesEmpty =>
      'No records to show in this range. They appear here as you add records.';

  @override
  String get nehirChangesMismatchLabel => 'Inconsistency';

  @override
  String get lifeStringsChatAdd => 'Add in chat';

  @override
  String get lifeStringsChatReply => 'Reply in chat';

  @override
  String get lifeStringsChatFix => 'Fix in chat';

  @override
  String get lifeStringsChatAsk => 'Ask in chat';

  @override
  String get lifeStringsNotMedical => 'This is not medical advice.';

  @override
  String get lifeStringsNotInvestment => 'This is not investment advice.';

  @override
  String get lifeStringsCorrelationNote =>
      'Patterns are correlations, not causes. Not a diagnosis or advice, just a signal worth watching.';

  @override
  String get lifeStringsToday => 'Today';

  @override
  String get lifeStringsGoalsLabel => 'Today\'s goals';

  @override
  String get lifeStringsSearch => 'Search';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Tasks done $pct%';
  }

  @override
  String get lifeStringsTasksName => 'Daily tasks';

  @override
  String get lifeStringsWaterName => 'Water';

  @override
  String get lifeStringsCaloriesIn => 'Calories in';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total tasks',
      one: '$total task',
    );
    return '$done / $_temp0';
  }

  @override
  String get lifeStringsRoutines => 'Routines';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total done';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'No routines yet.';

  @override
  String get lifeStringsTasksTitle => 'Today\'s tasks';

  @override
  String get lifeStringsDiscover => 'Discover';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n areas',
      one: '$n area',
    );
    return '$_temp0';
  }

  @override
  String get lifeStringsInsights => 'Insights';

  @override
  String get lifeStringsPatternsTag => 'Pattern';

  @override
  String get lifeStringsInsightTag => 'Insight';

  @override
  String get lifeStringsSuggestionTag => 'Suggestion';

  @override
  String get yasamStringsSections => 'Sections';

  @override
  String get yasamStringsAlignmentBarLabel => 'Today\'s alignment';

  @override
  String get yasamStringsGoalIntroTitle => 'Goal setting has left the screen';

  @override
  String get yasamStringsGoalIntroBody =>
      'Setting goals by chat is coming soon. For now this screen shows your saved goals.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'Setting a goal is not a medical or psychological assessment. If you are thinking of harming yourself, chat points you to a helpline; in an emergency call your local emergency number.';

  @override
  String get yasamStringsGoalsSaved => 'Saved goals';

  @override
  String get yasamStringsGoalsNoneSaved => 'No saved goals yet.';

  @override
  String get yasamStringsHabitsTitle => 'Your habits';

  @override
  String get yasamStringsHabitsEmpty => 'No habits yet.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n d';
  }

  @override
  String get yasamStringsHabitDoneToday => 'Done today';

  @override
  String get yasamStringsHabitNotYet => 'Not yet today';

  @override
  String yasamStringsWeekOf(int w) {
    return 'Week $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'Goals';

  @override
  String get yasamStringsQpEmptyBody => 'There is no plan for this quarter.';

  @override
  String get yasamStringsQpTimeline => 'Milestones';

  @override
  String get yasamStringsQpNoMilestones => 'No milestones yet.';

  @override
  String get benStringsSettingsTitle => 'Me';

  @override
  String get benStringsForget => 'Forget';

  @override
  String get benStringsAddFact => 'Add';

  @override
  String get benStringsSelected => 'Selected';

  @override
  String get benStringsProfileSummaryLabel => 'Profile summary';

  @override
  String get benStringsSaving => 'Saving';

  @override
  String get benStringsPlanSelected => 'selected';

  @override
  String get benStringsPlanNotSelected => 'not selected';

  @override
  String get benStringsLastBackup => 'Last backup';

  @override
  String get benStringsNoBackupYet => 'No backup yet';

  @override
  String get benStringsOnThisDevice => 'On this device';

  @override
  String get benStringsDays7 => '7 days';

  @override
  String get benStringsDays30 => '30 days';

  @override
  String get benStringsArchivedSection => 'Archived';

  @override
  String get benStringsSupportSection => 'Support';

  @override
  String get benStringsExportSection => 'Export';

  @override
  String get benStringsLogsLevelSection => 'Level';

  @override
  String get benStringsLogsActionsSection => 'Actions';

  @override
  String get benStringsLogsEntriesSection => 'Entries';

  @override
  String get yasamStringsGratitudeScreenTitle => 'Gratitude journal';

  @override
  String get yasamStringsGratitudeWeekLabel => 'Last 7 days';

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
  String get yasamStringsGratitudeYesterday => 'Yesterday';

  @override
  String get yasamStringsGratitudeEmpty => 'No gratitude notes yet.';

  @override
  String get yasamStringsMeditationScreenTitle => 'Meditation';

  @override
  String get yasamStringsBreathingScreenTitle => 'Breathing';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'Lifestyle activities';

  @override
  String get yasamStringsStatusTodo => 'To do';

  @override
  String get yasamStringsStatusInProgress => 'In progress';

  @override
  String get yasamStringsStatusCompleted => 'Done';

  @override
  String get yasamStringsStatusDropped => 'Dropped';

  @override
  String get yasamStringsJournalNoEntry => 'No entry for today.';

  @override
  String get yasamStringsJournalRecent => 'Recent entries';

  @override
  String get yasamStringsJournalCaffeine => 'Caffeine (cups)';

  @override
  String get yasamStringsJournalAlcohol => 'Alcohol (units)';

  @override
  String get yasamStringsJournalScreen => 'Screen time';

  @override
  String get yasamStringsJournalOutdoor => 'Time outdoors';

  @override
  String get yasamStringsJournalSocial => 'Social contacts';

  @override
  String get yasamStringsJournalStress => 'Stress level';

  @override
  String get yasamStringsJournalNotes => 'Note';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m min';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '${h}h $r min';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '${h}h';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'Character';

  @override
  String get yasamStringsVisionScreenTitle => 'Vision';

  @override
  String get yasamStringsVisionEmpty => 'No vision written yet.';

  @override
  String get yasamStringsAreaHealth => 'Health';

  @override
  String get yasamStringsAreaWealth => 'Money';

  @override
  String get yasamStringsAreaRelationships => 'Relationships';

  @override
  String get yasamStringsAreaGrowth => 'Growth';

  @override
  String get yasamStringsAreaContribution => 'Contribution';

  @override
  String get yasamStringsAreaLifestyle => 'Lifestyle';

  @override
  String get yasamStringsProjectScreenTitle => 'Project';

  @override
  String get yasamStringsProjectNoSteps => 'No steps yet.';

  @override
  String get yasamStringsProjectSteps => 'Steps';

  @override
  String get yasamStringsFreedomScreenTitle => 'Freedom calculator';

  @override
  String get yasamStringsTemplatesChatHint =>
      'Applying a template by chat is coming soon.';

  @override
  String get financeForecastTitle => 'Next 30/90 days';

  @override
  String get financeForecastRowSub => 'Estimate from your records';

  @override
  String get financeForecastRange30 => '30 days';

  @override
  String get financeForecastRange90 => '90 days';

  @override
  String get financeForecastLoad => 'Subscriptions and bills';

  @override
  String get financeForecastIncome => 'Expected income';

  @override
  String get financeForecastVar => 'Estimated everyday spending';

  @override
  String get financeForecastNet => 'Net';

  @override
  String financeForecastSkipped(int count) {
    return 'Left out of the estimate: $count (no usable date or period)';
  }

  @override
  String get financeForecastEmptyTitle => 'Nothing to estimate yet';

  @override
  String get financeForecastEmptyBody =>
      'Add subscriptions or income with a due date, plus a few days of spending, and an estimate appears here.';

  @override
  String get financeForecastDisclaimer =>
      'This is an estimate, not a certainty. It is based on your saved records and past spending.';

  @override
  String get financeForecastError => 'The estimate could not be loaded.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Likely range: $low to $high';
  }

  @override
  String get financeForecastRangeNote =>
      'A range from your everyday spending over the past 90 days. It is an estimate, so real life may differ.';

  @override
  String get chatClose => 'Close chat';

  @override
  String get chatGuide =>
      'Write, say or photograph what you did today; LifeOS records it. You can also ask about your records here.';

  @override
  String get chatHint => 'Message';

  @override
  String get chatHintAiOff => 'Write now; processed later';

  @override
  String get chatAiOffTitle => 'AI is off right now';

  @override
  String get chatAiOffBody =>
      'I saved what you wrote as a note. When AI is on, I will turn it into a record and ask for your approval.';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pending notes',
      one: '$n pending note',
    );
    return '$_temp0';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pending notes into records',
      one: '$n pending note into a record',
    );
    return 'AI is on. Shall I turn your $_temp0?';
  }

  @override
  String get chatProcessNow => 'Process now';

  @override
  String get chatAdd => 'Add';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get chatReceipt => 'Receipt';

  @override
  String get chatGallery => 'Gallery';

  @override
  String get chatPhotoReceived =>
      'Got your photo. Reading records from images is not connected yet; tell me what it shows and I will record it.';

  @override
  String get chatPhotoLost =>
      'A photo you chose before the app closed could not be kept. Choose it again if you still need it.';

  @override
  String get chatTemporaryStart => 'Start a temporary chat';

  @override
  String get chatTemporaryEnd => 'End the temporary chat';

  @override
  String get chatTemporaryBanner =>
      'Temporary chat: when you leave it, nothing of it stays on this phone. What you save yourself stays, without these words.';

  @override
  String get chatTemporaryToPhone =>
      'Your words go to no one: they are read on this phone only.';

  @override
  String get chatTemporaryToAi =>
      'Your words go to the online AI only when you agree for each message. The LifeOS server keeps no text and no fingerprint of it; for your daily limit it keeps only each request\'s account, id, sign-in session, time, kind, plan, price list, length in tokens, cost and whether it finished.';

  @override
  String get chatTemporaryNotKept =>
      'Not kept: a temporary chat keeps nothing for later. Say it again in a normal chat if you want it saved.';

  @override
  String get chatVoiceStart => 'Dictate';

  @override
  String get chatVoiceStop => 'Stop listening';

  @override
  String get chatSend => 'Send';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n records. I will save them',
      one: '$n record. I will save it',
    );
    return 'I found $_temp0 once you approve:';
  }

  @override
  String get chatApprove => 'Approve';

  @override
  String get chatFix => 'Edit';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n records',
      one: '$n record',
    );
    return '$_temp0 saved.';
  }

  @override
  String get chatNothingApplied =>
      'Nothing could be saved. Your text is kept; you can try again.';

  @override
  String get chatFixHint => 'Edit the message and send it again.';

  @override
  String get chatFixKeptPending =>
      'The box has text; your pending note was kept.';

  @override
  String get chatDeleteNote => 'Delete note';

  @override
  String get chatNoRecords =>
      'I could not turn that into a record. Could you add a bit more detail?';

  @override
  String get chatThinking => 'Thinking…';

  @override
  String get chatUnknownRow => 'Not understood';

  @override
  String get chatSaveFailed =>
      'I could not save the note. Your text is kept; try again.';

  @override
  String get chatTwinSkipped => 'A similar record exists; not added again.';

  @override
  String get chatFailedBeforeWrite =>
      'Could not process it. Nothing was saved.';

  @override
  String get chatKindWater => 'water';

  @override
  String get chatKindSleep => 'sleep';

  @override
  String get chatKindExpense => 'expense';

  @override
  String get chatKindIncome => 'income';

  @override
  String get chatKindMood => 'mood';

  @override
  String get chatKindRecord => 'record';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '\$120 groceries';

  @override
  String get chatExampleIncome => '\$3000 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'I need the exact amount to record this ($names). No record was saved; could you write it again with the amount? Example: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'You wrote: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'The wording looks uncertain (negated, past or future?). Check the raw text and approve only if it is right.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (no unit written; saved as $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Lab value: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: no value written';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: the number is unclear (decimal separator?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: the unit is not $unit; I do not convert units';
  }

  @override
  String chatAskLab(String parts) {
    return 'A lab record needs a clear value and unit. Nothing was saved. $parts. Example: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'morning';

  @override
  String get chatTimingNoon => 'noon';

  @override
  String get chatTimingEvening => 'evening';

  @override
  String get chatMedKindSupplement => 'Supplement';

  @override
  String get chatMedKindMedication => 'Medication';

  @override
  String get chatFreqWeekly => 'weekly';

  @override
  String get chatFreqDaily => 'daily';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return '$kind plan: $name · $dose · $freq$timing · start: today';
  }

  @override
  String chatMedExists(String name) {
    return '$name is already in your plan; not added again.';
  }

  @override
  String get chatHabitFreqDaily => 'daily';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return '$_temp0 a week';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'New habit: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'The habit $name already exists; not added again.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Habit done: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name is already checked today; I wrote nothing.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'New goal: $title · target: $target · area: life';
  }

  @override
  String chatGoalExists(String title) {
    return 'The goal $title is already in the plan; not added again.';
  }

  @override
  String get chatGoalNoPlan =>
      'There is no active quarterly plan; create one first (e.g. create 2026 Q4 plan). I wrote nothing.';

  @override
  String get chatGoalPlanFull =>
      'The active plan already has 4 goals; I did not add another.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Quarterly plan: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'Jan–Mar $year';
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
    return 'Oct–Dec $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'A plan for $title (or an overlapping one) already exists; not added again.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Gratitude journal (today, line $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'Today’s gratitude journal already has 3 lines; I did not overwrite.';

  @override
  String get chatGratitudeExists =>
      'That line is already in today’s gratitude journal; not added again.';

  @override
  String chatMixedLife(String parts) {
    return 'There is more than one entry in one message; I wrote none. Please send these separately: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: no dose written';
  }

  @override
  String get chatAskMedNoName => 'no name';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: no frequency written (daily / weekly)';
  }

  @override
  String get chatAskHabitNoName => 'no habit name written';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: how many days a week (1-7)?';
  }

  @override
  String get chatAskHabitNotFound => 'I could not find a habit with that name';

  @override
  String get chatAskGoalNoName => 'no goal name written';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: the target is not written as a single number (e.g. 12 books)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      'which quarter? (e.g. create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'no gratitude text written (e.g. gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Some details are missing. Nothing was saved. $parts. Example: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: think about the last month. I will ask 10 questions; answer each with a number 0–4 or with the words ($scale). Write \"cancel\" to stop. This is not a diagnosis or medical interpretation.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Question $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'I could not read that as an answer; nothing was saved. Write a number 0–4 or one of the options. Asking the same question again.';

  @override
  String get chatPssCancelled => 'PSS-10 cancelled. Nothing was saved.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 complete. Total: $total/40. I will save it once you approve:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Item $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Total: $total/40 (items 4, 5, 7 and 8 are reverse-scored)';
  }

  @override
  String get chatEditKindMed => 'medication/supplement plan';

  @override
  String get chatEditKindHabit => 'habit';

  @override
  String get chatEditKindGoal => 'goal';

  @override
  String get chatEditKindGratitude => 'gratitude line';

  @override
  String get chatEditKindWater => 'water record';

  @override
  String get chatEditKindSleep => 'sleep record';

  @override
  String get chatEditKindExpense => 'expense record';

  @override
  String get chatEditKindIncome => 'income record';

  @override
  String get chatEditKindMood => 'mood record';

  @override
  String get chatEditKindLab => 'lab record';

  @override
  String get chatEditKindPlan => 'quarterly plan';

  @override
  String get chatEditAnyKind => 'editable record';

  @override
  String get chatEditBulk =>
      'I do not bulk-delete. Name one record (e.g. “delete the last medication”) or erase all data in Settings. I deleted nothing.';

  @override
  String get chatEditLastUntracked =>
      'The last record I wrote is of a kind I cannot delete from chat (water, sleep, expense, mood, labs…); I deleted nothing else. Please delete it on its screen. I changed nothing.';

  @override
  String get chatEditMulti =>
      'You named more than one kind; which one? Say a single kind. I changed nothing.';

  @override
  String get chatEditNeedKind =>
      'What should I fix? Name the kind (e.g. “make the goal 12”, “make the dose 10 mg”). I changed nothing.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'I cannot delete a $kind from chat: it is written to several places and cannot be reversed safely. Please delete it on its screen. I changed nothing.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'I cannot fix a $kind from chat: it is written to several places and cannot be reversed safely. Please fix it on its screen. I changed nothing.';
  }

  @override
  String chatEditNone(String kind) {
    return 'I found no $kind that I wrote from chat in this session. I changed nothing.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'There is more than one record; which should I delete? Reply with a number or name (or “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'There is more than one record; which should I fix? Reply with a number or name (or “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'I did not understand the choice; I changed nothing. Say it again if you like.';

  @override
  String get chatEditCancelled => 'Okay, cancelled; I changed nothing.';

  @override
  String get chatEditChanged =>
      'That record is gone or changed since; I did not touch it.';

  @override
  String get chatEditHabitHasLogs =>
      'This habit has checked days; deleting would erase them irreversibly. Delete it from the Habits screen. I did not touch it.';

  @override
  String get chatEditGoalProgress =>
      'This goal has progress; deleting would erase it. Delete it from the Goals screen. I did not touch it.';

  @override
  String get chatEditNeedDose =>
      'Write the new dose with a unit (e.g. “make the dose 10 mg”). I changed nothing.';

  @override
  String get chatEditNeedNumber =>
      'Write the new value as a single number (e.g. “make the goal 12”). I changed nothing.';

  @override
  String get chatEditDeleteTitle =>
      'Do you confirm deleting this record? It cannot be undone:';

  @override
  String get chatEditFixTitle => 'Do you confirm this change?';

  @override
  String get chatConfirmDelete => 'Delete';

  @override
  String get chatConfirmFix => 'Change';

  @override
  String get chatCancelEdit => 'Cancel';

  @override
  String get chatDeletedOk => 'Deleted.';

  @override
  String get chatFixedOk => 'Changed.';

  @override
  String get chatEditNotDone =>
      'Nothing changed: the record is gone or changed since.';

  @override
  String chatDelRow(String item) {
    return 'To delete: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Health data: removed permanently from your medication plan. This is not medical advice; talk to your doctor before stopping a medication.';

  @override
  String get chatDelTracesRow =>
      'Everything derived from it (day totals, linked entries) is deleted together. This cannot be undone.';

  @override
  String get chatEditBlocked =>
      'I deleted nothing: your own note or factors sit on the same entry. Please delete it on its screen.';

  @override
  String get chatEraseUnfinished =>
      'I started deleting but did not finish. The rest continues the next time the app opens.';

  @override
  String get chatEraseNotStarted =>
      'I could not start deleting, so nothing was deleted. You can try again.';

  @override
  String get chatEraseGone =>
      'This entry is no longer there or has changed since.';

  @override
  String chatFixRow(String item, String to) {
    return 'Will change: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Movie / show';

  @override
  String get chatLifestyleCatRead => 'Book';

  @override
  String get chatLifestyleCatPlay => 'Game';

  @override
  String get chatLifestyleCatHobby => 'Hobby';

  @override
  String get chatLifestyleStatusDone => 'done';

  @override
  String get chatLifestyleStatusProgress => 'in progress';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Lifestyle list: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '“$title” is already in your lifestyle list; not added again.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'I couldn\'t tell the title, so nothing was saved. Example: I watched Severance · I started reading Dune · hobby: chess';

  @override
  String get chatEditKindLifestyle => 'lifestyle entry';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'I can\'t edit a lifestyle entry from chat. Delete it and add it again with the right details. I changed nothing.';

  @override
  String get backupFileUnusable =>
      'This backup file could not be used. Check the file and try again.';

  @override
  String get fullExportRowTitle => 'Download all my data (readable)';

  @override
  String get fullExportIntro =>
      'Get one ZIP file with all your data in plain, readable files. It is for reading your data and taking it elsewhere; it cannot be restored into the app.';

  @override
  String get fullExportWarning =>
      'This file is not encrypted. It contains your health and finance data. Be careful where you save it and who you send it to.';

  @override
  String get fullExportButton => 'Create and share file';

  @override
  String get fullExportWorking => 'Preparing your file…';

  @override
  String get fullExportError =>
      'The file could not be created. Nothing was changed. Try again.';

  @override
  String get fullExportReadme =>
      'LifeOS - readable export of all your data\n=========================================\nThis ZIP is a plain, UNENCRYPTED copy of your data, made so you can read it and take it elsewhere. It contains health and finance information: store it carefully.\n- manifest.json lists every file, its row count and what was left out and why.\n- db/<table>.json: one JSON array per database table.\n- boxes/<box>.json: one JSON array of key and value pairs per app storage box.\n- Secrets, keys, caches and system records are NOT included (see manifest).\n- This file cannot be restored into the app. Use the encrypted transfer file for that.\n';

  @override
  String get consentTitle => 'Permissions';

  @override
  String get consentRequiredBadge => 'Needed for this request';

  @override
  String get consentAiTitle => 'Sending to AI';

  @override
  String get consentAiBody =>
      'Text you write is sent through the LifeOS server to the AI provider to answer you or turn it into entries. It may include health or other sensitive details you wrote, and it is processed in the United States. Once sent, it cannot be recalled.';

  @override
  String get consentAiGrant => 'Allow sending to AI';

  @override
  String get consentAiWithdraw => 'Withdraw AI permission';

  @override
  String get consentAiReconsent => 'Confirm AI permission again';

  @override
  String get consentHealthTitle => 'Health data';

  @override
  String get consentHealthBody =>
      'You allow the data in your health platform to be processed in the app.';

  @override
  String get consentHealthGrant => 'Allow health data';

  @override
  String get consentHealthWithdraw => 'Withdraw health permission';

  @override
  String get consentHealthReconsent => 'Confirm health permission again';

  @override
  String get consentCrashTitle => 'Crash reports';

  @override
  String get consentCrashBody =>
      'When the app crashes, a technical report with no personal content is sent.';

  @override
  String get consentCrashGrant => 'Allow crash reports';

  @override
  String get consentCrashWithdraw => 'Withdraw crash report permission';

  @override
  String get consentCrashReconsent => 'Confirm crash report permission again';

  @override
  String get consentExternalTitle => 'External AI access';

  @override
  String get consentExternalBody =>
      'You allow an external AI tool to access the summaries you choose.';

  @override
  String get consentExternalGrant => 'Allow external access';

  @override
  String get consentExternalWithdraw => 'Withdraw external access permission';

  @override
  String get consentExternalReconsent =>
      'Confirm external access permission again';

  @override
  String get consentUsageTitle => 'Counting the first month';

  @override
  String get consentUsageBody =>
      'Helps us see whether LifeOS is useful in the first month. Only four marks go to our server: your first saved entry, and whether you open the app again the next day, on days 7 to 13 and on days 30 to 36, each with the week you began and the day it reaches us. They are tied to your account and kept for at most 90 days. You are counted only if you allow it by the day of your first entry. No content, no amounts, no health data. If you turn it off, what was sent is removed the next time the app reaches our server while you are signed in, and this account is not counted again. The app works the same either way.';

  @override
  String get consentUsageGrant => 'Allow counting';

  @override
  String get consentUsageWithdraw => 'Stop counting';

  @override
  String get consentUsageReconsent => 'Confirm counting again';

  @override
  String get consentNotNow => 'Not now';

  @override
  String get consentStatusNotAsked => 'Off';

  @override
  String get consentStatusGranted => 'On';

  @override
  String get consentStatusWithdrawn => 'Withdrawn';

  @override
  String get consentStatusNeedsReconsent =>
      'The text changed, please confirm again';

  @override
  String get consentStatusOtherAccount => 'Off for this account';

  @override
  String get consentScopeFinance => 'Finance text';

  @override
  String get consentScopeRelationships => 'Relationship notes';

  @override
  String get consentAiTasksTitle => 'AI features';

  @override
  String get consentTaskAsk => 'Chat';

  @override
  String get consentTaskJournalExtract => 'Entries from journal';

  @override
  String get consentTaskMetricsExtract => 'Entries from measurements';

  @override
  String get consentTaskOpen => 'On';

  @override
  String get consentTaskClosed => 'Off';

  @override
  String get consentExtractionNeedsBoth =>
      'This feature needs both health and finance permissions; if either is missing it stays off.';

  @override
  String get consentGrantFinance => 'Allow finance text';

  @override
  String get consentGrantRelationships => 'Allow relationship notes';

  @override
  String get consentOutcomeSignedOut => 'Sign in first to use this permission.';

  @override
  String get consentOutcomeStorageFailed =>
      'The choice could not be saved; the permission was not turned on.';

  @override
  String get consentOutcomeServerPending =>
      'Saved, but it could not reach the server; it will be retried when the app reopens, when you sign in again or when this screen opens.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'The permission was turned off but the record could not be stored; check again when the app reopens.';

  @override
  String get privacyConsentCardTitle => 'Permissions';

  @override
  String get privacyConsentCardBody =>
      'See and change what LifeOS may do with AI, health data, crash reports and external access. Each permission is separate and stays off until you turn it on.';

  @override
  String get privacyConsentCardButton => 'Manage permissions';

  @override
  String get appFailureNetworkWhat =>
      'You\'re offline, so this couldn\'t reach the internet.';

  @override
  String get appFailureNetworkSafe => 'Your data is safe on this device.';

  @override
  String get appFailureNetworkAction => 'Check your connection and try again.';

  @override
  String get appFailureSessionWhat => 'Your session has ended.';

  @override
  String get appFailureSessionSafe => 'Nothing you saved here was lost.';

  @override
  String get appFailureSessionAction => 'Sign in again to continue.';

  @override
  String get appFailureRateLimitedWhat => 'Too many requests in a short time.';

  @override
  String get appFailureRateLimitedSafe => 'Your data is safe on this device.';

  @override
  String get appFailureRateLimitedAction => 'Wait a moment, then try again.';

  @override
  String get appFailureConflictWhat =>
      'This changed somewhere else at the same time.';

  @override
  String get appFailureConflictSafe =>
      'The two versions clashed; the version on this device is still there.';

  @override
  String get appFailureConflictAction =>
      'Reload to see the latest version, then redo your edit if needed.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'We couldn\'t confirm whether this went through.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'Your entry is still on this device.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Check your list before doing it again; it may already be saved.';

  @override
  String get appFailureStorageWhat =>
      'This device couldn\'t read or write its protected storage.';

  @override
  String get appFailureStorageSafe => 'We didn\'t delete anything.';

  @override
  String get appFailureStorageAction =>
      'Free up space or restart the app, then try again.';

  @override
  String get appFailureValidationWhat => 'Some of the details aren\'t valid.';

  @override
  String get appFailureValidationSafe =>
      'Nothing was saved yet, and nothing was lost.';

  @override
  String get appFailureValidationAction => 'Fix the details and try again.';

  @override
  String get appFailureUnknownWhat => 'Something unexpected went wrong.';

  @override
  String get appFailureUnknownSafe =>
      'Nothing was deleted; your last change may not have been saved.';

  @override
  String get appFailureUnknownAction =>
      'Restart the app. If it keeps happening, contact support.';

  @override
  String get consentCardTitle => 'Permission needed';

  @override
  String consentCardBody(String classes) {
    return 'This request includes $classes data. You need to allow it before it can be sent.';
  }

  @override
  String get consentCardOpen => 'Open permissions';

  @override
  String get consentCardClassNormal => 'everyday';

  @override
  String get consentCardClassHealth => 'health';

  @override
  String get consentCardClassFinance => 'finance';

  @override
  String get consentCardClassRelationships => 'relationship';

  @override
  String get settingsGroupAccount => 'Account';

  @override
  String get settingsGroupMyData => 'My data';

  @override
  String get settingsGroupPrivacyConsent => 'Privacy and consent';

  @override
  String get settingsGroupAppearanceLanguage => 'Appearance and language';

  @override
  String get settingsGroupSubscription => 'Subscription';

  @override
  String get nehirTabToday => 'Today';

  @override
  String get nehirTabDiscover => 'Discover';

  @override
  String get nehirTabInsights => 'Insights';

  @override
  String get nehirTabMe => 'Me';

  @override
  String get nehirZoomLabel => 'View';

  @override
  String get nehirZoomDay => 'Day';

  @override
  String get nehirZoomWeek => 'Week';

  @override
  String get nehirZoomMonth => 'Month';

  @override
  String get nehirTodayButton => 'Today';

  @override
  String get nehirGoToDate => 'Go to date';

  @override
  String get nehirPastInfo =>
      'Past day: view only. Complete/Skip is available for today.';

  @override
  String get nehirFutureInfo =>
      'Future day: view only. Complete/Skip is available for today.';

  @override
  String get nehirStatusPlanned => 'Planned';

  @override
  String get nehirStatusDetected => 'Detected · awaiting confirmation';

  @override
  String get nehirStatusConfirmed => 'Confirmed';

  @override
  String get nehirStatusDone => 'Done';

  @override
  String get nehirStatusDevice => 'From device';

  @override
  String get nehirStatusSkipped => 'Skipped';

  @override
  String get nehirStatusPrefix => 'Status';

  @override
  String get nehirComplete => 'Complete';

  @override
  String get nehirSkip => 'Skip';

  @override
  String get nehirGroupUntimed => 'Any time';

  @override
  String get nehirEmptyDay => 'Nothing recorded for this day';

  @override
  String get nehirEmptyDayHint =>
      'It shows up here when you add a routine or confirm an entry.';

  @override
  String get nehirEmptyWeek => 'Nothing recorded this week';

  @override
  String get nehirLoadError => 'Could not read records';

  @override
  String get nehirSourceManual => 'Entered by you';

  @override
  String get nehirSourceImport => 'Imported';

  @override
  String get nehirSourceHealth => 'Health data';

  @override
  String get nehirSourceCalendar => 'Calendar';

  @override
  String get nehirSourcePhoto => 'Photo';

  @override
  String get nehirSourceAi => 'Parsed from text';

  @override
  String get nehirSourcePrefix => 'Source';

  @override
  String get nehirRoutineSource => 'Routine';

  @override
  String get nehirAreasTitle => 'Areas';

  @override
  String get nehirAreaFinance => 'Finance';

  @override
  String get nehirAreaHealth => 'Health';

  @override
  String get nehirAreaEducation => 'Education and work';

  @override
  String get nehirAreaLife => 'Life';

  @override
  String get nehirAreaAssets => 'Assets';

  @override
  String get nehirKindExpense => 'Expense';

  @override
  String get nehirKindIncome => 'Income';

  @override
  String get nehirKindWater => 'Water';

  @override
  String get nehirKindSleep => 'Sleep';

  @override
  String get nehirKindCaffeine => 'Caffeine';

  @override
  String get nehirKindWorkout => 'Workout';

  @override
  String get nehirKindSteps => 'Steps';

  @override
  String get nehirKindMood => 'Mood';

  @override
  String get nehirKindBill => 'Bill';

  @override
  String get nehirKindAppointment => 'Appointment';

  @override
  String get nehirKindWarranty => 'Warranty';

  @override
  String get nehirKindReceipt => 'Receipt';

  @override
  String get nehirKindUnknown => 'Unknown';

  @override
  String get nehirInputHint => 'Tell or ask…';

  @override
  String get nehirSend => 'Send';

  @override
  String get nehirNotUnderstood =>
      'I did not understand that. Try an entry (e.g. \"450 TL at the market today\") or a question (e.g. \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'I cannot answer that from your local records. You can only ask about confirmed bills, appointments and warranties.';

  @override
  String get nehirClose => 'Close';

  @override
  String get nehirAnswerSources => 'Source records';

  @override
  String get nehirAskedLabel => 'Your question';

  @override
  String get nehirNoWriteNote => 'The question was not saved.';

  @override
  String nehirPendingTitle(int n) {
    return '$n awaiting confirmation';
  }

  @override
  String get nehirPendingNote =>
      'Drafts are not records: until you confirm they appear in no summary. They stay when the app closes.';

  @override
  String get nehirUnderstood => 'What I understood';

  @override
  String get nehirFieldKind => 'Type';

  @override
  String get nehirFieldAmount => 'Amount';

  @override
  String get nehirFieldDate => 'Date';

  @override
  String get nehirDateMissing => 'Date? (not chosen)';

  @override
  String get nehirDateAskHint => 'This type needs a date; choose it with Fix.';

  @override
  String get nehirDateIsSelectedDay => 'selected day';

  @override
  String get nehirTimeNote =>
      'Time is not stored separately; it stays in the raw text.';

  @override
  String get nehirConfirm => 'Confirm';

  @override
  String get nehirFix => 'Fix';

  @override
  String get nehirDiscard => 'Discard';

  @override
  String get nehirCheckedLabel => 'I checked it, it is right';

  @override
  String get nehirLowConfidence => 'Low confidence: check the amount and date.';

  @override
  String get nehirDetectedNotDone =>
      'Only detected; not a record until you confirm.';

  @override
  String get nehirTwinTitle => 'A similar record already exists.';

  @override
  String get nehirTwinAdd => 'Add anyway';

  @override
  String get nehirSavedDuplicate =>
      'This record already existed; it was not written again.';

  @override
  String get nehirRejectedWrite =>
      'Could not save (invalid value). Nothing was saved.';

  @override
  String get nehirCurrencyMismatch =>
      'The currency does not match your profile; nothing was saved.';

  @override
  String nehirCurrencyUnclear(String button) {
    return 'Currency not understood (supported: TRY, USD, EUR); it will not be saved. Use $button to change the text.';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'Your text says $textCode, your profile is $profileCode; it is not saved unless the unit is changed. Use $button to change the amount or text.';
  }

  @override
  String get nehirWriteError => 'An error occurred; the entry was rolled back.';

  @override
  String get nehirSavedOk => 'Saved.';

  @override
  String get nehirFutureMeasureNote =>
      'No entries on a future day, plans only: an actual expense/measurement is not saved on a future day. Pick today or a past day.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Will be saved on $target.';
  }

  @override
  String get nehirFixTitle => 'Fix the entry';

  @override
  String get nehirAmountField => 'Amount / value';

  @override
  String get nehirPickDate => 'Pick date';

  @override
  String get nehirSave => 'Save';

  @override
  String get nehirInvalidAmount => 'Enter a valid number.';

  @override
  String get nehirDetailTitle => 'Entry details';

  @override
  String get nehirDetailRaw => 'Raw text';

  @override
  String get nehirDetailConfirmedAt => 'Confirmed at';

  @override
  String get nehirDetailConfidence => 'Confidence';

  @override
  String get nehirDetailEdits => 'Edit history';

  @override
  String get nehirDetailNoEdits => 'No edits';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
      zero: 'no records',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Try again in about $seconds seconds.',
      one: 'Try again in about 1 second.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Try again in about $minutes minutes.',
      one: 'Try again in about 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'A question for you';

  @override
  String smartQuestionShift(String metric) {
    return 'Today’s “$metric” looks different from your usual. You can add a note in chat.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'You usually note “$metric”, but not yet today. You can add it in chat.';
  }

  @override
  String get smartQuestionAnswer => 'Open chat';

  @override
  String get smartQuestionDismiss => 'Not now';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric today';
  }

  @override
  String get guestMemoryTitle => 'Move the guest memory to your account?';

  @override
  String get guestMemoryWhat =>
      'While you used this phone without signing in, LifeOS built a memory in the guest area: notes from your entries, the links between them, and facts and insights about you.';

  @override
  String guestMemoryCount(int count) {
    return 'Entries that can move: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Staying in the guest area, because your account has its own entry for the same thing or its memory is full: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'To: this account';

  @override
  String guestMemoryToAccount(String account) {
    return 'To: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'If you move them, they belong only to this account and leave the guest area. This can’t be undone.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'If you keep them separate, nothing changes. You can still move them later in Settings, under “$screen”.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Money records stay in the guest area either way. Facts about money in the memory move with it.';

  @override
  String get guestMemoryRecordsHere =>
      'If the guest area had a profile, journal or health entries, they already belong to this account.';

  @override
  String get guestMemoryRecordsStay =>
      'The guest area’s profile, journal and health entries stay in the guest area.';

  @override
  String get guestMemoryKeep => 'Keep separate';

  @override
  String get guestMemoryMove => 'Move to my account';

  @override
  String get guestMemoryMoved => 'The guest memory is now in your account.';

  @override
  String get guestMemoryUnfinished =>
      'The move isn’t finished yet. LifeOS will complete it by itself.';

  @override
  String get guestMemoryNotMoved =>
      'Nothing was moved. You can try again in Settings.';

  @override
  String get guestMemoryCardTitle => 'Memory in the guest area';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price per month';
  }

  @override
  String get pw2TermsRenewal =>
      'Renews automatically every month until you cancel.';

  @override
  String get pw2TermsTrialEnd =>
      'If the store offers you a free trial, it becomes a paid monthly subscription when it ends, unless you cancel in time: at least 24 hours before the end on the App Store, before the end on Google Play.';

  @override
  String get pw2TermsCancel =>
      'You can cancel at any time under Subscriptions in the App Store or Google Play. Removing the app does not cancel the subscription.';

  @override
  String get pw2TermsImmediateStart =>
      'By buying, you ask for Premium to start immediately. Where the law provides for it, your right of withdrawal may then no longer apply. Your mandatory rights remain unaffected.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Up to $count AI requests a day.';
  }

  @override
  String get rk1Title => 'Your recovery code';

  @override
  String get rk1Why =>
      'With this code you can open your synced data on a new phone, even if your old one is gone.';

  @override
  String get rk1Keep =>
      'Write the code on paper and keep it somewhere other than your phone. A password manager that you can also open without this phone works too.';

  @override
  String get rk1Avoid =>
      'Do not take a screenshot, do not keep the code in a note on this phone and do not send it to anyone. Nobody from our team will ever ask you for it.';

  @override
  String get rk1Lost =>
      'If you lose the code but your data still opens on one of your phones, create a new code there. If you have no such phone either, nobody can open your synced data, not even us.';

  @override
  String get rk1Seen =>
      'Someone may have seen your old code. This new code replaces it: what you sync from now on is closed to the old code. For at least a week, the old code together with your account sign-in still opens what was synced before today, so keep your sign-in safe. Your other phones are signed out and stop syncing until you approve them again. Data someone already copied cannot be taken back.';

  @override
  String get rk1Confirm =>
      'Enter the code once more so we can check that you have written it down correctly.';

  @override
  String get rk1Invalid =>
      'That does not look like a recovery code. Check it and try again.';

  @override
  String get rk1Newer =>
      'This code was made by a newer version of LifeOS. Update the app on this phone and try again.';

  @override
  String get syncNeedsPairing =>
      'Your account already has encrypted data. To open it on this phone, approve this phone on a phone that already syncs, or enter your recovery code. Nothing was changed or sent.';

  @override
  String get syncRootConflict =>
      'This phone holds a different key than your account. Sync has stopped so that nothing is overwritten. Your data on this phone stays.';

  @override
  String get pairingCompareTitle => 'Add a new phone?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device” asks to open your synced data. Say yes only if that phone shows the same code: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'This request was already used. Start again on the new phone.';

  @override
  String get pairingRefusedExpired =>
      'This request has expired. Start again on the new phone.';

  @override
  String get pairingRefusedChanged =>
      'Something in this request has changed, so nothing was shared. Start again on the new phone.';

  @override
  String get pairingRefusedForeign =>
      'This request belongs to another account.';

  @override
  String get pairingRefusedRepeated =>
      'This phone already has access to your synced data.';

  @override
  String get pairingRefusedNotConfirmed =>
      'Nothing was shared because the codes were not confirmed.';

  @override
  String get aiSourceFieldAmount => 'Amount';

  @override
  String get aiSourceFieldCurrency => 'Currency';

  @override
  String get aiSourceFieldUnit => 'Unit';

  @override
  String get aiSourceFieldType => 'Type';

  @override
  String get aiSourceFieldPerson => 'Person';

  @override
  String get aiSourceFieldDay => 'Day';

  @override
  String get aiSourceFieldTime => 'Time';

  @override
  String aiSourceNotInText(String field) {
    return '$field: not in your words';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Confirm $field: $value';
  }

  @override
  String get aiSourceRefused =>
      'Not saved: this part gives the assistant orders';

  @override
  String get routePlanNotSaved =>
      'That sounds like a plan, so nothing was saved. Write it again once it has happened.';

  @override
  String get routeNegationNotSaved =>
      'You said it did not happen, so nothing was saved.';

  @override
  String get routeChangeAsk =>
      'To change an earlier entry, open it and correct or delete it there. Nothing new was saved.';

  @override
  String get routeQuestionOffline =>
      'I can\'t answer questions while AI is off. Nothing was saved from the question.';

  @override
  String get storyWorkoutCardio => 'Cardio';

  @override
  String get storyWorkoutStretch => 'Stretching';

  @override
  String get storyWorkoutStrength => 'Strength';

  @override
  String get storyWorkoutOther => 'Other workout';

  @override
  String get storyMealBreakfast => 'Breakfast';

  @override
  String get storyMealLunch => 'Lunch';

  @override
  String get storyMealDinner => 'Dinner';

  @override
  String get storyMealSnack => 'Snack';

  @override
  String get storyBodyWeight => 'Weight';

  @override
  String get storyBodyFat => 'Body fat';

  @override
  String get storyBodyWaist => 'Waist';

  @override
  String get storyBodyHips => 'Hips';

  @override
  String get storyBodyChest => 'Chest';

  @override
  String get storyBodyNeck => 'Neck';

  @override
  String get storyVitalsPulse => 'Pulse';

  @override
  String get storyVitalsRestingPulse => 'Resting pulse';

  @override
  String get storyVitalsPressure => 'Blood pressure';

  @override
  String get srcStateNotConnected => 'Not connected';

  @override
  String get srcStateReading => 'Reading…';

  @override
  String get srcStateOk => 'Read';

  @override
  String get srcStatePartial => 'Read in part: some types are not allowed';

  @override
  String get srcStateRefused => 'Access refused';

  @override
  String get srcStateRevoked => 'Access taken back';

  @override
  String get srcStateCancelled => 'Cancelled';

  @override
  String get srcStateError => 'Could not read';

  @override
  String get srcStatePaused => 'Paused';

  @override
  String get srcNeverRead => 'Not read yet';

  @override
  String srcLastRead(String time) {
    return 'Last read: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'New $newCount · Saved before $known · To check $conflicts · Not read $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Undone by you: $count';
  }

  @override
  String get srcReadNow => 'Read now';

  @override
  String get srcPause => 'Pause';

  @override
  String get srcForget => 'Forget';

  @override
  String get storyTrackerExists =>
      'You already have a measurement with this name. Nothing new is added.';

  @override
  String get storyTrackerUnitDiffers =>
      'Your measurement with this name uses another unit. Check the unit.';

  @override
  String get storyTrackerUnchecked =>
      'Your measurements could not be read just now, so this one cannot be added yet.';

  @override
  String get storyTrackerLimit =>
      'You have reached the number of active measurements. Archive one to add another.';

  @override
  String storyBubbleExample(String text) {
    return 'Example, nothing is saved: $text';
  }

  @override
  String get storyBubbleClose => 'Close suggestion';

  @override
  String get storyOriginTitle => 'From your words';

  @override
  String get storyOriginSaid => 'In your words';

  @override
  String get storyOriginFromSource => 'From a connected source';

  @override
  String get storyOriginInferred => 'Some values filled in by the app';

  @override
  String get storyOriginComputed => 'Made by the app from other records';

  @override
  String get storyOriginUnconfirmed => 'Saved without asking';

  @override
  String get storyRoutineStateDone => 'Done';

  @override
  String get storyRoutineStateSkipped => 'Skipped';

  @override
  String get storyRoutineFreqDaily => 'Every day';

  @override
  String get storyRoutineFreqWeekdays => 'Weekdays';

  @override
  String get storyRoutineFreqDays => 'Certain days';

  @override
  String get storyRoutineMinutesRange =>
      'Minutes must be a whole number from 1 to 1440.';

  @override
  String get storyRoutineTimeNotATime => 'That is not a time of day.';

  @override
  String get storyRoutineDaysAsked => 'Which days?';

  @override
  String get storyRoutineWhich =>
      'Which routine? None of yours matched these words.';

  @override
  String get stripSave => 'Save';

  @override
  String get stripDrop => 'Drop';

  @override
  String get stripFix => 'Fix';

  @override
  String get stripUndo => 'Undo';

  @override
  String get stripSaveAgain => 'Save again';

  @override
  String get stripSaved => 'Saved';

  @override
  String get stripSavedWithoutAsking => 'Saved without asking';

  @override
  String get stripDropped => 'Dropped, nothing saved';

  @override
  String get stripUndone => 'Undone';

  @override
  String get stripRefused =>
      'Not saved: these values came from instructions, not from what you said.';

  @override
  String get stripFailed =>
      'Not saved yet. Try again; it cannot be saved twice.';

  @override
  String get stripAsked => 'not said';

  @override
  String stripCheckField(String field) {
    return 'Check $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Other reading ($n of $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Already saved: $summary';
  }

  @override
  String get stripKeepExisting => 'Keep the saved one';

  @override
  String get stripKeepBoth => 'Keep both';

  @override
  String get stripReplace => 'Replace';

  @override
  String get stripCurrencyUnclear =>
      'The currency is not clear, so this is not saved.';

  @override
  String stripFromSource(String source) {
    return 'From $source';
  }

  @override
  String get stripNoteDuplicate => 'Already saved once; nothing new was saved.';

  @override
  String get stripNoteForeignOwner =>
      'Another account is open now; nothing was changed.';

  @override
  String get stripNoteNoGate =>
      'Saving here is not ready on this phone yet; nothing was saved.';

  @override
  String get stripNoteInterfered =>
      'This record was changed after saving; nothing was undone.';

  @override
  String get stripNoteExpired => 'It is too late to undo this here.';

  @override
  String get stripNoteRejected => 'A value is not valid; nothing was saved.';

  @override
  String get stripNoteNotUnderstood =>
      'Not understood; nothing was saved from it.';

  @override
  String get stripKindExpense => 'Expense';

  @override
  String get stripKindMeasure => 'Measurement';

  @override
  String get stripKindPerson => 'Person';

  @override
  String get stripFieldPersonName => 'Name';

  @override
  String get stripFieldPersonCard => 'Which person?';

  @override
  String get stripPersonNew => 'A new person';

  @override
  String get stripFieldAmount => 'Amount';

  @override
  String get stripFieldDay => 'Day';

  @override
  String get stripFieldTime => 'Time';

  @override
  String get stripFieldValue => 'Value';

  @override
  String get stripFieldNote => 'Note';

  @override
  String get stripCurrency => 'Currency';

  @override
  String get stripInvalid => 'That is not a valid value.';

  @override
  String get stripFixCancel => 'Cancel';

  @override
  String get stripFixDone => 'Done';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Undone: $n records were taken back.',
      one: 'Undone: 1 record was taken back.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Send again';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'This note may already be saved (the app closed while saving it): \"$text\". Check it, then send it again or delete it.';
  }

  @override
  String get stripKeepSeparately => 'Keep separately';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Rule: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Saved movements with these words: $matching. Already in this category: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'In another category, left as they are for you to review: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Only new movements get this category; saved ones do not change.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Not saved yet: first look at the preview of this rule.';

  @override
  String get storyFinanceRuleConflict =>
      'These words already go to another category. Keep one rule first.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Name a shop or a word of the note; a rule for every movement is not made.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Budget: $category · $amount a month';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Only the limit is saved; your spending is counted from your movements.';

  @override
  String get storyBudgetMonthOnly =>
      'Budgets are kept per month. Give the monthly amount; nothing is converted for you.';

  @override
  String storyBudgetExists(String category) {
    return '$category already has a budget. Replace it or keep it; a second one is not made.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Savings goal: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Saved to your money goals, not to your life goals.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'This goal is kept in $currency. A change in another currency is not made, and nothing is converted.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name already has a savings goal. Replace it or keep it; a second one is not made.';
  }

  @override
  String get storyCategoryExists =>
      'You already have a category with this name. Nothing new is added.';

  @override
  String get storyCategoryUnchecked =>
      'Your categories could not be read just now, so this one cannot be added yet.';

  @override
  String get storyCategoryLimit =>
      'You have reached the number of active categories. Archive one to add another.';

  @override
  String get storyPlanCategoryNotFound =>
      'You have no category with this name. A plan is added only to a category you already have.';

  @override
  String get storyPlanUnchecked =>
      'Your categories and plans could not be read just now, so this plan cannot be added yet.';

  @override
  String get storyPlanExists =>
      'You already have this plan. Nothing new is added.';

  @override
  String get settingsDeleteNotDoneTitle => 'Account deletion not confirmed';

  @override
  String get settingsDeleteNotDoneBody =>
      'Deletion on our server failed or could not be confirmed. Your records on this phone were not erased; only keys you had entered yourself for outside data services were removed, so add them again if you use them. Your account and its data on our server are most likely still there too, unless the server had already deleted all or part of them before the connection dropped or its answer arrived. Try again later. If it keeps failing, write to support.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'The deletion could not be confirmed. Your data on this phone stays: nothing is erased until our server confirms the deletion, and the app asks it again the next time it starts, as long as you are still signed in to this account. Try again. Keys you entered yourself for outside data services may already be removed.';

  @override
  String get ageGateEraseGuestData => 'Erase my data on this phone';

  @override
  String get guestEraseDialogTitle => 'Erase data on this phone';

  @override
  String get guestEraseDialogIntro =>
      'You are not signed in. If you have an account, it stays. To delete it, sign in first. Your records are only on this phone. If you erase them:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Your records in the app on this phone are erased, and so are keys you entered yourself for outside data services.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• The app\'s own backups on this phone may be erased too.';

  @override
  String get guestEraseButton => 'Erase';

  @override
  String get guestErasedSnack => 'Your records on this phone were erased.';

  @override
  String get guestEraseFailedSnack =>
      'Erasing did not finish. Part of the data may already be gone. Try again.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Another account is signed in now, so the deletion did not continue.';

  @override
  String get settingsDeleteStoppedBody =>
      'Your account has been deleted from our server. Erasing your records on this phone did not finish; one of them may be unreadable. Try again first. If it stops again, you can erase everything the app has on this phone.';

  @override
  String get settingsEraseEverythingButton => 'Erase everything on this phone';

  @override
  String get settingsEraseEverythingIntro =>
      'Everything the app keeps on this phone is erased, and the app starts again from setup. Nothing else on the phone is touched.';

  @override
  String get settingsEraseEverythingOthers =>
      '• This includes the guest area and the records of other accounts used on this phone, if there are any. Records kept only on this phone cannot be brought back.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Subscription: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'An expected renewal, not a payment: nothing is counted as spent.';

  @override
  String storySubscriptionExists(String name) {
    return '$name is already saved. Replace its amount and day or keep it; a second one is not made.';
  }

  @override
  String get storySubscriptionNoDay =>
      'No charge day was said; it stays empty until you give one.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Holding: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'This is the amount you told. LifeOS looks up no market price.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Your portfolio is kept in $currency. Give the amount in $currency; nothing is converted.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name is already in your portfolio. Replace what you told or keep it; a second one is not made.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'New thing: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Warranty of $name until $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Reminder for $name: $due';
  }

  @override
  String get storyAssetChooseThing =>
      'Which of your things is it? Nothing is saved until you choose one.';

  @override
  String get storyAssetNoThing =>
      'None of your things fits. Add the thing first; nothing was saved.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name already has this reminder. Replace its date or keep it; a second one is not made.';
  }

  @override
  String get storyStudyTypeCourse => 'Course';

  @override
  String get storyStudyTypeBook => 'Book';

  @override
  String get storyStudyNameTooLong =>
      'This name is too long. Use at most 80 characters.';

  @override
  String get srcErrSignRule =>
      'Choose how this statement shows money out: with a minus or with a plus.';

  @override
  String get srcErrCurrency => 'Choose the currency of this statement.';

  @override
  String get srcErrEncrypted =>
      'This file is protected with a password. Nothing was read.';

  @override
  String get srcErrNotStatement =>
      'This file could not be read as a statement. Nothing changed.';

  @override
  String get srcErrNoTextPdf =>
      'This PDF has no text, it looks like a scan. Nothing was read.';

  @override
  String get srcErrTooLarge => 'This file is too large. Nothing was read.';

  @override
  String get srcErrAccount => 'Choose which account this statement belongs to.';

  @override
  String get srcErrDateOrder =>
      'Choose how the dates of this statement are written: day first or month first.';

  @override
  String get storyTaskStateOpen => 'To do';

  @override
  String get storyTaskStateDone => 'Done';

  @override
  String get storyTaskDayPast =>
      'This day is before the day you wrote it. Choose that day or a later one.';

  @override
  String get storyTaskDayWeek =>
      'This day is not in the week you named. Choose a day of that week.';

  @override
  String get storyTaskCloseOnly =>
      'This is saved only when it finishes one of your open tasks.';

  @override
  String get recordsPdfButton => 'Create readable PDF';

  @override
  String get recordsPdfHint =>
      'Or get all your records as one PDF to read or print: grouped by kind and day, free and not encrypted.';

  @override
  String get recordsPdfExportRow => 'Readable PDF of all my records (free)';

  @override
  String get recordsPdfTitle => 'My records';

  @override
  String get recordsPdfFileIntro =>
      'This file holds your own records from LifeOS. It is not encrypted: keep it somewhere safe.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Created $date';
  }

  @override
  String get recordsPdfContents => 'Contents';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'Profile';

  @override
  String get recordsPdfGroupToday => 'Days, notes and summaries';

  @override
  String get recordsPdfGroupRoutines => 'Routines and habits';

  @override
  String get recordsPdfGroupGoals => 'Goals';

  @override
  String get recordsPdfGroupHealth => 'Health';

  @override
  String get recordsPdfGroupNutrition => 'Nutrition';

  @override
  String get recordsPdfGroupEducation => 'Learning';

  @override
  String get recordsPdfGroupFinance => 'Money';

  @override
  String get recordsPdfGroupBelongings => 'Belongings and vehicles';

  @override
  String get recordsPdfGroupMemory => 'Memory';

  @override
  String get recordsPdfGroupRecords => 'Records';

  @override
  String get recordsPdfGroupSettings => 'Settings';

  @override
  String get recordsPdfGroupHistory => 'History and kept copies';

  @override
  String get recordsPdfGroupOther => 'Other records';

  @override
  String get recordsPdfNoDate => 'No date';

  @override
  String get recordsPdfDeleted => 'Deleted';

  @override
  String get recordsPdfNotInFile => 'not in this file';

  @override
  String get recordsPdfBinary => 'file content (in the ZIP export)';

  @override
  String get recordsPdfUnreadableValue =>
      'could not be read (in the ZIP export)';

  @override
  String get recordsPdfUnmapped =>
      'These kinds have no place yet; their records are under \"Other records\":';

  @override
  String get recordsPdfIncomplete =>
      'These kinds could not be read and are not in this file:';

  @override
  String get recordsPdfYes => 'yes';

  @override
  String get recordsPdfNo => 'no';

  @override
  String get recordsPdfScriptNote =>
      'Some text uses a script this PDF cannot draw. The readable ZIP export holds it exactly.';

  @override
  String searchTabRecords(int count) {
    return 'History ($count)';
  }

  @override
  String get searchReadyTitle => 'Ready views';

  @override
  String get searchReadyWeek => 'Last 7 days';

  @override
  String get searchReadyMoney => 'Finance, last 30 days';

  @override
  String get searchReadyHealth => 'Health, last 7 days';

  @override
  String get searchRecordGone => 'This record can no longer be shown.';

  @override
  String get searchRecordRelated => 'Related records';

  @override
  String get searchRecordOpenPlace => 'Open where it is saved';

  @override
  String searchAnswerTotal(String amount) {
    return 'Total of these records: $amount';
  }

  @override
  String get storyHistoryOpen => 'Saved from your words';

  @override
  String get storyHistoryTitle => 'Saved from your words';

  @override
  String get storyHistoryEmpty => 'Nothing has been saved from your words yet.';

  @override
  String get storyHistorySaved => 'Saved';

  @override
  String get storyHistoryChanged => 'Corrected';

  @override
  String get storyHistoryDeleted => 'Deleted';

  @override
  String get storyHistoryCorrect => 'Correct';

  @override
  String get storyHistoryDeleteAsk =>
      'Delete this record? You can undo it right after.';

  @override
  String get storyHistoryDone => 'Done';

  @override
  String get storyHistoryNotDone =>
      'This could not be changed. Nothing was saved.';

  @override
  String get storyHistoryUndoLate =>
      'It was changed again since. Nothing was taken back.';

  @override
  String get storyHistoryAmount => 'Amount';

  @override
  String get storyHistoryNote => 'Note';

  @override
  String get storyHistoryWords => 'Or write the correction';

  @override
  String get storyHistoryValueOther => 'One more detail is saved';

  @override
  String get sickDayMark => 'I\'m sick today';

  @override
  String get sickDayMarked => 'You marked today as a sick day.';

  @override
  String get sickDayUnmark => 'Remove the mark';

  @override
  String get sickDayAsk =>
      'Would you like to put any of these off? Nothing moves unless you say so.';

  @override
  String get sickDayHow =>
      'Tasks and programmes move to tomorrow. Routines are skipped for today only.';

  @override
  String get sickDayPutOff => 'Put off the ticked ones';

  @override
  String get sickDayKeep => 'Keep everything';

  @override
  String sickDayCount(int count) {
    return 'Put off today: $count';
  }

  @override
  String get sickDayNotAll =>
      'Not everything could be put off. What is left is still listed here.';

  @override
  String get storyTasksOpen => 'To do';

  @override
  String get storyTasksDone => 'Done today';

  @override
  String get storyTasksLater => 'Later';

  @override
  String get assistantSaveSettingTitle => 'Siri can save';

  @override
  String get assistantSaveSettingSub =>
      'Words you say to Siri go into the chat box. Nothing is saved without your yes.';

  @override
  String get assistantMemorySettingTitle => 'Siri can ask your memory';

  @override
  String get assistantMemorySettingSub =>
      'Opens the app with your question. Answers come only from your own records, with their sources, and never while the phone is locked.';

  @override
  String get periodAiAsk => 'Let AI pick the highlights';

  @override
  String get periodAiLabel =>
      'Picked by AI · every number computed from your records';

  @override
  String get periodAiNothing => 'Nothing here can be shown with its proof.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, number of records: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: $value in total';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: $value on average';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: lowest $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: highest $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return 'Sources: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'Transactions';

  @override
  String get lifeTextFinUpcomingTitle => 'Upcoming payments';

  @override
  String get lifeTextFinTxDetailTitle => 'Transaction';

  @override
  String get lifeTextFinLoadError => 'Could not load.';

  @override
  String get lifeTextFinSectionsLabel => 'Sections';

  @override
  String get lifeTextFinRulesRow => 'Category rules';

  @override
  String get lifeTextFinCashflowRow => 'Cash flow';

  @override
  String get lifeTextFinRemaining => 'Remaining';

  @override
  String get lifeTextFinOver => 'Over';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · remaining';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'Last month, same day';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ $amount less than last month so far';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ $amount more than last month so far';
  }

  @override
  String get lifeTextFinNoMonthActivity => 'No activity this month yet.';

  @override
  String get lifeTextFinDueTitle => 'Due now';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title was logged.';
  }

  @override
  String get lifeTextFinGoalsSection => 'Savings and investment goals';

  @override
  String get lifeTextFinNoGoals => 'No goals yet.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'Last month · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'Weekend reflection';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'You spent $total this week; the largest share was $top.';
  }

  @override
  String get lifeTextFinYesterday => 'Yesterday';

  @override
  String get lifeTextFinNoTxToday => 'No transactions today yet.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'Upcoming payments · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => 'No upcoming payments this month.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · payments left';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'Due';

  @override
  String get lifeTextFinNoPayments => 'No payments yet.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'Income $income · left $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'No transactions this month yet.';

  @override
  String get lifeTextFinBudgetImpact => 'Budget impact';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return '$amount left this month';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return 'Over by $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return '$month budget';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return 'of $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct% spent · day $day of the month ($dayPct%)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat is $amount over budget.';
  }

  @override
  String get lifeTextFinNoBudgets => 'No budgets yet.';

  @override
  String get lifeTextFinMethodFlat => 'Flat limits';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'Budget method';

  @override
  String get lifeTextFinNoIncomeNote =>
      'No income recorded this month; no target can be computed.';

  @override
  String get lifeTextFinAllAssigned => 'All income is assigned.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'Unassigned: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'Over-assigned by $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct% · $amount over';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct%';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 'w$n';
  }

  @override
  String get lifeTextFinTopMerchants => 'Most';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n purchases',
      one: '1 purchase',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return '$cat weekly spending chart';
  }

  @override
  String get lifeTextFinNoCategoryTx =>
      'No transactions in this category this month.';

  @override
  String get lifeTextFinTotalGoalProgress => 'Total goal progress';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Average of $n goals',
      one: 'Average of 1 goal',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'Goal reached.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'At this pace, done around $when';
  }

  @override
  String get lifeTextFinEtaNone => 'No monthly contribution; no estimate.';

  @override
  String get lifeTextFinEstimatedEnd => 'Estimated finish';

  @override
  String get lifeTextFinTargetDate => 'Target date';

  @override
  String get lifeTextFinNeededPerMonth => 'Needed per month to hit the date';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n assets',
      one: '1 asset',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'Allocation';

  @override
  String get lifeTextFinHoldings => 'Holdings';

  @override
  String get lifeTextFinNoAssets => 'No assets yet.';

  @override
  String get lifeTextFinShare => 'Share of portfolio';

  @override
  String get lifeTextFinQuantity => 'Quantity';

  @override
  String get lifeTextFinAvgCost => 'Average cost';

  @override
  String get lifeTextFinTotalCost => 'Total cost';

  @override
  String get lifeTextFinVsCost => 'Versus cost';

  @override
  String get lifeTextFinPricesDelayed => 'Prices may be delayed.';

  @override
  String get lifeTextFinValuesUserEntered =>
      'Values are based on what you entered.';

  @override
  String get lifeTextFinMonthlyTotal => 'Monthly total (approx.)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n subscriptions · ≈ $yearly a year',
      one: '1 subscription · ≈ $yearly a year',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'No subscriptions yet.';

  @override
  String get lifeTextFinDueBadge => 'Due';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'next: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/mo';

  @override
  String get lifeTextFinPerYear => '/yr';

  @override
  String get lifeTextFinanceRecordTitle => 'Finance entry';

  @override
  String get lifeTextFinanceRecordTag => 'How to add';

  @override
  String get lifeTextFinanceRecordHow =>
      'Write your expense or income in the chat, for example “Spent 640 on groceries”. You can add a photo of the receipt with the + button in the chat.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'Unfinished entries';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'An earlier entry may be unfinished. Continue to complete it.';

  @override
  String get lifeTextFinanceRecordResume => 'Complete entry';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'Category rules';

  @override
  String get lifeTextFinanceRulesIntro =>
      'When a transaction matches a rule it is put into that category automatically. Rules are checked in order; the first match wins.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active of $total rules are on',
      one: '$active of 1 rule is on',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'No rules yet.';

  @override
  String get lifeTextFinanceRulesOpContains => 'contains';

  @override
  String get lifeTextFinanceRulesOpEquals => 'equals';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'starts with';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'clears the category';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'priority $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'Cash flow';

  @override
  String get lifeTextCashflowBeta => 'Trial';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'Weekly outflow';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'wk $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'Weekly projected outflow column chart. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'Projected outflow is highest in week $week: $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'Your assets';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n upcoming tasks',
      one: '1 upcoming task',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'No upcoming tasks';

  @override
  String get lifeTextAssetsEmptyNeutral => 'No assets yet.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'Purchased';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'Purchase cost';

  @override
  String get lifeTextAssetsKvWarranty => 'Warranty ends';

  @override
  String get lifeTextAssetsKvSerial => 'Serial no.';

  @override
  String get lifeTextAssetsKvMileage => 'Mileage';

  @override
  String get lifeTextAssetsInFinance => 'Posted to Finance';

  @override
  String get lifeTextAssetsNotFound => 'Asset not found.';

  @override
  String get lifeTextAssetsGateTitle => 'Adding and editing assets';

  @override
  String get lifeTextAssetsGateBody =>
      'Assets are not added or edited on this screen. You see them here; you can ask in chat if you have a question.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'Daily alignment · today';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'Today\'s entries';

  @override
  String get lifeTextLifeCenterEntriesEmpty => 'No entries for today.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'How your records are kept.';

  @override
  String get lifeTextCatEmpty => 'No categories yet.';

  @override
  String get lifeTextCatNoMatch => 'No matching category.';

  @override
  String get lifeTextCatLoadFailed => 'Could not load categories.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'Category not found.';

  @override
  String get lifeTextCatDelete => 'Delete category';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d d';
  }

  @override
  String get lifeTextArchivedIntro =>
      'Archived categories are hidden; their past records stay.';

  @override
  String get lifeTextArchivedEmpty => 'No archived categories.';

  @override
  String get lifeTextTrkIntro => 'What you track and your targets.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'Pinned · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'Options';

  @override
  String get lifeTextTrkDeletedTitle => 'Deleted records';

  @override
  String get lifeTextTrkDeletedEmpty => 'No deleted records.';

  @override
  String get lifeTextTrkTarget => 'Target';

  @override
  String get lifeTextTrkLoadFailed => 'Could not load records.';

  @override
  String get lifeTextEduWeekLabel => 'This week · study';

  @override
  String get lifeTextEduWeekChartLabel => 'Last 7 days · study minutes per day';

  @override
  String get lifeTextEduWeekHint =>
      'Your weekly total and daily split build up here as study is logged.';

  @override
  String get lifeTextEduTodayTitle => 'Today\'s study';

  @override
  String get lifeTextEduTodayEmpty => 'No study logged today.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'Today total $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'Education tools';

  @override
  String get lifeTextEduNavPlan => 'Weekly plan';

  @override
  String get lifeTextEduNavAnalytics => 'Analytics';

  @override
  String get lifeTextEduLoadError => 'Could not load the data.';

  @override
  String get lifeTextEduCoursesEmpty => 'No courses yet.';

  @override
  String get lifeTextEduBooksEmpty => 'No books yet.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In progress · $n courses',
      one: 'In progress · 1 course',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Reading · $n books',
      one: 'Reading · 1 book',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'Online course';

  @override
  String get lifeTextEduTypeSelfStudy => 'Self study';

  @override
  String get lifeTextEduFocusNoCourses =>
      'There is no subject to log focus time to yet. Add a study log with a subject name in chat and you can pick it here.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$done of $total rounds completed';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'Weekly plan';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Planned study in $n courses',
      one: 'Planned study in 1 course',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => 'There is no saved weekly plan.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '$done studied of $planned planned';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done studied · no plan for the week';
  }

  @override
  String get lifeTextEduReviewStudied => 'Studied';

  @override
  String get lifeTextEduReviewSubjects => 'By subject';

  @override
  String get lifeTextEduReviewEmpty => 'No study logged this week.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ Goal reached';

  @override
  String get lifeTextEduSubjectLow => '↓ Under half of the goal';

  @override
  String get lifeTextEduSubjectOnTrack => '→ On track';

  @override
  String get lifeTextEduAnalyticsTitle => 'Study analytics';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'Last 30 days · study';

  @override
  String get lifeTextEduAnalyticsByWeekday => 'Average by weekday (minutes)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'Average study minutes by weekday. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'You study most on $day, about $minutes min a day.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'Subject split';

  @override
  String get lifeTextEduAnalyticsEmpty =>
      'No study logged in the last 30 days.';

  @override
  String get lifeTextEduHistoryHeatmap => 'Consistency map';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'Studied on $days of the last 90 days; busiest day $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'Recent weeks';

  @override
  String get lifeTextEduHistoryRecentDays => 'Recent study days';

  @override
  String get lifeTextEduHistoryYesterday => 'Yesterday';

  @override
  String get lifeTextEduHistoryEmpty => 'No study logged yet.';

  @override
  String get lifeTextEduRoutineTitle => 'Weekly routine';

  @override
  String get lifeTextEduRoutineNone => 'No weekly routine saved.';

  @override
  String get lifeTextEduRoutineDayEmpty => 'No blocks for this day.';

  @override
  String get lifeTextStudyChatAdd => 'Add a study log in chat';

  @override
  String get lifeTextProgramDaysSection => 'Days';

  @override
  String get lifeTextProgramLoadFailed => 'Could not load the program.';

  @override
  String get lifeTextProgramNoneTitle => 'No programs yet';

  @override
  String get lifeTextProgramNoneNote => 'No programs are available.';

  @override
  String get lifeTextProgramChatNote =>
      'You can ask questions about programs in the chat.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'Day $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total days done',
      one: '$done/1 day done',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'Day $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'Week $week · Your letter';
  }

  @override
  String get lifeTextProgramStart => 'Start program';

  @override
  String get lifeTextProgramStartedTag => 'Started';

  @override
  String get lifeTextProgramAbandon => 'Leave program';

  @override
  String get lifeTextProgramTodayDone => 'Today is done';

  @override
  String get lifeTextProgramFinishedTag => 'Finished';

  @override
  String get lifeTextProgramStatusPending => 'pending';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '“$name” started.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '“$name” resumed.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '“$name” paused. You can resume any time.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '“$name” restarted.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '“$name” stopped.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'Day $day done.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Day $day done · $count routines added.',
      one: 'Day $day done · 1 routine added.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'Leave program?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '“$name” will stop. Your progress is kept and you can start again.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'Leave';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '“$name” is paused. When you resume, it continues from where you were.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'Program finished. You can ask questions in the chat.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed days skipped',
      one: '1 day skipped',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n goals',
      one: '1 goal',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly a month';
  }

  @override
  String get lifeTextAssetsNearestToday => 'nearest is today';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'nearest in $days days',
      one: 'nearest in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'See all';

  @override
  String get lifeTextFinTypeTransfer => 'Transfer';

  @override
  String get lifeTextFinMethodZero => 'Zero-based';

  @override
  String get lifeTextFinanceRecordRetry => 'Try again';

  @override
  String get lifeTextFinanceRulesOn => 'On';

  @override
  String get lifeTextAssetsDetailInfo => 'Details';

  @override
  String get lifeTextCatStateArchived => 'Archived';

  @override
  String get lifeTextCatEntryCount => 'Records';

  @override
  String get lifeTextTrkArchived => 'Archived';

  @override
  String get lifeTextTrkEmptyArchived => 'No archived measurements.';

  @override
  String get lifeTextTrkNoTarget => 'No target';

  @override
  String get lifeTextEduRetry => 'Try again';

  @override
  String get lifeTextEduOngoing => 'In progress';

  @override
  String get lifeTextEduFinished => 'Completed';

  @override
  String get lifeTextEduPlanCoursesLabel => 'Courses';

  @override
  String get lifeTextEduReviewPlanned => 'Planned';

  @override
  String get lifeTextEduAnalyticsStreak => 'Streak';

  @override
  String get lifeTextProgramActiveSection => 'In progress';

  @override
  String get crisisBodyOfficial =>
      'Thank you for writing this. LifeOS can\'t help in an emergency, and this text was not sent to the AI. If you are in immediate danger, call your local emergency number.';

  @override
  String get crisisNoCheckedLine =>
      'We have no checked helpline for your country here. Your local emergency number helps at any time.';

  @override
  String crisisCallLine(String name, String number) {
    return 'Call $name: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'Source: $host, read on $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'Emergency number: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'Average: $value · records: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'Lowest: $low · highest: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'Total: $value';
  }

  @override
  String get searchHealthNote =>
      'Only your own records, added up. This is not a medical assessment.';

  @override
  String crisisLinesCountry(String country) {
    return 'These numbers are for the country where this phone seems to be ($country), by its mobile network or time zone. If you are somewhere else, call the local emergency number there.';
  }

  @override
  String get imageTextEntry => 'Read text from a photo';

  @override
  String get imageTextTitle => 'Text from a photo';

  @override
  String get imageTextIntro =>
      'The photo is read on this phone. It is not sent anywhere and is deleted when you leave this screen. Nothing is saved until you send the text yourself.';

  @override
  String get imageTextUnavailable =>
      'This phone cannot read text from a photo yet. You can type the text instead.';

  @override
  String get imageTextLatinOnly =>
      'Only Latin letters (A, B, C) are read on this phone. Other writing can come out as wrong letters.';

  @override
  String get imageTextOtherLetters =>
      'On this phone only Latin letters (A, B, C) can be read from a photo, not the letters of your language. You can type the text instead.';

  @override
  String get imageTextFromGallery => 'Choose a photo';

  @override
  String get imageTextFromCamera => 'Take a photo';

  @override
  String get imageTextCropHint => 'Drag over the photo to read only one part.';

  @override
  String get imageTextReadPart => 'Read this part';

  @override
  String get imageTextWholePhoto => 'Whole photo';

  @override
  String get imageTextNothingFound =>
      'No text was found here. Try another part or another photo.';

  @override
  String get imageTextFailed =>
      'This photo could not be read. Try another one.';

  @override
  String get imageTextCheckFigures =>
      'Check the marked lines: reading mistakes are most often in numbers. You can correct every line.';

  @override
  String get imageTextUse => 'Use this text';

  @override
  String get srcImportTitle => 'Import from another app';

  @override
  String get srcImportAsk => 'Which app is this file from?';

  @override
  String get srcImportAskOther => 'None of these';

  @override
  String get srcImportHabits =>
      'Which of your routines is each habit? A habit without a routine is not imported.';

  @override
  String get srcImportMoods =>
      'Which mood is each of these labels? A label without a mood is not imported.';

  @override
  String get srcImportSkip => 'Do not import';

  @override
  String get srcImportShowPreview => 'Show the preview';

  @override
  String get srcImportPreviewNote => 'Nothing is saved until you say yes.';

  @override
  String srcImportToAdd(int count) {
    return 'To add: $count';
  }

  @override
  String srcImportKnown(int count) {
    return 'Already there: $count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'Maybe already there, kept as they are: $count';
  }

  @override
  String srcImportAttachments(int count) {
    return 'Attachments counted, not imported: $count';
  }

  @override
  String srcImportRefused(int count) {
    return 'Not taken: $count';
  }

  @override
  String srcImportSave(int count) {
    return 'Yes, save ($count)';
  }

  @override
  String get srcImportNothingNew => 'Nothing new to add.';

  @override
  String srcImportSaved(int count) {
    return 'Saved: $count';
  }

  @override
  String get srcImportUndo => 'Undo this whole import';

  @override
  String srcImportUndone(int count) {
    return 'Taken back: $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return 'Changed since the import, so kept: $count';
  }

  @override
  String get srcImportOtherOwner => 'The account changed. Nothing was saved.';

  @override
  String get srcImportFileError =>
      'This file could not be read. Nothing was saved.';

  @override
  String get srcImportTooLarge =>
      'This file is too large to import. Nothing was saved.';

  @override
  String get srcImportReasonDate => 'date not readable';

  @override
  String get srcImportReasonMood => 'mood not known';

  @override
  String get srcImportReasonValue => 'value not known';

  @override
  String get srcImportReasonPeriod =>
      'date outside the range that can be imported';

  @override
  String get srcImportReasonNoTarget =>
      'nowhere to save it (no routine chosen, or no words)';

  @override
  String get srcImportReasonEarlierMood => 'an earlier mood of the same day';

  @override
  String get srcImportReasonNotMarked => 'filled in by the app, not by you';

  @override
  String get srcImportReasonMissed => 'marked as missed';

  @override
  String get srcImportReasonOther => 'not in a readable form';

  @override
  String get srcImportReasonSameDay => 'another mark of the same day';

  @override
  String srcImportNotSaved(int count) {
    return 'Not saved: $count';
  }

  @override
  String get srcImportSaveStopped =>
      'Saving stopped with an error. What was saved stays; open the file again to see it.';

  @override
  String get srcImportUndoStopped => 'Undo stopped with an error. Try again.';

  @override
  String get srcImportUndoOtherOwner =>
      'The account changed. Nothing was taken back.';

  @override
  String get srcImportNothingUndone => 'There was nothing to take back.';

  @override
  String srcImportUndoOpen(int count) {
    return 'Not taken back yet: $count. Try undo again.';
  }

  @override
  String get srcStatementName => 'Bank or card statement';

  @override
  String get srcStatementAccount => 'Account name';

  @override
  String get srcStatementAccountHint =>
      'Use the same name for this account every time, so that its movements are recognised in every file.';

  @override
  String get srcStatementSignMinus => 'Money out has a minus';

  @override
  String get srcStatementSignPlus => 'Money out has a plus or no sign';

  @override
  String get srcStatementSignAllIn => 'No money out, all of it came in';

  @override
  String get srcStatementDayFirst => 'Day first';

  @override
  String get srcStatementMonthFirst => 'Month first';

  @override
  String get srcStatementDecimal => 'How does this file write decimals?';

  @override
  String srcStatementTotals(String income, String expense) {
    return 'Money in: $income · Money out: $expense';
  }

  @override
  String get srcStatementCheck =>
      'Check the amounts and signs before you say yes.';

  @override
  String get srcStatementMaybe =>
      'These may be in your records already. The saved one stays; choose “Keep both” only if it is another movement.';

  @override
  String get srcImportReasonCurrency =>
      'in another currency than your finance profile';

  @override
  String get srcImportReasonTransfer => 'a move between your own accounts';

  @override
  String get srcMonarchNote =>
      'Moves between your own accounts are left out when they carry Monarch\'s English category names.';

  @override
  String get affordTitle => 'Can I afford this?';

  @override
  String get affordIntro =>
      'Your own money records of the last three full months, beside the price you type. This is not financial advice; you decide.';

  @override
  String get affordPriceLabel => 'Price';

  @override
  String affordPriceLine(String price) {
    return 'The price you typed: $price';
  }

  @override
  String get affordPriceInvalid => 'Type an amount, like 120 or 120.50.';

  @override
  String get affordMoneyIn => 'Money in';

  @override
  String get affordMoneyOut => 'Money out';

  @override
  String get affordNoRecords => 'no records';

  @override
  String get affordNothing =>
      'Your records hold no money entries of the last three full months that can be shown, or the finance area is off.';

  @override
  String get weeklySupportTitle => 'What you watch, week by week';

  @override
  String get weeklySupportIntro =>
      'For each thing you chose, your own records of the last two full weeks side by side. No targets, no advice; you decide what to do.';

  @override
  String get weeklySupportNoneChosen =>
      'Choose what you want to watch each week.';

  @override
  String get weeklySupportNothing => 'No records to show in this week.';

  @override
  String get weeklySupportChoose => 'Choose what to watch';

  @override
  String get experimentTitle => 'Your own experiment';

  @override
  String get experimentIntro =>
      'Pick something you record and something you measure. The app puts the days with the first beside the other days, from your own records only, on this phone.';

  @override
  String get experimentStart => 'Start an experiment';

  @override
  String get experimentConditionLabel => 'Days with';

  @override
  String get experimentOutcomeLabel => 'Look at';

  @override
  String get experimentConsent =>
      'From today the app reads your health records on this phone to put these two side by side. Nothing leaves the phone. This does not show a cause and is not medical advice. You can stop at any time; nothing of the experiment is kept then.';

  @override
  String get experimentAgree => 'I agree';

  @override
  String experimentDaysWith(String thing) {
    return 'Days with $thing';
  }

  @override
  String experimentDaysWithout(String thing) {
    return 'Days without $thing';
  }

  @override
  String get experimentNoCause =>
      'This does not show a cause: it is only your records side by side.';

  @override
  String get experimentStop => 'Stop the experiment';

  @override
  String get experimentTooEarly =>
      'No full day has passed since the start yet.';

  @override
  String get experimentNothing => 'No records to show for these days.';

  @override
  String get decisionNotWhole =>
      'Not shown here: these records are switched off or cannot be read whole.';

  @override
  String get stripKindAsset => 'Your things';

  @override
  String get stripKindTracker => 'New measurement';

  @override
  String get stripKindCategory => 'New category';

  @override
  String get stripKindPlan => 'Plan';

  @override
  String get stripKindFinanceRule => 'Category rule';

  @override
  String get stripKindBudget => 'Budget';

  @override
  String get stripKindFinanceGoal => 'Savings goal';

  @override
  String get stripKindSubscription => 'Subscription';

  @override
  String get stripKindPortfolio => 'Holding';

  @override
  String get stripKindStudy => 'Study';

  @override
  String get stripKindWorkout => 'Workout';

  @override
  String get stripKindMeal => 'Meal';

  @override
  String get stripKindBody => 'Body measurement';

  @override
  String get stripKindVitals => 'Pulse and blood pressure';

  @override
  String get stripKindTask => 'Task';

  @override
  String get stripKindRoutine => 'Routine';

  @override
  String get stripKindLifePlan => 'Life plan';

  @override
  String get stripKindLifePlanProgress => 'Plan progress';

  @override
  String get stripKindHabitCheck => 'Habit';

  @override
  String get stripKindJournal => 'Journal';

  @override
  String get stripKindOther => 'Entry';

  @override
  String get stripFieldEntity => 'Linked to';

  @override
  String get stripFieldName => 'Name';

  @override
  String get stripFieldTitle => 'Title';

  @override
  String get stripFieldCategory => 'Category';

  @override
  String get stripFieldPeriod => 'Period';

  @override
  String get stripFieldNextCharge => 'Next charge';

  @override
  String get stripFieldPattern => 'Words in the note';

  @override
  String get stripFieldType => 'Type';

  @override
  String get stripFieldQuantity => 'Quantity';

  @override
  String get stripFieldAmountTold => 'Amount you told';

  @override
  String get stripFieldRole => 'The amount is';

  @override
  String get stripFieldThing => 'Thing';

  @override
  String get stripFieldThingKind => 'Kind of thing';

  @override
  String get stripFieldBoughtOn => 'Bought on';

  @override
  String get stripFieldWarranty => 'Warranty until';

  @override
  String get stripFieldReminder => 'Reminder';

  @override
  String get stripFieldDue => 'Due';

  @override
  String get stripFieldKm => 'At kilometres';

  @override
  String get stripFieldCadence => 'How often';

  @override
  String get stripFieldTarget => 'Target';

  @override
  String get stripFieldUnit => 'Unit';

  @override
  String get stripFieldMinutes => 'Minutes';

  @override
  String get stripFieldFoods => 'Foods';

  @override
  String get stripFieldCalories => 'Calories';

  @override
  String get stripFieldGrams => 'Grams';

  @override
  String get stripFieldMeal => 'Meal';

  @override
  String get stripFieldMetric => 'Measurement';

  @override
  String get stripFieldLower => 'Lower value';

  @override
  String get stripFieldUpper => 'Upper value';

  @override
  String get stripFieldActivity => 'Activity';

  @override
  String get stripFieldState => 'State';

  @override
  String get stripFieldCloses => 'Finishes task';

  @override
  String get stripFieldRoutine => 'Routine';

  @override
  String get stripFieldDays => 'Days';

  @override
  String get stripFieldHorizon => 'Horizon';

  @override
  String get stripFieldPlan => 'Plan';

  @override
  String get stripFieldPercent => 'Progress';

  @override
  String get stripFieldText => 'Text';

  @override
  String get stripFieldPreview => 'Preview';

  @override
  String get stripFieldCourse => 'Course or book';

  @override
  String get stripFieldOther => 'Detail';

  @override
  String get stripEntityNone => 'None of these';

  @override
  String get stripEntityChoose =>
      'Several of your entries have this name. Choose one, or none of them.';

  @override
  String get stripValueUnreadable => 'not clear';

  @override
  String get stripPeriodQuarterly => 'Every three months';

  @override
  String get stripPortfolioTypeStock => 'Stock';

  @override
  String get stripPortfolioTypeCrypto => 'Crypto';

  @override
  String get stripPortfolioTypeGold => 'Gold';

  @override
  String get stripPortfolioRoleUnit => 'Price of one';

  @override
  String get stripPortfolioRoleTotal => 'Total paid';

  @override
  String get stripPortfolioRoleValue => 'Worth now, as you said';

  @override
  String stripProblemAsked(String field) {
    return '$field was not said yet. Tap it to give it.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field is not a day. Choose a day.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field is after today. Choose today or an earlier day.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field must be after today.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field is too long. Make it shorter.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field must be more than zero.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field is outside the values that can be saved. Check it.';
  }

  @override
  String get stripProblemMoodRange => 'Mood is a whole number from 1 to 5.';

  @override
  String stripProblemUnit(String field) {
    return 'The unit of $field does not fit. Check it.';
  }

  @override
  String stripProblemChoose(String field) {
    return 'Choose $field.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field was not found in your words. Check it.';
  }

  @override
  String get stripProblemPressureOrder =>
      'The lower value must be below the upper one.';

  @override
  String get stripAlreadySavedThatDay =>
      'You already saved one like this that day.';

  @override
  String get storyFinanceRuleExists =>
      'You already have this rule. Nothing new is added.';

  @override
  String storyAssetThingExists(String name) {
    return '$name is already among your things. It stays as it is; a second one is not made.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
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
      other: '$countString steps',
      one: '1 step',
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
      other: '$countString cups',
      one: '1 cup',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value of 5';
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
      other: '$countString units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'Person';

  @override
  String get stripEntityKindAccount => 'Account';

  @override
  String get stripEntityKindPlace => 'Place';

  @override
  String get stripEntityKindThing => 'Thing';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'This subscription is kept in $currency. A change in another currency is not made, and nothing is converted.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name is saved as another type of holding. A change of type is not made; nothing was saved.';
  }

  @override
  String get stripCurrencyKept =>
      'This is kept in another currency. A change in another currency is not made, and nothing is converted.';

  @override
  String get storyFinanceRuleNoMovements =>
      'Your movements cannot be read here, so this rule has no preview. Nothing is saved.';

  @override
  String get stripSourceBank => 'your bank statement';

  @override
  String get stripSourceFile => 'a file you imported';

  @override
  String get searchWordOther => 'Other';

  @override
  String get searchWordAssetStock => 'Stocks';

  @override
  String get searchWordAssetCrypto => 'Crypto';

  @override
  String get searchWordAssetGold => 'Gold';

  @override
  String get searchWordAssetCash => 'Cash';

  @override
  String get searchWordBiweekly => 'Every two weeks';

  @override
  String get searchWordQuarterly => 'Every three months';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'Paused';

  @override
  String get searchWordStopped => 'Stopped';

  @override
  String get searchWordCompleted => 'Completed';

  @override
  String get searchWordStudy => 'Study';

  @override
  String get meaningConsentTitle => 'Search by meaning with an outside service';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'To find records by what they mean, not only by their words, LifeOS sends to $recipient (country of processing: $country): the text of the records and kept memory facts the search may read (only the areas you turned on), the words you search for, and a code for your account (not your name or email). The service turns the texts into numbers and sends them back. Nothing is sent before you agree here.';
  }

  @override
  String get meaningConsentHealth =>
      'These texts may contain health details. By agreeing you give your explicit consent to this transfer. It is separate from every other permission, and saying no changes nothing else.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient uses the texts only to make these numbers, for nothing else. It keeps them no longer than it needs to answer and deletes everything it holds for your account within 30 days of your withdrawal. On this phone the numbers are kept only while the app is running.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'You can withdraw at any time. Search then uses words only, the numbers on this phone are deleted and $recipient is asked to delete what it holds for your account.';
  }

  @override
  String get meaningConsentOn => 'Allowed';

  @override
  String get meaningConsentOff => 'Not allowed';

  @override
  String get meaningConsentGrant => 'I agree';

  @override
  String get meaningConsentWithdraw => 'Withdraw';

  @override
  String get meaningConsentFailed =>
      'Could not save. Your choice is as it was.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'Withdrawn. $recipient has not confirmed the deletion yet; LifeOS asks again each time you open this page.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return 'Give $value to other records with the words “$words” too?';
  }

  @override
  String get correctionLearnOnce => 'Only this once';

  @override
  String get correctionLearnAlways => 'Always';

  @override
  String get correctionLearnPreviewTitle => 'Before anything changes';

  @override
  String get correctionLearnPreviewSub =>
      'These saved records have the same words. Untick the ones to leave as they are. Each change can be undone on its own in the history.';

  @override
  String get correctionLearnPreviewNone =>
      'No other saved record would change. The rule holds for what you tell from now on.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'Now: $from · new: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'A rule for the same words already gives $value. Take it back first.';
  }

  @override
  String get correctionLearnTakeBackOld => 'Take that rule back';

  @override
  String get correctionLearnApply => 'Keep the rule';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'Rule kept. Changed: $changed · left as they were: $left';
  }

  @override
  String get correctionLearnNotKept =>
      'The rule was not kept. Nothing was changed.';

  @override
  String get correctionRulesTitle => 'Learned from your corrections';

  @override
  String get correctionRulesEmpty =>
      'No rule yet. After a correction you can choose “Always”.';

  @override
  String correctionRulesRule(String words, String value) {
    return '“$words”: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'Taken back';

  @override
  String get correctionRulesWithdraw => 'Take back';

  @override
  String get correctionRulesWithdrawAsk =>
      'Take this rule back? It will change nothing from now on.';

  @override
  String get correctionRulesWithdrawUndo => 'Take back and undo its changes';

  @override
  String get correctionRulesWithdrawKeep => 'Take back, keep its changes';

  @override
  String get correctionRulesErase => 'Erase';

  @override
  String get correctionRulesEraseAsk =>
      'Erase this rule from the phone? What it changed stays as it is.';

  @override
  String correctionRulesLeft(int count) {
    return 'Changed again since, left as they are: $count';
  }

  @override
  String get correctionLearnWords =>
      'The rule holds for records with all of these words (tap one to leave it out):';

  @override
  String get countryNameAT => 'Austria';

  @override
  String get countryNameBE => 'Belgium';

  @override
  String get countryNameBG => 'Bulgaria';

  @override
  String get countryNameHR => 'Croatia';

  @override
  String get countryNameCY => 'Cyprus';

  @override
  String get countryNameCZ => 'Czechia';

  @override
  String get countryNameDK => 'Denmark';

  @override
  String get countryNameEE => 'Estonia';

  @override
  String get countryNameFI => 'Finland';

  @override
  String get countryNameFR => 'France';

  @override
  String get countryNameDE => 'Germany';

  @override
  String get countryNameGR => 'Greece';

  @override
  String get countryNameHU => 'Hungary';

  @override
  String get countryNameIE => 'Ireland';

  @override
  String get countryNameIT => 'Italy';

  @override
  String get countryNameLV => 'Latvia';

  @override
  String get countryNameLT => 'Lithuania';

  @override
  String get countryNameLU => 'Luxembourg';

  @override
  String get countryNameMT => 'Malta';

  @override
  String get countryNameNL => 'Netherlands';

  @override
  String get countryNamePL => 'Poland';

  @override
  String get countryNamePT => 'Portugal';

  @override
  String get countryNameRO => 'Romania';

  @override
  String get countryNameSK => 'Slovakia';

  @override
  String get countryNameSI => 'Slovenia';

  @override
  String get countryNameES => 'Spain';

  @override
  String get countryNameSE => 'Sweden';

  @override
  String get countryNameUS => 'United States';

  @override
  String get countryNameGB => 'United Kingdom';

  @override
  String get countryNameBR => 'Brazil';

  @override
  String get countryNameJP => 'Japan';

  @override
  String get countryNameKR => 'South Korea';

  @override
  String get countryNameTR => 'Türkiye';

  @override
  String get healthReadTypes => 'What to read';

  @override
  String get healthTypeSleep => 'Sleep';

  @override
  String get healthTypeWorkout => 'Workouts';

  @override
  String get healthTypeSteps => 'Steps';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'last $count days',
      one: 'last $count day',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return 'Will read: $what, $period.';
  }

  @override
  String get healthReadNothing => 'Choose at least one type.';

  @override
  String get healthPausedNote =>
      'Paused: nothing is read until you choose Read now.';

  @override
  String get healthReadCancelled => 'Read cancelled. Nothing of it was kept.';

  @override
  String get healthForgetTitle => 'Forget this source?';

  @override
  String get healthForgetStays => 'Stays: the records you already saved.';

  @override
  String get healthForgetGoes =>
      'Goes: the connection, its marks, your choice of types and period, and what this screen read but did not save.';

  @override
  String get healthForgetSystem =>
      'The access you gave in the system can only be taken back in the system settings.';

  @override
  String chatEntryFrom(String area) {
    return 'From $area';
  }

  @override
  String get chatEntryHide => 'Hide';

  @override
  String get chatEntryExampleHealth =>
      'For example: slept 7 hours, drank 2 litres of water';

  @override
  String get chatEntryExampleFinance => 'For example: spent 40 on lunch';

  @override
  String get chatEntryExampleEducation =>
      'For example: studied English for 30 minutes';

  @override
  String get chatEntryExampleLife =>
      'For example: went for a morning run, call mum on Friday';

  @override
  String get chatEntryExampleVehicle =>
      'For example: car serviced today at 45,000 km';

  @override
  String get rk1WroteDown => 'I have written it down';

  @override
  String get rk1Field => 'Recovery code';

  @override
  String get rk1Check => 'Check code';

  @override
  String get rk1ShowAgain => 'Show the code again';

  @override
  String get rk1Hidden =>
      'The code is hidden while LifeOS is in the background.';

  @override
  String get rk1NotWritten =>
      'The new code was not saved. Try again; until it is saved, keep any code you had before.';

  @override
  String get syncKeysRowTitle => 'Encrypted sync keys';

  @override
  String get syncKeysRowSub => 'Recovery code, your phones, the way back';

  @override
  String get syncKeysTitle => 'Encrypted sync';

  @override
  String get syncKeysSignedOut =>
      'Encrypted sync is not on for this account on this phone.';

  @override
  String get syncKeysStartRowSub => 'Off on this phone. You start it here';

  @override
  String get syncKeysStartsWithCode =>
      'Encrypted sync is off on this phone. It starts here by itself as soon as you have made your recovery code. What is synced leaves this phone encrypted.';

  @override
  String get syncKeysStartsWithPairing =>
      'Encrypted sync is off on this phone. It starts here by itself as soon as this phone is approved or your recovery code opens your data.';

  @override
  String get syncKeysSignInAgain =>
      'For your security, sign in to your account again, then try once more.';

  @override
  String get syncKeysFailed =>
      'That did not work. Check your connection and try again.';

  @override
  String get syncKeysTryAgain => 'Try again';

  @override
  String get syncKeysCancel => 'Cancel';

  @override
  String get syncKeysCodeNoMatch =>
      'This code does not open the synced data of this account. Check it and try again.';

  @override
  String get syncKeysSignInNeeded =>
      'On a new phone you first sign in to this account, then you enter the code. The code alone is not enough.';

  @override
  String get syncKeysSignInApple =>
      'This account has no password: it signs in with Apple. On a new phone you first sign in with the same Apple account, then you enter the code.';

  @override
  String get syncKeysSignInGoogle =>
      'This account has no password: it signs in with Google. On a new phone you first sign in with the same Google account, then you enter the code.';

  @override
  String syncKeysStartedOver(String date) {
    return 'Your encrypted sync was started over on $date. What was synced before then does not open on phones set up since.';
  }

  @override
  String get syncKeysOwed =>
      'Your keys changed. Make a new recovery code now, so that you can always get back to your data.';

  @override
  String get syncKeysNoCode =>
      'You have no recovery code yet. Make one now, so that you can open your data on a new phone.';

  @override
  String get syncKeysReady =>
      'This phone syncs encrypted. Only your phones, or your recovery code together with your account, can open your data.';

  @override
  String get syncKeysNewCode => 'Make a new recovery code';

  @override
  String get syncKeysAddPhone => 'Add a phone';

  @override
  String get syncKeysCodeSeen => 'Someone may have seen my code';

  @override
  String get syncKeysRemoveOthers => 'Remove all other phones';

  @override
  String get syncKeysRemoveOthersBody =>
      'All your other phones stop syncing and cannot read what you add from now on. What they already have stays on them. You may be asked to sign in again, and afterwards you make a new recovery code.';

  @override
  String get syncKeysRemoveOthersYes => 'Remove them';

  @override
  String get syncKeysOlderStays =>
      'What was synced before this step still opens on your phones that had it, and with your new recovery code.';

  @override
  String get syncKeysPairThis => 'Approve this phone on my other phone';

  @override
  String get syncKeysEnterCode => 'Enter recovery code';

  @override
  String get syncKeysEnterCodeBody =>
      'Type the recovery code you wrote down. It is checked before anything is stored on this phone.';

  @override
  String get syncKeysOpen => 'Open my data';

  @override
  String get syncKeysOpened => 'Your synced data opens on this phone again.';

  @override
  String get syncKeysOpenedOlder =>
      'Your code opened part of your data: what was synced before your keys changed after this code was made. For the rest, approve this phone on another of your phones. Without one, go back for the other ways.';

  @override
  String get syncKeysTakeBack => 'Take my account back';

  @override
  String get syncKeysTakeBackBody =>
      'This phone holds your keys from before the start over. Taking back makes them the keys of your account again. All your other phones stop syncing until you approve them again, and what the phones set up after the start over synced since then does not open here. You may be asked to sign in again, and afterwards you make a new recovery code.';

  @override
  String get syncKeysTakeBackNo =>
      'This phone cannot take your account back. Use another of your phones that synced before, or your recovery code.';

  @override
  String get syncKeysStartOver => 'Start over';

  @override
  String get syncKeysStartOverFirst =>
      'Do you still have your recovery code, or another phone with your data? Try that first; it may open your data without starting over.';

  @override
  String get syncKeysStartOverBody =>
      'If you start over, everything synced so far stays locked: it cannot be opened on this phone, and nobody can open it for you, not even us. The data on this phone stays. Your other phones stop syncing until you approve them again.';

  @override
  String get syncKeysStartOverAgree =>
      'I understand that my synced data from before cannot be opened here.';

  @override
  String get syncKeysStartedOverDone =>
      'Sync started over. Make a new recovery code now.';

  @override
  String get syncKeysSetAside => 'Use the key of my account';

  @override
  String get syncKeysSetAsideBody =>
      'The key of this phone is put aside, not deleted. Then approve this phone on another of your phones, or enter your recovery code.';

  @override
  String get syncKeysPairWaiting =>
      'On a phone that already syncs, open Settings, Encrypted sync keys, Add a phone. Keep this screen open.';

  @override
  String get syncKeysPairCompare =>
      'Your other phone now shows a code. Say yes there only if it is the same as this one:';

  @override
  String get syncKeysPaired => 'This phone now opens your synced data.';

  @override
  String get syncKeysAddWaiting =>
      'Waiting for the new phone. Keep this screen open.';

  @override
  String get syncKeysAddNone =>
      'No phone is asking right now. On the new phone, sign in and choose “Approve this phone on my other phone”.';

  @override
  String get syncKeysAddWho =>
      'These phones ask to open your synced data. Choose one only if you asked for it yourself just now, on a phone you are holding:';

  @override
  String get syncKeysLookAgain => 'Look again';

  @override
  String get syncKeysSameCode => 'Same code, add this phone';

  @override
  String get syncKeysNotSame => 'The codes differ';

  @override
  String get syncKeysAdded => 'The new phone was added. It syncs from now on.';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '“$device” asks to open your synced data. Say yes only if you asked for it yourself just now, on a phone you are holding, and it shows the same code: $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      'If this was not you, change your password and approve no phone you do not know.';

  @override
  String get syncKeysNotYouApple =>
      'If this was not you, secure your Apple account, for example with a new password there, and approve no phone you do not know.';

  @override
  String get syncKeysNotYouGoogle =>
      'If this was not you, secure your Google account, for example with a new password there, and approve no phone you do not know.';

  @override
  String get syncKeysNotYouOther =>
      'If this was not you, secure the way you sign in and approve no phone you do not know.';

  @override
  String get syncKeysStartOverNotNeeded =>
      'This phone already opens your synced data. Nothing needs to start over.';

  @override
  String get syncKeysStartOverNothing =>
      'There is no encrypted sync to start over yet.';

  @override
  String get syncKeysStartOverRaced =>
      'Another phone changed your keys at the same moment. Nothing was changed here. Go back and look again.';

  @override
  String get syncKeysStartOverOlderBody =>
      'This phone still opens what was synced while it was in use. If you start over, what your other phones synced after this phone stopped syncing stays locked: it cannot be opened on this phone, and nobody can open it for you, not even us. Your other phones stop syncing until you approve them again.';

  @override
  String get syncKeysStartOverOlderAgree =>
      'I understand that data my other phones synced later cannot be opened here.';

  @override
  String get syncKeysPairDiffer =>
      'If the codes are not the same, approve nothing on the other phone and start again here.';

  @override
  String get syncKeysStartAgain => 'Start again';

  @override
  String get syncKeysNotSameNext =>
      'On the new phone, tap “Start again”, then choose it here once more.';

  @override
  String get syncKeysChanged =>
      'Your account or this phone changed in the meantime. Look again before you try once more.';

  @override
  String get searchClearTooltip => 'Clear search';

  @override
  String get zReportPhotoRemove => 'Remove photo';

  @override
  String get healthReadNoneHere =>
      'This phone cannot give any of these health types.';

  @override
  String get startSimpleIntro =>
      'Start by telling about your day in the chat. More appears here as you use the app.';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more areas appear here when you use them',
      one: '1 more area appears here when you use it',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'Show the full start screen';

  @override
  String get startShowSimple => 'Use the simpler start screen';

  @override
  String get correctionValueGone => 'a record that is no longer there';

  @override
  String get ritualTitleMorning => 'Your morning';

  @override
  String get ritualTitleEvening => 'Your evening';

  @override
  String get ritualCardStart => 'A few short questions, one per area you use.';

  @override
  String get ritualCardContinue => 'Continue where you left off.';

  @override
  String get ritualQuestionSleep => 'How did you sleep?';

  @override
  String get ritualQuestionIntention => 'What matters most to you today?';

  @override
  String get ritualQuestionMood => 'How are you feeling this evening?';

  @override
  String get ritualQuestionSpend => 'Anything spent or paid?';

  @override
  String get ritualQuestionLearn => 'Anything you learned or want to learn?';

  @override
  String get ritualQuestionDone => 'What did you get done today?';

  @override
  String get ritualQuestionVehicle =>
      'Anything about your vehicle, like fuel or a service?';

  @override
  String get ritualQuestionOpen => 'Anything to note?';

  @override
  String ritualStep(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get ritualAnswerHint => 'Your answer';

  @override
  String get ritualSend => 'Send';

  @override
  String get ritualSkip => 'Skip';

  @override
  String get ritualNotToday => 'Not today';

  @override
  String get ritualDoneMorning => 'That\'s it for this morning.';

  @override
  String get ritualDoneEvening => 'That\'s it for this evening.';

  @override
  String get ritualNothingTaken =>
      'Nothing here to save. You can tell it in the chat any time.';

  @override
  String get ritualSettled => 'Nothing more to ask for now.';

  @override
  String get ritualSkipped => 'All right. See you next time.';

  @override
  String get ritualIsOff => 'Morning and evening questions are switched off.';

  @override
  String get ritualEnded =>
      'This ritual was opened a while ago, so it takes no more answers.';

  @override
  String get ritualOtherAccount =>
      'Another account is signed in now, so nothing is saved here.';

  @override
  String ritualDayNote(String day) {
    return 'These answers go to $day.';
  }

  @override
  String get ritualTurnOff => 'Turn off';

  @override
  String get ritualTurnOn => 'Turn on';

  @override
  String get ritualOffSaid =>
      'Morning and evening questions are off. You can turn them on in Settings.';

  @override
  String get ritualChoiceNotKept =>
      'That choice could not be saved. Please try again.';

  @override
  String get ritualBackToToday => 'Back to Today';

  @override
  String get ritualSettingsTitle => 'Morning and evening questions';

  @override
  String get ritualSettingsSub =>
      'A few short questions on Today in the morning and the evening. Skipping is always fine.';

  @override
  String get settingsNoticesTitle => 'Notifications';

  @override
  String get settingsNoticesSub =>
      'Reminders you set come at their time. On its own, LifeOS writes at most three times a week and not at night. Off: nothing comes.';

  @override
  String get settingsNoticesBlocked =>
      'Your phone does not allow notifications from LifeOS. You can change that in the phone settings.';

  @override
  String get startShowRiver => 'Show the Day River';

  @override
  String get healthNeedsSignIn =>
      'Sign in first. The permission for health data belongs to your account, so nothing is asked or read without one.';

  @override
  String healthNeedsPermission(String source) {
    return 'Allow health data in LifeOS first. After that, $source asks you what may be read.';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source does not work on this phone. You can still tell LifeOS about your sleep and workouts.';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source is not installed or needs an update. Do that first, then try again.';
  }

  @override
  String get healthStoreGet => 'Open the store';

  @override
  String healthSheetFailed(String source) {
    return 'The permission screen of $source did not open. Nothing was read.';
  }

  @override
  String get importPickerFailed =>
      'The file window or the file could not be opened. Nothing was changed. Try again or choose another file.';

  @override
  String get confirmSwitchTitle => 'Ask before saving';

  @override
  String get confirmSwitchSub =>
      'When off, a clear new expense you write in the chat is saved right away, marked “Saved without asking”, and you can undo it. Everything else still asks.';

  @override
  String get confirmSwitchCardOff => 'Save clear expenses without asking';

  @override
  String get confirmSwitchCardOn => 'Ask before saving again';

  @override
  String get confirmSwitchSaidOff =>
      'From now on I save a clear new expense without asking. You can undo it, and everything else still asks. To change this back, write “ask before saving”.';

  @override
  String get confirmSwitchSaidOn => 'I ask before saving.';

  @override
  String get openChoiceTitle => 'A choice is waiting';

  @override
  String openChoiceLastCommon(String value) {
    return 'Last shared value: $value';
  }

  @override
  String get openChoiceNoCommon => 'No shared value yet';

  @override
  String get openChoiceKeepBoth => 'Keep both';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'A choice is waiting on $count records; the total uses the last shared value',
      one:
          'A choice is waiting on $count record; the total uses the last shared value',
    );
    return '$_temp0';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records are not in the total: no shared value',
      one: '$count record is not in the total: no shared value',
    );
    return '$_temp0';
  }

  @override
  String get recordFieldDirection => 'Direction';

  @override
  String get recordFieldTxType => 'Type';

  @override
  String get recordFieldAvgPrice => 'Average price';

  @override
  String get recordFieldOdometerKm => 'Odometer (km)';

  @override
  String get recordFieldEnergyKwh => 'Energy (kWh)';

  @override
  String get recordFieldSets => 'Sets';

  @override
  String get recordFieldReps => 'Reps';

  @override
  String get recordFieldAvgHeartRate => 'Average heart rate';

  @override
  String get recordFieldMaxHeartRate => 'Max heart rate';

  @override
  String get recordFieldHrZoneMinutes => 'Heart rate zone minutes';

  @override
  String get recordFieldDistanceKm => 'Distance (km)';

  @override
  String get recordFieldZoneMinutes => 'Zone minutes';

  @override
  String get recordFieldSodiumMg => 'Sodium (mg)';

  @override
  String get recordFieldPotassiumMg => 'Potassium (mg)';

  @override
  String get recordFieldMagnesiumMg => 'Magnesium (mg)';

  @override
  String get recordFieldOmega3G => 'Omega-3 (g)';

  @override
  String get recordFieldIronMg => 'Iron (mg)';

  @override
  String get recordFieldVitB12Mcg => 'Vitamin B12 (µg)';

  @override
  String get recordFieldVitDIu => 'Vitamin D (IU)';

  @override
  String get recordFieldZincMg => 'Zinc (mg)';

  @override
  String get recordFieldGlycemicLoad => 'Glycemic load';

  @override
  String get recordFieldPortionGrams => 'Portion (g)';

  @override
  String get recordFieldLeftArmCm => 'Left arm (cm)';

  @override
  String get recordFieldRightArmCm => 'Right arm (cm)';

  @override
  String get recordFieldLeftThighCm => 'Left thigh (cm)';

  @override
  String get recordFieldRightThighCm => 'Right thigh (cm)';

  @override
  String get recordFieldLeftCalfCm => 'Left calf (cm)';

  @override
  String get recordFieldRightCalfCm => 'Right calf (cm)';

  @override
  String get recordFieldShouldersCm => 'Shoulders (cm)';

  @override
  String get recordFieldLabName => 'Lab';

  @override
  String get recordFieldBurnoutScore => 'Burnout score';

  @override
  String get recordFieldMentalClarity => 'Mental clarity';

  @override
  String get recordFieldDeepWorkHours => 'Deep work (hours)';

  @override
  String get recordFieldBreathworkMinutes => 'Breathwork (min)';

  @override
  String get recordFieldIntakeTiming => 'Intake timing';

  @override
  String get recordFieldScheduledTimes => 'Scheduled times';

  @override
  String get recordFieldIsCyclic => 'Taken in cycles';

  @override
  String get recordFieldCycleDaysOn => 'Days on';

  @override
  String get recordFieldCycleDaysOff => 'Days off';

  @override
  String get recordFieldScheduledTime => 'Scheduled time';

  @override
  String get recordFieldIsTaken => 'Taken';

  @override
  String get recordFieldCompletedDaysJson => 'Completed days';

  @override
  String get recordFieldScore => 'Score';
}
