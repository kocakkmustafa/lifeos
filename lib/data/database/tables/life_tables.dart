import 'package:lifeos/data/database/owned_rows.dart';
import 'package:drift/drift.dart';
import 'package:lifeos/data/database/tables/core_tables.dart';

@DataClassName('LifeProfileData')
class LifeProfiles extends Table {
  TextColumn get userId => text().references(UserProfiles, #id)();
  RealColumn get lifeScore => real()();

  // ── Onboarding fields ──────────────────────────────────────
  TextColumn get identityStatement => text().nullable()();
  TextColumn get identityTags => text().nullable()(); // JSON array
  TextColumn get primaryFocusThisYear => text().nullable()();
  TextColumn get whatMustChange => text().nullable()();
  TextColumn get alignmentRule => text().nullable()();
  TextColumn get domainWeights =>
      text().nullable()(); // JSON map {health:5,...}

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('LongTermGoalData')
class LongTermGoals extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();
  TextColumn get horizon => text()(); // 1Y / 3Y / 5Y / 10Y
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get description => text()();
  TextColumn get targetDate => text()();
  TextColumn get linkedModule =>
      text().nullable()(); // health/finance/education/life
  TextColumn get measurableTarget => text().nullable()();

  /// Kilometre taşları — JSON liste: `[{"title": "...", "date": "ISO?"}]`.
  /// v21 (DEFTER L-024): hedef ekranı kilometre taşı topluyor ama tabloda
  /// yeri yoktu; kullanıcı verisini sessizce düşürmemek için eklendi.
  TextColumn get milestonesJson => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GoalProgressLogData')
class GoalProgressLogs extends Table {
  TextColumn get id => text()();
  TextColumn get goalId => text().references(LongTermGoals, #id)();
  TextColumn get date => text()();
  RealColumn get progressPercent => real()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DailyAlignmentLogData')
class DailyAlignmentLogs extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();
  TextColumn get date => text()();
  RealColumn get alignmentScore => real()();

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
