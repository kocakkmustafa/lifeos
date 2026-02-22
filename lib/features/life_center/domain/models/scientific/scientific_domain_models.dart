
// 1. ANSWERS
class ScientificAnswer {
  final String questionId;
  final dynamic value; // int or String (for some rare inputs)
  final DateTime answeredAt;

  const ScientificAnswer({
    required this.questionId,
    required this.value,
    required this.answeredAt,
  });

  ScientificAnswer copyWith({
    String? questionId,
    dynamic value,
    DateTime? answeredAt,
  }) {
    return ScientificAnswer(
      questionId: questionId ?? this.questionId,
      value: value ?? this.value,
      answeredAt: answeredAt ?? this.answeredAt,
    );
  }
}

// 2. SCALE RESULTS
class ScientificScaleResult {
  final String scaleName; // 'cfpb', 'swls', etc.
  final double score; // 0-100 normalized
  final bool isProvisional; // True if calculated with partial data
  final DateTime calculatedAt;

  const ScientificScaleResult({
    required this.scaleName,
    required this.score,
    required this.isProvisional,
    required this.calculatedAt,
  });
}

// 3. PROFILE
class ScientificProfile {
  final List<ScientificAnswer> answers;
  final List<ScientificScaleResult> results;
  final int version;
  final DateTime? lastUpdated;

  const ScientificProfile({
    required this.answers,
    required this.results,
    required this.version,
    this.lastUpdated,
  });

  factory ScientificProfile.empty() {
    return const ScientificProfile(
      answers: [],
      results: [],
      version: 1,
      lastUpdated: null,
    );
  }

  // Helper
  DateTime get lastUpdatedDate => lastUpdated ?? DateTime.now();

  // Derived Helpers
  bool get isEmpty => answers.isEmpty;
  
  Map<String, dynamic> get answerMap {
    return {for (var a in answers) a.questionId: a.value};
  }

  // Completeness Checks
  bool get cfpbCompleted => _hasCount('cfpb', 10);
  bool get swlsCompleted => _hasCount('swls', 5);
  bool get bscsCompleted => _hasCount('bscs', 6); // Short form is minimal
  bool get panasCompleted => _hasCount('panas', 20);
  bool get permaCompleted => _hasCount('perma', 5); // Mini
  bool get vlqCompleted => _hasCount('vlq', 8);
  bool get energyCalibrated => answerMap.containsKey('sleep_hours') && answerMap.containsKey('exercise_min');

  bool _hasCount(String prefix, int target) {
    int count = 0;
    for (var a in answers) {
      if (a.questionId.startsWith(prefix)) count++;
    }
    return count >= target;
  }

  double get completenessPercentage {
    int total = 7;
    int completed = 0;
    if (cfpbCompleted) completed++;
    if (swlsCompleted) completed++;
    if (bscsCompleted) completed++;
    if (panasCompleted) completed++;
    if (permaCompleted) completed++;
    if (vlqCompleted) completed++;
    if (energyCalibrated) completed++;
    return (completed / total);
  }
}

// 4. REPOSITORY INTERFACE
abstract class ScientificProfileRepository {
  /// Loads the active profile. Returns empty profile if none exists.
  Future<ScientificProfile> loadProfile();
  
  /// Saves a batch of answers. Updates existing ones if questionId matches.
  Future<void> saveAnswers(List<ScientificAnswer> newAnswers);
  
  /// Saves a calculated scale result.
  Future<void> saveScaleResult(ScientificScaleResult result);
  
  /// Starts a fresh calibration cycle (archives old one, increments version).
  Future<void> startNewCalibration();
  
  /// Clears current profile (Development/Reset).
  Future<void> clearProfile();
}
