import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';

// ─── Repository provider (per account) ───────────────────────────

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  ref.watch(ownedRecordsProvider);
  return HabitRepository();
});

/// Test için enjekte edilebilir saat (gece yarısı yenilemesi bunu okur).
final habitClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

/// Test için enjekte edilebilir zamanlayıcı üreticisi (varsayılan `Timer.new`).
final habitMidnightTimerProvider =
    Provider<Timer Function(Duration, void Function())>((ref) {
      return Timer.new;
    });

/// Uygulama ön plana dönünce çağrılacak geri aramayı kaydeder; dönen işlev
/// kaydı kaldırır. iOS arka planda Timer'ı askıya alır, bu yüzden gün
/// değişimi resume'da da denetlenir. Test için enjekte edilebilir; binding
/// yoksa (saf birim testi) kayıt yapılmaz.
final habitResumeHookProvider =
    Provider<void Function() Function(void Function() onResume)>((ref) {
      return (onResume) {
        try {
          final l = AppLifecycleListener(onResume: onResume);
          return l.dispose;
        } catch (_) {
          return () {};
        }
      };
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
    ref.watch(habitRepositoryProvider);
    // Yalnız duraklatma verisi değişince yeniden kur (enabled değişimi sıfırlamaz).
    ref.watch(streakPreferencesProvider.select(_pauseKey));
    // build() invalidate'te yeniden çalışır: eski zamanlayıcı/dinleyici
    // _scheduleMidnightRefresh içinde iptal edilir, ikincisi burada kapanır.
    ref.onDispose(() => _midnightTimer?.cancel());
    final unhook = ref.read(habitResumeHookProvider)(_onResume);
    ref.onDispose(unhook);
    _loadHabits();
    _scheduleMidnightRefresh();
    return const HabitState();
  }

  // Gün dönümü: bir sonraki yerel gece yarısında todayStatus/stats yeniden
  // hesaplanır (uygulama gece yarısını açık geçerse dünün işareti kalmasın).
  Timer? _midnightTimer;

  // Son yüklemenin yerel günü (yyyy-m-d); resume'da bayatlık denetimi için.
  String? _loadedDay;

  DateTime _now() => ref.read(habitClockProvider)();

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  void _onResume() {
    if (!ref.mounted) return;
    // Aynı gün resume'da gereksiz yükleme yok; gün değiştiyse yenile.
    if (_loadedDay != _dayKey(_now())) _loadHabits();
    _scheduleMidnightRefresh();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = _now();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = ref.read(habitMidnightTimerProvider)(
      next.difference(now),
      () {
        if (!ref.mounted) return;
        _loadHabits();
        _scheduleMidnightRefresh();
      },
    );
  }

  Future<void> _loadHabits() async {
    final seq = ++_loadSeq;
    _loadedDay = _dayKey(_now());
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
