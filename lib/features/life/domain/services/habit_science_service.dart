import 'dart:math' as math;
import 'package:lifeos/core/storage/hive_service.dart';

// ─── Enums ──────────────────────────────────────────────────────────────────

/// Habit difficulty classification based on automaticity research
enum HabitDifficulty {
  simple, // 18 days to automaticity
  medium, // 66 days to automaticity
  complex, // 91-254 days to automaticity
}

/// Habit Science Service with 66-day automaticity milestone.
///
/// Based on research by:
/// - Phillippa Lally (UCL 2009): How are habits formed? A modelling study
/// - BJ Fogg (Stanford): Tiny Habits methodology
///
/// References:
/// - Lally, P., van Jaarsveld, C. H., Potts, H. W., & Wardle, J. (2010).
///   How are habits formed: Modelling habit formation in the real world.
///   European Journal of Social Psychology, 40(6), 998-1009.
/// - Fogg, B. J. (2020). Tiny Habits: The Small Changes That Create Big Results.
///   New York: Houghton Mifflin Harcourt.
///
/// The service tracks:
/// - 66-day automaticity milestone (range: 18-254 days based on complexity)
/// - Habit difficulty classification (Simple, Medium, Complex)
/// - Tiny Habits pattern (Anchor → Tiny Behavior → Celebration)
/// - Streak tracking with grace period (1 missed day = streak safe)
/// - Consistency rate (completed / target days)
/// - Habit stacking (chain habits together)
/// - Automaticity curve visualization
class HabitScienceService {
  const HabitScienceService();

  // ─── Difficulty Classification ──────────────────────────────────────

  static const Map<HabitDifficulty, int> automaticityDays = {
    HabitDifficulty.simple: 18,
    HabitDifficulty.medium: 66,
    HabitDifficulty.complex: 91,
  };

  static const Map<HabitDifficulty, String> difficultyLabelsEn = {
    HabitDifficulty.simple: 'Simple',
    HabitDifficulty.medium: 'Medium',
    HabitDifficulty.complex: 'Complex',
  };

  static const Map<HabitDifficulty, String> difficultyLabelsTr = {
    HabitDifficulty.simple: 'Kolay',
    HabitDifficulty.medium: 'Orta',
    HabitDifficulty.complex: 'Zor',
  };

  /// Classify habit difficulty based on characteristics.
  ///
  /// Each major friction factor contributes 2 points and any single one is
  /// enough to lift a habit out of "simple" into "medium"; two or more stack
  /// into "complex". The factors are:
  ///  • needing an environment change,
  ///  • needing a new skill, and
  ///  • a high weekly cadence (≥5×/week). A near-daily habit demands far more
  ///    consistent repetition to reach automaticity than a sporadic one, so
  ///    it is weighted on par with the other two (cf. Lally et al., 2010, where
  ///    more frequent performance is central to habit formation).
  HabitDifficulty classifyDifficulty({
    required bool requiresEnvironmentChange,
    required bool requiresSkill,
    required int frequencyPerWeek,
  }) {
    int score = 0;

    if (requiresEnvironmentChange) score += 2;
    if (requiresSkill) score += 2;
    if (frequencyPerWeek >= 5) score += 2;

    if (score >= 4) return HabitDifficulty.complex;
    if (score >= 2) return HabitDifficulty.medium;
    return HabitDifficulty.simple;
  }

  /// Get target automaticity days for a habit
  int getTargetAutomaticityDays(HabitDifficulty difficulty) {
    return automaticityDays[difficulty] ?? 66;
  }

  // ─── Tiny Habits Pattern ────────────────────────────────────────────

  /// Build a Tiny Habits pattern
  TinyHabitsPattern createTinyHabitsPattern({
    required String
    anchorBehavior, // existing routine (e.g., "After I pour my coffee")
    required String
    tinyBehavior, // the new habit (e.g., "I will do 2 push-ups")
    required String
    celebration, // immediate reward (e.g., "I will celebrate with fist pump")
  }) {
    return TinyHabitsPattern(
      anchorBehavior: anchorBehavior,
      tinyBehavior: tinyBehavior,
      celebration: celebration,
      createdAt: DateTime.now(),
    );
  }

  /// Get Tiny Habits recommendations in Turkish
  static const Map<String, String> tinyHabitsRecommendationsTr = {
    'anchor': 'Şimdiye kadardan sonra, [küçük davranış] yapacağım.',
    'celebration':
        'Kutlama davranışı: Duygusal bir tepki verin (gülümseme, yumruk sıkma, sevinç sesi)',
    'progression':
        'Otomatikleşmeden sonra davranışı kademeli olarak artırabilirsiniz.',
  };

  // ─── Streak Tracking with Grace Period ─────────────────────────────

  /// Record habit completion for a day
  Future<void> logCompletion(String habitId) async {
    final meta = HiveService.readAppMeta() ?? {};
    final logs = _readLogs(meta);

    final dateKey = _getDateKey(DateTime.now());
    final logKey = '${habitId}_$dateKey';

    logs[logKey] = {
      'habitId': habitId,
      'date': dateKey,
      'completedAt': DateTime.now().toIso8601String(),
    };

    await HiveService.writeAppMeta({...meta, 'habitLogs': logs});
  }

  /// Check if habit was completed on a specific date
  bool isCompletedOnDate(String habitId, DateTime date) {
    final meta = HiveService.readAppMeta() ?? {};
    final logs = _readLogs(meta);

    final dateKey = _getDateKey(date);
    final logKey = '${habitId}_$dateKey';

    return logs.containsKey(logKey);
  }

  /// Get streak data with grace period (1 missed day = streak safe)
  StreakData getStreakData(String habitId) {
    final meta = HiveService.readAppMeta() ?? {};
    final logs = _readLogs(meta);

    int currentStreak = 0;
    int longestStreak = 0;
    int tempStreak = 0;
    int gracePeriodUsed = 0;

    final now = DateTime.now();
    final allDates = <DateTime>[];

    // Collect all logged dates
    for (final logKey in logs.keys) {
      if (logKey.startsWith('$habitId ')) {
        final parts = logKey.split('_');
        if (parts.length >= 2) {
          try {
            final date = DateTime.parse(parts.sublist(1).join('_'));
            allDates.add(date);
          } catch (_) {}
        }
      }
    }

    allDates.sort((a, b) => b.compareTo(a)); // Sort descending

    // Calculate streaks (with grace period)
    for (int i = 0; i < 366; i++) {
      final date = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      final isCompleted = allDates.any(
        (d) =>
            d.year == date.year && d.month == date.month && d.day == date.day,
      );

      if (isCompleted) {
        tempStreak++;
      } else if (i > 0 && gracePeriodUsed == 0 && tempStreak > 0) {
        // Grace period: allow 1 missed day
        gracePeriodUsed++;
      } else if (tempStreak > 0) {
        if (i == 1) {
          // Current streak
          currentStreak = tempStreak;
        }
        longestStreak = math.max(longestStreak, tempStreak);
        tempStreak = 0;
        gracePeriodUsed = 0;
      }
    }

    longestStreak = math.max(longestStreak, tempStreak);
    if (currentStreak == 0 && tempStreak > 0 && tempStreak == 1) {
      currentStreak = tempStreak;
    }

    return StreakData(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      gracePeriodAvailable: gracePeriodUsed == 0,
      lastCompletedDate: allDates.isNotEmpty ? allDates.first : null,
    );
  }

  // ─── Consistency Rate ────────────────────────────────────────────────

  /// Calculate consistency rate (completed / target days)
  double getConsistencyRate(String habitId, int targetFrequencyPerWeek) {
    final meta = HiveService.readAppMeta() ?? {};
    final logs = _readLogs(meta);

    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    int completions = 0;
    for (final logKey in logs.keys) {
      if (logKey.startsWith('$habitId ')) {
        final parts = logKey.split('_');
        if (parts.length >= 2) {
          try {
            final date = DateTime.parse(parts.sublist(1).join('_'));
            if (date.isAfter(thirtyDaysAgo) && date.isBefore(now)) {
              completions++;
            }
          } catch (_) {}
        }
      }
    }

    final targetCompletions = (targetFrequencyPerWeek * 30) ~/ 7;
    if (targetCompletions == 0) return 0;

    return (completions / targetCompletions).clamp(0, 1);
  }

  /// Get consistency summary for last N days
  ConsistencySummary getConsistencySummary(
    String habitId,
    int targetFrequencyPerWeek, {
    int days = 30,
  }) {
    final meta = HiveService.readAppMeta() ?? {};
    final logs = _readLogs(meta);

    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: days));

    int completions = 0;
    final completedDates = <DateTime>[];

    for (final logKey in logs.keys) {
      if (logKey.startsWith('$habitId ')) {
        final parts = logKey.split('_');
        if (parts.length >= 2) {
          try {
            final date = DateTime.parse(parts.sublist(1).join('_'));
            if (date.isAfter(cutoff) && date.isBefore(now)) {
              completions++;
              completedDates.add(date);
            }
          } catch (_) {}
        }
      }
    }

    final targetCompletions = (targetFrequencyPerWeek * days) ~/ 7;
    final rate = targetCompletions > 0
        ? (completions / targetCompletions).toDouble().clamp(0.0, 1.0)
        : 0.0;

    return ConsistencySummary(
      completions: completions,
      targetCompletions: targetCompletions,
      consistencyRate: rate,
      completedDates: completedDates,
      periodDays: days,
    );
  }

  // ─── Habit Stacking ────────────────────────────────────────────────

  /// Create a habit stack (chain habits together)
  Future<void> createHabitStack({
    required String parentHabitId,
    required String childHabitId,
  }) async {
    final meta = HiveService.readAppMeta() ?? {};
    final stacks = _readStacks(meta);

    final stackKey = '${parentHabitId}_$childHabitId';
    stacks[stackKey] = {
      'parentHabitId': parentHabitId,
      'childHabitId': childHabitId,
      'createdAt': DateTime.now().toIso8601String(),
    };

    await HiveService.writeAppMeta({...meta, 'habitStacks': stacks});
  }

  /// Get child habits in stack
  List<String> getChildHabits(String parentHabitId) {
    final meta = HiveService.readAppMeta() ?? {};
    final stacks = _readStacks(meta);

    final children = <String>[];
    for (final data in stacks.values) {
      if (data['parentHabitId'] == parentHabitId) {
        children.add(data['childHabitId']);
      }
    }

    return children;
  }

  /// Get parent habit in stack
  String? getParentHabit(String childHabitId) {
    final meta = HiveService.readAppMeta() ?? {};
    final stacks = _readStacks(meta);

    for (final data in stacks.values) {
      if (data['childHabitId'] == childHabitId) {
        return data['parentHabitId'];
      }
    }

    return null;
  }

  // ─── Automaticity Curve ────────────────────────────────────────────

  /// Get automaticity curve data for visualization
  /// Returns progress towards 66-day (or target) automaticity
  AutomaticityCurve getAutomaticityCurve(
    String habitId,
    HabitDifficulty difficulty,
  ) {
    final target = getTargetAutomaticityDays(difficulty);
    final streak = getStreakData(habitId);

    // Calculate phase
    final daysIntoHabit = streak.currentStreak;
    final phase = _calculatePhase(daysIntoHabit, target);

    // Calculate theoretical curve (S-curve)
    final curveData = <double>[];
    for (int day = 0; day <= target; day++) {
      // Logistic curve for automaticity formation
      final x = (day / target) * 6 - 3;
      final value = 1.0 / (1.0 + math.exp(-x));
      curveData.add(value);
    }

    return AutomaticityCurve(
      targetDays: target,
      currentDay: daysIntoHabit,
      phase: phase,
      progress: (daysIntoHabit / target).clamp(0, 1),
      theoreticalCurve: curveData,
      isAutomatic: daysIntoHabit >= target,
    );
  }

  /// Determine which phase of habit formation
  String _calculatePhase(int dayNumber, int targetDays) {
    final percent = dayNumber / targetDays;

    if (percent < 0.2) return 'Initiation'; // First 20%
    if (percent < 0.5) return 'Learning'; // 20-50%
    if (percent < 0.8) return 'Consolidation'; // 50-80%
    return 'Automaticity'; // 80%+
  }

  /// Translate phase names to Turkish
  static String translatePhaseTr(String phase) {
    return switch (phase) {
      'Initiation' => 'Başlangıç',
      'Learning' => 'Öğrenme',
      'Consolidation' => 'Pekiştirme',
      'Automaticity' => 'Otomatikleşme',
      _ => phase,
    };
  }

  // ─── Recommendations ────────────────────────────────────────────────

  /// Get personalized recommendations
  List<String> getRecommendationsTr(
    String habitId,
    HabitDifficulty difficulty,
  ) {
    final curve = getAutomaticityCurve(habitId, difficulty);
    final target = getTargetAutomaticityDays(difficulty);

    final recommendations = <String>[];

    if (curve.currentDay < 7) {
      recommendations.add('Çok iyi başladınız! İlk hafta en kritik.');
      recommendations.add('Küçük adımlar ile başlayın (Tiny Habits).');
    } else if (curve.currentDay < target * 0.3) {
      recommendations.add(
        'Motivasyonunuzu koruyun. Bu bölüm öğrenme aşamasıdır.',
      );
      recommendations.add('Başarılarınızı kutlamaya devam edin.');
    } else if (curve.currentDay < target * 0.6) {
      recommendations.add('Harika ilerleme! Alışkanlık pekişmeye başladı.');
      recommendations.add(
        'Davranışı kademeli olarak zorluklandırmayı düşünün.',
      );
    } else if (curve.currentDay < target) {
      recommendations.add(
        'Neredeyse orada! ${target - curve.currentDay} gün kaldı.',
      );
      recommendations.add('Konsistansı devam ettirin.');
    } else {
      recommendations.add('Tebrikler! Alışkanlık otomatikleşti.');
      recommendations.add('Bu rutini diğer hedeflere bağlamayı düşünün.');
    }

    return recommendations;
  }

  /// Milestone messages
  static Map<int, String> milestonesTr = {
    1: '🎯 İlk gün! En önemlisi başlamak.',
    7: '🔥 Bir hafta! Harika başlangıç.',
    21: '💪 Üç hafta! Alışkanlık şekilleniyor.',
    42: '⭐ Altı hafta! Çoğu insan burada bırakır, siz yapıyorsunuz!',
    66: '🚀 66 gün! Alışkanlık otomatikleşti!',
    100: '👑 100 gün! İnanılmaz katılım!',
  };

  // ─── Helper Methods ────────────────────────────────────────────────

  String _getDateKey(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).toIso8601String().split('T')[0];
  }

  Map<String, Map<String, dynamic>> _readLogs(Map<String, dynamic> meta) {
    try {
      final raw = meta['habitLogs'] as Map<dynamic, dynamic>? ?? {};
      return raw.map(
        (k, v) => MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)),
      );
    } catch (_) {
      return {};
    }
  }

  Map<String, Map<String, dynamic>> _readStacks(Map<String, dynamic> meta) {
    try {
      final raw = meta['habitStacks'] as Map<dynamic, dynamic>? ?? {};
      return raw.map(
        (k, v) => MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)),
      );
    } catch (_) {
      return {};
    }
  }
}

// ─── Data Models ────────────────────────────────────────────────────────

class TinyHabitsPattern {
  final String anchorBehavior; // "After I pour my coffee"
  final String tinyBehavior; // "I will do 2 push-ups"
  final String celebration; // "I will do a fist pump and say Yes!"
  final DateTime createdAt;

  TinyHabitsPattern({
    required this.anchorBehavior,
    required this.tinyBehavior,
    required this.celebration,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String getFullPattern() {
    return 'After I $anchorBehavior, I will $tinyBehavior, and I will celebrate with $celebration.';
  }

  Map<String, dynamic> toMap() => {
    'anchorBehavior': anchorBehavior,
    'tinyBehavior': tinyBehavior,
    'celebration': celebration,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TinyHabitsPattern.fromMap(Map<String, dynamic> map) =>
      TinyHabitsPattern(
        anchorBehavior: map['anchorBehavior'] as String? ?? '',
        tinyBehavior: map['tinyBehavior'] as String? ?? '',
        celebration: map['celebration'] as String? ?? '',
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'] as String)
            : DateTime.now(),
      );
}

class StreakData {
  final int currentStreak;
  final int longestStreak;
  final bool gracePeriodAvailable;
  final DateTime? lastCompletedDate;

  StreakData({
    required this.currentStreak,
    required this.longestStreak,
    required this.gracePeriodAvailable,
    this.lastCompletedDate,
  });
}

class ConsistencySummary {
  final int completions;
  final int targetCompletions;
  final double consistencyRate; // 0-1
  final List<DateTime> completedDates;
  final int periodDays;

  ConsistencySummary({
    required this.completions,
    required this.targetCompletions,
    required this.consistencyRate,
    required this.completedDates,
    required this.periodDays,
  });

  String getConsistencyRateTr() {
    final percent = (consistencyRate * 100).toStringAsFixed(0);
    if (consistencyRate >= 0.9) return '$percent% - Mükemmel!';
    if (consistencyRate >= 0.7) return '$percent% - Harika!';
    if (consistencyRate >= 0.5) return '$percent% - İyi!';
    if (consistencyRate >= 0.3) return '$percent% - Geliştirim alanı';
    return '$percent% - Yeniden başla';
  }
}

class AutomaticityCurve {
  final int targetDays;
  final int currentDay;
  final String phase;
  final double progress; // 0-1
  final List<double> theoreticalCurve; // S-curve values
  final bool isAutomatic;

  AutomaticityCurve({
    required this.targetDays,
    required this.currentDay,
    required this.phase,
    required this.progress,
    required this.theoreticalCurve,
    required this.isAutomatic,
  });

  int get remainingDays => math.max(0, targetDays - currentDay);
}
