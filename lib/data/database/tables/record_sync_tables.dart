import 'package:drift/drift.dart';

/// L2-132 — what this phone knows of the sync of each row of `records`
/// (schema 31, contract L2-127 part 2, section 5). Local only: never part of
/// an export or a backup file, never shown. Empty until records are synced
/// (`ENABLE_RECORD_SYNC`).
///
/// A record is the row of `records`; this line keeps beside it what the rules
/// of `record_conflicts.dart` need and a screen does not.
@DataClassName('RecordSyncLine')
@TableIndex.sql(
  'CREATE INDEX idx_record_sync_unseen ON record_sync (owner_ref, form, id) '
  'WHERE seen = 0',
)
@TableIndex.sql(
  'CREATE INDEX idx_record_sync_unsent ON record_sync (owner_ref, id) '
  'WHERE unsent = 1',
)
@TableIndex.sql(
  'CREATE INDEX idx_record_sync_meet ON record_sync (owner_ref, id) '
  'WHERE meet > 0',
)
@TableIndex.sql(
  'CREATE INDEX idx_record_sync_source ON record_sync (owner_ref, source_ref) '
  'WHERE source_ref IS NOT NULL',
)
@TableIndex.sql(
  'CREATE INDEX idx_record_sync_key '
  'ON record_sync (owner_ref, natural_key, form) '
  'WHERE natural_key IS NOT NULL',
)
@TableIndex.sql(
  'CREATE INDEX idx_record_sync_merged ON record_sync (owner_ref, merged_into) '
  'WHERE merged_into IS NOT NULL',
)
class RecordSync extends Table {
  TextColumn get ownerRef => text()();
  TextColumn get id => text()();

  /// The record as the rules see it, JSON text: a living version with what it
  /// has behind it or a deletion; `{}` for a record erased for good. Empty:
  /// the sync has not looked at the row yet.
  TextColumn get state => text()();

  /// Whether [state] says what the row of `records` says. The triggers of
  /// [recordSyncTriggers] take it away with every change of that row, whoever
  /// makes it.
  BoolColumn get seen => boolean()();

  /// UTC epoch ms at which the row was last written, by the phone's clock; the
  /// triggers put it here with taking [seen] away. Not every writer keeps the
  /// time in the row.
  IntColumn get writtenAt => integer().nullable()();

  /// A change the server does not have.
  BoolColumn get unsent => boolean()();

  /// The state the unsent change was made from, as the server had it.
  TextColumn get base => text().nullable()();

  /// What went out over the server's version and was not answered, in the
  /// order it went: a JSON list. Written before the request.
  TextColumn get sent => text().nullable()();

  /// The version and the format of the server's row; null: none is known.
  IntColumn get serverRevision => integer().nullable()();
  IntColumn get serverFormat => integer().nullable()();

  /// The server's number of that row's last change. The version alone is not
  /// enough: a row that was lost and stored again starts anew with it.
  IntColumn get serverChange => integer().nullable()();

  /// Its form, where it is known: a deletion from another phone names none.
  TextColumn get form => text().nullable()();

  /// The old record it was made from; null when it was born in this store.
  TextColumn get sourceRef => text().nullable()();

  /// Of a living record: see `naturalKeyOf`.
  TextColumn get naturalKey => text().nullable()();

  /// Of a deletion: the record this one became part of.
  TextColumn get mergedInto => text().nullable()();

  /// 1: it still has to be held against the records that may be the same
  /// thing, and its references have to follow ids that were joined. 2: and the
  /// row of `records` waits for that, because another row names the same old
  /// record. 0: neither.
  IntColumn get meet => integer().withDefault(const Constant(0))();

  /// The record has two values that wait for the person.
  BoolColumn get open => boolean().withDefault(const Constant(false))();

  /// Why it waits (`SyncSendReason`), how often it was tried and when it is
  /// tried again (UTC epoch ms).
  TextColumn get waitReason => text().nullable()();
  IntColumn get waitTries => integer().withDefault(const Constant(0))();
  IntColumn get nextTryAt => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {ownerRef, id};
}

/// The writings of each line by name, so that a deletion finds the living
/// record it was made for under whatever id that lives by now.
@DataClassName('RecordSyncName')
@TableIndex(name: 'idx_record_sync_names_id', columns: {#ownerRef, #id})
class RecordSyncNames extends Table {
  TextColumn get ownerRef => text()();
  TextColumn get name => text()();
  TextColumn get id => text()();

  /// The number of the last writing under [name].
  IntColumn get number => integer()();

  /// Of a deletion: a writing it deleted. Else one the record is made of.
  BoolColumn get gone => boolean()();

  @override
  Set<Column> get primaryKey => {ownerRef, name, id};
}

/// Where the sync of the records of one account stands on this phone.
@DataClassName('RecordSyncPlace')
class RecordSyncPlaces extends Table {
  TextColumn get ownerRef => text()();

  /// The name under which this phone writes. It belongs to one line of
  /// history: a phone that was set back gets another one.
  TextColumn get deviceId => text()();

  /// The phone that [deviceId] was made for.
  TextColumn get phone => text()();

  /// The server's number up to which every row was dealt with.
  IntColumn get readUpTo => integer().withDefault(const Constant(0))();

  /// UTC epoch ms at which all rows were last compared, and of the last
  /// complete run.
  IntColumn get allReadAt => integer().withDefault(const Constant(0))();
  IntColumn get ranAt => integer().withDefault(const Constant(0))();

  /// How many rows of a newer app were passed over since everything was read.
  IntColumn get newer => integer().withDefault(const Constant(0))();

  /// The forms this phone took part with, and what it could read.
  TextColumn get forms => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {ownerRef};
}

const _now = "CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER)";

/// Takes `seen` away from the line of a record whose row was written. Once the
/// sync has begun for an owner a new row gets a line too; until then, as
/// everywhere while records are not synced, they write nothing. A later step
/// that rebuilds `records` has to make them again.
const List<String> recordSyncTriggers = [
  'CREATE TRIGGER IF NOT EXISTS record_sync_on_insert AFTER INSERT ON records '
      'BEGIN UPDATE record_sync SET seen = 0, written_at = $_now '
      'WHERE owner_ref = NEW.owner_ref AND id = NEW.id; '
      '$_newLine END',
  'CREATE TRIGGER IF NOT EXISTS record_sync_on_update AFTER UPDATE ON records '
      'BEGIN UPDATE record_sync SET seen = 0, written_at = $_now '
      'WHERE (owner_ref = NEW.owner_ref AND id = NEW.id) '
      'OR (owner_ref = OLD.owner_ref AND id = OLD.id); '
      '$_newLine END',
  'CREATE TRIGGER IF NOT EXISTS record_sync_on_delete AFTER DELETE ON records '
      'BEGIN UPDATE record_sync SET seen = 0, written_at = $_now '
      'WHERE owner_ref = OLD.owner_ref AND id = OLD.id; END',
];

// No `OR IGNORE`: the write that fires the trigger would replace that word.
const _newLine =
    'INSERT INTO record_sync (owner_ref, id, state, seen, unsent, form) '
    "SELECT NEW.owner_ref, NEW.id, '', 0, 0, NEW.form "
    'WHERE EXISTS (SELECT 1 FROM record_sync_places '
    'WHERE owner_ref = NEW.owner_ref) '
    'AND NOT EXISTS (SELECT 1 FROM record_sync '
    'WHERE owner_ref = NEW.owner_ref AND id = NEW.id);';
