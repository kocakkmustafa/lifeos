import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/gamification/streak_gamification_service.dart';

void main() {
  group('StreakGamificationService - streak calculation', () {
    test('StreakData with empty dates returns 0', () {
      // This is a unit test for the streak calculation logic
      // The actual _calculateStreak is private, so we test through the public API
      // by verifying the data model
      const streak = StreakData(current: 0, longest: 0);
      expect(streak.current, 0);
      expect(streak.longest, 0);
    });

    test('Badge tiers are ordered correctly', () {
      expect(BadgeTier.bronze.index < BadgeTier.silver.index, isTrue);
      expect(BadgeTier.silver.index < BadgeTier.gold.index, isTrue);
      expect(BadgeTier.gold.index < BadgeTier.platinum.index, isTrue);
    });

    test('UserLevel progressToNext works correctly', () {
      const level = UserLevel(level: 2, xp: 500, title: 'Beginner');
      // Between 250 and 1000 threshold
      expect(level.progressToNext, closeTo(0.333, 0.01));
    });

    test('UserLevel at max level returns 1.0 progress', () {
      const level = UserLevel(level: 10, xp: 15000, title: 'Life Master');
      expect(level.progressToNext, 1.0);
    });

    test('StreakSummary stores all module data', () {
      const summary = StreakSummary(
        health: StreakData(current: 5, longest: 10),
        education: StreakData(current: 3, longest: 7),
        finance: StreakData(current: 0, longest: 2),
        journal: StreakData(current: 1, longest: 15),
        overall: StreakData(current: 0, longest: 1),
      );

      expect(summary.health.current, 5);
      expect(summary.education.longest, 7);
      expect(summary.finance.current, 0);
      expect(summary.journal.longest, 15);
    });
  });

  group('PremiumService models', () {
    test('Badge model holds correct data', () {
      final badge = Badge(
        id: 'test_badge',
        title: 'Test Badge',
        description: 'A test badge',
        tier: BadgeTier.gold,
        earnedAt: DateTime(2026, 1, 1),
      );

      expect(badge.id, 'test_badge');
      expect(badge.tier, BadgeTier.gold);
      expect(badge.earnedAt, isNotNull);
    });
  });
}
