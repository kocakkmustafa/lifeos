/// L2-062 — the expense kind over the finance family of L2-043: one journaled
/// movement through [FinanceStoryExpense.record], derived rows by its
/// settle, sums read by the finance screens' own repository. Bound at start
/// only while the story slice is on.
library;

import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_commit.dart' show storyJournalId;
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart'
    show storyKeyOfRecord;
import 'package:lifeos/domain/story/currency_digits.dart' show savedMinor;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

class FinanceExpensePort implements ExpenseMovementPort {
  FinanceExpensePort(
    this._expense,
    this._sums, {
    required this.currency,
    this.movements,
  });

  final FinanceStoryExpense _expense;
  final FinancePlanningRepository _sums;

  /// L2-160: the owner's saved movements of a day (the finance store the
  /// screens read), so the same expense told again is met as a conflict.
  /// Null: none is read.
  final Future<List<ExistingRecord>> Function(String ownerRef, String day)?
  movements;

  /// The profile currency the finance store keeps its amounts in.
  final String Function() currency;

  /// Income is not offered by this family yet: refused, nothing written.
  /// An update or a delete (L2-080, from the history) changes the story
  /// movement named by [KindWriteContext.recordId] (`expense:<key>`) in
  /// place: amount and note only, its day stays.
  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) async {
    final d = parseStoryDay(day);
    if (!income && d != null && c.op != WriteOp.create) {
      return _change(c, amount: amount, day: d, note: note);
    }
    if (income || c.op != WriteOp.create || d == null) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: 'not offered',
      );
    }
    if (amount.currency != currency()) {
      return const WriteResult(status: WriteStatus.rejected, error: 'currency');
    }
    try {
      return await _expense.record(
        c.gate,
        ownerRef: c.ownerRef,
        key: c.key,
        amount: fromMinor(amount.minor, amount.currency),
        day: d,
        note: note,
        source: c.source,
        origin: c.origin,
        occurredAt: c.occurredAt,
      );
    } on FinanceStoryKeyTakenBack {
      // The key's movement was undone: answered as the earlier write of the
      // key, which the strip shows as undone (never as stored); a new choice
      // takes a new key (StoryCommit.reopen).
      return WriteResult(
        status: WriteStatus.applied,
        journalId: storyJournalId(c.key),
        duplicate: true,
      );
    }
  }

  Future<WriteResult> _change(
    KindWriteContext c, {
    required Money amount,
    required DateTime day,
    required String note,
  }) async {
    final storyKey = storyKeyOfRecord(c.recordId);
    if (storyKey == null || c.replaces != c.recordId) {
      return const WriteResult(status: WriteStatus.rejected, error: 'record');
    }
    if (c.op == WriteOp.delete) {
      return _expense.remove(
        c.gate,
        ownerRef: c.ownerRef,
        key: c.key,
        storyKey: storyKey,
        day: day,
        source: c.source,
        occurredAt: c.occurredAt,
      );
    }
    if (amount.currency != currency()) {
      return const WriteResult(status: WriteStatus.rejected, error: 'currency');
    }
    return _expense.change(
      c.gate,
      ownerRef: c.ownerRef,
      key: c.key,
      storyKey: storyKey,
      amount: fromMinor(amount.minor, amount.currency),
      day: day,
      note: note,
      source: c.source,
      occurredAt: c.occurredAt,
    );
  }

  @override
  Future<void> settle(String ownerRef, String day) =>
      _expense.settle(ownerRef, day);

  @override
  Future<Map<String, num>> spend(
    String ownerRef,
    String day,
    TotalPeriod p,
  ) async {
    final byCat = p == TotalPeriod.day
        ? await _sums.expenseTotalsBetween(day, day)
        : await _sums.monthlyCategoryActuals(day.substring(0, 7));
    final sum = byCat.values.fold<double>(0, (s, v) => s + v);
    final code = currency();
    final minor = savedMinor(sum, code);
    return sum == 0 || minor == null ? const {} : {code: minor};
  }

  /// The owner's saved movements of [day] ([movements]); none without it.
  @override
  Future<List<ExistingRecord>> movementsOn(String ownerRef, String day) async =>
      await movements?.call(ownerRef, day) ?? const [];
}
