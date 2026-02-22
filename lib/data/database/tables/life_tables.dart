import 'package:drift/drift.dart';
import 'core_tables.dart';

@DataClassName('LifeProfile')
class LifeProfiles extends Table {
  TextColumn get userId => text().references(UserProfiles, #id)();
  RealColumn get lifeScore => real()();

  // ── Onboarding fields ──────────────────────────────────────
  TextColumn get identityStatement => text().nullable()();
  TextColumn get identityTags => text().nullable()();        // JSON array
  TextColumn get primaryFocusThisYear => text().nullable()();
  TextColumn get whatMustChange => text().nullable()();
  TextColumn get alignmentRule => text().nullable()();
  TextColumn get domainWeights => text().nullable()();       // JSON map {health:5,...}

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('LongTermGoal')
class LongTermGoals extends Table {
  TextColumn get id => text()();
  TextColumn get horizon => text()(); // 1Y / 3Y / 5Y / 10Y
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get description => text()();
  TextColumn get targetDate => text()();
  TextColumn get linkedModule => text().nullable()();        // health/finance/education/life
  TextColumn get measurableTarget => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GoalProgressLog')
class GoalProgressLogs extends Table {
  TextColumn get id => text()();
  TextColumn get goalId => text().references(LongTermGoals, #id)();
  TextColumn get date => text()();
  RealColumn get progressPercent => real()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DailyAlignmentLog')
class DailyAlignmentLogs extends Table {
  TextColumn get date => text()();
  RealColumn get alignmentScore => real()();

  @override
  Set<Column> get primaryKey => {date};
}

