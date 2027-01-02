import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:lifeos/features/finance/domain/providers/money_days_provider.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

/// Finans ekranlarının okuduğu sağlayıcılar. Gider/gelir yazan her yol
/// (sohbet, günlük, Nehir yakalama, hızlı kayıt) yazımdan sonra
/// [invalidateFinanceProviders] çağırır; ayrı ayrı liste tutulmaz.
/// `invalidate` olarak `ref.invalidate` ya da `container.invalidate` verilir.
List<ProviderOrFamily> get financeProvidersToRefresh => [
  todayTransactionsProvider,
  budgetsProvider,
  weeklyReflectionProvider,
  monthlyIncomeProvider,
  cashflowScenario30Provider,
  cashflowScenario90Provider,
  financeMonthSummaryProvider,
  financeMonthTransactionsProvider,
  moneyDaysProvider,
];

void invalidateFinanceProviders(void Function(ProviderOrFamily) invalidate) {
  for (final p in financeProvidersToRefresh) {
    invalidate(p);
  }
}
