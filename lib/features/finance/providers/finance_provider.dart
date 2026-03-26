import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/finance/domain/repositories/i_finance_repository.dart';
import 'package:lifeos/features/finance/data/datasources/finance_mock_datasource.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository_impl.dart';
import 'package:lifeos/features/finance/domain/entities/financial_health.dart';
import 'package:lifeos/features/finance/domain/entities/fire_projection.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';

// 1. Repository Provider
final financeRepositoryProvider = Provider<IFinanceRepository>((ref) {
  return FinanceRepositoryImpl(FinanceMockDataSource());
});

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
