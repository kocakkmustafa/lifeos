/// L2-062 — the measure kind over the health family of L2-044: water, sleep,
/// caffeine, steps and a workout without a kind (L2-156) of a story become
/// ONE journaled day entry each, in the store the Today health tiles read,
/// and the totals of water and sleep are read the way the tiles read them. Bound at start only while the story slice is on.
library;

import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart'
    show parseStoryDay;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/story_day_cells.dart' show kEntryImported;
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/services/today_compute_service.dart';

class HealthMeasurePort implements MeasureEntryPort {
  HealthMeasurePort([
    HealthEntryWrites? writes,
    DailyEntryRepository? repo,
    DateTime Function()? clock,
  ]) : _writes = writes ?? HealthEntryWrites(),
       _repo = repo ?? DailyEntryRepository(),
       _clock = clock ?? DateTime.now;

  final HealthEntryWrites _writes;
  final DailyEntryRepository _repo;

  /// The time of the confirmation: the entry's creation time, as the other
  /// paths keep it, so the sleep tile's "newest entry" is the last one the
  /// person gave.
  final DateTime Function() _clock;

  /// The store row and unit of a measure; null when it is not a day entry
  /// ([MeasureType.store]).
  static ({String type, String unit, double factor})? rowOf(MeasureType t) =>
      switch (t) {
        // As the chat's AI entries mirror them (ai_entry_apply_service).
        MeasureType.water => (
          type: TrackerTypes.hydrationMl,
          unit: 'ml',
          factor: 1,
        ),
        MeasureType.sleep => (
          type: TrackerTypes.sleepTstMin,
          unit: 'dk',
          factor: 60,
        ),
        // L2-156: the names the record table and the search know them by.
        MeasureType.caffeine => (
          type: TrackerTypes.caffeineCount,
          unit: 'count',
          factor: 1,
        ),
        MeasureType.steps => (
          type: TrackerTypes.steps,
          unit: 'count',
          factor: 1,
        ),
        // A workout without a kind.
        MeasureType.workout => (
          type: kSourceWorkoutEntryType,
          unit: 'min',
          factor: 1,
        ),
        // The day's one mood has its own store ([MoodEntryPort]).
        MeasureType.mood => null,
      };

  /// A create writes a new day entry. L2-080: a correction ([WriteOp.update])
  /// or a deletion ([WriteOp.delete]) from the history changes exactly the
  /// water or sleep entry it names ([KindWriteContext.replaces] equal to the
  /// record id), in place; anything else is refused, nothing written.
  @override
  Future<WriteResult> writeEntry(
    KindWriteContext c, {
    required MeasureType type,
    required Quantity value,
    required String day,
  }) async {
    // L2-154: a workout read from a health source is kept as the day
    // entry of a workout without a kind, marked as from a source, so that a
    // workout said in the chat is the same as it (counted once).
    final fromSource =
        type == MeasureType.workout && c.source == WriteSource.import;
    final row = fromSource
        ? (type: kSourceWorkoutEntryType, unit: type.unit, factor: 1.0)
        : rowOf(type);
    final d = parseStoryDay(day);
    if (c.op != WriteOp.create) {
      return _change(
        c,
        type: type,
        row: fromSource ? null : row,
        day: d,
        value: value,
      );
    }
    // The phone's own count of steps is not kept as something the person
    // said (it is a running total, read again and again).
    final counted =
        c.source == WriteSource.import &&
        (type == MeasureType.steps || type == MeasureType.caffeine);
    if (row == null || d == null || counted) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: 'not offered',
      );
    }
    if (value.unit != type.unit) {
      return const WriteResult(status: WriteStatus.rejected, error: 'unit');
    }
    // A workout left open on the platform is not a day of training.
    if (fromSource &&
        !(value.value.isFinite && value.value > 0 && value.value <= 24 * 60)) {
      return const WriteResult(status: WriteStatus.rejected, error: 'value');
    }
    return _writes.write(
      HealthEntryWrite(
        ownerRef: c.ownerRef,
        idempotencyKey: c.key,
        op: WriteOp.create,
        recordId: c.recordId,
        source: c.source,
        occurredAt: c.occurredAt,
        entry: DailyEntry(
          id: c.recordId,
          date: d,
          trackerType: row.type,
          value: value.value * row.factor,
          unit: row.unit,
          // L2-175: read from a source, whatever its type.
          meta: c.source == WriteSource.import
              ? {
                  if (fromSource) kHealthEntryFromSource: true,
                  kEntryImported: true,
                }
              : null,
          source: 'story',
          createdAt: _clock(),
        ).toJson(),
      ),
    );
  }

  /// L2-080: one journaled update or deletion of a story water or sleep
  /// entry. The store keeps its source, creation time and meta on update.
  Future<WriteResult> _change(
    KindWriteContext c, {
    required MeasureType type,
    required ({String type, String unit, double factor})? row,
    required DateTime? day,
    required Quantity value,
  }) async {
    final op = c.op;
    if (row == null ||
        day == null ||
        (op != WriteOp.update && op != WriteOp.delete) ||
        c.replaces != c.recordId ||
        value.unit != type.unit) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: 'not offered',
      );
    }
    final v = value.value * row.factor;
    if (op == WriteOp.update && !(v.isFinite && v > 0)) {
      return const WriteResult(status: WriteStatus.rejected, error: 'value');
    }
    return _writes.write(
      HealthEntryWrite(
        ownerRef: c.ownerRef,
        idempotencyKey: c.key,
        op: op,
        recordId: c.recordId,
        source: c.source,
        occurredAt: c.occurredAt,
        entry: op == WriteOp.delete
            ? null
            : DailyEntry(
                id: c.recordId,
                date: day,
                trackerType: row.type,
                value: v,
                unit: row.unit,
                // L2-175: a value replaced by one of a source carries it.
                meta: c.source == WriteSource.import
                    ? const {kEntryImported: true}
                    : null,
                source: 'story',
                createdAt: _clock(),
              ).toJson(),
      ),
    );
  }

  /// Water of the day in ml (the sum the hydration tile shows) or sleep of
  /// the night in h (the newest sleep entry, as the sleep tile reads it).
  /// Empty for another owner than the signed-in one.
  @override
  Future<Map<String, num>> total(
    String ownerRef,
    String day,
    MeasureType t,
  ) async {
    final d = parseStoryDay(day);
    if (d == null ||
        ownerRefForScope(ScopeService.currentScope()) != ownerRef) {
      return const {};
    }
    await _repo.ensureBoxOpen();
    // Read again after the await: the repository reads the signed-in scope.
    if (ownerRefForScope(ScopeService.currentScope()) != ownerRef) {
      return const {};
    }
    final entries = _repo.listEntriesByDate(d);
    switch (t) {
      case MeasureType.water:
        final ml = TodayComputeService.computeHydration(
          entries: entries,
        ).totalMl;
        return ml == 0 ? const {} : {'ml': ml};
      case MeasureType.sleep:
        final sleep =
            entries
                .where((e) => e.trackerType == TrackerTypes.sleepTstMin)
                .toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        if (sleep.isEmpty) return const {};
        return {'h': sleep.first.value / 60};
      default:
        return const {};
    }
  }
}
