/// Tracks onboarding progress.
class OnboardingState {
  const OnboardingState({
    this.currentStep = 0,
    this.name = '',
    this.age,
    this.focusAreas = const [],
  });

  final int currentStep;
  final String name;
  final int? age;
  final List<String> focusAreas;

  static const totalSteps = 5;

  static const availableAreas = [
    'Sağlık',
    'Finans',
    'Alışkanlıklar',
    'Kariyer',
    'İlişkiler',
    'Eğitim',
    'Fitness',
    'Zihinsel Sağlık',
  ];

  OnboardingState copyWith({
    int? currentStep,
    String? name,
    int? age,
    List<String>? focusAreas,
  }) =>
      OnboardingState(
        currentStep: currentStep ?? this.currentStep,
        name: name ?? this.name,
        age: age ?? this.age,
        focusAreas: focusAreas ?? this.focusAreas,
      );
}
