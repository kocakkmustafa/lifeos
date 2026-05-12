import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/life_energy_service.dart';

void main() {
  const service = LifeEnergyService();

  group('LifeEnergyService — input validation', () {
    test('returns null with no inputs', () {
      expect(service.compute(const LifeEnergyInput()), isNull);
    });

    test('returns null with a single component', () {
      expect(
        service.compute(const LifeEnergyInput(sleepScore: 80)),
        isNull,
      );
    });

    test('returns null when components are out-of-range', () {
      final result = service.compute(const LifeEnergyInput(
        sleepScore: 150,
        moodScore: -5,
      ));
      expect(result, isNull);
    });

    test('produces a score with the minimum two components', () {
      final result = service.compute(const LifeEnergyInput(
        sleepScore: 80,
        moodScore: 70,
      ))!;
      expect(result.score, greaterThan(70));
      expect(result.score, lessThan(81));
    });
  });

  group('LifeEnergyService — math contract', () {
    test('all-100 inputs yield 100', () {
      final result = service.compute(const LifeEnergyInput(
        sleepScore: 100,
        activityScore: 100,
        moodScore: 100,
        recoveryScore: 100,
        nutritionScore: 100,
        financeScore: 100,
        focusScore: 100,
      ))!;
      expect(result.score, closeTo(100.0, 0.1));
      expect(result.band, LifeEnergyBand.peak);
    });

    test('all-zero inputs yield 0', () {
      final result = service.compute(const LifeEnergyInput(
        sleepScore: 0,
        recoveryScore: 0,
        moodScore: 0,
      ))!;
      expect(result.score, closeTo(0.0, 0.1));
      expect(result.band, LifeEnergyBand.drained);
    });

    test('weights re-normalise when components are missing', () {
      // Sleep=80, Recovery=80 alone should still average to ~80 because
      // their weights re-normalise to 1.0 between them.
      final result = service.compute(const LifeEnergyInput(
        sleepScore: 80,
        recoveryScore: 80,
      ))!;
      expect(result.score, closeTo(80.0, 0.5));
    });

    test('contributions sum to the final score', () {
      final result = service.compute(const LifeEnergyInput(
        sleepScore: 80,
        activityScore: 60,
        moodScore: 70,
        recoveryScore: 90,
      ))!;
      final sum =
          result.contributions.values.fold<double>(0, (a, b) => a + b);
      expect(sum, closeTo(result.score, 0.3));
    });
  });

  group('LifeEnergyService — band classification', () {
    test('drained band fires under 25', () {
      final r = service.compute(const LifeEnergyInput(
        sleepScore: 10,
        recoveryScore: 20,
      ))!;
      expect(r.band, LifeEnergyBand.drained);
    });

    test('steady band fires around mid-range', () {
      final r = service.compute(const LifeEnergyInput(
        sleepScore: 65,
        recoveryScore: 65,
      ))!;
      expect(r.band, LifeEnergyBand.steady);
    });

    test('charged band fires high', () {
      final r = service.compute(const LifeEnergyInput(
        sleepScore: 85,
        recoveryScore: 85,
      ))!;
      expect(r.band, LifeEnergyBand.charged);
    });

    test('peak band fires at the top', () {
      final r = service.compute(const LifeEnergyInput(
        sleepScore: 95,
        recoveryScore: 95,
      ))!;
      expect(r.band, LifeEnergyBand.peak);
    });
  });
}
