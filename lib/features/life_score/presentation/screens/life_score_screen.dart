import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../providers/life_score_providers.dart';

class LifeScoreScreen extends ConsumerStatefulWidget {
  const LifeScoreScreen({super.key});

  @override
  ConsumerState<LifeScoreScreen> createState() => _LifeScoreScreenState();
}

class _LifeScoreScreenState extends ConsumerState<LifeScoreScreen> {
  int _selectedDays = 7;

  @override
  Widget build(BuildContext context) {
    final todayScore = ref.watch(todayLifeScoreProvider);
    final trendAsync = ref.watch(lifeScoreTrendProvider(_selectedDays));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Life Score™')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Today's score
            todayScore.when(
              loading: () => const SizedBox(height: 120),
              error: (_, _) => const SizedBox.shrink(),
              data: (score) => GlassCard(
                child: Column(
                  children: [
                    Text('Bugünkü Skor', style: AppTextStyles.bodyMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      score != null
                          ? score.score.toStringAsFixed(0)
                          : '--',
                      style: AppTextStyles.displayLarge.copyWith(
                        color: AppColors.primary,
                        fontSize: 64,
                      ),
                    ),
                    if (score != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      _ScoreBreakdown(score: score),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Period selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [7, 30, 90].map((d) {
                final selected = _selectedDays == d;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: ChoiceChip(
                    label: Text('$d gün'),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    onSelected: (_) => setState(() => _selectedDays = d),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: AppSpacing.md),

            // Trend chart placeholder
            trendAsync.when(
              loading: () => const SizedBox(height: 200),
              error: (_, _) => const SizedBox.shrink(),
              data: (scores) {
                if (scores.isEmpty) {
                  return GlassCard(
                    child: SizedBox(
                      height: 200,
                      child: Center(
                        child: Text(
                          'Trend verisi birkaç gün sonra görünecek.',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                    ),
                  );
                }
                return GlassCard(
                  child: SizedBox(
                    height: 200,
                    child: CustomPaint(
                      size: const Size(double.infinity, 200),
                      painter: _TrendPainter(
                        scores.map((s) => s.score).toList(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBreakdown extends StatelessWidget {
  const _ScoreBreakdown({required this.score});
  final dynamic score;

  @override
  Widget build(BuildContext context) {
    final areas = <(String, double?, Color)>[
      ('Sağlık', score.healthScore, AppColors.primary),
      ('Finans', score.financeScore, AppColors.secondary),
      ('Alışkanlık', score.habitsScore, AppColors.tertiary),
      ('Ruh Hali', score.moodScore, const Color(0xFFFBBF24)),
      ('Uyku', score.sleepScore, const Color(0xFF818CF8)),
      ('Fitness', score.fitnessScore, const Color(0xFFF472B6)),
    ];

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: areas.map((a) {
        final val = a.$2 ?? 0.0;
        return SizedBox(
          width: 80,
          child: Column(
            children: [
              Text(a.$1, style: AppTextStyles.labelSmall),
              const SizedBox(height: 4),
              SizedBox(
                height: 4,
                child: LinearProgressIndicator(
                  value: val / 100,
                  backgroundColor: AppColors.surfaceLow,
                  valueColor: AlwaysStoppedAnimation(a.$3),
                ),
              ),
              const SizedBox(height: 2),
              Text(val.toStringAsFixed(0),
                  style: AppTextStyles.labelSmall),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<double> values;
  _TrendPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final maxVal = 100.0;
    final path = Path();
    final dx = values.length > 1 ? size.width / (values.length - 1) : 0.0;

    for (int i = 0; i < values.length; i++) {
      final x = i * dx;
      final y = size.height - (values[i] / maxVal * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);

    // Draw dots
    final dotPaint = Paint()..color = AppColors.primary;
    for (int i = 0; i < values.length; i++) {
      final x = i * dx;
      final y = size.height - (values[i] / maxVal * size.height);
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) => old.values != values;
}
