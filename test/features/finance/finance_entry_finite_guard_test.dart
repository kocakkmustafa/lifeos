// Candidate tests for the finite-amount guard. UNRUN: no SDK was invoked.
// Callback recordings below prove boundary calls, not real Hive/Drift/Brain
// storage durability, transactionality or multi-sink idempotency (AD06).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

class _CaptureToFinance implements QuickCaptureSinks {
  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async {
    await addFinance('expense', amount, note, date);
    await brainIngest(CaptureType.expense, amount, date);
  }

  _CaptureToFinance(this.finance);
  final FinanceEntryService finance;
  final financeCalls = <double>[];
  final brainCalls = <double>[];
  final otherCalls = <String>[];

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) async {
    financeCalls.add(amount);
    await finance.record(type: type, amount: amount, note: note, date: date);
  }

  @override
  Future<void> brainIngest(
    CaptureType type,
    double amount,
    DateTime date,
  ) async {
    brainCalls.add(amount);
  }

  @override
  Future<void> addHealthEntry(
    String type,
    double value,
    String? unit,
    DateTime date,
  ) async {
    otherCalls.add('health');
  }

  @override
  Future<void> setMood(int mood, DateTime date) async {
    otherCalls.add('mood');
  }
}

void main() {
  final nonfinite = <({String name, double value})>[
    (name: 'positive infinity', value: double.infinity),
    (name: 'negative infinity', value: double.negativeInfinity),
    (name: 'NaN', value: double.nan),
  ];
  const types = [
    FinanceEntryType.expense,
    FinanceEntryType.income,
    FinanceEntryType.savings,
    FinanceEntryType.investmentAllocation,
  ];

  for (final invalid in nonfinite) {
    test(
      'record rejects ${invalid.name} before either persistence callback for all entry types',
      () async {
        final hive = <DailyFinanceEntry>[];
        final drift = <FinanceTransaction>[];
        final service = FinanceEntryService(
          (entry) async {
            hive.add(entry);
          },
          (transaction) async {
            drift.add(transaction);
          },
        );
        for (final type in types) {
          await expectLater(
            service.record(type: type, amount: invalid.value),
            throwsA(isA<ArgumentError>()),
          );
        }
        expect(hive, isEmpty);
        expect(drift, isEmpty);
      },
    );
  }

  // Finite zero/negative amounts are already accepted by this lower-level
  // service. The new guard must not silently introduce a positive-only rule
  // or round/truncate otherwise finite values.
  for (final amount in [0.0, -12.345, 12.345, 1e308]) {
    test(
      'record preserves the existing finite amount contract for $amount',
      () async {
        final hive = <DailyFinanceEntry>[];
        final drift = <FinanceTransaction>[];
        final service = FinanceEntryService(
          (entry) async {
            hive.add(entry);
          },
          (transaction) async {
            drift.add(transaction);
          },
        );
        final id = await service.record(
          type: FinanceEntryType.expense,
          amount: amount,
          note: 'Synthetic finite boundary',
          targetAssetId: 'synthetic-asset',
          date: DateTime(2026, 10, 20, 16, 45),
        );
        expect(hive, hasLength(1));
        expect(drift, hasLength(1));
        expect(hive.single.id, id);
        expect(drift.single.id, id);
        expect(hive.single.amount, amount);
        expect(drift.single.amount, amount);
        expect(hive.single.date, DateTime(2026, 10, 20));
        expect(drift.single.date, '2026-10-20');
        expect(hive.single.targetAssetId, 'synthetic-asset');
        expect(drift.single.category, 'general');
        expect(drift.single.note, 'Synthetic finite boundary');
      },
    );
  }

  test(
    'a nonfinite rejection does not prevent a subsequent valid record',
    () async {
      final hive = <DailyFinanceEntry>[];
      final drift = <FinanceTransaction>[];
      final service = FinanceEntryService(
        (entry) async {
          hive.add(entry);
        },
        (transaction) async {
          drift.add(transaction);
        },
      );
      await expectLater(
        service.record(type: FinanceEntryType.expense, amount: double.nan),
        throwsA(isA<ArgumentError>()),
      );
      final id = await service.record(
        type: FinanceEntryType.expense,
        amount: 45.67,
      );
      expect(hive.single.id, id);
      expect(drift.single.id, id);
      expect(hive.single.amount, 45.67);
      expect(drift.single.amount, 45.67);
    },
  );

  for (final type in [CaptureType.expense, CaptureType.income]) {
    test(
      'existing $type capture guard stops nonfinite values before finance or Brain callbacks',
      () async {
        final hive = <DailyFinanceEntry>[];
        final drift = <FinanceTransaction>[];
        final service = FinanceEntryService(
          (entry) async {
            hive.add(entry);
          },
          (transaction) async {
            drift.add(transaction);
          },
        );
        final sinks = _CaptureToFinance(service);
        final apply = QuickCaptureApplyService(sinks);
        final day = DateTime(2026, 10, 20);
        final entries = [
          for (final invalid in nonfinite)
            CapturedEntry(
              type: type,
              raw: 'Synthetic TRY record',
              amount: invalid.value,
            ),
        ];
        expect(await apply.apply(entries, day, currencyCode: 'TRY'), 0);
        expect(sinks.financeCalls, isEmpty);
        expect(hive, isEmpty);
        expect(drift, isEmpty);
        expect(sinks.brainCalls, isEmpty);
        expect(sinks.otherCalls, isEmpty);

        // Positive control uses identical type/currency routing. Rejection
        // above must not pass merely because all finance routing is disabled.
        expect(
          await apply.apply(
            [
              CapturedEntry(
                type: type,
                raw: 'Synthetic TRY record',
                amount: 7.25,
              ),
            ],
            day,
            currencyCode: 'TRY',
          ),
          1,
        );
        expect(sinks.financeCalls, [7.25]);
        expect(hive.single.amount, 7.25);
        expect(drift.single.amount, 7.25);
        expect(hive.single.id, drift.single.id);
        expect(
          sinks.brainCalls,
          type == CaptureType.expense ? [7.25] : isEmpty,
        );
        expect(sinks.otherCalls, isEmpty);
      },
    );
  }
}
