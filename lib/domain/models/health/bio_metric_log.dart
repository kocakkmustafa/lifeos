class BioMetricLog {
  final double weightKg;
  final double bodyFatPct;
  final double muscleMassKg;
  final Map<String, double> measurements; // waist, chest, etc.
  final int restingHR;
  final String bloodPressure;
  final double bloodSugar;

  BioMetricLog({
    required this.weightKg,
    this.bodyFatPct = 0,
    this.muscleMassKg = 0,
    this.measurements = const {},
    this.restingHR = 0,
    this.bloodPressure = '',
    this.bloodSugar = 0,
  });

  Map<String, dynamic> toMap() => {
        'weightKg': weightKg,
        'bodyFatPct': bodyFatPct,
        'muscleMassKg': muscleMassKg,
        'measurements': measurements,
        'restingHR': restingHR,
        'bloodPressure': bloodPressure,
        'bloodSugar': bloodSugar,
        'category': 'biometrics',
      };
}
