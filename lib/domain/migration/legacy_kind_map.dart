/// Old store → new store map (YENİ-14a/14c, L2-037; roadmap section 5.1).
///
/// PURE and `const`: opens no store, moves no data. The copy is L2-045.
///
/// Every place that can hold something of a person has exactly one entry:
/// every `@HiveType` type, every Drift table class, every brain `CellFamily`,
/// every Hive box and every settings key (secure storage, preferences and the
/// personal meta box). The inventory is locked by `legacy_kind_map_test.dart`:
/// a new type, table, box or key without an entry turns it red.
///
/// The rule (decided 2026-12-23): no old record of a person is deleted,
/// dropped or hidden.
/// - [LegacyOutcome.mapped]: a target kind of `kind_registry.dart`. The copy
///   fills the kind's fields; every field the kind does not carry stays, with
///   the whole old value, in the protected area under the same owner and
///   source (`legacy_holds`, schema 27), so nothing is lost.
/// - [LegacyOutcome.protectedArea]: no kind fits without loss, or there is
///   doubt. The old value is kept as it is in the protected area, readable and
///   exportable by its owner, with the one-line reason in [LegacyKindEntry.note].
/// - [LegacyOutcome.exempt]: holds nothing of a person (cache, counter, screen
///   state, device marker, key material). It stays where it is; it is not
///   copied. Key material and access tokens are never copied or exported.
/// - [LegacyOutcome.split]: a box whose parts or keys have entries of their
///   own (`box#part` or settings keys).
library;

import 'package:lifeos/domain/registry/kind_registry.dart';

/// Where the old value lives.
enum LegacyStore {
  /// `@HiveType` class or enum (name = Dart type name).
  hive,

  /// Drift table class (AppDatabase and BrainDatabase; name = class name).
  drift,

  /// Brain `CellFamily` value (name = enum value; Drift `Cells.family`).
  brain,

  /// Hive box (name = box name, or `box#part` for one record family of a
  /// box that holds several).
  box,

  /// Settings key (secure storage, preferences, personal meta box; name =
  /// the key).
  setting,
}

enum LegacyOutcome { mapped, protectedArea, exempt, split }

class LegacyKindEntry {
  final LegacyStore store;
  final String name;
  final LegacyOutcome outcome;

  /// Only for [LegacyOutcome.mapped]: a `kKindRegistry` key.
  final String? kind;

  /// One line: reason of a protected or exempt entry, note of a mapped one.
  final String note;

  const LegacyKindEntry.mapsTo(
    this.store,
    this.name,
    String this.kind, [
    this.note = '',
  ]) : outcome = LegacyOutcome.mapped;

  const LegacyKindEntry.protect(this.store, this.name, String reason)
    : outcome = LegacyOutcome.protectedArea,
      kind = null,
      note = reason;

  const LegacyKindEntry.exempt(this.store, this.name, String reason)
    : outcome = LegacyOutcome.exempt,
      kind = null,
      note = reason;

  const LegacyKindEntry.split(this.store, this.name, String note_)
    : outcome = LegacyOutcome.split,
      kind = null,
      note = note_;
}

const LegacyStore _h = LegacyStore.hive;
const LegacyStore _d = LegacyStore.drift;
const LegacyStore _b = LegacyStore.brain;
const LegacyStore _x = LegacyStore.box;
const LegacyStore _s = LegacyStore.setting;

const String _enumField =
    'enum value inside a record, no stored value of its own';
const String _inSummary =
    'part of DailySummary; kept whole with it in the protected area';
const String _template = 'plan or template structure; no kind fits it';
const String _profile = 'profile of the person; settings have no kind';
const String _mixed = 'mixed content; no single kind fits without loss';
const String _cache = 'cache recomputed from the source records';
const String _counter = 'counter or time stamp of the app, no content';
const String _marker = 'device or job marker, no content of a person';
const String _secret = 'key material or token; never copied or exported';
const String _journal =
    'the gate journal itself; continues in schema 27, not copied';
const String _plan = 'user setting or plan; no kind holds its values';

const List<LegacyKindEntry> kLegacyKindMap = [
  // ---- Hive types: today/domain/models/daily_models.dart ----
  LegacyKindEntry.protect(
    _h,
    'DailySummary',
    'day container with manual values next to computed ones',
  ),
  LegacyKindEntry.protect(_h, 'TrackedValue', _inSummary),
  LegacyKindEntry.protect(_h, 'ComputedStress', _inSummary),
  LegacyKindEntry.protect(_h, 'StressFactor', _inSummary),
  LegacyKindEntry.protect(
    _h,
    'DailyHealthData',
    'mixed day health container (measurement, event, goal)',
  ),
  LegacyKindEntry.mapsTo(_h, 'DailyMeal', kKindEvent, 'meal (isCompleted)'),
  LegacyKindEntry.protect(
    _h,
    'WorkoutExercise',
    'program item or done set cannot be told apart',
  ),
  LegacyKindEntry.mapsTo(_h, 'DailyMed', kKindEvent, 'medicine taken'),
  LegacyKindEntry.protect(_h, 'DailyEducationData', _inSummary),
  LegacyKindEntry.mapsTo(_h, 'DailyTask', kKindIntent),
  LegacyKindEntry.protect(_h, 'DailyFinanceData', _inSummary),
  LegacyKindEntry.protect(
    _h,
    'DailyLifeData',
    'own score next to a possibly inferred comment',
  ),
  // ---- Hive types: education/models/education_models.dart ----
  LegacyKindEntry.exempt(_h, 'CoursePriority', _enumField),
  LegacyKindEntry.exempt(_h, 'TaskStatus', _enumField),
  LegacyKindEntry.exempt(_h, 'SkillMasteryLevel', _enumField),
  LegacyKindEntry.protect(_h, 'SkillNode', 'skill graph node; no kind fits'),
  LegacyKindEntry.mapsTo(_h, 'EducationTask', kKindIntent),
  LegacyKindEntry.protect(_h, 'EducationLesson', _template),
  LegacyKindEntry.protect(_h, 'EducationModule', _template),
  LegacyKindEntry.mapsTo(
    _h,
    'EducationCourse',
    kKindIntent,
    'a course is a plan to learn (title, status)',
  ),
  LegacyKindEntry.mapsTo(_h, 'FocusSession', kKindEvent, 'durationMs'),
  LegacyKindEntry.protect(
    _h,
    'EducationDailySnapshot',
    'day snapshot whose sources may be gone',
  ),
  LegacyKindEntry.mapsTo(_h, 'PlannedScheduleItem', kKindIntent),
  // ---- Hive types: education/data/models ----
  LegacyKindEntry.mapsTo(_h, 'GrowthRecommendationModel', kKindInference),
  LegacyKindEntry.mapsTo(_h, 'SkillMetricModel', kKindMeasurement),
  LegacyKindEntry.protect(
    _h,
    'GrowthProfileModel',
    'profile or computed summary cannot be told apart',
  ),

  // ---- Drift: AppDatabase ----
  LegacyKindEntry.protect(_d, 'UserProfiles', _profile),
  LegacyKindEntry.exempt(_d, 'AppSettings', 'theme, motion, setup flag'),
  LegacyKindEntry.exempt(_d, 'OnboardingStates', 'setup screen state'),
  LegacyKindEntry.exempt(_d, 'TodayCardConfigs', 'screen layout'),
  LegacyKindEntry.protect(
    _d,
    'HealthProfiles',
    'dated statements about health; profile, no kind',
  ),
  LegacyKindEntry.protect(_d, 'WorkoutPrograms', _template),
  LegacyKindEntry.protect(_d, 'WorkoutExercises', _template),
  LegacyKindEntry.mapsTo(_d, 'DietTargets', kKindIntent, 'target'),
  LegacyKindEntry.mapsTo(_d, 'HydrationTargets', kKindIntent, 'target'),
  LegacyKindEntry.mapsTo(_d, 'SleepTargets', kKindIntent, 'target'),
  LegacyKindEntry.protect(
    _d,
    'SupplementLists',
    'plan or stock cannot be told apart',
  ),
  LegacyKindEntry.mapsTo(_d, 'HealthDailyLogs', kKindMeasurement),
  LegacyKindEntry.protect(_d, 'EducationProfiles', _profile),
  LegacyKindEntry.mapsTo(
    _d,
    'Courses',
    kKindIntent,
    'a course is a plan to learn (title, status)',
  ),
  LegacyKindEntry.protect(_d, 'StudyPrograms', _template),
  LegacyKindEntry.mapsTo(_d, 'StudyDailyLogs', kKindEvent, 'study time'),
  LegacyKindEntry.protect(
    _d,
    'FinanceProfiles',
    'stated income is a setting, never a movement',
  ),
  LegacyKindEntry.mapsTo(_d, 'Assets', kKindAsset),
  LegacyKindEntry.mapsTo(
    _d,
    'FinanceTransactions',
    kKindMovement,
    'amount real to amountMinor and currency (legacy_value_converters)',
  ),
  LegacyKindEntry.protect(
    _d,
    'PortfolioSnapshots',
    'value at a date in a real column; measurement would round money',
  ),
  LegacyKindEntry.mapsTo(_d, 'FinanceBudgets', kKindIntent, 'budget'),
  LegacyKindEntry.mapsTo(_d, 'FinanceGoals', kKindIntent),
  LegacyKindEntry.mapsTo(
    _d,
    'Subscriptions',
    kKindIntent,
    'a plan; a paid charge is a separate movement, never made up here',
  ),
  LegacyKindEntry.mapsTo(_d, 'PhysicalAssets', kKindAsset),
  LegacyKindEntry.mapsTo(_d, 'AssetMaintenanceRecords', kKindEvent, 'repair'),
  LegacyKindEntry.mapsTo(_d, 'AssetReminders', kKindIntent, 'reminder'),
  LegacyKindEntry.protect(
    _d,
    'LifeProfiles',
    'identity text is a setting; a memory only by the person\'s choice',
  ),
  LegacyKindEntry.mapsTo(_d, 'LongTermGoals', kKindIntent),
  LegacyKindEntry.mapsTo(_d, 'GoalProgressLogs', kKindMeasurement),
  LegacyKindEntry.protect(
    _d,
    'DailyAlignmentLogs',
    'own score next to a computed one in one row',
  ),
  LegacyKindEntry.mapsTo(_d, 'Routines', kKindIntent),
  LegacyKindEntry.mapsTo(_d, 'RoutineLogs', kKindEvent),
  LegacyKindEntry.protect(_d, 'Programs', _template),
  LegacyKindEntry.protect(_d, 'ProgramDays', _template),
  LegacyKindEntry.mapsTo(
    _d,
    'ProgramEnrollments',
    kKindIntent,
    'enrolment and progress',
  ),
  LegacyKindEntry.protect(_d, 'DailyEntries', _mixed),
  LegacyKindEntry.protect(
    _d,
    'LegacyWeeklySummaries',
    'old scores without a source hash; sources may be gone',
  ),
  LegacyKindEntry.protect(
    _d,
    'LegacyMonthlySummaries',
    'old scores without a source hash; sources may be gone',
  ),
  LegacyKindEntry.protect(_d, 'DailyStatus', _mixed),
  LegacyKindEntry.exempt(_d, 'WeeklySummaries', '$_cache (source hash)'),
  LegacyKindEntry.exempt(_d, 'MonthlySummaries', '$_cache (source hash)'),
  LegacyKindEntry.exempt(_d, 'AlignmentDays', '$_cache (source hash)'),
  LegacyKindEntry.mapsTo(
    _d,
    'CaptureCandidates',
    kKindInference,
    'sourceText and rawText are kept as capture_input too',
  ),
  LegacyKindEntry.mapsTo(_d, 'PendingCaptureDrafts', kKindInference),
  LegacyKindEntry.exempt(_d, 'WriteJournals', _journal),
  LegacyKindEntry.exempt(_d, 'WriteJournalSteps', _journal),

  // ---- Drift: BrainDatabase ----
  LegacyKindEntry.mapsTo(
    _d,
    'Cells',
    kKindMemory,
    'by family, see the brain entries',
  ),
  LegacyKindEntry.mapsTo(_d, 'Edges', kKindMemory, 'relation = relatedIds'),
  LegacyKindEntry.exempt(_d, 'Vectors', 'embedding cache; recomputed'),

  // ---- Brain: Cells.family ----
  LegacyKindEntry.mapsTo(_b, 'event', kKindEvent),
  LegacyKindEntry.mapsTo(_b, 'measurement', kKindMeasurement),
  LegacyKindEntry.protect(
    _b,
    'entity',
    'vehicle, stock, illness, allergy, medicine, account mixed',
  ),
  LegacyKindEntry.protect(
    _b,
    'concept',
    'mood, label, place mixed; memory or measurement unclear',
  ),
  LegacyKindEntry.mapsTo(_b, 'goal', kKindIntent),
  LegacyKindEntry.mapsTo(_b, 'inference', kKindInference),

  // ---- Hive boxes ----
  LegacyKindEntry.protect(
    _x,
    'ai_feedback',
    'the person\'s feedback on answers',
  ),
  LegacyKindEntry.exempt(
    _x,
    'app_meta',
    'device keys only; personal keys moved out (box exit inventory test)',
  ),
  LegacyKindEntry.split(_x, 'app_meta_personal', 'each key has an entry'),
  LegacyKindEntry.mapsTo(_x, 'ai_memory_facts', kKindMemory, 'fact text'),
  LegacyKindEntry.exempt(_x, 'ai_summary_cache', _cache),
  LegacyKindEntry.exempt(_x, 'app_health_logs', 'app error codes, no content'),
  LegacyKindEntry.mapsTo(
    _x,
    'bloodwork_entries',
    kKindMeasurement,
    'lab value: metric, unit, value',
  ),
  LegacyKindEntry.protect(
    _x,
    'brain_hidden_insights',
    'the person\'s choice to hide insights; a setting',
  ),
  LegacyKindEntry.protect(
    _x,
    'conflict_audits',
    'sync conflict log may hold earlier values',
  ),
  LegacyKindEntry.mapsTo(_x, 'daily_log_entries', kKindMeasurement),
  LegacyKindEntry.protect(_x, 'daily_summaries', 'boxes of DailySummary'),
  LegacyKindEntry.protect(
    _x,
    'education_daily_completion',
    'day progress whose sources may be gone',
  ),
  LegacyKindEntry.protect(
    _x,
    'education_daily_progress',
    'day progress whose sources may be gone',
  ),
  LegacyKindEntry.mapsTo(_x, 'education_plans', kKindIntent),
  LegacyKindEntry.protect(_x, 'education_routine_templates', _template),
  LegacyKindEntry.protect(_x, 'education_settings', _plan),
  LegacyKindEntry.mapsTo(_x, 'education_task_entities', kKindIntent),
  LegacyKindEntry.mapsTo(_x, 'education_tasks', kKindIntent),
  LegacyKindEntry.mapsTo(_x, 'education_trackers', kKindIntent),
  LegacyKindEntry.protect(
    _x,
    'finance_bridge_journal',
    'finance bridge log may hold amounts',
  ),
  LegacyKindEntry.mapsTo(
    _x,
    'finance_daily_entries',
    kKindMovement,
    'amount to amountMinor and currency (legacy_value_converters)',
  ),
  LegacyKindEntry.mapsTo(_x, 'finance_portfolio_assets', kKindAsset),
  LegacyKindEntry.protect(
    _x,
    'finance_portfolio_snapshots',
    'same as PortfolioSnapshots',
  ),
  LegacyKindEntry.protect(_x, 'finance_prefs', _plan),
  LegacyKindEntry.protect(_x, 'finance_rules', 'the person\'s own rules'),
  LegacyKindEntry.exempt(_x, 'health_baselines_rolling', _cache),
  LegacyKindEntry.mapsTo(_x, 'health_daily_entries', kKindMeasurement),
  LegacyKindEntry.protect(
    _x,
    'health_inventory',
    'medicine stock or plan cannot be told apart',
  ),
  LegacyKindEntry.exempt(_x, 'health_v2_cache', _cache),
  LegacyKindEntry.mapsTo(
    _x,
    'l3_capture_events',
    kKindCaptureInput,
    'raw captured text',
  ),
  LegacyKindEntry.mapsTo(_x, 'nutrition_meal_entries', kKindEvent, 'meal'),
  LegacyKindEntry.mapsTo(_x, 'nutrition_daily_goals', kKindIntent, 'target'),
  LegacyKindEntry.mapsTo(_x, 'life_habit_logs', kKindEvent),
  LegacyKindEntry.mapsTo(_x, 'life_habits', kKindIntent),
  LegacyKindEntry.protect(
    _x,
    'lifecenter_alignment_snapshots',
    'own and computed scores together',
  ),
  LegacyKindEntry.protect(_x, 'lifecenter_entries', _mixed),
  LegacyKindEntry.split(
    _x,
    'lifeos',
    'main box: trackers, entries and plans have entries',
  ),
  LegacyKindEntry.mapsTo(
    _x,
    'lifeos#trackers',
    kKindIntent,
    'a tracker is a plan to follow (title, active or archived)',
  ),
  LegacyKindEntry.mapsTo(
    _x,
    'lifeos#tracker_entries',
    kKindMeasurement,
    'metric = tracker, unit, value',
  ),
  LegacyKindEntry.mapsTo(_x, 'lifeos#tracker_plans', kKindIntent),
  LegacyKindEntry.protect(
    _x,
    'lifeos_categories',
    'the person\'s own grouping; no kind',
  ),
  LegacyKindEntry.mapsTo(
    _x,
    'lifeos_category_entries',
    kKindMeasurement,
    'older form of tracker entries',
  ),
  LegacyKindEntry.mapsTo(_x, 'lifeos_category_plans', kKindIntent),
  LegacyKindEntry.protect(_x, 'lifeos_daily', 'old day box; content mixed'),
  LegacyKindEntry.mapsTo(_x, 'lifeos_lifestyle', kKindEvent, 'activity'),
  LegacyKindEntry.exempt(
    _x,
    'lifeos_tombstones',
    'deletion marks; the copy reads them to skip deleted records',
  ),
  LegacyKindEntry.exempt(_x, 'onboarding_flags', 'setup screen state'),
  LegacyKindEntry.mapsTo(_x, 'quarterly_plans', kKindIntent),
  LegacyKindEntry.exempt(_x, 'restore_intent_v1', _marker),
  LegacyKindEntry.protect(
    _x,
    'resync_backups',
    'copies of records waiting for a new sync',
  ),
  LegacyKindEntry.split(_x, 'secure_settings', 'each key has an entry'),
  LegacyKindEntry.protect(
    _x,
    'streak_day_statuses',
    'day marks may hold the person\'s own pauses',
  ),
  LegacyKindEntry.exempt(_x, 'streak_user_status', _cache),
  LegacyKindEntry.protect(_x, 'today_focus', 'chosen focus areas; a setting'),
  LegacyKindEntry.protect(_x, 'user_identity', _profile),
  LegacyKindEntry.protect(_x, 'user_profile', _profile),
  LegacyKindEntry.mapsTo(_x, 'vehicles_data', kKindAsset, 'vehicle'),
  LegacyKindEntry.exempt(_x, 'weekly_insights', _cache),
  LegacyKindEntry.exempt(_x, 'box_cipher_registry', _marker),
  LegacyKindEntry.exempt(_x, 'hive_encryption_migration', _marker),
  LegacyKindEntry.exempt(_x, 'lifeos_events', 'no writer; stays empty'),
  LegacyKindEntry.exempt(_x, 'lifeos_snapshots', 'no writer; stays empty'),

  // ---- Settings keys: personal meta box (PersonalMetaBox.keys) ----
  LegacyKindEntry.protect(_s, 'reminders', 'the person\'s reminders and texts'),
  LegacyKindEntry.protect(_s, 'permaScores', 'questionnaire answers'),
  LegacyKindEntry.protect(_s, 'swlsAssessments', 'questionnaire answers'),
  LegacyKindEntry.protect(_s, 'okrCycles', _plan),
  LegacyKindEntry.protect(_s, 'okrObjectives', _plan),
  LegacyKindEntry.protect(_s, 'okrKeyResults', _plan),
  LegacyKindEntry.protect(_s, 'okrHealthChecks', _plan),
  LegacyKindEntry.protect(_s, 'okrMetricLinks', _plan),
  LegacyKindEntry.protect(_s, 'habitLogs', 'habit log inside a setting'),
  LegacyKindEntry.protect(_s, 'habitStacks', _plan),
  LegacyKindEntry.exempt(
    _s,
    'providerCredentialDenied',
    'which provider refused; no content of a person',
  ),
  LegacyKindEntry.exempt(
    _s,
    'providerCredentialAccountBinding',
    'binding of a credential to the device account; re-created',
  ),
  LegacyKindEntry.protect(_s, 'hydrationGoalMl', _plan),
  LegacyKindEntry.protect(_s, 'hydrationReminderMin', _plan),
  LegacyKindEntry.protect(
    _s,
    'lastHealthSyncTime',
    'time of the person\'s own health sync; doubt',
  ),
  LegacyKindEntry.exempt(_s, 'reviewActiveDays', _counter),
  LegacyKindEntry.exempt(_s, 'reviewLastPromptAt', _counter),
  LegacyKindEntry.exempt(_s, 'reviewPromptCount', _counter),
  LegacyKindEntry.protect(
    _s,
    'gemmaDownloadConsentV1',
    'a consent decision; kept as proof',
  ),
  LegacyKindEntry.exempt(_s, 'debugPremiumOverride', 'developer hook'),

  // ---- Settings keys: secure storage, secure settings box, preferences ----
  LegacyKindEntry.exempt(_s, '_financeOwnerV1', _marker),
  LegacyKindEntry.exempt(_s, '__failure_journal_probe__', _marker),
  LegacyKindEntry.exempt(_s, 'app_lock.enabled', 'device lock switch'),
  LegacyKindEntry.exempt(
    _s,
    'consent.pending_withdrawal.v1',
    'state of a running privacy job; stays in place',
  ),
  LegacyKindEntry.exempt(
    _s,
    'consent.purge_pending.v1',
    'state of a running privacy job; stays in place',
  ),
  LegacyKindEntry.protect(
    _s,
    'consent.records.v1',
    'the person\'s consent history; kept as proof',
  ),
  LegacyKindEntry.protect(
    _s,
    'consent.records.v1.unreadable',
    'unreadable consent history; kept as found',
  ),
  LegacyKindEntry.exempt(_s, 'consent.server_synced.v1', _marker),
  LegacyKindEntry.exempt(_s, 'health_connected', 'device health link switch'),
  LegacyKindEntry.protect(_s, 'health_meds_management', _plan),
  LegacyKindEntry.protect(_s, 'health_nutrition_plans', _plan),
  LegacyKindEntry.protect(_s, 'health_routines', _plan),
  LegacyKindEntry.protect(_s, 'health_training_programs', _plan),
  LegacyKindEntry.exempt(_s, 'integrity_last_failure_time', _counter),
  LegacyKindEntry.exempt(_s, 'integrity_last_failure_type', _counter),
  LegacyKindEntry.exempt(_s, 'integrity_retry_count', _counter),
  LegacyKindEntry.exempt(_s, 'integrity_stuck_starts', _counter),
  LegacyKindEntry.exempt(_s, 'leftover_source_proven', _marker),
  LegacyKindEntry.exempt(_s, 'lifeos_db_active_key_id', _secret),
  LegacyKindEntry.exempt(_s, 'lifeos_device_id', _marker),
  LegacyKindEntry.exempt(_s, 'lifeos_entitlement_check', _marker),
  LegacyKindEntry.exempt(_s, 'lifeos_hive_encryption_key', _secret),
  LegacyKindEntry.exempt(_s, 'lifeos_set_aside_erase_pending', _marker),
  LegacyKindEntry.exempt(_s, 'lifeos_temp_erase_before_ms', _marker),
  LegacyKindEntry.exempt(_s, 'mcp.tokens.v1', _secret),
  LegacyKindEntry.exempt(_s, 'memory_facts.last_purge_at', _counter),
  LegacyKindEntry.exempt(_s, 'mentor.notice.frequency', 'screen preference'),
  LegacyKindEntry.exempt(_s, 'mentor_persona_id', 'screen preference'),
  LegacyKindEntry.exempt(_s, 'receipt.scan.rationale.seen', _marker),
  LegacyKindEntry.exempt(_s, 'reminder_texts_version', _marker),
  LegacyKindEntry.protect(_s, 'settings', 'secure settings blob; doubt'),
  LegacyKindEntry.exempt(_s, 'streak.enabled', 'feature switch'),
  LegacyKindEntry.protect(
    _s,
    'streak.pausedRanges',
    'the person\'s own pauses of the streak',
  ),
  LegacyKindEntry.protect(
    _s,
    'streak.pausedSince',
    'the person\'s own pause of the streak',
  ),
  LegacyKindEntry.exempt(_s, 'supabase.auth.token', _secret),
  LegacyKindEntry.protect(_s, 'userProfile', _profile),
  LegacyKindEntry.exempt(
    _s,
    'integrity_wipe_state',
    'state of a running wipe; stays in place',
  ),
  LegacyKindEntry.exempt(_s, 'sync key material (per account)', _secret),
  LegacyKindEntry.exempt(_s, 'transfer key material (per transfer)', _secret),
];

/// Entry for (store, name); null when there is none.
LegacyKindEntry? lookupLegacyKind(LegacyStore store, String name) {
  for (final e in kLegacyKindMap) {
    if (e.store == store && e.name == name) return e;
  }
  return null;
}
