import 'package:drift/drift.dart';

@DataClassName('RoutineData')
class Routines extends Table {
  TextColumn get id => text()();
  TextColumn get moduleType => text()();
  TextColumn get name => text()();
  TextColumn get frequency => text()();
  // ── Stage 4.2 additions ──
  TextColumn get frequencyType => text()
      .withDefault(const Constant('daily'))(); // daily | weekly_specific_days
  TextColumn get specificDays => text()
      .withDefault(const Constant('[]'))(); // JSON list of weekday ints [1,3,5]
  BoolColumn get critical => boolean().withDefault(const Constant(false))();
  TextColumn get streakType =>
      text().withDefault(const Constant('strict'))(); // strict | flexible

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RoutineLogData')
class RoutineLogs extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().references(Routines, #id)();
  TextColumn get date => text()();
  BoolColumn get completed => boolean()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DailyEntryData')
class DailyEntries extends Table {
  TextColumn get id => text()();
  TextColumn get date => text().unique()();
  BoolColumn get hasHealthEntry => boolean()();
  BoolColumn get hasEducationEntry => boolean()();
  BoolColumn get hasFinanceEntry => boolean()();
  BoolColumn get hasLifeEntry => boolean()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LegacyWeeklySummaryData')
class LegacyWeeklySummaries extends Table {
  TextColumn get weekStart => text()();
  RealColumn get healthScore => real()();
  RealColumn get educationScore => real()();
  RealColumn get financeScore => real()();
  RealColumn get lifeScore => real()();

  @override
  Set<Column> get primaryKey => {weekStart};
}

@DataClassName('LegacyMonthlySummaryData')
class LegacyMonthlySummaries extends Table {
  TextColumn get monthStart => text()();
  RealColumn get healthScore => real()();
  RealColumn get educationScore => real()();
  RealColumn get financeScore => real()();
  RealColumn get lifeScore => real()();

  @override
  Set<Column> get primaryKey => {monthStart};
}

@DataClassName('DailyStatusEntryData')
class DailyStatus extends Table {
  TextColumn get id => text()();
  TextColumn get date => text().unique()();
  RealColumn get healthScore => real().withDefault(const Constant(0.0))();
  RealColumn get educationScore => real().withDefault(const Constant(0.0))();
  RealColumn get financeScore => real().withDefault(const Constant(0.0))();
  RealColumn get lifeScore => real().withDefault(const Constant(0.0))();
  BoolColumn get dayAligned => boolean().withDefault(const Constant(false))();
  BoolColumn get closed => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
