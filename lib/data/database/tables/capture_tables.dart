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

/// LIFE-UX-05d (ADR-D02, kurucu kararı 2026-11-21 "Onayla, şimdi yapılsın") —
/// henüz ONAYLANMAMIŞ taslaklar ("Algılandı"). Uygulama kapanınca düşmesin
/// diye kalıcıdır; ama KAYIT DEĞİLDİR: [CaptureCandidates]'a girmez, hiçbir
/// özet/sorgu/bakiye bu tabloyu okumaz. Onaylanınca satır silinir ve onaylı
/// aday yalnız [CaptureCandidates]'a yazılır; reddedilince satır silinir.
///
/// Sahip `owner_ref` ile ayrılır (onaylı adayla aynı değerler); hesap silinince
/// topluca silinir.
///
/// Geri alma: tabloyu bırakıp `schemaVersion` 23'e dönmek; onaylı kayıtlar
/// başka tabloda olduğundan etkilenmez, yalnız onaysız taslaklar kaybolur.
@DataClassName('PendingCaptureDraftRow')
class PendingCaptureDrafts extends Table {
  TextColumn get id => text()();

  /// Boş değil: `guest` ya da `acct:<scope>` (FinanceOwnerRefs).
  TextColumn get ownerRef => text()();

  /// Kullanıcının yazdığı tam metin (taslağın doğduğu cümle).
  TextColumn get sourceText => text()();

  /// `CandidateKind.name`.
  TextColumn get kind => text()();

  /// Adayın ham metni (cümleden ayrılmış parça).
  TextColumn get rawText => text()();
  RealColumn get amount => real().nullable()();
  TextColumn get unit => text().nullable()();

  /// YYYY-MM-DD; tarihsiz adayda null.
  TextColumn get date => text().nullable()();

  /// `CaptureSource.wireName`.
  TextColumn get source => text()();
  TextColumn get sourceRef => text().nullable()();
  RealColumn get confidence => real()();

  /// JSON: `[{at, field, from, to}]`.
  TextColumn get editHistoryJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime()();

  /// Taslak doğduğunda seçili gün (YYYY-MM-DD); ölçüm/finans için öneri.
  TextColumn get defaultDay => text()();

  /// Kullanıcı "kontrol ettim" dedi mi (düşük güvenli taslak için).
  BoolColumn get checked => boolean().withDefault(const Constant(false))();

  /// `possibleTwin`: yazılmadı, kullanıcı "yine de ekle" diyebilir.
  BoolColumn get twinWaiting => boolean().withDefault(const Constant(false))();

  /// Sıralama (ekleme sırası korunur).
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
