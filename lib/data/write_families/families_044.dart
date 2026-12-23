/// L2-044 — writer families of the brain and the remaining Drift writes
/// (contract `requests/L2-038.md` section 5). Only the L2-044 session edits
/// this file.
library;

import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/brain_rows.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';

/// Kinds of this family. Hive and brain kinds, never a `TxFamily` name.
abstract final class Kinds044 {
  static const healthEntry = kHealthEntryKind;
  static const brainCell = BrainKinds.cell;
  static const brainEdge = BrainKinds.edge;
  static const brainVector = BrainKinds.vector;
}

List<TxFamily> families044(AppDatabase db) => const [];

/// Puts the L2-044 data executors in front of [others] in the gate's chain
/// (called once by `WriteGateRuntime.forDatabase`; Recovery and undo use the
/// same chain): health day entries (Box<Map>, key `<scope>::<id>`) and the
/// brain's rows (`BrainRows.bound`).
StoreExecutor wrapExecutor044(
  StoreExecutor others, {
  HealthBoxOpener? openHealthBox,
}) => HealthEntryHiveExecutor(
  others: BrainRowsExecutor(others: others),
  openBox: openHealthBox ?? _openMapBox,
);

Future<Box<Map>> _openMapBox(String name) => Hive.isBoxOpen(name)
    ? Future.value(Hive.box<Map>(name))
    : EncryptedBoxOpener.open<Map>(name);
