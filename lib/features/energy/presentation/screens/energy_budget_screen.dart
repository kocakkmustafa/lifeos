import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

class _Activity {
  final String name;
  final String icon;
  final int energyCost; // negative = drains, positive = restores
  final Color color;

  const _Activity({
    required this.name,
    required this.icon,
    required this.energyCost,
    required this.color,
  });
}

const _predefinedActivities = [
  _Activity(
      name: 'Antrenman', icon: '💪', energyCost: -30, color: AppColors.danger),
  _Activity(
      name: 'Meditasyon',
      icon: '🧘',
      energyCost: 20,
      color: AppColors.primary),
  _Activity(
      name: 'Calisma', icon: '💼', energyCost: -40, color: AppColors.warning),
  _Activity(
      name: 'Sosyal', icon: '👥', energyCost: -15, color: AppColors.info),
  _Activity(
      name: 'Uyku', icon: '😴', energyCost: 50, color: AppColors.secondary),
  _Activity(
      name: 'Yuruyus', icon: '🚶', energyCost: -10, color: AppColors.success),
  _Activity(
      name: 'Okuma', icon: '📖', energyCost: -5, color: AppColors.tertiary),
  _Activity(
      name: 'Muzik',
      icon: '🎵',
      energyCost: 10,
      color: AppColors.primary),
];

class EnergyBudgetScreen extends ConsumerStatefulWidget {
  const EnergyBudgetScreen({super.key});

  @override
  ConsumerState<EnergyBudgetScreen> createState() =>
      _EnergyBudgetScreenState();
}

class _EnergyBudgetScreenState extends ConsumerState<EnergyBudgetScreen> {
  static const _maxEnergy = 100;
  final _todayActivities = <_Activity>[];

  int get _currentEnergy {
    int energy = _maxEnergy;
    for (final a in _todayActivities) {
      energy += a.energyCost;
    }
    return energy.clamp(0, _maxEnergy);
  }

  @override
  Widget build(BuildContext context) {
    final energy = _currentEnergy;
    final ratio = energy / _maxEnergy;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Enerji Butcesi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Gauge
            GlassCard(
              child: Column(
                children: [
                  Text('Gunluk Enerji', style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 160,
                    width: 160,
                    child: CustomPaint(
                      painter: _EnergyGaugePainter(ratio: ratio),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$energy',
                              style: AppTextStyles.displayLarge.copyWith(
                                color: _energyColor(ratio),
                              ),
                            ),
                            Text('/ $_maxEnergy',
                                style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _energyLabel(ratio),
                    style: AppTextStyles.titleSmall.copyWith(
                      color: _energyColor(ratio),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Today's activities
            if (_todayActivities.isNotEmpty) ...[
              Text('Bugunun Aktiviteleri',
                  style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              ..._todayActivities.asMap().entries.map((entry) {
                final i = entry.key;
                final a = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: GlassCard(
                    child: Row(
                      children: [
                        Text(a.icon, style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(a.name,
                              style: AppTextStyles.bodyLarge),
                        ),
                        Text(
                          '${a.energyCost > 0 ? '+' : ''}${a.energyCost}',
                          style: AppTextStyles.titleSmall.copyWith(
                            color: a.energyCost > 0
                                ? AppColors.primary
                                : AppColors.danger,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _todayActivities.removeAt(i)),
                          child: Icon(Icons.close,
                              color: AppColors.textTertiary, size: 18),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Activity picker
            Text('Aktivite Ekle', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _predefinedActivities.map((activity) {
                return ActionChip(
                  avatar: Text(activity.icon,
                      style: const TextStyle(fontSize: 16)),
                  label: Text(
                    '${activity.name} (${activity.energyCost > 0 ? '+' : ''}${activity.energyCost})',
                  ),
                  labelStyle: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  backgroundColor: AppColors.surfaceLow,
                  side: BorderSide(color: AppColors.borderSubtle),
                  onPressed: () =>
                      setState(() => _todayActivities.add(activity)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Color _energyColor(double ratio) {
    if (ratio > 0.6) return AppColors.primary;
    if (ratio > 0.3) return AppColors.warning;
    return AppColors.danger;
  }

  String _energyLabel(double ratio) {
    if (ratio > 0.6) return 'Enerjik';
    if (ratio > 0.3) return 'Orta Seviye';
    return 'Dusuk Enerji';
  }
}

class _EnergyGaugePainter extends CustomPainter {
  final double ratio;

  _EnergyGaugePainter({required this.ratio});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const startAngle = 2.3;
    const sweepAngle = 2 * math.pi - 1.0;

    // Background arc
    final bgPaint = Paint()
      ..color = AppColors.surfaceHigh
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Foreground arc
    Color color;
    if (ratio > 0.6) {
      color = AppColors.primary;
    } else if (ratio > 0.3) {
      color = AppColors.warning;
    } else {
      color = AppColors.danger;
    }

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * ratio,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _EnergyGaugePainter oldDelegate) =>
      oldDelegate.ratio != ratio;
}
