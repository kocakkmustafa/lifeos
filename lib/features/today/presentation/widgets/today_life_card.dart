import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';

class TodayLifeCard extends ConsumerWidget {
  const TodayLifeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(lifeCenterDateProvider);
    final alignment = ref.watch(alignmentScoreProvider(date));

    final fraction = (alignment.score / 100).clamp(0.0, 1.0);
    final scoreColor = _scoreColor(alignment.score);

    return GestureDetector(
      onTap: () => context.push('/today/lifecenter'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: GlassTheme.cardDecoration(radius: 16),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: GlassTheme.lifeColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ALIGNMENT SCORE',
                      style: GlassTheme.label.copyWith(letterSpacing: 1.5),
                    ),
                  ],
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: GlassTheme.textTertiary, size: 18),
              ],
            ),
            const SizedBox(height: 16),

            // Score ring
            SizedBox(
              width: 90,
              height: 90,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: fraction,
                    strokeWidth: 5,
                    backgroundColor: GlassTheme.cardGlass,
                    valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                    strokeCap: StrokeCap.round,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${alignment.score}',
                        style: TextStyle(
                          color: scoreColor,
                          fontSize: 28,
                          fontWeight: FontWeight.w300,
                          height: 1.0,
                        ),
                      ),
                      Text('/ 100', style: GlassTheme.bodySmall.copyWith(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: fraction,
                backgroundColor: GlassTheme.cardGlass,
                valueColor: AlwaysStoppedAnimation<Color>(
                    scoreColor.withValues(alpha: 0.7)),
                minHeight: 4,
              ),
            ),

            const SizedBox(height: 14),

            // AI suggestion
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: GlassTheme.lifeColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: GlassTheme.lifeColor.withValues(alpha: 0.10)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded,
                      color: GlassTheme.lifeColor, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      alignment.suggestion,
                      style: GlassTheme.bodySmall.copyWith(
                        color: GlassTheme.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _scoreColor(int s) {
    if (s >= 80) return GlassTheme.success;
    if (s >= 60) return GlassTheme.educationColor;
    if (s >= 40) return GlassTheme.warning;
    return GlassTheme.secondary;
  }
}
