import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';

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
  final double netWorth;
  final double totalAssets;
  final double totalLiabilities;

  /// Allocation share per asset-type (percent). Keyed by the stored asset-type
  /// string; the home row does not render it today but other surfaces may.
  final Map<String, double> allocation;

  const FinanceDashboardVM({
    required this.formattedNetWorth,
    required this.formattedAssets,
    required this.formattedLiabilities,
    required this.netWorth,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.allocation,
  });
}

/// Local-first single-user id used across onboarding writes.
const String _kLocalUserId = 'local_user';

final financeDashboardVMProvider = FutureProvider<FinanceDashboardVM>((
  ref,
) async {
  // Recompute for every finance owner; never keep the previous owner's VM.
  ref.watch(financeOwnerEpochProvider);
  final repo = ref.watch(financeReadRepositoryProvider);
  // Without those whose value waits for a choice and had no common one.
  final open = await leftOutOf(ref, 'finance_holding');
  final assets = [
    for (final a in await repo.getAssets())
      if (!open.contains(a.id)) a,
  ];
  final profile = await repo.getFinanceProfile(_kLocalUserId);

  final symbol = CurrencyService.symbol(profile?.currency ?? 'USD');

  double valueOf(Asset a) =>
      a.currentValueOverride ?? (a.quantity * a.avgPrice);

  final totalAssets = assets.fold<double>(0, (sum, a) => sum + valueOf(a));
  const totalLiabilities =
      0.0; // No liabilities table yet → net worth = assets.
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
    netWorth: netWorth,
    totalAssets: totalAssets,
    totalLiabilities: totalLiabilities,
    allocation: allocation,
  );
});
