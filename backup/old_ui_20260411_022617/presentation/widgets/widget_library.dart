import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

// ── MetricWidget ──

class MetricWidget extends StatelessWidget {
  const MetricWidget({
    super.key,
    required this.label,
    required this.value,
    this.trend,
  });

  final String label;
  final double value;
  final double? trend;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: AppTextStyles.labelSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1),
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.primary,
          ),
        ),
        if (trend != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                trend! >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                size: 14,
                color: trend! >= 0 ? AppColors.success : AppColors.danger,
              ),
              Text(
                '${trend!.abs().toStringAsFixed(1)}%',
                style: AppTextStyles.labelSmall.copyWith(
                  color: trend! >= 0 ? AppColors.success : AppColors.danger,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ── StreakWidget ──

class StreakWidget extends StatelessWidget {
  const StreakWidget({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('🔥', style: TextStyle(fontSize: 28)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '$days',
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.warning,
          ),
        ),
        Text('gün seri', style: AppTextStyles.labelSmall),
      ],
    );
  }
}

// ── ProgressWidget ──

class ProgressWidget extends StatelessWidget {
  const ProgressWidget({
    super.key,
    required this.label,
    required this.percentage,
  });

  final String label;
  final double percentage;

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0.0, 100.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: AppTextStyles.labelSmall),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: clamped / 100,
                strokeWidth: 5,
                backgroundColor: AppColors.surfaceMedium,
                valueColor:
                    const AlwaysStoppedAnimation(AppColors.secondary),
              ),
              Text(
                '${clamped.toInt()}%',
                style: AppTextStyles.titleSmall.copyWith(
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── ChecklistWidget ──

class ChecklistItem {
  const ChecklistItem({required this.title, required this.done});
  final String title;
  final bool done;
}

class ChecklistWidget extends StatelessWidget {
  const ChecklistWidget({super.key, required this.items});

  final List<ChecklistItem> items;

  @override
  Widget build(BuildContext context) {
    final display = items.length > 3 ? items.sublist(0, 3) : items;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in display)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Row(
              children: [
                Icon(
                  item.done
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  size: 16,
                  color:
                      item.done ? AppColors.success : AppColors.textTertiary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    item.title,
                    style: AppTextStyles.labelSmall.copyWith(
                      decoration: item.done
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        if (items.length > 3)
          Text(
            '+${items.length - 3} daha',
            style: AppTextStyles.labelSmall,
          ),
      ],
    );
  }
}

// ── ChartWidget (Sparkline) ──

class ChartWidget extends StatelessWidget {
  const ChartWidget({
    super.key,
    required this.label,
    required this.values,
  });

  final String label;
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: AppTextStyles.labelSmall),
        const SizedBox(height: AppSpacing.xs),
        Expanded(
          child: values.length < 2
              ? Center(
                  child: Text('Veri yok', style: AppTextStyles.labelSmall),
                )
              : CustomPaint(
                  size: const Size(double.infinity, double.infinity),
                  painter: _SparklinePainter(
                    values: values,
                    color: AppColors.secondary,
                  ),
                ),
        ),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final range = maxV - minV == 0 ? 1.0 : maxV - minV;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final y = size.height - ((values[i] - minV) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      values != oldDelegate.values || color != oldDelegate.color;
}

// ── CountdownWidget ──

class CountdownWidget extends StatelessWidget {
  const CountdownWidget({
    super.key,
    required this.label,
    required this.targetDate,
  });

  final String label;
  final DateTime targetDate;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final diff = targetDate.difference(now);
    final daysLeft = diff.isNegative ? 0 : diff.inDays;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: AppTextStyles.labelSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '$daysLeft',
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.tertiary,
          ),
        ),
        Text('gün kaldı', style: AppTextStyles.labelSmall),
      ],
    );
  }
}

// ── HabitGridWidget ──

class HabitGridWidget extends StatelessWidget {
  const HabitGridWidget({
    super.key,
    required this.label,
    required this.completedDays,
  });

  final String label;
  final Set<int> completedDays; // day indices 0..29

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: AppTextStyles.labelSmall),
        const SizedBox(height: AppSpacing.xs),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: 30,
            itemBuilder: (context, i) => Container(
              decoration: BoxDecoration(
                color: completedDays.contains(i)
                    ? AppColors.primary
                    : AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── TimerWidget ──

class TimerWidget extends StatefulWidget {
  const TimerWidget({super.key, required this.label});

  final String label;

  @override
  State<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<TimerWidget> {
  Timer? _timer;
  int _seconds = 0;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_running) {
        _timer?.cancel();
        _running = false;
      } else {
        _running = true;
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          setState(() => _seconds++);
        });
      }
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _seconds = 0;
      _running = false;
    });
  }

  String get _formatted {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(widget.label, style: AppTextStyles.labelSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _formatted,
          style: AppTextStyles.headlineLarge.copyWith(
            color: _running ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _toggle,
              child: Icon(
                _running ? Icons.pause_circle : Icons.play_circle,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            GestureDetector(
              onTap: _reset,
              child: Icon(
                Icons.stop_circle,
                color: AppColors.textTertiary,
                size: 28,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── CustomTextWidget ──

class CustomTextWidget extends StatelessWidget {
  const CustomTextWidget({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text.isEmpty ? 'Metin ekle...' : text,
        style: AppTextStyles.bodyMedium,
        textAlign: TextAlign.center,
        overflow: TextOverflow.fade,
      ),
    );
  }
}
