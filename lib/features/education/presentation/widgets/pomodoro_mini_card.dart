import 'package:flutter/material.dart';
import 'package:lifeos/features/education/presentation/screens/pomodoro_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Compact Pomodoro card for the Today / Education dashboard.
///
/// Shows today's completed sessions and total focus minutes.
/// Taps through to the full [PomodoroScreen].
class PomodoroMiniCard extends StatelessWidget {
  final int completedSessions;
  final int focusMinutes;
  final bool isTimerActive;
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
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PomodoroScreen()),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isTimerActive
                    ? LifeTokens.accent.withValues(alpha: 0.12)
                    : LifeTokens.bgPrimary,
                border: Border.all(
                  color: isTimerActive
                      ? LifeTokens.accent
                      : LifeTokens.line,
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isTimerActive)
                    Text(
                      l10n.educationPomodoroMiniActive(
                          _formatRemaining(remainingSeconds)),
                      style: LifeType.body(context).copyWith(
                        color: LifeTokens.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else
                    Text(
                      l10n.educationPomodoroMiniLabel,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.educationPomodoroMiniTodaySessions(
                        completedSessions, focusMinutes),
                    style: LifeType.caption(context).copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: LifeTokens.inkTertiary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  String _formatRemaining(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
