import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

class DigitalDetoxScreen extends StatefulWidget {
  const DigitalDetoxScreen({super.key});

  @override
  State<DigitalDetoxScreen> createState() => _DigitalDetoxScreenState();
}

class _DigitalDetoxScreenState extends State<DigitalDetoxScreen> {
  double _goalHours = 4.0;
  double _todayHours = 0.0;
  final int _streak = 3; // Stub

  // Stub data for last 7 days
  final List<double> _weeklyData = [2.5, 3.0, 4.0, 3.5, 5.0, 2.0, 0.0];
  final List<String> _dayLabels = [
    'Pzt',
    'Sal',
    'Car',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Dijital Detoks')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _buildStreakCard(),
            const SizedBox(height: AppSpacing.lg),
            _buildGoalSlider(),
            const SizedBox(height: AppSpacing.lg),
            _buildTodayEntry(),
            const SizedBox(height: AppSpacing.lg),
            _buildWeeklyChart(),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard() {
    return GlassCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_fire_department,
              color: AppColors.warning, size: 32),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$_streak gun seri',
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalSlider() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gunluk Hedef', style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.surfaceHigh,
                    thumbColor: AppColors.primary,
                    overlayColor: AppColors.primary.withValues(alpha: 0.2),
                  ),
                  child: Slider(
                    value: _goalHours,
                    min: 1,
                    max: 12,
                    divisions: 22,
                    onChanged: (v) => setState(() => _goalHours = v),
                  ),
                ),
              ),
              SizedBox(
                width: 56,
                child: Text(
                  '${_goalHours.toStringAsFixed(1)}h',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          Text(
            'Ekransiz gecirmek istedigin saat',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildTodayEntry() {
    final progress = _goalHours > 0
        ? (_todayHours / _goalHours).clamp(0.0, 1.0)
        : 0.0;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bugunun Kaydı', style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppColors.secondary,
                    inactiveTrackColor: AppColors.surfaceHigh,
                    thumbColor: AppColors.secondary,
                    overlayColor:
                        AppColors.secondary.withValues(alpha: 0.2),
                  ),
                  child: Slider(
                    value: _todayHours,
                    min: 0,
                    max: 16,
                    divisions: 32,
                    onChanged: (v) => setState(() => _todayHours = v),
                  ),
                ),
              ),
              SizedBox(
                width: 56,
                child: Text(
                  '${_todayHours.toStringAsFixed(1)}h',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.secondary,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.surfaceHigh,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress >= 1.0 ? AppColors.success : AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${(_todayHours).toStringAsFixed(1)} / ${_goalHours.toStringAsFixed(1)} saat',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    final maxVal = _weeklyData.reduce((a, b) => a > b ? a : b);
    final chartMax = maxVal > _goalHours ? maxVal : _goalHours;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Haftalik Ozet', style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(_weeklyData.length, (i) {
                final ratio =
                    chartMax > 0 ? _weeklyData[i] / chartMax : 0.0;
                final metGoal = _weeklyData[i] >= _goalHours;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxs),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          _weeklyData[i].toStringAsFixed(1),
                          style: AppTextStyles.labelSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Flexible(
                          child: FractionallySizedBox(
                            heightFactor: ratio.clamp(0.05, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: metGoal
                                    ? AppColors.primary
                                    : AppColors.secondary
                                        .withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _dayLabels[i],
                          style: AppTextStyles.labelSmall,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('Hedef karsilandi', style: AppTextStyles.labelSmall),
              const SizedBox(width: AppSpacing.md),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('Hedefin altinda', style: AppTextStyles.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}
