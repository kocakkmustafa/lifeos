import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart'
    show nutritionTargetsProvider;
import 'package:lifeos/features/today/data/models/plan_models.dart';

/// ─── Plan Providers ──────────────────────────────────────────────
/// Until a real user-authored plan is stored, these return EMPTY plans
/// rather than fabricated content. The consuming screens (workout, cardio,
/// stretch, diet, meds) render an honest empty/rest-day state when the lists
/// are empty, and the user's own logged entries are shown as usual.
///
/// The structure is preserved so a stored plan can populate these later.
/// Never seed fabricated exercises, foods, or supplements here — empty means
/// empty.

final workoutPlanProvider = Provider<WorkoutPlanToday>((ref) {
  return const WorkoutPlanToday(programName: '', exercises: []);
});

final cardioPlanProvider = Provider<CardioPlanToday>((ref) {
  return const CardioPlanToday(programName: '', sessions: []);
});

final stretchPlanProvider = Provider<StretchPlanToday>((ref) {
  return const StretchPlanToday(programName: '', moves: []);
});

/// No meal plan is stored; the target is the one the person set themselves
/// (0 = none set, and then none is shown).
final dietPlanProvider = Provider<DietPlanToday>((ref) {
  final own = ref.watch(nutritionTargetsProvider);
  return DietPlanToday(
    targetKcal: own.kcal ?? 0,
    targetProtein: own.proteinG ?? 0,
    targetCarbs: own.carbsG ?? 0,
    targetFat: own.fatG ?? 0,
    items: const [],
  );
});

final medPlanProvider = Provider<MedPlanToday>((ref) {
  return const MedPlanToday(items: []);
});
