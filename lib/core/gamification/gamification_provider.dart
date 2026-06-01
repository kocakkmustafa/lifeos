import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'package:lifeos/core/gamification/gamification_models.dart';
import 'package:lifeos/core/gamification/gamification_service.dart';

// ── Hive Box ────────────────────────────────────────────────────────────────

const _boxName = 'gamification';

Future<Box<String>> _openBox() async {
  if (Hive.isBoxOpen(_boxName)) {
    return Hive.box<String>(_boxName);
  }
  return Hive.openBox<String>(_boxName);
}

// ── State ───────────────────────────────────────────────────────────────────

class GamificationState {
  final GamificationProfile profile;

  /// The most recent XP event — used by the toast overlay to show "+X XP".
  final XpEvent? lastXpEvent;

  /// Activity counters persisted alongside the profile.
  final Map<String, int> counters;

  const GamificationState({
    required this.profile,
    this.lastXpEvent,
    this.counters = const {},
  });

  GamificationState copyWith({
    GamificationProfile? profile,
    XpEvent? lastXpEvent,
    Map<String, int>? counters,
  }) =>
      GamificationState(
        profile: profile ?? this.profile,
        lastXpEvent: lastXpEvent ?? this.lastXpEvent,
        counters: counters ?? this.counters,
      );

  static const GamificationState initial = GamificationState(
    profile: GamificationProfile.empty,
  );
}

// ── Provider ────────────────────────────────────────────────────────────────

final gamificationProvider =
    StateNotifierProvider<GamificationNotifier, GamificationState>((ref) {
  return GamificationNotifier();
});

class GamificationNotifier extends StateNotifier<GamificationState> {
  GamificationNotifier() : super(GamificationState.initial) {
    _load();
  }

  final _service = const GamificationService();

  // ── Public API ────────────────────────────────────────────────────────

  /// Award XP for a given action.
  ///
  /// Returns the amount of XP awarded (0 if action is unknown).
  Future<int> addXp(String action, {String? description}) async {
    final amount = _service.xpForAction(action);
    if (amount == 0) return 0;

    final event = XpEvent(
      action: action,
      xpAmount: amount,
      description: description ?? action,
      timestamp: DateTime.now(),
    );

    // Update counters
    final counters = Map<String, int>.from(state.counters);
    counters[action] = (counters[action] ?? 0) + 1;

    final newTotalXp = state.profile.totalXp + amount;
    final newLevel = _service.computeLevel(newTotalXp);
    final xpNeeded = _service.xpToNextLevel(newTotalXp);

    // Keep last 50 events
    final events = [event, ...state.profile.recentEvents].take(50).toList();

    final updatedProfile = state.profile.copyWith(
      totalXp: newTotalXp,
      level: newLevel,
      xpToNextLevel: xpNeeded,
      recentEvents: events,
    );

    // Check for new badges
    final newBadges = _service.checkBadges(
      earnedBadgeIds: updatedProfile.badges.map((b) => b.id).toSet(),
      totalActivities: _totalActivities(counters),
      focusSessions: counters['focus_session'] ?? 0,
      workouts: counters['workout'] ?? 0,
      mealLogs: counters['meal_log'] ?? 0,
      journalEntries: counters['journal_entry'] ?? 0,
      currentStreak: updatedProfile.currentStreak,
      longestStreak: updatedProfile.longestStreak,
      financeDays: counters['finance_daily'] ?? 0,
      level: newLevel,
    );

    // Award badge XP
    var badgeXpBonus = 0;
    for (final badge in newBadges) {
      badgeXpBonus += badge.xpReward;
    }

    final finalTotalXp = newTotalXp + badgeXpBonus;
    final finalLevel = _service.computeLevel(finalTotalXp);
    final finalXpNeeded = _service.xpToNextLevel(finalTotalXp);

    final finalProfile = updatedProfile.copyWith(
      totalXp: finalTotalXp,
      level: finalLevel,
      xpToNextLevel: finalXpNeeded,
      badges: [...updatedProfile.badges, ...newBadges],
    );

    state = state.copyWith(
      profile: finalProfile,
      lastXpEvent: event,
      counters: counters,
    );

    await _persist();
    return amount + badgeXpBonus;
  }

  /// Record a daily check-in and update streak counters.
  Future<void> recordDailyCheckin() async {
    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final counters = Map<String, int>.from(state.counters);
    final lastCheckinDate = counters['_lastCheckinDate'] ?? 0;

    // Parse last checkin date
    final lastDate = lastCheckinDate > 0
        ? DateTime.fromMillisecondsSinceEpoch(lastCheckinDate)
        : null;

    final todayStart = DateTime(now.year, now.month, now.day);
    final lastStart = lastDate != null
        ? DateTime(lastDate.year, lastDate.month, lastDate.day)
        : null;

    // Already checked in today
    if (lastStart != null && lastStart == todayStart) return;

    int currentStreak = state.profile.currentStreak;
    int longestStreak = state.profile.longestStreak;

    if (lastStart != null &&
        todayStart.difference(lastStart).inDays == 1) {
      // Consecutive day
      currentStreak++;
    } else {
      // Streak broken or first check-in
      currentStreak = 1;
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }

    counters['_lastCheckinDate'] = now.millisecondsSinceEpoch;
    counters['_lastCheckinKey'] = todayKey.hashCode;

    state = state.copyWith(
      profile: state.profile.copyWith(
        currentStreak: currentStreak,
        longestStreak: longestStreak,
      ),
      counters: counters,
    );

    // Award streak bonuses
    if (currentStreak == 7) {
      await addXp('streak_7d', description: '7 gunluk seri!');
    } else if (currentStreak == 30) {
      await addXp('streak_30d', description: '30 gunluk seri!');
    }

    await addXp('daily_checkin', description: 'Gunluk giris');
  }

  /// Clear the last XP event (used by toast to dismiss).
  void clearLastXpEvent() {
    state = GamificationState(
      profile: state.profile,
      lastXpEvent: null,
      counters: state.counters,
    );
  }

  // ── Persistence ─────────────────────────────────────────────────────────

  Future<void> _load() async {
    try {
      final box = await _openBox();
      final profileJson = box.get('profile');
      final countersJson = box.get('counters');

      if (profileJson != null) {
        final profileMap =
            Map<String, dynamic>.from(jsonDecode(profileJson) as Map);
        final profile = GamificationProfile.fromMap(profileMap);

        final counters = countersJson != null
            ? Map<String, int>.from(jsonDecode(countersJson) as Map)
            : <String, int>{};

        state = GamificationState(
          profile: profile,
          counters: counters,
        );
      }
    } catch (e) {
      debugPrint('GamificationNotifier: failed to load state: $e');
    }
  }

  Future<void> _persist() async {
    try {
      final box = await _openBox();
      await box.put('profile', jsonEncode(state.profile.toMap()));
      await box.put('counters', jsonEncode(state.counters));
    } catch (e) {
      debugPrint('GamificationNotifier: failed to persist state: $e');
    }
  }

  int _totalActivities(Map<String, int> counters) {
    const activityKeys = [
      'daily_checkin',
      'focus_session',
      'workout',
      'meal_log',
      'journal_entry',
      'habit_complete',
    ];
    return activityKeys.fold<int>(
        0, (sum, key) => sum + (counters[key] ?? 0));
  }
}
