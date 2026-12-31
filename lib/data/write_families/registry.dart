/// L2-039 — all writer families of the main database, read once at start.
/// Each list file belongs to one row (L2-041 to L2-044); this file only joins
/// them. A kind registered twice is an error (start test), and so is a
/// journaled plan's kind ([plannedKinds]) given as a family.
library;

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/tracker_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/data/write_families/families_041.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/families_043.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/data/write_families/families_077.dart';
import 'package:lifeos/data/write_families/families_078.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// Kinds written as journaled plans through the gate's executor chain (Hive,
/// brain), not by a [TxFamily]: the gate undoes them with `undoPlanned`. A
/// family under one of these names would send their undo to the main
/// database, where the record is not.
const plannedKinds = {
  Kinds044.healthEntry,
  Kinds044.brainCell,
  Kinds044.brainEdge,
  Kinds044.brainVector,
  Kinds077.bodyRecord,
  Kinds078.vitalsRecord,
  TrackerGateWriter.kind,
  TrackerPlanGateWriter.kind,
};

/// Families by kind. Throws [StateError] when a kind appears twice or is one
/// of [plannedKinds].
Map<String, TxFamily> writeFamilies(
  AppDatabase db, {
  List<TxFamily> extra = const [],
}) {
  final out = <String, TxFamily>{};
  for (final f in [
    ...families041(db),
    ...families042(db),
    ...families043(db),
    ...families044(db),
    ...extra,
  ]) {
    if (plannedKinds.contains(f.kind)) {
      throw StateError('planned kind given as a write family: ${f.kind}');
    }
    if (out.containsKey(f.kind)) {
      throw StateError('write family registered twice: ${f.kind}');
    }
    out[f.kind] = f;
  }
  return out;
}
