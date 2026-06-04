import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart' hide educationSettingsProvider;
import 'package:lifeos/features/education/domain/services/education_analytics_service.dart';
import 'package:lifeos/features/education/domain/services/education_paywall_service.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class TrackerDetailScreen extends ConsumerWidget {
  final String trackerId;

  const TrackerDetailScreen({super.key, required this.trackerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracker = ref.watch(trackerByIdProvider(trackerId));
    final settingsAsync = ref.watch(educationSettingsProvider);
    final isPro = settingsAsync.valueOrNull?.isPro ?? false;

    if (tracker == null) {
      return LifePageScaffold(
        topBar: LifeTopBar(leftLabel: AppLocalizations.of(context)!.educationTrackerDetailAppBarFallback),
        child: Center(
          child: Text(AppLocalizations.of(context)!.educationTrackerDetailNotFound,
              style: LifeType.body(context)
                  .copyWith(color: LifeTokens.inkTertiary)),
        ),
      );
    }

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.educationTrackerTitle(tracker.title),
        trailing: [
          InkWell(
            onTap: () {},
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(Icons.edit,
                  size: 18, color: LifeTokens.inkSecondary),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () {},
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(Icons.archive_outlined,
                  size: 18, color: LifeTokens.inkSecondary),
            ),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProgressCard(context, tracker),
            const SizedBox(height: 16),
            _buildGoalCard(context, tracker),
            const SizedBox(height: 16),
            _buildHealthScoreCard(context, tracker, isPro),
            const SizedBox(height: 16),
            _buildForecastCard(context, tracker, isPro),
            const SizedBox(height: 16),
            _buildAdaptiveSuggestion(context, tracker, isPro),
            const SizedBox(height: 24),
            _buildQuickActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context, EducationTracker t) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.educationTrackerDetailCurrentProgress, style: LifeType.sectionLabel(context)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${t.progressWeeklyMinutes}dk / ${t.goal.weeklyTargetMinutes}dk',
                      style: LifeType.numLarge(context)
                          .copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 4),
                    Text(AppLocalizations.of(context)!.educationTrackerDetailThisWeek, style: LifeType.caption(context)),
                  ],
                ),
              ),
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  value: t.completionRateWeekly.clamp(0.0, 1.0),
                  backgroundColor: LifeTokens.line,
                  color: LifeTokens.accent,
                  strokeWidth: 4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (t.behindByMinutes > 0)
            Text(AppLocalizations.of(context)!.educationTrackerDetailBehindByMinutes(t.behindByMinutes),
                style: LifeType.caption(context).copyWith(
                    color: LifeTokens.danger,
                    fontWeight: FontWeight.w500))
          else
            Text(AppLocalizations.of(context)!.educationTrackerDetailOnPlan,
                style: LifeType.caption(context).copyWith(
                    color: LifeTokens.success,
                    fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildGoalCard(BuildContext context, EducationTracker t) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.educationTrackerDetailGoals, style: LifeType.sectionLabel(context)),
              const Icon(Icons.flag_outlined,
                  color: LifeTokens.inkTertiary, size: 16),
            ],
          ),
          const SizedBox(height: 4),
          MetricRow(
            label: AppLocalizations.of(context)!.educationTrackerDetailWeeklyGoal,
            value: '${t.goal.weeklyTargetMinutes} dk',
            showTopBorder: false,
          ),
          MetricRow(
            label: AppLocalizations.of(context)!.educationTrackerDetailMonthlyGoal,
            value: '${t.goal.monthlyTargetMinutes} dk',
          ),
          if (t.goal.deadlineDate != null)
            MetricRow(
              label: AppLocalizations.of(context)!.educationTrackerDetailDeadline,
              value: t.goal.deadlineDate.toString().split(' ').first,
            ),
        ],
      ),
    );
  }

  Widget _buildHealthScoreCard(
      BuildContext context, EducationTracker t, bool isPro) {
    final health = EducationAnalyticsService.computeTrackerHealth(t, 7);

    final scoreColor = health.score >= 80
        ? LifeTokens.success
        : (health.score >= 50 ? LifeTokens.accent : LifeTokens.danger);

    return GestureDetector(
      onTap: !isPro
          ? () => EducationPaywallService(() {
                throw UnimplementedError();
              }).routeToPaywall(context, source: 'Health Score')
          : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.health_and_safety_outlined,
                    color: LifeTokens.inkSecondary, size: 16),
                const SizedBox(width: 8),
                Text(AppLocalizations.of(context)!.educationTrackerDetailHealthScore,
                    style: LifeType.sectionLabel(context)),
                const Spacer(),
                if (!isPro) EducationPaywallService.proBadge(),
              ],
            ),
            const SizedBox(height: 12),
            if (isPro) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.educationTrackerDetailScore(health.score),
                      style: LifeType.body(context)
                          .copyWith(fontWeight: FontWeight.w600)),
                  Text(
                    health.label,
                    style: LifeType.caption(context).copyWith(
                        color: scoreColor,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (health.reasons.isNotEmpty)
                ...health.reasons.map((r) => Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text('• $r',
                          style: LifeType.caption(context)),
                    ))
              else
                Text(AppLocalizations.of(context)!.educationTrackerDetailHealthAllGreat,
                    style: LifeType.caption(context)),
            ] else ...[
              Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLocalizations.of(context)!.educationTrackerDetailHealthLockedScore,
                          style: LifeType.body(context).copyWith(
                              fontWeight: FontWeight.w600,
                              color: LifeTokens.inkTertiary)),
                      Text(AppLocalizations.of(context)!.educationTrackerDetailHealthLockedReason,
                          style: LifeType.caption(context).copyWith(
                              color: LifeTokens.inkTertiary)),
                    ],
                  ),
                  const Positioned.fill(
                    child: Center(
                      child: Icon(Icons.lock,
                          color: LifeTokens.inkSecondary, size: 28),
                    ),
                  ),
                ],
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildForecastCard(
      BuildContext context, EducationTracker t, bool isPro) {
    final forecast = EducationAnalyticsService.computeTrackerForecast(
        t, t.progressWeeklyMinutes.toDouble());

    return GestureDetector(
      onTap: !isPro
          ? () => EducationPaywallService(() {
                throw UnimplementedError();
              }).routeToPaywall(context, source: 'Forecast')
          : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.show_chart,
                    color: LifeTokens.inkSecondary, size: 16),
                const SizedBox(width: 8),
                Text(AppLocalizations.of(context)!.educationTrackerDetailForecast,
                    style: LifeType.sectionLabel(context)),
                const Spacer(),
                if (!isPro) EducationPaywallService.proBadge(),
              ],
            ),
            const SizedBox(height: 12),
            if (isPro)
              Text(forecast.summary, style: LifeType.caption(context))
            else
              Stack(
                children: [
                  Text(
                    AppLocalizations.of(context)!.educationTrackerDetailForecastLocked,
                    style: LifeType.caption(context)
                        .copyWith(color: LifeTokens.inkTertiary),
                  ),
                  const Positioned.fill(
                    child: Center(
                      child: Icon(Icons.lock,
                          color: LifeTokens.inkSecondary, size: 28),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdaptiveSuggestion(
      BuildContext context, EducationTracker t, bool isPro) {
    if (!isPro) {
      return const SizedBox.shrink();
    }
    if (t.completionRateWeekly > 1.0) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifeTokens.accent.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(8),
          border:
              Border.all(color: LifeTokens.accent.withValues(alpha: 0.30)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.auto_awesome,
                color: LifeTokens.accent, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.educationTrackerDetailAdaptiveSuggestion,
                      style: LifeType.body(context).copyWith(
                          color: LifeTokens.accent,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context)!.educationTrackerDetailCrushingGoal((t.completionRateWeekly * 100).toInt()),
                    style: LifeType.caption(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            LifeButton(
              label: AppLocalizations.of(context)!.educationTrackerDetailApply,
              onPressed: () {},
              style: LifeButtonStyle.ghost,
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LifeButton(
          label: AppLocalizations.of(context)!.educationTrackerDetailAddToTomorrow,
          onPressed: () {},
          icon: Icons.add_task,
        ),
        const SizedBox(height: 8),
        LifeButton.ghost(
          label: AppLocalizations.of(context)!.educationTrackerDetailAddToWeeklyPackage,
          onPressed: () {},
          icon: Icons.schedule,
        ),
      ],
    );
  }
}
