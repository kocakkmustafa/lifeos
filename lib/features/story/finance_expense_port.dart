/// L2-062 — the expense kind over the finance family of L2-043: one journaled
/// movement through [FinanceStoryExpense.record], derived rows by its
/// settle, sums read by the finance screens' own repository. Bound at start
/// only while the story slice is on.
library;

import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_commit.dart' show storyJournalId;
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

class FinanceExpensePort implements ExpenseMovementPort {
  FinanceExpensePort(this._expense, this._sums, {required this.currency});

  final FinanceStoryExpense _expense;
  final FinancePlanningRepository _sums;

  /// The profile currency the finance store keeps its amounts in.
  final String Function() currency;

  /// Income and a replacing update are not offered by this family yet: they
  /// are refused, nothing is written.
  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) async {
    final d = parseStoryDay(day);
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
    final minor = toMinor(sum, code);
    return sum == 0 || minor == null ? const {} : {code: minor};
  }

  /// Not read from this family yet: no likely duplicate is shown.
  @override
  Future<List<ExistingRecord>> movementsOn(String ownerRef, String day) async =>
      const [];
}
