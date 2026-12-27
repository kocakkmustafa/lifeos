import 'package:lifeos/data/database/owned_rows.dart';
import 'package:drift/drift.dart';
import 'package:lifeos/data/database/tables/core_tables.dart';

@DataClassName('EducationProfileData')
class EducationProfiles extends Table {
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get primaryFocus =>
      text()(); // university / exam / career-switch / skill-building
  TextColumn get interestTags => text().nullable()(); // JSON string of tags
  RealColumn get weeklyTargetHours => real()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('CourseData')
class Courses extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // school / online / book
  TextColumn get startDate => text()(); // YYYY-MM-DD
  TextColumn get endDate => text().nullable()();
  // v20 (v2 L8.2) — serbest metin kaynak (Udemy/Coursera/okul adı vb.).
  TextColumn get platform => text().nullable()();
  // v20 (v2 L8.2) — kullanıcı beyanlı ilerleme yüzdesi (0-100).
  RealColumn get progressPct => real().withDefault(const Constant(0.0))();
  // v20 (v2 L8.2) — sertifika linki (http/https).
  TextColumn get certificateUrl => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StudyProgramData')
class StudyPrograms extends Table {
  TextColumn get id => text()();
  TextColumn get courseId => text().references(Courses, #id)();
  TextColumn get scheduledDay => text()(); // Monday, Tuesday, etc.
  IntColumn get plannedMinutes => integer()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StudyDailyLogData')
class StudyDailyLogs extends Table {
  TextColumn get id => text()(); // Combine date + course_id or auto increment
  TextColumn get date => text()(); // YYYY-MM-DD
  TextColumn get courseId => text().references(Courses, #id)();
  IntColumn get minutesStudied => integer()();
  BoolColumn get completed => boolean()();
  // v29 (L2-094): words kept with the session (the confirmed text of a photo).
  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
