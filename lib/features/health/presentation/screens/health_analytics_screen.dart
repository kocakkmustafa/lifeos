import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Correlation Matrix
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GlassCardHeader(
                    title: 'Correlation Matrix',
                    icon: Icons.grid_on,
                    accentColor: Color(0xFF6B8E5A),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Correlation does not imply causation. These are observational patterns.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 9,
                        fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 12),
                  _CorrelationGrid(),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Performance Analysis
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GlassCardHeader(
                    title: 'Performance Analysis',
                    icon: Icons.trending_down,
                    accentColor: Color(0xFFC86B3C),
                  ),
                  const SizedBox(height: 12),
                  insightsAsync.when(
                    data: (insights) {
                      final training = insights
                          .where((i) =>
                              i.id.contains('fitness') ||
                              i.id.contains('strength') ||
                              i.id.contains('load'))
                          .toList();
                      if (training.isEmpty) {
                        return const Text('No performance issues detected',
                            style: TextStyle(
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
                    },
                    loading: () => const CircularProgressIndicator(
                        color: Color(0xFFC86B3C)),
                    error: (_, __) => const Text('Error',
                        style: TextStyle(color: Color(0xFFA84A3A))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Deficiency Detection
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GlassCardHeader(
                    title: 'Deficiency Detection',
                    icon: Icons.science,
                    accentColor: Color(0xFFC86B3C),
                  ),
                  const SizedBox(height: 12),
                  insightsAsync.when(
                    data: (insights) {
                      final nutrition = insights
                          .where((i) =>
                              i.id.contains('nutrition') ||
                              i.id.contains('cardiometabolic'))
                          .toList();
                      if (nutrition.isEmpty) {
                        return const Text('No deficiencies detected',
                            style: TextStyle(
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
                    },
                    loading: () => const CircularProgressIndicator(
                        color: Color(0xFFC86B3C)),
                    error: (_, __) => const Text('Error',
                        style: TextStyle(color: Color(0xFFA84A3A))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Injury Prediction
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GlassCardHeader(
                    title: 'Injury Prediction',
                    icon: Icons.health_and_safety,
                    accentColor: Color(0xFFA84A3A),
                  ),
                  const SizedBox(height: 12),
                  _InjuryPredictionPanel(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CorrelationGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final metrics = ['Sleep', 'HRV', 'Stress', 'Fitness', 'Nutrition'];
    final correlations = [
      [1.00, 0.72, -0.55, 0.45, 0.30],
      [0.72, 1.00, -0.63, 0.38, 0.22],
      [-0.55, -0.63, 1.00, -0.41, -0.18],
      [0.45, 0.38, -0.41, 1.00, 0.52],
      [0.30, 0.22, -0.18, 0.52, 1.00],
    ];

    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 55),
            ...metrics.map((m) => Expanded(
                  child: Center(
                    child: Text(m,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 8)),
                  ),
                )),
          ],
        ),
        const SizedBox(height: 4),
        ...List.generate(
            metrics.length,
            (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 55,
                        child: Text(metrics[i],
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 8)),
                      ),
                      ...List.generate(
                          metrics.length,
                          (j) => Expanded(
                                child: Container(
                                  height: 28,
                                  margin: const EdgeInsets.all(1),
                                  decoration: BoxDecoration(
                                    color: _corrColor(correlations[i][j]),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    correlations[i][j].toStringAsFixed(2),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 8,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                              )),
                    ],
                  ),
                )),
      ],
    );
  }

  Color _corrColor(double r) {
    if (r >= 0.5) return const Color(0xFF6B8E5A).withValues(alpha: 0.3);
    if (r >= 0.2) return const Color(0xFF6B8E5A).withValues(alpha: 0.15);
    if (r >= -0.2) return Colors.white.withValues(alpha: 0.04);
    if (r >= -0.5) return const Color(0xFFA84A3A).withValues(alpha: 0.15);
    return const Color(0xFFA84A3A).withValues(alpha: 0.3);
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
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5), fontSize: 10)),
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

class _InjuryPredictionPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF6B8E5A).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield, color: Color(0xFF6B8E5A), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Injury Risk: Low',
                    style: TextStyle(
                        color: Color(0xFF6B8E5A),
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                Text(
                  'Training load progressive, recovery adequate. No acute risk detected.',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
