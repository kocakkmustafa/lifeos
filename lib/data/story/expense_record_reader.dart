/// L2-080 — reads a saved story expense back for the history: the standing
/// movement of the owner, as an expense proposal with the values it holds
/// now. Another owner's movement, a deleted or a missing one reads as null.
library;

import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class ExpenseRecordReader implements StoryRecordReader {
  ExpenseRecordReader(this._store, {required this.currency});

  final FinanceStoryExpenseStore _store;

  /// The profile currency the finance store keeps its amounts in.
  final Future<String> Function() currency;

  /// The finance port changes amount and note in place and marks a deletion
  /// (L2-080); both are journaled and undoable.
  @override
  Set<WriteOp> get ops => const {WriteOp.update, WriteOp.delete};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final key = storyKeyOfRecord(recordId);
    if (key == null) return null;
    final tx = await _store.byKey(ownerRef, key);
    if (tx == null || tx.type != 'expense') return null;
    final code = await currency();
    final minor = toMinor(tx.amount, code);
    // An amount the currency cannot carry exactly is shown by its words
    // only: no correction is offered on a rounded value.
    if (minor == null) return null;
    return ExpenseProposal(
      partIndex: 0,
      span: const SourceSpan(0, 0),
      income: false,
      amount: SourcedField(
        key: 'amount',
        spec: const MoneySpec(),
        value: Money(minor, code),
        conversion: SourceConversion.confirmed,
        checkFields: const {SourceField.amount, SourceField.currency},
      ),
      day: SourcedField(
        key: 'day',
        spec: const DaySpec(),
        value: tx.date,
        conversion: SourceConversion.confirmed,
        checkFields: const {SourceField.day},
      ),
      note: SourcedField(
        key: 'note',
        spec: const TextSpec(),
        value: tx.note,
        conversion: SourceConversion.confirmed,
      ),
      writtenAt: tx.createdAt,
    );
  }
}
