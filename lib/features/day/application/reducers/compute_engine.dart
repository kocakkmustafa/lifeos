import '../../domain/snapshot_models.dart';
import 'calculators.dart';

class ComputeEngine {
  static DailySnapshot recompute(DailySnapshot snapshot) {
    final stress = StressCalculator.compute(snapshot);
    final alignment = AlignmentCalculator.compute(snapshot);
    // AlignmentCalculator.compute(snapshot); // Duplicate call removed
    // final confidence = ConfidenceCalculator.compute(snapshot); // Unused
    
    final newComputed = snapshot.computed.copyWith(
      stressScore: stress.score,
      stressConfidence: stress.confidence,
      stressBreakdown: stress.breakdown,
      alignmentScore: alignment,
    );
    
    return snapshot.copyWith(computed: newComputed);
  }
}
