import 'package:lifeos/features/brain/domain/brain_review_batch.dart';
import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_owner_move.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// Kalıcı [BrainRepository] — AYRI [BrainDatabase] (düz Drift, şifresiz) ile
/// destekli. Bellek-içi implementasyonla AYNI sözleşmeyi uygular → üst katman
/// (GraphRAG, servisler) hiç değişmeden bu impl'e geçebilir.
///
/// Enum'lar `.name` (TEXT) olarak saklanır, `.values.byName` ile çözülür.
/// `data` Map'i ve embedding List'i JSON string olarak tutulur (dart:convert).
class DriftBrainRepository
    implements
        BrainRepository,
        BrainReviewRepository,
        BrainPhysicalLookup,
        BrainOwnerMoveStorage {
  DriftBrainRepository(this._db);

  final BrainDatabase _db;

  // ---- satır ↔ domain eşlemeleri -------------------------------------------

  Cell _cellFromRow(CellRow row) => Cell(
    id: row.id,
    family: CellFamily.values.byName(row.family),
    domain: LifeDomain.values.byName(row.domain),
    kind: row.kind,
    label: row.label,
    occurredAt: DateTime.fromMillisecondsSinceEpoch(
      row.occurredAt,
      isUtc: true,
    ),
    recordedAt: DateTime.fromMillisecondsSinceEpoch(
      row.recordedAt,
      isUtc: true,
    ),
    provenance: Provenance.values.byName(row.provenance),
    confidence: row.confidence,
    data: _decodeMap(row.dataJson),
  );

  Edge _edgeFromRow(EdgeRow row) => Edge(
    id: row.id,
    fromCellId: row.fromCellId,
    toCellId: row.toCellId,
    type: EdgeType.values.byName(row.type),
    weight: row.weight,
    confidence: row.confidence,
    provenance: Provenance.values.byName(row.provenance),
    rationale: row.rationale,
    validFrom: row.validFrom == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row.validFrom!, isUtc: true),
    validTo: row.validTo == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row.validTo!, isUtc: true),
  );

  Map<String, Object?> _decodeMap(String json) {
    if (json.isEmpty) return const {};
    final decoded = jsonDecode(json);
    if (decoded is Map) return Map<String, Object?>.from(decoded);
    return const {};
  }

  // ---- yazma ---------------------------------------------------------------

  @override
  Future<void> upsertCell(Cell cell) async {
    await _db
        .into(_db.cells)
        .insertOnConflictUpdate(
          CellsCompanion.insert(
            id: cell.id,
            family: cell.family.name,
            domain: cell.domain.name,
            kind: cell.kind,
            label: cell.label,
            occurredAt: cell.occurredAt.millisecondsSinceEpoch,
            recordedAt: cell.recordedAt.millisecondsSinceEpoch,
            provenance: cell.provenance.name,
            confidence: cell.confidence,
            dataJson: jsonEncode(cell.data),
          ),
        );
  }

  @override
  Future<void> upsertEdge(Edge edge) async {
    await _db
        .into(_db.edges)
        .insertOnConflictUpdate(
          EdgesCompanion.insert(
            id: edge.id,
            fromCellId: edge.fromCellId,
            toCellId: edge.toCellId,
            type: edge.type.name,
            weight: edge.weight,
            confidence: edge.confidence,
            provenance: edge.provenance.name,
            rationale: Value(edge.rationale),
            validFrom: Value(edge.validFrom?.millisecondsSinceEpoch),
            validTo: Value(edge.validTo?.millisecondsSinceEpoch),
          ),
        );
  }

  Future<void> _deleteEdges(Expression<bool> Function($EdgesTable) where) =>
      (_db.delete(_db.edges)..where(where)).go();

  Future<void> _deleteCells(Expression<bool> Function($CellsTable) where) =>
      (_db.delete(_db.cells)..where(where)).go();

  Future<void> _deleteVectors(Expression<bool> Function($VectorsTable) where) =>
      (_db.delete(_db.vectors)..where(where)).go();

  /// Vectors live in the same database, so cells, relations and vectors move
  /// in this one transaction. Rows are renamed in place: columns this class
  /// does not map are kept.
  @override
  Future<BrainOwnerMovePlan> applyOwnerMove(
    BrainOwnerMovePlan Function(List<Cell> cells, List<Edge> edges) plan, {
    void Function(BrainOwnerMovePlan plan)? onApplied,
  }) => _db.transaction(() async {
    final change = plan(
      await queryCells(),
      (await _db.select(_db.edges).get()).map(_edgeFromRow).toList(),
    );
    for (final id in change.edges.keys) {
      await _deleteEdges((e) => e.id.equals(id));
    }
    for (final id in change.erasedCells.keys) {
      await _deleteVectors((v) => v.cellId.equals(id));
      await removeCell(id);
    }
    for (final MapEntry(key: old, value: cell) in change.cells.entries) {
      await (_db.update(_db.cells)..where((c) => c.id.equals(old))).write(
        CellsCompanion(
          id: Value(cell.id),
          dataJson: Value(jsonEncode(cell.data)),
        ),
      );
      // Left over from an earlier cell with this id: nobody's.
      await _deleteVectors((v) => v.cellId.equals(cell.id));
      await (_db.update(_db.vectors)..where((v) => v.cellId.equals(old))).write(
        VectorsCompanion(cellId: Value(cell.id)),
      );
    }
    for (final edge in change.edges.values.nonNulls) {
      await upsertEdge(edge);
    }
    onApplied?.call(change);
    return change;
  });

  @override
  Future<Edge?> edgeById(String id) async {
    final row = await (_db.select(
      _db.edges,
    )..where((e) => e.id.equals(id))).getSingleOrNull();
    return row == null ? null : _edgeFromRow(row);
  }

  Expression<bool> _hasPrefix(Expression<String> id, String prefix) =>
      id.isBiggerOrEqualValue(prefix) &
      id.isSmallerThanValue(BrainIdScope.prefixEnd(prefix));

  @override
  Future<Set<String>> cellIdsWithPrefix(String prefix) async {
    final query = _db.selectOnly(_db.cells)
      ..addColumns([_db.cells.id])
      ..where(_hasPrefix(_db.cells.id, prefix));
    return {for (final row in await query.get()) row.read(_db.cells.id)!};
  }

  @override
  Future<void> removeEdgesWithPrefix(String prefix) => _deleteEdges(
    (e) =>
        _hasPrefix(e.id, prefix) |
        _hasPrefix(e.fromCellId, prefix) |
        _hasPrefix(e.toCellId, prefix),
  );

  @override
  bool get storesReviewVectors => true;

  Future<Map<String, List<double>>> _reviewVectors(Set<String> ids) async {
    final rows = await (_db.select(
      _db.vectors,
    )..where((v) => v.cellId.isIn(ids))).get();
    return {
      for (final row in rows)
        row.cellId: (jsonDecode(row.vectorJson) as List)
            .map((v) => (v as num).toDouble())
            .toList(),
    };
  }

  @override
  Future<void> insertReview(
    BrainReviewBatch batch, {
    void Function()? checkCurrent,
  }) => _db.transaction(() async {
    checkCurrent?.call();
    final cells = await queryCells();
    final edges = (await _db.select(_db.edges).get())
        .map(_edgeFromRow)
        .toList();
    final vectors = await _reviewVectors(batch.ids);
    checkCurrent?.call();
    batch.validateInsert(cells, edges, vectors);
    for (final cell in batch.cells) {
      await upsertCell(cell);
      checkCurrent?.call();
    }
    for (final edge in batch.edges) {
      await upsertEdge(edge);
      checkCurrent?.call();
    }
    for (final entry in batch.vectors.entries) {
      await _db
          .into(_db.vectors)
          .insert(
            VectorsCompanion.insert(
              cellId: entry.key,
              vectorJson: jsonEncode(entry.value),
            ),
          );
      checkCurrent?.call();
    }
    batch.validateUndo(
      await queryCells(),
      (await _db.select(_db.edges).get()).map(_edgeFromRow).toList(),
      await _reviewVectors(batch.ids),
    );
    checkCurrent?.call();
  });

  @override
  Future<void> undoReview(
    BrainReviewBatch batch, {
    void Function()? checkCurrent,
  }) => _db.transaction(() async {
    checkCurrent?.call();
    final ownedRows = await (_db.select(
      _db.cells,
    )..where((c) => c.id.isIn(batch.ids))).get();
    if (ownedRows.any((row) => row.vectorJson != null)) {
      throw const BrainReviewConflict();
    }
    final cells = await queryCells();
    final edges = (await _db.select(_db.edges).get())
        .map(_edgeFromRow)
        .toList();
    final vectors = await _reviewVectors(batch.ids);
    checkCurrent?.call();
    batch.validateUndo(cells, edges, vectors);
    await _deleteEdges((e) => e.id.isIn(batch.edges.map((e) => e.id)));
    checkCurrent?.call();
    await _deleteVectors((v) => v.cellId.isIn(batch.ids));
    checkCurrent?.call();
    await _deleteCells((c) => c.id.isIn(batch.ids));
    checkCurrent?.call();
    final remainingCells = await (_db.select(
      _db.cells,
    )..where((c) => c.id.isIn(batch.ids))).get();
    final remainingEdges =
        await (_db.select(_db.edges)..where(
              (e) => e.fromCellId.isIn(batch.ids) | e.toCellId.isIn(batch.ids),
            ))
            .get();
    final remainingVectors = await _reviewVectors(batch.ids);
    if (remainingCells.isNotEmpty ||
        remainingEdges.isNotEmpty ||
        remainingVectors.isNotEmpty) {
      throw StateError('Review undo readback failed');
    }
    checkCurrent?.call();
  });

  // ---- okuma ---------------------------------------------------------------

  @override
  Future<Cell?> cellById(String id) async {
    final row = await (_db.select(
      _db.cells,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _cellFromRow(row);
  }

  @override
  Future<int> cellCount() async {
    final countExp = _db.cells.id.count();
    final query = _db.selectOnly(_db.cells)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  @override
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  }) async {
    final query = _db.select(_db.cells);
    if (domain != null) {
      query.where((t) => t.domain.equals(domain.name));
    }
    if (family != null) {
      query.where((t) => t.family.equals(family.name));
    }
    if (kind != null) {
      query.where((t) => t.kind.equals(kind));
    }
    if (since != null) {
      // since dahil: occurredAt >= since
      query.where(
        (t) => t.occurredAt.isBiggerOrEqualValue(since.millisecondsSinceEpoch),
      );
    }
    if (until != null) {
      // until hariç: occurredAt < until
      query.where(
        (t) => t.occurredAt.isSmallerThanValue(until.millisecondsSinceEpoch),
      );
    }
    query.orderBy([(t) => OrderingTerm.asc(t.occurredAt)]);
    final rows = await query.get();
    return rows.map(_cellFromRow).toList();
  }

  @override
  Future<List<Edge>> edgesOf(String cellId, {EdgeType? type}) async {
    final query = _db.select(_db.edges)
      ..where((t) => t.fromCellId.equals(cellId) | t.toCellId.equals(cellId));
    if (type != null) {
      query.where((t) => t.type.equals(type.name));
    }
    final rows = await query.get();
    return rows.map(_edgeFromRow).toList();
  }

  @override
  Future<List<Cell>> neighbors(
    String cellId, {
    int hops = 1,
    EdgeType? type,
  }) async {
    final visited = <String>{cellId};
    var frontier = <String>{cellId};
    for (var h = 0; h < hops; h++) {
      final next = <String>{};
      for (final id in frontier) {
        for (final e in await edgesOf(id, type: type)) {
          final other = e.fromCellId == id ? e.toCellId : e.fromCellId;
          if (!visited.contains(other)) {
            visited.add(other);
            next.add(other);
          }
        }
      }
      if (next.isEmpty) break;
      frontier = next;
    }
    visited.remove(cellId); // tohum hariç
    if (visited.isEmpty) return const [];

    final rows =
        await (_db.select(_db.cells)
              ..where((t) => t.id.isIn(visited))
              ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]))
            .get();
    return rows.map(_cellFromRow).toList();
  }

  @override
  Future<void> removeCell(String id) async {
    await _db.transaction(() async {
      await _deleteCells((t) => t.id.equals(id));
      await _deleteEdges(
        (t) => t.fromCellId.equals(id) | t.toCellId.equals(id),
      );
    });
  }
}
