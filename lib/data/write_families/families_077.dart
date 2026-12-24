/// L2-077 — the body measure family (weight, body fat, circumferences in the
/// health records the screens read). Only the L2-077 session edits this
/// file; the families of L2-041 to L2-044 stay as they are.
library;

import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';

/// Kinds of this family. Hive kinds, never a `TxFamily` name.
abstract final class Kinds077 {
  static const bodyRecord = kBodyRecordKind;
}

/// Puts the body measure executor in front of [others] in the gate's chain
/// (called once by `WriteGateRuntime.forDatabase`; Recovery and undo use the
/// same chain).
StoreExecutor wrapExecutor077(StoreExecutor others) =>
    BodyRecordHiveExecutor(others: others);
