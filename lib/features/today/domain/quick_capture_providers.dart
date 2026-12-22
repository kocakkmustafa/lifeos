import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_spending_fanout.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureType;
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';

/// v2 L3 — apply-service'in PROD kablolaması: sink'ler, kullanıcının zaten
/// gördüğü yüzeylerin gerçek notifier'larına bağlanır (Today-Hive finans +
/// sağlık girişleri, mood beyin denetleyicisi, korelasyon köprüsü).
class _RiverpodSinks implements QuickCaptureSinks {
  _RiverpodSinks(this._ref, this._brain, this._mood);
  final Ref _ref;
  final BrainService _brain;
  final MoodBrainController _mood;

  static DateTime _bucket(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) async {
    // Tek-yazar köprü (L4.0): Hive (Today şeridi) + Drift (hub/bütçe) birlikte.
    await _ref
        .read(financeEntryServiceProvider)
        .record(type: type, amount: amount, note: note, date: date);
  }

  @override
  Future<void> addHealthEntry(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  ) async {
    final day = _bucket(date);
    await _ref
        .read(healthEntriesProvider(day).notifier)
        .addEntry(
          DailyEntry(
            date: day,
            trackerType: trackerType,
            value: value,
            unit: unit,
            source: 'quick_capture',
          ),
        );
  }

  @override
  Future<void> setMood(int mood, DateTime date) =>
      _mood.submitMoodOnly(mood, date);

  @override
  Future<void> brainIngest(CaptureType type, double amount, DateTime date) =>
      CaptureBrainBridge.fromService(_brain).ingest(type, amount, date);

  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async {
    final fanout = FinanceSpendingFanout(
      service: _ref.read(financeEntryServiceProvider),
      journal: FinanceBridgeJournal(),
      brain: (value, day, id) => CaptureBrainBridge.fromService(
        _brain,
      ).ingest(CaptureType.expense, value, day, mutationId: id),
    );
    // Restart repair: finish this owner's interrupted fan-outs first.
    await fanout.repair();
    await fanout.record(amount: amount, note: note, date: date);
  }
}

/// LIFE-UI-11: silme API'sinin PROD kablolaması (yazma yoluyla aynı depolar).
class _RiverpodEraseStores implements CaptureEraseStores {
  _RiverpodEraseStores(this._ref);
  final Ref _ref;

  @override
  Future<List<DailyEntry>> healthEntries(DateTime day) async {
    final repo = _ref.read(dailyEntryRepositoryProvider);
    await repo.ensureBoxOpen();
    return repo.listEntriesByDate(day);
  }

  @override
  Future<void> deleteHealthEntry(String id, DateTime day) =>
      _ref.read(healthEntriesProvider(day).notifier).deleteEntry(id);

  @override
  Future<List<DailyFinanceEntry>> financeEntries(DateTime day) async {
    final repo = _ref.read(financeRepoProvider);
    await repo.ensureBoxOpen();
    return repo.listEntriesByDate(day);
  }

  @override
  Future<void> deleteFinanceEntry(
    String id,
    DateTime day, {
    void Function()? beforeWrite,
  }) async {
    // Önce Drift (koruma kancası bekleyen manuel niyeti iptal eder), sonra Hive.
    // Her alt yazma kapsamı kendi çözer: denetim yazmadan hemen önce, arada
    // await olmadan (`_ref.read` ve çağrı aynı eşzamanlı adımda).
    beforeWrite?.call();
    await _ref.read(financeWriteRepositoryProvider).softDeleteTransaction(id);
    beforeWrite?.call();
    await _ref.read(financeEntriesProvider(day).notifier).deleteEntry(id);
    beforeWrite?.call();
    await FinanceBridgeJournal().remove(id, FinanceOwner.capture());
  }

  @override
  Future<bool> journalHas(String id) async {
    final row = await FinanceBridgeJournal().row(id);
    return row != null &&
        FinanceOwnerEnvelope.owns(row, FinanceOwner.capture().ref);
  }

  @override
  String spendingCellId(DateTime day) {
    final k =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    return 'spending:${FinanceOwner.capture().ref}:$k';
  }

  @override
  Future<Cell?> brainCell(String id) =>
      _ref.read(brainServiceProvider).repo.cellById(id);

  @override
  Future<void> putBrainCell(Cell cell) async {
    final brain = _ref.read(brainServiceProvider);
    await brain.repo.upsertCell(cell);
    await brain.indexAndLink(cell);
  }

  @override
  Future<void> removeBrainCellLocked(String id) async {
    final brain = _ref.read(brainServiceProvider);
    final repo = brain.repo;
    if (repo case final BrainLockedRemoval locked) {
      await locked.removeCellLocked(id);
    } else {
      // Kayıt kilidi tutuluyor: korumalı removeCell kendini kilitlerdi.
      throw StateError('Brain repository lacks locked removal ($id)');
    }
    try {
      await brain.index.remove(id); // türev önbellek
    } catch (_) {}
  }

  @override
  Future<void> removeBrainCell(String id) async {
    final brain = _ref.read(brainServiceProvider);
    await brain.repo.removeCell(id);
    try {
      await brain.index.remove(id); // türev önbellek
    } catch (_) {}
  }

  @override
  Future<void> removeCandidate(String id, String ownerRef) =>
      _ref.read(captureCandidateStoreProvider).remove(id, ownerRef: ownerRef);

  @override
  Future<bool> bloodworkExists(String id) async =>
      (await _ref.read(healthWriteRepositoryProvider).getBloodworkEntries())
          .any((e) => e['id'] == id);

  @override
  Future<void> deleteBloodworkEntry(String id) =>
      _ref.read(healthWriteRepositoryProvider).deleteBloodworkEntry(id);
}

final captureRecordEraserProvider = Provider<CaptureRecordEraser>(
  (ref) => CaptureRecordEraser(_RiverpodEraseStores(ref)),
);

final quickCaptureApplyProvider = Provider<QuickCaptureApplyService>(
  (ref) => QuickCaptureApplyService(
    _RiverpodSinks(
      ref,
      ref.watch(brainServiceProvider),
      ref.watch(moodBrainControllerProvider),
    ),
  ),
);

/// LIFE-P0-03: aday deposu + mevcut yüzeyler tek onaydan yazılır.
final captureCommitProvider = Provider<CaptureCommitService>(
  (ref) => CaptureCommitService(
    store: ref.watch(captureCandidateStoreProvider),
    legacy: ref.watch(quickCaptureApplyProvider),
    pastMood: (day) async =>
        day.isBefore(captureDaysBefore(ref.read(clockProvider).now(), 0))
        ? await ref.read(moodBrainControllerProvider).moodOn(day)
        : null,
  ),
);

/// Aday kayıtların sahibi: oturum kapsamından (misafir ya da hesap) türer;
/// finans A/1 kararıyla aynı değerler (`guest` / `acct:<scope>`).
String currentCaptureOwnerRef() =>
    FinanceOwnerRefs.forScope(ScopeService.currentScope());
