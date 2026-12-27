import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/summary/entities/weekly_summary.dart';

/// Haftalık özetin SAF hesap katmanı — ham günlük loglardan deterministik.
///
/// Katman kuralı (`tool/architecture_check.sh`): `lib/domain` data/Drift
/// import EDEMEZ. Loglar bu yüzden `List<dynamic>` alınır ve alanlar
/// ördek-tiplemesiyle okunur.
///
/// ── v2 L-044 — bu dosya bir TASLAKTI ve üretimdeki TEK canlı hesaplayıcıydı:
///   • `weekEndDate: weekStartDate` idi; yorumunda kelimesi kelimesine
///     "Mocked for now" yazıyordu → her özetin bitiş tarihi yanlıştı.
///   • `studyLogs` ve `dailyEntries` parametre olarak alınıyor, gövdede HİÇ
///     kullanılmıyordu → çalışma dakikası ve günlük girişi hiç sayılmadı.
///   • Hash yalnız iki listenin UZUNLUĞUNU karıştırıyordu. Sonucu: bir logun
///     DEĞERİ değişince (3 saat uyku → 8 saat) hash aynı kalıyor, orkestratör
///     `hash match → skipping DB write` diyerek yazmayı atlıyor ve özet
///     sessizce BAYATLIYORDU; çalışma/günlük değişikliği ise hiçbir zaman
///     geçersizleştirme üretmiyordu.
///
/// Zengin ve doğru bir ikizi `lib/application/summary/weekly_summary_calculator.dart`
/// içinde **0 çağıranla** duruyordu (iki paralel dünya — L-028 deseni).
/// Kanonik olan BU dosya seçildi, ikizin mantığı buraya taşındı, ikiz silindi.
class WeeklySummaryCalculator {
  /// Metrik anahtarları — ekran ve aylık toplayıcı bunları okur.
  static const kWaterSum = 'health_water_sum';
  static const kSleepAvg = 'health_sleep_avg';
  static const kHealthLogCount = 'health_log_count';
  // v2 L-059: aylık toplayıcı `health_active_sum` OKUYORDU ama haftalık
  // hesaplayıcı bunu hiç yazmıyordu; aylık taraftaki `activeSum` değişkeni
  // de tanımlanıp HİÇ artırılmıyordu → metrik daima 0.0 idi. Kaynak zaten
  // vardı: `HealthDailyLogs.cardioMinutes`.
  static const kActiveMinutes = 'health_active_minutes';
  static const kStudyMinutes = 'study_minutes_sum';
  static const kStudySessions = 'study_sessions_sum';
  static const kStudyLogCount = 'study_log_count';
  static const kRoutinesCompleted = 'routines_completed';
  static const kRoutinesSkipped = 'routines_skipped';
  static const kRoutinesRate = 'routines_completion_rate';
  static const kRoutineLogCount = 'routine_log_count';
  static const kLifeEntryCount = 'life_entry_count';
  // v2 L-069: alışkanlıklar (`/life/habits`, Hive) haftalık özete HİÇ
  // girmiyordu — rutinler Drift'te olduğu için görülüyor, alışkanlıklar
  // görülmüyordu. Katman kuralı gereği bu dosya Hive'a uzanamaz, bu yüzden
  // loglar DIŞARIDAN verilir (kompozisyon kökü okur).
  //
  // ORAN DEĞİL SAYIM raporlanır: alışkanlık logu yalnız YAPILDIĞINDA
  // yazılıyor, "atlandı" kaydı yok → dürüst bir payda üretilemez.
  // Uydurma bir oran yerine kesin bilinen tamamlama sayısı verilir.
  static const kHabitsCompleted = 'habits_completed';
  static const kAlignmentAvg = 'alignment_avg';
  static const kAlignmentDayCount = 'alignment_day_count';

  static WeeklySummary compute({
    required String weekStartDate,
    required List<dynamic> healthLogs,
    required List<dynamic> studyLogs,
    required List<dynamic> routineLogs,
    required List<dynamic> dailyEntries,
    required Clock clock,
    // Opsiyonel: `AlignmentDays` satırları. Verilmezse hizalama metrikleri
    // 0 sayımla döner — UYDURULMAZ, ekran o kartı hiç çizmez.
    List<dynamic> alignmentDays = const [],
    List<dynamic> habitLogs = const [],
  }) {
    final start = DateTime.parse(weekStartDate);
    // v2 L-062: `add(Duration(days: 6))` DST sınırında saat kaydırıp günü bir
    // geri atabiliyor (Avrupa sonbahar geçişi) → `weekEndDate` yanlış yazılır.
    // Projenin kendi kuralı takvim aritmetiği; bu dosya onu ihlal ediyordu.
    final end = DateTime(start.year, start.month, start.day + 6);

    return WeeklySummary(
      id: weekStartDate,
      weekStartDate: weekStartDate,
      weekEndDate: _fmt(end),
      metrics: computeMetrics(
        healthLogs: healthLogs,
        studyLogs: studyLogs,
        routineLogs: routineLogs,
        dailyEntries: dailyEntries,
        alignmentDays: alignmentDays,
        habitLogs: habitLogs,
      ),
      sourceVersionHash: contentHash(
        healthLogs: healthLogs,
        studyLogs: studyLogs,
        routineLogs: routineLogs,
        dailyEntries: dailyEntries,
        alignmentDays: alignmentDays,
        habitLogs: habitLogs,
      ),
      createdAt: clock.now(),
      updatedAt: clock.now(),
    );
  }

  /// Metrik gövdesi — haftalık VE aylık (L-078) özet aynı mantığı koşar;
  /// tek fark çağıranın verdiği log aralığıdır. Aylık tarafın bunu ayrı bir
  /// kopyada tutması, L-044'te avlanan "iki paralel hesaplayıcı" hatasını
  /// geri getirirdi.
  static Map<String, dynamic> computeMetrics({
    required List<dynamic> healthLogs,
    required List<dynamic> studyLogs,
    required List<dynamic> routineLogs,
    required List<dynamic> dailyEntries,
    List<dynamic> alignmentDays = const [],
    List<dynamic> habitLogs = const [],
  }) {
    final metrics = <String, dynamic>{};

    // ── Sağlık ────────────────────────────────────────────────────────────
    int waterSum = 0;
    double sleepSum = 0.0;
    int nights = 0; // a day without a night does not lower the average
    int activeMinutes = 0;
    for (final log in healthLogs) {
      waterSum += (log.waterMl as int? ?? 0);
      final slept = (log.sleepHours as num? ?? 0).toDouble();
      sleepSum += slept;
      if (slept > 0) nights++;
      activeMinutes += (log.cardioMinutes as int? ?? 0);
    }
    metrics[kActiveMinutes] = activeMinutes;
    metrics[kWaterSum] = waterSum;
    metrics[kSleepAvg] = nights == 0 ? 0.0 : _round2(sleepSum / nights);
    metrics[kHealthLogCount] = healthLogs.length;

    // ── Çalışma (taslakta TAMAMEN düşüyordu) ──────────────────────────────
    int studyMinutes = 0;
    int studySessions = 0;
    for (final log in studyLogs) {
      studyMinutes += (log.minutesStudied as int? ?? 0);
      if (log.completed == true) studySessions++;
    }
    metrics[kStudyMinutes] = studyMinutes;
    metrics[kStudySessions] = studySessions;
    metrics[kStudyLogCount] = studyLogs.length;

    // ── Rutinler ──────────────────────────────────────────────────────────
    int completed = 0;
    int skipped = 0;
    for (final log in routineLogs) {
      if (log.completed == true) {
        completed++;
      } else {
        skipped++;
      }
    }
    metrics[kRoutinesCompleted] = completed;
    metrics[kRoutinesSkipped] = skipped;
    final total = completed + skipped;
    metrics[kRoutinesRate] = total == 0 ? 0.0 : _round2(completed / total);
    metrics[kRoutineLogCount] = routineLogs.length;

    // ── Günlük girişi (taslakta TAMAMEN düşüyordu) ────────────────────────
    int lifeEntries = 0;
    for (final entry in dailyEntries) {
      if (entry.hasLifeEntry == true) lifeEntries++;
    }
    metrics[kLifeEntryCount] = lifeEntries;

    // ── Alışkanlıklar ─────────────────────────────────────────────────────
    int habitsCompleted = 0;
    for (final log in habitLogs) {
      final c = (log.count as int? ?? 0);
      habitsCompleted += c > 0 ? c : 1;
    }
    metrics[kHabitsCompleted] = habitsCompleted;

    // ── Hizalama ──────────────────────────────────────────────────────────
    int alignmentSum = 0;
    for (final day in alignmentDays) {
      alignmentSum += (day.overallScore as int? ?? 0);
    }
    metrics[kAlignmentAvg] = alignmentDays.isEmpty
        ? 0.0
        : _round2(alignmentSum / alignmentDays.length);
    metrics[kAlignmentDayCount] = alignmentDays.length;

    return metrics;
  }

  static String getWeekStartDate(DateTime date) {
    final daysToSubtract = date.weekday - 1;
    final monday = date.subtract(Duration(days: daysToSubtract));
    return _fmt(monday);
  }

  static String getMonthString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  static String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static double _round2(double value) => double.parse(value.toStringAsFixed(2));

  /// İÇERİĞE duyarlı hash. Eski sürüm yalnız liste uzunluklarını
  /// karıştırıyordu; bir logun değeri değişip sayısı değişmediğinde hash
  /// sabit kalıyor ve orkestratör yazmayı atlıyordu (sessiz bayatlama).
  /// Satır listeleri sıralanır — sonuç giriş SIRASINDAN bağımsızdır.
  /// L-078'den beri AYLIK özet de aynı hash'i kullanır (kaynak = ham loglar).
  static String contentHash({
    required List<dynamic> healthLogs,
    required List<dynamic> studyLogs,
    required List<dynamic> routineLogs,
    required List<dynamic> dailyEntries,
    required List<dynamic> alignmentDays,
    required List<dynamic> habitLogs,
  }) {
    List<String> sorted(Iterable<String> parts) => parts.toList()..sort();

    final h = sorted(
      healthLogs.map(
        (l) => 'H|${l.date}|${l.waterMl}|${l.sleepHours}|${l.cardioMinutes}',
      ),
    );
    final s = sorted(
      studyLogs.map((l) => 'S|${l.date}|${l.minutesStudied}|${l.completed}'),
    );
    final r = sorted(
      routineLogs.map((l) => 'R|${l.id}|${l.date}|${l.completed}'),
    );
    final d = sorted(dailyEntries.map((e) => 'D|${e.date}|${e.hasLifeEntry}'));
    final a = sorted(alignmentDays.map((x) => 'A|${x.date}|${x.overallScore}'));
    final hb = sorted(
      habitLogs.map((l) => 'B|${l.habitId}|${l.date}|${l.count}'),
    );

    final buffer = StringBuffer()
      // The way of counting: a summary counted another way is made again
      // (2: the sleep average is over the nights, not over all days).
      ..write('2;')
      ..writeAll(h, ',')
      ..write(';')
      ..writeAll(s, ',')
      ..write(';')
      ..writeAll(r, ',')
      ..write(';')
      ..writeAll(d, ',')
      ..write(';')
      ..writeAll(a, ',')
      ..write(';')
      ..writeAll(hb, ',');

    return sha256.convert(utf8.encode(buffer.toString())).toString();
  }
}
