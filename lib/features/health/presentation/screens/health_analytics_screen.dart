import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Full Health Analytics screen with correlations, trends, and evidence-based analysis.
class HealthAnalyticsScreen extends ConsumerWidget {
  const HealthAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(healthInsightsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.healthAnalyticsScreenTitle,
          style: const TextStyle(
              color: Color(0xFF1F1E1B), fontWeight: FontWeight.w600, fontSize: 17),
        ),
        backgroundColor: const Color(0xFFFAF9F6), scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1F1E1B), size: 18),
      ),
      body: insightsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFC86B3C)),
        ),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              AppLocalizations.of(context)!.healthAnalyticsLoadError,
              style: const TextStyle(color: Color(0xFFA84A3A)),
            ),
          ),
        ),
        data: (insights) {
          // Fresh install / no real health data → no insights to analyze.
          // Render the honest empty state instead of placeholder cards, in line
          // with the other de-mocked detail screens.
          if (insights.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: EmptyState(
                  message:
                      AppLocalizations.of(context)!.healthAnalyticsEmpty,
                  icon: Icons.insights_outlined,
                ),
              ),
            );
          }
          return _buildAnalytics(context, insights);
        },
      ),
    );
  }

  Widget _buildAnalytics(BuildContext context, List<HealthInsight> insights) {
    return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Correlation Matrix — honest empty until enough longitudinal data
            // exists to compute real correlations.
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCardHeader(
                    title: AppLocalizations.of(context)!
                        .healthAnalyticsCorrelationTitle,
                    icon: Icons.grid_on,
                    accentColor: const Color(0xFF6B8E5A),
                  ),
                  const SizedBox(height: 12),
                  EmptyState(
                    message: AppLocalizations.of(context)!
                        .healthAnalyticsNeedsMoreData,
                    icon: Icons.insights_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Performance Analysis
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCardHeader(
                    title: AppLocalizations.of(context)!
                        .healthAnalyticsPerformanceTitle,
                    icon: Icons.trending_down,
                    accentColor: const Color(0xFFC86B3C),
                  ),
                  const SizedBox(height: 12),
                  Builder(builder: (context) {
                    final training = insights
                        .where((i) =>
                            i.id.contains('fitness') ||
                            i.id.contains('strength') ||
                            i.id.contains('load'))
                        .toList();
                    if (training.isEmpty) {
                      return Text(
                          AppLocalizations.of(context)!
                              .healthAnalyticsNoPerformanceIssues,
                          style: const TextStyle(
                              color: Color(0xFF6B8E5A), fontSize: 12));
                    }
                    return Column(
                      children: training
                          .map((i) => _AnalysisRow(
                                title: i.title,
                                body: i.reason,
                                severity: i.severity,
                              ))
                          .toList(),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Deficiency Detection
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCardHeader(
                    title: AppLocalizations.of(context)!
                        .healthAnalyticsDeficiencyTitle,
                    icon: Icons.science,
                    accentColor: const Color(0xFFC86B3C),
                  ),
                  const SizedBox(height: 12),
                  Builder(builder: (context) {
                    final nutrition = insights
                        .where((i) =>
                            i.id.contains('nutrition') ||
                            i.id.contains('cardiometabolic'))
                        .toList();
                    if (nutrition.isEmpty) {
                      return Text(
                          AppLocalizations.of(context)!
                              .healthAnalyticsNoDeficiencies,
                          style: const TextStyle(
                              color: Color(0xFF6B8E5A), fontSize: 12));
                    }
                    return Column(
                      children: nutrition
                          .map((i) => _AnalysisRow(
                                title: i.title,
                                body: i.reason,
                                severity: i.severity,
                              ))
                          .toList(),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Injury Prediction — honest empty until a real risk model with
            // sufficient training-load history exists.
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCardHeader(
                    title: AppLocalizations.of(context)!
                        .healthAnalyticsInjuryTitle,
                    icon: Icons.health_and_safety,
                    accentColor: const Color(0xFFA84A3A),
                  ),
                  const SizedBox(height: 12),
                  EmptyState(
                    message: AppLocalizations.of(context)!
                        .healthAnalyticsNeedsMoreData,
                    icon: Icons.shield_outlined,
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}

class _AnalysisRow extends StatelessWidget {
  final String title;
  final String body;
  final InsightSeverity severity;
  const _AnalysisRow(
      {required this.title, required this.body, required this.severity});

  @override
  Widget build(BuildContext context) {
    final color = _severityColor(severity);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(body,
                style: const TextStyle(
                    color: LifeTokens.inkSecondary, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Color _severityColor(InsightSeverity severity) {
    switch (severity) {
      case InsightSeverity.alert:
        return const Color(0xFFA84A3A);
      case InsightSeverity.warning:
        return const Color(0xFFB88A3E);
      case InsightSeverity.nudge:
        return const Color(0xFF6B8E5A);
      case InsightSeverity.info:
        return const Color(0xFF8A887F);
    }
  }
}
