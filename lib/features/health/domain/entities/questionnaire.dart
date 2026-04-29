/// Validated questionnaire result storage.

/// PSS-10 (Perceived Stress Scale) result.
///
/// The PSS-10 is a validated 10-item instrument measuring perceived stress.
/// Items are rated 0-4. Items 4,5,7,8 (0-indexed: 3,4,6,7) are reverse-scored.
/// Total range: 0-40. Lower = less perceived stress.
///
/// Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983).
library;

class PSS10Result {
  final String id;
  final DateTime date;
  final List<int> responses; // 10 items, each 0-4
  final int totalScore; // 0-40 (computed)

  const PSS10Result({
    required this.id,
    required this.date,
    required this.responses,
    required this.totalScore,
  });

  /// Compute total with proper reverse scoring.
  static int computeTotal(List<int> responses) {
    if (responses.length != 10) return 0;
    int total = 0;
    for (int i = 0; i < 10; i++) {
      // Reverse score for items at index 3, 4, 6, 7
      if (i == 3 || i == 4 || i == 6 || i == 7) {
        total += (4 - responses[i]);
      } else {
        total += responses[i];
      }
    }
    return total;
  }

  /// Interpret PSS-10 total score.
  static String interpret(int total) {
    if (total <= 13) return 'Low perceived stress';
    if (total <= 26) return 'Moderate perceived stress';
    return 'High perceived stress';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'responses': responses,
        'totalScore': totalScore,
      };

  factory PSS10Result.fromJson(Map<String, dynamic> json) => PSS10Result(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        responses: List<int>.from(json['responses'] ?? []),
        totalScore: (json['totalScore'] as num).toInt(),
      );
}

/// The 10 PSS-10 question texts for UI rendering.
class PSS10Questions {
  PSS10Questions._();

  static const List<String> items = [
    'In the last month, how often have you been upset because of something that happened unexpectedly?',
    'In the last month, how often have you felt that you were unable to control the important things in your life?',
    'In the last month, how often have you felt nervous and stressed?',
    'In the last month, how often have you felt confident about your ability to handle your personal problems?', // reverse
    'In the last month, how often have you felt that things were going your way?', // reverse
    'In the last month, how often have you found that you could not cope with all the things that you had to do?',
    'In the last month, how often have you been able to control irritations in your life?', // reverse
    'In the last month, how often have you felt that you were on top of things?', // reverse
    'In the last month, how often have you been angered because of things that were outside of your control?',
    'In the last month, how often have you felt difficulties were piling up so high that you could not overcome them?',
  ];

  static const List<String> options = [
    'Never',
    'Almost Never',
    'Sometimes',
    'Fairly Often',
    'Very Often',
  ];

  /// Indices of reverse-scored items (0-based).
  static const reverseIndices = {3, 4, 6, 7};
}

/// PSQI (Pittsburgh Sleep Quality Index) monthly result.
///
/// The PSQI is a validated 19-item self-rated questionnaire measuring sleep quality.
/// Global score range: 0-21. Score > 5 = "poor sleep quality".
///
/// Reference: Buysse, D.J. et al. (1989).
class PSQIResult {
  final String id;
  final DateTime date;
  final int globalScore; // 0-21
  final Map<String, int> componentScores; // 7 component scores, each 0-3

  const PSQIResult({
    required this.id,
    required this.date,
    required this.globalScore,
    this.componentScores = const {},
  });

  bool get isGoodSleepQuality => globalScore <= 5;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'globalScore': globalScore,
        'componentScores': componentScores,
      };

  factory PSQIResult.fromJson(Map<String, dynamic> json) => PSQIResult(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        globalScore: (json['globalScore'] as num).toInt(),
        componentScores: (json['componentScores'] as Map?)
                ?.map((k, v) => MapEntry(k as String, (v as num).toInt())) ??
            {},
      );
}
