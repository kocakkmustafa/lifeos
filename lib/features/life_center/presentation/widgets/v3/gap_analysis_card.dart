import 'package:flutter/material.dart';
import '../../../../home/domain/models/strategic_models.dart';
import '../../../../home/presentation/widgets/glass_container.dart';

class GapAnalysisCard extends StatelessWidget {
  final GapAnalysis? data;

  const GapAnalysisCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data == null) return const SizedBox.shrink();

    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'GAP ANALYSIS',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(Icons.analytics_outlined, color: Colors.white.withValues(alpha: 0.2), size: 16),
            ],
          ),
          const SizedBox(height: 16),

          // ─── Insight Text ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.purpleAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    data!.summary,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ─── Comparison Bars ──────────────────────────────────────
          _buildComparisonBar(
            label: 'Ideal Identity Profile',
            value: data!.idealIdentity,
            color: Colors.cyanAccent,
          ),
          const SizedBox(height: 12),
          _buildComparisonBar(
            label: 'Current Behavior Pattern',
            value: data!.currentBehavior,
            color: Colors.purpleAccent,
          ),
          const SizedBox(height: 12),
          
          // Gap Indicator
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Optimization Gap: ${((data!.idealIdentity - data!.currentBehavior) * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonBar({required String label, required double value, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${(value * 100).round()}%',
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: Colors.white.withValues(alpha: 0.05),
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
