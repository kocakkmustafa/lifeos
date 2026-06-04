import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/features/education/domain/services/analytics_service.dart';
import 'package:lifeos/features/education/presentation/screens/weekly_review_screen.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class InsightsModal extends ConsumerWidget {
  const InsightsModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(educationMetricsProvider);
    final range = ref.watch(educationRangeProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.educationInsightsHeaderLabel,
                      style: LifeType.sectionLabel(context)),
                  const SizedBox(height: 6),
                  Text(AppLocalizations.of(context)!.educationInsightsTitle,
                      style:
                          LifeType.h1(context).copyWith(fontSize: 20)),
                ],
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.close,
                      color: LifeTokens.inkSecondary, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          metricsAsync.when(
            loading: () => const Center(
                child: CircularProgressIndicator(
                    color: LifeTokens.accent)),
            error: (e, s) => Text(
                AppLocalizations.of(context)!.educationInsightsLoadError('$e'),
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
            data: (metrics) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummarySection(context, metrics, range),
                const Divider(color: LifeTokens.line, height: 24),
                _buildRiskSection(context, metrics),
                const Divider(color: LifeTokens.line, height: 24),
                _buildStudyCoachSection(context),
                const SizedBox(height: 20),
                LifeButton.accent(
                  label: AppLocalizations.of(context)!.educationInsightsModalFullWeeklyReview,
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const WeeklyReviewScreen()));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context,
      EducationDashboardMetrics metrics, PlatformDateRange range) {
    String label = AppLocalizations.of(context)!.educationInsightsModalThisPeriod;
    if (range.type == TimeRangeType.week) label = AppLocalizations.of(context)!.educationInsightsModalThisWeek;
    if (range.type == TimeRangeType.month) label = AppLocalizations.of(context)!.educationInsightsModalThisMonth;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _statItem(context, AppLocalizations.of(context)!.educationInsightsModalStatTotal, metrics.totalHoursFormatted,
                LifeTokens.inkPrimary),
            _statItem(context, AppLocalizations.of(context)!.educationInsightsModalStatTasks, '${metrics.tasksCompletedInRange}',
                LifeTokens.success),
            _statItem(
                context,
                AppLocalizations.of(context)!.educationInsightsModalStatCompletion,
                '${(metrics.goalCompletionRate * 100).toInt()}%',
                LifeTokens.accent),
          ],
        ),
      ],
    );
  }

  Widget _statItem(
      BuildContext context, String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: LifeType.numLarge(context)
                .copyWith(fontSize: 20, color: color)),
        Text(label, style: LifeType.caption(context)),
      ],
    );
  }

  Widget _buildRiskSection(
      BuildContext context, EducationDashboardMetrics metrics) {
    if (metrics.deadlineRadar.isEmpty) {
      return Row(
        children: [
          const Icon(Icons.check_circle,
              color: LifeTokens.success, size: 20),
          const SizedBox(width: 12),
          Text(AppLocalizations.of(context)!.educationInsightsModalAcuteNoRisk,
              style: LifeType.body(context)
                  .copyWith(fontWeight: FontWeight.w600)),
        ],
      );
    }

    final next = metrics.deadlineRadar.first;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LifeTokens.danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border:
            Border.all(color: LifeTokens.danger.withValues(alpha: 0.30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber,
              color: LifeTokens.danger, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.educationInsightsModalDeadlineRiskWarning,
                    style: LifeType.body(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: LifeTokens.danger)),
                const SizedBox(height: 4),
                Text(
                    AppLocalizations.of(context)!.educationInsightsModalDeadlineRiskBody(next.title),
                    style: LifeType.caption(context)),
                const SizedBox(height: 6),
                Text(AppLocalizations.of(context)!.educationInsightsModalRiskProbability,
                    style: LifeType.caption(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: LifeTokens.danger)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudyCoachSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.psychology,
                color: LifeTokens.accent, size: 18),
            const SizedBox(width: 8),
            Text(AppLocalizations.of(context)!.educationInsightsModalStudyCoach,
                style: LifeType.body(context).copyWith(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const Spacer(),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: LifeTokens.accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('PREMIUM',
                  style: LifeType.caption(context).copyWith(
                      color: LifeTokens.bgPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(AppLocalizations.of(context)!.educationInsightsModalCoachTip1,
            style: LifeType.caption(context)),
        const SizedBox(height: 2),
        Text(
            AppLocalizations.of(context)!.educationInsightsModalCoachTip2,
            style: LifeType.caption(context)),
      ],
    );
  }
}
