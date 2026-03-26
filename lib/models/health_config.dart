class HealthConfig {
  final int dailyCalories;
  final String macroTargets;
  final double waterTargetLiters;
  final double sleepTargetHours;
  final String workoutSplit;

  HealthConfig(
      {required this.dailyCalories,
      required this.macroTargets,
      required this.waterTargetLiters,
      required this.sleepTargetHours,
      required this.workoutSplit});

  factory HealthConfig.fromJson(Map<String, dynamic> json) => HealthConfig(
      dailyCalories: json['dailyCalories'],
      macroTargets: json['macroTargets'],
      waterTargetLiters: json['waterTargetLiters'],
      sleepTargetHours: json['sleepTargetHours'],
      workoutSplit: json['workoutSplit']);

  Map<String, dynamic> toJson() => {
        'dailyCalories': dailyCalories,
        'macroTargets': macroTargets,
        'waterTargetLiters': waterTargetLiters,
        'sleepTargetHours': sleepTargetHours,
        'workoutSplit': workoutSplit
      };

  HealthConfig copyWith(
          {int? dailyCalories,
          String? macroTargets,
          double? waterTargetLiters,
          double? sleepTargetHours,
          String? workoutSplit}) =>
      HealthConfig(
          dailyCalories: dailyCalories ?? this.dailyCalories,
          macroTargets: macroTargets ?? this.macroTargets,
          waterTargetLiters: waterTargetLiters ?? this.waterTargetLiters,
          sleepTargetHours: sleepTargetHours ?? this.sleepTargetHours,
          workoutSplit: workoutSplit ?? this.workoutSplit);
}
