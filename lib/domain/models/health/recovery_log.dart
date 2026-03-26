class RecoveryLog {
  final double sleepHours;
  final int sleepQuality; // 1-100
  final int deepSleepMin;
  final int remSleepMin;
  final List<String> sorenessMap;

  RecoveryLog({
    this.sleepHours = 0,
    this.sleepQuality = 0,
    this.deepSleepMin = 0,
    this.remSleepMin = 0,
    this.sorenessMap = const [],
  });

  double get readinessScore {
    // readiness = (SleepQuality * 0.6) + ((10 - SorenessCount) * 4)
    // Capped at 10.
    final sorenessImpact = (10 - sorenessMap.length) * 0.4;
    final sleepImpact = (sleepQuality / 100) * 0.6 * 10;
    return (sleepImpact + sorenessImpact).clamp(0, 10);
  }

  Map<String, dynamic> toMap() => {
        'sleepHours': sleepHours,
        'sleepQuality': sleepQuality,
        'deepSleepMin': deepSleepMin,
        'remSleepMin': remSleepMin,
        'sorenessMap': sorenessMap,
        'readinessScore': readinessScore,
        'category': 'recovery',
      };
}
