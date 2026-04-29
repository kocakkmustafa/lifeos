import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/data/models/plan_models.dart';

/// ─── Mock Plan Providers ─────────────────────────────────────────
/// Structure supports pulling from stored user plans later.
/// For MVP these return day-of-week-based mocked plans.

final workoutPlanProvider = Provider<WorkoutPlanToday>((ref) {
  final dow = DateTime.now().weekday; // 1=Mon … 7=Sun
  switch (dow) {
    case 1: // Push day
      return const WorkoutPlanToday(
        programName: 'Push – Chest & Triceps',
        exercises: [
          PlanExercise(
              id: 'bp',
              name: 'Bench Press',
              targetSets: 4,
              targetReps: 8,
              targetWeight: 80),
          PlanExercise(
              id: 'idp',
              name: 'Incline DB Press',
              targetSets: 3,
              targetReps: 10,
              targetWeight: 28),
          PlanExercise(
              id: 'cf', name: 'Cable Flys', targetSets: 3, targetReps: 12),
          PlanExercise(
              id: 'td', name: 'Tricep Dips', targetSets: 3, targetReps: 12),
          PlanExercise(
              id: 'oh',
              name: 'OH Tricep Extension',
              targetSets: 3,
              targetReps: 15),
        ],
      );
    case 2: // Pull day
      return const WorkoutPlanToday(
        programName: 'Pull – Back & Biceps',
        exercises: [
          PlanExercise(
              id: 'dl',
              name: 'Deadlift',
              targetSets: 4,
              targetReps: 6,
              targetWeight: 120),
          PlanExercise(
              id: 'br',
              name: 'Barbell Row',
              targetSets: 4,
              targetReps: 8,
              targetWeight: 70),
          PlanExercise(
              id: 'lp', name: 'Lat Pulldown', targetSets: 3, targetReps: 10),
          PlanExercise(
              id: 'fc', name: 'Face Pulls', targetSets: 3, targetReps: 15),
          PlanExercise(
              id: 'bc', name: 'Barbell Curl', targetSets: 3, targetReps: 12),
        ],
      );
    case 3: // Legs
      return const WorkoutPlanToday(
        programName: 'Legs – Quad Focus',
        exercises: [
          PlanExercise(
              id: 'sq',
              name: 'Back Squat',
              targetSets: 4,
              targetReps: 8,
              targetWeight: 100),
          PlanExercise(
              id: 'lp2', name: 'Leg Press', targetSets: 3, targetReps: 12),
          PlanExercise(
              id: 'le', name: 'Leg Extension', targetSets: 3, targetReps: 15),
          PlanExercise(
              id: 'lc', name: 'Leg Curl', targetSets: 3, targetReps: 12),
          PlanExercise(
              id: 'cr', name: 'Calf Raise', targetSets: 4, targetReps: 15),
        ],
      );
    case 4: // Push B
      return const WorkoutPlanToday(
        programName: 'Push B – Shoulders',
        exercises: [
          PlanExercise(
              id: 'ohp',
              name: 'OHP',
              targetSets: 4,
              targetReps: 8,
              targetWeight: 50),
          PlanExercise(
              id: 'lr', name: 'Lateral Raise', targetSets: 4, targetReps: 15),
          PlanExercise(
              id: 'dbp',
              name: 'DB Bench Press',
              targetSets: 3,
              targetReps: 10,
              targetWeight: 30),
          PlanExercise(
              id: 'pu', name: 'Push-Ups', targetSets: 3, targetReps: 20),
        ],
      );
    case 5: // Pull B
      return const WorkoutPlanToday(
        programName: 'Pull B – Rows',
        exercises: [
          PlanExercise(
              id: 'pu2', name: 'Pull-Ups', targetSets: 4, targetReps: 8),
          PlanExercise(
              id: 'sr',
              name: 'Seated Cable Row',
              targetSets: 4,
              targetReps: 10),
          PlanExercise(
              id: 'dbr',
              name: 'DB Row',
              targetSets: 3,
              targetReps: 10,
              targetWeight: 30),
          PlanExercise(
              id: 'hc', name: 'Hammer Curl', targetSets: 3, targetReps: 12),
        ],
      );
    default: // Sat/Sun rest
      return const WorkoutPlanToday(
        programName: 'Rest Day',
        exercises: [],
      );
  }
});

final cardioPlanProvider = Provider<CardioPlanToday>((ref) {
  final dow = DateTime.now().weekday;
  if (dow == 6 || dow == 7) {
    return const CardioPlanToday(programName: 'Active Recovery', sessions: [
      CardioSession(
          id: 'walk', name: 'Light Walk', targetMinutes: 30, zone: 'Zone 1'),
    ]);
  }
  return const CardioPlanToday(programName: 'Zone 2 Endurance', sessions: [
    CardioSession(
        id: 'run', name: 'Easy Run', targetMinutes: 30, zone: 'Zone 2'),
    CardioSession(
        id: 'cd', name: 'Cool-down Walk', targetMinutes: 10, zone: 'Zone 1'),
  ]);
});

final stretchPlanProvider = Provider<StretchPlanToday>((ref) {
  return const StretchPlanToday(programName: 'Full-Body Mobility', moves: [
    StretchMove(
        id: 'ts',
        name: 'Thoracic Spine Rotation',
        targetMinutes: 3,
        bodyArea: 'Upper Back'),
    StretchMove(
        id: 'hs',
        name: 'Hip Flexor Stretch',
        targetMinutes: 3,
        bodyArea: 'Hips'),
    StretchMove(
        id: 'hw',
        name: 'Hamstring Walk-Out',
        targetMinutes: 2,
        bodyArea: 'Hamstrings'),
    StretchMove(
        id: 'ss',
        name: 'Shoulder Pass-Through',
        targetMinutes: 2,
        bodyArea: 'Shoulders'),
    StretchMove(
        id: 'wm',
        name: 'World\'s Greatest Stretch',
        targetMinutes: 3,
        bodyArea: 'Full Body'),
    StretchMove(
        id: 'ds',
        name: 'Deep Squat Hold',
        targetMinutes: 2,
        bodyArea: 'Hips/Ankles'),
  ]);
});

final dietPlanProvider = Provider<DietPlanToday>((ref) {
  return const DietPlanToday(targetKcal: 2200, items: [
    DietPlanItem(
        id: 'b1',
        mealName: 'Breakfast',
        foodName: 'Oatmeal + Berries',
        kcal: 320,
        protein: 12,
        carbs: 55,
        fat: 6),
    DietPlanItem(
        id: 'b2',
        mealName: 'Breakfast',
        foodName: 'Scrambled Eggs (2)',
        kcal: 180,
        protein: 14,
        carbs: 2,
        fat: 12),
    DietPlanItem(
        id: 'l1',
        mealName: 'Lunch',
        foodName: 'Chicken Breast',
        kcal: 280,
        protein: 42,
        carbs: 0,
        fat: 6),
    DietPlanItem(
        id: 'l2',
        mealName: 'Lunch',
        foodName: 'Brown Rice',
        kcal: 215,
        protein: 5,
        carbs: 45,
        fat: 2),
    DietPlanItem(
        id: 'l3',
        mealName: 'Lunch',
        foodName: 'Steamed Broccoli',
        kcal: 55,
        protein: 4,
        carbs: 11,
        fat: 0),
    DietPlanItem(
        id: 's1',
        mealName: 'Snack',
        foodName: 'Greek Yogurt',
        kcal: 130,
        protein: 15,
        carbs: 10,
        fat: 4),
    DietPlanItem(
        id: 's2',
        mealName: 'Snack',
        foodName: 'Almonds (30g)',
        kcal: 170,
        protein: 6,
        carbs: 6,
        fat: 15),
    DietPlanItem(
        id: 'd1',
        mealName: 'Dinner',
        foodName: 'Grilled Salmon',
        kcal: 360,
        protein: 34,
        carbs: 0,
        fat: 22),
    DietPlanItem(
        id: 'd2',
        mealName: 'Dinner',
        foodName: 'Sweet Potato',
        kcal: 180,
        protein: 4,
        carbs: 41,
        fat: 0),
    DietPlanItem(
        id: 'd3',
        mealName: 'Dinner',
        foodName: 'Mixed Salad',
        kcal: 80,
        protein: 3,
        carbs: 10,
        fat: 4),
  ]);
});

final medPlanProvider = Provider<MedPlanToday>((ref) {
  return const MedPlanToday(items: [
    MedPlanItem(
        id: 'vit_d',
        name: 'Vitamin D3',
        category: 'supp',
        scheduleTimes: ['08:00'],
        dosage: '5000 IU'),
    MedPlanItem(
        id: 'omega',
        name: 'Omega-3',
        category: 'supp',
        scheduleTimes: ['08:00'],
        dosage: '2g EPA/DHA'),
    MedPlanItem(
        id: 'multi',
        name: 'Multivitamin',
        category: 'supp',
        scheduleTimes: ['08:00']),
    MedPlanItem(
        id: 'mg',
        name: 'Magnesium Glycinate',
        category: 'supp',
        scheduleTimes: ['21:00'],
        dosage: '400mg'),
    MedPlanItem(
        id: 'zinc',
        name: 'Zinc',
        category: 'supp',
        scheduleTimes: ['21:00'],
        dosage: '30mg'),
    MedPlanItem(
        id: 'ash',
        name: 'Ashwagandha',
        category: 'supp',
        scheduleTimes: ['21:00'],
        dosage: '600mg'),
    MedPlanItem(
        id: 'creatine',
        name: 'Creatine',
        category: 'supp',
        scheduleTimes: ['12:00'],
        dosage: '5g'),
  ]);
});
