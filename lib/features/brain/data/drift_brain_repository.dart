import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// Kalıcı [BrainRepository] — AYRI [BrainDatabase] (düz Drift, şifresiz) ile
/// destekli. Bellek-içi implementasyonla AYNI sözleşmeyi uygular → üst katman
/// (GraphRAG, servisler) hiç değişmeden bu impl'e geçebilir.
///
/// Enum'lar `.name` (TEXT) olarak saklanır, `.values.byName` ile çözülür.
/// `data` Map'i ve embedding List'i JSON string olarak tutulur (dart:convert).
class DriftBrainRepository implements BrainRepository {
  DriftBrainRepository(this._db);

  final BrainDatabase _db;

  // ---- satır ↔ domain eşlemeleri -------------------------------------------

  Cell _cellFromRow(CellRow row) => Cell(
        id: row.id,
        family: CellFamily.values.byName(row.family),
        domain: LifeDomain.values.byName(row.domain),
        kind: row.kind,
        label: row.label,
        occurredAt:
            DateTime.fromMillisecondsSinceEpoch(row.occurredAt, isUtc: true),
        recordedAt:
            DateTime.fromMillisecondsSinceEpoch(row.recordedAt, isUtc: true),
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
    await _db.into(_db.cells).insertOnConflictUpdate(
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
    await _db.into(_db.edges).insertOnConflictUpdate(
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

  // ---- okuma ---------------------------------------------------------------

  @override
  Future<Cell?> cellById(String id) async {
    final row = await (_db.select(_db.cells)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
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
          (t) => t.occurredAt.isBiggerOrEqualValue(since.millisecondsSinceEpoch));
    }
    if (until != null) {
      // until hariç: occurredAt < until
      query.where(
          (t) => t.occurredAt.isSmallerThanValue(until.millisecondsSinceEpoch));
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

    final rows = await (_db.select(_db.cells)
          ..where((t) => t.id.isIn(visited))
          ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]))
        .get();
    return rows.map(_cellFromRow).toList();
  }

  @override
  Future<void> removeCell(String id) async {
    await _db.transaction(() async {
      await (_db.delete(_db.cells)..where((t) => t.id.equals(id))).go();
      await (_db.delete(_db.edges)
            ..where((t) => t.fromCellId.equals(id) | t.toCellId.equals(id)))
          .go();
    });
  }
}
