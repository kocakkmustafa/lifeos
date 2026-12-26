/// L2-083 — the person card family (one card of the people screen, told in a
/// story). Only the L2-083 session edits this file.
library;

import 'package:lifeos/data/repositories/write/person_card_writes.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';

/// Kinds of this family. Hive kinds, never a `TxFamily` name.
abstract final class Kinds083 {
  static const personCard = kPersonCardKind;
}

/// Puts the person card executor in front of [others] in the gate's chain
/// (called once by `WriteGateRuntime.forDatabase`; Recovery and undo use the
/// same chain).
StoreExecutor wrapExecutor083(StoreExecutor others) =>
    PersonCardHiveExecutor(others: others);
