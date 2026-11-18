import 'dart:math';

class RiskNormalization {
  /// Normalizes any given value to a 0-100 scale based on defined min and max bounds.
  /// If clamp is true, it bounds the output strictly to [0, 100].
  static double normalizeTo0_100(
    double value,
    double minVal,
    double maxVal, {
    bool clampOutput = true,
  }) {
    if (maxVal == minVal) return 0.0;

    double normalized = ((value - minVal) / (maxVal - minVal)) * 100;

    if (clampOutput) {
      if (normalized > 100) return 100;
      if (normalized < 0) return 0;
    }

    return normalized;
  }

  /// Volatility input scale: 0.0 to 1.0 (where 0 is 0% and 1 is 100%).
  /// Extremely volatile portfolios approach 100 risk.
  static double volatilityScore(double volatility) {
    return normalizeTo0_100(volatility, 0.0, 0.40); // bounds 40% as max risk
  }

  /// Concentration (HHI) scale: 0.0 to 1.0. Lower HHI means more diversified.
  /// HHI of 1.0 (single asset) is max concentration risk.
  static double concentrationScore(double hhi) {
    return normalizeTo0_100(hhi, 0.0, 1.0);
  }

  /// Liquidity scale in months: 0 to 12.
  /// INVERTED: 0 months liquidity = 100 risk. 12+ months liquidity = 0 risk.
  static double liquidityScore(double liquidityMonths) {
    final cappedLiquidity = min(
      liquidityMonths,
      12.0,
    ); // anything above 12 is same zero risk
    return 100 - normalizeTo0_100(cappedLiquidity, 0.0, 12.0);
  }

  /// Debt Ratio scale: 0.0 to 1.0.
  /// 0 debt is 0 risk. Debt equal to 100% of assets is 100 risk.
  static double debtScore(double debtRatio) {
    return normalizeTo0_100(debtRatio, 0.0, 1.0);
  }

  /// Drawdown score input scale: 0.0 to 1.0.
  /// 0 drawdown is 0 risk. 50%+ max drawdown approaches max risk constraint.
  static double drawdownScore(double maxDrawdown) {
    return normalizeTo0_100(maxDrawdown, 0.0, 0.50);
  }
}
