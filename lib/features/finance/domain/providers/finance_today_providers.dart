import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/finance_models.dart';
import '../../data/repositories/finance_repository.dart';

// ─── Repository singleton ────────────────────────────────────────

final financeRepoProvider = Provider<FinanceRepository>((ref) {
  return FinanceRepository();
});

// ─── Selected date ───────────────────────────────────────────────

final financeTodayDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// ─── Finance Entries Notifier ────────────────────────────────────

class FinanceEntriesNotifier extends StateNotifier<List<DailyFinanceEntry>> {
  final FinanceRepository _repo;
  final DateTime _date;

  FinanceEntriesNotifier(this._repo, this._date)
      : super(_repo.listEntriesByDate(_date)) {
    _init();
  }

  Future<void> _init() async {
    try {
      await _repo.ensureBoxOpen();
      state = _repo.listEntriesByDate(_date);
    } catch (e) {
      debugPrint('FinanceEntriesNotifier: init error: $e');
    }
  }

  void refresh() => state = _repo.listEntriesByDate(_date);

  Future<DailyFinanceEntry> addEntry(DailyFinanceEntry entry) async {
    final saved = await _repo.addEntry(entry);
    state = _repo.listEntriesByDate(_date);
    return saved;
  }

  Future<void> deleteEntry(String id) async {
    await _repo.deleteEntry(id);
    state = _repo.listEntriesByDate(_date);
  }
}

final financeEntriesProvider = StateNotifierProvider.family<
    FinanceEntriesNotifier, List<DailyFinanceEntry>, DateTime>(
  (ref, date) {
    final repo = ref.watch(financeRepoProvider);
    return FinanceEntriesNotifier(repo, date);
  },
);

// ─── Portfolio Notifier ──────────────────────────────────────────

class PortfolioNotifier extends StateNotifier<List<PortfolioAsset>> {
  final FinanceRepository _repo;

  PortfolioNotifier(this._repo) : super(_repo.listAssets()) {
    _init();
  }

  Future<void> _init() async {
    try {
      await _repo.ensureBoxOpen();
      await _repo.seedAssetsIfEmpty();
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

final financeSummaryProvider =
    Provider.family<FinanceSummary, DateTime>((ref, date) {
  final entries = ref.watch(financeEntriesProvider(date));
  final assets = ref.watch(portfolioProvider);
  final repo = ref.read(financeRepoProvider);

  double income = 0, expense = 0, savings = 0;
  for (final e in entries) {
    switch (e.type) {
      case FinanceEntryType.income:
        income += e.amount;
        break;
      case FinanceEntryType.expense:
        expense += e.amount;
        break;
      case FinanceEntryType.savings:
        savings += e.amount;
        break;
    }
  }

  final dailyNet = income - expense;
  double totalPortfolio = 0;
  for (final a in assets) {
    totalPortfolio += a.currentValue;
  }

  final yesterday = date.subtract(const Duration(days: 1));
  final yesterdaySnap = repo.getSnapshot(yesterday);
  final yesterdayValue = yesterdaySnap?.totalValue ?? totalPortfolio;
  final dailyGain = totalPortfolio - yesterdayValue;
  final dailyChangePct =
      yesterdayValue > 0 ? (dailyGain / yesterdayValue) * 100 : 0.0;

  return FinanceSummary(
    totalPortfolio: totalPortfolio,
    dailyIncome: income,
    dailyExpense: expense,
    dailySavings: savings,
    dailyNet: dailyNet,
    dailyGain: dailyGain,
    dailyChangePercent: dailyChangePct,
  );
});
