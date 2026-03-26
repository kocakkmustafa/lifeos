// ─── Program Plan Models ──────────────────────────────────────────

// ── Workout ──────────────────────────────────────────────────────
class PlanExercise {
  final String id;
  final String name;
  final int targetSets;
  final int targetReps;
  final double? targetWeight;
  final String? notes;

  const PlanExercise({
    required this.id,
    required this.name,
    required this.targetSets,
    required this.targetReps,
    this.targetWeight,
    this.notes,
  });

  int get totalSetSlots => targetSets;
}

class WorkoutPlanToday {
  final String programName;
  final List<PlanExercise> exercises;

  const WorkoutPlanToday({
    required this.programName,
    required this.exercises,
  });

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.totalSetSlots);
}

// ── Cardio ───────────────────────────────────────────────────────
class CardioSession {
  final String id;
  final String name;
  final int targetMinutes;
  final String? zone;
  final String? notes;

  const CardioSession({
    required this.id,
    required this.name,
    required this.targetMinutes,
    this.zone,
    this.notes,
  });
}

class CardioPlanToday {
  final String programName;
  final List<CardioSession> sessions;

  const CardioPlanToday({
    required this.programName,
    required this.sessions,
  });

  int get totalTargetMinutes =>
      sessions.fold(0, (sum, s) => sum + s.targetMinutes);
}

// ── Stretch / Mobility ──────────────────────────────────────────
class StretchMove {
  final String id;
  final String name;
  final int targetMinutes;
  final int? targetReps;
  final String? bodyArea;

  const StretchMove({
    required this.id,
    required this.name,
    required this.targetMinutes,
    this.targetReps,
    this.bodyArea,
  });
}

class StretchPlanToday {
  final String programName;
  final List<StretchMove> moves;

  const StretchPlanToday({
    required this.programName,
    required this.moves,
  });

  int get totalTargetMinutes =>
      moves.fold(0, (sum, m) => sum + m.targetMinutes);
}

// ── Diet ─────────────────────────────────────────────────────────
class DietPlanItem {
  final String id;
  final String mealName; // Breakfast, Lunch, Dinner, Snack
  final String foodName;
  final int kcal;
  final double? protein;
  final double? carbs;
  final double? fat;

  const DietPlanItem({
    required this.id,
    required this.mealName,
    required this.foodName,
    required this.kcal,
    this.protein,
    this.carbs,
    this.fat,
  });
}

class DietPlanToday {
  final int targetKcal;
  final int targetProtein;
  final int targetCarbs;
  final int targetFat;
  final List<DietPlanItem> items;

  const DietPlanToday({
    required this.targetKcal,
    this.targetProtein = 150,
    this.targetCarbs = 200,
    this.targetFat = 70,
    required this.items,
  });

  Map<String, List<DietPlanItem>> get groupedByMeal {
    final map = <String, List<DietPlanItem>>{};
    for (final item in items) {
      map.putIfAbsent(item.mealName, () => []).add(item);
    }
    return map;
  }

  List<String> get mealOrder => ['Breakfast', 'Lunch', 'Snack', 'Dinner'];
}

// ── Meds & Supplements ──────────────────────────────────────────
class MedPlanItem {
  final String id;
  final String name;
  final String category; // 'med' or 'supp'
  final List<String> scheduleTimes; // HH:mm
  final String? dosage;
  final String? notes;

  const MedPlanItem({
    required this.id,
    required this.name,
    required this.category,
    required this.scheduleTimes,
    this.dosage,
    this.notes,
  });

  int get totalDoses => scheduleTimes.length;
}

class MedPlanToday {
  final List<MedPlanItem> items;

  const MedPlanToday({required this.items});

  List<MedPlanItem> get medications =>
      items.where((i) => i.category == 'med').toList();
  List<MedPlanItem> get supplements =>
      items.where((i) => i.category == 'supp').toList();
  int get totalScheduledDoses => items.fold(0, (sum, i) => sum + i.totalDoses);
}

// ── Progress Helper ─────────────────────────────────────────────
class ProgramProgress {
  final int completed;
  final int total;

  const ProgramProgress({required this.completed, required this.total});

  double get fraction => total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;
  int get percent => (fraction * 100).toInt();
  bool get isComplete => total > 0 && completed >= total;
}
