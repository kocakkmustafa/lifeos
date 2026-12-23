/// L2-075 — the one door of the health kinds of a story (workout, meal, body
/// measure, pulse and pressure) into the health family of L2-044. The family
/// binds [HealthStoryPorts.current] at start; until it does, every health
/// kind answers noGate and nothing is written.
library;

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

abstract interface class HealthStoryPort {
  /// ONE journaled write of [e] into the scope of [c.ownerRef] with [c.key]
  /// as idempotency key and [c.recordId] as record id; the result carries the
  /// journal id, so the gate's undo removes exactly this entry. [c.op] update
  /// replaces the saved record [c.replaces]. Refuses (rejected) when the
  /// active scope is not [c.ownerRef]'s.
  Future<WriteResult> writeDayEntry(KindWriteContext c, HealthDayEntry e);

  /// The entries of [ownerRef]'s [day] as the Today and health screens read
  /// them (undone ones are gone). Empty when the scope is not [ownerRef]'s.
  Future<List<HealthDayEntry>> dayEntries(String ownerRef, String day);
}

abstract final class HealthStoryPorts {
  /// Bound by the health family (L2-044) at start; null = no gate.
  static HealthStoryPort? current;
}

/// Sum of [type] over [ownerRef]'s [day], keyed by [unit]; empty when there
/// is none or no port is bound.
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
    if (e.type == type && e.unit == unit && v != null) {
      sum += v;
      any = true;
    }
  }
  return any ? {unit: sum} : const {};
}
