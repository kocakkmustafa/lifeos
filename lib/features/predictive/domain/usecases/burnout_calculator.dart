/// Calculates burnout risk and motivation projection based on user metrics.
class BurnoutCalculator {
  /// Calculates burnout risk score from 0 (no risk) to 100 (critical).
  ///
  /// - [avgMood] average mood score 1-5
  /// - [avgSleep] average sleep hours
  /// - [workloadScore] workload intensity 0-10
  double calculateRisk({
    required double avgMood,
    required double avgSleep,
    required double workloadScore,
  }) {
    // Mood factor: low mood → high risk (inverted, scaled to 0-35)
    final moodFactor = ((5.0 - avgMood.clamp(1.0, 5.0)) / 4.0) * 35.0;

    // Sleep factor: less than 7h → higher risk (scaled to 0-35)
    final sleepDeficit = (7.0 - avgSleep.clamp(3.0, 10.0)).clamp(0.0, 4.0);
    final sleepFactor = (sleepDeficit / 4.0) * 35.0;

    // Workload factor: high workload → higher risk (scaled to 0-30)
    final workloadFactor = (workloadScore.clamp(0.0, 10.0) / 10.0) * 30.0;

    final risk = moodFactor + sleepFactor + workloadFactor;
    return risk.clamp(0.0, 100.0);
  }

  /// Projects motivation trend based on recent mood values.
  ///
  /// Returns a Turkish trend description string.
  String projectMotivation(List<double> recentMoods) {
    if (recentMoods.isEmpty) return 'Veri yetersiz';
    if (recentMoods.length < 3) return 'Daha fazla veri gerekli';

    // Calculate simple linear trend
    final n = recentMoods.length;
    double sumX = 0, sumY = 0, sumXY = 0, sumX2 = 0;

    for (var i = 0; i < n; i++) {
      sumX += i;
      sumY += recentMoods[i];
      sumXY += i * recentMoods[i];
      sumX2 += i * i;
    }

    final denominator = n * sumX2 - sumX * sumX;
    if (denominator == 0) return 'Sabit trend';

    final slope = (n * sumXY - sumX * sumY) / denominator;

    // Interpret slope
    if (slope > 0.15) return 'Yukselis trendinde — motivasyon artiyor';
    if (slope > 0.05) return 'Hafif yukselis — olumlu seyir';
    if (slope > -0.05) return 'Sabit — dengeli motivasyon';
    if (slope > -0.15) return 'Hafif dusus — dikkat edilmeli';
    return 'Belirgin dusus — mudahale oneriliyor';
  }
}
