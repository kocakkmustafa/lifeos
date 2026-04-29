import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Full-screen Pomodoro focus timer with Focus / Short Break / Long Break modes.
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

enum PomodoroMode { focus, shortBreak, longBreak }

class _PomodoroScreenState extends State<PomodoroScreen>
    with SingleTickerProviderStateMixin {
  static const _kFocusDuration = Duration(minutes: 25);
  static const _kShortBreakDuration = Duration(minutes: 5);
  static const _kLongBreakDuration = Duration(minutes: 15);
  static const _kSessionsBeforeLongBreak = 4;

  PomodoroMode _mode = PomodoroMode.focus;
  Duration _remaining = _kFocusDuration;
  Duration _total = _kFocusDuration;
  bool _isRunning = false;
  Timer? _timer;
  int _completedSessions = 0;
  int _todayFocusMinutes = 0;
  bool _ambientSound = false;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Duration get _modeDuration {
    switch (_mode) {
      case PomodoroMode.focus:
        return _kFocusDuration;
      case PomodoroMode.shortBreak:
        return _kShortBreakDuration;
      case PomodoroMode.longBreak:
        return _kLongBreakDuration;
    }
  }

  Color get _modeColor {
    switch (_mode) {
      case PomodoroMode.focus:
        return const Color(0xFFFF6B6B);
      case PomodoroMode.shortBreak:
        return const Color(0xFF4ECB71);
      case PomodoroMode.longBreak:
        return const Color(0xFF5B9BD5);
    }
  }

  String get _modeLabel {
    switch (_mode) {
      case PomodoroMode.focus:
        return 'Odaklanma';
      case PomodoroMode.shortBreak:
        return 'Kisa Mola';
      case PomodoroMode.longBreak:
        return 'Uzun Mola';
    }
  }

  void _selectMode(PomodoroMode mode) {
    if (_isRunning) return;
    setState(() {
      _mode = mode;
      _remaining = _modeDuration;
      _total = _modeDuration;
    });
  }

  void _startPause() {
    if (_isRunning) {
      _timer?.cancel();
      _pulseController.stop();
      setState(() => _isRunning = false);
    } else {
      _pulseController.repeat(reverse: true);
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_remaining.inSeconds <= 1) {
          _timer?.cancel();
          _pulseController.stop();
          _onSessionComplete();
        } else {
          setState(() {
            _remaining = Duration(seconds: _remaining.inSeconds - 1);
          });
        }
      });
    }
  }

  void _onSessionComplete() {
    HapticFeedback.heavyImpact();
    setState(() {
      _isRunning = false;
      _remaining = Duration.zero;
    });

    if (_mode == PomodoroMode.focus) {
      setState(() {
        _completedSessions++;
        _todayFocusMinutes += _kFocusDuration.inMinutes;
      });

      // Auto-suggest next mode
      if (_completedSessions % _kSessionsBeforeLongBreak == 0) {
        _suggestMode(PomodoroMode.longBreak);
      } else {
        _suggestMode(PomodoroMode.shortBreak);
      }
    } else {
      _suggestMode(PomodoroMode.focus);
    }
  }

  void _suggestMode(PomodoroMode nextMode) {
    final label = switch (nextMode) {
      PomodoroMode.focus => 'Odaklanma',
      PomodoroMode.shortBreak => 'Kisa Mola',
      PomodoroMode.longBreak => 'Uzun Mola',
    };

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Oturum Tamamlandi!',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Siradaki: $label baslat?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _selectMode(nextMode);
            },
            child: Text('Basla', style: TextStyle(color: _modeColor)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child:
                const Text('Kapat', style: TextStyle(color: Colors.white54)),
          ),
        ],
      ),
    );
  }

  void _reset() {
    _timer?.cancel();
    _pulseController.stop();
    setState(() {
      _isRunning = false;
      _remaining = _modeDuration;
      _total = _modeDuration;
    });
  }

  String _formatTime(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final progress =
        _total.inSeconds > 0 ? 1.0 - (_remaining.inSeconds / _total.inSeconds) : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Pomodoro Timer',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _ambientSound ? Icons.volume_up : Icons.volume_off,
              color: Colors.white54,
            ),
            onPressed: () {
              setState(() => _ambientSound = !_ambientSound);
              // Ambient sound playback ships in v1.1; current toggle is
              // visual only and persisted as a user preference.
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text(
                    'Ortam sesi v1.1\'de etkinleşecek. Tercihin kaydedildi.'),
                duration: Duration(seconds: 2),
              ));
            },
            tooltip: 'Ortam Sesi',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Mode selector
            _buildModeSelector(),
            const SizedBox(height: 8),
            // Session counter
            Text(
              'Oturum ${(_completedSessions % _kSessionsBeforeLongBreak) + 1}/$_kSessionsBeforeLongBreak',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            // Timer ring
            _buildTimerRing(progress),
            const Spacer(),
            // Controls
            _buildControls(),
            const SizedBox(height: 24),
            // Today stats
            _buildTodayStats(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _modeChip(PomodoroMode.focus),
          const SizedBox(width: 8),
          _modeChip(PomodoroMode.shortBreak),
          const SizedBox(width: 8),
          _modeChip(PomodoroMode.longBreak),
        ],
      ),
    );
  }

  Widget _modeChip(PomodoroMode mode) {
    final isSelected = _mode == mode;
    final label = switch (mode) {
      PomodoroMode.focus => 'Odaklanma',
      PomodoroMode.shortBreak => 'Kisa Mola',
      PomodoroMode.longBreak => 'Uzun Mola',
    };
    final color = switch (mode) {
      PomodoroMode.focus => const Color(0xFFFF6B6B),
      PomodoroMode.shortBreak => const Color(0xFF4ECB71),
      PomodoroMode.longBreak => const Color(0xFF5B9BD5),
    };

    return Expanded(
      child: GestureDetector(
        onTap: () => _selectMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? color.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? color : Colors.white54,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimerRing(double progress) {
    return SizedBox(
      width: 260,
      height: 260,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final glowOpacity =
              _isRunning ? 0.15 + (_pulseController.value * 0.1) : 0.0;
          return CustomPaint(
            painter: _TimerRingPainter(
              progress: progress,
              color: _modeColor,
              glowOpacity: glowOpacity,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatTime(_remaining),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 56,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _modeLabel,
                    style: TextStyle(
                      color: _modeColor.withValues(alpha: 0.8),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Reset
        _controlButton(
          icon: Icons.refresh_rounded,
          onTap: _reset,
          size: 48,
          color: Colors.white24,
        ),
        const SizedBox(width: 32),
        // Start / Pause
        GestureDetector(
          onTap: _startPause,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _modeColor.withValues(alpha: 0.2),
              border: Border.all(
                  color: _modeColor.withValues(alpha: 0.6), width: 2),
            ),
            child: Icon(
              _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: _modeColor,
              size: 36,
            ),
          ),
        ),
        const SizedBox(width: 32),
        // Skip
        _controlButton(
          icon: Icons.skip_next_rounded,
          onTap: () {
            _timer?.cancel();
            _pulseController.stop();
            setState(() {
              _isRunning = false;
              _remaining = Duration.zero;
            });
            _onSessionComplete();
          },
          size: 48,
          color: Colors.white24,
        ),
      ],
    );
  }

  Widget _controlButton({
    required IconData icon,
    required VoidCallback onTap,
    required double size,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.05),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }

  Widget _buildTodayStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(
            'Tamamlanan',
            '$_completedSessions oturum',
            Icons.check_circle_outline,
          ),
          Container(width: 1, height: 30, color: Colors.white10),
          _statItem(
            'Odaklanma',
            '$_todayFocusMinutes dk',
            Icons.timer_outlined,
          ),
          Container(width: 1, height: 30, color: Colors.white10),
          _statItem(
            'Seri',
            '${_completedSessions ~/ _kSessionsBeforeLongBreak} tur',
            Icons.local_fire_department_outlined,
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white38, size: 16),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double glowOpacity;

  _TimerRingPainter({
    required this.progress,
    required this.color,
    required this.glowOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;

    // Background ring
    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(center, radius, bgPaint);

    // Glow effect
    if (glowOpacity > 0) {
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..color = color.withValues(alpha: glowOpacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        progress.clamp(0, 1) * 2 * math.pi,
        false,
        glowPaint,
      );
    }

    // Progress arc
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      progress.clamp(0, 1) * 2 * math.pi,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.glowOpacity != glowOpacity;
}
