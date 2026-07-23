// v2 L6 WP3 T14 — parser → plan → apply zinciri UÇTAN UCA (UI'sız).
//
// WP1 parser'ları (Daylio/Fuelio/Loop) ile WP2 ImportApplyService birbirinden
// bağımsız test edilmişti (bkz. import_apply_service_test.dart); bu dosya
// ikisinin GERÇEKTEN birlikte çalıştığını doğrular — parser çıktısı,
// apply-service'in beklediği [ImportRow] sözleşmesine tam uyar mı?
//
// Sink/dedup fake'leri import_apply_service_test.dart'takiyle aynı desendir.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/import_parsers.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';

class _FakeSinks implements ImportSinks {
  final List<Map<String, dynamic>> financeCalls = [];
  final List<Map<String, dynamic>> financeCellCalls = [];
  final List<Map<String, dynamic>> moodCalls = [];
  final List<Map<String, dynamic>> assetCalls = [];
  final List<Map<String, dynamic>> routineCalls = [];

  @override
  Future<void> addFinance(String type, double amount, String? category,
      String? note, DateTime date) async {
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
  Future<void> setMood(int mood, DateTime date) async {
    moodCalls.add({'mood': mood, 'date': date});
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
  Future<void> markRoutineDay(String routineId, DateTime day,
      {required bool done}) async {
    routineCalls.add({'routineId': routineId, 'day': day, 'done': done});
  }
}

/// Hiçbir mükerrer bulunmayan dedup — bu test zincirin GEÇERLİ satırları
/// olduğu gibi uyguladığını doğrular, mükerrer-mantığı zaten WP2'de
/// (import_apply_service_test.dart) kapsandı.
class _NoDupDedup implements ImportDedupSource {
  @override
  Future<bool> financeExists(DateTime day, double amount) async => false;

  @override
  Future<bool> assetRecordExists(
          String assetId, DateTime day, double? amount) async =>
      false;

  @override
  Future<bool> routineLogExists(String routineId, DateTime day) async =>
      false;
}

void main() {
  late _FakeSinks sinks;
  late ImportApplyService service;

  setUp(() {
    sinks = _FakeSinks();
    service = ImportApplyService(sinks, _NoDupDedup());
  });

  test('Daylio: parseDaylio → planImport → apply — mood satırları yazılır',
      () async {
    const content = 'full_date,date,weekday,time,mood,activities,note_title,note\n'
        '2026-07-01,1 Jul,Wed,08:00,good,exercise | reading,,Great start\n'
        '2026-07-02,2 Jul,Thu,09:15,meh,,,\n';

    final report = parseDaylio(content);
    expect(report.format, 'daylio');
    expect(report.errors, isEmpty);
    expect(report.rows, hasLength(2));

    final plan = await service.planImport(report.rows);
    final result = await service.apply(plan);

    expect(result.written, 2);
    expect(result.byKind[ImportRowKind.mood], 2);
    expect(sinks.moodCalls, hasLength(2));
    expect(sinks.moodCalls[0]['mood'], 4); // good
    expect(sinks.moodCalls[1]['mood'], 3); // meh
  });

  test(
      'Fuelio: parseFuelio → planImport(targetAssetId) → apply — fuel+cost '
      'araç hedefiyle yazılır', () async {
    const content = '## Vehicle\n'
        'Name,Type\n'
        'My Car,Gasoline\n'
        '## Log\n'
        'Data,Odo (km),Fuel (L),Price (optional),VolumePrice,Notes (optional)\n'
        '2026-07-01,45000,35.5,,1.85,Fill-up\n'
        '## CostCategories\n'
        'CostTypeID,Name\n'
        '1,Service\n'
        '## Costs\n'
        'CostTitle,Date,Odo,CostTypeID,Notes,Cost,isTemplate\n'
        'Oil change,2026-07-05,45100,1,routine,250.0,0\n';

    final report = parseFuelio(content);
    expect(report.format, 'fuelio');
    expect(report.errors, isEmpty);
    expect(report.rows, hasLength(2));

    final plan =
        await service.planImport(report.rows, targetAssetId: 'asset-1');
    final result = await service.apply(plan);

    expect(result.written, 2);
    expect(sinks.assetCalls, hasLength(2));
    expect(sinks.assetCalls.every((c) => c['assetId'] == 'asset-1'), isTrue);
    expect(result.byKind[ImportRowKind.fuelRecord], 1);
    expect(result.byKind[ImportRowKind.costRecord], 1);
    final costCall =
        sinks.assetCalls.firstWhere((c) => c['type'] == 'service');
    expect(costCall['amount'], 250.0);
  });

  test(
      'Loop (wide): parseLoop → planImport(kısmi routineIdByHabit) — '
      'eşlenmeyen habit noTarget sayılır', () async {
    const content = 'Date,Meditasyon,Koşu\n'
        '2026-07-01,YES_MANUAL,SKIP\n'
        '2026-07-02,NO,YES_AUTO\n';

    final report = parseLoop({'Checkmarks.csv': content});
    expect(report.format, 'loopHabits');
    expect(report.errors, isEmpty);
    expect(report.rows, hasLength(3)); // Meditasyon/07-01, Koşu/07-01, Koşu/07-02

    // Yalnız Meditasyon eşlenmiş — Koşu haritada YOK (kısmi harita).
    final plan = await service.planImport(
      report.rows,
      routineIdByHabit: const {'Meditasyon': 'routine-1'},
    );
    final result = await service.apply(plan);

    expect(result.written, 1);
    expect(result.skippedNoTarget, 2);
    expect(sinks.routineCalls, hasLength(1));
    expect(sinks.routineCalls.single['routineId'], 'routine-1');
    expect(sinks.routineCalls.single['done'], isTrue); // YES_MANUAL
  });
}
