import 'dart:math';

/// Risk zones for ACWR (Acute:Chronic Workload Ratio)
enum ACWRRiskZone {
  undertrained, // < 0.8
  optimal, // 0.8 - 1.3
  caution, // 1.3 - 1.5
  danger, // > 1.5
}

/// ACWR Analysis Result
class ACWRResult {
  final double acwrRatio;
  final double acuteLoad;
  final double chronicLoad;
  final ACWRRiskZone riskZone;
  final String riskLevel;
  final String trainingRecommendation;
  final String trainingRecommendationTurkish;
  final List<double> last7DaysLoad;
  final List<double> last28DaysLoad;
  final Map<String, double> baniesterModel;

  const ACWRResult({
    required this.acwrRatio,
    required this.acuteLoad,
    required this.chronicLoad,
    required this.riskZone,
    required this.riskLevel,
    required this.trainingRecommendation,
    required this.trainingRecommendationTurkish,
    required this.last7DaysLoad,
    required this.last28DaysLoad,
    required this.baniesterModel,
  });
}

/// ACWR Service based on Tim Gabbett's research on injury prevention
class ACWRService {
  /// Calculates ACWR and provides injury risk assessment
  ///
  /// Based on Tim Gabbett's research showing that rapid increases in training
  /// load increase injury risk. The sweet spot is 0.8-1.3 (no more than 10% increase week over week).
  static ACWRResult analyzeWorkloadRatio({
    required List<double> last7DaysLoads, // Daily loads (TRIMP) for last 7 days
    required List<double>
    last28DaysLoads, // Daily loads (TRIMP) for last 28 days
  }) {
    // Validate inputs
    if (last7DaysLoads.isEmpty || last28DaysLoads.isEmpty) {
      return _createEmptyResult();
    }

    // Calculate acute load (last 7 days)
    double acuteLoad = last7DaysLoads.fold(0.0, (sum, load) => sum + load);

    // Calculate chronic load (last 28 days rolling average)
    // Chronic load = average weekly load over 4 weeks
    double chronicLoad =
        last28DaysLoads.fold(0.0, (sum, load) => sum + load) / 4.0;

    // Prevent division by zero
    if (chronicLoad == 0) {
      return _createEmptyResult();
    }

    // Calculate ACWR ratio
    double acwrRatio = acuteLoad / chronicLoad;

    // Determine risk zone
    ACWRRiskZone riskZone;
    String riskLevel;
    if (acwrRatio < 0.8) {
      riskZone = ACWRRiskZone.undertrained;
      riskLevel = "Undertrained - Load increasing may improve fitness";
    } else if (acwrRatio <= 1.3) {
      riskZone = ACWRRiskZone.optimal;
      riskLevel = "Optimal - Sweet spot for training adaptation";
    } else if (acwrRatio <= 1.5) {
      riskZone = ACWRRiskZone.caution;
      riskLevel = "Caution - Elevated injury risk, monitor closely";
    } else {
      riskZone = ACWRRiskZone.danger;
      riskLevel = "Danger - Very high injury risk, reduce load immediately";
    }

    // Generate training recommendations
    String recommendation = _generateRecommendation(acwrRatio);
    String recommendationTurkish = _generateRecommendationTurkish(acwrRatio);

    // Banister Fitness-Fatigue Model
    Map<String, double> baniesterModel = _calculateBaniesterModel(
      last7DaysLoads,
      last28DaysLoads,
    );

    return ACWRResult(
      acwrRatio: acwrRatio,
      acuteLoad: acuteLoad,
      chronicLoad: chronicLoad,
      riskZone: riskZone,
      riskLevel: riskLevel,
      trainingRecommendation: recommendation,
      trainingRecommendationTurkish: recommendationTurkish,
      last7DaysLoad: last7DaysLoads,
      last28DaysLoad: last28DaysLoads,
      baniesterModel: baniesterModel,
    );
  }

  /// Calculate TRIMP (Training Impulse) from heart rate data
  /// TRIMP = duration(minutes) × ΔHR(HR - resting HR) × intensity factor
  static double calculateTRIMP({
    required int durationMinutes,
    required double averageHeartRate,
    required double restingHeartRate,
    required double maxHeartRate,
  }) {
    // ΔHR as percentage of heart rate reserve
    double hrReserve = maxHeartRate - restingHeartRate;
    if (hrReserve <= 0) return 0;

    double deltaHR = averageHeartRate - restingHeartRate;
    double intensityFraction = deltaHR / hrReserve;

    // Intensity factor (exponential weighting for higher intensities)
    // 0.5 for moderate intensity becomes ~1.0 or higher for high intensity
    double intensityFactor;
    if (intensityFraction <= 0) {
      intensityFactor = 0;
    } else if (intensityFraction < 0.5) {
      intensityFactor = intensityFraction * 0.75;
    } else if (intensityFraction < 0.85) {
      intensityFactor = 1.0 + (intensityFraction - 0.5) * 1.6;
    } else {
      intensityFactor = 2.1 + (intensityFraction - 0.85) * 3.0;
    }

    return durationMinutes * deltaHR * intensityFactor;
  }

  /// Generate English training recommendation
  static String _generateRecommendation(double acwrRatio) {
    if (acwrRatio < 0.8) {
      return "Load is below optimal. Consider gradually increasing training volume to "
          "improve fitness adaptation while maintaining safety.";
    } else if (acwrRatio <= 1.3) {
      return "Load is in optimal zone. Maintain current training intensity and "
          "volume to continue adaptation without excessive injury risk.";
    } else if (acwrRatio <= 1.5) {
      return "Load has increased significantly. Reduce intense training sessions "
          "and monitor for signs of fatigue. Consider more recovery days.";
    } else {
      return "ALERT: Training load has increased dangerously. Reduce volume and "
          "intensity immediately. Focus on recovery and avoid hard sessions.";
    }
  }

  /// Generate Turkish training recommendation
  static String _generateRecommendationTurkish(double acwrRatio) {
    if (acwrRatio < 0.8) {
      return "Yük optimal altında. Uyum iyileştirmeyi sağlamak için antrenman "
          "hacmini kademeli olarak artırmayı düşünün.";
    } else if (acwrRatio <= 1.3) {
      return "Yük optimal bölgede. Uyum ve gelişimi sağlamak için mevcut antrenman "
          "yoğunluğunu ve hacmini sürdürün.";
    } else if (acwrRatio <= 1.5) {
      return "Yük önemli ölçüde arttı. Yoğun antrenman seanslarını azaltın ve "
          "yorgunluk belirtilerini monitör edin. Daha fazla dinlenme günü ekleyin.";
    } else {
      return "UYARI: Antrenman yükü tehlikeli şekilde arttı. Hacim ve yoğunluğu "
          "hemen azaltın. Toparlanmaya odaklanın, yoğun seanslardan kaçının.";
    }
  }

  /// Banister Fitness-Fatigue Model
  /// Models fitness and fatigue as exponential decays with different time constants
  /// τ_fitness = 42 days (slow fitness decay)
  /// τ_fatigue = 11 days (quick fatigue decay)
  /// Net performance = fitness - fatigue
  static Map<String, double> _calculateBaniesterModel(
    List<double> last7DaysLoads,
    List<double> last28DaysLoads,
  ) {
    const double tauFitness = 42.0;
    const double tauFatigue = 11.0;
    const double k1 = 1.0; // Fitness sensitivity
    const double k2 = 2.0; // Fatigue sensitivity (typically higher)

    // Calculate fitness decay (exponential with tau=42)
    double fitness = 0.0;
    for (int i = 0; i < last28DaysLoads.length; i++) {
      double daysSince = (last28DaysLoads.length - i).toDouble();
      double decayFitness = exp(-daysSince / tauFitness);
      fitness += last28DaysLoads[i] * k1 * decayFitness;
    }

    // Calculate fatigue decay (exponential with tau=11)
    double fatigue = 0.0;
    for (int i = 0; i < last28DaysLoads.length; i++) {
      double daysSince = (last28DaysLoads.length - i).toDouble();
      double decayFatigue = exp(-daysSince / tauFatigue);
      fatigue += last28DaysLoads[i] * k2 * decayFatigue;
    }

    double netPerformance = fitness - fatigue;

    return {
      'fitness': fitness,
      'fatigue': fatigue,
      'netPerformance': netPerformance,
      'readinessScore': max(0.0, min(100.0, 50.0 + (netPerformance * 10))),
    };
  }

  /// Create empty result when input is invalid
  static ACWRResult _createEmptyResult() {
    return const ACWRResult(
      acwrRatio: 0.0,
      acuteLoad: 0.0,
      chronicLoad: 0.0,
      riskZone: ACWRRiskZone.optimal,
      riskLevel: "Insufficient data",
      trainingRecommendation:
          "Insufficient training data to assess workload ratio.",
      trainingRecommendationTurkish:
          "Workload oranını değerlendirmek için yeterli veri yok.",
      last7DaysLoad: [],
      last28DaysLoad: [],
      baniesterModel: {
        'fitness': 0.0,
        'fatigue': 0.0,
        'netPerformance': 0.0,
        'readinessScore': 50.0,
      },
    );
  }
}
