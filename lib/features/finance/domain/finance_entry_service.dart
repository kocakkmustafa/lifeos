import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/manual_finance_coordinator.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/domain/finance/finance_rule.dart' as rules_domain;
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

/// v2 L4.0 — finans TEK-YAZAR köprüsü (canlı KN1 ikizlik fix'i).
///
/// Keşif bulgusu: Today/quick-entry/L3-capture Hive'a yazıyordu; Finance hub
/// zaman çizelgesi, bütçe gerçekleşeni ve geçmiş Drift okuyordu — kullanıcının
/// elle girdiği kayıt hub'da HİÇ görünmüyordu. Bu servis her manuel/onaylı
/// kaydı iki yüzeye birden, AYNI id ile yazar; tek karar noktası burasıdır.
/// L2-229: kayıtları tek listeye geçmiş bir sahipte iki yüzey yoktur; kutu
/// yazımı boş geçer ve kaydı Drift tarafının yazarı bir kez, tek işlemde yazar.
/// Yeni finans yazımı ekleyen HER akış (quick-entry, L3 capture, L4
/// tekrarlayan-onay) buradan geçmek zorunda — doğrudan Hive/Drift yazma.
///
/// Kanonik type seti = Hive sabitleri: income | expense | savings |
/// investment_allocation ('saving' TEKİL YAZILMAZ — eski AI kayıtları görüntü
/// katmanında toleranslı okunur).
typedef HiveEntryAdd = Future<void> Function(DailyFinanceEntry entry);
typedef DriftTxInsert = Future<void> Function(FinanceTransaction tx);

/// One finance row of an import run (L2-043).
typedef ImportFinanceRow = ({
  int index,
  String type,
  double amount,
  String? category,
  String? note,
  DateTime date,
});

class FinanceEntryService {
  const FinanceEntryService(this._hiveAdd, this._driftInsert, [this._rules])
    : _manual = null,
      _importWriter = null;

  const FinanceEntryService.withManual(
    this._hiveAdd,
    this._driftInsert, {
    required ManualFinanceCoordinator coordinator,
    this._rules,
    this._importWriter,
  }) : _manual = coordinator;

  /// L2-043: writes the finance rows of one import run as one unit.
  final FinanceImportBatchWriter? _importWriter;

  final ManualFinanceCoordinator? _manual;
  bool get supportsManualRecovery => _manual != null;

  /// Capture the new ID, resolved payload and scope before any IO.
  ManualFinanceIntent beginManual({
    required String type,
    required double amount,
    String? category,
    DateTime? date,
    String? note,
  }) {
    final revision = BackupLifecycle.revision;
    if (BackupLifecycle.isWiping || !amount.isFinite) {
      if (!amount.isFinite) {
        throw ArgumentError.value(amount, 'amount', 'Amount must be finite.');
      }
      throw const BackupOperationCancelled();
    }
    var resolved = category;
    if (resolved == null || resolved.trim().isEmpty || resolved == 'general') {
      final match = _rules?.apply(
        rules_domain.FinanceTransaction(
          merchant: note ?? '',
          description: note ?? '',
          amount: amount,
        ),
      );
      if (match?.category != null) resolved = match!.category;
    }
    final localNow = DateTime.now();
    final now = localNow.toUtc();
    final d = date ?? localNow;
    final entry = DailyFinanceEntry(
      date: DateTime(d.year, d.month, d.day),
      type: type,
      amount: amount,
      category: resolved,
      note: note,
      createdAt: now,
    );
    if (revision != BackupLifecycle.revision) {
      throw const BackupOperationCancelled();
    }
    return ManualFinanceIntent.capture(entry, durable: supportsManualRecovery);
  }

  Future<String> saveManual(ManualFinanceIntent intent) {
    intent.checkCurrent();
    if (_manual != null) return _manual.save(intent);
    // Explicit legacy/injected-service compatibility, with NO durable replay
    // claim. Dynamic dispatch preserves existing .record overrides/oracles.
    return record(
      type: intent.entry.type,
      amount: intent.entry.amount,
      category: intent.entry.category,
      date: intent.entry.date,
    );
  }

  Future<String> resumeManual(String id) {
    final manual = _manual;
    if (manual == null) {
      throw UnsupportedError('This service has no durable manual coordinator');
    }
    return manual.resume(id);
  }

  Future<List<ManualFinanceIntent>> pendingManual() =>
      _manual?.pending() ?? Future.value(const <ManualFinanceIntent>[]);

  final HiveEntryAdd _hiveAdd;
  final DriftTxInsert _driftInsert;

  /// v2 L-042 — oto-kategori motoru (opsiyonel: testlerde verilmeyebilir).
  final FinanceRulesService? _rules;

  static String _dayStr(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String? _resolveCategory(String? category, String? note, double amount) {
    if (category != null &&
        category.trim().isNotEmpty &&
        category != 'general') {
      return category;
    }
    final match = _rules?.apply(
      rules_domain.FinanceTransaction(
        merchant: note ?? '',
        description: note ?? '',
        amount: amount,
      ),
    );
    return match?.category ?? category;
  }

  /// L2-043 — the finance rows of one import run.
  ///
  /// Budget totals read the main database, the movements list reads the
  /// device store. The run's rows go into the main database FIRST, all of
  /// them in one unit with one journal row, or none; only then the movements
  /// list gets the same rows with the same ids. A cut between the two is
  /// closed by `FinanceImportMirror` at the next reading of the day, so the
  /// two never show a different set for long, and a cut before the first
  /// unit leaves both untouched. Ids are fixed by [batchId] and the row's
  /// place: calling this again for the same run stores nothing twice.
  ///
  /// [beforeWrite] runs right before the unit is written, so that the caller
  /// can note the run first.
  ///
  /// Without a batch writer (tests, injected services) each row is written
  /// the old way through [record], and [beforeWrite] is not called.
  Future<List<String>> recordImportBatch(
    String batchId,
    List<ImportFinanceRow> rows, {
    Future<void> Function()? beforeWrite,
  }) async {
    final writer = _importWriter;
    if (writer == null) {
      return [
        for (final r in rows)
          await record(
            type: r.type,
            amount: r.amount,
            category: r.category,
            note: r.note,
            date: r.date,
          ),
      ];
    }
    if (rows.isEmpty) return const [];
    final revision = BackupLifecycle.revision;
    void checkOwner() {
      if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
        throw const BackupOperationCancelled();
      }
    }

    checkOwner();
    final owner = FinanceOwner.capture();
    for (final r in rows) {
      if (!r.amount.isFinite) {
        throw ArgumentError.value(r.amount, 'amount', 'Amount must be finite.');
      }
    }
    final createdAt = DateTime.now();
    final entries = <DailyFinanceEntry>[
      for (var i = 0; i < rows.length; i++)
        DailyFinanceEntry(
          id: financeImportTxId(batchId, rows[i].index),
          date: DateTime(
            rows[i].date.year,
            rows[i].date.month,
            rows[i].date.day,
          ),
          type: rows[i].type,
          amount: rows[i].amount,
          category: _resolveCategory(
            rows[i].category,
            rows[i].note,
            rows[i].amount,
          ),
          note: rows[i].note,
          createdAt: createdAt,
        ),
    ];
    if (beforeWrite != null) {
      await beforeWrite();
      checkOwner();
      owner.check();
    }
    await writer.insertImportBatch(batchId, [
      for (final e in entries)
        FinanceTransaction(
          id: e.id,
          date: _dayStr(e.date),
          type: e.type,
          amount: e.amount,
          category: e.category ?? 'general',
          note: e.note ?? '',
          createdAt: e.createdAt,
          updatedAt: e.createdAt,
        ),
    ]);
    checkOwner();
    owner.check();
    final manual = _manual;
    for (final e in entries) {
      if (manual != null) {
        // The same owner as the main database rows, captured once.
        await manual.repository.addEntryAs(e, owner);
      } else {
        await _hiveAdd(e);
      }
      checkOwner();
      owner.check();
    }
    if (manual != null) {
      for (final d in {for (final e in entries) e.date}) {
        manual.onLocalChanged?.call(d);
      }
    }
    return [for (final e in entries) e.id];
  }

  /// Kaydı iki yüzeye birden yazar; yazılan entry id'sini döndürür (v2 L5.4 —
  /// çağıran taraf bu id'yi köprü/mutabakat için tutabilir; dönüşü yok sayan
  /// eski çağıranlar kırılmaz).
  Future<String> record({
    required String type,
    required double amount,
    String? category,
    String? note,
    String? targetAssetId,
    DateTime? date,
  }) async {
    final revision = BackupLifecycle.revision;
    void checkOwner() {
      if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
        throw const BackupOperationCancelled();
      }
    }

    checkOwner();
    // Reject invalid numeric payloads before either persistence callback.
    // Finite zero/negative values keep this service's existing contract.
    if (!amount.isFinite) {
      throw ArgumentError.value(amount, 'amount', 'Amount must be finite.');
    }
    final now = DateTime.now();
    final d = date ?? now;
    final day = DateTime(d.year, d.month, d.day);

    // v2 L-042 — OTO-KATEGORİ KURALLARI burada devreye girer.
    //
    // `FinanceRulesService.apply()` yazılmıştı ama lib içinde 0 çağıranı
    // vardı: kullanıcı kural tanımlıyor, hiçbir işlem kategorilenmiyordu.
    // Kullanıcı kategoriyi KENDİ seçtiyse ona dokunulmaz — kural yalnız
    // boş/`general` kategoriyi doldurur. Uygulamada ayrı bir "merchant"
    // alanı yok; serbest metin `note` hem satıcı hem açıklama yerine geçer,
    // bu yüzden iki alana da o beslenir (`account` alanı bu sürümde boştur).
    var resolvedCategory = category;
    if (resolvedCategory == null ||
        resolvedCategory.trim().isEmpty ||
        resolvedCategory == 'general') {
      final match = _rules?.apply(
        rules_domain.FinanceTransaction(
          merchant: note ?? '',
          description: note ?? '',
          amount: amount,
        ),
      );
      if (match?.category != null) resolvedCategory = match!.category;
    }

    final entry = DailyFinanceEntry(
      date: day,
      type: type,
      amount: amount,
      category: resolvedCategory,
      targetAssetId: targetAssetId,
      note: note,
    );
    checkOwner();
    await _hiveAdd(entry);
    checkOwner();
    await _driftInsert(
      FinanceTransaction(
        id: entry.id, // iki yüzeyde AYNI id — ileride mutabakat için
        date: _dayStr(day),
        type: type,
        amount: amount,
        category: resolvedCategory ?? 'general',
        note: note ?? '',
        createdAt: entry.createdAt,
        updatedAt: entry.createdAt,
        targetAssetId: targetAssetId,
      ),
    );
    checkOwner();
    return entry.id;
  }
}

final financeEntryServiceProvider = Provider<FinanceEntryService>((ref) {
  // Rebuild new calls when a DB/repository is selectively replaced.
  // Each coordinator still holds its original dependencies for active work.
  final writer = ref.watch(financeWriteRepositoryProvider);
  final repository = ref.watch(financeRepoProvider);
  final rules = ref.watch(financeRulesServiceProvider);
  final manualWriter = writer is FinanceConditionalTransactionWriter
      ? writer as FinanceConditionalTransactionWriter
      : null;
  if (manualWriter == null ||
      !manualWriter.manualDeleteGuardInstalled ||
      !manualWriter.manualWriteGuardInstalled) {
    throw StateError('Production finance must use durable manual recovery');
  }
  return FinanceEntryService.withManual(
    (entry) {
      final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
      return ref.read(financeEntriesProvider(day).notifier).addEntry(entry);
    },
    (tx) => ref.read(financeWriteRepositoryProvider).insertTransaction(tx),
    rules: rules,
    importWriter: writer is FinanceImportBatchWriter
        ? writer as FinanceImportBatchWriter
        : null,
    coordinator: ManualFinanceCoordinator(
      repository,
      manualWriter,
      onLocalChanged: (date) {
        // A retired coordinator keeps its original storage dependencies, but
        // must not refresh the replacement graph through its disposed Ref.
        if (!ref.mounted) return;
        ref.read(financeEntriesProvider(date).notifier).refresh();
      },
    ),
  );
});

/// Display-only recovery list. Opening the page never resumes a write.
final manualFinancePendingProvider = FutureProvider<List<ManualFinanceIntent>>(
  (ref) => ref.watch(financeEntryServiceProvider).pendingManual(),
);
