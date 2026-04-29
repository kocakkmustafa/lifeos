import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

String _generateUuid() => const Uuid().v4();

abstract class SyncReadyTable extends Table {
  TextColumn get id => text().clientDefault(_generateUuid)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}
