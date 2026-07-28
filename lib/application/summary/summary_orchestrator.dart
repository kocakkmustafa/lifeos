import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/summary_repository.dart';
import 'package:lifeos/domain/summary/summary_recompute_runner.dart';
import 'package:lifeos/domain/summary/services/monthly_summary_calculator.dart';
import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';
import 'package:lifeos/domain/core/clock.dart';

/// Orchestrates RAW -> WEEK -> MONTH summary recompute. Lives in application
/// so it can use DB and SummaryRepository; domain depends only on
/// SummaryRecomputeRunner.
/// v2 L-069: alışkanlık logları Hive'da yaşıyor ve domain-saf hesaplayıcı
/// oraya uzanamıyor. Okuma DIŞARIDAN enjekte edilir — kompozisyon kökü
/// gerçek `HabitRepository`'yi bağlar, testler boş bırakır.
typedef HabitLogReader = Future<List<dynamic>> Function(
    DateTime from, DateTime to);

class SummaryOrchestrator implements SummaryRecomputeRunner {
  final AppDatabase _db;
  final SummaryRepository _summaryRepo;
  final Clock _clock;
  final HabitLogReader? _habitLogReader;
  /// v2 L-063 — devam eden hesap DÜŞÜRÜLMEZ, BEKLENİR.
  ///
  /// Eski sürüm işlenmekte olan haftayı `targetWeeks`'ten çıkarıp sessizce
  /// dönüyordu. `weeklySummaryProvider` hemen ardından satırı okuyunca henüz
  /// yazılmamış oluyor ve ekran veri VARKEN "veri yok" çiziyordu.
  final Map<String, Future<void>> _inFlight = {};

  SummaryOrchestrator(this._db, this._summaryRepo, this._clock,
      {HabitLogReader? habitLogReader})
      : _habitLogReader = habitLogReader;

  @override
  Future<void> recomputeForDates(Set<DateTime> dates) async {
    if (dates.isEmpty) return;

    final targetWeeks = <String>{};
    for (final date in dates) {
      targetWeeks.add(WeeklySummaryCalculator.getWeekStartDate(date));
    }

    // Zaten uçuşta olan haftayı ATLAMA — onun future'ını bekle.
    final waitFor = <Future<void>>[];
    final own = <String>{};
    for (final week in targetWeeks) {
      final inflight = _inFlight[week];
      if (inflight != null) {
        waitFor.add(inflight);
      } else {
        own.add(week);
      }
    }

    if (own.isNotEmpty) {
      final work = _recompute(own);
      for (final week in own) {
        _inFlight[week] = work;
      }
      waitFor.add(work);
    }

    await Future.wait(waitFor);
  }

  Future<void> _recompute(Set<String> targetWeeks) async {
    try {
      final affectedMonths = <String>{};

      for (final weekStart in targetWeeks) {
        final weekStartDt = DateTime.parse(weekStart);
        final weekEndDt = weekStartDt.add(const Duration(days: 6));
        final logsQueryStart = weekStart;
        final logsQueryEnd =
            '${weekEndDt.year}-${weekEndDt.month.toString().padLeft(2, '0')}-${weekEndDt.day.toString().padLeft(2, '0')}';

        // v2 L-044 (adversarial düzeltme): `deletedAt.isNull()` ŞART.
        // Bu uygulamada silme = SOFT-DELETE ("raw user data is never
        // hard-deleted"); filtresiz okuma, kullanıcının sildiği kaydı
        // haftalık sayıya katmaya devam ediyordu. Somut vaka: bir rutini
        // 5 gün işaretleyip rutini silen kullanıcıya `/weekly` hâlâ
        // "Alışkanlık tamamlama %100" diyordu.
        final healthLogs = await (_db.select(_db.healthDailyLogs)
              ..where((t) =>
                  t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                  t.deletedAt.isNull()))
            .get();
        final studyLogs = await (_db.select(_db.studyDailyLogs)
              ..where((t) =>
                  t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                  t.deletedAt.isNull()))
            .get();
        final routineLogs = await (_db.select(_db.routineLogs)
              ..where((t) =>
                  t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                  t.deletedAt.isNull()))
            .get();
        final dailyEntries = await (_db.select(_db.dailyEntries)
              ..where((t) =>
                  t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                  t.deletedAt.isNull()))
            .get();
        // v2 L-044: hizalama günleri de haftalık özete girer — `/weekly`
        // "Hizalama" kartının kaynağı budur.
        final alignmentDays = await (_db.select(_db.alignmentDays)
              ..where((t) =>
                  t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                  t.deletedAt.isNull()))
            .get();

        // Alışkanlık logları — okuyucu bağlı değilse boş (uydurulmaz).
        final habitLogs = _habitLogReader == null
            ? const <dynamic>[]
            : await _habitLogReader(weekStartDt, weekEndDt);

        final newWeek = WeeklySummaryCalculator.compute(
          weekStartDate: weekStart,
          healthLogs: healthLogs,
          studyLogs: studyLogs,
          routineLogs: routineLogs,
          dailyEntries: dailyEntries,
          alignmentDays: alignmentDays,
          habitLogs: habitLogs,
          clock: _clock,
        );

        final existingWeek = await _summaryRepo.getWeeklySummary(weekStart);

        // v2 L-044: HİÇ ham kaydı olmayan bir hafta için satır AÇILMAZ.
        // `/weekly` ekranı geçmiş haftalarda gezinirken satırı olmayan
        // haftayı talep anında hesaplatır; bu koruma olmasa boş haftalar
        // için sıfır-metrikli satırlar birikir ve AYLIK ortalamaları
        // (haftalar üzerinden ortalama alınıyor) aşağı çekerdi.
        // Satır ZATEN varsa yazılır — silinen loglar özete yansımalı.
        final hasAnySource = healthLogs.isNotEmpty ||
            studyLogs.isNotEmpty ||
            routineLogs.isNotEmpty ||
            dailyEntries.isNotEmpty ||
            alignmentDays.isNotEmpty ||
            habitLogs.isNotEmpty;
        if (!hasAnySource && existingWeek == null) continue;

        if (existingWeek?.sourceVersionHash != newWeek.sourceVersionHash) {
          await _summaryRepo.upsertWeeklySummary(newWeek);
          affectedMonths
              .add(WeeklySummaryCalculator.getMonthString(weekStartDt));
        } else if (kDebugMode) {
          print(
              '[SummaryOrchestrator] Week $weekStart hash match. Skipping DB write.');
        }
      }

      for (final monthStr in affectedMonths) {
        final weeksInMonth =
            await _summaryRepo.getWeeklySummariesForMonth(monthStr);
        final newMonth = MonthlySummaryCalculator.compute(
          month: monthStr,
          weeks: weeksInMonth,
          clock: _clock,
        );
        final existingMonth = await _summaryRepo.getMonthlySummary(monthStr);
        if (existingMonth?.sourceWeekHash != newMonth.sourceWeekHash) {
          await _summaryRepo.upsertMonthlySummary(newMonth);
        } else if (kDebugMode) {
          print(
              '[SummaryOrchestrator] Month $monthStr hash match. Skipping DB write.');
        }
      }
    } finally {
      for (final week in targetWeeks) {
        _inFlight.remove(week);
      }
    }
  }
}
