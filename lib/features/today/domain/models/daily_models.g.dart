// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailySummaryAdapter extends TypeAdapter<DailySummary> {
  @override
  final int typeId = 68;

  @override
  DailySummary read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailySummary(
      health: fields[0] as DailyHealthData,
      education: fields[1] as DailyEducationData,
      finance: fields[2] as DailyFinanceData,
      life: fields[3] as DailyLifeData,
      date: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DailySummary obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.health)
      ..writeByte(1)
      ..write(obj.education)
      ..writeByte(2)
      ..write(obj.finance)
      ..writeByte(3)
      ..write(obj.life)
      ..writeByte(4)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailySummaryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TrackedValueAdapter extends TypeAdapter<TrackedValue> {
  @override
  final int typeId = 69;

  @override
  TrackedValue read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TrackedValue(
      manual: fields[0] as dynamic,
      auto: fields[1] as dynamic,
      ai: fields[2] as dynamic,
    );
  }

  @override
  void write(BinaryWriter writer, TrackedValue obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.manual)
      ..writeByte(1)
      ..write(obj.auto)
      ..writeByte(2)
      ..write(obj.ai);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackedValueAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ComputedStressAdapter extends TypeAdapter<ComputedStress> {
  @override
  final int typeId = 70;

  @override
  ComputedStress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ComputedStress(
      score: fields[0] as int,
      label: fields[1] as String,
      breakdown: (fields[2] as List).cast<StressFactor>(),
      confidence: fields[3] as double,
    );
  }

  @override
  void write(BinaryWriter writer, ComputedStress obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.score)
      ..writeByte(1)
      ..write(obj.label)
      ..writeByte(2)
      ..write(obj.breakdown)
      ..writeByte(3)
      ..write(obj.confidence);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComputedStressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class StressFactorAdapter extends TypeAdapter<StressFactor> {
  @override
  final int typeId = 71;

  @override
  StressFactor read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StressFactor(
      name: fields[0] as String,
      impact: fields[1] as double,
      status: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, StressFactor obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.impact)
      ..writeByte(2)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StressFactorAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DailyHealthDataAdapter extends TypeAdapter<DailyHealthData> {
  @override
  final int typeId = 60;

  @override
  DailyHealthData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyHealthData(
      fitnessProgramName: fields[0] as String,
      fitnessProgress: fields[1] as double,
      isFitnessCompleted: fields[2] as bool,
      workoutDurationMinutes: fields[3] as int,
      caloriesBurned: fields[4] as int,
      exercises: (fields[5] as List).cast<WorkoutExercise>(),
      cardioProgramName: fields[6] as String,
      cardioDurationMinutes: fields[7] as int,
      cardioTargetMinutes: fields[8] as int,
      isCardioCompleted: fields[9] as bool,
      caloriesConsumed: fields[10] as TrackedValue,
      caloriesGoal: fields[11] as int,
      waterIntakeMl: fields[12] as TrackedValue,
      waterGoalMl: fields[13] as int,
      nextMeal: fields[14] as String,
      dietProgress: fields[15] as double,
      meals: (fields[16] as List).cast<DailyMeal>(),
      sleepDuration: fields[17] as TrackedValue,
      sleepQualityScore: fields[18] as int,
      sleepEfficiency: fields[19] as TrackedValue,
      sleepStages: (fields[20] as Map).cast<String, double>(),
      sleepTargetMet: fields[21] as bool,
      stress: fields[22] as ComputedStress,
      meds: (fields[24] as List).cast<DailyMed>(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyHealthData obj) {
    writer
      ..writeByte(24)
      ..writeByte(0)
      ..write(obj.fitnessProgramName)
      ..writeByte(1)
      ..write(obj.fitnessProgress)
      ..writeByte(2)
      ..write(obj.isFitnessCompleted)
      ..writeByte(3)
      ..write(obj.workoutDurationMinutes)
      ..writeByte(4)
      ..write(obj.caloriesBurned)
      ..writeByte(5)
      ..write(obj.exercises)
      ..writeByte(6)
      ..write(obj.cardioProgramName)
      ..writeByte(7)
      ..write(obj.cardioDurationMinutes)
      ..writeByte(8)
      ..write(obj.cardioTargetMinutes)
      ..writeByte(9)
      ..write(obj.isCardioCompleted)
      ..writeByte(10)
      ..write(obj.caloriesConsumed)
      ..writeByte(11)
      ..write(obj.caloriesGoal)
      ..writeByte(12)
      ..write(obj.waterIntakeMl)
      ..writeByte(13)
      ..write(obj.waterGoalMl)
      ..writeByte(14)
      ..write(obj.nextMeal)
      ..writeByte(15)
      ..write(obj.dietProgress)
      ..writeByte(16)
      ..write(obj.meals)
      ..writeByte(17)
      ..write(obj.sleepDuration)
      ..writeByte(18)
      ..write(obj.sleepQualityScore)
      ..writeByte(19)
      ..write(obj.sleepEfficiency)
      ..writeByte(20)
      ..write(obj.sleepStages)
      ..writeByte(21)
      ..write(obj.sleepTargetMet)
      ..writeByte(22)
      ..write(obj.stress)
      ..writeByte(24)
      ..write(obj.meds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyHealthDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DailyMealAdapter extends TypeAdapter<DailyMeal> {
  @override
  final int typeId = 61;

  @override
  DailyMeal read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyMeal(
      name: fields[0] as String,
      calories: fields[1] as int,
      foods: (fields[3] as List).cast<String>(),
      isCompleted: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, DailyMeal obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.calories)
      ..writeByte(2)
      ..write(obj.isCompleted)
      ..writeByte(3)
      ..write(obj.foods);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyMealAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WorkoutExerciseAdapter extends TypeAdapter<WorkoutExercise> {
  @override
  final int typeId = 62;

  @override
  WorkoutExercise read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkoutExercise(
      name: fields[0] as String,
      setsReps: fields[1] as String,
      isCompleted: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutExercise obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.setsReps)
      ..writeByte(2)
      ..write(obj.isCompleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutExerciseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DailyMedAdapter extends TypeAdapter<DailyMed> {
  @override
  final int typeId = 63;

  @override
  DailyMed read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyMed(
      name: fields[0] as String,
      time: fields[1] as String,
      isTaken: fields[2] as bool,
      takenAt: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, DailyMed obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.time)
      ..writeByte(2)
      ..write(obj.isTaken)
      ..writeByte(3)
      ..write(obj.takenAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyMedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DailyEducationDataAdapter extends TypeAdapter<DailyEducationData> {
  @override
  final int typeId = 64;

  @override
  DailyEducationData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyEducationData(
      focusedMinutes: fields[0] as double,
      goalMinutes: fields[1] as double,
      activeTasks: (fields[2] as List).cast<DailyTask>(),
      completedTasks: (fields[3] as List).cast<DailyTask>(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyEducationData obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.focusedMinutes)
      ..writeByte(1)
      ..write(obj.goalMinutes)
      ..writeByte(2)
      ..write(obj.activeTasks)
      ..writeByte(3)
      ..write(obj.completedTasks);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyEducationDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DailyTaskAdapter extends TypeAdapter<DailyTask> {
  @override
  final int typeId = 65;

  @override
  DailyTask read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyTask(
      title: fields[0] as String,
      progress: fields[1] as double,
      isCompleted: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, DailyTask obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.progress)
      ..writeByte(2)
      ..write(obj.isCompleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyTaskAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DailyFinanceDataAdapter extends TypeAdapter<DailyFinanceData> {
  @override
  final int typeId = 66;

  @override
  DailyFinanceData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyFinanceData(
      todayNetChange: fields[0] as double,
      todayIncome: fields[1] as double,
      todayExpense: fields[2] as double,
      todaySavings: fields[3] as double,
      intradayTrend: (fields[4] as List).cast<double>(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyFinanceData obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.todayNetChange)
      ..writeByte(1)
      ..write(obj.todayIncome)
      ..writeByte(2)
      ..write(obj.todayExpense)
      ..writeByte(3)
      ..write(obj.todaySavings)
      ..writeByte(4)
      ..write(obj.intradayTrend);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyFinanceDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DailyLifeDataAdapter extends TypeAdapter<DailyLifeData> {
  @override
  final int typeId = 67;

  @override
  DailyLifeData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyLifeData(
      alignmentScore: fields[0] as int,
      aiComment: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, DailyLifeData obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.alignmentScore)
      ..writeByte(1)
      ..write(obj.aiComment);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyLifeDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
