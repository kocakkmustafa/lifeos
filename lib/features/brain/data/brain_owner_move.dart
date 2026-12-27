import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';

/// What moving one owner's cells to another owner changes in the stored graph.
/// Every id here is a physical (stored) one.
final class BrainOwnerMovePlan {
  const BrainOwnerMovePlan({
    this.cells = const {},
    this.erasedCells = const {},
    this.edges = const {},
    this.keptCells = 0,
    this.versions = const {},
  });

  /// Stored id -> the same cell under its new id and new owner.
  final Map<String, Cell> cells;

  /// Cells an unfinished erase of the old owner still has to remove, mapped to
  /// their logical id. They are deleted, never moved.
  final Map<String, String> erasedCells;

  /// Stored id -> the edge under its new ids; null: the relation ends here
  /// because its other cell does not move.
  final Map<String, Edge?> edges;

  /// Cells that stay because the new owner already has one with the same id.
  final int keptCells;

  /// Stored id of each moving cell -> [brainCellVersion] of what the old owner
  /// had, before anything of the new owner was joined to it.
  final Map<String, String> versions;
}

/// What an unfinished erase of the old owner makes of a cell (logical id):
/// null when the cell must go, the corrected cell otherwise.
typedef BrainPendingErase = Cell? Function(Cell cell);

/// Fingerprint of what a cell says, without its id and owner. Two writes under
/// the same id differ here even when both carry the same dates.
String brainCellVersion(Cell cell) {
  Object? plain(Object? value) => switch (value) {
    final num n => n.toDouble(),
    final Map<Object?, Object?> map => {
      for (final key in map.keys.map((k) => '$k').toList()..sort())
        key: plain(map[key]),
    },
    final List<Object?> list => [for (final item in list) plain(item)],
    _ => value,
  };
  final text = jsonEncode([
    cell.family.name,
    cell.domain.name,
    cell.kind,
    cell.label,
    cell.occurredAt.millisecondsSinceEpoch,
    cell.recordedAt.millisecondsSinceEpoch,
    cell.provenance.name,
    cell.confidence,
    plain({...cell.data}..remove(BrainCellOwnership.ownerKey)),
  ]);
  return sha256.convert(utf8.encode(text)).toString();
}

/// A raw repository that applies an owner move in ONE step: after a crash
/// either nothing or everything has moved.
abstract interface class BrainOwnerMoveStorage {
  /// Reads all cells and edges, lets [plan] decide and applies the result.
  /// [onApplied] runs inside the same step, for a vector store kept elsewhere.
  Future<BrainOwnerMovePlan> applyOwnerMove(
    BrainOwnerMovePlan Function(List<Cell> cells, List<Edge> edges) plan, {
    void Function(BrainOwnerMovePlan plan)? onApplied,
  });
}

/// Pure decision, no storage access.
///
/// Finance cells follow the finance store and never move here. A cell whose id
/// the new owner already uses stays with the old owner: nothing is overwritten
/// and nothing is deleted. Moved rows always get the new owner's scoped id, so
/// they cannot meet a row of a third owner.
///
/// [eligible] sees a cell under its stored id, as [pendingErase] leaves it.
BrainOwnerMovePlan planBrainOwnerMove({
  required List<Cell> cells,
  required List<Edge> edges,
  required String from,
  required String to,
  required String? legacyClaimant,
  BrainPendingErase? pendingErase,
  bool Function(Cell cell)? eligible,
}) {
  final rows = {for (final cell in cells) cell.id: cell};
  bool seenBy(String owner, Cell? cell) =>
      cell != null && BrainCellOwnership.visibleTo(cell, owner, legacyClaimant);

  /// The new owner's row for a logical id, whatever form it is stored in.
  String? existing(String logicalId) {
    final scoped = BrainIdScope.scoped(to, logicalId);
    if (rows.containsKey(scoped)) return scoped;
    return seenBy(to, rows[logicalId]) ? logicalId : null;
  }

  final moved = <String, Cell>{};
  final versions = <String, String>{};
  final erased = <String, String>{};
  final kept = <String, String>{};
  for (final cell in cells) {
    if (!seenBy(from, cell) || BrainFinanceOwnership.isFinanceCell(cell)) {
      continue;
    }
    final logicalId = BrainIdScope.logical(from, cell.id);
    // An old row shadowed by a newer one of the same owner is not shown to
    // that owner; it is not moved either.
    if (logicalId == cell.id &&
        rows.containsKey(BrainIdScope.scoped(from, logicalId))) {
      continue;
    }
    final settled = pendingErase == null
        ? cell
        : pendingErase(cell.withId(logicalId));
    if (settled == null) {
      erased[cell.id] = logicalId;
      continue;
    }
    if (eligible != null && !eligible(settled.withId(cell.id))) {
      continue;
    }
    final taken = existing(logicalId);
    // L2-100: the account's water day holds only what stories said, and the
    // guest's entries came along: one day, both amounts, no story twice.
    // L2-156: the other added-up days too.
    final joined = kStorySumKinds.contains(logicalId.split(':').first)
        ? joinStoryWater(settled, rows[taken])
        : null;
    if (joined != null) {
      versions[cell.id] = brainCellVersion(settled);
      erased[taken!] = logicalId;
      moved[cell.id] = joined
          .withId(BrainIdScope.scoped(to, logicalId))
          .copyWith(data: {...joined.data, BrainCellOwnership.ownerKey: to});
      continue;
    }
    if (taken != null) {
      kept[cell.id] = taken;
      continue;
    }
    versions[cell.id] = brainCellVersion(settled);
    moved[cell.id] = settled
        .withId(BrainIdScope.scoped(to, logicalId))
        .copyWith(data: {...settled.data, BrainCellOwnership.ownerKey: to});
  }

  return BrainOwnerMovePlan(
    cells: moved,
    erasedCells: erased,
    edges: _planEdges(edges, rows, moved, erased, kept, from, to, seenBy),
    keptCells: kept.length,
    versions: versions,
  );
}

Map<String, Edge?> _planEdges(
  List<Edge> edges,
  Map<String, Cell> rows,
  Map<String, Cell> moved,
  Map<String, String> erased,
  Map<String, String> kept,
  String from,
  String to,
  bool Function(String owner, Cell? cell) seenBy,
) {
  bool leaves(Edge e) =>
      moved.containsKey(e.fromCellId) || moved.containsKey(e.toCellId);
  bool ownedByTarget(Edge e) => [e.fromCellId, e.toCellId].every((id) {
    final row = rows[id];
    return row != null ? seenBy(to, row) : BrainIdScope.isScopedFor(to, id);
  });

  final out = <String, Edge?>{};
  final taken = {
    for (final e in edges)
      if (!leaves(e)) e.id: e,
  };

  /// Where an endpoint of a moving edge points afterwards; null: nowhere.
  String? target(String id, Edge edge) {
    if (moved[id] case final cell?) return cell.id;
    if (erased.containsKey(id)) return null;
    // The other cell stayed because the account has its own: the relation is
    // kept on that one. A similarity was computed from the old content.
    if (kept[id] case final own?) {
      return edge.type == EdgeType.semantic ? null : own;
    }
    if (rows.containsKey(id)) return null;
    // No cell yet: the edge waits for it under the new owner.
    if (BrainIdScope.looksScoped(id) && !BrainIdScope.isScopedFor(from, id)) {
      return null;
    }
    return BrainIdScope.scoped(to, BrainIdScope.logical(from, id));
  }

  for (final edge in edges) {
    if (!leaves(edge)) continue;
    final a = target(edge.fromCellId, edge);
    final b = target(edge.toCellId, edge);
    if (a == null || b == null) {
      out[edge.id] = null;
      continue;
    }
    bool same(Edge other) =>
        other.fromCellId == a && other.toCellId == b && other.type == edge.type;
    final logicalId = BrainIdScope.logical(from, edge.id);
    var id = BrainIdScope.scoped(to, logicalId);
    final plain = taken[logicalId];
    var clash =
        taken[id] ?? (plain != null && ownedByTarget(plain) ? plain : null);
    for (var n = 2; clash != null && !same(clash); n++) {
      id = BrainIdScope.scoped(to, '$logicalId~$n');
      clash = taken[id];
    }
    if (clash != null) {
      out[edge.id] = null; // the account already has this very relation
      continue;
    }
    out[edge.id] = taken[id] = edge.withIds(id: id, fromCellId: a, toCellId: b);
  }
  return out;
}
