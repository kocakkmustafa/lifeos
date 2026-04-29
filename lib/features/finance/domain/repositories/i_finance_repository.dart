import 'package:lifeos/features/finance/domain/entities/financial_health.dart';
import 'package:lifeos/features/finance/domain/entities/fire_projection.dart';
import 'package:lifeos/features/finance/models/finance_models.dart'; // Using existing MarketNews for now, or should ideally move/refactor it

abstract class IFinanceRepository {
  Future<Portfolio> getPortfolio();
  Future<FinancialHealthScore> getFinancialHealthScore();
  Future<FireProjection> getFireProjection();
  Future<List<MarketNews>> getMarketNews();
  Future<Map<AssetType, double>> getTargetAllocation();
  Future<List<BudgetCategory>> getBudgets();
  Future<List<FinancialGoal>> getGoals();
  Future<List<Transaction>> getTransactions();
}
