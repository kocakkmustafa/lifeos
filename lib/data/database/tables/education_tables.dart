import 'package:drift/drift.dart';
import 'core_tables.dart';

@DataClassName('EducationProfile')
class EducationProfiles extends Table {
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get primaryFocus => text()(); // university / exam / career-switch / skill-building
  TextColumn get interestTags => text().nullable()(); // JSON string of tags
  RealColumn get weeklyTargetHours => real()();

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('Course')
class Courses extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // school / online / book
  TextColumn get startDate => text()(); // YYYY-MM-DD
  TextColumn get endDate => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StudyProgram')
class StudyPrograms extends Table {
  TextColumn get id => text()();
  TextColumn get courseId => text().references(Courses, #id)();
  TextColumn get scheduledDay => text()(); // Monday, Tuesday, etc.
  IntColumn get plannedMinutes => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StudyDailyLog')
class StudyDailyLogs extends Table {
  TextColumn get id => text()(); // Combine date + course_id or auto increment
  TextColumn get date => text()(); // YYYY-MM-DD
  TextColumn get courseId => text().references(Courses, #id)();
  IntColumn get minutesStudied => integer()();
  BoolColumn get completed => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}
