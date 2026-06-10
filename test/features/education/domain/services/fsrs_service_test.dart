// ignore_for_file: unused_local_variable, unused_element

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/education/domain/services/fsrs_service.dart';

void main() {
  group('FSRSService', () {
    late FSRSService service;

    setUp(() {
      service = const FSRSService(enableFuzz: false);
    });

    group('Card scheduling - State Transitions', () {
      test('new card with rating 3 transitions to learning state', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test1',
          state: FSRSState.newCard,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 3, now: now);

        expect(result.newState, equals(FSRSState.learning));
        expect(result.nextInterval, equals(3));
      });

      test('new card with rating 4 transitions to learning then review', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test2',
          state: FSRSState.newCard,
          stability: 0.1,
          difficulty: 5.0,
          createdAt: now,
          nextReviewDate: now,
        );

        final result1 = service.schedule(card, 4, now: now);
        expect(result1.newState, equals(FSRSState.learning));

        final card2 = card.copyWith(
          state: FSRSState.learning,
          stability: result1.newStability,
          difficulty: result1.newDifficulty,
        );
        final result2 = service.schedule(card2, 4, now: now);
        expect(result2.newState, equals(FSRSState.review));
      });

      test('learning card with rating 1 transitions to relearning', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test3',
          state: FSRSState.learning,
          stability: 1.0,
          difficulty: 5.0,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 1, now: now);

        expect(result.newState, equals(FSRSState.relearning));
        expect(result.nextInterval, equals(1));
      });

      test('review card stays in review after success', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test4',
          state: FSRSState.review,
          stability: 10.0,
          difficulty: 5.0,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 3, now: now);

        expect(result.newState, equals(FSRSState.review));
        expect(result.nextInterval, greaterThan(1));
      });

      test('relearning card transitions to review with rating 4', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test5',
          state: FSRSState.relearning,
          stability: 2.0,
          difficulty: 6.0,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 4, now: now);

        expect(result.newState, equals(FSRSState.review));
      });
    });

    group('Retrievability and Decay', () {
      test('new card has zero retrievability', () {
        final card = FSRSCard(
          id: 'test6',
          stability: 0.0,
          createdAt: DateTime.now(),
          nextReviewDate: DateTime.now(),
        );

        final r = service.getRetrievability(card);
        expect(r, equals(0.0));
      });

      test('retrievability decreases over elapsed days', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test7',
          stability: 10.0,
          elapsedDays: 0,
          createdAt: now,
          nextReviewDate: now,
        );

        final r0 = service.getRetrievability(card, now: now);
        final r10 = service.getRetrievability(
          card.copyWith(elapsedDays: 10),
          now: now,
        );
        final r30 = service.getRetrievability(
          card.copyWith(elapsedDays: 30),
          now: now,
        );

        expect(r0, greaterThan(r10));
        expect(r10, greaterThan(r30));
      });

      test('retrievability follows forgetting curve formula', () {
        final card = FSRSCard(
          id: 'test8',
          stability: 5.0,
          createdAt: DateTime.now(),
          nextReviewDate: DateTime.now(),
        );

        final curve = service.forgettingCurve(5.0, 30);

        expect(curve.length, equals(31));
        expect(curve.first, closeTo(1.0, 0.01));
        // FSRS uses a power-law forgetting curve with a heavy tail, not an
        // exponential one. With stability 5, retrievability at day 30 is ~0.60
        // (and ~0.64 under canonical FSRS-5's DECAY=-0.5), i.e. still well
        // above 0.5 — that slow tail is the point of the model. Assert
        // meaningful decay below the start without demanding sub-0.5.
        expect(curve.last, lessThan(0.7));

        for (int i = 0; i < curve.length - 1; i++) {
          expect(curve[i], greaterThanOrEqualTo(curve[i + 1]));
        }
      });

      test('higher stability increases retention', () {
        final card1 = FSRSCard(
          id: 'test9a',
          stability: 3.0,
          elapsedDays: 10,
          createdAt: DateTime.now(),
          nextReviewDate: DateTime.now(),
        );
        final card2 = FSRSCard(
          id: 'test9b',
          stability: 10.0,
          elapsedDays: 10,
          createdAt: DateTime.now(),
          nextReviewDate: DateTime.now(),
        );

        final r1 = service.getRetrievability(card1);
        final r2 = service.getRetrievability(card2);

        expect(r2, greaterThan(r1));
      });
    });

    group('Due card filtering', () {
      test('getDueCards filters by target retention', () {
        final now = DateTime(2024, 1, 1);
        final cards = [
          FSRSCard(
            id: 'due1',
            stability: 2.0,
            elapsedDays: 20,
            createdAt: now,
            nextReviewDate: now,
          ),
          FSRSCard(
            id: 'not_due1',
            stability: 20.0,
            elapsedDays: 5,
            createdAt: now,
            nextReviewDate: now,
          ),
          FSRSCard(
            id: 'due2',
            stability: 1.0,
            elapsedDays: 15,
            createdAt: now,
            nextReviewDate: now,
          ),
        ];

        final dueCards = service.getDueCards(cards, now: now);

        expect(dueCards.isNotEmpty, isTrue);
        expect(dueCards.length, lessThanOrEqualTo(cards.length));
      });

      test('getDueCards sorts by retrievability ascending', () {
        final now = DateTime(2024, 1, 1);
        final cards = [
          FSRSCard(
            id: 'c1',
            stability: 5.0,
            elapsedDays: 10,
            createdAt: now,
            nextReviewDate: now,
          ),
          FSRSCard(
            id: 'c2',
            stability: 5.0,
            elapsedDays: 30,
            createdAt: now,
            nextReviewDate: now,
          ),
          FSRSCard(
            id: 'c3',
            stability: 5.0,
            elapsedDays: 5,
            createdAt: now,
            nextReviewDate: now,
          ),
        ];

        final dueCards = service.getDueCards(cards, now: now);

        if (dueCards.length >= 2) {
          for (int i = 0; i < dueCards.length - 1; i++) {
            final r1 = service.getRetrievability(dueCards[i], now: now);
            final r2 = service.getRetrievability(dueCards[i + 1], now: now);
            expect(r1, lessThanOrEqualTo(r2));
          }
        }
      });

      test('empty card list returns empty due cards', () {
        final dueCards = service.getDueCards([]);

        expect(dueCards, isEmpty);
      });
    });

    group('Review forecast', () {
      test('reviewForecast predicts next N days', () {
        final now = DateTime(2024, 1, 1);
        final cards = [
          FSRSCard(
            id: 'f1',
            createdAt: now,
            nextReviewDate: now.add(const Duration(days: 1)),
          ),
          FSRSCard(
            id: 'f2',
            createdAt: now,
            nextReviewDate: now.add(const Duration(days: 3)),
          ),
        ];

        final forecast = service.reviewForecast(cards, 7);

        expect(forecast.length, equals(7));
        expect(forecast[0], greaterThanOrEqualTo(0));
        expect(forecast[1], greaterThanOrEqualTo(0));
      });

      test('reviewForecast counts due cards correctly', () {
        final now = DateTime(2024, 1, 1);
        final cards = List.generate(5, (i) {
          return FSRSCard(
            id: 'fc$i',
            createdAt: now,
            nextReviewDate: now.add(Duration(days: i % 3)),
          );
        });

        final forecast = service.reviewForecast(cards, 10);

        final totalForecast = forecast.values.reduce((a, b) => a + b);
        expect(totalForecast, greaterThan(0));
      });
    });

    group('Forgetting curve generation', () {
      test('forgettingCurve returns correct length', () {
        final curve = service.forgettingCurve(5.0, 30);

        expect(curve.length, equals(31));
      });

      test('forgettingCurve starts at 1.0 and decreases', () {
        final curve = service.forgettingCurve(5.0, 30);

        expect(curve.first, closeTo(1.0, 0.01));
        expect(curve.last, lessThan(curve.first));
      });

      test('forgettingCurve is monotonically decreasing', () {
        final curve = service.forgettingCurve(10.0, 50);

        for (int i = 0; i < curve.length - 1; i++) {
          expect(curve[i], greaterThanOrEqualTo(curve[i + 1]));
        }
      });

      test('different stability values produce different curves', () {
        final curve1 = service.forgettingCurve(3.0, 30);
        final curve2 = service.forgettingCurve(10.0, 30);

        expect(curve1.last, lessThan(curve2.last));
      });
    });

    group('Difficulty and stability updates', () {
      test('rating 1 increases difficulty', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test_diff1',
          difficulty: 5.0,
          state: FSRSState.learning,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 1, now: now);

        expect(result.newDifficulty, greaterThan(card.difficulty));
      });

      test('rating 4 decreases difficulty', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test_diff2',
          difficulty: 5.0,
          state: FSRSState.review,
          stability: 5.0,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 4, now: now);

        expect(result.newDifficulty, lessThan(card.difficulty));
      });

      test('stability is clamped between 0.1 and 36500', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test_stab_clamp',
          stability: 0.01,
          difficulty: 5.0,
          state: FSRSState.newCard,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 3, now: now);

        expect(result.newStability, greaterThanOrEqualTo(0.1));
        expect(result.newStability, lessThanOrEqualTo(36500.0));
      });

      test('difficulty is clamped between 1 and 10', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test_diff_clamp',
          difficulty: 10.0,
          state: FSRSState.review,
          stability: 5.0,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 4, now: now);

        expect(result.newDifficulty, greaterThanOrEqualTo(1.0));
        expect(result.newDifficulty, lessThanOrEqualTo(10.0));
      });
    });

    group('Retention statistics', () {
      test('getRetentionStats with empty list', () {
        final stats = service.getRetentionStats([]);

        expect(stats.totalCards, equals(0));
        expect(stats.averageRetention, equals(0.0));
        expect(stats.cardsAboveTarget, equals(0));
      });

      test('getRetentionStats calculates correct averages', () {
        final now = DateTime(2024, 1, 1);
        final cards = [
          FSRSCard(
            id: 'stat1',
            stability: 10.0,
            difficulty: 5.0,
            elapsedDays: 5,
            createdAt: now,
            nextReviewDate: now,
          ),
          FSRSCard(
            id: 'stat2',
            stability: 10.0,
            difficulty: 5.0,
            elapsedDays: 5,
            createdAt: now,
            nextReviewDate: now,
          ),
        ];

        final stats = service.getRetentionStats(cards, now: now);

        expect(stats.totalCards, equals(2));
        expect(stats.averageRetention, greaterThan(0.0));
        expect(stats.averageDifficulty, equals(5.0));
        expect(stats.averageStability, equals(10.0));
      });

      test('getRetentionStats counts cards above target retention', () {
        final now = DateTime(2024, 1, 1);
        final cards = List.generate(10, (i) {
          return FSRSCard(
            id: 'above_target_$i',
            stability: 20.0,
            difficulty: 3.0,
            elapsedDays: i,
            createdAt: now,
            nextReviewDate: now,
          );
        });

        final stats = service.getRetentionStats(cards, now: now);

        expect(stats.cardsAboveTarget, greaterThan(0));
        expect(stats.cardsAboveTarget, lessThanOrEqualTo(stats.totalCards));
      });
    });

    group('Rating validation and assertions', () {
      test('rating must be between 1 and 4', () {
        final card = FSRSCard(
          id: 'test_rating',
          createdAt: DateTime.now(),
          nextReviewDate: DateTime.now(),
        );

        expect(
          () => service.schedule(card, 0),
          throwsAssertionError,
        );
        expect(
          () => service.schedule(card, 5),
          throwsAssertionError,
        );
      });

      test('valid ratings 1-4 do not throw', () {
        final card = FSRSCard(
          id: 'valid_rating',
          createdAt: DateTime.now(),
          nextReviewDate: DateTime.now(),
        );

        expect(
          () {
            for (int i = 1; i <= 4; i++) {
              service.schedule(card, i);
            }
          },
          returnsNormally,
        );
      });
    });

    group('Interval clamping and fuzz', () {
      test('next interval is clamped to minimum 1', () {
        const service = FSRSService(enableFuzz: false);
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test_min_interval',
          state: FSRSState.newCard,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 1, now: now);

        expect(result.nextInterval, greaterThanOrEqualTo(1));
      });

      test('next interval is clamped to maximum 36500', () {
        const service = FSRSService(enableFuzz: false);
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'test_max_interval',
          state: FSRSState.review,
          stability: 50000.0,
          difficulty: 1.0,
          createdAt: now,
          nextReviewDate: now,
        );

        final result = service.schedule(card, 4, now: now);

        expect(result.nextInterval, lessThanOrEqualTo(36500));
      });

      test('fuzz factor adds variability when enabled', () {
        const serviceWithFuzz = FSRSService(enableFuzz: true);
        final now = DateTime(2024, 1, 1);
        // Stability 25 ⇒ base interval ≈ 25 days, whose ±5% fuzz window spans
        // several whole days (24–26). Fuzz can only vary an interval when its
        // ±5% band is wider than a single day, so a long-interval card is the
        // meaningful case to assert spread on.
        final card = FSRSCard(
          id: 'fuzz_test',
          state: FSRSState.review,
          stability: 25.0,
          difficulty: 5.0,
          createdAt: now,
          nextReviewDate: now,
        );

        final results = <int>[];
        for (int i = 0; i < 10; i++) {
          results.add(serviceWithFuzz.schedule(card, 3, now: now).nextInterval);
        }

        expect(results.toSet().length, greaterThan(1));
      });

      test('fuzz factor stays within ±5%', () {
        const serviceWithFuzz = FSRSService(enableFuzz: true);
        const serviceNoFuzz = FSRSService(enableFuzz: false);
        final now = DateTime(2024, 1, 1);
        // Use a long interval (stability 25 ⇒ ~25 days) so fuzz can shift the
        // value by whole days yet still be checked against the ±5% window.
        final card = FSRSCard(
          id: 'fuzz_bounds',
          state: FSRSState.review,
          stability: 25.0,
          difficulty: 5.0,
          createdAt: now,
          nextReviewDate: now,
        );

        final noFuzzResult = serviceNoFuzz.schedule(card, 3, now: now);
        for (int i = 0; i < 20; i++) {
          final fuzzResult = serviceWithFuzz.schedule(card, 3, now: now);
          final ratio = fuzzResult.nextInterval / noFuzzResult.nextInterval;
          expect(ratio, greaterThan(0.95));
          expect(ratio, lessThan(1.05));
        }
      });
    });

    group('Target retention rate', () {
      test('custom target retention affects due card filtering', () {
        final now = DateTime(2024, 1, 1);
        final card = FSRSCard(
          id: 'retention_test',
          stability: 5.0,
          elapsedDays: 10,
          createdAt: now,
          nextReviewDate: now,
        );

        const service1 = FSRSService(targetRetention: 0.8);
        const service2 = FSRSService(targetRetention: 0.95);

        final due1 = service1.getDueCards([card]);
        final due2 = service2.getDueCards([card]);

        expect(due1.length + due2.length, greaterThan(0));
      });
    });
  });
}
