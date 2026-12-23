import 'package:lifeos/data/database/owned_rows.dart';
import 'package:drift/drift.dart';

/// Weekly summaries calculated purely from daily logs.
/// Unique constraint on week_start_date ensures exactly one summary per week globally.
class WeeklySummaries extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();

  /// ISO 8601 YYYY-MM-DD. Always a Monday.
  TextColumn get weekStartDate => text()();

  /// ISO 8601 YYYY-MM-DD. Always a Sunday.
  TextColumn get weekEndDate => text()();

  /// JSON encoded Map<String, dynamic> of aggregated metrics.
  TextColumn get aggregatedMetricsJson => text()();

  /// Hash of the input logs used to generate this summary.
  /// (Used later for performance optimizations).
  TextColumn get sourceVersionHash => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerRef, weekStartDate},
  ];
}

/// Monthly summaries calculated purely from WeeklySummary rows.
/// Unique constraint on month ensures exactly one summary per month globally.
class MonthlySummaries extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();

  /// Format: YYYY-MM.
  TextColumn get month => text()();

  /// JSON encoded Map<String, dynamic> of aggregated metrics.
  TextColumn get aggregatedMetricsJson => text()();

  /// Hash of the input weekly summaries used to generate this summary.
  /// (Used later for performance optimizations).
  TextColumn get sourceWeekHash => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerRef, month},
  ];
}
