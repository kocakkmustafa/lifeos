import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/models/identity_models.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/storage/hive_service.dart';

final identityProvider = NotifierProvider<IdentityProvider, UserIdentity>(() {
  return IdentityProvider();
});

class IdentityProvider extends Notifier<UserIdentity> {
  @override
  UserIdentity build() {
    try {
      final data = HiveService.readUserIdentity();
      if (data != null) {
        return UserIdentity.fromMap(data);
      }
    } catch (_) {
      // Hive not yet initialized
    }
    return _defaultIdentity();
  }

  UserIdentity _defaultIdentity() {
    return UserIdentity(
      biometrics: Biometrics(
        age: 25,
        gender: 'Male',
        height: 175,
        weight: 75,
      ),
      health: HealthProfile(),
      fitness: FitnessRoutine(
        activityLevel: ActivityLevel.lightlyActive,
        workoutsPerWeek: 3,
        workoutDays: [1, 3, 5],
        goalType: GoalType.lose,
      ),
      sleep: SleepProfile(
        targetSleepHours: 8.0,
        typicalBedtime: '23:00',
        typicalWakeTime: '07:00',
      ),
      calculatedTargets: NutritionTargets(
        dailyCalories: 2000,
        proteinGrams: 150,
        carbGrams: 200,
        fatGrams: 65,
      ),
    );
  }

  void setBiometrics(
      {int? age, String? gender, double? height, double? weight}) {
    final newBio = state.biometrics.copyWith(
      age: age,
      gender: gender,
      height: height,
      weight: weight,
    );
    state = state.copyWith(biometrics: newBio);
    _recalculateTargets();
  }

  void updateHealth(
      {List<String>? conds,
      List<String>? meds,
      List<String>? supps,
      List<String>? alls}) {
    final newHealth = state.health.copyWith(
      conditions: conds,
      medications: meds,
      supplements: supps,
      allergies: alls,
    );
    state = state.copyWith(health: newHealth);
  }

  void setFitness(
      {ActivityLevel? level, int? workouts, List<int>? days, GoalType? goal}) {
    final newFitness = state.fitness.copyWith(
      activityLevel: level,
      workoutsPerWeek: workouts,
      workoutDays: days,
      goalType: goal,
    );
    state = state.copyWith(fitness: newFitness);
    _recalculateTargets();
  }

  void setSleep({double? target, String? bed, String? wake}) {
    final newSleep = state.sleep.copyWith(
      targetSleepHours: target,
      typicalBedtime: bed,
      typicalWakeTime: wake,
    );
    state = state.copyWith(sleep: newSleep);
  }

  // Internal helper to update calculated targets based on current state
  void _recalculateTargets() {
    final bmr = state.biometrics.calculateBMR();
    final tdee = bmr * state.fitness.activityFactor;

    int dailyCalories;
    switch (state.fitness.goalType) {
      case GoalType.lose:
        dailyCalories = (tdee - 500).round();
        break;
      case GoalType.gain:
        dailyCalories = (tdee + 300).round();
        break;
      default:
        dailyCalories = tdee.round();
    }

    int proteinRatio = state.fitness.goalType == GoalType.gain ? 30 : 40;
    int fatRatio = 25;
    int carbRatio = 100 - proteinRatio - fatRatio;

    final newTargets = NutritionTargets(
      dailyCalories: dailyCalories,
      proteinGrams: (dailyCalories * (proteinRatio / 100) / 4).round(),
      carbGrams: (dailyCalories * (carbRatio / 100) / 4).round(),
      fatGrams: (dailyCalories * (fatRatio / 100) / 9).round(),
    );

    state = state.copyWith(calculatedTargets: newTargets);
  }

  Future<void> saveIdentity() async {
    await HealthValueConsent.require();
    // Ensure targets are fresh
    _recalculateTargets();
    await HiveService.saveUserIdentity(state.toMap());
    // Mark wizard as complete so the router redirect doesn't bounce the
    // user back to /onboarding on next launch.
    await HiveService.writeOnboardingCompleted(true);
  }

  // AI Update
  void updateFromAI(Map<String, dynamic> data) {
    int? age = data.containsKey('age') ? (data['age'] as int) : null;
    double? weight =
        data.containsKey('weight') ? (data['weight'] as num).toDouble() : null;
    double? height =
        data.containsKey('height') ? (data['height'] as num).toDouble() : null;

    if (age != null || weight != null || height != null) {
      setBiometrics(age: age, weight: weight, height: height);
    }
  }
}
