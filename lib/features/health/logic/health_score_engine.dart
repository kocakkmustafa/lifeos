// ignore_for_file: non_constant_identifier_names
import 'dart:math';
import 'package:lifeos/features/health/models/health_score_models.dart';

class HealthScoreEngine {
  /// Main entry point to compute the daily health score.
  HealthScoreResult computeDailyScore({
    required HealthInputsDaily inputs,
    required Baselines30d baselines,
  }) {
    // 1. Calculate Sub-scores
    final fitnessResult = _computeFitnessScore(inputs);
    final sleepResult = _computeSleepScore(inputs, baselines);
    final recoveryResult = _computeRecoveryScore(inputs, baselines);
    final nutritionResult = _computeNutritionScore(inputs);
    final stressResult = _computeStressScore(inputs);

    // 2. Compute Overall Score (Weighted)
    // Weights: CRF 30%, Sleep 20%, Nutrition 20%, HRV 20%, Stress 10%
    double rawOverall = (fitnessResult.score0to100 * 0.30) +
        (sleepResult.score0to100 * 0.20) +
        (nutritionResult.score0to100 * 0.20) +
        (recoveryResult.score0to100 * 0.20) +
        (stressResult.score0to100 * 0.10);

    double overallScore = _clamp(rawOverall, 0, 100);

    // 3. Compute Confidence based on data completeness
    double confidence = 1.0;
    if (sleepResult.confidence0to1 < 0.5) confidence -= 0.20;
    if (recoveryResult.confidence0to1 < 0.5) confidence -= 0.15;
    if (nutritionResult.confidence0to1 < 0.5) confidence -= 0.15;
    if (stressResult.confidence0to1 < 0.5) confidence -= 0.10;
    if (inputs.steps == 0 && inputs.activeMinutesModerate == 0) {
      confidence -= 0.15; // Basic activity check
    }
    confidence = _clamp(confidence, 0, 1.0);

    return HealthScoreResult(
      date: inputs.date,
      overallScore: overallScore,
      confidence: confidence,
      fitnessScore: fitnessResult.score0to100,
      sleepScore: sleepResult.score0to100,
      recoveryScore: recoveryResult.score0to100,
      nutritionScore: nutritionResult.score0to100,
      stressScore: stressResult.score0to100,
      breakdown: [
        fitnessResult,
        sleepResult,
        recoveryResult,
        nutritionResult,
        stressResult,
      ],
    );
  }

  // --- Sub-score Calculators ---

  /// 4.1 eCRF / VO2max Subscore (Fitness core)
  ScoreBreakdownItem _computeFitnessScore(HealthInputsDaily inputs) {
    // A. Compute PA-R (Physical Activity Rating)
    // Map weekly moderate-equivalent minutes to 0-7 scale
    // Moderate-equivalent = activeModerate + 2 * activeVigorous
    // We assume 'steps' implies some activity if activeMinutes is missing, but preferable to use minutes.
    // For single day input, we project to weekly (simple heuristic for daily score).

    final dailyModerateEq =
        inputs.activeMinutesModerate + (2 * inputs.activeMinutesVigorous);
    final weeklyProj = dailyModerateEq * 7;

    int paR = 0;
    if (weeklyProj < 30) {
      paR = 0;
    } else if (weeklyProj < 60) {
      paR = 1;
    } else if (weeklyProj < 90) {
      paR = 2;
    } else if (weeklyProj < 150) {
      paR = 3;
    } else if (weeklyProj < 300) {
      paR = 4; // WHO minimum
    } else if (weeklyProj < 450) {
      paR = 5;
    } else if (weeklyProj < 600) {
      paR = 6;
    } else {
      paR = 7;
    }

    // B. Jackson et al. 1990 Non-Exercise Equation
    // VO2 = 57.402 + 1.396*PA_R - 0.372*age - 0.683*BMI + 8.596*sex
    final bmi = inputs.bmi;
    final vo2Est = 57.402 +
        (1.396 * paR) -
        (0.372 * inputs.ageYears) -
        (0.683 * bmi) +
        (8.596 * inputs.sexAtBirth);

    // C. Normalize VO2max to 0-100 Score
    // Simplified age/sex norms (Expand to full table later)
    // Male avg ~35-45, Female avg ~30-40 (ages 20-29). Declines with age.
    // We'll use a rough linear map: <20 -> 0, >60 -> 100 adjusted by age slightly?
    // For Version 1, we use widely accepted "Fitness" bands.
    // >50 is 'Superior', <30 is 'Very Poor' for young adults.

    // Simple approach: Map 20(Poor)-55(Elite) range to 0-100.
    // Ideally this should be age adjusted.
    double fitnessNorm = (vo2Est - 20) / (55 - 20) * 100;
    fitnessNorm = _clamp(fitnessNorm, 10, 95); // Baseline 10 points

    // D. Adherence Bonuses
    if (weeklyProj >= 150) fitnessNorm += 5;
    if (inputs.strengthTrainingDone) fitnessNorm += 3;

    final finalScore = _clamp(fitnessNorm, 0, 100);

    return ScoreBreakdownItem(
      domain: 'Fitness',
      score0to100: finalScore,
      summary: 'Est. VO2max: ${vo2Est.toStringAsFixed(1)} mL/kg/min',
      reasons: [
        'Physical Activity Rating (PA-R): $paR/7',
        'Weekly Activity Projection: $weeklyProj mod-min',
        inputs.strengthTrainingDone
            ? 'Strength training detected (+3)'
            : 'No strength training recorded',
      ],
      nextActions: [
        if (weeklyProj < 150)
          'Aim for 150+ moderate minutes/week'
        else
          'Maintain activity levels',
        if (!inputs.strengthTrainingDone) 'Add 2 days of strength training',
      ],
      confidence0to1: 0.9, // Model based, fairly stable
    );
  }

  /// 4.2 HRV Recovery Subscore
  ScoreBreakdownItem _computeRecoveryScore(
      HealthInputsDaily inputs, Baselines30d baselines) {
    double rmssd = inputs.rmssdProvided ?? 0.0;
    bool hasData = rmssd > 0;

    // If list provided, compute rMSSD
    if (inputs.rrIntervalsMs != null && inputs.rrIntervalsMs!.length > 1) {
      double sumSqDiff = 0;
      for (int i = 0; i < inputs.rrIntervalsMs!.length - 1; i++) {
        final diff = inputs.rrIntervalsMs![i + 1] - inputs.rrIntervalsMs![i];
        sumSqDiff += diff * diff;
      }
      rmssd = sqrt(sumSqDiff / (inputs.rrIntervalsMs!.length - 1));
      hasData = true;
    }

    if (!hasData) {
      return ScoreBreakdownItem(
        domain: 'Recovery',
        score0to100: 50.0,
        summary: 'No HRV Data',
        reasons: ['Heart rate variability data missing'],
        nextActions: ['Wear your device tonight'],
        confidence0to1: 0.1,
      );
    }

    final baseline =
        baselines.rmssdBaseline ?? rmssd; // Fallback to current if no baseline
    final ratio = rmssd / baseline;

    double score;
    // Map ratio to score
    if (ratio <= 0.7) {
      score = 20.0;
    } else if (ratio <= 0.85) {
      // 0.7 -> 20, 0.85 -> 50. Slope = 30 / 0.15 = 200
      score = 20 + ((ratio - 0.7) * 200);
    } else if (ratio <= 1.15) {
      // 0.85 -> 50, 1.15 -> 90. Slope = 40 / 0.3 = 133.33
      score = 50 + ((ratio - 0.85) * 133.33);
    } else {
      // > 1.15 -> 90-100
      score = 90 + ((ratio - 1.15) * 50); // Cap at 1.35
    }

    // RHR Penalty (if available)
    if (inputs.restingHeartRate != null && baselines.rhrBaseline != null) {
      final rhrDelta = inputs.restingHeartRate! - baselines.rhrBaseline!;
      if (rhrDelta > 0) {
        final penalty = _clamp(rhrDelta.toDouble() * 2.0, 0, 12);
        score -= penalty;
      }
    }

    final finalScore = _clamp(score, 0, 100);

    return ScoreBreakdownItem(
      domain: 'Recovery',
      score0to100: finalScore,
      summary:
          '${rmssd.toStringAsFixed(0)}ms rMSSD (${(ratio * 100).toStringAsFixed(0)}% of baseline)',
      reasons: [
        'Daily rMSSD: ${rmssd.toStringAsFixed(1)}ms',
        '30-day Baseline: ${baseline.toStringAsFixed(1)}ms',
        if (inputs.restingHeartRate != null &&
            baselines.rhrBaseline != null &&
            inputs.restingHeartRate! > baselines.rhrBaseline!)
          'Resting HR elevated (+${inputs.restingHeartRate! - baselines.rhrBaseline!} bpm)',
      ],
      nextActions: [
        if (ratio < 0.85)
          'Prioritize sleep and low stress today'
        else
          'Recovery looks good, ready to train',
      ],
      confidence0to1: baselines.rmssdBaseline != null ? 1.0 : 0.6,
    );
  }

  /// 4.3 Sleep Subscore
  ScoreBreakdownItem _computeSleepScore(
      HealthInputsDaily inputs, Baselines30d baselines) {
    if (inputs.totalSleepMinutes == 0) {
      return ScoreBreakdownItem(
        domain: 'Sleep',
        score0to100: 10.0,
        summary: 'No Sleep Data',
        reasons: ['Sleep duration recorded as 0'],
        nextActions: ['Track sleep tonight'],
        confidence0to1: 0.1,
      );
    }

    // A. Duration Score (center around 8h = 480m)
    final hours = inputs.totalSleepMinutes / 60.0;
    double durationScore = 0;

    if (hours < 5) {
      durationScore = 10;
    } else if (hours < 7) {
      // 5h->10, 7h->80. Range 2h, score +70. Slope = 35.
      durationScore = 10 + ((hours - 5) * 35);
    } else if (hours <= 9) {
      // 7h->80, 8h->100, 9h->80?
      // Prompt says: 7-9h -> 80-100 linear peaking at 8h
      // Let's simplified peak at 8.
      if (hours <= 8) {
        durationScore = 80 + ((hours - 7) * 20); // 7->80, 8->100
      } else {
        durationScore = 100 - ((hours - 8) * 10); // 8->100, 9->90
      }
    } else {
      // >9h
      durationScore = 90 - ((hours - 9) * 5); // Slow decay
    }
    durationScore = _clamp(durationScore, 0, 100);

    // B. Efficiency Score
    double efficiency = 0;
    if (inputs.timeInBedMinutes > 0) {
      efficiency = inputs.totalSleepMinutes / inputs.timeInBedMinutes;
    }

    double effScore = 0;
    // <70% -> 10
    // 70-85 -> 10-80
    // 85-95 -> 80-100
    // >95 -> 95-100

    if (efficiency < 0.70) {
      effScore = 10;
    } else if (efficiency < 0.85) {
      effScore = 10 + ((efficiency - 0.70) / 0.15 * 70);
    } else if (efficiency < 0.95) {
      effScore = 80 + ((efficiency - 0.85) / 0.10 * 20);
    } else {
      effScore = 95 + ((efficiency - 0.95) / 0.05 * 5);
    }

    effScore = _clamp(effScore, 0, 100);

    final finalScore = (0.6 * durationScore) + (0.4 * effScore);

    return ScoreBreakdownItem(
      domain: 'Sleep',
      score0to100: finalScore,
      summary:
          '${hours.toStringAsFixed(1)}h Sleep • ${(efficiency * 100).toStringAsFixed(0)}% Eff.',
      reasons: [
        'Duration: ${hours.toStringAsFixed(1)}h (${durationScore.toStringAsFixed(0)}/100)',
        'Efficiency: ${(efficiency * 100).toStringAsFixed(1)}% (${effScore.toStringAsFixed(0)}/100)',
      ],
      nextActions: [
        if (hours < 7)
          'Try to get to bed earlier'
        else
          'Maintain decent sleep schedule',
        if (efficiency < 0.85) 'Limit screen time and caffeine before bed',
      ],
      confidence0to1: 1.0,
    );
  }

  /// 4.4 Stress Subscore (PSS-10)
  ScoreBreakdownItem _computeStressScore(HealthInputsDaily inputs) {
    double pssTotal = 0;
    bool hasData = false;

    if (inputs.pss10Total != null) {
      pssTotal = inputs.pss10Total!.toDouble();
      hasData = true;
    } else if (inputs.pss10Responses != null &&
        inputs.pss10Responses!.length == 10) {
      // Reverse score Logic: items 4, 5, 7, 8 (Indices 3, 4, 6, 7) are 0=4, 1=3...
      // Indices: 0,1,2, 3(R), 4(R), 5, 6(R), 7(R), 8, 9
      for (int i = 0; i < 10; i++) {
        int val = inputs.pss10Responses![i];
        if (i == 3 || i == 4 || i == 6 || i == 7) {
          pssTotal += (4 - val);
        } else {
          pssTotal += val;
        }
      }
      hasData = true;
    }

    if (!hasData) {
      return ScoreBreakdownItem(
        domain: 'Stress',
        score0to100: 50.0,
        summary: 'No Stress Data',
        reasons: ['PSS-10 survey not taken'],
        nextActions: ['Take daily stress check-in'],
        confidence0to1: 0.1,
      );
    }

    // PSS Total 0-40. Lower is better.
    // 0 -> 100 score, 40 -> 0 score.
    double score = 100 - ((pssTotal / 40.0) * 100);
    score = _clamp(score, 0, 100);

    String Label = 'Low Stress';
    if (pssTotal >= 14) Label = 'Moderate Stress';
    if (pssTotal >= 27) Label = 'High Stress';

    return ScoreBreakdownItem(
      domain: 'Stress',
      score0to100: score,
      summary: 'PSS Score: ${pssTotal.toInt()} ($Label)',
      reasons: [
        'Perceived Stress Scale total: ${pssTotal.toInt()}/40',
      ],
      nextActions: [
        if (pssTotal > 13) 'Consider mindfulness or breathing exercises',
      ],
      confidence0to1: 1.0,
    );
  }

  /// 4.5 Nutrition Subscore
  ScoreBreakdownItem _computeNutritionScore(HealthInputsDaily inputs) {
    if (inputs.caloriesConsumed == null || inputs.caloriesTarget == null) {
      return ScoreBreakdownItem(
        domain: 'Nutrition',
        score0to100: 50.0,
        summary: 'Missing targets/logs',
        reasons: ['Calorie or macro targets missing'],
        nextActions: ['Set nutrition goals', 'Log meals'],
        confidence0to1: 0.2, // Partial confidence if log exists but no target
      );
    }

    // A. Calorie Adherence
    double cErr = (inputs.caloriesConsumed! - inputs.caloriesTarget!).abs() /
        inputs.caloriesTarget!;
    double cScore = 100 * (1.0 - cErr);
    cScore = _clamp(cScore, 0, 100);

    // B. Macro Adherence
    double mScoreSum = 0;
    int mCount = 0;

    void addMacro(int? consumed, int? target) {
      if (consumed != null && target != null && target > 0) {
        double err = (consumed - target).abs() / target;
        mScoreSum += _clamp(100 * (1.0 - err), 0, 100);
        mCount++;
      }
    }

    addMacro(inputs.proteinConsumedG, inputs.proteinTargetG);
    addMacro(inputs.carbConsumedG, inputs.carbTargetG);
    addMacro(inputs.fatConsumedG, inputs.fatTargetG);

    double macroScore = mCount > 0
        ? (mScoreSum / mCount)
        : cScore; // Fallback to cScore if no macros

    // Weighted Combine: 55% Calories, 45% Macros
    double finalScore = (0.55 * cScore) + (0.45 * macroScore);
    finalScore = _clamp(finalScore, 0, 100);

    return ScoreBreakdownItem(
      domain: 'Nutrition',
      score0to100: finalScore,
      summary: '${cScore.toInt()}% Calorie Adherence',
      reasons: [
        'Calories: ${inputs.caloriesConsumed} / ${inputs.caloriesTarget}',
        if (mCount > 0)
          'Macro Adherence: ${macroScore.toInt()}% (Avg of P/C/F)',
      ],
      nextActions: [
        if (cScore < 80) 'Focus on hitting calorie goal (+/- 100kcal)',
        if (macroScore < 70) 'Check protein intake',
      ],
      confidence0to1: 1.0,
    );
  }

  double _clamp(double val, double min, double max) {
    if (val < min) return min;
    if (val > max) return max;
    return val;
  }
}
