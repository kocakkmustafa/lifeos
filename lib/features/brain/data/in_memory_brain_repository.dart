import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// Saf bellek-içi [BrainRepository] — test + erken MVP + GraphRAG mantığını
/// gerçek DB olmadan doğrulamak için. Kalıcı (Drift+ObjectBox) implementasyon
/// AYNI arayüzü uygular, böylece üst katman hiç değişmez.
class InMemoryBrainRepository implements BrainRepository {
  final Map<String, Cell> _cells = {};
  final Map<String, Edge> _edges = {};

  void clear() {
    _cells.clear();
    _edges.clear();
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
    }).toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  }

  @override
  Future<List<Edge>> edgesOf(String cellId, {EdgeType? type}) async {
    return _edges.values
        .where((e) =>
            (e.fromCellId == cellId || e.toCellId == cellId) &&
            (type == null || e.type == type))
        .toList();
  }

  @override
  Future<List<Cell>> neighbors(String cellId, {int hops = 1, EdgeType? type}) async {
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
    return visited
        .map((id) => _cells[id])
        .whereType<Cell>()
        .toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  }

  @override
  Future<void> removeCell(String id) async {
    _cells.remove(id);
    _edges.removeWhere((_, e) => e.fromCellId == id || e.toCellId == id);
  }
}
