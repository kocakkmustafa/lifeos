import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';

/// Home finance dashboard view-model.
///
/// Computed entirely from REAL on-device data — the Drift `Assets` table
/// written during onboarding. Net worth is the sum of user-entered asset
/// values (`currentValueOverride`, else `quantity * avgPrice`); there are no
/// mock holdings and no live market prices (keeps finance fully on-device and
/// clear of investment/stock-trading framing). When the user has no assets the
/// dashboard honestly shows a zero net worth and an empty trend.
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

  /// Allocation share per asset-type (percent). Keyed by the stored asset-type
  /// string; the home row does not render it today but other surfaces may.
  final Map<String, double> allocation;
  final List<FlSpot> history;

  const FinanceDashboardVM({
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

/// Local-first single-user id used across onboarding writes.
const String _kLocalUserId = 'local_user';

final financeDashboardVMProvider =
    FutureProvider<FinanceDashboardVM>((ref) async {
  final repo = ref.watch(financeReadRepositoryProvider);
  final assets = await repo.getAssets();
  final profile = await repo.getFinanceProfile(_kLocalUserId);

  final symbol = CurrencyService.symbol(profile?.currency ?? 'USD');

  double valueOf(Asset a) => a.currentValueOverride ?? (a.quantity * a.avgPrice);

  final totalAssets =
      assets.fold<double>(0, (sum, a) => sum + valueOf(a));
  const totalLiabilities = 0.0; // No liabilities table yet → net worth = assets.
  final netWorth = totalAssets - totalLiabilities;

  final allocation = <String, double>{};
  if (totalAssets > 0) {
    for (final a in assets) {
      allocation[a.assetType] =
          (allocation[a.assetType] ?? 0) + (valueOf(a) / totalAssets) * 100;
    }
  }

  // Locale-aware grouping (e.g. 1,000,000 in en; 1.000.000 in de/tr;
  // 1 000 000 in fr/ru). Uses intl's default locale, synced to the active
  // app locale in app.dart's MaterialApp builder.
  final numberFmt = NumberFormat.decimalPattern();
  numberFmt.maximumFractionDigits = 0;
  String money(double v) => '$symbol${numberFmt.format(v)}';

  return FinanceDashboardVM(
    formattedNetWorth: money(netWorth),
    formattedAssets: money(totalAssets),
    formattedLiabilities: money(totalLiabilities),
    formattedDailyChange: '0.0%',
    formattedMonthlyChange: '0.0%',
    formattedYtdChange: '0.0%',
    dailyChangePercent: 0,
    monthlyChangePercent: 0,
    ytdChangePercent: 0,
    netWorth: netWorth,
    totalAssets: totalAssets,
    totalLiabilities: totalLiabilities,
    allocation: allocation,
    history: const [],
  );
});
