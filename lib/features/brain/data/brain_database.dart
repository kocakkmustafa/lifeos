import 'package:drift/drift.dart';

import 'package:lifeos/data/repositories/write/brain_rows.dart';

part 'brain_database.g.dart';

/// LifeOS v2 "beyin" için AYRI Drift veritabanı — mevcut [AppDatabase]'ten
/// tamamen bağımsız (kendi dosyası, kendi şeması). Şifreleme YOK: düz Drift;
/// şifreleme ileride bir [QueryExecutor] wrapper'ı olarak eklenecek.
///
/// Enum'lar `.name` ile TEXT olarak saklanır, okurken `.values.byName` ile
/// çözülür (bkz. DriftBrainRepository). Map/List yükler JSON string olarak
/// `dataJson`/`vectorJson` kolonlarında tutulur (dart:convert).

/// Hücre (nöron) tablosu. Domain [Cell] ile 1:1 eşlenir.
/// Data class adı domain `Cell` ile çakışmasın diye `CellRow`.
@DataClassName('CellRow')
class Cells extends Table {
  TextColumn get id => text()();

  /// [CellFamily].name
  TextColumn get family => text()();

  /// [LifeDomain].name
  TextColumn get domain => text()();

  TextColumn get kind => text()();
  TextColumn get label => text()();

  /// occurredAt — ms since epoch (UTC).
  IntColumn get occurredAt => integer()();

  /// recordedAt — ms since epoch (UTC).
  IntColumn get recordedAt => integer()();

  /// [Provenance].name
  TextColumn get provenance => text()();

  RealColumn get confidence => real()();

  /// `Map<String, Object?>` → JSON string.
  TextColumn get dataJson => text()();

  /// İsteğe bağlı embedding — `List<double>` → JSON string.
  TextColumn get vectorJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Kenar (sinaps) tablosu. Domain [Edge] ile 1:1 eşlenir.
/// Data class adı domain `Edge` ile çakışmasın diye `EdgeRow`.
@DataClassName('EdgeRow')
class Edges extends Table {
  TextColumn get id => text()();
  TextColumn get fromCellId => text()();
  TextColumn get toCellId => text()();

  /// [EdgeType].name
  TextColumn get type => text()();

  RealColumn get weight => real()();
  RealColumn get confidence => real()();

  /// [Provenance].name
  TextColumn get provenance => text()();

  TextColumn get rationale => text().nullable()();

  /// validFrom — ms since epoch (UTC), nullable.
  IntColumn get validFrom => integer().nullable()();

  /// validTo — ms since epoch (UTC), nullable.
  IntColumn get validTo => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Anlamsal vektör tablosu — hücreden BAĞIMSIZ ({cellId, vektör}). Hücre yoksa
/// da vektör yaşayabilir; PII içermez. Gerçek HNSW ileride bu tabloyu besler.
@DataClassName('VectorRow')
class Vectors extends Table {
  TextColumn get cellId => text()();

  /// `List<double>` → JSON string.
  TextColumn get vectorJson => text()();

  @override
  Set<Column> get primaryKey => {cellId};
}

@DriftDatabase(tables: [Cells, Edges, Vectors])
class BrainDatabase extends _$BrainDatabase {
  BrainDatabase(super.e);

  @override
  int get schemaVersion => 1;

  /// All private graph stores, including orphan vectors, in one transaction.
  /// Readback failure rolls back too; callers must not report partial success.
  Future<void> eraseAll() => transaction(() async {
    await BrainRows(this).deleteAll();
    final row = await customSelect(
      'SELECT (SELECT COUNT(*) FROM cells) + '
      '(SELECT COUNT(*) FROM edges) + (SELECT COUNT(*) FROM vectors) AS total',
    ).getSingle();
    if (row.read<int>('total') != 0) {
      throw StateError('Brain erasure could not be verified');
    }
  });
}
