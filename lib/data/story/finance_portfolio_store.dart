/// L2-079 — the portfolio port of the story over the assets table the
/// portfolio screen reads, kept in the owner's finance profile currency (the
/// table has no currency of its own). Reads serve the signed-in owner only;
/// the write runs inside the gate's transaction, and the asset family of
/// L2-043 puts the row back on undo. Only the person's own numbers are kept:
/// no price is looked up.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart'
    show StoryRowEditor;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';

class DriftFinancePortfolioPort
    implements FinancePortfolioPort, StoryRowEditor<PortfolioRecord> {
  DriftFinancePortfolioPort(
    this._db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now,
       _records = SingleStoreRows(_db, _db.assets);

  final AppDatabase _db;
  final String Function() _scope;
  final DateTime Function() _clock;

  /// The rows of an owner that was handed over to the record store (L2-229).
  final SingleStoreRows<$AssetsTable, AssetData> _records;

  Expression<bool> _active($AssetsTable t, OwnerAtWrite o) =>
      t.deletedAt.isNull() & t.ownerRef.equals(o.ownerRef);

  /// Writes [to] over the owner's active row [id].
  Future<void> _change(OwnerAtWrite o, String id, AssetsCompanion to) async {
    final done = await _records.holds(o.ownerRef)
        ? await _records.update(o.ownerRef, id, to)
        : await (updateOf(
                _db,
                o,
                _db.assets,
              )..where((t) => t.id.equals(id) & _active(t, o))).write(to) ==
              1;
    if (!done) throw const FinanceStoryRowGone();
  }

  @override
  Future<String?> currency(String ownerRef) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final rows =
        await (selectOf(_db, o, _db.financeProfiles)
              ..where(
                (t) => t.deletedAt.isNull() & t.ownerRef.equals(o.ownerRef),
              )
              ..limit(1))
            .get();
    // Without a profile the finance screens keep every value in USD.
    return rows.isEmpty ? 'USD' : rows.single.currency;
  }

  @override
  Future<List<PortfolioRecord>> holdings(String ownerRef) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final rows = await _records.holds(o.ownerRef)
        ? await _records.active(o.ownerRef)
        : await (selectOf(
            _db,
            o,
            _db.assets,
          )..where((t) => _active(t, o))).get();
    return [
      for (final r in rows)
        PortfolioRecord(
          id: r.id,
          name: r.assetName,
          type: r.assetType,
          quantity: r.quantity,
          unitPrice: r.avgPrice,
          value: r.currentValueOverride,
        ),
    ];
  }

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    PortfolioRecord row, {
    required bool create,
  }) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final now = _clock().toUtc();
    if (create) {
      final made = AssetsCompanion.insert(
        id: recordId,
        ownerRef: Value(o.ownerRef),
        assetName: row.name,
        assetType: row.type,
        quantity: Value(row.quantity),
        avgPrice: Value(row.unitPrice),
        currentValueOverride: Value(row.value),
        createdAt: now,
        updatedAt: now,
      );
      if (await _records.holds(o.ownerRef)) {
        await _records.insert(o.ownerRef, made);
      } else {
        await _db.into(_db.assets).insert(made);
      }
      return;
    }
    // Quantity, unit price and value only; name and type stay.
    await _change(
      o,
      recordId,
      AssetsCompanion(
        quantity: Value(row.quantity),
        avgPrice: Value(row.unitPrice),
        currentValueOverride: Value(row.value),
        updatedAt: Value(now),
      ),
    );
  }

  /// L2-080 — a correction asked in the history: every told value of the
  /// row, by its id. An amount that did not change stays exactly as saved.
  @override
  Future<void> amend(
    String ownerRef,
    String recordId,
    PortfolioRecord row,
  ) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    await _change(
      o,
      recordId,
      AssetsCompanion(
        assetName: Value(row.name),
        quantity: Value(row.quantity),
        avgPrice: Value(row.unitPrice),
        currentValueOverride: Value(row.value),
        updatedAt: Value(_clock().toUtc()),
      ),
    );
  }

  @override
  Future<void> remove(String ownerRef, String recordId) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final now = _clock().toUtc();
    await _change(
      o,
      recordId,
      AssetsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
