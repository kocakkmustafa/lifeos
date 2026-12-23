import 'package:lifeos/core/database/owned_rows.dart';
import 'package:drift/drift.dart';

@DataClassName('RoutineData')
class Routines extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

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

  /// Free-form JSON metadata bag. Used in v12+ to carry forward features
  /// without re-migrating the schema for every addition:
  ///   - sealed `RoutineType` payload (Checkbox / Quantity / Duration /
  ///     TargetByDate) — Faz 1.2
  ///   - `ReminderRule[]` schedule + habit-stacking triggers — Faz 1.1
  ///   - `trackerLinkIds: []` for auto-completion plumbing — Faz 1.3
  /// Always reads as a valid JSON object (default '{}'), so callers can
  /// safely `jsonDecode` without null-check ceremony.
  TextColumn get metadataJson =>
      text().withDefault(const Constant('{}'))();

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

  /// v2 L2.2 — bilinçli atlama (Way of Life "sarı kare" deseni): kullanıcı
  /// bugünü BİLEREK atladığını beyan etti. `completed=false && skipped=true`
  /// olan gün seri/güç hesabında EKSEN DIŞIDIR (ceza yok) ve "missed"tan
  /// ayrışır. Aynı güne hem skip hem completion satırı varsa completion
  /// kazanır (okuma tarafı kuralı).
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();

  /// Faz 1.2.3 — per-day value for Quantity / Duration / TargetByDate
  /// routine types. Null for Checkbox routines (which only need
  /// `completed`). When set, detail screen heatmap intensity scales
  /// by value vs target ratio; "%75 tamamlandı" badges become possible.
  RealColumn get value => real().nullable()();

  /// Optional free-text note for the day's completion ("yoğun gün,
  /// yarım tamamladım"). Surfaces in the future routine-detail log list.
  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Faz 2 — Programs (Fabulous Journeys inspiration).
///
/// A `Program` is a multi-day staged routine bundle: 7 / 21 / 66 days
/// of evolving micro-actions. Each `ProgramDay` represents one day's
/// suggestion / step / lesson. Users enroll into a program; the active
/// `currentDay` advances daily based on `startDate`.
@DataClassName('ProgramData')
class Programs extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  IntColumn get durationDays => integer()();
  /// Optional source attribution ("Fabulous Letters", "Atomic Habits 21d", ...).
  TextColumn get source => text().nullable()();
  /// Free-form JSON for evolver hints, category, tags, etc.
  TextColumn get metadataJson =>
      text().withDefault(const Constant('{}'))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProgramDayData')
class ProgramDays extends Table {
  TextColumn get id => text()();
  TextColumn get programId => text().references(Programs, #id)();
  IntColumn get dayNumber => integer()();
  TextColumn get title => text()();
  TextColumn get instruction => text()();
  /// JSON list of optional routine template ids the day suggests.
  TextColumn get suggestedTemplateIds =>
      text().withDefault(const Constant('[]'))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProgramEnrollmentData')
class ProgramEnrollments extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();
  TextColumn get programId => text().references(Programs, #id)();
  /// ISO date 'YYYY-MM-DD' when the user enrolled — drives currentDay calc.
  TextColumn get startDate => text()();
  /// active | completed | paused | abandoned
  TextColumn get status => text().withDefault(const Constant('active'))();
  /// JSON list of completed day numbers e.g. [1, 2, 3, 5].
  TextColumn get completedDaysJson =>
      text().withDefault(const Constant('[]'))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DailyEntryData')
class DailyEntries extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();
  TextColumn get date => text()();
  BoolColumn get hasHealthEntry => boolean()();
  BoolColumn get hasEducationEntry => boolean()();
  BoolColumn get hasFinanceEntry => boolean()();
  BoolColumn get hasLifeEntry => boolean()();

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
