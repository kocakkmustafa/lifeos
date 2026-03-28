import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';

// ─── MODELS ───────────────────────────────────────────────────────────────────

enum HighlightType { improvement, decline, achievement, warning }

class DigestHighlight {
  final String title;
  final String description;
  final String module;
  final HighlightType type;

  const DigestHighlight({
    required this.title,
    required this.description,
    required this.module,
    required this.type,
  });
}

class WeeklyDigest {
  final DateTime weekStart;
  final DateTime weekEnd;
  final double overallScore;
  final double scoreTrend; // vs previous week
  final String trendDirection; // 'up', 'down', 'stable'
  final List<DigestHighlight> highlights;
  final List<String> topCorrelations;
  final int streakDays;
  final String aiSummary; // Turkish natural language summary

  const WeeklyDigest({
    required this.weekStart,
    required this.weekEnd,
    required this.overallScore,
    required this.scoreTrend,
    required this.trendDirection,
    required this.highlights,
    required this.topCorrelations,
    required this.streakDays,
    required this.aiSummary,
  });

  factory WeeklyDigest.empty() => WeeklyDigest(
        weekStart: DateTime.now(),
        weekEnd: DateTime.now(),
        overallScore: 0,
        scoreTrend: 0,
        trendDirection: 'stable',
        highlights: const [],
        topCorrelations: const [],
        streakDays: 0,
        aiSummary: 'Bu hafta icin yeterli veri yok.',
      );
}

// ─── SERVICE ──────────────────────────────────────────────────────────────────

class WeeklyDigestService {
  /// Generates a [WeeklyDigest] for the week containing [referenceDate].
  ///
  /// The week runs Monday to Sunday. Data is pulled from Hive's
  /// dailySummaries box and the previous week is used for trend comparison.
  static WeeklyDigest generate({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();

    // Calculate current week (Mon-Sun)
    final weekday = now.weekday; // 1=Mon, 7=Sun
    final weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));

    // Previous week
    final prevWeekStart = weekStart.subtract(const Duration(days: 7));

    // Fetch daily summaries
    final currentWeekDays = _fetchDaysInRange(weekStart, weekEnd);
    final prevWeekDays =
        _fetchDaysInRange(prevWeekStart, weekStart.subtract(const Duration(days: 1)));

    if (currentWeekDays.isEmpty) {
      return WeeklyDigest.empty();
    }

    // ─── COMPUTE MODULE SCORES ────────────────────────────────────────────

    final currentMetrics = _computeMetrics(currentWeekDays);
    final prevMetrics = _computeMetrics(prevWeekDays);

    // Overall score: weighted avg of module scores (0-100)
    final overallScore = _overallScore(currentMetrics);
    final prevOverall =
        prevWeekDays.isEmpty ? overallScore : _overallScore(prevMetrics);
    final scoreTrend = overallScore - prevOverall;

    String trendDirection;
    if (scoreTrend > 2) {
      trendDirection = 'up';
    } else if (scoreTrend < -2) {
      trendDirection = 'down';
    } else {
      trendDirection = 'stable';
    }

    // ─── HIGHLIGHTS ───────────────────────────────────────────────────────

    final highlights = <DigestHighlight>[];

    // Compare per-metric: find best, worst, biggest improvement, biggest decline
    final metricDeltas = <String, _MetricDelta>{};
    for (final key in currentMetrics.keys) {
      final curr = currentMetrics[key] ?? 0;
      final prev = prevMetrics[key] ?? curr;
      metricDeltas[key] = _MetricDelta(
        label: _metricLabel(key),
        module: _metricModule(key),
        current: curr,
        previous: prev,
        delta: curr - prev,
      );
    }

    // Best metric this week
    final sorted = metricDeltas.entries.toList()
      ..sort((a, b) => b.value.current.compareTo(a.value.current));
    if (sorted.isNotEmpty) {
      final best = sorted.first.value;
      highlights.add(DigestHighlight(
        title: 'En Iyi Metrik: ${best.label}',
        description:
            '${best.current.toStringAsFixed(0)} puan ile bu hafta en guclu alaniniz.',
        module: best.module,
        type: HighlightType.achievement,
      ));
    }

    // Worst metric this week
    if (sorted.length >= 2) {
      final worst = sorted.last.value;
      highlights.add(DigestHighlight(
        title: 'Gelistirilmesi Gereken: ${worst.label}',
        description:
            '${worst.current.toStringAsFixed(0)} puan — bu alana daha fazla odaklanabilirsiniz.',
        module: worst.module,
        type: HighlightType.warning,
      ));
    }

    // Biggest improvement
    final deltasSorted = metricDeltas.entries.toList()
      ..sort((a, b) => b.value.delta.compareTo(a.value.delta));
    if (deltasSorted.isNotEmpty && deltasSorted.first.value.delta > 0) {
      final imp = deltasSorted.first.value;
      highlights.add(DigestHighlight(
        title: 'En Buyuk Gelisim: ${imp.label}',
        description:
            'Gecen haftaya gore +${imp.delta.toStringAsFixed(1)} puan artis.',
        module: imp.module,
        type: HighlightType.improvement,
      ));
    }

    // Biggest decline
    if (deltasSorted.isNotEmpty && deltasSorted.last.value.delta < 0) {
      final dec = deltasSorted.last.value;
      highlights.add(DigestHighlight(
        title: 'En Buyuk Dusus: ${dec.label}',
        description:
            'Gecen haftaya gore ${dec.delta.toStringAsFixed(1)} puan dusus.',
        module: dec.module,
        type: HighlightType.decline,
      ));
    }

    // ─── CORRELATIONS (simplified from daily data) ────────────────────────

    final topCorrelations = _computeSimpleCorrelations(currentWeekDays);

    // ─── STREAK ───────────────────────────────────────────────────────────

    int streakDays = 0;
    for (int i = currentWeekDays.length - 1; i >= 0; i--) {
      final day = currentWeekDays[i];
      final score = _dayScore(day);
      if (score > 0) {
        streakDays++;
      } else {
        break;
      }
    }

    // ─── AI SUMMARY ───────────────────────────────────────────────────────

    final aiSummary = _generateSummary(
      overallScore: overallScore,
      trendDirection: trendDirection,
      scoreTrend: scoreTrend,
      highlights: highlights,
      streakDays: streakDays,
      daysTracked: currentWeekDays.length,
    );

    return WeeklyDigest(
      weekStart: weekStart,
      weekEnd: weekEnd,
      overallScore: double.parse(overallScore.toStringAsFixed(1)),
      scoreTrend: double.parse(scoreTrend.toStringAsFixed(1)),
      trendDirection: trendDirection,
      highlights: highlights,
      topCorrelations: topCorrelations,
      streakDays: streakDays,
      aiSummary: aiSummary,
    );
  }

  // ─── PRIVATE HELPERS ──────────────────────────────────────────────────────

  static List<DailySummary> _fetchDaysInRange(DateTime start, DateTime end) {
    if (!HiveService.isInitialized) return [];
    final days = <DailySummary>[];
    try {
      var date = start;
      while (!date.isAfter(end)) {
        final key = dateKeyFromDate(date);
        final summary = HiveService.dailySummariesBox.get(key);
        if (summary != null) {
          days.add(summary);
        }
        date = date.add(const Duration(days: 1));
      }
    } catch (_) {
      // Hive not ready or box corrupted — return what we have
    }
    return days;
  }

  static Map<String, double> _computeMetrics(List<DailySummary> days) {
    if (days.isEmpty) return {};

    double totalFitness = 0;
    double totalSleep = 0;
    double totalDiet = 0;
    double totalStress = 0;
    double totalEducation = 0;
    double totalFinance = 0;
    double totalAlignment = 0;

    for (final day in days) {
      // Health: fitness progress (0-1 -> 0-100)
      totalFitness += day.health.fitnessProgress * 100;

      // Sleep quality (0-100)
      totalSleep += day.health.sleepQualityScore.toDouble();

      // Diet progress (0-1 -> 0-100)
      totalDiet += day.health.dietProgress * 100;

      // Stress: invert (lower stress = better score)
      totalStress += (100 - day.health.stress.score).clamp(0, 100).toDouble();

      // Education: focused vs goal ratio
      final eduRatio = day.education.goalMinutes > 0
          ? (day.education.focusedMinutes / day.education.goalMinutes * 100)
                .clamp(0.0, 100.0)
          : 0.0;
      totalEducation += eduRatio;

      // Finance: savings as a simple positive indicator
      totalFinance += day.finance.todaySavings > 0 ? 80.0 : 40.0;

      // Life alignment (0-100)
      totalAlignment += day.life.alignmentScore.toDouble();
    }

    final n = days.length.toDouble();
    return {
      'fitness': totalFitness / n,
      'sleep': totalSleep / n,
      'diet': totalDiet / n,
      'stress': totalStress / n,
      'education': totalEducation / n,
      'finance': totalFinance / n,
      'alignment': totalAlignment / n,
    };
  }

  static double _overallScore(Map<String, double> metrics) {
    if (metrics.isEmpty) return 0;
    // Weighted: Health 40%, Education 25%, Finance 20%, Life 15%
    final health = ((metrics['fitness'] ?? 0) +
            (metrics['sleep'] ?? 0) +
            (metrics['diet'] ?? 0) +
            (metrics['stress'] ?? 0)) /
        4;
    final education = metrics['education'] ?? 0;
    final finance = metrics['finance'] ?? 0;
    final alignment = metrics['alignment'] ?? 0;

    return health * 0.40 + education * 0.25 + finance * 0.20 + alignment * 0.15;
  }

  static double _dayScore(DailySummary day) {
    final metrics = _computeMetrics([day]);
    return _overallScore(metrics);
  }

  static List<String> _computeSimpleCorrelations(List<DailySummary> days) {
    if (days.length < 3) return [];

    final correlations = <String>[];

    // Check sleep vs fitness correlation
    final sleepScores = days.map((d) => d.health.sleepQualityScore.toDouble()).toList();
    final fitnessScores = days.map((d) => d.health.fitnessProgress * 100).toList();

    final sleepFitnessR = _simpleCorrelation(sleepScores, fitnessScores);
    if (sleepFitnessR.abs() > 0.3) {
      final dir = sleepFitnessR > 0 ? 'arttiriyor' : 'azaltiyor';
      correlations.add('Uyku kaliteniz fitness performansinizi $dir (r=${sleepFitnessR.toStringAsFixed(2)})');
    }

    // Check stress vs education
    final stressScores = days.map((d) => d.health.stress.score.toDouble()).toList();
    final eduScores = days.map((d) => d.education.focusedMinutes).toList();

    final stressEduR = _simpleCorrelation(stressScores, eduScores);
    if (stressEduR.abs() > 0.3) {
      final dir = stressEduR > 0 ? 'artiyor' : 'azaliyor';
      correlations.add('Stres seviyeniz yukseldikce calisma sureniz $dir (r=${stressEduR.toStringAsFixed(2)})');
    }

    // Check sleep vs alignment
    final alignScores = days.map((d) => d.life.alignmentScore.toDouble()).toList();
    final sleepAlignR = _simpleCorrelation(sleepScores, alignScores);
    if (sleepAlignR.abs() > 0.3) {
      final dir = sleepAlignR > 0 ? 'artiriyor' : 'dusuruyor';
      correlations.add('Iyi uyku, yasam uyum skorunuzu $dir (r=${sleepAlignR.toStringAsFixed(2)})');
    }

    return correlations.take(3).toList();
  }

  /// Simple Pearson correlation for two lists of equal length.
  static double _simpleCorrelation(List<double> x, List<double> y) {
    if (x.length != y.length || x.length < 3) return 0;
    final n = x.length;

    final meanX = x.reduce((a, b) => a + b) / n;
    final meanY = y.reduce((a, b) => a + b) / n;

    double sumXY = 0, sumX2 = 0, sumY2 = 0;
    for (int i = 0; i < n; i++) {
      final dx = x[i] - meanX;
      final dy = y[i] - meanY;
      sumXY += dx * dy;
      sumX2 += dx * dx;
      sumY2 += dy * dy;
    }

    final denom = (sumX2 * sumY2);
    if (denom <= 0) return 0;

    // Use manual sqrt to avoid dart:math import
    final denomSqrt = _sqrt(denom);
    if (denomSqrt == 0) return 0;

    return sumXY / denomSqrt;
  }

  /// Newton's method square root to avoid importing dart:math.
  static double _sqrt(double value) {
    if (value <= 0) return 0;
    double guess = value / 2;
    for (int i = 0; i < 20; i++) {
      guess = (guess + value / guess) / 2;
    }
    return guess;
  }

  static String _metricLabel(String key) {
    const labels = {
      'fitness': 'Fitness',
      'sleep': 'Uyku',
      'diet': 'Beslenme',
      'stress': 'Stres Yonetimi',
      'education': 'Egitim',
      'finance': 'Finans',
      'alignment': 'Yasam Uyumu',
    };
    return labels[key] ?? key;
  }

  static String _metricModule(String key) {
    const modules = {
      'fitness': 'health',
      'sleep': 'health',
      'diet': 'health',
      'stress': 'health',
      'education': 'education',
      'finance': 'finance',
      'alignment': 'life',
    };
    return modules[key] ?? 'general';
  }

  static String _generateSummary({
    required double overallScore,
    required String trendDirection,
    required double scoreTrend,
    required List<DigestHighlight> highlights,
    required int streakDays,
    required int daysTracked,
  }) {
    final buffer = StringBuffer();

    // Opening
    if (overallScore >= 75) {
      buffer.write('Harika bir hafta gecirdiniz! ');
    } else if (overallScore >= 50) {
      buffer.write('Genel olarak dengeli bir hafta oldu. ');
    } else {
      buffer.write('Bu hafta biraz zorlu gecti. ');
    }

    // Score context
    buffer.write(
        'Genel puaniniz ${overallScore.toStringAsFixed(0)}/100');
    if (trendDirection == 'up') {
      buffer.write(
          ', gecen haftaya gore +${scoreTrend.toStringAsFixed(1)} puan yukseliste. ');
    } else if (trendDirection == 'down') {
      buffer.write(
          ', gecen haftaya gore ${scoreTrend.toStringAsFixed(1)} puan dususte. ');
    } else {
      buffer.write(', gecen haftayla ayni seviyede. ');
    }

    // Streak
    if (streakDays > 0) {
      buffer.write('$streakDays gun ust uste aktif kaldiniz. ');
    }

    // Top highlight
    final improvements =
        highlights.where((h) => h.type == HighlightType.improvement).toList();
    if (improvements.isNotEmpty) {
      buffer.write('En buyuk gelisim: ${improvements.first.title.replaceAll('En Buyuk Gelisim: ', '')}. ');
    }

    // Data coverage
    buffer.write('$daysTracked/7 gun veri girildi.');

    return buffer.toString();
  }
}

// ─── INTERNAL HELPER ──────────────────────────────────────────────────────────

class _MetricDelta {
  final String label;
  final String module;
  final double current;
  final double previous;
  final double delta;

  const _MetricDelta({
    required this.label,
    required this.module,
    required this.current,
    required this.previous,
    required this.delta,
  });
}
