import 'package:lifeos/data/database/owned_rows.dart';
import 'package:drift/drift.dart';

@DataClassName('AlignmentDay')
class AlignmentDays extends Table {
  /// Whose row it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  TextColumn get id => text()();
  TextColumn get date => text()(); // YYYY-MM-DD local
  IntColumn get overallScore => integer()(); // 0..100
  IntColumn get routineScore => integer()(); // 0..100
  IntColumn get selfScore => integer().nullable()(); // 0..100 nullable
  RealColumn get completenessRatio => real()(); // 0.0 .. 1.0
  TextColumn get reasonsJson => text()(); // Stringified JSON
  TextColumn get sourceHash => text()(); // Checksum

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
