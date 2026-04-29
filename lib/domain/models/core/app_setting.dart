class AppSetting {
  final int id;
  final String themeMode;
  final bool reduceMotion;
  final bool onboardingCompleted;

  const AppSetting({
    required this.id,
    required this.themeMode,
    required this.reduceMotion,
    required this.onboardingCompleted,
  });
}
