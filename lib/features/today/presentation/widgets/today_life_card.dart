import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/home/presentation/widgets/glass_container.dart';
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
      child: GlassContainer(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'DAILY ALIGNMENT SCORE',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(Icons.chevron_right,
                    color: Colors.white.withValues(alpha: 0.3), size: 18),
              ],
            ),
            const SizedBox(height: 14),

            // ── Score with ring ────────────────────────────
            SizedBox(
              width: 100,
              height: 100,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: CircularProgressIndicator(
                      value: fraction,
                      strokeWidth: 5,
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${alignment.score}',
                        style: TextStyle(
                          color: scoreColor,
                          fontSize: 32,
                          fontWeight: FontWeight.w200,
                          height: 1.0,
                        ),
                      ),
                      const Text(
                        '/ 100',
                        style: TextStyle(color: Colors.white30, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ── Horizontal fill bar ────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction,
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                valueColor: AlwaysStoppedAnimation<Color>(
                    scoreColor.withValues(alpha: 0.7)),
                minHeight: 5,
              ),
            ),

            const SizedBox(height: 14),

            // ── AI suggestion preview ──────────────────────
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome,
                      color: Colors.purpleAccent, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      alignment.suggestion,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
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
    if (s >= 80) return Colors.greenAccent;
    if (s >= 60) return Colors.blueAccent;
    if (s >= 40) return Colors.orangeAccent;
    return Colors.redAccent;
  }
}
