import 'package:flutter/foundation.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Offline-first repository for habits and habit logs using Hive.
class HabitRepository {
  final _lifetime = PrivateDataLifetime();
  static const String habitsBoxName = OwnedRecordStores.habitsBox;
  static const String logsBoxName = OwnedRecordStores.habitLogsBox;

  /// The records of the account this repository was made for.
  final OwnedView<Map> _habitsView;
  final OwnedView<Map> _logsView;

  HabitRepository._(String scope)
    : _habitsView = OwnedRecordStores.habits.view(scope),
      _logsView = OwnedRecordStores.habitLogs.view(scope);

  HabitRepository() : this._(ScopeService.currentScope());

  Future<void> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<void> _ensureBoxOpen() async {
    for (final box in [_habitsView, _logsView]) {
      _lifetime.checkCurrent();
      await box.open();
    }
  }

  bool get isReady =>
      _lifetime.isCurrent && _habitsView.isOpen && _logsView.isOpen;

  OwnedView<Map> get _habits {
    _lifetime.checkCurrent();
    return _habitsView;
  }

  OwnedView<Map> get _logs {
    _lifetime.checkCurrent();
    return _logsView;
  }

  // ── HABITS CRUD ──────────────────────────────────────────────

  Future<List<Habit>> getHabits() => _lifetime.run(() async {
    await _ensureBoxOpen();
    final results = <Habit>[];
    for (final raw in _habits.values) {
      try {
        results.add(Habit.fromJson(Map<String, dynamic>.from(raw)));
      } catch (_) {
        debugPrint('HabitRepo: Skipped corrupt habit');
      }
    }
    results.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return results;
  });

  Future<Habit> addHabit(Habit habit) => _lifetime.run(() async {
    await _ensureBoxOpen();
    await _habits.put(habit.id, habit.toJson());
    debugPrint('HabitRepo: Added habit');
    return habit;
  });

  Future<void> updateHabit(Habit habit) => _lifetime.run(() async {
    await _ensureBoxOpen();
    await _habits.put(habit.id, habit.toJson());
  });

  Future<void> deleteHabit(String id) => _lifetime.run(() async {
    await _ensureBoxOpen();
    // Its logs first: cut short, the habit still stands and is deleted again.
    final keysToDelete = _logs.keys
        .where((k) => k.toString().startsWith('${id}_'))
        .toList();
    for (final key in keysToDelete) {
      await _logs.delete(key);
    }
    await _habits.delete(id);
    debugPrint('HabitRepo: Deleted habit and its logs');
  });

  // ── HABIT LOGS ───────────────────────────────────────────────

  Future<void> toggleHabit(String habitId, DateTime date) =>
      _lifetime.run(() async {
        await _ensureBoxOpen();
        final log = HabitLog(habitId: habitId, date: date);
        final existing = _logs.get(log.storageKey);
        if (existing != null) {
          // Already logged today -> remove (un-toggle)
          await _logs.delete(log.storageKey);
          debugPrint('HabitRepo: Untoggled habit');
        } else {
          // Not logged -> add
          await _logs.put(log.storageKey, log.toJson());
          debugPrint('HabitRepo: Toggled habit');
        }
      });

  bool isHabitDone(String habitId, DateTime date) {
    if (!isReady) return false;
    final key =
        '${habitId}_${DateTime(date.year, date.month, date.day).toIso8601String().split('T').first}';
    return _logs.containsKey(key);
  }

  List<HabitLog> getLogsForHabit(String habitId) {
    if (!isReady) return [];
    final results = <HabitLog>[];
    for (final key in _logs.keys) {
      if (!key.toString().startsWith('${habitId}_')) continue;
      final raw = _logs.get(key);
      if (raw == null) continue;
      try {
        results.add(HabitLog.fromJson(Map<String, dynamic>.from(raw)));
      } catch (_) {
        debugPrint('HabitRepo: Skipped corrupt log');
      }
    }
    results.sort((a, b) => a.date.compareTo(b.date));
    return results;
  }

  List<HabitLog> getLogsForDate(DateTime date) {
    if (!isReady) return [];
    final bucket = DateTime(date.year, date.month, date.day);
    final dateSuffix = bucket.toIso8601String().split('T').first;
    final results = <HabitLog>[];
    for (final key in _logs.keys) {
      if (!key.toString().endsWith(dateSuffix)) continue;
      final raw = _logs.get(key);
      if (raw == null) continue;
      try {
        results.add(HabitLog.fromJson(Map<String, dynamic>.from(raw)));
      } catch (_) {
        debugPrint('HabitRepo: Skipped corrupt log');
      }
    }
    return results;
  }

  // ── STATS ────────────────────────────────────────────────────

  /// [isPaused] (LIFE-128): seri duraklatma yoklaması; null = duraklatma yok
  /// (eski davranış). [now]: test için enjekte edilebilir saat.
  HabitStats getStats(
    Habit habit, {
    bool Function(DateTime day)? isPaused,
    DateTime? now,
  }) {
    final logs = getLogsForHabit(habit.id);
    if (logs.isEmpty) return HabitStats(habit: habit);

    final clock = now ?? DateTime.now();
    final today = DateTime(clock.year, clock.month, clock.day);

    // YENİ-67: güncel ve en uzun seri ana ekranla AYNI D5 motorundan gelir
    // (yumuşak boşluk + duraklatma + bugün beklemede); girdi farklıdır:
    // yalnız bu alışkanlığın logları, dayStatuses boş (dinlenme/hasta beyanı
    // alışkanlıkta yok). Yaşam kartı serisi başka kayıtları okur.
    final earliest = logs
        .map((l) => DateTime(l.date.year, l.date.month, l.date.day))
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final spanDays =
        DateTime.utc(today.year, today.month, today.day)
            .difference(
              DateTime.utc(earliest.year, earliest.month, earliest.day),
            )
            .inDays +
        1;
    final streak = StreakService.calculateStreak(
      activities: [
        for (final l in logs)
          DayActivity(dateKey: dateKeyFromDate(l.date), hasActivity: true),
      ],
      dayStatuses: const {},
      currentStatus: UserStatus.active,
      now: clock,
      softGap: true,
      isPaused: isPaused,
      maxDaysBack: spanDays < 1 ? 1 : spanDays,
    );
    // Güncel ve en uzun seri AYNI sonuçtan (motorda longest >= current).
    final currentStreak = streak.currentStreak;
    final longestStreak = streak.longestStreak;

    // Completion rate (last 30 days)
    final thirtyDaysAgo = today.subtract(const Duration(days: 30));
    final recentLogs = logs.where((l) => l.date.isAfter(thirtyDaysAgo)).length;
    final completionRate = (recentLogs / 30.0).clamp(0.0, 1.0);

    // ── v2 esnek hedef (araştırma turu 2026-07-29) ────────────────────
    //
    // Terk nedeni #1: bir gün kaçınca streak sıfırlanıyor, utanç sarmalı,
    // takip tamamen bırakılıyor. `flexible` alışkanlıklarda ölçü GÜN değil
    // HAFTA: hedef tutulan ardışık hafta sayısı sayılır, tek gün kaçırmak
    // hiçbir şeyi sıfırlamaz.
    //
    // Gün aritmetiği takvim tabanlı (DST dersi: L-062/L-085) —
    // `Duration(days: n)` DST sınırında günü kaydırıyor.
    final weekStart = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - DateTime.monday),
    );
    int completionsInWeek(DateTime start) {
      final end = DateTime(start.year, start.month, start.day + 7);
      final days = <String>{};
      for (final l in logs) {
        final d = DateTime(l.date.year, l.date.month, l.date.day);
        if (!d.isBefore(start) && d.isBefore(end)) {
          days.add(d.toIso8601String().split('T').first);
        }
      }
      return days.length; // aynı güne birden çok log = 1 gün
    }

    final weekCompletions = completionsInWeek(weekStart);

    // Haftalık seri: BU hafta henüz bitmediği için hedefi tutmuş olması
    // seriyi uzatır, tutmamış olması BOZMAZ (hafta sürüyor) — ceza ancak
    // hafta kapandığında işler.
    int weeklyStreak = 0;
    if (habit.frequency == HabitFrequency.flexible) {
      final target = habit.weeklyTarget.clamp(1, 7);
      // LIFE-128: içinde duraklatılmış gün olan hafta NÖTR (sayılmaz, kırmaz).
      bool weekPaused(DateTime start) {
        if (isPaused == null) return false;
        for (var i = 0; i < 7; i++) {
          if (isPaused(DateTime(start.year, start.month, start.day + i))) {
            return true;
          }
        }
        return false;
      }

      if (!weekPaused(weekStart) && weekCompletions >= target) weeklyStreak++;
      var cursor = DateTime(weekStart.year, weekStart.month, weekStart.day - 7);
      // Alışkanlığın oluşturulmasından öncesine bakma.
      final createdDay = DateTime(
        habit.createdAt.year,
        habit.createdAt.month,
        habit.createdAt.day,
      );
      while (!cursor.isBefore(createdDay)) {
        if (weekPaused(cursor)) {
          cursor = DateTime(cursor.year, cursor.month, cursor.day - 7);
        } else if (completionsInWeek(cursor) >= target) {
          weeklyStreak++;
          cursor = DateTime(cursor.year, cursor.month, cursor.day - 7);
        } else {
          break;
        }
      }
    }

    return HabitStats(
      habit: habit,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      completionRate: completionRate,
      totalCompletions: logs.length,
      weekCompletions: weekCompletions,
      weeklyStreak: weeklyStreak,
    );
  }
}
