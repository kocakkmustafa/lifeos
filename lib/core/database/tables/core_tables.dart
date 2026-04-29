import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

String _generateUuid() => const Uuid().v4();

@DataClassName('UserProfile')
class UserProfiles extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  TextColumn get country => text().nullable()();
  TextColumn get currency => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Tracker')
class Trackers extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  TextColumn get name => text()();
  TextColumn get category => text()(); // portfolio, budget, goal, debt, savings
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FieldDefinition')
class FieldDefinitions extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  TextColumn get trackerId => text().references(Trackers, #id)();
  TextColumn get fieldName => text()();
  TextColumn get fieldType =>
      text()(); // number, duration, rating, boolean, text, select
  BoolColumn get isRequired =>
      boolean().named('required').withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Entry')
@TableIndex(name: 'idx_entry_date', columns: {#date})
@TableIndex(name: 'idx_entry_tracker_id', columns: {#trackerId})
class Entries extends Table {
  TextColumn get id => text().clientDefault(() => _generateUuid())();
  TextColumn get trackerId => text().references(Trackers, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get source => text()(); // manual, ai
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
