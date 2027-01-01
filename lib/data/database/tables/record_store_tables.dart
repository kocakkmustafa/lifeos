import 'package:drift/drift.dart';

import 'package:lifeos/data/database/owned_rows.dart';

/// L2-038 — the new record store of schema 27 (contract `requests/L2-038.md`
/// section 3). Empty after the upgrade: the old store stays the one that
/// counts and nothing but tests writes these tables until the store is
/// switched on.
///
/// Owner and source are unique together: one old record is copied once per
/// owner, never twice.
///
/// Key (schema 30, L2-229): owner and id together, so two accounts of one
/// phone can hold the same record id.
@DataClassName('RecordRow')
@TableIndex(name: 'idx_records_owner_kind', columns: {#ownerRef, #kind})
@TableIndex(name: 'idx_records_owner_form', columns: {#ownerRef, #form})
class Records extends Table {
  TextColumn get id => text()();

  /// Whose record it is; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();

  /// `'hive/<box>/<key>'`, `'drift/<table>/<pk>'`, `'brain/<table>/<id>'`
  /// for a copy of an old record; `'new/<id>'` for a record born here.
  TextColumn get sourceRef => text()();
  TextColumn get kind => text()();
  IntColumn get kindVersion => integer()();

  /// UTC epoch ms.
  IntColumn get occurredAt => integer()();

  /// UTC epoch ms.
  IntColumn get recordedAt => integer()();

  /// `YYYY-MM-DD` in the person's zone at [occurredAt].
  TextColumn get localDay => text()();
  IntColumn get utcOffsetMinutes => integer()();
  TextColumn get source => text()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  /// The record's fields as JSON text.
  TextColumn get payload => text()();

  /// The exact shape (`record_forms.dart`), e.g. `finance_goal`: the kind
  /// alone does not say it. Null = not named (written before schema 30).
  TextColumn get form => text().nullable()();

  /// What makes two living records of one form the same thing on two phones
  /// (`naturalKeyOf`); null = the form has none. Not unique: one phone may
  /// hold two.
  TextColumn get naturalKey => text().nullable()();

  /// UTC epoch ms of the last change; never earlier than the change before.
  IntColumn get updatedAt => integer().nullable()();

  /// UTC epoch ms of the deletion; null while the record stands (and for a
  /// record deleted before schema 30).
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {ownerRef, id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerRef, sourceRef},
  ];
}

/// Sync queue of the new store. Nobody reads it before the store is switched
/// on. Local only: never exported, never in a backup.
@DataClassName('RecordOutboxRow')
class RecordOutbox extends Table {
  /// `'<ownerRef>|<recordId>#<revision>'`. Queue order is the insertion
  /// order (rowid).
  TextColumn get id => text()();
  TextColumn get recordId => text()();

  /// Owner of the queued revision; see [OwnedRows].
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();
  IntColumn get revision => integer()();
  TextColumn get journalId => text()();

  /// UTC epoch ms.
  IntColumn get enqueuedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerRef, recordId, revision},
  ];
}

/// The protected area: an old value that has no loss-free target in the new
/// store, kept exactly as it was. Readable and exportable by its owner; never
/// shown as a normal record, never summed, never synced, never sent to the
/// AI. The reason is the one line of the L2-037 table.
@DataClassName('LegacyHoldRow')
class LegacyHolds extends Table {
  /// Row id (a uuid), so the hold can be named in an export and a reader.
  TextColumn get id => text()();

  /// Whose value it is; `''` = unclaimed: never adopted, shown or deleted
  /// with an account ([OwnedRows.unclaimedStays]). Writers name the owner.
  TextColumn get ownerRef => text()
      .withDefault(const Constant(''))
      .clientDefault(OwnedRows.forWrite)();
  TextColumn get sourceRef => text()();

  /// `hive`, `drift`, `brain` or `settings`.
  TextColumn get legacyStore => text()();

  /// Box, table or settings key.
  TextColumn get legacyName => text()();
  TextColumn get reason => text()();

  /// The old value as it was, JSON text.
  TextColumn get payload => text()();

  /// UTC epoch ms.
  IntColumn get heldAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerRef, sourceRef},
  ];
}

/// Progress and result of the copy of the old store into [LegacyHolds]
/// (schema 28, L2-045). One row per (run, store, name, owner); the row of
/// owner `'*'` of a source holds its cursor. Counts and digests only, never
/// a value of a person.
@DataClassName('LegacyCopyRunRow')
class LegacyCopyRuns extends Table {
  /// `'<run_id>|<store>|<name>|<owner_ref>'`.
  TextColumn get id => text()();
  TextColumn get runId => text()();
  TextColumn get store => text()();
  TextColumn get name => text()();

  /// Owner of the counted values (`''` = unclaimed), or `'*'` for the
  /// cursor row of the source. Never written from the active account.
  TextColumn get ownerRef => text()();
  IntColumn get codecVersion => integer()();

  /// Cursor after the last finished batch (cursor row only).
  TextColumn get lastKey => text().nullable()();
  IntColumn get copiedCount => integer().withDefault(const Constant(0))();

  /// Values the codec could not hold without loss: not copied, reported.
  IntColumn get refusedCount => integer().withDefault(const Constant(0))();

  /// SHA-256 of the old values at the reconcile.
  TextColumn get digest => text().nullable()();

  /// Sums per currency of a money source at the reconcile (JSON).
  TextColumn get sums => text().nullable()();

  /// First difference found by the reconcile; null = equal. A difference
  /// blocks the handover of this owner (L2-047).
  TextColumn get difference => text().nullable()();

  /// UTC epoch ms; null while the run is open.
  IntColumn get finishedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
