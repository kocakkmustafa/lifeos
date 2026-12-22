import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_owner_move.dart';
import 'package:lifeos/features/brain/domain/brain_review_batch.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// Saf bellek-içi [BrainRepository] — test + erken MVP + GraphRAG mantığını
/// gerçek DB olmadan doğrulamak için. Kalıcı (Drift+ObjectBox) implementasyon
/// AYNI arayüzü uygular, böylece üst katman hiç değişmez.
class InMemoryBrainRepository
    implements
        BrainRepository,
        BrainReviewRepository,
        BrainPhysicalLookup,
        BrainOwnerMoveStorage {
  final Map<String, Cell> _cells = {};
  final Map<String, Edge> _edges = {};
  final Map<String, List<double>> _reviewVectors = {};

  void clear() {
    _cells.clear();
    _edges.clear();
    _reviewVectors.clear();
  }

  @override
  Future<Edge?> edgeById(String id) async => _edges[id];

  @override
  Future<Set<String>> cellIdsWithPrefix(String prefix) async =>
      _cells.keys.where((id) => id.startsWith(prefix)).toSet();

  @override
  Future<void> removeEdgesWithPrefix(String prefix) async => _edges.removeWhere(
    (id, e) =>
        id.startsWith(prefix) ||
        e.fromCellId.startsWith(prefix) ||
        e.toCellId.startsWith(prefix),
  );

  @override
  bool get storesReviewVectors => false; // Separate in-memory search cache.
  @override
  Future<void> insertReview(
    BrainReviewBatch batch, {
    void Function()? checkCurrent,
  }) async {
    checkCurrent?.call();
    batch.validateInsert(
      _cells.values.toList(),
      _edges.values.toList(),
      _reviewVectors,
    );
    // No await inside validation+mutation: one event-loop turn.
    _cells.addAll({for (final cell in batch.cells) cell.id: cell});
    _edges.addAll({for (final edge in batch.edges) edge.id: edge});
    _reviewVectors.addAll(batch.vectors);
  }

  @override
  Future<void> undoReview(
    BrainReviewBatch batch, {
    void Function()? checkCurrent,
  }) async {
    checkCurrent?.call();
    batch.validateUndo(
      _cells.values.toList(),
      _edges.values.toList(),
      _reviewVectors,
    );
    for (final id in batch.ids) {
      _cells.remove(id);
      _reviewVectors.remove(id);
    }
    for (final edge in batch.edges) {
      _edges.remove(edge.id);
    }
  }

  @override
  Future<BrainOwnerMovePlan> applyOwnerMove(
    BrainOwnerMovePlan Function(List<Cell> cells, List<Edge> edges) plan, {
    void Function(BrainOwnerMovePlan plan)? onApplied,
  }) async {
    // No await: one event-loop turn.
    final change = plan(_cells.values.toList(), _edges.values.toList());
    change.edges.keys.forEach(_edges.remove);
    for (final id in change.erasedCells.keys) {
      _cells.remove(id);
      _reviewVectors.remove(id);
      _edges.removeWhere((_, e) => e.fromCellId == id || e.toCellId == id);
    }
    for (final entry in change.cells.entries) {
      _cells.remove(entry.key);
      _cells[entry.value.id] = entry.value;
      final vector = _reviewVectors.remove(entry.key);
      if (vector != null) _reviewVectors[entry.value.id] = vector;
    }
    for (final edge in change.edges.values.nonNulls) {
      _edges[edge.id] = edge;
    }
    onApplied?.call(change);
    return change;
  }

  @override
  Future<void> upsertCell(Cell cell) async {
    _cells[cell.id] = cell;
  }

  @override
  Future<void> upsertEdge(Edge edge) async {
    _edges[edge.id] = edge;
  }

  @override
  Future<Cell?> cellById(String id) async => _cells[id];

  @override
  Future<int> cellCount() async => _cells.length;

  @override
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  }) async {
    return _cells.values.where((c) {
      if (domain != null && c.domain != domain) return false;
      if (family != null && c.family != family) return false;
      if (kind != null && c.kind != kind) return false;
      if (since != null && c.occurredAt.isBefore(since)) return false;
      if (until != null && !c.occurredAt.isBefore(until)) return false;
      return true;
    }).toList()..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  }

  @override
  Future<List<Edge>> edgesOf(String cellId, {EdgeType? type}) async {
    return _edges.values
        .where(
          (e) =>
              (e.fromCellId == cellId || e.toCellId == cellId) &&
              (type == null || e.type == type),
        )
        .toList();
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
    return visited.map((id) => _cells[id]).whereType<Cell>().toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  }

  @override
  Future<void> removeCell(String id) async {
    _cells.remove(id);
    _reviewVectors.remove(id);
    _edges.removeWhere((_, e) => e.fromCellId == id || e.toCellId == id);
  }
}
