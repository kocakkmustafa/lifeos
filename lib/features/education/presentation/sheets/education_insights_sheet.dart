import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/domain/services/education_analytics_service.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Education Insights bottom sheet: summary, top/behind tracker, deadline risk, recommendations, Weekly Review & Study Coach.
class EducationInsightsSheet extends ConsumerWidget {
  const EducationInsightsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(educationRangeAnalyticsProvider);
    final consistencyAsync = ref.watch(educationConsistencyProvider);
    final range = ref.watch(educationDashboardRangeProvider);

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: SingleChildScrollView(
        child: analyticsAsync.when(
          data: (a) {
            return consistencyAsync.when(
              data: (c) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.educationInsightsLabel,
                        style: LifeType.sectionLabel(context)),
                    const SizedBox(height: 6),
                    Text(AppLocalizations.of(context)!.educationInsightsTitle,
                        style: LifeType.h1(context).copyWith(fontSize: 20)),
                    const SizedBox(height: 4),
                    Text(_rangeLabel(context, range),
                        style: LifeType.caption(context)),
                    const SizedBox(height: 16),
                    _Section(
                      title: AppLocalizations.of(context)!.educationInsightsThisPeriod,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.educationInsightsStudyVsGoal((a.totalMinutes / 60).toStringAsFixed(1), a.completionRatePercent.toStringAsFixed(0)),
                            style: LifeType.body(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppLocalizations.of(context)!.educationInsightsTasksCompleted(a.totalTasksCompleted, a.totalTasksInRange),
                            style: LifeType.caption(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (a.topTrackerByMinutes != null ||
                        a.bottomTrackerByCompletionRate != null)
                      _Section(
                        title: AppLocalizations.of(context)!.educationInsightsTrackers,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (a.topTrackerByMinutes != null)
                              Text(
                                AppLocalizations.of(context)!.educationInsightsTopTracker(a.topTrackerByMinutes!.title),
                                style: LifeType.caption(context).copyWith(
                                    color: LifeTokens.success),
                              ),
                            if (a.bottomTrackerByCompletionRate != null &&
                                a.behindTrackers.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  AppLocalizations.of(context)!.educationInsightsBehindTracker(a.behindTrackers.first.title, a.behindTrackers.first.behindByMinutes),
                                  style: LifeType.caption(context).copyWith(
                                      color: LifeTokens.accent),
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (a.topTrackerByMinutes != null ||
                        a.bottomTrackerByCompletionRate != null)
                      const SizedBox(height: 16),
                    _Section(
                      title: AppLocalizations.of(context)!.educationInsightsDeadlineRisk,
                      child: Text(
                        AppLocalizations.of(context)!.educationInsightsRiskCounts(a.riskCounts.overdue, a.riskCounts.dueSoon, a.riskCounts.ok),
                        style: LifeType.caption(context),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Section(
                      title: AppLocalizations.of(context)!.educationInsightsRecommendations,
                      child: _buildRecommendations(context, a, c),
                    ),
                    const SizedBox(height: 16),
                    _CloudBackupSection(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: LifeButton.ghost(
                            label: AppLocalizations.of(context)!.educationInsightsWeekly,
                            icon: Icons.summarize,
                            onPressed: () => _showWeeklyReview(context, ref),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: LifeButton.ghost(
                            label: AppLocalizations.of(context)!.educationInsightsCoach,
                            icon: Icons.school,
                            onPressed: () =>
                                _showStudyCoach(context, ref, a, c),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: LifeTokens.accent)),
              error: (e, _) => Text('Hata: $e',
                  style: LifeType.body(context)
                      .copyWith(color: LifeTokens.danger)),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
                child: CircularProgressIndicator(
                    color: LifeTokens.accent)),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Hata: $e',
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
          ),
        ),
      ),
    );
  }

  static String _rangeLabel(BuildContext context, EducationTimeRange range) {
    switch (range) {
      case EducationTimeRange.week:
        return AppLocalizations.of(context)!.educationInsightsRangeWeek;
      case EducationTimeRange.month:
        return AppLocalizations.of(context)!.educationInsightsRangeMonth;
      case EducationTimeRange.year:
        return AppLocalizations.of(context)!.educationInsightsRangeYear;
    }
  }

  static Widget _buildRecommendations(BuildContext context,
      EducationRangeAnalytics a, ConsistencyMetrics c) {
    final bullets = <String>[];
    if (a.remainingMinutesToTarget > 60) {
      bullets.add(
          AppLocalizations.of(context)!.educationInsightsRecAddHours((a.remainingMinutesToTarget / 60).toStringAsFixed(0)));
    }
    if (a.behindTrackers.isNotEmpty) {
      bullets.add(
          AppLocalizations.of(context)!.educationInsightsRecFocusBehind(a.behindTrackers.first.title, a.behindTrackers.first.behindByMinutes));
    }
    if (a.nextDeadlines.isNotEmpty) {
      bullets.add(
          AppLocalizations.of(context)!.educationInsightsRecDeadlineSoon(a.nextDeadlines.first.title));
    }
    if (c.consistencyPercent < 50 && c.totalDaysInRange > 0) {
      bullets.add(
          AppLocalizations.of(context)!.educationInsightsRecBuildConsistency(c.consistencyPercent.toStringAsFixed(0)));
    }
    if (bullets.isEmpty) bullets.add(AppLocalizations.of(context)!.educationInsightsRecOnTrack);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bullets
          .map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ',
                        style: LifeType.caption(context).copyWith(
                            color: LifeTokens.success)),
                    Expanded(
                        child: Text(b, style: LifeType.caption(context))),
                  ],
                ),
              ))
          .toList(),
    );
  }

  static void _showWeeklyReview(BuildContext context, WidgetRef ref) {
    Navigator.of(context).pop();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _WeeklyReviewContent(),
    );
  }

  static void _showStudyCoach(BuildContext context, WidgetRef ref,
      EducationRangeAnalytics a, ConsistencyMetrics c) {
    Navigator.of(context).pop();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _StudyCoachContent(analytics: a, consistency: c),
    );
  }
}

class _CloudBackupSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(educationSettingsProvider);
    final syncService = ref.watch(educationSyncServiceProvider);
    return settingsAsync.when(
      data: (s) => _Section(
        title: AppLocalizations.of(context)!.educationInsightsCloudBackup,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.educationInsightsSyncData,
                  style: LifeType.caption(context)),
              value: s.cloudSyncEnabled,
              onChanged: (v) async {
                await syncService.setCloudSyncEnabled(v);
                ref.invalidate(educationSettingsProvider);
              },
              activeThumbColor: LifeTokens.accent,
            ),
            if (s.cloudSyncEnabled && s.lastSyncAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  AppLocalizations.of(context)!.educationInsightsLastSync(_formatDate(context, s.lastSyncAt!)),
                  style: LifeType.numCaption(context),
                ),
              ),
          ],
        ),
      ),
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  static String _formatDate(BuildContext context, DateTime d) {
    final now = DateTime.now();
    if (d.day == now.day && d.month == now.month && d.year == now.year) {
      return AppLocalizations.of(context)!.educationInsightsTodayAt(d.hour, d.minute.toString().padLeft(2, '0'));
    }
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _WeeklyReviewContent extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(educationRangeAnalyticsProvider);
    final consistencyAsync = ref.watch(educationConsistencyProvider);

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: SingleChildScrollView(
        child: analyticsAsync.when(
          data: (a) => consistencyAsync.when(
            data: (c) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppLocalizations.of(context)!.educationWeeklyReviewSheetLabel,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 6),
                Text(AppLocalizations.of(context)!.educationWeeklyReviewSheetSummaryTitle,
                    style: LifeType.h1(context).copyWith(fontSize: 18)),
                const SizedBox(height: 12),
                Text(
                    AppLocalizations.of(context)!.educationWeeklyReviewSheetHighlights((a.totalMinutes / 60).toStringAsFixed(1), a.topTrackerByMinutes != null ? AppLocalizations.of(context)!.educationWeeklyReviewSheetTopFocus(a.topTrackerByMinutes!.title) : ""),
                    style: LifeType.caption(context)),
                const SizedBox(height: 10),
                Text(
                    AppLocalizations.of(context)!.educationWeeklyReviewSheetConsistency(c.consistencyPercent.toStringAsFixed(0), c.currentStreakDays, c.bestStreakDays),
                    style: LifeType.caption(context)),
                if (a.behindTrackers.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                        AppLocalizations.of(context)!.educationWeeklyReviewSheetProblem(a.behindTrackers.first.title, a.behindTrackers.first.behindByMinutes),
                        style: LifeType.caption(context).copyWith(
                            color: LifeTokens.accent)),
                  ),
                const SizedBox(height: 12),
                Text(AppLocalizations.of(context)!.educationWeeklyReviewSheetNextWeek,
                    style: LifeType.caption(context).copyWith(
                        color: LifeTokens.success)),
              ],
            ),
            loading: () => const Center(
                child: CircularProgressIndicator(color: LifeTokens.accent)),
            error: (_, __) => const SizedBox.shrink(),
          ),
          loading: () => const Center(
              child: CircularProgressIndicator(color: LifeTokens.accent)),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _StudyCoachContent extends StatelessWidget {
  final EducationRangeAnalytics analytics;
  final ConsistencyMetrics consistency;

  const _StudyCoachContent(
      {required this.analytics, required this.consistency});

  @override
  Widget build(BuildContext context) {
    final wentWell = <String>[
      if (analytics.completionRatePercent >= 70)
        AppLocalizations.of(context)!.educationStudyCoachMeetingGoal,
      if (consistency.currentStreakDays >= 2)
        AppLocalizations.of(context)!.educationStudyCoachStreak(consistency.currentStreakDays),
      if (analytics.totalTasksCompleted > 0)
        AppLocalizations.of(context)!.educationStudyCoachTasksDone(analytics.totalTasksCompleted),
    ];
    if (wentWell.isEmpty) {
      wentWell.add(AppLocalizations.of(context)!.educationStudyCoachLoggedTime);
    }

    final toFix = <String>[
      if (analytics.remainingMinutesToTarget > 60)
        AppLocalizations.of(context)!.educationStudyCoachAddHoursToGoal((analytics.remainingMinutesToTarget / 60).toStringAsFixed(0)),
      if (analytics.behindTrackers.isNotEmpty)
        AppLocalizations.of(context)!.educationStudyCoachCatchUp(analytics.behindTrackers.first.title),
      if (analytics.riskCounts.overdue > 0)
        AppLocalizations.of(context)!.educationStudyCoachOverdueTasks(analytics.riskCounts.overdue),
      if (consistency.consistencyPercent < 40)
        AppLocalizations.of(context)!.educationStudyCoachConsistencyMoreDays,
    ];

    final nextActions = <String>[
      if (analytics.nextDeadlines.isNotEmpty)
        AppLocalizations.of(context)!.educationStudyCoachAddToplan(analytics.nextDeadlines.first.title),
      AppLocalizations.of(context)!.educationStudyCoachAllocateTomorrow,
      AppLocalizations.of(context)!.educationStudyCoachReviewRoutine,
    ];

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context)!.educationStudyCoachLabel, style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context)!.educationStudyCoachTitle,
                style: LifeType.h1(context).copyWith(fontSize: 18)),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.educationStudyCoachWentWell,
                style: LifeType.sectionLabel(context).copyWith(
                    color: LifeTokens.success)),
            const SizedBox(height: 4),
            ...wentWell.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text('• $s', style: LifeType.caption(context)))),
            const SizedBox(height: 14),
            Text(AppLocalizations.of(context)!.educationStudyCoachToImprove,
                style: LifeType.sectionLabel(context).copyWith(
                    color: LifeTokens.accent)),
            const SizedBox(height: 4),
            ...(toFix.isEmpty ? [AppLocalizations.of(context)!.educationStudyCoachNoBigIssues] : toFix).map(
                (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child:
                        Text('• $s', style: LifeType.caption(context)))),
            const SizedBox(height: 14),
            Text(AppLocalizations.of(context)!.educationStudyCoachNextActions,
                style: LifeType.sectionLabel(context).copyWith(
                    color: LifeTokens.success)),
            const SizedBox(height: 4),
            ...nextActions.take(3).map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text('• $s', style: LifeType.caption(context)))),
          ],
        ),
      ),
    );
  }
}
