import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// AI-generated cross-domain insight card.
/// Shows correlations between health, finance, education, and life data.
class CrossDomainInsightCard extends StatelessWidget {
  const CrossDomainInsightCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(
        radius: 16,
        color: GlassTheme.lifeColor.withValues(alpha: 0.04),
        border: GlassTheme.lifeColor.withValues(alpha: 0.12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: GlassTheme.lifeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: GlassTheme.lifeColor,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Cross-Domain Insight',
                style: GlassTheme.label.copyWith(
                  color: GlassTheme.lifeColor,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Your focus time increases by 40% on days you sleep 7+ hours and exercise in the morning. Consider keeping your morning workout streak.',
            style: GlassTheme.bodyMedium.copyWith(
              color: GlassTheme.textPrimary.withValues(alpha: 0.85),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _domainDot(GlassTheme.healthColor, 'Health'),
              const SizedBox(width: 12),
              _domainDot(GlassTheme.educationColor, 'Education'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _domainDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GlassTheme.bodySmall.copyWith(color: GlassTheme.textTertiary),
        ),
      ],
    );
  }
}
