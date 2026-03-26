import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/domain/services/education_analytics_service.dart';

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
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                    const Text(
                      'Education Insights',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _rangeLabel(range),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    _Section(
                      title: 'This range',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${(a.totalMinutes / 60).toStringAsFixed(1)}h studied • ${a.completionRatePercent.toStringAsFixed(0)}% of goal',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9)),
                          ),
                          Text(
                            '${a.totalTasksCompleted}/${a.totalTasksInRange} tasks done',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (a.topTrackerByMinutes != null ||
                        a.bottomTrackerByCompletionRate != null)
                      _Section(
                        title: 'Trackers',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (a.topTrackerByMinutes != null)
                              Text(
                                'Top: ${a.topTrackerByMinutes!.title}',
                                style: TextStyle(
                                    color: Colors.greenAccent
                                        .withValues(alpha: 0.9),
                                    fontSize: 13),
                              ),
                            if (a.bottomTrackerByCompletionRate != null &&
                                a.behindTrackers.isNotEmpty)
                              Text(
                                'Behind: ${a.behindTrackers.first.title} (${a.behindTrackers.first.behindByMinutes}m)',
                                style: TextStyle(
                                    color: Colors.orangeAccent
                                        .withValues(alpha: 0.9),
                                    fontSize: 13),
                              ),
                          ],
                        ),
                      ),
                    if (a.topTrackerByMinutes != null ||
                        a.bottomTrackerByCompletionRate != null)
                      const SizedBox(height: 16),
                    _Section(
                      title: 'Deadline risk',
                      child: Text(
                        '${a.riskCounts.overdue} overdue • ${a.riskCounts.dueSoon} due soon • ${a.riskCounts.ok} on track',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Section(
                      title: 'Recommendations',
                      child: _buildRecommendations(a, c),
                    ),
                    const SizedBox(height: 16),
                    _CloudBackupSection(),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showWeeklyReview(context, ref),
                            icon: const Icon(Icons.summarize,
                                size: 18, color: Colors.cyanAccent),
                            label: const Text('Weekly Review',
                                style: TextStyle(color: Colors.cyanAccent)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.cyanAccent),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _showStudyCoach(context, ref, a, c),
                            icon: const Icon(Icons.school,
                                size: 18, color: Colors.purpleAccent),
                            label: const Text('Study Coach',
                                style: TextStyle(color: Colors.purpleAccent)),
                            style: OutlinedButton.styleFrom(
                              side:
                                  const BorderSide(color: Colors.purpleAccent),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
              loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.white24)),
              error: (e, _) => Text('Error: $e',
                  style: const TextStyle(color: Colors.redAccent)),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child:
                Center(child: CircularProgressIndicator(color: Colors.white24)),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Error: $e',
                style: const TextStyle(color: Colors.redAccent)),
          ),
        ),
      ),
    );
  }

  static String _rangeLabel(EducationTimeRange range) {
    switch (range) {
      case EducationTimeRange.week:
        return 'This week';
      case EducationTimeRange.month:
        return 'This month';
      case EducationTimeRange.year:
        return 'This year';
    }
  }

  static Widget _buildRecommendations(
      EducationRangeAnalytics a, ConsistencyMetrics c) {
    final bullets = <String>[];
    if (a.remainingMinutesToTarget > 60) {
      bullets.add(
          'Add ${(a.remainingMinutesToTarget / 60).toStringAsFixed(0)}h to reach your goal this period.');
    }
    if (a.behindTrackers.isNotEmpty) {
      bullets.add(
          'Focus on "${a.behindTrackers.first.title}" — ${a.behindTrackers.first.behindByMinutes}m behind.');
    }
    if (a.nextDeadlines.isNotEmpty) {
      bullets.add(
          '${a.nextDeadlines.first.title} is due soon — schedule time for it.');
    }
    if (c.consistencyPercent < 50 && c.totalDaysInRange > 0) {
      bullets.add(
          'Study on more days this period to build consistency (${c.consistencyPercent.toStringAsFixed(0)}% so far).');
    }
    if (bullets.isEmpty) bullets.add('Keep going — you\'re on track.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bullets
          .map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ',
                        style: TextStyle(
                            color: Colors.cyanAccent.withValues(alpha: 0.9))),
                    Expanded(
                        child: Text(b,
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13))),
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
        title: 'Cloud Backup',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Sync education data',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13)),
              value: s.cloudSyncEnabled,
              onChanged: (v) async {
                await syncService.setCloudSyncEnabled(v);
                ref.invalidate(educationSettingsProvider);
              },
              activeThumbColor: Colors.cyanAccent,
            ),
            if (s.cloudSyncEnabled && s.lastSyncAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Last sync: ${_formatDate(s.lastSyncAt!)}',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5), fontSize: 11),
                ),
              ),
          ],
        ),
      ),
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  static String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (d.day == now.day && d.month == now.month && d.year == now.year) {
      return 'Today ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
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
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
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
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: analyticsAsync.when(
          data: (a) => consistencyAsync.when(
            data: (c) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Weekly Review',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Text(
                    'Highlights: ${(a.totalMinutes / 60).toStringAsFixed(1)}h studied. ${a.topTrackerByMinutes != null ? "Most focus: ${a.topTrackerByMinutes!.title}." : ""}',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13)),
                const SizedBox(height: 12),
                Text(
                    'Consistency: ${c.consistencyPercent.toStringAsFixed(0)}% days (streak ${c.currentStreakDays}, best ${c.bestStreakDays}).',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13)),
                if (a.behindTrackers.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                        'Issue: ${a.behindTrackers.first.title} is ${a.behindTrackers.first.behindByMinutes}m behind.',
                        style: TextStyle(
                            color: Colors.orangeAccent.withValues(alpha: 0.9),
                            fontSize: 13)),
                  ),
                const SizedBox(height: 16),
                const Text(
                    'Next week: Keep momentum. Schedule time for due tasks.',
                    style: TextStyle(color: Colors.cyanAccent, fontSize: 12)),
              ],
            ),
            loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white24)),
            error: (_, __) => const SizedBox.shrink(),
          ),
          loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white24)),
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
        'You\'re meeting or exceeding your goal this period.',
      if (consistency.currentStreakDays >= 2)
        'You have a ${consistency.currentStreakDays}-day streak.',
      if (analytics.totalTasksCompleted > 0)
        '${analytics.totalTasksCompleted} tasks completed.',
    ];
    if (wentWell.isEmpty) {
      wentWell.add('You\'ve logged study time — every bit counts.');
    }

    final toFix = <String>[
      if (analytics.remainingMinutesToTarget > 60)
        'Add ${(analytics.remainingMinutesToTarget / 60).toStringAsFixed(0)}h to hit your goal.',
      if (analytics.behindTrackers.isNotEmpty)
        'Catch up on "${analytics.behindTrackers.first.title}".',
      if (analytics.riskCounts.overdue > 0)
        'You have ${analytics.riskCounts.overdue} overdue task(s).',
      if (consistency.consistencyPercent < 40)
        'Study on more days to build consistency.',
    ];

    final nextActions = <String>[
      if (analytics.nextDeadlines.isNotEmpty)
        'Schedule "${analytics.nextDeadlines.first.title}" in your plan.',
      'Block time for your top priority tracker tomorrow.',
      'Review your weekly routine and adjust if needed.',
    ];

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Study Coach',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text('What went well',
                style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            ...wentWell.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $s',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13)))),
            const SizedBox(height: 16),
            const Text('What to fix',
                style: TextStyle(
                    color: Colors.orangeAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            ...(toFix.isEmpty ? ['No major issues — keep going.'] : toFix).map(
                (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $s',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13)))),
            const SizedBox(height: 16),
            const Text('Next best actions',
                style: TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            ...nextActions.take(3).map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $s',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13)))),
          ],
        ),
      ),
    );
  }
}
