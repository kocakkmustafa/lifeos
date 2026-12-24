/// L2-041 — writer families of tracker, streak and journal entries (contract
/// `requests/L2-038.md` section 5). Only the L2-041 session edits this file.
///
/// The list is empty on purpose: no write of this family goes to the main
/// database. Trackers, entries, plans, lifestyle, streak days and the journal
/// list are Hive records; they go through the journaled plan
/// (`GateWrites.hive` / `TrackerEntryGateWriter.commitRecord`, executor
/// `TrackerHiveExecutor`) and undo through `undoPlanned`. Their kinds
/// (`tracker`, `tracker_entry`, `tracker_plan`, `lifestyle`, `streak_day`,
/// `journal`) must never be registered here.
library;

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

List<TxFamily> families041(AppDatabase db) => const [];
