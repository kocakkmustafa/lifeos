import 'package:flutter/material.dart';
import 'package:lifeos/features/education/presentation/screens/pomodoro_screen.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

/// Compact Pomodoro card for the Today / Education dashboard.
///
/// Shows today's completed sessions and total focus minutes.
/// Taps through to the full [PomodoroScreen].
class PomodoroMiniCard extends StatelessWidget {
  /// Number of Pomodoro sessions completed today.
  final int completedSessions;

  /// Total focus minutes logged today.
  final int focusMinutes;

  /// Whether a Pomodoro timer is currently active.
  final bool isTimerActive;

  /// Remaining seconds on the current active timer (if any).
  final int remainingSeconds;

  const PomodoroMiniCard({
    super.key,
    this.completedSessions = 0,
    this.focusMinutes = 0,
    this.isTimerActive = false,
    this.remainingSeconds = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PomodoroScreen()),
        );
      },
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          // Tomato icon with pulse when active
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isTimerActive
                  ? const Color(0xFFFF6B6B).withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.06),
              border: Border.all(
                color: isTimerActive
                    ? const Color(0xFFFF6B6B).withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.08),
              ),
            ),
            child: Center(
              child: Text(
                isTimerActive ? '⏱' : '🍅',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isTimerActive)
                  Text(
                    'Aktif — ${_formatRemaining(remainingSeconds)}',
                    style: const TextStyle(
                      color: Color(0xFFFF6B6B),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Text(
                    'Pomodoro',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  'Bugun: $completedSessions oturum ($focusMinutes dk)',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // Arrow
          Icon(
            Icons.chevron_right_rounded,
            color: Colors.white.withValues(alpha: 0.3),
            size: 20,
          ),
        ],
      ),
    );
  }

  String _formatRemaining(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
