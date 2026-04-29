import 'dart:math';

/// SM-2 spaced repetition algorithm for learning review scheduling.
class SpacedRepetitionService {
  const SpacedRepetitionService();

  /// Process a review and return updated item with new interval.
  ReviewItem processReview(ReviewItem item, ReviewResponse response) {
    double ef = item.easeFactor;
    int interval = item.intervalDays;
    int reps = item.repetitionCount;

    switch (response) {
      case ReviewResponse.again:
        reps = 0;
        interval = 1;
        ef = (ef - 0.2).clamp(1.3, double.infinity);
      case ReviewResponse.hard:
        reps++;
        interval = (interval * 1.2).round().clamp(1, 365);
        ef = (ef - 0.15).clamp(1.3, double.infinity);
      case ReviewResponse.good:
        reps++;
        if (reps == 1) {
          interval = 1;
        } else if (reps == 2) {
          interval = 6;
        } else {
          interval = (interval * ef).round();
        }
      case ReviewResponse.easy:
        reps++;
        if (reps == 1) {
          interval = 4;
        } else {
          interval = (interval * ef * 1.3).round();
        }
        ef += 0.15;
    }

    interval = interval.clamp(1, 365);
    final now = DateTime.now();

    return ReviewItem(
      id: item.id,
      trackerId: item.trackerId,
      title: item.title,
      description: item.description,
      createdAt: item.createdAt,
      easeFactor: ef,
      intervalDays: interval,
      repetitionCount: reps,
      lastReviewedAt: now,
      nextReviewDate:
          DateTime(now.year, now.month, now.day).add(Duration(days: interval)),
      status: item.status,
    );
  }

  /// Get items due for review today or overdue.
  List<ReviewItem> getDueItems(List<ReviewItem> items) {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    return items
        .where((item) =>
            item.status == ReviewStatus.active &&
            !item.nextReviewDate.isAfter(todayDate))
        .toList()
      ..sort((a, b) => a.nextReviewDate.compareTo(b.nextReviewDate));
  }

  /// Predict review load for next N days.
  Map<int, int> reviewForecast(List<ReviewItem> items, int days) {
    final forecast = <int, int>{};
    final today = DateTime.now();
    for (var i = 0; i < days; i++) {
      final date = DateTime(today.year, today.month, today.day + i);
      final count = items
          .where((item) =>
              item.status == ReviewStatus.active &&
              DateTime(item.nextReviewDate.year, item.nextReviewDate.month,
                      item.nextReviewDate.day) ==
                  date)
          .length;
      forecast[i] = count;
    }
    return forecast;
  }

  /// Estimate retention probability for an item.
  double estimateRetention(ReviewItem item) {
    if (item.lastReviewedAt == null) return 0.0;
    final daysSince =
        DateTime.now().difference(item.lastReviewedAt!).inDays;
    final stability = item.intervalDays * item.easeFactor;
    if (stability <= 0) return 0.0;
    return exp(-daysSince / stability).clamp(0.0, 1.0);
  }
}

class ReviewItem {
  final String id;
  final String trackerId;
  final String title;
  final String? description;
  final DateTime createdAt;
  final DateTime nextReviewDate;
  final DateTime? lastReviewedAt;
  final int repetitionCount;
  final double easeFactor;
  final int intervalDays;
  final ReviewStatus status;

  const ReviewItem({
    required this.id,
    required this.trackerId,
    required this.title,
    this.description,
    required this.createdAt,
    required this.nextReviewDate,
    this.lastReviewedAt,
    this.repetitionCount = 0,
    this.easeFactor = 2.5,
    this.intervalDays = 1,
    this.status = ReviewStatus.active,
  });
}

enum ReviewStatus { active, suspended, mastered }

enum ReviewResponse { again, hard, good, easy }
