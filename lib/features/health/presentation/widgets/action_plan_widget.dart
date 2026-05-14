import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/entities/impact_estimation.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/impact_confidence_calculator.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Action Plan (Next 7 Days) — Impact Estimator integration.
///
/// Shows recommended actions with estimated UHIv2 impact, confidence,
/// and "Apply to Weekly Routine" option.
class ActionPlanWidget extends ConsumerWidget {
  const ActionPlanWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estimationsAsync = ref.watch(impactEstimations7DayProvider);

    return GlassHealthCard(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GlassCardHeader(
              title: 'Action Plan (Next 7 Days)',
              icon: Icons.trending_up_rounded,
              accentColor: Color(0xFF6B8E5A),
              trailing: _ImpactDisclaimerBadge(),
            ),
            const SizedBox(height: 8),
            Text(
              ImpactEstimation.disclaimerLabel,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 9,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            estimationsAsync.when(
              data: (estimations) {
                if (estimations.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6B8E5A).withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: const Color(0xFF6B8E5A).withValues(alpha: 0.8),
                            size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Track more data to see personalized impact estimates.',
                            style: TextStyle(
                              color: const Color(0xFF6B8E5A).withValues(alpha: 0.9),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: estimations
                      .map((e) => _ActionPlanCard(
                            estimation: e,
                            onApplyToRoutine: () => _applyToRoutine(ref, e),
                          ))
                      .toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                    child: LinearProgressIndicator(color: Color(0xFF6B8E5A))),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Unable to load impact estimates',
                  style: TextStyle(
                      color: const Color(0xFFA84A3A).withValues(alpha: 0.8),
                      fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _applyToRoutine(WidgetRef ref, ImpactEstimation estimation) {
    ref.read(plannedBehaviorChangesProvider.notifier).add(estimation);
    ScaffoldMessenger.of(ref.context).showSnackBar(
      SnackBar(
        content:
            Text('Added "${estimation.actionTitle}" to your weekly routine'),
        backgroundColor: const Color(0xFF6B8E5A).withValues(alpha: 0.3),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _ImpactDisclaimerBadge extends StatelessWidget {
  const _ImpactDisclaimerBadge();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Estimates from historical trends only. Not medical advice.',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF6B8E5A).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Est. impact',
          style: TextStyle(
            color: const Color(0xFF6B8E5A).withValues(alpha: 0.9),
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ActionPlanCard extends StatefulWidget {
  final ImpactEstimation estimation;
  final VoidCallback onApplyToRoutine;

  const _ActionPlanCard({
    required this.estimation,
    required this.onApplyToRoutine,
  });

  @override
  State<_ActionPlanCard> createState() => _ActionPlanCardState();
}

class _ActionPlanCardState extends State<_ActionPlanCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.estimation;
    final isLowConfidence =
        e.confidence < ImpactConfidenceCalculator.lowConfidenceThreshold;
    final deltaColor =
        e.expectedDeltaIndex >= 0 ? const Color(0xFF6B8E5A) : const Color(0xFFC86B3C);

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isLowConfidence
                ? Colors.white.withValues(alpha: 0.06)
                : const Color(0xFF6B8E5A).withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.actionTitle,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _ImpactChip(
                            delta: e.expectedDeltaIndex,
                            color: deltaColor,
                            days: e.timeframeDays,
                          ),
                          const SizedBox(width: 6),
                          _ConfidenceChip(
                            confidence: e.confidence,
                            isLow: isLowConfidence,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: const Color(0xFF8A887F),
                  size: 20,
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 10),
              Text(
                'How estimated?',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                e.reasoning,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 10,
                  height: 1.4,
                ),
              ),
              if (e.affectedComponents.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: e.affectedComponents.map((c) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6B8E5A).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        c[0].toUpperCase() + c.substring(1),
                        style: TextStyle(
                          color: const Color(0xFF6B8E5A).withValues(alpha: 0.9),
                          fontSize: 9,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: widget.onApplyToRoutine,
                  icon: const Icon(Icons.add_task, size: 16),
                  label: const Text('Apply to Weekly Routine'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF6B8E5A),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ImpactChip extends StatelessWidget {
  final double delta;
  final Color color;
  final int days;

  const _ImpactChip({
    required this.delta,
    required this.color,
    required this.days,
  });

  @override
  Widget build(BuildContext context) {
    final sign = delta >= 0 ? '+' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$sign${delta.toStringAsFixed(1)} Index (${days}d)',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ConfidenceChip extends StatelessWidget {
  final double confidence;
  final bool isLow;

  const _ConfidenceChip({
    required this.confidence,
    required this.isLow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: isLow
            ? const Color(0xFFC86B3C).withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isLow
            ? 'Low confidence'
            : '${(confidence * 100).toStringAsFixed(0)}% conf',
        style: TextStyle(
          color: isLow ? const Color(0xFFC86B3C) : const Color(0xFF5C5A53),
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
