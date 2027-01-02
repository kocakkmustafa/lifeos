/// L2-229 — the money entries of one owner (income, expense, saving,
/// investment), for every screen, writer and search that reads or writes
/// them: from the record store once the owner was handed over, else from the
/// old table `finance_transactions`.
///
/// Before the handover an entry stands twice under one id: in the table (the
/// movements: history, budget, search) and in the box `finance_daily_entries`
/// (the day's list and its sum). Afterwards it is one record, which both
/// lists read. An entry of an old build that stood in only one of the two
/// names that list in the payload field [onlyInField] and is shown there
/// alone, so that no sum changes; any new write of the whole entry shows it
/// in both. The box itself is read by `FinanceRepository` and never here.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/domain/registry/record_forms.dart';

/// One entry as the day's list shows it.
typedef DayMoneyEntry = ({FinanceTransactionData row, String? targetAssetId});

class MoneyEntryRows {
  MoneyEntryRows(AppDatabase db) : this.over(() => db);

  /// Takes the database at the first question, not before.
  MoneyEntryRows.over(this._open);

  final AppDatabase Function() _open;
  late final AppDatabase _db = _open();
  late final SingleStoreRows<$FinanceTransactionsTable, FinanceTransactionData>
  _records = SingleStoreRows(_db, _db.financeTransactions);

  static const onlyInField = 'onlyIn';

  /// [onlyInField] of an entry only the day's list shows.
  static const onlyDay = 'day';

  /// [onlyInField] of an entry the day's list does not show.
  static const onlyMovements = 'movements';

  static const targetAssetField = 'targetAssetId';

  /// Whether [owner]'s entries are records now.
  Future<bool> holds(String owner) => _records.holds(owner);

  /// The same question without the rows, for who has only the database.
  static Future<bool> holdsIn(GeneratedDatabase db, String owner) =>
      SingleStoreMarks.isOn(db, owner, SingleStoreFamily.moneyEntries);

  static Expression<bool> _shown($RecordsTable r, String notIn) =>
      CustomExpression<bool>(
        "COALESCE(json_extract(payload, '\$.$onlyInField'), '') <> '$notIn'",
      );

  /// The movements of [owner] as history, budget and search show them, in
  /// the order they were written: days [from] to [to] (both with), ids that
  /// begin with [idPrefix], the type [type], an [amount] between two bounds.
  /// Without the deleted ones, or with them, or only them.
  Future<List<FinanceTransactionData>> movements(
    String owner, {
    String? from,
    String? to,
    String? idPrefix,
    String? type,
    (double, double)? amount,
    bool deletedToo = false,
    bool onlyDeleted = false,
  }) async {
    if (await holds(owner)) {
      final rows = await _records.whole(
        owner,
        from: from,
        to: to,
        idPrefix: idPrefix,
        deletedToo: deletedToo || onlyDeleted,
        where: (r) => Expression.and([
          _shown(r, onlyDay),
          if (onlyDeleted) r.deleted,
          if (type != null)
            const CustomExpression<String>(
              "json_extract(payload, '\$.txType')",
            ).equals(type),
          if (amount case (final low, final high))
            const CustomExpression<double>(
              "json_extract(payload, '\$.amount')",
            ).isBetweenValues(low, high),
        ]),
      );
      return [for (final (row, _) in rows) row];
    }
    final query = _db.select(_db.financeTransactions)
      ..where((t) => t.ownerRef.equals(owner));
    if (onlyDeleted) {
      query.where((t) => t.deletedAt.isNotNull());
    } else if (!deletedToo) {
      query.where((t) => t.deletedAt.isNull());
    }
    if (from != null) query.where((t) => t.date.isBiggerOrEqualValue(from));
    if (to != null) query.where((t) => t.date.isSmallerOrEqualValue(to));
    if (type != null) query.where((t) => t.type.equals(type));
    if (amount case (final low, final high)) {
      query.where((t) => t.amount.isBetweenValues(low, high));
    }
    if (idPrefix != null) {
      query.where((t) => t.id.substr(1, idPrefix.length).equals(idPrefix));
    }
    return query.get();
  }

  /// The ids of the movements of [owner] that begin with [idPrefix]: the
  /// standing ones, or only the [deleted] ones.
  Future<Set<String>> movementIds(
    String owner, {
    required String idPrefix,
    bool deleted = false,
  }) async {
    if (await holds(owner)) {
      return {
        for (final r in await movements(
          owner,
          idPrefix: idPrefix,
          onlyDeleted: deleted,
        ))
          r.id,
      };
    }
    final t = _db.financeTransactions;
    final rows = _db.selectOnly(t)
      ..addColumns([t.id])
      ..where(
        t.ownerRef.equals(owner) &
            (deleted ? t.deletedAt.isNotNull() : t.deletedAt.isNull()) &
            t.id.substr(1, idPrefix.length).equals(idPrefix),
      );
    return {for (final r in await rows.get()) ?r.read(t.id)};
  }

  /// The movement [id] of [owner], deleted or not.
  Future<FinanceTransactionData?> movement(String owner, String id) async {
    if (!await holds(owner)) {
      return (_db.select(_db.financeTransactions)
            ..where((t) => t.id.equals(id) & t.ownerRef.equals(owner)))
          .getSingleOrNull();
    }
    final r = await _records.wholeById(owner, id);
    return r == null || r.$2[onlyInField] == onlyDay ? null : r.$1;
  }

  /// The standing movement [id] of [owner].
  Future<FinanceTransactionData?> standing(String owner, String id) async {
    final row = await movement(owner, id);
    return row?.deletedAt == null ? row : null;
  }

  /// Whether a movement [id] stands, whoever's it is. The old row of an owner
  /// who was handed over says nothing any more.
  Future<bool> standsForAnyone(String id) async {
    final row = await (_db.select(
      _db.financeTransactions,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    if (row != null && !await holds(row.ownerRef)) return true;
    final records =
        await (_db.select(_db.records)..where(
              (r) =>
                  r.sourceRef.isIn(
                    SingleStoreRows.sourceRefsOf('finance_transactions', id),
                  ) &
                  r.form.equals(_records.form.form) &
                  r.deleted.not() &
                  _shown(r, onlyDay),
            ))
            .get();
    return records.isNotEmpty;
  }

  /// The day's list of [owner], a handed-over one, for the days [from] to
  /// [to] (both with), in the order the box gave them: by id.
  Future<List<DayMoneyEntry>> dayList(
    String owner,
    String from,
    String to,
  ) async {
    final rows = await _records.whole(
      owner,
      from: from,
      to: to,
      where: (r) => _shown(r, onlyMovements),
    );
    return [
      for (final (row, beside) in rows)
        (row: row, targetAssetId: beside[targetAssetField] as String?),
    ]..sort((a, b) => a.row.id.compareTo(b.row.id));
  }

  /// The days the day's list of [owner], a handed-over one, has an entry on.
  Future<Set<String>> entryDays(String owner) async {
    final day = _db.records.localDay;
    final rows =
        await (_db.selectOnly(_db.records, distinct: true)
              ..addColumns([day])
              ..where(
                _db.records.ownerRef.equals(owner) &
                    _db.records.form.equals(_records.form.form) &
                    _db.records.deleted.not() &
                    _shown(_db.records, onlyMovements),
              ))
            .get();
    return {for (final r in rows) ?r.read(day)};
  }

  /// Ids of the entries of [day] of [owner], a handed-over one, whose writing
  /// was taken back by an undo: nothing but their id and day is left.
  Future<Set<String>> unmadeOn(String owner, String day) async => {
    for (final r
        in await (_db.select(_db.records)..where(
              (r) =>
                  r.ownerRef.equals(owner) &
                  r.form.equals(_records.form.form) &
                  r.localDay.equals(day) &
                  r.deleted &
                  r.payload.equals('{}'),
            ))
            .get())
      ?rowIdOfSource('finance_transactions', r.sourceRef),
  };

  /// The row under [id] in the store that counts for [owner], whoever owns
  /// it: one of another owner comes back as `''`. For a writer inside its
  /// transaction. An entry only the day's list shows counts as there.
  Future<({String ownerRef, FinanceTransactionData? row})?> taken(
    String owner,
    String id,
  ) async {
    final old = await (_db.select(
      _db.financeTransactions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (old != null && old.ownerRef != owner) {
      return (ownerRef: '', row: null);
    }
    if (await _records.othersHold(owner, id)) return (ownerRef: '', row: null);
    final row = await holds(owner) ? await _records.byId(owner, id) : old;
    return row == null ? null : (ownerRef: owner, row: row);
  }

  /// Adds the new entry [row] of [owner]; it names its id. Both lists show
  /// it from then on. In the caller's transaction.
  Future<void> insert(
    String owner,
    FinanceTransactionsCompanion row, {
    String? targetAssetId,
  }) async {
    final owned = row.copyWith(ownerRef: Value(owner));
    if (await holds(owner)) {
      await _records.insert(
        owner,
        owned,
        beside: {targetAssetField: ?targetAssetId},
      );
      return;
    }
    await _db.into(_db.financeTransactions).insert(owned);
  }

  /// Writes the whole entry [row] of [owner] over the one of its id, deleted
  /// or not, or adds it. An entry only the day's list showed is a movement
  /// from then on, as it was when its row was added to the table. In the
  /// caller's transaction.
  Future<void> put(
    String owner,
    FinanceTransactionsCompanion row, {
    String? targetAssetId,
  }) async {
    final owned = row.copyWith(ownerRef: Value(owner));
    if (await holds(owner)) {
      final was = await _records.wholeById(owner, row.id.value);
      await _records.replace(
        owner,
        owned,
        beside: {
          if (was?.$2[onlyInField] == onlyDay) onlyInField: null,
          targetAssetField: ?targetAssetId,
        },
      );
      return;
    }
    final changed =
        await (_db.update(_db.financeTransactions)..where(
              (t) => t.id.equals(row.id.value) & t.ownerRef.equals(owner),
            ))
            .write(owned);
    if (changed == 0) await _db.into(_db.financeTransactions).insert(owned);
  }

  /// Writes the columns [change] names over the entry [id] of [owner]; a
  /// deleted one only with [deletedToo]. False: there is none. An entry only
  /// the day's list shows is changed only with [dayToo].
  Future<bool> change(
    String owner,
    String id,
    FinanceTransactionsCompanion change, {
    bool deletedToo = false,
    bool dayToo = false,
  }) async {
    if (await holds(owner)) {
      final r = await _records.wholeById(owner, id);
      if (r == null || (!dayToo && r.$2[onlyInField] == onlyDay)) return false;
      return _records.update(owner, id, change, deletedToo: deletedToo);
    }
    final query = _db.update(_db.financeTransactions)
      ..where((t) => t.id.equals(id) & t.ownerRef.equals(owner));
    if (!deletedToo) query.where((t) => t.deletedAt.isNull());
    return await query.write(change) > 0;
  }

  /// Takes the entry [id] of [owner] away as if it was never made: the undo
  /// of a run puts it back with [restore].
  Future<void> unmake(String owner, String id) async {
    if (await holds(owner)) {
      await _records.put(owner, id, null);
      return;
    }
    await (_db.delete(
      _db.financeTransactions,
    )..where((t) => t.id.equals(id) & t.ownerRef.equals(owner))).go();
  }

  /// The expense [id] as the old table of [owner] last held it, for the
  /// spending of its day; null when it was none or was never there.
  Future<double?> expenseBeforeRecords(String owner, String id) async {
    final row =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.id.equals(id) & t.ownerRef.equals(owner)))
            .getSingleOrNull();
    return row?.type == 'expense' ? row!.amount : null;
  }

  /// Takes the row an entry of [owner], a handed-over one, left in the old
  /// table, with its words. Only for an erasure for good: nothing else writes
  /// that table for such an owner.
  Future<void> eraseOldRow(String owner, String id) async {
    if (!await holds(owner)) return;
    await (_db.delete(
      _db.financeTransactions,
    )..where((t) => t.id.equals(id) & t.ownerRef.equals(owner))).go();
  }

  /// Puts [row] back as it was. For the gate's undo.
  Future<void> restore(String owner, FinanceTransactionData row) async {
    if (await holds(owner)) {
      await _records.put(owner, row.id, row);
      return;
    }
    // Never over a row of somebody else with the same id: that is an error.
    await unmake(owner, row.id);
    await _db.into(_db.financeTransactions).insert(row);
  }
}
