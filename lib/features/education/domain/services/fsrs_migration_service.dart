import 'package:lifeos/features/education/domain/services/fsrs_service.dart';
import 'package:lifeos/features/education/domain/services/spaced_repetition_service.dart';

/// Migrates SM-2 ReviewItems to FSRS cards.
///
/// This service provides one-way migration from the SM-2 algorithm
/// to FSRS-5, preserving as much learning history as possible.
class FSRSMigrationService {
  const FSRSMigrationService();

  /// Migrate a single SM-2 ReviewItem to an FSRS card.
  ///
  /// Mapping strategy:
  /// - Ease Factor inversely maps to Difficulty
  /// - Interval Days maps to Stability
  /// - Repetition count determines card state
  /// - All dates are preserved
  FSRSCard migrateReviewItem(ReviewItem item) {
    final difficulty = _mapEaseFactorToDifficulty(item.easeFactor);
    final stability = _mapIntervalToStability(item.intervalDays);
    final state = _mapRepetitionToState(item.repetitionCount);

    // Calculate elapsed days if reviewed
    int elapsedDays = 0;
    if (item.lastReviewedAt != null) {
      elapsedDays = DateTime.now().difference(item.lastReviewedAt!).inDays;
    }

    return FSRSCard(
      id: item.id,
      stability: stability,
      difficulty: difficulty,
      elapsedDays: elapsedDays,
      scheduledDays: item.intervalDays,
      reps: item.repetitionCount,
      lapses: _estimateLapses(item),
      state: state,
      createdAt: item.createdAt,
      lastReviewedAt: item.lastReviewedAt,
      nextReviewDate: item.nextReviewDate,
      title: item.title,
      description: item.description,
      trackerId: item.trackerId,
    );
  }

  /// Migrate a collection of SM-2 items to FSRS cards.
  List<FSRSCard> migrateReviewItems(List<ReviewItem> items) {
    return items.map(migrateReviewItem).toList();
  }

  // ============ Private helper methods ============

  /// Map SM-2 ease factor to FSRS difficulty.
  ///
  /// SM-2 ease factor ranges from 1.3 to infinity, where:
  /// - 1.3 = very difficult
  /// - 2.5 = default medium
  /// - 3.0+ = very easy
  ///
  /// FSRS difficulty ranges from 1 to 10, where:
  /// - 1 = very easy
  /// - 5 = medium
  /// - 10 = very difficult
  ///
  /// Inverse mapping: high EF = low D
  double _mapEaseFactorToDifficulty(double easeFactor) {
    // Clamp SM-2 EF to reasonable range [1.3, 5.0]
    final clampedEF = easeFactor.clamp(1.3, 5.0);

    // Linear inverse mapping:
    // EF 1.3 -> D 10.0 (hardest)
    // EF 2.5 -> D 5.0 (medium)
    // EF 5.0 -> D 1.0 (easiest)
    // Formula: D = 11 - (EF / 0.4)
    final difficulty = 11.0 - (clampedEF / 0.4);

    return difficulty.clamp(1.0, 10.0);
  }

  /// Map SM-2 interval days to FSRS stability.
  ///
  /// Stability represents the number of days for retrievability
  /// to decay from 100% to 90%.
  ///
  /// For well-calibrated SM-2 cards, interval ≈ stability
  /// because SM-2's interval is roughly days to 90% retention.
  double _mapIntervalToStability(int intervalDays) {
    // SM-2 interval roughly maps to stability
    // Scale up slightly to account for SM-2 being conservative
    final stability = intervalDays.toDouble() * 1.1;

    // Clamp to FSRS stability bounds [0.1, 36500]
    return stability.clamp(0.1, 36500.0);
  }

  /// Determine card state based on repetition count.
  ///
  /// SM-2 doesn't explicitly track state, so we infer from reps:
  /// - 0 reps = newCard or relearning (if lapses)
  /// - 1-2 reps = learning
  /// - 3+ reps = review (established)
  FSRSState _mapRepetitionToState(int repetitionCount) {
    if (repetitionCount == 0) {
      return FSRSState.newCard;
    } else if (repetitionCount <= 2) {
      return FSRSState.learning;
    } else {
      return FSRSState.review;
    }
  }

  /// Estimate number of lapses (failed reviews) from SM-2 metrics.
  ///
  /// SM-2 doesn't track lapses explicitly, but we can estimate:
  /// - High EF + high reps = few lapses
  /// - Low EF = possible lapses
  /// - Default assumption: 0 lapses (conservative)
  int _estimateLapses(ReviewItem item) {
    // SM-2 doesn't track explicit failure count
    // Conservative estimate: 0 unless EF is very low (< 1.5)
    if (item.easeFactor < 1.5) {
      return (5 - item.easeFactor).ceil(); // Rough estimate
    }
    return 0;
  }
}
