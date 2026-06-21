import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// `/education/analytics` — Claude Design V2.
///
/// Renders real study analytics computed from the user's own logs and
/// trackers: total hours, streak, goal completion, and a per-subject
/// distribution. When the user hasn't logged any study time, an honest
/// [EmptyState] is shown instead of fabricated charts.
class EducationAnalyticsScreen extends ConsumerWidget {
  const EducationAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final metricsAsync = ref.watch(educationMetricsProvider);
    final range = ref.watch(educationRangeProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l.educationAnalyticsAppBar,
        sync: SyncStatus.synced,
      ),
      child: metricsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyState(
          message: l.educationAnalyticsError,
          icon: Icons.bar_chart_outlined,
        ),
        data: (metrics) {
          final hasData =
              metrics.totalMinutes > 0 || metrics.trackersWithStats.isNotEmpty;
          if (!hasData) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Text(l.educationAnalyticsSubtitle,
                    style: LifeType.h1(context).copyWith(fontSize: 24)),
                const SizedBox(height: 24),
                EmptyState(
                  message: l.educationAnalyticsEmpty,
                  icon: Icons.school_outlined,
                ),
              ],
            );
          }

          // Per-subject minutes for the selected range.
          int minutesInRange(EducationTracker t) {
            switch (range.type) {
              case TimeRangeType.week:
                return t.progressWeeklyMinutes;
              case TimeRangeType.month:
                return t.progressMonthlyMinutes;
              case TimeRangeType.year:
                return t.progressYearlyMinutes;
            }
          }

          final subjects = metrics.trackersWithStats
              .map((t) => (t.title, minutesInRange(t)))
              .where((e) => e.$2 > 0)
              .toList()
            ..sort((a, b) => b.$2.compareTo(a.$2));
          final subjectTotal =
              subjects.fold<int>(0, (sum, e) => sum + e.$2);

          final totalHours = (metrics.totalMinutes / 60).floor();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(l.educationAnalyticsSubtitle,
                  style: LifeType.h1(context).copyWith(fontSize: 24)),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _Kpi(
                      l: l.educationAnalyticsKpiTotalHours,
                      v: '$totalHours',
                      u: l.educationAnalyticsUnitHours,
                    ),
                  ),
                  Expanded(
                    child: _Kpi(
                      l: l.educationAnalyticsKpiStreak,
                      v: '${metrics.currentStreakDays}',
                      u: l.educationAnalyticsUnitDays,
                    ),
                  ),
                  Expanded(
                    child: _Kpi(
                      l: l.educationAnalyticsKpiFocusPercent,
                      v: '${(metrics.goalCompletionRate * 100).round()}',
                      u: '%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LifeTokens.space5),
              Text(l.educationAnalyticsSubjectDistribution,
                  style: LifeType.sectionLabel(context)),
              const SizedBox(height: LifeTokens.space2),
              if (subjects.isEmpty)
                EmptyState(
                  message: l.educationAnalyticsNoSubjects,
                  icon: Icons.menu_book_outlined,
                )
              else
                for (final s in subjects)
                  _subjectRow(
                    context,
                    s.$1,
                    s.$2,
                    subjectTotal == 0 ? 0 : s.$2 / subjectTotal,
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _subjectRow(
      BuildContext context, String name, int minutes, double pct) {
    final l = AppLocalizations.of(context)!;
    final hours = (minutes / 60).floor();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(name,
                    style: LifeType.h2(context).copyWith(fontSize: 14),
                    overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 8),
              Text(
                '$hours${l.educationAnalyticsUnitHours} · %${(pct * 100).round()}',
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 12,
                  color: LifeTokens.inkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              height: 3,
              child: Stack(
                children: [
                  Container(color: LifeTokens.bgInset),
                  FractionallySizedBox(
                    widthFactor: pct.clamp(0.0, 1.0),
                    child: Container(color: LifeTokens.domainEducation),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  final String l;
  final String v;
  final String u;
  const _Kpi({required this.l, required this.v, required this.u});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.toUpperCase(),
            style: LifeType.sectionLabel(context).copyWith(fontSize: 10)),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(v,
                style: LifeType.numLarge(context).copyWith(
                  fontSize: 28,
                  height: 1,
                )),
            const SizedBox(width: 3),
            Text(u,
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 13,
                  color: LifeTokens.inkTertiary,
                )),
          ],
        ),
      ],
    );
  }
}
