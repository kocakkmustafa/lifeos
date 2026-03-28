import 'dart:math' as math;

import 'package:lifeos/core/gamification/gamification_models.dart';

/// Finch-inspired gamification engine.
///
/// Stateless service that computes levels, checks badge eligibility,
/// and defines XP reward rules.  All persistence is handled by the
/// provider layer ([GamificationNotifier]).
class GamificationService {
  const GamificationService();

  // ── XP Reward Rules ─────────────────────────────────────────────────────

  static const Map<String, int> xpRules = {
    'daily_checkin': 10,
    'focus_session': 15,
    'workout': 20,
    'meal_log': 5,
    'journal_entry': 10,
    'habit_complete': 10,
    'streak_7d': 50,
    'streak_30d': 200,
    'milestone_complete': 100,
  };

  /// Returns the XP amount for a given action, or 0 if unknown.
  int xpForAction(String action) => xpRules[action] ?? 0;

  // ── Level Calculation ───────────────────────────────────────────────────

  /// level = floor(sqrt(totalXp / 100)) + 1
  int computeLevel(int totalXp) {
    if (totalXp <= 0) return 1;
    return math.sqrt(totalXp / 100).floor() + 1;
  }

  /// XP required to reach the *next* level from [currentLevel].
  /// Next-level threshold = (currentLevel)^2 * 100.
  int xpToNextLevel(int totalXp) {
    final currentLevel = computeLevel(totalXp);
    final nextLevelThreshold = currentLevel * currentLevel * 100;
    return nextLevelThreshold - totalXp;
  }

  // ── Badge Definitions ───────────────────────────────────────────────────

  static final List<GamificationBadge> badgeDefinitions = [
    // Activity badges
    const GamificationBadge(
      id: 'ilk_adim',
      name: 'Ilk Adim',
      description: 'Ilk aktiviteni tamamla',
      icon: '🌱',
      xpReward: 25,
    ),
    const GamificationBadge(
      id: 'erken_kus',
      name: 'Erken Kus',
      description: '5 gun ust uste sabah check-in yap',
      icon: '🐦',
      xpReward: 50,
    ),
    const GamificationBadge(
      id: 'odak_ustasi',
      name: 'Odak Ustasi',
      description: '10 focus session tamamla',
      icon: '🎯',
      xpReward: 75,
    ),
    const GamificationBadge(
      id: 'bilge',
      name: 'Bilge',
      description: '100 focus session tamamla',
      icon: '🧠',
      xpReward: 200,
    ),

    // Streak badges
    const GamificationBadge(
      id: 'demir_irade',
      name: 'Demir Irade',
      description: '7 gun kesintisiz seri',
      icon: '🔥',
      xpReward: 50,
    ),
    const GamificationBadge(
      id: 'maratoncu',
      name: 'Maratoncu',
      description: '30 gun kesintisiz seri',
      icon: '🏃',
      xpReward: 200,
    ),
    const GamificationBadge(
      id: 'titanium',
      name: 'Titanium',
      description: '100 gun kesintisiz seri',
      icon: '💎',
      xpReward: 500,
    ),

    // Health badges
    const GamificationBadge(
      id: 'saglik_gurusu',
      name: 'Saglik Gurusu',
      description: '30 antrenman kaydet',
      icon: '💪',
      xpReward: 150,
    ),
    const GamificationBadge(
      id: 'beslenme_sihirbazi',
      name: 'Beslenme Sihirbazi',
      description: '50 ogun kaydet',
      icon: '🥗',
      xpReward: 100,
    ),

    // Journal badges
    const GamificationBadge(
      id: 'yazar',
      name: 'Yazar',
      description: '10 gunluk yazisi yaz',
      icon: '✍️',
      xpReward: 75,
    ),
    const GamificationBadge(
      id: 'edebiyatci',
      name: 'Edebiyatci',
      description: '50 gunluk yazisi yaz',
      icon: '📚',
      xpReward: 150,
    ),

    // Finance badges
    const GamificationBadge(
      id: 'butce_takipci',
      name: 'Butce Takipci',
      description: '7 gun ust uste finans kaydi tut',
      icon: '💰',
      xpReward: 50,
    ),
    const GamificationBadge(
      id: 'finans_ustasi',
      name: 'Finans Ustasi',
      description: '30 gun ust uste finans kaydi tut',
      icon: '📊',
      xpReward: 200,
    ),

    // Milestone badges
    const GamificationBadge(
      id: 'seviye_5',
      name: 'Yukselen Yildiz',
      description: 'Seviye 5\'e ulas',
      icon: '⭐',
      xpReward: 100,
    ),
    const GamificationBadge(
      id: 'seviye_10',
      name: 'Efsane',
      description: 'Seviye 10\'a ulas',
      icon: '🌟',
      xpReward: 250,
    ),
  ];

  // ── Badge Checking ──────────────────────────────────────────────────────

  /// Given current profile counters, returns newly earned badges that are
  /// not yet in [earnedBadgeIds].
  List<GamificationBadge> checkBadges({
    required Set<String> earnedBadgeIds,
    required int totalActivities,
    required int focusSessions,
    required int workouts,
    required int mealLogs,
    required int journalEntries,
    required int currentStreak,
    required int longestStreak,
    required int financeDays,
    required int level,
  }) {
    final newBadges = <GamificationBadge>[];

    final checks = <String, bool>{
      'ilk_adim': totalActivities >= 1,
      'erken_kus': currentStreak >= 5,
      'odak_ustasi': focusSessions >= 10,
      'bilge': focusSessions >= 100,
      'demir_irade': longestStreak >= 7,
      'maratoncu': longestStreak >= 30,
      'titanium': longestStreak >= 100,
      'saglik_gurusu': workouts >= 30,
      'beslenme_sihirbazi': mealLogs >= 50,
      'yazar': journalEntries >= 10,
      'edebiyatci': journalEntries >= 50,
      'butce_takipci': financeDays >= 7,
      'finans_ustasi': financeDays >= 30,
      'seviye_5': level >= 5,
      'seviye_10': level >= 10,
    };

    for (final def in badgeDefinitions) {
      if (earnedBadgeIds.contains(def.id)) continue;
      if (checks[def.id] == true) {
        newBadges.add(def.copyWith(earnedAt: DateTime.now()));
      }
    }

    return newBadges;
  }

  // ── Profile Builder ─────────────────────────────────────────────────────

  /// Builds a [GamificationProfile] from raw persisted data.
  GamificationProfile getProfile({
    required int totalXp,
    required int currentStreak,
    required int longestStreak,
    required List<GamificationBadge> badges,
    List<XpEvent> recentEvents = const [],
  }) {
    final level = computeLevel(totalXp);
    final xpNeeded = xpToNextLevel(totalXp);
    return GamificationProfile(
      totalXp: totalXp,
      level: level,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      badges: badges,
      xpToNextLevel: xpNeeded,
      recentEvents: recentEvents,
    );
  }
}
