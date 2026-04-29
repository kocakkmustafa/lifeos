import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:lifeos/features/today/domain/repositories/daily_repository.dart';
import 'package:lifeos/features/today/domain/logic/stress_calculator.dart';
import 'package:lifeos/features/today/domain/logic/alignment_calculator.dart';

class DailySummaryNotifier extends AsyncNotifier<DailySummary> {
  late final DailyRepository _repository;

  @override
  FutureOr<DailySummary> build() async {
    _repository = ref.read(dailyRepositoryProvider);

    final now = DateTime.now();
    DailySummary summary = await _repository.getDailySummary(now);

    // Seeding Logic: If data seems "empty" (default), seed with V2 Mock Data for demo.
    // Seeding Logic: If data seems "empty" (default), seed with V2 Mock Data for demo.
    // Use effective value to check for 0
    if (summary.health.fitnessProgramName == 'Rest Day' &&
        summary.health.caloriesConsumed.effective(0) == 0) {
      summary = _getMockData(now);
      await _repository.saveDailySummary(summary);
    }

    return summary;
  }

  Future<void> _saveLocal(DailySummary summary) async {
    state = AsyncData(summary); // Optimistic update
    await _repository.saveDailySummary(summary);
  }

  // --- ACTIONS ---

  Future<void> updateWater(int amountToAdd) async {
    final current = state.value!;
    final currentVal = current.health.waterIntakeMl.effective(0);
    final newVal = currentVal + amountToAdd;

    // 1. Log Event (Remote)
    await _repository.logEvent(
      date: current.date,
      module: LifeOSModule.health,
      entity: LifeOSEntity.water,
      action: LifeOSAction.update,
      payload: {'value': newVal},
      source: LifeOSSource.manual,
    );

    // 2. Optimistic Update (Local)
    final newHealth = current.health.copyWith(
        waterIntakeMl: current.health.waterIntakeMl.copyWith(manual: newVal));
    await _saveLocal(_calculateMetrics(current.copyWith(health: newHealth)));
  }

  Future<void> toggleMed(String medName) async {
    final current = state.value!;
    final newMeds = current.health.meds.map((m) {
      if (m.name == medName) {
        return m.copyWith(
            isTaken: !m.isTaken, takenAt: !m.isTaken ? DateTime.now() : null);
      }
      return m;
    }).toList();

    // 1. Log Event
    // We send the full list for simplicity in this phase
    await _repository.logEvent(
      date: current.date,
      module: LifeOSModule.health,
      entity: LifeOSEntity.meds,
      action: LifeOSAction.update,
      payload: {'value': newMeds.map((m) => m.toJson()).toList()},
      source: LifeOSSource.manual,
    );

    // 2. Local Update
    final newHealth = current.health.copyWith(meds: newMeds);
    await _saveLocal(_calculateMetrics(current.copyWith(health: newHealth)));
  }

  Future<void> snoozeMed(String medName) async {
    // No-op
  }

  Future<void> updateSleep(double duration, int quality) async {
    final current = state.value!;

    // 1. Log Events (Granular)
    await _repository.logEvent(
      date: current.date,
      module: LifeOSModule.health,
      entity: LifeOSEntity.sleepDuration,
      action: LifeOSAction.update,
      payload: {'value': duration},
      source: LifeOSSource.manual,
    );
    // Only log quality if changed? For now log both.
    await _repository.logEvent(
      date: current.date,
      module: LifeOSModule.health,
      entity: LifeOSEntity.sleepQuality,
      action: LifeOSAction.update,
      payload: {'value': quality},
      source: LifeOSSource.manual,
    );

    // 2. Local Update
    final newHealth = current.health.copyWith(
        sleepDuration: current.health.sleepDuration.copyWith(manual: duration),
        sleepQualityScore: quality,
        sleepTargetMet: duration >= 7.0);
    await _saveLocal(_calculateMetrics(current.copyWith(health: newHealth)));
  }

  Future<void> toggleExercise(String exerciseName) async {
    final current = state.value!;
    final newExercises = current.health.exercises.map((e) {
      if (e.name == exerciseName) {
        return e.copyWith(isCompleted: !e.isCompleted);
      }
      return e;
    }).toList();

    final completedCount = newExercises.where((e) => e.isCompleted).length;
    final progress =
        newExercises.isEmpty ? 0.0 : completedCount / newExercises.length;
    final isCompleted = progress == 1.0;

    // 1. Log Event
    await _repository.logEvent(
      date: current.date,
      module: LifeOSModule.health,
      entity: LifeOSEntity.workout,
      action: LifeOSAction.update,
      payload: {
        'value': {
          'exercises': newExercises.map((e) => e.toJson()).toList(),
          'progress': progress,
          'completed': isCompleted,
          'programName': current.health.fitnessProgramName,
          'duration': current.health.workoutDurationMinutes,
          'calories': current.health.caloriesBurned,
        }
      },
      source: LifeOSSource.manual,
    );

    // 2. Local Update
    final newHealth = current.health.copyWith(
      exercises: newExercises,
      fitnessProgress: progress,
      isFitnessCompleted: isCompleted,
    );
    await _saveLocal(_calculateMetrics(current.copyWith(health: newHealth)));
  }

  Future<void> updateCardio(int minutes) async {
    final current = state.value!;
    final isCompleted = minutes >= current.health.cardioTargetMinutes;

    // 1. Log Event
    await _repository.logEvent(
      date: current.date,
      module: LifeOSModule.health,
      entity: LifeOSEntity.cardio,
      action: LifeOSAction.update,
      payload: {
        'value': {
          'duration': minutes,
          'completed': isCompleted,
          'programName': current.health.cardioProgramName,
          'target': current.health.cardioTargetMinutes,
        }
      },
      source: LifeOSSource.manual,
    );

    // 2. Local Update
    final newHealth = current.health.copyWith(
      cardioDurationMinutes: minutes,
      isCardioCompleted: isCompleted,
    );
    await _saveLocal(_calculateMetrics(current.copyWith(health: newHealth)));
  }

  Future<void> toggleMeal(String mealName) async {
    final current = state.value!;
    final newMeals = current.health.meals.map((m) {
      if (m.name == mealName) return m.copyWith(isCompleted: !m.isCompleted);
      return m;
    }).toList();

    int newCalories = 0;
    for (var meal in newMeals) {
      if (meal.isCompleted) newCalories += meal.calories;
    }

    // 1. Log Event (Meal Status)
    // Note: schema allows per-meal logging but we log full diet state for safety in this phase
    await _repository.logEvent(
      date: current.date,
      module: LifeOSModule.health,
      entity: LifeOSEntity.meal,
      action: LifeOSAction.update,
      payload: {
        'value': {'meals': newMeals.map((m) => m.toJson()).toList()},
        'mealKey': mealName // schema check
      },
      source: LifeOSSource.manual,
    );

    // 2. Log Event (Calories) - Explicitly update calories
    await _repository.logEvent(
      date: current.date,
      module: LifeOSModule.health,
      entity: LifeOSEntity.calories, // new entity
      action: LifeOSAction.update,
      payload: {'value': newCalories},
      source: LifeOSSource.manual, // or 'auto' if considered derived
    );

    // 3. Local Update
    final newHealth = current.health.copyWith(
      meals: newMeals,
      caloriesConsumed:
          current.health.caloriesConsumed.copyWith(manual: newCalories),
      dietProgress: newCalories / current.health.caloriesGoal,
    );
    await _saveLocal(_calculateMetrics(current.copyWith(health: newHealth)));
  }

  // --- Consolidated Metrics Calculation (V3) ---
  DailySummary _calculateMetrics(DailySummary summary) {
    // 1. Calculate Stress
    final stress = StressCalculator.calculate(summary.health);
    final healthWithStress = summary.health.copyWith(stress: stress);

    // 2. Calculate Alignment (needs updated health)
    final summaryForAlignment = summary.copyWith(health: healthWithStress);
    final lifeWithAlignment =
        AlignmentCalculator.calculate(summaryForAlignment);

    return summaryForAlignment.copyWith(life: lifeWithAlignment);
  }

  DailySummary _getMockData(DateTime now) {
    final initialHealth = DailyHealthData(
      fitnessProgramName: "Push Day – Chest",
      fitnessProgress: 0.0,
      isFitnessCompleted: false,
      workoutDurationMinutes: 45,
      caloriesBurned: 350,
      exercises: [
        const WorkoutExercise(name: "Bench Press", setsReps: "4x8"),
        const WorkoutExercise(name: "Incline DB Press", setsReps: "3x10"),
        const WorkoutExercise(name: "Cable Flys", setsReps: "3x12"),
      ],
      cardioProgramName: "Zone 2 Jog",
      cardioTargetMinutes: 30,
      cardioDurationMinutes: 0,
      isCardioCompleted: false,
      caloriesConsumed: const TrackedValue(manual: 1450),
      caloriesGoal: 2200,
      waterIntakeMl: const TrackedValue(manual: 1250),
      waterGoalMl: 3000,
      nextMeal: "Dinner",
      dietProgress: 1450 / 2200,
      meals: [
        const DailyMeal(
            name: "Breakfast",
            calories: 450,
            isCompleted: true,
            foods: ["Oatmeal", "Eggs", "Coffee"]),
        const DailyMeal(
            name: "Lunch",
            calories: 650,
            isCompleted: true,
            foods: ["Chicken Breast", "Rice", "Broccoli"]),
        const DailyMeal(
            name: "Snack",
            calories: 200,
            isCompleted: false,
            foods: ["Greek Yogurt", "Almonds"]),
        const DailyMeal(
            name: "Dinner",
            calories: 900,
            isCompleted: false,
            foods: ["Salmon", "Sweet Potato", "Salad"]),
      ],
      sleepDuration: const TrackedValue(manual: 7.2),
      sleepQualityScore: 85,
      sleepEfficiency: const TrackedValue(manual: 0.92),
      sleepStages: {"REM": 1.5, "Deep": 1.8, "Light": 3.9},
      sleepTargetMet: true,
      stress: const ComputedStress(
          score: 0, label: "Calculating...", breakdown: []),
      meds: [
        DailyMed(
            name: "Morning Multi",
            time: "08:00",
            isTaken: true,
            takenAt: DateTime(now.year, now.month, now.day, 8, 05)),
        DailyMed(
            name: "Omega-3",
            time: "08:00",
            isTaken: true,
            takenAt: DateTime(now.year, now.month, now.day, 8, 05)),
        const DailyMed(name: "Magnesium", time: "21:00", isTaken: false),
        const DailyMed(name: "Zinc", time: "21:00", isTaken: false),
        const DailyMed(name: "Ashwagandha", time: "21:00", isTaken: false),
      ],
    );

    // Initial Calculation
    final summary = DailySummary(
      date: now,
      health: initialHealth, // Calc handled below
      education: const DailyEducationData(
        focusedMinutes: 210,
        goalMinutes: 300,
        activeTasks: [
          DailyTask(
              title: "Probability HW", progress: 0.80, isCompleted: false),
          DailyTask(
              title: "Electronics Lab", progress: 0.45, isCompleted: false),
          DailyTask(
              title: "LifeOS Refactor", progress: 0.20, isCompleted: false),
        ],
        completedTasks: [
          DailyTask(title: "Morning Review", progress: 1.0, isCompleted: true),
        ],
      ),
      finance: const DailyFinanceData(
        todayNetChange: 1250,
        todayIncome: 1500,
        todayExpense: 250,
        todaySavings: 1250,
        intradayTrend: [145000, 145200, 145100, 145500, 146250],
      ),
      life: const DailyLifeData(
        alignmentScore: 0,
        aiComment: "",
      ),
    );

    return _calculateMetrics(summary);
  }
}

final dailySummaryProvider =
    AsyncNotifierProvider<DailySummaryNotifier, DailySummary>(
        DailySummaryNotifier.new);
