import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../domain/entities/onboarding_state.dart';

/// Notifier for onboarding flow.
class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(const OnboardingState());

  void nextStep() =>
      state = state.copyWith(currentStep: state.currentStep + 1);

  void prevStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void setName(String name) => state = state.copyWith(name: name);

  void setAge(int? age) => state = state.copyWith(age: age);

  void toggleArea(String area) {
    final areas = List<String>.from(state.focusAreas);
    if (areas.contains(area)) {
      areas.remove(area);
    } else if (areas.length < 3) {
      areas.add(area);
    }
    state = state.copyWith(focusAreas: areas);
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>(
  (ref) => OnboardingNotifier(),
);

/// Checks if onboarding is complete (any user exists).
final onboardingCompleteProvider = FutureProvider<bool>((ref) async {
  final db = ref.watch(databaseProvider);
  final users = await db.select(db.users).get();
  return users.any((u) => u.onboardingComplete);
});

/// Saves the user and marks onboarding complete.
Future<int> completeOnboarding(AppDatabase db, OnboardingState state) async {
  final userId = await db.into(db.users).insert(
        UsersCompanion.insert(
          name: state.name.isEmpty ? 'Kullanıcı' : state.name,
          age: Value(state.age),
          focusAreas: Value(state.focusAreas.join(',')),
          onboardingComplete: const Value(true),
          createdAt: DateTime.now().toUtc(),
        ),
      );
  return userId;
}
