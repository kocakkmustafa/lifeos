// L2-093 r6: every Drift table and Hive box of the old store map that holds
// something of a person is either read by the record search or named here
// with the reason it is not. A new table or box, or a removed one, turns
// this red until it is placed; a table read by the search must be one the
// readers name.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';

/// Read by the search, and where.
const Map<String, String> _searched = {
  'FinanceTransactions': 'old_entries_search_source.dart (money)',
  'HealthDailyLogs': 'old_entries_search_source.dart (day logs)',
  'health_daily_entries': 'old_entries_search_source.dart (day entries)',
  'StudyDailyLogs': 'old_tables_search_source.dart',
  'Assets': 'old_tables_search_source.dart',
  'PortfolioSnapshots': 'old_tables_search_source.dart',
  'FinanceBudgets': 'old_tables_search_source.dart',
  'FinanceGoals': 'old_tables_search_source.dart',
  'Subscriptions': 'old_tables_search_source.dart',
  'PhysicalAssets': 'old_tables_search_source.dart',
  'AssetMaintenanceRecords': 'old_tables_search_source.dart',
  'AssetReminders': 'old_tables_search_source.dart',
  'LongTermGoals': 'old_tables_search_source.dart',
  'GoalProgressLogs': 'old_tables_search_source.dart',
  'Routines': 'old_tables_search_source.dart',
  'RoutineLogs': 'old_tables_search_source.dart',
  'ProgramEnrollments': 'old_tables_search_source.dart',
  'Courses': 'old_tables_search_source.dart (its name, an education record)',
  'lifeos#journal_entries': 'old_tables_search_source.dart (journal)',
  'ai_memory_facts': 'memory_search_source.dart (kept memory facts)',
};

const String _setting =
    'a setting or a profile of the person, not a record they look for; '
    'shown and changed on its own settings screen';
const String _plan =
    'a plan, target or template; the records made under it are searched';
const String _derived =
    'computed from other records (scores, summaries, progress, baselines); '
    'searching it would show the same thing twice or a value nobody typed';
const String _copy =
    'a copy kept for sync, conflict or undo of records that are searched '
    'where they live';
const String _proof =
    'a consent, declaration or purchase state; kept as proof, never a hit';
const String _draft =
    'not saved yet: a capture draft or candidate the person has not '
    'confirmed; it becomes a record when they do';
const String _relation = 'links between brain cells; no words of their own';
const String _dayBox =
    'a day container of mixed values (day record, day status); no field '
    'list until the row that splits it (requests/L2-045 6.2): read then';
const String _freeMap =
    'free-form map rows whose fields the old store map does not know '
    '(_freeMap); a reader needs the field list of its writer first, '
    'named follow-up of L2-093';
const String _healthBox =
    'health detail lists of the per-owner health box (workouts, meals, '
    'labs, medicines, moods, readings); fields differ per list, no field '
    'list yet; named follow-up of L2-093';
const String _doubt =
    'any other key, kept as found; its content is unknown, so nothing of it '
    'is shown';
const String _feedback =
    'the person\'s marks on the app (feedback, hidden insights, rules, '
    'rest status), not a record of their life';

/// Not read by the search, each with its reason.
const Map<String, String> _notSearched = {
  'UserProfiles': _setting,
  'HealthProfiles': _setting,
  'EducationProfiles': _setting,
  'FinanceProfiles': _setting,
  'LifeProfiles': _setting,
  'app_meta#scopes.userProfile': _setting,
  'app_meta#userProfile': _setting,
  'app_meta#scopes.todayFocusAreas': _setting,
  'user_identity': _setting,
  'user_profile': _setting,
  'education_settings': _setting,
  'finance_prefs': _setting,
  'today_focus': _setting,
  'onboarding_flags': _setting,
  'app_meta#personal_legacy': _setting,
  'WorkoutPrograms': _plan,
  'WorkoutExercises': _plan,
  'DietTargets': _plan,
  'HydrationTargets': _plan,
  'SleepTargets': _plan,
  'SupplementLists': _plan,
  'StudyPrograms': _plan,
  'Programs': _plan,
  'ProgramDays': _plan,
  'education_routine_templates': _plan,
  'education_plans': _plan,
  'nutrition_daily_goals': _plan,
  'quarterly_plans': _plan,
  'lifeos_category_plans': _plan,
  'health_v2_cache#health_meds_management': _plan,
  'health_v2_cache#health_nutrition_plans': _plan,
  'health_v2_cache#health_routines': _plan,
  'health_v2_cache#health_training_programs': _plan,
  'DailyAlignmentLogs': _derived,
  'LegacyWeeklySummaries': _derived,
  'LegacyMonthlySummaries': _derived,
  'lifecenter_alignment_snapshots': _derived,
  'weekly_insights': _derived,
  'health_baselines_rolling': _derived,
  'health_v2_cache#snapshots_list': _derived,
  'education_daily_completion': _derived,
  'education_daily_progress': _derived,
  'l3_capture_events': _derived,
  'streak_day_statuses': _feedback,
  'conflict_audits': _copy,
  'resync_backups': _copy,
  'app_meta#scopes.syncResurrectionHeld': _copy,
  'app_meta#scopes.syncResyncBackup': _copy,
  'app_meta#scopes.sync_state': _copy,
  'finance_bridge_journal': _copy,
  'lifeos_events': _copy,
  'lifeos_snapshots': _copy,
  'app_meta#consents': _proof,
  'app_meta#medicalDisclaimerAccepted': _proof,
  'app_meta#ageDeclaration': _proof,
  'app_meta#premium': _proof,
  'app_meta#scopes.entitlement': _proof,
  'app_meta#test_identity': _proof,
  'CaptureCandidates': _draft,
  'PendingCaptureDrafts': _draft,
  'Edges': _relation,
  'DailyEntries': _dayBox,
  'DailyStatus': _dayBox,
  'daily_summaries': _dayBox,
  'lifeos_daily': _dayBox,
  'lifecenter_entries': _dayBox,
  'bloodwork_entries': _freeMap,
  'daily_log_entries': _freeMap,
  'education_task_entities': _freeMap,
  'education_tasks': _freeMap,
  'education_trackers': _freeMap,
  'finance_daily_entries': _freeMap,
  'finance_portfolio_assets': _freeMap,
  'finance_portfolio_snapshots': _freeMap,
  'nutrition_meal_entries': _freeMap,
  'life_habit_logs': _freeMap,
  'life_habits': _freeMap,
  'lifeos_lifestyle': _freeMap,
  'vehicles_data': _freeMap,
  'lifeos_categories': _freeMap,
  'lifeos_category_entries': _freeMap,
  'health_inventory': _freeMap,
  'lifeos#people_cards_v1': _freeMap,
  'health_v2_cache#workouts_list': _healthBox,
  'health_v2_cache#cardio_list': _healthBox,
  'health_v2_cache#nutrition_list': _healthBox,
  'health_v2_cache#bloodTests_list': _healthBox,
  'health_v2_cache#medDocs_list': _healthBox,
  'health_v2_cache#medications_list': _healthBox,
  'health_v2_cache#bodyMeasure_list': _healthBox,
  'health_v2_cache#mood_list': _healthBox,
  'health_v2_cache#bio_list_<metric>': _healthBox,
  'health_v2_cache#routine_<y>_<m>_<d>': _healthBox,
  'health_v2_cache#meds_<y>_<m>_<d>': _healthBox,
  'health_v2_cache#fitness_<y>_<m>_<d>': _healthBox,
  'health_v2_cache#pss10_list': _healthBox,
  'health_v2_cache#other': _doubt,
  'app_meta#scopes.other': _doubt,
  'app_meta#other': _doubt,
  'lifeos#other': _doubt,
  'ai_feedback': _feedback,
  'brain_hidden_insights': _feedback,
  'finance_rules': _feedback,
  'streak_user_status': _feedback,
};

/// Tables and boxes of the map that hold something of a person.
List<LegacyKindEntry> get _personal => [
  for (final e in kLegacyKindMap)
    if ((e.store == LegacyStore.drift || e.store == LegacyStore.box) &&
        e.outcome != LegacyOutcome.exempt &&
        e.outcome != LegacyOutcome.split)
      e,
];

void main() {
  test('every table and box of a person is searched or named with its '
      'reason, and nothing else is named', () {
    final names = {for (final e in _personal) e.name};
    final placed = {..._searched.keys, ..._notSearched.keys};
    expect(
      _searched.keys.toSet().intersection(_notSearched.keys.toSet()),
      isEmpty,
    );
    expect(names.difference(placed), isEmpty, reason: 'not placed yet');
    expect(placed.difference(names), isEmpty, reason: 'not in the map');
  });

  test('the searched tables are the ones the readers read', () {
    final tables = {
      for (final e in _personal)
        if (e.store == LegacyStore.drift && _searched.containsKey(e.name))
          legacyColumnOf(e.name),
    };
    expect(tables, kOldSearchedTables);
    expect({
      for (final t in oldSearchTables) t.name,
      ...kOldTablesReadElsewhere,
    }, kOldSearchedTables);
  });
}
