import 'dart:math' as math;

/// Macro economic model for financial planning
class MacroEngineService {
  /// User-overridden inflation rates (per country)
  final Map<String, double> _userInflationOverrides = {};

  /// Inflation Rate based on country code with support for overrides
  /// Updated with 2026 estimates
  double getInflationRate(String countryCode, {double? override}) {
    // Check user override first
    if (_userInflationOverrides.containsKey(countryCode.toUpperCase())) {
      return _userInflationOverrides[countryCode.toUpperCase()]!;
    }

    // Use provided override
    if (override != null) {
      return override;
    }

    // Default values (updated for 2026)
    switch (countryCode.toUpperCase()) {
      case 'US':
        return 0.032; // 3.2% - US inflation target
      case 'UK':
        return 0.040; // 4.0% - Bank of England target
      case 'CA':
        return 0.025; // 2.5% - Bank of Canada target
      case 'EU':
      case 'DE':
      case 'FR':
      case 'NL':
        return 0.020; // 2.0% - ECB target
      case 'JP':
        return 0.015; // 1.5% - Bank of Japan target
      case 'AU':
        return 0.025; // 2.5% - RBA target
      case 'TR':
        return 0.40; // 40% - High inflation environment (2026)
      case 'BR':
        return 0.06; // 6% - Brazil
      case 'IN':
        return 0.055; // 5.5% - India
      default:
        return 0.025; // Default 2.5%
    }
  }

  /// Set user-overridden inflation rate for a country
  void setInflationOverride(String countryCode, double rate) {
    _userInflationOverrides[countryCode.toUpperCase()] = rate;
  }

  /// Clear user override for a country
  void clearInflationOverride(String countryCode) {
    _userInflationOverrides.remove(countryCode.toUpperCase());
  }

  /// Get all countries with inflation data
  List<String> getAvailableCountries() {
    return [
      'US', 'UK', 'CA', 'EU', 'DE', 'FR', 'NL', 'JP', 'AU', 'TR', 'BR', 'IN'
    ];
  }

  /// Withdrawal Rate default 4%, country-adjusted
  /// Adjusted for high-inflation environments
  double getWithdrawalRate(String countryCode) {
    double inflation = getInflationRate(countryCode);

    // In high inflation countries (>10%), increase withdrawal rate
    // or adjust expected real returns downward
    if (inflation > 0.10) {
      return 0.05; // 5% for high inflation
    } else if (inflation > 0.05) {
      return 0.045; // 4.5% for moderate inflation
    }
    return 0.04; // Standard 4% rule
  }

  /// Growth Rate - weighted portfolio expected return
  /// AI sets these expected returns per asset class
  double getGrowthRate(Map<String, double> assetWeights,
      Map<String, double> assetExpectedReturns) {
    double totalGrowth = 0.0;
    for (var entry in assetWeights.entries) {
      final expectedReturn = assetExpectedReturns[entry.key] ?? 0.0;
      totalGrowth += entry.value * expectedReturn;
    }
    return totalGrowth;
  }

  /// Calculate real return (nominal return adjusted for inflation)
  /// Real Return = (1 + Nominal Return) / (1 + Inflation) - 1
  double calculateRealReturn({
    required double nominalReturn,
    required String countryCode,
    double? inflationOverride,
  }) {
    double inflation = getInflationRate(countryCode, override: inflationOverride);

    // Fisher equation for real returns
    if (inflation >= 1.0) {
      // Handle extreme inflation edge case
      return (nominalReturn - inflation) / (1 + inflation);
    }

    return ((1 + nominalReturn) / (1 + inflation)) - 1;
  }

  /// Project purchasing power over time
  /// Shows how much purchasing power is lost to inflation
  Map<int, double> projectPurchasingPower({
    required double initialValue,
    required String countryCode,
    required int years,
    double? inflationOverride,
  }) {
    Map<int, double> projection = {};
    double inflation = getInflationRate(countryCode, override: inflationOverride);

    for (int year = 0; year <= years; year++) {
      double purchasingPower = initialValue / math.pow(1 + inflation, year);
      projection[year] = purchasingPower;
    }

    return projection;
  }

  /// Calculate inflation-adjusted spending
  /// Shows how much nominal value you need to maintain same real purchasing power
  Map<int, double> projectNominalSpending({
    required double initialSpending,
    required String countryCode,
    required int years,
    double? inflationOverride,
  }) {
    Map<int, double> projection = {};
    double inflation = getInflationRate(countryCode, override: inflationOverride);

    for (int year = 0; year <= years; year++) {
      double nominalSpending = initialSpending * math.pow(1 + inflation, year);
      projection[year] = nominalSpending;
    }

    return projection;
  }
}
