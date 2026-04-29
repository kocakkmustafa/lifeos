import 'dart:math' as math;
import 'package:lifeos/core/storage/hive_service.dart';

/// Satisfaction With Life Scale (SWLS) service.
///
/// Based on Diener 1985: 5-item Likert scale measuring global life satisfaction.
/// Score range: 5-35
/// Cronbach's alpha: >0.87 (highly reliable)
///
/// References:
/// - Diener, E., Emmons, R. A., Larsen, R. J., & Griffin, S. (1985).
///   The Satisfaction With Life Scale. Journal of Personality Assessment, 49(1), 71-75.
class SWLSService {
  const SWLSService();

  // ─── SWLS Questions ─────────────────────────────────────────────────────

  static const List<String> questionIds = [
    'q1',
    'q2',
    'q3',
    'q4',
    'q5',
  ];

  static const Map<String, String> questionsEn = {
    'q1': 'In most ways my life is close to my ideal.',
    'q2': 'The conditions of my life are excellent.',
    'q3': 'I am satisfied with my life.',
    'q4': 'So far I have gotten the important things I want in life.',
    'q5': 'If I could live my life over, I would change almost nothing.',
  };

  static const Map<String, String> questionsTr = {
    'q1': 'Yaşamım çoğu yönden idealime yakındır.',
    'q2': 'Yaşamımın koşulları mükemmeldir.',
    'q3': 'Yaşamımdan memnunum.',
    'q4': 'Şimdiye kadar hayatımda istediğim önemli şeyleri elde ettim.',
    'q5': 'Hayatımı yeniden yaşayacak olsam, neredeyse hiçbir şeyi değiştirmezdim.',
  };

  // ─── Likert Scale ───────────────────────────────────────────────────────

  static const Map<int, String> likertLabelsEn = {
    1: 'Strongly Disagree',
    2: 'Disagree',
    3: 'Slightly Disagree',
    4: 'Neutral',
    5: 'Slightly Agree',
    6: 'Agree',
    7: 'Strongly Agree',
  };

  static const Map<int, String> likertLabelsTr = {
    1: 'Kesinlikle Katılmıyorum',
    2: 'Katılmıyorum',
    3: 'Biraz Katılmıyorum',
    4: 'Kararsızım',
    5: 'Biraz Katılıyorum',
    6: 'Katılıyorum',
    7: 'Kesinlikle Katılıyorum',
  };

  // ─── Scoring & Classification ───────────────────────────────────────────

  /// Compute SWLS total score (sum of responses, range 5-35)
  int computeScore(Map<String, int> responses) {
    int total = 0;
    for (final qId in questionIds) {
      total += responses[qId] ?? 0;
    }
    return total.clamp(5, 35);
  }

  /// Classify life satisfaction level (Turkish and English)
  String classifyScoreTr(int score) {
    if (score <= 9) return 'Çok Düşük Tatmin';
    if (score <= 14) return 'Düşük Tatmin';
    if (score <= 19) return 'Ortalamanın Biraz Altında';
    if (score == 20) return 'Tarafsız';
    if (score <= 25) return 'Ortalamanın Biraz Üstünde';
    if (score <= 30) return 'Yüksek Tatmin';
    return 'Çok Yüksek Tatmin';
  }

  String classifyScoreEn(int score) {
    if (score <= 9) return 'Extremely Dissatisfied';
    if (score <= 14) return 'Dissatisfied';
    if (score <= 19) return 'Slightly Below Average';
    if (score == 20) return 'Neutral';
    if (score <= 25) return 'Slightly Above Average';
    if (score <= 30) return 'Satisfied';
    return 'Extremely Satisfied';
  }

  /// Get classification description with interpretation
  Map<String, dynamic> getClassification(int score, {bool turkish = true}) {
    final classification = turkish ? classifyScoreTr(score) : classifyScoreEn(score);

    final interpretationTr = score <= 9
        ? 'Yaşam memnuniyetiniz çok düşük. Profesyonel destek almayı düşünebilirsiniz.'
        : score <= 14
        ? 'Yaşam memnuniyetiniz düşük. Değişim yapmak için adımlar atabilirsiniz.'
        : score <= 19
        ? 'Yaşam memnuniyetiniz ortalamanın biraz altında. Pozitif değişiklikler arayabilirsiniz.'
        : score == 20
        ? 'Yaşam memnuniyetiniz tarafsız durumda. İyileştirme alanları belirleyebilirsiniz.'
        : score <= 25
        ? 'Yaşam memnuniyetiniz ortalamanın üstünde. Olumlu yönü devam ettirin.'
        : score <= 30
        ? 'Yaşam memnuniyetiniz yüksek. Bunu koruyun ve geliştirin.'
        : 'Yaşam memnuniyetiniz çok yüksek. Harika bir durumdasınız!';

    final interpretationEn = score <= 9
        ? 'Your life satisfaction is very low. Consider seeking professional support.'
        : score <= 14
        ? 'Your life satisfaction is low. Consider taking steps to improve your situation.'
        : score <= 19
        ? 'Your life satisfaction is slightly below average. Identify areas for improvement.'
        : score == 20
        ? 'Your life satisfaction is neutral. Explore areas for enhancement.'
        : score <= 25
        ? 'Your life satisfaction is slightly above average. Maintain this positive momentum.'
        : score <= 30
        ? 'Your life satisfaction is high. Sustain and build upon this.'
        : 'Your life satisfaction is extremely high. Excellent wellbeing!';

    return {
      'classification': classification,
      'interpretation': turkish ? interpretationTr : interpretationEn,
      'score': score,
      'minScore': 5,
      'maxScore': 35,
    };
  }

  // ─── Storage & Retrieval ────────────────────────────────────────────────

  /// Save a weekly SWLS assessment
  Future<void> saveWeeklyAssessment(SWLSAssessment assessment) async {
    final meta = HiveService.readAppMeta() ?? {};
    final assessments = _readAssessments(meta);

    final weekKey = _getWeekKey(assessment.week);
    assessments[weekKey] = assessment.toMap();

    await HiveService.writeAppMeta({
      ...meta,
      'swlsAssessments': assessments,
    });
  }

  /// Get assessment for a specific week
  SWLSAssessment? getWeeklyAssessment(DateTime week) {
    final meta = HiveService.readAppMeta() ?? {};
    final assessments = _readAssessments(meta);

    final weekKey = _getWeekKey(week);
    final data = assessments[weekKey];

    return data != null ? SWLSAssessment.fromMap(data) : null;
  }

  /// Get last N weeks of assessments
  List<SWLSAssessment> getAssessments(int weeks) {
    final meta = HiveService.readAppMeta() ?? {};
    final assessments = _readAssessments(meta);

    final result = <SWLSAssessment>[];
    for (int i = 0; i < weeks; i++) {
      final date = DateTime.now().subtract(Duration(days: i * 7));
      final weekKey = _getWeekKey(date);
      final data = assessments[weekKey];
      if (data != null) {
        result.add(SWLSAssessment.fromMap(data));
      }
    }

    return result;
  }

  // ─── Trend Analysis ────────────────────────────────────────────────────

  /// Analyze 4-week trend (monthly)
  SWLSTrend analyzeTrendMonthly() {
    return _analyzeTrend(4);
  }

  /// Analyze 12-week trend (quarterly)
  SWLSTrend analyzeTrendQuarterly() {
    return _analyzeTrend(12);
  }

  SWLSTrend _analyzeTrend(int weeks) {
    final assessments = getAssessments(weeks);

    if (assessments.isEmpty) {
      return const SWLSTrend(
        avgScore: 0,
        trend: 0,
        minScore: 0,
        maxScore: 0,
        stability: 0,
        dataPoints: 0,
      );
    }

    // Calculate average
    final avgScore = assessments.fold<double>(0, (sum, a) => sum + a.score) /
        assessments.length;

    // Find min/max
    final scores = assessments.map((a) => a.score).toList();
    scores.sort();
    final minScore = scores.first;
    final maxScore = scores.last;

    // Calculate trend (first vs last)
    final trend = assessments.length > 1
        ? (assessments.first.score - assessments.last.score).toDouble()
        : 0.0;

    // Calculate stability (lower std dev = more stable)
    final variance = assessments.fold<double>(0, (sum, a) {
      final diff = a.score - avgScore;
      return sum + (diff * diff);
    }) / assessments.length;
    final stdDev = variance > 0 ? (variance).sqrt() : 0.0;
    final stability = (35.0 - stdDev) / 35.0; // normalize to 0-1

    return SWLSTrend(
      avgScore: avgScore,
      trend: trend,
      minScore: minScore,
      maxScore: maxScore,
      stability: stability,
      dataPoints: assessments.length,
    );
  }

  // ─── Helper Methods ────────────────────────────────────────────────────

  String _getWeekKey(DateTime date) {
    // ISO week start (Monday)
    final dayOfWeek = date.weekday;
    final weekStart = date.subtract(Duration(days: dayOfWeek - 1));
    return weekStart.toIso8601String().split('T')[0];
  }

  Map<String, Map<String, dynamic>> _readAssessments(
      Map<String, dynamic> meta) {
    try {
      final raw = meta['swlsAssessments'] as Map<dynamic, dynamic>? ?? {};
      return raw.map((k, v) =>
          MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }
}

// ─── Data Models ────────────────────────────────────────────────────────

class SWLSAssessment {
  final DateTime week;
  final Map<String, int> responses; // question ID -> score (1-7)
  final int score; // total (5-35)
  final DateTime completedAt;
  final String? notes;

  SWLSAssessment({
    required this.week,
    required this.responses,
    required this.score,
    DateTime? completedAt,
    this.notes,
  }) : completedAt = completedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'week': week.toIso8601String(),
        'responses': responses,
        'score': score,
        'completedAt': completedAt.toIso8601String(),
        'notes': notes,
      };

  factory SWLSAssessment.fromMap(Map<String, dynamic> map) => SWLSAssessment(
        week: DateTime.parse(map['week'] as String),
        responses: Map<String, int>.from(map['responses'] as Map? ?? {}),
        score: map['score'] as int? ?? 0,
        completedAt: map['completedAt'] != null
            ? DateTime.parse(map['completedAt'] as String)
            : DateTime.now(),
        notes: map['notes'] as String?,
      );
}

class SWLSTrend {
  final double avgScore;
  final double trend; // positive = improving
  final int minScore;
  final int maxScore;
  final double stability; // 0-1, higher = more stable
  final int dataPoints;

  const SWLSTrend({
    required this.avgScore,
    required this.trend,
    required this.minScore,
    required this.maxScore,
    required this.stability,
    required this.dataPoints,
  });
}

extension _SquareRoot on double {
  double sqrt() {
    if (this <= 0) return 0;
    return math.sqrt(this);
  }
}
