import 'package:lifeos/core/storage/hive_service.dart';

/// Analyzes correlations across Health, Finance, Education, and Life domains.
/// Generates actionable insights from cross-module data patterns.
class CrossDomainInsightService {
  const CrossDomainInsightService();

  /// Generate cross-domain insights from recent data.
  List<CrossDomainInsight> generateInsights() {
    final insights = <CrossDomainInsight>[];

    final healthData = _getRecentHealthData(14);
    final financeData = _getRecentFinanceData(14);
    final educationData = _getRecentEducationData(14);

    // Sleep vs Productivity correlation
    if (healthData.isNotEmpty && educationData.isNotEmpty) {
      final sleepProductivity = _analyzeSleepProductivity(
        healthData,
        educationData,
      );
      if (sleepProductivity != null) insights.add(sleepProductivity);
    }

    // Sleep vs Spending correlation
    if (healthData.isNotEmpty && financeData.isNotEmpty) {
      final sleepSpending = _analyzeSleepSpending(healthData, financeData);
      if (sleepSpending != null) insights.add(sleepSpending);
    }

    // Exercise vs Mood correlation
    if (healthData.isNotEmpty) {
      final exerciseMood = _analyzeExerciseMood(healthData);
      if (exerciseMood != null) insights.add(exerciseMood);
    }

    // Study consistency insight
    if (educationData.isNotEmpty) {
      final studyConsistency = _analyzeStudyConsistency(educationData);
      if (studyConsistency != null) insights.add(studyConsistency);
    }

    // Spending pattern insight
    if (financeData.isNotEmpty) {
      final spendingPattern = _analyzeSpendingPattern(financeData);
      if (spendingPattern != null) insights.add(spendingPattern);
    }

    return insights;
  }

  CrossDomainInsight? _analyzeSleepProductivity(
    List<Map<String, dynamic>> health,
    List<Map<String, dynamic>> education,
  ) {
    final goodSleepDays = <String>{};
    final badSleepDays = <String>{};

    for (final h in health) {
      final date = h['dateKey'] as String? ?? '';
      final sleep = (h['sleepHours'] as num?)?.toDouble() ?? 0;
      if (sleep >= 7) {
        goodSleepDays.add(date);
      } else if (sleep > 0 && sleep < 6) {
        badSleepDays.add(date);
      }
    }

    double goodSleepStudy = 0;
    int goodSleepCount = 0;
    double badSleepStudy = 0;
    int badSleepCount = 0;

    for (final e in education) {
      final date = e['dateKey'] as String? ?? '';
      final minutes = (e['minutesStudied'] as num?)?.toDouble() ?? 0;
      if (goodSleepDays.contains(date)) {
        goodSleepStudy += minutes;
        goodSleepCount++;
      } else if (badSleepDays.contains(date)) {
        badSleepStudy += minutes;
        badSleepCount++;
      }
    }

    if (goodSleepCount < 2 || badSleepCount < 2) return null;

    final avgGood = goodSleepStudy / goodSleepCount;
    final avgBad = badSleepStudy / badSleepCount;
    final diff = ((avgGood - avgBad) / avgBad * 100).round();

    if (diff.abs() < 10) return null;

    return CrossDomainInsight(
      id: 'sleep_productivity',
      title: 'Sleep & Productivity',
      description: diff > 0
          ? 'You study $diff% more on days after 7+ hours of sleep.'
          : 'Interestingly, you study more on low-sleep days. Consider if this is sustainable.',
      domains: ['health', 'education'],
      impact: diff > 20 ? InsightImpact.high : InsightImpact.medium,
      actionable: 'Aim for 7-8 hours of sleep to maximize study efficiency.',
    );
  }

  CrossDomainInsight? _analyzeSleepSpending(
    List<Map<String, dynamic>> health,
    List<Map<String, dynamic>> finance,
  ) {
    final badSleepDays = <String>{};
    for (final h in health) {
      final date = h['dateKey'] as String? ?? '';
      final sleep = (h['sleepHours'] as num?)?.toDouble() ?? 0;
      if (sleep > 0 && sleep < 6) badSleepDays.add(date);
    }

    double badSleepSpending = 0;
    double normalSpending = 0;
    int badDays = 0;
    int normalDays = 0;

    for (final f in finance) {
      final date = f['dateKey'] as String? ?? '';
      final amount = (f['amount'] as num?)?.toDouble() ?? 0;
      if (amount <= 0) continue;
      if (badSleepDays.contains(date)) {
        badSleepSpending += amount;
        badDays++;
      } else {
        normalSpending += amount;
        normalDays++;
      }
    }

    if (badDays < 2 || normalDays < 2) return null;

    final avgBad = badSleepSpending / badDays;
    final avgNormal = normalSpending / normalDays;
    final diff = ((avgBad - avgNormal) / avgNormal * 100).round();

    if (diff < 15) return null;

    return CrossDomainInsight(
      id: 'sleep_spending',
      title: 'Sleep & Spending',
      description:
          'You spend ~$diff% more on days after poor sleep (<6 hours).',
      domains: ['health', 'finance'],
      impact: InsightImpact.medium,
      actionable:
          'Better sleep may help control impulse spending.',
    );
  }

  CrossDomainInsight? _analyzeExerciseMood(
    List<Map<String, dynamic>> health,
  ) {
    int exerciseDays = 0;
    int noExerciseDays = 0;
    double exerciseMoodSum = 0;
    double noExerciseMoodSum = 0;

    for (final h in health) {
      final exercised = h['workoutCompleted'] as bool? ?? false;
      final mood = (h['moodScore'] as num?)?.toDouble();
      if (mood == null) continue;

      if (exercised) {
        exerciseMoodSum += mood;
        exerciseDays++;
      } else {
        noExerciseMoodSum += mood;
        noExerciseDays++;
      }
    }

    if (exerciseDays < 3 || noExerciseDays < 3) return null;

    final avgExercise = exerciseMoodSum / exerciseDays;
    final avgNoExercise = noExerciseMoodSum / noExerciseDays;
    final diff = avgExercise - avgNoExercise;

    if (diff.abs() < 0.5) return null;

    return CrossDomainInsight(
      id: 'exercise_mood',
      title: 'Exercise & Mood',
      description: diff > 0
          ? 'Your mood is ${diff.toStringAsFixed(1)} points higher on workout days.'
          : 'Exercise doesn\'t seem to affect your mood much. Try different activities.',
      domains: ['health'],
      impact: diff > 1 ? InsightImpact.high : InsightImpact.medium,
      actionable: 'Even 20 minutes of movement can boost your mood.',
    );
  }

  CrossDomainInsight? _analyzeStudyConsistency(
    List<Map<String, dynamic>> education,
  ) {
    if (education.length < 7) return null;

    int activeDays = 0;
    double totalMinutes = 0;

    for (final e in education) {
      final minutes = (e['minutesStudied'] as num?)?.toDouble() ?? 0;
      if (minutes > 0) activeDays++;
      totalMinutes += minutes;
    }

    final consistency = (activeDays / education.length * 100).round();
    final avgPerDay = totalMinutes / education.length;

    if (consistency >= 80) {
      return CrossDomainInsight(
        id: 'study_consistency',
        title: 'Study Streak',
        description:
            'You studied $activeDays out of ${education.length} days ($consistency% consistency). Avg: ${avgPerDay.round()} min/day.',
        domains: ['education'],
        impact: InsightImpact.positive,
        actionable: 'Keep this momentum going!',
      );
    } else if (consistency < 40) {
      return CrossDomainInsight(
        id: 'study_consistency',
        title: 'Study Consistency',
        description:
            'You only studied $activeDays out of ${education.length} days ($consistency%).',
        domains: ['education'],
        impact: InsightImpact.low,
        actionable:
            'Try setting a minimum daily study target, even just 15 minutes.',
      );
    }
    return null;
  }

  CrossDomainInsight? _analyzeSpendingPattern(
    List<Map<String, dynamic>> finance,
  ) {
    if (finance.length < 7) return null;

    double weekdaySpend = 0;
    int weekdayCount = 0;
    double weekendSpend = 0;
    int weekendCount = 0;

    for (final f in finance) {
      final dateStr = f['dateKey'] as String?;
      if (dateStr == null) continue;
      final amount = (f['amount'] as num?)?.toDouble() ?? 0;
      if (amount <= 0) continue;

      try {
        final date = DateTime.parse(dateStr);
        if (date.weekday >= 6) {
          weekendSpend += amount;
          weekendCount++;
        } else {
          weekdaySpend += amount;
          weekdayCount++;
        }
      } catch (_) {}
    }

    if (weekendCount < 2 || weekdayCount < 2) return null;

    final avgWeekend = weekendSpend / weekendCount;
    final avgWeekday = weekdaySpend / weekdayCount;
    final diff = ((avgWeekend - avgWeekday) / avgWeekday * 100).round();

    if (diff < 20) return null;

    return CrossDomainInsight(
      id: 'weekend_spending',
      title: 'Weekend Spending',
      description: 'You spend ~$diff% more on weekends compared to weekdays.',
      domains: ['finance'],
      impact: diff > 50 ? InsightImpact.high : InsightImpact.medium,
      actionable: 'Set a weekend budget to avoid overspending.',
    );
  }

  List<Map<String, dynamic>> _getRecentHealthData(int days) {
    try {
      return HiveService.readRecentHealthEntries(days);
    } catch (_) {
      return [];
    }
  }

  List<Map<String, dynamic>> _getRecentFinanceData(int days) {
    try {
      return HiveService.readRecentFinanceEntries(days);
    } catch (_) {
      return [];
    }
  }

  List<Map<String, dynamic>> _getRecentEducationData(int days) {
    try {
      return HiveService.readRecentEducationEntries(days);
    } catch (_) {
      return [];
    }
  }
}

class CrossDomainInsight {
  final String id;
  final String title;
  final String description;
  final List<String> domains;
  final InsightImpact impact;
  final String actionable;

  const CrossDomainInsight({
    required this.id,
    required this.title,
    required this.description,
    required this.domains,
    required this.impact,
    required this.actionable,
  });
}

enum InsightImpact { positive, high, medium, low }
