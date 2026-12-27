import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';

// ─── Repository provider (per account) ───────────────────────────

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  ref.watch(ownedRecordsProvider);
  return HabitRepository();
});

// The clock, the midnight timer and the resume hook are those of the app's one
// day (`appDayProvider`); the names stay for the tests of the habits.
final habitClockProvider = dayClockProvider;
final habitMidnightTimerProvider = dayMidnightTimerProvider;
final habitResumeHookProvider = dayResumeHookProvider;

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
    ref.watch(habitRepositoryProvider);
    // Yalnız duraklatma verisi değişince yeniden kur (enabled değişimi sıfırlamaz).
    ref.watch(streakPreferencesProvider.select(_pauseKey));
    // Gün dönümü (gece yarısı, ön plana dönüş, saat değişimi): todayStatus ve
    // stats yeniden hesaplanır. Dinleyici kapsayıcıda durur; ekranda kimse
    // alışkanlıklara bakmazken de çalışır.
    final day = ref.container.listen(appDayProvider, (_, _) {
      if (ref.mounted) _loadHabits();
    });
    ref.onDispose(day.close);
    _loadHabits();
    return const HabitState();
  }

  DateTime _now() => ref.read(habitClockProvider)();

  Future<void> _loadHabits() async {
    final seq = ++_loadSeq;
    try {
      final repo = _repo;
      await repo.ensureBoxOpen();
      final habits = await repo.getHabits();
      final now = _now();
      final todayStatus = <String, bool>{};
      final stats = <String, HabitStats>{};

      for (final habit in habits) {
        todayStatus[habit.id] = repo.isHabitDone(habit.id, now);
        stats[habit.id] = repo.getStats(habit, isPaused: _isPaused, now: now);
      }

      if (!ref.mounted || seq != _loadSeq) return;
      state = state.copyWith(
        isLoading: false,
        habits: habits,
        todayStatus: todayStatus,
        stats: stats,
      );
    } catch (e) {
      debugPrint('HabitProvider: Error loading habits');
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
    final now = _now();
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
    newStats[habitId] = _repo.getStats(habit, isPaused: _isPaused, now: now);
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
