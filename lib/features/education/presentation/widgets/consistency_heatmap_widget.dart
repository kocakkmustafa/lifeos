import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// GitHub-style day grid: last [days] days, intensity by minutes.
/// [dayTotals] maps date (midnight) -> minutes studied.
class ConsistencyHeatmapWidget extends StatelessWidget {
  final Map<DateTime, int> dayTotals;
  final int days;
  final int minMinutesForActive;

  const ConsistencyHeatmapWidget({
    super.key,
    required this.dayTotals,
    this.days = 90,
    this.minMinutesForActive = 30,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    int maxMin = 1;
    for (var i = 0; i < days; i++) {
      final d = today.subtract(Duration(days: i));
      final m = dayTotals[d] ?? 0;
      if (m > maxMin) maxMin = m;
    }
    const cellSize = 12.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.educationHeatmapLastNDays(days),
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 2,
          runSpacing: 2,
          children: List.generate(days, (i) {
            final d = today.subtract(Duration(days: days - 1 - i));
            final mins = dayTotals[d] ?? 0;
            final intensity =
                maxMin > 0 ? (mins / maxMin).clamp(0.0, 1.0) : 0.0;
            Color color;
            if (mins >= minMinutesForActive) {
              if (intensity >= 0.75) {
                color = LifeTokens.success;
              } else if (intensity >= 0.5) {
                color = LifeTokens.success.withValues(alpha: 0.7);
              } else if (intensity >= 0.25) {
                color = LifeTokens.success.withValues(alpha: 0.4);
              } else {
                color = LifeTokens.success.withValues(alpha: 0.2);
              }
            } else {
              color = LifeTokens.bgInset;
            }
            return Container(
              width: cellSize,
              height: cellSize,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        ),
      ],
    );
  }
}
