/// L2-073 — the subscription port of the story over the subscriptions table
/// the subscriptions screen reads. Reads serve the signed-in owner only
/// (subscriptions, bills and rents; no salary); the write runs inside the
/// gate's transaction, and the subscription family of L2-043 puts the row
/// back on undo. An expected renewal is a row, never a money movement.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show fromMinor;
import 'package:lifeos/application/story/kinds/finance_story_words.dart'
    show StoryRowEditor;
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';

/// The kinds of a recurring row the story reads (an income row is none).
const _kinds = ['subscription', 'bill', 'rent'];

class DriftFinanceSubscriptionPort
    implements FinanceSubscriptionPort, StoryRowEditor<SubscriptionRecord> {
  DriftFinanceSubscriptionPort(
    this._db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now,
       _records = SingleStoreRows(_db, _db.subscriptions);

  final AppDatabase _db;
  final String Function() _scope;
  final DateTime Function() _clock;

  /// The rows of an owner that was handed over to the record store (L2-229).
  final SingleStoreRows<$SubscriptionsTable, SubscriptionData> _records;

  Expression<bool> _active($SubscriptionsTable t, OwnerAtWrite o) =>
      t.deletedAt.isNull() &
      t.kind.isIn(_kinds) &
      t.txType.equals('expense') &
      t.ownerRef.equals(o.ownerRef);

  /// The same choice as [_active], for a row that is a record.
  static bool _told(SubscriptionData r) =>
      _kinds.contains(r.kind) && r.txType == 'expense';

  Future<List<SubscriptionData>> _rows(OwnerAtWrite o) async =>
      await _records.holds(o.ownerRef)
      ? [
          for (final r in await _records.active(o.ownerRef))
            if (_told(r)) r,
        ]
      : (selectOf(
          _db,
          o,
          _db.subscriptions,
        )..where((t) => _active(t, o))).get();

  /// Writes [to] over the owner's active row [id] (in [currency], when one is
  /// named: a saved amount is never put under another currency).
  Future<void> _change(
    OwnerAtWrite o,
    String id,
    SubscriptionsCompanion to, {
    String? currency,
  }) async {
    if (await _records.holds(o.ownerRef)) {
      final done = await _records.update(
        o.ownerRef,
        id,
        to,
        when: (r) => _told(r) && (currency == null || r.currency == currency),
      );
      if (!done) throw const FinanceStoryRowGone();
      return;
    }
    final n =
        await (updateOf(_db, o, _db.subscriptions)..where(
              (t) =>
                  t.id.equals(id) &
                  (currency == null
                      ? const Constant(true)
                      : t.currency.equals(currency)) &
                  _active(t, o),
            ))
            .write(to);
    if (n != 1) throw const FinanceStoryRowGone();
  }

  @override
  Future<List<SubscriptionRecord>> subscriptions(String ownerRef) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final rows = await _rows(o);
    return [
      for (final r in rows)
        SubscriptionRecord(
          id: r.id,
          name: r.title,
          amount: savedMoney(r.amount, r.currency),
          period: r.period,
          nextDate: r.nextChargeDate,
        ),
    ];
  }

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    SubscriptionRecord row, {
    required bool create,
  }) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final now = _clock().toUtc();
    final amount = fromMinor(row.amount.minor, row.amount.currency);
    if (create) {
      // Kind subscription, an expense, the table's default category: none
      // is guessed.
      final made = SubscriptionsCompanion.insert(
        id: recordId,
        ownerRef: Value(o.ownerRef),
        title: row.name,
        amount: amount,
        period: Value(row.period),
        nextChargeDate: Value(row.nextDate),
        currency: Value(row.amount.currency),
        kind: const Value('subscription'),
        txType: const Value('expense'),
        createdAt: now,
        updatedAt: now,
      );
      if (await _records.holds(o.ownerRef)) {
        await _records.insert(o.ownerRef, made);
      } else {
        await _db.into(_db.subscriptions).insert(made);
      }
      return;
    }
    // Amount, period and a told next day only, in the row's own currency;
    // name, category and kind stay.
    await _change(
      o,
      recordId,
      SubscriptionsCompanion(
        amount: Value(amount),
        period: Value(row.period),
        nextChargeDate: row.nextDate == null
            ? const Value.absent()
            : Value(row.nextDate),
        updatedAt: Value(now),
      ),
      currency: row.amount.currency,
    );
  }

  /// L2-080 — a correction asked in the history: every told value of the
  /// row, by its id. An amount that did not change stays exactly as saved.
  @override
  Future<void> amend(
    String ownerRef,
    String recordId,
    SubscriptionRecord row,
  ) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final old = (await subscriptions(
      ownerRef,
    )).where((r) => r.id == recordId).firstOrNull;
    if (old == null) throw const FinanceStoryRowGone();
    await _change(
      o,
      recordId,
      SubscriptionsCompanion(
        title: Value(row.name),
        amount: row.amount == old.amount
            ? const Value.absent()
            : Value(fromMinor(row.amount.minor, row.amount.currency)),
        period: Value(row.period),
        nextChargeDate: Value(row.nextDate),
        updatedAt: Value(_clock().toUtc()),
      ),
      currency: row.amount.currency,
    );
  }

  @override
  Future<void> remove(String ownerRef, String recordId) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final now = _clock().toUtc();
    await _change(
      o,
      recordId,
      SubscriptionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
