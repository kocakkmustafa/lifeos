import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart' hide educationSettingsProvider;
import 'package:lifeos/features/education/domain/services/education_analytics_service.dart';
import 'package:lifeos/features/education/domain/services/education_paywall_service.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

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
        topBar: const LifeTopBar(leftLabel: 'Eğitim · Takipçi'),
        child: Center(
          child: Text('Takipçi bulunamadı.',
              style: LifeType.body(context)
                  .copyWith(color: LifeTokens.inkTertiary)),
        ),
      );
    }

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: 'Eğitim · ${tracker.title}',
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
          Text('GÜNCEL İLERLEME', style: LifeType.sectionLabel(context)),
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
                    Text('Bu hafta', style: LifeType.caption(context)),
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
            Text('Hedefin ${t.behindByMinutes} dakika gerisinde',
                style: LifeType.caption(context).copyWith(
                    color: LifeTokens.danger,
                    fontWeight: FontWeight.w500))
          else
            Text('Plan dahilinde',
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
              Text('HEDEFLER', style: LifeType.sectionLabel(context)),
              const Icon(Icons.flag_outlined,
                  color: LifeTokens.inkTertiary, size: 16),
            ],
          ),
          const SizedBox(height: 4),
          MetricRow(
            label: 'Haftalık hedef',
            value: '${t.goal.weeklyTargetMinutes} dk',
            showTopBorder: false,
          ),
          MetricRow(
            label: 'Aylık hedef',
            value: '${t.goal.monthlyTargetMinutes} dk',
          ),
          if (t.goal.deadlineDate != null)
            MetricRow(
              label: 'Son tarih',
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
                Text('TAKİPÇİ SAĞLIK PUANI',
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
                  Text('Puan: ${health.score}/100',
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
                Text('• Her şey harika görünüyor!',
                    style: LifeType.caption(context)),
            ] else ...[
              Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Puan: 85/100',
                          style: LifeType.body(context).copyWith(
                              fontWeight: FontWeight.w600,
                              color: LifeTokens.inkTertiary)),
                      Text('• Tutarlı kayıtlar...',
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
                Text('UZUN VADELİ TAHMİN',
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
                    'Mevcut tempoda (ort. 140dk/hafta), yıllık hedefinin ~%78\'ine ulaşacaksın.',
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
                  Text('Uyarlanabilir hedef önerisi',
                      style: LifeType.body(context).copyWith(
                          color: LifeTokens.accent,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    'Haftalık hedefini eziyorsun (${(t.completionRateWeekly * 100).toInt()}%)! Hedefi %10 artıralım mı?',
                    style: LifeType.caption(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            LifeButton(
              label: 'Uygula',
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
          label: 'Yarınki plana ekle (+30dk)',
          onPressed: () {},
          icon: Icons.add_task,
        ),
        const SizedBox(height: 8),
        LifeButton.ghost(
          label: 'Haftalık pakete ekle',
          onPressed: () {},
          icon: Icons.schedule,
        ),
      ],
    );
  }
}
