import 'package:flutter/material.dart';

import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// Single-row domain summary on the /home screen.
/// Renders an AI sentence, a numeric line, and a 7-day sparkline.
class DomainCard extends StatelessWidget {
  final String label; // "SAĞLIK"
  final String aiSentence; // "Bugün iyi durumdasın."
  final String stats; // "Readiness 78  ·  Streak 12 gün"
  final List<double> trend; // 7 values
  final String domain; // "health"
  final bool hasPendingAction;
  final VoidCallback? onTap;

  const DomainCard({
    super.key,
    required this.label,
    required this.aiSentence,
    required this.stats,
    required this.trend,
    required this.domain,
    this.hasPendingAction = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final color = t.domainColor(domain);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s5, vertical: AppSpace.s4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: t.line),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label.toUpperCase(),
                    style: AppTypography.label(color: t.inkTertiary),
                  ),
                ),
                if (hasPendingAction)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
              aiSentence,
              style: AppTypography.aiLine(size: 16, color: t.inkPrimary),
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
              stats,
              style: AppTypography.mono(size: 13, color: t.inkSecondary),
            ),
            const SizedBox(height: AppSpace.s3),
            Sparkline(values: trend, color: color, height: 30),
          ],
        ),
      ),
    );
  }
}
