import 'package:drift/drift.dart';

/// LIFE-P0-03 — kullanıcı tarafından ONAYLANMIŞ aday kayıtlar (ADR-0001 4b).
///
/// Yalnız [CaptureCandidate.canPersist] olan adaylar yazılır; bekleyen ya da
/// reddedilmiş aday bu tabloya girmez. Kayıt sahibine bağlıdır (`owner_ref`,
/// finans A/1 kararıyla aynı değerler): başka hesabın adayları ne görülür ne de
/// çift-yazma karşılaştırmasına girer, hesap silinince topluca silinir.
///
/// Geri alma: tabloyu bırakıp `schemaVersion` 22'ye dönmek; veri yalnız bu
/// tabloda olduğundan mevcut kayıtlar etkilenmez.
@DataClassName('CaptureCandidateRow')
class CaptureCandidates extends Table {
  TextColumn get id => text()();

  /// Boş değil: `guest` ya da `acct:<scope>` (FinanceOwnerRefs).
  TextColumn get ownerRef => text()();

  /// `CandidateKind.name`.
  TextColumn get kind => text()();

  /// Kullanıcının yazdığı kaynak metin (yalnız cihazda).
  TextColumn get rawText => text()();
  RealColumn get amount => real().nullable()();
  TextColumn get unit => text().nullable()();

  /// YYYY-MM-DD yerel takvim günü; tarihsiz türlerde null.
  TextColumn get date => text().nullable()();

  /// `CaptureSource.wireName`.
  TextColumn get source => text()();

  /// Boş/boşluk yok sayılır (yazılmaz); aynı (owner, source, ref) bir kez.
  TextColumn get sourceRef => text().nullable()();
  RealColumn get confidence => real()();

  /// `CaptureCandidate.fingerprint` — olası ikiz sorgusu için.
  TextColumn get fingerprint => text()();

  /// JSON: `[{at, field, from, to}]`.
  TextColumn get editHistoryJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get confirmedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  /// Sert çift-yazma kapısının veritabanı ayağı (SQLite'ta NULL ref'ler
  /// birbirine eşit sayılmaz: başvurusuz kayıtlar bundan etkilenmez).
  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerRef, source, sourceRef},
  ];
}
