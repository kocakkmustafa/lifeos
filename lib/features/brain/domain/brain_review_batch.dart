import 'dart:convert';
import 'package:lifeos/features/brain/domain/cell.dart';

/// Optional atomic capability; unsupported repositories must fail closed.
abstract interface class BrainReviewRepository {
  bool get storesReviewVectors;
  Future<void> insertReview(
    BrainReviewBatch batch, {
    void Function()? checkCurrent,
  });
  Future<void> undoReview(
    BrainReviewBatch batch, {
    void Function()? checkCurrent,
  });
}

class BrainReviewConflict implements Exception {
  const BrainReviewConflict();
}

Object? _freeze(Object? value) {
  if (value is Map) {
    return Map<String, Object?>.unmodifiable({
      for (final entry in value.entries)
        entry.key as String: _freeze(entry.value),
    });
  }
  if (value is List) return List<Object?>.unmodifiable(value.map(_freeze));
  return value;
}

Object? _ordered(Object? value) {
  if (value is Map) {
    final keys = value.keys.cast<String>().toList()..sort();
    return {for (final key in keys) key: _ordered(value[key])};
  }
  if (value is List) return value.map(_ordered).toList();
  return value;
}

String reviewCellSnapshot(Cell cell) => jsonEncode([
  cell.id,
  cell.family.name,
  cell.domain.name,
  cell.kind,
  cell.label,
  cell.occurredAt.millisecondsSinceEpoch,
  cell.recordedAt.millisecondsSinceEpoch,
  cell.provenance.name,
  cell.confidence,
  _ordered(cell.data),
]);
String reviewEdgeSnapshot(Edge edge) => jsonEncode([
  edge.id,
  edge.fromCellId,
  edge.toCellId,
  edge.type.name,
  edge.weight,
  edge.confidence,
  edge.provenance.name,
  edge.rationale,
  edge.validFrom?.millisecondsSinceEpoch,
  edge.validTo?.millisecondsSinceEpoch,
]);

/// An immutable receipt for NEW reviewed cells. Existing records are never
/// replaced. Production stores cells, owned edges and vectors in one transaction.
class BrainReviewBatch {
  BrainReviewBatch({
    required List<Cell> cells,
    List<Edge> edges = const [],
    Map<String, List<double>> vectors = const {},
    this.sees,
  }) : cells = List.unmodifiable(
         cells.map(
           (c) => c.copyWith(data: _freeze(c.data) as Map<String, Object?>),
         ),
       ),
       edges = List.unmodifiable(edges),
       vectors = Map.unmodifiable(
         vectors.map(
           (id, vector) => MapEntry(id, List<double>.unmodifiable(vector)),
         ),
       ) {
    if (this.cells.isEmpty ||
        ids.length != this.cells.length ||
        this.edges.map((e) => e.id).toSet().length != this.edges.length ||
        this.cells.any(
          (c) =>
              c.family != CellFamily.measurement ||
              c.occurredAt.millisecondsSinceEpoch != day.millisecondsSinceEpoch,
        ) ||
        this.vectors.entries.any(
          (v) =>
              !ids.contains(v.key) ||
              v.value.isEmpty ||
              v.value.any((n) => !n.isFinite),
        ) ||
        this.edges.any((e) => !ids.contains(e.fromCellId))) {
      throw ArgumentError('Invalid reviewed batch');
    }
  }
  final List<Cell> cells;
  final List<Edge> edges;
  final Map<String, List<double>> vectors;

  /// Whose cells count for the one-cell-per-day-and-kind rule (null: all).
  /// Another account's cell of the same day must not block this one.
  final bool Function(Cell cell)? sees;
  Set<String> get ids => cells.map((c) => c.id).toSet();
  DateTime get day => cells.first.occurredAt;
  DateTime get until => day.isUtc
      ? DateTime.utc(day.year, day.month, day.day + 1)
      : DateTime(day.year, day.month, day.day + 1);

  void validateInsert(
    List<Cell> currentCells,
    List<Edge> currentEdges,
    Map<String, List<double>> currentVectors,
  ) {
    final kinds = cells.map((c) => c.kind).toSet();
    if (kinds.length != cells.length ||
        currentCells.any(
          (c) =>
              ids.contains(c.id) ||
              (c.family == CellFamily.measurement &&
                  kinds.contains(c.kind) &&
                  (sees?.call(c) ?? true) &&
                  !c.occurredAt.isBefore(day) &&
                  c.occurredAt.isBefore(until)),
        ) ||
        currentEdges.any(
          (e) =>
              edges.any((owned) => owned.id == e.id) ||
              ids.contains(e.fromCellId) ||
              ids.contains(e.toCellId),
        ) ||
        currentVectors.keys.any(ids.contains) ||
        edges.any(
          (e) =>
              !ids.contains(e.toCellId) &&
              !currentCells.any((c) => c.id == e.toCellId),
        )) {
      throw const BrainReviewConflict();
    }
  }

  void validateUndo(
    List<Cell> currentCells,
    List<Edge> currentEdges,
    Map<String, List<double>> currentVectors,
  ) {
    final actual = {for (final c in currentCells) c.id: reviewCellSnapshot(c)};
    for (final cell in cells) {
      if (actual[cell.id] != reviewCellSnapshot(cell) ||
          jsonEncode(currentVectors[cell.id]) != jsonEncode(vectors[cell.id])) {
        throw const BrainReviewConflict();
      }
    }
    final incident =
        currentEdges
            .where(
              (e) => ids.contains(e.fromCellId) || ids.contains(e.toCellId),
            )
            .map(reviewEdgeSnapshot)
            .toList()
          ..sort();
    final expected = edges.map(reviewEdgeSnapshot).toList()..sort();
    if (jsonEncode(incident) != jsonEncode(expected)) {
      throw const BrainReviewConflict();
    }
  }
}
