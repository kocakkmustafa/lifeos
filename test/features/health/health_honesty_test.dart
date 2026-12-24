// Honesty regression tests for the FAZ 1.1 de-mock fix.
//
// Locks in that health_providers_v2.dart no longer fabricates biometrics
// (restingHR/HRV/weekLoad) when the user has no real logged data:
//   - systemStrainProvider returns null without real HRV + resting-HR.
//   - overtrainingRiskProvider passes null biometrics through (the service
//     null-guards each signal) instead of synthesizing fake values.
// A third test proves the fix didn't just hardcode null: with real biometric
// readings present, systemStrainProvider computes an actual score.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

/// Minimal in-memory [HealthRepositoryV2] fake for provider-level honesty
/// tests. No fake existed in test/ for this repository, so this is a fresh
/// one scoped to this file. Every read defaults to empty/null — an override
/// with no [biometrics] seeded represents "user has logged nothing real".
/// [biometrics] can be seeded per metric key (e.g. 'hrv_rmssd', 'resting_hr')
/// to simulate real readings.
class _FakeHealthRepositoryV2 implements HealthRepositoryV2 {
  _FakeHealthRepositoryV2({this.biometrics = const {}});

  final Map<String, List<BiometricReading>> biometrics;

  @override
  Future<List<BiometricReading>> getBiometrics(
    String metricKey,
    DateTime from,
    DateTime to,
  ) async {
    return biometrics[metricKey] ?? const [];
  }

  @override
  Future<void> saveBiometric(BiometricReading reading) async {}

  @override
  Future<List<WorkoutRecord>> getWorkouts(DateTime from, DateTime to) async =>
      const [];
  @override
  Future<void> saveWorkout(WorkoutRecord record) async {}
  @override
  Future<void> deleteWorkout(String id) async {}

  @override
  Future<List<CardioRecord>> getCardioSessions(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveCardioSession(CardioRecord record) async {}

  @override
  Future<List<NutritionRecord>> getNutritionRecords(DateTime date) async =>
      const [];
  @override
  Future<List<NutritionRecord>> getNutritionRange(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveNutritionRecord(NutritionRecord record) async {}
  @override
  Future<void> deleteNutritionRecord(String id) async {}

  @override
  Future<List<BloodTestRecord>> getBloodTests() async => const [];
  @override
  Future<void> saveBloodTest(BloodTestRecord record) async {}
  @override
  Future<void> deleteBloodTest(String id) async {}

  @override
  Future<List<MedicalDocument>> getMedicalDocuments() async => const [];
  @override
  Future<void> saveMedicalDocument(MedicalDocument doc) async {}
  @override
  Future<void> deleteMedicalDocument(String id) async {}

  @override
  Future<List<MedicationRecord>> getMedications() async => const [];
  @override
  Future<void> saveMedication(MedicationRecord record) async {}
  @override
  Future<void> deleteMedication(String id) async {}

  @override
  Future<RoutineCompletionRecord?> getRoutineCompletion(DateTime date) async =>
      null;
  @override
  Future<List<RoutineCompletionRecord>> getRoutineRange(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveRoutineCompletion(RoutineCompletionRecord record) async {}

  @override
  Future<List<BodyMeasurementRecord>> getBodyMeasurements(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveBodyMeasurement(BodyMeasurementRecord record) async {}

  @override
  Future<List<MoodRecord>> getMoodRecords(DateTime from, DateTime to) async =>
      const [];
  @override
  Future<void> saveMoodRecord(MoodRecord record) async {}

  @override
  Future<List<DailyHealthSnapshot>> getHealthSnapshots(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<void> saveHealthSnapshot(DailyHealthSnapshot snapshot) async {}
}

void main() {
  group('Health honesty regression (FAZ 1.1 de-mock)', () {
    test('systemStrainProvider returns null with no biometric data', () async {
      final container = ProviderContainer(
        overrides: [
          healthRepoV2Provider.overrideWithValue(_FakeHealthRepositoryV2()),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(systemStrainProvider.future);

      expect(result, isNull);
    });

    test('overtrainingRiskProvider fabricates nothing with no data', () async {
      final container = ProviderContainer(
        overrides: [
          healthRepoV2Provider.overrideWithValue(_FakeHealthRepositoryV2()),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(overtrainingRiskProvider.future);

      // No workouts/cardio/HRV/RHR/sleep logged → every risk signal in
      // TrainingAnalyticsService.assessOvertrainingRisk is input-gated, so
      // none can fire. A fabricated result would show a non-zero score, a
      // non-"Low" level, or synthesized signal strings.
      expect(result.riskScore, 0);
      expect(result.level, 'Low');
      expect(result.signals, isEmpty);
    });

    test('systemStrainProvider computes from real data when present', () async {
      final now = DateTime.now();
      // systemStrainProvider also reads evidenceBasedHealthScoreProvider
      // (for the stress subscore), which opportunistically reads
      // currentWeeklySummaryProvider -> appDatabaseProvider. The production
      // appDatabaseProvider opens a SQLCipher file via path_provider, which
      // needs platform-channel bindings this plain ProviderContainer test
      // doesn't have. Swap in the repo's established in-memory test database
      // (same AppDatabase.forTesting(NativeDatabase.memory()) pattern used by
      // test/features/health/routine_health_sync_integration_test.dart) so
      // that lookup resolves cleanly instead of erroring.
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          healthRepoV2Provider.overrideWithValue(
            _FakeHealthRepositoryV2(
              biometrics: {
                'hrv_rmssd': [
                  BiometricReading(
                    timestamp: now.subtract(const Duration(days: 2)),
                    metricKey: 'hrv_rmssd',
                    value: 58,
                    unit: 'ms',
                  ),
                  BiometricReading(
                    timestamp: now.subtract(const Duration(days: 1)),
                    metricKey: 'hrv_rmssd',
                    value: 60,
                    unit: 'ms',
                  ),
                ],
                'resting_hr': [
                  BiometricReading(
                    timestamp: now.subtract(const Duration(days: 2)),
                    metricKey: 'resting_hr',
                    value: 58,
                    unit: 'bpm',
                  ),
                  BiometricReading(
                    timestamp: now.subtract(const Duration(days: 1)),
                    metricKey: 'resting_hr',
                    value: 60,
                    unit: 'bpm',
                  ),
                ],
              },
            ),
          ),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(systemStrainProvider.future);

      // Real HRV + resting-HR readings present → the fix must compute an
      // honest score, not just hardcode null for every input.
      expect(result, isNotNull);
      expect(result!.finalScore, greaterThanOrEqualTo(0));
    });
  });
}
