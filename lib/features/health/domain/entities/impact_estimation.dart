/// Actionable behavioral levers for UHIv2 Impact Estimator.
///
/// Each lever maps to a modifiable behavior with sufficient historical
/// correlation to UHIv2 components. Lab changes are excluded.
enum ActionableLever {
  increaseSleepDuration,
  reduceSleepDebt,
  reduceTrainingLoadSpike,
  increaseProteinIntake,
  increaseWeeklyActivityMinutes,
  reduceStressScore,
  reduceScreenTimeAtNight,
  improveRoutineAdherence,
}

/// Result of the Impact Estimator Engine.
///
/// Estimates the potential short-term (7–30 day) impact of a behavioral change
/// on UHIv2, based purely on historical correlations and trend responsiveness.
///
/// STRICT: No medical claims. No diagnosis. No deterministic prediction.
/// Always labeled as "Estimated impact based on historical trends."
class ImpactEstimation {
  /// The behavioral action being estimated.
  final ActionableLever actionType;

  /// Human-readable action description for UI.
  final String actionTitle;

  /// Suggested target change (e.g., "+30 min sleep", "-2 hours sleep debt").
  final String targetChangeDescription;

  /// Estimated delta in UHIv2 total score (can be positive or negative).
  final double expectedDeltaIndex;

  /// Confidence in this estimate (0..1). Never 1.0.
  final double confidence;

  /// Human-readable reasoning explaining the estimate.
  final String reasoning;

  /// Timeframe in days (7 or 30).
  final int timeframeDays;

  /// Components affected (e.g., Sleep, Recovery, Stress).
  final List<String> affectedComponents;

  /// Mandatory disclaimer label.
  static const String disclaimerLabel =
      'Estimate based on historical personal trends. Not medical advice.';

  const ImpactEstimation({
    required this.actionType,
    required this.actionTitle,
    required this.targetChangeDescription,
    required this.expectedDeltaIndex,
    required this.confidence,
    required this.reasoning,
    required this.timeframeDays,
    this.affectedComponents = const [],
  });

  /// Confidence tier for UI display.
  String get confidenceTier {
    if (confidence >= 0.7) return 'Moderate-High';
    if (confidence >= 0.4) return 'Moderate';
    return 'Low';
  }

  Map<String, dynamic> toJson() => {
        'actionType': actionType.name,
        'actionTitle': actionTitle,
        'targetChangeDescription': targetChangeDescription,
        'expectedDeltaIndex': expectedDeltaIndex,
        'confidence': confidence,
        'reasoning': reasoning,
        'timeframeDays': timeframeDays,
        'affectedComponents': affectedComponents,
      };

  factory ImpactEstimation.fromJson(Map<String, dynamic> json) =>
      ImpactEstimation(
        actionType: ActionableLever.values.firstWhere(
          (e) => e.name == json['actionType'],
          orElse: () => ActionableLever.increaseSleepDuration,
        ),
        actionTitle: json['actionTitle'] as String,
        targetChangeDescription:
            json['targetChangeDescription'] as String? ?? '',
        expectedDeltaIndex: (json['expectedDeltaIndex'] as num).toDouble(),
        confidence: (json['confidence'] as num).toDouble(),
        reasoning: json['reasoning'] as String,
        timeframeDays: (json['timeframeDays'] as num?)?.toInt() ?? 30,
        affectedComponents:
            List<String>.from(json['affectedComponents'] ?? []),
      );
}

/// Future-ready structure for calibration feedback loop.
///
/// Stores planned action vs actual outcome for future calibration.
/// Calibration logic is NOT implemented — structure only.
class ImpactOutcomeRecord {
  final String id;
  final String plannedAction;
  final double estimatedDelta;
  final double? actualDeltaAfterPeriod;
  final double? errorMargin;
  final DateTime createdAt;
  final int timeframeDays;

  const ImpactOutcomeRecord({
    required this.id,
    required this.plannedAction,
    required this.estimatedDelta,
    this.actualDeltaAfterPeriod,
    this.errorMargin,
    required this.createdAt,
    this.timeframeDays = 30,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'plannedAction': plannedAction,
        'estimatedDelta': estimatedDelta,
        'actualDeltaAfterPeriod': actualDeltaAfterPeriod,
        'errorMargin': errorMargin,
        'createdAt': createdAt.toIso8601String(),
        'timeframeDays': timeframeDays,
      };

  factory ImpactOutcomeRecord.fromJson(Map<String, dynamic> json) =>
      ImpactOutcomeRecord(
        id: json['id'] as String,
        plannedAction: json['plannedAction'] as String,
        estimatedDelta: (json['estimatedDelta'] as num).toDouble(),
        actualDeltaAfterPeriod:
            (json['actualDeltaAfterPeriod'] as num?)?.toDouble(),
        errorMargin: (json['errorMargin'] as num?)?.toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        timeframeDays: (json['timeframeDays'] as num?)?.toInt() ?? 30,
      );
}
