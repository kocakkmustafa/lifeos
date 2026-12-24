/// L2-075 — the one door of the health kinds of a story (workout, meal, body
/// measure, pulse and pressure) into the health family of L2-044. The family
/// binds [HealthStoryPorts.current] at start; until it does, every health
/// kind answers noGate and nothing is written.
library;

import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// One day entry of the health screens, as a story writes and reads it.
/// [type] names the store row ('cardio_minutes', 'stretch_minutes',
/// 'workout_minutes', ...); [value] is in [unit]; [meta] holds what the
/// entry needs beyond one number (the activity's own words, the two numbers
/// of a pressure in the order they were said). No other person's data.
class HealthDayEntry {
  const HealthDayEntry({
    required this.type,
    required this.value,
    required this.unit,
    required this.day,
    this.recordId = '',
    this.meta = const {},
  });

  /// '' for an entry not yet written.
  final String recordId;
  final String type;
  final double? value;
  final String unit;

  /// 'yyyy-MM-dd'.
  final String day;
  final Map<String, Object?> meta;
}

/// The error of a write refused because the active scope is not the
/// owner's; the story shows it as another owner's item.
const kHealthForeignOwner = 'owner';

/// Meta key of an entry written without a value (the family stores 0 and
/// reads it back as none); the same name as the family's.
const kHealthValueAbsent = 'valueAbsent';

/// The error of a write refused because the health family has no bound
/// gate: nothing was written, and the story keeps today's path.
const kHealthNoGate = 'no_gate';

abstract interface class HealthStoryPort {
  /// ONE journaled write of [e] with [c.key] as idempotency key, under the
  /// journal [c.gate] writes and undoes with (so `undo(journalId)` finds the
  /// row). The scope is taken once, at the start of the write, from
  /// [c.ownerRef] (requests/L2-038.md section 1; a Hive target is
  /// '<box>/<scope>/<id>'); when the active scope is not [c.ownerRef]'s it
  /// writes nothing and answers rejected with error [kHealthForeignOwner].
  /// [c.op] create writes record [c.recordId]; update replaces the saved
  /// record [c.replaces] in one write, keeping the fields a story does not
  /// own (a program session id, the source), and its undo restores the old
  /// record. The result carries the journal id. Every write names each meta
  /// key the kind owns (unsaid ones as null) and whether [e.value] is absent,
  /// because the family merges an update's meta into the saved one: a key
  /// not named would survive the replace. Without a bound gate it writes
  /// nothing and answers rejected with error [kHealthNoGate].
  Future<WriteResult> writeDayEntry(KindWriteContext c, HealthDayEntry e);

  /// The entries of [ownerRef]'s [day] from the store the Today and health
  /// screens read (Today's day entries for 'cardio_minutes' and
  /// 'stretch_minutes'); undone ones are gone. Empty when the active scope is
  /// not [ownerRef]'s.
  Future<List<HealthDayEntry>> dayEntries(String ownerRef, String day);
}

/// The story's answer to one health write [r] of record [recordId].
KindWriteResult healthResultOf(WriteResult r, String recordId) {
  // A key whose earlier write was cut and rolled back (or failed) saved
  // nothing: never answered as a duplicate of a save.
  if (r.duplicate && r.status != WriteStatus.applied) {
    return KindWriteResult(StoryWriteStatus.failed, error: r.error ?? 'spent');
  }
  if (r.status == WriteStatus.rejected && r.error == kHealthForeignOwner) {
    return const KindWriteResult(
      StoryWriteStatus.foreignOwner,
      error: kHealthForeignOwner,
    );
  }
  if (r.status == WriteStatus.rejected && r.error == kHealthNoGate) {
    return const KindWriteResult(StoryWriteStatus.noGate);
  }
  return storyResultOf(r, recordId);
}

abstract final class HealthStoryPorts {
  /// Bound by the health family (L2-044) at start; null = no gate.
  static HealthStoryPort? current;
}

/// Sum of [type] over [ownerRef]'s [day], keyed by [unit]; empty when there
/// is none or no port is bound. Like Today's day sums, the unit an entry
/// carries is not read: the type fixes it.
Future<Map<String, num>> healthDaySum(
  HealthStoryPort? port,
  String ownerRef,
  String day,
  String type,
  String unit,
) async {
  if (port == null) return const {};
  var sum = 0.0;
  var any = false;
  for (final e in await port.dayEntries(ownerRef, day)) {
    final v = e.value;
    if (e.type == type && v != null) {
      sum += v;
      any = true;
    }
  }
  return any ? {unit: sum} : const {};
}
