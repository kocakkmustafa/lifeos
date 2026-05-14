import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Evidence-based Health Insights widget.
/// Displays non-diagnostic behavioral recommendations with
/// confidence levels, data sources, and disclaimers.
class AIHealthInsightsWidget extends ConsumerWidget {
  const AIHealthInsightsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(healthInsightsProvider);

    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Health Insights',
            icon: Icons.auto_awesome,
            accentColor: Color(0xFFB88A3E),
            trailing: _DisclaimerBadge(),
          ),
          const SizedBox(height: 12),
          insightsAsync.when(
            data: (insights) {
              if (insights.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B8E5A).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle,
                          color: Color(0xFF6B8E5A), size: 16),
                      SizedBox(width: 8),
                      Text('All looking good! No concerns detected.',
                          style: TextStyle(
                              color: Color(0xFF6B8E5A), fontSize: 12)),
                    ],
                  ),
                );
              }
              return Column(
                children: insights
                    .map((insight) => _InsightCard(insight: insight))
                    .toList(),
              );
            },
            loading: () =>
                const LinearProgressIndicator(color: Color(0xFFB88A3E)),
            error: (_, __) => const Text('Error generating insights',
                style: TextStyle(color: Color(0xFFA84A3A))),
          ),
        ],
      ),
    );
  }
}

class _DisclaimerBadge extends StatelessWidget {
  const _DisclaimerBadge();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'These are behavioral suggestions, not medical advice.',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFB88A3E).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Non-diagnostic',
          style: TextStyle(
              color: const Color(0xFFB88A3E).withValues(alpha: 0.7),
              fontSize: 8,
              fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _InsightCard extends StatefulWidget {
  final HealthInsight insight;
  const _InsightCard({required this.insight});

  @override
  State<_InsightCard> createState() => _InsightCardState();
}

class _InsightCardState extends State<_InsightCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final insight = widget.insight;
    final color = _severityColor(insight.severity);

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_severityIcon(insight.severity),
                      color: color, size: 14),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              insight.title,
                              style: TextStyle(
                                  color: color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              insight.severity.name.toUpperCase(),
                              style: TextStyle(
                                  color: color,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        insight.reason,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 10),
                        maxLines: _expanded ? 10 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 8),

              // Confidence
              Row(
                children: [
                  Text('Confidence: ',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 9)),
                  Text('${(insight.confidence * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 9,
                          fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 4),

              // Data used
              if (insight.dataUsed.isNotEmpty)
                Text(
                  'Based on: ${insight.dataUsed.join(", ")}',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3), fontSize: 9),
                ),
              const SizedBox(height: 6),

              // Actionable steps
              if (insight.actionableSteps.isNotEmpty) ...[
                Text('Suggestions:',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 10,
                        fontWeight: FontWeight.w600)),
                ...insight.actionableSteps.map((step) => Padding(
                      padding: const EdgeInsets.only(top: 3, left: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('  ',
                              style: TextStyle(
                                  color: color.withValues(alpha: 0.6),
                                  fontSize: 10)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(step,
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 10)),
                          ),
                        ],
                      ),
                    )),
              ],

              // Disclaimer
              if (insight.disclaimer != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFA84A3A).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    insight.disclaimer!,
                    style: TextStyle(
                        color: const Color(0xFFA84A3A).withValues(alpha: 0.7),
                        fontSize: 9,
                        fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ],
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

  IconData _severityIcon(InsightSeverity severity) {
    switch (severity) {
      case InsightSeverity.alert:
        return Icons.error_outline;
      case InsightSeverity.warning:
        return Icons.warning_amber;
      case InsightSeverity.nudge:
        return Icons.lightbulb_outline;
      case InsightSeverity.info:
        return Icons.info_outline;
    }
  }
}
