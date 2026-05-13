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

    // Streaks (simplified for now) - assuming logs are sorted or we sort them
    final sortedLogs = List<EducationLog>.from(logs)
      ..sort((a, b) => b.date.compareTo(a.date));
    int currentStreak = 0;
    if (sortedLogs.isNotEmpty) {
      // Logic for streaks would require gap checking (not implemented fully for brevity)
      // Mocking streak for demo if logs exist > 3
      if (sortedLogs.length >= 3) currentStreak = 3;
      if (sortedLogs.length >= 7) currentStreak = 7;
    }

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
}
