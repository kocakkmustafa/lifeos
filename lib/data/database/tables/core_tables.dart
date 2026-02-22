import 'package:drift/drift.dart';

@DataClassName('UserProfile')
class UserProfiles extends Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get name => text()();
  IntColumn get age => integer()();
  TextColumn get gender => text()();
  RealColumn get heightCm => real()();
  RealColumn get weightKg => real()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppSetting')
class AppSettings extends Table {
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  BoolColumn get reduceMotion => boolean().withDefault(const Constant(false))();
  BoolColumn get onboardingCompleted => boolean().withDefault(const Constant(false))();

  // Settings usually has a single row, but we can manage via a constant ID or rely on 1 row limit
  IntColumn get id => integer().autoIncrement()();
}
