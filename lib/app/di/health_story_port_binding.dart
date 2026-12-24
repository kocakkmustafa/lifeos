/// L2-044 — the health family behind the story's health port (committed
/// with L2-077). Bound by [bindHealthStoryPort] when the health kinds of the
/// story are turned on; until then every health kind answers noGate.
library;

import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';

class GateHealthStoryPort implements HealthStoryPort {
  GateHealthStoryPort([HealthEntryWrites? writes, DailyEntryRepository? repo])
    : _writes = writes ?? HealthEntryWrites(),
      _repo = repo ?? DailyEntryRepository();
  final HealthEntryWrites _writes;
  final DailyEntryRepository _repo;

  @override
  Future<WriteResult> writeDayEntry(KindWriteContext c, HealthDayEntry e) {
    final id = c.op == WriteOp.update ? (c.replaces ?? '') : c.recordId;
    final day = DateTime.parse(e.day);
    return _writes.write(
      HealthEntryWrite(
        ownerRef: c.ownerRef,
        idempotencyKey: c.key,
        op: c.op,
        recordId: id,
        source: c.source,
        occurredAt: c.occurredAt,
        entry: DailyEntry(
          id: id,
          date: DateTime(day.year, day.month, day.day),
          trackerType: e.type,
          value: e.value ?? 0,
          unit: e.unit,
          // The family merges an update's meta into the saved one: the mark
          // is said both ways, so a value given later clears it and a value
          // taken away sets it.
          meta: {...e.meta, kHealthEntryValueAbsent: e.value == null},
          source: 'story',
        ).toJson(),
      ),
    );
  }

  @override
  Future<List<HealthDayEntry>> dayEntries(String ownerRef, String day) async {
    if (ownerRefForScope(ScopeService.currentScope()) != ownerRef) {
      return const [];
    }
    final d = DateTime.parse(day);
    await _repo.ensureBoxOpen();
    return [
      for (final x in _repo.listEntriesByDate(d))
        HealthDayEntry(
          recordId: x.id,
          type: x.trackerType,
          value: x.meta?[kHealthEntryValueAbsent] == true ? null : x.value,
          unit: x.unit ?? '',
          day: day,
          meta: {
            for (final m in (x.meta ?? const {}).entries)
              if (m.key != kHealthEntryValueAbsent) m.key: m.value,
          },
        ),
    ];
  }
}

/// Binds the port once the gate is bound; leaves it null otherwise (every
/// health kind then answers noGate).
void bindHealthStoryPort() {
  HealthStoryPorts.current = GateHealthStoryPort();
}
