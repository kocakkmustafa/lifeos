/// This barrel file exposes all data models (Drift generated rows and companions)
/// to the rest of the application, EXCEPT for the AppDatabase and DAOs.
/// The Presentation layer must import this instead of drift data classes directly.

/// This barrel file exposes all data models (Drift generated rows and companions)
/// to the rest of the application, EXCEPT for the AppDatabase and DAOs.
/// The Presentation layer must import this instead of drift data classes directly.

export 'core/user_profile.dart';
export 'core/app_setting.dart';
export 'health/health_profile.dart';
export 'health/workout_program.dart';
export 'health/workout_exercise.dart';
export 'health/diet_target.dart';
export 'health/hydration_target.dart';
export 'health/sleep_target.dart';
export 'health/supplement.dart';
export 'health/health_daily_log.dart';
export 'education/education_profile.dart';
export 'education/course.dart';
export 'education/study_program.dart';
export 'education/study_daily_log.dart';
export 'finance/finance_profile.dart';
export 'finance/asset.dart';
export 'finance/finance_transaction.dart';
export 'finance/portfolio_snapshot.dart';
export 'life/life_profile.dart';
export 'life/long_term_goal.dart';
export 'life/goal_progress_log.dart';
export 'life/daily_alignment_log.dart';
export 'cross_module/routine.dart';
export 'cross_module/routine_log.dart';
export 'cross_module/daily_entry.dart';
export 'cross_module/legacy_weekly_summary.dart';
export 'cross_module/legacy_monthly_summary.dart';
export 'cross_module/daily_status_entry.dart';
export 'global/goal.dart';
export 'global/routine_template.dart';
export 'global/routine_schedule.dart';
export 'global/routine_tracker_link.dart';
export 'global/tracker_definition.dart';
export 'global/tracker_entry.dart';
export '../summary/entities/weekly_summary.dart';
export '../summary/entities/monthly_summary.dart';
