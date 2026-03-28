import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/streak_provider.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

/// Recovery-aware streak status widget.
///
/// Displays the current streak with fire emoji, status badge,
/// buttons to mark today as rest/sick/injured, and a 7-day visual
/// timeline using glass card styling.
class StreakStatusWidget extends ConsumerWidget {
  const StreakStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(overallStreakProvider);
    final userStatus = ref.watch(userStatusNotifierProvider);

    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: Streak count + Status badge ──
          _buildHeader(streak, userStatus),
          const SizedBox(height: 16),

          // ── 7-Day Visual Timeline ──
          _buildWeekTimeline(streak),
          const SizedBox(height: 16),

          // ── Status Action Buttons ──
          _buildStatusButtons(ref, userStatus),
        ],
      ),
    );
  }

  Widget _buildHeader(StreakResult streak, UserStatus status) {
    return Row(
      children: [
        // Fire emoji + streak count
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.orange.withValues(alpha: 0.3),
                Colors.deepOrange.withValues(alpha: 0.2),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.orange.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('\u{1F525}', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 6),
              Text(
                '${streak.currentStreak}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // Labels
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                streak.currentStreak == 1 ? 'Day Streak' : 'Day Streak',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Best: ${streak.longestStreak} days',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        // Status badge
        _buildStatusBadge(status),
      ],
    );
  }

  Widget _buildStatusBadge(UserStatus status) {
    final (label, color, icon) = switch (status) {
      UserStatus.active => ('Active', Colors.greenAccent, Icons.bolt),
      UserStatus.resting => (
          'Resting',
          Colors.blueAccent,
          Icons.bedtime_outlined
        ),
      UserStatus.sick => (
          'Sick',
          Colors.amber,
          Icons.local_hospital_outlined
        ),
      UserStatus.injured => (
          'Injured',
          Colors.redAccent,
          Icons.healing_outlined
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekTimeline(StreakResult streak) {
    // Show the most recent 7 days from recentDays (which has 14)
    final days = streak.recentDays;
    final last7 = days.length >= 7 ? days.sublist(days.length - 7) : days;

    // Pad to 7 if needed
    final displayDays = List<StreakDay?>.filled(7, null);
    for (int i = 0; i < last7.length; i++) {
      displayDays[7 - last7.length + i] = last7[i];
    }

    final dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Last 7 Days',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(7, (i) {
            final day = displayDays[i];
            final dayLabel = day != null
                ? dayLabels[day.date.weekday - 1]
                : dayLabels[i];

            return _buildDayDot(day, dayLabel);
          }),
        ),
      ],
    );
  }

  Widget _buildDayDot(StreakDay? day, String label) {
    final (color, borderColor) = day == null
        ? (
            Colors.white.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.1)
          )
        : switch (day.type) {
            StreakDayType.active => (
                Colors.greenAccent.withValues(alpha: 0.3),
                Colors.greenAccent.withValues(alpha: 0.6)
              ),
            StreakDayType.plannedRest => (
                Colors.blueAccent.withValues(alpha: 0.3),
                Colors.blueAccent.withValues(alpha: 0.6)
              ),
            StreakDayType.sick => (
                Colors.amber.withValues(alpha: 0.3),
                Colors.amber.withValues(alpha: 0.6)
              ),
            StreakDayType.injured => (
                Colors.redAccent.withValues(alpha: 0.3),
                Colors.redAccent.withValues(alpha: 0.6)
              ),
            StreakDayType.missed => (
                Colors.white.withValues(alpha: 0.05),
                Colors.white.withValues(alpha: 0.15)
              ),
          };

    final icon = day == null
        ? null
        : switch (day.type) {
            StreakDayType.active => Icons.check,
            StreakDayType.plannedRest => Icons.bedtime_outlined,
            StreakDayType.sick => Icons.local_hospital_outlined,
            StreakDayType.injured => Icons.healing_outlined,
            StreakDayType.missed => Icons.close,
          };

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: icon != null
              ? Icon(
                  icon,
                  size: 16,
                  color: day?.type == StreakDayType.missed
                      ? Colors.white.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.9),
                )
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusButtons(WidgetRef ref, UserStatus currentStatus) {
    final notifier = ref.read(userStatusNotifierProvider.notifier);

    return Row(
      children: [
        _buildActionChip(
          label: 'Rest',
          icon: Icons.bedtime_outlined,
          color: Colors.blueAccent,
          isSelected: currentStatus == UserStatus.resting,
          onTap: () {
            if (currentStatus == UserStatus.resting) {
              notifier.clearStatus();
            } else {
              notifier.markStatus(UserStatus.resting);
            }
          },
        ),
        const SizedBox(width: 8),
        _buildActionChip(
          label: 'Sick',
          icon: Icons.local_hospital_outlined,
          color: Colors.amber,
          isSelected: currentStatus == UserStatus.sick,
          onTap: () {
            if (currentStatus == UserStatus.sick) {
              notifier.clearStatus();
            } else {
              notifier.markStatus(UserStatus.sick);
            }
          },
        ),
        const SizedBox(width: 8),
        _buildActionChip(
          label: 'Injured',
          icon: Icons.healing_outlined,
          color: Colors.redAccent,
          isSelected: currentStatus == UserStatus.injured,
          onTap: () {
            if (currentStatus == UserStatus.injured) {
              notifier.clearStatus();
            } else {
              notifier.markStatus(UserStatus.injured);
            }
          },
        ),
      ],
    );
  }

  Widget _buildActionChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? color.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected
                  ? color
                  : Colors.white.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? color
                    : Colors.white.withValues(alpha: 0.5),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
