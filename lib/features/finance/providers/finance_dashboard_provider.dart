import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:fl_chart/fl_chart.dart';

class FinanceDashboardVM {
  final String formattedNetWorth;
  final String formattedAssets;
  final String formattedLiabilities;
  final String formattedDailyChange;
  final String formattedMonthlyChange;
  final String formattedYtdChange;
  final double dailyChangePercent;
  final double monthlyChangePercent;
  final double ytdChangePercent;
  final double netWorth;
  final double totalAssets;
  final double totalLiabilities;
  final Map<AssetType, double> allocation;
  final List<FlSpot> history;

  FinanceDashboardVM({
    required this.formattedNetWorth,
    required this.formattedAssets,
    required this.formattedLiabilities,
    required this.formattedDailyChange,
    required this.formattedMonthlyChange,
    required this.formattedYtdChange,
    required this.dailyChangePercent,
    required this.monthlyChangePercent,
    required this.ytdChangePercent,
    required this.netWorth,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.allocation,
    required this.history,
  });
}

final financeDashboardVMProvider = FutureProvider<FinanceDashboardVM>((ref) async {
  final portfolio = await ref.watch(portfolioProvider.future);

  String formatCurrency(double value) {
    return '\$${value.toStringAsFixed(0).replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}';
  }

  String formatKilo(double value) {
    return '\$${(value / 1000).toStringAsFixed(1)}k';
  }

  String formatPercent(double value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(1)}%';
  }

  return FinanceDashboardVM(
    formattedNetWorth: formatCurrency(portfolio.netWorth),
    formattedAssets: formatKilo(portfolio.totalAssets),
    formattedLiabilities: formatKilo(portfolio.totalLiabilities),
    formattedDailyChange: formatPercent(portfolio.dailyGrowthPercent),
    formattedMonthlyChange: formatPercent(portfolio.monthlyGrowthPercent),
    formattedYtdChange: formatPercent(portfolio.ytdGrowthPercent),
    dailyChangePercent: portfolio.dailyGrowthPercent,
    monthlyChangePercent: portfolio.monthlyGrowthPercent,
    ytdChangePercent: portfolio.ytdGrowthPercent,
    netWorth: portfolio.netWorth,
    totalAssets: portfolio.totalAssets,
    totalLiabilities: portfolio.totalLiabilities,
    allocation: portfolio.allocation,
    history: portfolio.history,
  );
});
