import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/finance/domain/entities/financial_health.dart';
import 'package:lifeos/features/finance/domain/entities/fire_projection.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';
import 'package:lifeos/app/di/finance_providers.dart';

// 2. Portfolio Provider
final portfolioProvider = FutureProvider<Portfolio>((ref) async {
  final repository = ref.watch(financeRepositoryProvider);
  return repository.getPortfolio();
});

// 3. Financial Health Provider
final financialHealthProvider =
    FutureProvider<FinancialHealthScore>((ref) async {
  final repository = ref.watch(financeRepositoryProvider);
  return repository.getFinancialHealthScore();
});

// 4. FIRE Projection Provider
final fireProjectionProvider = FutureProvider<FireProjection>((ref) async {
  final repository = ref.watch(financeRepositoryProvider);
  return repository.getFireProjection();
});

// 5. Market News Provider
final marketNewsProvider = FutureProvider<List<MarketNews>>((ref) async {
  final repository = ref.watch(financeRepositoryProvider);
  return repository.getMarketNews();
});

// 6. Target Allocation Provider
final targetAllocationProvider =
    FutureProvider<Map<AssetType, double>>((ref) async {
  final repository = ref.watch(financeRepositoryProvider);
  return repository.getTargetAllocation();
});

// 7. Budget Provider
final budgetProvider = FutureProvider<List<BudgetCategory>>((ref) async {
  final repository = ref.watch(financeRepositoryProvider);
  return repository.getBudgets();
});

// 8. Goal Provider
final goalProvider = FutureProvider<List<FinancialGoal>>((ref) async {
  final repository = ref.watch(financeRepositoryProvider);
  return repository.getGoals();
});

// 9. Transaction Provider
final transactionProvider = FutureProvider<List<Transaction>>((ref) async {
  final repository = ref.watch(financeRepositoryProvider);
  return repository.getTransactions();
});
