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

/// Hiçbir mükerrer bulunmayan dedup — bu test zincirin GEÇERLİ satırları
/// olduğu gibi uyguladığını doğrular, mükerrer-mantığı zaten WP2'de
/// (import_apply_service_test.dart) kapsandı.
class _NoDupDedup implements ImportDedupSource {
  @override
  Future<bool> financeExists(
    DateTime day,
    double amount, {
    required bool isExpense,
  }) async => false;

  @override
  Future<int> financeCount(
    DateTime day,
    double amount, {
    required bool isExpense,
  }) async => 0;

  @override
  Future<bool> assetRecordExists(
    String assetId,
    DateTime day,
    double? amount,
  ) async => false;

  @override
  Future<bool> routineLogExists(String routineId, DateTime day) async => false;
}

/// mühür P1-1 — GERÇEK DB'yi taklit eden dedup: yalnız [_CrashingSinks]
/// başarıyla yazdığı satırları "var" sayar (bir gerçek Drift dedup sorgusu
/// da tam olarak böyle davranır — kısmi-apply sonrası önceki satırlar artık
/// DB'de gerçekten mevcuttur).
class _RecordingDedup implements ImportDedupSource {
  final Set<String> writtenFinance = {};

  static String _key(DateTime day, double amount, bool isExpense) =>
      '${day.toIso8601String()}|$amount|$isExpense';

  final Map<String, int> _counts = {};

  void markFinanceWritten(
    DateTime day,
    double amount, {
    bool isExpense = true,
  }) {
    final k = _key(day, amount, isExpense);
    writtenFinance.add(k);
    _counts[k] = (_counts[k] ?? 0) + 1;
  }

  @override
  Future<bool> financeExists(
    DateTime day,
    double amount, {
    required bool isExpense,
  }) async => writtenFinance.contains(_key(day, amount, isExpense));

  @override
  Future<int> financeCount(
    DateTime day,
    double amount, {
    required bool isExpense,
  }) async => _counts[_key(day, amount, isExpense)] ?? 0;

  @override
  Future<bool> assetRecordExists(
    String assetId,
    DateTime day,
    double? amount,
  ) async => false;

  @override
  Future<bool> routineLogExists(String routineId, DateTime day) async => false;
}

/// [failAtCall]'ıncı `addFinance` çağrısında istisna fırlatır — bir apply
/// döngüsünün ORTASINDA kesilmesini simüle eder (ör. gerçek cihazda uygulama
/// arkaplana atılıp DB bağlantısı düşmesi). Başarıyla yazılan her satırı
/// [dedup]'a "artık DB'de var" olarak işaretler — [ImportScreen._apply]'ın
/// catch bloğunun neden retry'dan ÖNCE planı yeniden hesapladığını (mühür
/// P1-1) bu ikisi birlikte kanıtlar.
class _CrashingSinks implements ImportSinks {
  _CrashingSinks(this.dedup, {required this.failAtCall});
  final _RecordingDedup dedup;
  final int failAtCall;
  int calls = 0;
  final List<Map<String, dynamic>> financeCalls = [];

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? category,
    String? note,
    DateTime date,
  ) async {
    calls++;
    if (calls == failAtCall) {
      throw Exception('simulated mid-batch crash at call $calls');
    }
    financeCalls.add({'type': type, 'amount': amount, 'date': date});
    dedup.markFinanceWritten(date, amount, isExpense: type == 'expense');
  }

  @override
  Future<void> financeCell(double amount, DateTime date) async {}

  @override
  Future<void> setMood(int mood, DateTime date, {String? note}) async {}

  @override
  Future<void> addAssetRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    String note = '',
  }) async {}

  @override
  Future<void> markRoutineDay(
    String routineId,
    DateTime day, {
    required bool done,
    String? note,
  }) async {}
}

void main() {
  late _FakeSinks sinks;
  late ImportApplyService service;

  setUp(() {
    sinks = _FakeSinks();
    service = ImportApplyService(sinks, _NoDupDedup());
  });

  test(
    'Daylio: parseDaylio → planImport → apply — mood satırları yazılır',
    () async {
      const content =
          'full_date,date,weekday,time,mood,activities,note_title,note\n'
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
    },
  );

  test('Fuelio: parseFuelio → planImport(targetAssetId) → apply — fuel+cost '
      'araç hedefiyle yazılır', () async {
    const content =
        '## Vehicle\n'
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

    final plan = await service.planImport(
      report.rows,
      targetAssetId: 'asset-1',
    );
    final result = await service.apply(plan);

    expect(result.written, 2);
    expect(sinks.assetCalls, hasLength(2));
    expect(sinks.assetCalls.every((c) => c['assetId'] == 'asset-1'), isTrue);
    expect(result.byKind[ImportRowKind.fuelRecord], 1);
    expect(result.byKind[ImportRowKind.costRecord], 1);
    final costCall = sinks.assetCalls.firstWhere((c) => c['type'] == 'service');
    expect(costCall['amount'], 250.0);
  });

  test('Loop (wide): parseLoop → planImport(kısmi routineIdByHabit) — '
      'eşlenmeyen habit noTarget sayılır', () async {
    const content =
        'Date,Meditasyon,Koşu\n'
        '2026-07-01,YES_MANUAL,SKIP\n'
        '2026-07-02,NO,YES_AUTO\n';

    final report = parseLoop({'Checkmarks.csv': content});
    expect(report.format, 'loopHabits');
    expect(report.errors, isEmpty);
    expect(
      report.rows,
      hasLength(3),
    ); // Meditasyon/07-01, Koşu/07-01, Koşu/07-02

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

  test('mühür P1-1 — kısmi apply sonrası planı yeniden hesaplayıp retry '
      'edince hiçbir satır İKİ kez yazılmaz', () async {
    final rows = [
      ImportRow(
        kind: ImportRowKind.financeExpense,
        date: DateTime(2026, 7, 1),
        sourceLine: 1,
        amount: 100.0,
      ),
      ImportRow(
        kind: ImportRowKind.financeExpense,
        date: DateTime(2026, 7, 2),
        sourceLine: 2,
        amount: 200.0,
      ),
      ImportRow(
        kind: ImportRowKind.financeExpense,
        date: DateTime(2026, 7, 3),
        sourceLine: 3,
        amount: 300.0,
      ),
    ];

    final crashDedup = _RecordingDedup();
    final crashSinks = _CrashingSinks(crashDedup, failAtCall: 3);
    final crashService = ImportApplyService(crashSinks, crashDedup);

    // 1) İlk apply: satır 1 ve 2 başarıyla yazılır, satır 3'te İSTİSNA fırlar
    // (apply() döngüsü orada durur — 3. satır hiç yazılmadı).
    final plan1 = await crashService.planImport(rows);
    await expectLater(crashService.apply(plan1), throwsException);
    expect(crashSinks.financeCalls, hasLength(2));

    // 2) ImportScreen._apply'ın catch bloğunun yaptığı gibi: planı ZORLA
    // yeniden hesapla. Dedup artık 1. ve 2. satırı "yazılmış" görüyor →
    // onlar `duplicate`'e döner, yalnız 3. satır hâlâ `apply`'dır.
    final plan2 = await crashService.planImport(rows);
    final decisions = plan2.items.map((i) => i.decision).toList();
    expect(decisions[0], ImportRowDecision.duplicate);
    expect(decisions[1], ImportRowDecision.duplicate);
    expect(decisions[2], ImportRowDecision.apply);

    // 3) Retry (varsayılan includeDuplicates=false): yalnız kalan (3.) satır
    // yazılır — 1. ve 2. satır İKİNCİ kez YAZILMAZ (ikizleme yok).
    final result2 = await crashService.apply(plan2);
    expect(result2.written, 1);
    expect(result2.skippedDuplicates, 2);

    // Toplamda her satır TAM OLARAK bir kez yazıldı — tekillik kanıtlandı.
    expect(crashSinks.financeCalls, hasLength(3));
    expect(crashSinks.financeCalls.map((c) => c['amount']).toSet(), {
      100.0,
      200.0,
      300.0,
    });
  });
}
