import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';

/// A single subscore result with evidence metadata.
///
/// Every subscore carries:
/// - [value]: 0..100
/// - [confidence]: 0..1 based on data completeness and measurement count
/// - [explain]: human-readable breakdown of contributing factors
/// - [sourcesUsed]: list of data sources that fed this score
/// - [guidelineRef]: the guideline or scale the score is based on
class SubScore {
  final HealthDimension dimension;
  final double value;
  final double confidence;
  final List<String> explain;
  final List<String> sourcesUsed;
  final String guidelineRef;

  /// The measured values the score read, by name (for the cardiometabolic
  /// score: `systolic`, `diastolic` in mmHg, `hba1c` in %), so that a warning
  /// can name the value that is out of range in the app language.
  final Map<String, double> measured;

  const SubScore({
    required this.dimension,
    required this.value,
    required this.confidence,
    this.explain = const [],
    this.sourcesUsed = const [],
    this.guidelineRef = '',
    this.measured = const {},
  });

  Map<String, dynamic> toJson() => {
    'dimension': dimension.name,
    'value': value,
    'confidence': confidence,
    'explain': explain,
    'sourcesUsed': sourcesUsed,
    'guidelineRef': guidelineRef,
    if (measured.isNotEmpty) 'measured': measured,
  };

  factory SubScore.fromJson(Map<String, dynamic> json) => SubScore(
    dimension: HealthDimension.values.firstWhere(
      (d) => d.name == json['dimension'],
      orElse: () => HealthDimension.fitness,
    ),
    value: (json['value'] as num).toDouble(),
    confidence: (json['confidence'] as num).toDouble(),
    explain: List<String>.from(json['explain'] ?? []),
    sourcesUsed: List<String>.from(json['sourcesUsed'] ?? []),
    guidelineRef: json['guidelineRef'] as String? ?? '',
    measured: {
      for (final e in (json['measured'] as Map? ?? const {}).entries)
        if (e.value is num) '${e.key}': (e.value as num).toDouble(),
    },
  );
}

/// The composite Health Index result, combining all subscores
/// using goal-profile-specific weights.
class ComputedHealthScore {
  final DateTime computedAt;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final HealthGoalProfile profile;
  final Map<HealthDimension, SubScore> subScores;
  final Map<HealthDimension, double> appliedWeights;
  final double totalScore;
  final double totalConfidence;
  final List<String> explain;

  const ComputedHealthScore({
    required this.computedAt,
    required this.rangeStart,
    required this.rangeEnd,
    required this.profile,
    required this.subScores,
    required this.appliedWeights,
    required this.totalScore,
    required this.totalConfidence,
    this.explain = const [],
  });

  Map<String, dynamic> toJson() => {
    'computedAt': computedAt.toIso8601String(),
    'rangeStart': rangeStart.toIso8601String(),
    'rangeEnd': rangeEnd.toIso8601String(),
    'profile': profile.name,
    'subScores': subScores.map((k, v) => MapEntry(k.name, v.toJson())),
    'appliedWeights': appliedWeights.map((k, v) => MapEntry(k.name, v)),
    'totalScore': totalScore,
    'totalConfidence': totalConfidence,
    'explain': explain,
  };
}

/// Data-quality metadata per widget/metric.
class DataQualityBadge {
  final double autoPercent;
  final double manualPercent;
  final DateTime? lastSyncTime;
  final int measurementCount;

  const DataQualityBadge({
    this.autoPercent = 0,
    this.manualPercent = 100,
    this.lastSyncTime,
    this.measurementCount = 0,
  });
}
