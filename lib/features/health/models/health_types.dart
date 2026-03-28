
enum HealthMetricType {
  heartRate,
  bloodOxygen,
  bodyTemp,
  bloodGlucose,
  weight,
  bodyFat,
  muscleMass,
  sleepDuration,
  sleepQuality,
  stressLevel,
  energyLevel,
  steps,
  activeMinutes,
}

enum JournalEntryType {
  sugar,
  alcohol,
  caffeine,
  mood,
  hydration,
  screenTimeInBed,
  lateMeal,
}

enum BodyRegion {
  arms,
  chest,
  back,
  abs,
  waist,
  hips,
  legs,
  shoulders,
}

enum MetricSource {
  manual,
  wearable,
  healthApi,
  mock,
}

class HealthMetric {
  final String id;
  final HealthMetricType type;
  final double value;
  final String unit;
  final DateTime timestamp;
  final MetricSource source;

  HealthMetric({
    required this.id,
    required this.type,
    required this.value,
    required this.unit,
    required this.timestamp,
    required this.source,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.name,
        'value': value,
        'unit': unit,
        'timestamp': timestamp.toIso8601String(),
        'source': source.name,
      };

  factory HealthMetric.fromMap(Map<String, dynamic> map) => HealthMetric(
        id: map['id'],
        type: HealthMetricType.values.firstWhere((e) => e.name == map['type'], orElse: () => HealthMetricType.heartRate),
        value: map['value'],
        unit: map['unit'],
        timestamp: DateTime.parse(map['timestamp']),
        source: MetricSource.values.firstWhere((e) => e.name == map['source'], orElse: () => MetricSource.manual),
      );
}

class DailyJournal {
  final DateTime date;
  final Map<JournalEntryType, double> inputs; // key: type, value: numeric value
  final String? notes;

  DailyJournal({
    required this.date,
    this.inputs = const {},
    this.notes,
  });

  DailyJournal copyWith({
    DateTime? date,
    Map<JournalEntryType, double>? inputs,
    String? notes,
  }) {
    return DailyJournal(
      date: date ?? this.date,
      inputs: inputs ?? this.inputs,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
        'date': date.toIso8601String(),
        'inputs': inputs.map((k, v) => MapEntry(k.name, v)),
        'notes': notes,
      };

  factory DailyJournal.fromMap(Map<String, dynamic> map) => DailyJournal(
        date: DateTime.parse(map['date']),
        inputs: (map['inputs'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(
            JournalEntryType.values.firstWhere((e) => e.name == k),
            (v as num).toDouble(),
          ),
        ),
        notes: map['notes'],
      );
}

class BodyComposition {
  final DateTime date;
  final double weight;
  final double bodyFatPercentage;
  final double muscleMassPercentage;
  final Map<BodyRegion, double> regionMeasurements; // cm

  BodyComposition({
    required this.date,
    required this.weight,
    required this.bodyFatPercentage,
    required this.muscleMassPercentage,
    this.regionMeasurements = const {},
  });

  Map<String, dynamic> toMap() => {
        'date': date.toIso8601String(),
        'weight': weight,
        'bodyFatPercentage': bodyFatPercentage,
        'muscleMassPercentage': muscleMassPercentage,
        'regionMeasurements':
            regionMeasurements.map((k, v) => MapEntry(k.name, v)),
      };

  factory BodyComposition.fromMap(Map<String, dynamic> map) => BodyComposition(
        date: DateTime.parse(map['date']),
        weight: (map['weight'] as num).toDouble(),
        bodyFatPercentage: (map['bodyFatPercentage'] as num).toDouble(),
        muscleMassPercentage: (map['muscleMassPercentage'] as num).toDouble(),
        regionMeasurements:
            (map['regionMeasurements'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(
            BodyRegion.values.firstWhere((e) => e.name == k),
            (v as num).toDouble(),
          ),
        ),
      );
}

class DailyHealthSummary {
  final DateTime date;
  final double fitnessScore; // 0-100
  final double dietScore; // 0-100
  final double recoveryScore; // 0-100
  final double sleepScore; // 0-100
  final double stressLevel; // 0-10 (visual gradient)
  final double energyLevel; // 0-10 (visual gradient)

  DailyHealthSummary({
    required this.date,
    this.fitnessScore = 0,
    this.dietScore = 0,
    this.recoveryScore = 0,
    this.sleepScore = 0,
    this.stressLevel = 5,
    this.energyLevel = 5,
  });

  Map<String, dynamic> toMap() => {
        'date': date.toIso8601String(),
        'fitnessScore': fitnessScore,
        'dietScore': dietScore,
        'recoveryScore': recoveryScore,
        'sleepScore': sleepScore,
        'stressLevel': stressLevel,
        'energyLevel': energyLevel,
      };

  factory DailyHealthSummary.fromMap(Map<String, dynamic> map) =>
      DailyHealthSummary(
        date: DateTime.parse(map['date']),
        fitnessScore: (map['fitnessScore'] as num).toDouble(),
        dietScore: (map['dietScore'] as num).toDouble(),
        recoveryScore: (map['recoveryScore'] as num).toDouble(),
        sleepScore: (map['sleepScore'] as num).toDouble(),
        stressLevel: (map['stressLevel'] as num).toDouble(),
        energyLevel: (map['energyLevel'] as num).toDouble(),
      );
}
