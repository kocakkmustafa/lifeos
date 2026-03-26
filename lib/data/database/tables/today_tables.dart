import 'package:drift/drift.dart';

@DataClassName('TodayCardConfigRow')
class TodayCardConfigs extends Table {
  TextColumn get id => text()();
  TextColumn get cardType => text()();
  TextColumn get module => text()(); // health, finance, education, life
  IntColumn get position => integer()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get isRequired => boolean().withDefault(const Constant(false))();
  TextColumn get gatingTier =>
      text().withDefault(const Constant('free'))(); // free | premium | hidden
  TextColumn get payloadJson => text().withDefault(const Constant('{}'))();
  TextColumn get disableReason => text().nullable()();
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
