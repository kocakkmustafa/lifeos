import 'package:drift/drift.dart';
import 'core_tables.dart';

@DataClassName('HealthProfile')
class HealthProfiles extends Table {
  TextColumn get userId => text().references(UserProfiles, #id)();
  RealColumn get bmr => real()();
  RealColumn get tdee => real()();
  TextColumn get goalType => text()(); // cut / bulk / maintain / recomposition

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('WorkoutProgram')
class WorkoutPrograms extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get splitType => text()();
  IntColumn get weeklyFrequency => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WorkoutExercise')
class WorkoutExercises extends Table {
  TextColumn get id => text()();
  TextColumn get programId => text().references(WorkoutPrograms, #id)();
  TextColumn get dayName => text()();
  TextColumn get muscleGroup => text()();
  TextColumn get exerciseName => text()();
  IntColumn get sets => integer()();
  TextColumn get reps => text()(); // e.g., '10-12', '8-10'

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DietTarget')
class DietTargets extends Table {
  TextColumn get id => text()();
  IntColumn get calories => integer()();
  IntColumn get proteinG => integer()();
  IntColumn get carbsG => integer()();
  IntColumn get fatsG => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HydrationTarget')
class HydrationTargets extends Table {
  TextColumn get id => text()();
  IntColumn get dailyMl => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SleepTarget')
class SleepTargets extends Table {
  TextColumn get id => text()();
  RealColumn get targetHours => real()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Supplement')
class SupplementLists extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get dosage => text()();
  TextColumn get frequency => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HealthDailyLog')
class HealthDailyLogs extends Table {
  TextColumn get date => text()(); // YYYY-MM-DD
  IntColumn get caloriesConsumed => integer()();
  IntColumn get protein => integer()();
  IntColumn get carbs => integer()();
  IntColumn get fats => integer()();
  IntColumn get waterMl => integer()();
  RealColumn get sleepHours => real()();
  BoolColumn get workoutCompleted => boolean()();
  IntColumn get cardioMinutes => integer()();
  BoolColumn get stretchCompleted => boolean()();

  @override
  Set<Column> get primaryKey => {date};
}
