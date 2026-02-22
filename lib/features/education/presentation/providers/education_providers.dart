import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/repositories/education_log_repository.dart';
import '../../data/repositories/education_plan_repository.dart';
import '../../data/repositories/education_settings_repository.dart';
import '../../data/repositories/education_task_repository.dart';
import '../../data/repositories/education_tracker_repository.dart';
import '../../data/repositories/routine_template_repository.dart';
import '../../domain/entities/education_log.dart';
import '../../domain/entities/education_settings.dart';
import '../../domain/entities/education_task_entity.dart';
import '../../domain/entities/education_tracker.dart';
import '../../domain/entities/education_plan.dart';
import '../../domain/services/analytics_service.dart';
import '../../domain/entities/routine_template.dart';
import '../../domain/services/planning_service.dart';

// ─── REPOSITORIES ───────────────────────────────────────────────────

final educationTrackerRepositoryProvider = Provider<EducationTrackerRepository>((ref) {
  return EducationTrackerRepository();
});

final educationTaskRepositoryProvider = Provider<EducationTaskRepository>((ref) {
  return EducationTaskRepository();
});

final educationPlanRepositoryProvider = Provider<EducationPlanRepository>((ref) {
  return EducationPlanRepository();
});

final routineTemplateRepositoryProvider = Provider<RoutineTemplateRepository>((ref) {
  return RoutineTemplateRepository();
});

final educationSettingsRepositoryProvider = Provider<EducationSettingsRepository>((ref) {
  return EducationSettingsRepository();
});

final educationLogRepositoryProvider = Provider<EducationLogRepository>((ref) {
  return EducationLogRepository();
});

// ─── SETTINGS STATE ─────────────────────────────────────────────────

final educationSettingsProvider = FutureProvider<EducationSettings>((ref) async {
  final repo = ref.watch(educationSettingsRepositoryProvider);
  return repo.get();
});

// ─── RANGE SELECTOR STATE ───────────────────────────────────────────

enum TimeRangeType { week, month, year }

class PlatformDateRange {
  final DateTime start;
  final DateTime end;
  final TimeRangeType type;
  final DateTime anchor;

  const PlatformDateRange({
    required this.start,
    required this.end,
    required this.type,
    required this.anchor,
  });
}

class EducationRangeNotifier extends StateNotifier<PlatformDateRange> {
  EducationRangeNotifier() : super(_initialRange());

  static PlatformDateRange _initialRange() {
    final now = DateTime.now(); // Local time
    return _computeRange(TimeRangeType.week, now);
  }

  void setRangeType(TimeRangeType type) {
    state = _computeRange(type, state.anchor);
  }

  void setAnchor(DateTime date) {
    state = _computeRange(state.type, date);
  }

  void next() {
    DateTime newAnchor;
    switch (state.type) {
      case TimeRangeType.week:
        newAnchor = state.anchor.add(const Duration(days: 7));
        break;
      case TimeRangeType.month:
        newAnchor = DateTime(state.anchor.year, state.anchor.month + 1, 1);
        break;
      case TimeRangeType.year:
        newAnchor = DateTime(state.anchor.year + 1, 1, 1);
        break;
    }
    state = _computeRange(state.type, newAnchor);
  }

  void previous() {
    DateTime newAnchor;
    switch (state.type) {
      case TimeRangeType.week:
        newAnchor = state.anchor.subtract(const Duration(days: 7));
        break;
      case TimeRangeType.month:
        newAnchor = DateTime(state.anchor.year, state.anchor.month - 1, 1);
        break;
      case TimeRangeType.year:
        newAnchor = DateTime(state.anchor.year - 1, 1, 1);
        break;
    }
    state = _computeRange(state.type, newAnchor);
  }

  static PlatformDateRange _computeRange(TimeRangeType type, DateTime anchor) {
    DateTime start, end;
    final now = anchor;
    
    switch (type) {
      case TimeRangeType.week:
        // Week starts Monday
        final diff = now.weekday - 1;
        start = DateTime(now.year, now.month, now.day - diff);
        end = start.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
        break;
      case TimeRangeType.month:
        start = DateTime(now.year, now.month, 1);
        final nextMonth = DateTime(now.year, now.month + 1, 1);
        end = nextMonth.subtract(const Duration(seconds: 1));
        break;
      case TimeRangeType.year:
        start = DateTime(now.year, 1, 1);
        end = DateTime(now.year, 12, 31, 23, 59, 59);
        break;
    }
    return PlatformDateRange(start: start, end: end, type: type, anchor: anchor);
  }
}

final educationRangeProvider = StateNotifierProvider<EducationRangeNotifier, PlatformDateRange>((ref) {
  return EducationRangeNotifier();
});

// ─── DATA STREAMS ───────────────────────────────────────────────────

/// All trackers (listens to Box changes via stream or polling? 
/// Hive watch is good but we need custom notification or value listenable builder. 
/// For simplicity in Riverpod, we can use a StreamProvider that watches the box).
final educationTrackersProvider = StreamProvider<List<EducationTracker>>((ref) async* {
  final repo = ref.watch(educationTrackerRepositoryProvider);
  await repo.ensureBoxOpen(); // Ensure ready
  // Initial
  yield repo.listAll();
  
  // Watch (if Hive supports direct watch on box, usually ValueListenable)
  // Converting ValueListenable to Stream:
  final box = await repo.ensureBoxOpen();
  await for (final _ in box.watch()) {
    yield repo.listAll();
  }
});

/// Active trackers only
final activeTrackersProvider = Provider<List<EducationTracker>>((ref) {
  final all = ref.watch(educationTrackersProvider).asData?.value ?? [];
  return all.where((t) => t.isActive && t.archivedAt == null).toList();
});

/// Logs in selected range
final educationLogsInRangeProvider = FutureProvider<List<EducationLog>>((ref) async {
  final range = ref.watch(educationRangeProvider);
  final repo = ref.watch(educationLogRepositoryProvider);
  // Re-fetch when range changes. 
  // Note: Logs are in DailySummaries box. We might want to watch that box too?
  // For MVP, user pulls to refresh or we trust StreamProvider elsewhere.
  // DailyLog updates are frequent. Let's make this simple Future for now.
  return repo.listByDateRange(range.start, range.end);
});

/// Tasks (all)
final educationTasksProvider = StreamProvider<List<EducationTaskEntity>>((ref) async* {
  final repo = ref.watch(educationTaskRepositoryProvider);
  await repo.ensureBoxOpen();
  yield repo.listAll();
  
  final box = await repo.ensureBoxOpen();
  await for (final _ in box.watch()) {
    yield repo.listAll();
  }
});

/// Current Plan (Today/Tomorrow)
final educationPlanProvider = StreamProvider<List<EducationPlan>>((ref) async* {
  final repo = ref.watch(educationPlanRepositoryProvider);
  await repo.ensureBoxOpen();
  yield repo.listAll();
  
  final box = await repo.ensureBoxOpen();
  await for (final _ in box.watch()) {
    yield repo.listAll();
  }
});

/// Dashboard Metrics (Combined Analytics)
final educationMetricsProvider = FutureProvider<EducationDashboardMetrics>((ref) async {
  // Watch dependencies so metrics refresh when data changes
  ref.watch(educationTrackersProvider);
  ref.watch(educationTasksProvider);
  ref.watch(educationLogsInRangeProvider);
  
  final service = ref.watch(educationAnalyticsServiceProvider);
  return service.computeMetrics();
});

// ─── SERVICES ───────────────────────────────────────────────────────

final educationAnalyticsServiceProvider = Provider<EducationAnalyticsService>((ref) {
  return EducationAnalyticsService(ref);
});

final educationPlanningServiceProvider = Provider<EducationPlanningService>((ref) {
  return EducationPlanningService(ref);
});

/// Tomorrow's Plan (specifically for the dashboard card)
final tomorrowPlanProvider = FutureProvider<EducationPlan?>((ref) async {
  final repo = ref.watch(educationPlanRepositoryProvider);
  // Re-fetch when plans change
  ref.watch(educationPlanProvider);
  
  final tomorrow = DateTime.now().add(const Duration(days: 1));
  return repo.getByDate(tomorrow);
});

/// Fetch a tracker by ID
final trackerByIdProvider = Provider.family<EducationTracker?, String>((ref, id) {
  final trackers = ref.watch(educationTrackersProvider).asData?.value ?? [];
  return trackers.firstWhere((t) => t.id == id);
});

/// Active Template Placeholder/Provider
final activeRoutineTemplateProvider = FutureProvider<WeeklyRoutineTemplate?>((ref) async {
  final repo = ref.watch(routineTemplateRepositoryProvider);
  return repo.getActiveTemplate();
});
