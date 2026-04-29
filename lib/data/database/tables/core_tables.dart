import 'package:drift/drift.dart';

@DataClassName('UserProfileData')
class UserProfiles extends Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get name => text()();
  IntColumn get age => integer()();
  TextColumn get gender => text()();
  RealColumn get heightCm => real()();
  RealColumn get weightKg => real()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppSettingData')
class AppSettings extends Table {
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  BoolColumn get reduceMotion => boolean().withDefault(const Constant(false))();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();

  // Settings usually has a single row, but we can manage via a constant ID or rely on 1 row limit
  IntColumn get id => integer().autoIncrement()();
}

/// Onboarding state persistence — single row (id=1).
/// Source of truth for onboarding completion, checkpointing, and per-module config.
@DataClassName('OnboardingStateRow')
class OnboardingStates extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Onboarding schema version completed (0 = never completed).
  IntColumn get versionCompleted => integer().withDefault(const Constant(0))();

  /// When onboarding was completed.
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Exit mode: 'none' | 'completed' | 'finish_later'
  TextColumn get exitMode => text().withDefault(const Constant('none'))();

  /// Last step checkpoint for resume (null = not started).
  TextColumn get lastStep => text().nullable()();

  /// Per-module config status as JSON map.
  /// Example: {"health":"configured","finance":"skipped","education":"disabled","life":"pending"}
  TextColumn get moduleStatuses => text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};
}
