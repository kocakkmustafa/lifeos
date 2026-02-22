import '../../data/dao/portfolio_dao.dart';

class FinanceMacroConfigService {
  final PortfolioDao portfolioDao;

  FinanceMacroConfigService(this.portfolioDao);

  /// Fixed withdrawal rate for safe retirement (e.g., 4% rule)
  /// User CANNOT modify these values directly; future API integration will override them.
  double getWithdrawalRate() => 0.04;

  /// Expected average inflation rate
  /// User CANNOT modify these values directly; future API integration will override them.
  double getInflationRate() => 0.03;

  /// Computes the expected growth rate as the weighted portfolio return based on current allocations
  Future<double> getExpectedGrowthRate() async {
    final weights = await portfolioDao.getAllocationWeights();
    if (weights.isEmpty) return 0.0;

    final assets = await portfolioDao.getAssets();
    double expectedGrowth = 0.0;

    for (final asset in assets) {
      final weight = weights[asset.id] ?? 0.0;
      // In absence of historical price tracking, we might use a proxy or placeholder on the asset
      // For now, assume asset.expectedReturn or fallback. Assuming asset has something or we use a macro.
      // Since the actual asset model in portfolio_assets.dart doesn't have expectedReturn, 
      // we'll return a static growth rate default for now until an external API drives it, 
      // or we can use the beta parameter if available.
      // E.g., baseline market return (7%) * asset beta.
      final assetExpectedReturn = 0.07 * (asset.beta); 
      expectedGrowth += (assetExpectedReturn * weight);
    }

    return expectedGrowth > 0.0 ? expectedGrowth : 0.07; // Default 7% if empty or 0 beta
  }

  /// Computes the overall portfolio volatility as the weighted average of asset volatilities
  Future<double> getPortfolioVolatility() async {
    final weights = await portfolioDao.getAllocationWeights();
    if (weights.isEmpty) return 0.0;

    final assets = await portfolioDao.getAssets();
    double portfolioVolatility = 0.0;

    for (final asset in assets) {
      final weight = weights[asset.id] ?? 0.0;
      portfolioVolatility += ((asset.volatility) * weight);
    }

    return portfolioVolatility;
  }
}
