import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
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
  /// owner cannot see. [denyForeign] keeps the finance rule: a foreign slot
  /// refuses the write instead of letting both rows coexist.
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
    return logicalId;
  }
}
