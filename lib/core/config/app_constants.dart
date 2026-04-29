/// Centralized configuration file for all hardcoded parameters across LifeOS.
///
/// This file serves as the single source of truth for all configurable constants
/// used throughout the application, including health thresholds, financial parameters,
/// education settings, and life tracking parameters.
library;


class AppConstants {
  // =====================================================================
  // HEALTH THRESHOLDS & NORMS
  // =====================================================================

  /// Heart Rate Variability (HRV) normalization thresholds
  /// Based on ESC 1996 standards and Frontiers in Physiology 2018
  static const double hrvMinRmssd = 5.0;
  static const double hrvMaxRmssd = 200.0;
  static const double hrvMinSdnn = 20.0;
  static const double hrvMaxSdnn = 300.0;
  static const int hrvStressedPercentile = 25;
  static const int hrvOptimalPercentile = 75;

  /// VO2max fitness classification standards (ACSM 2026)
  static const int vo2maxPoorPercentile = 20;
  static const int vo2maxFairPercentile = 40;
  static const int vo2maxGoodPercentile = 60;
  static const int vo2maxExcellentPercentile = 80;
  static const int vo2maxSuperiorPercentile = 80;

  /// Sleep target guidelines by age group (hours)
  static const double sleepAdultsMinimum = 7.0;
  static const double sleepAdultsOptimal = 8.0;
  static const double sleepAdultsMaximum = 9.0;
  static const double sleepOlderAdultsMinimum = 7.0;
  static const double sleepOlderAdultsOptimal = 8.0;
  static const double sleepOlderAdultsMaximum = 8.5;
  static const double sleepYoungAdultsOptimal = 8.5;

  /// BMR (Basal Metabolic Rate) calculation constants
  static const double bmrActivityFactorSedentary = 1.2;
  static const double bmrActivityFactorLightExercise = 1.375;
  static const double bmrActivityFactorModerateExercise = 1.55;
  static const double bmrActivityFactorHeavyExercise = 1.725;
  static const double bmrActivityFactorVeryHeavyExercise = 1.9;

  // =====================================================================
  // FINANCE PARAMETERS
  // =====================================================================

  /// Inflation rate assumptions by country (annual %)
  static const double inflationRateUnitedStates = 0.025; // 2.5%
  static const double inflationRateCanada = 0.020; // 2.0%
  static const double inflationRateUnitedKingdom = 0.020; // 2.0%
  static const double inflationRateEurozone = 0.020; // 2.0%
  static const double inflationRateAustralia = 0.020; // 2.0%
  static const double inflationRateJapan = 0.010; // 1.0%
  static const double inflationRateDefault = 0.025; // 2.5%

  /// Safe withdrawal rate assumptions (4% rule and variants)
  static const double withdrawalRateConservative = 0.04;
  static const double withdrawalRateModerate = 0.05;
  static const double withdrawalRateAggressive = 0.06;
  static const double withdrawalRateDefault = 0.04;

  /// Asset allocation risk weights (Modern Portfolio Theory)
  static const double assetWeightConservativeBonds = 0.80;
  static const double assetWeightConservativeEquities = 0.20;
  static const double assetWeightModerateBonds = 0.60;
  static const double assetWeightModerateEquities = 0.40;
  static const double assetWeightAggressiveBonds = 0.40;
  static const double assetWeightAggressiveEquities = 0.60;
  static const double assetWeightVeryAggressiveBonds = 0.20;
  static const double assetWeightVeryAggressiveEquities = 0.80;

  /// Expected annual returns by asset class (historical averages)
  static const double expectedReturnEquities = 0.10; // 10%
  static const double expectedReturnBonds = 0.05; // 5%
  static const double expectedReturnInflationAdjusted = 0.03; // 3%
  static const double expectedReturnCash = 0.04; // 4%

  // =====================================================================
  // EDUCATION PARAMETERS
  // =====================================================================

  /// Pomodoro technique timing defaults (minutes)
  static const int pomodoroWorkSessionMinutes = 25;
  static const int pomodoroShortBreakMinutes = 5;
  static const int pomodoroLongBreakMinutes = 15;
  static const int pomodoroSessionsBeforeLongBreak = 4;

  /// Spaced repetition spacing factors (days)
  /// Based on research-backed algorithms (SM-2, Anki defaults)
  static const int spacedRepetitionFirstReviewDays = 1;
  static const int spacedRepetitionSecondReviewDays = 3;
  static const int spacedRepetitionThirdReviewDays = 7;
  static const int spacedRepetitionFourthReviewDays = 14;
  static const int spacedRepetitionFifthReviewDays = 30;
  static const double spacedRepetitionEaseFactorDecrement = 0.20;
  static const double spacedRepetitionEaseFactorIncrement = 0.10;
  static const double spacedRepetitionMinimumEaseFactor = 1.3;

  /// Learning goal and streak settings
  static const int learningMinimumDailyStudyMinutes = 5;
  static const int learningTargetDailyStudyMinutes = 60;
  static const int learningStreakGracePeriodDays = 1;

  // =====================================================================
  // LIFE TRACKING PARAMETERS
  // =====================================================================

  /// Habit building milestones
  static const int habitBasicHabitDays = 66; // Lally et al. 2009
  static const int habitForgetDays = 30;
  static const int habitFirstMilestoneStreak = 7; // "Got going"
  static const int habitSecondMilestoneStreak = 30; // "On a roll"
  static const int habitThirdMilestoneStreak = 90; // "Going strong"
  static const int habitFourthMilestoneStreak = 365; // "Rock solid"

  /// Satisfaction with Life Scale (SWLS) interpretation thresholds
  /// Diener et al. 1985
  static const int swlsExtremelyDissatisfiedMax = 9;
  static const int swlsDissatisfiedMax = 14;
  static const int swlsSlightlyBelowAverageMax = 19;
  static const int swlsAverageMax = 24;
  static const int swlsSlightlyAboveAverageMax = 29;
  static const int swlsSatisfiedMax = 34;
  // 35+ = Extremely satisfied

  /// PERMA Well-being Model dimensions (Seligman 2011)
  static const String permaPositiveEmotion = 'Positive Emotion';
  static const String permaEngagement = 'Engagement';
  static const String permaRelationships = 'Relationships';
  static const String permaMeaning = 'Meaning';
  static const String permaAccomplishment = 'Accomplishment';
  static const int permaMinimumCheckInFrequencyDays = 7;
  static const int permaTargetCheckInFrequencyDays = 3;

  /// Goal-setting and planning parameters
  static const int goalMaxActiveLongTermGoals = 5;
  static const int goalMaxQuarterlyObjectives = 3;
  static const int goalProgressCheckInDays = 7;
  static const int goalReviewFrequencyDays = 30;

  // =====================================================================
  // GENERAL SETTINGS
  // =====================================================================

  /// Time zone and date/time handling
  static const String timeDefaultTimezone = 'UTC';
  static const bool timeUse24HourFormat = true;
  static const int timeWeekStartDay = 1; // Monday (ISO 8601)

  /// Data retention and archival settings
  static const int dataRetentionDailyLogsRetentionDays = 730; // 2 years
  static const bool dataRetentionKeepMonthlySummariesForever = true;
  static const bool dataRetentionKeepYearlySummariesForever = true;
}
