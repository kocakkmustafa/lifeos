import 'dart:math';

/// FSRS-5 Algorithm Implementation
/// Based on: "A Stochastic Shortest Path Algorithm for Optimizing Spaced Repetition Scheduling"
/// Authors: Ye et al., 2024
/// 20-30% more efficient than SM-2 at maintaining target retention.
///
/// The algorithm models memory through three states:
/// - Stability (S): Days for retrievability to decay from 100% to 90%
/// - Difficulty (D): Card difficulty, ranges from 1 (easiest) to 10 (hardest)
/// - Retrievability (R): Current probability of recall, computed from stability and elapsed time
class FSRSService {
  /// Default FSRS-5 parameters optimized by Ye et al., 2024
  final FSRSParams params;

  /// Target retention rate (0.0-1.0). Default 0.9 (90%)
  final double targetRetention;

  /// Enable fuzz factor for interval (±5% random) to spread reviews
  final bool enableFuzz;

  /// Random number generator for fuzz factor
  static final Random _random = Random();

  const FSRSService({
    FSRSParams? params,
    this.targetRetention = 0.9,
    this.enableFuzz = true,
  }) : params = params ?? const FSRSParams();

  /// Schedule next review for a card given a rating.
  ///
  /// Rating meanings:
  /// - 1 (again): Failed to recall
  /// - 2 (hard): Recalled with serious difficulty
  /// - 3 (good): Recalled with acceptable difficulty
  /// - 4 (easy): Recalled with ease
  SchedulingResult schedule(
    FSRSCard card,
    int rating, {
    DateTime? now,
  }) {
    assert(rating >= 1 && rating <= 4, 'Rating must be 1-4');
    now ??= DateTime.now();

    final elapsedDays = card.elapsedDays;
    final retrievability = card.getRetrievability(elapsedDays: elapsedDays);

    int nextInterval = 0;
    double newStability = 0.0;
    double newDifficulty = 0.0;
    FSRSState newState = FSRSState.newCard;

    if (rating == 1) {
      // Failed review - restart learning
      nextInterval = 1;
      newStability = _stabilityAfterFailure(
        card.stability,
        card.difficulty,
        retrievability,
      );
      newDifficulty = card.difficulty +
          params.w[6] * (2 - (rating - 1) / (4 - 1)); // Increase difficulty
      newState = FSRSState.relearning;
    } else {
      // Successful review
      newStability = _stabilityAfterSuccess(
        card.stability,
        card.difficulty,
        retrievability,
        rating,
      );
      newDifficulty = _nextDifficulty(
        card.difficulty,
        rating,
      );

      if (card.state == FSRSState.newCard) {
        // Transition: New -> Learning
        nextInterval = switch (rating) {
          2 => 1,
          3 => 3,
          4 => 4,
          _ => 1,
        };
        newState = FSRSState.learning;
      } else if (card.state == FSRSState.learning) {
        if (rating == 4) {
          // Learning -> Review (skip to review if easy)
          nextInterval = _intervalForReview(newStability);
          newState = FSRSState.review;
        } else {
          // Stay in learning
          nextInterval = switch (rating) {
            2 => 1,
            3 => 3,
            _ => 1,
          };
          newState = FSRSState.learning;
        }
      } else if (card.state == FSRSState.relearning) {
        if (rating == 4) {
          // Relearning -> Review
          nextInterval = _intervalForReview(newStability);
          newState = FSRSState.review;
        } else {
          // Stay in relearning
          nextInterval = switch (rating) {
            2 => 3,
            3 => 5,
            4 => 10,
            _ => 3,
          };
          newState = FSRSState.relearning;
        }
      } else {
        // FSRSState.review
        nextInterval = _intervalForReview(newStability);
        newState = FSRSState.review;
      }
    }

    // Clamp difficulty and stability
    newDifficulty = newDifficulty.clamp(1.0, 10.0);
    newStability = newStability.clamp(0.1, 36500.0);

    // Apply fuzz factor if enabled. A small random spread (±5%) de-synchronises
    // reviews that would otherwise pile up on the same day. After rounding we
    // clamp the result back into the ±5% window so integer rounding can never
    // push the interval outside the intended band (e.g. 10 → 9 would be −10%).
    // For very small intervals the window collapses to a single day, so no
    // fuzz is applied — matching FSRS/Anki, which skip fuzzing tiny intervals.
    if (enableFuzz) {
      final fuzzFactor = 0.95 + _random.nextDouble() * 0.1; // [0.95, 1.05]
      final fuzzed = (nextInterval * fuzzFactor).round();
      final lower = (nextInterval * 0.95).ceil();
      final upper = (nextInterval * 1.05).floor();
      nextInterval = fuzzed.clamp(lower, upper);
    }

    nextInterval = nextInterval.clamp(1, 36500);

    return SchedulingResult(
      nextInterval: nextInterval,
      newStability: newStability,
      newDifficulty: newDifficulty,
      newState: newState,
      nextReviewDate: now.add(Duration(days: nextInterval)),
    );
  }

  /// Get retrievability for a card at a given elapsed days.
  double getRetrievability(FSRSCard card, {DateTime? now}) {
    now ??= DateTime.now();
    final elapsedDays = card.elapsedDays;
    return _retrievability(card.stability, elapsedDays.toDouble());
  }

  /// Get cards due for review (retrievability below target + some margin).
  List<FSRSCard> getDueCards(List<FSRSCard> cards, {DateTime? now}) {
    now ??= DateTime.now();

    return cards
        .where((card) {
          final r = getRetrievability(card, now: now);
          // Due if retrievability falls below target by a margin
          return r < targetRetention * 1.1;
        })
        .toList()
      ..sort((a, b) {
        final rA = getRetrievability(a, now: now);
        final rB = getRetrievability(b, now: now);
        // Sort by retrievability ascending (lowest first)
        return rA.compareTo(rB);
      });
  }

  /// Predict review distribution for next N days.
  /// Returns map of day index -> estimated count of due cards.
  Map<int, int> reviewForecast(List<FSRSCard> cards, int days) {
    final forecast = <int, int>{};
    final now = DateTime.now();

    for (var i = 0; i < days; i++) {
      final checkDate = now.add(Duration(days: i));
      final count = cards
          .where((card) {
            final daysUntilDue = card.nextReviewDate.difference(checkDate).inDays;
            return daysUntilDue <= 0;
          })
          .length;
      forecast[i] = count;
    }

    return forecast;
  }

  /// Get retention statistics for a collection of cards.
  RetentionStats getRetentionStats(List<FSRSCard> cards, {DateTime? now}) {
    now ??= DateTime.now();

    if (cards.isEmpty) {
      return RetentionStats(
        averageRetention: 0.0,
        cardsAboveTarget: 0,
        totalCards: 0,
        averageDifficulty: 0.0,
        averageStability: 0.0,
      );
    }

    final retentions = cards.map((c) => getRetrievability(c, now: now)).toList();
    final avgRetention = retentions.fold<double>(0, (a, b) => a + b) / cards.length;
    final cardsAboveTarget =
        retentions.where((r) => r >= targetRetention).length;
    final avgDifficulty =
        cards.fold<double>(0, (a, c) => a + c.difficulty) / cards.length;
    final avgStability =
        cards.fold<double>(0, (a, c) => a + c.stability) / cards.length;

    return RetentionStats(
      averageRetention: avgRetention,
      cardsAboveTarget: cardsAboveTarget,
      totalCards: cards.length,
      averageDifficulty: avgDifficulty,
      averageStability: avgStability,
    );
  }

  /// Generate forgetting curve data for plotting.
  /// Returns list of retrievability values for each day up to maxDays.
  List<double> forgettingCurve(double stability, int maxDays) {
    return List.generate(
      maxDays + 1,
      (days) => _retrievability(stability, days.toDouble()),
    );
  }

  // ============ Private methods ============

  /// Compute retrievability: R = (1 + elapsed_days / (9 * S))^(-1)
  double _retrievability(double stability, double elapsedDays) {
    if (stability <= 0 || elapsedDays < 0) return 0.0;
    return pow(1.0 + elapsedDays / (9.0 * stability), -1.0) as double;
  }

  /// Initial difficulty based on rating.
  /// D0(G) = w[4] - exp(w[5] * (G - 1)) + 1
  double _initialDifficulty(int rating) {
    return params.w[4] -
        exp(params.w[5] * (rating - 1)) +
        1;
  }

  /// Next difficulty after review.
  /// D(G) = w[7] * D0(G) + (1 - w[7]) * (D - w[6] * (G - 3))
  double _nextDifficulty(double currentDifficulty, int rating) {
    final d0 = _initialDifficulty(rating);
    return params.w[7] * d0 +
        (1 - params.w[7]) * (currentDifficulty - params.w[6] * (rating - 3));
  }

  /// Initial stability based on rating.
  /// S0(G) = w[G-1] for G in [1,4]
  // ignore: unused_element
  double _initialStability(int rating) {
    assert(rating >= 1 && rating <= 4);
    return params.w[rating - 1];
  }

  /// Stability after successful review.
  /// S'_s = S * (e^(w[8]) * (11-D) * S^(-w[9]) * (e^(w[10]*(1-R)) - 1) * w[15]*(if hard) * w[16]*(if easy) + 1)
  double _stabilityAfterSuccess(
    double stability,
    double difficulty,
    double retrievability,
    int rating,
  ) {
    final hardPenalty = rating == 2 ? params.w[15] : 1.0;
    final easyBonus = rating == 4 ? params.w[16] : 1.0;

    final factor = exp(params.w[8]) *
        (11 - difficulty) *
        pow(stability, -params.w[9]) *
        (exp(params.w[10] * (1 - retrievability)) - 1) *
        hardPenalty *
        easyBonus;

    return stability * (factor + 1);
  }

  /// Stability after failed review.
  /// S'_f = w[11] * D^(-w[12]) * ((S+1)^(w[13]) - 1) * e^(w[14]*(1-R))
  double _stabilityAfterFailure(
    double stability,
    double difficulty,
    double retrievability,
  ) {
    return params.w[11] *
        pow(difficulty, -params.w[12]) *
        (pow(stability + 1, params.w[13]) - 1) *
        exp(params.w[14] * (1 - retrievability));
  }

  /// Compute next interval (days) for a review-state card.
  ///
  /// This is the inverse of the retrievability curve used throughout this
  /// service, `R(t) = (1 + t / (9·S))^(-1)`. Solving `R = targetRetention`
  /// for `t` gives the number of days until retrievability falls to the
  /// target:
  ///
  ///   targetRetention = (1 + t / (9·S))^(-1)
  ///   ⇒ t = 9·S·(1 / targetRetention − 1)
  ///
  /// Because stability is defined as the days for retrievability to reach 90%,
  /// at the default 0.9 target this yields an interval ≈ S (e.g. S=10 ⇒ 10
  /// days). The previous form collapsed to a constant −S (it divided two
  /// quantities that were exact negatives of each other) and always clamped to
  /// the 1-day floor, so intervals never grew after a successful review.
  int _intervalForReview(double newStability) {
    final interval = (9.0 * newStability * (1.0 / targetRetention - 1.0)).round();
    return interval.clamp(1, 36500);
  }
}

/// FSRS parameters from Ye et al., 2024
class FSRSParams {
  /// 19 weight parameters optimized for FSRS-5
  /// [0-3]: Initial stability for ratings Again, Hard, Good, Easy
  /// [4-6]: Difficulty parameters
  /// [7-9]: Stability increase parameters
  /// [10-14]: Stability modification parameters
  /// [15-18]: Additional adjustment factors
  final List<double> w;

  const FSRSParams({
    this.w = const [
      0.4072, 1.1829, 3.1262, 15.4722, // w[0-3]: initial stability
      7.2102, 0.5316, 1.0651,           // w[4-6]: difficulty params
      0.0589, 1.5330, 0.1418, 1.0136,   // w[7-10]: stability after success
      2.0554, 0.0509, 0.3280, 1.3766,   // w[11-14]: stability after failure
      0.2210, 2.8237, 0.0001, 0.8440,   // w[15-18]: other params
    ],
  });
}

/// Card state in the learning process
enum FSRSState {
  newCard,      // Brand new card, never reviewed
  learning,     // Being actively learned
  review,       // Established card in review cycle
  relearning,   // Card that was forgotten
}

/// A card in the FSRS system
class FSRSCard {
  /// Unique card identifier
  final String id;

  /// Card stability (S): Days for retrievability to decay to 90%
  final double stability;

  /// Card difficulty (D): 1-10, higher = harder
  final double difficulty;

  /// Days elapsed since last review
  final int elapsedDays;

  /// Days scheduled for next review
  final int scheduledDays;

  /// Number of successful reviews
  final int reps;

  /// Number of failed reviews
  final int lapses;

  /// Current state of the card
  final FSRSState state;

  /// When the card was created
  final DateTime createdAt;

  /// When the card was last reviewed
  final DateTime? lastReviewedAt;

  /// When the card is scheduled for next review
  final DateTime nextReviewDate;

  /// Optional metadata
  final String? title;
  final String? description;
  final String? trackerId;

  FSRSCard({
    required this.id,
    this.stability = 0.0,
    this.difficulty = 5.0,
    this.elapsedDays = 0,
    this.scheduledDays = 1,
    this.reps = 0,
    this.lapses = 0,
    this.state = FSRSState.newCard,
    required this.createdAt,
    this.lastReviewedAt,
    required this.nextReviewDate,
    this.title,
    this.description,
    this.trackerId,
  });

  /// Compute retrievability at a given number of elapsed days
  double getRetrievability({int elapsedDays = 0}) {
    if (stability <= 0 || elapsedDays < 0) return 0.0;
    return pow(1.0 + elapsedDays / (9.0 * stability), -1.0) as double;
  }

  /// Create a copy with updated fields
  FSRSCard copyWith({
    String? id,
    double? stability,
    double? difficulty,
    int? elapsedDays,
    int? scheduledDays,
    int? reps,
    int? lapses,
    FSRSState? state,
    DateTime? createdAt,
    DateTime? lastReviewedAt,
    DateTime? nextReviewDate,
    String? title,
    String? description,
    String? trackerId,
  }) {
    return FSRSCard(
      id: id ?? this.id,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      elapsedDays: elapsedDays ?? this.elapsedDays,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      title: title ?? this.title,
      description: description ?? this.description,
      trackerId: trackerId ?? this.trackerId,
    );
  }

  @override
  String toString() {
    return 'FSRSCard(id: $id, S: ${stability.toStringAsFixed(2)}, '
        'D: ${difficulty.toStringAsFixed(2)}, state: $state, '
        'reps: $reps, lapses: $lapses)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FSRSCard &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Result of scheduling a review
class SchedulingResult {
  /// Interval in days until next review
  final int nextInterval;

  /// New stability value
  final double newStability;

  /// New difficulty value
  final double newDifficulty;

  /// New state for the card
  final FSRSState newState;

  /// Next review date
  final DateTime nextReviewDate;

  SchedulingResult({
    required this.nextInterval,
    required this.newStability,
    required this.newDifficulty,
    required this.newState,
    required this.nextReviewDate,
  });

  @override
  String toString() {
    return 'SchedulingResult(interval: $nextInterval, '
        'S: ${newStability.toStringAsFixed(2)}, '
        'D: ${newDifficulty.toStringAsFixed(2)}, state: $newState)';
  }
}

/// Statistics about retention across a card collection
class RetentionStats {
  /// Average retrievability across all cards
  final double averageRetention;

  /// Number of cards above target retention
  final int cardsAboveTarget;

  /// Total number of cards
  final int totalCards;

  /// Average difficulty across all cards
  final double averageDifficulty;

  /// Average stability across all cards
  final double averageStability;

  RetentionStats({
    required this.averageRetention,
    required this.cardsAboveTarget,
    required this.totalCards,
    required this.averageDifficulty,
    required this.averageStability,
  });

  /// Percentage of cards above target retention
  double get percentAboveTarget =>
      totalCards == 0 ? 0.0 : (cardsAboveTarget / totalCards) * 100;

  @override
  String toString() {
    return 'RetentionStats(avg: ${averageRetention.toStringAsFixed(2)}, '
        'above_target: $cardsAboveTarget/$totalCards '
        '(${percentAboveTarget.toStringAsFixed(1)}%), '
        'D: ${averageDifficulty.toStringAsFixed(2)}, '
        'S: ${averageStability.toStringAsFixed(2)})';
  }
}
