import 'package:lifeos/core/database/owned_rows.dart';
import 'package:drift/drift.dart';
import 'package:lifeos/data/database/tables/core_tables.dart';

@DataClassName('HealthProfileData')
class HealthProfiles extends Table {
  TextColumn get userId => text().references(UserProfiles, #id)();
  RealColumn get bmr => real()();
  RealColumn get tdee => real()();
  TextColumn get goalType => text()(); // cut / bulk / maintain / recomposition

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('WorkoutProgramData')
class WorkoutPrograms extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get splitType => text()();
  IntColumn get weeklyFrequency => integer()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WorkoutExerciseData')
class WorkoutExercises extends Table {
  TextColumn get id => text()();
  TextColumn get programId => text().references(WorkoutPrograms, #id)();
  TextColumn get dayName => text()();
  TextColumn get muscleGroup => text()();
  TextColumn get exerciseName => text()();
  IntColumn get sets => integer()();
  TextColumn get reps => text()(); // e.g., '10-12', '8-10'

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DietTargetData')
class DietTargets extends Table {
  TextColumn get id => text()();
  IntColumn get calories => integer()();
  IntColumn get proteinG => integer()();
  IntColumn get carbsG => integer()();
  IntColumn get fatsG => integer()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HydrationTargetData')
class HydrationTargets extends Table {
  TextColumn get id => text()();
  IntColumn get dailyMl => integer()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SleepTargetData')
class SleepTargets extends Table {
  TextColumn get id => text()();
  RealColumn get targetHours => real()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SupplementData')
class SupplementLists extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get dosage => text()();
  TextColumn get frequency => text()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HealthDailyLogData')
class HealthDailyLogs extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();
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

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerRef, date},
  ];
}
