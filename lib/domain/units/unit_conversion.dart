class UnitConversion {
  static const double lbToKgRatio = 0.45359237;
  static const double ozToMlRatio = 29.5735295625;

  static double lbToKg(double lb) => lb * lbToKgRatio;
  static double kgToLb(double kg) => kg / lbToKgRatio;

  static double ozToMl(double oz) => oz * ozToMlRatio;
  static double mlToOz(double ml) => ml / ozToMlRatio;

  // Clamps percentage between 0.0 and 1.0
  static double clampPercent(double value) {
    if (value < 0.0) return 0.0;
    if (value > 1.0) return 1.0;
    return value;
  }
}
