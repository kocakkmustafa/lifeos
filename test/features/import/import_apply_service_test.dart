// v2 L6 WP2 — ImportApplyService sözleşmesi: kind-bazlı yönlendirme,
// mükerrer-koruması (mood HARİÇ), noTarget sayaçları, gün-normalize tarih.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import '../../helpers/health_value_gate_fake.dart';

class _FakeSinks implements ImportSinks {
  final List<Map<String, dynamic>> financeCalls = [];
  final List<Map<String, dynamic>> financeCellCalls = [];
  final List<Map<String, dynamic>> moodCalls = [];
  final List<Map<String, dynamic>> assetCalls = [];
  final List<Map<String, dynamic>> routineCalls = [];

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? category,
    String? note,
    DateTime date,
  ) async {
    financeCalls.add({
      'type': type,
      'amount': amount,
      'category': category,
      'note': note,
      'date': date,
    });
  }

  @override
  Future<void> financeCell(double amount, DateTime date) async {
    financeCellCalls.add({'amount': amount, 'date': date});
  }

  @override
  Future<void> setMood(int mood, DateTime date, {String? note}) async {
    moodCalls.add({'mood': mood, 'date': date, 'note': note});
  }

  @override
  Future<void> addAssetRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    String note = '',
  }) async {
    assetCalls.add({
      'assetId': assetId,
      'type': type,
      'amount': amount,
      'date': date,
      'odometerKm': odometerKm,
      'note': note,
    });
  }

  @override
  Future<void> markRoutineDay(
    String routineId,
    DateTime day, {
    required bool done,
    String? note,
  }) async {
    routineCalls.add({
      'routineId': routineId,
      'day': day,
      'done': done,
      'note': note,
    });
  }
}

/// The account changes right after the first row.
class _SwitchingSinks extends _FakeSinks {
  @override
  Future<void> setMood(int mood, DateTime date, {String? note}) async {
    await super.setMood(mood, date, note: note);
    ScopeService.setCurrentUserId('someone-else');
  }
}

class _FakeDedup implements ImportDedupSource {
  bool financeDup = false;
  bool assetDup = false;
  bool routineDup = false;

  /// Tür başına mevcut kayıt sayısı (D12 sayaç testi); null → [financeDup] (true = hepsi var).
  int? existingExpenses;
  int? existingIncomes;
  final List<bool> financeQueries = [];

  @override
  Future<bool> financeExists(
    DateTime day,
    double amount, {
    required bool isExpense,
  }) async => (await financeCount(day, amount, isExpense: isExpense)) > 0;

  @override
  Future<int> financeCount(
    DateTime day,
    double amount, {
    required bool isExpense,
  }) async {
    financeQueries.add(isExpense);
    final c = isExpense ? existingExpenses : existingIncomes;
    return c ?? (financeDup ? 1 << 20 : 0);
  }

  @override
  Future<bool> assetRecordExists(
    String assetId,
    DateTime day,
    double? amount,
  ) async => assetDup;

  @override
  Future<bool> routineLogExists(String routineId, DateTime day) async =>
      routineDup;
}

void main() {
  late _FakeSinks sinks;
  late _FakeDedup dedup;
  late ImportApplyService service;

  setUp(() {
    sinks = _FakeSinks();
    dedup = _FakeDedup();
    service = ImportApplyService(sinks, dedup);
  });

  ImportRow expenseRow({DateTime? date}) => ImportRow(
    kind: ImportRowKind.financeExpense,
    date: date ?? DateTime(2026, 7, 20),
    sourceLine: 1,
    amount: 150.0,
    category: 'market',
    note: 'kaynak notu',
  );

  ImportRow incomeRow() => ImportRow(
    kind: ImportRowKind.financeIncome,
    date: DateTime(2026, 7, 20),
    sourceLine: 2,
    amount: 5000.0,
  );

  ImportRow moodRow({String? note}) => ImportRow(
    kind: ImportRowKind.mood,
    date: DateTime(2026, 7, 20),
    sourceLine: 3,
    mood: 4,
    note: note,
  );

  ImportRow fuelRow() => ImportRow(
    kind: ImportRowKind.fuelRecord,
    date: DateTime(2026, 7, 20),
    sourceLine: 4,
    amount: 800.0,
    odometerKm: 45000,
    recordType: 'fuel',
    note: '35 litre',
  );

  ImportRow habitRow({
    bool? done,
    String habitName = 'Meditasyon',
    String? note,
  }) => ImportRow(
    kind: ImportRowKind.habitCheck,
    date: DateTime(2026, 7, 20),
    sourceLine: 5,
    habitName: habitName,
    habitDone: done,
    note: note,
  );

  test('expense: finans + korelasyon köprü hücresi birlikte yazılır', () async {
    final plan = await service.planImport([expenseRow()]);
    final result = await service.apply(plan);

    expect(result.written, 1);
    expect(sinks.financeCalls.single['type'], 'expense');
    expect(sinks.financeCalls.single['amount'], 150.0);
    expect(sinks.financeCalls.single['category'], 'market');
    expect(sinks.financeCellCalls, hasLength(1));
    expect(sinks.financeCellCalls.single['amount'], 150.0);
  });

  test('L2-173: without the consent the moods of a file are left out, the '
      'rest is written; asked once', () async {
    final asked = bindFakeHealthGate();
    final plan = await service.planImport([
      moodRow(),
      expenseRow(),
      moodRow(note: 'x'),
      incomeRow(),
    ]);
    final r = await service.apply(plan);
    expect(r.written, 2);
    expect(sinks.moodCalls, isEmpty);
    expect(sinks.financeCalls, hasLength(2));
    expect(asked.asked, hasLength(1));
    await service.apply(await service.planImport([incomeRow()]));
    expect(asked.asked, hasLength(1));
  });

  test('income: köprü hücresi YAZILMAZ (yalnız finans)', () async {
    final plan = await service.planImport([incomeRow()]);
    final result = await service.apply(plan);

    expect(result.written, 1);
    expect(sinks.financeCalls.single['type'], 'income');
    expect(sinks.financeCellCalls, isEmpty);
  });

  test('duplicate: varsayılan atlanır ve sayılır, sink çağrılmaz', () async {
    dedup.financeDup = true;
    final plan = await service.planImport([expenseRow()]);
    final result = await service.apply(plan);

    expect(result.written, 0);
    expect(result.skippedDuplicates, 1);
    expect(sinks.financeCalls, isEmpty);
  });

  test('includeDuplicates=true: mükerrer satır da yazılır', () async {
    dedup.financeDup = true;
    final plan = await service.planImport([expenseRow()]);
    final result = await service.apply(plan, includeDuplicates: true);

    expect(result.written, 1);
    expect(result.skippedDuplicates, 0);
    expect(sinks.financeCalls, hasLength(1));
  });

  test(
    'fuelRecord: targetAssetId verilmezse noTarget sayılır, yazılmaz',
    () async {
      final plan = await service.planImport([fuelRow()]);
      final result = await service.apply(plan);

      expect(result.written, 0);
      expect(result.skippedNoTarget, 1);
      expect(sinks.assetCalls, isEmpty);
    },
  );

  test(
    'fuelRecord: targetAssetId verilirse doğru assetId ile yazılır',
    () async {
      final plan = await service.planImport([
        fuelRow(),
      ], targetAssetId: 'asset-1');
      final result = await service.apply(plan);

      expect(result.written, 1);
      expect(sinks.assetCalls.single['assetId'], 'asset-1');
      expect(sinks.assetCalls.single['type'], 'fuel');
      expect(sinks.assetCalls.single['odometerKm'], 45000);
    },
  );

  test('habitCheck: habitName haritada yoksa noTarget sayılır', () async {
    final plan = await service.planImport([habitRow()]);
    final result = await service.apply(plan);

    expect(result.written, 0);
    expect(result.skippedNoTarget, 1);
    expect(sinks.routineCalls, isEmpty);
  });

  test(
    'habitCheck: habitDone=false → markRoutineDay done:false (skip yolu)',
    () async {
      final plan = await service.planImport(
        [habitRow(done: false)],
        routineIdByHabit: {'Meditasyon': 'routine-1'},
      );
      final result = await service.apply(plan);

      expect(result.written, 1);
      expect(sinks.routineCalls.single['done'], isFalse);
    },
  );

  // v2 L-034/L-035 — parser'ın topladığı not sink imzasında YOKTU; metin
  // sessizce atılıyordu. Sözleşme testi: not uçtan uca taşınmalı.
  test('mood: Daylio günlük metni setMood ile birlikte taşınır', () async {
    final plan = await service.planImport([moodRow(note: 'güzel bir gün')]);
    await service.apply(plan);

    expect(sinks.moodCalls.single['note'], 'güzel bir gün');
  });

  test('a change of account leaves out the rest of the file', () async {
    addTearDown(() => ScopeService.setCurrentUserId(null));
    final changing = _SwitchingSinks();
    final plan = await service.planImport([moodRow(), moodRow(), moodRow()]);
    await expectLater(
      ImportApplyService(changing, _FakeDedup()).apply(plan),
      throwsA(isA<ImportAccountChanged>()),
    );
    expect(changing.moodCalls, hasLength(1));
  });

  test('mood: not yoksa null taşınır (uydurma yok)', () async {
    final plan = await service.planImport([moodRow()]);
    await service.apply(plan);

    expect(sinks.moodCalls.single['note'], isNull);
  });

  test('habitCheck: Loop gün notu markRoutineDay ile taşınır', () async {
    final plan = await service.planImport(
      [habitRow(note: 'yoğun gün')],
      routineIdByHabit: {'Meditasyon': 'routine-1'},
    );
    await service.apply(plan);

    expect(sinks.routineCalls.single['note'], 'yoğun gün');
  });

  test('habitCheck: atlanan günde de not korunur', () async {
    final plan = await service.planImport(
      [habitRow(done: false, note: 'hastaydım')],
      routineIdByHabit: {'Meditasyon': 'routine-1'},
    );
    await service.apply(plan);

    expect(sinks.routineCalls.single['done'], isFalse);
    expect(sinks.routineCalls.single['note'], 'hastaydım');
  });

  test('habitCheck: habitDone null → varsayılan done:true', () async {
    final plan = await service.planImport(
      [habitRow()],
      routineIdByHabit: {'Meditasyon': 'routine-1'},
    );
    await service.apply(plan);

    expect(sinks.routineCalls.single['done'], isTrue);
  });

  test('habitCheck: tek dosyada birden çok habitName — haritada olan yazılır, '
      'olmayan noTarget sayılır', () async {
    final plan = await service.planImport(
      [habitRow(habitName: 'Meditasyon'), habitRow(habitName: 'Koşu')],
      routineIdByHabit: {'Meditasyon': 'routine-1'}, // Koşu haritada YOK
    );
    final result = await service.apply(plan);

    expect(result.written, 1);
    expect(result.skippedNoTarget, 1);
    expect(sinks.routineCalls, hasLength(1));
    expect(sinks.routineCalls.single['routineId'], 'routine-1');
  });

  test(
    'mood: dedup kaynağı ASLA duplicate saymaz (financeDup=true olsa da)',
    () async {
      dedup.financeDup = true;
      dedup.assetDup = true;
      dedup.routineDup = true;
      final plan = await service.planImport([moodRow()]);
      final result = await service.apply(plan);

      expect(result.written, 1);
      expect(result.skippedDuplicates, 0);
      expect(sinks.moodCalls.single['mood'], 4);
    },
  );

  test('byKind sayaçları kind başına doğru sayar', () async {
    final plan = await service.planImport([
      expenseRow(),
      incomeRow(),
      moodRow(),
    ]);
    final result = await service.apply(plan);

    expect(result.byKind[ImportRowKind.financeExpense], 1);
    expect(result.byKind[ImportRowKind.financeIncome], 1);
    expect(result.byKind[ImportRowKind.mood], 1);
  });

  test('tarih gün-normalize edilmiş halde sink\'e aynen gider', () async {
    final withTime = DateTime(2026, 7, 20, 14, 33, 10);
    final plan = await service.planImport([expenseRow(date: withTime)]);
    await service.apply(plan);

    expect(sinks.financeCalls.single['date'], DateTime(2026, 7, 20));
  });

  group('D17 tür dahil dedup + D12 sayaçlı dedup', () {
    test('D17 negatif: aynı gün+tutar FARKLI tür mükerrer sayılmaz', () async {
      dedup.existingExpenses = 1; // DB'de yalnız gider var
      dedup.existingIncomes = 0;
      final plan = await service.planImport([
        ImportRow(
          kind: ImportRowKind.financeIncome,
          date: DateTime(2026, 7, 20),
          sourceLine: 1,
          amount: 150.0,
        ),
      ]);
      expect(plan.items.single.decision, ImportRowDecision.apply);
      expect(dedup.financeQueries, [false]); // gelir türüyle sorgulandı
    });

    test('D17 pozitif: aynı tür+gün+tutar mükerrer kalır', () async {
      dedup.existingExpenses = 1;
      final plan = await service.planImport([expenseRow()]);
      expect(plan.items.single.decision, ImportRowDecision.duplicate);
      expect(plan.items.single.reason, 'duplicateFinance');
      expect(dedup.financeQueries, [true]);
    });

    test('D12 N=3 özdeş satır, M=1 kayıt → yalnız 2 yeni', () async {
      dedup.existingExpenses = 1;
      final plan = await service.planImport([
        expenseRow(),
        expenseRow(),
        expenseRow(),
      ]);
      expect(plan.items.map((i) => i.decision).toList(), [
        ImportRowDecision.duplicate,
        ImportRowDecision.apply,
        ImportRowDecision.apply,
      ]);
      final result = await service.apply(plan);
      expect(result.written, 2);
      expect(result.skippedDuplicates, 1);
    });

    test(
      'D12 N=2, M=0 → ikisi de yeni; N=2, M=2 → ikisi de mükerrer',
      () async {
        dedup.existingExpenses = 0;
        var plan = await service.planImport([expenseRow(), expenseRow()]);
        expect(
          plan.items.every((i) => i.decision == ImportRowDecision.apply),
          isTrue,
        );
        dedup.existingExpenses = 2;
        plan = await service.planImport([expenseRow(), expenseRow()]);
        expect(
          plan.items.every((i) => i.decision == ImportRowDecision.duplicate),
          isTrue,
        );
      },
    );

    test('D12 sayaç tür başına ayrı: gider M=1 gelire sızmaz', () async {
      dedup.existingExpenses = 1;
      dedup.existingIncomes = 0;
      final inc = ImportRow(
        kind: ImportRowKind.financeIncome,
        date: DateTime(2026, 7, 20),
        sourceLine: 3,
        amount: 150.0,
      );
      final plan = await service.planImport([expenseRow(), inc, expenseRow()]);
      expect(plan.items.map((i) => i.decision).toList(), [
        ImportRowDecision.duplicate,
        ImportRowDecision.apply,
        ImportRowDecision.apply,
      ]);
    });

    test('satır bazlı "yine de ekle" (#244) sayaçla bozulmaz', () async {
      dedup.existingExpenses = 2;
      final plan = await service.planImport([expenseRow(), expenseRow()]);
      final result = await service.apply(plan, includeDuplicateIndexes: {1});
      expect(result.written, 1);
      expect(result.skippedDuplicates, 1);
    });
  });
}
