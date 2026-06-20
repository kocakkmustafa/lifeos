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
//
// There is currently NO wired real aggregation from the fitness / sleep / HRV /
// nutrition repositories into the score engine. Returning a hardcoded
// HealthInputsDaily here would fabricate a readiness score on a fresh install,
// which is store-unsafe and dishonest. Until a real aggregation pipeline is
// wired, this returns null (no real data) so the engine — and the detail
// screen — branch to an honest empty state instead of computing from constants.
final healthInputsProvider =
    FutureProvider.family<HealthInputsDaily?, DateTime>((ref, date) async {
  // TODO: Aggregate real data from fitness / sleep / HRV / nutrition
  // repositories and the user profile, e.g.:
  //   final userProfile = ref.watch(userProfileProvider);
  //   final fitnessData = await ref.watch(fitnessRepositoryProvider).get(date);
  //   ...
  // Only return a HealthInputsDaily once it is built from REAL logged data.
  return null;
});

// 4. Main Score Provider
//
// Returns null when there is no real health data to compute from. The detail
// screen renders an honest empty state in that case rather than a fabricated
// score.
final healthScoreEngineProvider =
    FutureProvider.family<HealthScoreResult?, DateTime>((ref, date) async {
  final inputs = await ref.watch(healthInputsProvider(date).future);
  if (inputs == null) {
    return null;
  }

  final baselines = await ref.watch(healthBaselinesProvider.future);

  final engine = HealthScoreEngine();

  // Update baselines with today's data (Side effect - usually handled by specific event, but acceptable here for auto-update)
  // Warning: This might cause loop if not careful. Ideally, update happens on data save, not read.
  // We'll skip update here to avoid side-effects in a read provider.

  return engine.computeDailyScore(inputs: inputs, baselines: baselines);
});
