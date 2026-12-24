// v2 L-044 — canlı haftalık hesaplayıcının TASLAK olduğunu sabitleyen testler.
//
// Düzeltilen dört şey:
//   1. `weekEndDate: weekStartDate` idi (kodda "Mocked for now" yazıyordu).
//   2. `studyLogs` alınıp HİÇ kullanılmıyordu → çalışma dakikası hep 0.
//   3. `dailyEntries` alınıp HİÇ kullanılmıyordu → günlük girişi hep 0.
//   4. Hash yalnız iki listenin UZUNLUĞUNU karıştırıyordu → bir logun DEĞERİ
//      değişince hash aynı kalıyor, orkestratör yazmayı atlıyor, özet sessizce
//      BAYATLIYORDU. Bu, en sinsi olanıydı: hiçbir hata görünmüyor, sayı
//      donuyordu.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/summary/entities/weekly_summary.dart';
import 'package:lifeos/domain/summary/services/monthly_summary_calculator.dart';
import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';
import '../../helpers/data_factories.dart';

void main() {
  const clock = SystemClock();

  group('L-044 — taslak hesaplayıcının kapatılan delikleri', () {
    test(
      'weekEndDate haftanın PAZAR günüdür (eskiden başlangıçla aynıydı)',
      () {
        final s = WeeklySummaryCalculator.compute(
          weekStartDate: '2026-07-20', // Pazartesi
          healthLogs: [],
          studyLogs: [],
          routineLogs: [],
          dailyEntries: [],
          clock: clock,
        );
        expect(s.weekEndDate, '2026-07-26');
        expect(s.weekEndDate, isNot(s.weekStartDate));
      },
    );

    test('çalışma logları artık SAYILIYOR (eskiden tamamen düşüyordu)', () {
      final s = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [],
        studyLogs: [
          testStudyDailyLog(
            date: '2026-07-20',
            minutesStudied: 90,
            completed: true,
          ),
          testStudyDailyLog(
            date: '2026-07-21',
            minutesStudied: 30,
            completed: false,
          ),
        ],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      expect(s.metrics[WeeklySummaryCalculator.kStudyMinutes], 120);
      expect(s.metrics[WeeklySummaryCalculator.kStudySessions], 1);
      expect(s.metrics[WeeklySummaryCalculator.kStudyLogCount], 2);
    });

    test('günlük girişleri artık SAYILIYOR (eskiden tamamen düşüyordu)', () {
      final s = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [
          testDailyEntry(date: '2026-07-20', hasLifeEntry: true),
          testDailyEntry(date: '2026-07-21', hasLifeEntry: false),
          testDailyEntry(date: '2026-07-22', hasLifeEntry: true),
        ],
        clock: clock,
      );
      expect(s.metrics[WeeklySummaryCalculator.kLifeEntryCount], 2);
    });

    test('hizalama günleri ortalanır; yoksa sayım 0 kalır (uydurulmaz)', () {
      final withDays = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        alignmentDays: [
          testAlignmentDay(date: '2026-07-20', overallScore: 80),
          testAlignmentDay(date: '2026-07-21', overallScore: 60),
        ],
        clock: clock,
      );
      expect(withDays.metrics[WeeklySummaryCalculator.kAlignmentAvg], 70.0);
      expect(withDays.metrics[WeeklySummaryCalculator.kAlignmentDayCount], 2);

      final without = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      expect(without.metrics[WeeklySummaryCalculator.kAlignmentDayCount], 0);
    });
  });

  group('L-044 — hash artık İÇERİĞE duyarlı (sessiz bayatlama kapandı)', () {
    test('aynı SAYIDA ama farklı DEĞERDE sağlık logu → farklı hash', () {
      final a = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [testHealthDailyLog(date: '2026-07-20', sleepHours: 3.0)],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      final b = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [testHealthDailyLog(date: '2026-07-20', sleepHours: 8.0)],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      // Eski hash iki listenin uzunluğunu karıştırdığı için BURADA EŞİTTİ →
      // orkestratör "hash match, skipping DB write" der, kullanıcı 8 saat
      // uyuduğunu girer, özet 3 saatte donmuş kalırdı.
      expect(a.sourceVersionHash, isNot(b.sourceVersionHash));
    });

    test('çalışma logu değişikliği hash\'i geçersizleştirir', () {
      final a = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [],
        studyLogs: [testStudyDailyLog(date: '2026-07-20', minutesStudied: 30)],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      final b = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [],
        studyLogs: [testStudyDailyLog(date: '2026-07-20', minutesStudied: 90)],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      expect(a.sourceVersionHash, isNot(b.sourceVersionHash));
    });

    test('hash giriş SIRASINDAN bağımsızdır (idempotanlık korunur)', () {
      final l1 = testHealthDailyLog(date: '2026-07-20', sleepHours: 7);
      final l2 = testHealthDailyLog(date: '2026-07-21', sleepHours: 8);
      final a = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [l1, l2],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      final b = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [l2, l1],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      expect(a.sourceVersionHash, b.sourceVersionHash);
      expect(a.metricsJson, b.metricsJson);
    });
  });

  group('L-059 — uydurma sıfır metrikler', () {
    test('aktif dakika GERÇEK cardioMinutes\'ten gelir (eskiden daima 0)', () {
      final s = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [
          testHealthDailyLog(date: '2026-07-20', cardioMinutes: 30),
          testHealthDailyLog(date: '2026-07-21', cardioMinutes: 45),
        ],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      expect(s.metrics[WeeklySummaryCalculator.kActiveMinutes], 75);
    });

    test('cardioMinutes değişimi hash\'i geçersizleştirir', () {
      WeeklySummary run(int minutes) => WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [
          testHealthDailyLog(date: '2026-07-20', cardioMinutes: minutes),
        ],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      expect(run(30).sourceVersionHash, isNot(run(60).sourceVersionHash));
    });

    test('aylık özet artık uydurma life_mood_avg YAYINLAMAZ', () {
      // L-078: aylık hesap haftalık satırlardan değil, ham loglardan.
      final monthly = MonthlySummaryCalculator.computeFromRawLogs(
        month: '2026-07',
        healthLogs: [testHealthDailyLog(date: '2026-07-20', cardioMinutes: 20)],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [testDailyEntry(date: '2026-07-20', hasLifeEntry: true)],
        clock: clock,
      );
      // Yapısal olarak doldurulamayan alan 0.0 diye YAYINLANMAZ.
      expect(monthly.metrics.containsKey('life_mood_avg'), isFalse);
      // Buna karşılık aktif dakika artık GERÇEK (anahtar haftalıkla ortak).
      expect(monthly.metrics[WeeklySummaryCalculator.kActiveMinutes], 20);
    });
  });

  test('L-062 — weekEndDate DST geçiş haftasında da doğru', () {
    // Avrupa sonbahar geçişi: 2026-10-26 Pazartesi. `add(Duration(days: 6))`
    // saat kaydırıp günü bir geri atabiliyordu.
    final s = WeeklySummaryCalculator.compute(
      weekStartDate: '2026-10-26',
      healthLogs: [],
      studyLogs: [],
      routineLogs: [],
      dailyEntries: [],
      clock: clock,
    );
    expect(s.weekEndDate, '2026-11-01');
  });

  group('L-069 — alışkanlıklar özete giriyor', () {
    test('alışkanlık logları SAYIM olarak toplanır (oran uydurulmaz)', () {
      final s = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        habitLogs: [
          _FakeHabitLog('h1', '2026-07-20', 1),
          _FakeHabitLog('h2', '2026-07-20', 2),
          _FakeHabitLog('h1', '2026-07-21', 1),
        ],
        clock: clock,
      );
      expect(s.metrics[WeeklySummaryCalculator.kHabitsCompleted], 4);
    });

    test('alışkanlık logu verilmezse metrik 0 kalır — uydurulmaz', () {
      final s = WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: clock,
      );
      expect(s.metrics[WeeklySummaryCalculator.kHabitsCompleted], 0);
    });

    test('alışkanlık değişimi hash\'i geçersizleştirir', () {
      WeeklySummary run(int count) => WeeklySummaryCalculator.compute(
        weekStartDate: '2026-07-20',
        healthLogs: [],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        habitLogs: [_FakeHabitLog('h1', '2026-07-20', count)],
        clock: clock,
      );
      expect(run(1).sourceVersionHash, isNot(run(3).sourceVersionHash));
    });
  });
}

/// Hesaplayıcı ördek-tiplemesiyle okuduğu için sahte log yeterli — domain
/// katmanı Hive modeline BAĞLANMAZ (katman kuralı).
class _FakeHabitLog {
  _FakeHabitLog(this.habitId, this.date, this.count);
  final String habitId;
  final String date;
  final int count;
}
