import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_score_models.dart';
import 'package:lifeos/features/health/logic/health_score_engine.dart';
import 'package:lifeos/features/health/repositories/baselines_repository.dart';
// To fetch daily data for inputs
// We also need access to user profile for age/weight etc.

// 1. Repository Provider
final baselinesRepositoryProvider = Provider((ref) => BaselinesRepository());

// 2. Baselines Provider (Future)
final healthBaselinesProvider = FutureProvider<Baselines30d>((ref) async {
  final repo = ref.watch(baselinesRepositoryProvider);
  return repo.getBaselines();
});

// 3. Inputs Provider (Aggregates data from other sources)
final healthInputsProvider =
    FutureProvider.family<HealthInputsDaily, DateTime>((ref, date) async {
  // This is where we aggregate everything.
  // Ideally, we'd fetch from specific repositories (Fitness, Nutrition, etc.)
  // For now, we reuse the existing HealthRepository to get raw data and map it.

  // Note: This requires refactoring HealthRepository to expose raw data or user profile.
  // We will assume some mock data or fetch from existing providers for now.

  // Mock Implementation for MVP, replacing with real fetch:

  /* 
  final userProfile = ref.watch(userProfileProvider);
  final fitnessData = await ref.watch(fitnessRepositoryProvider).get(date);
  ...
  */

  // Using a simplified mock for the prototype to ensure engine runs.
  // In real app, this waits for all sub-providers.

  return HealthInputsDaily(
    date: date,
    ageYears: 32,
    sexAtBirth: 1, // Male
    heightCm: 180,
    weightKg: 78,
    steps: 8500,
    activeMinutesModerate: 45,
    activeMinutesVigorous: 20,
    strengthTrainingDone: true,
    totalSleepMinutes: 460, // 7h 40m
    timeInBedMinutes: 500,
    rmssdProvided: 45, // ms
    restingHeartRate: 58,
    pss10Total: 12,
    caloriesTarget: 2200,
    caloriesConsumed: 2150,
    proteinTargetG: 180,
    proteinConsumedG: 175,
    carbTargetG: 200,
    carbConsumedG: 190,
    fatTargetG: 70,
    fatConsumedG: 65,
  );
});

// 4. Main Score Provider
final healthScoreEngineProvider =
    FutureProvider.family<HealthScoreResult, DateTime>((ref, date) async {
  final inputs = await ref.watch(healthInputsProvider(date).future);
  final baselines = await ref.watch(healthBaselinesProvider.future);

  final engine = HealthScoreEngine();

  // Update baselines with today's data (Side effect - usually handled by specific event, but acceptable here for auto-update)
  // Warning: This might cause loop if not careful. Ideally, update happens on data save, not read.
  // We'll skip update here to avoid side-effects in a read provider.

  return engine.computeDailyScore(inputs: inputs, baselines: baselines);
});
