import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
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
import 'package:lifeos/features/today/domain/capture_finance_once.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureType;
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/capture_sentences.dart';
import 'package:lifeos/data/repositories/write/finance_saved_movement_store.dart';
import 'package:lifeos/data/repositories/write/health_day_writes.dart';
import 'package:lifeos/features/finance/finance_invalidate.dart';
import 'package:lifeos/features/today/domain/import_spending.dart';
import 'package:lifeos/features/today/domain/saved_day_entry_change.dart';
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:lifeos/features/today/domain/saved_mood_change.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart'
    show storyHistoryNow;

/// v2 L3 — apply-service'in PROD kablolaması: sink'ler, kullanıcının zaten
/// gördüğü yüzeylerin gerçek notifier'larına bağlanır (Today-Hive finans +
/// sağlık girişleri, mood beyin denetleyicisi, korelasyon köprüsü).
class _RiverpodSinks implements KeyedQuickCaptureSinks {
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

  // L2-040 — the same capture key writes once (see KeyedQuickCaptureSinks).

  CaptureFinanceOnce _financeOnce() {
    final brain = _brain;
    return CaptureFinanceOnce(
      service: _ref.read(financeEntryServiceProvider),
      journal: FinanceBridgeJournal(),
      brain: (value, day, id) => CaptureBrainBridge.fromService(
        brain,
      ).ingest(CaptureType.expense, value, day, mutationId: id),
      movement: (id) async {
        final db = _ref.read(appDatabaseProvider);
        final query = db.select(db.financeTransactions)
          ..where((t) => t.id.equals(id));
        final rows = await query.get();
        if (rows.isEmpty) return CaptureMovement.none;
        return rows.any((r) => r.deletedAt == null)
            ? CaptureMovement.live
            : CaptureMovement.erased;
      },
    );
  }

  @override
  Future<bool> addFinanceOnce(
    String type,
    double amount,
    String? note,
    DateTime date,
    String key,
  ) async {
    final once = _financeOnce();
    // No durable intent store (injected service): no replay claim, old way.
    if (!once.durable) {
      await addFinance(type, amount, note, date);
      return true;
    }
    return await once.entry(type, amount, note, date, key) ==
        CaptureFinanceState.stands;
  }

  @override
  Future<bool> addExpenseOnce(
    double amount,
    String? note,
    DateTime date,
    String key,
  ) async {
    final once = _financeOnce();
    if (!once.durable) {
      await addExpense(amount, note, date);
      return true;
    }
    return await once.expense(amount, note, date, key) ==
        CaptureFinanceState.stands;
  }

  @override
  Future<void> setMoodOnce(int mood, DateTime date, String key) =>
      _mood.submitMoodOnly(mood, date, captureKey: key);

  @override
  Future<void> waterCellOnce(
    double amount,
    DateTime date, {
    required bool fresh,
  }) {
    final day = _bucket(date);
    final k =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final bridge = CaptureBrainBridge.fromService(_brain);
    return captureWaterCellOnce(
      cellId: 'water:$k',
      amount: amount,
      fresh: fresh,
      cell: _brain.repo.cellById,
      quickEntries: () =>
          _quickEntries(day, TrackerTypes.hydrationMl, captureWaterSources),
      put: (cell) async {
        await _brain.repo.upsertCell(cell);
        await _brain.indexAndLink(cell);
      },
      add: (value) => bridge.ingest(CaptureType.water, value, day),
    );
  }

  Future<List<DailyEntry>> _quickEntries(
    DateTime day,
    String tracker,
    Set<String> sources,
  ) async {
    final repo = _ref.read(dailyEntryRepositoryProvider);
    await repo.ensureBoxOpen();
    return [
      for (final e in repo.listEntriesByDate(day))
        if (e.trackerType == tracker && sources.contains(e.source)) e,
    ];
  }

  @override
  Future<void> sleepCellOnce(
    double hours,
    DateTime date, {
    required bool fresh,
  }) async {
    final day = _bucket(date);
    await captureSleepCellOnce(
      hours: hours,
      fresh: fresh,
      quickEntries: () =>
          _quickEntries(day, TrackerTypes.sleepTstMin, const {'quick_capture'}),
      set: (h) => CaptureBrainBridge.fromService(
        _brain,
      ).ingest(CaptureType.sleep, h, day),
    );
    // L2-100: a retry counts the quick entries only; a later story entry of
    // the day decides again.
    HealthEntryStore.changed();
  }

  @override
  Future<bool> addHealthEntryOnce(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
    String key,
  ) {
    final day = _bucket(date);
    return captureHealthEntryOnce(
      _ref.read(dailyEntryRepositoryProvider),
      (e) => _ref.read(healthEntriesProvider(day).notifier).addEntry(e),
      trackerType: trackerType,
      value: value,
      unit: unit,
      date: day,
      key: key,
    );
  }

  @override
  Future<void> brainIngestOnce(
    CaptureType type,
    double amount,
    DateTime date,
    String key,
  ) => CaptureBrainBridge.fromService(
    _brain,
  ).ingest(type, amount, date, mutationId: key);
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
  Future<double?> financeAmount(String id) async {
    final owner = FinanceOwner.capture().ref;
    final db = _ref.read(appDatabaseProvider);
    final query = db.select(db.financeTransactions)
      ..where((t) => t.id.equals(id))
      ..where((t) => t.ownerRef.equals(owner));
    return (await query.getSingleOrNull())?.amount;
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
    // The eraser's: what stays or stands again, never a new value.
    await HealthValueConsent.kept(() => brain.repo.upsertCell(cell));
    await brain.indexAndLink(cell);
  }

  @override
  Future<void> removeBrainCellLocked(String id) async {
    final brain = _ref.read(brainServiceProvider);
    final repo = brain.repo;
    if (repo case final BrainLockedRemoval locked) {
      await locked.removeCellLocked(id);
    } else {
      // Kayıt kilidi tutuluyor: only the locked removal is used here.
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
  Future<void> removeCandidate(String id, String ownerRef) async {
    await RecordErasureHook.erasing([id], ownerRef: ownerRef);
    await _ref
        .read(captureCandidateStoreProvider)
        .remove(id, ownerRef: ownerRef);
    await RecordErasureHook.forgotten(id, ownerRef: ownerRef);
    CaptureSentences.changed();
  }

  @override
  Future<bool> bloodworkExists(String id) async =>
      (await _ref.read(healthWriteRepositoryProvider).getBloodworkEntries())
          .any((e) => e['id'] == id);

  @override
  Future<void> deleteBloodworkEntry(String id) =>
      _ref.read(healthWriteRepositoryProvider).deleteBloodworkEntry(id);
}

final captureEraseStoresProvider = Provider<CaptureEraseStores>(
  _RiverpodEraseStores.new,
);

final captureRecordEraserProvider = Provider<CaptureRecordEraser>(
  (ref) => CaptureRecordEraser(
    ref.watch(captureEraseStoresProvider),
    intents: const CaptureEraseIntents(),
  ),
);

/// L2-080: the sentences saved records were made from.
final captureSentencesProvider = Provider<CaptureSentences>(
  (ref) => CaptureSentences(ref.watch(appDatabaseProvider)),
);

/// L2-080: corrects or deletes one saved day entry from its own list.
final savedDayEntryChangeProvider = Provider<SavedDayEntryChange>(
  (ref) => SavedDayEntryChange(
    ref.watch(captureRecordEraserProvider),
    HealthDayWrites(ref.watch(appDatabaseProvider)),
    ref.watch(captureSentencesProvider),
  ),
);

/// L2-080: corrects or deletes the saved mood of a day from the list of moods.
final savedMoodChangeProvider = Provider<SavedMoodChange>(
  (ref) => SavedMoodChange(
    ref.watch(captureSentencesProvider),
    storyOffered: () => storyHistoryNow(activeOwner: () => '') != null,
    changed: () {
      // An undo may come after the screens of the change are gone.
      if (!ref.mounted) return;
      ref.invalidate(moodTodayProvider);
      ref.invalidate(moodHistoryProvider);
      ref.read(appRefreshProvider.notifier).bump();
    },
  ),
);

/// The spending of the days of a file import, finished when it was cut.
final Provider<ImportSpending> importSpendingProvider = Provider((ref) {
  final brain = ref.watch(brainServiceProvider);
  return ImportSpending(
    store: FinanceSavedMovementStore(ref.watch(appDatabaseProvider)),
    journal: ref.watch(financeBridgeJournalProvider),
    eraser: ref.watch(captureRecordEraserProvider),
    list: (day, owner) async =>
        ref.read(financeImportMirrorProvider)?.addMissing(day, owner),
    unlist: (id, owner) =>
        ref.read(financeRepoProvider).deleteEntryAs(id, owner),
    spend: (value, day, id, owner) => CaptureBrainBridge.fromService(
      brain,
    ).ingest(CaptureType.expense, value, day, mutationId: id, owner: owner),
  );
});

final financeBridgeJournalProvider = Provider<FinanceBridgeJournal>(
  (ref) => FinanceBridgeJournal(),
);

/// L2-080: corrects or deletes one saved expense or income from its list.
final savedMoneyChangeProvider = Provider<SavedMoneyChange>((ref) {
  final brain = ref.watch(brainServiceProvider);
  return SavedMoneyChange(
    store: FinanceSavedMovementStore(ref.watch(appDatabaseProvider)),
    repo: ref.watch(financeRepoProvider),
    journal: ref.watch(financeBridgeJournalProvider),
    imports: ref.watch(importSpendingProvider),
    eraser: ref.watch(captureRecordEraserProvider),
    sentences: ref.watch(captureSentencesProvider),
    spend: (value, day, id, owner) => CaptureBrainBridge.fromService(
      brain,
    ).ingest(CaptureType.expense, value, day, mutationId: id, owner: owner),
    changed: (day) {
      // An undo may come after the screens of the change are gone.
      if (!ref.mounted) return;
      ref.read(financeEntriesProvider(day).notifier).refresh();
      invalidateFinanceProviders(ref.invalidate);
      ref.read(appRefreshProvider.notifier).bump();
    },
  );
});

/// YENİ-66c: yarım kalmış kayıt silmelerini tamamlayan açılış adımı.
final captureEraseRecoveryProvider = Provider<CaptureEraseRecovery>(
  CaptureEraseRecovery.new,
);

class CaptureEraseRecovery {
  CaptureEraseRecovery(this._ref);
  final Ref _ref;
  Future<void> _tail = Future<void>.value();

  /// Sıradaki tamamlama işleri bitince.
  @visibleForTesting
  Future<void> get idle => _tail;

  /// Depolar açılınca, ilk ekrandan ÖNCE beklenir: hesap değişimi kancasını
  /// bağlar ve geçerli hesabın işini bitirir. Asla fırlatmaz; bekleme
  /// [AccountSwitchBarrier.timeout] ile sınırlıdır (açılış kilitlenmez; iş
  /// arkada sürer, bitince ekranlar tazelenir).
  Future<void> start() async {
    AccountSwitchBarrier.onSwitched = () {
      _finishMoney();
      _runIfPending();
      _sweepSentences();
    };
    _finishMoney();
    await _runIfPending()?.timeout(
      AccountSwitchBarrier.timeout,
      onTimeout: () => _report('timeout', const []),
    );
  }

  /// L2-080: a correction from the list that was cut before the day's list
  /// and spending followed. Not waited for: the movement itself is right.
  void _finishMoney() {
    try {
      unawaited(_ref.read(savedMoneyChangeProvider).finishPending());
    } catch (e) {
      _report('failed', ['${e.runtimeType}']);
    }
  }

  /// L2-080: sentences whose record was deleted without them. Not waited for;
  /// at the start of the app the write gate does it when it is up.
  void _sweepSentences() {
    try {
      unawaited(_ref.read(captureSentencesProvider).sweep());
    } catch (e) {
      _report('failed', ['${e.runtimeType}']);
    }
  }

  Future<void>? _runIfPending() =>
      CaptureEraseIntents.hasPending(ScopeService.currentScope())
      // Takılan bir iş sonrakileri süresiz bekletmez.
      ? _tail = _tail
            .timeout(AccountSwitchBarrier.timeout, onTimeout: () {})
            .then((_) => _run())
      : null;

  Future<void> _run() async {
    try {
      final r = await _ref.read(captureRecordEraserProvider).recover();
      if (r.left.isNotEmpty) _report('pending', r.left);
      if (r.completed > 0) _ref.read(appRefreshProvider.notifier).bump();
    } catch (e) {
      _report('failed', ['${e.runtimeType}']);
    }
  }

  /// Sessiz kalmaz: içeriksiz satır (yalnız hata türü adı) tanı günlüğüne
  /// yazılır. Niyet yerinde durur, sonraki açılış yeniden dener.
  void _report(String state, List<String> causes) {
    debugPrint('capture_erase_recovery: $state $causes');
    try {
      _ref
          .read(appHealthLoggerProvider)
          .logWarn(
            'capture_erase_recovery',
            state,
            data: {'left': causes.length, 'causes': causes.toSet().toList()},
          );
    } catch (e) {
      debugPrint('capture_erase_recovery: log ${e.runtimeType}');
    }
  }
}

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
    currentOwner: currentCaptureOwnerRef,
  ),
);

/// Aday kayıtların sahibi: oturum kapsamından (misafir ya da hesap) türer;
/// finans A/1 kararıyla aynı değerler (`guest` / `acct:<scope>`).
String currentCaptureOwnerRef() =>
    FinanceOwnerRefs.forScope(ScopeService.currentScope());
