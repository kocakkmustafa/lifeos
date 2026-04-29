import 'package:lifeos/core/storage/hive_service.dart';

/// Computes real streaks from entry history and awards badges.
class StreakGamificationService {
  const StreakGamificationService();

  /// Calculate all active streaks across modules.
  StreakSummary computeStreaks() {
    final healthEntries = _getDateKeys('health');
    final educationEntries = _getDateKeys('education');
    final financeEntries = _getDateKeys('finance');
    final journalEntries = _getDateKeys('journal');

    return StreakSummary(
      health: _calculateStreak(healthEntries),
      education: _calculateStreak(educationEntries),
      finance: _calculateStreak(financeEntries),
      journal: _calculateStreak(journalEntries),
      overall: _calculateOverallStreak([
        healthEntries,
        educationEntries,
        financeEntries,
        journalEntries,
      ]),
    );
  }

  /// Get earned badges based on streak history.
  List<Badge> computeBadges() {
    final streaks = computeStreaks();
    final badges = <Badge>[];

    // Streak badges
    for (final entry in {
      'Health': streaks.health,
      'Education': streaks.education,
      'Finance': streaks.finance,
      'Journal': streaks.journal,
    }.entries) {
      if (entry.value.current >= 3) {
        badges.add(Badge(
          id: '${entry.key.toLowerCase()}_streak_3',
          title: '${entry.key} Starter',
          description: '3-day ${entry.key.toLowerCase()} streak',
          tier: BadgeTier.bronze,
          earnedAt: DateTime.now(),
        ));
      }
      if (entry.value.current >= 7) {
        badges.add(Badge(
          id: '${entry.key.toLowerCase()}_streak_7',
          title: '${entry.key} Weekly',
          description: '7-day ${entry.key.toLowerCase()} streak',
          tier: BadgeTier.silver,
          earnedAt: DateTime.now(),
        ));
      }
      if (entry.value.current >= 30) {
        badges.add(Badge(
          id: '${entry.key.toLowerCase()}_streak_30',
          title: '${entry.key} Master',
          description: '30-day ${entry.key.toLowerCase()} streak',
          tier: BadgeTier.gold,
          earnedAt: DateTime.now(),
        ));
      }
      if (entry.value.longest >= 100) {
        badges.add(Badge(
          id: '${entry.key.toLowerCase()}_streak_100',
          title: '${entry.key} Legend',
          description: '100-day ${entry.key.toLowerCase()} streak (best)',
          tier: BadgeTier.platinum,
          earnedAt: DateTime.now(),
        ));
      }
    }

    // Cross-domain badges
    if (streaks.overall.current >= 7) {
      badges.add(const Badge(
        id: 'holistic_7',
        title: 'Holistic Week',
        description: 'Logged all 4 domains for 7 consecutive days',
        tier: BadgeTier.gold,
      ));
    }

    // Total entries badge
    final totalEntries = _getTotalEntryCount();
    if (totalEntries >= 100) {
      badges.add(const Badge(
        id: 'entries_100',
        title: 'Centurion',
        description: '100+ total entries logged',
        tier: BadgeTier.silver,
      ));
    }
    if (totalEntries >= 500) {
      badges.add(const Badge(
        id: 'entries_500',
        title: 'Data Champion',
        description: '500+ total entries logged',
        tier: BadgeTier.gold,
      ));
    }

    return badges;
  }

  /// Compute user level based on total engagement.
  UserLevel computeLevel() {
    final total = _getTotalEntryCount();
    final streaks = computeStreaks();
    final xp = total * 10 + streaks.health.longest * 5 +
        streaks.education.longest * 5 +
        streaks.finance.longest * 5 +
        streaks.journal.longest * 5;

    if (xp >= 10000) return UserLevel(level: 10, xp: xp, title: 'Life Master');
    if (xp >= 5000) return UserLevel(level: 8, xp: xp, title: 'Expert');
    if (xp >= 2500) return UserLevel(level: 6, xp: xp, title: 'Advanced');
    if (xp >= 1000) return UserLevel(level: 4, xp: xp, title: 'Intermediate');
    if (xp >= 250) return UserLevel(level: 2, xp: xp, title: 'Beginner');
    return UserLevel(level: 1, xp: xp, title: 'Newcomer');
  }

  StreakData _calculateStreak(List<String> dateKeys) {
    if (dateKeys.isEmpty) {
      return const StreakData(current: 0, longest: 0);
    }

    final dates = dateKeys
        .map((k) => DateTime.tryParse(k))
        .where((d) => d != null)
        .map((d) => DateTime(d!.year, d.month, d.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a)); // newest first

    if (dates.isEmpty) return const StreakData(current: 0, longest: 0);

    // Current streak (from today backwards)
    int current = 0;
    var expected = DateTime.now();
    expected = DateTime(expected.year, expected.month, expected.day);

    for (final date in dates) {
      final diff = expected.difference(date).inDays;
      if (diff == 0 || diff == 1) {
        current++;
        expected = date.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    // Longest streak
    int longest = 0;
    int tempStreak = 1;
    final sorted = dates.toList()..sort(); // oldest first
    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i].difference(sorted[i - 1]).inDays == 1) {
        tempStreak++;
      } else {
        longest = tempStreak > longest ? tempStreak : longest;
        tempStreak = 1;
      }
    }
    longest = tempStreak > longest ? tempStreak : longest;

    return StreakData(
      current: current,
      longest: longest > current ? longest : current,
    );
  }

  StreakData _calculateOverallStreak(List<List<String>> allModules) {
    if (allModules.any((m) => m.isEmpty)) {
      return const StreakData(current: 0, longest: 0);
    }

    // Find dates where ALL modules have entries
    final sets = allModules.map((m) {
      return m
          .map((k) => DateTime.tryParse(k))
          .whereType<DateTime>()
          .map((d) => DateTime(d.year, d.month, d.day).toIso8601String())
          .toSet();
    }).toList();

    final intersection = sets.reduce((a, b) => a.intersection(b));
    return _calculateStreak(intersection.toList());
  }

  List<String> _getDateKeys(String module) {
    try {
      switch (module) {
        case 'health':
          return HiveService.readRecentHealthEntries(90)
              .map((e) => e['dateKey'] as String? ?? '')
              .where((k) => k.isNotEmpty)
              .toList();
        case 'education':
          return HiveService.readRecentEducationEntries(90)
              .map((e) => e['dateKey'] as String? ?? '')
              .where((k) => k.isNotEmpty)
              .toList();
        case 'finance':
          return HiveService.readRecentFinanceEntries(90)
              .map((e) => e['dateKey'] as String? ?? '')
              .where((k) => k.isNotEmpty)
              .toList();
        case 'journal':
          return HiveService.readDailyNotes()
              .map((e) => e['dateKey'] as String? ?? '')
              .where((k) => k.isNotEmpty)
              .toList();
        default:
          return [];
      }
    } catch (_) {
      return [];
    }
  }

  int _getTotalEntryCount() {
    try {
      return HiveService.entryIds().length;
    } catch (_) {
      return 0;
    }
  }
}

class StreakSummary {
  final StreakData health;
  final StreakData education;
  final StreakData finance;
  final StreakData journal;
  final StreakData overall;

  const StreakSummary({
    required this.health,
    required this.education,
    required this.finance,
    required this.journal,
    required this.overall,
  });
}

class StreakData {
  final int current;
  final int longest;

  const StreakData({required this.current, required this.longest});
}

class Badge {
  final String id;
  final String title;
  final String description;
  final BadgeTier tier;
  final DateTime? earnedAt;

  const Badge({
    required this.id,
    required this.title,
    required this.description,
    required this.tier,
    this.earnedAt,
  });
}

enum BadgeTier { bronze, silver, gold, platinum }

class UserLevel {
  final int level;
  final int xp;
  final String title;

  const UserLevel({
    required this.level,
    required this.xp,
    required this.title,
  });

  double get progressToNext {
    const thresholds = [0, 250, 1000, 2500, 5000, 10000];
    final currentIdx = thresholds.lastIndexWhere((t) => xp >= t);
    if (currentIdx >= thresholds.length - 1) return 1.0;
    final current = thresholds[currentIdx];
    final next = thresholds[currentIdx + 1];
    return (xp - current) / (next - current);
  }
}
