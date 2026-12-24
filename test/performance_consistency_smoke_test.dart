// The fake select statement below implements a sealed Drift type; only this
// test needs that, to count queries without a database.
// ignore_for_file: subtype_of_sealed_class
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/summary/services/summary_event_aggregator.dart';
import 'package:lifeos/application/summary/summary_orchestrator.dart';
import 'package:lifeos/domain/summary/summary_recompute_runner.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/summary_repository.dart';
import 'package:lifeos/domain/summary/entities/weekly_summary.dart' as domain;
import 'package:lifeos/domain/summary/entities/monthly_summary.dart' as domain;
import 'package:drift/drift.dart';
import 'dart:async';

class ManualMockOrchestrator extends Fake implements SummaryRecomputeRunner {
  int callCount = 0;
  Set<DateTime>? lastDates;

  @override
  Future<void> recomputeForDates(Set<DateTime> dates) async {
    callCount++;
    lastDates = dates;
  }

  void dispose() {}
}

void main() {
  group('Performance & Consistency Smoke Tests', () {
    test(
      'SummaryEventAggregator debounces multiple rapid calls into one',
      () async {
        final mockOrch = ManualMockOrchestrator();
        final aggregator = SummaryEventAggregator(mockOrch);

        final date = DateTime(2024, 1, 1);

        aggregator.enqueue(date);
        aggregator.enqueue(date);
        aggregator.enqueue(date.add(const Duration(days: 1)));

        aggregator.flush();

        expect(mockOrch.callCount, 1);
        expect(mockOrch.lastDates?.length, 2);

        aggregator.dispose();
      },
    );

    // v2 L-063 — SÖZLEŞME DEĞİŞTİ ve test onu takip ediyor.
    //
    // Eski davranış: uçuştaki hafta `targetWeeks`'ten çıkarılıp ikinci çağrı
    // SESSİZCE hemen dönüyordu. Sonuç: `weeklySummaryProvider` hemen ardından
    // satırı okuyor, henüz yazılmamış oluyor ve ekran veri VARKEN "veri yok"
    // çiziyordu. Yeni davranış: ikinci çağrı gereksiz İŞ yapmaz ama uçuştaki
    // hesabı BEKLER — döndüğünde satır garanti yazılmıştır.
    test(
      'SummaryOrchestrator eşzamanlı isteği tekrarlamaz ama BEKLETİR',
      () async {
        final orch = GuardTestOrchestrator();
        _activeOrchestrator = orch;
        final dates = {DateTime(2024, 1, 1)};

        final future1 = orch.recomputeForDates(dates);
        await Future.delayed(const Duration(milliseconds: 100));
        expect(orch.workCount, 1, reason: 'ilk hesap sürüyor olmalı');

        // Aynı hafta için ikinci çağrı — İŞ TEKRARLANMAMALI.
        final future2 = orch.recomputeForDates(dates);
        await Future.delayed(const Duration(milliseconds: 100));
        expect(
          orch.workCount,
          1,
          reason: 'ikinci çağrı gereksiz iş üretmemeli',
        );

        // ...ve HENÜZ TAMAMLANMAMIŞ olmalı (eskiden hemen dönüyordu).
        var future2Done = false;
        unawaited(future2.then((_) => future2Done = true));
        await Future.delayed(const Duration(milliseconds: 50));
        expect(
          future2Done,
          isFalse,
          reason: 'ikinci çağrı uçuştaki hesabı beklemeli, hemen dönmemeli',
        );

        orch.completeWork();
        await Future.wait([future1, future2]);
        expect(orch.workCount, 1);

        // Tamamlandıktan sonraki çağrı YENİ iş üretir.
        orch.resetWork();
        await orch.recomputeForDates(dates);
        await Future.delayed(const Duration(milliseconds: 50));
        expect(
          orch.workCount,
          1,
          reason: 'tamamlanma sonrası çağrı yeni iş tetiklemeli',
        );

        _activeOrchestrator = null;
      },
    );
  });
}

class GuardTestOrchestrator extends SummaryOrchestrator {
  int workCount = 0;
  Completer<void> _completer = Completer<void>();

  GuardTestOrchestrator()
    : super(_DummyDb(), _DummyRepo(), const SystemClock());

  void completeWork() {
    if (!_completer.isCompleted) _completer.complete();
  }

  void resetWork() {
    workCount = 0;
    _completer = Completer<void>();
    _completer.complete(); // Make third call immediate for simplicity
  }
}

class _DummyDb extends Fake implements AppDatabase {
  @override
  SimpleSelectStatement<T, R> select<T extends HasResultSet, R>(
    ResultSetImplementation<T, R> table, {
    bool distinct = false,
  }) {
    return _MockSelectStatement<T, R>();
  }

  @override
  $HealthDailyLogsTable get healthDailyLogs => $HealthDailyLogsTable(this);
  @override
  $StudyDailyLogsTable get studyDailyLogs => $StudyDailyLogsTable(this);
  @override
  $RoutineLogsTable get routineLogs => $RoutineLogsTable(this);
  @override
  $DailyEntriesTable get dailyEntries => $DailyEntriesTable(this);
  // v2 L-044 — hizalama günleri haftalık özete girdi oldu.
  @override
  $AlignmentDaysTable get alignmentDays => $AlignmentDaysTable(this);
}

class _MockSelectStatement<T extends HasResultSet, R> extends Fake
    implements SimpleSelectStatement<T, R> {
  @override
  void where(Expression<bool> Function(T tbl) filter) {}

  @override
  Future<List<R>> get() async => <R>[];
}

class _DummyRepo extends Fake implements SummaryRepository {
  // v2 L-044: orkestratör artık HİÇ ham kaydı olmayan VE satırı da olmayan
  // hafta için satır açmıyor (boş satırlar aylık ortalamayı bozuyordu).
  // Bu testin konusu yeniden-giriş (reentrancy) kilidi, boş hafta politikası
  // değil — bu yüzden BAYAT hash'li mevcut bir satır döndürülür: akış aynen
  // upsert'e kadar ilerler, kilit ölçülebilir kalır.
  @override
  Future<domain.WeeklySummary?> getWeeklySummary(String weekStartDate) async =>
      domain.WeeklySummary(
        id: weekStartDate,
        weekStartDate: weekStartDate,
        weekEndDate: weekStartDate,
        sourceVersionHash: 'stale-hash',
        metrics: const {},
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      );

  @override
  Future<void> upsertWeeklySummary(domain.WeeklySummary summary) async {
    final orch = _activeOrchestrator;
    if (orch != null) {
      orch.workCount++;
      await orch._completer.future;
    }
  }

  @override
  Future<List<domain.WeeklySummary>> getWeeklySummariesForMonth(
    String month,
  ) async => [];

  @override
  Future<domain.MonthlySummary?> getMonthlySummary(String month) async => null;

  @override
  Future<void> upsertMonthlySummary(domain.MonthlySummary summary) async {}
}

GuardTestOrchestrator? _activeOrchestrator;
