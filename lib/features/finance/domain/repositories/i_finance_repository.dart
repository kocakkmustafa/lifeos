import '../entities/asset.dart';
import '../entities/financial_health.dart';
import '../entities/fire_projection.dart';
import '../../models/finance_models.dart'; // Using existing MarketNews for now, or should ideally move/refactor it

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
