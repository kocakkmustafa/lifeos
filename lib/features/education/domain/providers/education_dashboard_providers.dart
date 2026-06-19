import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/app/di/summary_providers.dart';
import 'package:lifeos/domain/summary/entities/weekly_summary.dart' as domain;
import 'package:lifeos/features/education/data/repositories/education_tracker_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_log_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_task_entity_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_plan_repository.dart';
import 'package:lifeos/features/education/data/repositories/routine_template_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_settings_repository.dart';
import 'package:lifeos/features/education/data/repositories/growth_profile_repository.dart';
import 'package:lifeos/features/education/data/repositories/skill_repository.dart';
import 'package:lifeos/features/education/data/repositories/growth_recommendation_repository.dart';
import 'package:lifeos/features/education/domain/services/education_analytics_service.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/services/growth_feed_service.dart';
import 'package:lifeos/features/education/domain/services/learning_roi_service.dart';
import 'package:lifeos/features/education/domain/services/deep_work_service.dart';
import 'package:lifeos/features/education/domain/services/gamification_service.dart';
import 'package:lifeos/features/education/domain/entities/education_badge.dart';
import 'package:lifeos/features/education/domain/entities/education_log.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/domain/entities/education_settings.dart';
import 'package:lifeos/features/education/domain/entities/growth_profile.dart';
import 'package:lifeos/features/education/domain/entities/skill_metric.dart';
import 'package:lifeos/features/education/domain/entities/growth_recommendation.dart';
import 'package:lifeos/features/education/domain/services/education_paywall_service.dart';
import 'package:lifeos/features/education/domain/services/education_sync_service.dart';

// ─── Repositories ───────────────────────────────────────────────────────────

final educationTrackerRepoProvider =
    Provider<EducationTrackerRepository>((ref) {
  return EducationTrackerRepository();
});

final educationLogRepoProvider = Provider<EducationLogRepository>((ref) {
  return EducationLogRepository();
});

final educationTaskEntityRepoProvider =
    Provider<EducationTaskEntityRepository>((ref) {
  return EducationTaskEntityRepository();
});

final educationPlanRepoProvider = Provider<EducationPlanRepository>((ref) {
  return EducationPlanRepository();
});

final routineTemplateRepoProvider = Provider<RoutineTemplateRepository>((ref) {
  return RoutineTemplateRepository();
});

final educationSettingsRepoProvider =
    Provider<EducationSettingsRepository>((ref) {
  return EducationSettingsRepository();
});

final educationSettingsProvider =
    FutureProvider<EducationSettings>((ref) async {
  final repo = ref.watch(educationSettingsRepoProvider);
  await repo.ensureBoxOpen();
  return repo.get();
});

final educationPaywallServiceProvider =
    Provider<EducationPaywallService>((ref) {
  return EducationPaywallService(
      () => ref.read(educationSettingsProvider.future));
});

final educationSyncServiceProvider = Provider<EducationSyncService>((ref) {
  return EducationSyncService(ref.read(educationSettingsRepoProvider));
});

// ─── Growth & Skills Repositories ───────────────────────────────────────────

final growthProfileRepoProvider = Provider<GrowthProfileRepository>((ref) {
  return GrowthProfileRepository();
});

final skillRepoProvider = Provider<SkillRepository>((ref) {
  return SkillRepository();
});

final growthProfileProvider = FutureProvider<GrowthProfile?>((ref) async {
  final repo = ref.watch(growthProfileRepoProvider);
  await repo.ensureBoxOpen();
  return repo.get();
});

final skillMetricsProvider = FutureProvider<List<SkillMetric>>((ref) async {
  final repo = ref.watch(skillRepoProvider);
  await repo.ensureBoxOpen();
  return repo.getAll();
});

// ─── Growth Feed (Phase 12) ────────────────────────────────────────────────

final growthRecommendationRepoProvider =
    Provider<GrowthRecommendationRepository>((ref) {
  return GrowthRecommendationRepository();
});

final growthFeedProvider =
    FutureProvider<List<GrowthRecommendation>>((ref) async {
  final repo = ref.watch(growthRecommendationRepoProvider);
  await repo.ensureBoxOpen();

  // Check if we need to generate fresh feed
  // For now, simple logic: if empty, generate.
  var feed = await repo.getActiveFeed();
  if (feed.isEmpty) {
    final profile = await ref.watch(growthProfileProvider.future);
    final skills = await ref.watch(skillMetricsProvider.future);

    if (profile != null) {
      final newItems =
          GrowthFeedService.generateFeed(profile: profile, skills: skills);
      await repo.addBatch(newItems);
      feed = newItems;
    }
  }

  return feed;
});

// ─── Optimization Engines (Phase 13) ────────────────────────────────────────

final learningROIServiceProvider = Provider<LearningROIService>((ref) {
  return LearningROIService();
});

final deepWorkServiceProvider = Provider<DeepWorkService>((ref) {
  return DeepWorkService();
});

final learningROIProvider = FutureProvider<List<LearningROI>>((ref) async {
  final service = ref.watch(learningROIServiceProvider);
  final logs = await ref.watch(educationLogsInRangeProvider.future);
  final trackers = await ref.watch(educationTrackersProvider.future);

  return service.calculateROI(trackers, logs);
});

final deepWorkMetricsProvider = FutureProvider<DeepWorkMetrics>((ref) async {
  final service = ref.watch(deepWorkServiceProvider);
  final logs = await ref.watch(educationLogsInRangeProvider.future);

  return service.analyze(logs);
});

// ─── Gamification (Phase 14) ────────────────────────────────────────────────

final gamificationServiceProvider = Provider<GamificationService>((ref) {
  return GamificationService();
});

final educationBadgesProvider =
    FutureProvider<List<EducationBadge>>((ref) async {
  final service = ref.watch(gamificationServiceProvider);
  // We need ALL history for badges, not just range
  final allLogs = await ref.watch(educationLogsHistoryProvider.future);
  return service.calculateBadges(allLogs);
});

// ─── Dashboard range state (week / month / year + anchor date) ────────────────

final educationDashboardRangeProvider =
    StateProvider<EducationTimeRange>((ref) => EducationTimeRange.week);

final educationDashboardAnchorDateProvider =
    StateProvider<DateTime>((ref) => DateTime.now());

// ─── Trackers (async: ensure box open then list) ──────────────────────────────

final educationTrackersProvider =
    FutureProvider<List<EducationTracker>>((ref) async {
  final repo = ref.watch(educationTrackerRepoProvider);
  await repo.ensureBoxOpen();
  return repo.listActive();
});

// ─── Logs for current range ──────────────────────────────────────────────────

final educationLogsForRangeProvider =
    FutureProvider.family<List<EducationLog>, ({DateTime start, DateTime end})>(
        (ref, range) async {
  final repo = ref.watch(educationLogRepoProvider);
  await repo.ensureBoxOpen();
  return repo.listByDateRange(range.start, range.end);
});

final educationLogsInRangeProvider =
    FutureProvider<List<EducationLog>>((ref) async {
  final bounds = ref.watch(educationRangeBoundsProvider);
  return ref.watch(educationLogsForRangeProvider(bounds).future);
});

// ─── Tasks (assignments) ───────────────────────────────────────────────────

final educationTaskEntitiesProvider =
    FutureProvider<List<EducationTaskEntity>>((ref) async {
  final repo = ref.watch(educationTaskEntityRepoProvider);
  await repo.ensureBoxOpen();
  return repo.listAll();
});

// ─── Plan for a date ────────────────────────────────────────────────────────

final educationPlanForDateProvider =
    FutureProvider.family<EducationPlan?, DateTime>((ref, date) async {
  final repo = ref.watch(educationPlanRepoProvider);
  await repo.ensureBoxOpen();
  return repo.getByDate(date);
});

/// Plan for date with auto-done: if plan date is today or past, items are marked done when logs for that tracker/date >= plannedMinutes.
final educationPlanForDateWithAutoDoneProvider =
    FutureProvider.family<EducationPlan?, DateTime>((ref, date) async {
  final plan = await ref.watch(educationPlanForDateProvider(date).future);
  if (plan == null) return null;
  final planDate = DateTime(date.year, date.month, date.day);
  final today =
      DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  if (planDate.isAfter(today)) return plan;
  final logs = await ref.read(
      educationLogsForRangeProvider((start: planDate, end: planDate)).future);
  final trackerMinutes = <String, int>{};
  for (final l in logs) {
    trackerMinutes[l.trackerId] =
        (trackerMinutes[l.trackerId] ?? 0) + l.minutesStudied;
  }
  final items = plan.items.map((i) {
    final mins = trackerMinutes[i.trackerId] ?? 0;
    final isDone = mins >= i.plannedMinutes || i.status == PlanItemStatus.done;
    return isDone ? i.copyWith(status: PlanItemStatus.done) : i;
  }).toList();
  return plan.copyWith(items: items);
});

// ─── Active routine template ─────────────────────────────────────────────────

final activeRoutineTemplateProvider =
    FutureProvider<WeeklyRoutineTemplate?>((ref) async {
  final repo = ref.watch(routineTemplateRepoProvider);
  await repo.ensureBoxOpen();
  return repo.getActiveTemplate();
});

// ─── Range bounds from dashboard state ───────────────────────────────────────

final educationRangeBoundsProvider =
    Provider<({DateTime start, DateTime end})>((ref) {
  final range = ref.watch(educationDashboardRangeProvider);
  final anchor = ref.watch(educationDashboardAnchorDateProvider);
  final bounds = EducationAnalyticsService.rangeBounds(range, anchor);
  return (start: bounds.start, end: bounds.end);
});

// ─── Analytics (range aggregation, completion, deadline radar) ───────────────

final educationRangeAnalyticsProvider =
    FutureProvider<EducationRangeAnalytics>((ref) async {
  final bounds = ref.watch(educationRangeBoundsProvider);
  final trackers = await ref.read(educationTrackersProvider.future);
  final logs = await ref.read(educationLogsForRangeProvider(bounds).future);
  final tasks = await ref.read(educationTaskEntitiesProvider.future);

  final trackersWithComputed = EducationAnalyticsService.withComputedProgress(
    trackers: trackers,
    logsInRange: logs,
    rangeStart: bounds.start,
    rangeEnd: bounds.end,
  );

  return EducationAnalyticsService.computeRangeAnalytics(
    rangeStart: bounds.start,
    rangeEnd: bounds.end,
    trackersWithComputed: trackersWithComputed,
    logsInRange: logs,
    allTasks: tasks,
  );
});

// ─── Trackers with computed progress (for UI progress bars) ──────────────────

final educationTrackersWithProgressProvider =
    FutureProvider<List<EducationTracker>>((ref) async {
  final bounds = ref.watch(educationRangeBoundsProvider);
  final trackers = await ref.read(educationTrackersProvider.future);
  final logs = await ref.read(educationLogsForRangeProvider(bounds).future);

  return EducationAnalyticsService.withComputedProgress(
    trackers: trackers,
    logsInRange: logs,
    rangeStart: bounds.start,
    rangeEnd: bounds.end,
  );
});

// ─── Consistency metrics ────────────────────────────────────────────────────

/// Logs for last 12 months (history screen).
final educationWeeklyHistoryProvider = FutureProvider<List<domain.WeeklySummary>>((ref) async {
  final now = DateTime.now();
  final currentMonthStr = '${now.year}-${now.month.toString().padLeft(2, '0')}';
  final prevMonth = DateTime(now.year, now.month - 1);
  final prevMonthStr = '${prevMonth.year}-${prevMonth.month.toString().padLeft(2, '0')}';
  
  final repo = ref.read(summaryRepositoryProvider);
  final currentMonthWeeks = await repo.getWeeklySummariesForMonth(currentMonthStr);
  final prevMonthWeeks = await repo.getWeeklySummariesForMonth(prevMonthStr);
  
  return [...prevMonthWeeks, ...currentMonthWeeks];
});

final educationLogsHistoryProvider =
    FutureProvider<List<EducationLog>>((ref) async {
  final repo = ref.read(educationLogRepoProvider);
  await repo.ensureBoxOpen();
  final end = DateTime.now();
  final start = DateTime(end.year, end.month - 12, end.day);
  return repo.listByDateRange(start, end);
});

final educationConsistencyProvider =
    FutureProvider<ConsistencyMetrics>((ref) async {
  final bounds = ref.watch(educationRangeBoundsProvider);
  final logs = await ref.read(educationLogsForRangeProvider(bounds).future);
  final settings = await ref.read(educationSettingsProvider.future);
  final minDailyMinutes = settings.minimumDailyMinutesForStreak;
  return EducationAnalyticsService.computeConsistency(
    logsInRange: logs,
    rangeStart: bounds.start,
    rangeEnd: bounds.end,
    minimumDailyMinutes: minDailyMinutes,
  );
});
