import 'dart:convert';

import 'package:lifeos/domain/compute/streak_engine.dart';

/// Pure compute functions for routine streaks and scheduling.
/// No DB access — takes data in, returns results out.
class RoutineComputeService {
  const RoutineComputeService();

  /// Streak hesaplarında geriye bakılan en fazla takvim günü.
  static const int _lookbackDays = 730;

  /// Whether a routine is scheduled for the given date.
  ///
  /// - `frequencyType`: `daily` | `weekly_specific_days`
  /// - `specificDaysJson`: JSON-encoded list of ISO weekday ints [1=Mon..7=Sun]
  bool isScheduledForDate({
    required String frequencyType,
    required String specificDaysJson,
    required DateTime date,
  }) {
    if (frequencyType == 'daily') return true;

    // weekly_specific_days
    try {
      final days = (jsonDecode(specificDaysJson) as List)
          .map((e) => e as int)
          .toList();
      return days.contains(date.weekday);
    } catch (_) {
      return true; // fallback: treat as daily
    }
  }

  /// Rutin streak sonucu — TEK doğruluk kaynağı (v2 L2.1).
  ///
  /// ESKİ hata: hesap LOG SATIRLARI üzerinde yürüyordu; satırı olmayan gün
  /// görünmezdi. `completed:false` satırı hiçbir yerde yazılmadığından
  /// `flexible` toplam-tamamlama sayacına dejenere oluyordu, `strict` ise
  /// boşlukta hiç kırılmıyordu — Today'deki "🔥 N day streak" gerçek seri
  /// değildi.
  ///
  /// YENİ model: streak, PROGRAMLI-GÜN ekseninde hesaplanır ve paylaşılan
  /// grace-motoruna (domain/compute/streak_engine) delege edilir:
  /// - `strict`   → graceDays 0
  /// - `flexible` → graceDays 1 (tek kaçırılan programlı gün köprülenir;
  ///   `freezeActive` köprünün şu an kullanıldığını söyler)
  /// Haftalık rutinlerde program-dışı günler eksen dışıdır (boşluk sayılmaz);
  /// program-dışı güne denk gelen tamamlama seriyi uzatmaz ama bozmaz da.
  /// Bugün henüz işaretlenmemişse dünkü seri KIRILMAZ (bekleyen gün kuralı).
  StreakResult computeRoutineStreak({
    required List<Map<String, dynamic>> logs,
    required String streakType,
    required String frequencyType,
    required String specificDaysJson,
    DateTime? today,
    bool Function(DateTime day)? isPaused,
  }) {
    // 1) Tamamlanan gerçek günler.
    final completedDays = <int>{};
    for (final log in logs) {
      if (log['completed'] as bool? ?? false) {
        final d = DateTime.tryParse(log['date'] as String? ?? '');
        if (d != null) completedDays.add(_dayKey(d));
      }
    }
    if (completedDays.isEmpty) {
      return const StreakResult(current: 0, longest: 0, freezeActive: false);
    }

    // Bilinçli atlanan günler (L2.2): eksen DIŞI — ne boşluk ne işaret.
    // Aynı güne hem skip hem completion varsa completion kazanır.
    final skippedDays = <int>{};
    for (final log in logs) {
      if ((log['skipped'] as bool? ?? false) &&
          !(log['completed'] as bool? ?? false)) {
        final d = DateTime.tryParse(log['date'] as String? ?? '');
        if (d != null) skippedDays.add(_dayKey(d));
      }
    }
    skippedDays.removeAll(completedDays);

    final now = today ?? DateTime.now();
    final anchor = DateTime(now.year, now.month, now.day);

    // 2) Program takvimini bir kez çöz (döngüde JSON decode etme).
    Set<int>? weekdays; // null = daily (her gün programlı)
    if (frequencyType != 'daily') {
      try {
        weekdays = (jsonDecode(specificDaysJson) as List)
            .map((e) => e as int)
            .toSet();
      } catch (_) {
        weekdays = null; // bozuk veri → daily varsay (mevcut davranışla uyumlu)
      }
      if (weekdays != null && weekdays.isEmpty) weekdays = null;
    }

    // 3) Programlı-gün eksenine sıkıştır: bugünden geriye programlı günleri
    //    0,1,2… diye indeksle; tamamlanmış olanları sentetik ardışık tarihlere
    //    işaretle. Böylece haftalık rutinlerin program-dışı günleri motor için
    //    "boşluk" görünmez.
    final base = DateTime.utc(2000, 1, 1);
    final marked = <DateTime>{};
    DateTime? axisAnchor;
    var idx = 0;
    var pausedBeforeAnchor = false;
    for (var i = 0; i < _lookbackDays; i++) {
      final day = anchor.subtract(Duration(days: i));
      if (weekdays != null && !weekdays.contains(day.weekday)) continue;
      if (skippedDays.contains(_dayKey(day))) continue; // bilinçli atlama
      // Duraklatılmış gün (LIFE-128): nötr, eksen dışı; etkinliği de sayılmaz.
      if (isPaused != null && isPaused(day)) {
        if (axisAnchor == null) pausedBeforeAnchor = true;
        continue;
      }
      // Bekleyen-gün hoşgörüsü yalnız GERÇEK bugün içindir: bugün (ya da çıpa
      // ile bugün arasındaki günler) duraklatılmışsa eksene işaretsiz sanal
      // bir çıpa yuvası konur; ilk duraklatılmamış gün normal değerlendirilir.
      if (axisAnchor == null && pausedBeforeAnchor) {
        axisAnchor = base.add(Duration(days: _lookbackDays - idx));
        idx++;
      }
      final synthetic = base.add(Duration(days: _lookbackDays - idx));
      axisAnchor ??= synthetic; // en yakın programlı gün = eksen "bugün"ü
      if (completedDays.contains(_dayKey(day))) marked.add(synthetic);
      idx++;
    }
    if (axisAnchor == null || marked.isEmpty) {
      return const StreakResult(current: 0, longest: 0, freezeActive: false);
    }

    return computeStreak(
      marked,
      today: axisAnchor,
      graceDays: streakType == 'flexible' ? 1 : 0,
    );
  }

  /// Calculate current streak from a list of log entries.
  ///
  /// - `logs`: `{ 'date': 'YYYY-MM-DD', 'completed': bool }` map listesi.
  /// - `streakType`: `strict` | `flexible` — bkz. [computeRoutineStreak].
  int getCurrentStreak({
    required List<Map<String, dynamic>> logs,
    required String streakType,
    required String frequencyType,
    required String specificDaysJson,
    DateTime? today,
    bool Function(DateTime day)? isPaused,
  }) => computeRoutineStreak(
    logs: logs,
    streakType: streakType,
    frequencyType: frequencyType,
    specificDaysJson: specificDaysJson,
    today: today,
    isPaused: isPaused,
  ).current;

  /// Calculate the longest streak ever from logs.
  int getLongestStreak({
    required List<Map<String, dynamic>> logs,
    required String streakType,
    required String frequencyType,
    required String specificDaysJson,
    DateTime? today,
    bool Function(DateTime day)? isPaused,
  }) => computeRoutineStreak(
    logs: logs,
    streakType: streakType,
    frequencyType: frequencyType,
    specificDaysJson: specificDaysJson,
    today: today,
    isPaused: isPaused,
  ).longest;

  /// Yerel takvim gününü gün-anahtarına çevirir (saat/DST etkisiz).
  static int _dayKey(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// Whether a day is aligned.
  ///
  /// Rule: day_aligned = true if:
  ///   - daily alignment score >= 70  OR
  ///   - all critical routines completed
  bool isDayAligned({
    required double alignmentScore,
    required int criticalTotal,
    required int criticalCompleted,
  }) {
    if (alignmentScore >= 70) return true;
    if (criticalTotal > 0 && criticalCompleted >= criticalTotal) return true;
    return false;
  }

  /// Calculate discipline index: avg routine adherence (0–10 scale).
  ///
  /// `totalScheduled`: number of routines scheduled in period
  /// `totalCompleted`: number completed in period
  double disciplineIndex({
    required int totalScheduled,
    required int totalCompleted,
  }) {
    if (totalScheduled == 0) return 10.0;
    return (totalCompleted / totalScheduled * 10).clamp(0.0, 10.0);
  }
}
