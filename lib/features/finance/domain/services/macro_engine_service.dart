class MacroEngineService {
  /// Inflation Rate based on country API (mocked for now, AI updates monthly)
  double getInflationRate(String countryCode) {
    // Default mock values
    switch (countryCode.toUpperCase()) {
      case 'US':
        return 0.032;
      case 'UK':
        return 0.040;
      case 'TR':
        return 0.450;
      default:
        return 0.030;
    }
  }

  /// Withdrawal Rate default 4%, country-adjusted
  double getWithdrawalRate(String countryCode) {
    // In high inflation countries, withdrawal rate might need adjustment
    // or typically we stick to 4% and adjust expected nominal returns.
    if (countryCode.toUpperCase() == 'TR') {
      return 0.05; // Slightly higher example adjustment
    }
    return 0.04;
  }

  /// Growth Rate - weighted portfolio expected return
  /// AI sets these expected returns per asset class.
  double getGrowthRate(Map<String, double> assetWeights,
      Map<String, double> assetExpectedReturns) {
    double totalGrowth = 0.0;
    for (var entry in assetWeights.entries) {
      final expectedReturn = assetExpectedReturns[entry.key] ?? 0.0;
      totalGrowth += entry.value * expectedReturn;
    }
    return totalGrowth;
  }
}
