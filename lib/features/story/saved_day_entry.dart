/// L2-080 — one day entry of the signed-in owner by its id (box
/// `health_daily_entries`, what the Today tiles read), for the history's
/// readers. Another owner's entry, a deleted, a missing one, one that is
/// being erased and one that cannot be read give null.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';

Future<DailyEntry?> savedDayEntry(
  String ownerRef,
  String recordId, {
  Future<Box<Map>> Function() openBox = HealthEntryStore.open,
  String Function() scope = ScopeService.currentScope,
}) async {
  final at = scope();
  if (ownerRefForScope(at) != ownerRef) return null;
  final box = await openBox();
  // Read again after the await: an account switch meanwhile reads nothing.
  if (scope() != at) return null;
  if (!HealthEntryStore.keysOf(
    box,
    at,
  ).contains(HealthEntryStore.key(at, recordId))) {
    return null;
  }
  final raw = HealthEntryStore.get(box, at, recordId);
  if (raw == null) return null;
  try {
    return DailyEntry.fromJson(raw);
  } on Object {
    return null; // unreadable: shown by its words, no change offered
  }
}
