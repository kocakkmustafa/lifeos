import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';

// ─── Repository provider (singleton) ────────────────────────────

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository();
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
  late final HabitRepository _repo;

  @override
  HabitState build() {
    _repo = ref.read(habitRepositoryProvider);
    _loadHabits();
    return const HabitState();
  }

  Future<void> _loadHabits() async {
    try {
      await _repo.ensureBoxOpen();
      final habits = await _repo.getHabits();
      final now = DateTime.now();
      final todayStatus = <String, bool>{};
      final stats = <String, HabitStats>{};

      for (final habit in habits) {
        todayStatus[habit.id] = _repo.isHabitDone(habit.id, now);
        stats[habit.id] = _repo.getStats(habit);
      }

      state = state.copyWith(
        isLoading: false,
        habits: habits,
        todayStatus: todayStatus,
        stats: stats,
      );
    } catch (e) {
      debugPrint('HabitProvider: Error loading habits: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> addHabit(Habit habit) async {
    await _repo.addHabit(habit);
    await _loadHabits();
  }

  Future<void> toggleHabit(String habitId) async {
    final now = DateTime.now();
    await _repo.toggleHabit(habitId, now);

    // Optimistic update for today status
    final newStatus = Map<String, bool>.from(state.todayStatus);
    newStatus[habitId] = !(newStatus[habitId] ?? false);

    state = state.copyWith(todayStatus: newStatus);

    // Recalculate stats for this habit
    final habit = state.habits.firstWhere((h) => h.id == habitId);
    final newStats = Map<String, HabitStats>.from(state.stats);
    newStats[habitId] = _repo.getStats(habit);
    state = state.copyWith(stats: newStats);
  }

  Future<void> deleteHabit(String habitId) async {
    await _repo.deleteHabit(habitId);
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
