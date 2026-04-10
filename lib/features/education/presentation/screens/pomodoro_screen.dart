import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

/// Duration constants for the Pomodoro technique.
const _kWorkMinutes = 25;
const _kBreakMinutes = 5;

enum _PomodoroPhase { work, breakTime }

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  Timer? _timer;
  _PomodoroPhase _phase = _PomodoroPhase.work;
  late int _remainingSeconds;
  bool _isRunning = false;
  int _completedPomodoros = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _kWorkMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _totalSeconds =>
      (_phase == _PomodoroPhase.work ? _kWorkMinutes : _kBreakMinutes) * 60;

  double get _progress => _remainingSeconds / _totalSeconds;

  String get _timeDisplay {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _start() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 0) {
        _timer?.cancel();
        _onPhaseComplete();
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _phase = _PomodoroPhase.work;
      _remainingSeconds = _kWorkMinutes * 60;
    });
  }

  void _onPhaseComplete() {
    HapticFeedback.heavyImpact();
    if (_phase == _PomodoroPhase.work) {
      setState(() {
        _completedPomodoros++;
        _phase = _PomodoroPhase.breakTime;
        _remainingSeconds = _kBreakMinutes * 60;
      });
    } else {
      setState(() {
        _phase = _PomodoroPhase.work;
        _remainingSeconds = _kWorkMinutes * 60;
      });
    }
    // Auto-start next phase
    _start();
  }

  @override
  Widget build(BuildContext context) {
    final isWork = _phase == _PomodoroPhase.work;
    final accentColor = isWork ? AppColors.primary : AppColors.secondary;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pomodoro')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              // Phase indicator
              GlassCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isWork ? Icons.work_outline : Icons.coffee_outlined,
                      color: accentColor,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      isWork ? 'Calisma' : 'Mola',
                      style: AppTextStyles.titleMedium
                          .copyWith(color: accentColor),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Circular timer
              SizedBox(
                width: 240,
                height: 240,
                child: CustomPaint(
                  painter: _TimerPainter(
                    progress: _progress,
                    color: accentColor,
                  ),
                  child: Center(
                    child: Text(
                      _timeDisplay,
                      style: AppTextStyles.displayLarge.copyWith(
                        fontSize: 48,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ControlButton(
                    icon: Icons.refresh,
                    label: 'Sifirla',
                    onPressed: _reset,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  _ControlButton(
                    icon: _isRunning ? Icons.pause : Icons.play_arrow,
                    label: _isRunning ? 'Duraklat' : 'Basla',
                    onPressed: _isRunning ? _pause : _start,
                    color: accentColor,
                    isPrimary: true,
                  ),
                ],
              ),
              const Spacer(),
              // Completed count
              GlassCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_fire_department,
                        color: AppColors.warning, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Tamamlanan: $_completedPomodoros',
                      style: AppTextStyles.bodyLarge,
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
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.color,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onPressed,
          child: Container(
            width: isPrimary ? 72 : 56,
            height: isPrimary ? 72 : 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isPrimary
                  ? color.withValues(alpha: 0.2)
                  : AppColors.surfaceMedium,
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Icon(icon, color: color, size: isPrimary ? 32 : 24),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}

class _TimerPainter extends CustomPainter {
  _TimerPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Background track
    final bgPaint = Paint()
      ..color = AppColors.surfaceMedium
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_TimerPainter old) =>
      old.progress != progress || old.color != color;
}
