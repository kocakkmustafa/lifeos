import 'package:drift/drift.dart';

/// LIFE-099 dilim b — kalıcı yazım günlüğü (Dayanak §3). YALNIZ YEREL:
/// eşitlemeye, tam dışa aktarıma ve tanı günlüğüne girmez.
///
/// Düz sütunlar DEĞER İÇERMEZ (kimlik, zaman, tür, işlem, durum, sayaç).
/// Önceki değerler yalnız opak [inverseEnc] baytlarındadır (bu dilimde şifre
/// yok; AES-GCM sonraki dilim).
///
/// Geri alma: tabloları bırakıp `schemaVersion` 24'e dönmek; başka tablo
/// etkilenmez.
@DataClassName('WriteJournalRow')
@TableIndex(name: 'idx_write_journals_status', columns: {#status})
@TableIndex(
  name: 'idx_write_journals_owner_record',
  columns: {#ownerRef, #recordId},
)
class WriteJournals extends Table {
  TextColumn get journalId => text()();
  IntColumn get ts => integer()();

  /// `WriteSource.name`.
  TextColumn get source => text()();

  /// `WriteOrigin.name`.
  TextColumn get origin => text()();
  TextColumn get kind => text()();

  /// `WriteOp.name`.
  TextColumn get op => text()();
  TextColumn get recordId => text()();
  IntColumn get occurredAt => integer()();

  /// `JournalStatus.name`.
  TextColumn get status => text()();
  IntColumn get stepCount => integer()();
  IntColumn get schemaVersion => integer()();
  BlobColumn get inverseEnc => blob()();

  /// L2-038 (schema 27): owner key of the write (`'guest'`, `'acct:<scope>'`);
  /// `''` only on rows written before schema 27. Undo is refused for `''`.
  TextColumn get ownerRef => text().withDefault(const Constant(''))();

  /// L2-038 (schema 27): on an undo row, the journal row it undid.
  TextColumn get undoOf => text().nullable()();

  @override
  Set<Column> get primaryKey => {journalId};
}

/// Adım idempotans işareti (idempotencyKey + adımNo). Değer yok.
@DataClassName('WriteJournalStepRow')
class WriteJournalSteps extends Table {
  TextColumn get idempotencyKey => text()();
  IntColumn get stepNo => integer()();

  @override
  Set<Column> get primaryKey => {idempotencyKey, stepNo};
}
