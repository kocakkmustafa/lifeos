import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';

// ─── Repository provider (singleton) ────────────────────────────

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository();
});

/// Test için enjekte edilebilir saat (gece yarısı yenilemesi bunu okur).
final habitClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

// ─── State ──────────────────────────────────────────────────────

class HabitState {
  final bool isLoading;
  final List<Habit> habits;
  final Map<String, bool> todayStatus; // habitId -> done today
  final Map<String, HabitStats> stats; // habitId -> stats

  const HabitState({
    this.isLoading = true,
    this.habits = const [],
    this.todayStatus = const {},
    this.stats = const {},
  });

  int get completedToday => todayStatus.values.where((v) => v).length;
  int get totalActive => habits.where((h) => h.isActive).length;

  HabitState copyWith({
    bool? isLoading,
    List<Habit>? habits,
    Map<String, bool>? todayStatus,
    Map<String, HabitStats>? stats,
  }) {
    return HabitState(
      isLoading: isLoading ?? this.isLoading,
      habits: habits ?? this.habits,
      todayStatus: todayStatus ?? this.todayStatus,
      stats: stats ?? this.stats,
    );
  }
}

// ─── Notifier ───────────────────────────────────────────────────

class HabitNotifier extends Notifier<HabitState> {
  // Getter (late final DEĞİL): invalidate build()'i aynı Notifier üzerinde
  // yeniden çalıştırır; late final ikinci atamada LateInitializationError verir.
  HabitRepository get _repo => ref.read(habitRepositoryProvider);

  // Her yükleme yeni sıra no alır; yalnız EN SON başlatılan yükleme state'e
  // yazar (invalidate/addHabit yarışında eski sonuç yenisini ezmez).
  int _loadSeq = 0;

  // Seri duraklatma yoklaması (LIFE-128). Yüklenirken/hatada null → duraklatma
  // yok. Her çağrıda TAZE üretilir (gece yarısından sonra bayat "bugün" olmaz).
  bool Function(DateTime day)? get _isPaused =>
      ref.read(streakPreferencesProvider).value?.pausedPredicate();

  static String? _pauseKey(AsyncValue<StreakPreferences> a) {
    final p = a.value;
    if (p == null) return null;
    return '${p.pausedSince}|${p.pausedRanges.map((r) => '${r.start}-${r.end}').join(',')}';
  }

  @override
  HabitState build() {
    // Yalnız duraklatma verisi değişince yeniden kur (enabled değişimi sıfırlamaz).
    ref.watch(streakPreferencesProvider.select(_pauseKey));
    ref.onDispose(() => _midnightTimer?.cancel());
    _loadHabits();
    _scheduleMidnightRefresh();
    return const HabitState();
  }

  // Gün dönümü: bir sonraki yerel gece yarısında todayStatus/stats yeniden
  // hesaplanır (uygulama gece yarısını açık geçerse dünün işareti kalmasın).
  Timer? _midnightTimer;

  DateTime _now() => ref.read(habitClockProvider)();

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = _now();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(next.difference(now), () {
      if (!ref.mounted) return;
      _loadHabits();
      _scheduleMidnightRefresh();
    });
  }

  Future<void> _loadHabits() async {
    final seq = ++_loadSeq;
    try {
      await _repo.ensureBoxOpen();
      final habits = await _repo.getHabits();
      final now = _now();
      final todayStatus = <String, bool>{};
      final stats = <String, HabitStats>{};

      for (final habit in habits) {
        todayStatus[habit.id] = _repo.isHabitDone(habit.id, now);
        stats[habit.id] = _repo.getStats(habit, isPaused: _isPaused, now: now);
      }

      if (!ref.mounted || seq != _loadSeq) return;
      state = state.copyWith(
        isLoading: false,
        habits: habits,
        todayStatus: todayStatus,
        stats: stats,
      );
    } catch (e) {
      debugPrint('HabitProvider: Error loading habits: $e');
      if (!ref.mounted || seq != _loadSeq) return;
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> addHabit(Habit habit) async {
    await _repo.addHabit(habit);
    if (!ref.mounted) return;
    await _loadHabits();
  }

  Future<void> toggleHabit(String habitId) async {
    final now = DateTime.now();
    await _repo.toggleHabit(habitId, now);
    if (!ref.mounted) return;

    // Optimistic update for today status
    final newStatus = Map<String, bool>.from(state.todayStatus);
    newStatus[habitId] = !(newStatus[habitId] ?? false);

    state = state.copyWith(todayStatus: newStatus);

    // Recalculate stats for this habit
    final habit = state.habits.where((h) => h.id == habitId).firstOrNull;
    if (habit == null) {
      // invalidate sonrası liste henüz yüklenmedi: yeniden yükle.
      await _loadHabits();
      return;
    }
    final newStats = Map<String, HabitStats>.from(state.stats);
    newStats[habitId] = _repo.getStats(habit, isPaused: _isPaused);
    state = state.copyWith(stats: newStats);
  }

  Future<void> deleteHabit(String habitId) async {
    await _repo.deleteHabit(habitId);
    if (!ref.mounted) return;
    await _loadHabits();
  }

  Future<void> refresh() async {
    await _loadHabits();
  }
}

// ─── Provider ───────────────────────────────────────────────────

final habitProvider = NotifierProvider<HabitNotifier, HabitState>(() {
  return HabitNotifier();
});
