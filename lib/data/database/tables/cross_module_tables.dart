import 'package:drift/drift.dart';

@DataClassName('Routine')
class Routines extends Table {
  TextColumn get id => text()();
  TextColumn get moduleType => text()();
  TextColumn get name => text()();
  TextColumn get frequency => text()();
  // ── Stage 4.2 additions ──
  TextColumn get frequencyType => text().withDefault(const Constant('daily'))(); // daily | weekly_specific_days
  TextColumn get specificDays => text().withDefault(const Constant('[]'))(); // JSON list of weekday ints [1,3,5]
  BoolColumn get critical => boolean().withDefault(const Constant(false))();
  TextColumn get streakType => text().withDefault(const Constant('strict'))(); // strict | flexible

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RoutineLog')
class RoutineLogs extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().references(Routines, #id)();
  TextColumn get date => text()();
  BoolColumn get completed => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DailyEntry')
class DailyEntries extends Table {
  TextColumn get date => text()();
  BoolColumn get hasHealthEntry => boolean()();
  BoolColumn get hasEducationEntry => boolean()();
  BoolColumn get hasFinanceEntry => boolean()();
  BoolColumn get hasLifeEntry => boolean()();

  @override
  Set<Column> get primaryKey => {date};
}

@DataClassName('WeeklySummary')
class WeeklySummaries extends Table {
  TextColumn get weekStart => text()();
  RealColumn get healthScore => real()();
  RealColumn get educationScore => real()();
  RealColumn get financeScore => real()();
  RealColumn get lifeScore => real()();

  @override
  Set<Column> get primaryKey => {weekStart};
}

@DataClassName('MonthlySummary')
class MonthlySummaries extends Table {
  TextColumn get monthStart => text()();
  RealColumn get healthScore => real()();
  RealColumn get educationScore => real()();
  RealColumn get financeScore => real()();
  RealColumn get lifeScore => real()();

  @override
  Set<Column> get primaryKey => {monthStart};
}

@DataClassName('DailyStatusEntry')
class DailyStatus extends Table {
  TextColumn get date => text()();
  RealColumn get healthScore => real().withDefault(const Constant(0.0))();
  RealColumn get educationScore => real().withDefault(const Constant(0.0))();
  RealColumn get financeScore => real().withDefault(const Constant(0.0))();
  RealColumn get lifeScore => real().withDefault(const Constant(0.0))();
  BoolColumn get dayAligned => boolean().withDefault(const Constant(false))();
  BoolColumn get closed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {date};
}
