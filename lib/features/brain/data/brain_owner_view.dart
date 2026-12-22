import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/brain_review_batch.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';

/// The raw graph as one owner sees it, for ONE session operation: maps logical
/// ids to stored rows and back (see [BrainIdScope]). Rows are read once.
final class BrainOwnerView {
  BrainOwnerView(this._repo, this.owner, this._claimant, this._checkCurrent);

  final BrainRepository _repo;
  final String owner;
  final String? _claimant;
  final void Function() _checkCurrent;
  final _rows = <String, Cell?>{};

  BrainPhysicalLookup get _lookup => BrainStore.lookupOf(_repo);

  bool sees(Cell? cell) =>
      cell != null && BrainCellOwnership.visibleTo(cell, owner, _claimant);

  String scoped(String logicalId) => BrainIdScope.scoped(owner, logicalId);

  Cell toLogical(Cell cell) =>
      cell.withId(BrainIdScope.logical(owner, cell.id));

  Future<Cell?> row(String physicalId) async {
    if (_rows.containsKey(physicalId)) return _rows[physicalId];
    final cell = await _repo.cellById(physicalId);
    _checkCurrent();
    return _rows[physicalId] = cell;
  }

  /// Visible rows stored for [logicalId], the current one first. There are two
  /// only when an old unstamped row became this owner's after the owner had
  /// already written a scoped one: the old row is then shadowed.
  Future<List<Cell>> forms(String logicalId) async {
    final own = await row(scoped(logicalId));
    // An id in this owner's scoped form names the row of ANOTHER logical id.
    final plain = BrainIdScope.isScopedFor(owner, logicalId)
        ? null
        : await row(logicalId);
    return [if (sees(own)) own!, if (sees(plain)) plain!];
  }

  Future<Cell?> current(String logicalId) async =>
      (await forms(logicalId)).firstOrNull;

  /// Visible [rows] without the shadowed ones; ids stay physical.
  Future<List<Cell>> visible(List<Cell> rows) async {
    final own = await _lookup.cellIdsWithPrefix(BrainIdScope.prefixOf(owner));
    _checkCurrent();
    return [
      for (final cell in rows)
        if (sees(cell) &&
            (BrainIdScope.isScopedFor(owner, cell.id) ||
                !own.contains(scoped(cell.id))))
          cell,
    ];
  }

  /// Physical id a write of [logicalId] goes to: never a slot whose row this
  /// owner cannot see, nor a free one that another owner's edge points at.
  /// [denyForeign] keeps the finance rule: a foreign slot refuses the write
  /// instead of letting both rows coexist.
  Future<String> cellSlot(String logicalId, {bool denyForeign = false}) async {
    final ownSlot = scoped(logicalId);
    final own = await row(ownSlot);
    if (own != null) {
      if (!sees(own)) throw const FinanceOwnerMutationDenied();
      return ownSlot;
    }
    final plain = await row(logicalId);
    final foreign = plain != null && !sees(plain);
    if (denyForeign && foreign) throw const FinanceOwnerMutationDenied();
    if (foreign || BrainIdScope.looksScoped(logicalId)) return ownSlot;
    if (plain != null) return logicalId;
    // Free slot: go where this owner's early edges already point.
    if ((await _repo.edgesOf(ownSlot)).isNotEmpty) return ownSlot;
    for (final edge in await _repo.edgesOf(logicalId)) {
      if (!await ownsEdge(edge)) return ownSlot;
    }
    return logicalId;
  }

  /// Edges carry no owner stamp: an edge is this owner's when it touches a
  /// cell the owner sees (or an own scoped id) and nothing foreign. An id with
  /// no row and no owner in it decides nothing.
  Future<bool> ownsEdge(Edge edge) async {
    var own = false;
    for (final id in [edge.fromCellId, edge.toCellId]) {
      final cell = await row(id);
      if (cell != null ? sees(cell) : BrainIdScope.isScopedFor(owner, id)) {
        own = true;
      } else if (cell != null || BrainIdScope.looksScoped(id)) {
        return false;
      }
    }
    return own;
  }

  Future<String> edgeSlot(String logicalId) async {
    final ownSlot = scoped(logicalId);
    if (BrainIdScope.looksScoped(logicalId)) return ownSlot;
    if (await _lookup.edgeById(ownSlot) != null) return ownSlot;
    final plain = await _lookup.edgeById(logicalId);
    return plain == null || await ownsEdge(plain) ? logicalId : ownSlot;
  }

  /// Stored id an edge of this owner uses for a cell. A cell not written yet
  /// gets the scoped id, so another owner's later row can never catch the edge.
  Future<String> endpoint(String logicalId) async =>
      (await current(logicalId))?.id ?? scoped(logicalId);

  Future<List<Edge>> edgesOf(String logicalId, {EdgeType? type}) async {
    final found = <String, Edge>{};
    for (final cell in await forms(logicalId)) {
      for (final edge in await _repo.edgesOf(cell.id, type: type)) {
        if (!await ownsEdge(edge)) continue;
        final id = BrainIdScope.logical(owner, edge.id);
        // Same two-forms rule as for cells: the scoped edge is the current one.
        if (found.containsKey(id) && id == edge.id) continue;
        found[id] = edge.withIds(
          id: id,
          fromCellId: BrainIdScope.logical(owner, edge.fromCellId),
          toCellId: BrainIdScope.logical(owner, edge.toCellId),
        );
      }
    }
    _checkCurrent();
    return found.values.toList();
  }

  /// The walk happens on logical ids and never passes through a hidden cell.
  Future<List<Cell>> neighbors(
    String logicalId, {
    required int hops,
    EdgeType? type,
  }) async {
    final visited = {logicalId};
    final cells = <Cell>[];
    var frontier = {logicalId};
    for (var h = 0; h < hops && frontier.isNotEmpty; h++) {
      final next = <String>{};
      for (final id in frontier) {
        for (final edge in await edgesOf(id, type: type)) {
          final other = edge.fromCellId == id ? edge.toCellId : edge.fromCellId;
          if (!visited.add(other)) continue;
          final cell = await current(other);
          if (cell == null) continue;
          next.add(other);
          cells.add(toLogical(cell));
        }
      }
      frontier = next;
    }
    return cells..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  }

  /// [batch] under stored ids. Insert and undo use the same rules, so an undo
  /// finds exactly the rows its insert wrote.
  Future<BrainReviewBatch> toPhysical(BrainReviewBatch batch) async {
    final slots = {for (final id in batch.ids) id: await cellSlot(id)};
    return BrainReviewBatch(
      cells: [for (final cell in batch.cells) cell.withId(slots[cell.id]!)],
      edges: [
        for (final edge in batch.edges)
          edge.withIds(
            id: await edgeSlot(edge.id),
            fromCellId: slots[edge.fromCellId]!,
            toCellId: slots[edge.toCellId] ?? await endpoint(edge.toCellId),
          ),
      ],
      vectors: {
        for (final entry in batch.vectors.entries)
          slots[entry.key]!: entry.value,
      },
      sees: sees,
    );
  }
}
