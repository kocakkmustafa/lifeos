/// L2-100 — what a water or sleep entry saved from a story adds to the
/// brain's day cell, the row the insights read. DERIVED from the stored day
/// entries, never written beside them: [StoryDayCells.settle] compares the
/// entries with the cells and changes only what differs, so a repeat, a cut
/// between entry and cell, an undo, a correction and a deletion are all the
/// same step.
///
/// The share of the story entries stands in the cell under [kStoryShare]
/// (entry id -> amount). Whoever recomputes the cell keeps that share
/// ([storyShareOf]).
library;

import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// The cell's data key of the story entries' share.
const kStoryShare = 'story';

/// The `source` of a day entry saved from a story.
const kStoryEntrySource = 'story';

Map<String, double> _ledgerOf(Cell? cell) {
  final raw = cell?.data[kStoryShare];
  return {
    if (raw is Map)
      for (final e in raw.entries)
        if (e.value is num) '${e.key}': (e.value as num).toDouble(),
  };
}

/// The amount of the story entries inside the value of [cell].
double storyShareOf(Cell? cell) =>
    _ledgerOf(cell).values.fold<double>(0, (s, v) => s + v);

/// One stored water or sleep entry of the active account.
typedef DayAmount = ({
  String id,
  String day,
  bool sleep,
  double amount,
  bool story,
  String createdAt,
});

class StoryDayCells {
  const StoryDayCells({
    required this.repo,
    required this.entries,
    required this.mayLearn,
    required this.checkCurrent,
  });

  final BrainRepository repo;

  /// All water (ml) and sleep (minutes) entries of the active account, read
  /// again at every cell.
  final Future<List<DayAmount>> Function() entries;

  /// Learning is on and the health memory answered yes. Off: nothing is
  /// added; what was taken back is still taken out.
  final Future<bool> Function() mayLearn;

  /// Throws when the account changed since the start.
  final void Function() checkCurrent;

  Future<void> settle() async {
    final learn = await mayLearn();
    final all = await entries();
    checkCurrent();
    final ids = <String>{
      if (learn)
        for (final e in all)
          if (e.story) _cellId(e),
    };
    for (final kind in const ['water', 'sleep']) {
      for (final c in await repo.queryCells(
        family: CellFamily.measurement,
        kind: kind,
      )) {
        if (c.data[kStoryShare] is Map) ids.add(c.id);
      }
    }
    for (final id in ids.toList()..sort()) {
      checkCurrent();
      await RecordErasureHook.guard<void>(['cell:$id'], () async {
        checkCurrent();
        final cell = await repo.cellById(id);
        final day = [
          for (final e in await entries())
            if (_cellId(e) == id) e,
        ];
        checkCurrent();
        id.startsWith('water:')
            ? await _water(id, cell, day, learn)
            : await _sleep(id, cell, day, learn);
      });
    }
  }

  static String _cellId(DayAmount e) =>
      '${e.sleep ? 'sleep' : 'water'}:${e.day}';

  Future<void> _water(
    String id,
    Cell? cell,
    List<DayAmount> day,
    bool learn,
  ) async {
    final had = _ledgerOf(cell);
    final now = {
      for (final e in day)
        if (e.story && (learn || had.containsKey(e.id))) e.id: e.amount,
    };
    if (_same(had, now)) return;
    double sum(Map<String, double> m) => m.values.fold(0, (s, v) => s + v);
    final value = _valueOf(cell) - sum(had) + sum(now);
    if (now.isEmpty && value.abs() < 1e-6) return repo.removeCell(id);
    await _put(id, cell, value, now);
  }

  /// The day's sleep is the last one the person gave, whatever its way in; a
  /// cell without a story entry in it is left to its own writers.
  Future<void> _sleep(
    String id,
    Cell? cell,
    List<DayAmount> day,
    bool learn,
  ) async {
    final had = _ledgerOf(cell);
    final known = [
      for (final e in day)
        if (!e.story || learn || had.containsKey(e.id)) e,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (known.isEmpty) {
      if (had.isNotEmpty) await repo.removeCell(id);
      return;
    }
    final last = known.last;
    if (!last.story && had.isEmpty) return;
    final hours = last.amount / 60;
    final now = {if (last.story) last.id: hours};
    if (_same(had, now) && (_valueOf(cell) - hours).abs() < 1e-6) return;
    await _put(id, cell, hours, now);
  }

  static double _valueOf(Cell? c) =>
      (c?.data['value'] as num?)?.toDouble() ?? 0;

  static bool _same(Map<String, double> a, Map<String, double> b) =>
      a.length == b.length &&
      a.entries.every(
        (e) => b[e.key] != null && (b[e.key]! - e.value).abs() < 1e-6,
      );

  Future<void> _put(
    String id,
    Cell? cell,
    double value,
    Map<String, double> share,
  ) {
    final kind = id.substring(0, id.indexOf(':'));
    return repo.upsertCell(
      Cell(
        id: id,
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: cell?.label ?? kind,
        occurredAt: DateTime.parse(id.substring(id.indexOf(':') + 1)),
        recordedAt: DateTime.now(),
        provenance: cell?.provenance ?? Provenance.userStated,
        confidence: cell?.confidence ?? 1.0,
        data: <String, Object?>{
          // The quick capture's mark: its readers and the eraser recompute
          // such a cell and keep the share of the story.
          'source': 'quick_capture',
          ...?cell?.data,
          'value': value,
          kStoryShare: share,
        }..removeWhere((k, _) => k == kStoryShare && share.isEmpty),
      ),
    );
  }
}
