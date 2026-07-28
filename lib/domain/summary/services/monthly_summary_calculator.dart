import 'dart:convert';
import 'package:crypto/crypto.dart';

import 'package:lifeos/domain/summary/entities/weekly_summary.dart';
import 'package:lifeos/domain/summary/entities/monthly_summary.dart';
import 'package:lifeos/domain/core/clock.dart';

/// Pure compute logic for MonthlySummaries.
///
/// Deterministic: `f(List<WeeklySummary>) => MonthlySummary`.
/// Evaluates only from pre-computed weekly summaries, skipping raw logs.
class MonthlySummaryCalculator {
  /// Calculates a deterministic monthly summary from weekly summaries.
  ///
  /// The [month] must be strictly formatted as `YYYY-MM`.
  static MonthlySummary compute({
    required String month,
    required List<WeeklySummary> weeks,
    required Clock clock,
  }) {
    final metrics = <String, dynamic>{};

    // 1. Health Aggregation
    int waterSum = 0;
    double sleepSum = 0.0;
    int activeSum = 0;
    int healthWeeksCount = 0;

    // 2. Study Aggregation
    int studyMinsSum = 0;
    int studySessions = 0;

    // 3. Routine Aggregation
    int routinesCompleted = 0;
    int routinesSkipped = 0;

    // v2 L-069: alışkanlıklar haftalıkta sayılıyor, aylıkta da toplanır.
    int habitsCompleted = 0;

    for (final w in weeks) {
      final m = w.metrics;

      // Ensure week actually had data before adding to averages
      if ((m['health_log_count'] as int? ?? 0) > 0) {
        waterSum += (m['health_water_sum'] as int? ?? 0);
        sleepSum += (m['health_sleep_avg'] as num? ?? 0).toDouble();
        healthWeeksCount++;
      }
      // v2 L-059: `activeSum` tanımlıydı ama HİÇ artırılmıyordu → metrik
      // daima 0. Haftalık hesaplayıcı artık gerçek değeri yazıyor.
      activeSum += (m['health_active_minutes'] as int? ?? 0);

      studyMinsSum += (m['study_minutes_sum'] as int? ?? 0);
      studySessions += (m['study_sessions_sum'] as int? ?? 0);

      routinesCompleted += (m['routines_completed'] as int? ?? 0);
      routinesSkipped += (m['routines_skipped'] as int? ?? 0);
      habitsCompleted += (m['habits_completed'] as int? ?? 0);

    }

    metrics['health_water_sum'] = waterSum;
    metrics['health_sleep_avg'] =
        healthWeeksCount == 0 ? 0.0 : _round2(sleepSum / healthWeeksCount);
    metrics['health_active_sum'] = activeSum;

    metrics['study_minutes_sum'] = studyMinsSum;
    metrics['study_sessions_sum'] = studySessions;

    metrics['routines_completed'] = routinesCompleted;
    metrics['routines_skipped'] = routinesSkipped;
    final totalRoutines = routinesCompleted + routinesSkipped;
    metrics['routines_completion_rate'] =
        totalRoutines == 0 ? 0.0 : _round2(routinesCompleted / totalRoutines);
    metrics['habits_completed'] = habitsCompleted;

    // v2 L-059: `life_mood_avg` KALDIRILDI. Haftalık hesaplayıcı bu anahtarı
    // hiç yazmıyordu (ruh hâli Drift'te değil, Hive'da yaşıyor ve bu katman
    // domain-saf) → metrik her ay 0.0 raporluyordu. Yapısal olarak
    // doldurulamayan bir alanı 0.0 diye yayınlamak uydurma veridir; kaynak
    // katmanı değişirse geri eklenir.

    final hash = _generateHash(weeks);

    return MonthlySummary(
      id: month,
      month: month,
      metrics: metrics,
      sourceWeekHash: hash,
      createdAt: clock.now(),
      updatedAt: clock.now(),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────

  static double _round2(double value) {
    return double.parse(value.toStringAsFixed(2));
  }

  /// Generates a SHA-256 hash from the sequence of weekly summaries.
  static String _generateHash(List<WeeklySummary> weeks) {
    // Sort logic to ensure determinism regardless of input order
    final hashes = weeks
        .map((w) => '${w.weekStartDate}_${w.sourceVersionHash}')
        .toList()
      ..sort();
    final bytes = utf8.encode(hashes.join('|'));
    return sha256.convert(bytes).toString();
  }
}
