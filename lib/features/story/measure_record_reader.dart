/// L2-080 — reads a saved story water or sleep entry back for the history:
/// the day entry of the signed-in owner (box `health_daily_entries`, what
/// the Today tiles read), as a measure proposal with the values it holds
/// now. Another owner's entry, a deleted, a missing one, one that is being
/// erased and any other entry type read as null.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';

class MeasureRecordReader implements StoryRecordReader {
  MeasureRecordReader({
    Future<Box<Map>> Function()? openBox,
    String Function()? scope,
  }) : _openBox = openBox ?? HealthEntryStore.open,
       _scope = scope ?? ScopeService.currentScope;

  final Future<Box<Map>> Function() _openBox;
  final String Function() _scope;

  /// The health port changes value and day in place and removes the entry
  /// (L2-080); both are journaled and undoable.
  @override
  Set<WriteOp> get ops => const {WriteOp.update, WriteOp.delete};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final scope = _scope();
    if (ownerRefForScope(scope) != ownerRef) return null;
    final box = await _openBox();
    // Read again after the await: an account switch meanwhile reads nothing.
    if (_scope() != scope) return null;
    if (!HealthEntryStore.keysOf(
      box,
      scope,
    ).contains(HealthEntryStore.key(scope, recordId))) {
      return null;
    }
    final raw = HealthEntryStore.get(box, scope, recordId);
    if (raw == null) return null;
    final DailyEntry e;
    try {
      e = DailyEntry.fromJson(raw);
    } on Object {
      return null; // unreadable: shown by its words, no change offered
    }
    final (MeasureType type, double value)? read = switch (e.trackerType) {
      TrackerTypes.hydrationMl => (MeasureType.water, e.value),
      TrackerTypes.sleepTstMin => (MeasureType.sleep, e.value / 60),
      _ => null,
    };
    if (read == null) return null;
    final (type, value) = read;
    final day =
        '${e.date.year.toString().padLeft(4, '0')}-'
        '${e.date.month.toString().padLeft(2, '0')}-'
        '${e.date.day.toString().padLeft(2, '0')}';
    return MeasureProposal(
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
      writtenAt: e.createdAt,
    );
  }
}
