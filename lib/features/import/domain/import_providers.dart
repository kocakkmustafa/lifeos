import 'package:drift/drift.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/thing_rows.dart';
import 'package:lifeos/data/repositories/write/asset_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart'
    show OwnerAtWrite;
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/import/domain/pdf_graphics_text_reader.dart';
import 'package:lifeos/features/import/domain/pdf_text_extraction.dart';

/// v2 L6 WP2 — apply-service'in PROD kablolaması: sink'ler kullanıcının
/// zaten gördüğü GERÇEK yüzeylerin tek-yazar servislerine bağlanır
/// (quick_capture_providers.dart'taki _RiverpodSinks emsali).
class _RiverpodImportSinks
    implements ImportSinks, ImportFinanceBatchSink, ImportAssetRecordKeeper {
  _RiverpodImportSinks(this._ref, this._brain, this._mood);
  final Ref _ref;
  final BrainService _brain;
  final MoodBrainController _mood;

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? category,
    String? note,
    DateTime date,
  ) async {
    await _ref
        .read(financeEntryServiceProvider)
        .record(
          type: type,
          amount: amount,
          category: category,
          note: note,
          date: date,
        );
  }

  /// L2-043: all finance rows of the run as one unit (budget totals and the
  /// movements list never differ after a cut).
  @override
  Future<void> addFinanceBatch(
    String batchId,
    List<ImportFinanceLine> lines,
  ) async {
    await _ref.read(financeEntryServiceProvider).recordImportBatch(batchId, [
      for (final l in lines)
        (
          index: l.index,
          type: l.type,
          amount: l.amount,
          category: l.category,
          note: l.note,
          date: l.date,
        ),
    ]);
  }

  @override
  Future<void> financeCell(double amount, DateTime date) =>
      CaptureBrainBridge.fromService(
        _brain,
      ).ingest(CaptureType.expense, amount, date);

  @override
  Future<void> setMood(int mood, DateTime date, {String? note}) =>
      _mood.importMood(mood, date, note: note);

  @override
  Future<void> addAssetRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    String note = '',
  }) async {
    await _ref
        .read(assetsRepositoryProvider)
        .insertRecord(
          assetId: assetId,
          type: type,
          amount: amount,
          date: date,
          odometerKm: odometerKm,
          note: note,
          // Import finansa köprülenmez — bkz. ImportSinks.addAssetRecord dokümanı.
          financeTxId: null,
        );
  }

  @override
  Future<bool> takesAssetRecord({
    required String assetId,
    double? amount,
    required DateTime date,
    double? odometerKm,
  }) => _ref
      .read(assetsRepositoryProvider)
      .takesImported(
        assetId: assetId,
        amount: amount,
        date: date,
        odometerKm: odometerKm,
      );

  @override
  Future<bool> addOrKeepAssetRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    String note = '',
  }) => _ref
      .read(assetsRepositoryProvider)
      .insertImportedRecord(
        assetId: assetId,
        type: type,
        amount: amount,
        date: date,
        odometerKm: odometerKm,
        note: note,
      );

  @override
  Future<void> markRoutineDay(
    String routineId,
    DateTime day, {
    required bool done,
    String? note,
  }) {
    final repo = _ref.read(routineRepositoryProvider);
    return done
        ? repo.markCompleted(routineId, day, note: note)
        : repo.markSkipped(routineId, day, note: note);
  }
}

/// v2 L6 WP2 — mükerrer-koruması sorguları (Drift). Üç hedef yüzeyin de
/// `deletedAt` kolonu var; soft-delete edilmiş satırlar eşleşme SAYILMAZ.
class DriftImportDedupSource implements ImportDedupSource {
  DriftImportDedupSource(this._db);
  final AppDatabase _db;

  static const _amountTolerance = 0.005;

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Owner-bound: another owner's or an unclaimed legacy transaction never
  /// marks an import row as a duplicate (and never reveals it exists).
  /// Tür anahtardadır (D17): gider → `expense`, gelir → `income`.
  @override
  Future<bool> financeExists(
    DateTime day,
    double amount, {
    required bool isExpense,
  }) async => await financeCount(day, amount, isExpense: isExpense) > 0;

  @override
  Future<int> financeCount(
    DateTime day,
    double amount, {
    required bool isExpense,
  }) async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return 0;
    final dayStr = _iso(day);
    final rows =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.ownerRef.equals(owner.ref))
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.date.equals(dayStr))
              ..where((t) => t.type.equals(isExpense ? 'expense' : 'income'))
              ..where(
                (t) => t.amount.isBetweenValues(
                  amount - _amountTolerance,
                  amount + _amountTolerance,
                ),
              ))
            .get();
    owner.check();
    return rows.length;
  }

  @override
  Future<bool> assetRecordExists(
    String assetId,
    DateTime day,
    double? amount,
  ) async {
    bool same(double? had) =>
        amount == null ||
        (had != null &&
            had >= amount - _amountTolerance &&
            had <= amount + _amountTolerance);
    final owner = OwnerAtWrite.now();
    final there = await ThingRows(
      _db,
    ).servicesOf(owner, assetId, day: _iso(day));
    if (there.any((r) => same(r.amount))) return true;
    // One of an earlier import that the store could not hold is there too.
    return !await AssetsRepository(
          _db,
        ).takesImported(assetId: assetId, amount: amount, date: day) &&
        (await AssetWrites(_db).keptRecords(owner)).any(
          (r) =>
              r.assetId == assetId &&
              r.date == _iso(day) &&
              r.deletedAt == null &&
              same(r.amount),
        );
  }

  @override
  Future<bool> routineLogExists(String routineId, DateTime day) async {
    final dayStr = _iso(day);
    final row =
        await (_db.selectOwn(_db.routineLogs)
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.routineId.equals(routineId))
              ..where((t) => t.date.equals(dayStr))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }
}

final importApplyServiceProvider = Provider<ImportApplyService>((ref) {
  return ImportApplyService(
    _RiverpodImportSinks(
      ref,
      ref.watch(brainServiceProvider),
      ref.watch(moodBrainControllerProvider),
    ),
    ref.watch(importDedupSourceProvider),
  );
});

final importDedupSourceProvider = Provider<ImportDedupSource>((ref) {
  return DriftImportDedupSource(ref.watch(appDatabaseProvider));
});

/// LIFE-P1-01e — PDF metin çıkarma servisi (cihaz içi; testte override edilir).
final pdfTextExtractionServiceProvider = Provider<PdfTextExtractionService>(
  (ref) => const PdfTextExtractionService(PdfGraphicsTextReader()),
);

/// Dosya seçici (gerçek platform kanalı); widget testlerinde override edilir.
final importFilePickerProvider =
    Provider<Future<XFile?> Function(XTypeGroup typeGroup)>(
      (ref) =>
          (typeGroup) => openFile(acceptedTypeGroups: [typeGroup]),
    );
