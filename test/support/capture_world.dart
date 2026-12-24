// LIFE-UI-11 — testler için bellek dünyası. Yazma GERÇEK CaptureCommitService + QuickCaptureApplyService
// ile yapılır; sink'ler üretimdeki biçimi (Hive girişi, Drift işlemi, AD-06
// günlüğü, beyin hücreleri) aynı bellek dünyasına yazar.
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

import 'in_memory_capture_candidate_store.dart';

final captureNow = DateTime(2026, 11, 8, 9);
final captureDay = DateTime(2026, 11, 8);
const captureOwner = 'guest';
const captureDayKey = '2026-11-08';
String get captureSpendingId =>
    'spending:${FinanceOwner.capture().ref}:$captureDayKey';

String _key(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class CaptureWorld implements QuickCaptureSinks, CaptureEraseStores {
  CaptureWorld({this.owner = captureOwner});

  /// Owner reference stamped on candidates and erase specs written here.
  final String owner;

  final health = <DailyEntry>[];
  final finance = <DailyFinanceEntry>[];
  final drift = <String>{};

  /// Amounts of soft-deleted Drift rows (production keeps the row itself).
  final softDeleted = <String, double>{};
  final journal = <String>{};
  final labs = <String, Map<String, dynamic>>{};
  final brain = InMemoryBrainRepository();
  final candidates = InMemoryCaptureCandidateStore();
  late final bridge = CaptureBrainBridge(brain, (_) async {});
  int _n = 0;
  int _tellings = 0;

  Future<int> get brainCount => brain.cellCount();

  Future<bool> get empty async =>
      health.isEmpty &&
      finance.isEmpty &&
      drift.isEmpty &&
      journal.isEmpty &&
      labs.isEmpty &&
      candidates.length == 0 &&
      await brainCount == 0;

  // ── yazma (üretim sink biçimi) ──
  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async {
    final id = 'fin-${_n++}';
    finance.add(
      DailyFinanceEntry(
        id: id,
        date: DateTime(date.year, date.month, date.day),
        type: 'expense',
        amount: amount,
        note: note,
      ),
    );
    drift.add(id);
    journal.add(id);
    await bridge.ingest(CaptureType.expense, amount, date, mutationId: id);
  }

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) async {
    final id = 'fin-${_n++}';
    finance.add(
      DailyFinanceEntry(
        id: id,
        date: DateTime(date.year, date.month, date.day),
        type: type,
        amount: amount,
        note: note,
      ),
    );
    drift.add(id);
  }

  @override
  Future<void> addHealthEntry(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  ) async => health.add(
    DailyEntry(
      id: 'h-${_n++}',
      date: DateTime(date.year, date.month, date.day),
      trackerType: trackerType,
      value: value,
      unit: unit,
      source: 'quick_capture',
    ),
  );

  @override
  Future<void> setMood(int mood, DateTime date) => brain.upsertCell(
    Cell(
      id: 'mood:${_key(date)}',
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: 'mood',
      label: 'Ruh hali',
      occurredAt: DateTime(date.year, date.month, date.day),
      recordedAt: captureNow,
      provenance: Provenance.userStated,
      data: {'value': mood, 'source': 'quick_capture'},
    ),
  );

  @override
  Future<void> brainIngest(CaptureType t, double a, DateTime d) =>
      bridge.ingest(t, a, d);

  // ── silme portları ──
  @override
  Future<List<DailyEntry>> healthEntries(DateTime day) async => [
    for (final e in health)
      if (e.date == DateTime(day.year, day.month, day.day)) e,
  ];
  @override
  Future<void> deleteHealthEntry(String id, DateTime day) async =>
      health.removeWhere((e) => e.id == id);
  @override
  Future<List<DailyFinanceEntry>> financeEntries(DateTime day) async => [
    for (final e in finance)
      if (e.date == DateTime(day.year, day.month, day.day)) e,
  ];
  @override
  Future<void> deleteFinanceEntry(
    String id,
    DateTime day, {
    void Function()? beforeWrite,
  }) async {
    // Üretimle aynı sıra: Drift, Hive, günlük; her alt yazmadan önce kanca.
    beforeWrite?.call();
    for (final e in finance.where((e) => e.id == id)) {
      softDeleted[id] = e.amount;
    }
    drift.remove(id);
    await Future<void>.value();
    beforeWrite?.call();
    finance.removeWhere((e) => e.id == id);
    await Future<void>.value();
    beforeWrite?.call();
    journal.remove(id);
  }

  @override
  Future<bool> journalHas(String id) async => journal.contains(id);
  @override
  Future<double?> financeAmount(String id) async => softDeleted[id];

  @override
  String spendingCellId(DateTime day) =>
      'spending:${FinanceOwner.capture().ref}:${_key(day)}';
  @override
  Future<Cell?> brainCell(String id) => brain.cellById(id);
  @override
  Future<void> putBrainCell(Cell cell) => brain.upsertCell(cell);
  @override
  Future<void> removeBrainCell(String id) => brain.removeCell(id);
  @override
  Future<void> removeBrainCellLocked(String id) => brain.removeCell(id);
  @override
  Future<void> removeCandidate(String id, String ownerRef) =>
      candidates.remove(id, ownerRef: ownerRef);
  @override
  Future<bool> bloodworkExists(String id) async => labs.containsKey(id);
  @override
  Future<void> deleteBloodworkEntry(String id) async => labs.remove(id);

  /// Metni gerçek onay→yazım yoluyla yazar; her yazılan adayın silme belirtimi.
  ///
  /// Each call is its own telling, one second after the one before (L2-040:
  /// the same draft confirmed twice is one capture; two tellings are two).
  Future<List<CaptureRecordSpec>> write(String text) async {
    final at = captureNow.add(Duration(seconds: _tellings++));
    final cands = [
      for (final c in parseCaptureCandidates(text, now: at))
        c.canPersist ? c : c.confirm(at),
    ];
    final r = await CaptureCommitService(
      store: candidates,
      legacy: QuickCaptureApplyService(this),
    ).commit(cands, day: captureDay, ownerRef: owner, currencyCode: 'TRY');
    return [
      for (var i = 0; i < cands.length; i++)
        if (r.outcomes[i] == CandidateWriteOutcome.written)
          CaptureRecordSpec(
            kind: eraseKindOf(cands[i].kind)!,
            day: captureDay,
            amount: cands[i].amount,
            raw: cands[i].raw,
            candidateId: r.ids[i],
            ownerRef: owner,
          ),
    ];
  }
}
