import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/usecases/burnout_calculator.dart';

class PredictiveScreen extends ConsumerWidget {
  const PredictiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calculator = BurnoutCalculator();

    // Demo data — in production these come from real metrics.
    const avgMood = 3.2;
    const avgSleep = 6.0;
    const workloadScore = 7.5;
    final recentMoods = [3.0, 2.8, 3.1, 2.9, 3.2, 3.0, 2.7];

    final risk = calculator.calculateRisk(
      avgMood: avgMood,
      avgSleep: avgSleep,
      workloadScore: workloadScore,
    );
    final trend = calculator.projectMotivation(recentMoods);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Tahminler')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Proaktif Analiz', style: AppTextStyles.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Tukenmislik riski ve motivasyon projeksiyonu.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Burnout risk gauge
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tukenmislik Riski',
                        style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: SizedBox(
                        width: 180,
                        height: 120,
                        child: CustomPaint(
                          painter: _GaugePainter(risk / 100),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '${risk.round()}',
                                style:
                                    AppTextStyles.displayLarge.copyWith(
                                  color: _riskColor(risk),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Center(
                      child: Text(
                        _riskLabel(risk),
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: _riskColor(risk)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Motivation projection
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.trending_up,
                            color: AppColors.secondary, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Motivasyon Projeksiyonu',
                            style: AppTextStyles.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(trend, style: AppTextStyles.bodyLarge),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Input metrics summary
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Girdi Metrikleri',
                        style: AppTextStyles.titleSmall),
                    const SizedBox(height: AppSpacing.md),
                    _MetricRow(
                      label: 'Ortalama Ruh Hali',
                      value: avgMood.toStringAsFixed(1),
                      icon: Icons.mood,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MetricRow(
                      label: 'Ortalama Uyku',
                      value: '${avgSleep.toStringAsFixed(1)} saat',
                      icon: Icons.bedtime,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MetricRow(
                      label: 'Is Yuku Skoru',
                      value: workloadScore.toStringAsFixed(1),
                      icon: Icons.work,
                      color: AppColors.warning,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Proactive interventions
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb,
                            color: AppColors.warning, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Proaktif Oneriler',
                            style: AppTextStyles.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ..._getInterventions(risk).map(
                      (text) => Padding(
                        padding: const EdgeInsets.only(
                            bottom: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.arrow_right,
                                size: 20,
                                color: AppColors.textTertiary),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(text,
                                  style: AppTextStyles.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Color _riskColor(double risk) {
    if (risk < 30) return AppColors.success;
    if (risk < 60) return AppColors.warning;
    return AppColors.danger;
  }

  static String _riskLabel(double risk) {
    if (risk < 30) return 'Dusuk Risk';
    if (risk < 60) return 'Orta Risk';
    if (risk < 80) return 'Yuksek Risk';
    return 'Kritik Risk';
  }

  static List<String> _getInterventions(double risk) {
    if (risk < 30) {
      return [
        'Mevcut rutininizi koruyun.',
        'Haftalik odul sistemi olusturun.',
      ];
    }
    if (risk < 60) {
      return [
        'Uyku duzeni oncelikli olmali — en az 7 saat hedefleyin.',
        'Gun icinde 10 dk nefes egzersizi yapin.',
        'Is yukunu yeniden degerlendirin.',
      ];
    }
    return [
      'Acil: Is yukunu azaltin veya yeniden dagıtın.',
      'Uyku hijyenini iyilestirin — ekransiz 1 saat.',
      'Profesyonel destek dusunun.',
      'Sosyal baglantilari guclendirir.',
      'Gunluk 20 dk yuruyus veya hafif egzersiz.',
    ];
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(label, style: AppTextStyles.bodyMedium),
        ),
        Text(value,
            style: AppTextStyles.bodyLarge.copyWith(color: color)),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value);

  final double value; // 0.0 to 1.0

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - 12;

    // Background arc
    final bgPaint = Paint()
      ..color = AppColors.surfaceHigh
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi,
      false,
      bgPaint,
    );

    // Value arc
    final color = value < 0.3
        ? AppColors.success
        : value < 0.6
            ? AppColors.warning
            : AppColors.danger;

    final valuePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi * value,
      false,
      valuePaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value;
}
