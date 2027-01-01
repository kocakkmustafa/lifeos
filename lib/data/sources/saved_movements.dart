/// L2-160 — the money movements an owner has saved on a day, read from the
/// finance store the screens read (`finance_transactions`), for rule 2 of
/// the strip (`requests/L2-151.md` section 3.3): a row of a money file that
/// is the same movement as a saved one (same day, amount, currency and
/// direction; `ExpenseKind.same`) is met as a conflict and never written a
/// second time by default. It reads every saved movement of the owner, also
/// the rows of an import run (a bank statement read before), never another
/// owner's and never a deleted one.
///
/// The expense kind's finance port answers `movementsOn` with this reader
/// once it is bound (a release step of L2-155/L2-160); until then the strip
/// meets no saved movement.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/story/currency_digits.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_types.dart';

class SavedMovementsOn {
  SavedMovementsOn(this._db, {required this.currency, String Function()? scope})
    : _scope = scope ?? ScopeService.currentScope;
  final AppDatabase _db;
  final String Function() _scope;

  /// The currency the finance store of the owner keeps its amounts in.
  final Future<String?> Function(String ownerRef) currency;

  Future<List<ExistingRecord>> call(String ownerRef, String day) async {
    if (ownerRef.isEmpty) return const [];
    final code = await currency(ownerRef);
    if (code == null) return const [];
    // The rows the screens show the owner: for the signed-in owner also
    // the rows without a named owner it holds (a guest's or the first
    // account's entries made on the screens), as OwnedRows reads them.
    final scope = _scope();
    final own = FinanceOwnerRefs.forScope(scope) == ownerRef
        ? OwnedRows.condition('finance_transactions', scope)
        : 'owner_ref = ${_quoted(ownerRef)}';
    final rows = await _db
        .customSelect(
          'SELECT id, type, amount FROM finance_transactions '
          'WHERE $own AND deleted_at IS NULL '
          'AND substr(date, 1, 10) = ? ORDER BY id',
          variables: [Variable.withString(day)],
          readsFrom: {_db.financeTransactions},
        )
        .get();
    final out = <ExistingRecord>[];
    for (final r in rows) {
      final minor = savedMinor(r.read<double>('amount').abs(), code);
      if (minor == null || minor == 0) continue;
      out.add(
        ExistingRecord(
          recordId: r.read<String>('id'),
          kindId: ExpenseKind.kindId,
          summary: movementSummary(
            r.read<String>('type') == 'income',
            Money(minor, code),
            day,
          ),
        ),
      );
    }
    return out;
  }
}

String _quoted(String v) => "'${v.replaceAll("'", "''")}'";
