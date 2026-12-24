/// L2-049 · Where every kind of the readable export stands in the PDF.
///
/// Every table and box that [FullExportService] writes has one place here.
/// A kind that is missing is not dropped: the PDF prints its records under
/// [RecordsPdfGroup.unmapped] and names it, and
/// `records_pdf_kinds_test.dart` turns red until it is placed here.
enum RecordsPdfGroup {
  profile,
  today,
  routines,
  goals,
  health,
  nutrition,
  education,
  finance,
  belongings,
  memory,
  records,
  settings,
  history,
  unmapped,
}

/// Kind (SQL table name or Hive box name) to its group. Order inside a
/// group is the order here.
const Map<String, RecordsPdfGroup> recordsPdfKinds = {
  // Profile
  'user_profiles': RecordsPdfGroup.profile,
  'life_profiles': RecordsPdfGroup.profile,
  'user_identity': RecordsPdfGroup.profile,
  'user_profile': RecordsPdfGroup.profile,
  'onboarding_states': RecordsPdfGroup.profile,
  'onboarding_flags': RecordsPdfGroup.profile,
  // Today, notes and summaries
  'daily_entries': RecordsPdfGroup.today,
  'daily_status': RecordsPdfGroup.today,
  'daily_log_entries': RecordsPdfGroup.today,
  'daily_summaries': RecordsPdfGroup.today,
  'lifeos_daily': RecordsPdfGroup.today,
  'lifeos': RecordsPdfGroup.today,
  'lifeos_events': RecordsPdfGroup.today,
  'lifeos_lifestyle': RecordsPdfGroup.today,
  'lifeos_categories': RecordsPdfGroup.today,
  'lifeos_category_entries': RecordsPdfGroup.today,
  'lifeos_category_plans': RecordsPdfGroup.today,
  'today_focus': RecordsPdfGroup.today,
  'today_card_configs': RecordsPdfGroup.today,
  'capture_candidates': RecordsPdfGroup.today,
  'pending_capture_drafts': RecordsPdfGroup.today,
  'l3_capture_events': RecordsPdfGroup.today,
  'weekly_summaries': RecordsPdfGroup.today,
  'monthly_summaries': RecordsPdfGroup.today,
  'legacy_weekly_summaries': RecordsPdfGroup.today,
  'legacy_monthly_summaries': RecordsPdfGroup.today,
  'weekly_insights': RecordsPdfGroup.today,
  // Routines, habits and programs
  'routines': RecordsPdfGroup.routines,
  'routine_logs': RecordsPdfGroup.routines,
  'programs': RecordsPdfGroup.routines,
  'program_days': RecordsPdfGroup.routines,
  'program_enrollments': RecordsPdfGroup.routines,
  'life_habits': RecordsPdfGroup.routines,
  'life_habit_logs': RecordsPdfGroup.routines,
  'streak_day_statuses': RecordsPdfGroup.routines,
  'streak_user_status': RecordsPdfGroup.routines,
  // Goals and alignment
  'long_term_goals': RecordsPdfGroup.goals,
  'goal_progress_logs': RecordsPdfGroup.goals,
  'daily_alignment_logs': RecordsPdfGroup.goals,
  'alignment_days': RecordsPdfGroup.goals,
  'quarterly_plans': RecordsPdfGroup.goals,
  'lifecenter_entries': RecordsPdfGroup.goals,
  'lifecenter_alignment_snapshots': RecordsPdfGroup.goals,
  // Health
  'health_profiles': RecordsPdfGroup.health,
  'health_daily_logs': RecordsPdfGroup.health,
  'workout_programs': RecordsPdfGroup.health,
  'workout_exercises': RecordsPdfGroup.health,
  'sleep_targets': RecordsPdfGroup.health,
  'hydration_targets': RecordsPdfGroup.health,
  'supplement_lists': RecordsPdfGroup.health,
  'health_daily_entries': RecordsPdfGroup.health,
  'health_inventory': RecordsPdfGroup.health,
  'health_v2_cache': RecordsPdfGroup.health,
  'health_baselines_rolling': RecordsPdfGroup.health,
  'bloodwork_entries': RecordsPdfGroup.health,
  // Nutrition
  'diet_targets': RecordsPdfGroup.nutrition,
  'nutrition_meal_entries': RecordsPdfGroup.nutrition,
  'nutrition_daily_goals': RecordsPdfGroup.nutrition,
  // Education
  'education_profiles': RecordsPdfGroup.education,
  'courses': RecordsPdfGroup.education,
  'study_programs': RecordsPdfGroup.education,
  'study_daily_logs': RecordsPdfGroup.education,
  'education_tasks': RecordsPdfGroup.education,
  'education_daily_progress': RecordsPdfGroup.education,
  'education_daily_completion': RecordsPdfGroup.education,
  'education_plans': RecordsPdfGroup.education,
  'education_routine_templates': RecordsPdfGroup.education,
  'education_settings': RecordsPdfGroup.education,
  'education_task_entities': RecordsPdfGroup.education,
  'education_trackers': RecordsPdfGroup.education,
  // Finance
  'finance_profiles': RecordsPdfGroup.finance,
  'finance_transactions': RecordsPdfGroup.finance,
  'finance_budgets': RecordsPdfGroup.finance,
  'finance_goals': RecordsPdfGroup.finance,
  'subscriptions': RecordsPdfGroup.finance,
  'assets': RecordsPdfGroup.finance,
  'portfolio_snapshots': RecordsPdfGroup.finance,
  'finance_daily_entries': RecordsPdfGroup.finance,
  'finance_portfolio_assets': RecordsPdfGroup.finance,
  'finance_portfolio_snapshots': RecordsPdfGroup.finance,
  'finance_rules': RecordsPdfGroup.finance,
  'finance_prefs': RecordsPdfGroup.finance,
  'finance_bridge_journal': RecordsPdfGroup.finance,
  // Belongings and vehicles
  'physical_assets': RecordsPdfGroup.belongings,
  'asset_maintenance_records': RecordsPdfGroup.belongings,
  'asset_reminders': RecordsPdfGroup.belongings,
  'vehicles_data': RecordsPdfGroup.belongings,
  // Memory and AI
  'cells': RecordsPdfGroup.memory,
  'edges': RecordsPdfGroup.memory,
  'ai_memory_facts': RecordsPdfGroup.memory,
  'ai_feedback': RecordsPdfGroup.memory,
  'brain_hidden_insights': RecordsPdfGroup.memory,
  // The new record store
  'records': RecordsPdfGroup.records,
  'legacy_holds': RecordsPdfGroup.records,
  // Settings
  'app_settings': RecordsPdfGroup.settings,
  'app_meta': RecordsPdfGroup.settings,
  'app_meta_personal': RecordsPdfGroup.settings,
  // History: deletions, snapshots and kept copies
  'lifeos_tombstones': RecordsPdfGroup.history,
  'lifeos_snapshots': RecordsPdfGroup.history,
  'resync_backups': RecordsPdfGroup.history,
};

RecordsPdfGroup recordsPdfGroupOf(String kind) =>
    recordsPdfKinds[kind] ?? RecordsPdfGroup.unmapped;
