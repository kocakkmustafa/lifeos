import 'dart:math';

/// Computes a daily readiness score (0-100) combining sleep, HRV, RHR, stress, and recovery.
class ReadinessScoreService {
  const ReadinessScoreService();

  ReadinessResult compute(ReadinessInput input) {
    final sleepComponent = input.sleepScore * 0.30;
    final hrvComponent = _computeHrvScore(input) * 0.20;
    final rhrComponent = _computeRhrScore(input) * 0.15;
    final loadComponent = (100 - input.previousDayLoadScore) * 0.15;
    final stressComponent = (100 - input.stressScore) * 0.10;
    final debtComponent = _computeSleepDebtScore(input) * 0.10;

    final score = (sleepComponent +
            hrvComponent +
            rhrComponent +
            loadComponent +
            stressComponent +
            debtComponent)
        .clamp(0.0, 100.0);

    return ReadinessResult(
      score: score,
      level: _level(score),
      recommendation: _recommendation(score),
      breakdown: ReadinessBreakdown(
        sleepScore: input.sleepScore,
        hrvScore: _computeHrvScore(input),
        rhrScore: _computeRhrScore(input),
        loadScore: 100 - input.previousDayLoadScore,
        stressScore: 100 - input.stressScore,
        sleepDebtScore: _computeSleepDebtScore(input),
      ),
    );
  }

  double _computeHrvScore(ReadinessInput input) {
    if (input.currentHrv == null || input.baselineHrv == null) return 50.0;
    final deviation =
        (input.currentHrv! - input.baselineHrv!) / input.baselineHrv!;
    return (50 + deviation * 200).clamp(0, 100);
  }

  double _computeRhrScore(ReadinessInput input) {
    if (input.currentRhr == null || input.baselineRhr == null) return 50.0;
    final deviation =
        (input.baselineRhr! - input.currentRhr!) / input.baselineRhr!;
    return (50 + deviation * 200).clamp(0, 100);
  }

  double _computeSleepDebtScore(ReadinessInput input) {
    final penalty = min(input.sleepDebtHours * 5, 50.0);
    return 100 - penalty;
  }

  ReadinessLevel _level(double score) {
    if (score >= 75) return ReadinessLevel.readyToPush;
    if (score >= 50) return ReadinessLevel.normalDay;
    return ReadinessLevel.recoveryDay;
  }

  String _recommendation(double score) {
    if (score >= 80) return 'Great recovery! Push hard today.';
    if (score >= 65) return 'Good shape. Normal training is fine.';
    if (score >= 50) return 'Average readiness. Listen to your body.';
    if (score >= 35) return 'Below average. Consider lighter activity.';
    return 'Recovery day recommended. Focus on rest and nutrition.';
  }
}

class ReadinessInput {
  final double sleepScore;
  final double? currentHrv;
  final double? baselineHrv;
  final double? currentRhr;
  final double? baselineRhr;
  final double previousDayLoadScore;
  final double stressScore;
  final double sleepDebtHours;

  const ReadinessInput({
    required this.sleepScore,
    this.currentHrv,
    this.baselineHrv,
    this.currentRhr,
    this.baselineRhr,
    this.previousDayLoadScore = 50,
    this.stressScore = 50,
    this.sleepDebtHours = 0,
  });
}

class ReadinessResult {
  final double score;
  final ReadinessLevel level;
  final String recommendation;
  final ReadinessBreakdown breakdown;

  const ReadinessResult({
    required this.score,
    required this.level,
    required this.recommendation,
    required this.breakdown,
  });
}

class ReadinessBreakdown {
  final double sleepScore;
  final double hrvScore;
  final double rhrScore;
  final double loadScore;
  final double stressScore;
  final double sleepDebtScore;

  const ReadinessBreakdown({
    required this.sleepScore,
    required this.hrvScore,
    required this.rhrScore,
    required this.loadScore,
    required this.stressScore,
    required this.sleepDebtScore,
  });
}

enum ReadinessLevel { readyToPush, normalDay, recoveryDay }
