class DailyLog {
  final String date;
  final double waterIntake;
  final int caloriesConsumed;
  final int tasksCompleted;
  final double sleepDuration;
  final double stressIndex;

  DailyLog(
      {required this.date,
      required this.waterIntake,
      required this.caloriesConsumed,
      required this.tasksCompleted,
      required this.sleepDuration,
      required this.stressIndex});

  factory DailyLog.fromJson(Map<String, dynamic> json) => DailyLog(
      date: json['date'],
      waterIntake: json['waterIntake'],
      caloriesConsumed: json['caloriesConsumed'],
      tasksCompleted: json['tasksCompleted'],
      sleepDuration: json['sleepDuration'],
      stressIndex: json['stressIndex']);

  Map<String, dynamic> toJson() => {
        'date': date,
        'waterIntake': waterIntake,
        'caloriesConsumed': caloriesConsumed,
        'tasksCompleted': tasksCompleted,
        'sleepDuration': sleepDuration,
        'stressIndex': stressIndex
      };

  DailyLog copyWith(
          {String? date,
          double? waterIntake,
          int? caloriesConsumed,
          int? tasksCompleted,
          double? sleepDuration,
          double? stressIndex}) =>
      DailyLog(
          date: date ?? this.date,
          waterIntake: waterIntake ?? this.waterIntake,
          caloriesConsumed: caloriesConsumed ?? this.caloriesConsumed,
          tasksCompleted: tasksCompleted ?? this.tasksCompleted,
          sleepDuration: sleepDuration ?? this.sleepDuration,
          stressIndex: stressIndex ?? this.stressIndex);
}
