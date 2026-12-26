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
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final String Function() _scope;
  final DateTime Function() _clock;

  Expression<bool> _active($SubscriptionsTable t, OwnerAtWrite o) =>
      t.deletedAt.isNull() &
      t.kind.isIn(_kinds) &
      t.txType.equals('expense') &
      t.ownerRef.equals(o.ownerRef);

  @override
  Future<List<SubscriptionRecord>> subscriptions(String ownerRef) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final rows = await (selectOf(
      _db,
      o,
      _db.subscriptions,
    )..where((t) => _active(t, o))).get();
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
      await _db
          .into(_db.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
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
            ),
          );
      return;
    }
    // Amount, period and a told next day only, in the row's own currency;
    // name, category and kind stay.
    final n =
        await (updateOf(_db, o, _db.subscriptions)..where(
              (t) =>
                  t.id.equals(recordId) &
                  t.currency.equals(row.amount.currency) &
                  _active(t, o),
            ))
            .write(
              SubscriptionsCompanion(
                amount: Value(amount),
                period: Value(row.period),
                nextChargeDate: row.nextDate == null
                    ? const Value.absent()
                    : Value(row.nextDate),
                updatedAt: Value(now),
              ),
            );
    if (n != 1) throw const FinanceStoryRowGone();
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
    final n =
        await (updateOf(_db, o, _db.subscriptions)..where(
              (t) =>
                  t.id.equals(recordId) &
                  t.currency.equals(row.amount.currency) &
                  _active(t, o),
            ))
            .write(
              SubscriptionsCompanion(
                title: Value(row.name),
                amount: row.amount == old.amount
                    ? const Value.absent()
                    : Value(fromMinor(row.amount.minor, row.amount.currency)),
                period: Value(row.period),
                nextChargeDate: Value(row.nextDate),
                updatedAt: Value(_clock().toUtc()),
              ),
            );
    if (n != 1) throw const FinanceStoryRowGone();
  }

  @override
  Future<void> remove(String ownerRef, String recordId) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final now = _clock().toUtc();
    final n =
        await (updateOf(
          _db,
          o,
          _db.subscriptions,
        )..where((t) => t.id.equals(recordId) & _active(t, o))).write(
          SubscriptionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
    if (n != 1) throw const FinanceStoryRowGone();
  }
}
