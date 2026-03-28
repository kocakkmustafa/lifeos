import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/streak_service.dart';

// ─── MODULE STREAK PROVIDERS ─────────────────────────────────────────────────

/// Overall streak across all modules (health, education, finance, journal).
final overallStreakProvider = Provider<StreakResult>((ref) {
  // Re-compute when data changes
  ref.watch(appRefreshProvider);
  try {
    return StreakService.computeOverallStreak();
  } catch (_) {
    return StreakResult.empty();
  }
});

/// Health module streak.
final healthStreakProvider = Provider<StreakResult>((ref) {
  ref.watch(appRefreshProvider);
  try {
    return StreakService.computeModuleStreak(module: 'health');
  } catch (_) {
    return StreakResult.empty();
  }
});

/// Education module streak.
final educationStreakProvider = Provider<StreakResult>((ref) {
  ref.watch(appRefreshProvider);
  try {
    return StreakService.computeModuleStreak(module: 'education');
  } catch (_) {
    return StreakResult.empty();
  }
});

/// Finance module streak.
final financeStreakProvider = Provider<StreakResult>((ref) {
  ref.watch(appRefreshProvider);
  try {
    return StreakService.computeModuleStreak(module: 'finance');
  } catch (_) {
    return StreakResult.empty();
  }
});

/// Journal module streak.
final journalStreakProvider = Provider<StreakResult>((ref) {
  ref.watch(appRefreshProvider);
  try {
    return StreakService.computeModuleStreak(module: 'journal');
  } catch (_) {
    return StreakResult.empty();
  }
});

// ─── ALL MODULE STREAKS ──────────────────────────────────────────────────────

/// All module streaks in a single map for convenience.
final allModuleStreaksProvider = Provider<Map<String, StreakResult>>((ref) {
  return {
    'overall': ref.watch(overallStreakProvider),
    'health': ref.watch(healthStreakProvider),
    'education': ref.watch(educationStreakProvider),
    'finance': ref.watch(financeStreakProvider),
    'journal': ref.watch(journalStreakProvider),
  };
});

// ─── USER STATUS ACTIONS ─────────────────────────────────────────────────────

/// Notifier for managing today's user status (rest/sick/injured).
final userStatusNotifierProvider =
    StateNotifierProvider<UserStatusNotifier, UserStatus>((ref) {
  return UserStatusNotifier(ref);
});

class UserStatusNotifier extends StateNotifier<UserStatus> {
  final Ref _ref;

  UserStatusNotifier(this._ref) : super(UserStatus.active) {
    _loadCurrentStatus();
  }

  void _loadCurrentStatus() {
    try {
      final raw = StreakService.computeOverallStreak().status;
      state = raw;
    } catch (_) {
      state = UserStatus.active;
    }
  }

  Future<void> markStatus(UserStatus status) async {
    await StreakService.markTodayStatus(status);
    state = status;
    _ref.invalidate(overallStreakProvider);
    _ref.invalidate(healthStreakProvider);
    _ref.invalidate(educationStreakProvider);
    _ref.invalidate(financeStreakProvider);
    _ref.invalidate(journalStreakProvider);
  }

  Future<void> clearStatus() async {
    await StreakService.clearTodayStatus();
    state = UserStatus.active;
    _ref.invalidate(overallStreakProvider);
    _ref.invalidate(healthStreakProvider);
    _ref.invalidate(educationStreakProvider);
    _ref.invalidate(financeStreakProvider);
    _ref.invalidate(journalStreakProvider);
  }
}
