import 'package:lifeos/features/finance/domain/repositories/i_finance_repository.dart';
import 'package:lifeos/features/finance/domain/entities/financial_health.dart';
import 'package:lifeos/features/finance/domain/entities/fire_projection.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';
import 'package:lifeos/features/finance/data/datasources/finance_mock_datasource.dart';

class FinanceRepositoryImpl implements IFinanceRepository {
  final FinanceMockDataSource _dataSource;

  FinanceRepositoryImpl(this._dataSource);

  @override
  Future<Portfolio> getPortfolio() async {
    final assets = await _dataSource.getAssets();
    final liabilities = await _dataSource.getLiabilities();

    // Calculate simulated growth based on mock data logic
    // In a real app this would come from the API
    const dailyGrowth = 1.2;
    const monthlyGrowth = 8.5;
    const ytdGrowth = 24.3;

    final history = await _dataSource.getPortfolioHistory();

    return Portfolio(
      assets: assets,
      liabilities: liabilities,
      dailyGrowthPercent: dailyGrowth,
      monthlyGrowthPercent: monthlyGrowth,
      ytdGrowthPercent: ytdGrowth,
      history: history,
    );
  }

  @override
  Future<FinancialHealthScore> getFinancialHealthScore() async {
    return await _dataSource.getFinancialHealthScore();
  }

  @override
  Future<FireProjection> getFireProjection() async {
    return await _dataSource.getFireProjection();
  }

  @override
  Future<List<MarketNews>> getMarketNews() async {
    return await _dataSource.getMarketNews();
  }

  @override
  Future<Map<AssetType, double>> getTargetAllocation() async {
    return await _dataSource.getTargetAllocation();
  }

  @override
  Future<List<BudgetCategory>> getBudgets() async {
    return await _dataSource.getBudgets();
  }

  @override
  Future<List<FinancialGoal>> getGoals() async {
    return await _dataSource.getGoals();
  }

  @override
  Future<List<Transaction>> getTransactions() async {
    return await _dataSource.getTransactions();
  }
}
