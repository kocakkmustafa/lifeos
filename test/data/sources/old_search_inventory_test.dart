// L2-093 r6: every store of the old store map and every part of a store
// (Drift tables, Hive boxes and their key families, the brain's cell
// families, the keys of the personal meta, the secure settings and the
// preferences, the stored Hive classes) is either read by the record search
// or named here with the reason it is not. The map itself is held complete
// against the source by test/domain/migration/legacy_kind_map_test.dart, so
// a new table, box, family or key that nobody classified turns this red;
// so does a name here that the map no longer has, and a part of a split
// that is not an entry of its own.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/sources/old_archive_search_source.dart';
import 'package:lifeos/data/sources/old_boxes_search_source.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';

const String _tables = 'old_tables_search_source.dart';
const String _words = 'personal_words_search_source.dart';
const String _archive =
    'old_archive_search_source.dart (every word of a value only earlier '
    'versions wrote)';
const String _boxes = 'old_boxes_search_source.dart';

/// Read by the search, and where. Keys are `<store>/<name>`.
const Map<String, String> kSearched = {
  'drift/FinanceTransactions': 'old_entries_search_source.dart (money)',
  'drift/HealthDailyLogs': 'old_entries_search_source.dart (day logs)',
  'box/health_daily_entries': 'old_entries_search_source.dart (day entries)',
  'box/finance_daily_entries':
      'old_entries_search_source.dart (money rows of the owner without their '
      'movement; a row with the id of a movement is its copy, found once)',
  'box/health_v2_cache#workouts_list':
      '$_boxes (program, session, exercises, notes)',
  'box/health_v2_cache#cardio_list': '$_boxes (activity)',
  'box/health_v2_cache#nutrition_list': '$_boxes (meal name)',
  'box/health_v2_cache#bloodTests_list': '$_boxes (lab, markers, notes)',
  'box/health_v2_cache#medDocs_list': '$_boxes (title, description)',
  'box/health_v2_cache#medications_list': '$_boxes (name, dose, notes)',
  'box/health_v2_cache#mood_list': '$_boxes (notes)',
  'box/bloodwork_entries': '$_boxes (marker, note)',
  'box/health_v2_cache#health_meds_management':
      '$_boxes (the medicines the person keeps: name, dose, goal, notes)',
  'box/health_v2_cache#meds_<y>_<m>_<d>': '$_boxes (name and dose)',
  'box/quarterly_plans': '$_boxes (title, vision, goals)',
  'box/life_habits': '$_boxes (the habit\'s name)',
  'box/life_habit_logs': '$_boxes (the notes of a habit\'s day)',
  'box/lifeos_lifestyle': '$_boxes (activity title and notes, factor notes)',
  'box/lifecenter_entries': '$_boxes (the note and its category)',
  'box/education_tasks': '$_boxes (title, description)',
  'box/education_trackers': '$_boxes (title, provider, notes)',
  'box/health_v2_cache#health_training_programs': '$_boxes (name, notes)',
  'box/health_v2_cache#health_nutrition_plans': '$_boxes (name, notes)',
  'box/health_v2_cache#health_routines': '$_boxes (name, notes)',
  'box/education_routine_templates': '$_boxes (name, block titles)',
  'box/education_plans': '$_boxes (block titles)',
  'box/education_task_entities': '$_boxes (title)',
  'drift/StudyDailyLogs': _tables,
  'drift/Assets': _tables,
  'drift/PortfolioSnapshots': _tables,
  'drift/FinanceBudgets': _tables,
  'drift/FinanceGoals': _tables,
  'drift/Subscriptions': _tables,
  'drift/PhysicalAssets': _tables,
  'drift/AssetMaintenanceRecords': _tables,
  'drift/AssetReminders': _tables,
  'drift/LongTermGoals': _tables,
  'drift/GoalProgressLogs': _tables,
  'drift/Routines': _tables,
  'drift/RoutineLogs': _tables,
  'drift/ProgramEnrollments': _tables,
  'drift/Courses': '$_tables (its name, an education record)',
  'box/lifeos#journal_entries': '$_tables (journal)',
  'box/lifeos_category_entries': '$_tables (tracker entries)',
  'box/lifeos_categories': '$_tables (the tracker\'s name, with each entry)',
  'box/lifeos_category_plans': '$_tables (tracker plans: title and text)',
  'box/ai_memory_facts': 'memory_search_source.dart (kept memory facts)',
  'box/health_inventory': '$_words (medicine stock: name, servings)',
  'box/lifeos#people_cards_v1': '$_words (people cards: name, mentions)',
  'setting/reminders': '$_words (reminder texts)',
  'setting/gratitude_<day>_l<n>': '$_words (gratitude lines of a day)',
  'box/nutrition_meal_entries': _archive,
  'box/vehicles_data': _archive,
  'box/lifeos_daily': _archive,
  'box/daily_log_entries': _archive,
  'box/lifeos_events': _archive,
  'box/lifeos_snapshots': _archive,
  'box/health_v2_cache#routine_<y>_<m>_<d>': _archive,
  'box/health_v2_cache#fitness_<y>_<m>_<d>': _archive,
  'setting/okrCycles': _archive,
  'setting/okrObjectives': _archive,
  'setting/okrKeyResults': _archive,
  'setting/okrHealthChecks': _archive,
  'brain/event':
      'brain_search_source.dart (every word of an event cell; only earlier '
      'versions wrote them)',
  'brain/measurement':
      'brain_search_source.dart (the day\'s mood with its note and '
      'gratitude line); its other cells are numbers (energy, anxiety, '
      'height, weight) or repeat records searched where they live',
  'brain/entity':
      'brain_search_source.dart (illnesses, allergies, medicines and '
      'supplements typed at setup); its other cells are seeded by the app '
      '(the cycle profile)',
  'brain/concept':
      'brain_search_source.dart (who the person is and wants to be); its '
      'other cells are seeded by the app or chosen from a list (values, '
      'age, sex, targets, activity level)',
  'brain/goal':
      'brain_search_source.dart (goals the person stated or set); a '
      'fitness goal is chosen from a list',
};

// ---- Reasons. Each says why a person would not look for the words there:
// nothing they typed, or a copy of something searched. 'No reader yet' is
// no reason (the last test).

const String _split =
    'a store split into parts: each part is an entry of the map and is '
    'placed here on its own';
const String _class =
    'a stored Hive class, not a store: its values sit inside a box of this '
    'list and go with that box (the day classes in daily_summaries); no '
    'screen of this version reads one apart from its box';
const String _exempt =
    'the map marks it as holding nothing a person saved (its reason stands '
    'in the map: a cache, a marker, a key, a job state, the new store or '
    'its journal); nothing to find';
const String _setting =
    'a setting, a choice or a profile of the person, shown and changed on '
    'its own screen; not a record they look for';
const String _unfilled =
    'a table no released version filled: its one writer (the health '
    'onboarding) is called by no screen in 1.6.1 or 1.6.2';
const String _plan =
    'a plan or catalogue (targets, programs, templates); its records are '
    'named on their own lines of this list';
const String _proof =
    'a consent, declaration or purchase state, kept as proof; never a hit';
const String _draft =
    'not saved yet: a capture draft, candidate or pending chat note the '
    'person has not confirmed; it becomes a record when they do';
const String _questionnaire =
    'answers to the app\'s own questionnaires (numbers on fixed questions), '
    'shown on their own screen; no words the person typed';
const String _links =
    'which record belongs to which (ids only); their words stand in the '
    'records themselves';
const String _relation = 'links between brain cells; no words of their own';
const String _ritualDays =
    'which ritual was started, finished or skipped and which fixed questions '
    'were asked on the last 14 dates, and its off switch; never a word of an '
    'answer (each answer is a record of its own area and is searched there)';
const String _derived =
    'computed by the app from other records (scores, summaries, insights, '
    'progress); a value nobody typed';
const String _numbers =
    'a history of numbers (rolling health baselines) with no typed words; '
    'nothing a word could find';
const String _sync =
    'a copy kept for sync, conflict or undo of records that are searched '
    'where they live';
const String _portfolioBox =
    'the portfolio of an earlier store: no version since before 1.6.1 '
    'writes it, and the money summary only adds its values up; the '
    'person\'s portfolio is the asset table, searched';
const String _summaryBox =
    'day containers of versions before 1.6.1 (no writer since); the only '
    'screen that reads them shows minutes studied and a count of tasks, no '
    'words of theirs';
const String _dayFlags =
    'per day only whether each area has an entry (yes or no), or the '
    'app\'s scores of a day; nothing typed';
const String _measures =
    'numbers only (body measurements in cm, readings of a metric with its '
    'unit chosen from a list); no typed words';
const String _legacyKeys =
    'old values of the personal meta keys still in app_meta: read through '
    'the personal meta, which falls back to them for the owner of the '
    'device\'s bare values only (the reminder texts are searched that way); '
    'every key is placed on its own setting line';
const String _habitMarks =
    'marks of a day (a habit id, the day and the time it was marked), no '
    'words of their own; the habit\'s name stands in life_habits';
const String _origins =
    'the person\'s own sentence behind a saved record; the record it made '
    'is searched where it lives';
const String _feedback =
    'the person\'s marks on the app (feedback on answers, hidden insights, '
    'own rules, rest status, streak pauses), not a record of their life';
const String _doubt =
    'any other key, kept as found; its content is unknown, so nothing of it '
    'is shown';

/// Not read by the search, each with its reason. Keys are `<store>/<name>`.
const Map<String, String> kNotSearched = {
  // ---- splits
  'drift/Cells': _split,
  'box/app_meta': _split,
  'box/app_meta_personal': _split,
  'box/health_v2_cache': _split,
  'box/lifeos': _split,
  'box/secure_settings': _split,
  // ---- stored Hive classes
  'hive/DailySummary': _class,
  'hive/TrackedValue': _class,
  'hive/ComputedStress': _class,
  'hive/StressFactor': _class,
  'hive/DailyHealthData': _class,
  'hive/DailyMeal': _class,
  'hive/WorkoutExercise': _class,
  'hive/DailyMed': _class,
  'hive/DailyEducationData': _class,
  'hive/DailyTask': _class,
  'hive/DailyFinanceData': _class,
  'hive/DailyLifeData': _class,
  'hive/CoursePriority': _class,
  'hive/TaskStatus': _class,
  'hive/SkillMasteryLevel': _class,
  'hive/SkillNode': _class,
  'hive/EducationTask': _class,
  'hive/EducationLesson': _class,
  'hive/EducationModule': _class,
  'hive/EducationCourse': _class,
  'hive/FocusSession': _class,
  'hive/EducationDailySnapshot': _class,
  'hive/PlannedScheduleItem': _class,
  'hive/GrowthRecommendationModel': _class,
  'hive/SkillMetricModel': _class,
  'hive/GrowthProfileModel': _class,
  // ---- brain cell families
  'brain/inference': _derived,
  'drift/Edges': _relation,
  // ---- Drift tables
  'drift/UserProfiles': _setting,
  'drift/HealthProfiles': _setting,
  'drift/EducationProfiles': _setting,
  'drift/FinanceProfiles': _setting,
  'drift/LifeProfiles': _setting,
  'drift/WorkoutPrograms': _plan,
  'drift/WorkoutExercises': _unfilled,
  'drift/DietTargets': _plan,
  'drift/HydrationTargets': _plan,
  'drift/SleepTargets': _plan,
  'drift/SupplementLists': _unfilled,
  'drift/StudyPrograms': _plan,
  'drift/Programs': _plan,
  'drift/ProgramDays': _plan,
  'drift/DailyAlignmentLogs': _derived,
  'drift/LegacyWeeklySummaries': _derived,
  'drift/LegacyMonthlySummaries': _derived,
  'drift/DailyEntries': _dayFlags,
  'drift/DailyStatus': _dayFlags,
  'drift/CaptureCandidates': _draft,
  'drift/PendingCaptureDrafts': _draft,
  'drift/AppSettings': _exempt,
  'drift/OnboardingStates': _exempt,
  'drift/TodayCardConfigs': _exempt,
  'drift/WeeklySummaries': _exempt,
  'drift/MonthlySummaries': _exempt,
  'drift/AlignmentDays': _exempt,
  'drift/WriteJournals': _exempt,
  'drift/WriteJournalSteps': _exempt,
  'drift/Records': _exempt,
  'drift/RecordOutbox': _exempt,
  'drift/LegacyHolds': _exempt,
  'drift/LegacyCopyRuns': _exempt,
  'drift/RecordSync': _exempt,
  'drift/RecordSyncNames': _exempt,
  'drift/RecordSyncPlaces': _exempt,
  'drift/Vectors': _exempt,
  // ---- Hive boxes and their parts
  'box/app_meta#scopes.userProfile': _setting,
  'box/app_meta#userProfile': _setting,
  'box/app_meta#scopes.todayFocusAreas': _setting,
  'box/app_meta#personal_legacy': _legacyKeys,
  'box/app_meta#consents': _proof,
  'box/app_meta#medicalDisclaimerAccepted': _proof,
  'box/app_meta#ageDeclaration': _proof,
  'box/app_meta#premium': _proof,
  'box/app_meta#scopes.entitlement': _proof,
  'box/app_meta#test_identity': _setting,
  'box/app_meta#scopes.syncResurrectionHeld': _sync,
  'box/app_meta#scopes.syncResyncBackup': _sync,
  'box/app_meta#scopes.sync_state': _sync,
  'box/app_meta#scopes.other': _doubt,
  'box/app_meta#other': _doubt,
  'box/app_meta#device_marks': _exempt,
  'box/user_identity': _setting,
  'box/user_profile': _setting,
  'box/education_settings': _setting,
  'box/finance_prefs': _setting,
  'box/today_focus': _setting,
  'box/onboarding_flags': _setting,
  'box/nutrition_daily_goals': _plan,
  'box/lifecenter_alignment_snapshots': _derived,
  'box/weekly_insights': _derived,
  'box/health_v2_cache#snapshots_list': _derived,
  'box/education_daily_completion': _derived,
  'box/education_daily_progress': _derived,
  'box/l3_capture_events': _derived,
  'box/health_baselines_rolling': _numbers,
  'box/conflict_audits': _sync,
  'box/resync_backups': _sync,
  'box/finance_bridge_journal': _sync,
  'box/daily_summaries': _summaryBox,
  'box/finance_portfolio_assets': _portfolioBox,
  'box/finance_portfolio_snapshots': _derived,
  'box/lifeos#other': _doubt,
  'box/health_v2_cache#bodyMeasure_list': _measures,
  'box/health_v2_cache#bio_list_<metric>': _measures,
  'box/health_v2_cache#pss10_list': _questionnaire,
  'box/health_v2_cache#other': _doubt,
  'box/ai_feedback': _feedback,
  'box/brain_hidden_insights': _feedback,
  'box/finance_rules': _feedback,
  'box/streak_user_status': _feedback,
  'box/streak_day_statuses': _feedback,
  'box/ai_summary_cache': _exempt,
  'box/app_health_logs': _exempt,
  'box/lifeos_tombstones': _exempt,
  'box/restore_intent_v1': _exempt,
  'box/box_cipher_registry': _exempt,
  'box/hive_encryption_migration': _exempt,
  // ---- keys of the personal meta (app_meta_personal)
  'setting/habitLogs': _habitMarks,
  'setting/permaScores': _questionnaire,
  'setting/swlsAssessments': _questionnaire,
  'setting/okrMetricLinks': _links,
  'setting/habitStacks': _links,
  'setting/story_origins': _origins,
  'setting/hydrationGoalMl': _plan,
  'setting/hydrationReminderMin': _setting,
  'setting/lastHealthSyncTime': _setting,
  'setting/gemmaDownloadConsentV1': _proof,
  'setting/source_status': _setting,
  'setting/story_bubbles_closed': _setting,
  'setting/story_ask_first': _setting,
  'setting/assistant_save_allowed': _setting,
  'setting/assistant_memory_allowed': _setting,
  'setting/weekly_goals': _setting,
  'setting/experiments': _setting,
  'setting/correction_rules': _feedback,
  'setting/meaning_consent': _proof,
  'setting/import_undo': _sync,
  'setting/app_meta_personal#other': _doubt,
  'setting/providerCredentialDenied': _exempt,
  'setting/providerCredentialAccountBinding': _exempt,
  'setting/reviewActiveDays': _exempt,
  'setting/reviewLastPromptAt': _exempt,
  'setting/reviewPromptCount': _exempt,
  'setting/debugPremiumOverride': _exempt,
  'setting/start.screen': _exempt,
  'setting/ritual_days': _ritualDays,
  'setting/own_marks':
      'which places without an owner the person wrote, each with a digest; '
      'never a word (the gratitude lines themselves are searched)',
  'setting/nutrition_targets': _plan,
  'setting/sick_day_answer':
      'whether the plans of a sick day were put off (a day, an answer, ids); '
      'never a word',
  // ---- keys of the secure settings, secure storage and preferences
  'setting/chat_pending_notes_v1': _draft,
  'setting/consent.records.v1': _proof,
  'setting/consent.records.v1.unreadable': _proof,
  'setting/on_device_llm_opt_in': _proof,
  'setting/mcp.tokens.v1': _proof,
  'setting/memory.learning': _setting,
  'setting/memory.sensitive.<category>': _setting,
  'setting/streak.pausedRanges': _feedback,
  'setting/streak.pausedSince': _feedback,
  'setting/user.persona': _setting,
  'setting/user.persona.<part>': _setting,
  'setting/preferences#other': _doubt,
  'setting/secure_storage#other': _doubt,
  'setting/secure_settings#other': _doubt,
  'setting/$kLegacySecretLikeKey': _doubt,
  'setting/__failure_journal_probe__': _exempt,
  'setting/app_lock.enabled': _exempt,
  'setting/capture_erase_v1::<scope>::<id>': _exempt,
  'setting/consent.pending_withdrawal.v1': _exempt,
  'setting/consent.purge_pending.v1': _exempt,
  'setting/consent.server_synced.v1': _exempt,
  'setting/health_connected': _exempt,
  'setting/integrity_last_failure_time': _exempt,
  'setting/integrity_last_failure_type': _exempt,
  'setting/integrity_retry_count': _exempt,
  'setting/integrity_stuck_starts': _exempt,
  'setting/integrity_wipe_state': _exempt,
  'setting/age_lock_kept': _exempt,
  'setting/meaning_forget_owed': _exempt,
  'setting/meaning_phone_mark': _exempt,
  'setting/leftover_source_proven': _exempt,
  'setting/lifeos_db_active_key_id': _exempt,
  'setting/lifeos_db_key_<id>': _exempt,
  'setting/lifeos_source_row_key.<owner>': _exempt,
  'setting/lifeos_device_id': _exempt,
  'setting/lifeos_entitlement_check': _exempt,
  'setting/lifeos_hive_encryption_key': _exempt,
  'setting/lifeos_set_aside_erase_pending': _exempt,
  'setting/lifeos_temp_erase_before_ms': _exempt,
  'setting/lifeos.provider_credential.v1.<suffix>': _exempt,
  'setting/lifeos.sync_recovery.device_key.v1.<binding>': _exempt,
  'setting/mcp.key.<tokenId>': _exempt,
  'setting/memory_facts.last_purge_at': _exempt,
  'setting/mentor.notice.frequency': _exempt,
  'setting/mentor_persona_id': _exempt,
  'setting/nehir.sensitive::<scope>': _setting,
  'setting/notice.clocks': _exempt,
  'setting/notice.done.<press>': _exempt,
  'setting/notice.off': _exempt,
  'setting/notice.offset': _exempt,
  'setting/notice.times': _exempt,
  'setting/notice.told': _exempt,
  'setting/receipt.scan.rationale.seen': _exempt,
  'setting/reminder_texts_version': _exempt,
  'setting/brain.storyShareFrom': _exempt,
  'setting/streak.enabled': _exempt,
  'setting/supabase.auth.token': _exempt,
  'setting/supabase.auth.token-code-verifier': _exempt,
  'setting/sb-<ref>-auth-token': _exempt,
  'setting/lifeos_sync_key_active_version_<account>': _exempt,
  'setting/lifeos_sync_key_v<n>_<account>': _exempt,
  'setting/lifeos_sync_key_pending_v<n>_<account>': _exempt,
  'setting/lifeos_sync_key_confirmed_v<n>_<account>': _exempt,
  'setting/lifeos_recovery_<mark>_<account>': _exempt,
  'setting/lifeos_sync_key_aside_<account>': _exempt,
};

/// The part of the box reader that reads each box placed as searched by it.
const Map<String, String> _archiveParts = {
  'box/nutrition_meal_entries': 'meal',
  'box/vehicles_data': 'vehicle',
  'box/lifeos_daily': 'day',
  'box/daily_log_entries': 'dayLog',
  'box/lifeos_events': 'event',
  'box/lifeos_snapshots': 'snapshot',
  'box/health_v2_cache#routine_<y>_<m>_<d>': 'routineDay',
  'box/health_v2_cache#fitness_<y>_<m>_<d>': 'fitnessDay',
  'setting/okrCycles': 'okr',
  'setting/okrObjectives': 'okr',
  'setting/okrKeyResults': 'okr',
  'setting/okrHealthChecks': 'okr',
};

const Map<String, String> _boxParts = {
  'box/health_v2_cache#workouts_list': 'workouts',
  'box/health_v2_cache#cardio_list': 'cardio',
  'box/health_v2_cache#nutrition_list': 'nutrition',
  'box/health_v2_cache#bloodTests_list': 'bloodTests',
  'box/health_v2_cache#medDocs_list': 'medDocs',
  'box/health_v2_cache#medications_list': 'medications',
  'box/health_v2_cache#mood_list': 'mood',
  'box/bloodwork_entries': 'bloodwork',
  'box/health_v2_cache#health_meds_management': 'medsPlan',
  'box/health_v2_cache#meds_<y>_<m>_<d>': 'medsDay',
  'box/quarterly_plans': 'quarterlyPlan',
  'box/life_habits': 'habit',
  'box/life_habit_logs': 'habitLog',
  'box/lifeos_lifestyle': 'lifestyle',
  'box/lifecenter_entries': 'lifecenter',
  'box/education_tasks': 'eduTask',
  'box/education_trackers': 'eduTracker',
  'box/education_task_entities': 'eduAssignment',
  'box/health_v2_cache#health_training_programs': 'trainingPlan',
  'box/health_v2_cache#health_nutrition_plans': 'eatingPlan',
  'box/health_v2_cache#health_routines': 'healthRoutine',
  'box/education_routine_templates': 'eduTemplate',
  'box/education_plans': 'eduPlan',
};

String _key(LegacyStore store, String name) => '${store.name}/$name';

/// What is wrong with [map] against this list: an entry nobody placed, a
/// name placed that the map does not have, a part of a split that is not an
/// entry of its own, an entry the map marks as holding nothing of a person
/// that is placed as something else, and one placed twice.
List<String> inventoryProblems(
  List<LegacyKindEntry> map, {
  Map<String, String> searched = kSearched,
  Map<String, String> notSearched = kNotSearched,
}) {
  final problems = <String>[];
  final entries = {for (final e in map) _key(e.store, e.name): e};
  for (final k in searched.keys.toSet().intersection(
    notSearched.keys.toSet(),
  )) {
    problems.add('placed twice: $k');
  }
  for (final k in entries.keys) {
    if (!searched.containsKey(k) && !notSearched.containsKey(k)) {
      problems.add('not placed: $k');
    }
  }
  for (final k in {...searched.keys, ...notSearched.keys}) {
    if (!entries.containsKey(k)) problems.add('not in the map: $k');
  }
  for (final e in map) {
    final k = _key(e.store, e.name);
    if (e.outcome == LegacyOutcome.split) {
      if (notSearched[k] != _split) problems.add('a split, not so placed: $k');
      for (final p in e.parts) {
        if (!entries.containsKey(_key(e.partStore!, p))) {
          problems.add('part without an entry: $k -> $p');
        }
      }
    } else if (notSearched[k] == _split) {
      problems.add('placed as a split, is none: $k');
    }
    if (e.outcome == LegacyOutcome.exempt &&
        e.store != LegacyStore.hive &&
        notSearched[k] != _exempt) {
      problems.add('exempt in the map, placed otherwise: $k');
    }
    if (e.outcome != LegacyOutcome.exempt && notSearched[k] == _exempt) {
      problems.add('placed as exempt, the map holds it: $k');
    }
  }
  return problems;
}

void main() {
  test('every store and every part of a store is searched or named with '
      'its reason, and nothing else is named', () {
    expect(inventoryProblems(kLegacyKindMap), isEmpty);
    // Every store of the map is covered, not only tables and boxes.
    expect({
      for (final e in kLegacyKindMap) e.store,
    }, LegacyStore.values.toSet());
  });

  test('a made-up new part of any store turns the guard red', () {
    for (final store in LegacyStore.values) {
      final made = LegacyKindEntry.protect(store, 'made_up_new', 'test');
      expect(inventoryProblems([...kLegacyKindMap, made]), [
        'not placed: ${store.name}/made_up_new',
      ], reason: store.name);
    }
    // A new key of the personal meta: a new part of its split and its
    // entry. Placed nowhere, it is red; placed, it is green.
    final personal = kLegacyKindMap.firstWhere(
      (e) => e.name == 'app_meta_personal',
    );
    final grown = [
      for (final e in kLegacyKindMap)
        if (identical(e, personal))
          LegacyKindEntry.split(
            e.store,
            e.name,
            e.note,
            partStore: e.partStore!,
            parts: [...e.parts, 'made_up_key'],
          )
        else
          e,
    ];
    expect(inventoryProblems(grown), [
      'part without an entry: box/app_meta_personal -> made_up_key',
    ]);
    final withEntry = [
      ...grown,
      const LegacyKindEntry.protect(LegacyStore.setting, 'made_up_key', 't'),
    ];
    expect(inventoryProblems(withEntry), ['not placed: setting/made_up_key']);
    expect(
      inventoryProblems(
        withEntry,
        notSearched: {...kNotSearched, 'setting/made_up_key': _setting},
      ),
      isEmpty,
    );
    // A new brain family and a new Hive class likewise.
    for (final made in const [
      LegacyKindEntry.protect(LegacyStore.brain, 'made_up_family', 't'),
      LegacyKindEntry.protect(LegacyStore.hive, 'MadeUpClass', 't'),
    ]) {
      expect(inventoryProblems([...kLegacyKindMap, made]), hasLength(1));
    }
  });

  test('a store that left the map, or one placed twice, turns it red', () {
    for (var i = 0; i < kLegacyKindMap.length; i += 17) {
      final less = [...kLegacyKindMap]..removeAt(i);
      expect(inventoryProblems(less), isNotEmpty, reason: '$i');
    }
    expect(
      inventoryProblems(
        kLegacyKindMap,
        notSearched: {...kNotSearched, 'drift/Routines': _plan},
      ),
      ['placed twice: drift/Routines'],
    );
  });

  test('no reason is a promise: what a person typed is searched, or the '
      'reason says why a person would not look for it there', () {
    final banned = RegExp(
      r'follow-up|no reader|not read yet|until the row|named later',
      caseSensitive: false,
    );
    expect([
      for (final MapEntry(:key, :value) in kNotSearched.entries)
        if (banned.hasMatch(value)) key,
    ], isEmpty);
    expect(banned.hasMatch('no reader yet: named follow-up'), isTrue);
  });

  test('the searched tables are the ones the readers read', () {
    final tables = {
      for (final e in kLegacyKindMap)
        if (e.store == LegacyStore.drift &&
            kSearched.containsKey(_key(e.store, e.name)))
          legacyColumnOf(e.name),
    };
    expect(tables, kOldSearchedTables);
    expect({
      for (final t in oldSearchTables) t.name,
      ...kOldTablesReadElsewhere,
    }, kOldSearchedTables);
  });

  test('the boxes placed as read by the box reader are the parts it reads', () {
    expect({
      for (final MapEntry(:key, :value) in kSearched.entries)
        if (value.startsWith(_boxes)) key,
    }, _boxParts.keys.toSet());
    expect(_boxParts.values.toSet(), kOldBoxParts);
  });

  test('the stores only earlier versions wrote are the parts the archive '
      'reader reads', () {
    expect({
      for (final MapEntry(:key, :value) in kSearched.entries)
        if (value == _archive) key,
    }, _archiveParts.keys.toSet());
    expect(_archiveParts.values.toSet(), kArchiveParts);
    expect({
      for (final k in _archiveParts.keys)
        if (k.startsWith('setting/')) k.substring('setting/'.length),
    }, kArchiveMetaKeys);
  });
}
