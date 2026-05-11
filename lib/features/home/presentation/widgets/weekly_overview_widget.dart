import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Mini weekly bar chart showing daily scores.
class WeeklyOverviewWidget extends StatelessWidget {
  final List<double> dailyScores; // 7 values, 0-100

  const WeeklyOverviewWidget({
    super.key,
    required this.dailyScores,
  });

  @override
  Widget build(BuildContext context) {
    final scores = dailyScores.length >= 7
        ? dailyScores.sublist(0, 7)
        : List.generate(7, (i) => i < dailyScores.length ? dailyScores[i] : 0.0);

    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    var rawMax = 0.0;
    for (final s in scores) {
      if (s > rawMax) rawMax = s;
    }
    final maxVal = rawMax.clamp(1.0, 100.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This Week',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: GlassTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final ratio = (scores[i] / maxVal).clamp(0.0, 1.0);
                final isToday = i == DateTime.now().weekday - 1;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: ratio < 0.05 ? 0.05 : ratio,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: isToday
                                      ? GlassTheme.primary
                                      : GlassTheme.primary.withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          days[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight:
                                isToday ? FontWeight.w700 : FontWeight.w400,
                            color: isToday
                                ? GlassTheme.textPrimary
                                : GlassTheme.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
