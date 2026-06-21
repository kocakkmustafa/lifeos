import 'package:flutter/material.dart';
import 'package:lifeos/features/education/domain/entities/education_log.dart';
import 'package:lifeos/features/education/domain/entities/education_badge.dart';

class GamificationService {
  static final List<EducationBadge> _allBadges = [
    const EducationBadge(
        id: 'streak_3',
        type: BadgeType.streak_3,
        name: "Momentum",
        description: "3 Day Streak",
        icon: Icons.local_fire_department,
        color: Color(0xFFC86B3C)),
    const EducationBadge(
        id: 'streak_7',
        type: BadgeType.streak_7,
        name: "Unstoppable",
        description: "7 Day Streak",
        icon: Icons.whatshot,
        color: Color(0xFFA84A3A)),
    const EducationBadge(
        id: 'scholar_10h',
        type: BadgeType.scholar_10h,
        name: "Scholar",
        description: "10 Hours Total",
        icon: Icons.school,
        color: Color(0xFF5A6B8E)),
    const EducationBadge(
        id: 'focus_master',
        type: BadgeType.focus_master,
        name: "Deep Work",
        description: "5 High Focus Sessions",
        icon: Icons.psychology,
        color: Color(0xFF8E6BA0)),
    const EducationBadge(
        id: 'weekend_warrior',
        type: BadgeType.weekend_warrior,
        name: "Weekend Warrior",
        description: "Study on Sat & Sun",
        icon: Icons.weekend,
        color: Color(0xFF6B8E5A)),
  ];

  /// Check logs and return list of all badges with valid unlocked status
  List<EducationBadge> calculateBadges(List<EducationLog> logs) {
    if (logs.isEmpty) return _allBadges;

    // 1. Calculate stats
    int totalMinutes = logs.fold(0, (sum, log) => sum + log.minutesStudied);
    int highFocusCount = logs.where((l) => l.focusLevel == 'high').length;

    // Streaks: real consecutive-calendar-day count from the most recent
    // study day backwards. No fabricated/demo values — an empty or gapped
    // history yields an honest streak.
    final int currentStreak = _computeCurrentStreak(logs);

    // 2. Unlock logic
    return _allBadges.map((badge) {
      bool unlocked = false;

      switch (badge.type) {
        case BadgeType.streak_3:
          unlocked = currentStreak >= 3;
          break;
        case BadgeType.streak_7:
          unlocked = currentStreak >= 7;
          break;
        case BadgeType.scholar_10h:
          unlocked = (totalMinutes / 60) >= 10;
          break;
        case BadgeType.focus_master:
          unlocked = highFocusCount >= 5;
          break;
        case BadgeType.weekend_warrior:
          unlocked = logs.any((l) => l.date.weekday == DateTime.saturday) &&
              logs.any((l) => l.date.weekday == DateTime.sunday);
          break;
        default:
          unlocked = false;
      }

      return badge.copyWith(
          isUnlocked: unlocked, unlockedAt: unlocked ? DateTime.now() : null);
    }).toList();
  }

  /// Real current-streak: number of consecutive calendar days, counting back
  /// from the most recent study day, on which at least one log exists.
  /// Returns 0 when there are no logs.
  int _computeCurrentStreak(List<EducationLog> logs) {
    if (logs.isEmpty) return 0;

    // Collapse to the set of distinct study days (ignore time component).
    final studyDays = <DateTime>{
      for (final log in logs)
        DateTime(log.date.year, log.date.month, log.date.day),
    };

    var cursor = studyDays.reduce((a, b) => a.isAfter(b) ? a : b);
    var streak = 0;
    while (studyDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
