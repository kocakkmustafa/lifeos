import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/app/di/repository_providers.dart'
    show financeWriteRepositoryProvider, financeStoryExpenseProvider;
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_import_mirror.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/services/finance_compute_service.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart'
    show importSpendingProvider;

// ─── Repository singleton ────────────────────────────────────────

final financeRepoProvider = Provider<FinanceRepository>((ref) {
  // Owner change => fresh repository, entry/portfolio notifiers and summary:
  // a previous owner's list is never kept as the new owner's state.
  ref.watch(financeOwnerEpochProvider);
  return FinanceRepository(
    money: MoneyEntryRows.over(() => ref.read(appDatabaseProvider)),
  );
});

/// L2-043 — mirror of imported finance rows into the movements list; null
/// when the finance writer cannot list imported rows.
final Provider<FinanceImportMirror?> financeImportMirrorProvider = Provider((
  ref,
) {
  final writer = ref.watch(financeWriteRepositoryProvider);
  return writer is FinanceImportBatchWriter
      ? FinanceImportMirror(
          ref.watch(financeRepoProvider),
          writer as FinanceImportBatchWriter,
          takenBack: (e, owner) =>
              ref.read(importSpendingProvider).takeBack(e, owner),
          unmade: (id, day, owner) =>
              ref.read(importSpendingProvider).takeBackUnmade(id, day, owner),
        )
      : null;
});

// ─── Selected date ───────────────────────────────────────────────

final financeTodayDateProvider = Provider<DateTime>(
  (ref) => ref.watch(appDayProvider),
);

// ─── Finance Entries Notifier ────────────────────────────────────

class FinanceEntriesNotifier extends StateNotifier<List<DailyFinanceEntry>> {
  final FinanceRepository _repo;
  final DateTime _date;

  FinanceEntriesNotifier(
    this._repo,
    this._date, {
    this.importMirror,
    this.storyExpense,
  }) : super(_repo.listEntriesByDate(_date)) {
    ready = _init();
  }

  /// Ends when the first reading is over, with what it brought in line.
  late final Future<void> ready;

  /// L2-043: brings the movements of imported rows in line with the stored
  /// rows of this day before the list is read (cut between the two stores).
  final FinanceImportMirror? Function()? importMirror;

  /// L2-043: writes the derived strip rows of story expenses (and removes
  /// those of undone ones) before the list is read (`requests/L2-062.md`
  /// section 14 point 1): never a total between `applied` and `settle`.
  final FinanceStoryExpense? Function()? storyExpense;

  Future<void> _init() async {
    try {
      await _repo.ensureBoxOpen();
      try {
        await importMirror?.call()?.mirrorDay(_date);
      } catch (e) {
        // The list is shown anyway; the next reading tries again.
        debugPrint('FinanceEntriesNotifier: import mirror skipped: $e');
      }
      try {
        final owner = FinanceOwner.tryCapture();
        final story = storyExpense?.call();
        if (owner != null && story != null) {
          await story.settlePending(owner.ref);
          await story.settle(owner.ref, FinanceStoryExpense.dayKey(_date));
        }
      } catch (e) {
        // The list is shown anyway; the next reading tries again.
        debugPrint('FinanceEntriesNotifier: story settle skipped: $e');
      }
      await _read();
    } catch (e) {
      debugPrint('FinanceEntriesNotifier: init error: $e');
    }
  }

  int _reads = 0;

  /// Reads the day's list again.
  Future<void> refresh() => _read();

  /// Of two reads the one begun last counts.
  Future<void> _read() async {
    final read = ++_reads;
    try {
      final now = await _repo.entriesOn(_date);
      if (mounted && read == _reads) state = now;
    } catch (e) {
      debugPrint('FinanceEntriesNotifier: not read: ${e.runtimeType}');
    }
  }

  Future<DailyFinanceEntry> addEntry(DailyFinanceEntry entry) async {
    final saved = await _repo.addEntry(entry);
    await refresh();
    return saved;
  }

  Future<void> deleteEntry(String id) async {
    await _repo.deleteEntry(id);
    await refresh();
  }
}

final financeEntriesProvider =
    StateNotifierProvider.family<
      FinanceEntriesNotifier,
      List<DailyFinanceEntry>,
      DateTime
    >((ref, date) {
      final repo = ref.watch(financeRepoProvider);
      return FinanceEntriesNotifier(
        repo,
        date,
        importMirror: () => ref.read(financeImportMirrorProvider),
        storyExpense: () => ref.read(financeStoryExpenseProvider),
      );
    });

// ─── Portfolio Notifier ──────────────────────────────────────────

class PortfolioNotifier extends StateNotifier<List<PortfolioAsset>> {
  final FinanceRepository _repo;

  PortfolioNotifier(this._repo) : super(_repo.listAssets()) {
    _init();
  }

  Future<void> _init() async {
    try {
      await _repo.ensureBoxOpen();
      // No mock seeding: the portfolio starts empty and holds only user-entered
      // assets. (The old demo holdings — "BIST 100 ETF", "Bitcoin", ₺60,700 net
      // worth — are fabricated financial data, a store-rejection risk on an
      // individual account declaring financial features, and violate the
      // no-mock-data product rule.)
      await _repo.ensureYesterdaySnapshot();
      state = _repo.listAssets();
      debugPrint('PortfolioNotifier: Loaded ${state.length} assets');
    } catch (e) {
      debugPrint('PortfolioNotifier: init error: $e');
    }
  }

  void refresh() => state = _repo.listAssets();

  Future<void> increaseAssetValue(String assetId, double amount) async {
    await _repo.increaseAssetValue(assetId, amount);
    state = _repo.listAssets();
  }
}

final portfolioProvider =
    StateNotifierProvider<PortfolioNotifier, List<PortfolioAsset>>((ref) {
      final repo = ref.watch(financeRepoProvider);
      return PortfolioNotifier(repo);
    });

// ─── Finance Summary ─────────────────────────────────────────────

class FinanceSummary {
  final double totalPortfolio;
  final double dailyIncome;
  final double dailyExpense;
  final double dailySavings;
  final double dailyNet;
  final double dailyGain;
  final double dailyChangePercent;

  const FinanceSummary({
    this.totalPortfolio = 0,
    this.dailyIncome = 0,
    this.dailyExpense = 0,
    this.dailySavings = 0,
    this.dailyNet = 0,
    this.dailyGain = 0,
    this.dailyChangePercent = 0,
  });
}

final financeSummaryProvider = Provider.family<FinanceSummary, DateTime>((
  ref,
  date,
) {
  final entries = ref.watch(financeEntriesProvider(date));
  final assets = ref.watch(portfolioProvider);
  final repo = ref.read(financeRepoProvider);

  final yesterday = date.subtract(const Duration(days: 1));
  final yesterdaySnap = repo.getSnapshot(yesterday);

  return FinanceComputeService.computeFinanceSummary(
    entries: entries,
    assets: assets,
    yesterdaySnap: yesterdaySnap,
  );
});
