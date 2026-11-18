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
/// `null` = okuma BAŞARISIZ (bilinmiyor) · `[]` = gerçekten kayıt yok.
/// Bu ayrım şart: adversarial tur (2026-07-28) gösterdi ki ikisi
/// karıştırılınca, alışkanlık kutusu geçici olarak açılamadığında daha önce
/// `habits_completed: 5` yazılmış bir hafta `0` ile EZİLİYOR ve ekrandaki
/// alışkanlık satırı kayboluyordu.
typedef HabitLogReader =
    Future<List<dynamic>?> Function(DateTime from, DateTime to);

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

  SummaryOrchestrator(
    this._db,
    this._summaryRepo,
    this._clock, {
    this._habitLogReader,
  });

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
        // v2 L-062 (adversarial tur ile tamamlandı): burada da takvim
        // aritmetiği ŞART ve burası DAHA SONUÇLU — bu değer ham log sorgu
        // ÜST SINIRINI (`logsQueryEnd`) ve alışkanlık okuma sınırını
        // belirliyor. Skeptik ölçtü: gece-yarısı DST geçişli bölgelerde
        // (America/Santiago, Asia/Beirut) yılda bir hafta `add()` Cumartesi'ye
        // düşüyor → o haftanın PAZAR logları özete HİÇ girmiyor ve her
        // yeniden hesapta aynı şekilde eksik kalıyor (kendini onarmıyor).
        final weekEndDt = DateTime(
          weekStartDt.year,
          weekStartDt.month,
          weekStartDt.day + 6,
        );
        final logsQueryStart = weekStart;
        final logsQueryEnd =
            '${weekEndDt.year}-${weekEndDt.month.toString().padLeft(2, '0')}-${weekEndDt.day.toString().padLeft(2, '0')}';

        // v2 L-044 (adversarial düzeltme): `deletedAt.isNull()` ŞART.
        // Bu uygulamada silme = SOFT-DELETE ("raw user data is never
        // hard-deleted"); filtresiz okuma, kullanıcının sildiği kaydı
        // haftalık sayıya katmaya devam ediyordu. Somut vaka: bir rutini
        // 5 gün işaretleyip rutini silen kullanıcıya `/weekly` hâlâ
        // "Alışkanlık tamamlama %100" diyordu.
        final healthLogs =
            await (_db.select(_db.healthDailyLogs)..where(
                  (t) =>
                      t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                      t.deletedAt.isNull(),
                ))
                .get();
        final studyLogs =
            await (_db.select(_db.studyDailyLogs)..where(
                  (t) =>
                      t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                      t.deletedAt.isNull(),
                ))
                .get();
        final routineLogs =
            await (_db.select(_db.routineLogs)..where(
                  (t) =>
                      t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                      t.deletedAt.isNull(),
                ))
                .get();
        final dailyEntries =
            await (_db.select(_db.dailyEntries)..where(
                  (t) =>
                      t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                      t.deletedAt.isNull(),
                ))
                .get();
        // v2 L-044: hizalama günleri de haftalık özete girer — `/weekly`
        // "Hizalama" kartının kaynağı budur.
        final alignmentDays =
            await (_db.select(_db.alignmentDays)..where(
                  (t) =>
                      t.date.isBetweenValues(logsQueryStart, logsQueryEnd) &
                      t.deletedAt.isNull(),
                ))
                .get();

        // Alışkanlık logları. `null` → okuma başarısız (bilinmiyor).
        final habitLogsOrNull = _habitLogReader == null
            ? const <dynamic>[]
            : await _habitLogReader(weekStartDt, weekEndDt);
        final habitReadFailed = habitLogsOrNull == null;
        final habitLogs = habitLogsOrNull ?? const <dynamic>[];

        var newWeek = WeeklySummaryCalculator.compute(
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

        // Alışkanlık okuması BAŞARISIZ ise o metriği KORU, gerisini yaz.
        //
        // İlk denemem "o haftayı hiç yazma" idi; testler gösterdi ki bu daha
        // kötü — alışkanlık kutusu açılamayan kullanıcıda özet TAMAMEN
        // DONUYOR (uyku/su/çalışma da güncellenmiyor). Doğrusu: bilinmeyen
        // tek metriği önceki değerinden taşı, diğer her şeyi tazele.
        // Bilinmeyeni 0 diye yazmak da (ekrandaki satırı yok eder), her şeyi
        // dondurmak da yanlıştı.
        if (habitReadFailed && existingWeek != null) {
          final carried =
              existingWeek.metrics[WeeklySummaryCalculator.kHabitsCompleted];
          if (carried != null) {
            newWeek = newWeek.copyWith(
              metrics: {
                ...newWeek.metrics,
                WeeklySummaryCalculator.kHabitsCompleted: carried,
              },
            );
          }
        }

        // v2 L-044: HİÇ ham kaydı olmayan bir hafta için satır AÇILMAZ.
        // `/weekly` ekranı geçmiş haftalarda gezinirken satırı olmayan
        // haftayı talep anında hesaplatır; bu koruma olmasa boş haftalar
        // için sıfır-metrikli satırlar birikir ve AYLIK ortalamaları
        // (haftalar üzerinden ortalama alınıyor) aşağı çekerdi.
        // Satır ZATEN varsa yazılır — silinen loglar özete yansımalı.
        final hasAnySource =
            healthLogs.isNotEmpty ||
            studyLogs.isNotEmpty ||
            routineLogs.isNotEmpty ||
            dailyEntries.isNotEmpty ||
            alignmentDays.isNotEmpty ||
            habitLogs.isNotEmpty;
        if (!hasAnySource && existingWeek == null) continue;

        if (existingWeek?.sourceVersionHash != newWeek.sourceVersionHash) {
          await _summaryRepo.upsertWeeklySummary(newWeek);
          // v2 L-078: ay ataması artık GÜN-BAZLI. Bir hafta iki aya
          // yayılabilir (31 Ağustos'ta başlayan hafta Eylül günleri taşır) →
          // değişen hafta İKİ ayın da özetini etkileyebilir; ikisi de
          // yeniden hesaplanır.
          affectedMonths.add(
            WeeklySummaryCalculator.getMonthString(weekStartDt),
          );
          affectedMonths.add(WeeklySummaryCalculator.getMonthString(weekEndDt));
        } else if (kDebugMode) {
          print(
            '[SummaryOrchestrator] Week $weekStart hash match. Skipping DB write.',
          );
        }
      }

      for (final monthStr in affectedMonths) {
        await recomputeMonth(monthStr);
      }
    } finally {
      for (final week in targetWeeks) {
        _inFlight.remove(week);
      }
    }
  }

  /// v2 L-078: aylık özet TAKVİM AYININ ham loglarından, gün-bazlı hesaplanır.
  ///
  /// Eski yol haftalık özetleri hafta BAŞLANGICINA göre topluyordu — ay
  /// sınırındaki haftalar yanlış aya sayılıyordu. `monthlySummaryProvider`
  /// bu metodu görüntüleme anında da çağırır (haftalıkla aynı kendini-onaran
  /// desen); eski hafta-bazlı satırlar hash uyuşmadığı için ilk okumada
  /// gün-bazlı içerikle üzerine yazılır — ayrı bir veri migrasyonu gerekmez.
  @override
  Future<void> recomputeMonth(String month) async {
    final parts = month.split('-');
    final year = int.tryParse(parts.first);
    final m = parts.length > 1 ? int.tryParse(parts[1]) : null;
    if (year == null || m == null) return;

    final first = DateTime(year, m, 1);
    // Takvim aritmetiği (L-062/L-085 dersi): bir sonraki ayın 0'ıncı günü =
    // bu ayın son günü. Duration eklemek DST sınırında gün kaydırabiliyor.
    final last = DateTime(year, m + 1, 0);
    String fmt(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final startStr = fmt(first);
    final endStr = fmt(last);

    // Haftalık kolla AYNI filtre disiplini: soft-delete dışarıda (L-044).
    final healthLogs =
        await (_db.select(_db.healthDailyLogs)..where(
              (t) =>
                  t.date.isBetweenValues(startStr, endStr) &
                  t.deletedAt.isNull(),
            ))
            .get();
    final studyLogs =
        await (_db.select(_db.studyDailyLogs)..where(
              (t) =>
                  t.date.isBetweenValues(startStr, endStr) &
                  t.deletedAt.isNull(),
            ))
            .get();
    final routineLogs =
        await (_db.select(_db.routineLogs)..where(
              (t) =>
                  t.date.isBetweenValues(startStr, endStr) &
                  t.deletedAt.isNull(),
            ))
            .get();
    final dailyEntries =
        await (_db.select(_db.dailyEntries)..where(
              (t) =>
                  t.date.isBetweenValues(startStr, endStr) &
                  t.deletedAt.isNull(),
            ))
            .get();
    final alignmentDays =
        await (_db.select(_db.alignmentDays)..where(
              (t) =>
                  t.date.isBetweenValues(startStr, endStr) &
                  t.deletedAt.isNull(),
            ))
            .get();

    final habitLogsOrNull = _habitLogReader == null
        ? const <dynamic>[]
        : await _habitLogReader(first, last);
    final habitReadFailed = habitLogsOrNull == null;
    final habitLogs = habitLogsOrNull ?? const <dynamic>[];

    var newMonth = MonthlySummaryCalculator.computeFromRawLogs(
      month: month,
      healthLogs: healthLogs,
      studyLogs: studyLogs,
      routineLogs: routineLogs,
      dailyEntries: dailyEntries,
      alignmentDays: alignmentDays,
      habitLogs: habitLogs,
      clock: _clock,
    );

    final existingMonth = await _summaryRepo.getMonthlySummary(month);

    // Haftalık kolla aynı L-083 kuralı: alışkanlık okuması BAŞARISIZSA o
    // metriği önceki değerinden taşı, gerisini tazele.
    if (habitReadFailed && existingMonth != null) {
      final carried =
          existingMonth.metrics[WeeklySummaryCalculator.kHabitsCompleted];
      if (carried != null) {
        newMonth = newMonth.copyWith(
          metrics: {
            ...newMonth.metrics,
            WeeklySummaryCalculator.kHabitsCompleted: carried,
          },
        );
      }
    }

    // Hiç ham kaydı olmayan ay için satır AÇILMAZ (L-044 koruması) —
    // satır zaten varsa yazılır ki silinen loglar özete yansısın.
    final hasAnySource =
        healthLogs.isNotEmpty ||
        studyLogs.isNotEmpty ||
        routineLogs.isNotEmpty ||
        dailyEntries.isNotEmpty ||
        alignmentDays.isNotEmpty ||
        habitLogs.isNotEmpty;
    if (!hasAnySource && existingMonth == null) return;

    if (existingMonth?.sourceWeekHash != newMonth.sourceWeekHash) {
      await _summaryRepo.upsertMonthlySummary(newMonth);
    } else if (kDebugMode) {
      print(
        '[SummaryOrchestrator] Month $month hash match. Skipping DB write.',
      );
    }
  }
}
