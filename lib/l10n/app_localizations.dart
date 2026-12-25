import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('es', '419'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('tr'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  /// No description provided for @pendingWithdrawalBannerLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get pendingWithdrawalBannerLabel;

  /// No description provided for @pendingWithdrawalBannerClosed.
  ///
  /// In en, this message translates to:
  /// **'Some permissions were turned off for your safety.'**
  String get pendingWithdrawalBannerClosed;

  /// No description provided for @pendingWithdrawalBannerLoopStopped.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t finish turning off some permissions, so we stopped retrying.'**
  String get pendingWithdrawalBannerLoopStopped;

  /// No description provided for @pendingWithdrawalBannerOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get pendingWithdrawalBannerOk;

  /// No description provided for @pendingWithdrawalBannerReopen.
  ///
  /// In en, this message translates to:
  /// **'Turn permissions back on'**
  String get pendingWithdrawalBannerReopen;

  /// No description provided for @bloodCatalogRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'About these ranges'**
  String get bloodCatalogRangeTitle;

  /// No description provided for @bloodCatalogRangeBody.
  ///
  /// In en, this message translates to:
  /// **'These are catalog ranges, not ranges from your laboratory report. Check the units and reference interval on your own report.'**
  String get bloodCatalogRangeBody;

  /// No description provided for @bloodCatalogReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review your results'**
  String get bloodCatalogReviewTitle;

  /// No description provided for @bloodCatalogReviewBody.
  ///
  /// In en, this message translates to:
  /// **'A value inside or outside these ranges cannot, by itself, diagnose or rule out a condition. Discuss your results with a qualified clinician.'**
  String get bloodCatalogReviewBody;

  /// No description provided for @bloodCatalogUrgentNotice.
  ///
  /// In en, this message translates to:
  /// **'This screen does not assess emergencies. For urgent symptoms, seek urgent medical care.'**
  String get bloodCatalogUrgentNotice;

  /// No description provided for @lifeGratitudeGuidance.
  ///
  /// In en, this message translates to:
  /// **'You can leave lines empty. Save when you are ready.'**
  String get lifeGratitudeGuidance;

  /// No description provided for @lifeBreathingGuidance.
  ///
  /// In en, this message translates to:
  /// **'Choose a rhythm and follow the timer. You can pause at any time.'**
  String get lifeBreathingGuidance;

  /// No description provided for @settingsMentorSampleLabel.
  ///
  /// In en, this message translates to:
  /// **'EXAMPLE STYLE'**
  String get settingsMentorSampleLabel;

  /// No description provided for @settingsMentorCalmSample1.
  ///
  /// In en, this message translates to:
  /// **'Choose one small step that feels manageable today.'**
  String get settingsMentorCalmSample1;

  /// No description provided for @settingsMentorCalmSample2.
  ///
  /// In en, this message translates to:
  /// **'You can adjust your plan without abandoning it.'**
  String get settingsMentorCalmSample2;

  /// No description provided for @settingsMentorToughSample1.
  ///
  /// In en, this message translates to:
  /// **'Choose your next action and decide when you will do it.'**
  String get settingsMentorToughSample1;

  /// No description provided for @settingsMentorToughSample2.
  ///
  /// In en, this message translates to:
  /// **'Make the plan specific: what, when and where?'**
  String get settingsMentorToughSample2;

  /// No description provided for @settingsMentorStoicSample1.
  ///
  /// In en, this message translates to:
  /// **'Focus on what you can influence today.'**
  String get settingsMentorStoicSample1;

  /// No description provided for @settingsMentorStoicSample2.
  ///
  /// In en, this message translates to:
  /// **'Return to the next step within your control.'**
  String get settingsMentorStoicSample2;

  /// No description provided for @settingsMemoryCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notes saved in this category yet.'**
  String get settingsMemoryCategoryEmpty;

  /// No description provided for @settingsMemoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved notes yet. Add a note above to remember a preference or detail.'**
  String get settingsMemoryEmpty;

  /// No description provided for @settingsMemoryExamples.
  ///
  /// In en, this message translates to:
  /// **'Example: “I prefer morning workouts” or “I study best in a quiet room”.'**
  String get settingsMemoryExamples;

  /// No description provided for @settingsMemoryAddedOn.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String settingsMemoryAddedOn(String date);

  /// Sleep-screen calculation explanation; retain existing equations and citation, localize presentation only.
  ///
  /// In en, this message translates to:
  /// **'SLEEP METRICS — HOW COMPUTED\n\n1) Time In Bed (TIB)\n   = Wake Time − Bed Time\n   = {wakeTime} − {bedTime}\n   = {tibMinutes} min  ({tibHours}h)\n\n2) Total Sleep Time (TST)\n   = TIB − SOL − WASO\n   = {tibMinutes} − {solMinutes} − {wasoMinutes}\n   = {tstMinutes} min  ({tstHours}h)\n\n3) Sleep Efficiency (SE%)\n   = (TST / TIB) × 100\n   = ({tstMinutes} / {tibMinutes}) × 100\n   = {efficiencyPercent}%\n\nDefinitions\n  SOL  = Sleep Onset Latency (time to fall asleep)\n  WASO = Wake After Sleep Onset (awake time during night)\n\nRef: Buysse et al. PSQI 1989; AASM Standards\n'**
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
  );

  /// No description provided for @routinesSuggestMindHeadline.
  ///
  /// In en, this message translates to:
  /// **'07:00 — try the start of the day'**
  String get routinesSuggestMindHeadline;

  /// No description provided for @routinesSuggestMindRationale.
  ///
  /// In en, this message translates to:
  /// **'Try a quiet time that fits your morning.'**
  String get routinesSuggestMindRationale;

  /// No description provided for @routinesSuggestSleepHeadline.
  ///
  /// In en, this message translates to:
  /// **'22:00 — one hour before bedtime'**
  String get routinesSuggestSleepHeadline;

  /// No description provided for @routinesSuggestSleepRationale.
  ///
  /// In en, this message translates to:
  /// **'Choose a consistent time before bed that suits you.'**
  String get routinesSuggestSleepRationale;

  /// No description provided for @routinesSuggestMovementHeadline.
  ///
  /// In en, this message translates to:
  /// **'17:30 — late afternoon'**
  String get routinesSuggestMovementHeadline;

  /// No description provided for @routinesSuggestMovementRationale.
  ///
  /// In en, this message translates to:
  /// **'Try this time and adjust it to your schedule.'**
  String get routinesSuggestMovementRationale;

  /// No description provided for @routinesSuggestNutritionHeadline.
  ///
  /// In en, this message translates to:
  /// **'08:00 — pair it with breakfast'**
  String get routinesSuggestNutritionHeadline;

  /// No description provided for @routinesSuggestNutritionRationale.
  ///
  /// In en, this message translates to:
  /// **'Use breakfast as a reminder for your routine.'**
  String get routinesSuggestNutritionRationale;

  /// No description provided for @routinesSuggestFocusHeadline.
  ///
  /// In en, this message translates to:
  /// **'09:30 — a morning focus block'**
  String get routinesSuggestFocusHeadline;

  /// No description provided for @routinesSuggestFocusRationale.
  ///
  /// In en, this message translates to:
  /// **'Reserve a focus block that works for your day.'**
  String get routinesSuggestFocusRationale;

  /// Routines list: screen title.
  ///
  /// In en, this message translates to:
  /// **'My routines'**
  String get rutinStringsRoutinesTitle;

  /// Routine screens: generic screen title.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get rutinStringsRoutineScreenTitle;

  /// Routines list: today summary label.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rutinStringsRoutinesTodayLabel;

  /// Routines list: caption under today's completed count.
  ///
  /// In en, this message translates to:
  /// **'routines completed'**
  String get rutinStringsRoutinesTodayCaption;

  /// Routines list: shown when no routine is due today.
  ///
  /// In en, this message translates to:
  /// **'No routines for today'**
  String get rutinStringsRoutinesTodayNoRoutine;

  /// Routines list: routine row state, completed today.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get rutinStringsRoutineDoneToday;

  /// Routines list: routine row state, not yet completed today.
  ///
  /// In en, this message translates to:
  /// **'Waiting today'**
  String get rutinStringsRoutineWaitingToday;

  /// Routines list: last 7 days completion; pct is a preformatted percentage such as 62%.
  ///
  /// In en, this message translates to:
  /// **'last 7 days {pct}'**
  String rutinStringsRoutineLast7(String pct);

  /// Routines list: button to complete a routine today.
  ///
  /// In en, this message translates to:
  /// **'Complete today'**
  String get rutinStringsRoutineMarkDone;

  /// Routines list: accessibility label to complete the named routine today.
  ///
  /// In en, this message translates to:
  /// **'Complete {name} today'**
  String rutinStringsRoutineMarkDoneFor(String name);

  /// Routines list: confirmation after a routine is completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get rutinStringsRoutineMarkedDone;

  /// Routines list: link to the routine insights screen.
  ///
  /// In en, this message translates to:
  /// **'Routine insights'**
  String get rutinStringsRoutinesInsightsLink;

  /// Routines list: empty state title.
  ///
  /// In en, this message translates to:
  /// **'No routines yet'**
  String get rutinStringsRoutinesEmptyTitle;

  /// Routines list: empty state body.
  ///
  /// In en, this message translates to:
  /// **'You have no saved routines. They will be listed here once they exist.'**
  String get rutinStringsRoutinesEmptyBody;

  /// Routines list: unit word after the routine count.
  ///
  /// In en, this message translates to:
  /// **'routines'**
  String get rutinStringsRoutinesCountSuffix;

  /// Routine insights: screen title.
  ///
  /// In en, this message translates to:
  /// **'Routine insights'**
  String get rutinStringsInsightsTitle;

  /// Routine insights: consistency card title.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get rutinStringsInsightsConsistency;

  /// Routine insights: consistency card caption.
  ///
  /// In en, this message translates to:
  /// **'last 30 days, average per routine'**
  String get rutinStringsInsightsConsistencyCaption;

  /// Routine insights: active routines stat label.
  ///
  /// In en, this message translates to:
  /// **'Active routines'**
  String get rutinStringsInsightsStatActive;

  /// Routine insights: last 30 days stat label.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get rutinStringsInsightsStatLast30;

  /// Routine insights: total completions stat label.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get rutinStringsInsightsStatTotal;

  /// Routine insights: most completed routine sentence.
  ///
  /// In en, this message translates to:
  /// **'Your most completed routine in the last 30 days: {name} ({n} days).'**
  String rutinStringsInsightTop(String name, int n);

  /// Routine insights: strongest weekday sentence.
  ///
  /// In en, this message translates to:
  /// **'Your strongest weekday: {day}.'**
  String rutinStringsInsightWeekday(String day);

  /// Routine insights: completions by area section title.
  ///
  /// In en, this message translates to:
  /// **'By area'**
  String get rutinStringsInsightsModulesTitle;

  /// Routine insights: area row value; pct is a preformatted percentage such as 62%.
  ///
  /// In en, this message translates to:
  /// **'{count} completions · {pct}'**
  String rutinStringsInsightsModuleValue(int count, String pct);

  /// Routine insights: health data section title.
  ///
  /// In en, this message translates to:
  /// **'Health data'**
  String get rutinStringsInsightsHealthTitle;

  /// Routine detail: caption under the streak count.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get rutinStringsRoutineStreakCaption;

  /// Routine detail: longest streak label.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get rutinStringsRoutineLongest;

  /// Routine detail: habit strength label.
  ///
  /// In en, this message translates to:
  /// **'Habit strength'**
  String get rutinStringsRoutineStrength;

  /// Routine detail: last 30 days label.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get rutinStringsRoutineLast30;

  /// Routine detail: short day count such as 5 d.
  ///
  /// In en, this message translates to:
  /// **'{n} d'**
  String rutinStringsRoutineDaysShort(int n);

  /// Routine detail: note shown when a grace day kept the streak.
  ///
  /// In en, this message translates to:
  /// **'A grace day was used; the streak continues.'**
  String get rutinStringsRoutineFreezeNote;

  /// Routine detail: today section title.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rutinStringsRoutineTodayTitle;

  /// Routine detail: details section title.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get rutinStringsRoutineDetailsTitle;

  /// Routine detail: area row label.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get rutinStringsRoutineKvArea;

  /// Routine detail: frequency row label.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get rutinStringsRoutineKvFrequency;

  /// Routine detail: streak type row label.
  ///
  /// In en, this message translates to:
  /// **'Streak type'**
  String get rutinStringsRoutineKvStreakType;

  /// Routine detail: important flag row label.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get rutinStringsRoutineKvCritical;

  /// Routine detail: reminder row label.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get rutinStringsRoutineKvReminder;

  /// Routine detail: tracking row label.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get rutinStringsRoutineKvTracking;

  /// Routine detail: identity statement row label.
  ///
  /// In en, this message translates to:
  /// **'Identity statement'**
  String get rutinStringsRoutineKvIdentity;

  /// Routine detail: template source row label.
  ///
  /// In en, this message translates to:
  /// **'Template source'**
  String get rutinStringsRoutineKvTemplate;

  /// Routine detail: affirmative row value.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get rutinStringsRoutineYes;

  /// Routine heatmap: section title.
  ///
  /// In en, this message translates to:
  /// **'Last 12 weeks'**
  String get rutinStringsHeatmapTitle;

  /// Routine heatmap: legend, done day.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get rutinStringsHeatmapLegendDone;

  /// Routine heatmap: legend, skipped day.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get rutinStringsHeatmapLegendSkipped;

  /// Routine heatmap: legend, day without a record.
  ///
  /// In en, this message translates to:
  /// **'No record'**
  String get rutinStringsHeatmapLegendNone;

  /// Routine heatmap: accessibility summary of done and skipped days.
  ///
  /// In en, this message translates to:
  /// **'In the last 12 weeks: {done} days done, {skipped} skipped.'**
  String rutinStringsHeatmapSummary(int done, int skipped);

  /// Routine heatmap: cell state word, done.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get rutinStringsHeatmapStateDone;

  /// Routine heatmap: cell state word, skipped.
  ///
  /// In en, this message translates to:
  /// **'skipped'**
  String get rutinStringsHeatmapStateSkipped;

  /// Routine heatmap: cell state word, no record.
  ///
  /// In en, this message translates to:
  /// **'no record'**
  String get rutinStringsHeatmapStateNone;

  /// Routine weekly chart: section title.
  ///
  /// In en, this message translates to:
  /// **'Weekly completion'**
  String get rutinStringsWeeklyTitle;

  /// Routine weekly chart: accessibility label; list is a preformatted list of weekly counts.
  ///
  /// In en, this message translates to:
  /// **'Days done per week: {list}'**
  String rutinStringsWeeklyChartLabel(String list);

  /// Routine weekly chart: summary of total and best week.
  ///
  /// In en, this message translates to:
  /// **'{total} days done in 12 weeks. Best week: {best} days.'**
  String rutinStringsWeeklySummary(int total, int best);

  /// Routine weekly chart: empty state.
  ///
  /// In en, this message translates to:
  /// **'No completed days in this period.'**
  String get rutinStringsWeeklyEmpty;

  /// Routine detail: notes section title.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get rutinStringsRoutineNotesTitle;

  /// No description provided for @routinesSuggestFinanceWeeklyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Sunday 20:00 — weekly review'**
  String get routinesSuggestFinanceWeeklyHeadline;

  /// No description provided for @routinesSuggestFinanceWeeklyRationale.
  ///
  /// In en, this message translates to:
  /// **'Set aside a weekly time to review your finances.'**
  String get routinesSuggestFinanceWeeklyRationale;

  /// No description provided for @routinesSuggestHealthFallbackHeadline.
  ///
  /// In en, this message translates to:
  /// **'Try 07:30'**
  String get routinesSuggestHealthFallbackHeadline;

  /// No description provided for @routinesSuggestHealthFallbackRationale.
  ///
  /// In en, this message translates to:
  /// **'Pick a regular time that fits your day.'**
  String get routinesSuggestHealthFallbackRationale;

  /// No description provided for @routinesSuggestFinanceFallbackHeadline.
  ///
  /// In en, this message translates to:
  /// **'Consider a weekly review'**
  String get routinesSuggestFinanceFallbackHeadline;

  /// No description provided for @routinesSuggestFinanceFallbackRationale.
  ///
  /// In en, this message translates to:
  /// **'Try a weekly schedule and adjust it as needed.'**
  String get routinesSuggestFinanceFallbackRationale;

  /// No description provided for @routinesSuggestEducationFallbackHeadline.
  ///
  /// In en, this message translates to:
  /// **'09:00 — a morning focus window'**
  String get routinesSuggestEducationFallbackHeadline;

  /// No description provided for @routinesSuggestEducationFallbackRationale.
  ///
  /// In en, this message translates to:
  /// **'Choose a study time that suits your schedule.'**
  String get routinesSuggestEducationFallbackRationale;

  /// No description provided for @financeMerchantLabel.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get financeMerchantLabel;

  /// No description provided for @lifeJournalTemplatesSub.
  ///
  /// In en, this message translates to:
  /// **'Gratitude, Stoic, Morning Pages'**
  String get lifeJournalTemplatesSub;

  /// No description provided for @brainInsightsRecordedData.
  ///
  /// In en, this message translates to:
  /// **'RECORDED DATA'**
  String get brainInsightsRecordedData;

  /// No description provided for @nightThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get nightThemeSystem;

  /// No description provided for @nightThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get nightThemeLight;

  /// No description provided for @nightThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get nightThemeDark;

  /// No description provided for @nightThemeHelp.
  ///
  /// In en, this message translates to:
  /// **'System follows your device appearance.'**
  String get nightThemeHelp;

  /// Title of the one-time age declaration screen. Neutral; does not hint at any age threshold.
  ///
  /// In en, this message translates to:
  /// **'Before we begin'**
  String get ageGateTitle;

  /// Neutral explanation on the age declaration screen; states that the birth date itself is not stored.
  ///
  /// In en, this message translates to:
  /// **'Tell us your birth year and month. We only keep the outcome of this check, never your birth date.'**
  String get ageGateIntro;

  /// Label/hint of the birth year picker on the age declaration screen.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get ageGateYearLabel;

  /// Label/hint of the birth month picker on the age declaration screen.
  ///
  /// In en, this message translates to:
  /// **'Birth month'**
  String get ageGateMonthLabel;

  /// Continue button on the age declaration screen; disabled until both year and month are chosen.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get ageGateContinue;

  /// Title of the friendly lock view shown after an under-age declaration.
  ///
  /// In en, this message translates to:
  /// **'LifeOS isn\'t available for you'**
  String get ageGateLockedTitle;

  /// Friendly refusal text on the lock view; reassures that no data was deleted and export remains possible.
  ///
  /// In en, this message translates to:
  /// **'Thank you for being straightforward. LifeOS is made for adults, so we can\'t open the app for you. Nothing on this device has been deleted, and you can export your data at any time.'**
  String get ageGateLockedBody;

  /// Button on the lock view that opens the full data export screen.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get ageGateExportData;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @finance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get finance;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get education;

  /// No description provided for @life.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get life;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @heartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get heartRate;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @journal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journal;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get calories;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @carbs.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates'**
  String get carbs;

  /// No description provided for @fat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get fat;

  /// No description provided for @fiber.
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get fiber;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @medicalDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical Disclaimer'**
  String get medicalDisclaimerTitle;

  /// No description provided for @medicalDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'LifeOS is a tool designed to help you track personal health metrics. It is not intended to diagnose, treat, or provide medical advice. Data and insights in the app are not a substitute for a qualified healthcare professional.\n\nDo not make health decisions based solely on LifeOS data. Consult a licensed healthcare provider before changing any medication, treatment, or starting a new regimen.\n\nIn an emergency, call your local emergency number immediately.\n\nUsing LifeOS means you accept this disclaimer.'**
  String get medicalDisclaimerBody;

  /// No description provided for @medicalDisclaimerAcceptCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept this disclaimer'**
  String get medicalDisclaimerAcceptCheckbox;

  /// No description provided for @medicalDisclaimerAcceptButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get medicalDisclaimerAcceptButton;

  /// No description provided for @medicalDisclaimerCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get medicalDisclaimerCloseButton;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restorePurchases;

  /// No description provided for @restoreCompleted.
  ///
  /// In en, this message translates to:
  /// **'Restore requested. Access appears after purchase verification. If nothing changes, check the account used in your store.'**
  String get restoreCompleted;

  /// No description provided for @subscriptionActivated.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is now active.'**
  String get subscriptionActivated;

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add Vehicle'**
  String get addVehicle;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get invalidNumber;

  /// No description provided for @biologicalAge.
  ///
  /// In en, this message translates to:
  /// **'Biological Age'**
  String get biologicalAge;

  /// No description provided for @brainTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Brain'**
  String get brainTopBarLabel;

  /// No description provided for @brainCrossPatternsHero.
  ///
  /// In en, this message translates to:
  /// **'Cross patterns.'**
  String get brainCrossPatternsHero;

  /// No description provided for @appFailureDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get appFailureDetailsLabel;

  /// No description provided for @brainAskSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'ASK THE BRAIN'**
  String get brainAskSectionLabel;

  /// No description provided for @brainAskHelper.
  ///
  /// In en, this message translates to:
  /// **'Ask a question grounded in your own life data — e.g. \"what do I do on the days I sleep best?\"'**
  String get brainAskHelper;

  /// No description provided for @brainAskThinking.
  ///
  /// In en, this message translates to:
  /// **'Brain is thinking…'**
  String get brainAskThinking;

  /// No description provided for @brainAskButton.
  ///
  /// In en, this message translates to:
  /// **'Ask the brain'**
  String get brainAskButton;

  /// No description provided for @brainDisclaimerShort.
  ///
  /// In en, this message translates to:
  /// **'Suggestions are for information only; not diagnostic or investment advice.'**
  String get brainDisclaimerShort;

  /// No description provided for @brainInsightsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No patterns yet. Analysis needs at least 14 days of overlapping data, for example mood and sleep on the same days. A pattern is not guaranteed, even when there is enough data.'**
  String get brainInsightsEmpty;

  /// No description provided for @brainInsightsEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Start with a template'**
  String get brainInsightsEmptyCta;

  /// No description provided for @brainInsightActionCta.
  ///
  /// In en, this message translates to:
  /// **'Turn this into a routine'**
  String get brainInsightActionCta;

  /// No description provided for @brainInsightsSummary.
  ///
  /// In en, this message translates to:
  /// **'I caught {total} relationships — {strong} strong signals. Which one do you want to look at?'**
  String brainInsightsSummary(Object total, Object strong);

  /// No description provided for @brainFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All · {count}'**
  String brainFilterAll(Object count);

  /// No description provided for @brainFilterStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong · {count}'**
  String brainFilterStrong(Object count);

  /// No description provided for @brainNoStrongInFilter.
  ///
  /// In en, this message translates to:
  /// **'No strong patterns in this filter.'**
  String get brainNoStrongInFilter;

  /// No description provided for @brainCorrelationFootnote.
  ///
  /// In en, this message translates to:
  /// **'Patterns are correlations. Strength ≥ 0.85 strong · 0.60–0.85 possible · at least 14 shared days. They don\'t imply causation — they\'re signals that move together.'**
  String get brainCorrelationFootnote;

  /// No description provided for @brainInsightSentencePositive.
  ///
  /// In en, this message translates to:
  /// **'As \"{a}\" rises, \"{b}\" tends to rise too.'**
  String brainInsightSentencePositive(Object a, Object b);

  /// No description provided for @brainInsightSentenceNegative.
  ///
  /// In en, this message translates to:
  /// **'As \"{a}\" rises, \"{b}\" tends to fall.'**
  String brainInsightSentenceNegative(Object a, Object b);

  /// No description provided for @brainVerdictStrong.
  ///
  /// In en, this message translates to:
  /// **'strong'**
  String get brainVerdictStrong;

  /// No description provided for @brainVerdictCandidate.
  ///
  /// In en, this message translates to:
  /// **'possible'**
  String get brainVerdictCandidate;

  /// Source-transparency line under an expanded correlation row.
  ///
  /// In en, this message translates to:
  /// **'Measured over {n} shared days (r = {r}).'**
  String brainInsightDetailStats(Object n, Object r);

  /// Date window the correlation is based on (source transparency).
  ///
  /// In en, this message translates to:
  /// **'Window: {start} – {end}'**
  String brainInsightDetailRange(Object start, Object end);

  /// No description provided for @brainInsightNotCausation.
  ///
  /// In en, this message translates to:
  /// **'Correlation, not causation — a signal worth watching, not a diagnosis.'**
  String get brainInsightNotCausation;

  /// No description provided for @brainInsightConfHigh.
  ///
  /// In en, this message translates to:
  /// **'High confidence'**
  String get brainInsightConfHigh;

  /// No description provided for @brainInsightConfMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium confidence'**
  String get brainInsightConfMedium;

  /// No description provided for @brainInsightConfLow.
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get brainInsightConfLow;

  /// No description provided for @brainInsightConfUncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get brainInsightConfUncertain;

  /// Insights: period summary card title.
  ///
  /// In en, this message translates to:
  /// **'Period summary'**
  String get periodSummaryTitle;

  /// Period summary: says the figures are computed from the user's records on the device (not AI).
  ///
  /// In en, this message translates to:
  /// **'Calculated on this device from your records.'**
  String get periodSummaryComputedNote;

  /// Period summary: week period chip.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get periodSummaryWeek;

  /// Period summary: month period chip.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodSummaryMonth;

  /// Period summary: running week compared with the equal-length part of the previous week.
  ///
  /// In en, this message translates to:
  /// **'This week so far, compared with the same part of last week.'**
  String get periodSummaryWeekSoFar;

  /// Period summary: running month compared with the equal-length part of the previous month.
  ///
  /// In en, this message translates to:
  /// **'This month so far, compared with the same part of last month.'**
  String get periodSummaryMonthSoFar;

  /// Period summary: empty state, no numbers are shown.
  ///
  /// In en, this message translates to:
  /// **'No records in this area for this period yet.'**
  String get periodSummaryEmpty;

  /// Period summary: number of records.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{count} records}}'**
  String periodSummaryRecords(int count);

  /// Period summary: number of distinct days with records.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{on 1 day} other{on {count} days}}'**
  String periodSummaryDays(int count);

  /// Period summary: mean, minimum and maximum of the recorded values (already formatted numbers).
  ///
  /// In en, this message translates to:
  /// **'Average {mean} (lowest {min}, highest {max})'**
  String periodSummaryMean(String mean, String min, String max);

  /// Period summary: only one value was recorded, so no average is shown.
  ///
  /// In en, this message translates to:
  /// **'One value: {value}'**
  String periodSummarySingleValue(String value);

  /// Period summary: explicit 'did not happen' entries are counted as 0 in the figures.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry marked as did not happen, counted as 0} other{{count} entries marked as did not happen, counted as 0}}'**
  String periodSummaryAbsent(int count);

  /// Period summary: a metric recorded only in the previous period.
  ///
  /// In en, this message translates to:
  /// **'No records this period'**
  String get periodSummaryNoneThisPeriod;

  /// Period summary: record count of the previous period; records is periodSummaryRecords.
  ///
  /// In en, this message translates to:
  /// **'Previous period: {records}'**
  String periodSummaryPrevious(String records);

  /// Period summary: nothing to compare with.
  ///
  /// In en, this message translates to:
  /// **'No records in the previous period, so no comparison.'**
  String get periodSummaryNoPrevious;

  /// Period summary: difference of the averages against the previous period (signed, formatted).
  ///
  /// In en, this message translates to:
  /// **'Average change: {delta}'**
  String periodSummaryMeanChange(String delta);

  /// Period summary: averages of both periods are equal.
  ///
  /// In en, this message translates to:
  /// **'Average unchanged'**
  String get periodSummaryMeanSame;

  /// Period summary: at least one period has fewer than two values.
  ///
  /// In en, this message translates to:
  /// **'Too few values to compare averages.'**
  String get periodSummaryMeanTooLittle;

  /// Period summary: the difference of the averages cannot be represented.
  ///
  /// In en, this message translates to:
  /// **'Averages could not be compared.'**
  String get periodSummaryMeanNotComparable;

  /// Period summary: expandable list of the records the figures were computed from.
  ///
  /// In en, this message translates to:
  /// **'Sources: {count, plural, =1{1 record} other{{count} records}}'**
  String periodSummarySources(int count);

  /// Period summary: source list is capped; this many records are not listed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more record not listed} other{{count} more records not listed}}'**
  String periodSummarySourcesMore(int count);

  /// Period summary: a source entry explicitly marked as did not happen.
  ///
  /// In en, this message translates to:
  /// **'did not happen'**
  String get periodSummarySourceAbsent;

  /// Period summary: sensitive areas (health, finance) are hidden while their switch is off.
  ///
  /// In en, this message translates to:
  /// **'Areas whose category is turned off in memory settings are not shown here.'**
  String get periodSummaryHiddenNote;

  /// Period summary: a non-zero value too small to show with six decimals.
  ///
  /// In en, this message translates to:
  /// **'almost 0'**
  String get periodSummaryNearZero;

  /// Number of matched days of data behind a relationship (n). Shown on the insight card.
  ///
  /// In en, this message translates to:
  /// **'{n} days of data'**
  String brainInsightConfDays(Object n);

  /// Shown instead of an insight sentence when fewer than 14 matched days exist. Must not claim a relationship.
  ///
  /// In en, this message translates to:
  /// **'Not enough data ({n} days) — no relationship claimed'**
  String brainInsightConfInsufficient(Object n);

  /// No description provided for @brainInsightConfNotCausationShort.
  ///
  /// In en, this message translates to:
  /// **'A relationship, not a cause'**
  String get brainInsightConfNotCausationShort;

  /// Insight sentence for a next-day (lag 1) positive association. Never implies causation.
  ///
  /// In en, this message translates to:
  /// **'After a day with higher \"{a}\", \"{b}\" tends to be higher the next day.'**
  String brainInsightSentenceLaggedPositive(Object a, Object b);

  /// Insight sentence for a next-day (lag 1) negative association. Never implies causation.
  ///
  /// In en, this message translates to:
  /// **'After a day with higher \"{a}\", \"{b}\" tends to be lower the next day.'**
  String brainInsightSentenceLaggedNegative(Object a, Object b);

  /// 95% confidence interval for the correlation coefficient (Fisher z).
  ///
  /// In en, this message translates to:
  /// **'95% range for r: {low} to {high}.'**
  String brainInsightDetailInterval(Object low, Object high);

  /// Plain-language median split: average of b on higher-a days vs lower-a days, with day counts.
  ///
  /// In en, this message translates to:
  /// **'Higher \"{a}\" days (n={highDays}): \"{b}\" averaged {highMean} · lower days (n={lowDays}): {lowMean}.'**
  String brainInsightDetailSplit(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  );

  /// Median split for a next-day pattern: previous-day a vs next-day b.
  ///
  /// In en, this message translates to:
  /// **'After higher \"{a}\" days (n={highDays}): next-day \"{b}\" averaged {highMean} · after lower days (n={lowDays}): {lowMean}.'**
  String brainInsightDetailSplitLagged(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  );

  /// Insight sentence for a lagged (2 to 7 days later) positive association. Never implies causation.
  ///
  /// In en, this message translates to:
  /// **'After a day with higher \"{a}\", \"{b}\" tends to be higher {days} days later.'**
  String brainInsightSentenceLaterPositive(Object a, Object b, int days);

  /// Insight sentence for a lagged (2 to 7 days later) negative association. Never implies causation.
  ///
  /// In en, this message translates to:
  /// **'After a day with higher \"{a}\", \"{b}\" tends to be lower {days} days later.'**
  String brainInsightSentenceLaterNegative(Object a, Object b, int days);

  /// Median split for a lagged pattern 2 to 7 days later: earlier-day a vs later-day b.
  ///
  /// In en, this message translates to:
  /// **'After higher \"{a}\" days (n={highDays}): \"{b}\" {days} days later averaged {highMean} · after lower days (n={lowDays}): {lowMean}.'**
  String brainInsightDetailSplitLater(
    Object a,
    Object b,
    int days,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  );

  /// Honest insufficient-data note: how many more shared days a candidate pair needs. No insight is claimed.
  ///
  /// In en, this message translates to:
  /// **'\"{a}\" × \"{b}\": not enough shared days yet — more needed: {days}.'**
  String brainInsightPendingNote(Object a, Object b, Object days);

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'LifeOS is locked'**
  String get appLockTitle;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock to continue.'**
  String get appLockSubtitle;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// Shown by the OS biometric/passcode prompt when unlocking the app.
  ///
  /// In en, this message translates to:
  /// **'Unlock LifeOS to see your data'**
  String get appLockReason;

  /// No description provided for @appLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up Face ID, Touch ID, fingerprint or a device passcode to use App lock.'**
  String get appLockUnavailable;

  /// No description provided for @appLockSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLockSettingTitle;

  /// No description provided for @appLockSettingSub.
  ///
  /// In en, this message translates to:
  /// **'Ask for Face ID, fingerprint or your device passcode when LifeOS opens.'**
  String get appLockSettingSub;

  /// No description provided for @brainStreakForgivenessNote.
  ///
  /// In en, this message translates to:
  /// **'Missing a day doesn\'t break a habit — research shows a single skip doesn\'t set you back. Pick up where you left off.'**
  String get brainStreakForgivenessNote;

  /// No description provided for @reengageChannelName.
  ///
  /// In en, this message translates to:
  /// **'Gentle check-ins'**
  String get reengageChannelName;

  /// No description provided for @reengageChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'A rare, kind invitation to look back at what your twin learned — never a nag.'**
  String get reengageChannelDesc;

  /// No description provided for @earlyWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Week two — the trickiest bend'**
  String get earlyWindowTitle;

  /// No description provided for @earlyWindowBody.
  ///
  /// In en, this message translates to:
  /// **'Habits settle in about 66 days on average, and weeks 2–3 are where most people slip. Missing a day doesn\'t undo anything — small continues are enough.'**
  String get earlyWindowBody;

  /// No description provided for @reengageTitle.
  ///
  /// In en, this message translates to:
  /// **'A quiet week — that\'s okay'**
  String get reengageTitle;

  /// No description provided for @reengageBody.
  ///
  /// In en, this message translates to:
  /// **'Two minutes is enough to look at what your twin learned about you. No logging required.'**
  String get reengageBody;

  /// No description provided for @routinesTodayCompleteAction.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get routinesTodayCompleteAction;

  /// No description provided for @routinesSkipToday.
  ///
  /// In en, this message translates to:
  /// **'Skip today on purpose'**
  String get routinesSkipToday;

  /// No description provided for @routinesSkipTodaySub.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t hurt your streak or strength — it\'s a choice, not a miss.'**
  String get routinesSkipTodaySub;

  /// No description provided for @routinesTodaySkippedSnack.
  ///
  /// In en, this message translates to:
  /// **'{name} skipped today — your streak is safe.'**
  String routinesTodaySkippedSnack(Object name);

  /// No description provided for @todayFreshStartKicker.
  ///
  /// In en, this message translates to:
  /// **'FRESH START'**
  String get todayFreshStartKicker;

  /// No description provided for @todayFreshStartWeek.
  ///
  /// In en, this message translates to:
  /// **'New week — a good moment to start something small.'**
  String get todayFreshStartWeek;

  /// No description provided for @todayFreshStartMonth.
  ///
  /// In en, this message translates to:
  /// **'New month — a good moment to start something small.'**
  String get todayFreshStartMonth;

  /// No description provided for @todayFreshStartCta.
  ///
  /// In en, this message translates to:
  /// **'Browse programs'**
  String get todayFreshStartCta;

  /// No description provided for @todayFreshStartDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not today'**
  String get todayFreshStartDismiss;

  /// No description provided for @routinesStrengthLabel.
  ///
  /// In en, this message translates to:
  /// **'HABIT STRENGTH'**
  String get routinesStrengthLabel;

  /// No description provided for @routinesStrengthHint.
  ///
  /// In en, this message translates to:
  /// **'Recent days weigh more — a miss dents it, never resets it.'**
  String get routinesStrengthHint;

  /// No description provided for @settingsRowYourDataTitle.
  ///
  /// In en, this message translates to:
  /// **'About your data'**
  String get settingsRowYourDataTitle;

  /// No description provided for @settingsRowYourDataSub.
  ///
  /// In en, this message translates to:
  /// **'Where it lives, what the AI sees, what syncs'**
  String get settingsRowYourDataSub;

  /// No description provided for @yourDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Data'**
  String get yourDataTitle;

  /// No description provided for @yourDataHero.
  ///
  /// In en, this message translates to:
  /// **'Local logging. Manual entries work offline.'**
  String get yourDataHero;

  /// No description provided for @yourDataWhereTitle.
  ///
  /// In en, this message translates to:
  /// **'WHERE IT LIVES'**
  String get yourDataWhereTitle;

  /// No description provided for @yourDataWhereBody.
  ///
  /// In en, this message translates to:
  /// **'LifeOS keeps records on this device. If you enable cloud sync, supported measurement records are also sent to your account. Storage protection depends on the platform and storage type.'**
  String get yourDataWhereBody;

  /// No description provided for @yourDataAiTitle.
  ///
  /// In en, this message translates to:
  /// **'WHAT THE AI SEES'**
  String get yourDataAiTitle;

  /// No description provided for @yourDataAiBody.
  ///
  /// In en, this message translates to:
  /// **'Online AI receives only the text shown in a separate approval for each request, including a local reference date when needed. The approval names the provider and model. Your saved history, photos and audio are not automatically attached. Manual logging works offline without AI.'**
  String get yourDataAiBody;

  /// No description provided for @yourDataSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'WHAT SYNCS — ONLY IF YOU TURN IT ON'**
  String get yourDataSyncTitle;

  /// No description provided for @yourDataSyncBody.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync is off until you enable it for a signed-in account. It covers supported measurements and entries; it is not a complete backup of every area. Review the privacy details before enabling sync or external data sources.'**
  String get yourDataSyncBody;

  /// No description provided for @yourDataProofTitle.
  ///
  /// In en, this message translates to:
  /// **'SEE IT FOR YOURSELF'**
  String get yourDataProofTitle;

  /// No description provided for @yourDataProofBody.
  ///
  /// In en, this message translates to:
  /// **'Manual logging and available local insights work offline. Optional online AI needs a connection, an available service and your approval of the exact text for each request. Cloud sync is a separate choice; manual entry remains available when AI is unavailable.'**
  String get yourDataProofBody;

  /// No description provided for @yourDataYoursTitle.
  ///
  /// In en, this message translates to:
  /// **'IT\'S YOURS TO TAKE'**
  String get yourDataYoursTitle;

  /// No description provided for @yourDataBackupCta.
  ///
  /// In en, this message translates to:
  /// **'Back up your data'**
  String get yourDataBackupCta;

  /// No description provided for @yourDataPolicyCta.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get yourDataPolicyCta;

  /// No description provided for @todayCaptureHint.
  ///
  /// In en, this message translates to:
  /// **'Type it: \"coffee 45, water 500, slept 8 hours\"'**
  String get todayCaptureHint;

  /// No description provided for @todayCaptureVoiceStart.
  ///
  /// In en, this message translates to:
  /// **'Speak your day'**
  String get todayCaptureVoiceStart;

  /// No description provided for @todayCaptureVoiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop and insert the text'**
  String get todayCaptureVoiceStop;

  /// No description provided for @todayCaptureVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input isn\'t available on this device or language. You can type instead.'**
  String get todayCaptureVoiceUnavailable;

  /// No description provided for @todayCaptureSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} entries saved'**
  String todayCaptureSaved(Object count);

  /// No description provided for @captureSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'HERE\'S WHAT I UNDERSTOOD'**
  String get captureSheetTitle;

  /// No description provided for @captureSheetUnknown.
  ///
  /// In en, this message translates to:
  /// **'not understood — won\'t be saved'**
  String get captureSheetUnknown;

  /// No description provided for @captureSheetUnknownLabel.
  ///
  /// In en, this message translates to:
  /// **'Not understood'**
  String get captureSheetUnknownLabel;

  /// No description provided for @captureSheetLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'check this'**
  String get captureSheetLowConfidence;

  /// No description provided for @captureSheetEdit.
  ///
  /// In en, this message translates to:
  /// **'Fix value'**
  String get captureSheetEdit;

  /// No description provided for @captureSheetEditInvalid.
  ///
  /// In en, this message translates to:
  /// **'This value doesn\'t fit this entry type.'**
  String get captureSheetEditInvalid;

  /// No description provided for @captureSheetApply.
  ///
  /// In en, this message translates to:
  /// **'Add {count} entries'**
  String captureSheetApply(Object count);

  /// No description provided for @captureSheetCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get captureSheetCancel;

  /// No description provided for @captureTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get captureTypeExpense;

  /// No description provided for @captureTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get captureTypeIncome;

  /// No description provided for @captureTypeWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get captureTypeWater;

  /// No description provided for @captureTypeSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get captureTypeSleep;

  /// No description provided for @captureTypeCaffeine.
  ///
  /// In en, this message translates to:
  /// **'Caffeine'**
  String get captureTypeCaffeine;

  /// No description provided for @captureTypeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get captureTypeWorkout;

  /// No description provided for @captureTypeSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get captureTypeSteps;

  /// No description provided for @captureTypeMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get captureTypeMood;

  /// No description provided for @captureTypeBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get captureTypeBill;

  /// No description provided for @captureTypeAppointment.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get captureTypeAppointment;

  /// No description provided for @captureTypeWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get captureTypeWarranty;

  /// No description provided for @captureTypeReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get captureTypeReceipt;

  /// No description provided for @captureSheetDateNeeded.
  ///
  /// In en, this message translates to:
  /// **'date needed'**
  String get captureSheetDateNeeded;

  /// No description provided for @captureTwinTitle.
  ///
  /// In en, this message translates to:
  /// **'Looks like a duplicate'**
  String get captureTwinTitle;

  /// No description provided for @captureTwinBody.
  ///
  /// In en, this message translates to:
  /// **'You already saved something very similar. Add it again anyway?'**
  String get captureTwinBody;

  /// No description provided for @captureTwinAdd.
  ///
  /// In en, this message translates to:
  /// **'Add anyway'**
  String get captureTwinAdd;

  /// No description provided for @todayCaptureDuplicatesSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} already saved — skipped'**
  String todayCaptureDuplicatesSkipped(Object count);

  /// No description provided for @financeDueTitle.
  ///
  /// In en, this message translates to:
  /// **'DUE NOW'**
  String get financeDueTitle;

  /// No description provided for @financeDueConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log it'**
  String get financeDueConfirm;

  /// No description provided for @financeDueSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get financeDueSkip;

  /// No description provided for @financeDueLoggedSnack.
  ///
  /// In en, this message translates to:
  /// **'{title} logged'**
  String financeDueLoggedSnack(Object title);

  /// No description provided for @financeSubsYearlyTotal.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} / year'**
  String financeSubsYearlyTotal(Object amount);

  /// No description provided for @financeSubsDueBadge.
  ///
  /// In en, this message translates to:
  /// **'due now'**
  String get financeSubsDueBadge;

  /// No description provided for @financeSubKindSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get financeSubKindSubscription;

  /// No description provided for @financeSubKindBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get financeSubKindBill;

  /// No description provided for @financeSubKindRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get financeSubKindRent;

  /// No description provided for @financeSubKindSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get financeSubKindSalary;

  /// No description provided for @financeSubsFieldNextCharge.
  ///
  /// In en, this message translates to:
  /// **'Next due date (optional)'**
  String get financeSubsFieldNextCharge;

  /// No description provided for @financeBudgetMethodFlat.
  ///
  /// In en, this message translates to:
  /// **'Free-form'**
  String get financeBudgetMethodFlat;

  /// No description provided for @financeBudgetMethod503020.
  ///
  /// In en, this message translates to:
  /// **'50/30/20'**
  String get financeBudgetMethod503020;

  /// No description provided for @financeBudgetMethodZeroBased.
  ///
  /// In en, this message translates to:
  /// **'Zero-based'**
  String get financeBudgetMethodZeroBased;

  /// No description provided for @financeBudgetUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned: {amount}'**
  String financeBudgetUnassigned(Object amount);

  /// No description provided for @financeBudgetOverAssigned.
  ///
  /// In en, this message translates to:
  /// **'Over-assigned: {amount}'**
  String financeBudgetOverAssigned(Object amount);

  /// No description provided for @financeBudgetAllAssigned.
  ///
  /// In en, this message translates to:
  /// **'Every unit has a job.'**
  String get financeBudgetAllAssigned;

  /// No description provided for @financeBudgetNoIncomeNote.
  ///
  /// In en, this message translates to:
  /// **'No income logged this month — targets can\'t be derived, and we don\'t invent them.'**
  String get financeBudgetNoIncomeNote;

  /// No description provided for @financeBudgetApply503020.
  ///
  /// In en, this message translates to:
  /// **'Apply from real income'**
  String get financeBudgetApply503020;

  /// No description provided for @financeBudget503020Applied.
  ///
  /// In en, this message translates to:
  /// **'3 envelopes set from this month\'s real income'**
  String get financeBudget503020Applied;

  /// No description provided for @financeBudgetCatNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs'**
  String get financeBudgetCatNeeds;

  /// No description provided for @financeBudgetCatWants.
  ///
  /// In en, this message translates to:
  /// **'Wants'**
  String get financeBudgetCatWants;

  /// No description provided for @financeBudgetCatSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get financeBudgetCatSavings;

  /// No description provided for @financeReflectTitle.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY REFLECTION'**
  String get financeReflectTitle;

  /// No description provided for @financeReflectObservation.
  ///
  /// In en, this message translates to:
  /// **'This week you spent {amount} — {category} led.'**
  String financeReflectObservation(Object amount, Object category);

  /// No description provided for @financeReflectQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which of it felt right, which was habit? No judgment — just noticing.'**
  String get financeReflectQuestion;

  /// No description provided for @financeReflectCta.
  ///
  /// In en, this message translates to:
  /// **'Jot a note'**
  String get financeReflectCta;

  /// No description provided for @financeReflectJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly money reflection'**
  String get financeReflectJournalTitle;

  /// No description provided for @financeReflectSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your journal'**
  String get financeReflectSaved;

  /// No description provided for @financeDueNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'A recurring item is due'**
  String get financeDueNotifTitle;

  /// No description provided for @financeDueNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm or skip it on the Finance screen — nothing is logged without you.'**
  String get financeDueNotifBody;

  /// No description provided for @financeReflectNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'2-minute money reflection'**
  String get financeReflectNotifTitle;

  /// No description provided for @financeReflectNotifBody.
  ///
  /// In en, this message translates to:
  /// **'The week is closing — a quick look at where it went.'**
  String get financeReflectNotifBody;

  /// No description provided for @brainInsightHideWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong · hide'**
  String get brainInsightHideWrong;

  /// No description provided for @brainMiniChartInsufficient.
  ///
  /// In en, this message translates to:
  /// **'insufficient data'**
  String get brainMiniChartInsufficient;

  /// No description provided for @brainAskFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Ask your brain a question…'**
  String get brainAskFieldHint;

  /// No description provided for @brainAnswerNeedsModel.
  ///
  /// In en, this message translates to:
  /// **'AI is unavailable. Your saved data and local patterns remain available.'**
  String get brainAnswerNeedsModel;

  /// No description provided for @brainAnswerRoleTag.
  ///
  /// In en, this message translates to:
  /// **'BRAIN'**
  String get brainAnswerRoleTag;

  /// No description provided for @brainAnswerGroundedCells.
  ///
  /// In en, this message translates to:
  /// **'Based on {count} cells — only your data.'**
  String brainAnswerGroundedCells(Object count);

  /// No description provided for @brainSettingsTopBar.
  ///
  /// In en, this message translates to:
  /// **'Brain Settings'**
  String get brainSettingsTopBar;

  /// No description provided for @brainSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Brain availability, local storage and privacy choices.'**
  String get brainSettingsSubtitle;

  /// No description provided for @brainSettingsPrivacySection.
  ///
  /// In en, this message translates to:
  /// **'🔒 PRIVACY'**
  String get brainSettingsPrivacySection;

  /// No description provided for @brainSettingsPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get brainSettingsPreparing;

  /// No description provided for @brainSettingsCycleSection.
  ///
  /// In en, this message translates to:
  /// **'🩸 PERIOD / CYCLE TRACKING'**
  String get brainSettingsCycleSection;

  /// No description provided for @brainSettingsCycleDesc.
  ///
  /// In en, this message translates to:
  /// **'Stays entirely on your device. If you turn it on, a cycle card appears on the Today screen; phase info joins your insights alongside mood/sleep.'**
  String get brainSettingsCycleDesc;

  /// No description provided for @brainSettingsOpenCycleTracking.
  ///
  /// In en, this message translates to:
  /// **'Turn on cycle tracking'**
  String get brainSettingsOpenCycleTracking;

  /// No description provided for @brainSettingsCycleCardOpened.
  ///
  /// In en, this message translates to:
  /// **'Cycle card enabled on the Today screen.'**
  String get brainSettingsCycleCardOpened;

  /// No description provided for @brainSettingsStatsSection.
  ///
  /// In en, this message translates to:
  /// **'📊 BRAIN STATISTICS'**
  String get brainSettingsStatsSection;

  /// No description provided for @brainSettingsReportDesc.
  ///
  /// In en, this message translates to:
  /// **'See something the AI got wrong or inappropriate? Flag it — your report stays private on this device.'**
  String get brainSettingsReportDesc;

  /// No description provided for @aiReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report an AI response'**
  String get aiReportTitle;

  /// No description provided for @aiReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Flag an inaccurate or inappropriate AI output. Your report is saved on this device; you can also email it to support yourself.'**
  String get aiReportSubtitle;

  /// No description provided for @aiReportReasonInaccurate.
  ///
  /// In en, this message translates to:
  /// **'Inaccurate'**
  String get aiReportReasonInaccurate;

  /// No description provided for @aiReportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate'**
  String get aiReportReasonInappropriate;

  /// No description provided for @aiReportReasonUnhelpful.
  ///
  /// In en, this message translates to:
  /// **'Unhelpful'**
  String get aiReportReasonUnhelpful;

  /// No description provided for @aiReportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get aiReportReasonOther;

  /// No description provided for @aiReportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add details (optional)'**
  String get aiReportNoteHint;

  /// No description provided for @aiReportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get aiReportSubmit;

  /// No description provided for @aiReportSaved.
  ///
  /// In en, this message translates to:
  /// **'Thanks — your report is saved on this device.'**
  String get aiReportSaved;

  /// No description provided for @brainSettingsResetSection.
  ///
  /// In en, this message translates to:
  /// **'🗑 RESET BRAIN'**
  String get brainSettingsResetSection;

  /// No description provided for @brainSettingsResetDesc.
  ///
  /// In en, this message translates to:
  /// **'Permanently deletes all the knowledge cells in your brain. This can\'t be undone — be careful.'**
  String get brainSettingsResetDesc;

  /// No description provided for @brainSettingsResetting.
  ///
  /// In en, this message translates to:
  /// **'Resetting…'**
  String get brainSettingsResetting;

  /// No description provided for @brainSettingsResetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset brain'**
  String get brainSettingsResetButton;

  /// No description provided for @brainSettingsDisclaimerPlain.
  ///
  /// In en, this message translates to:
  /// **'Your brain stays on this device; online AI receives only the text you approve for each request. Suggestions are informational; they are not medical or investment advice.'**
  String get brainSettingsDisclaimerPlain;

  /// No description provided for @brainSettingsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Brain suggestions use the information available in the app. They are for information only, not diagnostic or investment advice.'**
  String get brainSettingsDisclaimer;

  /// No description provided for @brainSettingsPrivacyCard.
  ///
  /// In en, this message translates to:
  /// **'Brain records are stored on this device. Storage status is shown here, including a warning if records are temporary. Optional online AI sends only the text you approve for each request; cloud sync and external data sources are separate choices.'**
  String get brainSettingsPrivacyCard;

  /// Shown instead of the encrypted-storage privacy claim when the brain DB fell back to in-memory (DEFTER L-027).
  ///
  /// In en, this message translates to:
  /// **'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.'**
  String get brainStorageFallbackWarning;

  /// No description provided for @brainSettingsModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get brainSettingsModelLabel;

  /// No description provided for @brainSettingsTierLabel.
  ///
  /// In en, this message translates to:
  /// **'Tier'**
  String get brainSettingsTierLabel;

  /// No description provided for @brainSettingsStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get brainSettingsStatusLabel;

  /// No description provided for @brainSettingsStatusLoaded.
  ///
  /// In en, this message translates to:
  /// **'Loaded'**
  String get brainSettingsStatusLoaded;

  /// No description provided for @brainSettingsCapabilitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Capabilities'**
  String get brainSettingsCapabilitiesLabel;

  /// No description provided for @brainTierBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic (text only)'**
  String get brainTierBasic;

  /// No description provided for @brainTierStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (text + RAG)'**
  String get brainTierStandard;

  /// No description provided for @brainTierFull.
  ///
  /// In en, this message translates to:
  /// **'Full (multimodal)'**
  String get brainTierFull;

  /// No description provided for @brainTierNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get brainTierNone;

  /// No description provided for @brainCapabilityGenerate.
  ///
  /// In en, this message translates to:
  /// **'Text generation'**
  String get brainCapabilityGenerate;

  /// No description provided for @brainCapabilityEmbed.
  ///
  /// In en, this message translates to:
  /// **'Semantic search'**
  String get brainCapabilityEmbed;

  /// No description provided for @brainCapabilityFunctionCall.
  ///
  /// In en, this message translates to:
  /// **'Structured extraction'**
  String get brainCapabilityFunctionCall;

  /// No description provided for @brainCapabilityTranscribe.
  ///
  /// In en, this message translates to:
  /// **'Speech-to-text'**
  String get brainCapabilityTranscribe;

  /// No description provided for @brainCapabilityVision.
  ///
  /// In en, this message translates to:
  /// **'Visual understanding'**
  String get brainCapabilityVision;

  /// No description provided for @brainSettingsCellCountEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your brain has no knowledge cells yet. Seed it with \"Brain Setup\" or process your day with \"Z-Report\".'**
  String get brainSettingsCellCountEmpty;

  /// No description provided for @brainSettingsCellCount.
  ///
  /// In en, this message translates to:
  /// **'Your brain has {count} knowledge cells.'**
  String brainSettingsCellCount(Object count);

  /// No description provided for @brainSettingsDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the model. Check available device memory. New downloads need a network connection, download consent, and a verified Hugging Face credential. You can try again.'**
  String get brainSettingsDownloadFailed;

  /// No description provided for @brainSettingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Your brain has been reset.'**
  String get brainSettingsResetDone;

  /// No description provided for @brainSettingsResetDialogBody.
  ///
  /// In en, this message translates to:
  /// **'ALL knowledge cells in your brain (health profile, goals, processed days, extracted patterns) will be permanently deleted.'**
  String get brainSettingsResetDialogBody;

  /// No description provided for @brainSettingsResetIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This action can\'t be undone.'**
  String get brainSettingsResetIrreversible;

  /// No description provided for @brainSettingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get brainSettingsCancel;

  /// No description provided for @brainSetupTopBar.
  ///
  /// In en, this message translates to:
  /// **'Brain Setup'**
  String get brainSetupTopBar;

  /// No description provided for @brainSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Seed your brain'**
  String get brainSetupTitle;

  /// No description provided for @brainSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The information you provide stays ON YOUR DEVICE and builds your personal brain. It is not attached to online AI requests automatically — optional AI sends only the text you approve each time. Share as much as you like; it\'s all optional.'**
  String get brainSetupSubtitle;

  /// No description provided for @privacyHook3.
  ///
  /// In en, this message translates to:
  /// **'Optional online AI needs a connection and your approval of the exact text for each request. The approval names the provider and model. Manual entries work without AI.'**
  String get privacyHook3;

  /// No description provided for @brainSetupHealthSection.
  ///
  /// In en, this message translates to:
  /// **'🩺 HEALTH PROFILE'**
  String get brainSetupHealthSection;

  /// No description provided for @brainSetupHealthDesc.
  ///
  /// In en, this message translates to:
  /// **'So the brain keeps its suggestions safe — what you add isn\'t a diagnosis, just context.'**
  String get brainSetupHealthDesc;

  /// No description provided for @brainSetupDiseasesLabel.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get brainSetupDiseasesLabel;

  /// No description provided for @brainSetupDiseasesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Type 2 diabetes'**
  String get brainSetupDiseasesHint;

  /// No description provided for @brainSetupAllergiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get brainSetupAllergiesLabel;

  /// No description provided for @brainSetupAllergiesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Peanuts, pollen'**
  String get brainSetupAllergiesHint;

  /// No description provided for @brainSetupMedicationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get brainSetupMedicationsLabel;

  /// No description provided for @brainSetupMedicationsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Metformin'**
  String get brainSetupMedicationsHint;

  /// No description provided for @brainSetupSupplementsLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplements'**
  String get brainSetupSupplementsLabel;

  /// No description provided for @brainSetupSupplementsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Vitamin D, omega-3'**
  String get brainSetupSupplementsHint;

  /// No description provided for @brainSetupCurrentSelfSection.
  ///
  /// In en, this message translates to:
  /// **'🪞 MY CURRENT SELF'**
  String get brainSetupCurrentSelfSection;

  /// No description provided for @brainSetupCurrentSelfHint.
  ///
  /// In en, this message translates to:
  /// **'How would you describe yourself right now?'**
  String get brainSetupCurrentSelfHint;

  /// No description provided for @brainSetupDreamSelfSection.
  ///
  /// In en, this message translates to:
  /// **'✨ MY DREAM SELF'**
  String get brainSetupDreamSelfSection;

  /// No description provided for @brainSetupDreamSelfHint.
  ///
  /// In en, this message translates to:
  /// **'Who do you want to become?'**
  String get brainSetupDreamSelfHint;

  /// No description provided for @brainSetupGoalsSection.
  ///
  /// In en, this message translates to:
  /// **'🎯 GOALS'**
  String get brainSetupGoalsSection;

  /// No description provided for @brainSetupGoalsDesc.
  ///
  /// In en, this message translates to:
  /// **'Can be concrete or abstract.'**
  String get brainSetupGoalsDesc;

  /// No description provided for @brainSetupGoalsLabel.
  ///
  /// In en, this message translates to:
  /// **'Your goals'**
  String get brainSetupGoalsLabel;

  /// No description provided for @brainSetupGoalsHint.
  ///
  /// In en, this message translates to:
  /// **'Run a marathon / Less screen time…'**
  String get brainSetupGoalsHint;

  /// No description provided for @brainSetupSeeding.
  ///
  /// In en, this message translates to:
  /// **'Building brain…'**
  String get brainSetupSeeding;

  /// No description provided for @brainSetupBuildButton.
  ///
  /// In en, this message translates to:
  /// **'Build my brain'**
  String get brainSetupBuildButton;

  /// No description provided for @brainSetupSkipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get brainSetupSkipButton;

  /// No description provided for @brainSetupNeedAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Add at least one piece of information to build your brain (a condition, a goal, or \"my current self\").'**
  String get brainSetupNeedAtLeastOne;

  /// No description provided for @brainSetupBuiltSnack.
  ///
  /// In en, this message translates to:
  /// **'Your brain was built with {count} pieces of information.'**
  String brainSetupBuiltSnack(Object count);

  /// No description provided for @brainSetupResultSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your brain was built with {count} pieces of information. It\'s now ready to read your days from your data alone.'**
  String brainSetupResultSuccess(Object count);

  /// No description provided for @brainSetupResultEmpty.
  ///
  /// In en, this message translates to:
  /// **'No information was found to add to the brain. Fill in the fields and try again if you like.'**
  String get brainSetupResultEmpty;

  /// No description provided for @brainSetupResultRoleTag.
  ///
  /// In en, this message translates to:
  /// **'BRAIN · BUILT'**
  String get brainSetupResultRoleTag;

  /// No description provided for @brainSetupDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'The information you provide stays on your device. Suggestions are for information only; not diagnostic or investment advice.'**
  String get brainSetupDisclaimer;

  /// No description provided for @brainSetupAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get brainSetupAddButton;

  /// No description provided for @brainZReportMicFailed.
  ///
  /// In en, this message translates to:
  /// **'The microphone couldn\'t be started — recording did not begin and nothing was captured. Check the mic permission, or just type your day below.'**
  String get brainZReportMicFailed;

  /// No description provided for @brainZReportMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access was denied, so recording did not start. To allow it, open Settings, go to this app\'s permissions and turn on Microphone — or just type your day below.'**
  String get brainZReportMicDenied;

  /// No description provided for @brainZReportMicOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get brainZReportMicOpenSettings;

  /// No description provided for @brainZReportPhotoPrompt.
  ///
  /// In en, this message translates to:
  /// **'Describe what food and drink you see in this photo, with rough portion sizes. Answer in one short sentence. If you are not sure, say so instead of guessing.'**
  String get brainZReportPhotoPrompt;

  /// No description provided for @brainZReportPhotosPartlyAnalyzed.
  ///
  /// In en, this message translates to:
  /// **'Some photos could not be analysed and were left out. Check the text above before processing.'**
  String get brainZReportPhotosPartlyAnalyzed;

  /// No description provided for @brainZReportPhotosNotAnalyzed.
  ///
  /// In en, this message translates to:
  /// **'Your photos were not analysed: photo analysis isn\'t available right now. They were not added to today\'s report.'**
  String get brainZReportPhotosNotAnalyzed;

  /// No description provided for @brainZReportAbsentValue.
  ///
  /// In en, this message translates to:
  /// **'didn\'t happen'**
  String get brainZReportAbsentValue;

  /// No description provided for @brainZReportTopBar.
  ///
  /// In en, this message translates to:
  /// **'Z-Report'**
  String get brainZReportTopBar;

  /// No description provided for @brainZReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Process your day into the brain'**
  String get brainZReportTitle;

  /// No description provided for @brainZReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'In the evening, describe your day in a few sentences — the brain learns only from YOUR data, kept on your device. If you use online AI to process it, only the text you approve is sent.'**
  String get brainZReportSubtitle;

  /// No description provided for @brainZReportVoiceSection.
  ///
  /// In en, this message translates to:
  /// **'🎙 VOICE REPORT'**
  String get brainZReportVoiceSection;

  /// No description provided for @brainZReportVoiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Start recording, talk through your day, stop. Once transcribed, you can edit the text below — or type it yourself.'**
  String get brainZReportVoiceDesc;

  /// No description provided for @brainZReportFoodSection.
  ///
  /// In en, this message translates to:
  /// **'🍽 FOOD PHOTO'**
  String get brainZReportFoodSection;

  /// No description provided for @brainZReportFoodDesc.
  ///
  /// In en, this message translates to:
  /// **'Photograph your meals — once the AI is ready it analyzes each shot automatically (food type + portion).'**
  String get brainZReportFoodDesc;

  /// No description provided for @brainZReportTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get brainZReportTakePhoto;

  /// No description provided for @brainZReportPickGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get brainZReportPickGallery;

  /// No description provided for @brainZReportAutoAnalyzed.
  ///
  /// In en, this message translates to:
  /// **'Analyzed automatically once the AI is ready.'**
  String get brainZReportAutoAnalyzed;

  /// No description provided for @brainZReportProcessSection.
  ///
  /// In en, this message translates to:
  /// **'📝 PROCESS THE DAY'**
  String get brainZReportProcessSection;

  /// No description provided for @brainZReportProcessing.
  ///
  /// In en, this message translates to:
  /// **'Brain is processing…'**
  String get brainZReportProcessing;

  /// No description provided for @brainZReportEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'To process, first describe your day in a few sentences or add a food photo.'**
  String get brainZReportEmptyNote;

  /// No description provided for @brainZReportNoMetrics.
  ///
  /// In en, this message translates to:
  /// **'Nothing measurable could be extracted from this report yet.'**
  String get brainZReportNoMetrics;

  /// No description provided for @brainZReportResultProcessed.
  ///
  /// In en, this message translates to:
  /// **'{count} measurements were processed into the brain. Your day is now part of your cross-domain patterns.'**
  String brainZReportResultProcessed(Object count);

  /// No description provided for @brainZReportResultRoleTag.
  ///
  /// In en, this message translates to:
  /// **'BRAIN · PROCESSED'**
  String get brainZReportResultRoleTag;

  /// No description provided for @brainZReportNeedsConfirmation.
  ///
  /// In en, this message translates to:
  /// **'These metrics are awaiting confirmation (possible double-count): {metrics}.'**
  String brainZReportNeedsConfirmation(Object metrics);

  /// No description provided for @brainZReportTranscriptHint.
  ///
  /// In en, this message translates to:
  /// **'What did you do today? e.g. \"I drank 2 liters of water, took 8,000 steps, walked 30 minutes in the evening…\"'**
  String get brainZReportTranscriptHint;

  /// No description provided for @brainZReportTranscribing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing…'**
  String get brainZReportTranscribing;

  /// No description provided for @brainZReportStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get brainZReportStopRecording;

  /// No description provided for @brainZReportStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get brainZReportStartRecording;

  /// No description provided for @brainZReportRecordingPulse.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get brainZReportRecordingPulse;

  /// No description provided for @brainZReportDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Suggestions are for information only; not diagnostic or investment advice.'**
  String get brainZReportDisclaimer;

  /// No description provided for @brainCycleOptInQuestion.
  ///
  /// In en, this message translates to:
  /// **'Want to track your period / cycle?'**
  String get brainCycleOptInQuestion;

  /// No description provided for @brainCycleOptInPrivacy.
  ///
  /// In en, this message translates to:
  /// **'It stays entirely on your device and never leaves. You can turn it off and delete all the data anytime.'**
  String get brainCycleOptInPrivacy;

  /// No description provided for @brainCycleOptInYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, set it up'**
  String get brainCycleOptInYes;

  /// No description provided for @brainCycleOptInNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get brainCycleOptInNo;

  /// No description provided for @brainCycleOptInSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get brainCycleOptInSkip;

  /// No description provided for @brainCycleSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'CYCLE SETUP'**
  String get brainCycleSetupTitle;

  /// No description provided for @brainCycleAvgLength.
  ///
  /// In en, this message translates to:
  /// **'Average cycle length'**
  String get brainCycleAvgLength;

  /// No description provided for @brainCycleLastPeriodStart.
  ///
  /// In en, this message translates to:
  /// **'Last period start'**
  String get brainCycleLastPeriodStart;

  /// No description provided for @brainCycleRegularityLabel.
  ///
  /// In en, this message translates to:
  /// **'Regularity'**
  String get brainCycleRegularityLabel;

  /// No description provided for @brainCycleStatusOptional.
  ///
  /// In en, this message translates to:
  /// **'Status (optional)'**
  String get brainCycleStatusOptional;

  /// No description provided for @brainCycleClear.
  ///
  /// In en, this message translates to:
  /// **'clear'**
  String get brainCycleClear;

  /// No description provided for @brainCycleSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get brainCycleSaving;

  /// No description provided for @brainCycleSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get brainCycleSave;

  /// No description provided for @brainCycleStepperDays.
  ///
  /// In en, this message translates to:
  /// **'{value} days'**
  String brainCycleStepperDays(Object value);

  /// No description provided for @brainCycleChange.
  ///
  /// In en, this message translates to:
  /// **'change'**
  String get brainCycleChange;

  /// No description provided for @brainCycleTodaysPhase.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S PHASE'**
  String get brainCycleTodaysPhase;

  /// Blood test: caption with the date of the latest test.
  ///
  /// In en, this message translates to:
  /// **'Latest test · {date}'**
  String saglikDetayStringsBloodLastTest(String date);

  /// Blood test: word after the count of values.
  ///
  /// In en, this message translates to:
  /// **'values'**
  String get saglikDetayStringsBloodValuesWord;

  /// Blood test: reference range of a value.
  ///
  /// In en, this message translates to:
  /// **'reference {low}–{high} {unit}'**
  String saglikDetayStringsBloodReference(String low, String high, String unit);

  /// Blood test: heading for the selected value.
  ///
  /// In en, this message translates to:
  /// **'This value'**
  String get saglikDetayStringsThisValue;

  /// Blood test: tag advising to consult a doctor.
  ///
  /// In en, this message translates to:
  /// **'Talk to a doctor'**
  String get saglikDetayStringsConsultTag;

  /// Recovery screen: hero label for today.
  ///
  /// In en, this message translates to:
  /// **'Recovery · today'**
  String get saglikDetayStringsRecoveryToday;

  /// Recovery screen: factors section label.
  ///
  /// In en, this message translates to:
  /// **'Factors'**
  String get saglikDetayStringsFactors;

  /// Recovery screen: empty state body.
  ///
  /// In en, this message translates to:
  /// **'Recovery appears here once sleep, HRV or heart-rate data is available.'**
  String get saglikDetayStringsRecoveryEmptyBody;

  /// Stress screen: shown when there are no daily entries.
  ///
  /// In en, this message translates to:
  /// **'No stress entries yet.'**
  String get saglikDetayStringsStressDailyEmpty;

  /// Health analysis: hero label.
  ///
  /// In en, this message translates to:
  /// **'Analysis · latest'**
  String get saglikDetayStringsAnalysisHeroLabel;

  /// Health analysis: hero caption with performance and nutrition/metabolic insight counts.
  ///
  /// In en, this message translates to:
  /// **'{perf} performance · {def} nutrition and metabolic'**
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def);

  /// Health analysis: word after the insight count.
  ///
  /// In en, this message translates to:
  /// **'insights'**
  String get saglikDetayStringsAnalysisCountWord;

  /// Insight severity: alert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get saglikDetayStringsSeverityAlert;

  /// Insight severity: warning.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get saglikDetayStringsSeverityWarning;

  /// Insight severity: nudge.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get saglikDetayStringsSeverityNudge;

  /// Insight severity: info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get saglikDetayStringsSeverityInfo;

  /// My program: training tab.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get saglikDetayStringsProgramTrainingTab;

  /// My program: nutrition tab.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get saglikDetayStringsProgramNutritionTab;

  /// My program: medication tab.
  ///
  /// In en, this message translates to:
  /// **'Meds'**
  String get saglikDetayStringsProgramMedsTab;

  /// My program: routine tab.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get saglikDetayStringsProgramRoutineTab;

  /// My program: note that the screen is read-only.
  ///
  /// In en, this message translates to:
  /// **'This screen shows your saved program. Changing it by chat is coming soon.'**
  String get saglikDetayStringsProgramReadOnlyNote;

  /// My program: active status.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get saglikDetayStringsProgramActive;

  /// My program: paused status.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get saglikDetayStringsProgramPaused;

  /// No description provided for @brainCycleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get brainCycleEdit;

  /// No description provided for @brainCycleLengthRow.
  ///
  /// In en, this message translates to:
  /// **'Cycle length'**
  String get brainCycleLengthRow;

  /// No description provided for @brainCycleLengthDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String brainCycleLengthDaysValue(Object count);

  /// No description provided for @brainCycleStatusRow.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get brainCycleStatusRow;

  /// No description provided for @brainCycleRegularityRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get brainCycleRegularityRegular;

  /// No description provided for @brainCycleRegularityIrregular.
  ///
  /// In en, this message translates to:
  /// **'Irregular'**
  String get brainCycleRegularityIrregular;

  /// No description provided for @brainCycleStatusPregnancy.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy'**
  String get brainCycleStatusPregnancy;

  /// No description provided for @brainCycleStatusBreastfeeding.
  ///
  /// In en, this message translates to:
  /// **'Breastfeeding'**
  String get brainCycleStatusBreastfeeding;

  /// No description provided for @brainCycleStatusBirthControl.
  ///
  /// In en, this message translates to:
  /// **'Birth control'**
  String get brainCycleStatusBirthControl;

  /// No description provided for @brainCycleStatusPerimenopause.
  ///
  /// In en, this message translates to:
  /// **'Perimenopause'**
  String get brainCycleStatusPerimenopause;

  /// No description provided for @brainCycleSyncAction.
  ///
  /// In en, this message translates to:
  /// **'Update from health data'**
  String get brainCycleSyncAction;

  /// No description provided for @brainCycleSyncDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Update cycle anchor?'**
  String get brainCycleSyncDialogTitle;

  /// No description provided for @brainCycleSyncDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Your health data shows the last period start as {date}. Update the cycle anchor to this date?'**
  String brainCycleSyncDialogBody(String date);

  /// No description provided for @brainCycleSyncDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get brainCycleSyncDialogConfirm;

  /// No description provided for @brainCycleSyncDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get brainCycleSyncDialogCancel;

  /// No description provided for @brainCycleSyncNoData.
  ///
  /// In en, this message translates to:
  /// **'No period record found in your health data.'**
  String get brainCycleSyncNoData;

  /// No description provided for @brainCycleSyncDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied. Enable access in Health settings to sync.'**
  String get brainCycleSyncDenied;

  /// No description provided for @brainCycleSyncPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Reads directly from Apple Health / Health Connect. Nothing leaves your device.'**
  String get brainCycleSyncPrivacyNote;

  /// No description provided for @brainMoodErrorRead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read right now. Your data is safe on your device.'**
  String get brainMoodErrorRead;

  /// No description provided for @brainMoodRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get brainMoodRetry;

  /// No description provided for @brainMoodTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get brainMoodTodayLabel;

  /// No description provided for @brainMoodEditLink.
  ///
  /// In en, this message translates to:
  /// **'edit'**
  String get brainMoodEditLink;

  /// No description provided for @brainMoodRow.
  ///
  /// In en, this message translates to:
  /// **'Your mood'**
  String get brainMoodRow;

  /// No description provided for @brainEnergyRow.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get brainEnergyRow;

  /// No description provided for @brainMoodFormTitle.
  ///
  /// In en, this message translates to:
  /// **'HOW ARE YOU TODAY?'**
  String get brainMoodFormTitle;

  /// No description provided for @brainMoodLabel.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get brainMoodLabel;

  /// No description provided for @brainMoodFactorsLabel.
  ///
  /// In en, this message translates to:
  /// **'Contributing factors'**
  String get brainMoodFactorsLabel;

  /// No description provided for @brainMoodFactorsHide.
  ///
  /// In en, this message translates to:
  /// **'hide'**
  String get brainMoodFactorsHide;

  /// No description provided for @brainMoodFactorsAdd.
  ///
  /// In en, this message translates to:
  /// **'add'**
  String get brainMoodFactorsAdd;

  /// No description provided for @brainMoodSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get brainMoodSaving;

  /// No description provided for @brainMoodSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get brainMoodSave;

  /// No description provided for @brainMoodHistoryDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Your data is safe on your device.'**
  String get brainMoodHistoryDisconnected;

  /// No description provided for @brainMoodHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no mood entries yet. Make your first one.'**
  String get brainMoodHistoryEmpty;

  /// No description provided for @brainMoodHistoryLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get brainMoodHistoryLast30;

  /// No description provided for @brainMoodHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your mood day by day. Higher = better.'**
  String get brainMoodHistorySubtitle;

  /// No description provided for @brainMoodHistoryRecentEntries.
  ///
  /// In en, this message translates to:
  /// **'RECENT ENTRIES'**
  String get brainMoodHistoryRecentEntries;

  /// No description provided for @brainMoodHistoryEntryValue.
  ///
  /// In en, this message translates to:
  /// **'{mood} · energy {energy}/5'**
  String brainMoodHistoryEntryValue(Object mood, Object energy);

  /// No description provided for @brainStreakCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get brainStreakCurrent;

  /// No description provided for @brainStreakLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get brainStreakLongest;

  /// No description provided for @brainStreakRestart.
  ///
  /// In en, this message translates to:
  /// **'Start again — your best was {days} days 💪'**
  String brainStreakRestart(Object days);

  /// No description provided for @brainStreakOneDay.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get brainStreakOneDay;

  /// No description provided for @brainStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String brainStreakDays(Object count);

  /// No description provided for @brainStreakFreezeActive.
  ///
  /// In en, this message translates to:
  /// **'Freeze active — your streak is protected'**
  String get brainStreakFreezeActive;

  /// No description provided for @brainStreakHeatmapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No data yet. Complete your first day.'**
  String get brainStreakHeatmapEmpty;

  /// No description provided for @brainStreakLegendCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get brainStreakLegendCompleted;

  /// No description provided for @brainStreakLegendSkipped.
  ///
  /// In en, this message translates to:
  /// **'skipped'**
  String get brainStreakLegendSkipped;

  /// No description provided for @brainStreakLegendMissed.
  ///
  /// In en, this message translates to:
  /// **'missed'**
  String get brainStreakLegendMissed;

  /// No description provided for @brainStreakBadgeDay.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get brainStreakBadgeDay;

  /// No description provided for @brainDomainAddAction.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get brainDomainAddAction;

  /// No description provided for @brainDomainTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get brainDomainTodayLabel;

  /// No description provided for @brainDomainDailySummaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No summary for today yet. It fills in as the day goes on.'**
  String get brainDomainDailySummaryEmpty;

  /// No description provided for @educationAreaTitle.
  ///
  /// In en, this message translates to:
  /// **'Areas · Education'**
  String get educationAreaTitle;

  /// No description provided for @educationPillToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get educationPillToday;

  /// No description provided for @educationPillCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get educationPillCourses;

  /// No description provided for @educationPillBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get educationPillBooks;

  /// No description provided for @educationCoursesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any courses yet.'**
  String get educationCoursesEmpty;

  /// No description provided for @educationBooksEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any books yet.'**
  String get educationBooksEmpty;

  /// No description provided for @lifeDailySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Summary'**
  String get lifeDailySummaryTitle;

  /// No description provided for @domainContentEmptyDefault.
  ///
  /// In en, this message translates to:
  /// **'No data yet. Make your first entry.'**
  String get domainContentEmptyDefault;

  /// No description provided for @healthRoleCoach.
  ///
  /// In en, this message translates to:
  /// **'COACH'**
  String get healthRoleCoach;

  /// No description provided for @brainMetricWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get brainMetricWater;

  /// No description provided for @brainMetricSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get brainMetricSleep;

  /// No description provided for @brainMetricSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get brainMetricSteps;

  /// No description provided for @brainMetricMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get brainMetricMood;

  /// No description provided for @brainMetricWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get brainMetricWorkout;

  /// No description provided for @brainMetricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get brainMetricWeight;

  /// No description provided for @brainMetricCaffeine.
  ///
  /// In en, this message translates to:
  /// **'Caffeine'**
  String get brainMetricCaffeine;

  /// No description provided for @brainMetricScreenTime.
  ///
  /// In en, this message translates to:
  /// **'Screen time'**
  String get brainMetricScreenTime;

  /// No description provided for @brainMetricMeditation.
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get brainMetricMeditation;

  /// No description provided for @brainMetricReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get brainMetricReading;

  /// No description provided for @brainMetricGratitude.
  ///
  /// In en, this message translates to:
  /// **'Gratitude'**
  String get brainMetricGratitude;

  /// No description provided for @brainMetricEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get brainMetricEnergy;

  /// No description provided for @brainMetricCyclePhase.
  ///
  /// In en, this message translates to:
  /// **'Cycle phase'**
  String get brainMetricCyclePhase;

  /// No description provided for @brainMetricCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get brainMetricCalories;

  /// No description provided for @brainMetricAnxiety.
  ///
  /// In en, this message translates to:
  /// **'Anxiety'**
  String get brainMetricAnxiety;

  /// No description provided for @brainMetricHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get brainMetricHeight;

  /// No description provided for @brainMetricSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get brainMetricSpending;

  /// No description provided for @mcpApproveUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Some records have no name in your language, so they are not shared.'**
  String get mcpApproveUnnamed;

  /// No description provided for @educationPillPomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get educationPillPomodoro;

  /// No description provided for @educationPillPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get educationPillPlan;

  /// No description provided for @educationPillReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get educationPillReview;

  /// No description provided for @educationAddTaskTemplateChip.
  ///
  /// In en, this message translates to:
  /// **'Add task / template'**
  String get educationAddTaskTemplateChip;

  /// No description provided for @educationHubSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Education · Add task / template'**
  String get educationHubSheetTitle;

  /// No description provided for @educationHubSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick task, ready-made template, or advanced tools.'**
  String get educationHubSheetSubtitle;

  /// No description provided for @educationSectionQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'QUICK ADD'**
  String get educationSectionQuickAdd;

  /// No description provided for @educationHubNewTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get educationHubNewTaskTitle;

  /// No description provided for @educationHubNewTaskSub.
  ///
  /// In en, this message translates to:
  /// **'Add course, book, assignment'**
  String get educationHubNewTaskSub;

  /// No description provided for @educationHubNewBookTitle.
  ///
  /// In en, this message translates to:
  /// **'New book'**
  String get educationHubNewBookTitle;

  /// No description provided for @educationHubNewBookSub.
  ///
  /// In en, this message translates to:
  /// **'Add to reading list'**
  String get educationHubNewBookSub;

  /// No description provided for @educationSectionStudyTemplates.
  ///
  /// In en, this message translates to:
  /// **'STUDY TEMPLATES'**
  String get educationSectionStudyTemplates;

  /// No description provided for @educationHubPomodoroVariantsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro variants'**
  String get educationHubPomodoroVariantsTitle;

  /// No description provided for @educationHubPomodoroVariantsSub.
  ///
  /// In en, this message translates to:
  /// **'Classic 25/5, 52/17, 90 min · 5 variants'**
  String get educationHubPomodoroVariantsSub;

  /// No description provided for @educationHubStudyTechniquesTitle.
  ///
  /// In en, this message translates to:
  /// **'Study techniques'**
  String get educationHubStudyTechniquesTitle;

  /// No description provided for @educationHubStudyTechniquesSub.
  ///
  /// In en, this message translates to:
  /// **'Spaced rep, Active recall, Feynman'**
  String get educationHubStudyTechniquesSub;

  /// No description provided for @educationSectionAdvancedTools.
  ///
  /// In en, this message translates to:
  /// **'ADVANCED TOOLS'**
  String get educationSectionAdvancedTools;

  /// No description provided for @educationHubWeeklyPlanningTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly planning'**
  String get educationHubWeeklyPlanningTitle;

  /// No description provided for @educationHubWeeklyPlanningSub.
  ///
  /// In en, this message translates to:
  /// **'Weekly study targets by course'**
  String get educationHubWeeklyPlanningSub;

  /// No description provided for @educationHubWeeklyReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get educationHubWeeklyReviewTitle;

  /// No description provided for @educationHubWeeklyReviewSub.
  ///
  /// In en, this message translates to:
  /// **'Compare recorded study time with your weekly plan'**
  String get educationHubWeeklyReviewSub;

  /// No description provided for @educationHubRoutineTemplatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Routine templates'**
  String get educationHubRoutineTemplatesTitle;

  /// No description provided for @educationHubRoutineTemplatesSub.
  ///
  /// In en, this message translates to:
  /// **'Morning study blocks'**
  String get educationHubRoutineTemplatesSub;

  /// No description provided for @educationHubHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get educationHubHistoryTitle;

  /// No description provided for @educationHubHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Recorded study history'**
  String get educationHubHistorySub;

  /// No description provided for @educationHeroThisWeek.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK'**
  String get educationHeroThisWeek;

  /// No description provided for @educationHeroStudyLabel.
  ///
  /// In en, this message translates to:
  /// **'studied'**
  String get educationHeroStudyLabel;

  /// No description provided for @educationPomodoroAppBar.
  ///
  /// In en, this message translates to:
  /// **'Education · Pomodoro'**
  String get educationPomodoroAppBar;

  /// No description provided for @educationPomodoroSessionHeadline.
  ///
  /// In en, this message translates to:
  /// **'Session {session} · {minutes} minutes left.'**
  String educationPomodoroSessionHeadline(Object session, Object minutes);

  /// No description provided for @educationPomodoroFocusMode.
  ///
  /// In en, this message translates to:
  /// **'focus mode'**
  String get educationPomodoroFocusMode;

  /// No description provided for @educationPomodoroShortBreak.
  ///
  /// In en, this message translates to:
  /// **'short break'**
  String get educationPomodoroShortBreak;

  /// No description provided for @educationPomodoroLongBreak.
  ///
  /// In en, this message translates to:
  /// **'long break'**
  String get educationPomodoroLongBreak;

  /// No description provided for @educationPomodoroPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get educationPomodoroPause;

  /// No description provided for @educationPomodoroResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get educationPomodoroResume;

  /// No description provided for @educationPomodoroBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get educationPomodoroBreak;

  /// No description provided for @educationPomodoroReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get educationPomodoroReset;

  /// No description provided for @educationPomodoroTodaySessions.
  ///
  /// In en, this message translates to:
  /// **'Today’s study records'**
  String get educationPomodoroTodaySessions;

  /// No description provided for @educationPomodoroTodayTotalFocus.
  ///
  /// In en, this message translates to:
  /// **'Study time today'**
  String get educationPomodoroTodayTotalFocus;

  /// No description provided for @educationHistoryAppBar.
  ///
  /// In en, this message translates to:
  /// **'Education · History'**
  String get educationHistoryAppBar;

  /// No description provided for @educationHistoryStudyHistory.
  ///
  /// In en, this message translates to:
  /// **'STUDY HISTORY'**
  String get educationHistoryStudyHistory;

  /// No description provided for @educationHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Consistency and recent weeks.'**
  String get educationHistorySubtitle;

  /// No description provided for @educationHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.'**
  String get educationHistoryEmpty;

  /// No description provided for @educationHistoryRecentWeeks.
  ///
  /// In en, this message translates to:
  /// **'RECENT WEEKS'**
  String get educationHistoryRecentWeeks;

  /// No description provided for @educationHistoryThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get educationHistoryThisWeek;

  /// No description provided for @educationHistoryLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get educationHistoryLastWeek;

  /// No description provided for @educationHistoryTwoWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'2 Weeks Ago'**
  String get educationHistoryTwoWeeksAgo;

  /// No description provided for @educationHistoryThreeWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'3 Weeks Ago'**
  String get educationHistoryThreeWeeksAgo;

  /// No description provided for @educationHistoryConsistencyHeatmap.
  ///
  /// In en, this message translates to:
  /// **'Consistency Heatmap'**
  String get educationHistoryConsistencyHeatmap;

  /// No description provided for @educationHistoryLast90Days.
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get educationHistoryLast90Days;

  /// No description provided for @educationRoutineEditorAppBar.
  ///
  /// In en, this message translates to:
  /// **'Education · Edit Schedule'**
  String get educationRoutineEditorAppBar;

  /// No description provided for @educationRoutineEditorNoBlocks.
  ///
  /// In en, this message translates to:
  /// **'No blocks for this day'**
  String get educationRoutineEditorNoBlocks;

  /// No description provided for @educationRoutineEditorAddBlock.
  ///
  /// In en, this message translates to:
  /// **'Add Block'**
  String get educationRoutineEditorAddBlock;

  /// No description provided for @educationRoutineEditorNewBlock.
  ///
  /// In en, this message translates to:
  /// **'NEW BLOCK'**
  String get educationRoutineEditorNewBlock;

  /// No description provided for @educationRoutineEditorAddStudyBlock.
  ///
  /// In en, this message translates to:
  /// **'Add a study block'**
  String get educationRoutineEditorAddStudyBlock;

  /// No description provided for @educationRoutineEditorTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title (e.g. Morning Study)'**
  String get educationRoutineEditorTitleHint;

  /// No description provided for @educationRoutineEditorStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start: {time}'**
  String educationRoutineEditorStartTime(Object time);

  /// No description provided for @educationRoutineEditorEndTime.
  ///
  /// In en, this message translates to:
  /// **'End: {time}'**
  String educationRoutineEditorEndTime(Object time);

  /// No description provided for @educationRoutineEditorSubjectOptional.
  ///
  /// In en, this message translates to:
  /// **'Subject (Optional)'**
  String get educationRoutineEditorSubjectOptional;

  /// No description provided for @educationTaskDetailTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get educationTaskDetailTitleFallback;

  /// No description provided for @educationTaskDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Task not found.'**
  String get educationTaskDetailNotFound;

  /// No description provided for @educationTaskDetailNoEstimate.
  ///
  /// In en, this message translates to:
  /// **'No estimate'**
  String get educationTaskDetailNoEstimate;

  /// No description provided for @educationTaskDetailCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get educationTaskDetailCompleted;

  /// No description provided for @educationTaskDetailInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get educationTaskDetailInProgress;

  /// No description provided for @educationTaskDetailMinutesWorkedToday.
  ///
  /// In en, this message translates to:
  /// **'Worked {minutes} min today'**
  String educationTaskDetailMinutesWorkedToday(Object minutes);

  /// No description provided for @educationTaskDetailProgress.
  ///
  /// In en, this message translates to:
  /// **'PROGRESS'**
  String get educationTaskDetailProgress;

  /// No description provided for @educationTaskDetailAddSession.
  ///
  /// In en, this message translates to:
  /// **'ADD STUDY SESSION'**
  String get educationTaskDetailAddSession;

  /// No description provided for @educationTaskDetailMinutesHint.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get educationTaskDetailMinutesHint;

  /// No description provided for @educationTaskDetailAddSessionButton.
  ///
  /// In en, this message translates to:
  /// **'Add session'**
  String get educationTaskDetailAddSessionButton;

  /// No description provided for @educationTaskDetailMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get educationTaskDetailMarkCompleted;

  /// No description provided for @educationTaskDetailTaskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Task completed'**
  String get educationTaskDetailTaskCompleted;

  /// No description provided for @educationTaskDetailTodayActivity.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S ACTIVITY'**
  String get educationTaskDetailTodayActivity;

  /// Sleep screen: title.
  ///
  /// In en, this message translates to:
  /// **'Sleep details'**
  String get saglikStringsSleepDetail;

  /// Sleep screen: week range tab.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get saglikStringsWeek;

  /// Sleep screen: month range tab.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get saglikStringsMonth;

  /// Sleep screen: average label for the chosen range.
  ///
  /// In en, this message translates to:
  /// **'Last {days} nights · average'**
  String saglikStringsSleepAvgLabel(int days);

  /// Sleep screen: best night label.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get saglikStringsSleepBest;

  /// Sleep screen: shortest night label.
  ///
  /// In en, this message translates to:
  /// **'Shortest'**
  String get saglikStringsSleepShortest;

  /// Sleep screen: chart title for the chosen range.
  ///
  /// In en, this message translates to:
  /// **'Last {days} nights'**
  String saglikStringsSleepChartTitle(int days);

  /// Sleep screen: chart target note (7 hours).
  ///
  /// In en, this message translates to:
  /// **'target 7 h'**
  String get saglikStringsSleepTarget7;

  /// Sleep screen: last night heading.
  ///
  /// In en, this message translates to:
  /// **'Last night'**
  String get saglikStringsLastNight;

  /// Sleep screen: total sleep label.
  ///
  /// In en, this message translates to:
  /// **'Time asleep'**
  String get saglikStringsSleepTotal;

  /// Sleep screen: time in bed label.
  ///
  /// In en, this message translates to:
  /// **'In bed'**
  String get saglikStringsSleepInBed;

  /// Sleep screen: awake time label.
  ///
  /// In en, this message translates to:
  /// **'Awake'**
  String get saglikStringsSleepAwake;

  /// Sleep screen: date of the last record (day.month in Turkish, month/day in English).
  ///
  /// In en, this message translates to:
  /// **'Last record · {month}/{day}'**
  String saglikStringsLastRecordOf(int day, int month);

  /// Sleep screen: sleep efficiency label.
  ///
  /// In en, this message translates to:
  /// **'Efficiency'**
  String get saglikStringsSleepEfficiency;

  /// Sleep screen: empty state.
  ///
  /// In en, this message translates to:
  /// **'No sleep records yet. You can tell the chat.'**
  String get saglikStringsSleepEmpty;

  /// Sleep screen: insight when average sleep is below the target.
  ///
  /// In en, this message translates to:
  /// **'Your average sleep this period is {pct}% below your target.'**
  String saglikStringsSleepInsightBelow(int pct);

  /// Sleep screen: insight when average sleep meets the target.
  ///
  /// In en, this message translates to:
  /// **'The average of {nights} recorded nights is at or above your target.'**
  String saglikStringsSleepInsightMeets(int nights);

  /// Short unit for hours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get saglikStringsHourUnit;

  /// Short unit for minutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get saglikStringsMinUnit;

  /// Generic empty text: no data yet.
  ///
  /// In en, this message translates to:
  /// **'No data yet.'**
  String get saglikStringsNoData;

  /// Stress screen: factors section label.
  ///
  /// In en, this message translates to:
  /// **'Factors'**
  String get saglikStringsStressFactors;

  /// Stress screen: note on how the score handles missing inputs.
  ///
  /// In en, this message translates to:
  /// **'The score uses data from your device and records only; missing factors count with a default value.'**
  String get saglikStringsStressNoInputsNote;

  /// Medication: taken status.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get saglikStringsMedsTaken;

  /// Medication: pending status.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get saglikStringsMedsPending;

  /// Medication screen: empty state.
  ///
  /// In en, this message translates to:
  /// **'No medication or supplement plan for today.'**
  String get saglikStringsMedsEmpty;

  /// Nutrition screen: empty state.
  ///
  /// In en, this message translates to:
  /// **'No meal plan for today.'**
  String get saglikStringsMealsEmpty;

  /// Water screen: hero label for today.
  ///
  /// In en, this message translates to:
  /// **'Water · today'**
  String get saglikStringsWaterToday;

  /// Water screen: empty state.
  ///
  /// In en, this message translates to:
  /// **'No water records for today yet.'**
  String get saglikStringsWaterEmpty;

  /// Water screen: heading of today's records.
  ///
  /// In en, this message translates to:
  /// **'Today\'s records'**
  String get saglikStringsWaterLogs;

  /// Water screen: daily goal in millilitres.
  ///
  /// In en, this message translates to:
  /// **'Goal {ml} ml'**
  String saglikStringsWaterGoal(int ml);

  /// Workout screen: rest day text.
  ///
  /// In en, this message translates to:
  /// **'Today is a rest day.'**
  String get saglikStringsWorkoutRest;

  /// Workout screen: heading of today's program.
  ///
  /// In en, this message translates to:
  /// **'Today\'s program'**
  String get saglikStringsProgramToday;

  /// Cardio screen: empty state.
  ///
  /// In en, this message translates to:
  /// **'No cardio plan for today.'**
  String get saglikStringsCardioEmpty;

  /// Stretch screen: empty state.
  ///
  /// In en, this message translates to:
  /// **'No stretch plan for today.'**
  String get saglikStringsStretchEmpty;

  /// Generic confirmation button label.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get saglikStringsDone;

  /// No description provided for @educationTaskDetailHistoryProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {minutes} min worked'**
  String educationTaskDetailHistoryProgress(Object percent, Object minutes);

  /// No description provided for @educationTaskDetailSnackSaved.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {percent}% saved'**
  String educationTaskDetailSnackSaved(Object minutes, Object percent);

  /// No description provided for @educationTrackerDetailAppBarFallback.
  ///
  /// In en, this message translates to:
  /// **'Education · Measurement'**
  String get educationTrackerDetailAppBarFallback;

  /// No description provided for @educationTrackerDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Measurement not found.'**
  String get educationTrackerDetailNotFound;

  /// No description provided for @educationTrackerDetailCurrentProgress.
  ///
  /// In en, this message translates to:
  /// **'CURRENT PROGRESS'**
  String get educationTrackerDetailCurrentProgress;

  /// No description provided for @educationTrackerDetailThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get educationTrackerDetailThisWeek;

  /// No description provided for @educationTrackerDetailBehindByMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes behind goal'**
  String educationTrackerDetailBehindByMinutes(Object minutes);

  /// No description provided for @educationTrackerDetailOnPlan.
  ///
  /// In en, this message translates to:
  /// **'On plan'**
  String get educationTrackerDetailOnPlan;

  /// No description provided for @educationTrackerDetailGoals.
  ///
  /// In en, this message translates to:
  /// **'GOALS'**
  String get educationTrackerDetailGoals;

  /// No description provided for @educationTrackerDetailWeeklyGoal.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal'**
  String get educationTrackerDetailWeeklyGoal;

  /// No description provided for @educationTrackerDetailMonthlyGoal.
  ///
  /// In en, this message translates to:
  /// **'Monthly goal'**
  String get educationTrackerDetailMonthlyGoal;

  /// No description provided for @educationTrackerDetailDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get educationTrackerDetailDeadline;

  /// No description provided for @educationTrackerDetailHealthScore.
  ///
  /// In en, this message translates to:
  /// **'MEASUREMENT HEALTH SCORE'**
  String get educationTrackerDetailHealthScore;

  /// No description provided for @educationTrackerDetailScore.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}/100'**
  String educationTrackerDetailScore(Object score);

  /// No description provided for @educationTrackerDetailHealthAllGreat.
  ///
  /// In en, this message translates to:
  /// **'• Everything looks great!'**
  String get educationTrackerDetailHealthAllGreat;

  /// No description provided for @educationTrackerDetailHealthLockedScore.
  ///
  /// In en, this message translates to:
  /// **'Score: 85/100'**
  String get educationTrackerDetailHealthLockedScore;

  /// No description provided for @educationTrackerDetailHealthLockedReason.
  ///
  /// In en, this message translates to:
  /// **'• Consistent logs...'**
  String get educationTrackerDetailHealthLockedReason;

  /// No description provided for @educationTrackerDetailForecast.
  ///
  /// In en, this message translates to:
  /// **'LONG-TERM FORECAST'**
  String get educationTrackerDetailForecast;

  /// No description provided for @educationTrackerDetailForecastLocked.
  ///
  /// In en, this message translates to:
  /// **'At your current pace (avg. 140 min/week), you\'ll reach ~78% of your yearly goal.'**
  String get educationTrackerDetailForecastLocked;

  /// No description provided for @educationTrackerDetailAdaptiveSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Adaptive goal suggestion'**
  String get educationTrackerDetailAdaptiveSuggestion;

  /// No description provided for @educationTrackerDetailCrushingGoal.
  ///
  /// In en, this message translates to:
  /// **'You\'re crushing your weekly goal ({percent}%)! Shall we raise it by 10%?'**
  String educationTrackerDetailCrushingGoal(Object percent);

  /// No description provided for @educationTrackerDetailApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get educationTrackerDetailApply;

  /// No description provided for @educationTrackerDetailAddToTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Add to tomorrow\'s plan (+30 min)'**
  String get educationTrackerDetailAddToTomorrow;

  /// No description provided for @educationTrackerDetailAddToWeeklyPackage.
  ///
  /// In en, this message translates to:
  /// **'Add to weekly package'**
  String get educationTrackerDetailAddToWeeklyPackage;

  /// No description provided for @educationWeeklyReviewAppBar.
  ///
  /// In en, this message translates to:
  /// **'Education · Weekly Review'**
  String get educationWeeklyReviewAppBar;

  /// No description provided for @educationWeeklyReviewExporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting report...'**
  String get educationWeeklyReviewExporting;

  /// No description provided for @educationWeeklyReviewThisWeek.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK'**
  String get educationWeeklyReviewThisWeek;

  /// No description provided for @educationWeeklyReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your weekly performance.'**
  String get educationWeeklyReviewSubtitle;

  /// No description provided for @educationWeeklyReviewWeeklyPerformance.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY PERFORMANCE'**
  String get educationWeeklyReviewWeeklyPerformance;

  /// No description provided for @educationWeeklyReviewStudyTotal.
  ///
  /// In en, this message translates to:
  /// **'{hours} studied'**
  String educationWeeklyReviewStudyTotal(Object hours);

  /// No description provided for @educationWeeklyReviewGoalsCompleted.
  ///
  /// In en, this message translates to:
  /// **'You completed {score}% of your goals this week.'**
  String educationWeeklyReviewGoalsCompleted(Object score);

  /// No description provided for @educationWeeklyReviewBySubject.
  ///
  /// In en, this message translates to:
  /// **'BY SUBJECT'**
  String get educationWeeklyReviewBySubject;

  /// No description provided for @educationWeeklyReviewAiCoachTag.
  ///
  /// In en, this message translates to:
  /// **'AI COACH · NEXT WEEK'**
  String get educationWeeklyReviewAiCoachTag;

  /// No description provided for @educationWeeklyReviewAutoAdjustGoals.
  ///
  /// In en, this message translates to:
  /// **'Auto-Adjust Goals'**
  String get educationWeeklyReviewAutoAdjustGoals;

  /// No description provided for @educationAnalyticsAppBar.
  ///
  /// In en, this message translates to:
  /// **'Education · Analytics'**
  String get educationAnalyticsAppBar;

  /// No description provided for @educationAnalyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Map of your 30 days.'**
  String get educationAnalyticsSubtitle;

  /// No description provided for @educationAnalyticsKpiTotalHours.
  ///
  /// In en, this message translates to:
  /// **'Total hours'**
  String get educationAnalyticsKpiTotalHours;

  /// No description provided for @educationAnalyticsKpiActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get educationAnalyticsKpiActiveDays;

  /// No description provided for @educationAnalyticsKpiStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get educationAnalyticsKpiStreak;

  /// No description provided for @educationAnalyticsKpiFocusPercent.
  ///
  /// In en, this message translates to:
  /// **'Focus %'**
  String get educationAnalyticsKpiFocusPercent;

  /// No description provided for @educationAnalyticsDailyHours.
  ///
  /// In en, this message translates to:
  /// **'LAST 30 DAYS · DAILY HOURS'**
  String get educationAnalyticsDailyHours;

  /// No description provided for @educationAnalyticsLegendLow.
  ///
  /// In en, this message translates to:
  /// **'low'**
  String get educationAnalyticsLegendLow;

  /// No description provided for @educationAnalyticsLegendHigh.
  ///
  /// In en, this message translates to:
  /// **'high'**
  String get educationAnalyticsLegendHigh;

  /// No description provided for @educationAnalyticsLegendToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get educationAnalyticsLegendToday;

  /// No description provided for @educationAnalyticsFocusByHour.
  ///
  /// In en, this message translates to:
  /// **'FOCUS INTENSITY BY HOUR'**
  String get educationAnalyticsFocusByHour;

  /// No description provided for @educationAnalyticsSubjectDistribution.
  ///
  /// In en, this message translates to:
  /// **'SUBJECT DISTRIBUTION'**
  String get educationAnalyticsSubjectDistribution;

  /// No description provided for @educationAnalyticsFootnote.
  ///
  /// In en, this message translates to:
  /// **'Focus % considers in-pomodoro interruptions and phone use. Hour intensity is a rolling 90 days.'**
  String get educationAnalyticsFootnote;

  /// No description provided for @educationWeeklyPlanAppBar.
  ///
  /// In en, this message translates to:
  /// **'Education · Weekly Plan'**
  String get educationWeeklyPlanAppBar;

  /// No description provided for @educationWeeklyPlanGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY GOAL'**
  String get educationWeeklyPlanGoalLabel;

  /// No description provided for @educationWeeklyPlanSetGoal.
  ///
  /// In en, this message translates to:
  /// **'Set your goal.'**
  String get educationWeeklyPlanSetGoal;

  /// No description provided for @educationWeeklyPlanTotalHours.
  ///
  /// In en, this message translates to:
  /// **'Total weekly hours'**
  String get educationWeeklyPlanTotalHours;

  /// No description provided for @educationWeeklyPlanAllocate.
  ///
  /// In en, this message translates to:
  /// **'ALLOCATE TIME'**
  String get educationWeeklyPlanAllocate;

  /// No description provided for @educationWeeklyPlanDistribute.
  ///
  /// In en, this message translates to:
  /// **'Distribute your goal hours across active courses.'**
  String get educationWeeklyPlanDistribute;

  /// No description provided for @educationWeeklyPlanNoCourses.
  ///
  /// In en, this message translates to:
  /// **'No courses to plan.'**
  String get educationWeeklyPlanNoCourses;

  /// No description provided for @educationWeeklyPlanSave.
  ///
  /// In en, this message translates to:
  /// **'Save Weekly Plan'**
  String get educationWeeklyPlanSave;

  /// No description provided for @educationWeeklyPlanSaved.
  ///
  /// In en, this message translates to:
  /// **'Plan saved!'**
  String get educationWeeklyPlanSaved;

  /// No description provided for @financePillToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get financePillToday;

  /// No description provided for @financePillPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get financePillPortfolio;

  /// No description provided for @financePillBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get financePillBudget;

  /// No description provided for @financePillGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get financePillGoals;

  /// No description provided for @financePillSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get financePillSubscriptions;

  /// No description provided for @financePillNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get financePillNews;

  /// No description provided for @financeTopBarHome.
  ///
  /// In en, this message translates to:
  /// **'Areas · Finance'**
  String get financeTopBarHome;

  /// No description provided for @financeTopBarPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Finance · Portfolio'**
  String get financeTopBarPortfolio;

  /// No description provided for @financeTopBarBudget.
  ///
  /// In en, this message translates to:
  /// **'Finance · Budget'**
  String get financeTopBarBudget;

  /// No description provided for @financeTopBarGoals.
  ///
  /// In en, this message translates to:
  /// **'Finance · Goals'**
  String get financeTopBarGoals;

  /// No description provided for @financeTopBarNews.
  ///
  /// In en, this message translates to:
  /// **'Finance · News'**
  String get financeTopBarNews;

  /// No description provided for @financeTopBarNewEntry.
  ///
  /// In en, this message translates to:
  /// **'Finance · New transaction'**
  String get financeTopBarNewEntry;

  /// No description provided for @financeRoleTagFinance.
  ///
  /// In en, this message translates to:
  /// **'FINANCE'**
  String get financeRoleTagFinance;

  /// No description provided for @financeRoleTagPlanner.
  ///
  /// In en, this message translates to:
  /// **'PLANNER'**
  String get financeRoleTagPlanner;

  /// No description provided for @financeRoleTagGuide.
  ///
  /// In en, this message translates to:
  /// **'GUIDE'**
  String get financeRoleTagGuide;

  /// No description provided for @financeRoleTagCommentator.
  ///
  /// In en, this message translates to:
  /// **'ANALYST'**
  String get financeRoleTagCommentator;

  /// No description provided for @financeAddTransactionTemplateChip.
  ///
  /// In en, this message translates to:
  /// **'Add transaction / template'**
  String get financeAddTransactionTemplateChip;

  /// No description provided for @financeHubSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance · Add transaction / template'**
  String get financeHubSheetTitle;

  /// No description provided for @financeHubSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick transaction, ready-made financial template, or management.'**
  String get financeHubSheetSubtitle;

  /// No description provided for @financeSectionQuickTransaction.
  ///
  /// In en, this message translates to:
  /// **'QUICK TRANSACTION'**
  String get financeSectionQuickTransaction;

  /// No description provided for @financeHubQuickEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick transaction entry'**
  String get financeHubQuickEntryTitle;

  /// No description provided for @financeHubQuickEntrySub.
  ///
  /// In en, this message translates to:
  /// **'Income, expense, transfer · in one form'**
  String get financeHubQuickEntrySub;

  /// No description provided for @financeSectionFinanceTemplates.
  ///
  /// In en, this message translates to:
  /// **'FINANCE TEMPLATES'**
  String get financeSectionFinanceTemplates;

  /// No description provided for @financeHubBudgetSystemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget systems'**
  String get financeHubBudgetSystemsTitle;

  /// No description provided for @financeHubBudgetSystemsSub.
  ///
  /// In en, this message translates to:
  /// **'50/30/20, Zero-based, Envelope · 4 systems'**
  String get financeHubBudgetSystemsSub;

  /// No description provided for @financeHubInvestmentStrategiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Investment strategies'**
  String get financeHubInvestmentStrategiesTitle;

  /// No description provided for @financeHubInvestmentStrategiesSub.
  ///
  /// In en, this message translates to:
  /// **'DCA, 3-Fund, 60/40, All Weather, FIRE'**
  String get financeHubInvestmentStrategiesSub;

  /// No description provided for @financeHubDebtPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Debt payoff plans'**
  String get financeHubDebtPlansTitle;

  /// No description provided for @financeHubDebtPlansSub.
  ///
  /// In en, this message translates to:
  /// **'Snowball, Avalanche, Consolidation'**
  String get financeHubDebtPlansSub;

  /// No description provided for @financeSectionManagement.
  ///
  /// In en, this message translates to:
  /// **'MANAGEMENT'**
  String get financeSectionManagement;

  /// No description provided for @financeHubPortfolioMgmtTitle.
  ///
  /// In en, this message translates to:
  /// **'Portfolio management'**
  String get financeHubPortfolioMgmtTitle;

  /// No description provided for @financeHubPortfolioMgmtSub.
  ///
  /// In en, this message translates to:
  /// **'Asset allocation'**
  String get financeHubPortfolioMgmtSub;

  /// No description provided for @financeHubBudgetSub.
  ///
  /// In en, this message translates to:
  /// **'Category limits'**
  String get financeHubBudgetSub;

  /// No description provided for @financeHubGoalsSub.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund, home, vacation'**
  String get financeHubGoalsSub;

  /// No description provided for @financeHubSubscriptionsSub.
  ///
  /// In en, this message translates to:
  /// **'See active + unused'**
  String get financeHubSubscriptionsSub;

  /// No description provided for @financeHubNewsSub.
  ///
  /// In en, this message translates to:
  /// **'Market + portfolio'**
  String get financeHubNewsSub;

  /// No description provided for @financeHubRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic category rules'**
  String get financeHubRulesTitle;

  /// No description provided for @financeHubRulesSub.
  ///
  /// In en, this message translates to:
  /// **'Merchant → category'**
  String get financeHubRulesSub;

  /// No description provided for @financeHeroNetWorthLabel.
  ///
  /// In en, this message translates to:
  /// **'NET WORTH'**
  String get financeHeroNetWorthLabel;

  /// No description provided for @financeEntryAddIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Income'**
  String get financeEntryAddIncomeTitle;

  /// No description provided for @financeEntryAddExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get financeEntryAddExpenseTitle;

  /// No description provided for @financeEntryAddSavingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Savings'**
  String get financeEntryAddSavingsTitle;

  /// No description provided for @financeEntryDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get financeEntryDefaultTitle;

  /// No description provided for @financeEntryNounIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get financeEntryNounIncome;

  /// No description provided for @financeEntryNounExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get financeEntryNounExpense;

  /// No description provided for @financeEntryNounSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get financeEntryNounSavings;

  /// No description provided for @financeEntryNounRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get financeEntryNounRecord;

  /// No description provided for @financeEntryTodaysTotal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s total'**
  String get financeEntryTodaysTotal;

  /// No description provided for @financeEntryAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'AMOUNT'**
  String get financeEntryAmountLabel;

  /// No description provided for @financeEntryCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'CATEGORY'**
  String get financeEntryCategoryLabel;

  /// No description provided for @financeEntryTargetInvestmentLabel.
  ///
  /// In en, this message translates to:
  /// **'TARGET INVESTMENT'**
  String get financeEntryTargetInvestmentLabel;

  /// No description provided for @financeEntryNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get financeEntryNoteHint;

  /// No description provided for @financeEntrySaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save {noun}'**
  String financeEntrySaveButton(Object noun);

  /// No description provided for @financeEntryTodaysRecords.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S {noun} RECORDS'**
  String financeEntryTodaysRecords(Object noun);

  /// No description provided for @financeEntryInvalidAmountSnack.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get financeEntryInvalidAmountSnack;

  /// No description provided for @financeQuickSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save transaction'**
  String get financeQuickSaveButton;

  /// No description provided for @financeQuickSegmentExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get financeQuickSegmentExpense;

  /// No description provided for @financeQuickSegmentIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get financeQuickSegmentIncome;

  /// No description provided for @financeQuickSegmentTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get financeQuickSegmentTransfer;

  /// No description provided for @financeQuickFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get financeQuickFieldDescription;

  /// No description provided for @financeQuickFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get financeQuickFieldDate;

  /// No description provided for @financeQuickFieldAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get financeQuickFieldAccount;

  /// No description provided for @financeQuickFieldTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get financeQuickFieldTag;

  /// No description provided for @financeQuickAddTagPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'+ add tag'**
  String get financeQuickAddTagPlaceholder;

  /// No description provided for @financeQuickCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'CATEGORY'**
  String get financeQuickCategoryLabel;

  /// No description provided for @financeCategoryGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get financeCategoryGroceries;

  /// No description provided for @financeCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get financeCategoryFood;

  /// No description provided for @financeCategoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get financeCategoryTransport;

  /// No description provided for @financeCategoryBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get financeCategoryBills;

  /// No description provided for @financeCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get financeCategoryHealth;

  /// No description provided for @financeCategoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get financeCategoryEntertainment;

  /// No description provided for @financeCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get financeCategoryEducation;

  /// No description provided for @financeCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get financeCategoryOther;

  /// No description provided for @financeQuickAiCategorized.
  ///
  /// In en, this message translates to:
  /// **'I marked it as the \"Groceries\" category.'**
  String get financeQuickAiCategorized;

  /// No description provided for @financeQuickAiCategorizedDetail.
  ///
  /// In en, this message translates to:
  /// **'Location + amount + time → matched the Migros grocery pattern. If wrong, change it below.'**
  String get financeQuickAiCategorizedDetail;

  /// No description provided for @financeBudgetSectionCategories.
  ///
  /// In en, this message translates to:
  /// **'CATEGORIES'**
  String get financeBudgetSectionCategories;

  /// No description provided for @financeBudgetSectionFixedExpenses.
  ///
  /// In en, this message translates to:
  /// **'FIXED EXPENSES (automatic)'**
  String get financeBudgetSectionFixedExpenses;

  /// No description provided for @financeRulesBackLabel.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get financeRulesBackLabel;

  /// No description provided for @financeRulesNewRuleLink.
  ///
  /// In en, this message translates to:
  /// **'+ New rule'**
  String get financeRulesNewRuleLink;

  /// No description provided for @financeRulesHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic category\nrules.'**
  String get financeRulesHeroTitle;

  /// No description provided for @financeRulesActiveCountLabel.
  ///
  /// In en, this message translates to:
  /// **'AUTO-CATEGORY RULES · {count} ACTIVE'**
  String financeRulesActiveCountLabel(Object count);

  /// No description provided for @financeRulesHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'\"When a transaction arrives, it checks these rules in order; the first matching category is assigned.\"'**
  String get financeRulesHeroSubtitle;

  /// No description provided for @financeRulesStatActive.
  ///
  /// In en, this message translates to:
  /// **'active rules'**
  String get financeRulesStatActive;

  /// No description provided for @financeRulesStatTotal.
  ///
  /// In en, this message translates to:
  /// **'total rules'**
  String get financeRulesStatTotal;

  /// No description provided for @financeRulesStatAccuracy.
  ///
  /// In en, this message translates to:
  /// **'accuracy rate'**
  String get financeRulesStatAccuracy;

  /// No description provided for @financeRulesDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Rule \"{name}\" deleted'**
  String financeRulesDeletedSnack(Object name);

  /// No description provided for @financeRulesFooterNote.
  ///
  /// In en, this message translates to:
  /// **'Rules run in order — the first match wins. New transactions are categorised automatically; you can always override the category by hand.'**
  String get financeRulesFooterNote;

  /// No description provided for @financeRulesDismissDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get financeRulesDismissDelete;

  /// No description provided for @financeRulesPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'priority {priority}'**
  String financeRulesPriorityLabel(Object priority);

  /// No description provided for @financeRulesEmptyState.
  ///
  /// In en, this message translates to:
  /// **'\"No rules yet. Add one so future transactions are categorized automatically.\"'**
  String get financeRulesEmptyState;

  /// No description provided for @financeRulesCreateFirstButton.
  ///
  /// In en, this message translates to:
  /// **'+ Create first rule'**
  String get financeRulesCreateFirstButton;

  /// No description provided for @financeRulesEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'New rule.'**
  String get financeRulesEditorTitle;

  /// No description provided for @financeRulesEditorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'\"Write a condition, pick the target category. I\'ll test it on the first transaction.\"'**
  String get financeRulesEditorSubtitle;

  /// No description provided for @financeRulesEditorIfLabel.
  ///
  /// In en, this message translates to:
  /// **'IF'**
  String get financeRulesEditorIfLabel;

  /// No description provided for @financeRulesFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'description'**
  String get financeRulesFieldDescription;

  /// No description provided for @financeRulesFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'amount'**
  String get financeRulesFieldAmount;

  /// No description provided for @financeRulesFieldAccount.
  ///
  /// In en, this message translates to:
  /// **'account'**
  String get financeRulesFieldAccount;

  /// No description provided for @financeRulesContainsLabel.
  ///
  /// In en, this message translates to:
  /// **'CONTAINS'**
  String get financeRulesContainsLabel;

  /// No description provided for @financeRulesValueHint.
  ///
  /// In en, this message translates to:
  /// **'starbucks, coffee shop'**
  String get financeRulesValueHint;

  /// No description provided for @financeRulesAssignCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'ASSIGN CATEGORY'**
  String get financeRulesAssignCategoryLabel;

  /// No description provided for @financeRulesCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'cafes'**
  String get financeRulesCategoryHint;

  /// No description provided for @financeRulesApplyNote.
  ///
  /// In en, this message translates to:
  /// **'\"From now on, transactions matching this rule are categorised automatically as you add them. Existing transactions keep the category they already have.\"'**
  String get financeRulesApplyNote;

  /// No description provided for @financeRulesCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get financeRulesCancelButton;

  /// No description provided for @financeRulesSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save rule'**
  String get financeRulesSaveButton;

  /// No description provided for @financeGoalsSectionActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE GOALS'**
  String get financeGoalsSectionActive;

  /// No description provided for @financeGoalsSectionCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get financeGoalsSectionCompleted;

  /// No description provided for @financeGoalsHeaderLabel.
  ///
  /// In en, this message translates to:
  /// **'TOTAL GOAL PROGRESS'**
  String get financeGoalsHeaderLabel;

  /// No description provided for @financeNewsSectionMarketSummary.
  ///
  /// In en, this message translates to:
  /// **'MARKET SUMMARY'**
  String get financeNewsSectionMarketSummary;

  /// No description provided for @financeNewsHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s headlines.'**
  String get financeNewsHeroTitle;

  /// No description provided for @financeNewsEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No news.'**
  String get financeNewsEmptyState;

  /// No description provided for @financeNewsSentimentPositive.
  ///
  /// In en, this message translates to:
  /// **'Bullish'**
  String get financeNewsSentimentPositive;

  /// No description provided for @financeNewsSentimentNegative.
  ///
  /// In en, this message translates to:
  /// **'Bearish'**
  String get financeNewsSentimentNegative;

  /// No description provided for @financeNewsSentimentNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get financeNewsSentimentNeutral;

  /// No description provided for @financePortfolioSectionAllocation.
  ///
  /// In en, this message translates to:
  /// **'ALLOCATION'**
  String get financePortfolioSectionAllocation;

  /// No description provided for @financePortfolioSectionHoldings.
  ///
  /// In en, this message translates to:
  /// **'HOLDINGS'**
  String get financePortfolioSectionHoldings;

  /// No description provided for @financePortfolioSectionMonthlySummary.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY SUMMARY'**
  String get financePortfolioSectionMonthlySummary;

  /// No description provided for @financePortfolioNetWorthLabel.
  ///
  /// In en, this message translates to:
  /// **'NET WORTH'**
  String get financePortfolioNetWorthLabel;

  /// No description provided for @financePortfolioLast30Days.
  ///
  /// In en, this message translates to:
  /// **'last 30 days'**
  String get financePortfolioLast30Days;

  /// No description provided for @financeSubsBackLabel.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get financeSubsBackLabel;

  /// No description provided for @financeSubsAddButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add subscription'**
  String get financeSubsAddButton;

  /// No description provided for @financeSubsCancelBothLink.
  ///
  /// In en, this message translates to:
  /// **'Cancel both →'**
  String get financeSubsCancelBothLink;

  /// No description provided for @financeSubsFooterNote.
  ///
  /// In en, this message translates to:
  /// **'Usage data is calculated from your saved bank statements + how often you open the app.'**
  String get financeSubsFooterNote;

  /// No description provided for @financeSubsUnusedBadge.
  ///
  /// In en, this message translates to:
  /// **'Unused'**
  String get financeSubsUnusedBadge;

  /// No description provided for @healthTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Areas · Health'**
  String get healthTopBarLabel;

  /// No description provided for @healthPillToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get healthPillToday;

  /// No description provided for @healthPillTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get healthPillTraining;

  /// No description provided for @healthPillNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get healthPillNutrition;

  /// No description provided for @healthPillSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get healthPillSleep;

  /// No description provided for @healthPillStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get healthPillStress;

  /// No description provided for @healthPillMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get healthPillMedication;

  /// No description provided for @healthPillMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get healthPillMeasurement;

  /// No description provided for @healthPillBloodwork.
  ///
  /// In en, this message translates to:
  /// **'Bloodwork'**
  String get healthPillBloodwork;

  /// No description provided for @healthAddRoutineLog.
  ///
  /// In en, this message translates to:
  /// **'Add routine / log'**
  String get healthAddRoutineLog;

  /// No description provided for @healthStressNowLevel.
  ///
  /// In en, this message translates to:
  /// **'CURRENT STRESS LEVEL'**
  String get healthStressNowLevel;

  /// No description provided for @healthStressCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get healthStressCalm;

  /// No description provided for @healthStressVeryHigh.
  ///
  /// In en, this message translates to:
  /// **'Very high'**
  String get healthStressVeryHigh;

  /// No description provided for @healthStressSaveNow.
  ///
  /// In en, this message translates to:
  /// **'Log now'**
  String get healthStressSaveNow;

  /// No description provided for @healthLast24Hours.
  ///
  /// In en, this message translates to:
  /// **'LAST 24 HOURS'**
  String get healthLast24Hours;

  /// No description provided for @healthStressLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Stress level'**
  String get healthStressLevelLabel;

  /// No description provided for @healthStressSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Stress {level}/10 saved'**
  String healthStressSavedSnack(Object level);

  /// No description provided for @healthNewMeasurement.
  ///
  /// In en, this message translates to:
  /// **'NEW MEASUREMENT'**
  String get healthNewMeasurement;

  /// No description provided for @healthMeasurementType.
  ///
  /// In en, this message translates to:
  /// **'Measurement type'**
  String get healthMeasurementType;

  /// No description provided for @healthMeasureWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get healthMeasureWeight;

  /// No description provided for @healthMeasureBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat (%)'**
  String get healthMeasureBodyFat;

  /// No description provided for @healthMeasureWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist (cm)'**
  String get healthMeasureWaist;

  /// No description provided for @healthMeasureHip.
  ///
  /// In en, this message translates to:
  /// **'Hip (cm)'**
  String get healthMeasureHip;

  /// No description provided for @healthMeasureChest.
  ///
  /// In en, this message translates to:
  /// **'Chest (cm)'**
  String get healthMeasureChest;

  /// No description provided for @healthMeasureArm.
  ///
  /// In en, this message translates to:
  /// **'Arm (cm)'**
  String get healthMeasureArm;

  /// No description provided for @healthValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get healthValueLabel;

  /// No description provided for @healthValueHintExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. 75.5'**
  String get healthValueHintExample;

  /// No description provided for @healthSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get healthSaveButton;

  /// No description provided for @healthRecentMeasurements.
  ///
  /// In en, this message translates to:
  /// **'RECENT MEASUREMENTS'**
  String get healthRecentMeasurements;

  /// No description provided for @healthMeasurementSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'{type}: {value} saved'**
  String healthMeasurementSavedSnack(Object type, Object value);

  /// No description provided for @healthHubSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Health · Add routine / log'**
  String get healthHubSheetTitle;

  /// No description provided for @healthHubSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a quick log, a ready template, or the management hub.'**
  String get healthHubSheetSubtitle;

  /// No description provided for @healthQuickLog.
  ///
  /// In en, this message translates to:
  /// **'QUICK LOG'**
  String get healthQuickLog;

  /// No description provided for @healthAddActivity.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get healthAddActivity;

  /// No description provided for @healthAddActivitySub.
  ///
  /// In en, this message translates to:
  /// **'Workout, meal, measurement — in one form'**
  String get healthAddActivitySub;

  /// No description provided for @healthReadyTemplates.
  ///
  /// In en, this message translates to:
  /// **'READY TEMPLATES'**
  String get healthReadyTemplates;

  /// No description provided for @healthWorkoutPrograms.
  ///
  /// In en, this message translates to:
  /// **'Workout programs'**
  String get healthWorkoutPrograms;

  /// No description provided for @healthWorkoutProgramsSub.
  ///
  /// In en, this message translates to:
  /// **'StrongLifts, PPL, Couch to 5K · 8 programs'**
  String get healthWorkoutProgramsSub;

  /// No description provided for @healthNutritionPlans.
  ///
  /// In en, this message translates to:
  /// **'Nutrition plans'**
  String get healthNutritionPlans;

  /// No description provided for @healthNutritionPlansSub.
  ///
  /// In en, this message translates to:
  /// **'Mediterranean, Keto, IF, Cut/Bulk · 9 plans'**
  String get healthNutritionPlansSub;

  /// No description provided for @healthHubMedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get healthHubMedsTitle;

  /// No description provided for @healthHubMedsSub.
  ///
  /// In en, this message translates to:
  /// **'Track what you take and when'**
  String get healthHubMedsSub;

  /// No description provided for @healthHubStretchTitle.
  ///
  /// In en, this message translates to:
  /// **'Stretching program'**
  String get healthHubStretchTitle;

  /// No description provided for @healthHubStretchSub.
  ///
  /// In en, this message translates to:
  /// **'Mobility routine, step by step'**
  String get healthHubStretchSub;

  /// No description provided for @healthSupplementStacks.
  ///
  /// In en, this message translates to:
  /// **'Supplement stacks'**
  String get healthSupplementStacks;

  /// No description provided for @healthSupplementStacksSub.
  ///
  /// In en, this message translates to:
  /// **'Morning, evening, pre-workout · 8 stacks'**
  String get healthSupplementStacksSub;

  /// No description provided for @healthManagement.
  ///
  /// In en, this message translates to:
  /// **'MANAGEMENT'**
  String get healthManagement;

  /// No description provided for @healthTrainingManagementMenu.
  ///
  /// In en, this message translates to:
  /// **'Training management'**
  String get healthTrainingManagementMenu;

  /// No description provided for @healthTrainingManagementMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Plan, set, progress'**
  String get healthTrainingManagementMenuSub;

  /// No description provided for @healthNutritionManagementMenu.
  ///
  /// In en, this message translates to:
  /// **'Nutrition management'**
  String get healthNutritionManagementMenu;

  /// No description provided for @healthNutritionManagementMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Macro target, meal template'**
  String get healthNutritionManagementMenuSub;

  /// No description provided for @healthMedsSupplementMenu.
  ///
  /// In en, this message translates to:
  /// **'Medication & supplements'**
  String get healthMedsSupplementMenu;

  /// No description provided for @healthMedsSupplementMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Active regimen'**
  String get healthMedsSupplementMenuSub;

  /// No description provided for @healthRoutinesMenu.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get healthRoutinesMenu;

  /// No description provided for @healthRoutinesMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Morning/evening protocol'**
  String get healthRoutinesMenuSub;

  /// No description provided for @healthTimelineMenu.
  ///
  /// In en, this message translates to:
  /// **'Health timeline'**
  String get healthTimelineMenu;

  /// No description provided for @healthTimelineMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Events, milestones'**
  String get healthTimelineMenuSub;

  /// No description provided for @healthRecoveryMenu.
  ///
  /// In en, this message translates to:
  /// **'Recovery analysis'**
  String get healthRecoveryMenu;

  /// No description provided for @healthRecoveryMenuSub.
  ///
  /// In en, this message translates to:
  /// **'HRV, sleep, stress load'**
  String get healthRecoveryMenuSub;

  /// No description provided for @healthStressAnalyticsMenu.
  ///
  /// In en, this message translates to:
  /// **'Stress analytics'**
  String get healthStressAnalyticsMenu;

  /// No description provided for @healthStressAnalyticsMenuSub.
  ///
  /// In en, this message translates to:
  /// **'NASA-TLX, frequency'**
  String get healthStressAnalyticsMenuSub;

  /// No description provided for @healthIntegrationsMenu.
  ///
  /// In en, this message translates to:
  /// **'Health integrations'**
  String get healthIntegrationsMenu;

  /// No description provided for @healthIntegrationsMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Apple Health / Watch / Fit'**
  String get healthIntegrationsMenuSub;

  /// No description provided for @healthAnalyticsMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Correlations, performance & deficiency insights'**
  String get healthAnalyticsMenuSub;

  /// No description provided for @healthBiologyMenu.
  ///
  /// In en, this message translates to:
  /// **'Biology & vitals'**
  String get healthBiologyMenu;

  /// No description provided for @healthBiologyMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Vital trends, blood & nutrient panels'**
  String get healthBiologyMenuSub;

  /// No description provided for @healthBodyMenu.
  ///
  /// In en, this message translates to:
  /// **'Body measurements'**
  String get healthBodyMenu;

  /// No description provided for @healthBodyMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Waist, hips, chest & arm'**
  String get healthBodyMenuSub;

  /// No description provided for @healthBloodworkMenu.
  ///
  /// In en, this message translates to:
  /// **'Bloodwork'**
  String get healthBloodworkMenu;

  /// No description provided for @healthBloodworkMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Markers, reference ranges & trends'**
  String get healthBloodworkMenuSub;

  /// No description provided for @healthWellnessScoreMenu.
  ///
  /// In en, this message translates to:
  /// **'Wellness score'**
  String get healthWellnessScoreMenu;

  /// No description provided for @healthWellnessScoreMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Daily readiness & domain breakdown'**
  String get healthWellnessScoreMenuSub;

  /// No description provided for @healthReadinessLabel.
  ///
  /// In en, this message translates to:
  /// **'READINESS'**
  String get healthReadinessLabel;

  /// Health home: screen title.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get healthStringsHealthTitle;

  /// Health home: readiness score heading.
  ///
  /// In en, this message translates to:
  /// **'Readiness · today'**
  String get healthStringsHealthReadiness;

  /// Health home: score scale suffix.
  ///
  /// In en, this message translates to:
  /// **'/ 100'**
  String get healthStringsHealthOutOf100;

  /// Health home: score confidence percentage.
  ///
  /// In en, this message translates to:
  /// **'Confidence {pct}%'**
  String healthStringsHealthConfidence(int pct);

  /// Health home: note shown when there is no score yet.
  ///
  /// In en, this message translates to:
  /// **'No score yet. It is calculated as data builds up.'**
  String get healthStringsHealthNoScore;

  /// Health home: training area title.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get healthStringsAreaTraining;

  /// Health home: training area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions and body composition'**
  String get healthStringsAreaTrainingSub;

  /// Health home: nutrition area title.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get healthStringsAreaNutrition;

  /// Health home: nutrition area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Meals and macros'**
  String get healthStringsAreaNutritionSub;

  /// Health home: hydration area title.
  ///
  /// In en, this message translates to:
  /// **'Hydration'**
  String get healthStringsAreaHydration;

  /// Health home: hydration area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s water and target'**
  String get healthStringsAreaHydrationSub;

  /// Health home: sleep area title.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get healthStringsAreaSleep;

  /// Health home: sleep area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Duration and regularity'**
  String get healthStringsAreaSleepSub;

  /// Health home: medications area title.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get healthStringsAreaMeds;

  /// Health home: medications area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get healthStringsAreaMedsSub;

  /// Health home: biology and vitals area title.
  ///
  /// In en, this message translates to:
  /// **'Biology and vitals'**
  String get healthStringsAreaBiology;

  /// Health home: biology and vitals area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Heart rate, blood pressure, oxygen'**
  String get healthStringsAreaBiologySub;

  /// Health home: bloodwork area title.
  ///
  /// In en, this message translates to:
  /// **'Bloodwork'**
  String get healthStringsAreaBloodwork;

  /// Health home: bloodwork area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Markers and panels'**
  String get healthStringsAreaBloodworkSub;

  /// Health home: body measurements area title.
  ///
  /// In en, this message translates to:
  /// **'Body measurements'**
  String get healthStringsAreaBody;

  /// Health home: body measurements area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Weight, fat, circumferences'**
  String get healthStringsAreaBodySub;

  /// Health home: stress and mind area title.
  ///
  /// In en, this message translates to:
  /// **'Stress and mind'**
  String get healthStringsAreaStress;

  /// Health home: stress and mind area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Stress level and breathing'**
  String get healthStringsAreaStressSub;

  /// Health home: chronic care area title.
  ///
  /// In en, this message translates to:
  /// **'Chronic care'**
  String get healthStringsAreaChronic;

  /// Health home: chronic care area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Meds, measurements and labs in one place'**
  String get healthStringsAreaChronicSub;

  /// Health home: timeline area title.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get healthStringsAreaTimeline;

  /// Health home: timeline area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Flow of health events'**
  String get healthStringsAreaTimelineSub;

  /// Health home: health analytics area title.
  ///
  /// In en, this message translates to:
  /// **'Health analytics'**
  String get healthStringsAreaHealthAnalytics;

  /// Health home: health analytics area subtitle.
  ///
  /// In en, this message translates to:
  /// **'Trends and detailed analysis'**
  String get healthStringsAreaHealthAnalyticsSub;

  /// Health home: training session count value.
  ///
  /// In en, this message translates to:
  /// **'{n} sessions'**
  String healthStringsSessionsValue(int n);

  /// Health home: active medication count value.
  ///
  /// In en, this message translates to:
  /// **'{n} active'**
  String healthStringsActiveMedsValue(int n);

  /// Health screens: loading label.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get healthStringsLoading;

  /// Health screens: data load error.
  ///
  /// In en, this message translates to:
  /// **'Could not load data.'**
  String get healthStringsLoadError;

  /// Health screens: link to all measurements.
  ///
  /// In en, this message translates to:
  /// **'All measurements'**
  String get healthStringsSeeAll;

  /// Health screens: link to bloodwork.
  ///
  /// In en, this message translates to:
  /// **'Bloodwork'**
  String get healthStringsBloodworkLink;

  /// No description provided for @healthMetricMovement.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get healthMetricMovement;

  /// No description provided for @healthBiologyVitalsHeader.
  ///
  /// In en, this message translates to:
  /// **'BIOLOGY & VITALS'**
  String get healthBiologyVitalsHeader;

  /// No description provided for @healthVitalTrendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Vital trends and panel.'**
  String get healthVitalTrendsTitle;

  /// No description provided for @healthVitalTrendsHeader.
  ///
  /// In en, this message translates to:
  /// **'VITAL TRENDS'**
  String get healthVitalTrendsHeader;

  /// No description provided for @healthBloodPanelHeader.
  ///
  /// In en, this message translates to:
  /// **'BLOOD PANEL'**
  String get healthBloodPanelHeader;

  /// No description provided for @healthLastBloodPanel.
  ///
  /// In en, this message translates to:
  /// **'Latest blood panel'**
  String get healthLastBloodPanel;

  /// No description provided for @healthNutrientPanelHeader.
  ///
  /// In en, this message translates to:
  /// **'NUTRIENT PANEL'**
  String get healthNutrientPanelHeader;

  /// No description provided for @healthRecordsHeader.
  ///
  /// In en, this message translates to:
  /// **'HEALTH RECORDS'**
  String get healthRecordsHeader;

  /// No description provided for @healthAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get healthAllergies;

  /// No description provided for @healthNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get healthNotRecorded;

  /// No description provided for @healthVitalHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get healthVitalHeartRate;

  /// No description provided for @healthVitalBloodOxygen.
  ///
  /// In en, this message translates to:
  /// **'Blood oxygen'**
  String get healthVitalBloodOxygen;

  /// No description provided for @healthVitalBodyTemp.
  ///
  /// In en, this message translates to:
  /// **'Body temperature'**
  String get healthVitalBodyTemp;

  /// No description provided for @healthVitalBloodGlucose.
  ///
  /// In en, this message translates to:
  /// **'Blood glucose'**
  String get healthVitalBloodGlucose;

  /// No description provided for @healthBodyTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Health · Body'**
  String get healthBodyTopBarLabel;

  /// No description provided for @healthBodyTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Body tracking.'**
  String get healthBodyTrackingTitle;

  /// No description provided for @healthWeightTrend90d.
  ///
  /// In en, this message translates to:
  /// **'WEIGHT TREND · 90 DAYS'**
  String get healthWeightTrend90d;

  /// No description provided for @healthLast5Measurements.
  ///
  /// In en, this message translates to:
  /// **'LAST 5 MEASUREMENTS'**
  String get healthLast5Measurements;

  /// No description provided for @healthNewMeasurementButton.
  ///
  /// In en, this message translates to:
  /// **'+ New measurement'**
  String get healthNewMeasurementButton;

  /// No description provided for @healthFromSmartScale.
  ///
  /// In en, this message translates to:
  /// **'Get from smart scale'**
  String get healthFromSmartScale;

  /// No description provided for @healthNutritionTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Health · Nutrition'**
  String get healthNutritionTopBarLabel;

  /// No description provided for @healthDailyNutritionHeader.
  ///
  /// In en, this message translates to:
  /// **'DAILY NUTRITION'**
  String get healthDailyNutritionHeader;

  /// No description provided for @healthTodaysBalanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s balance.'**
  String get healthTodaysBalanceTitle;

  /// No description provided for @healthMealTimelineHeader.
  ///
  /// In en, this message translates to:
  /// **'MEAL TIMELINE'**
  String get healthMealTimelineHeader;

  /// No description provided for @healthLowProteinWarning.
  ///
  /// In en, this message translates to:
  /// **'Low protein intake — you might consider a protein shake.'**
  String get healthLowProteinWarning;

  /// No description provided for @healthMacroCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get healthMacroCalories;

  /// No description provided for @healthMacroProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get healthMacroProtein;

  /// No description provided for @healthMacroCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get healthMacroCarbs;

  /// No description provided for @healthMacroFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get healthMacroFat;

  /// No description provided for @healthTrainingTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Health · Training'**
  String get healthTrainingTopBarLabel;

  /// No description provided for @healthFitnessBodyHeader.
  ///
  /// In en, this message translates to:
  /// **'FITNESS & BODY'**
  String get healthFitnessBodyHeader;

  /// No description provided for @healthTrainingFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Training and fitness.'**
  String get healthTrainingFormTitle;

  /// No description provided for @healthWeeklyProgressHeader.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY PROGRESS'**
  String get healthWeeklyProgressHeader;

  /// No description provided for @healthSparklineSoon.
  ///
  /// In en, this message translates to:
  /// **'Sparkline (soon)'**
  String get healthSparklineSoon;

  /// No description provided for @healthTrainingProgramHeader.
  ///
  /// In en, this message translates to:
  /// **'TRAINING PROGRAM'**
  String get healthTrainingProgramHeader;

  /// No description provided for @healthNoPlan.
  ///
  /// In en, this message translates to:
  /// **'No plan'**
  String get healthNoPlan;

  /// No description provided for @healthActiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} active minutes'**
  String healthActiveMinutes(Object minutes);

  /// No description provided for @healthBodyCompositionHeader.
  ///
  /// In en, this message translates to:
  /// **'BODY COMPOSITION'**
  String get healthBodyCompositionHeader;

  /// No description provided for @healthNoDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data yet.'**
  String get healthNoDataYet;

  /// No description provided for @healthStatWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get healthStatWeight;

  /// No description provided for @healthStatFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get healthStatFat;

  /// No description provided for @healthStatMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle'**
  String get healthStatMuscle;

  /// No description provided for @healthWellnessTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Health · Wellness Score'**
  String get healthWellnessTopBarLabel;

  /// No description provided for @healthWellnessScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Wellness Score'**
  String get healthWellnessScoreTitle;

  /// No description provided for @healthDailyReadinessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily readiness'**
  String get healthDailyReadinessSubtitle;

  /// No description provided for @healthTotalWellness.
  ///
  /// In en, this message translates to:
  /// **'Total Wellness'**
  String get healthTotalWellness;

  /// No description provided for @healthLowConfidenceWarning.
  ///
  /// In en, this message translates to:
  /// **'Low confidence ({percent}%). Some data is missing (Sleep, HRV or Activity).'**
  String healthLowConfidenceWarning(Object percent);

  /// No description provided for @healthDomainDistribution.
  ///
  /// In en, this message translates to:
  /// **'DOMAIN BREAKDOWN'**
  String get healthDomainDistribution;

  /// Trend-first framing: the score describes a window, not a single day.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days · {start} – {end}'**
  String healthScoreWindow(Object start, Object end);

  /// No description provided for @healthScoreConfidencePct.
  ///
  /// In en, this message translates to:
  /// **'CONFIDENCE {percent}%'**
  String healthScoreConfidencePct(Object percent);

  /// No description provided for @healthScoreLoadError.
  ///
  /// In en, this message translates to:
  /// **'The score can\'t be computed right now.'**
  String get healthScoreLoadError;

  /// No description provided for @healthDimFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get healthDimFitness;

  /// No description provided for @healthDimStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get healthDimStrength;

  /// No description provided for @healthDimSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get healthDimSleep;

  /// No description provided for @healthDimNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get healthDimNutrition;

  /// No description provided for @healthDimStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get healthDimStress;

  /// No description provided for @healthDimCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardiometabolic'**
  String get healthDimCardio;

  /// No description provided for @healthHowTitle.
  ///
  /// In en, this message translates to:
  /// **'HOW THIS SCORE IS CALCULATED'**
  String get healthHowTitle;

  /// No description provided for @healthHowShrinkage.
  ///
  /// In en, this message translates to:
  /// **'Each area gets a confidence level based on how much data you\'ve logged. Low-confidence areas are pulled toward the neutral 70 and carry less weight — sparse data can\'t fake a strong score.'**
  String get healthHowShrinkage;

  /// No description provided for @healthHowWeightConf.
  ///
  /// In en, this message translates to:
  /// **'Weight {weight}% · confidence {confidence}%'**
  String healthHowWeightConf(Object weight, Object confidence);

  /// No description provided for @healthHowExcludedNoData.
  ///
  /// In en, this message translates to:
  /// **'{dim}: not included — not enough data yet'**
  String healthHowExcludedNoData(Object dim);

  /// No description provided for @healthHowStrain.
  ///
  /// In en, this message translates to:
  /// **'System-strain adjustment: {delta}'**
  String healthHowStrain(Object delta);

  /// No description provided for @healthHowAutonomic.
  ///
  /// In en, this message translates to:
  /// **'Recovery-balance adjustment: {delta}'**
  String healthHowAutonomic(Object delta);

  /// No description provided for @healthHowDataQuality.
  ///
  /// In en, this message translates to:
  /// **'{active} of {total} areas have enough data · average confidence {percent}%'**
  String healthHowDataQuality(Object active, Object total, Object percent);

  /// No description provided for @healthFactors.
  ///
  /// In en, this message translates to:
  /// **'Factors'**
  String get healthFactors;

  /// No description provided for @healthSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get healthSuggestion;

  /// No description provided for @healthMedicalDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'For informational purposes; not medical advice.'**
  String get healthMedicalDisclaimer;

  /// No description provided for @healthMedTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Health · Medication'**
  String get healthMedTopBarLabel;

  /// No description provided for @healthMedSupplementHeader.
  ///
  /// In en, this message translates to:
  /// **'MEDICATION & SUPPLEMENTS'**
  String get healthMedSupplementHeader;

  /// No description provided for @healthTodaysScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule.'**
  String get healthTodaysScheduleTitle;

  /// No description provided for @healthTodaysScheduleHeader.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S SCHEDULE'**
  String get healthTodaysScheduleHeader;

  /// No description provided for @healthNoMedsToday.
  ///
  /// In en, this message translates to:
  /// **'No medication scheduled for today.'**
  String get healthNoMedsToday;

  /// No description provided for @healthInteractionWarning.
  ///
  /// In en, this message translates to:
  /// **'Interaction warning'**
  String get healthInteractionWarning;

  /// No description provided for @healthInteractionWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Magnesium and antibiotics may interact if taken within 2 hours.'**
  String get healthInteractionWarningBody;

  /// No description provided for @healthSupplementStackHeader.
  ///
  /// In en, this message translates to:
  /// **'SUPPLEMENT STACK'**
  String get healthSupplementStackHeader;

  /// No description provided for @healthVitalsTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Health · Vitals'**
  String get healthVitalsTopBarLabel;

  /// No description provided for @healthVitalSignalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Vital signals.'**
  String get healthVitalSignalsTitle;

  /// No description provided for @healthBloodworkTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Health · Biology · Bloodwork'**
  String get healthBloodworkTopBarLabel;

  /// No description provided for @healthAllMarkersTitle.
  ///
  /// In en, this message translates to:
  /// **'All markers.'**
  String get healthAllMarkersTitle;

  /// No description provided for @healthAddPanelButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add panel'**
  String get healthAddPanelButton;

  /// No description provided for @healthDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download as PDF'**
  String get healthDownloadPdf;

  /// No description provided for @healthShareWithDoctor.
  ///
  /// In en, this message translates to:
  /// **'Share with doctor'**
  String get healthShareWithDoctor;

  /// No description provided for @healthBloodworkFooterHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag and drop panel PDFs or take a photo — AI extracts the markers automatically. Reference ranges are normalized per lab.'**
  String get healthBloodworkFooterHelp;

  /// No description provided for @healthMarkerLabel.
  ///
  /// In en, this message translates to:
  /// **'Marker'**
  String get healthMarkerLabel;

  /// No description provided for @healthNoteOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get healthNoteOptionalHint;

  /// No description provided for @healthMarkerSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'{marker} saved'**
  String healthMarkerSavedSnack(Object marker);

  /// No description provided for @healthMarkerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search marker…'**
  String get healthMarkerSearchHint;

  /// No description provided for @healthMarkerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Marker not found'**
  String get healthMarkerNotFound;

  /// No description provided for @healthEnterNewValue.
  ///
  /// In en, this message translates to:
  /// **'Enter new value'**
  String get healthEnterNewValue;

  /// No description provided for @healthReferenceRange.
  ///
  /// In en, this message translates to:
  /// **'Reference range'**
  String get healthReferenceRange;

  /// No description provided for @bloodTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get bloodTrendTitle;

  /// No description provided for @bloodTrendSingle.
  ///
  /// In en, this message translates to:
  /// **'You need at least two tests to see a trend — your curve will appear here after your next test.'**
  String get bloodTrendSingle;

  /// No description provided for @bloodTrendLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get bloodTrendLatest;

  /// No description provided for @bloodTrendPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get bloodTrendPrevious;

  /// No description provided for @bloodTrendRising.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get bloodTrendRising;

  /// No description provided for @bloodTrendFalling.
  ///
  /// In en, this message translates to:
  /// **'Falling'**
  String get bloodTrendFalling;

  /// No description provided for @bloodTrendStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get bloodTrendStable;

  /// No description provided for @bloodConsultPersistent.
  ///
  /// In en, this message translates to:
  /// **'This value has shown up outside the reference range in your last two tests. You might consider talking to a healthcare professional.'**
  String get bloodConsultPersistent;

  /// No description provided for @bloodConsultSevere.
  ///
  /// In en, this message translates to:
  /// **'This value is well outside the reference range. You might consider talking to a healthcare professional.'**
  String get bloodConsultSevere;

  /// No description provided for @bloodConsultDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'LifeOS doesn\'t diagnose; this is only a summary of your own data. Talk to your doctor about decisions.'**
  String get bloodConsultDisclaimer;

  /// No description provided for @healthTrainingManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Training Management'**
  String get healthTrainingManagementTitle;

  /// No description provided for @healthAddProgram.
  ///
  /// In en, this message translates to:
  /// **'Add program'**
  String get healthAddProgram;

  /// No description provided for @healthMedsManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Medication & Supplements'**
  String get healthMedsManagementTitle;

  /// No description provided for @healthNutritionLabTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Lab'**
  String get healthNutritionLabTitle;

  /// No description provided for @healthRoutinesManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily & Weekly Routines'**
  String get healthRoutinesManagementTitle;

  /// No description provided for @healthPss10ScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'PSS-10 questionnaire'**
  String get healthPss10ScreenTitle;

  /// No description provided for @healthTimelineScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Timeline'**
  String get healthTimelineScreenTitle;

  /// No description provided for @healthConnectScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Integrations'**
  String get healthConnectScreenTitle;

  /// No description provided for @healthAnalyticsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Analytics'**
  String get healthAnalyticsScreenTitle;

  /// No description provided for @homeTopBarAreas.
  ///
  /// In en, this message translates to:
  /// **'5 areas · {date}'**
  String homeTopBarAreas(Object date);

  /// No description provided for @homeDomainHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get homeDomainHealth;

  /// No description provided for @homeDomainFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get homeDomainFinance;

  /// No description provided for @homeDomainEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get homeDomainEducation;

  /// No description provided for @homeDomainLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get homeDomainLife;

  /// No description provided for @homeDomainVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get homeDomainVehicle;

  /// No description provided for @homeVehicleWithName.
  ///
  /// In en, this message translates to:
  /// **'Vehicle · {name}'**
  String homeVehicleWithName(Object name);

  /// No description provided for @homeVehicleNoneAdded.
  ///
  /// In en, this message translates to:
  /// **'no vehicle added'**
  String get homeVehicleNoneAdded;

  /// No description provided for @homeVehicleService.
  ///
  /// In en, this message translates to:
  /// **'service {date}'**
  String homeVehicleService(Object date);

  /// No description provided for @homeMetricSleep.
  ///
  /// In en, this message translates to:
  /// **'{hours}h sleep'**
  String homeMetricSleep(Object hours);

  /// No description provided for @homeMetricStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak {days} days'**
  String homeMetricStreak(Object days);

  /// Health training: recent sessions heading.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get healthStringsTrainingSessions;

  /// Health training: empty state.
  ///
  /// In en, this message translates to:
  /// **'No training yet.'**
  String get healthStringsTrainingEmpty;

  /// Health training: body composition heading.
  ///
  /// In en, this message translates to:
  /// **'Body composition'**
  String get healthStringsBodyComposition;

  /// Health training: no body data empty state.
  ///
  /// In en, this message translates to:
  /// **'No body data yet.'**
  String get healthStringsBodyEmpty;

  /// Health nutrition: today's balance heading.
  ///
  /// In en, this message translates to:
  /// **'Today\'s balance'**
  String get healthStringsNutritionToday;

  /// Health nutrition: no meals empty state.
  ///
  /// In en, this message translates to:
  /// **'No meals today.'**
  String get healthStringsNutritionEmpty;

  /// Health nutrition: meals heading.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get healthStringsMeals;

  /// Health nutrition: calories label.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get healthStringsCalories;

  /// Health nutrition: protein label.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get healthStringsProtein;

  /// Health nutrition: carbohydrates label.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get healthStringsCarbs;

  /// Health nutrition: fat label.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get healthStringsFat;

  /// Health nutrition: calorie target.
  ///
  /// In en, this message translates to:
  /// **'Target {target} kcal'**
  String healthStringsCaloriesOfTarget(int target);

  /// Health biology: vitals heading.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get healthStringsVitals;

  /// Health biology: empty state.
  ///
  /// In en, this message translates to:
  /// **'No vitals yet.'**
  String get healthStringsVitalsEmpty;

  /// Health medications: today's schedule heading.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get healthStringsMedsToday;

  /// Health medications: empty state.
  ///
  /// In en, this message translates to:
  /// **'No medications today.'**
  String get healthStringsMedsEmpty;

  /// Health medications: taken status.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get healthStringsTaken;

  /// Health medications: pending status.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get healthStringsPending;

  /// Health medications: supplement list heading.
  ///
  /// In en, this message translates to:
  /// **'Supplement stack'**
  String get healthStringsSupplementStack;

  /// Chronic care screen: title.
  ///
  /// In en, this message translates to:
  /// **'Chronic care'**
  String get healthStringsChronicTitle;

  /// Chronic care screen: intro sentence.
  ///
  /// In en, this message translates to:
  /// **'Your regular medication, measurement and lab tracking in one screen.'**
  String get healthStringsChronicIntro;

  /// Body measurements screen: title.
  ///
  /// In en, this message translates to:
  /// **'Body measurements'**
  String get healthStringsBodyTitle;

  /// Body measurements screen: records heading.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get healthStringsBodyRecords;

  /// Body measurements screen: empty state.
  ///
  /// In en, this message translates to:
  /// **'No measurements yet.'**
  String get healthStringsBodyNone;

  /// Score detail screen: title.
  ///
  /// In en, this message translates to:
  /// **'Health score'**
  String get healthStringsScoreTitle;

  /// Score detail screen: components heading.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get healthStringsComponents;

  /// Score detail screen: how-it-is-calculated heading.
  ///
  /// In en, this message translates to:
  /// **'How the score is calculated'**
  String get healthStringsHowTitle;

  /// Score detail screen: low confidence note.
  ///
  /// In en, this message translates to:
  /// **'Confidence is low; the score rests on partial data.'**
  String get healthStringsLowConfidence;

  /// PSS-10 screen: how the chat questionnaire works.
  ///
  /// In en, this message translates to:
  /// **'You answer PSS-10 in chat: I ask the 10 questions one by one and show the total for your approval at the end. To start, write \"let\'s do PSS-10\" in chat. This is not a diagnosis or medical interpretation.'**
  String get healthStringsPssBody;

  /// PSS-10 screen: safety note.
  ///
  /// In en, this message translates to:
  /// **'If you feel overwhelmed or unsafe, write in chat and we will show support options. In an emergency call your local emergency number.'**
  String get healthStringsPssSafety;

  /// No description provided for @homeMetricMinutesToday.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min today'**
  String homeMetricMinutesToday(Object minutes);

  /// No description provided for @homeMetricTasks.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} tasks'**
  String homeMetricTasks(Object completed, Object total);

  /// No description provided for @homeMetricAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment {score}/10'**
  String homeMetricAlignment(Object score);

  /// No description provided for @homeMetricHabits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 habit} other{{count} habits}}'**
  String homeMetricHabits(num count);

  /// No description provided for @lifeTopBarHome.
  ///
  /// In en, this message translates to:
  /// **'Areas · Life'**
  String get lifeTopBarHome;

  /// No description provided for @lifeTopBarHabits.
  ///
  /// In en, this message translates to:
  /// **'Life · Habits'**
  String get lifeTopBarHabits;

  /// No description provided for @lifeTopBarQuarterlyPlan.
  ///
  /// In en, this message translates to:
  /// **'Life · Quarterly Plan'**
  String get lifeTopBarQuarterlyPlan;

  /// No description provided for @lifeTopBarGoals.
  ///
  /// In en, this message translates to:
  /// **'Life · Goals'**
  String get lifeTopBarGoals;

  /// No description provided for @lifeTopBarCharacter.
  ///
  /// In en, this message translates to:
  /// **'Life · Character'**
  String get lifeTopBarCharacter;

  /// No description provided for @lifeTopBarMeditation.
  ///
  /// In en, this message translates to:
  /// **'Life · Meditation'**
  String get lifeTopBarMeditation;

  /// No description provided for @lifeTopBarBreathing.
  ///
  /// In en, this message translates to:
  /// **'Life · Breathing'**
  String get lifeTopBarBreathing;

  /// No description provided for @lifeTopBarVision.
  ///
  /// In en, this message translates to:
  /// **'Life · Vision'**
  String get lifeTopBarVision;

  /// No description provided for @lifeTopBarLifestyle.
  ///
  /// In en, this message translates to:
  /// **'Life · Lifestyle'**
  String get lifeTopBarLifestyle;

  /// No description provided for @lifeTopBarFreedom.
  ///
  /// In en, this message translates to:
  /// **'Life · Freedom simulator'**
  String get lifeTopBarFreedom;

  /// No description provided for @lifeTopBarGratitude.
  ///
  /// In en, this message translates to:
  /// **'Life · Gratitude'**
  String get lifeTopBarGratitude;

  /// No description provided for @lifeCenterScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Life Center'**
  String get lifeCenterScreenTitle;

  /// No description provided for @lifePillToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get lifePillToday;

  /// No description provided for @lifePillGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get lifePillGoals;

  /// No description provided for @lifePillAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get lifePillAlignment;

  /// No description provided for @lifePillCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get lifePillCharacter;

  /// No description provided for @lifePillVision.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get lifePillVision;

  /// No description provided for @lifeRoleTagPsychologist.
  ///
  /// In en, this message translates to:
  /// **'PSYCHOLOGIST'**
  String get lifeRoleTagPsychologist;

  /// No description provided for @lifeAddLife.
  ///
  /// In en, this message translates to:
  /// **'Add life'**
  String get lifeAddLife;

  /// No description provided for @lifeHeroAlignmentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'ALIGNMENT THIS MONTH'**
  String get lifeHeroAlignmentThisMonth;

  /// No description provided for @lifeTodayAlignmentQuestion.
  ///
  /// In en, this message translates to:
  /// **'HOW ALIGNED WERE YOU WITH YOUR VALUES TODAY?'**
  String get lifeTodayAlignmentQuestion;

  /// No description provided for @lifeTodayHabits.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S HABITS'**
  String get lifeTodayHabits;

  /// No description provided for @lifeTodayJournal.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S JOURNAL'**
  String get lifeTodayJournal;

  /// No description provided for @lifeHabitsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading habits…'**
  String get lifeHabitsLoading;

  /// No description provided for @lifeNoHabitsYet.
  ///
  /// In en, this message translates to:
  /// **'No habits yet.'**
  String get lifeNoHabitsYet;

  /// No description provided for @lifeAddHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get lifeAddHabit;

  /// No description provided for @lifeGoalsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading goals…'**
  String get lifeGoalsLoading;

  /// No description provided for @lifeNoActiveQuarterlyPlan.
  ///
  /// In en, this message translates to:
  /// **'No active quarterly plan.'**
  String get lifeNoActiveQuarterlyPlan;

  /// No description provided for @lifeCreateQuarterlyPlanCta.
  ///
  /// In en, this message translates to:
  /// **'Create quarterly plan'**
  String get lifeCreateQuarterlyPlanCta;

  /// No description provided for @lifeGoalTotal.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get lifeGoalTotal;

  /// No description provided for @lifeGoalsSummary.
  ///
  /// In en, this message translates to:
  /// **'{goalCount, plural, one{1 goal · average {average} · week {week}/12} other{{goalCount} goals · average {average} · week {week}/12}}'**
  String lifeGoalsSummary(int goalCount, String average, int week);

  /// No description provided for @lifeThisQuarter.
  ///
  /// In en, this message translates to:
  /// **'This quarter'**
  String get lifeThisQuarter;

  /// No description provided for @lifeMonthlyAlignmentTrend.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY ALIGNMENT TREND'**
  String get lifeMonthlyAlignmentTrend;

  /// No description provided for @lifeTrendThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get lifeTrendThisWeek;

  /// No description provided for @lifeTrendAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get lifeTrendAverage;

  /// No description provided for @lifeTrendLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get lifeTrendLastWeek;

  /// No description provided for @lifeTrendTwoWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'2 weeks ago'**
  String get lifeTrendTwoWeeksAgo;

  /// No description provided for @lifeTrendThreeWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'3 weeks ago'**
  String get lifeTrendThreeWeeksAgo;

  /// No description provided for @lifeTrendMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get lifeTrendMonthly;

  /// No description provided for @lifeTrendRising.
  ///
  /// In en, this message translates to:
  /// **'rising'**
  String get lifeTrendRising;

  /// No description provided for @lifeTrendFalling.
  ///
  /// In en, this message translates to:
  /// **'falling'**
  String get lifeTrendFalling;

  /// No description provided for @lifeTrendNotEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet'**
  String get lifeTrendNotEnoughData;

  /// No description provided for @lifeCharacterEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your character traits will appear here once you have enough journal and habit data.'**
  String get lifeCharacterEmptyMessage;

  /// No description provided for @lifeOpenCharacterFarm.
  ///
  /// In en, this message translates to:
  /// **'Open character farm'**
  String get lifeOpenCharacterFarm;

  /// No description provided for @lifeVisionEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t written your 10-year vision yet. Describe the future you want for each area of your life here.'**
  String get lifeVisionEmptyMessage;

  /// No description provided for @lifeOpenVisionNotebook.
  ///
  /// In en, this message translates to:
  /// **'Open vision notebook'**
  String get lifeOpenVisionNotebook;

  /// No description provided for @lifeJournalHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind today?'**
  String get lifeJournalHint;

  /// No description provided for @lifeSaveArrow.
  ///
  /// In en, this message translates to:
  /// **'Save →'**
  String get lifeSaveArrow;

  /// No description provided for @lifeJournalDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get lifeJournalDefaultTitle;

  /// No description provided for @lifeJournalSaved.
  ///
  /// In en, this message translates to:
  /// **'Journal saved'**
  String get lifeJournalSaved;

  /// No description provided for @lifeHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Life · Add'**
  String get lifeHubTitle;

  /// No description provided for @lifeHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Goals, templates, tools — all in one menu.'**
  String get lifeHubSubtitle;

  /// No description provided for @lifeHubSectionGoalMgmt.
  ///
  /// In en, this message translates to:
  /// **'GOALS & MANAGEMENT'**
  String get lifeHubSectionGoalMgmt;

  /// No description provided for @lifeHubNewGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get lifeHubNewGoal;

  /// No description provided for @lifeHubNewGoalSub.
  ///
  /// In en, this message translates to:
  /// **'Create a SMART goal'**
  String get lifeHubNewGoalSub;

  /// No description provided for @lifeHubQuarterlyPlan.
  ///
  /// In en, this message translates to:
  /// **'Quarterly plan'**
  String get lifeHubQuarterlyPlan;

  /// No description provided for @lifeHubQuarterlyPlanSub.
  ///
  /// In en, this message translates to:
  /// **'12 weeks · vision → task'**
  String get lifeHubQuarterlyPlanSub;

  /// No description provided for @lifeHubHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get lifeHubHabits;

  /// No description provided for @lifeHubHabitsSub.
  ///
  /// In en, this message translates to:
  /// **'Tracking + progress'**
  String get lifeHubHabitsSub;

  /// No description provided for @lifeHubLifeCenter.
  ///
  /// In en, this message translates to:
  /// **'Life center'**
  String get lifeHubLifeCenter;

  /// No description provided for @lifeHubLifeCenterSub.
  ///
  /// In en, this message translates to:
  /// **'Log what mattered today — it feeds your alignment score'**
  String get lifeHubLifeCenterSub;

  /// No description provided for @todayQuickChipLifeCenter.
  ///
  /// In en, this message translates to:
  /// **'+ life center'**
  String get todayQuickChipLifeCenter;

  /// No description provided for @lifeHubLifestyle.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle'**
  String get lifeHubLifestyle;

  /// No description provided for @lifeHubLifestyleSub.
  ///
  /// In en, this message translates to:
  /// **'Films, series, books and games captured from your journal'**
  String get lifeHubLifestyleSub;

  /// No description provided for @lifeHubTemplates.
  ///
  /// In en, this message translates to:
  /// **'Template browser'**
  String get lifeHubTemplates;

  /// No description provided for @lifeHubTemplatesSub.
  ///
  /// In en, this message translates to:
  /// **'Ready-made programs across every domain'**
  String get lifeHubTemplatesSub;

  /// No description provided for @lifeHubSectionTemplates.
  ///
  /// In en, this message translates to:
  /// **'LIFE TEMPLATES'**
  String get lifeHubSectionTemplates;

  /// No description provided for @lifeHubHabitFrameworks.
  ///
  /// In en, this message translates to:
  /// **'Habit frameworks'**
  String get lifeHubHabitFrameworks;

  /// No description provided for @lifeHubMeditationPrograms.
  ///
  /// In en, this message translates to:
  /// **'Meditation programs'**
  String get lifeHubMeditationPrograms;

  /// No description provided for @lifeHubBreathingExercises.
  ///
  /// In en, this message translates to:
  /// **'Breathing exercises'**
  String get lifeHubBreathingExercises;

  /// No description provided for @lifeHubGratitudeJournalTemplate.
  ///
  /// In en, this message translates to:
  /// **'Gratitude & journal'**
  String get lifeHubGratitudeJournalTemplate;

  /// No description provided for @lifeHubGoalFrameworks.
  ///
  /// In en, this message translates to:
  /// **'Goal frameworks'**
  String get lifeHubGoalFrameworks;

  /// No description provided for @lifeHubSectionTools.
  ///
  /// In en, this message translates to:
  /// **'LIFE TOOLS'**
  String get lifeHubSectionTools;

  /// No description provided for @lifeHubProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get lifeHubProjects;

  /// No description provided for @lifeHubProjectsSub.
  ///
  /// In en, this message translates to:
  /// **'Active quarter projects'**
  String get lifeHubProjectsSub;

  /// No description provided for @lifeHubCharacterFarm.
  ///
  /// In en, this message translates to:
  /// **'Character farm'**
  String get lifeHubCharacterFarm;

  /// No description provided for @lifeHubCharacterFarmSub.
  ///
  /// In en, this message translates to:
  /// **'6 traits · long-term habits'**
  String get lifeHubCharacterFarmSub;

  /// No description provided for @lifeHubVisionNotebook.
  ///
  /// In en, this message translates to:
  /// **'Vision notebook'**
  String get lifeHubVisionNotebook;

  /// No description provided for @lifeHubVisionNotebookSub.
  ///
  /// In en, this message translates to:
  /// **'1/3/5/10-year dreams'**
  String get lifeHubVisionNotebookSub;

  /// No description provided for @lifeHubFreedomSimulator.
  ///
  /// In en, this message translates to:
  /// **'Freedom simulator'**
  String get lifeHubFreedomSimulator;

  /// No description provided for @lifeHubFreedomSimulatorSub.
  ///
  /// In en, this message translates to:
  /// **'Passive income vs expense runway'**
  String get lifeHubFreedomSimulatorSub;

  /// No description provided for @lifeHubLifeJournal.
  ///
  /// In en, this message translates to:
  /// **'Life journal'**
  String get lifeHubLifeJournal;

  /// No description provided for @lifeHubLifeJournalSub.
  ///
  /// In en, this message translates to:
  /// **'In-the-moment feeling + daily reflection'**
  String get lifeHubLifeJournalSub;

  /// No description provided for @lifeHubBreathingSub.
  ///
  /// In en, this message translates to:
  /// **'Practice screen'**
  String get lifeHubBreathingSub;

  /// No description provided for @lifeHubGratitudeJournal.
  ///
  /// In en, this message translates to:
  /// **'Gratitude journal'**
  String get lifeHubGratitudeJournal;

  /// No description provided for @lifeHubGratitudeJournalSub.
  ///
  /// In en, this message translates to:
  /// **'3 items · evening ritual'**
  String get lifeHubGratitudeJournalSub;

  /// No description provided for @lifeHubMeditationProgramsSub.
  ///
  /// In en, this message translates to:
  /// **'6 programs · 7–30 days'**
  String get lifeHubMeditationProgramsSub;

  /// No description provided for @lifeHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get lifeHabitsTitle;

  /// No description provided for @lifeHabitsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No habits added yet'**
  String get lifeHabitsEmptyTitle;

  /// No description provided for @lifeHabitsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button below to get started'**
  String get lifeHabitsEmptyHint;

  /// No description provided for @lifeHabitsAllDone.
  ///
  /// In en, this message translates to:
  /// **'Great! All habits done!'**
  String get lifeHabitsAllDone;

  /// No description provided for @lifeHabitsKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going, you\'re almost there!'**
  String get lifeHabitsKeepGoing;

  /// No description provided for @lifeHabitChained.
  ///
  /// In en, this message translates to:
  /// **'Chained'**
  String get lifeHabitChained;

  /// No description provided for @lifeNewHabit.
  ///
  /// In en, this message translates to:
  /// **'New Habit'**
  String get lifeNewHabit;

  /// No description provided for @lifeHabitNameHint.
  ///
  /// In en, this message translates to:
  /// **'Habit name...'**
  String get lifeHabitNameHint;

  /// No description provided for @lifeChooseIcon.
  ///
  /// In en, this message translates to:
  /// **'Choose icon'**
  String get lifeChooseIcon;

  /// No description provided for @lifeFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get lifeFrequency;

  /// No description provided for @lifeFreqDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get lifeFreqDaily;

  /// No description provided for @lifeFreqWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get lifeFreqWeekdays;

  /// No description provided for @lifeFreqWeekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get lifeFreqWeekends;

  /// No description provided for @lifeFreqCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get lifeFreqCustom;

  /// No description provided for @lifeFreqFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get lifeFreqFlexible;

  /// No description provided for @lifeWeeklyTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Days per week'**
  String get lifeWeeklyTargetLabel;

  /// No description provided for @lifeWeeklyTargetHint.
  ///
  /// In en, this message translates to:
  /// **'Missing a day won\'t break anything — only the week counts.'**
  String get lifeWeeklyTargetHint;

  /// No description provided for @lifeWeeklyProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{target} this week'**
  String lifeWeeklyProgress(Object done, Object target);

  /// No description provided for @lifeAddHabitButton.
  ///
  /// In en, this message translates to:
  /// **'Add Habit'**
  String get lifeAddHabitButton;

  /// No description provided for @lifeQpEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No active quarterly plan'**
  String get lifeQpEmptyTitle;

  /// No description provided for @lifeQpEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create a 12-week plan and\ndirect your energy to what matters.'**
  String get lifeQpEmptyBody;

  /// No description provided for @lifeQpCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create Quarterly Plan'**
  String get lifeQpCreateButton;

  /// No description provided for @lifeQpNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Plan hasn\'t started yet'**
  String get lifeQpNotStarted;

  /// No description provided for @lifeQpCompleted.
  ///
  /// In en, this message translates to:
  /// **'Plan completed'**
  String get lifeQpCompleted;

  /// No description provided for @lifeQpVision.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get lifeQpVision;

  /// No description provided for @lifeQpVisionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Tap to write your quarterly vision...'**
  String get lifeQpVisionPlaceholder;

  /// No description provided for @lifeQpAddFirstGoal.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button to add your first goal (up to 4)'**
  String get lifeQpAddFirstGoal;

  /// No description provided for @lifeQpTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'12-Week Timeline'**
  String get lifeQpTimelineTitle;

  /// No description provided for @lifeQpVisionStatementTitle.
  ///
  /// In en, this message translates to:
  /// **'Vision Statement'**
  String get lifeQpVisionStatementTitle;

  /// No description provided for @lifeQpVisionHint.
  ///
  /// In en, this message translates to:
  /// **'What do you want this quarter to be about?'**
  String get lifeQpVisionHint;

  /// No description provided for @lifeSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get lifeSave;

  /// No description provided for @lifeNewGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'New Goal'**
  String get lifeNewGoalTitle;

  /// No description provided for @lifeEditGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Goal'**
  String get lifeEditGoalTitle;

  /// No description provided for @lifeGoalName.
  ///
  /// In en, this message translates to:
  /// **'Goal Name'**
  String get lifeGoalName;

  /// No description provided for @lifeDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get lifeDescriptionOptional;

  /// No description provided for @lifeModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get lifeModule;

  /// No description provided for @lifeTargetValue.
  ///
  /// In en, this message translates to:
  /// **'Target Value'**
  String get lifeTargetValue;

  /// No description provided for @lifeUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get lifeUnit;

  /// No description provided for @lifeCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'Current Value'**
  String get lifeCurrentValue;

  /// No description provided for @lifePriorityRange.
  ///
  /// In en, this message translates to:
  /// **'Priority (1-4)'**
  String get lifePriorityRange;

  /// No description provided for @lifeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get lifeAdd;

  /// No description provided for @lifeUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get lifeUpdate;

  /// No description provided for @lifeModuleHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get lifeModuleHealth;

  /// No description provided for @lifeModuleEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get lifeModuleEducation;

  /// No description provided for @lifeModuleFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get lifeModuleFinance;

  /// No description provided for @lifeModuleLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get lifeModuleLife;

  /// No description provided for @lifeDeleteGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Goal'**
  String get lifeDeleteGoalTitle;

  /// No description provided for @lifeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get lifeCancel;

  /// No description provided for @lifeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get lifeDelete;

  /// No description provided for @lifeDeletePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Plan'**
  String get lifeDeletePlanTitle;

  /// No description provided for @lifeDeletePlanConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this quarterly plan?'**
  String get lifeDeletePlanConfirm;

  /// No description provided for @lifeCenterDailyAlignment.
  ///
  /// In en, this message translates to:
  /// **'DAILY ALIGNMENT'**
  String get lifeCenterDailyAlignment;

  /// No description provided for @lifeCenterScoreEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get lifeCenterScoreEducation;

  /// No description provided for @lifeCenterScoreHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get lifeCenterScoreHealth;

  /// No description provided for @lifeCenterScoreFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get lifeCenterScoreFinance;

  /// No description provided for @lifeCenterScoreLifeCenter.
  ///
  /// In en, this message translates to:
  /// **'Life Center'**
  String get lifeCenterScoreLifeCenter;

  /// No description provided for @lifeCenterScoreSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get lifeCenterScoreSleep;

  /// No description provided for @lifeCenterLongTermQuestion.
  ///
  /// In en, this message translates to:
  /// **'WHAT DID YOU DO TODAY FOR YOUR LONG-TERM GOALS?'**
  String get lifeCenterLongTermQuestion;

  /// No description provided for @lifeCenterEntryHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. studied 2 hours for the exam, sent 3 job applications...'**
  String get lifeCenterEntryHint;

  /// No description provided for @lifeCenterCategory.
  ///
  /// In en, this message translates to:
  /// **'CATEGORY'**
  String get lifeCenterCategory;

  /// No description provided for @lifeCenterAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get lifeCenterAddEntry;

  /// No description provided for @lifeCenterNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries yet. Reflect on your progress.'**
  String get lifeCenterNoEntries;

  /// No description provided for @lifeCenterEmptyEntryWarning.
  ///
  /// In en, this message translates to:
  /// **'Write something about your progress'**
  String get lifeCenterEmptyEntryWarning;

  /// No description provided for @lifeGoalCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Goal'**
  String get lifeGoalCreateTitle;

  /// No description provided for @lifeGoalCreateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Define a SMART goal'**
  String get lifeGoalCreateSubtitle;

  /// No description provided for @lifeGoalInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Goal Details'**
  String get lifeGoalInfoSection;

  /// No description provided for @lifeGoalFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get lifeGoalFieldTitle;

  /// No description provided for @lifeGoalTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Your goal\'s name'**
  String get lifeGoalTitleHint;

  /// No description provided for @lifeGoalFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get lifeGoalFieldDescription;

  /// No description provided for @lifeGoalDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your goal in detail'**
  String get lifeGoalDescriptionHint;

  /// No description provided for @lifeGoalCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get lifeGoalCategory;

  /// No description provided for @lifeGoalCatHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get lifeGoalCatHealth;

  /// No description provided for @lifeGoalCatFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get lifeGoalCatFinance;

  /// No description provided for @lifeGoalCatEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get lifeGoalCatEducation;

  /// No description provided for @lifeGoalCatCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get lifeGoalCatCareer;

  /// No description provided for @lifeGoalCatRelationships.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get lifeGoalCatRelationships;

  /// No description provided for @lifeGoalCatPersonalGrowth.
  ///
  /// In en, this message translates to:
  /// **'Personal Growth'**
  String get lifeGoalCatPersonalGrowth;

  /// No description provided for @lifeGoalTermType.
  ///
  /// In en, this message translates to:
  /// **'Term Type'**
  String get lifeGoalTermType;

  /// No description provided for @lifeGoalTermShort.
  ///
  /// In en, this message translates to:
  /// **'Short-Term'**
  String get lifeGoalTermShort;

  /// No description provided for @lifeGoalTermShortRange.
  ///
  /// In en, this message translates to:
  /// **'1-3 months'**
  String get lifeGoalTermShortRange;

  /// No description provided for @lifeGoalTermMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium-Term'**
  String get lifeGoalTermMedium;

  /// No description provided for @lifeGoalTermMediumRange.
  ///
  /// In en, this message translates to:
  /// **'3-12 months'**
  String get lifeGoalTermMediumRange;

  /// No description provided for @lifeGoalTermLong.
  ///
  /// In en, this message translates to:
  /// **'Long-Term'**
  String get lifeGoalTermLong;

  /// No description provided for @lifeGoalTermLongRange.
  ///
  /// In en, this message translates to:
  /// **'1-5 years'**
  String get lifeGoalTermLongRange;

  /// No description provided for @lifeGoalMeasurable.
  ///
  /// In en, this message translates to:
  /// **'Measurable Goal'**
  String get lifeGoalMeasurable;

  /// No description provided for @lifeGoalTargetValue.
  ///
  /// In en, this message translates to:
  /// **'Target Value'**
  String get lifeGoalTargetValue;

  /// No description provided for @lifeGoalUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get lifeGoalUnit;

  /// No description provided for @lifeGoalUnitHint.
  ///
  /// In en, this message translates to:
  /// **'km, \$, books...'**
  String get lifeGoalUnitHint;

  /// No description provided for @lifeGoalDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get lifeGoalDeadline;

  /// No description provided for @lifeGoalPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date...'**
  String get lifeGoalPickDate;

  /// No description provided for @lifeGoalMilestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get lifeGoalMilestones;

  /// No description provided for @lifeGoalAddMilestone.
  ///
  /// In en, this message translates to:
  /// **'Add Milestone'**
  String get lifeGoalAddMilestone;

  /// No description provided for @lifeGoalPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get lifeGoalPriority;

  /// No description provided for @lifeGoalPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get lifeGoalPriorityLow;

  /// No description provided for @lifeGoalPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get lifeGoalPriorityMedium;

  /// No description provided for @lifeGoalPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get lifeGoalPriorityHigh;

  /// No description provided for @lifeGoalPriorityCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get lifeGoalPriorityCritical;

  /// No description provided for @lifeGoalCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create Goal'**
  String get lifeGoalCreateButton;

  /// No description provided for @lifeGoalActiveGoals.
  ///
  /// In en, this message translates to:
  /// **'Active Goals'**
  String get lifeGoalActiveGoals;

  /// No description provided for @lifeMilestoneDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get lifeMilestoneDialogTitle;

  /// No description provided for @lifeMilestoneNameHint.
  ///
  /// In en, this message translates to:
  /// **'Sub-goal name'**
  String get lifeMilestoneNameHint;

  /// No description provided for @lifeMilestoneDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Pick a date (optional)'**
  String get lifeMilestoneDateOptional;

  /// No description provided for @lifeGoalEmptyTitleWarning.
  ///
  /// In en, this message translates to:
  /// **'Please enter a goal title'**
  String get lifeGoalEmptyTitleWarning;

  /// No description provided for @lifeGoalCreated.
  ///
  /// In en, this message translates to:
  /// **'Goal created'**
  String get lifeGoalCreated;

  /// No description provided for @lifeLifestyleHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle Hub'**
  String get lifeLifestyleHubTitle;

  /// No description provided for @lifeLifestyleTabWatch.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get lifeLifestyleTabWatch;

  /// No description provided for @lifeLifestyleTabLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get lifeLifestyleTabLibrary;

  /// No description provided for @lifeLifestyleTabPlay.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get lifeLifestyleTabPlay;

  /// No description provided for @lifeLifestyleAddComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: Add activity'**
  String get lifeLifestyleAddComingSoon;

  /// No description provided for @lifeLifestyleEmptyWatch.
  ///
  /// In en, this message translates to:
  /// **'No movies or shows yet'**
  String get lifeLifestyleEmptyWatch;

  /// No description provided for @lifeLifestyleEmptyRead.
  ///
  /// In en, this message translates to:
  /// **'No books yet'**
  String get lifeLifestyleEmptyRead;

  /// No description provided for @lifeLifestyleEmptyPlay.
  ///
  /// In en, this message translates to:
  /// **'No games or hobbies yet'**
  String get lifeLifestyleEmptyPlay;

  /// No description provided for @lifeMeditationTitle.
  ///
  /// In en, this message translates to:
  /// **'Meditation Programs'**
  String get lifeMeditationTitle;

  /// No description provided for @lifeMeditationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guided practices from beginner to advanced'**
  String get lifeMeditationSubtitle;

  /// No description provided for @lifeMeditationSessions.
  ///
  /// In en, this message translates to:
  /// **'SESSIONS'**
  String get lifeMeditationSessions;

  /// No description provided for @lifeMeditationStart.
  ///
  /// In en, this message translates to:
  /// **'START PROGRAM'**
  String get lifeMeditationStart;

  /// No description provided for @lifeBreathingTitle.
  ///
  /// In en, this message translates to:
  /// **'Breathing timer.'**
  String get lifeBreathingTitle;

  /// No description provided for @lifeBreathingPhaseInhale.
  ///
  /// In en, this message translates to:
  /// **'inhale'**
  String get lifeBreathingPhaseInhale;

  /// No description provided for @lifeBreathingPhaseHold.
  ///
  /// In en, this message translates to:
  /// **'hold'**
  String get lifeBreathingPhaseHold;

  /// No description provided for @lifeBreathingPhaseExhale.
  ///
  /// In en, this message translates to:
  /// **'exhale'**
  String get lifeBreathingPhaseExhale;

  /// No description provided for @lifeBreathingRhythm.
  ///
  /// In en, this message translates to:
  /// **'RHYTHM'**
  String get lifeBreathingRhythm;

  /// No description provided for @lifeBreathingPatternBox.
  ///
  /// In en, this message translates to:
  /// **'box'**
  String get lifeBreathingPatternBox;

  /// No description provided for @lifeBreathingPatternCalm.
  ///
  /// In en, this message translates to:
  /// **'calm'**
  String get lifeBreathingPatternCalm;

  /// No description provided for @lifeBreathingPatternBalance.
  ///
  /// In en, this message translates to:
  /// **'balance'**
  String get lifeBreathingPatternBalance;

  /// No description provided for @lifeBreathingPatternLong.
  ///
  /// In en, this message translates to:
  /// **'long'**
  String get lifeBreathingPatternLong;

  /// No description provided for @lifeBreathingPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get lifeBreathingPause;

  /// No description provided for @lifeBreathingResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get lifeBreathingResume;

  /// No description provided for @lifeCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'Character farm.'**
  String get lifeCharacterTitle;

  /// No description provided for @lifeCharacterAvgLast30d.
  ///
  /// In en, this message translates to:
  /// **'AVERAGE · LAST 30D'**
  String get lifeCharacterAvgLast30d;

  /// No description provided for @lifeCharacterFooter.
  ///
  /// In en, this message translates to:
  /// **'Trait scores are computed automatically from the correlation of journal, habit, finance, and mood data. They can\'t be edited manually — they change by living.'**
  String get lifeCharacterFooter;

  /// No description provided for @lifeFreedomTitle.
  ///
  /// In en, this message translates to:
  /// **'How far to freedom?'**
  String get lifeFreedomTitle;

  /// No description provided for @lifeFreedomNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get lifeFreedomNetWorth;

  /// No description provided for @lifeFreedomPassiveIncome.
  ///
  /// In en, this message translates to:
  /// **'Passive income'**
  String get lifeFreedomPassiveIncome;

  /// No description provided for @lifeFreedomPassiveIncomeDelta.
  ///
  /// In en, this message translates to:
  /// **'/ mo · dividends + interest'**
  String get lifeFreedomPassiveIncomeDelta;

  /// No description provided for @lifeFreedomMonthlySpendLabel.
  ///
  /// In en, this message translates to:
  /// **'What you want to spend per month'**
  String get lifeFreedomMonthlySpendLabel;

  /// No description provided for @lifeFreedomAssumptions.
  ///
  /// In en, this message translates to:
  /// **'ASSUMPTIONS'**
  String get lifeFreedomAssumptions;

  /// No description provided for @lifeFreedomAssumptionMonthlyDca.
  ///
  /// In en, this message translates to:
  /// **'Monthly DCA'**
  String get lifeFreedomAssumptionMonthlyDca;

  /// No description provided for @lifeFreedomAssumptionExpectedReturn.
  ///
  /// In en, this message translates to:
  /// **'Expected annual return'**
  String get lifeFreedomAssumptionExpectedReturn;

  /// No description provided for @lifeFreedomAssumptionInflation.
  ///
  /// In en, this message translates to:
  /// **'Inflation'**
  String get lifeFreedomAssumptionInflation;

  /// No description provided for @lifeFreedomAssumptionSafeWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Safe withdrawal'**
  String get lifeFreedomAssumptionSafeWithdrawal;

  /// No description provided for @lifeFreedomAssumptionTargetCapital.
  ///
  /// In en, this message translates to:
  /// **'Target capital'**
  String get lifeFreedomAssumptionTargetCapital;

  /// No description provided for @lifeFreedomDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate, not investment advice. You can adjust the model from the assumptions.'**
  String get lifeFreedomDisclaimer;

  /// No description provided for @lifeGratitudeTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s gratitude.'**
  String get lifeGratitudeTitle;

  /// No description provided for @lifeGratitudePrompt.
  ///
  /// In en, this message translates to:
  /// **'\"3 things for today...\"'**
  String get lifeGratitudePrompt;

  /// No description provided for @lifeGratitudeHint1.
  ///
  /// In en, this message translates to:
  /// **'First thing...'**
  String get lifeGratitudeHint1;

  /// No description provided for @lifeGratitudeHint2.
  ///
  /// In en, this message translates to:
  /// **'Second thing...'**
  String get lifeGratitudeHint2;

  /// No description provided for @lifeGratitudeHint3.
  ///
  /// In en, this message translates to:
  /// **'Third thing...'**
  String get lifeGratitudeHint3;

  /// No description provided for @lifeGratitudeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get lifeGratitudeSkip;

  /// No description provided for @lifeGratitudeSaved.
  ///
  /// In en, this message translates to:
  /// **'Today\'s gratitude saved.'**
  String get lifeGratitudeSaved;

  /// No description provided for @lifeGratitudeLast7DaysPattern.
  ///
  /// In en, this message translates to:
  /// **'LAST 7 DAYS\' PATTERN'**
  String get lifeGratitudeLast7DaysPattern;

  /// No description provided for @lifeVisionYear1.
  ///
  /// In en, this message translates to:
  /// **'1 year from now.'**
  String get lifeVisionYear1;

  /// No description provided for @lifeVisionYear3.
  ///
  /// In en, this message translates to:
  /// **'3 years from now.'**
  String get lifeVisionYear3;

  /// No description provided for @lifeVisionYear5.
  ///
  /// In en, this message translates to:
  /// **'5 years from now.'**
  String get lifeVisionYear5;

  /// No description provided for @lifeVisionYear10.
  ///
  /// In en, this message translates to:
  /// **'10 years from now.'**
  String get lifeVisionYear10;

  /// No description provided for @lifeVisionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get lifeVisionEdit;

  /// No description provided for @lifeVisionChipFamily.
  ///
  /// In en, this message translates to:
  /// **'+ family'**
  String get lifeVisionChipFamily;

  /// No description provided for @lifeVisionChipPlace.
  ///
  /// In en, this message translates to:
  /// **'+ place'**
  String get lifeVisionChipPlace;

  /// No description provided for @lifeVisionChipWork.
  ///
  /// In en, this message translates to:
  /// **'+ work'**
  String get lifeVisionChipWork;

  /// No description provided for @lifeVisionChipHabit.
  ///
  /// In en, this message translates to:
  /// **'+ habit'**
  String get lifeVisionChipHabit;

  /// No description provided for @lifeVisionChipRelationship.
  ///
  /// In en, this message translates to:
  /// **'+ relationship'**
  String get lifeVisionChipRelationship;

  /// No description provided for @lifeVisionFooter.
  ///
  /// In en, this message translates to:
  /// **'Your vision feeds your goals and the alignment panel. See goal alignment →'**
  String get lifeVisionFooter;

  /// No description provided for @lifeProjectDetailHeader.
  ///
  /// In en, this message translates to:
  /// **'PROJECT DETAILS'**
  String get lifeProjectDetailHeader;

  /// No description provided for @lifeProjectStatus.
  ///
  /// In en, this message translates to:
  /// **'STATUS'**
  String get lifeProjectStatus;

  /// No description provided for @lifeProjectCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get lifeProjectCompleted;

  /// No description provided for @lifeProjectInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get lifeProjectInProgress;

  /// No description provided for @lifeProjectMilestones.
  ///
  /// In en, this message translates to:
  /// **'MILESTONES'**
  String get lifeProjectMilestones;

  /// No description provided for @lifeProjectRequiredResources.
  ///
  /// In en, this message translates to:
  /// **'REQUIRED RESOURCES'**
  String get lifeProjectRequiredResources;

  /// No description provided for @miscVehicleTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Domains · Vehicle'**
  String get miscVehicleTopBarLabel;

  /// No description provided for @miscVehicleHubChip.
  ///
  /// In en, this message translates to:
  /// **'+ Fuel / Service / Template'**
  String get miscVehicleHubChip;

  /// No description provided for @miscVehiclePillToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get miscVehiclePillToday;

  /// No description provided for @miscVehiclePillService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get miscVehiclePillService;

  /// No description provided for @miscVehiclePillInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get miscVehiclePillInsurance;

  /// No description provided for @miscVehiclePillFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get miscVehiclePillFuel;

  /// No description provided for @miscVehiclePillCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get miscVehiclePillCost;

  /// No description provided for @miscVehiclePillVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get miscVehiclePillVehicles;

  /// No description provided for @miscVehicleHubSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle · Add'**
  String get miscVehicleHubSheetTitle;

  /// No description provided for @miscVehicleHubSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add fuel, service, an expense, or a maintenance template.'**
  String get miscVehicleHubSheetSubtitle;

  /// No description provided for @miscVehicleSectionQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'QUICK ADD'**
  String get miscVehicleSectionQuickAdd;

  /// No description provided for @miscVehicleQuickFuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Fuel fill-up'**
  String get miscVehicleQuickFuelTitle;

  /// No description provided for @miscVehicleQuickFuelSub.
  ///
  /// In en, this message translates to:
  /// **'Litres, price, station'**
  String get miscVehicleQuickFuelSub;

  /// No description provided for @miscVehicleQuickServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Service record'**
  String get miscVehicleQuickServiceTitle;

  /// No description provided for @miscVehicleQuickServiceSub.
  ///
  /// In en, this message translates to:
  /// **'Oil, filter, parts'**
  String get miscVehicleQuickServiceSub;

  /// No description provided for @miscVehicleQuickExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get miscVehicleQuickExpenseTitle;

  /// No description provided for @miscVehicleQuickExpenseSub.
  ///
  /// In en, this message translates to:
  /// **'Parking, toll, insurance'**
  String get miscVehicleQuickExpenseSub;

  /// No description provided for @miscVehicleSectionTemplates.
  ///
  /// In en, this message translates to:
  /// **'MAINTENANCE TEMPLATES'**
  String get miscVehicleSectionTemplates;

  /// No description provided for @miscVehicleTplScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Service schedule'**
  String get miscVehicleTplScheduleTitle;

  /// No description provided for @miscVehicleTplScheduleSub.
  ///
  /// In en, this message translates to:
  /// **'10K/20K/40K/60K km · standard'**
  String get miscVehicleTplScheduleSub;

  /// No description provided for @miscVehicleTplByFuelTitle.
  ///
  /// In en, this message translates to:
  /// **'By fuel type'**
  String get miscVehicleTplByFuelTitle;

  /// No description provided for @miscVehicleTplByFuelSub.
  ///
  /// In en, this message translates to:
  /// **'Gasoline, diesel, hybrid/EV specific'**
  String get miscVehicleTplByFuelSub;

  /// No description provided for @miscVehicleTplSeasonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Seasonal prep'**
  String get miscVehicleTplSeasonalTitle;

  /// No description provided for @miscVehicleTplSeasonalSub.
  ///
  /// In en, this message translates to:
  /// **'Winter (October) · Summer (March)'**
  String get miscVehicleTplSeasonalSub;

  /// No description provided for @miscVehicleKpiConsumption.
  ///
  /// In en, this message translates to:
  /// **'CONSUMPTION'**
  String get miscVehicleKpiConsumption;

  /// No description provided for @miscVehicleKpiConsumptionSub.
  ///
  /// In en, this message translates to:
  /// **'last 30 days avg.'**
  String get miscVehicleKpiConsumptionSub;

  /// No description provided for @miscVehicleKpiThisMonth.
  ///
  /// In en, this message translates to:
  /// **'THIS MONTH'**
  String get miscVehicleKpiThisMonth;

  /// No description provided for @miscVehicleKpiMonthly.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY'**
  String get miscVehicleKpiMonthly;

  /// No description provided for @miscVehicleKpiMonthlySub.
  ///
  /// In en, this message translates to:
  /// **'fuel + service'**
  String get miscVehicleKpiMonthlySub;

  /// No description provided for @miscProgramsTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get miscProgramsTopBarLabel;

  /// No description provided for @miscProgramsHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A multi-day structure, gradual evolution. A far deeper change than a single habit.'**
  String get miscProgramsHeroSubtitle;

  /// No description provided for @miscSectionActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get miscSectionActive;

  /// No description provided for @miscProgramUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get miscProgramUnknown;

  /// No description provided for @miscProgramsSectionLibrary.
  ///
  /// In en, this message translates to:
  /// **'LIBRARY'**
  String get miscProgramsSectionLibrary;

  /// No description provided for @miscProgramDayCounter.
  ///
  /// In en, this message translates to:
  /// **'Day {currentDay} / {total}'**
  String miscProgramDayCounter(Object currentDay, Object total);

  /// No description provided for @miscProgramDurationDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String miscProgramDurationDays(Object days);

  /// No description provided for @miscProgramCtaActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get miscProgramCtaActive;

  /// No description provided for @miscProgramStart.
  ///
  /// In en, this message translates to:
  /// **'Start Program'**
  String get miscProgramStart;

  /// No description provided for @miscProgramStartedSnack.
  ///
  /// In en, this message translates to:
  /// **'✓ You started the \"{name}\" program'**
  String miscProgramStartedSnack(Object name);

  /// No description provided for @miscProgramDetailTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get miscProgramDetailTopBarLabel;

  /// No description provided for @miscProgramDayProgressPill.
  ///
  /// In en, this message translates to:
  /// **'Day {currentDay} · {completed}/{total}'**
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  );

  /// No description provided for @miscProgramResumedSnack.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" resumed'**
  String miscProgramResumedSnack(Object name);

  /// No description provided for @miscProgramDayDoneWithRoutines.
  ///
  /// In en, this message translates to:
  /// **'✓ Day {day} completed · {count} new routines added'**
  String miscProgramDayDoneWithRoutines(Object day, Object count);

  /// No description provided for @miscProgramDayDone.
  ///
  /// In en, this message translates to:
  /// **'✓ Day {day} completed'**
  String miscProgramDayDone(Object day);

  /// No description provided for @miscProgramRestartedSnack.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" restarted'**
  String miscProgramRestartedSnack(Object name);

  /// No description provided for @miscProgramStartedSnackDetail.
  ///
  /// In en, this message translates to:
  /// **'✓ You started the \"{name}\" program'**
  String miscProgramStartedSnackDetail(Object name);

  /// No description provided for @miscProgramStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start Program'**
  String get miscProgramStartButton;

  /// No description provided for @miscProgramSectionDays.
  ///
  /// In en, this message translates to:
  /// **'DAYS'**
  String get miscProgramSectionDays;

  /// No description provided for @miscProgramPauseButton.
  ///
  /// In en, this message translates to:
  /// **'Pause program'**
  String get miscProgramPauseButton;

  /// No description provided for @miscProgramPausedSnack.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" paused — resume whenever you like'**
  String miscProgramPausedSnack(Object name);

  /// No description provided for @miscProgramAbandonTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit program?'**
  String get miscProgramAbandonTitle;

  /// No description provided for @miscProgramAbandonBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be stopped. Your progress is saved and you can restart anytime.'**
  String miscProgramAbandonBody(Object name);

  /// No description provided for @miscCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get miscCancel;

  /// No description provided for @miscProgramAbandonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get miscProgramAbandonConfirm;

  /// No description provided for @miscProgramStoppedSnack.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" stopped'**
  String miscProgramStoppedSnack(Object name);

  /// No description provided for @miscProgramAbandonFooter.
  ///
  /// In en, this message translates to:
  /// **'Quit program'**
  String get miscProgramAbandonFooter;

  /// No description provided for @miscProgramDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String miscProgramDayLabel(Object day);

  /// No description provided for @miscProgramPausedBadge.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get miscProgramPausedBadge;

  /// No description provided for @miscProgramPausedBannerBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is currently paused. Resume whenever you like — you\'ll pick up from the day you left off, no days lost.'**
  String miscProgramPausedBannerBody(Object name);

  /// No description provided for @miscProgramResumeButton.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get miscProgramResumeButton;

  /// No description provided for @miscProgramTodayDayBadge.
  ///
  /// In en, this message translates to:
  /// **'TODAY — DAY {day}'**
  String miscProgramTodayDayBadge(Object day);

  /// No description provided for @miscProgramTodayDone.
  ///
  /// In en, this message translates to:
  /// **'Completed today ✓'**
  String get miscProgramTodayDone;

  /// No description provided for @miscProgramCompleteToday.
  ///
  /// In en, this message translates to:
  /// **'Complete today'**
  String get miscProgramCompleteToday;

  /// No description provided for @miscProgramFinishedBadge.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get miscProgramFinishedBadge;

  /// No description provided for @miscProgramDaysCompleted.
  ///
  /// In en, this message translates to:
  /// **'{days} days completed 🎉'**
  String miscProgramDaysCompleted(Object days);

  /// No description provided for @miscProgramCreateOwnRoutine.
  ///
  /// In en, this message translates to:
  /// **'Build your own routine in Smart Builder'**
  String get miscProgramCreateOwnRoutine;

  /// No description provided for @miscProgramRestartButton.
  ///
  /// In en, this message translates to:
  /// **'Restart program'**
  String get miscProgramRestartButton;

  /// No description provided for @miscProgramWeeklyLetterBadge.
  ///
  /// In en, this message translates to:
  /// **'WEEK {week} · YOUR LETTER'**
  String miscProgramWeeklyLetterBadge(Object week);

  /// No description provided for @miscProgramLetterPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your letter…'**
  String get miscProgramLetterPreparing;

  /// No description provided for @miscZRaporuTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Life · Z-Report'**
  String get miscZRaporuTopBarLabel;

  /// No description provided for @miscZRaporuReportCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reports'**
  String miscZRaporuReportCount(Object count);

  /// No description provided for @miscZRaporuTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Z-Report'**
  String get miscZRaporuTitle;

  /// No description provided for @miscZRaporuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sum up your day in 5 minutes'**
  String get miscZRaporuSubtitle;

  /// No description provided for @miscZRaporuMicroTip.
  ///
  /// In en, this message translates to:
  /// **'Boost the consistency of your daily Z-Report! You\'ve sent 4 reports in the last 7 days.'**
  String get miscZRaporuMicroTip;

  /// No description provided for @miscZRaporuRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording...'**
  String get miscZRaporuRecording;

  /// No description provided for @miscZRaporuTapToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap to speak'**
  String get miscZRaporuTapToSpeak;

  /// No description provided for @miscZRaporuTextHint.
  ///
  /// In en, this message translates to:
  /// **'Or type here...'**
  String get miscZRaporuTextHint;

  /// No description provided for @miscZRaporuExtractFields.
  ///
  /// In en, this message translates to:
  /// **'Fields to extract'**
  String get miscZRaporuExtractFields;

  /// No description provided for @miscZRaporuModuleHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get miscZRaporuModuleHealth;

  /// No description provided for @miscZRaporuModuleFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get miscZRaporuModuleFinance;

  /// No description provided for @miscZRaporuModuleEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get miscZRaporuModuleEducation;

  /// No description provided for @miscZRaporuModuleLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get miscZRaporuModuleLife;

  /// No description provided for @miscZRaporuSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit My Report'**
  String get miscZRaporuSubmit;

  /// No description provided for @miscZRaporuExtractedData.
  ///
  /// In en, this message translates to:
  /// **'Extracted Data'**
  String get miscZRaporuExtractedData;

  /// No description provided for @miscZRaporuPreviousReports.
  ///
  /// In en, this message translates to:
  /// **'Previous Reports'**
  String get miscZRaporuPreviousReports;

  /// No description provided for @miscZRaporuDataExtractedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} data points extracted'**
  String miscZRaporuDataExtractedCount(Object count);

  /// No description provided for @miscZRaporuEnterTextOrRecord.
  ///
  /// In en, this message translates to:
  /// **'Please enter text or record'**
  String get miscZRaporuEnterTextOrRecord;

  /// No description provided for @miscZRaporuProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing report...'**
  String get miscZRaporuProcessing;

  /// No description provided for @miscPaywallDisclaimerHeader.
  ///
  /// In en, this message translates to:
  /// **'DISCLOSURE'**
  String get miscPaywallDisclaimerHeader;

  /// No description provided for @miscPaywallDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'The subscription renews automatically at the end of each period; you can cancel anytime. Payment is charged via the App Store / Google Play. '**
  String get miscPaywallDisclaimerBody;

  /// No description provided for @miscPaywallRightOfWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Right of withdrawal'**
  String get miscPaywallRightOfWithdrawal;

  /// No description provided for @miscPaywallTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get miscPaywallTermsOfUse;

  /// No description provided for @miscPaywallPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get miscPaywallPrivacyNotice;

  /// No description provided for @miscPaywallFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get miscPaywallFree;

  /// No description provided for @miscPaywallProductUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The selected product can\'t be fetched from the store right now. Please try again in a few seconds.'**
  String get miscPaywallProductUnavailable;

  /// No description provided for @miscPaywallPurchasePending.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is awaiting approval. You\'ll be notified once it\'s confirmed.'**
  String get miscPaywallPurchasePending;

  /// No description provided for @miscPaywallRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String miscPaywallRestoreFailed(Object error);

  /// No description provided for @miscPaywallLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'{domain} is a Premium feature'**
  String miscPaywallLockedTitle(Object domain);

  /// No description provided for @miscPaywallLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Start your subscription to unlock all domains and access advanced analytics.'**
  String get miscPaywallLockedBody;

  /// No description provided for @miscPaywallUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get miscPaywallUpgrade;

  /// No description provided for @miscWeeklyTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Life · Reflection'**
  String get miscWeeklyTopBarLabel;

  /// No description provided for @miscWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Z-Report'**
  String get miscWeeklyTitle;

  /// No description provided for @miscWeeklySectionEssence.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK\'S ESSENCE'**
  String get miscWeeklySectionEssence;

  /// No description provided for @miscWeeklyAiRoleTag.
  ///
  /// In en, this message translates to:
  /// **'REFLECTION · AI'**
  String get miscWeeklyAiRoleTag;

  /// No description provided for @miscWeeklySectionRetreat.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY REFLECTION'**
  String get miscWeeklySectionRetreat;

  /// No description provided for @miscErrorStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get miscErrorStateTitle;

  /// No description provided for @onboardingConsentDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Final confirmations'**
  String get onboardingConsentDialogTitle;

  /// No description provided for @onboardingConsentIntro.
  ///
  /// In en, this message translates to:
  /// **'Before you start using LifeOS, we need the following confirmations:'**
  String get onboardingConsentIntro;

  /// No description provided for @onboardingConsentPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the privacy policy'**
  String get onboardingConsentPrivacyTitle;

  /// No description provided for @onboardingConsentPrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'Read the privacy policy'**
  String get onboardingConsentPrivacyLink;

  /// No description provided for @onboardingConsentTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms of use'**
  String get onboardingConsentTermsTitle;

  /// No description provided for @onboardingConsentTermsLink.
  ///
  /// In en, this message translates to:
  /// **'Read the terms'**
  String get onboardingConsentTermsLink;

  /// No description provided for @onboardingConsentAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable AI features (your queries are processed by an AI service)'**
  String get onboardingConsentAiTitle;

  /// No description provided for @onboardingConsentAiHint.
  ///
  /// In en, this message translates to:
  /// **'Your past data is NOT used to train AI. You can turn this off later from Me → Privacy.'**
  String get onboardingConsentAiHint;

  /// No description provided for @onboardingConsentSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync (optional)'**
  String get onboardingConsentSyncTitle;

  /// No description provided for @onboardingConsentSyncHint.
  ///
  /// In en, this message translates to:
  /// **'For syncing across devices. Leave it off if you prefer.'**
  String get onboardingConsentSyncHint;

  /// No description provided for @onboardingConsentCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get onboardingConsentCancelButton;

  /// No description provided for @onboardingConsentConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Start'**
  String get onboardingConsentConfirmButton;

  /// No description provided for @onboardingRecoTopBar.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get onboardingRecoTopBar;

  /// No description provided for @onboardingRecoTitle.
  ///
  /// In en, this message translates to:
  /// **'Where shall we start?'**
  String get onboardingRecoTitle;

  /// No description provided for @onboardingRecoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick an area — I\'ll suggest a science-backed starter set.'**
  String get onboardingRecoSubtitle;

  /// No description provided for @onboardingRecoFocusSleep.
  ///
  /// In en, this message translates to:
  /// **'Better sleep'**
  String get onboardingRecoFocusSleep;

  /// No description provided for @onboardingRecoFocusFitness.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get onboardingRecoFocusFitness;

  /// No description provided for @onboardingRecoFocusMind.
  ///
  /// In en, this message translates to:
  /// **'Mind / stress'**
  String get onboardingRecoFocusMind;

  /// No description provided for @onboardingRecoFocusLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning / focus'**
  String get onboardingRecoFocusLearning;

  /// No description provided for @onboardingRecoFocusNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get onboardingRecoFocusNutrition;

  /// No description provided for @onboardingRecoFocusNewHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get onboardingRecoFocusNewHabit;

  /// No description provided for @onboardingRecoSeededNote.
  ///
  /// In en, this message translates to:
  /// **'Selected from your onboarding answers — change it if you like.'**
  String get onboardingRecoSeededNote;

  /// No description provided for @onboardingRecoDailyTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'DAILY TIME'**
  String get onboardingRecoDailyTimeLabel;

  /// No description provided for @onboardingRecoTimeLow.
  ///
  /// In en, this message translates to:
  /// **'Light · 5 min'**
  String get onboardingRecoTimeLow;

  /// No description provided for @onboardingRecoTimeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium · 15 min'**
  String get onboardingRecoTimeMedium;

  /// No description provided for @onboardingRecoTimeHigh.
  ///
  /// In en, this message translates to:
  /// **'Plenty · 45 min'**
  String get onboardingRecoTimeHigh;

  /// No description provided for @onboardingRecoStructureTitle.
  ///
  /// In en, this message translates to:
  /// **'I want a guided program'**
  String get onboardingRecoStructureTitle;

  /// No description provided for @onboardingRecoStructureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds a multi-day, step-by-step journey.'**
  String get onboardingRecoStructureSubtitle;

  /// No description provided for @onboardingRecoForYouLabel.
  ///
  /// In en, this message translates to:
  /// **'FOR YOU'**
  String get onboardingRecoForYouLabel;

  /// No description provided for @onboardingRecoProgramLabel.
  ///
  /// In en, this message translates to:
  /// **'PROGRAM'**
  String get onboardingRecoProgramLabel;

  /// No description provided for @onboardingRecoProgramSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guided journey'**
  String get onboardingRecoProgramSubtitle;

  /// No description provided for @onboardingRecoRoutinesLabel.
  ///
  /// In en, this message translates to:
  /// **'ROUTINES'**
  String get onboardingRecoRoutinesLabel;

  /// No description provided for @onboardingRecoAddAllButton.
  ///
  /// In en, this message translates to:
  /// **'Add all'**
  String get onboardingRecoAddAllButton;

  /// No description provided for @onboardingRecoSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingRecoSkip;

  /// No description provided for @onboardingPersonaHeaderLabel.
  ///
  /// In en, this message translates to:
  /// **'IDENTITY SELECTION'**
  String get onboardingPersonaHeaderLabel;

  /// No description provided for @onboardingPersonaTitle.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get onboardingPersonaTitle;

  /// No description provided for @onboardingPersonaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your choice builds LifeOS around you — dashboards, default goals, and AI suggestions are shaped accordingly.'**
  String get onboardingPersonaSubtitle;

  /// No description provided for @onboardingPersonaConfirmEmpty.
  ///
  /// In en, this message translates to:
  /// **'SELECT AN IDENTITY'**
  String get onboardingPersonaConfirmEmpty;

  /// No description provided for @onboardingPersonaConfirmSelected.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM MY IDENTITY →'**
  String get onboardingPersonaConfirmSelected;

  /// No description provided for @onboardingPersonaAthleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Athlete'**
  String get onboardingPersonaAthleteTitle;

  /// No description provided for @onboardingPersonaAthleteTagline.
  ///
  /// In en, this message translates to:
  /// **'Performance, recovery, training'**
  String get onboardingPersonaAthleteTagline;

  /// No description provided for @onboardingPersonaProfessionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get onboardingPersonaProfessionalTitle;

  /// No description provided for @onboardingPersonaProfessionalTagline.
  ///
  /// In en, this message translates to:
  /// **'Productivity, finance, balance'**
  String get onboardingPersonaProfessionalTagline;

  /// No description provided for @onboardingPersonaStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get onboardingPersonaStudentTitle;

  /// No description provided for @onboardingPersonaStudentTagline.
  ///
  /// In en, this message translates to:
  /// **'Study, flashcards, focus'**
  String get onboardingPersonaStudentTagline;

  /// No description provided for @onboardingPersonaParentTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get onboardingPersonaParentTitle;

  /// No description provided for @onboardingPersonaParentTagline.
  ///
  /// In en, this message translates to:
  /// **'Family, routine, planning'**
  String get onboardingPersonaParentTagline;

  /// No description provided for @onboardingPersonaRetireeTitle.
  ///
  /// In en, this message translates to:
  /// **'Retiree'**
  String get onboardingPersonaRetireeTitle;

  /// No description provided for @onboardingPersonaRetireeTagline.
  ///
  /// In en, this message translates to:
  /// **'Health, social, hobbies'**
  String get onboardingPersonaRetireeTagline;

  /// No description provided for @onboardingPersonaEntrepreneurTitle.
  ///
  /// In en, this message translates to:
  /// **'Entrepreneur'**
  String get onboardingPersonaEntrepreneurTitle;

  /// No description provided for @onboardingPersonaEntrepreneurTagline.
  ///
  /// In en, this message translates to:
  /// **'OKRs, metrics, growth'**
  String get onboardingPersonaEntrepreneurTagline;

  /// No description provided for @onboardingPersonaCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get onboardingPersonaCustomTitle;

  /// No description provided for @onboardingPersonaCustomTagline.
  ///
  /// In en, this message translates to:
  /// **'All dashboards on, set it up yourself'**
  String get onboardingPersonaCustomTagline;

  /// No description provided for @onboardingHealthAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Profile'**
  String get onboardingHealthAppBarTitle;

  /// No description provided for @onboardingHealthStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Basic Info'**
  String get onboardingHealthStep1Title;

  /// No description provided for @onboardingHealthStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'We need these to accurately calculate your BMR and TDEE.'**
  String get onboardingHealthStep1Desc;

  /// No description provided for @onboardingHealthFillAllError.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields'**
  String get onboardingHealthFillAllError;

  /// No description provided for @onboardingHealthGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get onboardingHealthGenderMale;

  /// No description provided for @onboardingHealthGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get onboardingHealthGenderFemale;

  /// No description provided for @onboardingHealthFieldAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get onboardingHealthFieldAge;

  /// No description provided for @onboardingHealthFieldHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get onboardingHealthFieldHeight;

  /// No description provided for @onboardingHealthFieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get onboardingHealthFieldWeight;

  /// No description provided for @onboardingHealthStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Medical History'**
  String get onboardingHealthStep2Title;

  /// No description provided for @onboardingHealthStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Any active conditions, allergies, or medications?'**
  String get onboardingHealthStep2Desc;

  /// No description provided for @onboardingHealthAddMedicalItem.
  ///
  /// In en, this message translates to:
  /// **'Add Medical Item (Optional)'**
  String get onboardingHealthAddMedicalItem;

  /// No description provided for @onboardingHealthStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Primary Goal'**
  String get onboardingHealthStep3Title;

  /// No description provided for @onboardingHealthStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'What are you trying to achieve?'**
  String get onboardingHealthStep3Desc;

  /// No description provided for @onboardingHealthGoalCut.
  ///
  /// In en, this message translates to:
  /// **'Fat Loss'**
  String get onboardingHealthGoalCut;

  /// No description provided for @onboardingHealthGoalBulk.
  ///
  /// In en, this message translates to:
  /// **'Mass Gain'**
  String get onboardingHealthGoalBulk;

  /// No description provided for @onboardingHealthGoalMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain'**
  String get onboardingHealthGoalMaintain;

  /// No description provided for @onboardingHealthGoalRecomp.
  ///
  /// In en, this message translates to:
  /// **'Recomposition'**
  String get onboardingHealthGoalRecomp;

  /// No description provided for @onboardingHealthStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Activity Level'**
  String get onboardingHealthStep4Title;

  /// No description provided for @onboardingHealthStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'How active are you on average?'**
  String get onboardingHealthStep4Desc;

  /// No description provided for @onboardingHealthActivitySedentary.
  ///
  /// In en, this message translates to:
  /// **'Sedentary (1.2)'**
  String get onboardingHealthActivitySedentary;

  /// No description provided for @onboardingHealthActivityLight.
  ///
  /// In en, this message translates to:
  /// **'Light (1.375)'**
  String get onboardingHealthActivityLight;

  /// No description provided for @onboardingHealthActivityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate (1.55)'**
  String get onboardingHealthActivityModerate;

  /// No description provided for @onboardingHealthActivityActive.
  ///
  /// In en, this message translates to:
  /// **'Active (1.725)'**
  String get onboardingHealthActivityActive;

  /// No description provided for @onboardingHealthStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Diet Preference'**
  String get onboardingHealthStep5Title;

  /// No description provided for @onboardingHealthStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'How do you prefer to distribute your macronutrients?'**
  String get onboardingHealthStep5Desc;

  /// No description provided for @onboardingHealthDietBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get onboardingHealthDietBalanced;

  /// No description provided for @onboardingHealthDietHighProtein.
  ///
  /// In en, this message translates to:
  /// **'High Protein'**
  String get onboardingHealthDietHighProtein;

  /// No description provided for @onboardingHealthDietLowCarb.
  ///
  /// In en, this message translates to:
  /// **'Low Carb'**
  String get onboardingHealthDietLowCarb;

  /// No description provided for @onboardingHealthStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Workout Structure'**
  String get onboardingHealthStep6Title;

  /// No description provided for @onboardingHealthStep6Desc.
  ///
  /// In en, this message translates to:
  /// **'Define your weekly workout split.'**
  String get onboardingHealthStep6Desc;

  /// No description provided for @onboardingHealthStep6Placeholder.
  ///
  /// In en, this message translates to:
  /// **'Split structure draft... Tap Next for now.'**
  String get onboardingHealthStep6Placeholder;

  /// No description provided for @onboardingHealthStep7Title.
  ///
  /// In en, this message translates to:
  /// **'Exercise Builder'**
  String get onboardingHealthStep7Title;

  /// No description provided for @onboardingHealthStep7Desc.
  ///
  /// In en, this message translates to:
  /// **'Pick your exercises for each day.'**
  String get onboardingHealthStep7Desc;

  /// No description provided for @onboardingHealthStep7Placeholder.
  ///
  /// In en, this message translates to:
  /// **'Build your routine... Tap Next to move on to cardio'**
  String get onboardingHealthStep7Placeholder;

  /// No description provided for @onboardingHealthStep8Title.
  ///
  /// In en, this message translates to:
  /// **'Cardio Goal'**
  String get onboardingHealthStep8Title;

  /// No description provided for @onboardingHealthStep8Desc.
  ///
  /// In en, this message translates to:
  /// **'Weekly target minutes.'**
  String get onboardingHealthStep8Desc;

  /// No description provided for @onboardingHealthFieldMinPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Minutes / Week'**
  String get onboardingHealthFieldMinPerWeek;

  /// No description provided for @onboardingHealthStep9Title.
  ///
  /// In en, this message translates to:
  /// **'Water Goal'**
  String get onboardingHealthStep9Title;

  /// No description provided for @onboardingHealthStep9Desc.
  ///
  /// In en, this message translates to:
  /// **'We recommend 35 ml per kg of body weight.'**
  String get onboardingHealthStep9Desc;

  /// No description provided for @onboardingHealthFieldMlPerDay.
  ///
  /// In en, this message translates to:
  /// **'ml / Day'**
  String get onboardingHealthFieldMlPerDay;

  /// No description provided for @onboardingHealthStep10Title.
  ///
  /// In en, this message translates to:
  /// **'Sleep Goal'**
  String get onboardingHealthStep10Title;

  /// No description provided for @onboardingHealthStep10Desc.
  ///
  /// In en, this message translates to:
  /// **'Aim for 7–9 hours per night.'**
  String get onboardingHealthStep10Desc;

  /// No description provided for @onboardingHealthFieldHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get onboardingHealthFieldHours;

  /// No description provided for @onboardingHealthStep11Title.
  ///
  /// In en, this message translates to:
  /// **'Review & Build Engine'**
  String get onboardingHealthStep11Title;

  /// No description provided for @onboardingHealthStep11Desc.
  ///
  /// In en, this message translates to:
  /// **'Here are your calculated baseline values.'**
  String get onboardingHealthStep11Desc;

  /// No description provided for @onboardingHealthSummaryGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get onboardingHealthSummaryGoal;

  /// No description provided for @onboardingHealthSummaryTargetCalories.
  ///
  /// In en, this message translates to:
  /// **'Target Calories'**
  String get onboardingHealthSummaryTargetCalories;

  /// No description provided for @onboardingHealthSummaryProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get onboardingHealthSummaryProtein;

  /// No description provided for @onboardingHealthSummaryFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get onboardingHealthSummaryFat;

  /// No description provided for @onboardingHealthSummaryCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get onboardingHealthSummaryCarbs;

  /// No description provided for @onboardingHealthSubmitBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building...'**
  String get onboardingHealthSubmitBuilding;

  /// No description provided for @onboardingHealthSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Complete Setup'**
  String get onboardingHealthSubmitButton;

  /// No description provided for @onboardingWizardBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingWizardBack;

  /// No description provided for @onboardingFinanceAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance Setup'**
  String get onboardingFinanceAppBarTitle;

  /// No description provided for @onboardingFinanceSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingFinanceSkip;

  /// No description provided for @onboardingFinanceStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Income Type'**
  String get onboardingFinanceStep1Title;

  /// No description provided for @onboardingFinanceStep1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'How do you earn your primary income?'**
  String get onboardingFinanceStep1Subtitle;

  /// No description provided for @onboardingFinanceIncomeSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get onboardingFinanceIncomeSalary;

  /// No description provided for @onboardingFinanceIncomeSelfEmployed.
  ///
  /// In en, this message translates to:
  /// **'Self-employed'**
  String get onboardingFinanceIncomeSelfEmployed;

  /// No description provided for @onboardingFinanceIncomeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get onboardingFinanceIncomeMixed;

  /// No description provided for @onboardingFinancePayFreqLabel.
  ///
  /// In en, this message translates to:
  /// **'PAY FREQUENCY'**
  String get onboardingFinancePayFreqLabel;

  /// No description provided for @onboardingFinancePayWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get onboardingFinancePayWeekly;

  /// No description provided for @onboardingFinancePayBiweekly.
  ///
  /// In en, this message translates to:
  /// **'Bi-weekly'**
  String get onboardingFinancePayBiweekly;

  /// No description provided for @onboardingFinancePayMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get onboardingFinancePayMonthly;

  /// No description provided for @onboardingFinanceStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Monthly Figures'**
  String get onboardingFinanceStep2Title;

  /// No description provided for @onboardingFinanceStep2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your approximate monthly amounts.'**
  String get onboardingFinanceStep2Subtitle;

  /// No description provided for @onboardingFinanceFieldMonthlyIncome.
  ///
  /// In en, this message translates to:
  /// **'Monthly Income'**
  String get onboardingFinanceFieldMonthlyIncome;

  /// No description provided for @onboardingFinanceFieldMonthlyFixedExpense.
  ///
  /// In en, this message translates to:
  /// **'Monthly Fixed Expenses'**
  String get onboardingFinanceFieldMonthlyFixedExpense;

  /// No description provided for @onboardingFinanceDailyNetBudget.
  ///
  /// In en, this message translates to:
  /// **'Daily Net Budget'**
  String get onboardingFinanceDailyNetBudget;

  /// No description provided for @onboardingFinanceStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Obligations'**
  String get onboardingFinanceStep3Title;

  /// No description provided for @onboardingFinanceStep3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Do you have active debt or ongoing obligations?'**
  String get onboardingFinanceStep3Subtitle;

  /// No description provided for @onboardingFinanceDebtNo.
  ///
  /// In en, this message translates to:
  /// **'No Debt'**
  String get onboardingFinanceDebtNo;

  /// No description provided for @onboardingFinanceDebtYes.
  ///
  /// In en, this message translates to:
  /// **'Has Debt'**
  String get onboardingFinanceDebtYes;

  /// No description provided for @onboardingFinanceObligationLabel.
  ///
  /// In en, this message translates to:
  /// **'OBLIGATION LEVEL'**
  String get onboardingFinanceObligationLabel;

  /// No description provided for @onboardingFinanceLevelLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get onboardingFinanceLevelLow;

  /// No description provided for @onboardingFinanceLevelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get onboardingFinanceLevelMedium;

  /// No description provided for @onboardingFinanceLevelHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get onboardingFinanceLevelHigh;

  /// No description provided for @onboardingFinanceStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Risk Profile'**
  String get onboardingFinanceStep4Title;

  /// No description provided for @onboardingFinanceStep4Subtitle.
  ///
  /// In en, this message translates to:
  /// **'How comfortable are you with investment risk?'**
  String get onboardingFinanceStep4Subtitle;

  /// No description provided for @onboardingFinanceRiskConservative.
  ///
  /// In en, this message translates to:
  /// **'Conservative'**
  String get onboardingFinanceRiskConservative;

  /// No description provided for @onboardingFinanceRiskBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get onboardingFinanceRiskBalanced;

  /// No description provided for @onboardingFinanceRiskAggressive.
  ///
  /// In en, this message translates to:
  /// **'Aggressive'**
  String get onboardingFinanceRiskAggressive;

  /// No description provided for @onboardingFinanceHorizonLabel.
  ///
  /// In en, this message translates to:
  /// **'INVESTMENT HORIZON'**
  String get onboardingFinanceHorizonLabel;

  /// No description provided for @onboardingFinanceHorizonShort.
  ///
  /// In en, this message translates to:
  /// **'Short (< 2 years)'**
  String get onboardingFinanceHorizonShort;

  /// No description provided for @onboardingFinanceHorizonMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium (2–5 years)'**
  String get onboardingFinanceHorizonMedium;

  /// No description provided for @onboardingFinanceHorizonLong.
  ///
  /// In en, this message translates to:
  /// **'Long (5+ years)'**
  String get onboardingFinanceHorizonLong;

  /// No description provided for @onboardingFinanceStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get onboardingFinanceStep5Title;

  /// No description provided for @onboardingFinanceStep5Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your existing assets if you like. You can skip this step.'**
  String get onboardingFinanceStep5Subtitle;

  /// No description provided for @onboardingFinanceAddAsset.
  ///
  /// In en, this message translates to:
  /// **'Add Asset'**
  String get onboardingFinanceAddAsset;

  /// No description provided for @onboardingFinanceStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Savings Goals'**
  String get onboardingFinanceStep6Title;

  /// No description provided for @onboardingFinanceStep6Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Set your financial goals.'**
  String get onboardingFinanceStep6Subtitle;

  /// No description provided for @onboardingFinanceSavingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get onboardingFinanceSavingsRate;

  /// No description provided for @onboardingFinanceEmergencyFund.
  ///
  /// In en, this message translates to:
  /// **'Emergency Fund'**
  String get onboardingFinanceEmergencyFund;

  /// No description provided for @onboardingFinanceMonthlySavings.
  ///
  /// In en, this message translates to:
  /// **'Monthly Savings'**
  String get onboardingFinanceMonthlySavings;

  /// No description provided for @onboardingFinanceEmergencyFundTarget.
  ///
  /// In en, this message translates to:
  /// **'Emergency Fund Target'**
  String get onboardingFinanceEmergencyFundTarget;

  /// No description provided for @onboardingFinanceStep7Title.
  ///
  /// In en, this message translates to:
  /// **'Review & Create'**
  String get onboardingFinanceStep7Title;

  /// No description provided for @onboardingFinanceStep7Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Your finance environment is ready.'**
  String get onboardingFinanceStep7Subtitle;

  /// No description provided for @onboardingFinanceSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Finish Setup'**
  String get onboardingFinanceSubmitButton;

  /// No description provided for @onboardingFinanceSummaryIncomeType.
  ///
  /// In en, this message translates to:
  /// **'Income Type'**
  String get onboardingFinanceSummaryIncomeType;

  /// No description provided for @onboardingFinanceSummaryPayFreq.
  ///
  /// In en, this message translates to:
  /// **'Pay Frequency'**
  String get onboardingFinanceSummaryPayFreq;

  /// No description provided for @onboardingFinanceSummaryFixedExpense.
  ///
  /// In en, this message translates to:
  /// **'Fixed Expenses'**
  String get onboardingFinanceSummaryFixedExpense;

  /// No description provided for @onboardingFinanceSummaryRiskProfile.
  ///
  /// In en, this message translates to:
  /// **'Risk Profile'**
  String get onboardingFinanceSummaryRiskProfile;

  /// No description provided for @onboardingFinanceSummaryHorizon.
  ///
  /// In en, this message translates to:
  /// **'Horizon'**
  String get onboardingFinanceSummaryHorizon;

  /// No description provided for @onboardingFinanceSummaryAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get onboardingFinanceSummaryAssets;

  /// No description provided for @onboardingFinanceSummaryTargetSavings.
  ///
  /// In en, this message translates to:
  /// **'Target Savings'**
  String get onboardingFinanceSummaryTargetSavings;

  /// No description provided for @onboardingFinanceAddAssetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Asset'**
  String get onboardingFinanceAddAssetDialogTitle;

  /// No description provided for @onboardingFinanceAssetFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get onboardingFinanceAssetFieldType;

  /// No description provided for @onboardingFinanceAssetFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get onboardingFinanceAssetFieldName;

  /// No description provided for @onboardingFinanceDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get onboardingFinanceDialogCancel;

  /// No description provided for @onboardingFinanceDialogAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get onboardingFinanceDialogAdd;

  /// No description provided for @routinesTopBarTitle.
  ///
  /// In en, this message translates to:
  /// **'My Routines'**
  String get routinesTopBarTitle;

  /// No description provided for @routinesNewFab.
  ///
  /// In en, this message translates to:
  /// **'New routine'**
  String get routinesNewFab;

  /// No description provided for @routinesModuleAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get routinesModuleAll;

  /// No description provided for @routinesModuleHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get routinesModuleHealth;

  /// No description provided for @routinesModuleLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get routinesModuleLife;

  /// No description provided for @routinesModuleEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get routinesModuleEducation;

  /// No description provided for @routinesModuleFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get routinesModuleFinance;

  /// No description provided for @routinesActiveHeading.
  ///
  /// In en, this message translates to:
  /// **'Active routines'**
  String get routinesActiveHeading;

  /// No description provided for @routinesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search routines…'**
  String get routinesSearchHint;

  /// No description provided for @routinesNoFilterMatch.
  ///
  /// In en, this message translates to:
  /// **'No routines match the filters'**
  String get routinesNoFilterMatch;

  /// No description provided for @routinesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any routines yet'**
  String get routinesEmptyTitle;

  /// No description provided for @routinesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick one from the template library or build your own from scratch.'**
  String get routinesEmptySubtitle;

  /// No description provided for @routinesBrowseTemplates.
  ///
  /// In en, this message translates to:
  /// **'Browse templates'**
  String get routinesBrowseTemplates;

  /// No description provided for @routinesDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete routine?'**
  String get routinesDeleteDialogTitle;

  /// No description provided for @routinesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get routinesCancel;

  /// No description provided for @routinesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get routinesDelete;

  /// No description provided for @routinesGentleStreakTooltip.
  ///
  /// In en, this message translates to:
  /// **'Gentle streak: 1 skip allowed'**
  String get routinesGentleStreakTooltip;

  /// No description provided for @routinesCompleteTodayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Complete today'**
  String get routinesCompleteTodayTooltip;

  /// No description provided for @routinesDetailTopBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get routinesDetailTopBarTitle;

  /// No description provided for @routinesPillCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get routinesPillCritical;

  /// No description provided for @routinesPillGentleStreak.
  ///
  /// In en, this message translates to:
  /// **'Gentle streak'**
  String get routinesPillGentleStreak;

  /// No description provided for @routinesPillStrictStreak.
  ///
  /// In en, this message translates to:
  /// **'Strict streak'**
  String get routinesPillStrictStreak;

  /// No description provided for @routinesHeatmapSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'LAST 12 WEEKS'**
  String get routinesHeatmapSectionLabel;

  /// No description provided for @routinesConsistencySectionLabel.
  ///
  /// In en, this message translates to:
  /// **'CONSISTENCY · 7-DAY AVERAGE'**
  String get routinesConsistencySectionLabel;

  /// No description provided for @routinesEditButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get routinesEditButton;

  /// No description provided for @routinesCompleteTodayButton.
  ///
  /// In en, this message translates to:
  /// **'Complete today'**
  String get routinesCompleteTodayButton;

  /// No description provided for @routinesDeleteRoutineButton.
  ///
  /// In en, this message translates to:
  /// **'Delete routine'**
  String get routinesDeleteRoutineButton;

  /// No description provided for @routinesTemplateSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'TEMPLATE SOURCE'**
  String get routinesTemplateSourceLabel;

  /// No description provided for @routinesIdentityLabel.
  ///
  /// In en, this message translates to:
  /// **'IDENTITY · WHY'**
  String get routinesIdentityLabel;

  /// No description provided for @routinesNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'NOTES'**
  String get routinesNotesLabel;

  /// No description provided for @routinesConsistencyChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your consistency curve will appear here as you complete a few days.'**
  String get routinesConsistencyChartEmpty;

  /// No description provided for @routinesBuilderEditTopBar.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get routinesBuilderEditTopBar;

  /// No description provided for @routinesBuilderNewTopBar.
  ///
  /// In en, this message translates to:
  /// **'New Routine'**
  String get routinesBuilderNewTopBar;

  /// No description provided for @routinesBuilderEditHeading.
  ///
  /// In en, this message translates to:
  /// **'Edit routine'**
  String get routinesBuilderEditHeading;

  /// No description provided for @routinesBuilderNewHeading.
  ///
  /// In en, this message translates to:
  /// **'Routine from scratch'**
  String get routinesBuilderNewHeading;

  /// No description provided for @routinesBuilderEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update this routine\'s fields. Past completions are preserved.'**
  String get routinesBuilderEditSubtitle;

  /// No description provided for @routinesBuilderNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your own instead of a template. Everything on one screen.'**
  String get routinesBuilderNewSubtitle;

  /// No description provided for @routinesBuilderNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get routinesBuilderNameLabel;

  /// No description provided for @routinesBuilderNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10 min morning meditation'**
  String get routinesBuilderNameHint;

  /// No description provided for @routinesBuilderIdentityLabel.
  ///
  /// In en, this message translates to:
  /// **'Identity · Why (optional)'**
  String get routinesBuilderIdentityLabel;

  /// No description provided for @routinesBuilderIdentityHelp.
  ///
  /// In en, this message translates to:
  /// **'Who does this routine make you? Identity-based habits last longer.'**
  String get routinesBuilderIdentityHelp;

  /// No description provided for @routinesBuilderIdentityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. I want to be a healthy and disciplined person'**
  String get routinesBuilderIdentityHint;

  /// No description provided for @routinesBuilderTrackTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'How do you track it?'**
  String get routinesBuilderTrackTypeLabel;

  /// No description provided for @routinesKindCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get routinesKindCheckbox;

  /// No description provided for @routinesKindQuantity.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get routinesKindQuantity;

  /// No description provided for @routinesKindDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration (min)'**
  String get routinesKindDuration;

  /// No description provided for @routinesKindTargetByDate.
  ///
  /// In en, this message translates to:
  /// **'By date'**
  String get routinesKindTargetByDate;

  /// No description provided for @routinesKindAvoid.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get routinesKindAvoid;

  /// No description provided for @routinesHealthSourceSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get routinesHealthSourceSteps;

  /// No description provided for @routinesHealthSourceSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get routinesHealthSourceSleep;

  /// No description provided for @routinesHealthSourceWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get routinesHealthSourceWorkout;

  /// No description provided for @routinesModuleLifeChip.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get routinesModuleLifeChip;

  /// No description provided for @routinesWeekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get routinesWeekdayMon;

  /// No description provided for @routinesWeekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get routinesWeekdayTue;

  /// No description provided for @routinesWeekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get routinesWeekdayWed;

  /// No description provided for @routinesWeekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get routinesWeekdayThu;

  /// No description provided for @routinesWeekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get routinesWeekdayFri;

  /// No description provided for @routinesWeekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get routinesWeekdaySat;

  /// No description provided for @routinesWeekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get routinesWeekdaySun;

  /// No description provided for @routinesBuilderNotFoundSnack.
  ///
  /// In en, this message translates to:
  /// **'Routine not found'**
  String get routinesBuilderNotFoundSnack;

  /// No description provided for @routinesBuilderNameRequiredSnack.
  ///
  /// In en, this message translates to:
  /// **'The routine needs a name'**
  String get routinesBuilderNameRequiredSnack;

  /// No description provided for @routinesBuilderPickDaySnack.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day'**
  String get routinesBuilderPickDaySnack;

  /// No description provided for @routinesAvoidExplainer.
  ///
  /// In en, this message translates to:
  /// **'Quit routine: you avoid something you don\'t want to do (alcohol, screen, smoking…). Mark every clean day — your streak counts \"clean days\".'**
  String get routinesAvoidExplainer;

  /// No description provided for @routinesTargetHint3.
  ///
  /// In en, this message translates to:
  /// **'Target (e.g. 3)'**
  String get routinesTargetHint3;

  /// No description provided for @routinesUnitHintGlass.
  ///
  /// In en, this message translates to:
  /// **'Unit (e.g. glass)'**
  String get routinesUnitHintGlass;

  /// No description provided for @routinesDurationHint20.
  ///
  /// In en, this message translates to:
  /// **'Duration in minutes (e.g. 20)'**
  String get routinesDurationHint20;

  /// No description provided for @routinesTargetHint5.
  ///
  /// In en, this message translates to:
  /// **'Target (e.g. 5)'**
  String get routinesTargetHint5;

  /// No description provided for @routinesUnitHintKg.
  ///
  /// In en, this message translates to:
  /// **'Unit (e.g. kg)'**
  String get routinesUnitHintKg;

  /// No description provided for @routinesPickEndDate.
  ///
  /// In en, this message translates to:
  /// **'Pick end date'**
  String get routinesPickEndDate;

  /// No description provided for @routinesHealthAutoLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto-complete from Health (optional)'**
  String get routinesHealthAutoLabel;

  /// No description provided for @routinesHealthStepsExplainer.
  ///
  /// In en, this message translates to:
  /// **'Apple Health / Health Connect auto-marks this routine once your daily steps pass 7,000. Permission is requested on the device.'**
  String get routinesHealthStepsExplainer;

  /// No description provided for @routinesHealthSleepExplainer.
  ///
  /// In en, this message translates to:
  /// **'This routine completes automatically once your night\'s sleep passes 6 hours (360 min). Permission is requested on the device.'**
  String get routinesHealthSleepExplainer;

  /// No description provided for @routinesHealthWorkoutExplainer.
  ///
  /// In en, this message translates to:
  /// **'This routine completes automatically when there is a workout logged that day. Permission is requested on the device.'**
  String get routinesHealthWorkoutExplainer;

  /// No description provided for @routinesAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Which area?'**
  String get routinesAreaLabel;

  /// No description provided for @routinesFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get routinesFrequencyLabel;

  /// No description provided for @routinesFreqDailySegment.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get routinesFreqDailySegment;

  /// No description provided for @routinesFreqSpecificDaysSegment.
  ///
  /// In en, this message translates to:
  /// **'Specific days'**
  String get routinesFreqSpecificDaysSegment;

  /// No description provided for @routinesDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get routinesDescriptionLabel;

  /// No description provided for @routinesDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Every day right after waking up'**
  String get routinesDescriptionHint;

  /// No description provided for @routinesReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get routinesReminderLabel;

  /// No description provided for @routinesReminderNone.
  ///
  /// In en, this message translates to:
  /// **'No reminder (add one)'**
  String get routinesReminderNone;

  /// No description provided for @routinesReminderSuggestion.
  ///
  /// In en, this message translates to:
  /// **'You usually log around {time}'**
  String routinesReminderSuggestion(Object time);

  /// No description provided for @routinesReminderUseSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get routinesReminderUseSuggestion;

  /// No description provided for @routinesCriticalLabel.
  ///
  /// In en, this message translates to:
  /// **'Critical routine'**
  String get routinesCriticalLabel;

  /// No description provided for @routinesCriticalSub.
  ///
  /// In en, this message translates to:
  /// **'Skipping this routine gives the day a \"half-done\" score'**
  String get routinesCriticalSub;

  /// No description provided for @routinesGentleStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Gentle streak'**
  String get routinesGentleStreakLabel;

  /// No description provided for @routinesGentleStreakSub.
  ///
  /// In en, this message translates to:
  /// **'On: 1 skip allowed. Off: strict — a single miss resets the streak.'**
  String get routinesGentleStreakSub;

  /// No description provided for @routinesSaveChangesButton.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get routinesSaveChangesButton;

  /// No description provided for @routinesSaveRoutineButton.
  ///
  /// In en, this message translates to:
  /// **'Save Routine'**
  String get routinesSaveRoutineButton;

  /// No description provided for @routinesInsightsTopBar.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get routinesInsightsTopBar;

  /// No description provided for @routinesInsightsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No routines yet. Your insights will appear here as you add and complete a few routines.'**
  String get routinesInsightsEmpty;

  /// No description provided for @routinesInsightsHeading.
  ///
  /// In en, this message translates to:
  /// **'Routine Insights'**
  String get routinesInsightsHeading;

  /// No description provided for @routinesStatActive.
  ///
  /// In en, this message translates to:
  /// **'Active routines'**
  String get routinesStatActive;

  /// No description provided for @routinesStatTotalCompletions.
  ///
  /// In en, this message translates to:
  /// **'Total completions'**
  String get routinesStatTotalCompletions;

  /// No description provided for @routinesStatLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get routinesStatLast30;

  /// No description provided for @routinesStatConsistency.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get routinesStatConsistency;

  /// No description provided for @routinesInsightMostConsistent.
  ///
  /// In en, this message translates to:
  /// **'Most consistent'**
  String get routinesInsightMostConsistent;

  /// No description provided for @routinesInsightStrongestWeekday.
  ///
  /// In en, this message translates to:
  /// **'Your strongest day'**
  String get routinesInsightStrongestWeekday;

  /// No description provided for @routinesModuleBreakdownLabel.
  ///
  /// In en, this message translates to:
  /// **'MODULE BREAKDOWN'**
  String get routinesModuleBreakdownLabel;

  /// No description provided for @routinesHealthSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'HEALTH'**
  String get routinesHealthSectionLabel;

  /// No description provided for @routinesHealthSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Reads step, sleep, and workout data from Apple Health / Health Connect and auto-completes matching routines. Permission is requested on the device.'**
  String get routinesHealthSyncDescription;

  /// No description provided for @routinesHealthSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read health data — permission required on the device.'**
  String get routinesHealthSyncFailed;

  /// No description provided for @routinesHealthSyncNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching health data found to complete.'**
  String get routinesHealthSyncNoMatch;

  /// No description provided for @routinesHealthSyncBusy.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get routinesHealthSyncBusy;

  /// No description provided for @routinesHealthSyncButton.
  ///
  /// In en, this message translates to:
  /// **'Sync with health data'**
  String get routinesHealthSyncButton;

  /// No description provided for @routinesValueCheckInEnterValue.
  ///
  /// In en, this message translates to:
  /// **'Enter today\'s value'**
  String get routinesValueCheckInEnterValue;

  /// No description provided for @routinesValueCheckInValueHint.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get routinesValueCheckInValueHint;

  /// No description provided for @routinesValueCheckInNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get routinesValueCheckInNoteHint;

  /// No description provided for @routinesValueCheckInInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get routinesValueCheckInInvalidNumber;

  /// No description provided for @routinesValueCheckInCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get routinesValueCheckInCancel;

  /// No description provided for @routinesSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get routinesSaveButton;

  /// No description provided for @routinesTodaySectionLabel.
  ///
  /// In en, this message translates to:
  /// **'MY ROUTINES'**
  String get routinesTodaySectionLabel;

  /// No description provided for @routinesTodaySeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get routinesTodaySeeAll;

  /// No description provided for @routinesTodayEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any routines yet'**
  String get routinesTodayEmptyTitle;

  /// No description provided for @routinesTodayEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick one from the template library or create your own routine'**
  String get routinesTodayEmptySubtitle;

  /// No description provided for @routinesTodayGentleStreakTooltip.
  ///
  /// In en, this message translates to:
  /// **'Gentle streak'**
  String get routinesTodayGentleStreakTooltip;

  /// No description provided for @routinesTodayCompleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get routinesTodayCompleteTooltip;

  /// No description provided for @routinesMonthJan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get routinesMonthJan;

  /// No description provided for @routinesMonthFeb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get routinesMonthFeb;

  /// No description provided for @routinesMonthMar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get routinesMonthMar;

  /// No description provided for @routinesMonthApr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get routinesMonthApr;

  /// No description provided for @routinesMonthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get routinesMonthMay;

  /// No description provided for @routinesMonthJun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get routinesMonthJun;

  /// No description provided for @routinesMonthJul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get routinesMonthJul;

  /// No description provided for @routinesMonthAug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get routinesMonthAug;

  /// No description provided for @routinesMonthSep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get routinesMonthSep;

  /// No description provided for @routinesMonthOct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get routinesMonthOct;

  /// No description provided for @routinesMonthNov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get routinesMonthNov;

  /// No description provided for @routinesMonthDec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get routinesMonthDec;

  /// No description provided for @settingsTopBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTopBarTitle;

  /// No description provided for @settingsHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Me.'**
  String get settingsHeroTitle;

  /// No description provided for @settingsSectionProfile.
  ///
  /// In en, this message translates to:
  /// **'PROFILE'**
  String get settingsSectionProfile;

  /// No description provided for @settingsRowIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Your identity'**
  String get settingsRowIdentityTitle;

  /// No description provided for @settingsRowIdentitySub.
  ///
  /// In en, this message translates to:
  /// **'Biometrics, goals, sleep window'**
  String get settingsRowIdentitySub;

  /// No description provided for @settingsRowArchivedCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Archived categories'**
  String get settingsRowArchivedCategoriesTitle;

  /// No description provided for @settingsRowArchivedCategoriesSub.
  ///
  /// In en, this message translates to:
  /// **'See and restore what you archived'**
  String get settingsRowArchivedCategoriesSub;

  /// No description provided for @settingsRowMentorPersonaTitle.
  ///
  /// In en, this message translates to:
  /// **'Mentor Persona'**
  String get settingsRowMentorPersonaTitle;

  /// No description provided for @settingsRowMentorPersonaSub.
  ///
  /// In en, this message translates to:
  /// **'Choose the AI coaching tone'**
  String get settingsRowMentorPersonaSub;

  /// No description provided for @settingsRowAiMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Memory'**
  String get settingsRowAiMemoryTitle;

  /// No description provided for @settingsRowAiMemorySub.
  ///
  /// In en, this message translates to:
  /// **'Facts the AI remembers about you'**
  String get settingsRowAiMemorySub;

  /// No description provided for @settingsRowRoutinesTitle.
  ///
  /// In en, this message translates to:
  /// **'My routines'**
  String get settingsRowRoutinesTitle;

  /// No description provided for @settingsRowRoutinesSub.
  ///
  /// In en, this message translates to:
  /// **'View, complete and edit active routines'**
  String get settingsRowRoutinesSub;

  /// No description provided for @settingsRowInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get settingsRowInsightsTitle;

  /// No description provided for @settingsRowInsightsSub.
  ///
  /// In en, this message translates to:
  /// **'Consistency, most stable routine, module breakdown'**
  String get settingsRowInsightsSub;

  /// No description provided for @settingsRowBrainSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Brain Setup'**
  String get settingsRowBrainSetupTitle;

  /// No description provided for @settingsRowBrainSetupSub.
  ///
  /// In en, this message translates to:
  /// **'Seed the brain with your health profile + current/dream self + goals'**
  String get settingsRowBrainSetupSub;

  /// No description provided for @settingsRowBrainInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Brain Insights'**
  String get settingsRowBrainInsightsTitle;

  /// No description provided for @settingsRowBrainInsightsSub.
  ///
  /// In en, this message translates to:
  /// **'Cross-domain patterns + ask the brain personal questions'**
  String get settingsRowBrainInsightsSub;

  /// No description provided for @settingsRowZReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Z-Report (Daily)'**
  String get settingsRowZReportTitle;

  /// No description provided for @settingsRowZReportSub.
  ///
  /// In en, this message translates to:
  /// **'Log your day into the brain each evening by voice or text'**
  String get settingsRowZReportSub;

  /// No description provided for @settingsRowBrainSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Brain Settings'**
  String get settingsRowBrainSettingsTitle;

  /// No description provided for @settingsRowBrainSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Privacy + reset the brain'**
  String get settingsRowBrainSettingsSub;

  /// No description provided for @settingsRowProgramsTitle.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get settingsRowProgramsTitle;

  /// No description provided for @settingsRowProgramsSub.
  ///
  /// In en, this message translates to:
  /// **'Multi-day programs — 21-day morning reset, etc.'**
  String get settingsRowProgramsSub;

  /// No description provided for @settingsSectionFinance.
  ///
  /// In en, this message translates to:
  /// **'FINANCE'**
  String get settingsSectionFinance;

  /// No description provided for @settingsRowCategoryRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic category rules'**
  String get settingsRowCategoryRulesTitle;

  /// No description provided for @settingsRowCategoryRulesSub.
  ///
  /// In en, this message translates to:
  /// **'Merchant → category assignment'**
  String get settingsRowCategoryRulesSub;

  /// No description provided for @settingsRowSubscriptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get settingsRowSubscriptionsTitle;

  /// No description provided for @settingsRowSubscriptionsSub.
  ///
  /// In en, this message translates to:
  /// **'Track active + unused subscriptions'**
  String get settingsRowSubscriptionsSub;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get settingsSectionAccount;

  /// No description provided for @settingsRowSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in / Sign up'**
  String get settingsRowSignInTitle;

  /// No description provided for @settingsRowSignInSub.
  ///
  /// In en, this message translates to:
  /// **'For cloud sync'**
  String get settingsRowSignInSub;

  /// No description provided for @settingsRowSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsRowSignOutTitle;

  /// No description provided for @settingsRowSignOutSub.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync stops on this device'**
  String get settingsRowSignOutSub;

  /// No description provided for @settingsSignOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get settingsSignOutDialogTitle;

  /// No description provided for @settingsSignOutDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Your local data stays on this device. Cloud sync pauses until you sign in again.'**
  String get settingsSignOutDialogBody;

  /// No description provided for @settingsSignedOutSnack.
  ///
  /// In en, this message translates to:
  /// **'Signed out.'**
  String get settingsSignedOutSnack;

  /// No description provided for @settingsSignedOutRemoteUnconfirmedSnack.
  ///
  /// In en, this message translates to:
  /// **'Signed out on this device. We couldn\'t confirm server session revocation.'**
  String get settingsSignedOutRemoteUnconfirmedSnack;

  /// No description provided for @settingsSignOutProviderBlockedSnack.
  ///
  /// In en, this message translates to:
  /// **'Provider credentials could not be removed. Try signing out again.'**
  String get settingsSignOutProviderBlockedSnack;

  /// No description provided for @settingsRowPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans / Upgrade'**
  String get settingsRowPlansTitle;

  /// No description provided for @settingsRowPlansSub.
  ///
  /// In en, this message translates to:
  /// **'Free / Premium — store options'**
  String get settingsRowPlansSub;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'DATA'**
  String get settingsSectionData;

  /// No description provided for @settingsRowCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get settingsRowCategoriesTitle;

  /// No description provided for @settingsRowCategoriesSub.
  ///
  /// In en, this message translates to:
  /// **'Active + archived tracking categories'**
  String get settingsRowCategoriesSub;

  /// No description provided for @settingsRowTrackersTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom measurements'**
  String get settingsRowTrackersTitle;

  /// No description provided for @settingsRowTrackersSub.
  ///
  /// In en, this message translates to:
  /// **'Track anything with your own daily metrics'**
  String get settingsRowTrackersSub;

  /// No description provided for @settingsRowTemplateLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Template library'**
  String get settingsRowTemplateLibraryTitle;

  /// No description provided for @settingsRowTemplateLibrarySub.
  ///
  /// In en, this message translates to:
  /// **'60+ ready-made plans · training, nutrition, finance, habits'**
  String get settingsRowTemplateLibrarySub;

  /// No description provided for @settingsRowSyncNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get settingsRowSyncNowTitle;

  /// No description provided for @settingsRowSyncNowSub.
  ///
  /// In en, this message translates to:
  /// **'Manual sync with the cloud'**
  String get settingsRowSyncNowSub;

  /// No description provided for @settingsSyncStartedSnack.
  ///
  /// In en, this message translates to:
  /// **'Sync started.'**
  String get settingsSyncStartedSnack;

  /// No description provided for @settingsSyncDoneSnack.
  ///
  /// In en, this message translates to:
  /// **'Sync complete — your data is up to date.'**
  String get settingsSyncDoneSnack;

  /// No description provided for @settingsSyncHeldSub.
  ///
  /// In en, this message translates to:
  /// **'Some records are on hold — tap to review'**
  String get settingsSyncHeldSub;

  /// No description provided for @settingsSyncHeldDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Records on hold'**
  String get settingsSyncHeldDialogTitle;

  /// No description provided for @settingsSyncHeldDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This device was offline for over 30 days, so some records that are no longer on the server were not uploaded — another device may have deleted them. Re-sync saves a backup on this device first, then loads the full state from the server (the server wins and deleted records stay deleted), and sends your unsent changes again. Changes to records deleted elsewhere are discarded.'**
  String get settingsSyncHeldDialogBody;

  /// No description provided for @settingsSyncResyncAction.
  ///
  /// In en, this message translates to:
  /// **'Re-sync'**
  String get settingsSyncResyncAction;

  /// No description provided for @settingsSyncResyncDone.
  ///
  /// In en, this message translates to:
  /// **'Re-sync complete: {requeued} changes sent again, {discarded} discarded because the record was deleted elsewhere. A backup stays on this device.'**
  String settingsSyncResyncDone(Object discarded, Object requeued);

  /// No description provided for @syncBackupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync backups'**
  String get syncBackupsTitle;

  /// No description provided for @syncBackupsIntro.
  ///
  /// In en, this message translates to:
  /// **'Before each re-sync, unsent changes and held records are saved on this device. Restoring writes them back and sends them again; the backup stays.'**
  String get syncBackupsIntro;

  /// No description provided for @syncBackupsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No backups yet. One appears here the first time you re-sync.'**
  String get syncBackupsEmpty;

  /// No description provided for @syncBackupsRunTitle.
  ///
  /// In en, this message translates to:
  /// **'{when} · {count} records'**
  String syncBackupsRunTitle(Object count, Object when);

  /// No description provided for @syncBackupsMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String syncBackupsMore(Object count);

  /// No description provided for @syncBackupsRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get syncBackupsRestoreAction;

  /// No description provided for @syncBackupsRestored.
  ///
  /// In en, this message translates to:
  /// **'{restored} records restored, {skipped} skipped (deleted for good or missing their measurement).'**
  String syncBackupsRestored(Object restored, Object skipped);

  /// No description provided for @syncBackupsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Restoring overwrites the current version of these records on this device and, after sync, on your other devices. Continue?'**
  String get syncBackupsConfirmBody;

  /// No description provided for @settingsSyncBackupsRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync backups'**
  String get settingsSyncBackupsRowTitle;

  /// No description provided for @settingsSyncBackupsRowSub.
  ///
  /// In en, this message translates to:
  /// **'Records saved before re-syncing'**
  String get settingsSyncBackupsRowSub;

  /// No description provided for @settingsSyncQuotaSnack.
  ///
  /// In en, this message translates to:
  /// **'Cloud storage is full, so sync is paused. Your data is safe on this device. Try again later.'**
  String get settingsSyncQuotaSnack;

  /// No description provided for @settingsSyncQuotaRowSub.
  ///
  /// In en, this message translates to:
  /// **'Cloud storage full — sync paused'**
  String get settingsSyncQuotaRowSub;

  /// No description provided for @settingsSyncPausedSub.
  ///
  /// In en, this message translates to:
  /// **'Sync is paused on our side. Your data is safe on this device'**
  String get settingsSyncPausedSub;

  /// No description provided for @settingsSyncPausedSnack.
  ///
  /// In en, this message translates to:
  /// **'Sync is paused on our side for a while. Your data is safe on this device and nothing was lost. It will continue by itself later.'**
  String get settingsSyncPausedSnack;

  /// No description provided for @settingsRowExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get settingsRowExportTitle;

  /// No description provided for @settingsRowExportSub.
  ///
  /// In en, this message translates to:
  /// **'Download JSON / CSV'**
  String get settingsRowExportSub;

  /// No description provided for @settingsRowDoctorReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor report (PDF)'**
  String get settingsRowDoctorReportTitle;

  /// No description provided for @settingsRowDoctorReportSub.
  ///
  /// In en, this message translates to:
  /// **'Share a clean summary of your health data'**
  String get settingsRowDoctorReportSub;

  /// No description provided for @doctorReportPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Report period'**
  String get doctorReportPeriodTitle;

  /// No description provided for @doctorReportPeriod7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get doctorReportPeriod7;

  /// No description provided for @doctorReportPeriod30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get doctorReportPeriod30;

  /// No description provided for @doctorReportPeriod90.
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get doctorReportPeriod90;

  /// No description provided for @doctorReportNote.
  ///
  /// In en, this message translates to:
  /// **'The PDF is generated in English for easy sharing with clinicians. Nothing leaves your device unless you choose to share it.'**
  String get doctorReportNote;

  /// No description provided for @doctorReportGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate & share'**
  String get doctorReportGenerate;

  /// No description provided for @settingsRowBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsRowBackupTitle;

  /// No description provided for @settingsRowBackupSub.
  ///
  /// In en, this message translates to:
  /// **'Local partial backup'**
  String get settingsRowBackupSub;

  /// No description provided for @settingsRowArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get settingsRowArchiveTitle;

  /// No description provided for @settingsRowArchiveSub.
  ///
  /// In en, this message translates to:
  /// **'All monthly reports'**
  String get settingsRowArchiveSub;

  /// No description provided for @settingsSectionDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'DIAGNOSTICS'**
  String get settingsSectionDiagnostics;

  /// No description provided for @settingsRowDiagnosticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get settingsRowDiagnosticsTitle;

  /// No description provided for @settingsRowDiagnosticsSub.
  ///
  /// In en, this message translates to:
  /// **'App health logs, crash reports'**
  String get settingsRowDiagnosticsSub;

  /// No description provided for @settingsRowHealthLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Health logs'**
  String get settingsRowHealthLogsTitle;

  /// No description provided for @settingsRowHealthLogsSub.
  ///
  /// In en, this message translates to:
  /// **'Detailed app health journal'**
  String get settingsRowHealthLogsSub;

  /// No description provided for @settingsRowPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsRowPrivacyTitle;

  /// No description provided for @settingsRowPrivacySub.
  ///
  /// In en, this message translates to:
  /// **'Data controls and optional crash reports'**
  String get settingsRowPrivacySub;

  /// No description provided for @settingsRowPrivacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsRowPrivacyPolicyTitle;

  /// No description provided for @settingsRowPrivacyPolicySub.
  ///
  /// In en, this message translates to:
  /// **'Data usage, GDPR, KVKK'**
  String get settingsRowPrivacyPolicySub;

  /// No description provided for @settingsRowTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsRowTermsTitle;

  /// No description provided for @settingsRowTermsSub.
  ///
  /// In en, this message translates to:
  /// **'Terms of service, subscription rules'**
  String get settingsRowTermsSub;

  /// No description provided for @settingsSectionAccountActions.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT ACTIONS'**
  String get settingsSectionAccountActions;

  /// No description provided for @settingsRowDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete my account'**
  String get settingsRowDeleteAccountTitle;

  /// No description provided for @settingsRowDeleteAccountSub.
  ///
  /// In en, this message translates to:
  /// **'Requests online deletion and erases this account\'s data on this device.'**
  String get settingsRowDeleteAccountSub;

  /// No description provided for @settingsAppFooter.
  ///
  /// In en, this message translates to:
  /// **'LifeOS · Offline-first personal life operating system.'**
  String get settingsAppFooter;

  /// No description provided for @settingsDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteDialogTitle;

  /// No description provided for @settingsDeleteConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get settingsDeleteConfirmWord;

  /// No description provided for @settingsDeleteDialogIntro.
  ///
  /// In en, this message translates to:
  /// **'If you delete your account, this happens:'**
  String get settingsDeleteDialogIntro;

  /// No description provided for @settingsDeleteDialogBulletData.
  ///
  /// In en, this message translates to:
  /// **'• The app requests deletion of your online account and synced records on our server. Only after the server confirms the deletion does it erase this account\'s data on this device; the guest area and other accounts on this phone stay. If nobody else has data on the phone, everything on it is erased and the app restarts from setup. If the app cannot check this, it erases only this account\'s data. Files from older app versions that belong to no account stay as long as someone else uses the phone. If the deletion fails or cannot be confirmed, no record on this device is erased (keys you entered yourself for outside data services are removed first); you will see what is still there and can try again.'**
  String get settingsDeleteDialogBulletData;

  /// No description provided for @settingsDeleteDialogBulletSubscription.
  ///
  /// In en, this message translates to:
  /// **'• If you have an active subscription, you must also cancel it separately in the App Store/Play.'**
  String get settingsDeleteDialogBulletSubscription;

  /// No description provided for @settingsDeleteDialogBulletIrreversible.
  ///
  /// In en, this message translates to:
  /// **'• This action cannot be undone.'**
  String get settingsDeleteDialogBulletIrreversible;

  /// No description provided for @settingsDeleteConfirmPrompt.
  ///
  /// In en, this message translates to:
  /// **'To confirm, type \"DELETE\" below:'**
  String get settingsDeleteConfirmPrompt;

  /// No description provided for @settingsCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancelButton;

  /// No description provided for @settingsDeleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get settingsDeleteAccountButton;

  /// No description provided for @settingsRemoteDeletionUnconfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Online account deletion not confirmed'**
  String get settingsRemoteDeletionUnconfirmedTitle;

  /// No description provided for @settingsRemoteDeletionUnconfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'The data on this device has been cleared. We couldn’t confirm deletion of your online account and cloud data; they may still exist. Sign in again to request deletion, or contact support using the details in the privacy policy.'**
  String get settingsRemoteDeletionUnconfirmedBody;

  /// No description provided for @settingsAccountDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted. Signing out...'**
  String get settingsAccountDeletedSnack;

  /// No description provided for @settingsAccountDeleteFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account: {error}'**
  String settingsAccountDeleteFailedSnack(Object error);

  /// No description provided for @settingsDialogDismissButton.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get settingsDialogDismissButton;

  /// No description provided for @settingsDialogConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get settingsDialogConfirmButton;

  /// No description provided for @settingsDomainFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get settingsDomainFinance;

  /// No description provided for @settingsDomainLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get settingsDomainLife;

  /// No description provided for @settingsDomainHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get settingsDomainHealth;

  /// No description provided for @settingsDomainVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get settingsDomainVehicle;

  /// No description provided for @settingsDomainCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get settingsDomainCalendar;

  /// No description provided for @settingsDomainEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get settingsDomainEducation;

  /// No description provided for @settingsMemoryHero.
  ///
  /// In en, this message translates to:
  /// **'What the AI remembers.'**
  String get settingsMemoryHero;

  /// No description provided for @settingsMemoryFactsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} FACTS SAVED'**
  String settingsMemoryFactsCount(Object count);

  /// No description provided for @settingsMemoryComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Add a new fact...'**
  String get settingsMemoryComposerHint;

  /// No description provided for @settingsMemorySaveUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t confirm the save. We haven’t cleared your input.'**
  String get settingsMemorySaveUnconfirmed;

  /// No description provided for @settingsMemoryDeleteUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t confirm the deletion.'**
  String get settingsMemoryDeleteUnconfirmed;

  /// No description provided for @settingsMemoryAddPreviewNoAi.
  ///
  /// In en, this message translates to:
  /// **'I will save this as you wrote it, without a category.'**
  String get settingsMemoryAddPreviewNoAi;

  /// No description provided for @settingsMemoryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All · {count}'**
  String settingsMemoryFilterAll(Object count);

  /// No description provided for @settingsMemoryFilterHealth.
  ///
  /// In en, this message translates to:
  /// **'Health · {count}'**
  String settingsMemoryFilterHealth(Object count);

  /// No description provided for @settingsMemoryFilterFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance · {count}'**
  String settingsMemoryFilterFinance(Object count);

  /// No description provided for @settingsMemoryFilterEducation.
  ///
  /// In en, this message translates to:
  /// **'Education · {count}'**
  String settingsMemoryFilterEducation(Object count);

  /// No description provided for @settingsMemoryFilterLife.
  ///
  /// In en, this message translates to:
  /// **'Life · {count}'**
  String settingsMemoryFilterLife(Object count);

  /// No description provided for @settingsMemoryFilterVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle · {count}'**
  String settingsMemoryFilterVehicle(Object count);

  /// No description provided for @settingsMemoryFooter.
  ///
  /// In en, this message translates to:
  /// **'These are your saved notes. You can add or remove them here.'**
  String get settingsMemoryFooter;

  /// No description provided for @settingsMemoryCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'What memory may learn'**
  String get settingsMemoryCategoriesTitle;

  /// No description provided for @settingsMemoryCategoriesSub.
  ///
  /// In en, this message translates to:
  /// **'Learned from your confirmed records. Turning a category off removes what was learned from it.'**
  String get settingsMemoryCategoriesSub;

  /// No description provided for @settingsMemoryCategoryRelationships.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get settingsMemoryCategoryRelationships;

  /// Switch on the memory screen: off means memory learns nothing new from records; stored facts stay.
  ///
  /// In en, this message translates to:
  /// **'Learn from my records'**
  String get settingsMemoryLearning;

  /// Under a sensitive memory category the person has not answered yet.
  ///
  /// In en, this message translates to:
  /// **'Not answered yet: nothing is learned from it until you turn it on.'**
  String get settingsMemoryCategoryUnanswered;

  /// No description provided for @settingsMemoryReset.
  ///
  /// In en, this message translates to:
  /// **'Reset memory'**
  String get settingsMemoryReset;

  /// No description provided for @settingsMemoryResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Forget everything memory has stored? Learned patterns won\'t come back on their own.'**
  String get settingsMemoryResetConfirm;

  /// No description provided for @settingsMemoryDerivedMeta.
  ///
  /// In en, this message translates to:
  /// **'Learned from your records · removed if those records are deleted'**
  String get settingsMemoryDerivedMeta;

  /// No description provided for @mentorNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your mentor'**
  String get mentorNoticeTitle;

  /// No description provided for @mentorNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'There is an observation from your records. Open the app and look under “Insights”.'**
  String get mentorNoticeBody;

  /// No description provided for @settingsMentorNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Mentor notice'**
  String get settingsMentorNoticeTitle;

  /// No description provided for @settingsMentorNoticeSub.
  ///
  /// In en, this message translates to:
  /// **'A short note when there is an observation from your confirmed records. You read the observation and its source in the app. Nothing is sent when there is nothing to base it on. If you chose “Daily” and have a routine reminder, it arrives inside that reminder instead of separately.'**
  String get settingsMentorNoticeSub;

  /// No description provided for @settingsMentorNoticeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get settingsMentorNoticeDaily;

  /// No description provided for @settingsMentorNoticeWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get settingsMentorNoticeWeekly;

  /// No description provided for @settingsMentorNoticeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsMentorNoticeOff;

  /// No description provided for @mentorAskSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'ASK YOUR RECORDS'**
  String get mentorAskSectionLabel;

  /// No description provided for @mentorAskHelper.
  ///
  /// In en, this message translates to:
  /// **'Answers come only from records you confirmed, with the source below. Works offline.'**
  String get mentorAskHelper;

  /// No description provided for @mentorAskHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. how is my sleep going?'**
  String get mentorAskHint;

  /// No description provided for @mentorAskButton.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get mentorAskButton;

  /// No description provided for @mentorAnswerMetric.
  ///
  /// In en, this message translates to:
  /// **'{label}: {recent} on average over the last 7 days ({recentDays} days), {baseline} over the 30 days before ({baselineDays} days).'**
  String mentorAnswerMetric(
    String label,
    String recent,
    int recentDays,
    String baseline,
    int baselineDays,
  );

  /// No description provided for @mentorAnswerMetricRecentOnly.
  ///
  /// In en, this message translates to:
  /// **'{label}: {recent} on average over the last 7 days ({recentDays} days); nothing earlier to compare.'**
  String mentorAnswerMetricRecentOnly(
    String label,
    String recent,
    int recentDays,
  );

  /// No description provided for @mentorAnswerMetricBaselineOnly.
  ///
  /// In en, this message translates to:
  /// **'{label}: no entries in the last 7 days; {baseline} on average over the 30 days before ({baselineDays} days).'**
  String mentorAnswerMetricBaselineOnly(
    String label,
    String baseline,
    int baselineDays,
  );

  /// No description provided for @mentorAnswerMetricStale.
  ///
  /// In en, this message translates to:
  /// **'{label}: no entries in the last 37 days.'**
  String mentorAnswerMetricStale(String label);

  /// No description provided for @mentorAnswerSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {days} days of your records. A pattern is not a cause.'**
  String mentorAnswerSource(int days);

  /// No description provided for @mentorAnswerNotUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t link this question to your records. You have records for: {list}.'**
  String mentorAnswerNotUnderstood(String list);

  /// No description provided for @mentorAnswerNoRecords.
  ///
  /// In en, this message translates to:
  /// **'There are no records yet to answer from.'**
  String get mentorAnswerNoRecords;

  /// No description provided for @peopleSuggestLabel.
  ///
  /// In en, this message translates to:
  /// **'Link to a person card (optional)'**
  String get peopleSuggestLabel;

  /// No description provided for @peopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get peopleTitle;

  /// No description provided for @peopleSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Person cards, only on this device'**
  String get peopleSettingsSub;

  /// No description provided for @peopleIntro.
  ///
  /// In en, this message translates to:
  /// **'When you write about someone, you can link them to a card on the confirm screen. Cards stay on this device and are never sent.'**
  String get peopleIntro;

  /// No description provided for @peopleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No person cards yet.'**
  String get peopleEmpty;

  /// No description provided for @peopleOff.
  ///
  /// In en, this message translates to:
  /// **'Relationships are turned off in memory settings, so person cards are hidden and no names are suggested.'**
  String get peopleOff;

  /// No description provided for @peopleMentionCount.
  ///
  /// In en, this message translates to:
  /// **'Mentions: {count}'**
  String peopleMentionCount(int count);

  /// No description provided for @peopleLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last: {date}'**
  String peopleLastSeen(String date);

  /// No description provided for @peopleDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this card?'**
  String get peopleDeleteTitle;

  /// No description provided for @peopleDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The card and its links are removed. Your notes stay.'**
  String get peopleDeleteBody;

  /// No description provided for @onThisDayTitle.
  ///
  /// In en, this message translates to:
  /// **'ONE YEAR AGO TODAY · {date}'**
  String onThisDayTitle(String date);

  /// No description provided for @onThisDaySource.
  ///
  /// In en, this message translates to:
  /// **'Source: your confirmed records from that day.'**
  String get onThisDaySource;

  /// No description provided for @onThisDayShowFeelings.
  ///
  /// In en, this message translates to:
  /// **'Show how I felt that day'**
  String get onThisDayShowFeelings;

  /// No description provided for @memoryAddedLine.
  ///
  /// In en, this message translates to:
  /// **'Added to memory: {sentence}'**
  String memoryAddedLine(String sentence);

  /// No description provided for @memoryAddedUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get memoryAddedUndo;

  /// No description provided for @memoryProposalLine.
  ///
  /// In en, this message translates to:
  /// **'Keep in memory? {sentence}'**
  String memoryProposalLine(String sentence);

  /// No description provided for @memoryProposalKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get memoryProposalKeep;

  /// No description provided for @memoryProposalNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get memoryProposalNo;

  /// No description provided for @memoryFactPending.
  ///
  /// In en, this message translates to:
  /// **'Offered, not in memory until you keep it'**
  String get memoryFactPending;

  /// No description provided for @memoryFactUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The numbers no longer carry this · not used'**
  String get memoryFactUnsupported;

  /// No description provided for @memoryFactKept.
  ///
  /// In en, this message translates to:
  /// **'Learned from your records · in memory, you can erase it here'**
  String get memoryFactKept;

  /// Chat answer to 'what do you know about me' when memory holds nothing.
  ///
  /// In en, this message translates to:
  /// **'I have not learned anything about you yet.'**
  String get memoryChatKnowsNothing;

  /// Chat answer heading before the list of facts memory holds.
  ///
  /// In en, this message translates to:
  /// **'What I know about you:'**
  String get memoryChatKnows;

  /// Dialog before one memory fact is forgotten from the chat.
  ///
  /// In en, this message translates to:
  /// **'Forget this? “{fact}”'**
  String memoryChatForgetAsk(String fact);

  /// Dialog before one memory fact gets new words from the chat.
  ///
  /// In en, this message translates to:
  /// **'Change “{fact}” to “{words}”?'**
  String memoryChatCorrectAsk(String fact, String words);

  /// Dialog title: several memory facts fit the words of the chat.
  ///
  /// In en, this message translates to:
  /// **'Several things fit. Which one do you mean?'**
  String get memoryChatChoose;

  /// Chat answer after a memory change was written.
  ///
  /// In en, this message translates to:
  /// **'Done. The memory screen shows the change.'**
  String get memoryChatDone;

  /// Chat answer: no memory fact fits the words.
  ///
  /// In en, this message translates to:
  /// **'Nothing I know fits these words. Nothing changed.'**
  String get memoryChatNotFound;

  /// Chat answer: the memory change was not written.
  ///
  /// In en, this message translates to:
  /// **'That could not be saved. Nothing changed.'**
  String get memoryChatFailed;

  /// Chat answer after the person said no or closed the dialog.
  ///
  /// In en, this message translates to:
  /// **'All right, nothing changed.'**
  String get memoryChatUnchanged;

  /// Button: forget the memory fact.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get memoryChatForget;

  /// Button: change the memory fact.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get memoryChatChange;

  /// No description provided for @settingsMentorSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Select a style'**
  String get settingsMentorSaveButton;

  /// No description provided for @settingsMentorSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'MENTOR PERSONA'**
  String get settingsMentorSectionLabel;

  /// No description provided for @settingsMentorIntroQuote.
  ///
  /// In en, this message translates to:
  /// **'Choose a tone. The examples below show each style.'**
  String get settingsMentorIntroQuote;

  /// No description provided for @settingsMentorPersonaCalmName.
  ///
  /// In en, this message translates to:
  /// **'Calm Coach'**
  String get settingsMentorPersonaCalmName;

  /// No description provided for @settingsMentorPersonaToughName.
  ///
  /// In en, this message translates to:
  /// **'Tough Coach'**
  String get settingsMentorPersonaToughName;

  /// No description provided for @settingsMentorPersonaStoicName.
  ///
  /// In en, this message translates to:
  /// **'Stoic Sage'**
  String get settingsMentorPersonaStoicName;

  /// No description provided for @settingsMentorFooter.
  ///
  /// In en, this message translates to:
  /// **'Tap a style to select it. You can change your selection here.'**
  String get settingsMentorFooter;

  /// No description provided for @settingsProfileAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfileAppBarTitle;

  /// No description provided for @settingsProfileSectionPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get settingsProfileSectionPersonal;

  /// No description provided for @settingsProfileFieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get settingsProfileFieldFullName;

  /// No description provided for @settingsProfileFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsProfileFieldEmail;

  /// No description provided for @settingsProfileFieldBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get settingsProfileFieldBirthDate;

  /// No description provided for @settingsProfileFieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get settingsProfileFieldGender;

  /// No description provided for @settingsProfileFieldHeight.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get settingsProfileFieldHeight;

  /// No description provided for @settingsProfileFieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get settingsProfileFieldWeight;

  /// No description provided for @settingsProfileGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get settingsProfileGenderMale;

  /// No description provided for @settingsProfileGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get settingsProfileGenderFemale;

  /// No description provided for @settingsProfileGenderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get settingsProfileGenderOther;

  /// No description provided for @settingsProfileFieldBloodType.
  ///
  /// In en, this message translates to:
  /// **'Blood Type'**
  String get settingsProfileFieldBloodType;

  /// No description provided for @settingsProfileFieldChronicDiseases.
  ///
  /// In en, this message translates to:
  /// **'Chronic Conditions'**
  String get settingsProfileFieldChronicDiseases;

  /// No description provided for @settingsProfileFieldAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get settingsProfileFieldAllergies;

  /// No description provided for @settingsProfileAllergiesHint.
  ///
  /// In en, this message translates to:
  /// **'Separate with commas'**
  String get settingsProfileAllergiesHint;

  /// No description provided for @settingsProfileSectionGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get settingsProfileSectionGoals;

  /// No description provided for @settingsProfileGoalDailyCalories.
  ///
  /// In en, this message translates to:
  /// **'Daily Calories'**
  String get settingsProfileGoalDailyCalories;

  /// No description provided for @settingsProfileGoalDailyWater.
  ///
  /// In en, this message translates to:
  /// **'Daily Water'**
  String get settingsProfileGoalDailyWater;

  /// No description provided for @settingsProfileGoalSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep Goal'**
  String get settingsProfileGoalSleep;

  /// No description provided for @settingsProfileGoalWeeklyExercise.
  ///
  /// In en, this message translates to:
  /// **'Weekly Exercise'**
  String get settingsProfileGoalWeeklyExercise;

  /// No description provided for @settingsProfileGoalMonthlySavings.
  ///
  /// In en, this message translates to:
  /// **'Monthly Savings'**
  String get settingsProfileGoalMonthlySavings;

  /// No description provided for @settingsProfileGoalYearlyReading.
  ///
  /// In en, this message translates to:
  /// **'Yearly Reading'**
  String get settingsProfileGoalYearlyReading;

  /// No description provided for @settingsProfileUnitHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get settingsProfileUnitHours;

  /// No description provided for @settingsProfileUnitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get settingsProfileUnitDays;

  /// No description provided for @settingsProfileUnitBooks.
  ///
  /// In en, this message translates to:
  /// **'books'**
  String get settingsProfileUnitBooks;

  /// No description provided for @settingsProfileSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsProfileSectionPreferences;

  /// No description provided for @settingsProfileFieldLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsProfileFieldLanguage;

  /// No description provided for @settingsProfileFieldTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsProfileFieldTheme;

  /// No description provided for @settingsProfileUpdateButton.
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get settingsProfileUpdateButton;

  /// No description provided for @settingsProfileUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get settingsProfileUpdatedSnack;

  /// No description provided for @todayDomainFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get todayDomainFinance;

  /// No description provided for @todayDomainEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get todayDomainEducation;

  /// No description provided for @todayDomainLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get todayDomainLife;

  /// No description provided for @todayDomainVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get todayDomainVehicle;

  /// No description provided for @todayGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get todayGreetingMorning;

  /// No description provided for @todayGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get todayGreetingAfternoon;

  /// No description provided for @todayGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get todayGreetingEvening;

  /// No description provided for @todayGreetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get todayGreetingNight;

  /// No description provided for @todayStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String todayStreakDays(Object days);

  /// No description provided for @todaySectionQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'QUICK ADD'**
  String get todaySectionQuickAdd;

  /// No description provided for @todayQuickChipWeight.
  ///
  /// In en, this message translates to:
  /// **'+ weight'**
  String get todayQuickChipWeight;

  /// No description provided for @todayQuickChipMeal.
  ///
  /// In en, this message translates to:
  /// **'+ meal'**
  String get todayQuickChipMeal;

  /// No description provided for @todayQuickChipTransaction.
  ///
  /// In en, this message translates to:
  /// **'+ transaction'**
  String get todayQuickChipTransaction;

  /// No description provided for @todayQuickChipPomodoro.
  ///
  /// In en, this message translates to:
  /// **'+ pomodoro'**
  String get todayQuickChipPomodoro;

  /// No description provided for @todayQuickChipMood.
  ///
  /// In en, this message translates to:
  /// **'+ mood'**
  String get todayQuickChipMood;

  /// No description provided for @todayQuickChipKm.
  ///
  /// In en, this message translates to:
  /// **'+ km'**
  String get todayQuickChipKm;

  /// No description provided for @todaySectionJournal.
  ///
  /// In en, this message translates to:
  /// **'JOURNAL'**
  String get todaySectionJournal;

  /// No description provided for @todayJournalHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind today?'**
  String get todayJournalHint;

  /// No description provided for @todayJournalSave.
  ///
  /// In en, this message translates to:
  /// **'Save →'**
  String get todayJournalSave;

  /// No description provided for @todayJournalDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get todayJournalDefaultTitle;

  /// No description provided for @todayMonthJanuary.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get todayMonthJanuary;

  /// No description provided for @todayMonthFebruary.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get todayMonthFebruary;

  /// No description provided for @todayMonthMarch.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get todayMonthMarch;

  /// No description provided for @todayMonthApril.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get todayMonthApril;

  /// No description provided for @todayMonthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get todayMonthMay;

  /// No description provided for @todayMonthJune.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get todayMonthJune;

  /// No description provided for @todayMonthJuly.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get todayMonthJuly;

  /// No description provided for @todayMonthAugust.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get todayMonthAugust;

  /// No description provided for @todayMonthSeptember.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get todayMonthSeptember;

  /// No description provided for @todayMonthOctober.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get todayMonthOctober;

  /// No description provided for @todayMonthNovember.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get todayMonthNovember;

  /// No description provided for @todayMonthDecember.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get todayMonthDecember;

  /// No description provided for @todayWeekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get todayWeekdayMonday;

  /// No description provided for @todayWeekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get todayWeekdayTuesday;

  /// No description provided for @todayWeekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get todayWeekdayWednesday;

  /// No description provided for @todayWeekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get todayWeekdayThursday;

  /// No description provided for @todayWeekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get todayWeekdayFriday;

  /// No description provided for @todayWeekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get todayWeekdaySaturday;

  /// No description provided for @todayWeekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get todayWeekdaySunday;

  /// No description provided for @todayWeekdayShortMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get todayWeekdayShortMon;

  /// No description provided for @todayWeekdayShortTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get todayWeekdayShortTue;

  /// No description provided for @todayWeekdayShortWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get todayWeekdayShortWed;

  /// No description provided for @todayWeekdayShortThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get todayWeekdayShortThu;

  /// No description provided for @todayWeekdayShortFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get todayWeekdayShortFri;

  /// No description provided for @todayWeekdayShortSat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get todayWeekdayShortSat;

  /// No description provided for @todayWeekdayShortSun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get todayWeekdayShortSun;

  /// No description provided for @todayTabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTabToday;

  /// No description provided for @todayTabAreas.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get todayTabAreas;

  /// No description provided for @discoverAreaCount.
  ///
  /// In en, this message translates to:
  /// **'{count} areas'**
  String discoverAreaCount(Object count);

  /// No description provided for @discoverAskInChat.
  ///
  /// In en, this message translates to:
  /// **'Ask in chat'**
  String get discoverAskInChat;

  /// No description provided for @discoverNotMedical.
  ///
  /// In en, this message translates to:
  /// **'This is not medical advice.'**
  String get discoverNotMedical;

  /// No description provided for @discoverNotInvestment.
  ///
  /// In en, this message translates to:
  /// **'Not investment advice.'**
  String get discoverNotInvestment;

  /// No description provided for @discoverLensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover lenses'**
  String get discoverLensesTitle;

  /// No description provided for @discoverLensEducationWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Education & Work'**
  String get discoverLensEducationWorkTitle;

  /// No description provided for @discoverLensLifeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Goals, routines, important dates'**
  String get discoverLensLifeQuestion;

  /// No description provided for @discoverLensFinanceQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where is your money going over the next 30 days?'**
  String get discoverLensFinanceQuestion;

  /// No description provided for @discoverLensHealthQuestion.
  ///
  /// In en, this message translates to:
  /// **'Only the health signals you turn on'**
  String get discoverLensHealthQuestion;

  /// No description provided for @discoverLensEducationWorkQuestion.
  ///
  /// In en, this message translates to:
  /// **'Your focus and learning plan'**
  String get discoverLensEducationWorkQuestion;

  /// No description provided for @discoverLensAssetsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Warranties, policies and maintenance'**
  String get discoverLensAssetsQuestion;

  /// No description provided for @todayTabInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get todayTabInsights;

  /// No description provided for @todayTabMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get todayTabMe;

  /// No description provided for @todayHowComputedHeader.
  ///
  /// In en, this message translates to:
  /// **'HOW IT\'S CALCULATED'**
  String get todayHowComputedHeader;

  /// No description provided for @todaySleepTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get todaySleepTitle;

  /// No description provided for @todaySleepManualEntryHeader.
  ///
  /// In en, this message translates to:
  /// **'MANUAL SLEEP ENTRY'**
  String get todaySleepManualEntryHeader;

  /// No description provided for @todaySleepBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get todaySleepBedtime;

  /// No description provided for @todaySleepWaketime.
  ///
  /// In en, this message translates to:
  /// **'Wake time'**
  String get todaySleepWaketime;

  /// No description provided for @todaySleepSol.
  ///
  /// In en, this message translates to:
  /// **'Sleep onset (SOL)'**
  String get todaySleepSol;

  /// No description provided for @todaySleepWaso.
  ///
  /// In en, this message translates to:
  /// **'Night awakenings (WASO)'**
  String get todaySleepWaso;

  /// No description provided for @todayMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String todayMinutesShort(Object count);

  /// No description provided for @todaySleepSave.
  ///
  /// In en, this message translates to:
  /// **'Save sleep data'**
  String get todaySleepSave;

  /// No description provided for @todaySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get todaySaved;

  /// No description provided for @todaySectionLast7Days.
  ///
  /// In en, this message translates to:
  /// **'LAST 7 DAYS'**
  String get todaySectionLast7Days;

  /// No description provided for @todayStressTitle.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get todayStressTitle;

  /// No description provided for @todayStressFactorBreakdownHeader.
  ///
  /// In en, this message translates to:
  /// **'FACTOR BREAKDOWN'**
  String get todayStressFactorBreakdownHeader;

  /// No description provided for @todayStressManualInputsHeader.
  ///
  /// In en, this message translates to:
  /// **'MANUAL INPUTS (OPTIONAL)'**
  String get todayStressManualInputsHeader;

  /// No description provided for @todayStressInputRmssd.
  ///
  /// In en, this message translates to:
  /// **'HRV RMSSD (ms)'**
  String get todayStressInputRmssd;

  /// No description provided for @todayStressInputRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting HR (bpm)'**
  String get todayStressInputRestingHr;

  /// No description provided for @todayStressInputNasaTlx.
  ///
  /// In en, this message translates to:
  /// **'NASA-TLX (0-100)'**
  String get todayStressInputNasaTlx;

  /// No description provided for @todayStressSave.
  ///
  /// In en, this message translates to:
  /// **'Save stress score'**
  String get todayStressSave;

  /// No description provided for @todayStressFactorDefaultSuffix.
  ///
  /// In en, this message translates to:
  /// **' (default)'**
  String get todayStressFactorDefaultSuffix;

  /// No description provided for @todayDietTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get todayDietTitle;

  /// No description provided for @todayDietRemainingKcal.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal left'**
  String todayDietRemainingKcal(Object kcal);

  /// No description provided for @todayDietCustomFoodHeader.
  ///
  /// In en, this message translates to:
  /// **'ADD CUSTOM FOOD'**
  String get todayDietCustomFoodHeader;

  /// No description provided for @todayDietFoodNameHint.
  ///
  /// In en, this message translates to:
  /// **'Food name'**
  String get todayDietFoodNameHint;

  /// No description provided for @todayAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get todayAddButton;

  /// No description provided for @todayHydrationGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily water goal'**
  String get todayHydrationGoalTitle;

  /// No description provided for @todayHydrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Hydration'**
  String get todayHydrationTitle;

  /// No description provided for @todaySectionQuickAddShort.
  ///
  /// In en, this message translates to:
  /// **'QUICK ADD'**
  String get todaySectionQuickAddShort;

  /// No description provided for @todayHydrationCustomMlHint.
  ///
  /// In en, this message translates to:
  /// **'Custom ml'**
  String get todayHydrationCustomMlHint;

  /// No description provided for @todayHydrationTodaysLogHeader.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S LOG'**
  String get todayHydrationTodaysLogHeader;

  /// No description provided for @todayHydrationRecordCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 record} other{{count} records}}'**
  String todayHydrationRecordCount(num count);

  /// No description provided for @todayHydrationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet.'**
  String get todayHydrationEmpty;

  /// No description provided for @todayMedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medication & Supplements'**
  String get todayMedsTitle;

  /// No description provided for @todayMedsTakenCount.
  ///
  /// In en, this message translates to:
  /// **'{taken} / {total} Taken'**
  String todayMedsTakenCount(Object taken, Object total);

  /// No description provided for @todayMedsRemainingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String todayMedsRemainingCount(Object count);

  /// No description provided for @todayMedsGroupMeds.
  ///
  /// In en, this message translates to:
  /// **'MEDICATIONS'**
  String get todayMedsGroupMeds;

  /// No description provided for @todayMedsGroupSupplements.
  ///
  /// In en, this message translates to:
  /// **'SUPPLEMENTS'**
  String get todayMedsGroupSupplements;

  /// No description provided for @todayMedsMissingHeader.
  ///
  /// In en, this message translates to:
  /// **'MISSED TODAY ({count})'**
  String todayMedsMissingHeader(Object count);

  /// No description provided for @todayMedsTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get todayMedsTaken;

  /// No description provided for @todayMedsTapToTake.
  ///
  /// In en, this message translates to:
  /// **'Tap to take'**
  String get todayMedsTapToTake;

  /// No description provided for @todayMoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood tracking'**
  String get todayMoodTitle;

  /// No description provided for @todayMoodEnergyLevel.
  ///
  /// In en, this message translates to:
  /// **'Energy level'**
  String get todayMoodEnergyLevel;

  /// No description provided for @todayMoodAnxietyLevel.
  ///
  /// In en, this message translates to:
  /// **'Anxiety level'**
  String get todayMoodAnxietyLevel;

  /// No description provided for @todayMoodEmotionsHeader.
  ///
  /// In en, this message translates to:
  /// **'EMOTIONS'**
  String get todayMoodEmotionsHeader;

  /// No description provided for @todayMoodStressTriggersHeader.
  ///
  /// In en, this message translates to:
  /// **'STRESS TRIGGERS'**
  String get todayMoodStressTriggersHeader;

  /// No description provided for @todayMoodGratitudeHeader.
  ///
  /// In en, this message translates to:
  /// **'WHAT ARE YOU GRATEFUL FOR TODAY?'**
  String get todayMoodGratitudeHeader;

  /// No description provided for @todayMoodGratitudeHint.
  ///
  /// In en, this message translates to:
  /// **'Your gratitude note...'**
  String get todayMoodGratitudeHint;

  /// No description provided for @todayMoodJournalNoteHeader.
  ///
  /// In en, this message translates to:
  /// **'JOURNAL NOTE'**
  String get todayMoodJournalNoteHeader;

  /// No description provided for @todayMoodJournalNoteHint.
  ///
  /// In en, this message translates to:
  /// **'How was your day...'**
  String get todayMoodJournalNoteHint;

  /// No description provided for @todayMoodSelectorHeader.
  ///
  /// In en, this message translates to:
  /// **'HOW ARE YOU FEELING TODAY?'**
  String get todayMoodSelectorHeader;

  /// No description provided for @todayMoodLabelVeryBad.
  ///
  /// In en, this message translates to:
  /// **'Very Bad'**
  String get todayMoodLabelVeryBad;

  /// No description provided for @todayMoodLabelBad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get todayMoodLabelBad;

  /// No description provided for @todayMoodLabelNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get todayMoodLabelNormal;

  /// No description provided for @todayMoodLabelGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get todayMoodLabelGood;

  /// No description provided for @todayMoodLabelVeryGood.
  ///
  /// In en, this message translates to:
  /// **'Very Good'**
  String get todayMoodLabelVeryGood;

  /// No description provided for @todayMoodSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Your mood has been saved'**
  String get todayMoodSavedSnack;

  /// No description provided for @todaySaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get todaySaveButton;

  /// No description provided for @todayCardioTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get todayCardioTitle;

  /// No description provided for @todayCardioCustomMinutesHint.
  ///
  /// In en, this message translates to:
  /// **'Custom minutes'**
  String get todayCardioCustomMinutesHint;

  /// No description provided for @todaySaveButtonAlt.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get todaySaveButtonAlt;

  /// No description provided for @todayWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get todayWorkoutTitle;

  /// No description provided for @todayWorkoutRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day — no workout.'**
  String get todayWorkoutRestDay;

  /// No description provided for @todayWorkoutSetsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} sets completed'**
  String todayWorkoutSetsCompleted(Object done, Object total);

  /// No description provided for @todayWorkoutSetLabel.
  ///
  /// In en, this message translates to:
  /// **'Set {number}'**
  String todayWorkoutSetLabel(Object number);

  /// No description provided for @todayWorkoutRepsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} reps'**
  String todayWorkoutRepsLabel(Object count);

  /// No description provided for @todayStretchTitle.
  ///
  /// In en, this message translates to:
  /// **'Stretching & Mobility'**
  String get todayStretchTitle;

  /// No description provided for @todayLifestyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle Journal'**
  String get todayLifestyleTitle;

  /// No description provided for @todayLifestyleCaffeine.
  ///
  /// In en, this message translates to:
  /// **'Caffeine'**
  String get todayLifestyleCaffeine;

  /// No description provided for @todayLifestyleCaffeineSub.
  ///
  /// In en, this message translates to:
  /// **'cups today'**
  String get todayLifestyleCaffeineSub;

  /// No description provided for @todayLifestyleAlcohol.
  ///
  /// In en, this message translates to:
  /// **'Alcohol'**
  String get todayLifestyleAlcohol;

  /// No description provided for @todayLifestyleAlcoholSub.
  ///
  /// In en, this message translates to:
  /// **'units today'**
  String get todayLifestyleAlcoholSub;

  /// No description provided for @todayLifestyleScreenTime.
  ///
  /// In en, this message translates to:
  /// **'Screen Time'**
  String get todayLifestyleScreenTime;

  /// No description provided for @todayLifestyleOutdoorTime.
  ///
  /// In en, this message translates to:
  /// **'Time Outdoors'**
  String get todayLifestyleOutdoorTime;

  /// No description provided for @todayLifestyleSocial.
  ///
  /// In en, this message translates to:
  /// **'Social Interaction'**
  String get todayLifestyleSocial;

  /// No description provided for @todayLifestyleSocialSub.
  ///
  /// In en, this message translates to:
  /// **'meaningful connections'**
  String get todayLifestyleSocialSub;

  /// No description provided for @todayLifestyleStressLevel.
  ///
  /// In en, this message translates to:
  /// **'Stress Level'**
  String get todayLifestyleStressLevel;

  /// No description provided for @todayLifestyleStressCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get todayLifestyleStressCalm;

  /// No description provided for @todayLifestyleStressMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get todayLifestyleStressMax;

  /// No description provided for @todayLifestyleNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get todayLifestyleNotes;

  /// No description provided for @todayLifestyleNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything notable today...'**
  String get todayLifestyleNotesHint;

  /// No description provided for @todayLifestyleSave.
  ///
  /// In en, this message translates to:
  /// **'Save journal'**
  String get todayLifestyleSave;

  /// No description provided for @todayLifestyleSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle journal saved'**
  String get todayLifestyleSavedSnack;

  /// No description provided for @authResetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If an account uses {email}, a reset link is on its way.'**
  String authResetLinkSent(Object email);

  /// No description provided for @categoriesValueWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Value ({unit})'**
  String categoriesValueWithUnit(Object unit);

  /// No description provided for @educationTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Education · {title}'**
  String educationTrackerTitle(Object title);

  /// No description provided for @financeBudgetOverLimit.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · limit exceeded'**
  String financeBudgetOverLimit(Object percent);

  /// No description provided for @lifeDashboardGoalsStreak.
  ///
  /// In en, this message translates to:
  /// **'{habitCount, plural, one{1 habit active · {streak}-day streak} other{{habitCount} habits active · {streak}-day streak}}'**
  String lifeDashboardGoalsStreak(num habitCount, Object streak);

  /// No description provided for @lifeHabitsTodayCompleted.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} completed today'**
  String lifeHabitsTodayCompleted(Object completed, Object total);

  /// No description provided for @lifeQpWeeksLeft.
  ///
  /// In en, this message translates to:
  /// **'{weeks} weeks left'**
  String lifeQpWeeksLeft(Object weeks);

  /// No description provided for @lifeQpPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority {priority}'**
  String lifeQpPriority(Object priority);

  /// No description provided for @lifeQpDeleteGoalConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the goal \"{title}\"?'**
  String lifeQpDeleteGoalConfirm(Object title);

  /// No description provided for @lifeBreathingRhythmCycle.
  ///
  /// In en, this message translates to:
  /// **'{rhythm} · cycle {cycle}/{total}'**
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total);

  /// No description provided for @lifeBreathingCyclesHeartbeat.
  ///
  /// In en, this message translates to:
  /// **'Cycle {cycle}/{total}'**
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total);

  /// No description provided for @lifeFreedomAgeQuote.
  ///
  /// In en, this message translates to:
  /// **'\"At your current pace — i.e. quarterly DCA, 38% savings — you\'re free at {age}.\"'**
  String lifeFreedomAgeQuote(Object age);

  /// No description provided for @lifeFreedomYearsSwr.
  ///
  /// In en, this message translates to:
  /// **'in {years} years · 4% safe withdrawal rate'**
  String lifeFreedomYearsSwr(Object years);

  /// No description provided for @lifeMeditationProgramStarted.
  ///
  /// In en, this message translates to:
  /// **'{title} program started'**
  String lifeMeditationProgramStarted(Object title);

  /// No description provided for @lifeProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Life · {title}'**
  String lifeProjectTitle(Object title);

  /// No description provided for @lifeVisionReadQuote.
  ///
  /// In en, this message translates to:
  /// **'\"You wrote it in December 2025 and read it 3 times in the last 4 months. {count} paragraphs are still unchanged.\"'**
  String lifeVisionReadQuote(Object count);

  /// No description provided for @lifeCenterTodayEntries.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S ENTRIES ({count})'**
  String lifeCenterTodayEntries(Object count);

  /// No description provided for @logEditValueUnitRecords.
  ///
  /// In en, this message translates to:
  /// **'{value} {unit} • {count} records'**
  String logEditValueUnitRecords(Object value, Object unit, Object count);

  /// No description provided for @logEditRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} records'**
  String logEditRecordsCount(Object count);

  /// No description provided for @logEditValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value: {value} {unit}'**
  String logEditValueLabel(Object value, Object unit);

  /// No description provided for @onboardingItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String onboardingItemsCount(Object count);

  /// No description provided for @programsDurationDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String programsDurationDays(Object days);

  /// No description provided for @programsGraduationSummary.
  ///
  /// In en, this message translates to:
  /// **'Your \"{programName}\" journey is complete. You checked off {completed}/{total} days ({consistency}% consistency){missedSuffix}.'**
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  );

  /// No description provided for @programsGraduationMissedSuffix.
  ///
  /// In en, this message translates to:
  /// **' · you missed {missedDays} days'**
  String programsGraduationMissedSuffix(Object missedDays);

  /// No description provided for @programsWeeklyLetterHigh.
  ///
  /// In en, this message translates to:
  /// **'Week {week} is done and you checked off almost every day ({days}/7). You\'re settling into the rhythm of \"{program}\" — don\'t forget how hard the thing you skipped this week used to feel. Last week it may have seemed far off; now it\'s becoming a habit. This pace is wonderful.'**
  String programsWeeklyLetterHigh(Object week, Object days, Object program);

  /// No description provided for @programsWeeklyLetterMid.
  ///
  /// In en, this message translates to:
  /// **'You took the step on {days}/7 days in week {week}. Body and mind are adapting — you\'re above halfway and that\'s a sustainable rate. What did the days you didn\'t slip have in common? Try to preserve that environment next week.'**
  String programsWeeklyLetterMid(Object week, Object days);

  /// No description provided for @programsWeeklyLetterLow.
  ///
  /// In en, this message translates to:
  /// **'{days}/7 for week {week}. That\'s not little — it beats zero. Don\'t beat yourself up over the missed days; the reason isn\'t laziness, it\'s a missing trigger or too much difficulty. Shrink one step: e.g. try 3 minutes instead of 10. Start next week.'**
  String programsWeeklyLetterLow(Object week, Object days);

  /// No description provided for @programsWeeklyLetterZero.
  ///
  /// In en, this message translates to:
  /// **'Week {week} has closed. It didn\'t stick yet, and that\'s okay. Most people fall, get up, and try again at the start. The program isn\'t waiting on you — you can start from day 1 whenever you like. What was missing this week? Fix that and come back to the program.'**
  String programsWeeklyLetterZero(Object week);

  /// No description provided for @routinesEveryDayAt.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String routinesEveryDayAt(Object time);

  /// No description provided for @routinesInsightTopRoutine.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count} times in the last 30 days'**
  String routinesInsightTopRoutine(Object name, Object count);

  /// No description provided for @routinesHealthSyncCompleted.
  ///
  /// In en, this message translates to:
  /// **'✓ {count} routines completed from health data.'**
  String routinesHealthSyncCompleted(Object count);

  /// No description provided for @routinesCompletedToday.
  ///
  /// In en, this message translates to:
  /// **'✓ \"{name}\" completed for today'**
  String routinesCompletedToday(Object name);

  /// No description provided for @routinesCountRegistered.
  ///
  /// In en, this message translates to:
  /// **'{total} routines saved'**
  String routinesCountRegistered(Object total);

  /// No description provided for @routinesCountFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'{base} · from a template or from scratch'**
  String routinesCountFromTemplate(Object base);

  /// No description provided for @routinesCountShown.
  ///
  /// In en, this message translates to:
  /// **'{base} · {shown} shown'**
  String routinesCountShown(Object base, Object shown);

  /// No description provided for @routinesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted. This action cannot be undone.'**
  String routinesDeleteConfirm(Object name);

  /// No description provided for @routinesReminderAt.
  ///
  /// In en, this message translates to:
  /// **'Reminder {time}'**
  String routinesReminderAt(Object time);

  /// No description provided for @routinesUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'✓ \"{name}\" updated'**
  String routinesUpdatedSnack(Object name);

  /// No description provided for @routinesCreatedSnack.
  ///
  /// In en, this message translates to:
  /// **'✓ Routine \"{name}\" created'**
  String routinesCreatedSnack(Object name);

  /// No description provided for @routinesEndDate.
  ///
  /// In en, this message translates to:
  /// **'Ends: {day}.{month}.{year}'**
  String routinesEndDate(Object day, Object month, Object year);

  /// No description provided for @routinesValueCheckInTarget.
  ///
  /// In en, this message translates to:
  /// **'Goal: {target} · what did you do today?'**
  String routinesValueCheckInTarget(Object target);

  /// No description provided for @templatesExpertDesignsTagline.
  ///
  /// In en, this message translates to:
  /// **'{count} expert designs · pick → customize → use'**
  String templatesExpertDesignsTagline(Object count);

  /// No description provided for @templatesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} templates'**
  String templatesCount(Object count);

  /// No description provided for @templatesStepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} steps'**
  String templatesStepsCount(Object count);

  /// No description provided for @templatesDomainTitle.
  ///
  /// In en, this message translates to:
  /// **'{domain} · Template'**
  String templatesDomainTitle(Object domain);

  /// No description provided for @templatesItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String templatesItemsCount(Object count);

  /// No description provided for @templatesCustomizeSoon.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" customization coming soon'**
  String templatesCustomizeSoon(Object title);

  /// No description provided for @templatesNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String templatesNoResults(Object query);

  /// No description provided for @authErrorEmailPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'\"Email and password are required.\"'**
  String get authErrorEmailPasswordRequired;

  /// No description provided for @authErrorPasswordPolicy.
  ///
  /// In en, this message translates to:
  /// **'\"The password does not meet the security requirements.\"'**
  String get authErrorPasswordPolicy;

  /// No description provided for @authConfirmEmailNotice.
  ///
  /// In en, this message translates to:
  /// **'\"Check your email — confirm your account.\"'**
  String get authConfirmEmailNotice;

  /// No description provided for @authErrorCredentialsMismatch.
  ///
  /// In en, this message translates to:
  /// **'\"The email or password doesn\'t match. Want to try again?\"'**
  String get authErrorCredentialsMismatch;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'A reset link will be sent to your email address.'**
  String get authForgotPasswordBody;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailHint;

  /// No description provided for @authCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get authCancel;

  /// No description provided for @authSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get authSend;

  /// No description provided for @authErrorValidEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'\"A valid email is required.\"'**
  String get authErrorValidEmailRequired;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to\nLifeOS.'**
  String get authWelcomeTitle;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'\"Your data is yours.\"'**
  String get authWelcomeSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'EMAIL'**
  String get authEmailLabel;

  /// No description provided for @authEmailSampleHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get authEmailSampleHint;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'PASSWORD'**
  String get authPasswordLabel;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot my password'**
  String get authForgotPasswordLink;

  /// No description provided for @authPasswordMinHint.
  ///
  /// In en, this message translates to:
  /// **'at least 8 characters'**
  String get authPasswordMinHint;

  /// No description provided for @authPasswordRuleMinLength.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authPasswordRuleMinLength;

  /// No description provided for @authPasswordRuleUppercase.
  ///
  /// In en, this message translates to:
  /// **'At least 1 uppercase letter'**
  String get authPasswordRuleUppercase;

  /// No description provided for @authPasswordRuleLowercase.
  ///
  /// In en, this message translates to:
  /// **'At least 1 lowercase letter'**
  String get authPasswordRuleLowercase;

  /// No description provided for @authPasswordRuleDigit.
  ///
  /// In en, this message translates to:
  /// **'At least 1 digit'**
  String get authPasswordRuleDigit;

  /// No description provided for @authPasswordRuleSpecial.
  ///
  /// In en, this message translates to:
  /// **'At least 1 special character (!@#\$%^&*...)'**
  String get authPasswordRuleSpecial;

  /// No description provided for @authErrorEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'An account may already exist for this email. Try signing in or resetting your password.'**
  String get authErrorEmailAlreadyRegistered;

  /// No description provided for @authErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'ERROR'**
  String get authErrorLabel;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authLegalPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you accept the '**
  String get authLegalPrefix;

  /// No description provided for @authTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get authTermsOfUse;

  /// No description provided for @authLegalAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get authLegalAnd;

  /// No description provided for @authPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authPrivacyPolicy;

  /// No description provided for @authLegalSuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get authLegalSuffix;

  /// No description provided for @authSignInTab.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInTab;

  /// No description provided for @authSignUpTab.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUpTab;

  /// No description provided for @routinesDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete routine?'**
  String get routinesDeleteConfirmTitle;

  /// No description provided for @routinesDeleteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get routinesDeleteCancel;

  /// No description provided for @routinesDeleteConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get routinesDeleteConfirmButton;

  /// No description provided for @routinesCompletedSnack.
  ///
  /// In en, this message translates to:
  /// **'✓ \"{name}\" completed today'**
  String routinesCompletedSnack(Object name);

  /// No description provided for @routinesDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted'**
  String routinesDeletedSnack(Object name);

  /// No description provided for @routinesTodayCompletedSnack.
  ///
  /// In en, this message translates to:
  /// **'✓ \"{name}\" completed'**
  String routinesTodayCompletedSnack(Object name);

  /// No description provided for @routineReminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Routine reminders'**
  String get routineReminderChannelName;

  /// No description provided for @routineReminderChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders for your routines'**
  String get routineReminderChannelDesc;

  /// No description provided for @routineReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a routine'**
  String get routineReminderTitle;

  /// No description provided for @routineReminderBodyCalm.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge: your routine is waiting — whenever you\'re ready.'**
  String get routineReminderBodyCalm;

  /// No description provided for @routineReminderBodyTough.
  ///
  /// In en, this message translates to:
  /// **'No excuses. Knock out today\'s routine — now.'**
  String get routineReminderBodyTough;

  /// No description provided for @routineReminderBodyStoic.
  ///
  /// In en, this message translates to:
  /// **'What is within your control: this routine. Tend to it.'**
  String get routineReminderBodyStoic;

  /// No description provided for @routineReminderActionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get routineReminderActionDone;

  /// No description provided for @logEditTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Log · Edit'**
  String get logEditTopBarLabel;

  /// No description provided for @logEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Check-in'**
  String get logEditTitle;

  /// No description provided for @logEditSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search category'**
  String get logEditSearchHint;

  /// No description provided for @logEditNoValueYet.
  ///
  /// In en, this message translates to:
  /// **'No value yet'**
  String get logEditNoValueYet;

  /// No description provided for @logEditNoRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get logEditNoRecordsYet;

  /// No description provided for @logEditSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get logEditSaveButton;

  /// No description provided for @logEditCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get logEditCancelButton;

  /// No description provided for @logEditTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get logEditTextLabel;

  /// No description provided for @lifeMilestoneCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get lifeMilestoneCancelButton;

  /// No description provided for @lifeMilestoneAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get lifeMilestoneAddButton;

  /// No description provided for @healthBodyLastMeasurementMeta.
  ///
  /// In en, this message translates to:
  /// **'LAST MEASUREMENT · THIS MORNING 07:14'**
  String get healthBodyLastMeasurementMeta;

  /// No description provided for @healthVitalsLastUpdatedMeta.
  ///
  /// In en, this message translates to:
  /// **'LAST UPDATE · 04:18 · APPLE WATCH'**
  String get healthVitalsLastUpdatedMeta;

  /// No description provided for @healthBloodworkValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get healthBloodworkValueLabel;

  /// No description provided for @healthBloodworkSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get healthBloodworkSaveButton;

  /// No description provided for @financeBudgetMonthHeader.
  ///
  /// In en, this message translates to:
  /// **'THIS MONTH · APRIL'**
  String get financeBudgetMonthHeader;

  /// No description provided for @financeSubsRoleTagFinance.
  ///
  /// In en, this message translates to:
  /// **'FINANCE'**
  String get financeSubsRoleTagFinance;

  /// No description provided for @financeSubsSectionActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE · 5'**
  String get financeSubsSectionActive;

  /// No description provided for @financeSubsSectionUnused.
  ///
  /// In en, this message translates to:
  /// **'UNUSED · 2'**
  String get financeSubsSectionUnused;

  /// No description provided for @onboardingFlowLifeAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Life Setup'**
  String get onboardingFlowLifeAppBarTitle;

  /// No description provided for @onboardingFlowSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingFlowSkip;

  /// No description provided for @onboardingFlowNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingFlowNext;

  /// No description provided for @onboardingFlowBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building...'**
  String get onboardingFlowBuilding;

  /// No description provided for @onboardingFlowLifeIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Who Do You Want to Be?'**
  String get onboardingFlowLifeIdentityTitle;

  /// No description provided for @onboardingFlowLifeIdentitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Describe the person you\'re striving to become.'**
  String get onboardingFlowLifeIdentitySubtitle;

  /// No description provided for @onboardingFlowLifeIdentityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. A disciplined, financially independent creator who lives on their own terms.'**
  String get onboardingFlowLifeIdentityHint;

  /// No description provided for @onboardingFlowLifeIdentityTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'IDENTITY TAGS'**
  String get onboardingFlowLifeIdentityTagsLabel;

  /// No description provided for @onboardingFlowLifeDomainTitle.
  ///
  /// In en, this message translates to:
  /// **'Life Priorities'**
  String get onboardingFlowLifeDomainTitle;

  /// No description provided for @onboardingFlowLifeDomainSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rate how important each area is in your life (1–5).'**
  String get onboardingFlowLifeDomainSubtitle;

  /// No description provided for @onboardingFlowLifeDomainHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get onboardingFlowLifeDomainHealth;

  /// No description provided for @onboardingFlowLifeDomainFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get onboardingFlowLifeDomainFinance;

  /// No description provided for @onboardingFlowLifeDomainEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get onboardingFlowLifeDomainEducation;

  /// No description provided for @onboardingFlowLifeDomainRelationships.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get onboardingFlowLifeDomainRelationships;

  /// No description provided for @onboardingFlowLifeDomainMindset.
  ///
  /// In en, this message translates to:
  /// **'Mindset'**
  String get onboardingFlowLifeDomainMindset;

  /// No description provided for @onboardingFlowLifeDomainFreedom.
  ///
  /// In en, this message translates to:
  /// **'Freedom'**
  String get onboardingFlowLifeDomainFreedom;

  /// No description provided for @onboardingFlowLifeVisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Long-Term Vision'**
  String get onboardingFlowLifeVisionTitle;

  /// No description provided for @onboardingFlowLifeVisionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add goals across different time horizons.'**
  String get onboardingFlowLifeVisionSubtitle;

  /// No description provided for @onboardingFlowLifeAddGoal.
  ///
  /// In en, this message translates to:
  /// **'Add Goal'**
  String get onboardingFlowLifeAddGoal;

  /// No description provided for @onboardingFlowLifeGoalHorizonLabel.
  ///
  /// In en, this message translates to:
  /// **'Horizon'**
  String get onboardingFlowLifeGoalHorizonLabel;

  /// No description provided for @onboardingFlowLifeGoalTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get onboardingFlowLifeGoalTitleLabel;

  /// No description provided for @onboardingFlowLifeGoalTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Measurable Target'**
  String get onboardingFlowLifeGoalTargetLabel;

  /// No description provided for @onboardingFlowLifeGoalTargetHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. \$100k net worth'**
  String get onboardingFlowLifeGoalTargetHint;

  /// No description provided for @onboardingFlowCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get onboardingFlowCancel;

  /// No description provided for @onboardingFlowAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get onboardingFlowAdd;

  /// No description provided for @onboardingFlowLifeDirectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Strategic Direction'**
  String get onboardingFlowLifeDirectionTitle;

  /// No description provided for @onboardingFlowLifeDirectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What is guiding your decisions this year?'**
  String get onboardingFlowLifeDirectionSubtitle;

  /// No description provided for @onboardingFlowLifePrimaryFocusLabel.
  ///
  /// In en, this message translates to:
  /// **'PRIMARY FOCUS THIS YEAR'**
  String get onboardingFlowLifePrimaryFocusLabel;

  /// No description provided for @onboardingFlowLifePrimaryFocusHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Building financial independence through my startup'**
  String get onboardingFlowLifePrimaryFocusHint;

  /// No description provided for @onboardingFlowLifeChangeLabel.
  ///
  /// In en, this message translates to:
  /// **'WHAT MUST CHANGE'**
  String get onboardingFlowLifeChangeLabel;

  /// No description provided for @onboardingFlowLifeChangeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Stop procrastinating on deep work sessions'**
  String get onboardingFlowLifeChangeHint;

  /// No description provided for @onboardingFlowLifeAlignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Alignment Rule'**
  String get onboardingFlowLifeAlignmentTitle;

  /// No description provided for @onboardingFlowLifeAlignmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When should a day count as aligned with your goals?'**
  String get onboardingFlowLifeAlignmentSubtitle;

  /// No description provided for @onboardingFlowLifeAlignmentMinTask.
  ///
  /// In en, this message translates to:
  /// **'Complete at least 1 critical task'**
  String get onboardingFlowLifeAlignmentMinTask;

  /// No description provided for @onboardingFlowLifeAlignmentProductiveHours.
  ///
  /// In en, this message translates to:
  /// **'Log 3+ productive hours'**
  String get onboardingFlowLifeAlignmentProductiveHours;

  /// No description provided for @onboardingFlowLifeAlignmentFollowRoutine.
  ///
  /// In en, this message translates to:
  /// **'Follow my daily routine'**
  String get onboardingFlowLifeAlignmentFollowRoutine;

  /// No description provided for @onboardingFlowLifeAlignmentCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom rule'**
  String get onboardingFlowLifeAlignmentCustom;

  /// No description provided for @onboardingFlowLifeFinishButton.
  ///
  /// In en, this message translates to:
  /// **'Finish Life Setup'**
  String get onboardingFlowLifeFinishButton;

  /// No description provided for @onboardingFlowEducationAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Education Setup'**
  String get onboardingFlowEducationAppBarTitle;

  /// No description provided for @onboardingFlowEducationFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Current Focus'**
  String get onboardingFlowEducationFocusTitle;

  /// No description provided for @onboardingFlowEducationFocusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What is your primary education or career goal right now?'**
  String get onboardingFlowEducationFocusSubtitle;

  /// No description provided for @onboardingFlowEducationFocusUniversity.
  ///
  /// In en, this message translates to:
  /// **'UNIVERSITY'**
  String get onboardingFlowEducationFocusUniversity;

  /// No description provided for @onboardingFlowEducationFocusExam.
  ///
  /// In en, this message translates to:
  /// **'EXAM'**
  String get onboardingFlowEducationFocusExam;

  /// No description provided for @onboardingFlowEducationFocusCareerSwitch.
  ///
  /// In en, this message translates to:
  /// **'CAREER SWITCH'**
  String get onboardingFlowEducationFocusCareerSwitch;

  /// No description provided for @onboardingFlowEducationFocusSkillBuilding.
  ///
  /// In en, this message translates to:
  /// **'SKILL BUILDING'**
  String get onboardingFlowEducationFocusSkillBuilding;

  /// No description provided for @onboardingFlowEducationInterestTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Interest Tags'**
  String get onboardingFlowEducationInterestTagsLabel;

  /// No description provided for @onboardingFlowEducationWeeklyTarget.
  ///
  /// In en, this message translates to:
  /// **'Weekly Target'**
  String get onboardingFlowEducationWeeklyTarget;

  /// No description provided for @onboardingFlowEducationItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Study Topics'**
  String get onboardingFlowEducationItemsTitle;

  /// No description provided for @onboardingFlowEducationItemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add the courses, books, or projects you\'re currently working on.'**
  String get onboardingFlowEducationItemsSubtitle;

  /// No description provided for @onboardingFlowEducationAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add Topic'**
  String get onboardingFlowEducationAddItem;

  /// No description provided for @onboardingFlowEducationAddItemHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Calculus 101, Python Bootcamp'**
  String get onboardingFlowEducationAddItemHint;

  /// No description provided for @onboardingFlowEducationAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Availability'**
  String get onboardingFlowEducationAvailabilityTitle;

  /// No description provided for @onboardingFlowEducationAvailabilitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Which days are you available to study?'**
  String get onboardingFlowEducationAvailabilitySubtitle;

  /// No description provided for @onboardingFlowDayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get onboardingFlowDayMonday;

  /// No description provided for @onboardingFlowDayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get onboardingFlowDayTuesday;

  /// No description provided for @onboardingFlowDayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get onboardingFlowDayWednesday;

  /// No description provided for @onboardingFlowDayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get onboardingFlowDayThursday;

  /// No description provided for @onboardingFlowDayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get onboardingFlowDayFriday;

  /// No description provided for @onboardingFlowDaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get onboardingFlowDaySaturday;

  /// No description provided for @onboardingFlowDaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get onboardingFlowDaySunday;

  /// No description provided for @onboardingFlowEducationScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule Builder'**
  String get onboardingFlowEducationScheduleTitle;

  /// No description provided for @onboardingFlowEducationScheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ve split your weekly minutes evenly. Adjust if needed.'**
  String get onboardingFlowEducationScheduleSubtitle;

  /// No description provided for @onboardingFlowEducationScheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No schedule created yet.'**
  String get onboardingFlowEducationScheduleEmpty;

  /// No description provided for @onboardingFlowEducationReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review & Create'**
  String get onboardingFlowEducationReviewTitle;

  /// No description provided for @onboardingFlowEducationReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning environment is ready.'**
  String get onboardingFlowEducationReviewSubtitle;

  /// No description provided for @onboardingFlowEducationReviewFocusLabel.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get onboardingFlowEducationReviewFocusLabel;

  /// No description provided for @onboardingFlowEducationReviewActiveItems.
  ///
  /// In en, this message translates to:
  /// **'Active Topics'**
  String get onboardingFlowEducationReviewActiveItems;

  /// No description provided for @onboardingFlowEducationFinishButton.
  ///
  /// In en, this message translates to:
  /// **'Finish Setup'**
  String get onboardingFlowEducationFinishButton;

  /// No description provided for @onboardingFlowFinanceAssetValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Value (\$)'**
  String get onboardingFlowFinanceAssetValueLabel;

  /// No description provided for @templatesLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Template Library'**
  String get templatesLibraryTitle;

  /// No description provided for @templatesLibraryDomainHeader.
  ///
  /// In en, this message translates to:
  /// **'Templates · {domain}'**
  String templatesLibraryDomainHeader(Object domain);

  /// No description provided for @templatesScratchRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine from scratch'**
  String get templatesScratchRoutine;

  /// No description provided for @templatesReadyHeading.
  ///
  /// In en, this message translates to:
  /// **'Ready-Made Templates'**
  String get templatesReadyHeading;

  /// No description provided for @templatesRecommendCta.
  ///
  /// In en, this message translates to:
  /// **'Not sure where to start? Let me suggest a science-backed starting point.'**
  String get templatesRecommendCta;

  /// No description provided for @templatesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search templates...'**
  String get templatesSearchHint;

  /// No description provided for @templatesDomainAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get templatesDomainAll;

  /// No description provided for @templatesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching templates'**
  String get templatesNoMatch;

  /// No description provided for @templatesNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Template not found'**
  String get templatesNotFoundTitle;

  /// No description provided for @templatesNotFoundHeading.
  ///
  /// In en, this message translates to:
  /// **'This template doesn\'t exist'**
  String get templatesNotFoundHeading;

  /// No description provided for @templatesIdLabel.
  ///
  /// In en, this message translates to:
  /// **'ID: {id}'**
  String templatesIdLabel(Object id);

  /// No description provided for @templatesSectionDescription.
  ///
  /// In en, this message translates to:
  /// **'DESCRIPTION'**
  String get templatesSectionDescription;

  /// No description provided for @templatesSectionWhy.
  ///
  /// In en, this message translates to:
  /// **'WHY THIS?'**
  String get templatesSectionWhy;

  /// No description provided for @templatesSectionContents.
  ///
  /// In en, this message translates to:
  /// **'CONTENTS'**
  String get templatesSectionContents;

  /// No description provided for @templatesSectionEvidence.
  ///
  /// In en, this message translates to:
  /// **'SCIENTIFIC BASIS'**
  String get templatesSectionEvidence;

  /// No description provided for @templatesUseCta.
  ///
  /// In en, this message translates to:
  /// **'Use This Template'**
  String get templatesUseCta;

  /// No description provided for @templatesCustomizeFirst.
  ///
  /// In en, this message translates to:
  /// **'Customize first'**
  String get templatesCustomizeFirst;

  /// No description provided for @templatesStartStepByStep.
  ///
  /// In en, this message translates to:
  /// **'Start step by step'**
  String get templatesStartStepByStep;

  /// No description provided for @templatesAddedToList.
  ///
  /// In en, this message translates to:
  /// **'✓ \"{title}\" added to your routine list'**
  String templatesAddedToList(Object title);

  /// No description provided for @templatesPlayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Step by step'**
  String get templatesPlayerTitle;

  /// No description provided for @templatesNoSteps.
  ///
  /// In en, this message translates to:
  /// **'This template has no steps'**
  String get templatesNoSteps;

  /// No description provided for @templatesPlayerProgress.
  ///
  /// In en, this message translates to:
  /// **'{title} · {current}/{total}'**
  String templatesPlayerProgress(Object title, Object current, Object total);

  /// No description provided for @templatesStepNumber.
  ///
  /// In en, this message translates to:
  /// **'STEP {number}'**
  String templatesStepNumber(Object number);

  /// No description provided for @templatesBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get templatesBack;

  /// No description provided for @templatesFinishAddRoutine.
  ///
  /// In en, this message translates to:
  /// **'Finish and add to routine'**
  String get templatesFinishAddRoutine;

  /// No description provided for @templatesNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get templatesNextStep;

  /// No description provided for @templatesUniversalTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get templatesUniversalTitle;

  /// No description provided for @templatesUniversalSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search templates, panels, protocols…'**
  String get templatesUniversalSearchHint;

  /// No description provided for @templatesUniversalEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'No content in this category'**
  String get templatesUniversalEmptyCategory;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get categoriesArchive;

  /// No description provided for @categoriesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get categoriesEmptyTitle;

  /// No description provided for @categoriesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first category to get started.'**
  String get categoriesEmptyMessage;

  /// No description provided for @categoriesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search categories'**
  String get categoriesSearchHint;

  /// No description provided for @categoriesNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No match'**
  String get categoriesNoMatchTitle;

  /// No description provided for @categoriesNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search.'**
  String get categoriesNoMatchMessage;

  /// No description provided for @categoriesInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get categoriesInactive;

  /// No description provided for @categoriesBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get categoriesBuiltIn;

  /// No description provided for @categoriesUnarchived.
  ///
  /// In en, this message translates to:
  /// **'Category unarchived'**
  String get categoriesUnarchived;

  /// No description provided for @categoriesArchived.
  ///
  /// In en, this message translates to:
  /// **'Category archived'**
  String get categoriesArchived;

  /// No description provided for @categoriesActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Action failed'**
  String get categoriesActionFailed;

  /// No description provided for @categoriesLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load categories'**
  String get categoriesLoadFailedTitle;

  /// No description provided for @categoriesTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get categoriesTryAgain;

  /// No description provided for @categoriesNewCategory.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get categoriesNewCategory;

  /// No description provided for @categoriesFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get categoriesFieldTitle;

  /// No description provided for @categoriesFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get categoriesFieldType;

  /// No description provided for @categoriesTypeBoolean.
  ///
  /// In en, this message translates to:
  /// **'Boolean (done / not done)'**
  String get categoriesTypeBoolean;

  /// No description provided for @categoriesTypeNumeric.
  ///
  /// In en, this message translates to:
  /// **'Numeric (kg, min, ₺, count)'**
  String get categoriesTypeNumeric;

  /// No description provided for @categoriesTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get categoriesTypeText;

  /// No description provided for @categoriesTypeScale.
  ///
  /// In en, this message translates to:
  /// **'Scale (1-10, 0-5)'**
  String get categoriesTypeScale;

  /// No description provided for @categoriesFieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get categoriesFieldUnit;

  /// No description provided for @categoriesFieldMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get categoriesFieldMin;

  /// No description provided for @categoriesFieldMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get categoriesFieldMax;

  /// No description provided for @categoriesFieldColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categoriesFieldColor;

  /// No description provided for @categoriesFieldIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get categoriesFieldIcon;

  /// No description provided for @categoriesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get categoriesCancel;

  /// No description provided for @categoriesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get categoriesCreate;

  /// No description provided for @categoriesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get categoriesNameRequired;

  /// No description provided for @categoriesNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Name is already in use'**
  String get categoriesNameTaken;

  /// No description provided for @categoriesCreated.
  ///
  /// In en, this message translates to:
  /// **'Category created'**
  String get categoriesCreated;

  /// No description provided for @categoriesCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create category'**
  String get categoriesCreateFailed;

  /// No description provided for @categoriesTypeShortBoolean.
  ///
  /// In en, this message translates to:
  /// **'Boolean'**
  String get categoriesTypeShortBoolean;

  /// No description provided for @categoriesTypeShortScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get categoriesTypeShortScale;

  /// No description provided for @categoriesTypeShortNumeric.
  ///
  /// In en, this message translates to:
  /// **'Numeric'**
  String get categoriesTypeShortNumeric;

  /// No description provided for @categoriesDetailFallback.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoriesDetailFallback;

  /// No description provided for @categoriesNotFound.
  ///
  /// In en, this message translates to:
  /// **'Category not found'**
  String get categoriesNotFound;

  /// No description provided for @categoriesDetailHeader.
  ///
  /// In en, this message translates to:
  /// **'Category · {title}'**
  String categoriesDetailHeader(Object title);

  /// No description provided for @categoriesSectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get categoriesSectionDetails;

  /// No description provided for @categoriesActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get categoriesActive;

  /// No description provided for @categoriesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get categoriesSave;

  /// No description provided for @categoriesSectionLogs.
  ///
  /// In en, this message translates to:
  /// **'Log Entries'**
  String get categoriesSectionLogs;

  /// No description provided for @categoriesNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get categoriesNoEntries;

  /// No description provided for @categoriesSectionPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get categoriesSectionPlans;

  /// No description provided for @categoriesAddPlan.
  ///
  /// In en, this message translates to:
  /// **'Add plan'**
  String get categoriesAddPlan;

  /// No description provided for @categoriesNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No plans yet.'**
  String get categoriesNoPlans;

  /// No description provided for @categoriesYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get categoriesYes;

  /// No description provided for @categoriesNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get categoriesNo;

  /// No description provided for @categoriesSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String categoriesSourceLabel(Object source);

  /// No description provided for @categoriesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoriesFilterAll;

  /// No description provided for @categoriesCadenceDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get categoriesCadenceDaily;

  /// No description provided for @categoriesCadenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get categoriesCadenceWeekly;

  /// No description provided for @categoriesCadenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get categoriesCadenceMonthly;

  /// No description provided for @categoriesCadenceYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get categoriesCadenceYearly;

  /// No description provided for @categoriesFilterWithNotes.
  ///
  /// In en, this message translates to:
  /// **'With notes'**
  String get categoriesFilterWithNotes;

  /// No description provided for @categoriesFilterRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get categoriesFilterRecent;

  /// No description provided for @categoriesFilter7d.
  ///
  /// In en, this message translates to:
  /// **'7d'**
  String get categoriesFilter7d;

  /// No description provided for @categoriesFilter30d.
  ///
  /// In en, this message translates to:
  /// **'30d'**
  String get categoriesFilter30d;

  /// No description provided for @categoriesFilter90d.
  ///
  /// In en, this message translates to:
  /// **'90d'**
  String get categoriesFilter90d;

  /// No description provided for @categoriesSummaryCount.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get categoriesSummaryCount;

  /// No description provided for @categoriesSummaryTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get categoriesSummaryTotal;

  /// No description provided for @categoriesSummaryAvg.
  ///
  /// In en, this message translates to:
  /// **'Avg.'**
  String get categoriesSummaryAvg;

  /// No description provided for @categoriesNewEntry.
  ///
  /// In en, this message translates to:
  /// **'New Entry'**
  String get categoriesNewEntry;

  /// No description provided for @categoriesEditEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit Entry'**
  String get categoriesEditEntry;

  /// No description provided for @categoriesPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get categoriesPickDate;

  /// No description provided for @categoriesCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get categoriesCompleted;

  /// No description provided for @categoriesFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get categoriesFieldNote;

  /// No description provided for @categoriesFieldSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get categoriesFieldSource;

  /// No description provided for @categoriesDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get categoriesDeleteConfirmTitle;

  /// No description provided for @categoriesDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All entries under this category will be deleted.'**
  String get categoriesDeleteConfirmBody;

  /// No description provided for @categoriesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get categoriesDelete;

  /// No description provided for @categoriesNewPlan.
  ///
  /// In en, this message translates to:
  /// **'New Plan'**
  String get categoriesNewPlan;

  /// No description provided for @categoriesEditPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit Plan'**
  String get categoriesEditPlan;

  /// No description provided for @categoriesFieldCadence.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get categoriesFieldCadence;

  /// No description provided for @categoriesFieldDetailOptional.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get categoriesFieldDetailOptional;

  /// No description provided for @categoriesDeletePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete plan?'**
  String get categoriesDeletePlanTitle;

  /// No description provided for @categoriesDeletePlanBody.
  ///
  /// In en, this message translates to:
  /// **'This plan will be permanently deleted.'**
  String get categoriesDeletePlanBody;

  /// No description provided for @onboardingStepOf.
  ///
  /// In en, this message translates to:
  /// **'STEP {step} OF {total}'**
  String onboardingStepOf(Object step, Object total);

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingInitialize.
  ///
  /// In en, this message translates to:
  /// **'Initialize LifeOS'**
  String get onboardingInitialize;

  /// No description provided for @onboardingOptionalSuffix.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get onboardingOptionalSuffix;

  /// No description provided for @onboardingStepActorTitle.
  ///
  /// In en, this message translates to:
  /// **'The Actor'**
  String get onboardingStepActorTitle;

  /// No description provided for @onboardingStepActorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your biometrics are the baseline for every metric LifeOS computes.'**
  String get onboardingStepActorSubtitle;

  /// No description provided for @onboardingGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'GENDER'**
  String get onboardingGenderLabel;

  /// No description provided for @onboardingGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get onboardingGenderMale;

  /// No description provided for @onboardingGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get onboardingGenderFemale;

  /// No description provided for @onboardingAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get onboardingAgeLabel;

  /// No description provided for @onboardingUnitYears.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get onboardingUnitYears;

  /// No description provided for @onboardingHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get onboardingHeightLabel;

  /// No description provided for @onboardingUnitCm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get onboardingUnitCm;

  /// No description provided for @onboardingUnitFt.
  ///
  /// In en, this message translates to:
  /// **'ft'**
  String get onboardingUnitFt;

  /// No description provided for @onboardingWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get onboardingWeightLabel;

  /// No description provided for @onboardingUnitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get onboardingUnitKg;

  /// No description provided for @onboardingUnitLb.
  ///
  /// In en, this message translates to:
  /// **'lb'**
  String get onboardingUnitLb;

  /// No description provided for @onboardingStepEngineTitle.
  ///
  /// In en, this message translates to:
  /// **'The Engine'**
  String get onboardingStepEngineTitle;

  /// No description provided for @onboardingStepEngineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active conditions, medications, and supplements — used to keep AI advice safe and tailored.'**
  String get onboardingStepEngineSubtitle;

  /// No description provided for @onboardingConditionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Medical conditions'**
  String get onboardingConditionsLabel;

  /// No description provided for @onboardingConditionsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. asthma, hypertension'**
  String get onboardingConditionsHint;

  /// No description provided for @onboardingMedicationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Active medications'**
  String get onboardingMedicationsLabel;

  /// No description provided for @onboardingMedicationNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Medication name'**
  String get onboardingMedicationNamePlaceholder;

  /// No description provided for @onboardingMedicationDosePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Dose (e.g. 10 mg)'**
  String get onboardingMedicationDosePlaceholder;

  /// No description provided for @onboardingMedicationFreqPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Frequency (e.g. 1×/day)'**
  String get onboardingMedicationFreqPlaceholder;

  /// No description provided for @onboardingSupplementsLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplements'**
  String get onboardingSupplementsLabel;

  /// No description provided for @onboardingSupplementNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Supplement name'**
  String get onboardingSupplementNamePlaceholder;

  /// No description provided for @onboardingSupplementFreqPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Frequency (e.g. daily)'**
  String get onboardingSupplementFreqPlaceholder;

  /// No description provided for @onboardingAllergiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get onboardingAllergiesLabel;

  /// No description provided for @onboardingAllergiesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. peanuts, penicillin'**
  String get onboardingAllergiesHint;

  /// No description provided for @onboardingStepMotionTitle.
  ///
  /// In en, this message translates to:
  /// **'The Motion'**
  String get onboardingStepMotionTitle;

  /// No description provided for @onboardingStepMotionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set your activity baseline and the days you reliably train.'**
  String get onboardingStepMotionSubtitle;

  /// No description provided for @onboardingActivityLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'ACTIVITY LEVEL'**
  String get onboardingActivityLevelLabel;

  /// No description provided for @onboardingActivitySedentary.
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get onboardingActivitySedentary;

  /// No description provided for @onboardingActivitySedentaryDesc.
  ///
  /// In en, this message translates to:
  /// **'Desk work, mostly seated.'**
  String get onboardingActivitySedentaryDesc;

  /// No description provided for @onboardingActivityLight.
  ///
  /// In en, this message translates to:
  /// **'Lightly active'**
  String get onboardingActivityLight;

  /// No description provided for @onboardingActivityLightDesc.
  ///
  /// In en, this message translates to:
  /// **'1–3 light sessions/week.'**
  String get onboardingActivityLightDesc;

  /// No description provided for @onboardingActivityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderately active'**
  String get onboardingActivityModerate;

  /// No description provided for @onboardingActivityModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'3–5 moderate sessions/week.'**
  String get onboardingActivityModerateDesc;

  /// No description provided for @onboardingActivityVery.
  ///
  /// In en, this message translates to:
  /// **'Very active'**
  String get onboardingActivityVery;

  /// No description provided for @onboardingActivityVeryDesc.
  ///
  /// In en, this message translates to:
  /// **'6+ intense sessions/week.'**
  String get onboardingActivityVeryDesc;

  /// No description provided for @onboardingActivitySuper.
  ///
  /// In en, this message translates to:
  /// **'Super active'**
  String get onboardingActivitySuper;

  /// No description provided for @onboardingActivitySuperDesc.
  ///
  /// In en, this message translates to:
  /// **'Athlete / physical job.'**
  String get onboardingActivitySuperDesc;

  /// No description provided for @onboardingWorkoutDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'WORKOUT DAYS'**
  String get onboardingWorkoutDaysLabel;

  /// No description provided for @onboardingDayMon.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get onboardingDayMon;

  /// No description provided for @onboardingDayTue.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get onboardingDayTue;

  /// No description provided for @onboardingDayWed.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get onboardingDayWed;

  /// No description provided for @onboardingDayThu.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get onboardingDayThu;

  /// No description provided for @onboardingDayFri.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get onboardingDayFri;

  /// No description provided for @onboardingDaySat.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get onboardingDaySat;

  /// No description provided for @onboardingDaySun.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get onboardingDaySun;

  /// No description provided for @onboardingStepRechargeTitle.
  ///
  /// In en, this message translates to:
  /// **'The Recharge'**
  String get onboardingStepRechargeTitle;

  /// No description provided for @onboardingStepRechargeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quality sleep is the foundation of every other metric.'**
  String get onboardingStepRechargeSubtitle;

  /// No description provided for @onboardingSleepTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target sleep duration'**
  String get onboardingSleepTargetLabel;

  /// No description provided for @onboardingUnitHours.
  ///
  /// In en, this message translates to:
  /// **'hrs'**
  String get onboardingUnitHours;

  /// No description provided for @onboardingScheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULE'**
  String get onboardingScheduleLabel;

  /// No description provided for @onboardingBedtimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get onboardingBedtimeLabel;

  /// No description provided for @onboardingWakeUpLabel.
  ///
  /// In en, this message translates to:
  /// **'Wake up'**
  String get onboardingWakeUpLabel;

  /// No description provided for @onboardingStepNorthStarTitle.
  ///
  /// In en, this message translates to:
  /// **'The North Star'**
  String get onboardingStepNorthStarTitle;

  /// No description provided for @onboardingStepNorthStarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your direction. We will compute the rest.'**
  String get onboardingStepNorthStarSubtitle;

  /// No description provided for @onboardingGoalLose.
  ///
  /// In en, this message translates to:
  /// **'Lose'**
  String get onboardingGoalLose;

  /// No description provided for @onboardingGoalLoseDesc.
  ///
  /// In en, this message translates to:
  /// **'Sustained caloric deficit while preserving lean mass.'**
  String get onboardingGoalLoseDesc;

  /// No description provided for @onboardingGoalMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain'**
  String get onboardingGoalMaintain;

  /// No description provided for @onboardingGoalMaintainDesc.
  ///
  /// In en, this message translates to:
  /// **'Steady weight, focus on performance and recovery.'**
  String get onboardingGoalMaintainDesc;

  /// No description provided for @onboardingGoalGain.
  ///
  /// In en, this message translates to:
  /// **'Gain'**
  String get onboardingGoalGain;

  /// No description provided for @onboardingGoalGainDesc.
  ///
  /// In en, this message translates to:
  /// **'Surplus aimed at muscle hypertrophy.'**
  String get onboardingGoalGainDesc;

  /// No description provided for @onboardingDailyFuelLabel.
  ///
  /// In en, this message translates to:
  /// **'YOUR DAILY FUEL'**
  String get onboardingDailyFuelLabel;

  /// No description provided for @onboardingDailyCalories.
  ///
  /// In en, this message translates to:
  /// **'{calories} kcal'**
  String onboardingDailyCalories(Object calories);

  /// No description provided for @onboardingBmrLabel.
  ///
  /// In en, this message translates to:
  /// **'BMR'**
  String get onboardingBmrLabel;

  /// No description provided for @onboardingTdeeLabel.
  ///
  /// In en, this message translates to:
  /// **'TDEE'**
  String get onboardingTdeeLabel;

  /// No description provided for @onboardingProteinLabel.
  ///
  /// In en, this message translates to:
  /// **'PROTEIN'**
  String get onboardingProteinLabel;

  /// No description provided for @onboardingProteinGrams.
  ///
  /// In en, this message translates to:
  /// **'{grams} g'**
  String onboardingProteinGrams(Object grams);

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password for your account.'**
  String get resetPasswordBody;

  /// No description provided for @resetPasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get resetPasswordSubmit;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated.'**
  String get resetPasswordSuccess;

  /// No description provided for @resetPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the password. Please try again.'**
  String get resetPasswordFailed;

  /// No description provided for @authErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your connection and try again.'**
  String get authErrorOffline;

  /// No description provided for @authErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts in a short time. To protect accounts we pause new tries for a few minutes. Check the address and password, then try again; a mail that was asked for may take up to an hour.'**
  String get authErrorRateLimited;

  /// No description provided for @authErrorRateLimitedMail.
  ///
  /// In en, this message translates to:
  /// **'Too many mails were asked for in a short time. To protect accounts we pause new requests for a while. Check your inbox and spam folder; you can ask for a new mail later, at the latest in an hour.'**
  String get authErrorRateLimitedMail;

  /// No description provided for @authErrorEmailUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email before signing in.'**
  String get authErrorEmailUnconfirmed;

  /// No description provided for @authErrorRecoveryExpired.
  ///
  /// In en, this message translates to:
  /// **'This reset link has expired or was already used. Request a new link.'**
  String get authErrorRecoveryExpired;

  /// No description provided for @authErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again.'**
  String get authErrorSessionExpired;

  /// No description provided for @authErrorSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'You were signed out. Your records are still on this phone. Sign in to the same account to see them.'**
  String get authErrorSessionEnded;

  /// No description provided for @authErrorSessionChanged.
  ///
  /// In en, this message translates to:
  /// **'Your session changed. Open a new reset link to continue.'**
  String get authErrorSessionChanged;

  /// No description provided for @authErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete this request. Try again.'**
  String get authErrorUnavailable;

  /// No description provided for @authErrorCaptchaFailed.
  ///
  /// In en, this message translates to:
  /// **'The security check didn\'t pass. Try again.'**
  String get authErrorCaptchaFailed;

  /// No description provided for @authCaptchaLabel.
  ///
  /// In en, this message translates to:
  /// **'Security check'**
  String get authCaptchaLabel;

  /// No description provided for @authCheckEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authCheckEmailTitle;

  /// No description provided for @authCheckEmailBody.
  ///
  /// In en, this message translates to:
  /// **'If {email} can be used for a new account, a confirmation link is on its way. Open it to finish setting up your account. Already have an account with this address? Sign in or reset your password.'**
  String authCheckEmailBody(Object email);

  /// No description provided for @authCheckEmailResend.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get authCheckEmailResend;

  /// No description provided for @authCheckEmailResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} s'**
  String authCheckEmailResendIn(int seconds);

  /// No description provided for @authCheckEmailResent.
  ///
  /// In en, this message translates to:
  /// **'If this address can receive a link, it is on its way.'**
  String get authCheckEmailResent;

  /// No description provided for @authCheckEmailUnconfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm {email} first: open the link in the mail we sent. If it did not come or has expired, ask for a new one below.'**
  String authCheckEmailUnconfirmedBody(Object email);

  /// No description provided for @authCheckEmailChange.
  ///
  /// In en, this message translates to:
  /// **'Use a different address'**
  String get authCheckEmailChange;

  /// No description provided for @authLinkWorking.
  ///
  /// In en, this message translates to:
  /// **'Opening your link…'**
  String get authLinkWorking;

  /// No description provided for @authLinkSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch accounts?'**
  String get authLinkSwitchTitle;

  /// No description provided for @authLinkSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in as {email}. This link signs in the account it was sent to and signs you out on this phone. Only open it if you asked for this email.'**
  String authLinkSwitchBody(Object email);

  /// No description provided for @authLinkSwitchConfirm.
  ///
  /// In en, this message translates to:
  /// **'Open the link'**
  String get authLinkSwitchConfirm;

  /// No description provided for @authLinkConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email confirmed'**
  String get authLinkConfirmedTitle;

  /// No description provided for @authLinkConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in as {email}.'**
  String authLinkConfirmedBody(Object email);

  /// No description provided for @authLinkFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'This link didn\'t work'**
  String get authLinkFailedTitle;

  /// No description provided for @authLinkExpired.
  ///
  /// In en, this message translates to:
  /// **'It has expired or was already used. If your email is already confirmed, just sign in. Otherwise, send yourself a new email.'**
  String get authLinkExpired;

  /// No description provided for @authLinkDamaged.
  ///
  /// In en, this message translates to:
  /// **'It is incomplete, damaged or not from LifeOS. Open it straight from our email, or send yourself a new one.'**
  String get authLinkDamaged;

  /// No description provided for @authLinkSendConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Send a new confirmation email'**
  String get authLinkSendConfirmation;

  /// No description provided for @authLinkSendReset.
  ///
  /// In en, this message translates to:
  /// **'Send a new reset email'**
  String get authLinkSendReset;

  /// No description provided for @authLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account that needs it, a new email is on its way.'**
  String authLinkSent(Object email);

  /// No description provided for @authErrorNotInThisVersion.
  ///
  /// In en, this message translates to:
  /// **'Account sign-in isn\'t available in this version. Your data stays on this phone.'**
  String get authErrorNotInThisVersion;

  /// No description provided for @onb2HeroTitle.
  ///
  /// In en, this message translates to:
  /// **'An AI that sees your whole life.'**
  String get onb2HeroTitle;

  /// Shown instead of onb2HeroTitle while online AI is not available (no AI promise).
  ///
  /// In en, this message translates to:
  /// **'Your whole life, in one place.'**
  String get onb2HeroTitleNoAi;

  /// No description provided for @onb2HeroQuote.
  ///
  /// In en, this message translates to:
  /// **'Local logging. Manual entries work offline.'**
  String get onb2HeroQuote;

  /// No description provided for @onb2Proof1T.
  ///
  /// In en, this message translates to:
  /// **'Local records'**
  String get onb2Proof1T;

  /// No description provided for @onb2Proof1D.
  ///
  /// In en, this message translates to:
  /// **'Keep daily records on your device. Cloud sync is optional.'**
  String get onb2Proof1D;

  /// No description provided for @onb2Proof2T.
  ///
  /// In en, this message translates to:
  /// **'No account'**
  String get onb2Proof2T;

  /// No description provided for @onb2Proof2D.
  ///
  /// In en, this message translates to:
  /// **'No email. Full use from the first second.'**
  String get onb2Proof2D;

  /// No description provided for @onb2Proof3T.
  ///
  /// In en, this message translates to:
  /// **'AI with your approval'**
  String get onb2Proof3T;

  /// No description provided for @onb2Proof3D.
  ///
  /// In en, this message translates to:
  /// **'When online AI is available, review the exact text and named provider before sending.'**
  String get onb2Proof3D;

  /// No description provided for @onb2Disclaimer.
  ///
  /// In en, this message translates to:
  /// **'LifeOS is not a medical app; it does not diagnose or treat. Patterns shown are correlations, not causation.'**
  String get onb2Disclaimer;

  /// No description provided for @onb2DisclaimerAck.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get onb2DisclaimerAck;

  /// No description provided for @onb2Start.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onb2Start;

  /// No description provided for @onboardingPhoneEnough.
  ///
  /// In en, this message translates to:
  /// **'A smartwatch isn\'t required — LifeOS works fully with your phone\'s data and what you log by hand.'**
  String get onboardingPhoneEnough;

  /// No description provided for @onboardingAhaExampleTag.
  ///
  /// In en, this message translates to:
  /// **'EXAMPLE INSIGHT'**
  String get onboardingAhaExampleTag;

  /// No description provided for @onboardingAhaExampleInsight.
  ///
  /// In en, this message translates to:
  /// **'In weeks your sleep drops below 6 hours, your spending rises by 23%.'**
  String get onboardingAhaExampleInsight;

  /// No description provided for @onboardingAhaExampleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'LifeOS looks for relationships in the data you choose to log. This is an illustrative example, not a prediction; finding a pattern depends on sufficient overlapping data and is not guaranteed.'**
  String get onboardingAhaExampleSubtitle;

  /// No description provided for @onb2IntentTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you most want to improve right now?'**
  String get onb2IntentTitle;

  /// No description provided for @onb2IntentSub.
  ///
  /// In en, this message translates to:
  /// **'Pick one — your twin starts here. You can always change it later.'**
  String get onb2IntentSub;

  /// No description provided for @onb2IntentSleep.
  ///
  /// In en, this message translates to:
  /// **'Better sleep'**
  String get onb2IntentSleep;

  /// No description provided for @onb2IntentSleepD.
  ///
  /// In en, this message translates to:
  /// **'Rhythm + rest'**
  String get onb2IntentSleepD;

  /// No description provided for @onb2IntentEnergy.
  ///
  /// In en, this message translates to:
  /// **'More energy'**
  String get onb2IntentEnergy;

  /// No description provided for @onb2IntentEnergyD.
  ///
  /// In en, this message translates to:
  /// **'Movement + nutrition'**
  String get onb2IntentEnergyD;

  /// No description provided for @onb2IntentMoney.
  ///
  /// In en, this message translates to:
  /// **'Money control'**
  String get onb2IntentMoney;

  /// No description provided for @onb2IntentMoneyD.
  ///
  /// In en, this message translates to:
  /// **'Budget + savings'**
  String get onb2IntentMoneyD;

  /// No description provided for @onb2IntentFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus & learning'**
  String get onb2IntentFocus;

  /// No description provided for @onb2IntentFocusD.
  ///
  /// In en, this message translates to:
  /// **'Deep work'**
  String get onb2IntentFocusD;

  /// No description provided for @onb2IntentHabit.
  ///
  /// In en, this message translates to:
  /// **'Habit consistency'**
  String get onb2IntentHabit;

  /// No description provided for @onb2IntentHabitD.
  ///
  /// In en, this message translates to:
  /// **'Routine + streak'**
  String get onb2IntentHabitD;

  /// No description provided for @onb2IntentBalance.
  ///
  /// In en, this message translates to:
  /// **'Overall balance'**
  String get onb2IntentBalance;

  /// No description provided for @onb2IntentBalanceD.
  ///
  /// In en, this message translates to:
  /// **'A bit of everything'**
  String get onb2IntentBalanceD;

  /// No description provided for @onb2SkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onb2SkipForNow;

  /// No description provided for @onb2Continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onb2Continue;

  /// No description provided for @onb2ContextTitle.
  ///
  /// In en, this message translates to:
  /// **'A few light questions.'**
  String get onb2ContextTitle;

  /// No description provided for @onb2ContextSub.
  ///
  /// In en, this message translates to:
  /// **'Heavy stuff (meds, biometrics) comes later — when you first use that feature.'**
  String get onb2ContextSub;

  /// No description provided for @onb2BedtimeQ.
  ///
  /// In en, this message translates to:
  /// **'When do you usually go to bed?'**
  String get onb2BedtimeQ;

  /// No description provided for @onb2BedBefore22.
  ///
  /// In en, this message translates to:
  /// **'Before 22:00'**
  String get onb2BedBefore22;

  /// No description provided for @onb2BedAfter01.
  ///
  /// In en, this message translates to:
  /// **'After 01:00'**
  String get onb2BedAfter01;

  /// No description provided for @onb2WakeQ.
  ///
  /// In en, this message translates to:
  /// **'Wake-up goal?'**
  String get onb2WakeQ;

  /// No description provided for @onb2WakeVariable.
  ///
  /// In en, this message translates to:
  /// **'varies'**
  String get onb2WakeVariable;

  /// No description provided for @onb2SleepTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target sleep'**
  String get onb2SleepTargetLabel;

  /// No description provided for @onb2SkipStep.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onb2SkipStep;

  /// No description provided for @onb2TwinForming.
  ///
  /// In en, this message translates to:
  /// **'Your twin is forming.'**
  String get onb2TwinForming;

  /// No description provided for @onb2TwinFormingSub.
  ///
  /// In en, this message translates to:
  /// **'Weaving a real start from your choices.'**
  String get onb2TwinFormingSub;

  /// No description provided for @onb2SeedRoutineSub.
  ///
  /// In en, this message translates to:
  /// **'3 steps · daily'**
  String get onb2SeedRoutineSub;

  /// No description provided for @onb2SeedTrackingT.
  ///
  /// In en, this message translates to:
  /// **'Tracking is ready'**
  String get onb2SeedTrackingT;

  /// No description provided for @onb2SeedTrackingD.
  ///
  /// In en, this message translates to:
  /// **'Quick add and manual entries'**
  String get onb2SeedTrackingD;

  /// No description provided for @onb2SeedInsightT.
  ///
  /// In en, this message translates to:
  /// **'First insight goal'**
  String get onb2SeedInsightT;

  /// No description provided for @onb2SeedInsightD.
  ///
  /// In en, this message translates to:
  /// **'Your first pattern with 14 days of data'**
  String get onb2SeedInsightD;

  /// No description provided for @onb2Ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get onb2Ready;

  /// No description provided for @onb2RoutineSleep.
  ///
  /// In en, this message translates to:
  /// **'Evening wind-down'**
  String get onb2RoutineSleep;

  /// No description provided for @onb2RoutineEnergy.
  ///
  /// In en, this message translates to:
  /// **'Morning energy routine'**
  String get onb2RoutineEnergy;

  /// No description provided for @onb2RoutineMoney.
  ///
  /// In en, this message translates to:
  /// **'Evening spend log'**
  String get onb2RoutineMoney;

  /// No description provided for @onb2RoutineFocus.
  ///
  /// In en, this message translates to:
  /// **'Deep focus block'**
  String get onb2RoutineFocus;

  /// No description provided for @onb2RoutineHabit.
  ///
  /// In en, this message translates to:
  /// **'Daily anchor routine'**
  String get onb2RoutineHabit;

  /// No description provided for @onb2RoutineBalance.
  ///
  /// In en, this message translates to:
  /// **'Evening balance routine'**
  String get onb2RoutineBalance;

  /// No description provided for @onb2FirstTouchTitle.
  ///
  /// In en, this message translates to:
  /// **'One tap for today.'**
  String get onb2FirstTouchTitle;

  /// No description provided for @onb2FirstTouchSub.
  ///
  /// In en, this message translates to:
  /// **'Log your water — this is where your twin starts learning.'**
  String get onb2FirstTouchSub;

  /// No description provided for @onb2WaterCup.
  ///
  /// In en, this message translates to:
  /// **'A glass of water'**
  String get onb2WaterCup;

  /// No description provided for @onb2WaterHint.
  ///
  /// In en, this message translates to:
  /// **'Fill as you drink · goal 2.5 L'**
  String get onb2WaterHint;

  /// No description provided for @onb2FirstLogCelebrate.
  ///
  /// In en, this message translates to:
  /// **'Your selected amount is saved when you tap Continue.'**
  String get onb2FirstLogCelebrate;

  /// No description provided for @onb2WaterRecorded.
  ///
  /// In en, this message translates to:
  /// **'This amount has been recorded. Continuing won\'t add it again.'**
  String get onb2WaterRecorded;

  /// No description provided for @onb2DoLater.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do it later'**
  String get onb2DoLater;

  /// No description provided for @onb2NotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Want a reminder for your evening routine?'**
  String get onb2NotifTitle;

  /// No description provided for @onb2NotifSub.
  ///
  /// In en, this message translates to:
  /// **'In your mentor\'s voice, at most 1 a day. Turn it off any time.'**
  String get onb2NotifSub;

  /// No description provided for @onb2NotifPreviewApp.
  ///
  /// In en, this message translates to:
  /// **'LifeOS · Mentor'**
  String get onb2NotifPreviewApp;

  /// No description provided for @onb2NotifFootnote.
  ///
  /// In en, this message translates to:
  /// **'No spam. One gentle nudge, only at your routine\'s time.'**
  String get onb2NotifFootnote;

  /// No description provided for @privacyHookPermissionMicro.
  ///
  /// In en, this message translates to:
  /// **'Reminders are scheduled on your device — nothing about them leaves it.'**
  String get privacyHookPermissionMicro;

  /// No description provided for @onb2NotifDecline.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onb2NotifDecline;

  /// No description provided for @onb2NotifAccept.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get onb2NotifAccept;

  /// No description provided for @onb2PaywallTitle.
  ///
  /// In en, this message translates to:
  /// **'One app for all three?'**
  String get onb2PaywallTitle;

  /// No description provided for @onb2PaywallSub.
  ///
  /// In en, this message translates to:
  /// **'Health, money and learning in one place. Start with Free and explore Premium options.'**
  String get onb2PaywallSub;

  /// No description provided for @onb2FreeFeatures.
  ///
  /// In en, this message translates to:
  /// **'5 domains · quick add · weekly digest · 5 active routines'**
  String get onb2FreeFeatures;

  /// No description provided for @onb2ProFeatures.
  ///
  /// In en, this message translates to:
  /// **'More routines · optional online AI when available, with per-request text approval · cross-domain patterns · monthly summaries'**
  String get onb2ProFeatures;

  /// Shown instead of onb2ProFeatures while online AI is not available (no AI promise).
  ///
  /// In en, this message translates to:
  /// **'More routines · cross-domain patterns · monthly summaries'**
  String get onb2ProFeaturesNoAi;

  /// No description provided for @onb2ContinueFree.
  ///
  /// In en, this message translates to:
  /// **'Continue with Free'**
  String get onb2ContinueFree;

  /// No description provided for @onb2TryPro.
  ///
  /// In en, this message translates to:
  /// **'Explore Premium'**
  String get onb2TryPro;

  /// No description provided for @todayNowKickerRoutine.
  ///
  /// In en, this message translates to:
  /// **'NOW · ROUTINE'**
  String get todayNowKickerRoutine;

  /// No description provided for @todayNowKickerBreak.
  ///
  /// In en, this message translates to:
  /// **'NOW · TAKE A BREATH'**
  String get todayNowKickerBreak;

  /// No description provided for @todayNowKickerEvening.
  ///
  /// In en, this message translates to:
  /// **'NOW · END OF DAY'**
  String get todayNowKickerEvening;

  /// No description provided for @todayNowMoodSub.
  ///
  /// In en, this message translates to:
  /// **'midday check-in · 10 seconds'**
  String get todayNowMoodSub;

  /// No description provided for @todayNowEveningTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell your day in 5 minutes.'**
  String get todayNowEveningTitle;

  /// No description provided for @todayNowEveningSub.
  ///
  /// In en, this message translates to:
  /// **'Z-Report · voice or text'**
  String get todayNowEveningSub;

  /// No description provided for @todayNowStartZ.
  ///
  /// In en, this message translates to:
  /// **'Start Z-Report'**
  String get todayNowStartZ;

  /// No description provided for @todayNowTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get todayNowTomorrow;

  /// No description provided for @todayNowComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get todayNowComplete;

  /// No description provided for @todayNowSnooze.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get todayNowSnooze;

  /// No description provided for @todayNowAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done for today — just watch the pulse.'**
  String get todayNowAllDone;

  /// No description provided for @todayNowTodayTag.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get todayNowTodayTag;

  /// No description provided for @todaySectionPulse.
  ///
  /// In en, this message translates to:
  /// **'Domain pulse'**
  String get todaySectionPulse;

  /// No description provided for @todayArchiveRow.
  ///
  /// In en, this message translates to:
  /// **'Archive — past days'**
  String get todayArchiveRow;

  /// No description provided for @pw2Hero.
  ///
  /// In en, this message translates to:
  /// **'Health, money and learning — one twin.'**
  String get pw2Hero;

  /// No description provided for @pw2HeroSub.
  ///
  /// In en, this message translates to:
  /// **'The free tier remains available. Premium adds analysis and connection features.'**
  String get pw2HeroSub;

  /// No description provided for @pw2TableTitle.
  ///
  /// In en, this message translates to:
  /// **'Honest comparison'**
  String get pw2TableTitle;

  /// No description provided for @pw2RowDomains.
  ///
  /// In en, this message translates to:
  /// **'5-domain basic tracking'**
  String get pw2RowDomains;

  /// No description provided for @pw2RowQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get pw2RowQuickAdd;

  /// No description provided for @pw2RowWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly digest'**
  String get pw2RowWeekly;

  /// No description provided for @pw2RowRoutines.
  ///
  /// In en, this message translates to:
  /// **'Active routines'**
  String get pw2RowRoutines;

  /// No description provided for @pw2RowTrackers.
  ///
  /// In en, this message translates to:
  /// **'Custom measurements'**
  String get pw2RowTrackers;

  /// No description provided for @pw2RowAiJournal.
  ///
  /// In en, this message translates to:
  /// **'Optional online AI journal analysis, when available'**
  String get pw2RowAiJournal;

  /// No description provided for @pw2RowCross.
  ///
  /// In en, this message translates to:
  /// **'Cross-domain correlations'**
  String get pw2RowCross;

  /// No description provided for @pw2RowHealth.
  ///
  /// In en, this message translates to:
  /// **'HealthKit / Health Connect'**
  String get pw2RowHealth;

  /// No description provided for @pw2RowMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly digest'**
  String get pw2RowMonthly;

  /// No description provided for @pw2RowVoiceZ.
  ///
  /// In en, this message translates to:
  /// **'Voice Z-Report'**
  String get pw2RowVoiceZ;

  /// No description provided for @pw2RowAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Advanced analytics'**
  String get pw2RowAnalytics;

  /// No description provided for @pw2RowExport.
  ///
  /// In en, this message translates to:
  /// **'Data export'**
  String get pw2RowExport;

  /// No description provided for @pw2TrialTitle.
  ///
  /// In en, this message translates to:
  /// **'14-day trial · what happens when'**
  String get pw2TrialTitle;

  /// No description provided for @pw2TrialNoSurprise.
  ///
  /// In en, this message translates to:
  /// **'No surprises. Dates are clear.'**
  String get pw2TrialNoSurprise;

  /// No description provided for @pw2TrialN1T.
  ///
  /// In en, this message translates to:
  /// **'Today · full access'**
  String get pw2TrialN1T;

  /// No description provided for @pw2TrialN1D.
  ///
  /// In en, this message translates to:
  /// **'{date} · all Pro features'**
  String pw2TrialN1D(Object date);

  /// No description provided for @pw2TrialN2T.
  ///
  /// In en, this message translates to:
  /// **'Day 12 · still free'**
  String get pw2TrialN2T;

  /// No description provided for @pw2TrialN2D.
  ///
  /// In en, this message translates to:
  /// **'{date} · 2 days left — cancel any time in the store'**
  String pw2TrialN2D(Object date);

  /// No description provided for @pw2TrialN3T.
  ///
  /// In en, this message translates to:
  /// **'Day 14 · billing starts'**
  String get pw2TrialN3T;

  /// No description provided for @pw2TrialN3D.
  ///
  /// In en, this message translates to:
  /// **'{date} · the store charges unless you cancel'**
  String pw2TrialN3D(Object date);

  /// No description provided for @pw2TrialCta.
  ///
  /// In en, this message translates to:
  /// **'Try 14 days free'**
  String get pw2TrialCta;

  /// No description provided for @pw2OfferConfirmationNote.
  ///
  /// In en, this message translates to:
  /// **'Before you confirm, the store shows the price, billing terms and any offer available to you.'**
  String get pw2OfferConfirmationNote;

  /// No description provided for @pw2GoPro.
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get pw2GoPro;

  /// No description provided for @pw2AlreadyPremium.
  ///
  /// In en, this message translates to:
  /// **'You\'re already Premium'**
  String get pw2AlreadyPremium;

  /// No description provided for @restoreRefusedOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'This purchase belongs to another LifeOS account. Sign in to that account to use it.'**
  String get restoreRefusedOtherAccount;

  /// No description provided for @restoreRefusedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your LifeOS account, then restore again.'**
  String get restoreRefusedSignIn;

  /// No description provided for @restoreRefusedNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The store did not confirm an active purchase for this account.'**
  String get restoreRefusedNotConfirmed;

  /// No description provided for @restoreRefusedUnreachable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check the purchase right now. Nothing has changed. Try again later.'**
  String get restoreRefusedUnreachable;

  /// No description provided for @onb2PlusActive.
  ///
  /// In en, this message translates to:
  /// **'Your Plus plan is active'**
  String get onb2PlusActive;

  /// No description provided for @paywallPlusTitle.
  ///
  /// In en, this message translates to:
  /// **'You have the Plus plan. It includes:'**
  String get paywallPlusTitle;

  /// No description provided for @paywallPlusOther.
  ///
  /// In en, this message translates to:
  /// **'The other functions are part of Premium. To switch, cancel Plus in your store. When it has run out, you can start Premium here.'**
  String get paywallPlusOther;

  /// No description provided for @paywallManageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get paywallManageSubscription;

  /// No description provided for @pw2GoPlus.
  ///
  /// In en, this message translates to:
  /// **'Go Plus'**
  String get pw2GoPlus;

  /// No description provided for @pw2PriceCaption.
  ///
  /// In en, this message translates to:
  /// **'{price}/mo · renews automatically · cancel anytime'**
  String pw2PriceCaption(Object price);

  /// No description provided for @pw2PriceCaptionYearly.
  ///
  /// In en, this message translates to:
  /// **'{price}/yr · renews automatically · cancel anytime'**
  String pw2PriceCaptionYearly(Object price);

  /// No description provided for @pw2PeriodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get pw2PeriodMonthly;

  /// No description provided for @pw2PeriodYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get pw2PeriodYearly;

  /// No description provided for @pw2YearlySavings.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String pw2YearlySavings(Object percent);

  /// No description provided for @pw2YearlyTrialNote.
  ///
  /// In en, this message translates to:
  /// **'The free trial applies to monthly plans — the yearly plan starts right away.'**
  String get pw2YearlyTrialNote;

  /// No description provided for @pw2NoTrialNote.
  ///
  /// In en, this message translates to:
  /// **'No trial on this product — but Free is always full and unlimited. Try it first if you like.'**
  String get pw2NoTrialNote;

  /// No description provided for @pw2StoreFailMsg.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the store. Prices didn\'t load — check your connection.'**
  String get pw2StoreFailMsg;

  /// No description provided for @pw2CtaWaitsPrice.
  ///
  /// In en, this message translates to:
  /// **'activates once the price loads'**
  String get pw2CtaWaitsPrice;

  /// No description provided for @pw2FreeWorks.
  ///
  /// In en, this message translates to:
  /// **'Free always works in full, forever — even if prices fail to load.'**
  String get pw2FreeWorks;

  /// No description provided for @pw2FreePrice.
  ///
  /// In en, this message translates to:
  /// **'₺0'**
  String get pw2FreePrice;

  /// No description provided for @privacyHook5.
  ///
  /// In en, this message translates to:
  /// **'Your plan does not turn on cloud sync. Optional connections are managed separately in your settings.'**
  String get privacyHook5;

  /// No description provided for @paywallFreeTierPromise.
  ///
  /// In en, this message translates to:
  /// **'The free tier will never be pulled out from under you — what\'s free today stays free.'**
  String get paywallFreeTierPromise;

  /// No description provided for @twinStateEmpty.
  ///
  /// In en, this message translates to:
  /// **'We\'re just meeting. I\'ll sharpen as you feed me.'**
  String get twinStateEmpty;

  /// No description provided for @twinStateSparse.
  ///
  /// In en, this message translates to:
  /// **'I\'m taking shape — a few more days.'**
  String get twinStateSparse;

  /// No description provided for @twinStateRich.
  ///
  /// In en, this message translates to:
  /// **'I know you well now. Anything you want to ask?'**
  String get twinStateRich;

  /// No description provided for @twinStateDormant.
  ///
  /// In en, this message translates to:
  /// **'I\'m here, I\'ll wait. Come back when you\'re ready.'**
  String get twinStateDormant;

  /// No description provided for @twinLabel.
  ///
  /// In en, this message translates to:
  /// **'YOUR TWIN'**
  String get twinLabel;

  /// No description provided for @healthConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your health data'**
  String get healthConnectTitle;

  /// No description provided for @healthConnectBody.
  ///
  /// In en, this message translates to:
  /// **'Read the steps, sleep and workouts you allow from {source}. You control access in your device\'s health settings.'**
  String healthConnectBody(String source);

  /// No description provided for @healthConnectCta.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get healthConnectCta;

  /// No description provided for @healthConnectConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get healthConnectConnected;

  /// No description provided for @healthConnectAppleRequestCompleted.
  ///
  /// In en, this message translates to:
  /// **'Access request completed'**
  String get healthConnectAppleRequestCompleted;

  /// No description provided for @healthConnectAppleReadAccessHint.
  ///
  /// In en, this message translates to:
  /// **'Manage read access in Apple Health. LifeOS cannot check which data types you allowed.'**
  String get healthConnectAppleReadAccessHint;

  /// No description provided for @healthConnectSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get healthConnectSyncNow;

  /// No description provided for @healthConnectSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get healthConnectSyncing;

  /// No description provided for @healthConnectStepsToday.
  ///
  /// In en, this message translates to:
  /// **'{steps} steps today'**
  String healthConnectStepsToday(String steps);

  /// No description provided for @healthConnectDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission needed — enable health access in Settings.'**
  String get healthConnectDenied;

  /// No description provided for @healthPhoneEnough.
  ///
  /// In en, this message translates to:
  /// **'No wearable? LifeOS works fully with just your phone.'**
  String get healthPhoneEnough;

  /// No description provided for @privacyHook2.
  ///
  /// In en, this message translates to:
  /// **'Track health, habits and routines in one place. Health access and cloud sync are optional; available features depend on your device and permissions.'**
  String get privacyHook2;

  /// No description provided for @healthSourceApple.
  ///
  /// In en, this message translates to:
  /// **'Apple Health'**
  String get healthSourceApple;

  /// No description provided for @healthSourceAndroid.
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get healthSourceAndroid;

  /// No description provided for @routinesTodayHealthTrackedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Auto-completed from your health data'**
  String get routinesTodayHealthTrackedTooltip;

  /// No description provided for @healthCoachEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your coach starts speaking here as you log data.'**
  String get healthCoachEmpty;

  /// No description provided for @healthReadinessEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Connect Apple Health or add a log — your readiness score and metrics build here from your real data.'**
  String get healthReadinessEmptyHint;

  /// No description provided for @healthEmptyToday.
  ///
  /// In en, this message translates to:
  /// **'No entries today. Your day\'s logs will appear here as you add them.'**
  String get healthEmptyToday;

  /// No description provided for @healthEmptyWorkout.
  ///
  /// In en, this message translates to:
  /// **'No workouts logged yet.'**
  String get healthEmptyWorkout;

  /// No description provided for @healthEmptyNutrition.
  ///
  /// In en, this message translates to:
  /// **'No meals logged yet.'**
  String get healthEmptyNutrition;

  /// No description provided for @healthEmptySleep.
  ///
  /// In en, this message translates to:
  /// **'No sleep logged yet.'**
  String get healthEmptySleep;

  /// No description provided for @healthEmptyMedication.
  ///
  /// In en, this message translates to:
  /// **'No medication or supplements logged yet.'**
  String get healthEmptyMedication;

  /// No description provided for @healthEmptyBloodwork.
  ///
  /// In en, this message translates to:
  /// **'No bloodwork logged yet.'**
  String get healthEmptyBloodwork;

  /// No description provided for @healthPillMinutesKcal.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {kcal} kcal'**
  String healthPillMinutesKcal(Object kcal, Object minutes);

  /// No description provided for @healthPillMacros.
  ///
  /// In en, this message translates to:
  /// **'P {p} · C {c} · F {f}'**
  String healthPillMacros(Object c, Object f, Object p);

  /// No description provided for @healthPillSleepDuration.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m sleep'**
  String healthPillSleepDuration(Object hours, Object minutes);

  /// No description provided for @healthHubWorkoutLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log a workout'**
  String get healthHubWorkoutLogTitle;

  /// No description provided for @healthHubWorkoutLogSub.
  ///
  /// In en, this message translates to:
  /// **'Strength or cardio session with duration and calories'**
  String get healthHubWorkoutLogSub;

  /// No description provided for @healthHubNutritionLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log a meal'**
  String get healthHubNutritionLogTitle;

  /// No description provided for @healthHubNutritionLogSub.
  ///
  /// In en, this message translates to:
  /// **'Meal with calories and macros — nothing is estimated'**
  String get healthHubNutritionLogSub;

  /// No description provided for @healthEmptyMeasurementHistory.
  ///
  /// In en, this message translates to:
  /// **'No measurements logged yet.'**
  String get healthEmptyMeasurementHistory;

  /// No description provided for @healthEmptyLogCta.
  ///
  /// In en, this message translates to:
  /// **'Add log'**
  String get healthEmptyLogCta;

  /// No description provided for @chronicTitle.
  ///
  /// In en, this message translates to:
  /// **'Chronic tracking'**
  String get chronicTitle;

  /// No description provided for @chronicIntro.
  ///
  /// In en, this message translates to:
  /// **'For anyone who tracks medication, measurements or bloodwork regularly — everything in one place.'**
  String get chronicIntro;

  /// No description provided for @chronicMedsCount.
  ///
  /// In en, this message translates to:
  /// **'Active medications: {count}'**
  String chronicMedsCount(String count);

  /// No description provided for @chronicEmptyMeds.
  ///
  /// In en, this message translates to:
  /// **'No active medications yet. Tap to add one.'**
  String get chronicEmptyMeds;

  /// No description provided for @chronicMeasurementsLast.
  ///
  /// In en, this message translates to:
  /// **'Last measurement: {date}'**
  String chronicMeasurementsLast(String date);

  /// No description provided for @chronicEmptyMeasurements.
  ///
  /// In en, this message translates to:
  /// **'No measurements logged yet. Tap to add one.'**
  String get chronicEmptyMeasurements;

  /// No description provided for @chronicBloodworkSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} recorded panel(s) · last: {date}'**
  String chronicBloodworkSummary(String count, String date);

  /// No description provided for @chronicEmptyBloodwork.
  ///
  /// In en, this message translates to:
  /// **'No bloodwork logged yet. Tap to add your first panel.'**
  String get chronicEmptyBloodwork;

  /// No description provided for @healthChronicRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Chronic tracking'**
  String get healthChronicRowTitle;

  /// No description provided for @healthChronicRowSub.
  ///
  /// In en, this message translates to:
  /// **'Track your medication, measurements and bloodwork in one place'**
  String get healthChronicRowSub;

  /// No description provided for @educationMentorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your mentor starts speaking here as you log your study.'**
  String get educationMentorEmpty;

  /// No description provided for @educationMentorRoleTag.
  ///
  /// In en, this message translates to:
  /// **'MENTOR'**
  String get educationMentorRoleTag;

  /// No description provided for @educationHeroEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Your weekly total and daily breakdown build here as you log study time.'**
  String get educationHeroEmptyHint;

  /// No description provided for @educationEmptyToday.
  ///
  /// In en, this message translates to:
  /// **'No study logged for today.'**
  String get educationEmptyToday;

  /// No description provided for @educationEmptyCourses.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any courses yet.'**
  String get educationEmptyCourses;

  /// No description provided for @educationEmptyBooks.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any books yet.'**
  String get educationEmptyBooks;

  /// No description provided for @educationEmptyPomodoro.
  ///
  /// In en, this message translates to:
  /// **'No pomodoro sessions yet.'**
  String get educationEmptyPomodoro;

  /// No description provided for @educationEmptyPlan.
  ///
  /// In en, this message translates to:
  /// **'No weekly plan yet.'**
  String get educationEmptyPlan;

  /// No description provided for @educationEmptyReview.
  ///
  /// In en, this message translates to:
  /// **'A review needs at least a few days of study data.'**
  String get educationEmptyReview;

  /// No description provided for @educationEmptyAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add task / template'**
  String get educationEmptyAddCta;

  /// No description provided for @miscVehicleEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added a vehicle yet. Add one to track fuel, service and costs in one place.'**
  String get miscVehicleEmpty;

  /// No description provided for @miscVehicleEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get miscVehicleEmptyCta;

  /// No description provided for @healthBloodworkEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bloodwork added yet. When you enter panel results, your markers, reference ranges and trends appear here.'**
  String get healthBloodworkEmpty;

  /// No description provided for @healthVitalsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your vital signs will appear here once Apple Health or Health Connect is connected, or as you log data.'**
  String get healthVitalsEmptyMessage;

  /// No description provided for @healthBodyMeasurementsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No body measurements yet. Once you record your first measurement, your weight, waist, body-fat and muscle trends will appear here.'**
  String get healthBodyMeasurementsEmpty;

  /// No description provided for @weeklyEssenceEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet for your weekly summary. As you track mood, focus and habits, this week\'s essence will appear here.'**
  String get weeklyEssenceEmpty;

  /// No description provided for @weeklyReflectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reflection yet. Once enough journal entries pile up, a weekly summary appears here.'**
  String get weeklyReflectionEmpty;

  /// No description provided for @mealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealSnack;

  /// No description provided for @mealPreWorkout.
  ///
  /// In en, this message translates to:
  /// **'Pre-workout'**
  String get mealPreWorkout;

  /// No description provided for @mealPostWorkout.
  ///
  /// In en, this message translates to:
  /// **'Post-workout'**
  String get mealPostWorkout;

  /// No description provided for @healthLogWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log workout'**
  String get healthLogWorkoutTitle;

  /// No description provided for @healthLogCardioTitle.
  ///
  /// In en, this message translates to:
  /// **'Log cardio'**
  String get healthLogCardioTitle;

  /// No description provided for @healthLogMealTitle.
  ///
  /// In en, this message translates to:
  /// **'Log meal'**
  String get healthLogMealTitle;

  /// No description provided for @healthLogVitalTitle.
  ///
  /// In en, this message translates to:
  /// **'Log measurement'**
  String get healthLogVitalTitle;

  /// No description provided for @healthLogSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only what you enter is saved — nothing is estimated.'**
  String get healthLogSheetSubtitle;

  /// No description provided for @healthFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get healthFieldName;

  /// No description provided for @healthFieldDurationMin.
  ///
  /// In en, this message translates to:
  /// **'Duration (min)'**
  String get healthFieldDurationMin;

  /// No description provided for @healthFieldCaloriesKcal.
  ///
  /// In en, this message translates to:
  /// **'Calories (kcal)'**
  String get healthFieldCaloriesKcal;

  /// No description provided for @healthFieldActivityName.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get healthFieldActivityName;

  /// No description provided for @healthFieldDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'Distance (km, optional)'**
  String get healthFieldDistanceKm;

  /// No description provided for @healthFieldProteinG.
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get healthFieldProteinG;

  /// No description provided for @healthFieldCarbsG.
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get healthFieldCarbsG;

  /// No description provided for @healthFieldFatG.
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get healthFieldFatG;

  /// No description provided for @healthFieldValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get healthFieldValue;

  /// No description provided for @healthLogSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get healthLogSave;

  /// No description provided for @healthLogPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than 0'**
  String get healthLogPositiveNumber;

  /// No description provided for @healthLogSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get healthLogSavedSnack;

  /// No description provided for @healthLogFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save — nothing was written, try again.'**
  String get healthLogFailedSnack;

  /// No description provided for @commonNotSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t apply — nothing changed. Try again.'**
  String get commonNotSavedSnack;

  /// No description provided for @healthVitalRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get healthVitalRestingHr;

  /// No description provided for @healthVitalSystolic.
  ///
  /// In en, this message translates to:
  /// **'Systolic'**
  String get healthVitalSystolic;

  /// No description provided for @healthVitalDiastolic.
  ///
  /// In en, this message translates to:
  /// **'Diastolic'**
  String get healthVitalDiastolic;

  /// No description provided for @healthTrainingTypeHiit.
  ///
  /// In en, this message translates to:
  /// **'HIIT'**
  String get healthTrainingTypeHiit;

  /// No description provided for @healthTrainingTypeMobility.
  ///
  /// In en, this message translates to:
  /// **'Mobility'**
  String get healthTrainingTypeMobility;

  /// No description provided for @healthTrainingTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get healthTrainingTypeOther;

  /// No description provided for @healthTrainingSessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions · {minutes} min'**
  String healthTrainingSessionsCount(int count, int minutes);

  /// No description provided for @healthBodyCompAllMeasurements.
  ///
  /// In en, this message translates to:
  /// **'All measurements'**
  String get healthBodyCompAllMeasurements;

  /// No description provided for @healthBodyCompLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest: {date}'**
  String healthBodyCompLatest(String date);

  /// No description provided for @healthStatWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get healthStatWaist;

  /// No description provided for @healthMealsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meal} other{{count} meals}}'**
  String healthMealsCount(int count);

  /// No description provided for @weeklyRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String weeklyRangeLabel(String start, String end);

  /// No description provided for @weeklyPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get weeklyPrevWeek;

  /// No description provided for @weeklyNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get weeklyNextWeek;

  /// No description provided for @weeklyMetricSleep.
  ///
  /// In en, this message translates to:
  /// **'Avg sleep'**
  String get weeklyMetricSleep;

  /// No description provided for @weeklyMetricWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get weeklyMetricWater;

  /// No description provided for @weeklyMetricFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get weeklyMetricFocus;

  /// No description provided for @monthlySummarySection.
  ///
  /// In en, this message translates to:
  /// **'MONTH SUMMARY'**
  String get monthlySummarySection;

  /// No description provided for @weeklyMetricHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get weeklyMetricHabits;

  /// No description provided for @weeklyValueCompletions.
  ///
  /// In en, this message translates to:
  /// **'{count} completions'**
  String weeklyValueCompletions(int count);

  /// No description provided for @weeklyMetricRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routine completion'**
  String get weeklyMetricRoutines;

  /// No description provided for @weeklyMetricAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get weeklyMetricAlignment;

  /// No description provided for @weeklyMetricJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal entries'**
  String get weeklyMetricJournal;

  /// No description provided for @weeklyValueHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String weeklyValueHours(String hours);

  /// No description provided for @weeklyValueLiters.
  ///
  /// In en, this message translates to:
  /// **'{liters} L'**
  String weeklyValueLiters(String liters);

  /// No description provided for @weeklyValuePercent.
  ///
  /// In en, this message translates to:
  /// **'{pct}%'**
  String weeklyValuePercent(int pct);

  /// No description provided for @weeklyValueScore.
  ///
  /// In en, this message translates to:
  /// **'{score}/100'**
  String weeklyValueScore(int score);

  /// No description provided for @weeklyInsightRange.
  ///
  /// In en, this message translates to:
  /// **'From notes between {start} – {end}'**
  String weeklyInsightRange(String start, String end);

  /// No description provided for @lifeFreedomEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'The freedom simulator runs on your real net-worth and savings data. Add your assets and monthly savings in Finance, and you\'ll see when you reach financial freedom here.'**
  String get lifeFreedomEmptyMessage;

  /// No description provided for @lifeProjectMilestonesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No milestones yet. Edit this project to add your goals.'**
  String get lifeProjectMilestonesEmpty;

  /// No description provided for @lifeProjectResourcesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No resources yet. Add resources like budget and time for this project.'**
  String get lifeProjectResourcesEmpty;

  /// No description provided for @lifeProjectDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline: {date}'**
  String lifeProjectDeadline(String date);

  /// No description provided for @alignSuggestPushTask.
  ///
  /// In en, this message translates to:
  /// **'Push one critical task.'**
  String get alignSuggestPushTask;

  /// No description provided for @alignSuggestFixPhysical.
  ///
  /// In en, this message translates to:
  /// **'Fix your physical routine.'**
  String get alignSuggestFixPhysical;

  /// No description provided for @alignSuggestControlSpending.
  ///
  /// In en, this message translates to:
  /// **'Control your spending.'**
  String get alignSuggestControlSpending;

  /// No description provided for @alignSuggestLogGoals.
  ///
  /// In en, this message translates to:
  /// **'Log something for your long-term goals.'**
  String get alignSuggestLogGoals;

  /// No description provided for @alignSuggestImproveSleep.
  ///
  /// In en, this message translates to:
  /// **'Improve your sleep quality.'**
  String get alignSuggestImproveSleep;

  /// No description provided for @alignSuggestSolidDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Solid discipline today.'**
  String get alignSuggestSolidDiscipline;

  /// Shown when no domain has any user signal for the day, so no alignment score is computed.
  ///
  /// In en, this message translates to:
  /// **'Log one thing today — your score starts from what you actually record.'**
  String get alignSuggestStartLogging;

  /// Replaces the '/ 100' caption on the alignment ring when the score cannot be computed.
  ///
  /// In en, this message translates to:
  /// **'no data yet'**
  String get alignNoDataYet;

  /// Caption under the read-only alignment slider on the life dashboard.
  ///
  /// In en, this message translates to:
  /// **'1 — off track · 10 — fully aligned · today {score}'**
  String lifeAlignmentScaleCaption(String score);

  /// No description provided for @profileChronicDiabetes.
  ///
  /// In en, this message translates to:
  /// **'Diabetes'**
  String get profileChronicDiabetes;

  /// No description provided for @profileChronicHypertension.
  ///
  /// In en, this message translates to:
  /// **'Hypertension'**
  String get profileChronicHypertension;

  /// No description provided for @profileChronicAsthma.
  ///
  /// In en, this message translates to:
  /// **'Asthma'**
  String get profileChronicAsthma;

  /// No description provided for @profileChronicHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart condition'**
  String get profileChronicHeart;

  /// No description provided for @profileChronicThyroid.
  ///
  /// In en, this message translates to:
  /// **'Thyroid'**
  String get profileChronicThyroid;

  /// Chronic condition chips on the profile screen. Stored as stable keys; these are display labels only.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get profileChronicOther;

  /// Placeholder for an unfilled tappable field (e.g. date of birth).
  ///
  /// In en, this message translates to:
  /// **'Select...'**
  String get profileFieldSelectPlaceholder;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupTitle;

  /// No description provided for @backupLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get backupLoadingTitle;

  /// No description provided for @backupLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Preparing backup tools...'**
  String get backupLoadingMessage;

  /// No description provided for @backupToolsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Backup tools unavailable'**
  String get backupToolsUnavailable;

  /// No description provided for @backupSectionBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupSectionBackup;

  /// Exact limited coverage of the existing Hive JSON backup; it does not include module databases or all app data.
  ///
  /// In en, this message translates to:
  /// **'Includes measurement categories, measurement entries, measurement plans, journal entries and deletion records only. Module databases and other app data are not included. This is not a complete LifeOS backup.'**
  String get backupPartialScopeNotice;

  /// Discloses plaintext app-container storage, no file sharing/cloud transfer here, and loss on uninstall/device loss.
  ///
  /// In en, this message translates to:
  /// **'The exported JSON file is not encrypted. It is saved inside LifeOS on this device; this screen does not share files or transfer them to iCloud or Google Drive. Uninstalling the app or losing the device can remove this copy.'**
  String get backupLocalFileNotice;

  /// No description provided for @backupExportToFile.
  ///
  /// In en, this message translates to:
  /// **'Export backup to file'**
  String get backupExportToFile;

  /// No description provided for @backupExportedTo.
  ///
  /// In en, this message translates to:
  /// **'Exported to {path}'**
  String backupExportedTo(String path);

  /// No description provided for @backupLastExport.
  ///
  /// In en, this message translates to:
  /// **'Last export: {path}'**
  String backupLastExport(String path);

  /// No description provided for @backupExportedAt.
  ///
  /// In en, this message translates to:
  /// **'Exported at: {dateTime}'**
  String backupExportedAt(String dateTime);

  /// No description provided for @backupSectionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupSectionRestore;

  /// No description provided for @backupRestoreMode.
  ///
  /// In en, this message translates to:
  /// **'Restore mode'**
  String get backupRestoreMode;

  /// No description provided for @backupModeReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupModeReplace;

  /// No description provided for @backupFilePickerUnsupported.
  ///
  /// In en, this message translates to:
  /// **'File picker not supported yet'**
  String get backupFilePickerUnsupported;

  /// No description provided for @backupChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose backup file'**
  String get backupChooseFile;

  /// No description provided for @backupPasteFilePath.
  ///
  /// In en, this message translates to:
  /// **'Paste file path'**
  String get backupPasteFilePath;

  /// No description provided for @backupLoadPreview.
  ///
  /// In en, this message translates to:
  /// **'Load preview'**
  String get backupLoadPreview;

  /// No description provided for @backupReplaceWarning.
  ///
  /// In en, this message translates to:
  /// **'Replace will overwrite local data.'**
  String get backupReplaceWarning;

  /// No description provided for @backupRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get backupRestoreButton;

  /// No description provided for @backupPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get backupPreviewTitle;

  /// No description provided for @backupPreviewSchema.
  ///
  /// In en, this message translates to:
  /// **'Schema: {version}'**
  String backupPreviewSchema(String version);

  /// No description provided for @backupPreviewExportedAt.
  ///
  /// In en, this message translates to:
  /// **'Exported at: {date}'**
  String backupPreviewExportedAt(String date);

  /// No description provided for @backupPreviewCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories: {count}'**
  String backupPreviewCategories(int count);

  /// No description provided for @backupPreviewEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries: {count}'**
  String backupPreviewEntries(int count);

  /// No description provided for @backupPreviewPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans: {count}'**
  String backupPreviewPlans(int count);

  /// No description provided for @backupPreviewNotes.
  ///
  /// In en, this message translates to:
  /// **'Journal entries: {count}'**
  String backupPreviewNotes(int count);

  /// No description provided for @backupPreviewSkippedInvalid.
  ///
  /// In en, this message translates to:
  /// **'Skipped invalid: {count}'**
  String backupPreviewSkippedInvalid(int count);

  /// No description provided for @backupRestoreDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup?'**
  String get backupRestoreDialogTitle;

  /// No description provided for @backupRestoreDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This will replace local data. Make sure you have a safe backup.'**
  String get backupRestoreDialogBody;

  /// No description provided for @backupCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get backupCancel;

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreConfirm;

  /// No description provided for @backupRestoreCompleted.
  ///
  /// In en, this message translates to:
  /// **'Restore completed'**
  String get backupRestoreCompleted;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data'**
  String get privacyTitle;

  /// No description provided for @privacyYourDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Data'**
  String get privacyYourDataTitle;

  /// No description provided for @privacyYourDataBody1.
  ///
  /// In en, this message translates to:
  /// **'LifeOS stores your data primarily on your device.'**
  String get privacyYourDataBody1;

  /// No description provided for @privacyYourDataBody2.
  ///
  /// In en, this message translates to:
  /// **'Entries, categories, plans, and notes are saved locally using app storage.'**
  String get privacyYourDataBody2;

  /// No description provided for @privacyYourDataBody3.
  ///
  /// In en, this message translates to:
  /// **'Optional sync, online AI, external data sources and crash reporting can send data to their providers under their own settings or approvals.'**
  String get privacyYourDataBody3;

  /// No description provided for @privacySyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync (Optional)'**
  String get privacySyncTitle;

  /// No description provided for @privacySyncBody1.
  ///
  /// In en, this message translates to:
  /// **'If you enable cloud sync for a signed-in account, supported measurements and entries are copied to that account.'**
  String get privacySyncBody1;

  /// No description provided for @privacySyncBody2.
  ///
  /// In en, this message translates to:
  /// **'Sync is not a complete backup. Updates or deletions can replace records across devices.'**
  String get privacySyncBody2;

  /// No description provided for @privacySyncBody3.
  ///
  /// In en, this message translates to:
  /// **'You can use LifeOS without enabling sync.'**
  String get privacySyncBody3;

  /// No description provided for @privacyBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & Export'**
  String get privacyBackupTitle;

  /// No description provided for @privacyBackupBody1.
  ///
  /// In en, this message translates to:
  /// **'Backup tools export the supported data shown on the backup screen.'**
  String get privacyBackupBody1;

  /// No description provided for @privacyBackupBody2.
  ///
  /// In en, this message translates to:
  /// **'The backup screen shows its scope and saved file location. Exported files are separate from cloud sync.'**
  String get privacyBackupBody2;

  /// No description provided for @privacyBackupBody3.
  ///
  /// In en, this message translates to:
  /// **'Exported files may contain sensitive information.'**
  String get privacyBackupBody3;

  /// No description provided for @privacyLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Logs & Diagnostics'**
  String get privacyLogsTitle;

  /// No description provided for @privacyLogsBody1.
  ///
  /// In en, this message translates to:
  /// **'LifeOS keeps technical logs on your device to help diagnose issues.'**
  String get privacyLogsBody1;

  /// No description provided for @privacyLogsBody2.
  ///
  /// In en, this message translates to:
  /// **'Local log detail and sending crash reports are separate settings.'**
  String get privacyLogsBody2;

  /// No description provided for @privacyDiagnosticsLogsLabel.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics logs'**
  String get privacyDiagnosticsLogsLabel;

  /// No description provided for @privacyVerbosityQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet'**
  String get privacyVerbosityQuiet;

  /// No description provided for @privacyVerbosityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get privacyVerbosityNormal;

  /// No description provided for @privacyVerbosityVerbose.
  ///
  /// In en, this message translates to:
  /// **'Verbose'**
  String get privacyVerbosityVerbose;

  /// No description provided for @privacyVerbosityHelp.
  ///
  /// In en, this message translates to:
  /// **'Quiet logs only warnings and errors. Verbose adds more detail for support.'**
  String get privacyVerbosityHelp;

  /// No description provided for @privacyCrashReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Crash reports'**
  String get privacyCrashReportsTitle;

  /// No description provided for @privacyCrashReportsBody.
  ///
  /// In en, this message translates to:
  /// **'Crash reporting is off until you explicitly enable it. User and email fields are removed before sending; technical error context may remain. You can turn it off again.'**
  String get privacyCrashReportsBody;

  /// No description provided for @privacyCrashReportsToggle.
  ///
  /// In en, this message translates to:
  /// **'Send optional crash reports'**
  String get privacyCrashReportsToggle;

  /// No description provided for @privacyControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Control'**
  String get privacyControlTitle;

  /// No description provided for @privacyControlBody1.
  ///
  /// In en, this message translates to:
  /// **'Delete or archive data anytime'**
  String get privacyControlBody1;

  /// No description provided for @privacyControlBody2.
  ///
  /// In en, this message translates to:
  /// **'Export or restore your data'**
  String get privacyControlBody2;

  /// No description provided for @privacyControlBody3.
  ///
  /// In en, this message translates to:
  /// **'Disable sync'**
  String get privacyControlBody3;

  /// No description provided for @privacyControlBody4.
  ///
  /// In en, this message translates to:
  /// **'Clear logs'**
  String get privacyControlBody4;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicyButton.
  ///
  /// In en, this message translates to:
  /// **'View Privacy Policy'**
  String get privacyPolicyButton;

  /// No description provided for @healthConnectAppleHealthDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect to Apple Health for automatic data syncing'**
  String get healthConnectAppleHealthDescription;

  /// No description provided for @healthConnectHealthConnectDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect to Google Health Connect for automatic data syncing'**
  String get healthConnectHealthConnectDescription;

  /// No description provided for @healthConnectLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {time}'**
  String healthConnectLastSync(String time);

  /// No description provided for @healthConnectDataPermissions.
  ///
  /// In en, this message translates to:
  /// **'Data Permissions'**
  String get healthConnectDataPermissions;

  /// No description provided for @healthConnectPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied for {metric}'**
  String healthConnectPermissionDenied(String metric);

  /// No description provided for @healthConnectConflictResolutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Conflict Resolution'**
  String get healthConnectConflictResolutionTitle;

  /// No description provided for @healthConnectConflictResolutionDescription.
  ///
  /// In en, this message translates to:
  /// **'When both manual and automatic data exist for the same metric:'**
  String get healthConnectConflictResolutionDescription;

  /// No description provided for @healthConnectPreferAutomaticLabel.
  ///
  /// In en, this message translates to:
  /// **'Prefer automatic (default)'**
  String get healthConnectPreferAutomaticLabel;

  /// No description provided for @healthConnectPreferAutomaticDescription.
  ///
  /// In en, this message translates to:
  /// **'Uses wearable/API data. Manual entries kept as reference.'**
  String get healthConnectPreferAutomaticDescription;

  /// No description provided for @healthConnectPreferManualLabel.
  ///
  /// In en, this message translates to:
  /// **'Prefer manual'**
  String get healthConnectPreferManualLabel;

  /// No description provided for @healthConnectPreferManualDescription.
  ///
  /// In en, this message translates to:
  /// **'Manual entries override automatic data when both exist.'**
  String get healthConnectPreferManualDescription;

  /// No description provided for @healthConnectMetricSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get healthConnectMetricSteps;

  /// No description provided for @healthConnectMetricWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get healthConnectMetricWorkouts;

  /// No description provided for @healthConnectMetricActiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'Active Minutes'**
  String get healthConnectMetricActiveMinutes;

  /// No description provided for @healthConnectMetricSleepDuration.
  ///
  /// In en, this message translates to:
  /// **'Sleep Duration'**
  String get healthConnectMetricSleepDuration;

  /// No description provided for @healthConnectMetricSleepStages.
  ///
  /// In en, this message translates to:
  /// **'Sleep Stages'**
  String get healthConnectMetricSleepStages;

  /// No description provided for @healthConnectMetricRestingHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Resting Heart Rate'**
  String get healthConnectMetricRestingHeartRate;

  /// No description provided for @healthConnectMetricHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV (RMSSD)'**
  String get healthConnectMetricHrv;

  /// No description provided for @healthConnectMetricSpo2.
  ///
  /// In en, this message translates to:
  /// **'SpO2'**
  String get healthConnectMetricSpo2;

  /// No description provided for @healthConnectMetricBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure'**
  String get healthConnectMetricBloodPressure;

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Add'**
  String get quickAddTitle;

  /// No description provided for @quickAddDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String quickAddDateLabel(String date);

  /// No description provided for @quickAddEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No pinned categories'**
  String get quickAddEmptyTitle;

  /// No description provided for @quickAddEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Pin categories to use Quick Add.'**
  String get quickAddEmptyMessage;

  /// No description provided for @quickAddAddAllFilled.
  ///
  /// In en, this message translates to:
  /// **'Add All Filled'**
  String get quickAddAddAllFilled;

  /// No description provided for @quickAddNothingToAdd.
  ///
  /// In en, this message translates to:
  /// **'Nothing to add'**
  String get quickAddNothingToAdd;

  /// No description provided for @quickAddAddedEntries.
  ///
  /// In en, this message translates to:
  /// **'Added {count} entries'**
  String quickAddAddedEntries(int count);

  /// No description provided for @quickAddInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get quickAddInvalidNumber;

  /// No description provided for @quickAddNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get quickAddNoteTooltip;

  /// No description provided for @quickAddDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get quickAddDone;

  /// No description provided for @quickAddTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get quickAddTextLabel;

  /// No description provided for @quickAddValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get quickAddValueLabel;

  /// No description provided for @quickAddNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get quickAddNoteLabel;

  /// No description provided for @quickAddAddedSingle.
  ///
  /// In en, this message translates to:
  /// **'Added: {title}'**
  String quickAddAddedSingle(String title);

  /// No description provided for @quickAddAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get quickAddAddButton;

  /// No description provided for @quickAddUndo.
  ///
  /// In en, this message translates to:
  /// **'UNDO'**
  String get quickAddUndo;

  /// No description provided for @quickAddUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get quickAddUndone;

  /// No description provided for @educationWeeklyReviewCoachEmpty.
  ///
  /// In en, this message translates to:
  /// **'As you log more study, your mentor will start offering personal suggestions based on this data.'**
  String get educationWeeklyReviewCoachEmpty;

  /// No description provided for @healthScoreEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your readiness score is computed from your real health data. Connect Apple Health or log sleep/activity/HRV — your score will appear here.'**
  String get healthScoreEmptyMessage;

  /// No description provided for @healthScoreEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Connect health data'**
  String get healthScoreEmptyCta;

  /// No description provided for @financeDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get financeDeleteConfirmTitle;

  /// No description provided for @financeDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this item? This cannot be undone.'**
  String get financeDeleteConfirmBody;

  /// No description provided for @financeDeleteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get financeDeleteCancel;

  /// No description provided for @financeDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get financeDeleteConfirm;

  /// No description provided for @healthStressHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stress entries yet'**
  String get healthStressHistoryEmpty;

  /// No description provided for @healthTrainingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No training programs yet. Add your first to get started.'**
  String get healthTrainingEmpty;

  /// No description provided for @healthTrainingNewProgram.
  ///
  /// In en, this message translates to:
  /// **'New program'**
  String get healthTrainingNewProgram;

  /// No description provided for @healthTrainingEditProgram.
  ///
  /// In en, this message translates to:
  /// **'Edit program'**
  String get healthTrainingEditProgram;

  /// No description provided for @healthTrainingProgramName.
  ///
  /// In en, this message translates to:
  /// **'Program name'**
  String get healthTrainingProgramName;

  /// No description provided for @healthTrainingTypeStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get healthTrainingTypeStrength;

  /// No description provided for @healthTrainingTypeCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get healthTrainingTypeCardio;

  /// No description provided for @healthTrainingTypeStretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get healthTrainingTypeStretch;

  /// No description provided for @healthTrainingTypeSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get healthTrainingTypeSport;

  /// No description provided for @healthTrainingWeeklyFrequency.
  ///
  /// In en, this message translates to:
  /// **'Weekly frequency'**
  String get healthTrainingWeeklyFrequency;

  /// No description provided for @healthTrainingDurationMin.
  ///
  /// In en, this message translates to:
  /// **'Duration (min)'**
  String get healthTrainingDurationMin;

  /// No description provided for @healthTrainingIntensityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get healthTrainingIntensityLow;

  /// No description provided for @healthTrainingIntensityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get healthTrainingIntensityModerate;

  /// No description provided for @healthTrainingIntensityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get healthTrainingIntensityHigh;

  /// No description provided for @healthTrainingNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get healthTrainingNotes;

  /// No description provided for @healthTrainingActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get healthTrainingActive;

  /// No description provided for @healthTrainingCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get healthTrainingCancel;

  /// No description provided for @healthTrainingSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get healthTrainingSave;

  /// No description provided for @healthTrainingUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get healthTrainingUnnamed;

  /// No description provided for @healthTrainingPerWeekShort.
  ///
  /// In en, this message translates to:
  /// **'x/week'**
  String get healthTrainingPerWeekShort;

  /// No description provided for @healthTrainingMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get healthTrainingMinutesShort;

  /// No description provided for @healthNutritionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No nutrition plans yet. Add your first to get started.'**
  String get healthNutritionEmpty;

  /// No description provided for @healthNutritionAddPlan.
  ///
  /// In en, this message translates to:
  /// **'Add plan'**
  String get healthNutritionAddPlan;

  /// No description provided for @healthNutritionNewPlan.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get healthNutritionNewPlan;

  /// No description provided for @healthNutritionEditPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get healthNutritionEditPlan;

  /// No description provided for @healthNutritionPlanName.
  ///
  /// In en, this message translates to:
  /// **'Plan name'**
  String get healthNutritionPlanName;

  /// No description provided for @healthNutritionTypeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get healthNutritionTypeDaily;

  /// No description provided for @healthNutritionTypeWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get healthNutritionTypeWeekly;

  /// No description provided for @healthNutritionTargetCalories.
  ///
  /// In en, this message translates to:
  /// **'Target calories'**
  String get healthNutritionTargetCalories;

  /// No description provided for @healthNutritionProteinG.
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get healthNutritionProteinG;

  /// No description provided for @healthNutritionCarbsG.
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get healthNutritionCarbsG;

  /// No description provided for @healthNutritionFatsG.
  ///
  /// In en, this message translates to:
  /// **'Fats (g)'**
  String get healthNutritionFatsG;

  /// No description provided for @healthNutritionMealsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Meals per day'**
  String get healthNutritionMealsPerDay;

  /// No description provided for @healthNutritionMealsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} meals'**
  String healthNutritionMealsCount(int count);

  /// No description provided for @healthNutritionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get healthNutritionNotes;

  /// No description provided for @healthNutritionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get healthNutritionActive;

  /// No description provided for @healthNutritionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get healthNutritionCancel;

  /// No description provided for @healthNutritionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get healthNutritionSave;

  /// No description provided for @healthNutritionUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get healthNutritionUnnamed;

  /// No description provided for @healthNutritionKcalShort.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get healthNutritionKcalShort;

  /// No description provided for @healthMedsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No medications or supplements yet. Add your first to get started.'**
  String get healthMedsEmpty;

  /// No description provided for @healthMedsAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add medication / supplement'**
  String get healthMedsAddItem;

  /// No description provided for @healthMedsNewItem.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get healthMedsNewItem;

  /// No description provided for @healthMedsEditItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get healthMedsEditItem;

  /// No description provided for @healthMedsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get healthMedsName;

  /// No description provided for @healthMedsTypeMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get healthMedsTypeMedication;

  /// No description provided for @healthMedsTypeSupplement.
  ///
  /// In en, this message translates to:
  /// **'Supplement'**
  String get healthMedsTypeSupplement;

  /// No description provided for @healthMedsDose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get healthMedsDose;

  /// No description provided for @healthMedsFrequencyDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get healthMedsFrequencyDaily;

  /// No description provided for @healthMedsFrequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get healthMedsFrequencyWeekly;

  /// No description provided for @healthMedsNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get healthMedsNotes;

  /// No description provided for @healthMedsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get healthMedsActive;

  /// No description provided for @healthMedsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get healthMedsCancel;

  /// No description provided for @healthMedsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get healthMedsSave;

  /// No description provided for @healthMedsUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get healthMedsUnnamed;

  /// No description provided for @healthRoutineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No routines yet. Add your first to get started.'**
  String get healthRoutineEmpty;

  /// No description provided for @healthRoutineAddRoutine.
  ///
  /// In en, this message translates to:
  /// **'Add routine'**
  String get healthRoutineAddRoutine;

  /// No description provided for @healthRoutineNewRoutine.
  ///
  /// In en, this message translates to:
  /// **'New routine'**
  String get healthRoutineNewRoutine;

  /// No description provided for @healthRoutineEditRoutine.
  ///
  /// In en, this message translates to:
  /// **'Edit routine'**
  String get healthRoutineEditRoutine;

  /// No description provided for @healthRoutineName.
  ///
  /// In en, this message translates to:
  /// **'Routine name'**
  String get healthRoutineName;

  /// No description provided for @healthRoutineTypeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get healthRoutineTypeDaily;

  /// No description provided for @healthRoutineTypeWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get healthRoutineTypeWeekly;

  /// No description provided for @healthRoutineCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get healthRoutineCategoryHealth;

  /// No description provided for @healthRoutineCategoryMindset.
  ///
  /// In en, this message translates to:
  /// **'Mindset'**
  String get healthRoutineCategoryMindset;

  /// No description provided for @healthRoutineCategoryMobility.
  ///
  /// In en, this message translates to:
  /// **'Mobility'**
  String get healthRoutineCategoryMobility;

  /// No description provided for @healthRoutineCategoryRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get healthRoutineCategoryRecovery;

  /// No description provided for @healthRoutineNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get healthRoutineNotes;

  /// No description provided for @healthRoutineReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get healthRoutineReminder;

  /// No description provided for @healthRoutineActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get healthRoutineActive;

  /// No description provided for @healthRoutineCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get healthRoutineCancel;

  /// No description provided for @healthRoutineSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get healthRoutineSave;

  /// No description provided for @healthRoutineUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get healthRoutineUnnamed;

  /// No description provided for @healthRecoveryScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery Center'**
  String get healthRecoveryScreenTitle;

  /// No description provided for @healthRecoveryLogTooltip.
  ///
  /// In en, this message translates to:
  /// **'Log sleep data'**
  String get healthRecoveryLogTooltip;

  /// No description provided for @healthRecoveryAasmDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep scoring based on AASM recommendations. HRV and Resting HR use personal baseline trends, not universal thresholds.'**
  String get healthRecoveryAasmDisclaimer;

  /// No description provided for @healthRecoveryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recovery data yet. Log sleep, HRV, or heart-rate data to see your recovery insights.'**
  String get healthRecoveryEmpty;

  /// No description provided for @healthRecoveryEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Log sleep data'**
  String get healthRecoveryEmptyCta;

  /// No description provided for @healthRecoverySleepError.
  ///
  /// In en, this message translates to:
  /// **'Error loading sleep data'**
  String get healthRecoverySleepError;

  /// No description provided for @healthRecoverySleepDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep Duration'**
  String get healthRecoverySleepDurationTitle;

  /// No description provided for @healthRecoverySevenDayAvg.
  ///
  /// In en, this message translates to:
  /// **'7-day avg: {hours}h'**
  String healthRecoverySevenDayAvg(String hours);

  /// No description provided for @healthRecoveryMeetsAasm.
  ///
  /// In en, this message translates to:
  /// **'Meets AASM'**
  String get healthRecoveryMeetsAasm;

  /// No description provided for @healthRecoveryBelowAasm.
  ///
  /// In en, this message translates to:
  /// **'Below AASM (7h+)'**
  String get healthRecoveryBelowAasm;

  /// No description provided for @healthRecoverySleepDebtTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep Debt (7-day)'**
  String get healthRecoverySleepDebtTitle;

  /// No description provided for @healthRecoverySleepDebtValue.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours below AASM target'**
  String healthRecoverySleepDebtValue(String hours);

  /// No description provided for @healthRecoveryHrvTitle.
  ///
  /// In en, this message translates to:
  /// **'HRV (RMSSD) Baseline'**
  String get healthRecoveryHrvTitle;

  /// No description provided for @healthRecoveryHrvNote.
  ///
  /// In en, this message translates to:
  /// **'Personal 21-day baseline. No universal thresholds applied.'**
  String get healthRecoveryHrvNote;

  /// No description provided for @healthRecoveryRhrTitle.
  ///
  /// In en, this message translates to:
  /// **'Resting Heart Rate Baseline'**
  String get healthRecoveryRhrTitle;

  /// No description provided for @healthRecoveryRhrNote.
  ///
  /// In en, this message translates to:
  /// **'Elevated RHR above personal baseline may indicate incomplete recovery.'**
  String get healthRecoveryRhrNote;

  /// No description provided for @healthRecoveryUnitMs.
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get healthRecoveryUnitMs;

  /// No description provided for @healthRecoveryUnitBpm.
  ///
  /// In en, this message translates to:
  /// **'bpm'**
  String get healthRecoveryUnitBpm;

  /// No description provided for @healthRecoveryCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'Current: {value} {unit}'**
  String healthRecoveryCurrentValue(String value, String unit);

  /// No description provided for @healthRecoveryBaselineValue.
  ///
  /// In en, this message translates to:
  /// **'Baseline: {value} {unit}'**
  String healthRecoveryBaselineValue(String value, String unit);

  /// No description provided for @healthRecoveryReadinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Readiness Score'**
  String get healthRecoveryReadinessTitle;

  /// No description provided for @healthStressScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Stress & Mind'**
  String get healthStressScreenTitle;

  /// No description provided for @healthStressLogTooltip.
  ///
  /// In en, this message translates to:
  /// **'Log stress data'**
  String get healthStressLogTooltip;

  /// No description provided for @healthStressPss10Title.
  ///
  /// In en, this message translates to:
  /// **'PSS-10 perceived stress questionnaire'**
  String get healthStressPss10Title;

  /// No description provided for @healthStressPss10LatestScore.
  ///
  /// In en, this message translates to:
  /// **'Latest Score: {score}/40'**
  String healthStressPss10LatestScore(int score);

  /// No description provided for @healthStressPss10Completed.
  ///
  /// In en, this message translates to:
  /// **'Completed: {date}'**
  String healthStressPss10Completed(String date);

  /// No description provided for @healthStressPss10Citation.
  ///
  /// In en, this message translates to:
  /// **'PSS-10 measures self-reported perceived stress. It does not provide a diagnosis or score cutoffs.'**
  String get healthStressPss10Citation;

  /// No description provided for @healthStressDailyLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Stress Log'**
  String get healthStressDailyLogTitle;

  /// No description provided for @healthStressDailySummary.
  ///
  /// In en, this message translates to:
  /// **'This week: {count} entries, {average}'**
  String healthStressDailySummary(int count, String average);

  /// No description provided for @healthStressDailyHint.
  ///
  /// In en, this message translates to:
  /// **'Quick daily input (0-10). Used when PSS-10 is unavailable.'**
  String get healthStressDailyHint;

  /// No description provided for @healthStressLogToday.
  ///
  /// In en, this message translates to:
  /// **'Log Today\'s Stress'**
  String get healthStressLogToday;

  /// No description provided for @healthStressBreathworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Breathwork & Meditation'**
  String get healthStressBreathworkTitle;

  /// No description provided for @healthStressBreathworkSessions.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions this week'**
  String healthStressBreathworkSessions(int count);

  /// No description provided for @healthStressBreathworkNote.
  ///
  /// In en, this message translates to:
  /// **'Behavioral modifier: adds up to +5 to stress score (cap)'**
  String get healthStressBreathworkNote;

  /// No description provided for @healthStressMoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood & Cognitive'**
  String get healthStressMoodTitle;

  /// No description provided for @healthStressMoodEmpty.
  ///
  /// In en, this message translates to:
  /// **'No mood entries this period. Log your mood from the Today screen.'**
  String get healthStressMoodEmpty;

  /// No description provided for @healthStressMoodSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood Summary'**
  String get healthStressMoodSummaryTitle;

  /// No description provided for @healthStressMoodCount.
  ///
  /// In en, this message translates to:
  /// **'{count} mood entries this period'**
  String healthStressMoodCount(int count);

  /// No description provided for @healthStressCorrelationTitle.
  ///
  /// In en, this message translates to:
  /// **'Correlation Insights'**
  String get healthStressCorrelationTitle;

  /// No description provided for @healthStressCorrelationEmpty.
  ///
  /// In en, this message translates to:
  /// **'Stress vs Sleep vs HRV correlations will appear here when sufficient data is available.'**
  String get healthStressCorrelationEmpty;

  /// No description provided for @healthStressCorrelationNote.
  ///
  /// In en, this message translates to:
  /// **'Correlation does not imply causation. These are observational patterns only.'**
  String get healthStressCorrelationNote;

  /// No description provided for @healthPss10ResultDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This score reflects your perceived stress over the past month. It is not a clinical diagnosis. If you are experiencing significant stress, consider speaking with a healthcare professional.'**
  String get healthPss10ResultDisclaimer;

  /// No description provided for @healthPss10Reference.
  ///
  /// In en, this message translates to:
  /// **'Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.'**
  String get healthPss10Reference;

  /// No description provided for @healthPss10OptionNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get healthPss10OptionNever;

  /// No description provided for @healthPss10OptionAlmostNever.
  ///
  /// In en, this message translates to:
  /// **'Almost Never'**
  String get healthPss10OptionAlmostNever;

  /// No description provided for @healthPss10OptionSometimes.
  ///
  /// In en, this message translates to:
  /// **'Sometimes'**
  String get healthPss10OptionSometimes;

  /// No description provided for @healthPss10OptionFairlyOften.
  ///
  /// In en, this message translates to:
  /// **'Fairly Often'**
  String get healthPss10OptionFairlyOften;

  /// No description provided for @healthPss10OptionVeryOften.
  ///
  /// In en, this message translates to:
  /// **'Very Often'**
  String get healthPss10OptionVeryOften;

  /// No description provided for @healthPss10Question1.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you been upset because of something that happened unexpectedly?'**
  String get healthPss10Question1;

  /// No description provided for @healthPss10Question2.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you felt that you were unable to control the important things in your life?'**
  String get healthPss10Question2;

  /// No description provided for @healthPss10Question3.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you felt nervous and stressed?'**
  String get healthPss10Question3;

  /// No description provided for @healthPss10Question4.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you felt confident about your ability to handle your personal problems?'**
  String get healthPss10Question4;

  /// No description provided for @healthPss10Question5.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you felt that things were going your way?'**
  String get healthPss10Question5;

  /// No description provided for @healthPss10Question6.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you found that you could not cope with all the things that you had to do?'**
  String get healthPss10Question6;

  /// No description provided for @healthPss10Question7.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you been able to control irritations in your life?'**
  String get healthPss10Question7;

  /// No description provided for @healthPss10Question8.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you felt that you were on top of things?'**
  String get healthPss10Question8;

  /// No description provided for @healthPss10Question9.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you been angered because of things that were outside of your control?'**
  String get healthPss10Question9;

  /// No description provided for @healthPss10Question10.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you felt difficulties were piling up so high that you could not overcome them?'**
  String get healthPss10Question10;

  /// No description provided for @healthTimelinePreventiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Preventive Screenings'**
  String get healthTimelinePreventiveTitle;

  /// No description provided for @healthTimelineDueOverdue.
  ///
  /// In en, this message translates to:
  /// **'Due / Overdue'**
  String get healthTimelineDueOverdue;

  /// No description provided for @healthTimelineUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get healthTimelineUpcoming;

  /// No description provided for @healthTimelineHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get healthTimelineHistory;

  /// No description provided for @healthTimelinePreventiveDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'General health awareness reminders. Consult your healthcare provider for personalized recommendations.'**
  String get healthTimelinePreventiveDisclaimer;

  /// No description provided for @healthAnalyticsCorrelationTitle.
  ///
  /// In en, this message translates to:
  /// **'Correlation Matrix'**
  String get healthAnalyticsCorrelationTitle;

  /// No description provided for @healthAnalyticsNeedsMoreData.
  ///
  /// In en, this message translates to:
  /// **'Analysis needs at least a few weeks of data'**
  String get healthAnalyticsNeedsMoreData;

  /// No description provided for @healthAnalyticsPerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance Analysis'**
  String get healthAnalyticsPerformanceTitle;

  /// No description provided for @healthAnalyticsNoPerformanceIssues.
  ///
  /// In en, this message translates to:
  /// **'No performance issues detected'**
  String get healthAnalyticsNoPerformanceIssues;

  /// No description provided for @healthAnalyticsDeficiencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Deficiency Detection'**
  String get healthAnalyticsDeficiencyTitle;

  /// No description provided for @healthAnalyticsNoDeficiencies.
  ///
  /// In en, this message translates to:
  /// **'No deficiencies detected'**
  String get healthAnalyticsNoDeficiencies;

  /// No description provided for @healthAnalyticsInjuryTitle.
  ///
  /// In en, this message translates to:
  /// **'Injury Prediction'**
  String get healthAnalyticsInjuryTitle;

  /// No description provided for @healthAnalyticsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load data'**
  String get healthAnalyticsLoadError;

  /// No description provided for @healthFitnessLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load data'**
  String get healthFitnessLoadError;

  /// No description provided for @educationAnalyticsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No study activity yet. Your analytics appear here once you add subjects and log sessions.'**
  String get educationAnalyticsEmpty;

  /// No description provided for @educationAnalyticsNoSubjects.
  ///
  /// In en, this message translates to:
  /// **'No logged study in this range.'**
  String get educationAnalyticsNoSubjects;

  /// No description provided for @educationAnalyticsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load analytics.'**
  String get educationAnalyticsError;

  /// No description provided for @educationAnalyticsUnitHours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get educationAnalyticsUnitHours;

  /// No description provided for @educationAnalyticsUnitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get educationAnalyticsUnitDays;

  /// No description provided for @trackersTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get trackersTitle;

  /// No description provided for @trackersAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add measurement'**
  String get trackersAddTooltip;

  /// No description provided for @trackersSegmentActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get trackersSegmentActive;

  /// No description provided for @trackersSegmentArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get trackersSegmentArchived;

  /// No description provided for @trackersEmptyActive.
  ///
  /// In en, this message translates to:
  /// **'No measurements yet.'**
  String get trackersEmptyActive;

  /// No description provided for @trackersEmptyArchived.
  ///
  /// In en, this message translates to:
  /// **'No archived measurements.'**
  String get trackersEmptyArchived;

  /// No description provided for @trackersMenuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get trackersMenuEdit;

  /// No description provided for @trackersMenuPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get trackersMenuPin;

  /// No description provided for @trackersMenuUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get trackersMenuUnpin;

  /// No description provided for @trackersMenuMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move pinned up'**
  String get trackersMenuMoveUp;

  /// No description provided for @trackersMenuMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move pinned down'**
  String get trackersMenuMoveDown;

  /// No description provided for @trackersMenuArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get trackersMenuArchive;

  /// No description provided for @trackersMenuUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get trackersMenuUnarchive;

  /// No description provided for @trackersMaxPinned.
  ///
  /// In en, this message translates to:
  /// **'Max 6 pinned'**
  String get trackersMaxPinned;

  /// No description provided for @trackersInvalidTarget.
  ///
  /// In en, this message translates to:
  /// **'Invalid target value'**
  String get trackersInvalidTarget;

  /// No description provided for @trackersSheetNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Measurement'**
  String get trackersSheetNewTitle;

  /// No description provided for @trackersSheetEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Measurement'**
  String get trackersSheetEditTitle;

  /// No description provided for @trackersFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get trackersFieldTitle;

  /// No description provided for @trackersFieldValueType.
  ///
  /// In en, this message translates to:
  /// **'Value type'**
  String get trackersFieldValueType;

  /// No description provided for @trackersFieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit (optional)'**
  String get trackersFieldUnit;

  /// No description provided for @trackersFieldEnableTarget.
  ///
  /// In en, this message translates to:
  /// **'Enable target'**
  String get trackersFieldEnableTarget;

  /// No description provided for @trackersFieldTargetValue.
  ///
  /// In en, this message translates to:
  /// **'Target value'**
  String get trackersFieldTargetValue;

  /// No description provided for @trackersFieldTargetDirection.
  ///
  /// In en, this message translates to:
  /// **'Target direction'**
  String get trackersFieldTargetDirection;

  /// No description provided for @trackersFieldAggregation.
  ///
  /// In en, this message translates to:
  /// **'Aggregation'**
  String get trackersFieldAggregation;

  /// No description provided for @trackersFieldScaleMin.
  ///
  /// In en, this message translates to:
  /// **'Scale min'**
  String get trackersFieldScaleMin;

  /// No description provided for @trackersFieldScaleMax.
  ///
  /// In en, this message translates to:
  /// **'Scale max'**
  String get trackersFieldScaleMax;

  /// No description provided for @trackersFieldIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get trackersFieldIcon;

  /// No description provided for @trackersFieldColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get trackersFieldColor;

  /// No description provided for @trackersDirectionAtLeast.
  ///
  /// In en, this message translates to:
  /// **'At least'**
  String get trackersDirectionAtLeast;

  /// No description provided for @trackersDirectionAtMost.
  ///
  /// In en, this message translates to:
  /// **'At most'**
  String get trackersDirectionAtMost;

  /// No description provided for @trackersDirectionExact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get trackersDirectionExact;

  /// No description provided for @trackersAggregationSum.
  ///
  /// In en, this message translates to:
  /// **'Sum'**
  String get trackersAggregationSum;

  /// No description provided for @trackersAggregationAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get trackersAggregationAverage;

  /// No description provided for @trackersAggregationLast.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get trackersAggregationLast;

  /// No description provided for @trackersButtonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get trackersButtonCancel;

  /// No description provided for @trackersButtonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get trackersButtonSave;

  /// No description provided for @trackersTypeBoolean.
  ///
  /// In en, this message translates to:
  /// **'Boolean'**
  String get trackersTypeBoolean;

  /// No description provided for @trackersTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get trackersTypeText;

  /// No description provided for @trackersTypeScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get trackersTypeScale;

  /// No description provided for @trackersTypeNumeric.
  ///
  /// In en, this message translates to:
  /// **'Numeric'**
  String get trackersTypeNumeric;

  /// No description provided for @trackersTypeNumericWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Numeric ({unit})'**
  String trackersTypeNumericWithUnit(String unit);

  /// No description provided for @trackersIconFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get trackersIconFitness;

  /// No description provided for @trackersIconFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get trackersIconFood;

  /// No description provided for @trackersIconMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get trackersIconMoney;

  /// No description provided for @trackersIconRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get trackersIconRead;

  /// No description provided for @trackersIconMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get trackersIconMood;

  /// No description provided for @trackersIconWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get trackersIconWater;

  /// No description provided for @trackersIconSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get trackersIconSleep;

  /// No description provided for @trackersIconCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get trackersIconCheck;

  /// No description provided for @trackersIconStar.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get trackersIconStar;

  /// No description provided for @trackersColorDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get trackersColorDefault;

  /// No description provided for @trackersColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get trackersColorBlue;

  /// No description provided for @trackersColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get trackersColorGreen;

  /// No description provided for @trackersColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get trackersColorOrange;

  /// No description provided for @trackersColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get trackersColorPurple;

  /// No description provided for @trackersColorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get trackersColorPink;

  /// No description provided for @trackersColorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get trackersColorRed;

  /// No description provided for @trackersColorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get trackersColorTeal;

  /// No description provided for @trackerDetailDeletedEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted entries'**
  String get trackerDetailDeletedEntriesTitle;

  /// No description provided for @trackerDetailDeletedEntriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No deleted entries to restore.'**
  String get trackerDetailDeletedEntriesEmpty;

  /// No description provided for @trackerDetailRestoreEntry.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get trackerDetailRestoreEntry;

  /// No description provided for @trackerDetailRestoreExplanation.
  ///
  /// In en, this message translates to:
  /// **'Restoring adds the same value, date and note back to this measurement.'**
  String get trackerDetailRestoreExplanation;

  /// No description provided for @trackerDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get trackerDetailTitle;

  /// No description provided for @trackerDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Measurement not found'**
  String get trackerDetailNotFound;

  /// No description provided for @trackerDetailAddEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get trackerDetailAddEntryTooltip;

  /// No description provided for @trackerDetailEmptyEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get trackerDetailEmptyEntries;

  /// No description provided for @trackerDetailMenuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get trackerDetailMenuEdit;

  /// No description provided for @trackerDetailMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get trackerDetailMenuDelete;

  /// No description provided for @trackerDetailDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry?'**
  String get trackerDetailDeleteDialogTitle;

  /// No description provided for @trackerDetailDeleteDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove the entry from your measurement.'**
  String get trackerDetailDeleteDialogBody;

  /// No description provided for @trackerDetailButtonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get trackerDetailButtonCancel;

  /// No description provided for @trackerDetailButtonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get trackerDetailButtonDelete;

  /// No description provided for @trackerDetailButtonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get trackerDetailButtonSave;

  /// No description provided for @trackerDetailEntrySheetNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Entry'**
  String get trackerDetailEntrySheetNewTitle;

  /// No description provided for @trackerDetailEntrySheetEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Entry'**
  String get trackerDetailEntrySheetEditTitle;

  /// No description provided for @trackerDetailPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get trackerDetailPickDate;

  /// No description provided for @trackerDetailPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick time'**
  String get trackerDetailPickTime;

  /// No description provided for @trackerDetailEntryDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get trackerDetailEntryDone;

  /// No description provided for @trackerDetailEntryValueWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Value ({unit})'**
  String trackerDetailEntryValueWithUnit(String unit);

  /// No description provided for @trackerDetailEntryFieldText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get trackerDetailEntryFieldText;

  /// No description provided for @trackerDetailEntryFieldValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get trackerDetailEntryFieldValue;

  /// No description provided for @trackerDetailEntryFieldValueWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Value ({unit})'**
  String trackerDetailEntryFieldValueWithUnit(String unit);

  /// No description provided for @trackerDetailEntryFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get trackerDetailEntryFieldNote;

  /// No description provided for @trackerDetailValueDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get trackerDetailValueDone;

  /// No description provided for @trackerDetailValueNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get trackerDetailValueNotDone;

  /// No description provided for @trackerDetailValueText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get trackerDetailValueText;

  /// No description provided for @trackerDetailTypeBoolean.
  ///
  /// In en, this message translates to:
  /// **'Boolean'**
  String get trackerDetailTypeBoolean;

  /// No description provided for @trackerDetailTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get trackerDetailTypeText;

  /// No description provided for @trackerDetailTypeScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get trackerDetailTypeScale;

  /// No description provided for @trackerDetailTypeNumeric.
  ///
  /// In en, this message translates to:
  /// **'Numeric'**
  String get trackerDetailTypeNumeric;

  /// No description provided for @trackerDetailTypeNumericWithUnit.
  ///
  /// In en, this message translates to:
  /// **'Numeric ({unit})'**
  String trackerDetailTypeNumericWithUnit(String unit);

  /// No description provided for @archiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive Center'**
  String get archiveTitle;

  /// No description provided for @archiveActionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get archiveActionCancel;

  /// No description provided for @archiveActionSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get archiveActionSelect;

  /// No description provided for @archiveSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search archived categories'**
  String get archiveSearchLabel;

  /// No description provided for @archiveEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No archived categories'**
  String get archiveEmptyTitle;

  /// No description provided for @archiveEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Archived categories will show up here.'**
  String get archiveEmptyMessage;

  /// No description provided for @archiveArchivedOn.
  ///
  /// In en, this message translates to:
  /// **'Archived {date}'**
  String archiveArchivedOn(String date);

  /// No description provided for @archiveMenuUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get archiveMenuUnarchive;

  /// No description provided for @archiveMenuDeletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get archiveMenuDeletePermanently;

  /// No description provided for @archiveSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String archiveSelectedCount(int count);

  /// No description provided for @archiveBulkDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get archiveBulkDelete;

  /// No description provided for @archiveBulkUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive ({count})'**
  String archiveBulkUnarchive(int count);

  /// No description provided for @archiveUnarchiveOneTitle.
  ///
  /// In en, this message translates to:
  /// **'Unarchive \"{title}\"?'**
  String archiveUnarchiveOneTitle(String title);

  /// No description provided for @archiveUnarchiveManyTitle.
  ///
  /// In en, this message translates to:
  /// **'Unarchive selected categories?'**
  String get archiveUnarchiveManyTitle;

  /// No description provided for @archiveDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get archiveDialogCancel;

  /// No description provided for @archiveDialogUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get archiveDialogUnarchive;

  /// No description provided for @archiveDialogDeletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get archiveDialogDeletePermanently;

  /// No description provided for @archiveDeleteOneTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\" permanently?'**
  String archiveDeleteOneTitle(String title);

  /// No description provided for @archiveDeleteOneBody.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. This measurement, its entries and plans will be deleted. Cloud deletion requires a connection and will remain pending until confirmed.'**
  String get archiveDeleteOneBody;

  /// No description provided for @archiveDeleteManyTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} categories permanently?'**
  String archiveDeleteManyTitle(int count);

  /// No description provided for @archiveDeleteManyBody.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. These measurements, their entries and plans will be deleted. Cloud deletion requires a connection and will remain pending until confirmed.'**
  String get archiveDeleteManyBody;

  /// No description provided for @archiveRemotePending.
  ///
  /// In en, this message translates to:
  /// **'Cloud deletion is not yet confirmed. Connect to the internet and retry.'**
  String get archiveRemotePending;

  /// No description provided for @archiveDeletedLocally.
  ///
  /// In en, this message translates to:
  /// **'Deleted from this device. Cloud deletion is pending.'**
  String get archiveDeletedLocally;

  /// No description provided for @archiveRemoteConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Cloud deletion confirmed.'**
  String get archiveRemoteConfirmed;

  /// No description provided for @archiveSelectionChanged.
  ///
  /// In en, this message translates to:
  /// **'The archive has changed. Review your selection and try again.'**
  String get archiveSelectionChanged;

  /// No description provided for @archiveSnackRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get archiveSnackRestored;

  /// No description provided for @archiveSnackDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted permanently'**
  String get archiveSnackDeleted;

  /// No description provided for @archiveSnackDeletedMany.
  ///
  /// In en, this message translates to:
  /// **'{count} categories deleted permanently'**
  String archiveSnackDeletedMany(int count);

  /// No description provided for @archiveDateToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get archiveDateToday;

  /// No description provided for @archiveDateYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get archiveDateYesterday;

  /// No description provided for @archiveDateDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String archiveDateDaysAgo(int count);

  /// No description provided for @archiveDateOn.
  ///
  /// In en, this message translates to:
  /// **'on {month}/{day}/{year}'**
  String archiveDateOn(int year, int month, int day);

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTitle;

  /// No description provided for @exportSectionFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get exportSectionFormat;

  /// No description provided for @exportSectionCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get exportSectionCategory;

  /// No description provided for @exportSectionDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get exportSectionDateRange;

  /// No description provided for @exportSectionPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get exportSectionPreview;

  /// No description provided for @exportAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get exportAllCategories;

  /// No description provided for @exportCategoryArchivedSuffix.
  ///
  /// In en, this message translates to:
  /// **'{title} (archived)'**
  String exportCategoryArchivedSuffix(String title);

  /// No description provided for @exportFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get exportFieldCategory;

  /// No description provided for @exportIncludeArchived.
  ///
  /// In en, this message translates to:
  /// **'Include archived categories'**
  String get exportIncludeArchived;

  /// No description provided for @exportRangeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get exportRangeCustom;

  /// No description provided for @exportPreviewWillExport.
  ///
  /// In en, this message translates to:
  /// **'Will export: {count} entries'**
  String exportPreviewWillExport(int count);

  /// No description provided for @exportPreviewSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped invalid: {count}'**
  String exportPreviewSkipped(int count);

  /// No description provided for @exportPreviewRange.
  ///
  /// In en, this message translates to:
  /// **'Range: {start} → {end}'**
  String exportPreviewRange(String start, String end);

  /// No description provided for @exportPreviewCategory.
  ///
  /// In en, this message translates to:
  /// **'Category: {label}'**
  String exportPreviewCategory(String label);

  /// No description provided for @exportButtonExport.
  ///
  /// In en, this message translates to:
  /// **'Export to file'**
  String get exportButtonExport;

  /// No description provided for @exportButtonExporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting...'**
  String get exportButtonExporting;

  /// No description provided for @exportLastPathTitle.
  ///
  /// In en, this message translates to:
  /// **'Last export path'**
  String get exportLastPathTitle;

  /// No description provided for @exportCopyPath.
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get exportCopyPath;

  /// No description provided for @exportSnackPathCopied.
  ///
  /// In en, this message translates to:
  /// **'Path copied'**
  String get exportSnackPathCopied;

  /// No description provided for @exportErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get exportErrorTitle;

  /// No description provided for @exportSnackFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get exportSnackFailed;

  /// No description provided for @exportSnackDone.
  ///
  /// In en, this message translates to:
  /// **'Exported'**
  String get exportSnackDone;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchTabEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries ({count})'**
  String searchTabEntries(int count);

  /// No description provided for @searchTabCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories ({count})'**
  String searchTabCategories(int count);

  /// No description provided for @searchLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get searchLoadingTitle;

  /// No description provided for @searchLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Preparing search…'**
  String get searchLoadingMessage;

  /// No description provided for @searchTypeToSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Type to search'**
  String get searchTypeToSearchTitle;

  /// No description provided for @searchEntriesHint.
  ///
  /// In en, this message translates to:
  /// **'Search entries by note, value, or category.'**
  String get searchEntriesHint;

  /// No description provided for @searchCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Search categories by title.'**
  String get searchCategoriesHint;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get searchNoResultsTitle;

  /// No description provided for @searchNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another search.'**
  String get searchNoResultsMessage;

  /// No description provided for @searchShowingLatest.
  ///
  /// In en, this message translates to:
  /// **'Showing latest {count} (refine to see more)'**
  String searchShowingLatest(int count);

  /// No description provided for @searchFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchFieldLabel;

  /// No description provided for @searchFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchFilterAll;

  /// No description provided for @searchFilterCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get searchFilterCustom;

  /// No description provided for @searchIncludeArchived.
  ///
  /// In en, this message translates to:
  /// **'Include archived'**
  String get searchIncludeArchived;

  /// No description provided for @searchFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get searchFieldCategory;

  /// No description provided for @searchAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get searchAllCategories;

  /// No description provided for @searchCategoryArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get searchCategoryArchived;

  /// No description provided for @searchCategoryActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get searchCategoryActive;

  /// No description provided for @searchErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Failed to load search'**
  String get searchErrorTitle;

  /// No description provided for @healthLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Logs'**
  String get healthLogsTitle;

  /// No description provided for @healthLogsLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading logs'**
  String get healthLogsLoadingTitle;

  /// No description provided for @healthLogsLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching recent health logs...'**
  String get healthLogsLoadingMessage;

  /// No description provided for @healthLogsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Failed to load logs'**
  String get healthLogsErrorTitle;

  /// No description provided for @healthLogsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get healthLogsRetry;

  /// No description provided for @healthLogsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get healthLogsFilterAll;

  /// No description provided for @healthLogsFilterError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get healthLogsFilterError;

  /// No description provided for @healthLogsFilterWarn.
  ///
  /// In en, this message translates to:
  /// **'Warn'**
  String get healthLogsFilterWarn;

  /// No description provided for @healthLogsFilterInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get healthLogsFilterInfo;

  /// No description provided for @healthLogsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get healthLogsCopy;

  /// No description provided for @healthLogsExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get healthLogsExport;

  /// No description provided for @healthLogsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get healthLogsClear;

  /// No description provided for @healthLogsShowingLatest.
  ///
  /// In en, this message translates to:
  /// **'Showing latest {count}'**
  String healthLogsShowingLatest(int count);

  /// No description provided for @healthLogsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No logs yet'**
  String get healthLogsEmptyTitle;

  /// No description provided for @healthLogsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Health logs will appear here.'**
  String get healthLogsEmptyMessage;

  /// No description provided for @healthLogsEmptyFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'No logs for this filter'**
  String get healthLogsEmptyFilterTitle;

  /// No description provided for @healthLogsEmptyFilterMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another filter.'**
  String get healthLogsEmptyFilterMessage;

  /// No description provided for @healthLogsSnackCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get healthLogsSnackCopied;

  /// No description provided for @healthLogsExportUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Export not supported yet'**
  String get healthLogsExportUnsupported;

  /// No description provided for @healthLogsExportedTo.
  ///
  /// In en, this message translates to:
  /// **'Exported to {path}'**
  String healthLogsExportedTo(String path);

  /// No description provided for @healthLogsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get healthLogsExportFailed;

  /// No description provided for @healthLogsClearDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all health logs?'**
  String get healthLogsClearDialogTitle;

  /// No description provided for @healthLogsClearDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove all logs.'**
  String get healthLogsClearDialogBody;

  /// No description provided for @healthLogsDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get healthLogsDialogCancel;

  /// No description provided for @healthLogsDialogClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get healthLogsDialogClear;

  /// No description provided for @healthLogsSnackCleared.
  ///
  /// In en, this message translates to:
  /// **'Logs cleared'**
  String get healthLogsSnackCleared;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get calendarTitle;

  /// No description provided for @calendarEmptyDay.
  ///
  /// In en, this message translates to:
  /// **'No entries for this day.'**
  String get calendarEmptyDay;

  /// No description provided for @calendarUnknownLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get calendarUnknownLabel;

  /// No description provided for @calendarKcal.
  ///
  /// In en, this message translates to:
  /// **'{calories} kcal'**
  String calendarKcal(int calories);

  /// No description provided for @monthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly • {year}-{month}'**
  String monthlyTitle(int year, String month);

  /// No description provided for @monthlyPrevTooltip.
  ///
  /// In en, this message translates to:
  /// **'Prev'**
  String get monthlyPrevTooltip;

  /// No description provided for @monthlyNextTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get monthlyNextTooltip;

  /// No description provided for @monthlyBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak: {count}'**
  String monthlyBestStreak(int count);

  /// No description provided for @monthlyWeekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get monthlyWeekdayMon;

  /// No description provided for @monthlyWeekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get monthlyWeekdayTue;

  /// No description provided for @monthlyWeekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get monthlyWeekdayWed;

  /// No description provided for @monthlyWeekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get monthlyWeekdayThu;

  /// No description provided for @monthlyWeekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get monthlyWeekdayFri;

  /// No description provided for @monthlyWeekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get monthlyWeekdaySat;

  /// No description provided for @monthlyWeekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get monthlyWeekdaySun;

  /// No description provided for @monthlyDayDone.
  ///
  /// In en, this message translates to:
  /// **'Done: {done}/{total}'**
  String monthlyDayDone(int done, int total);

  /// No description provided for @templatesMetaMarkerCount.
  ///
  /// In en, this message translates to:
  /// **'{count} markers'**
  String templatesMetaMarkerCount(int count);

  /// No description provided for @templatesMetaMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String templatesMetaMinutes(int minutes);

  /// No description provided for @templatesMetaHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String templatesMetaHours(int hours);

  /// No description provided for @templatesMetaWeeks.
  ///
  /// In en, this message translates to:
  /// **'{weeks} weeks'**
  String templatesMetaWeeks(int weeks);

  /// No description provided for @templatesMetaDaysPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{days} days / week'**
  String templatesMetaDaysPerWeek(int days);

  /// No description provided for @templatesMetaFastCycle.
  ///
  /// In en, this message translates to:
  /// **'Fast cycle'**
  String get templatesMetaFastCycle;

  /// No description provided for @templatesMetaSustainable.
  ///
  /// In en, this message translates to:
  /// **'Sustainable'**
  String get templatesMetaSustainable;

  /// No description provided for @templatesMetaLowCarbGrams.
  ///
  /// In en, this message translates to:
  /// **'< 100 g carbs'**
  String get templatesMetaLowCarbGrams;

  /// No description provided for @templatesMetaMinuteRange.
  ///
  /// In en, this message translates to:
  /// **'45-60 min'**
  String get templatesMetaMinuteRange;

  /// No description provided for @templatesMetaDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get templatesMetaDaily;

  /// No description provided for @templatesDomainBloodwork.
  ///
  /// In en, this message translates to:
  /// **'Blood'**
  String get templatesDomainBloodwork;

  /// No description provided for @templatesDomainBreathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get templatesDomainBreathing;

  /// No description provided for @templatesDomainRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get templatesDomainRoutine;

  /// No description provided for @templatesDomainDiet.
  ///
  /// In en, this message translates to:
  /// **'Diet'**
  String get templatesDomainDiet;

  /// No description provided for @templatesDomainWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get templatesDomainWorkout;

  /// No description provided for @templatesDomainSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get templatesDomainSleep;

  /// No description provided for @templatesBreathingBoxTitle.
  ///
  /// In en, this message translates to:
  /// **'Box breathing'**
  String get templatesBreathingBoxTitle;

  /// No description provided for @templatesBreathingBoxTagline.
  ///
  /// In en, this message translates to:
  /// **'Balance and focus'**
  String get templatesBreathingBoxTagline;

  /// No description provided for @templatesBreathing478Title.
  ///
  /// In en, this message translates to:
  /// **'4-7-8 technique'**
  String get templatesBreathing478Title;

  /// No description provided for @templatesBreathing478Tagline.
  ///
  /// In en, this message translates to:
  /// **'Calm before sleep'**
  String get templatesBreathing478Tagline;

  /// No description provided for @templatesBreathingCoherentTitle.
  ///
  /// In en, this message translates to:
  /// **'Coherent breathing'**
  String get templatesBreathingCoherentTitle;

  /// No description provided for @templatesBreathingCoherentTagline.
  ///
  /// In en, this message translates to:
  /// **'Heart rate variability'**
  String get templatesBreathingCoherentTagline;

  /// No description provided for @templatesBreathingTriangleTitle.
  ///
  /// In en, this message translates to:
  /// **'Triangle breathing'**
  String get templatesBreathingTriangleTitle;

  /// No description provided for @templatesBreathingTriangleTagline.
  ///
  /// In en, this message translates to:
  /// **'A simple start'**
  String get templatesBreathingTriangleTagline;

  /// No description provided for @templatesBreathingExtendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Extended exhale'**
  String get templatesBreathingExtendedTitle;

  /// No description provided for @templatesBreathingExtendedTagline.
  ///
  /// In en, this message translates to:
  /// **'Parasympathetic activation'**
  String get templatesBreathingExtendedTagline;

  /// No description provided for @templatesBreathingWimHofTitle.
  ///
  /// In en, this message translates to:
  /// **'Wim Hof'**
  String get templatesBreathingWimHofTitle;

  /// No description provided for @templatesBreathingWimHofTagline.
  ///
  /// In en, this message translates to:
  /// **'Energy and resilience'**
  String get templatesBreathingWimHofTagline;

  /// No description provided for @templatesRoutineMorningTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning routine'**
  String get templatesRoutineMorningTitle;

  /// No description provided for @templatesRoutineMorningTagline.
  ///
  /// In en, this message translates to:
  /// **'Start to an ideal day'**
  String get templatesRoutineMorningTagline;

  /// No description provided for @templatesRoutineEveningTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening routine'**
  String get templatesRoutineEveningTitle;

  /// No description provided for @templatesRoutineEveningTagline.
  ///
  /// In en, this message translates to:
  /// **'Rest and prepare'**
  String get templatesRoutineEveningTagline;

  /// No description provided for @templatesRoutineDeepWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Deep work block'**
  String get templatesRoutineDeepWorkTitle;

  /// No description provided for @templatesRoutineDeepWorkTagline.
  ///
  /// In en, this message translates to:
  /// **'90 min focus session'**
  String get templatesRoutineDeepWorkTagline;

  /// No description provided for @templatesDietMediterraneanTitle.
  ///
  /// In en, this message translates to:
  /// **'Mediterranean diet'**
  String get templatesDietMediterraneanTitle;

  /// No description provided for @templatesDietMediterraneanTagline.
  ///
  /// In en, this message translates to:
  /// **'Balanced long term'**
  String get templatesDietMediterraneanTagline;

  /// No description provided for @templatesDietLowCarbTitle.
  ///
  /// In en, this message translates to:
  /// **'Low carb'**
  String get templatesDietLowCarbTitle;

  /// No description provided for @templatesDietLowCarbTagline.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar control'**
  String get templatesDietLowCarbTagline;

  /// No description provided for @templatesDietFasting168Title.
  ///
  /// In en, this message translates to:
  /// **'Intermittent fasting 16/8'**
  String get templatesDietFasting168Title;

  /// No description provided for @templatesDietFasting168Tagline.
  ///
  /// In en, this message translates to:
  /// **'Metabolic flexibility'**
  String get templatesDietFasting168Tagline;

  /// No description provided for @templatesWorkoutPplTitle.
  ///
  /// In en, this message translates to:
  /// **'Push / Pull / Legs'**
  String get templatesWorkoutPplTitle;

  /// No description provided for @templatesWorkoutPplTagline.
  ///
  /// In en, this message translates to:
  /// **'Classic hypertrophy'**
  String get templatesWorkoutPplTagline;

  /// No description provided for @templatesWorkoutFullBodyTitle.
  ///
  /// In en, this message translates to:
  /// **'Full body'**
  String get templatesWorkoutFullBodyTitle;

  /// No description provided for @templatesWorkoutFullBodyTagline.
  ///
  /// In en, this message translates to:
  /// **'Beginner level'**
  String get templatesWorkoutFullBodyTagline;

  /// No description provided for @templatesWorkoutZone2Title.
  ///
  /// In en, this message translates to:
  /// **'Zone 2 cardio'**
  String get templatesWorkoutZone2Title;

  /// No description provided for @templatesWorkoutZone2Tagline.
  ///
  /// In en, this message translates to:
  /// **'Mitochondrial capacity'**
  String get templatesWorkoutZone2Tagline;

  /// No description provided for @templatesSleepHygieneTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep hygiene protocol'**
  String get templatesSleepHygieneTitle;

  /// No description provided for @templatesSleepHygieneTagline.
  ///
  /// In en, this message translates to:
  /// **'Circadian reset'**
  String get templatesSleepHygieneTagline;

  /// No description provided for @templatesSleepBlueLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Blue light diet'**
  String get templatesSleepBlueLightTitle;

  /// No description provided for @templatesSleepBlueLightTagline.
  ///
  /// In en, this message translates to:
  /// **'Melatonin protection'**
  String get templatesSleepBlueLightTagline;

  /// No description provided for @todayMoodTrendEmpty.
  ///
  /// In en, this message translates to:
  /// **'No mood entries yet. Start by logging today.'**
  String get todayMoodTrendEmpty;

  /// No description provided for @todayMoodSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get todayMoodSaveError;

  /// No description provided for @todayMoodEmotionHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get todayMoodEmotionHappy;

  /// No description provided for @todayMoodEmotionPeaceful.
  ///
  /// In en, this message translates to:
  /// **'Peaceful'**
  String get todayMoodEmotionPeaceful;

  /// No description provided for @todayMoodEmotionMotivated.
  ///
  /// In en, this message translates to:
  /// **'Motivated'**
  String get todayMoodEmotionMotivated;

  /// No description provided for @todayMoodEmotionWorried.
  ///
  /// In en, this message translates to:
  /// **'Worried'**
  String get todayMoodEmotionWorried;

  /// No description provided for @todayMoodEmotionStressed.
  ///
  /// In en, this message translates to:
  /// **'Stressed'**
  String get todayMoodEmotionStressed;

  /// No description provided for @todayMoodEmotionTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get todayMoodEmotionTired;

  /// No description provided for @todayMoodEmotionSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get todayMoodEmotionSad;

  /// No description provided for @todayMoodEmotionAngry.
  ///
  /// In en, this message translates to:
  /// **'Angry'**
  String get todayMoodEmotionAngry;

  /// No description provided for @todayMoodEmotionFocused.
  ///
  /// In en, this message translates to:
  /// **'Focused'**
  String get todayMoodEmotionFocused;

  /// No description provided for @todayMoodEmotionJoyful.
  ///
  /// In en, this message translates to:
  /// **'Joyful'**
  String get todayMoodEmotionJoyful;

  /// No description provided for @todayMoodEmotionGrateful.
  ///
  /// In en, this message translates to:
  /// **'Grateful'**
  String get todayMoodEmotionGrateful;

  /// No description provided for @todayMoodEmotionAnxious.
  ///
  /// In en, this message translates to:
  /// **'Anxious'**
  String get todayMoodEmotionAnxious;

  /// No description provided for @todayMoodTriggerWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get todayMoodTriggerWork;

  /// No description provided for @todayMoodTriggerFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get todayMoodTriggerFamily;

  /// No description provided for @todayMoodTriggerHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get todayMoodTriggerHealth;

  /// No description provided for @todayMoodTriggerMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get todayMoodTriggerMoney;

  /// No description provided for @todayMoodTriggerRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get todayMoodTriggerRelationship;

  /// No description provided for @todayMoodTriggerSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get todayMoodTriggerSleep;

  /// No description provided for @todayMoodTriggerOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get todayMoodTriggerOther;

  /// No description provided for @lifeMeditationOutlineNote.
  ///
  /// In en, this message translates to:
  /// **'This is a program outline — work through the steps above at your own pace.'**
  String get lifeMeditationOutlineNote;

  /// No description provided for @financePortfolioEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any assets yet.'**
  String get financePortfolioEmptyTitle;

  /// No description provided for @financePortfolioEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the current value of the assets you own; your net worth and allocation appear here.'**
  String get financePortfolioEmptyBody;

  /// No description provided for @financePortfolioAddAssetButton.
  ///
  /// In en, this message translates to:
  /// **'Add asset'**
  String get financePortfolioAddAssetButton;

  /// No description provided for @financePortfolioFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add asset'**
  String get financePortfolioFormAddTitle;

  /// No description provided for @financePortfolioFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit asset'**
  String get financePortfolioFormEditTitle;

  /// No description provided for @financePortfolioFieldName.
  ///
  /// In en, this message translates to:
  /// **'Asset name'**
  String get financePortfolioFieldName;

  /// No description provided for @financePortfolioFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type (e.g. cash, gold, fund)'**
  String get financePortfolioFieldType;

  /// No description provided for @financePortfolioFieldValue.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get financePortfolioFieldValue;

  /// No description provided for @financeFormSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get financeFormSaveButton;

  /// No description provided for @financeFormDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get financeFormDeleteButton;

  /// No description provided for @financeAssetTypeOther.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get financeAssetTypeOther;

  /// No description provided for @financeBudgetEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any budgets yet.'**
  String get financeBudgetEmptyTitle;

  /// No description provided for @financeBudgetEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly limit per category; your spending is calculated automatically from real transactions.'**
  String get financeBudgetEmptyBody;

  /// No description provided for @financeBudgetAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get financeBudgetAddButton;

  /// No description provided for @financeBudgetOfTotal.
  ///
  /// In en, this message translates to:
  /// **'/ {total} budget'**
  String financeBudgetOfTotal(String total);

  /// No description provided for @financeBudgetConsumedPct.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used'**
  String financeBudgetConsumedPct(int percent);

  /// No description provided for @financeBudgetFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get financeBudgetFormAddTitle;

  /// No description provided for @financeBudgetFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get financeBudgetFormEditTitle;

  /// No description provided for @financeBudgetFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get financeBudgetFieldCategory;

  /// No description provided for @financeBudgetFieldLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get financeBudgetFieldLimit;

  /// No description provided for @financeGoalsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any goals yet.'**
  String get financeGoalsEmptyTitle;

  /// No description provided for @financeGoalsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Set a savings goal; we\'ll track your progress and estimated finish.'**
  String get financeGoalsEmptyBody;

  /// No description provided for @financeGoalsAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get financeGoalsAddButton;

  /// No description provided for @financeGoalsActiveAverage.
  ///
  /// In en, this message translates to:
  /// **'{count} active goals · average'**
  String financeGoalsActiveAverage(int count);

  /// No description provided for @financeGoalsEtaCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get financeGoalsEtaCompleted;

  /// No description provided for @financeGoalsEtaMonths.
  ///
  /// In en, this message translates to:
  /// **'~{months} months · {amount}/month'**
  String financeGoalsEtaMonths(int months, String amount);

  /// No description provided for @financeGoalsEtaNoContribution.
  ///
  /// In en, this message translates to:
  /// **'no monthly contribution set'**
  String get financeGoalsEtaNoContribution;

  /// No description provided for @financeGoalsFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get financeGoalsFormAddTitle;

  /// No description provided for @financeGoalsFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get financeGoalsFormEditTitle;

  /// No description provided for @financeGoalsFieldName.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get financeGoalsFieldName;

  /// No description provided for @financeGoalsFieldTarget.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get financeGoalsFieldTarget;

  /// No description provided for @financeGoalsFieldCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current amount'**
  String get financeGoalsFieldCurrent;

  /// No description provided for @financeGoalsFieldMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly contribution'**
  String get financeGoalsFieldMonthly;

  /// No description provided for @financeSubsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any subscriptions yet.'**
  String get financeSubsEmptyTitle;

  /// No description provided for @financeSubsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your active subscriptions; see your total monthly cost in one place.'**
  String get financeSubsEmptyBody;

  /// No description provided for @financeSubsAddSubscriptionButton.
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get financeSubsAddSubscriptionButton;

  /// No description provided for @financeSubsActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active subscriptions'**
  String financeSubsActiveCount(int count);

  /// No description provided for @financeSubsPerMonth.
  ///
  /// In en, this message translates to:
  /// **'/ mo'**
  String get financeSubsPerMonth;

  /// No description provided for @financeSubsPerYear.
  ///
  /// In en, this message translates to:
  /// **'/ yr'**
  String get financeSubsPerYear;

  /// No description provided for @financeSubsFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get financeSubsFormAddTitle;

  /// No description provided for @financeSubsFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit subscription'**
  String get financeSubsFormEditTitle;

  /// No description provided for @financeSubsFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get financeSubsFieldName;

  /// No description provided for @financeSubsFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get financeSubsFieldAmount;

  /// No description provided for @financeSubsFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category (e.g. entertainment)'**
  String get financeSubsFieldCategory;

  /// No description provided for @financeSubsPeriodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get financeSubsPeriodMonthly;

  /// No description provided for @financeSubsPeriodYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get financeSubsPeriodYearly;

  /// No description provided for @diagnosticsTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Settings · Diagnostics'**
  String get diagnosticsTopBarLabel;

  /// No description provided for @diagnosticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnosticsTitle;

  /// No description provided for @diagnosticsIntro.
  ///
  /// In en, this message translates to:
  /// **'This file contains technical info and recent logs; it\'s used for troubleshooting.'**
  String get diagnosticsIntro;

  /// No description provided for @diagnosticsGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get diagnosticsGenerating;

  /// No description provided for @diagnosticsGenerateExport.
  ///
  /// In en, this message translates to:
  /// **'Generate & Export'**
  String get diagnosticsGenerateExport;

  /// No description provided for @diagnosticsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get diagnosticsExportFailed;

  /// No description provided for @diagnosticsExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics exported'**
  String get diagnosticsExportSuccess;

  /// No description provided for @diagnosticsLastGenerated.
  ///
  /// In en, this message translates to:
  /// **'Last generated'**
  String get diagnosticsLastGenerated;

  /// No description provided for @diagnosticsCopyPath.
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get diagnosticsCopyPath;

  /// No description provided for @diagnosticsPathCopied.
  ///
  /// In en, this message translates to:
  /// **'Path copied'**
  String get diagnosticsPathCopied;

  /// No description provided for @aiJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Entry'**
  String get aiJournalTitle;

  /// No description provided for @aiJournalInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tell me what you did today and I\'ll log it for you.'**
  String get aiJournalInstruction;

  /// No description provided for @aiJournalHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"Worked out for 45min, ate chicken salad ~500cal, drank 2L water, studied math for 30min\"'**
  String get aiJournalHint;

  /// No description provided for @aiJournalSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Analyze & Log'**
  String get aiJournalSubmitButton;

  /// No description provided for @aiJournalStatusAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing…'**
  String get aiJournalStatusAnalyzing;

  /// No description provided for @aiJournalStatusApplying.
  ///
  /// In en, this message translates to:
  /// **'Applying…'**
  String get aiJournalStatusApplying;

  /// No description provided for @aiJournalStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get aiJournalStatusCancelled;

  /// No description provided for @aiJournalNothingApplied.
  ///
  /// In en, this message translates to:
  /// **'Nothing could be saved — your text is still here. Try again or log it manually.'**
  String get aiJournalNothingApplied;

  /// No description provided for @aiJournalStatusApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied {count} actions'**
  String aiJournalStatusApplied(int count);

  /// No description provided for @aiJournalCloudDisabled.
  ///
  /// In en, this message translates to:
  /// **'AI is not enabled. Your text is kept; manual entry remains available.'**
  String get aiJournalCloudDisabled;

  /// No description provided for @healthNoTrainingYet.
  ///
  /// In en, this message translates to:
  /// **'No training logged yet. Use the add button to log your first session.'**
  String get healthNoTrainingYet;

  /// No description provided for @healthNoBodyDataYet.
  ///
  /// In en, this message translates to:
  /// **'No body composition data yet.'**
  String get healthNoBodyDataYet;

  /// No description provided for @healthNoNutritionYet.
  ///
  /// In en, this message translates to:
  /// **'No nutrition logged yet. Use the add button to log your first meal.'**
  String get healthNoNutritionYet;

  /// No description provided for @healthNoMealsLogged.
  ///
  /// In en, this message translates to:
  /// **'No meals logged for today.'**
  String get healthNoMealsLogged;

  /// No description provided for @healthBiologyTopBarLabel.
  ///
  /// In en, this message translates to:
  /// **'Health · Biology'**
  String get healthBiologyTopBarLabel;

  /// No description provided for @healthNoVitalsYet.
  ///
  /// In en, this message translates to:
  /// **'No vital measurements yet. Use the add button to log your first reading.'**
  String get healthNoVitalsYet;

  /// No description provided for @healthNoBloodPanelYet.
  ///
  /// In en, this message translates to:
  /// **'No blood panel recorded yet.'**
  String get healthNoBloodPanelYet;

  /// No description provided for @healthNoNutrientPanelYet.
  ///
  /// In en, this message translates to:
  /// **'No nutrient panel recorded yet.'**
  String get healthNoNutrientPanelYet;

  /// No description provided for @healthSupplementStackTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s supplements'**
  String get healthSupplementStackTitle;

  /// No description provided for @archivedCatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Archived Categories'**
  String get archivedCatsTitle;

  /// No description provided for @archivedCatsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No archived titles'**
  String get archivedCatsEmptyTitle;

  /// No description provided for @archivedCatsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Archive a category to see it here.'**
  String get archivedCatsEmptyMessage;

  /// No description provided for @archivedCatsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Failed to load archived categories'**
  String get archivedCatsErrorTitle;

  /// No description provided for @archivedCatsErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get archivedCatsErrorMessage;

  /// No description provided for @archivedCatsUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit: {unit}'**
  String archivedCatsUnitLabel(String unit);

  /// No description provided for @archivedCatsUnarchiveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get archivedCatsUnarchiveTooltip;

  /// No description provided for @archivedCatsUnarchivedSnack.
  ///
  /// In en, this message translates to:
  /// **'Category unarchived'**
  String get archivedCatsUnarchivedSnack;

  /// No description provided for @archivedCatsActionFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Action failed'**
  String get archivedCatsActionFailedSnack;

  /// No description provided for @archivedCatsTypeBoolean.
  ///
  /// In en, this message translates to:
  /// **'Boolean'**
  String get archivedCatsTypeBoolean;

  /// No description provided for @archivedCatsTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get archivedCatsTypeText;

  /// No description provided for @archivedCatsTypeScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get archivedCatsTypeScale;

  /// No description provided for @archivedCatsTypeNumeric.
  ///
  /// In en, this message translates to:
  /// **'Numeric'**
  String get archivedCatsTypeNumeric;

  /// No description provided for @sysRecoverySecurityWarning.
  ///
  /// In en, this message translates to:
  /// **'SECURITY WARNING'**
  String get sysRecoverySecurityWarning;

  /// No description provided for @sysRecoveryDbFailed.
  ///
  /// In en, this message translates to:
  /// **'The database could not be opened.'**
  String get sysRecoveryDbFailed;

  /// No description provided for @sysRecoveryKeyAccessUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The app cannot access the security key for your data right now. Retry when secure storage is available, or contact support. Resetting local data will not restore key access.'**
  String get sysRecoveryKeyAccessUnavailable;

  /// No description provided for @sysRecoveryTemporaryFault.
  ///
  /// In en, this message translates to:
  /// **'Your data is still on this phone. Free up storage or wait a moment, then try again. If this keeps happening, contact support.'**
  String get sysRecoveryTemporaryFault;

  /// No description provided for @sysRecoveryResetUnfinished.
  ///
  /// In en, this message translates to:
  /// **'The reset is not finished. Some data may already be deleted. Continuing deletes the rest.'**
  String get sysRecoveryResetUnfinished;

  /// No description provided for @sysRecoveryFaultPersists.
  ///
  /// In en, this message translates to:
  /// **'The app could not open your data on several starts. The data is still on this phone. First restart the phone, update the app and try again. If that does not help, contact support, or reset and start fresh.'**
  String get sysRecoveryFaultPersists;

  /// No description provided for @sysRecoveryKeyMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is still on this phone, but its security key did not come over with it when the phone was backed up or switched.\n\nOn your old phone, update the app and create a transfer file with “{feature}” in Settings. Or set this phone up again from an encrypted computer backup.\n\nIf you no longer have the old phone, this data cannot be opened. You can reset and start fresh.'**
  String sysRecoveryKeyMissingBody(String feature);

  /// No description provided for @sysRecoveryKeyMissingBodyAndroid.
  ///
  /// In en, this message translates to:
  /// **'Your data is still on this phone, but its security key did not come over with it when the phone was backed up or switched.\n\nOn your old phone, update the app and create a transfer file with “{feature}” in Settings.\n\nIf you no longer have the old phone, this data cannot be opened. You can reset and start fresh.'**
  String sysRecoveryKeyMissingBodyAndroid(String feature);

  /// No description provided for @sysRecoveryKeyMissingResetNote.
  ///
  /// In en, this message translates to:
  /// **'Resetting permanently deletes the data stored on this phone. It cannot be undone.'**
  String get sysRecoveryKeyMissingResetNote;

  /// No description provided for @sysRecoveryRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sysRecoveryRetry;

  /// No description provided for @sysRecoveryResetLocalDestructive.
  ///
  /// In en, this message translates to:
  /// **'Reset local data (destructive)'**
  String get sysRecoveryResetLocalDestructive;

  /// No description provided for @sysRecoveryResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset All Local Data?'**
  String get sysRecoveryResetTitle;

  /// No description provided for @sysRecoveryResetWarning.
  ///
  /// In en, this message translates to:
  /// **'This will PERMANENTLY delete all your local health, finance, and personal data.'**
  String get sysRecoveryResetWarning;

  /// No description provided for @sysRecoveryResetIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get sysRecoveryResetIrreversible;

  /// No description provided for @sysRecoveryCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sysRecoveryCancel;

  /// No description provided for @sysRecoveryResetEverything.
  ///
  /// In en, this message translates to:
  /// **'RESET EVERYTHING'**
  String get sysRecoveryResetEverything;

  /// No description provided for @sysRecoveryConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Reset'**
  String get sysRecoveryConfirmTitle;

  /// No description provided for @sysRecoveryTypeToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Please type \"{token}\" to confirm:'**
  String sysRecoveryTypeToConfirm(String token);

  /// No description provided for @sysRecoveryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get sysRecoveryConfirm;

  /// No description provided for @safeRecoveryCriticalError.
  ///
  /// In en, this message translates to:
  /// **'CRITICAL ERROR'**
  String get safeRecoveryCriticalError;

  /// No description provided for @safeRecoveryHeadline.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get safeRecoveryHeadline;

  /// No description provided for @safeRecoveryQuote.
  ///
  /// In en, this message translates to:
  /// **'\"LifeOS cannot continue safely. Try restarting the app.\"'**
  String get safeRecoveryQuote;

  /// No description provided for @safeRecoveryRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart the app'**
  String get safeRecoveryRestart;

  /// No description provided for @safeRecoveryResetLocal.
  ///
  /// In en, this message translates to:
  /// **'Reset local data'**
  String get safeRecoveryResetLocal;

  /// No description provided for @safeRecoveryResetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset data?'**
  String get safeRecoveryResetDialogTitle;

  /// No description provided for @safeRecoveryResetDialogBody.
  ///
  /// In en, this message translates to:
  /// **'All local data will be deleted. This action cannot be undone.'**
  String get safeRecoveryResetDialogBody;

  /// No description provided for @safeRecoveryResetDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get safeRecoveryResetDialogCancel;

  /// No description provided for @safeRecoveryResetDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get safeRecoveryResetDialogConfirm;

  /// No description provided for @backFabLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backFabLabel;

  /// No description provided for @dosedTagAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get dosedTagAdd;

  /// No description provided for @aiConfirmReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review AI Results'**
  String get aiConfirmReviewTitle;

  /// No description provided for @aiConfirmActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Actions'**
  String get aiConfirmActionsTitle;

  /// No description provided for @aiConfirmConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {percent}%'**
  String aiConfirmConfidence(int percent);

  /// No description provided for @aiConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aiConfirmCancel;

  /// No description provided for @aiConfirmApplyActions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Apply action} one{Apply {count} action} other{Apply {count} actions}}'**
  String aiConfirmApplyActions(int count);

  /// No description provided for @lifeGoalActiveGoalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active goals yet. Create your first goal above.'**
  String get lifeGoalActiveGoalsEmpty;

  /// No description provided for @educationPomodoroFocusTip.
  ///
  /// In en, this message translates to:
  /// **'Protect your focus window — take on your hardest task this session and save distractions for later.'**
  String get educationPomodoroFocusTip;

  /// No description provided for @educationPomodoroFocusLabel.
  ///
  /// In en, this message translates to:
  /// **'Focus session'**
  String get educationPomodoroFocusLabel;

  /// No description provided for @educationPomodoroBreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get educationPomodoroBreakLabel;

  /// No description provided for @educationPomodoroSessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No study records today.'**
  String get educationPomodoroSessionsEmpty;

  /// No description provided for @educationPomodoroCourseLabel.
  ///
  /// In en, this message translates to:
  /// **'SUBJECT'**
  String get educationPomodoroCourseLabel;

  /// No description provided for @educationPomodoroCoursePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a subject'**
  String get educationPomodoroCoursePick;

  /// No description provided for @educationPomodoroNoCourses.
  ///
  /// In en, this message translates to:
  /// **'Add a subject first so your focus time is saved and shows up in your analytics.'**
  String get educationPomodoroNoCourses;

  /// No description provided for @educationPomodoroAddCourse.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get educationPomodoroAddCourse;

  /// No description provided for @educationPomodoroUnsavedBlocks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 completed focus block could not be saved.} other{{count} completed focus blocks could not be saved.}}'**
  String educationPomodoroUnsavedBlocks(int count);

  /// No description provided for @educationPomodoroSavedToday.
  ///
  /// In en, this message translates to:
  /// **'Saved today'**
  String get educationPomodoroSavedToday;

  /// No description provided for @educationPomodoroStatusDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get educationPomodoroStatusDone;

  /// No description provided for @educationPomodoroDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String educationPomodoroDurationMinutes(int minutes);

  /// No description provided for @educationPomodoroDurationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}min'**
  String educationPomodoroDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @stressLevelOptimal.
  ///
  /// In en, this message translates to:
  /// **'Optimal – Ready'**
  String get stressLevelOptimal;

  /// No description provided for @stressLevelLow.
  ///
  /// In en, this message translates to:
  /// **'Low Stress'**
  String get stressLevelLow;

  /// No description provided for @stressLevelModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate Load'**
  String get stressLevelModerate;

  /// No description provided for @stressLevelHigh.
  ///
  /// In en, this message translates to:
  /// **'High Strain'**
  String get stressLevelHigh;

  /// No description provided for @stressLevelOverreached.
  ///
  /// In en, this message translates to:
  /// **'Overreached'**
  String get stressLevelOverreached;

  /// No description provided for @stressFactorHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV (RMSSD)'**
  String get stressFactorHrv;

  /// No description provided for @stressFactorRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting HR'**
  String get stressFactorRestingHr;

  /// No description provided for @stressFactorSleepDebt.
  ///
  /// In en, this message translates to:
  /// **'Sleep Debt'**
  String get stressFactorSleepDebt;

  /// No description provided for @stressFactorTrainingLoad.
  ///
  /// In en, this message translates to:
  /// **'Training Load'**
  String get stressFactorTrainingLoad;

  /// No description provided for @stressFactorNasaTlx.
  ///
  /// In en, this message translates to:
  /// **'Subjective (NASA-TLX)'**
  String get stressFactorNasaTlx;

  /// No description provided for @recoveryLevelReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get recoveryLevelReady;

  /// No description provided for @recoveryLevelModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get recoveryLevelModerate;

  /// No description provided for @recoveryLevelFatigued.
  ///
  /// In en, this message translates to:
  /// **'Fatigued'**
  String get recoveryLevelFatigued;

  /// No description provided for @recoveryLevelRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get recoveryLevelRest;

  /// No description provided for @recoveryRecHrvBelowBaseline.
  ///
  /// In en, this message translates to:
  /// **'HRV below baseline, consider a light day'**
  String get recoveryRecHrvBelowBaseline;

  /// No description provided for @recoveryRecHrvSuppressed.
  ///
  /// In en, this message translates to:
  /// **'HRV significantly suppressed, prioritize rest'**
  String get recoveryRecHrvSuppressed;

  /// No description provided for @recoveryRecRestingHrElevated.
  ///
  /// In en, this message translates to:
  /// **'Resting HR elevated by {bpm} bpm'**
  String recoveryRecRestingHrElevated(int bpm);

  /// No description provided for @recoveryRecLowSleep.
  ///
  /// In en, this message translates to:
  /// **'Only {hours}h sleep last night'**
  String recoveryRecLowSleep(String hours);

  /// No description provided for @recoveryRecSleepDebt.
  ///
  /// In en, this message translates to:
  /// **'Accumulated sleep debt of {hours}h'**
  String recoveryRecSleepDebt(String hours);

  /// No description provided for @recoveryRecHighTrainingLoad.
  ///
  /// In en, this message translates to:
  /// **'High training load recently, monitor recovery'**
  String get recoveryRecHighTrainingLoad;

  /// No description provided for @recoveryRecGood.
  ///
  /// In en, this message translates to:
  /// **'Recovery looks good, ready to train'**
  String get recoveryRecGood;

  /// No description provided for @financeTodayNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions today.'**
  String get financeTodayNoTransactions;

  /// No description provided for @categoriesHeading.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesHeading;

  /// No description provided for @brainMoodSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get brainMoodSaveFailed;

  /// No description provided for @brainMoodScaleVeryBad.
  ///
  /// In en, this message translates to:
  /// **'very bad'**
  String get brainMoodScaleVeryBad;

  /// No description provided for @brainMoodScaleBad.
  ///
  /// In en, this message translates to:
  /// **'bad'**
  String get brainMoodScaleBad;

  /// No description provided for @brainMoodScaleOkay.
  ///
  /// In en, this message translates to:
  /// **'okay'**
  String get brainMoodScaleOkay;

  /// No description provided for @brainMoodScaleGood.
  ///
  /// In en, this message translates to:
  /// **'good'**
  String get brainMoodScaleGood;

  /// No description provided for @brainMoodScaleVeryGood.
  ///
  /// In en, this message translates to:
  /// **'very good'**
  String get brainMoodScaleVeryGood;

  /// No description provided for @brainEnergyScaleVeryLow.
  ///
  /// In en, this message translates to:
  /// **'very low'**
  String get brainEnergyScaleVeryLow;

  /// No description provided for @brainEnergyScaleLow.
  ///
  /// In en, this message translates to:
  /// **'low'**
  String get brainEnergyScaleLow;

  /// No description provided for @brainEnergyScaleMedium.
  ///
  /// In en, this message translates to:
  /// **'medium'**
  String get brainEnergyScaleMedium;

  /// No description provided for @brainEnergyScaleHigh.
  ///
  /// In en, this message translates to:
  /// **'high'**
  String get brainEnergyScaleHigh;

  /// No description provided for @brainEnergyScaleVeryHigh.
  ///
  /// In en, this message translates to:
  /// **'very high'**
  String get brainEnergyScaleVeryHigh;

  /// No description provided for @brainCycleSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get brainCycleSaveFailed;

  /// No description provided for @brainCyclePhaseBlurbMenstrual.
  ///
  /// In en, this message translates to:
  /// **'Start of the cycle. Give yourself space.'**
  String get brainCyclePhaseBlurbMenstrual;

  /// No description provided for @brainCyclePhaseBlurbFollicular.
  ///
  /// In en, this message translates to:
  /// **'Energy rises. A good time for new things.'**
  String get brainCyclePhaseBlurbFollicular;

  /// No description provided for @brainCyclePhaseBlurbOvulation.
  ///
  /// In en, this message translates to:
  /// **'Peak energy window.'**
  String get brainCyclePhaseBlurbOvulation;

  /// No description provided for @brainCyclePhaseBlurbLuteal.
  ///
  /// In en, this message translates to:
  /// **'A slowing-down phase. Prioritize rest.'**
  String get brainCyclePhaseBlurbLuteal;

  /// No description provided for @brainCyclePhaseMenstrual.
  ///
  /// In en, this message translates to:
  /// **'Menstrual'**
  String get brainCyclePhaseMenstrual;

  /// No description provided for @brainCyclePhaseFollicular.
  ///
  /// In en, this message translates to:
  /// **'Follicular'**
  String get brainCyclePhaseFollicular;

  /// No description provided for @brainCyclePhaseOvulation.
  ///
  /// In en, this message translates to:
  /// **'Ovulation'**
  String get brainCyclePhaseOvulation;

  /// No description provided for @brainCyclePhaseLuteal.
  ///
  /// In en, this message translates to:
  /// **'Luteal'**
  String get brainCyclePhaseLuteal;

  /// No description provided for @onboardingRecoAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add. Please try again.'**
  String get onboardingRecoAddFailed;

  /// No description provided for @onboardingRecoAddedWithProgram.
  ///
  /// In en, this message translates to:
  /// **'✓ {count} routines + 1 program added'**
  String onboardingRecoAddedWithProgram(int count);

  /// No description provided for @onboardingRecoAddedRoutinesOnly.
  ///
  /// In en, this message translates to:
  /// **'✓ {count} routines added'**
  String onboardingRecoAddedRoutinesOnly(int count);

  /// No description provided for @onboardingRecoProgramSleepReset7.
  ///
  /// In en, this message translates to:
  /// **'7-Day Sleep Reset'**
  String get onboardingRecoProgramSleepReset7;

  /// No description provided for @onboardingRecoProgramMorningReset21.
  ///
  /// In en, this message translates to:
  /// **'21-Day Morning Reset'**
  String get onboardingRecoProgramMorningReset21;

  /// No description provided for @onboardingRecoProgramHabit66.
  ///
  /// In en, this message translates to:
  /// **'66-Day New Habit'**
  String get onboardingRecoProgramHabit66;

  /// No description provided for @todayHydrationAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get todayHydrationAddButton;

  /// No description provided for @healthInsightSleepDebtTitle.
  ///
  /// In en, this message translates to:
  /// **'Accumulated Sleep Debt'**
  String get healthInsightSleepDebtTitle;

  /// No description provided for @healthInsightSleepDebtReason.
  ///
  /// In en, this message translates to:
  /// **'Sleep debt of {hours} hours detected over the past week. AASM recommends 7+ hours/night.'**
  String healthInsightSleepDebtReason(String hours);

  /// No description provided for @healthInsightSleepDebtStep1.
  ///
  /// In en, this message translates to:
  /// **'Aim for 30-60 minutes of extra sleep over the next few nights'**
  String get healthInsightSleepDebtStep1;

  /// No description provided for @healthInsightSleepDebtStep2.
  ///
  /// In en, this message translates to:
  /// **'Maintain a consistent sleep schedule'**
  String get healthInsightSleepDebtStep2;

  /// No description provided for @healthInsightSleepDebtStep3.
  ///
  /// In en, this message translates to:
  /// **'Limit screen time 1 hour before bed'**
  String get healthInsightSleepDebtStep3;

  /// No description provided for @healthInsightLoadSpikeTitle.
  ///
  /// In en, this message translates to:
  /// **'Training Load Spike'**
  String get healthInsightLoadSpikeTitle;

  /// No description provided for @healthInsightLoadSpikeReason.
  ///
  /// In en, this message translates to:
  /// **'Weekly training load increased by {percent}% vs last week. Rapid load increases may increase injury risk.'**
  String healthInsightLoadSpikeReason(int percent);

  /// No description provided for @healthInsightLoadSpikeStep1.
  ///
  /// In en, this message translates to:
  /// **'Consider a lighter session or active recovery day'**
  String get healthInsightLoadSpikeStep1;

  /// No description provided for @healthInsightLoadSpikeStep2.
  ///
  /// In en, this message translates to:
  /// **'Monitor for unusual fatigue or joint discomfort'**
  String get healthInsightLoadSpikeStep2;

  /// No description provided for @healthInsightLoadSpikeStep3.
  ///
  /// In en, this message translates to:
  /// **'Gradually increase training load by 10-15% per week'**
  String get healthInsightLoadSpikeStep3;

  /// No description provided for @healthInsightStressHighTitle.
  ///
  /// In en, this message translates to:
  /// **'Elevated Stress Detected'**
  String get healthInsightStressHighTitle;

  /// No description provided for @healthInsightStressHighReason.
  ///
  /// In en, this message translates to:
  /// **'Your stress score is {score}/100. {detail}'**
  String healthInsightStressHighReason(int score, String detail);

  /// No description provided for @healthInsightStressHighStep1.
  ///
  /// In en, this message translates to:
  /// **'Try a 5-minute breathing exercise'**
  String get healthInsightStressHighStep1;

  /// No description provided for @healthInsightStressHighStep2.
  ///
  /// In en, this message translates to:
  /// **'Take a short walk outdoors if possible'**
  String get healthInsightStressHighStep2;

  /// No description provided for @healthInsightStressHighStep3.
  ///
  /// In en, this message translates to:
  /// **'Consider logging what is causing stress for awareness'**
  String get healthInsightStressHighStep3;

  /// No description provided for @healthInsightNutritionTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Off Target'**
  String get healthInsightNutritionTitle;

  /// No description provided for @healthInsightNutritionReason.
  ///
  /// In en, this message translates to:
  /// **'Your nutrition compliance score is {score}/100.'**
  String healthInsightNutritionReason(int score);

  /// No description provided for @healthInsightNutritionStep1.
  ///
  /// In en, this message translates to:
  /// **'Review your calorie and macro targets'**
  String get healthInsightNutritionStep1;

  /// No description provided for @healthInsightNutritionStep2.
  ///
  /// In en, this message translates to:
  /// **'Plan meals ahead for the next 2-3 days'**
  String get healthInsightNutritionStep2;

  /// No description provided for @healthInsightNutritionStep3.
  ///
  /// In en, this message translates to:
  /// **'Focus on protein intake first if tracking is difficult'**
  String get healthInsightNutritionStep3;

  /// No description provided for @healthInsightCardioTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardiometabolic Metrics'**
  String get healthInsightCardioTitle;

  /// No description provided for @healthInsightCardioReason.
  ///
  /// In en, this message translates to:
  /// **'Some cardiometabolic indicators are outside the normal range. {detail}'**
  String healthInsightCardioReason(String detail);

  /// No description provided for @healthInsightCardioStep1.
  ///
  /// In en, this message translates to:
  /// **'Discuss these trends with your healthcare provider'**
  String get healthInsightCardioStep1;

  /// No description provided for @healthInsightCardioStep2.
  ///
  /// In en, this message translates to:
  /// **'Continue regular monitoring'**
  String get healthInsightCardioStep2;

  /// No description provided for @healthInsightCardioDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is not a medical diagnosis. Please consult a healthcare professional for clinical interpretation.'**
  String get healthInsightCardioDisclaimer;

  /// No description provided for @healthInsightSystemStrainTitleHigh.
  ///
  /// In en, this message translates to:
  /// **'System Strain High'**
  String get healthInsightSystemStrainTitleHigh;

  /// No description provided for @healthInsightSystemStrainTitleElevated.
  ///
  /// In en, this message translates to:
  /// **'System Strain Elevated'**
  String get healthInsightSystemStrainTitleElevated;

  /// No description provided for @healthInsightSystemStrainReason.
  ///
  /// In en, this message translates to:
  /// **'Composite strain score: {score}/100. {factor}'**
  String healthInsightSystemStrainReason(int score, String factor);

  /// No description provided for @healthInsightSystemStrainFallbackFactor.
  ///
  /// In en, this message translates to:
  /// **'Multiple stress signals detected.'**
  String get healthInsightSystemStrainFallbackFactor;

  /// No description provided for @healthInsightSystemStrainStep1.
  ///
  /// In en, this message translates to:
  /// **'Prioritize 8+ hours of sleep tonight'**
  String get healthInsightSystemStrainStep1;

  /// No description provided for @healthInsightSystemStrainStep2.
  ///
  /// In en, this message translates to:
  /// **'Consider a rest or active recovery day'**
  String get healthInsightSystemStrainStep2;

  /// No description provided for @healthInsightSystemStrainStep3.
  ///
  /// In en, this message translates to:
  /// **'Reduce caffeine and stimulant intake'**
  String get healthInsightSystemStrainStep3;

  /// No description provided for @healthInsightAutonomicTitle.
  ///
  /// In en, this message translates to:
  /// **'Sympathetic Activity Elevated'**
  String get healthInsightAutonomicTitle;

  /// No description provided for @healthInsightAutonomicStep1.
  ///
  /// In en, this message translates to:
  /// **'Practice deep breathing or box breathing (4-7-8 pattern)'**
  String get healthInsightAutonomicStep1;

  /// No description provided for @healthInsightAutonomicStep2.
  ///
  /// In en, this message translates to:
  /// **'Limit high-intensity training temporarily'**
  String get healthInsightAutonomicStep2;

  /// No description provided for @healthInsightAutonomicStep3.
  ///
  /// In en, this message translates to:
  /// **'Focus on parasympathetic activation: nature walks, meditation'**
  String get healthInsightAutonomicStep3;

  /// No description provided for @healthInsightCardioRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardiometabolic Risk Elevated'**
  String get healthInsightCardioRiskTitle;

  /// No description provided for @healthInsightCardioRiskReason.
  ///
  /// In en, this message translates to:
  /// **'Risk score: {score}/100. {factor}'**
  String healthInsightCardioRiskReason(int score, String factor);

  /// No description provided for @healthInsightCardioRiskFallbackFactor.
  ///
  /// In en, this message translates to:
  /// **'Multiple risk factors identified.'**
  String get healthInsightCardioRiskFallbackFactor;

  /// No description provided for @healthInsightCardioRiskStep1.
  ///
  /// In en, this message translates to:
  /// **'Discuss risk profile with your healthcare provider'**
  String get healthInsightCardioRiskStep1;

  /// No description provided for @healthInsightCardioRiskStep2.
  ///
  /// In en, this message translates to:
  /// **'Focus on modifiable factors: exercise, diet, stress management'**
  String get healthInsightCardioRiskStep2;

  /// No description provided for @healthInsightCrpSpikeTitle.
  ///
  /// In en, this message translates to:
  /// **'Inflammation Spike Detected'**
  String get healthInsightCrpSpikeTitle;

  /// No description provided for @healthInsightCrpSpikeStep1.
  ///
  /// In en, this message translates to:
  /// **'Monitor for symptoms and log any illness'**
  String get healthInsightCrpSpikeStep1;

  /// No description provided for @healthInsightCrpSpikeStep2.
  ///
  /// In en, this message translates to:
  /// **'Ensure adequate rest and recovery'**
  String get healthInsightCrpSpikeStep2;

  /// No description provided for @healthInsightCrpSpikeStep3.
  ///
  /// In en, this message translates to:
  /// **'Consider follow-up CRP test in 2-4 weeks'**
  String get healthInsightCrpSpikeStep3;

  /// No description provided for @healthInsightScreeningOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Screening Due} other{{count} Screenings Due}}'**
  String healthInsightScreeningOverdueTitle(int count);

  /// No description provided for @healthInsightScreeningOverdueReason.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 preventive screening that may be due for scheduling.} other{You have {count} preventive screenings that may be due for scheduling.}}'**
  String healthInsightScreeningOverdueReason(int count);

  /// No description provided for @healthInsightScreeningOverdueStep1.
  ///
  /// In en, this message translates to:
  /// **'Review your screening schedule in Health Timeline'**
  String get healthInsightScreeningOverdueStep1;

  /// No description provided for @healthInsightScreeningOverdueStep2.
  ///
  /// In en, this message translates to:
  /// **'Schedule overdue checkups with your provider'**
  String get healthInsightScreeningOverdueStep2;

  /// No description provided for @healthInsightScreeningOverdueDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'General awareness reminders. Your provider determines actual screening schedule.'**
  String get healthInsightScreeningOverdueDisclaimer;

  /// No description provided for @healthInsightDimensionScoreReason.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}/100. {detail}'**
  String healthInsightDimensionScoreReason(int score, String detail);

  /// No description provided for @healthInsightFitnessLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness Needs Attention'**
  String get healthInsightFitnessLowTitle;

  /// No description provided for @healthInsightFitnessModerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness Can Improve'**
  String get healthInsightFitnessModerateTitle;

  /// No description provided for @healthInsightStrengthLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Strength Needs Attention'**
  String get healthInsightStrengthLowTitle;

  /// No description provided for @healthInsightStrengthModerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Strength Can Improve'**
  String get healthInsightStrengthModerateTitle;

  /// No description provided for @healthInsightSleepLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep Needs Attention'**
  String get healthInsightSleepLowTitle;

  /// No description provided for @healthInsightSleepModerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep Can Improve'**
  String get healthInsightSleepModerateTitle;

  /// No description provided for @healthInsightNutritionLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Needs Attention'**
  String get healthInsightNutritionLowTitle;

  /// No description provided for @healthInsightNutritionModerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Can Improve'**
  String get healthInsightNutritionModerateTitle;

  /// No description provided for @healthInsightStressLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Stress Needs Attention'**
  String get healthInsightStressLowTitle;

  /// No description provided for @healthInsightStressModerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Stress Can Improve'**
  String get healthInsightStressModerateTitle;

  /// No description provided for @healthInsightCardiometabolicLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardiometabolic Needs Attention'**
  String get healthInsightCardiometabolicLowTitle;

  /// No description provided for @healthInsightCardiometabolicModerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardiometabolic Can Improve'**
  String get healthInsightCardiometabolicModerateTitle;

  /// No description provided for @healthInsightFitnessActionStep1.
  ///
  /// In en, this message translates to:
  /// **'Aim for 150+ min moderate activity per week (WHO)'**
  String get healthInsightFitnessActionStep1;

  /// No description provided for @healthInsightFitnessActionStep2.
  ///
  /// In en, this message translates to:
  /// **'Start with 10-minute walking sessions and build up'**
  String get healthInsightFitnessActionStep2;

  /// No description provided for @healthInsightStrengthActionStep1.
  ///
  /// In en, this message translates to:
  /// **'Target 2+ strength training days per week (WHO)'**
  String get healthInsightStrengthActionStep1;

  /// No description provided for @healthInsightStrengthActionStep2.
  ///
  /// In en, this message translates to:
  /// **'Focus on compound movements for major muscle groups'**
  String get healthInsightStrengthActionStep2;

  /// No description provided for @healthInsightSleepActionStep1.
  ///
  /// In en, this message translates to:
  /// **'Aim for 7+ hours per night (AASM)'**
  String get healthInsightSleepActionStep1;

  /// No description provided for @healthInsightSleepActionStep2.
  ///
  /// In en, this message translates to:
  /// **'Keep a consistent sleep schedule'**
  String get healthInsightSleepActionStep2;

  /// No description provided for @healthInsightNutritionActionStep1.
  ///
  /// In en, this message translates to:
  /// **'Log meals consistently for better tracking'**
  String get healthInsightNutritionActionStep1;

  /// No description provided for @healthInsightNutritionActionStep2.
  ///
  /// In en, this message translates to:
  /// **'Focus on hitting protein targets first'**
  String get healthInsightNutritionActionStep2;

  /// No description provided for @healthInsightStressActionStep1.
  ///
  /// In en, this message translates to:
  /// **'Review your recent stress records'**
  String get healthInsightStressActionStep1;

  /// No description provided for @healthInsightStressActionStep2.
  ///
  /// In en, this message translates to:
  /// **'Try breathwork or meditation for 5 min daily'**
  String get healthInsightStressActionStep2;

  /// No description provided for @healthInsightCardiometabolicActionStep1.
  ///
  /// In en, this message translates to:
  /// **'Continue regular monitoring'**
  String get healthInsightCardiometabolicActionStep1;

  /// No description provided for @healthInsightCardiometabolicActionStep2.
  ///
  /// In en, this message translates to:
  /// **'Consult healthcare provider for interpretation'**
  String get healthInsightCardiometabolicActionStep2;

  /// No description provided for @screeningAnnualCheckupTitle.
  ///
  /// In en, this message translates to:
  /// **'Annual Health Checkup'**
  String get screeningAnnualCheckupTitle;

  /// No description provided for @screeningAnnualCheckupRationale.
  ///
  /// In en, this message translates to:
  /// **'Recommended annually for all adults.'**
  String get screeningAnnualCheckupRationale;

  /// No description provided for @screeningBloodPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Annual Blood Panel'**
  String get screeningBloodPanelTitle;

  /// No description provided for @screeningBloodPanelRationale.
  ///
  /// In en, this message translates to:
  /// **'Annual comprehensive blood work for baseline tracking.'**
  String get screeningBloodPanelRationale;

  /// No description provided for @screeningDentalTitle.
  ///
  /// In en, this message translates to:
  /// **'Dental Checkup'**
  String get screeningDentalTitle;

  /// No description provided for @screeningDentalRationale.
  ///
  /// In en, this message translates to:
  /// **'Recommended every 6 months for oral health.'**
  String get screeningDentalRationale;

  /// No description provided for @screeningEyeExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Eye Examination'**
  String get screeningEyeExamTitle;

  /// No description provided for @screeningEyeExamRationale.
  ///
  /// In en, this message translates to:
  /// **'Eye exams recommended every 1-2 years.'**
  String get screeningEyeExamRationale;

  /// No description provided for @screeningEyeExamRationaleSenior.
  ///
  /// In en, this message translates to:
  /// **'Annual eye exams recommended for adults 60+.'**
  String get screeningEyeExamRationaleSenior;

  /// No description provided for @screeningBloodPressureTitle.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure Check'**
  String get screeningBloodPressureTitle;

  /// No description provided for @screeningBloodPressureRationale.
  ///
  /// In en, this message translates to:
  /// **'Regular BP monitoring recommended for all adults.'**
  String get screeningBloodPressureRationale;

  /// No description provided for @screeningLipidPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Lipid Panel'**
  String get screeningLipidPanelTitle;

  /// No description provided for @screeningLipidPanelRationale.
  ///
  /// In en, this message translates to:
  /// **'Lipid screening every 4-6 years for adults under 40.'**
  String get screeningLipidPanelRationale;

  /// No description provided for @screeningLipidPanelRationaleSenior.
  ///
  /// In en, this message translates to:
  /// **'Annual lipid testing recommended for adults 40+.'**
  String get screeningLipidPanelRationaleSenior;

  /// No description provided for @screeningDiabetesTitle.
  ///
  /// In en, this message translates to:
  /// **'Diabetes Screening (HbA1c/Fasting Glucose)'**
  String get screeningDiabetesTitle;

  /// No description provided for @screeningDiabetesRationale.
  ///
  /// In en, this message translates to:
  /// **'Diabetes screening recommended every 3 years for adults 35+.'**
  String get screeningDiabetesRationale;

  /// No description provided for @screeningColonTitle.
  ///
  /// In en, this message translates to:
  /// **'Colorectal Cancer Screening'**
  String get screeningColonTitle;

  /// No description provided for @screeningColonRationale.
  ///
  /// In en, this message translates to:
  /// **'Colorectal screening recommended starting at age 45.'**
  String get screeningColonRationale;

  /// No description provided for @screeningSkinTitle.
  ///
  /// In en, this message translates to:
  /// **'Skin Cancer Screening'**
  String get screeningSkinTitle;

  /// No description provided for @screeningSkinRationale.
  ///
  /// In en, this message translates to:
  /// **'Annual skin examination recommended.'**
  String get screeningSkinRationale;

  /// No description provided for @healthAnalyticsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not enough health data yet for analytics. As you start logging your activity, sleep, and nutrition, personalized insights will appear here.'**
  String get healthAnalyticsEmpty;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @paywallUpgradeCta.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get paywallUpgradeCta;

  /// No description provided for @paywallFeaturePremiumLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} · Premium'**
  String paywallFeaturePremiumLabel(String label);

  /// No description provided for @paywallLabelMonthlySummary.
  ///
  /// In en, this message translates to:
  /// **'Monthly Summary'**
  String get paywallLabelMonthlySummary;

  /// No description provided for @paywallLabelHealthAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Health Analytics'**
  String get paywallLabelHealthAnalytics;

  /// No description provided for @paywallLabelEducationAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Education Analytics'**
  String get paywallLabelEducationAnalytics;

  /// No description provided for @appShellOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline — your changes are being saved locally'**
  String get appShellOfflineBanner;

  /// No description provided for @paywallLabelAiJournal.
  ///
  /// In en, this message translates to:
  /// **'AI Journal'**
  String get paywallLabelAiJournal;

  /// No description provided for @lifeJournalSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save — your text is still in the box, try again.'**
  String get lifeJournalSaveFailed;

  /// No description provided for @paywallLabelTrackers.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get paywallLabelTrackers;

  /// No description provided for @paywallLabelCrossDomain.
  ///
  /// In en, this message translates to:
  /// **'Cross-Domain Insights'**
  String get paywallLabelCrossDomain;

  /// No description provided for @paywallLabelZReport.
  ///
  /// In en, this message translates to:
  /// **'Z-Report'**
  String get paywallLabelZReport;

  /// No description provided for @unitMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String unitMinutesShort(String value);

  /// No description provided for @unitHourShort.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get unitHourShort;

  /// No description provided for @unitMinutesRange.
  ///
  /// In en, this message translates to:
  /// **'{logged} / {target} min'**
  String unitMinutesRange(String logged, String target);

  /// No description provided for @unitDaysShort.
  ///
  /// In en, this message translates to:
  /// **'{value} d'**
  String unitDaysShort(String value);

  /// No description provided for @unitHoursMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String unitHoursMinutesShort(String hours, String minutes);

  /// No description provided for @routineTypeAvoidLabel.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get routineTypeAvoidLabel;

  /// No description provided for @bloodCategoryHematology.
  ///
  /// In en, this message translates to:
  /// **'Hematology'**
  String get bloodCategoryHematology;

  /// No description provided for @bloodCategoryMetabolic.
  ///
  /// In en, this message translates to:
  /// **'Metabolic'**
  String get bloodCategoryMetabolic;

  /// No description provided for @bloodCategoryLipid.
  ///
  /// In en, this message translates to:
  /// **'Lipid'**
  String get bloodCategoryLipid;

  /// No description provided for @bloodCategoryLiver.
  ///
  /// In en, this message translates to:
  /// **'Liver'**
  String get bloodCategoryLiver;

  /// No description provided for @bloodCategoryKidney.
  ///
  /// In en, this message translates to:
  /// **'Kidney'**
  String get bloodCategoryKidney;

  /// No description provided for @bloodCategoryThyroid.
  ///
  /// In en, this message translates to:
  /// **'Thyroid'**
  String get bloodCategoryThyroid;

  /// No description provided for @bloodCategoryHormone.
  ///
  /// In en, this message translates to:
  /// **'Hormone'**
  String get bloodCategoryHormone;

  /// No description provided for @bloodCategoryVitamin.
  ///
  /// In en, this message translates to:
  /// **'Vitamin'**
  String get bloodCategoryVitamin;

  /// No description provided for @bloodCategoryMineral.
  ///
  /// In en, this message translates to:
  /// **'Mineral'**
  String get bloodCategoryMineral;

  /// No description provided for @bloodCategoryInflammation.
  ///
  /// In en, this message translates to:
  /// **'Inflammation'**
  String get bloodCategoryInflammation;

  /// No description provided for @bloodCategoryCardiac.
  ///
  /// In en, this message translates to:
  /// **'Cardiac'**
  String get bloodCategoryCardiac;

  /// No description provided for @meditationLevelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get meditationLevelBeginner;

  /// No description provided for @meditationLevelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get meditationLevelIntermediate;

  /// No description provided for @meditationLevelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get meditationLevelAdvanced;

  /// No description provided for @meditationProg1Title.
  ///
  /// In en, this message translates to:
  /// **'7-Day Mindfulness'**
  String get meditationProg1Title;

  /// No description provided for @meditationProg1Style.
  ///
  /// In en, this message translates to:
  /// **'Mindfulness'**
  String get meditationProg1Style;

  /// No description provided for @meditationProg1Duration.
  ///
  /// In en, this message translates to:
  /// **'7 days × 10 min'**
  String get meditationProg1Duration;

  /// No description provided for @meditationProg1Desc.
  ///
  /// In en, this message translates to:
  /// **'Returning to the breath, body scan, noticing the present moment.'**
  String get meditationProg1Desc;

  /// No description provided for @meditationProg1S1.
  ///
  /// In en, this message translates to:
  /// **'Day 1 — Just breathing (10 min)'**
  String get meditationProg1S1;

  /// No description provided for @meditationProg1S2.
  ///
  /// In en, this message translates to:
  /// **'Day 2 — Body scan (10 min)'**
  String get meditationProg1S2;

  /// No description provided for @meditationProg1S3.
  ///
  /// In en, this message translates to:
  /// **'Day 3 — Observing thoughts (12 min)'**
  String get meditationProg1S3;

  /// No description provided for @meditationProg1S4.
  ///
  /// In en, this message translates to:
  /// **'Day 4 — Sound awareness (10 min)'**
  String get meditationProg1S4;

  /// No description provided for @meditationProg1S5.
  ///
  /// In en, this message translates to:
  /// **'Day 5 — Walking meditation (15 min)'**
  String get meditationProg1S5;

  /// No description provided for @meditationProg1S6.
  ///
  /// In en, this message translates to:
  /// **'Day 6 — Open awareness (15 min)'**
  String get meditationProg1S6;

  /// No description provided for @meditationProg1S7.
  ///
  /// In en, this message translates to:
  /// **'Day 7 — Gratitude + intention (12 min)'**
  String get meditationProg1S7;

  /// No description provided for @meditationProg2Title.
  ///
  /// In en, this message translates to:
  /// **'Metta (Loving-Kindness)'**
  String get meditationProg2Title;

  /// No description provided for @meditationProg2Style.
  ///
  /// In en, this message translates to:
  /// **'Loving-Kindness'**
  String get meditationProg2Style;

  /// No description provided for @meditationProg2Duration.
  ///
  /// In en, this message translates to:
  /// **'14 days × 12 min'**
  String get meditationProg2Duration;

  /// No description provided for @meditationProg2Desc.
  ///
  /// In en, this message translates to:
  /// **'Sending compassion first to yourself, then to loved ones, then to everyone.'**
  String get meditationProg2Desc;

  /// No description provided for @meditationProg2S1.
  ///
  /// In en, this message translates to:
  /// **'Week 1 — Love for yourself'**
  String get meditationProg2S1;

  /// No description provided for @meditationProg2S2.
  ///
  /// In en, this message translates to:
  /// **'Week 2 — To loved ones, strangers, and everyone'**
  String get meditationProg2S2;

  /// No description provided for @meditationProg3Title.
  ///
  /// In en, this message translates to:
  /// **'Breathwork Program'**
  String get meditationProg3Title;

  /// No description provided for @meditationProg3Style.
  ///
  /// In en, this message translates to:
  /// **'Pranayama'**
  String get meditationProg3Style;

  /// No description provided for @meditationProg3Duration.
  ///
  /// In en, this message translates to:
  /// **'21 days × 15 min'**
  String get meditationProg3Duration;

  /// No description provided for @meditationProg3Desc.
  ///
  /// In en, this message translates to:
  /// **'4-7-8, box breathing, and alternate-nostril techniques.'**
  String get meditationProg3Desc;

  /// No description provided for @meditationProg3S1.
  ///
  /// In en, this message translates to:
  /// **'Week 1 — 4-7-8 breathing'**
  String get meditationProg3S1;

  /// No description provided for @meditationProg3S2.
  ///
  /// In en, this message translates to:
  /// **'Week 2 — Box breathing (4-4-4-4)'**
  String get meditationProg3S2;

  /// No description provided for @meditationProg3S3.
  ///
  /// In en, this message translates to:
  /// **'Week 3 — Nadi Shodhana (alternate nostril)'**
  String get meditationProg3S3;

  /// No description provided for @meditationProg4Title.
  ///
  /// In en, this message translates to:
  /// **'Sleep Meditation'**
  String get meditationProg4Title;

  /// No description provided for @meditationProg4Style.
  ///
  /// In en, this message translates to:
  /// **'Yoga Nidra'**
  String get meditationProg4Style;

  /// No description provided for @meditationProg4Duration.
  ///
  /// In en, this message translates to:
  /// **'Flexible × 20 min'**
  String get meditationProg4Duration;

  /// No description provided for @meditationProg4Desc.
  ///
  /// In en, this message translates to:
  /// **'Full-body relaxation in bed, drifting into sleep.'**
  String get meditationProg4Desc;

  /// No description provided for @meditationProg4S1.
  ///
  /// In en, this message translates to:
  /// **'Body scan (20 min)'**
  String get meditationProg4S1;

  /// No description provided for @meditationProg4S2.
  ///
  /// In en, this message translates to:
  /// **'Yoga Nidra rotation (20 min)'**
  String get meditationProg4S2;

  /// No description provided for @meditationProg4S3.
  ///
  /// In en, this message translates to:
  /// **'Counting + breath (15 min)'**
  String get meditationProg4S3;

  /// No description provided for @meditationProg5Title.
  ///
  /// In en, this message translates to:
  /// **'Focus Building'**
  String get meditationProg5Title;

  /// No description provided for @meditationProg5Style.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get meditationProg5Style;

  /// No description provided for @meditationProg5Duration.
  ///
  /// In en, this message translates to:
  /// **'30 days × 12 min'**
  String get meditationProg5Duration;

  /// No description provided for @meditationProg5Desc.
  ///
  /// In en, this message translates to:
  /// **'Single-pointed focus and sustained attention.'**
  String get meditationProg5Desc;

  /// No description provided for @meditationProg5S1.
  ///
  /// In en, this message translates to:
  /// **'Week 1 — Candle-flame gazing'**
  String get meditationProg5S1;

  /// No description provided for @meditationProg5S2.
  ///
  /// In en, this message translates to:
  /// **'Week 2 — Mantra repetition'**
  String get meditationProg5S2;

  /// No description provided for @meditationProg5S3.
  ///
  /// In en, this message translates to:
  /// **'Week 3 — Counting (1-10)'**
  String get meditationProg5S3;

  /// No description provided for @meditationProg5S4.
  ///
  /// In en, this message translates to:
  /// **'Week 4 — Open attention'**
  String get meditationProg5S4;

  /// No description provided for @meditationProg6Title.
  ///
  /// In en, this message translates to:
  /// **'Vipassana (Insight)'**
  String get meditationProg6Title;

  /// No description provided for @meditationProg6Style.
  ///
  /// In en, this message translates to:
  /// **'Insight'**
  String get meditationProg6Style;

  /// No description provided for @meditationProg6Duration.
  ///
  /// In en, this message translates to:
  /// **'60 days × 30 min'**
  String get meditationProg6Duration;

  /// No description provided for @meditationProg6Desc.
  ///
  /// In en, this message translates to:
  /// **'Observing the impermanent nature of thoughts and feelings.'**
  String get meditationProg6Desc;

  /// No description provided for @meditationProg6S1.
  ///
  /// In en, this message translates to:
  /// **'Month 1 — Anapana (breath awareness)'**
  String get meditationProg6S1;

  /// No description provided for @meditationProg6S2.
  ///
  /// In en, this message translates to:
  /// **'Month 2 — Vipassana (body sensation)'**
  String get meditationProg6S2;

  /// No description provided for @legalLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String legalLastUpdated(String date);

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyTitle;

  /// No description provided for @legalPrivacyUpdatedDate.
  ///
  /// In en, this message translates to:
  /// **'20 October 2026'**
  String get legalPrivacyUpdatedDate;

  /// No description provided for @legalPrivacyContact.
  ///
  /// In en, this message translates to:
  /// **'For data deletion, portability, or objection requests: support@yulalab.com — answered within 30 days under GDPR/KVKK.'**
  String get legalPrivacyContact;

  /// No description provided for @legalPrivacyS1Heading.
  ///
  /// In en, this message translates to:
  /// **'1. Data we collect'**
  String get legalPrivacyS1Heading;

  /// No description provided for @legalPrivacyS1P1.
  ///
  /// In en, this message translates to:
  /// **'LifeOS primarily processes your health, finance, education, and life data on your device. If you create an account, your email address and authentication record are stored in Supabase. The app uses a randomly generated device identifier to distinguish installations and sync conflicts.'**
  String get legalPrivacyS1P1;

  /// No description provided for @legalPrivacyS1P2.
  ///
  /// In en, this message translates to:
  /// **'Data that may be collected:'**
  String get legalPrivacyS1P2;

  /// No description provided for @legalPrivacyS1P3.
  ///
  /// In en, this message translates to:
  /// **'• Account: email, hashed password'**
  String get legalPrivacyS1P3;

  /// No description provided for @legalPrivacyS1P4.
  ///
  /// In en, this message translates to:
  /// **'• Health: sleep, workout, nutrition, medication and vital-sign records you enter yourself. With your permission, LifeOS reads only steps, sleep and workouts from Apple Health / Health Connect; it reads period days only if you allow that separately in cycle tracking. LifeOS writes nothing to these apps.'**
  String get legalPrivacyS1P4;

  /// No description provided for @legalPrivacyS1P5.
  ///
  /// In en, this message translates to:
  /// **'• Finance: transaction, budget, goal, and subscription records'**
  String get legalPrivacyS1P5;

  /// No description provided for @legalPrivacyS1P6.
  ///
  /// In en, this message translates to:
  /// **'• Life: habits, journal, gratitude, vision'**
  String get legalPrivacyS1P6;

  /// No description provided for @legalPrivacyS1P7.
  ///
  /// In en, this message translates to:
  /// **'• Diagnostics: Sentry error reports are sent only if you explicitly enable crash reporting. User and email fields are removed before transmission; technical device, operating-system, and error context may remain.'**
  String get legalPrivacyS1P7;

  /// No description provided for @legalPrivacyS1P8.
  ///
  /// In en, this message translates to:
  /// **'• AI: online text processing requires separate approval for each request. The approval shows the selected text, any local reference date, provider and model. Cloud sync consent does not authorize AI sharing.'**
  String get legalPrivacyS1P8;

  /// No description provided for @legalPrivacyS1P9.
  ///
  /// In en, this message translates to:
  /// **'• Technical identifier: randomly generated device identifier, app version, and synchronization status information'**
  String get legalPrivacyS1P9;

  /// No description provided for @legalPrivacyS2Heading.
  ///
  /// In en, this message translates to:
  /// **'2. Data storage'**
  String get legalPrivacyS2Heading;

  /// No description provided for @legalPrivacyS2P1.
  ///
  /// In en, this message translates to:
  /// **'LifeOS keeps records in local app storage. Protection depends on the platform and storage type; Brain Settings shows the current storage status. Optional cloud sync is off until you enable it.'**
  String get legalPrivacyS2P1;

  /// No description provided for @legalPrivacyS2P2.
  ///
  /// In en, this message translates to:
  /// **'If you explicitly enable cloud sync, supported tracker content, the device identifier, and timestamps are sent to Supabase. Access is limited by account identity and Row Level Security; no absolute access or availability guarantee is made for an online system.'**
  String get legalPrivacyS2P2;

  /// No description provided for @legalPrivacyS3Heading.
  ///
  /// In en, this message translates to:
  /// **'3. Third-party services'**
  String get legalPrivacyS3Heading;

  /// No description provided for @legalPrivacyS3P1.
  ///
  /// In en, this message translates to:
  /// **'• Supabase (account + optional sync): processes email and authentication records, plus supported tracker content and technical sync fields when sync is enabled.'**
  String get legalPrivacyS3P1;

  /// No description provided for @legalPrivacyS3P2.
  ///
  /// In en, this message translates to:
  /// **'• Online AI is optional and requires separate approval of the exact text for each request. Manual logging works without AI.'**
  String get legalPrivacyS3P2;

  /// No description provided for @legalPrivacyS3P3.
  ///
  /// In en, this message translates to:
  /// **'• Sentry (optional diagnostics): may send error and performance events only if you explicitly enable crash reporting. Automatic session tracking is off; user and email fields are removed, while technical context may remain.'**
  String get legalPrivacyS3P3;

  /// No description provided for @legalPrivacyS3P4.
  ///
  /// In en, this message translates to:
  /// **'• Apple App Store / Google Play Billing: subscription management.'**
  String get legalPrivacyS3P4;

  /// No description provided for @legalPrivacyS3P5.
  ///
  /// In en, this message translates to:
  /// **'• Apple Health / Health Connect: read only with your permission.'**
  String get legalPrivacyS3P5;

  /// No description provided for @legalPrivacyS4Heading.
  ///
  /// In en, this message translates to:
  /// **'4. AI data usage'**
  String get legalPrivacyS4Heading;

  /// No description provided for @legalPrivacyS4P1.
  ///
  /// In en, this message translates to:
  /// **'When online AI is available, approved text passes through the authenticated LifeOS gateway to the provider named in the approval. Only the selected text and required reference date are sent; saved records, audio and photos are not automatically attached. Request identifiers, account/session identifiers, quota timestamps and token/cost counters are retained by the gateway for access and usage controls; raw prompts and model replies are not stored in its quota ledger. Provider processing is subject to that provider’s applicable terms. Local manual logging does not require AI or cloud sync.'**
  String get legalPrivacyS4P1;

  /// No description provided for @legalPrivacyS5Heading.
  ///
  /// In en, this message translates to:
  /// **'5. Your GDPR / KVKK rights'**
  String get legalPrivacyS5Heading;

  /// No description provided for @legalPrivacyS5P1.
  ///
  /// In en, this message translates to:
  /// **'Under GDPR and KVKK you have the following rights:'**
  String get legalPrivacyS5P1;

  /// No description provided for @legalPrivacyS5P2.
  ///
  /// In en, this message translates to:
  /// **'• Access your data and request a copy (Me → Export)'**
  String get legalPrivacyS5P2;

  /// No description provided for @legalPrivacyS5P3.
  ///
  /// In en, this message translates to:
  /// **'• Correct your data'**
  String get legalPrivacyS5P3;

  /// No description provided for @legalPrivacyS5P4.
  ///
  /// In en, this message translates to:
  /// **'• Request deletion of your account and data (Settings → Account → Permanently delete my account or the web deletion steps). A local result does not prove remote deletion; wait for a separate confirmation. Deletion receipts, service-error logs, security or audit records, and store billing history may be retained where operationally or legally required.'**
  String get legalPrivacyS5P4;

  /// No description provided for @legalPrivacyS5P5.
  ///
  /// In en, this message translates to:
  /// **'• Object to processing'**
  String get legalPrivacyS5P5;

  /// No description provided for @legalPrivacyS5P6.
  ///
  /// In en, this message translates to:
  /// **'• Port your data to another service (JSON export)'**
  String get legalPrivacyS5P6;

  /// No description provided for @legalPrivacyS6Heading.
  ///
  /// In en, this message translates to:
  /// **'6. Children\'s privacy'**
  String get legalPrivacyS6Heading;

  /// No description provided for @legalPrivacyS6P1.
  ///
  /// In en, this message translates to:
  /// **'LifeOS is not intended for users under 13. Parental consent is recommended for use between ages 13 and 18.'**
  String get legalPrivacyS6P1;

  /// No description provided for @legalPrivacyS7Heading.
  ///
  /// In en, this message translates to:
  /// **'7. Changes'**
  String get legalPrivacyS7Heading;

  /// No description provided for @legalPrivacyS7P1.
  ///
  /// In en, this message translates to:
  /// **'When this policy changes, we will send an in-app notification. For significant changes, we will request your consent again.'**
  String get legalPrivacyS7P1;

  /// No description provided for @legalTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get legalTermsTitle;

  /// No description provided for @legalTermsUpdatedDate.
  ///
  /// In en, this message translates to:
  /// **'20 October 2026'**
  String get legalTermsUpdatedDate;

  /// No description provided for @legalTermsContact.
  ///
  /// In en, this message translates to:
  /// **'For legal questions and complaints: support@yulalab.com'**
  String get legalTermsContact;

  /// No description provided for @legalTermsS1Heading.
  ///
  /// In en, this message translates to:
  /// **'1. Service description'**
  String get legalTermsS1Heading;

  /// No description provided for @legalTermsS1P1.
  ///
  /// In en, this message translates to:
  /// **'LifeOS is a personal life operating system that helps you track your health, finance, education, life, and vehicle data in a single app. It is for informational purposes only — it is NOT medical, financial, or legal advice.'**
  String get legalTermsS1P1;

  /// No description provided for @legalTermsS2Heading.
  ///
  /// In en, this message translates to:
  /// **'2. Account responsibility'**
  String get legalTermsS2Heading;

  /// No description provided for @legalTermsS2P1.
  ///
  /// In en, this message translates to:
  /// **'Your account security is your responsibility. You keep your password confidential. Notify us as soon as possible if your account is used without authorization.'**
  String get legalTermsS2P1;

  /// No description provided for @legalTermsS3Heading.
  ///
  /// In en, this message translates to:
  /// **'3. Subscriptions and fees'**
  String get legalTermsS3Heading;

  /// No description provided for @legalTermsS3P1.
  ///
  /// In en, this message translates to:
  /// **'LifeOS core features are free. Available plan names, billing periods, prices, and sale availability are exactly those shown by the signed App Store or Google Play purchase surface at purchase time. Legacy purchases may also be recognized for restore or migration; this document is not an offer of any specific plan.'**
  String get legalTermsS3P1;

  /// No description provided for @legalTermsS3P2.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically under the price, billing period and renewal terms shown by your store. Manage or cancel renewal before the next billing date according to that store’s terms. Uninstalling LifeOS or deleting your LifeOS account does not automatically cancel a store subscription.'**
  String get legalTermsS3P2;

  /// No description provided for @legalTermsS3P3.
  ///
  /// In en, this message translates to:
  /// **'Use the store where you purchased to manage your subscription or request a refund. Apple: https://support.apple.com/118428 and https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 and https://support.google.com/googleplay/answer/2479637. Refund eligibility and cancellation rules vary by country or region. Your mandatory statutory rights remain unaffected.'**
  String get legalTermsS3P3;

  /// No description provided for @legalTermsS4Heading.
  ///
  /// In en, this message translates to:
  /// **'4. Prohibited uses'**
  String get legalTermsS4Heading;

  /// No description provided for @legalTermsS4P1.
  ///
  /// In en, this message translates to:
  /// **'Using LifeOS for the following is prohibited:'**
  String get legalTermsS4P1;

  /// No description provided for @legalTermsS4P2.
  ///
  /// In en, this message translates to:
  /// **'• Illegal activities'**
  String get legalTermsS4P2;

  /// No description provided for @legalTermsS4P3.
  ///
  /// In en, this message translates to:
  /// **'• Unauthorized access to other users\' data'**
  String get legalTermsS4P3;

  /// No description provided for @legalTermsS4P4.
  ///
  /// In en, this message translates to:
  /// **'• Reverse engineering of the service'**
  String get legalTermsS4P4;

  /// No description provided for @legalTermsS4P5.
  ///
  /// In en, this message translates to:
  /// **'• Spam, fake account creation, automated data scraping'**
  String get legalTermsS4P5;

  /// No description provided for @legalTermsS5Heading.
  ///
  /// In en, this message translates to:
  /// **'5. Medical / financial disclaimer'**
  String get legalTermsS5Heading;

  /// No description provided for @legalTermsS5P1.
  ///
  /// In en, this message translates to:
  /// **'LifeOS health suggestions and AI insights are for informational purposes only. Consult your doctor for medical conditions and a financial advisor for financial decisions.'**
  String get legalTermsS5P1;

  /// No description provided for @legalTermsS6Heading.
  ///
  /// In en, this message translates to:
  /// **'6. Limitation of liability'**
  String get legalTermsS6Heading;

  /// No description provided for @legalTermsS6P1.
  ///
  /// In en, this message translates to:
  /// **'LifeOS is provided \"as is\". It is not guaranteed to operate uninterrupted or error-free. We accept no liability for data loss or direct or indirect damages — regular backups are recommended.'**
  String get legalTermsS6P1;

  /// No description provided for @legalTermsS7Heading.
  ///
  /// In en, this message translates to:
  /// **'7. Termination'**
  String get legalTermsS7Heading;

  /// No description provided for @legalTermsS7P1.
  ///
  /// In en, this message translates to:
  /// **'If you violate these terms, we reserve the right to suspend or close your account. You may also delete your account anytime (Settings → Account → Permanently delete my account).'**
  String get legalTermsS7P1;

  /// No description provided for @legalTermsS8Heading.
  ///
  /// In en, this message translates to:
  /// **'8. Governing law'**
  String get legalTermsS8Heading;

  /// No description provided for @legalTermsS8P1.
  ///
  /// In en, this message translates to:
  /// **'These terms are governed by the laws of the Republic of Türkiye. Disputes are subject to the jurisdiction of the Istanbul courts.'**
  String get legalTermsS8P1;

  /// No description provided for @routerMissingDateParam.
  ///
  /// In en, this message translates to:
  /// **'Missing date parameter'**
  String get routerMissingDateParam;

  /// No description provided for @routerMissingTrackerId.
  ///
  /// In en, this message translates to:
  /// **'Missing measurement id'**
  String get routerMissingTrackerId;

  /// No description provided for @routerMissingTaskId.
  ///
  /// In en, this message translates to:
  /// **'Missing task id'**
  String get routerMissingTaskId;

  /// No description provided for @routerNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get routerNotFoundTitle;

  /// No description provided for @routerNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.\n{location}'**
  String routerNotFoundMessage(String location);

  /// No description provided for @routerNotFoundGoHomeButton.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get routerNotFoundGoHomeButton;

  /// No description provided for @homeDomainAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get homeDomainAssets;

  /// No description provided for @assetsHomeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 asset} other{{count} assets}}'**
  String assetsHomeCount(int count);

  /// No description provided for @assetsHomeDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 due} other{{count} due}}'**
  String assetsHomeDue(int count);

  /// No description provided for @assetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get assetsTitle;

  /// No description provided for @assetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No assets yet. Add your first one — a vehicle, appliance, or anything else you want to track.'**
  String get assetsEmpty;

  /// No description provided for @assetsEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Add asset'**
  String get assetsEmptyCta;

  /// No description provided for @assetsKindVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get assetsKindVehicle;

  /// No description provided for @assetsKindAppliance.
  ///
  /// In en, this message translates to:
  /// **'Appliance'**
  String get assetsKindAppliance;

  /// No description provided for @assetsKindElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get assetsKindElectronics;

  /// No description provided for @assetsKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get assetsKindOther;

  /// No description provided for @assetsFuelGasoline.
  ///
  /// In en, this message translates to:
  /// **'Gasoline'**
  String get assetsFuelGasoline;

  /// No description provided for @assetsFuelDiesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get assetsFuelDiesel;

  /// No description provided for @assetsFuelHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get assetsFuelHybrid;

  /// No description provided for @assetsFuelEv.
  ///
  /// In en, this message translates to:
  /// **'Electric (EV)'**
  String get assetsFuelEv;

  /// No description provided for @assetsFuelLpg.
  ///
  /// In en, this message translates to:
  /// **'LPG'**
  String get assetsFuelLpg;

  /// No description provided for @assetsFuelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get assetsFuelOther;

  /// No description provided for @assetsFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get assetsFieldName;

  /// No description provided for @assetsFieldPurchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase date (optional)'**
  String get assetsFieldPurchaseDate;

  /// No description provided for @assetsFieldPurchaseCost.
  ///
  /// In en, this message translates to:
  /// **'Purchase cost (optional)'**
  String get assetsFieldPurchaseCost;

  /// No description provided for @assetsFieldWarrantyUntil.
  ///
  /// In en, this message translates to:
  /// **'Warranty until (optional)'**
  String get assetsFieldWarrantyUntil;

  /// No description provided for @assetsFieldInsuranceRenewal.
  ///
  /// In en, this message translates to:
  /// **'Insurance renewal (optional)'**
  String get assetsFieldInsuranceRenewal;

  /// No description provided for @assetsFieldSerialNo.
  ///
  /// In en, this message translates to:
  /// **'Serial number (optional)'**
  String get assetsFieldSerialNo;

  /// No description provided for @assetsFieldMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get assetsFieldMake;

  /// No description provided for @assetsFieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get assetsFieldModel;

  /// No description provided for @assetsFieldModelYear.
  ///
  /// In en, this message translates to:
  /// **'Model year'**
  String get assetsFieldModelYear;

  /// No description provided for @assetsFieldMileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage (km)'**
  String get assetsFieldMileage;

  /// No description provided for @assetsSectionVehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle details'**
  String get assetsSectionVehicleDetails;

  /// No description provided for @assetsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get assetsSave;

  /// No description provided for @assetsFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add asset'**
  String get assetsFormAddTitle;

  /// No description provided for @assetsFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit asset'**
  String get assetsFormEditTitle;

  /// No description provided for @assetsValidationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get assetsValidationNameRequired;

  /// No description provided for @assetsEditButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get assetsEditButton;

  /// No description provided for @assetsSectionReminders.
  ///
  /// In en, this message translates to:
  /// **'REMINDERS'**
  String get assetsSectionReminders;

  /// No description provided for @assetsSectionRecords.
  ///
  /// In en, this message translates to:
  /// **'RECORDS'**
  String get assetsSectionRecords;

  /// No description provided for @assetsReminderKindOilChange.
  ///
  /// In en, this message translates to:
  /// **'Oil change'**
  String get assetsReminderKindOilChange;

  /// No description provided for @assetsReminderKindInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get assetsReminderKindInspection;

  /// No description provided for @assetsReminderKindTireSeasonal.
  ///
  /// In en, this message translates to:
  /// **'Seasonal tires'**
  String get assetsReminderKindTireSeasonal;

  /// No description provided for @assetsReminderKindBattery12v.
  ///
  /// In en, this message translates to:
  /// **'12V battery'**
  String get assetsReminderKindBattery12v;

  /// No description provided for @assetsReminderKindBrakeFluid.
  ///
  /// In en, this message translates to:
  /// **'Brake fluid'**
  String get assetsReminderKindBrakeFluid;

  /// No description provided for @assetsReminderKindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get assetsReminderKindService;

  /// No description provided for @assetsReminderKindCustom.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get assetsReminderKindCustom;

  /// No description provided for @assetsReminderWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty expiring'**
  String get assetsReminderWarranty;

  /// No description provided for @assetsReminderInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance renewal'**
  String get assetsReminderInsurance;

  /// No description provided for @assetsDueBadge.
  ///
  /// In en, this message translates to:
  /// **'due now'**
  String get assetsDueBadge;

  /// No description provided for @assetsDueInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{in 1 day} other{in {days} days}}'**
  String assetsDueInDays(int days);

  /// No description provided for @assetsKmRemaining.
  ///
  /// In en, this message translates to:
  /// **'{km, plural, =1{1 km remaining} other{{km} km remaining}}'**
  String assetsKmRemaining(int km);

  /// No description provided for @assetsApplyTemplates.
  ///
  /// In en, this message translates to:
  /// **'Set up maintenance schedule'**
  String get assetsApplyTemplates;

  /// No description provided for @assetsApplyTemplatesSub.
  ///
  /// In en, this message translates to:
  /// **'Adds standard reminders (oil change, tires, inspection…) based on this vehicle\'s fuel type.'**
  String get assetsApplyTemplatesSub;

  /// No description provided for @assetsApplyTemplatesDone.
  ///
  /// In en, this message translates to:
  /// **'Maintenance reminders scheduled — they\'ll appear here as their dates approach.'**
  String get assetsApplyTemplatesDone;

  /// No description provided for @assetsRemindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet.'**
  String get assetsRemindersEmpty;

  /// No description provided for @assetsRecordsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet.'**
  String get assetsRecordsEmpty;

  /// No description provided for @assetsRecordAdd.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get assetsRecordAdd;

  /// No description provided for @assetsRecordTypeService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get assetsRecordTypeService;

  /// No description provided for @assetsRecordTypeFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get assetsRecordTypeFuel;

  /// No description provided for @assetsRecordTypeCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get assetsRecordTypeCharge;

  /// No description provided for @assetsRecordTypeInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get assetsRecordTypeInsurance;

  /// No description provided for @assetsRecordTypeTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get assetsRecordTypeTax;

  /// No description provided for @assetsRecordTypeRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get assetsRecordTypeRepair;

  /// No description provided for @assetsRecordTypeInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get assetsRecordTypeInspection;

  /// No description provided for @assetsRecordTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get assetsRecordTypeOther;

  /// No description provided for @assetsRecordFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (optional)'**
  String get assetsRecordFieldAmount;

  /// No description provided for @assetsRecordFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get assetsRecordFieldDate;

  /// No description provided for @assetsRecordFieldOdometer.
  ///
  /// In en, this message translates to:
  /// **'Odometer (km, optional)'**
  String get assetsRecordFieldOdometer;

  /// No description provided for @assetsRecordFieldEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy (kWh, optional)'**
  String get assetsRecordFieldEnergy;

  /// No description provided for @assetsRecordFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get assetsRecordFieldNote;

  /// No description provided for @assetsDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete asset?'**
  String get assetsDeleteConfirmTitle;

  /// No description provided for @assetsDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will also delete its records and reminders. This cannot be undone.'**
  String get assetsDeleteConfirmBody;

  /// No description provided for @assetsDeleteConfirmConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get assetsDeleteConfirmConfirm;

  /// No description provided for @assetsDeleteConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get assetsDeleteConfirmCancel;

  /// No description provided for @assetsRecordDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete record?'**
  String get assetsRecordDeleteConfirmTitle;

  /// No description provided for @assetsRecordDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get assetsRecordDeleteConfirmBody;

  /// No description provided for @assetsMileageUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update mileage'**
  String get assetsMileageUpdate;

  /// No description provided for @assetsMileageUpdateField.
  ///
  /// In en, this message translates to:
  /// **'Current mileage (km)'**
  String get assetsMileageUpdateField;

  /// No description provided for @assetsRecordFinanceToggle.
  ///
  /// In en, this message translates to:
  /// **'Also record as expense in Finance'**
  String get assetsRecordFinanceToggle;

  /// No description provided for @assetsRecordFinanceSnack.
  ///
  /// In en, this message translates to:
  /// **'Record added · Logged in Finance'**
  String get assetsRecordFinanceSnack;

  /// No description provided for @assetsRecordBridgedTag.
  ///
  /// In en, this message translates to:
  /// **'In Finance'**
  String get assetsRecordBridgedTag;

  /// No description provided for @assetsDueNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'One of your assets has an upcoming date'**
  String get assetsDueNotifTitle;

  /// No description provided for @assetsDueNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Check its reminders — nothing is logged without you.'**
  String get assetsDueNotifBody;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importTitle;

  /// No description provided for @importIntro.
  ///
  /// In en, this message translates to:
  /// **'Your data is yours. Bring a file you exported from another app — you\'ll see and approve every row before anything lands in LifeOS.'**
  String get importIntro;

  /// No description provided for @importSupportedFormats.
  ///
  /// In en, this message translates to:
  /// **'Supported formats: Fuelio · Drivvo · Daylio · Loop Habit Tracker · Generic CSV'**
  String get importSupportedFormats;

  /// No description provided for @importPickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get importPickFile;

  /// No description provided for @importDrivvoUnsupported.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify this Drivvo file\'s variant — share it with us and we\'ll add support for it.'**
  String get importDrivvoUnsupported;

  /// No description provided for @importGenericPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'First 5 rows'**
  String get importGenericPreviewTitle;

  /// No description provided for @importHasHeader.
  ///
  /// In en, this message translates to:
  /// **'First row is a header'**
  String get importHasHeader;

  /// No description provided for @importColumnDate.
  ///
  /// In en, this message translates to:
  /// **'Date *'**
  String get importColumnDate;

  /// No description provided for @importColumnAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount *'**
  String get importColumnAmount;

  /// No description provided for @importColumnType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get importColumnType;

  /// No description provided for @importColumnCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get importColumnCategory;

  /// No description provided for @importColumnNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get importColumnNote;

  /// No description provided for @importColumnNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get importColumnNone;

  /// No description provided for @importColumnGeneric.
  ///
  /// In en, this message translates to:
  /// **'Column {index}'**
  String importColumnGeneric(int index);

  /// No description provided for @importPreviewButton.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get importPreviewButton;

  /// No description provided for @importPreviewCounts.
  ///
  /// In en, this message translates to:
  /// **'{read} rows read · {errors} errors'**
  String importPreviewCounts(int read, int errors);

  /// No description provided for @importErrorLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: {reason}'**
  String importErrorLine(int line, String reason);

  /// No description provided for @importReasonBadDate.
  ///
  /// In en, this message translates to:
  /// **'Could not read the date'**
  String get importReasonBadDate;

  /// No description provided for @importReasonBadNumber.
  ///
  /// In en, this message translates to:
  /// **'Could not read the number'**
  String get importReasonBadNumber;

  /// No description provided for @importReasonMissingField.
  ///
  /// In en, this message translates to:
  /// **'A required field is missing'**
  String get importReasonMissingField;

  /// No description provided for @importReasonUnknownMood.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized mood label'**
  String get importReasonUnknownMood;

  /// No description provided for @importReasonEmptyRow.
  ///
  /// In en, this message translates to:
  /// **'Empty row'**
  String get importReasonEmptyRow;

  /// No description provided for @importReasonTooFewColumns.
  ///
  /// In en, this message translates to:
  /// **'Not enough columns'**
  String get importReasonTooFewColumns;

  /// No description provided for @importWarnMultiVehicle.
  ///
  /// In en, this message translates to:
  /// **'This file has more than one vehicle — only the first vehicle\'s records were read.'**
  String get importWarnMultiVehicle;

  /// No description provided for @importFormatDetected.
  ///
  /// In en, this message translates to:
  /// **'Format: {format}'**
  String importFormatDetected(String format);

  /// No description provided for @importFormatFuelio.
  ///
  /// In en, this message translates to:
  /// **'Fuelio'**
  String get importFormatFuelio;

  /// No description provided for @importFormatDaylio.
  ///
  /// In en, this message translates to:
  /// **'Daylio'**
  String get importFormatDaylio;

  /// No description provided for @importFormatLoopHabits.
  ///
  /// In en, this message translates to:
  /// **'Loop Habit Tracker'**
  String get importFormatLoopHabits;

  /// No description provided for @importFormatGenericFinance.
  ///
  /// In en, this message translates to:
  /// **'Generic CSV'**
  String get importFormatGenericFinance;

  /// No description provided for @importFormatDrivvo.
  ///
  /// In en, this message translates to:
  /// **'Drivvo'**
  String get importFormatDrivvo;

  /// No description provided for @importTargetVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Target vehicle'**
  String get importTargetVehicleLabel;

  /// No description provided for @importTargetVehicleMissing.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle in Assets first — fuel and cost rows need a target.'**
  String get importTargetVehicleMissing;

  /// No description provided for @importTargetVehicleMissingCta.
  ///
  /// In en, this message translates to:
  /// **'Go to Assets'**
  String get importTargetVehicleMissingCta;

  /// No description provided for @importTargetHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit mapping'**
  String get importTargetHabitsTitle;

  /// No description provided for @importSkipHabit.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get importSkipHabit;

  /// No description provided for @importIncludeDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Also add duplicates'**
  String get importIncludeDuplicates;

  /// No description provided for @importIncludeDuplicatesWarn.
  ///
  /// In en, this message translates to:
  /// **'Duplicate rows will also be written — daily totals may be inflated.'**
  String get importIncludeDuplicatesWarn;

  /// No description provided for @importPlanSummary.
  ///
  /// In en, this message translates to:
  /// **'{apply} to write · {duplicate} duplicate · {noTarget} no target'**
  String importPlanSummary(int apply, int duplicate, int noTarget);

  /// No description provided for @importDecisionApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get importDecisionApply;

  /// No description provided for @importDecisionDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get importDecisionDuplicate;

  /// No description provided for @importDecisionNoTarget.
  ///
  /// In en, this message translates to:
  /// **'No target'**
  String get importDecisionNoTarget;

  /// No description provided for @importApplyCta.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importApplyCta;

  /// No description provided for @importResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get importResultTitle;

  /// No description provided for @importResultSummary.
  ///
  /// In en, this message translates to:
  /// **'{written} written · {duplicates} duplicates skipped · {noTarget} no-target rows skipped'**
  String importResultSummary(int written, int duplicates, int noTarget);

  /// No description provided for @importResultByKind.
  ///
  /// In en, this message translates to:
  /// **'{parts} written'**
  String importResultByKind(String parts);

  /// No description provided for @importKindFinanceExpense.
  ///
  /// In en, this message translates to:
  /// **'expenses'**
  String get importKindFinanceExpense;

  /// No description provided for @importKindFinanceIncome.
  ///
  /// In en, this message translates to:
  /// **'income entries'**
  String get importKindFinanceIncome;

  /// No description provided for @importKindMood.
  ///
  /// In en, this message translates to:
  /// **'mood entries'**
  String get importKindMood;

  /// No description provided for @importKindFuelRecord.
  ///
  /// In en, this message translates to:
  /// **'fuel records'**
  String get importKindFuelRecord;

  /// No description provided for @importKindCostRecord.
  ///
  /// In en, this message translates to:
  /// **'expense records'**
  String get importKindCostRecord;

  /// No description provided for @importKindHabitCheck.
  ///
  /// In en, this message translates to:
  /// **'habit checks'**
  String get importKindHabitCheck;

  /// No description provided for @importDoneCta.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get importDoneCta;

  /// No description provided for @importRestartCta.
  ///
  /// In en, this message translates to:
  /// **'Import another file'**
  String get importRestartCta;

  /// No description provided for @settingsRowImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get settingsRowImportTitle;

  /// No description provided for @settingsRowImportSub.
  ///
  /// In en, this message translates to:
  /// **'Bring in data from Fuelio, Daylio, Loop, or a CSV file'**
  String get settingsRowImportSub;

  /// No description provided for @yourDataNoLockIn.
  ///
  /// In en, this message translates to:
  /// **'Your data is yours: export it any time, or bring it in from another app.'**
  String get yourDataNoLockIn;

  /// No description provided for @exportNoLockInIntro.
  ///
  /// In en, this message translates to:
  /// **'No lock-in: everything you export here is yours to keep.'**
  String get exportNoLockInIntro;

  /// No description provided for @importMoodMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Match your mood labels'**
  String get importMoodMapTitle;

  /// No description provided for @importMoodMapSub.
  ///
  /// In en, this message translates to:
  /// **'This file uses custom mood labels we don\'t recognize by default. Match each one to a level, or skip it.'**
  String get importMoodMapSub;

  /// No description provided for @importMoodMapSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get importMoodMapSkip;

  /// No description provided for @importMoodLevel1.
  ///
  /// In en, this message translates to:
  /// **'1 Awful'**
  String get importMoodLevel1;

  /// No description provided for @importMoodLevel2.
  ///
  /// In en, this message translates to:
  /// **'2 Bad'**
  String get importMoodLevel2;

  /// No description provided for @importMoodLevel3.
  ///
  /// In en, this message translates to:
  /// **'3 Meh'**
  String get importMoodLevel3;

  /// No description provided for @importMoodLevel4.
  ///
  /// In en, this message translates to:
  /// **'4 Good'**
  String get importMoodLevel4;

  /// No description provided for @importMoodLevel5.
  ///
  /// In en, this message translates to:
  /// **'5 Rad'**
  String get importMoodLevel5;

  /// No description provided for @importMoodMapContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get importMoodMapContinue;

  /// No description provided for @importDecimalSep.
  ///
  /// In en, this message translates to:
  /// **'Decimal separator'**
  String get importDecimalSep;

  /// No description provided for @importDecimalSepAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get importDecimalSepAuto;

  /// No description provided for @importDecimalSepDot.
  ///
  /// In en, this message translates to:
  /// **'Dot (1234.56)'**
  String get importDecimalSepDot;

  /// No description provided for @importDecimalSepComma.
  ///
  /// In en, this message translates to:
  /// **'Comma (1234,56)'**
  String get importDecimalSepComma;

  /// No description provided for @importReasonAmbiguousNumber.
  ///
  /// In en, this message translates to:
  /// **'Ambiguous number — choose a decimal separator'**
  String get importReasonAmbiguousNumber;

  /// No description provided for @importWarnMultiMood.
  ///
  /// In en, this message translates to:
  /// **'Some days had more than one mood entry — only the last one in the file was kept.'**
  String get importWarnMultiMood;

  /// No description provided for @coursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get coursesTitle;

  /// No description provided for @coursesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No courses yet. Add your first one — school, an online course, or a book you\'re studying.'**
  String get coursesEmpty;

  /// No description provided for @coursesEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Add course'**
  String get coursesEmptyCta;

  /// No description provided for @booksAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add book'**
  String get booksAddCta;

  /// No description provided for @booksEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit book'**
  String get booksEditTitle;

  /// No description provided for @courseFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add course'**
  String get courseFormAddTitle;

  /// No description provided for @courseFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit course'**
  String get courseFormEditTitle;

  /// No description provided for @courseFormFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get courseFormFieldName;

  /// No description provided for @courseFormFieldPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform (optional)'**
  String get courseFormFieldPlatform;

  /// No description provided for @courseFormFieldStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get courseFormFieldStartDate;

  /// No description provided for @courseFormFieldEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date (optional)'**
  String get courseFormFieldEndDate;

  /// No description provided for @courseFormFieldProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress (%)'**
  String get courseFormFieldProgress;

  /// No description provided for @courseFormFieldCertificateUrl.
  ///
  /// In en, this message translates to:
  /// **'Certificate URL (optional)'**
  String get courseFormFieldCertificateUrl;

  /// No description provided for @courseFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get courseFormSave;

  /// No description provided for @courseFormValidationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get courseFormValidationNameRequired;

  /// No description provided for @courseFormValidationCertificateUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid link (starting with http:// or https://)'**
  String get courseFormValidationCertificateUrl;

  /// No description provided for @courseFormValidationEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date can\'t be before the start date'**
  String get courseFormValidationEndDate;

  /// No description provided for @courseTypeSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get courseTypeSchool;

  /// No description provided for @courseTypeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get courseTypeOnline;

  /// No description provided for @courseTypeSelfStudy.
  ///
  /// In en, this message translates to:
  /// **'Self-study'**
  String get courseTypeSelfStudy;

  /// No description provided for @courseTypeBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get courseTypeBook;

  /// No description provided for @coursesProgressPct.
  ///
  /// In en, this message translates to:
  /// **'{pct}%'**
  String coursesProgressPct(int pct);

  /// No description provided for @coursesCertificateOpen.
  ///
  /// In en, this message translates to:
  /// **'Open certificate'**
  String get coursesCertificateOpen;

  /// No description provided for @coursesDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete course?'**
  String get coursesDeleteConfirmTitle;

  /// No description provided for @coursesDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get coursesDeleteConfirmBody;

  /// No description provided for @coursesDeleteConfirmConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get coursesDeleteConfirmConfirm;

  /// No description provided for @coursesDeleteConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get coursesDeleteConfirmCancel;

  /// No description provided for @daySummaryPrefix.
  ///
  /// In en, this message translates to:
  /// **'Today:'**
  String get daySummaryPrefix;

  /// No description provided for @daySummaryLessons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String daySummaryLessons(int count);

  /// No description provided for @daySummaryRoutines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 routine} other{{count} routines}}'**
  String daySummaryRoutines(int count);

  /// No description provided for @daySummaryWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 workout} other{{count} workouts}}'**
  String daySummaryWorkouts(int count);

  /// Banner shown when a paid entitlement was never confirmed by the store webhook.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm your subscription'**
  String get entitlementRepairTitle;

  /// Explains that verification failed and directs the user to the purchasing account or support.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify this subscription for your account. Sign in to the LifeOS account you used for the purchase and try again. If the problem continues, contact support.'**
  String get entitlementRepairBody;

  /// Button that reconciles and then restores purchases.
  ///
  /// In en, this message translates to:
  /// **'Retry verification'**
  String get entitlementRepairAction;

  /// Button label while the repair is running.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get entitlementRepairBusy;

  /// No description provided for @providerKeysTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider keys'**
  String get providerKeysTitle;

  /// No description provided for @providerKeysSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage device-secure provider access'**
  String get providerKeysSubtitle;

  /// No description provided for @providerStateNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get providerStateNotConfigured;

  /// No description provided for @providerStateStoredUnverified.
  ///
  /// In en, this message translates to:
  /// **'Stored unverified'**
  String get providerStateStoredUnverified;

  /// No description provided for @providerStateActiveVerified.
  ///
  /// In en, this message translates to:
  /// **'Active verified'**
  String get providerStateActiveVerified;

  /// No description provided for @providerStateAccessDisabled.
  ///
  /// In en, this message translates to:
  /// **'Access disabled'**
  String get providerStateAccessDisabled;

  /// No description provided for @providerStateStorageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Storage unavailable'**
  String get providerStateStorageUnavailable;

  /// No description provided for @providerKeyFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Provider key'**
  String get providerKeyFieldLabel;

  /// No description provided for @providerSaveUnverified.
  ///
  /// In en, this message translates to:
  /// **'Save unverified'**
  String get providerSaveUnverified;

  /// No description provided for @providerVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get providerVerify;

  /// No description provided for @providerRemoveKey.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get providerRemoveKey;

  /// No description provided for @providerKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Key removed'**
  String get providerKeyRemoved;

  /// No description provided for @providerKeyRemovalIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Provider access disabled; secure removal incomplete'**
  String get providerKeyRemovalIncomplete;

  /// No description provided for @v6AppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get v6AppearanceTitle;

  /// No description provided for @v6ReduceGlass.
  ///
  /// In en, this message translates to:
  /// **'Reduce glass'**
  String get v6ReduceGlass;

  /// No description provided for @v6ReduceGlassHelp.
  ///
  /// In en, this message translates to:
  /// **'Use opaque surfaces for easier reading.'**
  String get v6ReduceGlassHelp;

  /// No description provided for @v6ReduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get v6ReduceMotion;

  /// No description provided for @v6AppearanceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The preference could not be saved. Try again.'**
  String get v6AppearanceSaveFailed;

  /// No description provided for @v6DailyFlow.
  ///
  /// In en, this message translates to:
  /// **'Daily flow'**
  String get v6DailyFlow;

  /// No description provided for @v6Mood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get v6Mood;

  /// No description provided for @v6OpenArea.
  ///
  /// In en, this message translates to:
  /// **'{area} tools'**
  String v6OpenArea(String area);

  /// No description provided for @v6AddRecord.
  ///
  /// In en, this message translates to:
  /// **'Add a record in {area}'**
  String v6AddRecord(String area);

  /// No description provided for @v6RecordsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Records could not be loaded'**
  String get v6RecordsUnavailable;

  /// No description provided for @v6TodayRecords.
  ///
  /// In en, this message translates to:
  /// **'Today\'s records'**
  String get v6TodayRecords;

  /// No description provided for @v6Pending.
  ///
  /// In en, this message translates to:
  /// **'Due reminders'**
  String get v6Pending;

  /// No description provided for @v6JournalFocus.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get v6JournalFocus;

  /// No description provided for @v6Tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get v6Tasks;

  /// No description provided for @v6Inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get v6Inventory;

  /// No description provided for @v6Study.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get v6Study;

  /// No description provided for @v6NoRecords.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get v6NoRecords;

  /// No description provided for @nightBootPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your workspace…'**
  String get nightBootPreparing;

  /// No description provided for @nightBootMigrating.
  ///
  /// In en, this message translates to:
  /// **'Updating local data…'**
  String get nightBootMigrating;

  /// No description provided for @nightBootMigrationHint.
  ///
  /// In en, this message translates to:
  /// **'This may take a few seconds.'**
  String get nightBootMigrationHint;

  /// No description provided for @nightBootSecurity.
  ///
  /// In en, this message translates to:
  /// **'Preparing secure storage…'**
  String get nightBootSecurity;

  /// No description provided for @nightBootKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Please keep LifeOS open.'**
  String get nightBootKeepOpen;

  /// No description provided for @todayCaptureUncertain.
  ///
  /// In en, this message translates to:
  /// **'Some entries may have been saved. Check your records before entering a corrected capture. This draft will not be submitted again.'**
  String get todayCaptureUncertain;

  /// No description provided for @todayCaptureBeforeWriteError.
  ///
  /// In en, this message translates to:
  /// **'Confirmation could not open. Nothing was saved; your draft is ready to try again.'**
  String get todayCaptureBeforeWriteError;

  /// No description provided for @brainZReportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review before saving'**
  String get brainZReportPreviewTitle;

  /// No description provided for @brainZReportPreviewBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been saved. Check the amounts and select the new measurements to save. Existing measurements and Today entries stay unchanged.'**
  String get brainZReportPreviewBody;

  /// No description provided for @brainZReportAlreadyRecorded.
  ///
  /// In en, this message translates to:
  /// **'A measurement is already recorded for this day. It is preserved and will not be added again.'**
  String get brainZReportAlreadyRecorded;

  /// No description provided for @brainZReportRejected.
  ///
  /// In en, this message translates to:
  /// **'Some measurements have unsupported units or conflicting data and were left out. Check them in the original entry.'**
  String get brainZReportRejected;

  /// No description provided for @brainZReportConfirmSelected.
  ///
  /// In en, this message translates to:
  /// **'Save selected measurements'**
  String get brainZReportConfirmSelected;

  /// No description provided for @brainZReportDiscardPreview.
  ///
  /// In en, this message translates to:
  /// **'Discard preview'**
  String get brainZReportDiscardPreview;

  /// No description provided for @brainZReportUndoSaved.
  ///
  /// In en, this message translates to:
  /// **'Undo this save'**
  String get brainZReportUndoSaved;

  /// No description provided for @brainZReportUndoScope.
  ///
  /// In en, this message translates to:
  /// **'You can undo this save while this screen remains open, provided the records have not changed.'**
  String get brainZReportUndoScope;

  /// No description provided for @brainZReportReviewFailed.
  ///
  /// In en, this message translates to:
  /// **'The save or undo could not complete. Existing data was preserved. Review again; if records changed, check them in their original entry.'**
  String get brainZReportReviewFailed;

  /// No description provided for @brainZReportSaveUndone.
  ///
  /// In en, this message translates to:
  /// **'This save was undone. Your earlier records are unchanged.'**
  String get brainZReportSaveUndone;

  /// No description provided for @aiGatewayTitle.
  ///
  /// In en, this message translates to:
  /// **'ONLINE AI'**
  String get aiGatewayTitle;

  /// No description provided for @aiGatewayDescription.
  ///
  /// In en, this message translates to:
  /// **'Online AI uses a separate approval for each text. Only the text you approve is sent to the AI provider; nothing is shared if you don\'t use AI. The server controls daily limits and availability. Manual logging works without AI.'**
  String get aiGatewayDescription;

  /// No description provided for @aiGatewayStatusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Online AI is available.'**
  String get aiGatewayStatusAvailable;

  /// No description provided for @aiGatewayStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Online AI is currently unavailable.'**
  String get aiGatewayStatusUnavailable;

  /// No description provided for @aiGatewayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI is unavailable or your session needs attention. Your text has been kept. You can use manual entry.'**
  String get aiGatewayUnavailable;

  /// No description provided for @aiGatewayPaused.
  ///
  /// In en, this message translates to:
  /// **'AI is paused on our side for a while. Your text has been kept and nothing was counted. You can use manual entry.'**
  String get aiGatewayPaused;

  /// No description provided for @aiGatewayLimit.
  ///
  /// In en, this message translates to:
  /// **'The AI usage limit was reached. Your text has been kept. Manual entry remains available.'**
  String get aiGatewayLimit;

  /// No description provided for @aiShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share this text with AI?'**
  String get aiShareTitle;

  /// No description provided for @aiShareBody.
  ///
  /// In en, this message translates to:
  /// **'LifeOS will send this text through its server to {provider}, model {model}, to turn it into entries you can review or to answer your question. The text may include health or other sensitive personal information you wrote, and it will be transferred to and processed in the United States. No other records, audio or photos are added. LifeOS does not store the text or the AI reply on its server; Anthropic retains them according to its commercial terms. According to Anthropic\'s commercial terms, they are not used to train models. Once sent, the text cannot be recalled. Daily limit: {limit} AI requests. Review the text below.'**
  String aiShareBody(String provider, String model, int limit);

  /// No description provided for @aiShareSend.
  ///
  /// In en, this message translates to:
  /// **'I consent, send'**
  String get aiShareSend;

  /// No description provided for @aiShareConsentLabel.
  ///
  /// In en, this message translates to:
  /// **'I explicitly consent to this text, including any health information, being processed by Anthropic in the USA for this request.'**
  String get aiShareConsentLabel;

  /// No description provided for @aiSharePrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aiSharePrivacyLink;

  /// No description provided for @aiShareProviderAnthropic.
  ///
  /// In en, this message translates to:
  /// **'Anthropic, PBC (USA)'**
  String get aiShareProviderAnthropic;

  /// No description provided for @aiAnswerQuestionOnly.
  ///
  /// In en, this message translates to:
  /// **'Based only on your question. Your saved history was not shared.'**
  String get aiAnswerQuestionOnly;

  /// No description provided for @aiAnswerUnsourcedAmountsNote.
  ///
  /// In en, this message translates to:
  /// **'The amounts in this answer don\'t come from your records and may be wrong. Use “Ask my records” for your own data.'**
  String get aiAnswerUnsourcedAmountsNote;

  /// No description provided for @aiGatewayReviewRequired.
  ///
  /// In en, this message translates to:
  /// **'The previous AI result is unknown. Your text is kept. You can send a new AI request in about ten minutes. You can still add records manually.'**
  String get aiGatewayReviewRequired;

  /// No description provided for @aiGatewayNotRetryable.
  ///
  /// In en, this message translates to:
  /// **'The previous result for this text is unknown, so it cannot be sent again yet. Your text is kept. Try again in about ten minutes or add the record manually.'**
  String get aiGatewayNotRetryable;

  /// No description provided for @aiGatewayModelRefused.
  ///
  /// In en, this message translates to:
  /// **'AI did not answer this request. Your text is kept.'**
  String get aiGatewayModelRefused;

  /// No description provided for @aiGatewayModelOutputInvalid.
  ///
  /// In en, this message translates to:
  /// **'The AI\'s reply could not be used. Your text is kept; you can try again later.'**
  String get aiGatewayModelOutputInvalid;

  /// No description provided for @supportSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Support summary'**
  String get supportSummaryTitle;

  /// No description provided for @supportSummaryDescription.
  ///
  /// In en, this message translates to:
  /// **'Review the summary before copying. It includes app and build version, operating system, UTC generation time, data schema version and saved sync status codes. Missing values stay unknown. Logs and personal content are excluded. Nothing is sent automatically.'**
  String get supportSummaryDescription;

  /// No description provided for @supportSummaryGenerate.
  ///
  /// In en, this message translates to:
  /// **'Create summary'**
  String get supportSummaryGenerate;

  /// No description provided for @supportSummaryRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh summary'**
  String get supportSummaryRefresh;

  /// No description provided for @supportSummaryCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy summary'**
  String get supportSummaryCopy;

  /// No description provided for @supportSummaryCopied.
  ///
  /// In en, this message translates to:
  /// **'Summary copied'**
  String get supportSummaryCopied;

  /// No description provided for @supportSummaryCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy the summary. Try again.'**
  String get supportSummaryCopyFailed;

  /// No description provided for @supportSummaryGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the summary. Try again.'**
  String get supportSummaryGenerateFailed;

  /// No description provided for @legalPrivacyS4P2.
  ///
  /// In en, this message translates to:
  /// **'Voice journaling and Z-Report may use system speech recognition. Depending on your device, operating system and settings, the speech service provider may process audio over a network. Availability and processing entirely on your device are not guaranteed. You can choose to type instead.'**
  String get legalPrivacyS4P2;

  /// Temporary pause of new PSS-10 questionnaires. Existing records and other stress tracking remain available. Does not claim that usage or translation rights have been resolved.
  ///
  /// In en, this message translates to:
  /// **'New PSS-10 questionnaires are temporarily unavailable while usage permissions and language versions are reviewed. Existing records are unchanged. Other stress tracking remains available.'**
  String get healthPss10CollectionPaused;

  /// Conservative notice for a possibly incomplete manual finance attempt. Does not promise that either write succeeded; a new separate entry is always an explicit user action.
  ///
  /// In en, this message translates to:
  /// **'An earlier entry may be incomplete. Resume it, or choose “Finance · New transaction” to start a separate entry.'**
  String get financeManualPendingNotice;

  /// Explicitly resume the existing manual finance entry ID. Opening the page must not replay it automatically.
  ///
  /// In en, this message translates to:
  /// **'Resume entry'**
  String get financeManualResumeButton;

  /// LIFE-181: title of the dialog shown when account deletion needs a fresh sign-in (the last sign-in is older than 10 minutes).
  ///
  /// In en, this message translates to:
  /// **'Sign in again for your security'**
  String get settingsReauthTitle;

  /// LIFE-181: body of the fresh sign-in dialog during account deletion. Keep the 10-minute limit; no account details.
  ///
  /// In en, this message translates to:
  /// **'To delete your account, your last sign-in must be from the past 10 minutes. Sign in again with this account. Your account has not been deleted.'**
  String get settingsReauthBody;

  /// LIFE-181: button that opens the existing sign-in screen during account deletion.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get settingsReauthButton;

  /// LIFE-181: screen-reader label of the sign-in-again button.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue deleting your account'**
  String get settingsReauthButtonSemantics;

  /// LIFE-181: message when the user closes the fresh sign-in; deletion did not continue.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was not completed. Your account has not been deleted.'**
  String get settingsReauthCancelled;

  /// LIFE-181: message when the fresh sign-in used another account; deletion stopped.
  ///
  /// In en, this message translates to:
  /// **'You signed in with a different account, so deletion did not continue. No account was deleted.'**
  String get settingsReauthOtherAccount;

  /// LIFE-181: message when the server still asks for a fresh sign-in after one; the app does not loop.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in could not be confirmed as recent. Your account has not been deleted. Please try again.'**
  String get settingsReauthStillRequired;

  /// Only for AccountOwnerPurgeUnavailable preflight rejection before any account or local deletion starts. Do not use after partial/unknown operations. Generic, no account identity or archive-presence details.
  ///
  /// In en, this message translates to:
  /// **'Safe deletion limited to this account cannot be verified right now. The account and local records have not been deleted.'**
  String get settingsAccountOwnerDeletionUnavailable;

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'STRESS INDEX — HOW COMPUTED\n\nScore = Σ (weight × normalized value) × 100'**
  String get todayStressComputationHeader;

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'▸ {name}{suffix}\n   Raw: {raw}\n   {formula}\n   Normalized: {normalized}\n   Weight: {weight}\n   Contribution: {contribution}'**
  String todayStressComputationFactor(
    String name,
    String suffix,
    String raw,
    String formula,
    String normalized,
    String weight,
    String contribution,
  );

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'Total = {total}\nScore = {score}/100 ({level})\n\nReferences\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988'**
  String todayStressComputationFooter(String total, String score, String level);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'🏥 Health: {details}'**
  String aiSummaryHealth(String details);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'{value} kcal'**
  String aiSummaryCalories(String value);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'{value} g protein'**
  String aiSummaryProtein(String value);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'{value} ml water'**
  String aiSummaryWater(String value);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'{value} h sleep'**
  String aiSummarySleep(String value);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'{value} min cardio'**
  String aiSummaryCardio(String value);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'workout ✓'**
  String get aiSummaryWorkoutDone;

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'💰 {type}: {amount}'**
  String aiSummaryFinance(String type, String amount);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get aiSummaryTxInvest;

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get aiSummaryTxWithdraw;

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'📚 Study: {minutes} min'**
  String aiSummaryStudy(String minutes);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'🎯 Alignment: {score}/100'**
  String aiSummaryAlignment(String score);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'❓ Not understood: {reason}'**
  String aiSummaryUnknown(String reason);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'avg: {value}/10'**
  String healthStressAverage(String value);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String healthCardioFactorValue(String label, String value);

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get healthCardioFactorAge;

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'Systolic blood pressure'**
  String get healthCardioFactorSystolic;

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'Total cholesterol'**
  String get healthCardioFactorTotalCholesterol;

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'Male sex'**
  String get healthCardioFactorMaleSex;

  /// lifeos-12 localized domain output (was ARB-external English).
  ///
  /// In en, this message translates to:
  /// **'Current smoking'**
  String get healthCardioFactorSmoking;

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get receiptScanAction;

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt'**
  String get receiptScanRationaleTitle;

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'The camera opens only for this scan. The receipt is read on your device; the image is not saved or sent anywhere. The amount, date and merchant it finds are shown for your confirmation.'**
  String get receiptScanRationaleBody;

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get receiptScanContinue;

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get receiptScanCancel;

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'Receipt scanning isn\'t available right now. You can type the amount instead.'**
  String get receiptScanUnavailable;

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'No total found on this receipt. Try again with the whole receipt in view, or type the amount.'**
  String get receiptScanNoTotal;

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptScanFallbackLabel;

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'Receipt date: {date}. The image was read on your device and not kept.'**
  String receiptScanSheetDated(String date);

  /// FK6 receipt scan (on-device OCR, image not kept).
  ///
  /// In en, this message translates to:
  /// **'No clear date on the receipt, so it will be saved to {date}. The image was read on your device and not kept.'**
  String receiptScanSheetUndated(String date);

  /// No description provided for @mcpSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your AI client'**
  String get mcpSettingsTitle;

  /// No description provided for @mcpSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Read-only access for your own AI app'**
  String get mcpSettingsSub;

  /// No description provided for @mcpIntro.
  ///
  /// In en, this message translates to:
  /// **'Give your own AI app (Claude, ChatGPT and others) read-only access to a summary of the categories you choose.'**
  String get mcpIntro;

  /// No description provided for @mcpConsent.
  ///
  /// In en, this message translates to:
  /// **'With this connection, a summary of the categories you choose is stored encrypted on the server. When your AI client asks, the server opens it only for that moment and does not keep it. Anyone with the token can read this summary; do not share it.'**
  String get mcpConsent;

  /// No description provided for @mcpLabelField.
  ///
  /// In en, this message translates to:
  /// **'Connection name'**
  String get mcpLabelField;

  /// No description provided for @mcpCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get mcpCategoriesLabel;

  /// No description provided for @mcpCategoryOffHint.
  ///
  /// In en, this message translates to:
  /// **'Turned off in mentor memory'**
  String get mcpCategoryOffHint;

  /// No description provided for @mcpDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get mcpDurationLabel;

  /// No description provided for @mcpDurationDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String mcpDurationDays(int days);

  /// No description provided for @mcpCreate.
  ///
  /// In en, this message translates to:
  /// **'Create connection'**
  String get mcpCreate;

  /// No description provided for @mcpNoCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one category.'**
  String get mcpNoCategory;

  /// No description provided for @mcpTokenOnceTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy your token now'**
  String get mcpTokenOnceTitle;

  /// No description provided for @mcpTokenOnceBody.
  ///
  /// In en, this message translates to:
  /// **'This token will not be shown again. Anyone who has it can read the summary; do not share it.'**
  String get mcpTokenOnceBody;

  /// No description provided for @mcpCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get mcpCopy;

  /// No description provided for @mcpCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get mcpCopied;

  /// No description provided for @mcpDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get mcpDone;

  /// No description provided for @mcpConnections.
  ///
  /// In en, this message translates to:
  /// **'Your connections'**
  String get mcpConnections;

  /// No description provided for @mcpExpires.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String mcpExpires(String date);

  /// No description provided for @mcpRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get mcpRevoked;

  /// No description provided for @mcpRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get mcpRevoke;

  /// No description provided for @mcpAccessLog.
  ///
  /// In en, this message translates to:
  /// **'Access log'**
  String get mcpAccessLog;

  /// No description provided for @mcpAccessLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No access yet.'**
  String get mcpAccessLogEmpty;

  /// No description provided for @mcpAccessEntry.
  ///
  /// In en, this message translates to:
  /// **'{tool} · {category} · {count} items'**
  String mcpAccessEntry(String tool, String category, int count);

  /// No description provided for @mcpUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The connection server is not ready yet.'**
  String get mcpUnavailable;

  /// No description provided for @mcpApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Access request'**
  String get mcpApproveTitle;

  /// No description provided for @mcpApproveWho.
  ///
  /// In en, this message translates to:
  /// **'{client} asks to read a summary of your records. The answer goes to {host}.'**
  String mcpApproveWho(String client, String host);

  /// No description provided for @mcpPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Data from the last'**
  String get mcpPeriodLabel;

  /// No description provided for @mcpApproveSample.
  ///
  /// In en, this message translates to:
  /// **'Sample of what it gets'**
  String get mcpApproveSample;

  /// No description provided for @mcpApproveSampleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in these areas for this period.'**
  String get mcpApproveSampleEmpty;

  /// No description provided for @mcpApproveKinds.
  ///
  /// In en, this message translates to:
  /// **'What goes, day by day: {kinds}.'**
  String mcpApproveKinds(String kinds);

  /// No description provided for @mcpApprovePatterns.
  ///
  /// In en, this message translates to:
  /// **'Also the patterns found between them in this period.'**
  String get mcpApprovePatterns;

  /// No description provided for @mcpApproveSampleFailed.
  ///
  /// In en, this message translates to:
  /// **'The summary could not be made, so nothing can be shared now.'**
  String get mcpApproveSampleFailed;

  /// No description provided for @mcpApproveEnds.
  ///
  /// In en, this message translates to:
  /// **'The access ends 15 minutes after {client} picks it up, and at once when you revoke it.'**
  String mcpApproveEnds(String client);

  /// No description provided for @mcpApproveHealthNote.
  ///
  /// In en, this message translates to:
  /// **'Data from Apple Health or Health Connect is never shared.'**
  String get mcpApproveHealthNote;

  /// No description provided for @mcpApproveIrreversible.
  ///
  /// In en, this message translates to:
  /// **'What the app has already read cannot be taken back.'**
  String get mcpApproveIrreversible;

  /// No description provided for @mcpApproveAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get mcpApproveAllow;

  /// No description provided for @mcpApproveDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get mcpApproveDeny;

  /// No description provided for @mcpApproveDone.
  ///
  /// In en, this message translates to:
  /// **'Access given. You can go back to {client}.'**
  String mcpApproveDone(String client);

  /// No description provided for @mcpApproveRefused.
  ///
  /// In en, this message translates to:
  /// **'This request cannot be answered: the app that sent it is not known, or the link is incomplete.'**
  String get mcpApproveRefused;

  /// No description provided for @mcpApproveConsent.
  ///
  /// In en, this message translates to:
  /// **'First allow access for outside apps in your privacy settings.'**
  String get mcpApproveConsent;

  /// No description provided for @mcpServerAddress.
  ///
  /// In en, this message translates to:
  /// **'Address for your AI app'**
  String get mcpServerAddress;

  /// No description provided for @mcpServerAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Add this address in your AI app. It then asks here for your approval each time.'**
  String get mcpServerAddressHint;

  /// No description provided for @aiReportEmailAction.
  ///
  /// In en, this message translates to:
  /// **'Send to support by email'**
  String get aiReportEmailAction;

  /// No description provided for @aiReportIncludeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Include the answer text'**
  String get aiReportIncludeAnswer;

  /// No description provided for @aiReportEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'LifeOS AI answer report'**
  String get aiReportEmailSubject;

  /// No description provided for @aiReportNoMail.
  ///
  /// In en, this message translates to:
  /// **'No mail app found. Write to {email}.'**
  String aiReportNoMail(String email);

  /// No description provided for @crisisTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re not alone'**
  String get crisisTitle;

  /// No description provided for @crisisBody.
  ///
  /// In en, this message translates to:
  /// **'Thank you for writing this. LifeOS can\'t help in an emergency, and this text was not sent to the AI. If you are in immediate danger, call your local emergency number. You can find a free, confidential helpline in your country below.'**
  String get crisisBody;

  /// No description provided for @crisisFindHelpline.
  ///
  /// In en, this message translates to:
  /// **'Find a helpline'**
  String get crisisFindHelpline;

  /// No description provided for @crisisClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get crisisClose;

  /// No description provided for @settingsRowCoachingTitle.
  ///
  /// In en, this message translates to:
  /// **'Coaching'**
  String get settingsRowCoachingTitle;

  /// No description provided for @settingsRowCoachingSub.
  ///
  /// In en, this message translates to:
  /// **'Choose the coaching tone'**
  String get settingsRowCoachingSub;

  /// No description provided for @settingsRowMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get settingsRowMemoryTitle;

  /// No description provided for @settingsRowMemorySub.
  ///
  /// In en, this message translates to:
  /// **'What LifeOS remembers from your confirmed records'**
  String get settingsRowMemorySub;

  /// No description provided for @settingsMemoryHeroNoAi.
  ///
  /// In en, this message translates to:
  /// **'What LifeOS remembers.'**
  String get settingsMemoryHeroNoAi;

  /// No description provided for @mentorAnswerNoLink.
  ///
  /// In en, this message translates to:
  /// **'No consistent link between {a} and {b} in your records yet.'**
  String mentorAnswerNoLink(String a, String b);

  /// AI sharing dialog: what the server keeps of a request from a temporary chat (L2-057).
  ///
  /// In en, this message translates to:
  /// **'Temporary chat: the LifeOS server keeps neither this text nor a fingerprint of it. For your daily AI limit it keeps only this request\'s account, id, sign-in session, time, kind, plan, price list, length in tokens, cost and whether it finished.'**
  String get aiShareTemporaryNote;

  /// L2-177: one line naming where shared data really goes; {places} is a list of the places below, joined by '; '.
  ///
  /// In en, this message translates to:
  /// **'Where it goes: {places}.'**
  String dataGoesTo(String places);

  /// L2-177: place: data stays on this phone.
  ///
  /// In en, this message translates to:
  /// **'this phone'**
  String get dataPlaceThisPhone;

  /// L2-177: place: the LifeOS server, the person's own account.
  ///
  /// In en, this message translates to:
  /// **'the LifeOS server (Supabase)'**
  String get dataPlaceLifeosServer;

  /// L2-177: place: the online AI provider; {provider} is its display name.
  ///
  /// In en, this message translates to:
  /// **'{provider}, the online AI provider'**
  String dataPlaceAiProvider(String provider);

  /// L2-177: place: the online AI, only inside a text approved each time.
  ///
  /// In en, this message translates to:
  /// **'through the LifeOS server to the online AI, only in a text you approve each time'**
  String get dataPlaceApprovedAiText;

  /// L2-177: place: the crash report service.
  ///
  /// In en, this message translates to:
  /// **'Sentry, the crash report service'**
  String get dataPlaceCrashService;

  /// L2-177: place: the external AI tool the person connects.
  ///
  /// In en, this message translates to:
  /// **'the external AI tool you connect'**
  String get dataPlaceExternalTool;

  /// L2-177: visible mark on every answer made by the online AI.
  ///
  /// In en, this message translates to:
  /// **'Made by AI'**
  String get aiMadeTag;

  /// L2-177: place: the phone's own speech recognition; it may work online.
  ///
  /// In en, this message translates to:
  /// **'the phone\'s speech recognition service, which may process your voice online'**
  String get dataPlaceSpeechService;

  /// L2-177: place: the online AI provider when no name is known yet (consent card).
  ///
  /// In en, this message translates to:
  /// **'the online AI provider, named before each sending'**
  String get dataPlaceAiProviderUnnamed;

  /// L2-177: MCP connect: external access consent is missing; nothing was sent; points to Permissions.
  ///
  /// In en, this message translates to:
  /// **'External AI access is off, so nothing was sent. Turn it on in Permissions first.'**
  String get mcpConsentNeeded;

  /// No description provided for @aiShareHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'The last {count} messages of this chat (your questions and the AI replies) are also sent as context. LifeOS does not store them on its server.'**
  String aiShareHistoryNote(int count);

  /// No description provided for @aiAnswerConversationOnly.
  ///
  /// In en, this message translates to:
  /// **'Based only on this chat. Your saved records were not shared.'**
  String get aiAnswerConversationOnly;

  /// No description provided for @brainChatNew.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get brainChatNew;

  /// No description provided for @brainChatDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'This chat stays only in this device\'s memory. It is not saved or synced.'**
  String get brainChatDeviceOnly;

  /// No description provided for @xferFeatureName.
  ///
  /// In en, this message translates to:
  /// **'I\'m changing phones'**
  String get xferFeatureName;

  /// No description provided for @xferNewPhoneEntry.
  ///
  /// In en, this message translates to:
  /// **'I have a backup from my old phone'**
  String get xferNewPhoneEntry;

  /// No description provided for @xferSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Move your data to a new phone with an encrypted file'**
  String get xferSettingsSub;

  /// No description provided for @xferExportIntro.
  ///
  /// In en, this message translates to:
  /// **'This creates an encrypted file with your data and a code. Put the file on your new phone and enter the code there. Nothing leaves this phone unless you share the file.'**
  String get xferExportIntro;

  /// No description provided for @xferExportCreate.
  ///
  /// In en, this message translates to:
  /// **'Create transfer file'**
  String get xferExportCreate;

  /// No description provided for @xferExportWorking.
  ///
  /// In en, this message translates to:
  /// **'Preparing your file…'**
  String get xferExportWorking;

  /// No description provided for @xferExportCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your transfer code'**
  String get xferExportCodeTitle;

  /// No description provided for @xferExportCodeNote.
  ///
  /// In en, this message translates to:
  /// **'Write this code down or keep it somewhere safe. The file cannot be opened without it, and the app does not keep it. Do not send the code together with the file.'**
  String get xferExportCodeNote;

  /// No description provided for @xferExportShare.
  ///
  /// In en, this message translates to:
  /// **'Share the file'**
  String get xferExportShare;

  /// No description provided for @xferExportErrKeys.
  ///
  /// In en, this message translates to:
  /// **'The security key on this phone could not be read, so nothing was packed. Nothing was changed. Try again; if it keeps happening, contact {contact}.'**
  String xferExportErrKeys(String contact);

  /// No description provided for @xferExportErrDatabase.
  ///
  /// In en, this message translates to:
  /// **'Your data could not be opened for packing. Nothing was changed. Try again; if it keeps happening, contact {contact}.'**
  String xferExportErrDatabase(String contact);

  /// No description provided for @xferExportErrConsistency.
  ///
  /// In en, this message translates to:
  /// **'A consistent copy of your data could not be made right now. Nothing was changed. Close other apps and try again.'**
  String get xferExportErrConsistency;

  /// No description provided for @xferExportErrVerify.
  ///
  /// In en, this message translates to:
  /// **'The copy could not be verified, so no file was made. Nothing was changed. Try again.'**
  String get xferExportErrVerify;

  /// No description provided for @xferExportErrUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone holds a data file that this version cannot pack safely, so the transfer file was not created: a file with missing data would be worse than none. Your data on this phone is untouched. Please contact {contact} and we will help you move it.'**
  String xferExportErrUnsupported(String contact);

  /// No description provided for @xferExportErrOther.
  ///
  /// In en, this message translates to:
  /// **'The transfer file could not be created. Nothing was changed. Try again; if it keeps happening, contact {contact}.'**
  String xferExportErrOther(String contact);

  /// No description provided for @xferContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get xferContactSupport;

  /// No description provided for @xferRestoreIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the transfer file you made on your old phone and enter its code. This only works on a phone that has no LifeOS data yet.'**
  String get xferRestoreIntro;

  /// No description provided for @xferRestorePickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose transfer file'**
  String get xferRestorePickFile;

  /// No description provided for @xferRestoreFileChosen.
  ///
  /// In en, this message translates to:
  /// **'File: {name}'**
  String xferRestoreFileChosen(String name);

  /// No description provided for @xferRestoreCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer code'**
  String get xferRestoreCodeLabel;

  /// No description provided for @xferRestoreStart.
  ///
  /// In en, this message translates to:
  /// **'Move my data to this phone'**
  String get xferRestoreStart;

  /// No description provided for @xferRestoreWorking.
  ///
  /// In en, this message translates to:
  /// **'Checking the file and moving your data…'**
  String get xferRestoreWorking;

  /// No description provided for @xferRestoreErrCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'That does not look like a transfer code. Check it and try again.'**
  String get xferRestoreErrCodeFormat;

  /// No description provided for @xferRestoreErrWrong.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or the file is damaged. Nothing was changed on this phone. Check the code and the file.'**
  String get xferRestoreErrWrong;

  /// No description provided for @xferRestoreErrNotPackage.
  ///
  /// In en, this message translates to:
  /// **'This is not a LifeOS transfer file. Nothing was changed.'**
  String get xferRestoreErrNotPackage;

  /// No description provided for @xferRestoreErrNewer.
  ///
  /// In en, this message translates to:
  /// **'This file was made by a newer version of LifeOS. Update the app on this phone and try again. Nothing was changed.'**
  String get xferRestoreErrNewer;

  /// No description provided for @xferRestoreErrDamaged.
  ///
  /// In en, this message translates to:
  /// **'The file is incomplete or damaged. Copy it again from the old phone. Nothing was changed.'**
  String get xferRestoreErrDamaged;

  /// No description provided for @xferRestoreErrHasData.
  ///
  /// In en, this message translates to:
  /// **'This phone already holds LifeOS data, so nothing was replaced. Moving data only works onto a phone without data.'**
  String get xferRestoreErrHasData;

  /// No description provided for @xferRestoreErrStorage.
  ///
  /// In en, this message translates to:
  /// **'The phone\'s secure storage could not be read just now. Nothing was changed. Try again in a moment.'**
  String get xferRestoreErrStorage;

  /// No description provided for @xferRestoreErrPlacement.
  ///
  /// In en, this message translates to:
  /// **'Moving your data was interrupted. Your files are kept safe. Close LifeOS completely and open it again; it will continue.'**
  String get xferRestoreErrPlacement;

  /// No description provided for @xferRestoreErrPending.
  ///
  /// In en, this message translates to:
  /// **'A move is already in progress. Close LifeOS completely and open it again to continue it.'**
  String get xferRestoreErrPending;

  /// No description provided for @xferRestoreErrOther.
  ///
  /// In en, this message translates to:
  /// **'Your data could not be moved. Nothing was deleted. Try again; if it keeps happening, contact {contact}.'**
  String xferRestoreErrOther(String contact);

  /// No description provided for @xferRestoreDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data is on this phone'**
  String get xferRestoreDoneTitle;

  /// No description provided for @xferRestoreDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Close LifeOS completely and open it again to continue.'**
  String get xferRestoreDoneBody;

  /// No description provided for @xferRestoreAsideNote.
  ///
  /// In en, this message translates to:
  /// **'Files on this phone that could not be read were kept aside, not deleted.'**
  String get xferRestoreAsideNote;

  /// No description provided for @xferResumeFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The move was interrupted'**
  String get xferResumeFailedTitle;

  /// No description provided for @xferResumeFailedBody.
  ///
  /// In en, this message translates to:
  /// **'LifeOS could not finish moving your data. Nothing was deleted. You can try again, or give up this move and open the app normally.'**
  String get xferResumeFailedBody;

  /// No description provided for @xferResumeAbandon.
  ///
  /// In en, this message translates to:
  /// **'Give up this move'**
  String get xferResumeAbandon;

  /// No description provided for @xferLegacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Old unencrypted backups'**
  String get xferLegacyTitle;

  /// No description provided for @xferLegacyBody.
  ///
  /// In en, this message translates to:
  /// **'Old backup files from earlier versions: {count}. They are stored on this phone without encryption and contain entries as plain text.'**
  String xferLegacyBody(int count);

  /// No description provided for @todayPriorityTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get todayPriorityTitle;

  /// No description provided for @todayPriorityWhyNow.
  ///
  /// In en, this message translates to:
  /// **'Why now'**
  String get todayPriorityWhyNow;

  /// No description provided for @todayPriorityReasonOverdue.
  ///
  /// In en, this message translates to:
  /// **'{kind}: overdue by {days, plural, one{1 day} other{{days} days}}'**
  String todayPriorityReasonOverdue(String kind, int days);

  /// No description provided for @todayPriorityReasonToday.
  ///
  /// In en, this message translates to:
  /// **'{kind}: today'**
  String todayPriorityReasonToday(String kind);

  /// No description provided for @todayPriorityReasonTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{kind}: tomorrow'**
  String todayPriorityReasonTomorrow(String kind);

  /// No description provided for @todayPriorityReasonInDays.
  ///
  /// In en, this message translates to:
  /// **'{kind}: in {days, plural, one{1 day} other{{days} days}}'**
  String todayPriorityReasonInDays(String kind, int days);

  /// No description provided for @todayPriorityWarrantyToday.
  ///
  /// In en, this message translates to:
  /// **'Warranty ends today'**
  String get todayPriorityWarrantyToday;

  /// No description provided for @todayPriorityWarrantyTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Warranty ends tomorrow'**
  String get todayPriorityWarrantyTomorrow;

  /// No description provided for @todayPriorityWarrantyInDays.
  ///
  /// In en, this message translates to:
  /// **'Warranty ends in {days, plural, one{1 day} other{{days} days}}'**
  String todayPriorityWarrantyInDays(int days);

  /// No description provided for @todayPrioritySheetRaw.
  ///
  /// In en, this message translates to:
  /// **'What you wrote'**
  String get todayPrioritySheetRaw;

  /// No description provided for @todayPrioritySheetType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get todayPrioritySheetType;

  /// No description provided for @todayPrioritySheetDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get todayPrioritySheetDate;

  /// No description provided for @todayPrioritySheetSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get todayPrioritySheetSource;

  /// No description provided for @todayPrioritySheetConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed on'**
  String get todayPrioritySheetConfirmed;

  /// No description provided for @todayPrioritySourceUserManual.
  ///
  /// In en, this message translates to:
  /// **'Typed by you'**
  String get todayPrioritySourceUserManual;

  /// No description provided for @todayPrioritySourceImportCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV import'**
  String get todayPrioritySourceImportCsv;

  /// No description provided for @todayPrioritySourceHealthkit.
  ///
  /// In en, this message translates to:
  /// **'Health data'**
  String get todayPrioritySourceHealthkit;

  /// No description provided for @todayPrioritySourceCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get todayPrioritySourceCalendar;

  /// No description provided for @todayPrioritySourcePhotoOcr.
  ///
  /// In en, this message translates to:
  /// **'Photo scan'**
  String get todayPrioritySourcePhotoOcr;

  /// No description provided for @todayPrioritySourceParsedAi.
  ///
  /// In en, this message translates to:
  /// **'Read from your text'**
  String get todayPrioritySourceParsedAi;

  /// No description provided for @xferLegacyHint.
  ///
  /// In en, this message translates to:
  /// **'Want to keep a copy? First create an encrypted file with “{feature}”.'**
  String xferLegacyHint(String feature);

  /// No description provided for @xferLegacyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete them'**
  String get xferLegacyDelete;

  /// No description provided for @xferLegacyKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep for now'**
  String get xferLegacyKeep;

  /// No description provided for @xferLegacyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the old backup files?'**
  String get xferLegacyConfirmTitle;

  /// No description provided for @xferLegacyConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They will be deleted from this phone and cannot be brought back.'**
  String get xferLegacyConfirmBody;

  /// No description provided for @xferLegacyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Old backup files deleted.'**
  String get xferLegacyDeleted;

  /// No description provided for @xferLegacyShared.
  ///
  /// In en, this message translates to:
  /// **'These files may also hold entries of other people who used the app on this phone.'**
  String get xferLegacyShared;

  /// No description provided for @xferLegacyOnlyCopy.
  ///
  /// In en, this message translates to:
  /// **'One of these files may hold entries that are not in the app. If you delete it, those entries are gone for good.'**
  String get xferLegacyOnlyCopy;

  /// No description provided for @xferLegacyReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get xferLegacyReview;

  /// No description provided for @xferLegacyDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'The old backup files could not be deleted. Please try again.'**
  String get xferLegacyDeleteFailed;

  /// No description provided for @xferDeviceBackupNotice.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s own backup (iCloud or Google) does not include your LifeOS data. Before you change phones, make a transfer file here. Gratitude journal lines are not in that file yet.'**
  String get xferDeviceBackupNotice;

  /// No description provided for @xferBackupNotice.
  ///
  /// In en, this message translates to:
  /// **'New plain-text backups are no longer created. To back up or move your data, use “{feature}” in Settings.'**
  String xferBackupNotice(String feature);

  /// No description provided for @memoryAskEntry.
  ///
  /// In en, this message translates to:
  /// **'Ask my records'**
  String get memoryAskEntry;

  /// No description provided for @memoryAskHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Which bills were due last month?'**
  String get memoryAskHint;

  /// No description provided for @memoryAskSend.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get memoryAskSend;

  /// No description provided for @memoryNotUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t understand that. You can ask things like:'**
  String get memoryNotUnderstood;

  /// No description provided for @memoryExampleBill.
  ///
  /// In en, this message translates to:
  /// **'Which bills were due last month?'**
  String get memoryExampleBill;

  /// No description provided for @memoryExampleWarranty.
  ///
  /// In en, this message translates to:
  /// **'Do I have a warranty ending soon?'**
  String get memoryExampleWarranty;

  /// No description provided for @memoryExampleAppointment.
  ///
  /// In en, this message translates to:
  /// **'Any appointments this week?'**
  String get memoryExampleAppointment;

  /// No description provided for @memoryUnreadable.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t read your records right now, so I can\'t answer. Try again later.'**
  String get memoryUnreadable;

  /// No description provided for @memoryUnsupported.
  ///
  /// In en, this message translates to:
  /// **'I can\'t answer that from your records yet. Spending, income, totals and health records aren\'t included.'**
  String get memoryUnsupported;

  /// No description provided for @memoryTopicBill.
  ///
  /// In en, this message translates to:
  /// **'bill'**
  String get memoryTopicBill;

  /// No description provided for @memoryTopicAppointment.
  ///
  /// In en, this message translates to:
  /// **'appointment'**
  String get memoryTopicAppointment;

  /// No description provided for @memoryTopicWarranty.
  ///
  /// In en, this message translates to:
  /// **'warranty'**
  String get memoryTopicWarranty;

  /// No description provided for @memoryPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get memoryPeriodAll;

  /// No description provided for @memoryPeriodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get memoryPeriodToday;

  /// No description provided for @memoryPeriodTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get memoryPeriodTomorrow;

  /// No description provided for @memoryPeriodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get memoryPeriodThisWeek;

  /// No description provided for @memoryPeriodLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get memoryPeriodLastWeek;

  /// No description provided for @memoryPeriodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get memoryPeriodThisMonth;

  /// No description provided for @memoryPeriodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get memoryPeriodLastMonth;

  /// No description provided for @memoryPeriodUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming (today through 30 days ahead)'**
  String get memoryPeriodUpcoming;

  /// No description provided for @memoryPeriodNextDays.
  ///
  /// In en, this message translates to:
  /// **'Next {days, plural, one{1 day} other{{days} days}}'**
  String memoryPeriodNextDays(int days);

  /// No description provided for @memoryPeriodLastDays.
  ///
  /// In en, this message translates to:
  /// **'Last {days, plural, one{1 day} other{{days} days}}'**
  String memoryPeriodLastDays(int days);

  /// No description provided for @memoryPeriodLine.
  ///
  /// In en, this message translates to:
  /// **'Period: {period}'**
  String memoryPeriodLine(String period);

  /// No description provided for @memoryHeadlineFound.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 {topic} record} other{{n} {topic} records}}'**
  String memoryHeadlineFound(int n, String topic);

  /// No description provided for @memoryAnswerYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get memoryAnswerYes;

  /// No description provided for @memoryNoneInRange.
  ///
  /// In en, this message translates to:
  /// **'You have no confirmed {topic} records in this period.'**
  String memoryNoneInRange(String topic);

  /// No description provided for @memoryNoRecords.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t confirmed any {topic} records yet, so I don\'t know.'**
  String memoryNoRecords(String topic);

  /// No description provided for @memoryLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get memoryLimitsTitle;

  /// No description provided for @memoryLimitOnlyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Only records you confirmed are counted.'**
  String get memoryLimitOnlyConfirmed;

  /// No description provided for @memoryLimitBillNoPayment.
  ///
  /// In en, this message translates to:
  /// **'Bills don\'t store payment status, so I can\'t tell which ones were paid.'**
  String get memoryLimitBillNoPayment;

  /// No description provided for @memoryLimitWarrantyEnd.
  ///
  /// In en, this message translates to:
  /// **'A warranty\'s saved date is treated as its end date.'**
  String get memoryLimitWarrantyEnd;

  /// No description provided for @memorySourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Source records'**
  String get memorySourcesTitle;

  /// No description provided for @memoryItemAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get memoryItemAmount;

  /// No description provided for @settingsStreakShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Show streaks'**
  String get settingsStreakShowTitle;

  /// No description provided for @settingsStreakShowSub.
  ///
  /// In en, this message translates to:
  /// **'Off by default. A single missed day does not break a streak.'**
  String get settingsStreakShowSub;

  /// No description provided for @settingsStreakPauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause streaks'**
  String get settingsStreakPauseTitle;

  /// No description provided for @settingsStreakPauseSub.
  ///
  /// In en, this message translates to:
  /// **'Paused days neither break nor count toward your streak. Turn off to resume.'**
  String get settingsStreakPauseSub;

  /// No description provided for @todayFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Today focus areas'**
  String get todayFocusTitle;

  /// No description provided for @todayFocusSub.
  ///
  /// In en, this message translates to:
  /// **'Choose what Today puts first'**
  String get todayFocusSub;

  /// No description provided for @todayFocusIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick what you want Today to put first. Leave it empty and Today keeps its general order.'**
  String get todayFocusIntro;

  /// No description provided for @todayFocusAreaBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get todayFocusAreaBills;

  /// No description provided for @todayFocusAreaAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get todayFocusAreaAppointments;

  /// No description provided for @todayFocusAreaWarranties.
  ///
  /// In en, this message translates to:
  /// **'Warranties'**
  String get todayFocusAreaWarranties;

  /// No description provided for @todayFocusGeneralHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected: Today uses the general order.'**
  String get todayFocusGeneralHint;

  /// No description provided for @todayFocusSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get todayFocusSave;

  /// No description provided for @todayFocusSaved.
  ///
  /// In en, this message translates to:
  /// **'Focus areas saved'**
  String get todayFocusSaved;

  /// No description provided for @todayFocusOnbTitle.
  ///
  /// In en, this message translates to:
  /// **'What should Today put first? (optional)'**
  String get todayFocusOnbTitle;

  /// No description provided for @nehirAxisPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get nehirAxisPast;

  /// No description provided for @nehirAxisNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get nehirAxisNow;

  /// No description provided for @nehirAxisFuture.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get nehirAxisFuture;

  /// No description provided for @nehirAxisDayEnd.
  ///
  /// In en, this message translates to:
  /// **'End of day'**
  String get nehirAxisDayEnd;

  /// No description provided for @nehirAxisTimed.
  ///
  /// In en, this message translates to:
  /// **'Timed'**
  String get nehirAxisTimed;

  /// No description provided for @nehirTomorrowRows.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow · {n} items'**
  String nehirTomorrowRows(int n);

  /// No description provided for @nehirTomorrowNone.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow · nothing planned'**
  String get nehirTomorrowNone;

  /// No description provided for @nehirEmptyPlan.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned today.'**
  String get nehirEmptyPlan;

  /// No description provided for @nehirSaySomething.
  ///
  /// In en, this message translates to:
  /// **'You can say:'**
  String get nehirSaySomething;

  /// No description provided for @nehirExample1.
  ///
  /// In en, this message translates to:
  /// **'I have a doctor appointment tomorrow'**
  String get nehirExample1;

  /// No description provided for @nehirExample2.
  ///
  /// In en, this message translates to:
  /// **'My bills in the next 14 days?'**
  String get nehirExample2;

  /// No description provided for @nehirExample3.
  ///
  /// In en, this message translates to:
  /// **'Any device with a warranty ending soon?'**
  String get nehirExample3;

  /// No description provided for @nehirMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get nehirMood;

  /// No description provided for @nehirJournalHint.
  ///
  /// In en, this message translates to:
  /// **'Journal… what is on your mind?'**
  String get nehirJournalHint;

  /// No description provided for @nehirJournalSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get nehirJournalSave;

  /// No description provided for @nehirJournalSaved.
  ///
  /// In en, this message translates to:
  /// **'Journal saved'**
  String get nehirJournalSaved;

  /// No description provided for @nehirJournalReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Journal can only be written today; this day is view-only.'**
  String get nehirJournalReadOnly;

  /// No description provided for @nehirJournalNone.
  ///
  /// In en, this message translates to:
  /// **'No journal for this day.'**
  String get nehirJournalNone;

  /// No description provided for @nehirMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get nehirMore;

  /// No description provided for @nehirArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive — past days'**
  String get nehirArchive;

  /// No description provided for @nehirPrograms.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get nehirPrograms;

  /// No description provided for @nehirAiJournal.
  ///
  /// In en, this message translates to:
  /// **'AI journal'**
  String get nehirAiJournal;

  /// No description provided for @nehirZReport.
  ///
  /// In en, this message translates to:
  /// **'Z-report'**
  String get nehirZReport;

  /// No description provided for @nehirQuickTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get nehirQuickTooltip;

  /// No description provided for @nehirQuickTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get nehirQuickTitle;

  /// No description provided for @nehirQuickNote.
  ///
  /// In en, this message translates to:
  /// **'Manual entry. Main way: Tell or ask.'**
  String get nehirQuickNote;

  /// No description provided for @nehirSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Day summary'**
  String get nehirSummaryTitle;

  /// No description provided for @nehirSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded for this day.'**
  String get nehirSummaryNone;

  /// No description provided for @nehirSummaryRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines: {done} of {total} done'**
  String nehirSummaryRoutines(int done, int total);

  /// No description provided for @nehirSummaryRecords.
  ///
  /// In en, this message translates to:
  /// **'Confirmed records: {n}'**
  String nehirSummaryRecords(int n);

  /// No description provided for @nehirSummaryWater.
  ///
  /// In en, this message translates to:
  /// **'Water: {ml} ml'**
  String nehirSummaryWater(int ml);

  /// No description provided for @nehirWaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get nehirWaterTitle;

  /// No description provided for @nehirWaterAdd250.
  ///
  /// In en, this message translates to:
  /// **'+250 ml'**
  String get nehirWaterAdd250;

  /// No description provided for @nehirWaterAdd500.
  ///
  /// In en, this message translates to:
  /// **'+500 ml'**
  String get nehirWaterAdd500;

  /// No description provided for @nehirWaterTodayOnly.
  ///
  /// In en, this message translates to:
  /// **'Water can only be added today.'**
  String get nehirWaterTodayOnly;

  /// No description provided for @nehirJumpTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get nehirJumpTomorrow;

  /// No description provided for @nehirJumpNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nehirJumpNextWeek;

  /// No description provided for @nehirJumpNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nehirJumpNextMonth;

  /// No description provided for @nehirJumpClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get nehirJumpClose;

  /// No description provided for @nehirPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get nehirPrevMonth;

  /// No description provided for @nehirNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nehirNextMonth;

  /// No description provided for @nehirPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get nehirPrevWeek;

  /// No description provided for @nehirNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nehirNextWeek;

  /// No description provided for @nehirWeeklySummary.
  ///
  /// In en, this message translates to:
  /// **'Weekly summary'**
  String get nehirWeeklySummary;

  /// No description provided for @nehirMonthlyDigest.
  ///
  /// In en, this message translates to:
  /// **'Monthly digest'**
  String get nehirMonthlyDigest;

  /// No description provided for @nehirCellToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get nehirCellToday;

  /// No description provided for @nehirAmendKeepsOld.
  ///
  /// In en, this message translates to:
  /// **'The old value stays in the edit history.'**
  String get nehirAmendKeepsOld;

  /// No description provided for @nehirAmendSaved.
  ///
  /// In en, this message translates to:
  /// **'Correction saved; the old value is in the history.'**
  String get nehirAmendSaved;

  /// No description provided for @nehirAmendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the correction; the record is unchanged.'**
  String get nehirAmendFailed;

  /// No description provided for @nehirAmendNotForKind.
  ///
  /// In en, this message translates to:
  /// **'Measurement and finance records are also written to other screens, so they can\'t be corrected here; edit them on the matching screen.'**
  String get nehirAmendNotForKind;

  /// No description provided for @nehirAmendFuture.
  ///
  /// In en, this message translates to:
  /// **'A completed record (receipt) can\'t be moved to a future date.'**
  String get nehirAmendFuture;

  /// No description provided for @nehirAreaFinanceToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction today} other{{count} transactions today}}'**
  String nehirAreaFinanceToday(int count);

  /// No description provided for @nehirAreaHealthToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 health record today} other{{count} health records today}}'**
  String nehirAreaHealthToday(int count);

  /// No description provided for @nehirAreaLifeRoutines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active routine} other{{count} active routines}}'**
  String nehirAreaLifeRoutines(int count);

  /// No description provided for @nehirAreasNote.
  ///
  /// In en, this message translates to:
  /// **'Opens the existing area screen; your records stay where they are.'**
  String get nehirAreasNote;

  /// No description provided for @importPdfFormatNote.
  ///
  /// In en, this message translates to:
  /// **'PDF statements with selectable text are read on your device too; scanned PDFs are not supported.'**
  String get importPdfFormatNote;

  /// No description provided for @importPdfNoText.
  ///
  /// In en, this message translates to:
  /// **'No text found in this PDF. It may be a scan, and LifeOS does not do OCR.'**
  String get importPdfNoText;

  /// No description provided for @importPdfNoRows.
  ///
  /// In en, this message translates to:
  /// **'No lines with a date and an amount were found in this PDF.'**
  String get importPdfNoRows;

  /// No description provided for @importPdfEncrypted.
  ///
  /// In en, this message translates to:
  /// **'This PDF is password-protected or encrypted; remove the protection and try again.'**
  String get importPdfEncrypted;

  /// No description provided for @importPdfUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This PDF could not be read; the file may be damaged.'**
  String get importPdfUnreadable;

  /// No description provided for @importPdfTooManyPages.
  ///
  /// In en, this message translates to:
  /// **'This PDF has more than {max} pages; split it and try again.'**
  String importPdfTooManyPages(int max);

  /// No description provided for @nehirChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get nehirChangesTitle;

  /// No description provided for @nehirChangesPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Time range'**
  String get nehirChangesPeriodLabel;

  /// No description provided for @nehirChangesPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get nehirChangesPeriodWeek;

  /// No description provided for @nehirChangesPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get nehirChangesPeriodMonth;

  /// No description provided for @nehirChangesRecordDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day with records in this range} other{{count} days with records in this range}}'**
  String nehirChangesRecordDays(int count);

  /// No description provided for @nehirChangesSourceRecords.
  ///
  /// In en, this message translates to:
  /// **'Source: measurement records'**
  String get nehirChangesSourceRecords;

  /// No description provided for @nehirChangesSourcePairDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Source: 1 shared day} other{Source: {count} shared days}}'**
  String nehirChangesSourcePairDays(int count);

  /// No description provided for @nehirChangesConfCounted.
  ///
  /// In en, this message translates to:
  /// **'Confidence: counted from records'**
  String get nehirChangesConfCounted;

  /// No description provided for @nehirChangesConfStrong.
  ///
  /// In en, this message translates to:
  /// **'Confidence: high'**
  String get nehirChangesConfStrong;

  /// No description provided for @nehirChangesConfCandidate.
  ///
  /// In en, this message translates to:
  /// **'Confidence: candidate'**
  String get nehirChangesConfCandidate;

  /// No description provided for @nehirChangesRelationLabel.
  ///
  /// In en, this message translates to:
  /// **'Possible relation (not causal)'**
  String get nehirChangesRelationLabel;

  /// No description provided for @nehirChangesNoDiff.
  ///
  /// In en, this message translates to:
  /// **'Comparison with the previous range is not available yet; only what can be counted from records is shown here.'**
  String get nehirChangesNoDiff;

  /// No description provided for @nehirChangesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records to show in this range. They appear here as you add records.'**
  String get nehirChangesEmpty;

  /// No description provided for @nehirChangesMismatchLabel.
  ///
  /// In en, this message translates to:
  /// **'Inconsistency'**
  String get nehirChangesMismatchLabel;

  /// Link line on screens that hands the user to the chat to add a record.
  ///
  /// In en, this message translates to:
  /// **'Add in chat'**
  String get lifeStringsChatAdd;

  /// Link line that hands the user to the chat to reply.
  ///
  /// In en, this message translates to:
  /// **'Reply in chat'**
  String get lifeStringsChatReply;

  /// Link line that hands the user to the chat to correct a record.
  ///
  /// In en, this message translates to:
  /// **'Fix in chat'**
  String get lifeStringsChatFix;

  /// Link line that hands the user to the chat to ask a question.
  ///
  /// In en, this message translates to:
  /// **'Ask in chat'**
  String get lifeStringsChatAsk;

  /// Trust note shown under health content.
  ///
  /// In en, this message translates to:
  /// **'This is not medical advice.'**
  String get lifeStringsNotMedical;

  /// Trust note shown under finance content.
  ///
  /// In en, this message translates to:
  /// **'This is not investment advice.'**
  String get lifeStringsNotInvestment;

  /// Trust note under pattern insights.
  ///
  /// In en, this message translates to:
  /// **'Patterns are correlations, not causes. Not a diagnosis or advice, just a signal worth watching.'**
  String get lifeStringsCorrelationNote;

  /// Title of the Today screen.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get lifeStringsToday;

  /// Label above the goals of the day.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goals'**
  String get lifeStringsGoalsLabel;

  /// Search button label on the Today screen.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get lifeStringsSearch;

  /// Task completion progress; pct is a whole percentage.
  ///
  /// In en, this message translates to:
  /// **'Tasks done {pct}%'**
  String lifeStringsTasksProgress(int pct);

  /// Name of the daily tasks metric.
  ///
  /// In en, this message translates to:
  /// **'Daily tasks'**
  String get lifeStringsTasksName;

  /// Name of the water metric.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get lifeStringsWaterName;

  /// Name of the calories consumed metric.
  ///
  /// In en, this message translates to:
  /// **'Calories in'**
  String get lifeStringsCaloriesIn;

  /// Tasks completed out of total.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} tasks'**
  String lifeStringsTasksValue(int done, int total);

  /// Section title for routines on the Today screen.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get lifeStringsRoutines;

  /// Routines completed out of total.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} done'**
  String lifeStringsRoutinesDone(int done, int total);

  /// Empty state for routines.
  ///
  /// In en, this message translates to:
  /// **'No routines yet.'**
  String get lifeStringsRoutinesEmpty;

  /// Section title for today's tasks.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks'**
  String get lifeStringsTasksTitle;

  /// Title of the Discover screen.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get lifeStringsDiscover;

  /// Number of areas; languages with plural rules may use ICU plural.
  ///
  /// In en, this message translates to:
  /// **'{n} areas'**
  String lifeStringsAreaCount(int n);

  /// Title of the Insights screen.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get lifeStringsInsights;

  /// Tag on a pattern card.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get lifeStringsPatternsTag;

  /// Tag on an insight card.
  ///
  /// In en, this message translates to:
  /// **'Insight'**
  String get lifeStringsInsightTag;

  /// Tag on a suggestion card.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get lifeStringsSuggestionTag;

  /// Life hub: label of the sections list.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get yasamStringsSections;

  /// Life hub: accessibility label of today's alignment bar.
  ///
  /// In en, this message translates to:
  /// **'Today\'s alignment'**
  String get yasamStringsAlignmentBarLabel;

  /// Goal setting screen: title saying goals are no longer set on this screen.
  ///
  /// In en, this message translates to:
  /// **'Goal setting has left the screen'**
  String get yasamStringsGoalIntroTitle;

  /// Goal setting screen: explains that chat goal setting is not available yet.
  ///
  /// In en, this message translates to:
  /// **'Setting goals by chat is coming soon. For now this screen shows your saved goals.'**
  String get yasamStringsGoalIntroBody;

  /// Goal setting screen: safety note. Keep the helpline and emergency guidance when translating.
  ///
  /// In en, this message translates to:
  /// **'Setting a goal is not a medical or psychological assessment. If you are thinking of harming yourself, chat points you to a helpline; in an emergency call your local emergency number.'**
  String get yasamStringsGoalSafetyNote;

  /// Goal setting screen: saved goals section label.
  ///
  /// In en, this message translates to:
  /// **'Saved goals'**
  String get yasamStringsGoalsSaved;

  /// Goal setting screen: shown when no goal is saved.
  ///
  /// In en, this message translates to:
  /// **'No saved goals yet.'**
  String get yasamStringsGoalsNoneSaved;

  /// Title of the habits screen.
  ///
  /// In en, this message translates to:
  /// **'Your habits'**
  String get yasamStringsHabitsTitle;

  /// Habits screen: shown when there are no habits.
  ///
  /// In en, this message translates to:
  /// **'No habits yet.'**
  String get yasamStringsHabitsEmpty;

  /// Habits screen: short streak length in days.
  ///
  /// In en, this message translates to:
  /// **'{n} d'**
  String yasamStringsStreakDays(int n);

  /// Habits screen: state of a habit done today.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get yasamStringsHabitDoneToday;

  /// Habits screen: state of a habit not done yet today.
  ///
  /// In en, this message translates to:
  /// **'Not yet today'**
  String get yasamStringsHabitNotYet;

  /// Quarterly plan: current week out of 12.
  ///
  /// In en, this message translates to:
  /// **'Week {w} / 12'**
  String yasamStringsWeekOf(int w);

  /// Quarterly plan: goals section label.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get yasamStringsQpGoals;

  /// Quarterly plan: shown when the quarter has no plan.
  ///
  /// In en, this message translates to:
  /// **'There is no plan for this quarter.'**
  String get yasamStringsQpEmptyBody;

  /// Quarterly plan: milestones section label.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get yasamStringsQpTimeline;

  /// Quarterly plan: shown when there are no milestones.
  ///
  /// In en, this message translates to:
  /// **'No milestones yet.'**
  String get yasamStringsQpNoMilestones;

  /// Title of the Me hub (settings root) screen.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get benStringsSettingsTitle;

  /// Accessibility label of the button that forgets one remembered fact.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get benStringsForget;

  /// Accessibility label of the button that adds a remembered fact.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get benStringsAddFact;

  /// Marker on the selected mentor persona.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get benStringsSelected;

  /// Accessibility label of the profile summary card.
  ///
  /// In en, this message translates to:
  /// **'Profile summary'**
  String get benStringsProfileSummaryLabel;

  /// Profile save button label while saving.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get benStringsSaving;

  /// Screen reader state of the selected subscription plan card (lower case).
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get benStringsPlanSelected;

  /// Screen reader state of an unselected subscription plan card (lower case).
  ///
  /// In en, this message translates to:
  /// **'not selected'**
  String get benStringsPlanNotSelected;

  /// Backup screen: label of the last backup time.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get benStringsLastBackup;

  /// Backup screen: shown when no backup exists.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get benStringsNoBackupYet;

  /// Backup screen: where the backup is stored.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get benStringsOnThisDevice;

  /// Export screen: range option of the last 7 days.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get benStringsDays7;

  /// Export screen: range option of the last 30 days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get benStringsDays30;

  /// Archive screen: section label (shown upper case).
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get benStringsArchivedSection;

  /// Diagnostics screen: section label (shown upper case).
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get benStringsSupportSection;

  /// Diagnostics screen: section label (shown upper case).
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get benStringsExportSection;

  /// App logs screen: log level section label (shown upper case).
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get benStringsLogsLevelSection;

  /// App logs screen: actions section label (shown upper case).
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get benStringsLogsActionsSection;

  /// App logs screen: log entries section label (shown upper case).
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get benStringsLogsEntriesSection;

  /// Title of the gratitude journal screen.
  ///
  /// In en, this message translates to:
  /// **'Gratitude journal'**
  String get yasamStringsGratitudeScreenTitle;

  /// Gratitude journal: label of the last-week strip.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get yasamStringsGratitudeWeekLabel;

  /// Gratitude journal: number of notes (no plural form, as before).
  ///
  /// In en, this message translates to:
  /// **'{n} notes'**
  String yasamStringsGratitudeNoteCount(int n);

  /// Gratitude journal: day label for yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yasamStringsGratitudeYesterday;

  /// Gratitude journal: shown when there are no notes.
  ///
  /// In en, this message translates to:
  /// **'No gratitude notes yet.'**
  String get yasamStringsGratitudeEmpty;

  /// Title of the meditation screen.
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get yasamStringsMeditationScreenTitle;

  /// Title of the breathing screen.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get yasamStringsBreathingScreenTitle;

  /// Title of the lifestyle activities screen.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle activities'**
  String get yasamStringsLifestyleActivitiesTitle;

  /// Lifestyle activity status: not started.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get yasamStringsStatusTodo;

  /// Lifestyle activity status: in progress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get yasamStringsStatusInProgress;

  /// Lifestyle activity status: completed.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get yasamStringsStatusCompleted;

  /// Lifestyle activity status: dropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get yasamStringsStatusDropped;

  /// Lifestyle journal: shown when today has no entry.
  ///
  /// In en, this message translates to:
  /// **'No entry for today.'**
  String get yasamStringsJournalNoEntry;

  /// Lifestyle journal: section of recent entries.
  ///
  /// In en, this message translates to:
  /// **'Recent entries'**
  String get yasamStringsJournalRecent;

  /// Lifestyle journal field: caffeine in cups.
  ///
  /// In en, this message translates to:
  /// **'Caffeine (cups)'**
  String get yasamStringsJournalCaffeine;

  /// Lifestyle journal field: alcohol in units.
  ///
  /// In en, this message translates to:
  /// **'Alcohol (units)'**
  String get yasamStringsJournalAlcohol;

  /// Lifestyle journal field: screen time.
  ///
  /// In en, this message translates to:
  /// **'Screen time'**
  String get yasamStringsJournalScreen;

  /// Lifestyle journal field: time spent outdoors.
  ///
  /// In en, this message translates to:
  /// **'Time outdoors'**
  String get yasamStringsJournalOutdoor;

  /// Lifestyle journal field: social contacts.
  ///
  /// In en, this message translates to:
  /// **'Social contacts'**
  String get yasamStringsJournalSocial;

  /// Lifestyle journal field: stress level.
  ///
  /// In en, this message translates to:
  /// **'Stress level'**
  String get yasamStringsJournalStress;

  /// Lifestyle journal field: free note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get yasamStringsJournalNotes;

  /// Short duration under one hour.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String yasamStringsMinutesShort(int m);

  /// Short duration in hours and remaining minutes.
  ///
  /// In en, this message translates to:
  /// **'{h}h {r} min'**
  String yasamStringsHoursMinutesShort(int h, int r);

  /// Short duration in whole hours.
  ///
  /// In en, this message translates to:
  /// **'{h}h'**
  String yasamStringsHoursShort(int h);

  /// Title of the character screen.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get yasamStringsCharacterScreenTitle;

  /// Title of the vision screen.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get yasamStringsVisionScreenTitle;

  /// Vision screen: shown when no vision is written for the horizon.
  ///
  /// In en, this message translates to:
  /// **'No vision written yet.'**
  String get yasamStringsVisionEmpty;

  /// Vision life area: health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get yasamStringsAreaHealth;

  /// Vision life area: money.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get yasamStringsAreaWealth;

  /// Vision life area: relationships.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get yasamStringsAreaRelationships;

  /// Vision life area: personal growth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get yasamStringsAreaGrowth;

  /// Vision life area: contribution.
  ///
  /// In en, this message translates to:
  /// **'Contribution'**
  String get yasamStringsAreaContribution;

  /// Vision life area: lifestyle.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle'**
  String get yasamStringsAreaLifestyle;

  /// Title of the project detail screen.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get yasamStringsProjectScreenTitle;

  /// Project detail: shown when the project has no steps.
  ///
  /// In en, this message translates to:
  /// **'No steps yet.'**
  String get yasamStringsProjectNoSteps;

  /// Project detail: steps section label.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get yasamStringsProjectSteps;

  /// Title of the freedom calculator screen.
  ///
  /// In en, this message translates to:
  /// **'Freedom calculator'**
  String get yasamStringsFreedomScreenTitle;

  /// Template library: note that applying templates by chat is not available yet.
  ///
  /// In en, this message translates to:
  /// **'Applying a template by chat is coming soon.'**
  String get yasamStringsTemplatesChatHint;

  /// No description provided for @financeForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Next 30/90 days'**
  String get financeForecastTitle;

  /// No description provided for @financeForecastRowSub.
  ///
  /// In en, this message translates to:
  /// **'Estimate from your records'**
  String get financeForecastRowSub;

  /// No description provided for @financeForecastRange30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get financeForecastRange30;

  /// No description provided for @financeForecastRange90.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get financeForecastRange90;

  /// No description provided for @financeForecastLoad.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions and bills'**
  String get financeForecastLoad;

  /// No description provided for @financeForecastIncome.
  ///
  /// In en, this message translates to:
  /// **'Expected income'**
  String get financeForecastIncome;

  /// No description provided for @financeForecastVar.
  ///
  /// In en, this message translates to:
  /// **'Estimated everyday spending'**
  String get financeForecastVar;

  /// No description provided for @financeForecastNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get financeForecastNet;

  /// No description provided for @financeForecastSkipped.
  ///
  /// In en, this message translates to:
  /// **'Left out of the estimate: {count} (no usable date or period)'**
  String financeForecastSkipped(int count);

  /// No description provided for @financeForecastEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to estimate yet'**
  String get financeForecastEmptyTitle;

  /// No description provided for @financeForecastEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add subscriptions or income with a due date, plus a few days of spending, and an estimate appears here.'**
  String get financeForecastEmptyBody;

  /// No description provided for @financeForecastDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate, not a certainty. It is based on your saved records and past spending.'**
  String get financeForecastDisclaimer;

  /// No description provided for @financeForecastError.
  ///
  /// In en, this message translates to:
  /// **'The estimate could not be loaded.'**
  String get financeForecastError;

  /// No description provided for @financeForecastRangeLine.
  ///
  /// In en, this message translates to:
  /// **'Likely range: {low} to {high}'**
  String financeForecastRangeLine(String low, String high);

  /// No description provided for @financeForecastRangeNote.
  ///
  /// In en, this message translates to:
  /// **'A range from your everyday spending over the past 90 days. It is an estimate, so real life may differ.'**
  String get financeForecastRangeNote;

  /// No description provided for @chatClose.
  ///
  /// In en, this message translates to:
  /// **'Close chat'**
  String get chatClose;

  /// No description provided for @chatGuide.
  ///
  /// In en, this message translates to:
  /// **'Write, say or photograph what you did today; LifeOS records it. You can also ask about your records here.'**
  String get chatGuide;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatHint;

  /// No description provided for @chatHintAiOff.
  ///
  /// In en, this message translates to:
  /// **'Write now; processed later'**
  String get chatHintAiOff;

  /// No description provided for @chatAiOffTitle.
  ///
  /// In en, this message translates to:
  /// **'AI is off right now'**
  String get chatAiOffTitle;

  /// No description provided for @chatAiOffBody.
  ///
  /// In en, this message translates to:
  /// **'I saved what you wrote as a note. When AI is on, I will turn it into a record and ask for your approval.'**
  String get chatAiOffBody;

  /// No description provided for @chatPending.
  ///
  /// In en, this message translates to:
  /// **'{n} pending note(s)'**
  String chatPending(int n);

  /// No description provided for @chatPendingReady.
  ///
  /// In en, this message translates to:
  /// **'AI is on. Shall I turn your {n} pending note(s) into records?'**
  String chatPendingReady(int n);

  /// No description provided for @chatProcessNow.
  ///
  /// In en, this message translates to:
  /// **'Process now'**
  String get chatProcessNow;

  /// No description provided for @chatAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get chatAdd;

  /// No description provided for @chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @chatReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get chatReceipt;

  /// No description provided for @chatGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get chatGallery;

  /// No description provided for @chatPhotoReceived.
  ///
  /// In en, this message translates to:
  /// **'Got your photo. Reading records from images is not connected yet; tell me what it shows and I will record it.'**
  String get chatPhotoReceived;

  /// Chat: a photo chosen before the app was cut is no longer there (L2-056).
  ///
  /// In en, this message translates to:
  /// **'A photo you chose before the app closed could not be kept. Choose it again if you still need it.'**
  String get chatPhotoLost;

  /// Chat header: tooltip of the switch that starts a temporary chat (L2-057).
  ///
  /// In en, this message translates to:
  /// **'Start a temporary chat'**
  String get chatTemporaryStart;

  /// Chat header: tooltip of the switch that ends the temporary chat (L2-057).
  ///
  /// In en, this message translates to:
  /// **'End the temporary chat'**
  String get chatTemporaryEnd;

  /// Chat: line under the header while a temporary chat is on (L2-057).
  ///
  /// In en, this message translates to:
  /// **'Temporary chat: when you leave it, nothing of it stays on this phone. What you save yourself stays, without these words.'**
  String get chatTemporaryBanner;

  /// Chat: who receives the words of a temporary chat when online AI is off (L2-057).
  ///
  /// In en, this message translates to:
  /// **'Your words go to no one: they are read on this phone only.'**
  String get chatTemporaryToPhone;

  /// Chat: who receives the words of a temporary chat when online AI is on, and what the server keeps (L2-057).
  ///
  /// In en, this message translates to:
  /// **'Your words go to the online AI only when you agree for each message. The LifeOS server keeps no text and no fingerprint of it; for your daily limit it keeps only each request\'s account, id, sign-in session, time, kind, plan, price list, length in tokens, cost and whether it finished.'**
  String get chatTemporaryToAi;

  /// Chat: a temporary chat does not keep a note for later (L2-057).
  ///
  /// In en, this message translates to:
  /// **'Not kept: a temporary chat keeps nothing for later. Say it again in a normal chat if you want it saved.'**
  String get chatTemporaryNotKept;

  /// No description provided for @chatVoiceStart.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get chatVoiceStart;

  /// No description provided for @chatVoiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get chatVoiceStop;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatCandidates.
  ///
  /// In en, this message translates to:
  /// **'I found {n} record(s). I will save them once you approve:'**
  String chatCandidates(int n);

  /// No description provided for @chatApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get chatApprove;

  /// No description provided for @chatFix.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get chatFix;

  /// No description provided for @chatApplied.
  ///
  /// In en, this message translates to:
  /// **'{n} record(s) saved.'**
  String chatApplied(int n);

  /// No description provided for @chatNothingApplied.
  ///
  /// In en, this message translates to:
  /// **'Nothing could be saved. Your text is kept; you can try again.'**
  String get chatNothingApplied;

  /// No description provided for @chatFixHint.
  ///
  /// In en, this message translates to:
  /// **'Edit the message and send it again.'**
  String get chatFixHint;

  /// No description provided for @chatFixKeptPending.
  ///
  /// In en, this message translates to:
  /// **'The box has text; your pending note was kept.'**
  String get chatFixKeptPending;

  /// No description provided for @chatDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get chatDeleteNote;

  /// No description provided for @chatNoRecords.
  ///
  /// In en, this message translates to:
  /// **'I could not turn that into a record. Could you add a bit more detail?'**
  String get chatNoRecords;

  /// No description provided for @chatThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get chatThinking;

  /// No description provided for @chatUnknownRow.
  ///
  /// In en, this message translates to:
  /// **'Not understood'**
  String get chatUnknownRow;

  /// No description provided for @chatSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'I could not save the note. Your text is kept; try again.'**
  String get chatSaveFailed;

  /// No description provided for @chatTwinSkipped.
  ///
  /// In en, this message translates to:
  /// **'A similar record exists; not added again.'**
  String get chatTwinSkipped;

  /// No description provided for @chatFailedBeforeWrite.
  ///
  /// In en, this message translates to:
  /// **'Could not process it. Nothing was saved.'**
  String get chatFailedBeforeWrite;

  /// No description provided for @chatKindWater.
  ///
  /// In en, this message translates to:
  /// **'water'**
  String get chatKindWater;

  /// No description provided for @chatKindSleep.
  ///
  /// In en, this message translates to:
  /// **'sleep'**
  String get chatKindSleep;

  /// No description provided for @chatKindExpense.
  ///
  /// In en, this message translates to:
  /// **'expense'**
  String get chatKindExpense;

  /// No description provided for @chatKindIncome.
  ///
  /// In en, this message translates to:
  /// **'income'**
  String get chatKindIncome;

  /// No description provided for @chatKindMood.
  ///
  /// In en, this message translates to:
  /// **'mood'**
  String get chatKindMood;

  /// No description provided for @chatKindRecord.
  ///
  /// In en, this message translates to:
  /// **'record'**
  String get chatKindRecord;

  /// No description provided for @chatExampleWater.
  ///
  /// In en, this message translates to:
  /// **'drank 500 ml water'**
  String get chatExampleWater;

  /// No description provided for @chatExampleSleep.
  ///
  /// In en, this message translates to:
  /// **'slept 7 hours'**
  String get chatExampleSleep;

  /// No description provided for @chatExampleExpense.
  ///
  /// In en, this message translates to:
  /// **'\$120 groceries'**
  String get chatExampleExpense;

  /// No description provided for @chatExampleIncome.
  ///
  /// In en, this message translates to:
  /// **'\$3000 salary'**
  String get chatExampleIncome;

  /// No description provided for @chatExampleMood.
  ///
  /// In en, this message translates to:
  /// **'mood 4'**
  String get chatExampleMood;

  /// No description provided for @chatAskAmount.
  ///
  /// In en, this message translates to:
  /// **'I need the exact amount to record this ({names}). No record was saved; could you write it again with the amount? Example: {example}'**
  String chatAskAmount(String names, String example);

  /// No description provided for @chatRawLine.
  ///
  /// In en, this message translates to:
  /// **'You wrote: “{raw}”'**
  String chatRawLine(String raw);

  /// No description provided for @chatHedgeNote.
  ///
  /// In en, this message translates to:
  /// **'The wording looks uncertain (negated, past or future?). Check the raw text and approve only if it is right.'**
  String get chatHedgeNote;

  /// No description provided for @chatLabUnitNote.
  ///
  /// In en, this message translates to:
  /// **' (no unit written; saved as {unit})'**
  String chatLabUnitNote(String unit);

  /// No description provided for @chatLabRow.
  ///
  /// In en, this message translates to:
  /// **'Lab value: {marker} = {value} {unit}{unitNote}'**
  String chatLabRow(String marker, String value, String unit, String unitNote);

  /// No description provided for @chatLabAskNoValue.
  ///
  /// In en, this message translates to:
  /// **'{marker}: no value written'**
  String chatLabAskNoValue(String marker);

  /// No description provided for @chatLabAskAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'{marker}: the number is unclear (decimal separator?)'**
  String chatLabAskAmbiguous(String marker);

  /// No description provided for @chatLabAskUnit.
  ///
  /// In en, this message translates to:
  /// **'{marker}: the unit is not {unit}; I do not convert units'**
  String chatLabAskUnit(String marker, String unit);

  /// No description provided for @chatAskLab.
  ///
  /// In en, this message translates to:
  /// **'A lab record needs a clear value and unit. Nothing was saved. {parts}. Example: hemoglobin 13.5 g/dL'**
  String chatAskLab(String parts);

  /// No description provided for @chatTimingMorning.
  ///
  /// In en, this message translates to:
  /// **'morning'**
  String get chatTimingMorning;

  /// No description provided for @chatTimingNoon.
  ///
  /// In en, this message translates to:
  /// **'noon'**
  String get chatTimingNoon;

  /// No description provided for @chatTimingEvening.
  ///
  /// In en, this message translates to:
  /// **'evening'**
  String get chatTimingEvening;

  /// No description provided for @chatMedKindSupplement.
  ///
  /// In en, this message translates to:
  /// **'Supplement'**
  String get chatMedKindSupplement;

  /// No description provided for @chatMedKindMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get chatMedKindMedication;

  /// No description provided for @chatFreqWeekly.
  ///
  /// In en, this message translates to:
  /// **'weekly'**
  String get chatFreqWeekly;

  /// No description provided for @chatFreqDaily.
  ///
  /// In en, this message translates to:
  /// **'daily'**
  String get chatFreqDaily;

  /// No description provided for @chatMedRow.
  ///
  /// In en, this message translates to:
  /// **'{kind} plan: {name} · {dose} · {freq}{timing} · start: today'**
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  );

  /// No description provided for @chatMedExists.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in your plan; not added again.'**
  String chatMedExists(String name);

  /// No description provided for @chatHabitFreqDaily.
  ///
  /// In en, this message translates to:
  /// **'daily'**
  String get chatHabitFreqDaily;

  /// No description provided for @chatHabitFreqWeekly.
  ///
  /// In en, this message translates to:
  /// **'{n} days a week'**
  String chatHabitFreqWeekly(int n);

  /// No description provided for @chatHabitAddRow.
  ///
  /// In en, this message translates to:
  /// **'New habit: {name} · {freq}'**
  String chatHabitAddRow(String name, String freq);

  /// No description provided for @chatHabitExists.
  ///
  /// In en, this message translates to:
  /// **'The habit {name} already exists; not added again.'**
  String chatHabitExists(String name);

  /// No description provided for @chatHabitDoneRow.
  ///
  /// In en, this message translates to:
  /// **'Habit done: {name}'**
  String chatHabitDoneRow(String name);

  /// No description provided for @chatHabitAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is already checked today; I wrote nothing.'**
  String chatHabitAlreadyDone(String name);

  /// No description provided for @chatGoalRow.
  ///
  /// In en, this message translates to:
  /// **'New goal: {title} · target: {target} · area: life'**
  String chatGoalRow(String title, String target);

  /// No description provided for @chatGoalExists.
  ///
  /// In en, this message translates to:
  /// **'The goal {title} is already in the plan; not added again.'**
  String chatGoalExists(String title);

  /// No description provided for @chatGoalNoPlan.
  ///
  /// In en, this message translates to:
  /// **'There is no active quarterly plan; create one first (e.g. create 2026 Q4 plan). I wrote nothing.'**
  String get chatGoalNoPlan;

  /// No description provided for @chatGoalPlanFull.
  ///
  /// In en, this message translates to:
  /// **'The active plan already has 4 goals; I did not add another.'**
  String get chatGoalPlanFull;

  /// No description provided for @chatPlanRow.
  ///
  /// In en, this message translates to:
  /// **'Quarterly plan: {title} · {range}'**
  String chatPlanRow(String title, String range);

  /// No description provided for @chatQuarterRange1.
  ///
  /// In en, this message translates to:
  /// **'Jan–Mar {year}'**
  String chatQuarterRange1(int year);

  /// No description provided for @chatQuarterRange2.
  ///
  /// In en, this message translates to:
  /// **'Apr–Jun {year}'**
  String chatQuarterRange2(int year);

  /// No description provided for @chatQuarterRange3.
  ///
  /// In en, this message translates to:
  /// **'Jul–Sep {year}'**
  String chatQuarterRange3(int year);

  /// No description provided for @chatQuarterRange4.
  ///
  /// In en, this message translates to:
  /// **'Oct–Dec {year}'**
  String chatQuarterRange4(int year);

  /// No description provided for @chatPlanExists.
  ///
  /// In en, this message translates to:
  /// **'A plan for {title} (or an overlapping one) already exists; not added again.'**
  String chatPlanExists(String title);

  /// No description provided for @chatGratitudeRow.
  ///
  /// In en, this message translates to:
  /// **'Gratitude journal (today, line {line}): {text}'**
  String chatGratitudeRow(int line, String text);

  /// No description provided for @chatGratitudeFull.
  ///
  /// In en, this message translates to:
  /// **'Today’s gratitude journal already has 3 lines; I did not overwrite.'**
  String get chatGratitudeFull;

  /// No description provided for @chatGratitudeExists.
  ///
  /// In en, this message translates to:
  /// **'That line is already in today’s gratitude journal; not added again.'**
  String get chatGratitudeExists;

  /// No description provided for @chatMixedLife.
  ///
  /// In en, this message translates to:
  /// **'There is more than one entry in one message; I wrote none. Please send these separately: {parts}'**
  String chatMixedLife(String parts);

  /// No description provided for @chatAskMedNoDose.
  ///
  /// In en, this message translates to:
  /// **'{name}: no dose written'**
  String chatAskMedNoDose(String name);

  /// No description provided for @chatAskMedNoName.
  ///
  /// In en, this message translates to:
  /// **'no name'**
  String get chatAskMedNoName;

  /// No description provided for @chatAskMedNoFrequency.
  ///
  /// In en, this message translates to:
  /// **'{name}: no frequency written (daily / weekly)'**
  String chatAskMedNoFrequency(String name);

  /// No description provided for @chatAskHabitNoName.
  ///
  /// In en, this message translates to:
  /// **'no habit name written'**
  String get chatAskHabitNoName;

  /// No description provided for @chatAskHabitNoWeeklyCount.
  ///
  /// In en, this message translates to:
  /// **'{name}: how many days a week (1-7)?'**
  String chatAskHabitNoWeeklyCount(String name);

  /// No description provided for @chatAskHabitNotFound.
  ///
  /// In en, this message translates to:
  /// **'I could not find a habit with that name'**
  String get chatAskHabitNotFound;

  /// No description provided for @chatAskGoalNoName.
  ///
  /// In en, this message translates to:
  /// **'no goal name written'**
  String get chatAskGoalNoName;

  /// No description provided for @chatAskGoalNoTarget.
  ///
  /// In en, this message translates to:
  /// **'{name}: the target is not written as a single number (e.g. 12 books)'**
  String chatAskGoalNoTarget(String name);

  /// No description provided for @chatAskPlanNoQuarter.
  ///
  /// In en, this message translates to:
  /// **'which quarter? (e.g. create 2026 Q4 plan)'**
  String get chatAskPlanNoQuarter;

  /// No description provided for @chatAskGratitudeNoText.
  ///
  /// In en, this message translates to:
  /// **'no gratitude text written (e.g. gratitude: my family is well)'**
  String get chatAskGratitudeNoText;

  /// No description provided for @chatAskLife.
  ///
  /// In en, this message translates to:
  /// **'Some details are missing. Nothing was saved. {parts}. Example: add metformin 500 mg every day · add habit: walking'**
  String chatAskLife(String parts);

  /// No description provided for @chatPssIntro.
  ///
  /// In en, this message translates to:
  /// **'PSS-10: think about the last month. I will ask 10 questions; answer each with a number 0–4 or with the words ({scale}). Write \"cancel\" to stop. This is not a diagnosis or medical interpretation.'**
  String chatPssIntro(String scale);

  /// No description provided for @chatPssQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question {n}/10: {text}'**
  String chatPssQuestion(int n, String text);

  /// No description provided for @chatPssInvalid.
  ///
  /// In en, this message translates to:
  /// **'I could not read that as an answer; nothing was saved. Write a number 0–4 or one of the options. Asking the same question again.'**
  String get chatPssInvalid;

  /// No description provided for @chatPssCancelled.
  ///
  /// In en, this message translates to:
  /// **'PSS-10 cancelled. Nothing was saved.'**
  String get chatPssCancelled;

  /// No description provided for @chatPssCardTitle.
  ///
  /// In en, this message translates to:
  /// **'PSS-10 complete. Total: {total}/40. I will save it once you approve:'**
  String chatPssCardTitle(int total);

  /// No description provided for @chatPssRow.
  ///
  /// In en, this message translates to:
  /// **'Item {n}: {answer} ({label})'**
  String chatPssRow(int n, int answer, String label);

  /// No description provided for @chatPssTotalRow.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}/40 (items 4, 5, 7 and 8 are reverse-scored)'**
  String chatPssTotalRow(int total);

  /// No description provided for @chatEditKindMed.
  ///
  /// In en, this message translates to:
  /// **'medication/supplement plan'**
  String get chatEditKindMed;

  /// No description provided for @chatEditKindHabit.
  ///
  /// In en, this message translates to:
  /// **'habit'**
  String get chatEditKindHabit;

  /// No description provided for @chatEditKindGoal.
  ///
  /// In en, this message translates to:
  /// **'goal'**
  String get chatEditKindGoal;

  /// No description provided for @chatEditKindGratitude.
  ///
  /// In en, this message translates to:
  /// **'gratitude line'**
  String get chatEditKindGratitude;

  /// No description provided for @chatEditKindWater.
  ///
  /// In en, this message translates to:
  /// **'water record'**
  String get chatEditKindWater;

  /// No description provided for @chatEditKindSleep.
  ///
  /// In en, this message translates to:
  /// **'sleep record'**
  String get chatEditKindSleep;

  /// No description provided for @chatEditKindExpense.
  ///
  /// In en, this message translates to:
  /// **'expense record'**
  String get chatEditKindExpense;

  /// No description provided for @chatEditKindIncome.
  ///
  /// In en, this message translates to:
  /// **'income record'**
  String get chatEditKindIncome;

  /// No description provided for @chatEditKindMood.
  ///
  /// In en, this message translates to:
  /// **'mood record'**
  String get chatEditKindMood;

  /// No description provided for @chatEditKindLab.
  ///
  /// In en, this message translates to:
  /// **'lab record'**
  String get chatEditKindLab;

  /// No description provided for @chatEditKindPlan.
  ///
  /// In en, this message translates to:
  /// **'quarterly plan'**
  String get chatEditKindPlan;

  /// No description provided for @chatEditAnyKind.
  ///
  /// In en, this message translates to:
  /// **'editable record'**
  String get chatEditAnyKind;

  /// No description provided for @chatEditBulk.
  ///
  /// In en, this message translates to:
  /// **'I do not bulk-delete. Name one record (e.g. “delete the last medication”) or erase all data in Settings. I deleted nothing.'**
  String get chatEditBulk;

  /// No description provided for @chatEditLastUntracked.
  ///
  /// In en, this message translates to:
  /// **'The last record I wrote is of a kind I cannot delete from chat (water, sleep, expense, mood, labs…); I deleted nothing else. Please delete it on its screen. I changed nothing.'**
  String get chatEditLastUntracked;

  /// No description provided for @chatEditMulti.
  ///
  /// In en, this message translates to:
  /// **'You named more than one kind; which one? Say a single kind. I changed nothing.'**
  String get chatEditMulti;

  /// No description provided for @chatEditNeedKind.
  ///
  /// In en, this message translates to:
  /// **'What should I fix? Name the kind (e.g. “make the goal 12”, “make the dose 10 mg”). I changed nothing.'**
  String get chatEditNeedKind;

  /// No description provided for @chatEditUnsupportedDelete.
  ///
  /// In en, this message translates to:
  /// **'I cannot delete a {kind} from chat: it is written to several places and cannot be reversed safely. Please delete it on its screen. I changed nothing.'**
  String chatEditUnsupportedDelete(String kind);

  /// No description provided for @chatEditUnsupportedFix.
  ///
  /// In en, this message translates to:
  /// **'I cannot fix a {kind} from chat: it is written to several places and cannot be reversed safely. Please fix it on its screen. I changed nothing.'**
  String chatEditUnsupportedFix(String kind);

  /// No description provided for @chatEditNone.
  ///
  /// In en, this message translates to:
  /// **'I found no {kind} that I wrote from chat in this session. I changed nothing.'**
  String chatEditNone(String kind);

  /// No description provided for @chatEditChooseDelete.
  ///
  /// In en, this message translates to:
  /// **'There is more than one record; which should I delete? Reply with a number or name (or “cancel”):\n{list}'**
  String chatEditChooseDelete(String list);

  /// No description provided for @chatEditChooseFix.
  ///
  /// In en, this message translates to:
  /// **'There is more than one record; which should I fix? Reply with a number or name (or “cancel”):\n{list}'**
  String chatEditChooseFix(String list);

  /// No description provided for @chatEditChoiceDropped.
  ///
  /// In en, this message translates to:
  /// **'I did not understand the choice; I changed nothing. Say it again if you like.'**
  String get chatEditChoiceDropped;

  /// No description provided for @chatEditCancelled.
  ///
  /// In en, this message translates to:
  /// **'Okay, cancelled; I changed nothing.'**
  String get chatEditCancelled;

  /// No description provided for @chatEditChanged.
  ///
  /// In en, this message translates to:
  /// **'That record is gone or changed since; I did not touch it.'**
  String get chatEditChanged;

  /// No description provided for @chatEditHabitHasLogs.
  ///
  /// In en, this message translates to:
  /// **'This habit has checked days; deleting would erase them irreversibly. Delete it from the Habits screen. I did not touch it.'**
  String get chatEditHabitHasLogs;

  /// No description provided for @chatEditGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'This goal has progress; deleting would erase it. Delete it from the Goals screen. I did not touch it.'**
  String get chatEditGoalProgress;

  /// No description provided for @chatEditNeedDose.
  ///
  /// In en, this message translates to:
  /// **'Write the new dose with a unit (e.g. “make the dose 10 mg”). I changed nothing.'**
  String get chatEditNeedDose;

  /// No description provided for @chatEditNeedNumber.
  ///
  /// In en, this message translates to:
  /// **'Write the new value as a single number (e.g. “make the goal 12”). I changed nothing.'**
  String get chatEditNeedNumber;

  /// No description provided for @chatEditDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you confirm deleting this record? It cannot be undone:'**
  String get chatEditDeleteTitle;

  /// No description provided for @chatEditFixTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you confirm this change?'**
  String get chatEditFixTitle;

  /// No description provided for @chatConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatConfirmDelete;

  /// No description provided for @chatConfirmFix.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get chatConfirmFix;

  /// No description provided for @chatCancelEdit.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get chatCancelEdit;

  /// No description provided for @chatDeletedOk.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get chatDeletedOk;

  /// No description provided for @chatFixedOk.
  ///
  /// In en, this message translates to:
  /// **'Changed.'**
  String get chatFixedOk;

  /// No description provided for @chatEditNotDone.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed: the record is gone or changed since.'**
  String get chatEditNotDone;

  /// No description provided for @chatDelRow.
  ///
  /// In en, this message translates to:
  /// **'To delete: {item}'**
  String chatDelRow(String item);

  /// No description provided for @chatHealthDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'Health data: removed permanently from your medication plan. This is not medical advice; talk to your doctor before stopping a medication.'**
  String get chatHealthDeleteNote;

  /// No description provided for @chatDelTracesRow.
  ///
  /// In en, this message translates to:
  /// **'Everything derived from it (day totals, linked entries) is deleted together. This cannot be undone.'**
  String get chatDelTracesRow;

  /// No description provided for @chatEditBlocked.
  ///
  /// In en, this message translates to:
  /// **'I deleted nothing: your own note or factors sit on the same entry. Please delete it on its screen.'**
  String get chatEditBlocked;

  /// No description provided for @chatEraseUnfinished.
  ///
  /// In en, this message translates to:
  /// **'I started deleting but did not finish. The rest continues the next time the app opens.'**
  String get chatEraseUnfinished;

  /// No description provided for @chatEraseNotStarted.
  ///
  /// In en, this message translates to:
  /// **'I could not start deleting, so nothing was deleted. You can try again.'**
  String get chatEraseNotStarted;

  /// No description provided for @chatEraseGone.
  ///
  /// In en, this message translates to:
  /// **'This entry is no longer there or has changed since.'**
  String get chatEraseGone;

  /// No description provided for @chatFixRow.
  ///
  /// In en, this message translates to:
  /// **'Will change: {item} → {to}'**
  String chatFixRow(String item, String to);

  /// No description provided for @chatLifestyleCatWatch.
  ///
  /// In en, this message translates to:
  /// **'Movie / show'**
  String get chatLifestyleCatWatch;

  /// No description provided for @chatLifestyleCatRead.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get chatLifestyleCatRead;

  /// No description provided for @chatLifestyleCatPlay.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get chatLifestyleCatPlay;

  /// No description provided for @chatLifestyleCatHobby.
  ///
  /// In en, this message translates to:
  /// **'Hobby'**
  String get chatLifestyleCatHobby;

  /// No description provided for @chatLifestyleStatusDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get chatLifestyleStatusDone;

  /// No description provided for @chatLifestyleStatusProgress.
  ///
  /// In en, this message translates to:
  /// **'in progress'**
  String get chatLifestyleStatusProgress;

  /// No description provided for @chatLifestyleRow.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle list: {category} · {title} · {status}'**
  String chatLifestyleRow(String category, String title, String status);

  /// No description provided for @chatLifestyleExists.
  ///
  /// In en, this message translates to:
  /// **'“{title}” is already in your lifestyle list; not added again.'**
  String chatLifestyleExists(String title);

  /// No description provided for @chatAskLifestyleTitle.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t tell the title, so nothing was saved. Example: I watched Severance · I started reading Dune · hobby: chess'**
  String get chatAskLifestyleTitle;

  /// No description provided for @chatEditKindLifestyle.
  ///
  /// In en, this message translates to:
  /// **'lifestyle entry'**
  String get chatEditKindLifestyle;

  /// No description provided for @chatEditFixLifestyleUnsupported.
  ///
  /// In en, this message translates to:
  /// **'I can\'t edit a lifestyle entry from chat. Delete it and add it again with the right details. I changed nothing.'**
  String get chatEditFixLifestyleUnsupported;

  /// No description provided for @backupFileUnusable.
  ///
  /// In en, this message translates to:
  /// **'This backup file could not be used. Check the file and try again.'**
  String get backupFileUnusable;

  /// No description provided for @fullExportRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Download all my data (readable)'**
  String get fullExportRowTitle;

  /// No description provided for @fullExportIntro.
  ///
  /// In en, this message translates to:
  /// **'Get one ZIP file with all your data in plain, readable files. It is for reading your data and taking it elsewhere; it cannot be restored into the app.'**
  String get fullExportIntro;

  /// No description provided for @fullExportWarning.
  ///
  /// In en, this message translates to:
  /// **'This file is not encrypted. It contains your health and finance data. Be careful where you save it and who you send it to.'**
  String get fullExportWarning;

  /// No description provided for @fullExportButton.
  ///
  /// In en, this message translates to:
  /// **'Create and share file'**
  String get fullExportButton;

  /// No description provided for @fullExportWorking.
  ///
  /// In en, this message translates to:
  /// **'Preparing your file…'**
  String get fullExportWorking;

  /// No description provided for @fullExportError.
  ///
  /// In en, this message translates to:
  /// **'The file could not be created. Nothing was changed. Try again.'**
  String get fullExportError;

  /// No description provided for @fullExportReadme.
  ///
  /// In en, this message translates to:
  /// **'LifeOS - readable export of all your data\n=========================================\nThis ZIP is a plain, UNENCRYPTED copy of your data, made so you can read it and take it elsewhere. It contains health and finance information: store it carefully.\n- manifest.json lists every file, its row count and what was left out and why.\n- db/<table>.json: one JSON array per database table.\n- boxes/<box>.json: one JSON array of key and value pairs per app storage box.\n- Secrets, keys, caches and system records are NOT included (see manifest).\n- This file cannot be restored into the app. Use the encrypted transfer file for that.\n'**
  String get fullExportReadme;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get consentTitle;

  /// No description provided for @consentRequiredBadge.
  ///
  /// In en, this message translates to:
  /// **'Needed for this request'**
  String get consentRequiredBadge;

  /// No description provided for @consentAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Sending to AI'**
  String get consentAiTitle;

  /// No description provided for @consentAiBody.
  ///
  /// In en, this message translates to:
  /// **'Text you write is sent through the LifeOS server to the AI provider to answer you or turn it into entries. It may include health or other sensitive details you wrote, and it is processed in the United States. Once sent, it cannot be recalled.'**
  String get consentAiBody;

  /// No description provided for @consentAiGrant.
  ///
  /// In en, this message translates to:
  /// **'Allow sending to AI'**
  String get consentAiGrant;

  /// No description provided for @consentAiWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw AI permission'**
  String get consentAiWithdraw;

  /// No description provided for @consentAiReconsent.
  ///
  /// In en, this message translates to:
  /// **'Confirm AI permission again'**
  String get consentAiReconsent;

  /// No description provided for @consentHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health data'**
  String get consentHealthTitle;

  /// No description provided for @consentHealthBody.
  ///
  /// In en, this message translates to:
  /// **'You allow the data in your health platform to be processed in the app.'**
  String get consentHealthBody;

  /// No description provided for @consentHealthGrant.
  ///
  /// In en, this message translates to:
  /// **'Allow health data'**
  String get consentHealthGrant;

  /// No description provided for @consentHealthWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw health permission'**
  String get consentHealthWithdraw;

  /// No description provided for @consentHealthReconsent.
  ///
  /// In en, this message translates to:
  /// **'Confirm health permission again'**
  String get consentHealthReconsent;

  /// No description provided for @consentCrashTitle.
  ///
  /// In en, this message translates to:
  /// **'Crash reports'**
  String get consentCrashTitle;

  /// No description provided for @consentCrashBody.
  ///
  /// In en, this message translates to:
  /// **'When the app crashes, a technical report with no personal content is sent.'**
  String get consentCrashBody;

  /// No description provided for @consentCrashGrant.
  ///
  /// In en, this message translates to:
  /// **'Allow crash reports'**
  String get consentCrashGrant;

  /// No description provided for @consentCrashWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw crash report permission'**
  String get consentCrashWithdraw;

  /// No description provided for @consentCrashReconsent.
  ///
  /// In en, this message translates to:
  /// **'Confirm crash report permission again'**
  String get consentCrashReconsent;

  /// No description provided for @consentExternalTitle.
  ///
  /// In en, this message translates to:
  /// **'External AI access'**
  String get consentExternalTitle;

  /// No description provided for @consentExternalBody.
  ///
  /// In en, this message translates to:
  /// **'You allow an external AI tool to access the summaries you choose.'**
  String get consentExternalBody;

  /// No description provided for @consentExternalGrant.
  ///
  /// In en, this message translates to:
  /// **'Allow external access'**
  String get consentExternalGrant;

  /// No description provided for @consentExternalWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw external access permission'**
  String get consentExternalWithdraw;

  /// No description provided for @consentExternalReconsent.
  ///
  /// In en, this message translates to:
  /// **'Confirm external access permission again'**
  String get consentExternalReconsent;

  /// No description provided for @consentNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get consentNotNow;

  /// No description provided for @consentStatusNotAsked.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get consentStatusNotAsked;

  /// No description provided for @consentStatusGranted.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get consentStatusGranted;

  /// No description provided for @consentStatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get consentStatusWithdrawn;

  /// No description provided for @consentStatusNeedsReconsent.
  ///
  /// In en, this message translates to:
  /// **'The text changed, please confirm again'**
  String get consentStatusNeedsReconsent;

  /// No description provided for @consentStatusOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Off for this account'**
  String get consentStatusOtherAccount;

  /// No description provided for @consentScopeFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance text'**
  String get consentScopeFinance;

  /// No description provided for @consentScopeRelationships.
  ///
  /// In en, this message translates to:
  /// **'Relationship notes'**
  String get consentScopeRelationships;

  /// No description provided for @consentAiTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'AI features'**
  String get consentAiTasksTitle;

  /// No description provided for @consentTaskAsk.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get consentTaskAsk;

  /// No description provided for @consentTaskJournalExtract.
  ///
  /// In en, this message translates to:
  /// **'Entries from journal'**
  String get consentTaskJournalExtract;

  /// No description provided for @consentTaskMetricsExtract.
  ///
  /// In en, this message translates to:
  /// **'Entries from measurements'**
  String get consentTaskMetricsExtract;

  /// No description provided for @consentTaskOpen.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get consentTaskOpen;

  /// No description provided for @consentTaskClosed.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get consentTaskClosed;

  /// No description provided for @consentExtractionNeedsBoth.
  ///
  /// In en, this message translates to:
  /// **'This feature needs both health and finance permissions; if either is missing it stays off.'**
  String get consentExtractionNeedsBoth;

  /// No description provided for @consentGrantFinance.
  ///
  /// In en, this message translates to:
  /// **'Allow finance text'**
  String get consentGrantFinance;

  /// No description provided for @consentGrantRelationships.
  ///
  /// In en, this message translates to:
  /// **'Allow relationship notes'**
  String get consentGrantRelationships;

  /// No description provided for @consentOutcomeSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in first to use this permission.'**
  String get consentOutcomeSignedOut;

  /// No description provided for @consentOutcomeStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'The choice could not be saved; the permission was not turned on.'**
  String get consentOutcomeStorageFailed;

  /// No description provided for @consentOutcomeServerPending.
  ///
  /// In en, this message translates to:
  /// **'Saved, but it could not reach the server; it will be retried when the app reopens, when you sign in again or when this screen opens.'**
  String get consentOutcomeServerPending;

  /// No description provided for @consentOutcomeWithdrawnUnsaved.
  ///
  /// In en, this message translates to:
  /// **'The permission was turned off but the record could not be stored; check again when the app reopens.'**
  String get consentOutcomeWithdrawnUnsaved;

  /// No description provided for @privacyConsentCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get privacyConsentCardTitle;

  /// No description provided for @privacyConsentCardBody.
  ///
  /// In en, this message translates to:
  /// **'See and change what LifeOS may do with AI, health data, crash reports and external access. Each permission is separate and stays off until you turn it on.'**
  String get privacyConsentCardBody;

  /// No description provided for @privacyConsentCardButton.
  ///
  /// In en, this message translates to:
  /// **'Manage permissions'**
  String get privacyConsentCardButton;

  /// No description provided for @appFailureNetworkWhat.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, so this couldn\'t reach the internet.'**
  String get appFailureNetworkWhat;

  /// No description provided for @appFailureNetworkSafe.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe on this device.'**
  String get appFailureNetworkSafe;

  /// No description provided for @appFailureNetworkAction.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get appFailureNetworkAction;

  /// No description provided for @appFailureSessionWhat.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended.'**
  String get appFailureSessionWhat;

  /// No description provided for @appFailureSessionSafe.
  ///
  /// In en, this message translates to:
  /// **'Nothing you saved here was lost.'**
  String get appFailureSessionSafe;

  /// No description provided for @appFailureSessionAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue.'**
  String get appFailureSessionAction;

  /// No description provided for @appFailureRateLimitedWhat.
  ///
  /// In en, this message translates to:
  /// **'Too many requests in a short time.'**
  String get appFailureRateLimitedWhat;

  /// No description provided for @appFailureRateLimitedSafe.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe on this device.'**
  String get appFailureRateLimitedSafe;

  /// No description provided for @appFailureRateLimitedAction.
  ///
  /// In en, this message translates to:
  /// **'Wait a moment, then try again.'**
  String get appFailureRateLimitedAction;

  /// No description provided for @appFailureConflictWhat.
  ///
  /// In en, this message translates to:
  /// **'This changed somewhere else at the same time.'**
  String get appFailureConflictWhat;

  /// No description provided for @appFailureConflictSafe.
  ///
  /// In en, this message translates to:
  /// **'The two versions clashed; the version on this device is still there.'**
  String get appFailureConflictSafe;

  /// No description provided for @appFailureConflictAction.
  ///
  /// In en, this message translates to:
  /// **'Reload to see the latest version, then redo your edit if needed.'**
  String get appFailureConflictAction;

  /// No description provided for @appFailureOutcomeUnknownWhat.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm whether this went through.'**
  String get appFailureOutcomeUnknownWhat;

  /// No description provided for @appFailureOutcomeUnknownSafe.
  ///
  /// In en, this message translates to:
  /// **'Your entry is still on this device.'**
  String get appFailureOutcomeUnknownSafe;

  /// No description provided for @appFailureOutcomeUnknownAction.
  ///
  /// In en, this message translates to:
  /// **'Check your list before doing it again; it may already be saved.'**
  String get appFailureOutcomeUnknownAction;

  /// No description provided for @appFailureStorageWhat.
  ///
  /// In en, this message translates to:
  /// **'This device couldn\'t read or write its protected storage.'**
  String get appFailureStorageWhat;

  /// No description provided for @appFailureStorageSafe.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t delete anything.'**
  String get appFailureStorageSafe;

  /// No description provided for @appFailureStorageAction.
  ///
  /// In en, this message translates to:
  /// **'Free up space or restart the app, then try again.'**
  String get appFailureStorageAction;

  /// No description provided for @appFailureValidationWhat.
  ///
  /// In en, this message translates to:
  /// **'Some of the details aren\'t valid.'**
  String get appFailureValidationWhat;

  /// No description provided for @appFailureValidationSafe.
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved yet, and nothing was lost.'**
  String get appFailureValidationSafe;

  /// No description provided for @appFailureValidationAction.
  ///
  /// In en, this message translates to:
  /// **'Fix the details and try again.'**
  String get appFailureValidationAction;

  /// No description provided for @appFailureUnknownWhat.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected went wrong.'**
  String get appFailureUnknownWhat;

  /// No description provided for @appFailureUnknownSafe.
  ///
  /// In en, this message translates to:
  /// **'Nothing was deleted; your last change may not have been saved.'**
  String get appFailureUnknownSafe;

  /// No description provided for @appFailureUnknownAction.
  ///
  /// In en, this message translates to:
  /// **'Restart the app. If it keeps happening, contact support.'**
  String get appFailureUnknownAction;

  /// No description provided for @consentCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission needed'**
  String get consentCardTitle;

  /// No description provided for @consentCardBody.
  ///
  /// In en, this message translates to:
  /// **'This request includes {classes} data. You need to allow it before it can be sent.'**
  String consentCardBody(String classes);

  /// No description provided for @consentCardOpen.
  ///
  /// In en, this message translates to:
  /// **'Open permissions'**
  String get consentCardOpen;

  /// No description provided for @consentCardClassNormal.
  ///
  /// In en, this message translates to:
  /// **'everyday'**
  String get consentCardClassNormal;

  /// No description provided for @consentCardClassHealth.
  ///
  /// In en, this message translates to:
  /// **'health'**
  String get consentCardClassHealth;

  /// No description provided for @consentCardClassFinance.
  ///
  /// In en, this message translates to:
  /// **'finance'**
  String get consentCardClassFinance;

  /// No description provided for @consentCardClassRelationships.
  ///
  /// In en, this message translates to:
  /// **'relationship'**
  String get consentCardClassRelationships;

  /// Settings screen section label: account group.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsGroupAccount;

  /// Settings screen section label: the user's own data group.
  ///
  /// In en, this message translates to:
  /// **'My data'**
  String get settingsGroupMyData;

  /// Settings screen section label: privacy and consent group.
  ///
  /// In en, this message translates to:
  /// **'Privacy and consent'**
  String get settingsGroupPrivacyConsent;

  /// Settings screen section label: appearance and language group.
  ///
  /// In en, this message translates to:
  /// **'Appearance and language'**
  String get settingsGroupAppearanceLanguage;

  /// Settings screen section label: subscription group.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get settingsGroupSubscription;

  /// Day River bottom tab: today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get nehirTabToday;

  /// Day River bottom tab and Areas entry: discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get nehirTabDiscover;

  /// Day River bottom tab: insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get nehirTabInsights;

  /// Day River bottom tab: profile/me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get nehirTabMe;

  /// Label of the day/week/month zoom switch.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get nehirZoomLabel;

  /// Zoom option: day view.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get nehirZoomDay;

  /// Zoom option: week view.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get nehirZoomWeek;

  /// Zoom option: month view.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get nehirZoomMonth;

  /// Button that jumps back to today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get nehirTodayButton;

  /// Button that opens the date picker of the Day River.
  ///
  /// In en, this message translates to:
  /// **'Go to date'**
  String get nehirGoToDate;

  /// Info banner on a past day. Complete and Skip are the button labels.
  ///
  /// In en, this message translates to:
  /// **'Past day: view only. Complete/Skip is available for today.'**
  String get nehirPastInfo;

  /// Info banner on a future day. Complete and Skip are the button labels.
  ///
  /// In en, this message translates to:
  /// **'Future day: view only. Complete/Skip is available for today.'**
  String get nehirFutureInfo;

  /// Row status: planned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get nehirStatusPlanned;

  /// Row status and badge: detected from text, not yet confirmed by the user.
  ///
  /// In en, this message translates to:
  /// **'Detected · awaiting confirmation'**
  String get nehirStatusDetected;

  /// Row status: confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get nehirStatusConfirmed;

  /// Row status: done/happened.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get nehirStatusDone;

  /// Row status: value came from the device (health sensors).
  ///
  /// In en, this message translates to:
  /// **'From device'**
  String get nehirStatusDevice;

  /// Row status: skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get nehirStatusSkipped;

  /// Accessibility prefix before a row status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get nehirStatusPrefix;

  /// Button: mark a row as completed.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get nehirComplete;

  /// Button: skip a row.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get nehirSkip;

  /// Group heading for rows without a time.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get nehirGroupUntimed;

  /// Empty state title for a day.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded for this day'**
  String get nehirEmptyDay;

  /// Empty state hint for a day.
  ///
  /// In en, this message translates to:
  /// **'It shows up here when you add a routine or confirm an entry.'**
  String get nehirEmptyDayHint;

  /// Empty state for the week view.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded this week'**
  String get nehirEmptyWeek;

  /// Error shown when the records cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Could not read records'**
  String get nehirLoadError;

  /// Record source: typed by the user.
  ///
  /// In en, this message translates to:
  /// **'Entered by you'**
  String get nehirSourceManual;

  /// Record source: imported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get nehirSourceImport;

  /// Record source: health data.
  ///
  /// In en, this message translates to:
  /// **'Health data'**
  String get nehirSourceHealth;

  /// Record source: calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get nehirSourceCalendar;

  /// Record source: photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get nehirSourcePhoto;

  /// Record source: parsed from free text on the device.
  ///
  /// In en, this message translates to:
  /// **'Parsed from text'**
  String get nehirSourceAi;

  /// Prefix/label before a record source; also the detail row label.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get nehirSourcePrefix;

  /// Record source: a routine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get nehirRoutineSource;

  /// Title of the Areas sheet and its button.
  ///
  /// In en, this message translates to:
  /// **'Areas'**
  String get nehirAreasTitle;

  /// Area name: finance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get nehirAreaFinance;

  /// Area name: health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get nehirAreaHealth;

  /// Area name: education and work.
  ///
  /// In en, this message translates to:
  /// **'Education and work'**
  String get nehirAreaEducation;

  /// Area name: life.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get nehirAreaLife;

  /// Area name: assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get nehirAreaAssets;

  /// Capture kind 0 (CandidateKind.expense).
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get nehirKindExpense;

  /// Capture kind 1 (CandidateKind.income).
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get nehirKindIncome;

  /// Capture kind 2 (CandidateKind.water).
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get nehirKindWater;

  /// Capture kind 3 (CandidateKind.sleep).
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get nehirKindSleep;

  /// Capture kind 4 (CandidateKind.caffeine).
  ///
  /// In en, this message translates to:
  /// **'Caffeine'**
  String get nehirKindCaffeine;

  /// Capture kind 5 (CandidateKind.workout).
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get nehirKindWorkout;

  /// Capture kind 6 (CandidateKind.steps).
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get nehirKindSteps;

  /// Capture kind 7 (CandidateKind.mood).
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get nehirKindMood;

  /// Capture kind 8 (CandidateKind.bill).
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get nehirKindBill;

  /// Capture kind 9 (CandidateKind.appointment).
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get nehirKindAppointment;

  /// Capture kind 10 (CandidateKind.warranty).
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get nehirKindWarranty;

  /// Capture kind 11 (CandidateKind.receipt).
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get nehirKindReceipt;

  /// Capture kind 12 (CandidateKind.unknown): not understood.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get nehirKindUnknown;

  /// Hint of the Tell/Ask input field.
  ///
  /// In en, this message translates to:
  /// **'Tell or ask…'**
  String get nehirInputHint;

  /// Button: send the typed text.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get nehirSend;

  /// Reply when the typed text is neither an entry nor a question. The quoted examples are sample inputs.
  ///
  /// In en, this message translates to:
  /// **'I did not understand that. Try an entry (e.g. \"450 TL at the market today\") or a question (e.g. \"my bills in the next 14 days?\").'**
  String get nehirNotUnderstood;

  /// Reply when a question is outside what local records can answer.
  ///
  /// In en, this message translates to:
  /// **'I cannot answer that from your local records. You can only ask about confirmed bills, appointments and warranties.'**
  String get nehirOutOfScope;

  /// Button: close the answer card.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get nehirClose;

  /// Heading above the records an answer is based on.
  ///
  /// In en, this message translates to:
  /// **'Source records'**
  String get nehirAnswerSources;

  /// Label above the question the user asked.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get nehirAskedLabel;

  /// Note that a question never becomes a record.
  ///
  /// In en, this message translates to:
  /// **'The question was not saved.'**
  String get nehirNoWriteNote;

  /// Strip title: number of drafts waiting for confirmation.
  ///
  /// In en, this message translates to:
  /// **'{n} awaiting confirmation'**
  String nehirPendingTitle(int n);

  /// Explains that drafts are not records until confirmed.
  ///
  /// In en, this message translates to:
  /// **'Drafts are not records: until you confirm they appear in no summary. They stay when the app closes.'**
  String get nehirPendingNote;

  /// Heading of the confirmation card.
  ///
  /// In en, this message translates to:
  /// **'What I understood'**
  String get nehirUnderstood;

  /// Field label: kind of the entry.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get nehirFieldKind;

  /// Field label: amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get nehirFieldAmount;

  /// Field label: date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get nehirFieldDate;

  /// Shown when a kind needs a date and none was found.
  ///
  /// In en, this message translates to:
  /// **'Date? (not chosen)'**
  String get nehirDateMissing;

  /// Hint under the missing date. Fix is the button label (nehirFix).
  ///
  /// In en, this message translates to:
  /// **'This type needs a date; choose it with Fix.'**
  String get nehirDateAskHint;

  /// Short note that the date is the day selected in the River (lowercase).
  ///
  /// In en, this message translates to:
  /// **'selected day'**
  String get nehirDateIsSelectedDay;

  /// Note that a time of day is kept only in the raw text.
  ///
  /// In en, this message translates to:
  /// **'Time is not stored separately; it stays in the raw text.'**
  String get nehirTimeNote;

  /// Button: confirm the draft.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get nehirConfirm;

  /// Button: open the correction dialog.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get nehirFix;

  /// Button: drop the draft.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get nehirDiscard;

  /// Checkbox the user ticks for a low-confidence draft.
  ///
  /// In en, this message translates to:
  /// **'I checked it, it is right'**
  String get nehirCheckedLabel;

  /// Warning for a low-confidence draft.
  ///
  /// In en, this message translates to:
  /// **'Low confidence: check the amount and date.'**
  String get nehirLowConfidence;

  /// Explains that a detected row is not yet a record.
  ///
  /// In en, this message translates to:
  /// **'Only detected; not a record until you confirm.'**
  String get nehirDetectedNotDone;

  /// Duplicate warning title.
  ///
  /// In en, this message translates to:
  /// **'A similar record already exists.'**
  String get nehirTwinTitle;

  /// Button: save even though a similar record exists.
  ///
  /// In en, this message translates to:
  /// **'Add anyway'**
  String get nehirTwinAdd;

  /// Message after a duplicate save was skipped.
  ///
  /// In en, this message translates to:
  /// **'This record already existed; it was not written again.'**
  String get nehirSavedDuplicate;

  /// Message when the write was rejected.
  ///
  /// In en, this message translates to:
  /// **'Could not save (invalid value). Nothing was saved.'**
  String get nehirRejectedWrite;

  /// Message when the currency differs from the profile.
  ///
  /// In en, this message translates to:
  /// **'The currency does not match your profile; nothing was saved.'**
  String get nehirCurrencyMismatch;

  /// Message when the currency cannot be read. TRY, USD, EUR are ISO codes; Fix is the button label.
  ///
  /// In en, this message translates to:
  /// **'Currency not understood (supported: TRY, USD, EUR); it will not be saved. Use Fix to change the text.'**
  String get nehirCurrencyUnclear;

  /// Actionable currency mismatch message; codes are ISO (TRY/USD/EUR); Fix is the button label.
  ///
  /// In en, this message translates to:
  /// **'Your text says {textCode}, your profile is {profileCode}; it is not saved unless the unit is changed. Use Fix to change the amount or text.'**
  String nehirCurrencyMismatchDetail(String textCode, String profileCode);

  /// Message when writing failed and was rolled back.
  ///
  /// In en, this message translates to:
  /// **'An error occurred; the entry was rolled back.'**
  String get nehirWriteError;

  /// Message after a successful save.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get nehirSavedOk;

  /// Explains that actual measurements cannot be saved on a future day.
  ///
  /// In en, this message translates to:
  /// **'No entries on a future day, plans only: an actual expense/measurement is not saved on a future day. Pick today or a past day.'**
  String get nehirFutureMeasureNote;

  /// Tells which day the entry will be saved on; target is a formatted date.
  ///
  /// In en, this message translates to:
  /// **'Will be saved on {target}.'**
  String nehirWillBeSavedOn(String target);

  /// Title of the correction dialog.
  ///
  /// In en, this message translates to:
  /// **'Fix the entry'**
  String get nehirFixTitle;

  /// Label of the amount field in the correction dialog.
  ///
  /// In en, this message translates to:
  /// **'Amount / value'**
  String get nehirAmountField;

  /// Button in the correction dialog: choose a date.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get nehirPickDate;

  /// Button: save the correction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get nehirSave;

  /// Validation error for the amount field.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number.'**
  String get nehirInvalidAmount;

  /// Title of the entry detail sheet.
  ///
  /// In en, this message translates to:
  /// **'Entry details'**
  String get nehirDetailTitle;

  /// Detail row: the original typed text.
  ///
  /// In en, this message translates to:
  /// **'Raw text'**
  String get nehirDetailRaw;

  /// Detail row: when the user confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed at'**
  String get nehirDetailConfirmedAt;

  /// Detail row: parser confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get nehirDetailConfidence;

  /// Detail section: previous values after corrections.
  ///
  /// In en, this message translates to:
  /// **'Edit history'**
  String get nehirDetailEdits;

  /// Shown when there are no corrections.
  ///
  /// In en, this message translates to:
  /// **'No edits'**
  String get nehirDetailNoEdits;

  /// Calendar day cell accessibility text: record count for the day (lowercase, plural-aware, replaces unit-word concatenation).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no records} =1{1 record} other{{count} records}}'**
  String nehirCellRecords(int count);

  /// Action line of the 'too many requests' message when the server said how long to wait (Retry-After), 1 to 3600 seconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, one{Try again in about 1 second.} other{Try again in about {seconds} seconds.}}'**
  String appFailureRateLimitedActionAfter(int seconds);

  /// Action line of the 'too many requests' message when the server said to wait two minutes or more (an earlier request of the account is still open; at most ten minutes). Whole minutes, rounded up.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, one{Try again in about 1 minute.} other{Try again in about {minutes} minutes.}}'**
  String appFailureRateLimitedActionAfterMinutes(int minutes);

  /// Onboarding water step: screen reader label for a cup button. water is the localized word for water, amount is the already-formatted number of millilitres.
  ///
  /// In en, this message translates to:
  /// **'{water}, {amount} ml'**
  String onb2WaterCupSemantics(String water, String amount);

  /// Insights: tag of the smart question card.
  ///
  /// In en, this message translates to:
  /// **'A question for you'**
  String get smartQuestionTitle;

  /// Smart question: a metric looks different from usual today; neutral, no direction. {metric} is the metric's name.
  ///
  /// In en, this message translates to:
  /// **'Today’s “{metric}” looks different from your usual. You can add a note in chat.'**
  String smartQuestionShift(String metric);

  /// Smart question: a metric the user usually records has no entry yet today. {metric} is the metric's name.
  ///
  /// In en, this message translates to:
  /// **'You usually note “{metric}”, but not yet today. You can add it in chat.'**
  String smartQuestionGap(String metric);

  /// Smart question: button that opens the chat to answer.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get smartQuestionAnswer;

  /// Smart question: button that dismisses the question.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get smartQuestionDismiss;

  /// Smart question: the line the answer leaves in the chat input, followed by the value the person types. Short, no colon. {metric} is the metric's name.
  ///
  /// In en, this message translates to:
  /// **'{metric} today'**
  String smartQuestionDraft(String metric);

  /// Title of the question after sign-in when the guest area has a memory.
  ///
  /// In en, this message translates to:
  /// **'Move the guest memory to your account?'**
  String get guestMemoryTitle;

  /// Guest memory question: what would move.
  ///
  /// In en, this message translates to:
  /// **'While you used this phone without signing in, LifeOS built a memory in the guest area: notes from your entries, the links between them, and facts and insights about you.'**
  String get guestMemoryWhat;

  /// Guest memory question: how many entries can move.
  ///
  /// In en, this message translates to:
  /// **'Entries that can move: {count}'**
  String guestMemoryCount(int count);

  /// Guest memory question and result: how many entries stay in the guest area even after a yes.
  ///
  /// In en, this message translates to:
  /// **'Staying in the guest area, because your account has its own entry for the same thing or its memory is full: {count}.'**
  String guestMemoryStaying(int count);

  /// Guest memory question: target when the account has no e-mail address.
  ///
  /// In en, this message translates to:
  /// **'To: this account'**
  String get guestMemoryToThisAccount;

  /// Guest memory question: target account; {account} is its e-mail address.
  ///
  /// In en, this message translates to:
  /// **'To: {account}'**
  String guestMemoryToAccount(String account);

  /// Guest memory question: what moving means.
  ///
  /// In en, this message translates to:
  /// **'If you move them, they belong only to this account and leave the guest area. This can’t be undone.'**
  String get guestMemoryYesMeans;

  /// Guest memory question: what saying no means; {screen} is the name of the memory row in Settings.
  ///
  /// In en, this message translates to:
  /// **'If you keep them separate, nothing changes. You can still move them later in Settings, under “{screen}”.'**
  String guestMemoryNoMeans(String screen);

  /// Guest memory question: money records never move.
  ///
  /// In en, this message translates to:
  /// **'Money records stay in the guest area either way. Facts about money in the memory move with it.'**
  String get guestMemoryMoneyStays;

  /// Guest memory question: the guest area's other records were already taken over by this account.
  ///
  /// In en, this message translates to:
  /// **'If the guest area had a profile, journal or health entries, they already belong to this account.'**
  String get guestMemoryRecordsHere;

  /// Guest memory question: the guest area's other records are not part of this account.
  ///
  /// In en, this message translates to:
  /// **'The guest area’s profile, journal and health entries stay in the guest area.'**
  String get guestMemoryRecordsStay;

  /// Guest memory question: button that leaves everything where it is.
  ///
  /// In en, this message translates to:
  /// **'Keep separate'**
  String get guestMemoryKeep;

  /// Guest memory question and memory screen: button that moves the memory.
  ///
  /// In en, this message translates to:
  /// **'Move to my account'**
  String get guestMemoryMove;

  /// Shown after the guest memory has moved.
  ///
  /// In en, this message translates to:
  /// **'The guest memory is now in your account.'**
  String get guestMemoryMoved;

  /// Shown when the move was interrupted; the app finishes it by itself.
  ///
  /// In en, this message translates to:
  /// **'The move isn’t finished yet. LifeOS will complete it by itself.'**
  String get guestMemoryUnfinished;

  /// Shown when the move could not start.
  ///
  /// In en, this message translates to:
  /// **'Nothing was moved. You can try again in Settings.'**
  String get guestMemoryNotMoved;

  /// Title of the card on the memory screen while the guest memory can still move.
  ///
  /// In en, this message translates to:
  /// **'Memory in the guest area'**
  String get guestMemoryCardTitle;

  /// No description provided for @pw2TermsPricePeriod.
  ///
  /// In en, this message translates to:
  /// **'{price} per month'**
  String pw2TermsPricePeriod(String price);

  /// No description provided for @pw2TermsRenewal.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically every month until you cancel.'**
  String get pw2TermsRenewal;

  /// No description provided for @pw2TermsTrialEnd.
  ///
  /// In en, this message translates to:
  /// **'If the store offers you a free trial, it becomes a paid monthly subscription when it ends, unless you cancel in time: at least 24 hours before the end on the App Store, before the end on Google Play.'**
  String get pw2TermsTrialEnd;

  /// No description provided for @pw2TermsCancel.
  ///
  /// In en, this message translates to:
  /// **'You can cancel at any time under Subscriptions in the App Store or Google Play. Removing the app does not cancel the subscription.'**
  String get pw2TermsCancel;

  /// No description provided for @pw2TermsImmediateStart.
  ///
  /// In en, this message translates to:
  /// **'By buying, you ask for Premium to start immediately. Where the law provides for it, your right of withdrawal may then no longer apply. Your mandatory rights remain unaffected.'**
  String get pw2TermsImmediateStart;

  /// No description provided for @aiDailyLimitNote.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} AI requests a day.'**
  String aiDailyLimitNote(int count);

  /// No description provided for @rk1Title.
  ///
  /// In en, this message translates to:
  /// **'Your recovery code'**
  String get rk1Title;

  /// No description provided for @rk1Why.
  ///
  /// In en, this message translates to:
  /// **'With this code you can open your synced data on a new phone, even if your old one is gone.'**
  String get rk1Why;

  /// No description provided for @rk1Keep.
  ///
  /// In en, this message translates to:
  /// **'Write the code on paper and keep it somewhere other than your phone. A password manager that you can also open without this phone works too.'**
  String get rk1Keep;

  /// No description provided for @rk1Avoid.
  ///
  /// In en, this message translates to:
  /// **'Do not take a screenshot, do not keep the code in a note on this phone and do not send it to anyone. Nobody from our team will ever ask you for it.'**
  String get rk1Avoid;

  /// No description provided for @rk1Lost.
  ///
  /// In en, this message translates to:
  /// **'If you lose the code but your data still opens on one of your phones, create a new code there. If you have no such phone either, nobody can open your synced data, not even us.'**
  String get rk1Lost;

  /// No description provided for @rk1Seen.
  ///
  /// In en, this message translates to:
  /// **'If someone else may have seen the code, create a new one right away and change your account password. The old code can still work for at least a week, but only together with access to your account. If someone has already copied your data, that copy cannot be taken back.'**
  String get rk1Seen;

  /// No description provided for @rk1Confirm.
  ///
  /// In en, this message translates to:
  /// **'Enter the code once more so we can check that you have written it down correctly. Sync starts only after that.'**
  String get rk1Confirm;

  /// No description provided for @rk1Invalid.
  ///
  /// In en, this message translates to:
  /// **'That does not look like a recovery code. Check it and try again.'**
  String get rk1Invalid;

  /// No description provided for @rk1Newer.
  ///
  /// In en, this message translates to:
  /// **'This code was made by a newer version of LifeOS. Update the app on this phone and try again.'**
  String get rk1Newer;

  /// No description provided for @syncNeedsPairing.
  ///
  /// In en, this message translates to:
  /// **'Your account already has encrypted data. To open it on this phone, approve this phone on a phone that already syncs, or enter your recovery code. Nothing was changed or sent.'**
  String get syncNeedsPairing;

  /// No description provided for @syncRootConflict.
  ///
  /// In en, this message translates to:
  /// **'This phone holds a different key than your account. Sync has stopped so that nothing is overwritten. Your data on this phone stays.'**
  String get syncRootConflict;

  /// No description provided for @pairingCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a new phone?'**
  String get pairingCompareTitle;

  /// No description provided for @pairingCompareBody.
  ///
  /// In en, this message translates to:
  /// **'“{device}” asks to open your synced data. Say yes only if that phone shows the same code: {code}'**
  String pairingCompareBody(Object code, Object device);

  /// No description provided for @pairingRefusedUsed.
  ///
  /// In en, this message translates to:
  /// **'This request was already used. Start again on the new phone.'**
  String get pairingRefusedUsed;

  /// No description provided for @pairingRefusedExpired.
  ///
  /// In en, this message translates to:
  /// **'This request has expired. Start again on the new phone.'**
  String get pairingRefusedExpired;

  /// No description provided for @pairingRefusedChanged.
  ///
  /// In en, this message translates to:
  /// **'Something in this request has changed, so nothing was shared. Start again on the new phone.'**
  String get pairingRefusedChanged;

  /// No description provided for @pairingRefusedForeign.
  ///
  /// In en, this message translates to:
  /// **'This request belongs to another account.'**
  String get pairingRefusedForeign;

  /// No description provided for @pairingRefusedRepeated.
  ///
  /// In en, this message translates to:
  /// **'This phone already has access to your synced data.'**
  String get pairingRefusedRepeated;

  /// No description provided for @pairingRefusedNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Nothing was shared because the codes were not confirmed.'**
  String get pairingRefusedNotConfirmed;

  /// L2-061: name of a field of a model row.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get aiSourceFieldAmount;

  /// L2-061: name of a field of a model row.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get aiSourceFieldCurrency;

  /// L2-061: name of a field of a model row.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get aiSourceFieldUnit;

  /// L2-061: name of a field of a model row.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get aiSourceFieldType;

  /// L2-061: name of a field of a model row.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get aiSourceFieldPerson;

  /// L2-061: name of a field of a model row.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get aiSourceFieldDay;

  /// L2-061: name of a field of a model row.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get aiSourceFieldTime;

  /// L2-061: a field of a model row has no source in the person's text.
  ///
  /// In en, this message translates to:
  /// **'{field}: not in your words'**
  String aiSourceNotInText(String field);

  /// L2-061: button that confirms one field of a model row.
  ///
  /// In en, this message translates to:
  /// **'Confirm {field}: {value}'**
  String aiSourceConfirm(String field, String value);

  /// L2-061: a model row came from an order to the assistant inside the text.
  ///
  /// In en, this message translates to:
  /// **'Not saved: this part gives the assistant orders'**
  String get aiSourceRefused;

  /// Reply when the typed text is a plan, wish or condition; nothing is saved.
  ///
  /// In en, this message translates to:
  /// **'That sounds like a plan, so nothing was saved. Write it again once it has happened.'**
  String get routePlanNotSaved;

  /// Reply when the typed text says something did not happen; nothing is saved.
  ///
  /// In en, this message translates to:
  /// **'You said it did not happen, so nothing was saved.'**
  String get routeNegationNotSaved;

  /// Reply when the typed text asks to change an earlier entry that cannot be named from the text; nothing new is saved.
  ///
  /// In en, this message translates to:
  /// **'To change an earlier entry, open it and correct or delete it there. Nothing new was saved.'**
  String get routeChangeAsk;

  /// Chat reply, AI off, when the typed text holds a question; the question part is not saved.
  ///
  /// In en, this message translates to:
  /// **'I can\'t answer questions while AI is off. Nothing was saved from the question.'**
  String get routeQuestionOffline;

  /// Story confirm strip: choice of workout kind, running, cycling, swimming and similar.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get storyWorkoutCardio;

  /// Story confirm strip: choice of workout kind, stretching, yoga, pilates.
  ///
  /// In en, this message translates to:
  /// **'Stretching'**
  String get storyWorkoutStretch;

  /// Story confirm strip: choice of workout kind, weights and strength training.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get storyWorkoutStrength;

  /// Story confirm strip: choice of workout kind, any other sport or workout.
  ///
  /// In en, this message translates to:
  /// **'Other workout'**
  String get storyWorkoutOther;

  /// Story confirm strip: choice of meal, breakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get storyMealBreakfast;

  /// Story confirm strip: choice of meal, lunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get storyMealLunch;

  /// Story confirm strip: choice of meal, dinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get storyMealDinner;

  /// Story confirm strip: choice of meal, snack between meals.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get storyMealSnack;

  /// Story confirm strip: choice of body measure, weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get storyBodyWeight;

  /// Story confirm strip: choice of body measure, body fat percentage.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get storyBodyFat;

  /// Story confirm strip: choice of body measure, waist circumference.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get storyBodyWaist;

  /// Story confirm strip: choice of body measure, hip circumference.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get storyBodyHips;

  /// Story confirm strip: choice of body measure, chest circumference.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get storyBodyChest;

  /// Story confirm strip: choice of body measure, neck circumference.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get storyBodyNeck;

  /// Story confirm strip: choice of pulse measure, a pulse (heart rate).
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get storyVitalsPulse;

  /// Story confirm strip: choice of pulse measure, a resting pulse.
  ///
  /// In en, this message translates to:
  /// **'Resting pulse'**
  String get storyVitalsRestingPulse;

  /// Story confirm strip: a blood pressure reading (upper and lower number).
  ///
  /// In en, this message translates to:
  /// **'Blood pressure'**
  String get storyVitalsPressure;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get srcStateNotConnected;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get srcStateReading;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get srcStateOk;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Read in part: some types are not allowed'**
  String get srcStatePartial;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Access refused'**
  String get srcStateRefused;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Access taken back'**
  String get srcStateRevoked;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get srcStateCancelled;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Could not read'**
  String get srcStateError;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get srcStatePaused;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get srcNeverRead;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Last read: {time}'**
  String srcLastRead(String time);

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'New {newCount} · Saved before {known} · To check {conflicts} · Not read {rejects}'**
  String srcCounts(int newCount, int known, int conflicts, int rejects);

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Undone by you: {count}'**
  String srcUndone(int count);

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Read now'**
  String get srcReadNow;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get srcPause;

  /// L2-151: source status row above the confirm strip.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get srcForget;

  /// Chat suggestion strip: a measurement (tracker) with the same name already exists, so the suggested new one cannot be added.
  ///
  /// In en, this message translates to:
  /// **'You already have a measurement with this name. Nothing new is added.'**
  String get storyTrackerExists;

  /// Chat suggestion strip: the person's existing measurement with this name uses a different unit than the one in the sentence.
  ///
  /// In en, this message translates to:
  /// **'Your measurement with this name uses another unit. Check the unit.'**
  String get storyTrackerUnitDiffers;

  /// Chat suggestion strip: the person's measurements could not be read now, so a new one cannot be added yet.
  ///
  /// In en, this message translates to:
  /// **'Your measurements could not be read just now, so this one cannot be added yet.'**
  String get storyTrackerUnchecked;

  /// Chat suggestion strip: the person has as many active measurements as allowed; archiving one frees a place.
  ///
  /// In en, this message translates to:
  /// **'You have reached the number of active measurements. Archive one to add another.'**
  String get storyTrackerLimit;

  /// Suggestion bubble of the chat that shows an example story; the example is never saved.
  ///
  /// In en, this message translates to:
  /// **'Example, nothing is saved: {text}'**
  String storyBubbleExample(String text);

  /// Tooltip of the close button of a chat suggestion bubble; a closed bubble is not shown again.
  ///
  /// In en, this message translates to:
  /// **'Close suggestion'**
  String get storyBubbleClose;

  /// Origin line of a record saved from the story: storyOriginTitle.
  ///
  /// In en, this message translates to:
  /// **'From your words'**
  String get storyOriginTitle;

  /// Origin line of a record saved from the story: storyOriginSaid.
  ///
  /// In en, this message translates to:
  /// **'In your words'**
  String get storyOriginSaid;

  /// Origin line of a record saved from the story: storyOriginFromSource.
  ///
  /// In en, this message translates to:
  /// **'From a connected source'**
  String get storyOriginFromSource;

  /// Origin line of a record saved from the story: storyOriginInferred.
  ///
  /// In en, this message translates to:
  /// **'Some values filled in by the app'**
  String get storyOriginInferred;

  /// Origin line of a record saved from the story: storyOriginComputed.
  ///
  /// In en, this message translates to:
  /// **'Made by the app from other records'**
  String get storyOriginComputed;

  /// Origin line of a record saved from the story: storyOriginUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Saved without asking'**
  String get storyOriginUnconfirmed;

  /// Routine kind of the story strip: storyRoutineStateDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get storyRoutineStateDone;

  /// Routine kind of the story strip: storyRoutineStateSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get storyRoutineStateSkipped;

  /// Routine kind of the story strip: storyRoutineFreqDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get storyRoutineFreqDaily;

  /// Routine kind of the story strip: storyRoutineFreqWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get storyRoutineFreqWeekdays;

  /// Routine kind of the story strip: storyRoutineFreqDays.
  ///
  /// In en, this message translates to:
  /// **'Certain days'**
  String get storyRoutineFreqDays;

  /// Routine kind of the story strip: storyRoutineMinutesRange.
  ///
  /// In en, this message translates to:
  /// **'Minutes must be a whole number from 1 to 1440.'**
  String get storyRoutineMinutesRange;

  /// Routine kind of the story strip: storyRoutineTimeNotATime.
  ///
  /// In en, this message translates to:
  /// **'That is not a time of day.'**
  String get storyRoutineTimeNotATime;

  /// Routine kind of the story strip: storyRoutineDaysAsked.
  ///
  /// In en, this message translates to:
  /// **'Which days?'**
  String get storyRoutineDaysAsked;

  /// Routine kind of the story strip: storyRoutineWhich.
  ///
  /// In en, this message translates to:
  /// **'Which routine? None of yours matched these words.'**
  String get storyRoutineWhich;

  /// Confirm strip: button that saves exactly this one item.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get stripSave;

  /// Confirm strip: button that saves nothing for this item.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get stripDrop;

  /// Confirm strip: button that opens the editor of a field.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get stripFix;

  /// Button that takes back a record that was just saved.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get stripUndo;

  /// Confirm strip: an item that was undone can be saved again.
  ///
  /// In en, this message translates to:
  /// **'Save again'**
  String get stripSaveAgain;

  /// Confirm strip: state line of a saved item.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get stripSaved;

  /// Confirm strip: state line of an item the strip saved by itself because the confirm switch is off; the undo button stays.
  ///
  /// In en, this message translates to:
  /// **'Saved without asking'**
  String get stripSavedWithoutAsking;

  /// Confirm strip: state line of a dropped item.
  ///
  /// In en, this message translates to:
  /// **'Dropped, nothing saved'**
  String get stripDropped;

  /// Confirm strip: state line after an undo.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get stripUndone;

  /// Confirm strip: the values came only from words that give orders to the assistant; never saved.
  ///
  /// In en, this message translates to:
  /// **'Not saved: these values came from instructions, not from what you said.'**
  String get stripRefused;

  /// Confirm strip: the save did not finish; trying again cannot save it twice.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet. Try again; it cannot be saved twice.'**
  String get stripFailed;

  /// Confirm strip: a field the text did not say; it must be filled before saving.
  ///
  /// In en, this message translates to:
  /// **'not said'**
  String get stripAsked;

  /// Confirm strip: a field value is not valid; {field} is the field name.
  ///
  /// In en, this message translates to:
  /// **'Check {field}'**
  String stripCheckField(String field);

  /// Confirm strip: switch to another reading of the same words; {n} of {m}.
  ///
  /// In en, this message translates to:
  /// **'Other reading ({n} of {m})'**
  String stripOtherReading(int n, int m);

  /// Confirm strip: the item looks like a record that is already saved; {summary} is that record in short words.
  ///
  /// In en, this message translates to:
  /// **'Already saved: {summary}'**
  String stripAlreadySaved(String summary);

  /// Choice for a double: keep only the saved record.
  ///
  /// In en, this message translates to:
  /// **'Keep the saved one'**
  String get stripKeepExisting;

  /// Choice for a double: save this one as well.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get stripKeepBoth;

  /// Choice for a double: change the saved record to this one.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get stripReplace;

  /// Confirm strip: the currency cannot be known from the words; the item is not saved.
  ///
  /// In en, this message translates to:
  /// **'The currency is not clear, so this is not saved.'**
  String get stripCurrencyUnclear;

  /// Confirm strip: the item comes from another app or a file; {source} is its name.
  ///
  /// In en, this message translates to:
  /// **'From {source}'**
  String stripFromSource(String source);

  /// Confirm strip: the same item was already saved once; nothing new was written.
  ///
  /// In en, this message translates to:
  /// **'Already saved once; nothing new was saved.'**
  String get stripNoteDuplicate;

  /// Confirm strip: another account is open now; nothing was changed.
  ///
  /// In en, this message translates to:
  /// **'Another account is open now; nothing was changed.'**
  String get stripNoteForeignOwner;

  /// Confirm strip: saving from the strip is not available on this phone yet; nothing was saved.
  ///
  /// In en, this message translates to:
  /// **'Saving here is not ready on this phone yet; nothing was saved.'**
  String get stripNoteNoGate;

  /// Confirm strip: the record was changed after saving; undo would overwrite that, so nothing was changed.
  ///
  /// In en, this message translates to:
  /// **'This record was changed after saving; nothing was undone.'**
  String get stripNoteInterfered;

  /// Confirm strip: too late to undo here.
  ///
  /// In en, this message translates to:
  /// **'It is too late to undo this here.'**
  String get stripNoteExpired;

  /// Confirm strip: a value is not valid, so nothing was saved.
  ///
  /// In en, this message translates to:
  /// **'A value is not valid; nothing was saved.'**
  String get stripNoteRejected;

  /// Confirm strip: a part of the answer was not understood; nothing was saved from it.
  ///
  /// In en, this message translates to:
  /// **'Not understood; nothing was saved from it.'**
  String get stripNoteNotUnderstood;

  /// Confirm strip: name of an expense item.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get stripKindExpense;

  /// Confirm strip: name of a measurement item (water, sleep, weight).
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get stripKindMeasure;

  /// Field name: amount of money.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get stripFieldAmount;

  /// Field name: the day of a record.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get stripFieldDay;

  /// Field name: the time of a record.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get stripFieldTime;

  /// Field name: the measured value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get stripFieldValue;

  /// Field name: a short note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get stripFieldNote;

  /// Field name: currency code such as EUR.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get stripCurrency;

  /// Editor: the typed value is not valid.
  ///
  /// In en, this message translates to:
  /// **'That is not a valid value.'**
  String get stripInvalid;

  /// Editor: close without a change.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get stripFixCancel;

  /// Editor: take the typed value.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stripFixDone;

  /// Chat: after the undo button, {n} records of this card were taken back.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Undone: 1 record was taken back.} other{Undone: {n} records were taken back.}}'**
  String chatUndone(int n);

  /// Chat: button that processes a pending note again as a new card; nothing is saved before the person approves the card.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get chatSendNoteAgain;

  /// Chat: a pending note whose saving had started when the app closed; it may already be saved and is not saved again by itself.
  ///
  /// In en, this message translates to:
  /// **'This note may already be saved (the app closed while saving it): \"{text}\". Check it, then send it again or delete it.'**
  String chatPendingMaybeSaved(String text);

  /// Confirm strip: on an item merged from two messages, takes the other message's reading out as its own item so both can be kept; nothing is saved.
  ///
  /// In en, this message translates to:
  /// **'Keep separately'**
  String get stripKeepSeparately;

  /// L2-070: confirm strip item of a finance rule from chat: shop words and the category new movements get.
  ///
  /// In en, this message translates to:
  /// **'Rule: {pattern} → {category}'**
  String storyFinanceRuleTitle(String pattern, String category);

  /// L2-070: preview of a finance rule before it can be saved: saved movements whose note holds the words, and how many are already in the category.
  ///
  /// In en, this message translates to:
  /// **'Saved movements with these words: {matching}. Already in this category: {already}.'**
  String storyFinanceRulePreview(int matching, int already);

  /// L2-070: saved movements the rule meets that stand in another category; they are listed for review and not changed.
  ///
  /// In en, this message translates to:
  /// **'In another category, left as they are for you to review: {count}'**
  String storyFinanceRuleReview(int count);

  /// L2-070: a finance rule only categorizes new movements; saved ones are not changed.
  ///
  /// In en, this message translates to:
  /// **'Only new movements get this category; saved ones do not change.'**
  String get storyFinanceRuleNewOnly;

  /// L2-070: a finance rule cannot be saved before its preview was shown for exactly these words.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet: first look at the preview of this rule.'**
  String get storyFinanceRuleNoPreview;

  /// L2-070: the same words already have an enabled rule to another category; the person settles it first.
  ///
  /// In en, this message translates to:
  /// **'These words already go to another category. Keep one rule first.'**
  String get storyFinanceRuleConflict;

  /// L2-070: the rule's words name no shop; a rule on every movement is not made.
  ///
  /// In en, this message translates to:
  /// **'Name a shop or a word of the note; a rule for every movement is not made.'**
  String get storyFinanceRuleTooGeneral;

  /// L2-071: confirm strip item of a budget from chat: the category and its monthly limit (amount with currency, already formatted).
  ///
  /// In en, this message translates to:
  /// **'Budget: {category} · {amount} a month'**
  String storyBudgetTitle(String category, String amount);

  /// L2-071: a budget saves only the limit; what was really spent is counted from the person's own movements.
  ///
  /// In en, this message translates to:
  /// **'Only the limit is saved; your spending is counted from your movements.'**
  String get storyBudgetLimitOnly;

  /// L2-071: the sentence named another period (day, week, year); budgets are kept per month, the amount is not converted, so the item cannot be saved as it is.
  ///
  /// In en, this message translates to:
  /// **'Budgets are kept per month. Give the monthly amount; nothing is converted for you.'**
  String get storyBudgetMonthOnly;

  /// L2-071: the category already has a budget; the person replaces it or keeps it. A second budget for the same category is not made.
  ///
  /// In en, this message translates to:
  /// **'{category} already has a budget. Replace it or keep it; a second one is not made.'**
  String storyBudgetExists(String category);

  /// L2-072: confirm strip item of a savings goal from chat: the goal's name and its target (amount with currency, already formatted).
  ///
  /// In en, this message translates to:
  /// **'Savings goal: {name} · {amount}'**
  String storyFinanceGoalTitle(String name, String amount);

  /// L2-072: the goal is saved among the money goals only, never among the person's life goals.
  ///
  /// In en, this message translates to:
  /// **'Saved to your money goals, not to your life goals.'**
  String get storyFinanceGoalApart;

  /// L2-072: the saved goal is kept in its own currency; a change told in another currency is not made and nothing is converted.
  ///
  /// In en, this message translates to:
  /// **'This goal is kept in {currency}. A change in another currency is not made, and nothing is converted.'**
  String storyFinanceGoalCurrencyKept(String currency);

  /// L2-072: a goal of this name already exists; the person replaces its target or keeps it. A second goal of the same name is not made.
  ///
  /// In en, this message translates to:
  /// **'{name} already has a savings goal. Replace it or keep it; a second one is not made.'**
  String storyFinanceGoalExists(String name);

  /// Chat suggestion strip: a category or measurement with the same name already exists, so the suggested new category cannot be added.
  ///
  /// In en, this message translates to:
  /// **'You already have a category with this name. Nothing new is added.'**
  String get storyCategoryExists;

  /// Chat suggestion strip: the person's categories could not be read now, so a new one cannot be added yet.
  ///
  /// In en, this message translates to:
  /// **'Your categories could not be read just now, so this one cannot be added yet.'**
  String get storyCategoryUnchecked;

  /// Chat suggestion strip: the person has as many active categories and measurements as allowed; archiving one frees a place.
  ///
  /// In en, this message translates to:
  /// **'You have reached the number of active categories. Archive one to add another.'**
  String get storyCategoryLimit;

  /// Chat suggestion strip: the category named for a plan is not one of the person's categories; a plan is only added to an existing category.
  ///
  /// In en, this message translates to:
  /// **'You have no category with this name. A plan is added only to a category you already have.'**
  String get storyPlanCategoryNotFound;

  /// Chat suggestion strip: the person's categories and plans could not be read now, so the plan cannot be added yet.
  ///
  /// In en, this message translates to:
  /// **'Your categories and plans could not be read just now, so this plan cannot be added yet.'**
  String get storyPlanUnchecked;

  /// Chat suggestion strip: the same plan (same category, how often and words) already exists.
  ///
  /// In en, this message translates to:
  /// **'You already have this plan. Nothing new is added.'**
  String get storyPlanExists;

  /// No description provided for @settingsDeleteNotDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Account deletion not confirmed'**
  String get settingsDeleteNotDoneTitle;

  /// No description provided for @settingsDeleteNotDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Deletion on our server failed or could not be confirmed. Your records on this phone were not erased; only keys you had entered yourself for outside data services were removed, so add them again if you use them. Your account and its data on our server are most likely still there too, unless the server had already deleted all or part of them before the connection dropped or its answer arrived. Try again later. If it keeps failing, write to support.'**
  String get settingsDeleteNotDoneBody;

  /// No description provided for @settingsDeleteUnconfirmedSnack.
  ///
  /// In en, this message translates to:
  /// **'The deletion could not be confirmed. Your data on this phone stays: nothing is erased until our server confirms the deletion, and the app asks it again the next time it starts, as long as you are still signed in to this account. Try again. Keys you entered yourself for outside data services may already be removed.'**
  String get settingsDeleteUnconfirmedSnack;

  /// No description provided for @ageGateEraseGuestData.
  ///
  /// In en, this message translates to:
  /// **'Erase my data on this phone'**
  String get ageGateEraseGuestData;

  /// No description provided for @guestEraseDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase data on this phone'**
  String get guestEraseDialogTitle;

  /// No description provided for @guestEraseDialogIntro.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in, so there is no account to delete. Your records are only on this phone. If you erase them:'**
  String get guestEraseDialogIntro;

  /// No description provided for @guestEraseDialogBulletRecords.
  ///
  /// In en, this message translates to:
  /// **'• Your records in the app on this phone are erased, and so are keys you entered yourself for outside data services.'**
  String get guestEraseDialogBulletRecords;

  /// No description provided for @guestEraseDialogBulletBackups.
  ///
  /// In en, this message translates to:
  /// **'• The app\'s own backups on this phone may be erased too.'**
  String get guestEraseDialogBulletBackups;

  /// No description provided for @guestEraseButton.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get guestEraseButton;

  /// No description provided for @guestErasedSnack.
  ///
  /// In en, this message translates to:
  /// **'Your records on this phone were erased.'**
  String get guestErasedSnack;

  /// No description provided for @guestEraseFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Erasing did not finish. Part of the data may already be gone. Try again.'**
  String get guestEraseFailedSnack;

  /// No description provided for @settingsDeleteOtherAccountNow.
  ///
  /// In en, this message translates to:
  /// **'Another account is signed in now, so the deletion did not continue.'**
  String get settingsDeleteOtherAccountNow;

  /// L2-073: confirm strip item of a subscription from chat: its name, amount (with currency, already formatted) and period (already a word).
  ///
  /// In en, this message translates to:
  /// **'Subscription: {name} · {amount} / {period}'**
  String storySubscriptionTitle(String name, String amount, String period);

  /// L2-073: the sentence told an expected renewal; it is saved as the subscription's next charge, never as a payment or spending.
  ///
  /// In en, this message translates to:
  /// **'An expected renewal, not a payment: nothing is counted as spent.'**
  String get storySubscriptionRenewal;

  /// L2-073: a subscription of this name is already saved; the person replaces its amount and day or keeps it. A second one is not made.
  ///
  /// In en, this message translates to:
  /// **'{name} is already saved. Replace its amount and day or keep it; a second one is not made.'**
  String storySubscriptionExists(String name);

  /// L2-073: no charge day was said; the day stays empty, it is never guessed.
  ///
  /// In en, this message translates to:
  /// **'No charge day was said; it stays empty until you give one.'**
  String get storySubscriptionNoDay;

  /// L2-079: confirm strip item of a portfolio holding from chat: its name and the quantity told (already formatted, with gram for gold).
  ///
  /// In en, this message translates to:
  /// **'Holding: {name} · {quantity}'**
  String storyPortfolioTitle(String name, String quantity);

  /// L2-079: the money of a holding is only the amount the person told (paid per unit, in all, or worth); the app looks up no market price and claims none.
  ///
  /// In en, this message translates to:
  /// **'This is the amount you told. LifeOS looks up no market price.'**
  String get storyPortfolioToldValue;

  /// L2-079: the portfolio is kept in one currency (the profile currency); an amount in another currency cannot be saved and is not converted.
  ///
  /// In en, this message translates to:
  /// **'Your portfolio is kept in {currency}. Give the amount in {currency}; nothing is converted.'**
  String storyPortfolioOtherCurrency(String currency);

  /// L2-079: a holding of the same name is already saved; the person replaces the told values or keeps it. A second one is not made.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in your portfolio. Replace what you told or keep it; a second one is not made.'**
  String storyPortfolioExists(String name);

  /// L2-067: confirm strip item of a thing bought now (a vehicle, an appliance, electronics), with the name from the person's words.
  ///
  /// In en, this message translates to:
  /// **'New thing: {name}'**
  String storyAssetThingTitle(String name);

  /// L2-067: confirm strip item of a warranty end date of a saved thing; the date is already formatted.
  ///
  /// In en, this message translates to:
  /// **'Warranty of {name} until {date}'**
  String storyAssetWarrantyTitle(String name, String date);

  /// L2-067: confirm strip item of a maintenance reminder of a saved thing; due is the formatted day or distance.
  ///
  /// In en, this message translates to:
  /// **'Reminder for {name}: {due}'**
  String storyAssetReminderTitle(String name, String due);

  /// L2-067: the words name two or more of the person's things (or none by name); the person chooses which one. Nothing is saved before.
  ///
  /// In en, this message translates to:
  /// **'Which of your things is it? Nothing is saved until you choose one.'**
  String get storyAssetChooseThing;

  /// L2-067: the person has no saved thing a warranty date or reminder could go to; nothing was saved.
  ///
  /// In en, this message translates to:
  /// **'None of your things fits. Add the thing first; nothing was saved.'**
  String get storyAssetNoThing;

  /// L2-067: the thing already has an open reminder of this kind; replace its date or keep it. A second one is not made.
  ///
  /// In en, this message translates to:
  /// **'{name} already has this reminder. Replace its date or keep it; a second one is not made.'**
  String storyAssetOneReminder(String name);

  /// Chat suggestion strip, study session: what was studied is a course, a class or a lesson.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get storyStudyTypeCourse;

  /// Chat suggestion strip, study session: what was studied is a book that was read.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get storyStudyTypeBook;

  /// Chat suggestion strip, study session: the course or book name is longer than 80 characters and must be shortened before saving.
  ///
  /// In en, this message translates to:
  /// **'This name is too long. Use at most 80 characters.'**
  String get storyStudyNameTooLong;

  /// L2-155: why a statement file was not read, under its source status row.
  ///
  /// In en, this message translates to:
  /// **'Choose how this statement shows money out: with a minus or with a plus.'**
  String get srcErrSignRule;

  /// L2-155: why a statement file was not read, under its source status row.
  ///
  /// In en, this message translates to:
  /// **'Choose the currency of this statement.'**
  String get srcErrCurrency;

  /// L2-155: why a statement file was not read, under its source status row.
  ///
  /// In en, this message translates to:
  /// **'This file is protected with a password. Nothing was read.'**
  String get srcErrEncrypted;

  /// L2-155: why a statement file was not read, under its source status row.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read as a statement. Nothing changed.'**
  String get srcErrNotStatement;

  /// L2-155: why a statement file was not read, under its source status row.
  ///
  /// In en, this message translates to:
  /// **'This PDF has no text, it looks like a scan. Nothing was read.'**
  String get srcErrNoTextPdf;

  /// L2-155: why a statement file was not read, under its source status row.
  ///
  /// In en, this message translates to:
  /// **'This file is too large. Nothing was read.'**
  String get srcErrTooLarge;

  /// L2-155: why a statement file was not read, under its source status row: the file names no account and none was chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose which account this statement belongs to.'**
  String get srcErrAccount;

  /// L2-155: why a statement file was not read, under its source status row: the order of day and month in its dates is not clear.
  ///
  /// In en, this message translates to:
  /// **'Choose how the dates of this statement are written: day first or month first.'**
  String get srcErrDateOrder;

  /// Chat suggestion strip, task: the task is still to be done (open).
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get storyTaskStateOpen;

  /// Chat suggestion strip, task: the task is done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get storyTaskStateDone;

  /// Chat suggestion strip, task: the due day of a task to do lies before the day the message was written; the person picks that day or a later one.
  ///
  /// In en, this message translates to:
  /// **'This day is before the day you wrote it. Choose that day or a later one.'**
  String get storyTaskDayPast;

  /// Chat suggestion strip, task: the chosen day is not in the week the message named; the person picks a day of that week.
  ///
  /// In en, this message translates to:
  /// **'This day is not in the week you named. Choose a day of that week.'**
  String get storyTaskDayWeek;

  /// Chat suggestion strip, task: a done sentence with a general verb (like "I did", "I got") is saved only as the close of a matching open task; none matches, so nothing is saved.
  ///
  /// In en, this message translates to:
  /// **'This is saved only when it finishes one of your open tasks.'**
  String get storyTaskCloseOnly;

  /// No description provided for @recordsPdfButton.
  ///
  /// In en, this message translates to:
  /// **'Create readable PDF'**
  String get recordsPdfButton;

  /// No description provided for @recordsPdfHint.
  ///
  /// In en, this message translates to:
  /// **'Or get all your records as one PDF to read or print: grouped by kind and day, free and not encrypted.'**
  String get recordsPdfHint;

  /// No description provided for @recordsPdfExportRow.
  ///
  /// In en, this message translates to:
  /// **'Readable PDF of all my records (free)'**
  String get recordsPdfExportRow;

  /// No description provided for @recordsPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'My records'**
  String get recordsPdfTitle;

  /// No description provided for @recordsPdfFileIntro.
  ///
  /// In en, this message translates to:
  /// **'This file holds your own records from LifeOS. It is not encrypted: keep it somewhere safe.'**
  String get recordsPdfFileIntro;

  /// No description provided for @recordsPdfCreatedOn.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String recordsPdfCreatedOn(String date);

  /// No description provided for @recordsPdfContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get recordsPdfContents;

  /// No description provided for @recordsPdfRecordCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} record} other{{count} records}}'**
  String recordsPdfRecordCount(int count);

  /// No description provided for @recordsPdfGroupProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get recordsPdfGroupProfile;

  /// No description provided for @recordsPdfGroupToday.
  ///
  /// In en, this message translates to:
  /// **'Days, notes and summaries'**
  String get recordsPdfGroupToday;

  /// No description provided for @recordsPdfGroupRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines and habits'**
  String get recordsPdfGroupRoutines;

  /// No description provided for @recordsPdfGroupGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get recordsPdfGroupGoals;

  /// No description provided for @recordsPdfGroupHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get recordsPdfGroupHealth;

  /// No description provided for @recordsPdfGroupNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get recordsPdfGroupNutrition;

  /// No description provided for @recordsPdfGroupEducation.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get recordsPdfGroupEducation;

  /// No description provided for @recordsPdfGroupFinance.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get recordsPdfGroupFinance;

  /// No description provided for @recordsPdfGroupBelongings.
  ///
  /// In en, this message translates to:
  /// **'Belongings and vehicles'**
  String get recordsPdfGroupBelongings;

  /// No description provided for @recordsPdfGroupMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get recordsPdfGroupMemory;

  /// No description provided for @recordsPdfGroupRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get recordsPdfGroupRecords;

  /// No description provided for @recordsPdfGroupSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get recordsPdfGroupSettings;

  /// No description provided for @recordsPdfGroupHistory.
  ///
  /// In en, this message translates to:
  /// **'History and kept copies'**
  String get recordsPdfGroupHistory;

  /// No description provided for @recordsPdfGroupOther.
  ///
  /// In en, this message translates to:
  /// **'Other records'**
  String get recordsPdfGroupOther;

  /// No description provided for @recordsPdfNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get recordsPdfNoDate;

  /// No description provided for @recordsPdfDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get recordsPdfDeleted;

  /// No description provided for @recordsPdfNotInFile.
  ///
  /// In en, this message translates to:
  /// **'not in this file'**
  String get recordsPdfNotInFile;

  /// No description provided for @recordsPdfBinary.
  ///
  /// In en, this message translates to:
  /// **'file content (in the ZIP export)'**
  String get recordsPdfBinary;

  /// No description provided for @recordsPdfUnreadableValue.
  ///
  /// In en, this message translates to:
  /// **'could not be read (in the ZIP export)'**
  String get recordsPdfUnreadableValue;

  /// No description provided for @recordsPdfUnmapped.
  ///
  /// In en, this message translates to:
  /// **'These kinds have no place yet; their records are under \"Other records\":'**
  String get recordsPdfUnmapped;

  /// No description provided for @recordsPdfIncomplete.
  ///
  /// In en, this message translates to:
  /// **'These kinds could not be read and are not in this file:'**
  String get recordsPdfIncomplete;

  /// No description provided for @recordsPdfYes.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get recordsPdfYes;

  /// No description provided for @recordsPdfNo.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get recordsPdfNo;

  /// No description provided for @recordsPdfScriptNote.
  ///
  /// In en, this message translates to:
  /// **'Some text uses a script this PDF cannot draw. The readable ZIP export holds it exactly.'**
  String get recordsPdfScriptNote;

  /// No description provided for @searchTabRecords.
  ///
  /// In en, this message translates to:
  /// **'History ({count})'**
  String searchTabRecords(int count);

  /// No description provided for @searchRecordGone.
  ///
  /// In en, this message translates to:
  /// **'This record can no longer be shown.'**
  String get searchRecordGone;

  /// No description provided for @searchRecordRelated.
  ///
  /// In en, this message translates to:
  /// **'Related records'**
  String get searchRecordRelated;

  /// Sum of the found records, computed again from them; amount is a formatted money value.
  ///
  /// In en, this message translates to:
  /// **'Total of these records: {amount}'**
  String searchAnswerTotal(String amount);

  /// Button on a saved record that opens the list of what the story saved from the person's words.
  ///
  /// In en, this message translates to:
  /// **'Saved from your words'**
  String get storyHistoryOpen;

  /// Title of the screen listing records saved from the person's words.
  ///
  /// In en, this message translates to:
  /// **'Saved from your words'**
  String get storyHistoryTitle;

  /// Empty state of that screen.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been saved from your words yet.'**
  String get storyHistoryEmpty;

  /// State of a record: saved as said.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get storyHistorySaved;

  /// State of a record: corrected later.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get storyHistoryChanged;

  /// State of a record: deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get storyHistoryDeleted;

  /// Button and dialog title: correct a saved record.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get storyHistoryCorrect;

  /// Question before a saved record is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete this record? You can undo it right after.'**
  String get storyHistoryDeleteAsk;

  /// Short note after a correction or deletion was saved.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get storyHistoryDone;

  /// Note when a correction or deletion could not be saved.
  ///
  /// In en, this message translates to:
  /// **'This could not be changed. Nothing was saved.'**
  String get storyHistoryNotDone;

  /// Note when an undo was refused because the record changed again.
  ///
  /// In en, this message translates to:
  /// **'It was changed again since. Nothing was taken back.'**
  String get storyHistoryUndoLate;

  /// Label of the amount field in the correction form.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get storyHistoryAmount;

  /// Label of the note field in the correction form.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get storyHistoryNote;

  /// Label of the field where the correction can be written in words.
  ///
  /// In en, this message translates to:
  /// **'Or write the correction'**
  String get storyHistoryWords;

  /// History card: stands for a saved value that has no words on this screen yet (never the raw value).
  ///
  /// In en, this message translates to:
  /// **'One more detail is saved'**
  String get storyHistoryValueOther;

  /// Today screen: heading of tasks told in the chat that are still open.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get storyTasksOpen;

  /// Today screen: heading of tasks told in the chat that were done today.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get storyTasksDone;

  /// Settings, privacy: switch title, whether Siri may hand over words to save.
  ///
  /// In en, this message translates to:
  /// **'Siri can save'**
  String get assistantSaveSettingTitle;

  /// Settings: subtitle of the Siri save switch.
  ///
  /// In en, this message translates to:
  /// **'Words you say to Siri go into the chat box. Nothing is saved without your yes.'**
  String get assistantSaveSettingSub;

  /// Settings, privacy: switch title, whether Siri may hand over a question about the person's own records.
  ///
  /// In en, this message translates to:
  /// **'Siri can ask your memory'**
  String get assistantMemorySettingTitle;

  /// Settings: subtitle of the Siri memory question switch.
  ///
  /// In en, this message translates to:
  /// **'Opens the app with your question. Answers come only from your own records, with their sources, and never while the phone is locked.'**
  String get assistantMemorySettingSub;

  /// Period summary: button that sends the menu of figures (no values) to AI so it picks the highlights.
  ///
  /// In en, this message translates to:
  /// **'Let AI pick the highlights'**
  String get periodAiAsk;

  /// Period summary: label over the lines picked by AI; numbers are computed on the device.
  ///
  /// In en, this message translates to:
  /// **'Picked by AI · every number computed from your records'**
  String get periodAiLabel;

  /// Period summary: the AI part says nothing because nothing could be proved.
  ///
  /// In en, this message translates to:
  /// **'Nothing here can be shown with its proof.'**
  String get periodAiNothing;

  /// Period summary AI line: what is counted (label) and the computed number (value); the app fills both.
  ///
  /// In en, this message translates to:
  /// **'{label}, number of records: {value}'**
  String periodAiCount(String label, String value);

  /// Period summary AI line: what is counted (label) and the computed number (value); the app fills both.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value} in total'**
  String periodAiSum(String label, String value);

  /// Period summary AI line: what is counted (label) and the computed number (value); the app fills both.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value} on average'**
  String periodAiAverage(String label, String value);

  /// Period summary AI line: what is counted (label) and the computed number (value); the app fills both.
  ///
  /// In en, this message translates to:
  /// **'{label}: lowest {value}'**
  String periodAiMin(String label, String value);

  /// Period summary AI line: what is counted (label) and the computed number (value); the app fills both.
  ///
  /// In en, this message translates to:
  /// **'{label}: highest {value}'**
  String periodAiMax(String label, String value);

  /// Period summary AI line: number of records the figure is computed from.
  ///
  /// In en, this message translates to:
  /// **'Sources: {count, plural, =1{1 record} other{{count} records}}'**
  String periodAiSources(int count);

  /// Crisis card body when the checked help lines of the device's country are shown. Cautious, no diagnosis.
  ///
  /// In en, this message translates to:
  /// **'Thank you for writing this. LifeOS can\'t help in an emergency, and this text was not sent to the AI. If you are in immediate danger, call your local emergency number.'**
  String get crisisBodyOfficial;

  /// Crisis card: no help line was checked for the device's country (or the country is unknown); no number is shown.
  ///
  /// In en, this message translates to:
  /// **'We have no checked helpline for your country here. Your local emergency number helps at any time.'**
  String get crisisNoCheckedLine;

  /// Button that dials a help line; name and number as the official page writes them.
  ///
  /// In en, this message translates to:
  /// **'Call {name}: {number}'**
  String crisisCallLine(String name, String number);

  /// Under a help line: the host of the official page it was read from and the day it was read.
  ///
  /// In en, this message translates to:
  /// **'Source: {host}, read on {date}'**
  String crisisLineSource(String host, String date);

  /// Button that dials the general emergency number shown by an official page.
  ///
  /// In en, this message translates to:
  /// **'Emergency number: {number}'**
  String crisisEmergencyNumber(String number);

  /// Record search: average of the found health records with unit, and how many records (always 2 or more).
  ///
  /// In en, this message translates to:
  /// **'Average: {value} · records: {count}'**
  String searchHealthAverage(String value, int count);

  /// Record search: lowest and highest value of the found health records, each with unit.
  ///
  /// In en, this message translates to:
  /// **'Lowest: {low} · highest: {high}'**
  String searchHealthRange(String low, String high);

  /// Record search: total of the found health records (water, steps, minutes, calories), with unit.
  ///
  /// In en, this message translates to:
  /// **'Total: {value}'**
  String searchHealthTotal(String value);

  /// Record search: says the health sums are arithmetic over the person's own records, not a medical assessment.
  ///
  /// In en, this message translates to:
  /// **'Only your own records, added up. This is not a medical assessment.'**
  String get searchHealthNote;

  /// Crisis card, above the help lines: the numbers follow the country where the phone seems to be (mobile network, else time zone), never its language; the person may be elsewhere; country is an ISO code.
  ///
  /// In en, this message translates to:
  /// **'These numbers are for the country where this phone seems to be ({country}), by its mobile network or time zone. If you are somewhere else, call the local emergency number there.'**
  String crisisLinesCountry(String country);

  /// Journal entry screen: button that opens reading the text of a photo.
  ///
  /// In en, this message translates to:
  /// **'Read text from a photo'**
  String get imageTextEntry;

  /// Title of the screen that reads the text of a photo.
  ///
  /// In en, this message translates to:
  /// **'Text from a photo'**
  String get imageTextTitle;

  /// Text-from-photo screen: how the photo is treated.
  ///
  /// In en, this message translates to:
  /// **'The photo is read on this phone. It is not sent anywhere and is deleted when you leave this screen. Nothing is saved until you send the text yourself.'**
  String get imageTextIntro;

  /// Text-from-photo screen: this phone cannot read text on the device.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot read text from a photo yet. You can type the text instead.'**
  String get imageTextUnavailable;

  /// Text-from-photo screen: choose a photo from the library.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get imageTextFromGallery;

  /// Text-from-photo screen: take a photo with the camera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get imageTextFromCamera;

  /// Text-from-photo screen: how to read only a part of the photo.
  ///
  /// In en, this message translates to:
  /// **'Drag over the photo to read only one part.'**
  String get imageTextCropHint;

  /// Text-from-photo screen: read only the marked part.
  ///
  /// In en, this message translates to:
  /// **'Read this part'**
  String get imageTextReadPart;

  /// Text-from-photo screen: read the whole photo again.
  ///
  /// In en, this message translates to:
  /// **'Whole photo'**
  String get imageTextWholePhoto;

  /// Text-from-photo screen: no text was found.
  ///
  /// In en, this message translates to:
  /// **'No text was found here. Try another part or another photo.'**
  String get imageTextNothingFound;

  /// Text-from-photo screen: the photo could not be read.
  ///
  /// In en, this message translates to:
  /// **'This photo could not be read. Try another one.'**
  String get imageTextFailed;

  /// Text-from-photo screen: numbers are marked for checking.
  ///
  /// In en, this message translates to:
  /// **'Check the marked lines: reading mistakes are most often in numbers. You can correct every line.'**
  String get imageTextCheckFigures;

  /// Text-from-photo screen: put the corrected text into the entry field.
  ///
  /// In en, this message translates to:
  /// **'Use this text'**
  String get imageTextUse;

  /// L2-224b: title of the 'can I afford this' card on the freedom screen.
  ///
  /// In en, this message translates to:
  /// **'Can I afford this?'**
  String get affordTitle;

  /// L2-224b: what the card shows; no advice, the person decides.
  ///
  /// In en, this message translates to:
  /// **'Your own money records of the last three full months, beside the price you type. This is not financial advice; you decide.'**
  String get affordIntro;

  /// L2-224b: label of the price field.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get affordPriceLabel;

  /// L2-224b: the price the person typed, shown back.
  ///
  /// In en, this message translates to:
  /// **'The price you typed: {price}'**
  String affordPriceLine(String price);

  /// L2-224b: the typed price is not an amount.
  ///
  /// In en, this message translates to:
  /// **'Type an amount, like 120 or 120.50.'**
  String get affordPriceInvalid;

  /// L2-224b: money that came in during a month.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get affordMoneyIn;

  /// L2-224b: money that went out during a month.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get affordMoneyOut;

  /// L2-224b: a month holds no records of this kind.
  ///
  /// In en, this message translates to:
  /// **'no records'**
  String get affordNoRecords;

  /// L2-224b: nothing of the last months can be shown (no money records, or the finance area is off).
  ///
  /// In en, this message translates to:
  /// **'Your records hold no money entries of the last three full months that can be shown, or the finance area is off.'**
  String get affordNothing;

  /// L2-224d: title of the weekly support card for the goals the person chose.
  ///
  /// In en, this message translates to:
  /// **'What you watch, week by week'**
  String get weeklySupportTitle;

  /// L2-224d: what the weekly support card shows; no target, no advice.
  ///
  /// In en, this message translates to:
  /// **'For each thing you chose, your own records of the last two full weeks side by side. No targets, no advice; you decide what to do.'**
  String get weeklySupportIntro;

  /// L2-224d: nothing chosen yet.
  ///
  /// In en, this message translates to:
  /// **'Choose what you want to watch each week.'**
  String get weeklySupportNoneChosen;

  /// L2-224d: a week holds no records of this goal that can be shown.
  ///
  /// In en, this message translates to:
  /// **'No records to show in this week.'**
  String get weeklySupportNothing;

  /// L2-224d: button and dialog title to choose what to watch.
  ///
  /// In en, this message translates to:
  /// **'Choose what to watch'**
  String get weeklySupportChoose;

  /// L2-224a: title of the personal experiment card on the insights screen.
  ///
  /// In en, this message translates to:
  /// **'Your own experiment'**
  String get experimentTitle;

  /// L2-224a: what an experiment does, before it is started.
  ///
  /// In en, this message translates to:
  /// **'Pick something you record and something you measure. The app puts the days with the first beside the other days, from your own records only, on this phone.'**
  String get experimentIntro;

  /// L2-224a: button and dialog title to start an experiment.
  ///
  /// In en, this message translates to:
  /// **'Start an experiment'**
  String get experimentStart;

  /// L2-224a: the thing the person records; days with it are compared with days without.
  ///
  /// In en, this message translates to:
  /// **'Days with'**
  String get experimentConditionLabel;

  /// L2-224a: the thing the person measures and looks at on both kinds of days.
  ///
  /// In en, this message translates to:
  /// **'Look at'**
  String get experimentOutcomeLabel;

  /// L2-224a: what the person agrees to before the experiment starts.
  ///
  /// In en, this message translates to:
  /// **'From today the app reads your health records on this phone to put these two side by side. Nothing leaves the phone. This does not show a cause and is not medical advice. You can stop at any time; nothing of the experiment is kept then.'**
  String get experimentConsent;

  /// L2-224a: the person's consent box in the start dialog.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get experimentAgree;

  /// L2-224a: heading of the days that hold a record of the thing.
  ///
  /// In en, this message translates to:
  /// **'Days with {thing}'**
  String experimentDaysWith(String thing);

  /// L2-224a: heading of the days that hold no record of the thing.
  ///
  /// In en, this message translates to:
  /// **'Days without {thing}'**
  String experimentDaysWithout(String thing);

  /// L2-224a: shown under every experiment result.
  ///
  /// In en, this message translates to:
  /// **'This does not show a cause: it is only your records side by side.'**
  String get experimentNoCause;

  /// L2-224a: button that stops the experiment and keeps nothing of it.
  ///
  /// In en, this message translates to:
  /// **'Stop the experiment'**
  String get experimentStop;

  /// L2-224a: no full day has passed since the start of the experiment.
  ///
  /// In en, this message translates to:
  /// **'No full day has passed since the start yet.'**
  String get experimentTooEarly;

  /// L2-224a: one side of the experiment holds no records of the outcome that can be shown.
  ///
  /// In en, this message translates to:
  /// **'No records to show for these days.'**
  String get experimentNothing;

  /// L2-224: the records of these days are off or cannot be read whole, so no figure is shown (never said as 'no records').
  ///
  /// In en, this message translates to:
  /// **'Not shown here: these records are switched off or cannot be read whole.'**
  String get decisionNotWhole;

  /// Confirm strip: kind word of an item about the person's own things (a new thing, its warranty, a reminder).
  ///
  /// In en, this message translates to:
  /// **'Your things'**
  String get stripKindAsset;

  /// Confirm strip: kind word of a new measurement to track.
  ///
  /// In en, this message translates to:
  /// **'New measurement'**
  String get stripKindTracker;

  /// Confirm strip: kind word of a new category.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get stripKindCategory;

  /// Confirm strip: kind word of a plan inside a category.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get stripKindPlan;

  /// Confirm strip: kind word of a rule that gives movements with certain words a category.
  ///
  /// In en, this message translates to:
  /// **'Category rule'**
  String get stripKindFinanceRule;

  /// Confirm strip: kind word of a monthly budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get stripKindBudget;

  /// Confirm strip: kind word of a savings goal.
  ///
  /// In en, this message translates to:
  /// **'Savings goal'**
  String get stripKindFinanceGoal;

  /// Confirm strip: kind word of a subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get stripKindSubscription;

  /// Confirm strip: kind word of a holding in the person's portfolio.
  ///
  /// In en, this message translates to:
  /// **'Holding'**
  String get stripKindPortfolio;

  /// Confirm strip: kind word of a study session.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get stripKindStudy;

  /// Confirm strip: kind word of a workout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get stripKindWorkout;

  /// Confirm strip: kind word of a meal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get stripKindMeal;

  /// Confirm strip: kind word of a body measurement (weight, waist and similar).
  ///
  /// In en, this message translates to:
  /// **'Body measurement'**
  String get stripKindBody;

  /// Confirm strip: kind word of a pulse or blood pressure reading.
  ///
  /// In en, this message translates to:
  /// **'Pulse and blood pressure'**
  String get stripKindVitals;

  /// Confirm strip: kind word of a task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get stripKindTask;

  /// Confirm strip: kind word of a routine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get stripKindRoutine;

  /// Confirm strip: kind word of a long-term life plan (project, vision, education).
  ///
  /// In en, this message translates to:
  /// **'Life plan'**
  String get stripKindLifePlan;

  /// Confirm strip: kind word of progress on one of the person's life plans.
  ///
  /// In en, this message translates to:
  /// **'Plan progress'**
  String get stripKindLifePlanProgress;

  /// Confirm strip: kind word of marking one of the person's routines for a day.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get stripKindHabitCheck;

  /// Confirm strip: kind word of a journal entry.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get stripKindJournal;

  /// Confirm strip: neutral kind word when the strip has no word for an item's kind.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get stripKindOther;

  /// Confirm strip field: the person, account or place of the person's own a record is linked to.
  ///
  /// In en, this message translates to:
  /// **'Linked to'**
  String get stripFieldEntity;

  /// Confirm strip field: a name (of a subscription, goal, holding or thing).
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get stripFieldName;

  /// Confirm strip field: the title of a task, plan, category or measurement.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get stripFieldTitle;

  /// Confirm strip field: a category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get stripFieldCategory;

  /// Confirm strip field: how often a budget or subscription repeats.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get stripFieldPeriod;

  /// Confirm strip field: the day of the next expected charge of a subscription.
  ///
  /// In en, this message translates to:
  /// **'Next charge'**
  String get stripFieldNextCharge;

  /// Confirm strip field: the words of a movement's note a category rule looks for.
  ///
  /// In en, this message translates to:
  /// **'Words in the note'**
  String get stripFieldPattern;

  /// Confirm strip field: a type (of a holding, study or life plan).
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get stripFieldType;

  /// Confirm strip field: how many units or grams of a holding.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get stripFieldQuantity;

  /// Confirm strip field: the amount the person told for a holding (no market price is looked up).
  ///
  /// In en, this message translates to:
  /// **'Amount you told'**
  String get stripFieldAmountTold;

  /// Confirm strip field: what the told amount of a holding stands for (price of one, total paid, current worth).
  ///
  /// In en, this message translates to:
  /// **'The amount is'**
  String get stripFieldRole;

  /// Confirm strip field: which of the person's own things a warranty or reminder goes to.
  ///
  /// In en, this message translates to:
  /// **'Thing'**
  String get stripFieldThing;

  /// Confirm strip field: the kind of a new thing (vehicle, appliance, electronics).
  ///
  /// In en, this message translates to:
  /// **'Kind of thing'**
  String get stripFieldThingKind;

  /// Confirm strip field: the day a thing was bought.
  ///
  /// In en, this message translates to:
  /// **'Bought on'**
  String get stripFieldBoughtOn;

  /// Confirm strip field: the last day of a thing's warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty until'**
  String get stripFieldWarranty;

  /// Confirm strip field: what a reminder for a thing is about (oil change, inspection and similar).
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get stripFieldReminder;

  /// Confirm strip field: the day a reminder for a thing is due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get stripFieldDue;

  /// Confirm strip field: the kilometre reading a vehicle reminder is due at.
  ///
  /// In en, this message translates to:
  /// **'At kilometres'**
  String get stripFieldKm;

  /// Confirm strip field: how often a plan or routine repeats.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get stripFieldCadence;

  /// Confirm strip field: the target value of a measurement to track.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get stripFieldTarget;

  /// Confirm strip field: the unit of a measurement to track.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get stripFieldUnit;

  /// Confirm strip field: how many minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get stripFieldMinutes;

  /// Confirm strip field: what was eaten in a meal.
  ///
  /// In en, this message translates to:
  /// **'Foods'**
  String get stripFieldFoods;

  /// Confirm strip field: the calories of a meal.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get stripFieldCalories;

  /// Confirm strip field: the weight of a meal in grams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get stripFieldGrams;

  /// Confirm strip field: which meal (breakfast, lunch, dinner, snack).
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get stripFieldMeal;

  /// Confirm strip field: which body measurement or vital sign.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get stripFieldMetric;

  /// Confirm strip field: the lower number of a blood pressure reading.
  ///
  /// In en, this message translates to:
  /// **'Lower value'**
  String get stripFieldLower;

  /// Confirm strip field: the upper number of a blood pressure reading.
  ///
  /// In en, this message translates to:
  /// **'Upper value'**
  String get stripFieldUpper;

  /// Confirm strip field: the activity of a workout, in the person's words.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get stripFieldActivity;

  /// Confirm strip field: the state of a task or routine (to do, done, skipped).
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stripFieldState;

  /// Confirm strip field: the open task of the person this item finishes.
  ///
  /// In en, this message translates to:
  /// **'Finishes task'**
  String get stripFieldCloses;

  /// Confirm strip field: which of the person's routines.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get stripFieldRoutine;

  /// Confirm strip field: on which days a routine repeats.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get stripFieldDays;

  /// Confirm strip field: how many years a life plan looks ahead.
  ///
  /// In en, this message translates to:
  /// **'Horizon'**
  String get stripFieldHorizon;

  /// Confirm strip field: which of the person's life plans.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get stripFieldPlan;

  /// Confirm strip field: how far a life plan has come, in percent.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get stripFieldPercent;

  /// Confirm strip field: the text of a journal entry.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get stripFieldText;

  /// Confirm strip field: the preview of a category rule (which saved movements it would meet).
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get stripFieldPreview;

  /// Confirm strip field: the course or book studied.
  ///
  /// In en, this message translates to:
  /// **'Course or book'**
  String get stripFieldCourse;

  /// Confirm strip: neutral field word when the strip has no word for a field.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get stripFieldOther;

  /// Confirm strip: the choice 'none of these' when a name in the words fits several of the person's entries; also shown as the value once chosen.
  ///
  /// In en, this message translates to:
  /// **'None of these'**
  String get stripEntityNone;

  /// Confirm strip: a name in the words fits several of the person's entries; nothing is linked until one (or none) is chosen.
  ///
  /// In en, this message translates to:
  /// **'Several of your entries have this name. Choose one, or none of them.'**
  String get stripEntityChoose;

  /// Confirm strip: a value the strip cannot put into words; tapping the field lets the person give it.
  ///
  /// In en, this message translates to:
  /// **'not clear'**
  String get stripValueUnreadable;

  /// Confirm strip: a subscription period of every three months.
  ///
  /// In en, this message translates to:
  /// **'Every three months'**
  String get stripPeriodQuarterly;

  /// Confirm strip: holding type stock (shares).
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stripPortfolioTypeStock;

  /// Confirm strip: holding type crypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get stripPortfolioTypeCrypto;

  /// Confirm strip: holding type gold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get stripPortfolioTypeGold;

  /// Confirm strip: the told amount of a holding is the price of one unit or gram.
  ///
  /// In en, this message translates to:
  /// **'Price of one'**
  String get stripPortfolioRoleUnit;

  /// Confirm strip: the told amount of a holding is the total paid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get stripPortfolioRoleTotal;

  /// Confirm strip: the told amount of a holding is what it is worth now, as the person said.
  ///
  /// In en, this message translates to:
  /// **'Worth now, as you said'**
  String get stripPortfolioRoleValue;

  /// Confirm strip problem: a needed field was not said; {field} is the field word.
  ///
  /// In en, this message translates to:
  /// **'{field} was not said yet. Tap it to give it.'**
  String stripProblemAsked(String field);

  /// Confirm strip problem: the value of {field} is not a day.
  ///
  /// In en, this message translates to:
  /// **'{field} is not a day. Choose a day.'**
  String stripProblemNotADay(String field);

  /// Confirm strip problem: the day in {field} is after today; a record of something done cannot be in the future.
  ///
  /// In en, this message translates to:
  /// **'{field} is after today. Choose today or an earlier day.'**
  String stripProblemFuture(String field);

  /// Confirm strip problem: the due day in {field} is today or earlier; a reminder needs a later day.
  ///
  /// In en, this message translates to:
  /// **'{field} must be after today.'**
  String stripProblemPast(String field);

  /// Confirm strip problem: the text of {field} is too long.
  ///
  /// In en, this message translates to:
  /// **'{field} is too long. Make it shorter.'**
  String stripProblemTooLong(String field);

  /// Confirm strip problem: the number in {field} must be more than zero.
  ///
  /// In en, this message translates to:
  /// **'{field} must be more than zero.'**
  String stripProblemNotPositive(String field);

  /// Confirm strip problem: the number in {field} is outside the values the app can keep for it.
  ///
  /// In en, this message translates to:
  /// **'{field} is outside the values that can be saved. Check it.'**
  String stripProblemRange(String field);

  /// Confirm strip problem: a mood is saved as a whole number from 1 to 5.
  ///
  /// In en, this message translates to:
  /// **'Mood is a whole number from 1 to 5.'**
  String get stripProblemMoodRange;

  /// Confirm strip problem: the unit of {field} does not fit this record.
  ///
  /// In en, this message translates to:
  /// **'The unit of {field} does not fit. Check it.'**
  String stripProblemUnit(String field);

  /// Confirm strip problem: {field} needs one of the offered choices.
  ///
  /// In en, this message translates to:
  /// **'Choose {field}.'**
  String stripProblemChoose(String field);

  /// Confirm strip problem: the value of {field} was not found in the person's words, so it is not saved as said.
  ///
  /// In en, this message translates to:
  /// **'{field} was not found in your words. Check it.'**
  String stripProblemNoSource(String field);

  /// Confirm strip problem: in a blood pressure reading the lower value must be below the upper one.
  ///
  /// In en, this message translates to:
  /// **'The lower value must be below the upper one.'**
  String get stripProblemPressureOrder;

  /// Confirm strip: the item looks like a record of this kind already saved on that day.
  ///
  /// In en, this message translates to:
  /// **'You already saved one like this that day.'**
  String get stripAlreadySavedThatDay;

  /// L2-070: the person already has a rule with these words and this category; nothing new is added.
  ///
  /// In en, this message translates to:
  /// **'You already have this rule. Nothing new is added.'**
  String get storyFinanceRuleExists;

  /// L2-067: a thing with this name is already among the person's things; it is kept, a second one is not made. {name} is the person's own name of it.
  ///
  /// In en, this message translates to:
  /// **'{name} is already among your things. It stays as it is; a second one is not made.'**
  String storyAssetThingExists(String name);

  /// Confirm strip: how many years a life plan looks ahead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String stripHorizonYears(int count);

  /// Confirm strip: a number of minutes; {value} is the formatted number.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String stripUnitMinutes(String value);

  /// Confirm strip: a number of hours (sleep); {value} is the formatted number.
  ///
  /// In en, this message translates to:
  /// **'{value} h'**
  String stripUnitHours(String value);

  /// Confirm strip: a number of steps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String stripUnitSteps(num count);

  /// Confirm strip: a number of caffeinated drinks (cups).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cup} other{{count} cups}}'**
  String stripUnitCups(num count);

  /// Confirm strip: a mood score on a scale of 1 to 5; {value} is the number.
  ///
  /// In en, this message translates to:
  /// **'{value} of 5'**
  String stripUnitMood(String value);

  /// Confirm strip: a pulse in beats per minute; {value} is the number.
  ///
  /// In en, this message translates to:
  /// **'{value} bpm'**
  String stripUnitBpm(String value);

  /// Confirm strip: a percentage; {value} is the number.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String stripUnitPercent(String value);

  /// Confirm strip: a number of units (shares, coins) of a holding.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unit} other{{count} units}}'**
  String stripUnitShares(num count);

  /// Confirm strip: added after a name when two of the person's entries share it: this one is a person.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get stripEntityKindPerson;

  /// Confirm strip: added after a name when two of the person's entries share it: this one is a money account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get stripEntityKindAccount;

  /// Confirm strip: added after a name when two of the person's entries share it: this one is a place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get stripEntityKindPlace;

  /// Confirm strip: added after a name when two of the person's entries share it: this one is one of their things.
  ///
  /// In en, this message translates to:
  /// **'Thing'**
  String get stripEntityKindThing;

  /// L2-073: a replace of a saved subscription in another currency is not made. {currency} is the currency code it is kept in.
  ///
  /// In en, this message translates to:
  /// **'This subscription is kept in {currency}. A change in another currency is not made, and nothing is converted.'**
  String storySubscriptionCurrencyKept(String currency);

  /// L2-079: a replace of a saved holding with another type (gold grams against shares, for example) is not made. {name} is the person's own name of the holding.
  ///
  /// In en, this message translates to:
  /// **'{name} is saved as another type of holding. A change of type is not made; nothing was saved.'**
  String storyPortfolioTypeKept(String name);

  /// Confirm strip: a change of a saved record in another currency was not made; the record's currency is not known on the card.
  ///
  /// In en, this message translates to:
  /// **'This is kept in another currency. A change in another currency is not made, and nothing is converted.'**
  String get stripCurrencyKept;

  /// L2-070: the person's saved movements cannot be read here, so a category rule has no preview and is not saved.
  ///
  /// In en, this message translates to:
  /// **'Your movements cannot be read here, so this rule has no preview. Nothing is saved.'**
  String get storyFinanceRuleNoMovements;

  /// Confirm strip: the item came from a bank statement file the person imported; used as {source} in 'From {source}'.
  ///
  /// In en, this message translates to:
  /// **'your bank statement'**
  String get stripSourceBank;

  /// Confirm strip: the item came from a file the person imported; used as {source} in 'From {source}'.
  ///
  /// In en, this message translates to:
  /// **'a file you imported'**
  String get stripSourceFile;

  /// Search: a found record's value the app has no word for; shown instead of the stored id.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get searchWordOther;

  /// Search: asset type stocks, in a found record.
  ///
  /// In en, this message translates to:
  /// **'Stocks'**
  String get searchWordAssetStock;

  /// Search: asset type crypto, in a found record.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get searchWordAssetCrypto;

  /// Search: asset type gold, in a found record.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get searchWordAssetGold;

  /// Search: asset type cash, in a found record.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get searchWordAssetCash;

  /// Search: a payment period of every two weeks, in a found record.
  ///
  /// In en, this message translates to:
  /// **'Every two weeks'**
  String get searchWordBiweekly;

  /// Search: a payment period of every three months, in a found record.
  ///
  /// In en, this message translates to:
  /// **'Every three months'**
  String get searchWordQuarterly;

  /// Search: horizon of a life plan in years, in a found record.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String searchWordYears(int count);

  /// Search: status of a program, paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get searchWordPaused;

  /// Search: status of a program the person stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get searchWordStopped;

  /// Search: status of a program, completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get searchWordCompleted;

  /// Search: the study minutes measure of a found record.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get searchWordStudy;

  /// Consent center: title of the separate consent to the outside meaning service (L2-174).
  ///
  /// In en, this message translates to:
  /// **'Search by meaning with an outside service'**
  String get meaningConsentTitle;

  /// Consent center, meaning consent: what is sent, to whom and where. recipient = company name, country = where the texts are handled.
  ///
  /// In en, this message translates to:
  /// **'To find records by what they mean, not only by their words, LifeOS sends to {recipient} in {country}: the text of the records and kept memory facts the search may read (only the areas you turned on), the words you search for, and a code for your account (not your name or email). The service turns the texts into numbers and sends them back. Nothing is sent before you agree here.'**
  String meaningConsentBody(String recipient, String country);

  /// Consent center, meaning consent: the texts may hold health details; this is the separate explicit consent.
  ///
  /// In en, this message translates to:
  /// **'These texts may contain health details. By agreeing you give your explicit consent to this transfer. It is separate from every other permission, and saying no changes nothing else.'**
  String get meaningConsentHealth;

  /// Consent center, meaning consent: what the service does with the texts and how long they are kept.
  ///
  /// In en, this message translates to:
  /// **'{recipient} uses the texts only to make these numbers, for nothing else. It keeps them no longer than it needs to answer and deletes everything it holds for your account within 30 days of your withdrawal. On this phone the numbers are kept only while the app is running.'**
  String meaningConsentRetention(String recipient);

  /// Consent center, meaning consent: what a withdrawal does.
  ///
  /// In en, this message translates to:
  /// **'You can withdraw at any time. Search then uses words only, the numbers on this phone are deleted and {recipient} is asked to delete what it holds for your account.'**
  String meaningConsentWithdrawNote(String recipient);

  /// Consent center, meaning consent: state, given.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get meaningConsentOn;

  /// Consent center, meaning consent: state, not given.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get meaningConsentOff;

  /// Consent center, meaning consent: button that gives it.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get meaningConsentGrant;

  /// Consent center, meaning consent: button that withdraws it.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get meaningConsentWithdraw;

  /// Consent center, meaning consent: storing the choice failed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your choice is as it was.'**
  String get meaningConsentFailed;

  /// Consent center, meaning consent: withdrawn, the service did not confirm the deletion yet.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn. {recipient} has not confirmed the deletion yet; LifeOS asks again each time you open this page.'**
  String meaningConsentForgetPending(String recipient);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pl',
    'pt',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case '419':
            return AppLocalizationsEs419();
        }
        break;
      }
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
