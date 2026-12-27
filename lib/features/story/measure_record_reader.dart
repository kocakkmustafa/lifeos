/// L2-080 — reads a saved story measure back for the history: the day entry
/// (water, sleep; L2-156: caffeine, steps, a workout without a kind) of the
/// signed-in owner (box `health_daily_entries`, what the Today tiles read),
/// or the day's said mood, as a measure proposal with the values it holds
/// now. Another owner's entry, a deleted, a missing one, one that is being
/// erased, any other entry type and a mood that is no longer the said one
/// read as null.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/saved_day_entry.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';

class MeasureRecordReader extends StoryRowReader {
  MeasureRecordReader({
    Future<Box<Map>> Function()? openBox,
    String Function()? scope,
    MoodEntryPort? Function()? moods,
  }) : _openBox = openBox ?? HealthEntryStore.open,
       _scope = scope ?? ScopeService.currentScope,
       _moods = moods ?? (() => MoodEntryPorts.current);

  final Future<Box<Map>> Function() _openBox;
  final String Function() _scope;
  final MoodEntryPort? Function() _moods;

  /// The record a mood's journal row names: the cell of its day.
  static const _moodPrefix = 'mood:';

  /// The ports change the value (and a day entry's day) in place and remove
  /// the record (L2-080); both are journaled and undoable.
  @override
  Set<WriteOp> get ops => const {WriteOp.update, WriteOp.delete};

  /// A day has one mood: it is corrected on its day, not moved to another.
  @override
  Set<String> editable(Proposal now) =>
      now is MeasureProposal && now.type.store == MeasureStore.dayMood
      ? const {'value'}
      : const {'value', 'day'};

  @override
  bool putsBack(String recordId) => recordId.startsWith(_moodPrefix);

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    if (recordId.startsWith(_moodPrefix)) {
      final day = recordId.substring(_moodPrefix.length);
      final m = await _moods()?.moodOn(ownerRef, day);
      return m == null || !m.said
          ? null
          : _proposal(
              MeasureType.mood,
              m.value.toDouble(),
              day,
              DateTime.parse(day),
            );
    }
    final e = await savedDayEntry(
      ownerRef,
      recordId,
      openBox: _openBox,
      scope: _scope,
    );
    if (e == null) return null;
    final (MeasureType type, double value)? read = switch (e.trackerType) {
      TrackerTypes.hydrationMl => (MeasureType.water, e.value),
      TrackerTypes.sleepTstMin => (MeasureType.sleep, e.value / 60),
      TrackerTypes.caffeineCount => (MeasureType.caffeine, e.value),
      TrackerTypes.steps => (MeasureType.steps, e.value),
      kSourceWorkoutEntryType => (MeasureType.workout, e.value),
      _ => null,
    };
    if (read == null) return null;
    final (type, value) = read;
    final day =
        '${e.date.year.toString().padLeft(4, '0')}-'
        '${e.date.month.toString().padLeft(2, '0')}-'
        '${e.date.day.toString().padLeft(2, '0')}';
    return _proposal(type, value, day, e.createdAt);
  }

  static MeasureProposal _proposal(
    MeasureType type,
    double value,
    String day,
    DateTime writtenAt,
  ) => MeasureProposal(
    partIndex: 0,
    span: const SourceSpan(0, 0),
    type: type,
    value: SourcedField(
      key: 'value',
      spec: QuantitySpec([type.unit]),
      value: Quantity(value, type.unit),
      conversion: SourceConversion.confirmed,
      checkFields: const {SourceField.amount, SourceField.type},
    ),
    day: SourcedField(
      key: 'day',
      spec: const DaySpec(),
      value: day,
      conversion: SourceConversion.confirmed,
      checkFields: const {SourceField.day},
    ),
    writtenAt: writtenAt,
  );
}
