import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart' hide AssetType;
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

class FinanceComputeService {
  FinanceComputeService._();

  static int debugComputeCount = 0;

  static double calculateTotalAssets(List<Asset> assets) {
    return assets.fold(0, (sum, asset) => sum + asset.totalValue);
  }

  static double calculateTotalLiabilities(List<Liability> liabilities) {
    return liabilities.fold(0, (sum, liability) => sum + liability.totalAmount);
  }

  static String formatCurrencyMillions(double value) {
    return "₺${(value / 1000000).toStringAsFixed(2)}M";
  }

  static Map<AssetType, double> calculateAllocation(List<Asset> assets) {
    final allocation = <AssetType, double>{};
    for (var asset in assets) {
      allocation[asset.type] = (allocation[asset.type] ?? 0) + asset.totalValue;
    }
    return allocation;
  }

  static String formatCurrencyThousands(double value) {
    return "₺${(value / 1000).toStringAsFixed(1)}K";
  }

  static String formatPercentage(double value) {
    final sign = value >= 0 ? "+" : "";
    return "$sign${value.toStringAsFixed(1)}%";
  }

  static FinanceSummary computeFinanceSummary({
    required List<DailyFinanceEntry> entries,
    required List<PortfolioAsset> assets,
    required PortfolioSnapshot? yesterdaySnap,
  }) {
    debugComputeCount++;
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
  }
}
