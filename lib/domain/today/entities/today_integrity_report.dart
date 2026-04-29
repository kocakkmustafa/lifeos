class TodayIntegrityReport {
  final int totalConfigs;
  final int validConfigs;
  final int disabledConfigs;
  final List<String> issues;

  const TodayIntegrityReport({
    this.totalConfigs = 0,
    this.validConfigs = 0,
    this.disabledConfigs = 0,
    this.issues = const [],
  });

  bool get isClean => issues.isEmpty;
}
