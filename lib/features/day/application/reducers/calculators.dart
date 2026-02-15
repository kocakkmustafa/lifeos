import '../../domain/snapshot_models.dart';


class StressCalculator {
  static ({int score, double confidence, List<String> breakdown}) compute(DailySnapshot snapshot) {
    // Basic implementation
    // Score 0-100 (lower is better? or user defined. Usually 0-100 stress level)
    // Let's assume 0-100 where 100 is high stress.
    
    double totalScore = 0;
    int factors = 0;
    List<String> breakdown = [];
    
    // Sleep factor
    final sleepDur = snapshot.health.sleep.effective['duration'];
    if (sleepDur is num) {
      if (sleepDur < 6) {
        totalScore += 80;
        breakdown.add('Low sleep (+80)');
      } else if (sleepDur < 7) {
        totalScore += 40;
        breakdown.add('Moderate sleep (+40)');
      } else {
        totalScore += 10;
        breakdown.add('Good sleep (+10)');
      }
      factors++;
    }
    
    // ... other factors (meds, diet)
    
    if (factors == 0) return (score: 0, confidence: 0.0, breakdown: []);
    
    int finalScore = (totalScore / factors).round().clamp(0, 100);
    return (score: finalScore, confidence: 1.0, breakdown: breakdown);
  }
}

class AlignmentCalculator {
  static int compute(DailySnapshot snapshot) {
    // Check completion of habits, workout, etc.
    int completed = 0;
    int total = 0;
    
    // Workout
    final workout = snapshot.health.workout.effective['value'];
    if (workout is Map && workout['completed'] == true) {
        completed++;
    } else if (workout == true) { // Handle boolean simplified case if any
        completed++;
    }
    total++;
    
    // Water
    final water = snapshot.health.water.effective['ml'];
    if (water is num && water >= 2000) completed++;
    total++;
    
    if (total == 0) return 0;
    return ((completed / total) * 100).round();
  }
}

class ConfidenceCalculator {
  static double compute(DailySnapshot snapshot) {
    // Ratio of metrics that have ANY value (manual/auto/ai) vs total metrics tracked.
    // Simplified: 1.0
    return 1.0; 
  }
}
