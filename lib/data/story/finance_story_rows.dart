/// L2-071 to L2-079 — what the finance ports of the story share: the owner
/// taken once from the active scope (another owner is refused), and a saved
/// amount read back as money of its own currency.
library;

import 'dart:math' as math;

import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show currencyDigits, toMinor;
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// Another owner than the signed-in one.
class FinanceStoryForeignOwner implements Exception {
  const FinanceStoryForeignOwner();
}

/// The row to change is not the owner's active row (any more), or a change
/// would put another currency under its saved amounts.
class FinanceStoryRowGone implements Exception {
  const FinanceStoryRowGone();
}

/// The owner of [scope], only when it is [ownerRef]. The finance screens list
/// only rows stamped with `ownerRef`: the ports write and read by it, never by
/// `rowOwner`, which leaves a guest's row without a name.
OwnerAtWrite financeStoryOwner(String scope, String ownerRef) {
  final o = OwnerAtWrite(scope);
  if (o.ownerRef != ownerRef) throw const FinanceStoryForeignOwner();
  return o;
}

/// A saved major amount as money of [currency]; an amount the currency cannot
/// carry exactly is rounded to its minor unit (a read, never a write).
Money savedMoney(double major, String currency) => Money(
  toMinor(major, currency) ??
      (major * math.pow(10, currencyDigits(currency))).round(),
  currency,
);
