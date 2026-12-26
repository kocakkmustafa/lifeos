/// L2-093 r7 — where a found record stands in the app: the screen that shows
/// it, from the ref of its hit. A hit opens the record first
/// (`RecordSearchView`); from there this place is one tap away. Null when no
/// screen of this version shows that kind of value (a record of the new
/// store, a reminder text, the medicine stock, a medicine of the health
/// list, a value of a store only earlier versions wrote): the opened record
/// is then the place it is shown.
library;

/// The route of the screen that shows the record of [ref] on [day]
/// (`YYYYMMDD`), or null.
String? searchHitPlace(String ref, int day) {
  final colon = ref.indexOf(':');
  if (colon <= 0) return null;
  final prefix = ref.substring(0, colon);
  final rest = ref.substring(colon + 1);
  String dayKey() {
    final y = (day ~/ 10000).toString().padLeft(4, '0');
    final m = (day ~/ 100 % 100).toString().padLeft(2, '0');
    final d = (day % 100).toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  switch (prefix) {
    case 'money':
      return '/finance';
    case 'health':
      return '/log/edit?date=${dayKey()}';
    case 'journal':
      return '/journal';
    case 'tracker' || 'plan':
      return '/trackers';
    case 'memory':
      return '/settings/ai-memory';
    case 'people':
      return '/settings/people';
    case 'gratitude':
      return '/life/gratitude';
    case 'brain':
      if (rest.startsWith('mood:')) return '/today/mood';
      return '/brain/setup';
    case 'box':
      final sep = rest.indexOf(':');
      if (sep <= 0) return null;
      final part = rest.substring(0, sep);
      if (part == 'lifestyle' && rest.startsWith('lifestyle:lf_')) {
        return '/life/lifestyle-journal';
      }
      return switch (part) {
        'workouts' || 'cardio' => '/health/workout',
        'nutrition' => '/health/nutrition',
        'bloodTests' || 'medDocs' => '/health/timeline',
        'mood' => '/health/stress-analytics',
        'medsPlan' => '/health/meds/manage',
        'medsDay' => '/health/medications',
        'trainingPlan' => '/health/training/manage',
        'eatingPlan' => '/health/nutrition/manage',
        'healthRoutine' => '/health/routines/manage',
        'eduTemplate' => '/education/routines',
        'quarterlyPlan' => '/life/quarterly-plan',
        'bloodwork' => '/health/bloodwork',
        'habit' || 'habitLog' => '/life/habits',
        'lifestyle' => '/life/lifestyle',
        'lifecenter' => '/today/lifecenter',
        'eduTask' || 'eduTracker' || 'eduAssignment' => '/education',
        _ => null,
      };
    case 'table':
      final sep = rest.indexOf(':');
      if (sep <= 0) return null;
      final table = rest.substring(0, sep);
      final id = Uri.encodeComponent(rest.substring(sep + 1));
      return switch (table) {
        'routines' => '/routines/$id',
        'routine_logs' || 'program_enrollments' => '/routines',
        'courses' => '/education/courses/$id/edit',
        'study_daily_logs' => '/education',
        'assets' || 'portfolio_snapshots' => '/finance/portfolio',
        'subscriptions' => '/finance/subscriptions',
        'finance_budgets' => '/finance/budget',
        'finance_goals' => '/finance/goals',
        'physical_assets' => '/assets/$id',
        'asset_maintenance_records' || 'asset_reminders' => '/assets',
        'long_term_goals' || 'goal_progress_logs' => '/life/goals/new',
        _ => null,
      };
    default:
      return null;
  }
}
