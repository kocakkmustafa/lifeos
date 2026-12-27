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
import 'package:lifeos/features/brain/domain/mcp_access.dart'
    show kCellHoldsImported;
import 'package:shared_preferences/shared_preferences.dart';

/// The cell's data key of the story entries' share.
const kStoryShare = 'story';

/// The `source` of a day entry saved from a story.
const kStoryEntrySource = 'story';

/// The `source` of a day entry saved from the chat's AI card. Like a story's
/// it is told to the brain by nobody else, so it is settled here too.
const kAiChatEntrySource = 'ai_chat';

/// L2-175: the mark in a day entry's meta: its value was read from a source
/// (a health platform, a file), not given by the person.
const kEntryImported = 'imported';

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

/// The water cell [moving] with the story share of [own] added, when [own]
/// holds nothing but that share; null: the two cannot be joined.
Cell? joinStoryWater(Cell moving, Cell? own) {
  final share = _ledgerOf(own);
  if (own == null ||
      share.isEmpty ||
      (((own.data['value'] as num?)?.toDouble() ?? 0) - storyShareOf(own))
              .abs() >=
          1e-6) {
    return null;
  }
  final had = _ledgerOf(moving);
  final added = {
    for (final e in share.entries)
      if (!had.containsKey(e.key)) e.key: e.value,
  };
  return moving.copyWith(
    data: {
      ...moving.data,
      'value':
          ((moving.data['value'] as num?)?.toDouble() ?? 0) +
          added.values.fold<double>(0, (s, v) => s + v),
      kStoryShare: {...had, ...added},
      if (own.data[kCellHoldsImported] == true) kCellHoldsImported: true,
    },
  );
}

/// When the brain was last reset on this phone. An entry given before it is
/// never learned (again); a share that stands in a cell written later stays.
abstract final class StoryShareReset {
  static const key = 'brain.storyShareFrom';

  static DateTime? of(SharedPreferences prefs) => switch (prefs.getInt(key)) {
    final ms? => DateTime.fromMillisecondsSinceEpoch(ms),
    null => null,
  };

  static Future<void> mark(DateTime now) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setInt(key, now.millisecondsSinceEpoch)) {
      throw StateError('Brain reset time was not saved');
    }
  }
}

/// One stored water or sleep entry of the active account: a story's (the
/// chat's AI card counts as one), or a
/// quick capture's ([story] false).
typedef DayAmount = ({
  String id,
  String day,
  bool sleep,
  double amount,
  bool story,
  bool imported,
  DateTime createdAt,
});

class StoryDayCells {
  const StoryDayCells({
    required this.repo,
    required this.entries,
    required this.mayLearn,
    required this.learnFrom,
    required this.checkCurrent,
  });

  final BrainRepository repo;

  /// All water (ml) and sleep (minutes) entries of the active account, read
  /// again at every cell.
  final Future<List<DayAmount>> Function() entries;

  /// Learning is on and the health memory answered yes. Off: nothing is
  /// added; what was taken back is still taken out.
  final Future<bool> Function() mayLearn;

  /// The time of the last reset ([StoryShareReset]); null: never.
  final DateTime? learnFrom;

  /// Throws when the account changed since the start.
  final void Function() checkCurrent;

  Future<void> settle() async {
    final all = await entries();
    checkCurrent();
    final ids = <String>{
      for (final e in all)
        if (e.story && _afterReset(e)) _cellId(e),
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
        // Asked at every cell: an answer may change during a long run.
        final learn = await mayLearn();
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

  bool _afterReset(DayAmount e) =>
      learnFrom == null || e.createdAt.isAfter(learnFrom!);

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
        if (e.story && (had.containsKey(e.id) || (learn && _afterReset(e))))
          e.id: e.amount,
    };
    if (_same(had, now) && _marked(cell) == _imported(now, day)) return;
    double sum(Map<String, double> m) => m.values.fold(0, (s, v) => s + v);
    final value = _valueOf(cell) - sum(had) + sum(now);
    if (now.isEmpty && value.abs() < 1e-6) return repo.removeCell(id);
    await _put(id, cell, value, now, day);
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
        if (had.containsKey(e.id) || (_afterReset(e) && (learn || !e.story))) e,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (known.isEmpty) {
      if (had.isNotEmpty) await repo.removeCell(id);
      return;
    }
    final last = known.last;
    if (!last.story && had.isEmpty) return;
    final hours = last.amount / 60;
    final now = {if (last.story) last.id: hours};
    if (_same(had, now) &&
        (_valueOf(cell) - hours).abs() < 1e-6 &&
        _marked(cell) == _imported(now, day)) {
      return;
    }
    await _put(id, cell, hours, now, day);
  }

  /// L2-175: a value that holds an entry of a source says so on the cell; the
  /// mark goes again with that entry.
  static bool _imported(Map<String, double> share, List<DayAmount> day) =>
      day.any((e) => e.imported && share.keys.contains(e.id));

  static bool _marked(Cell? c) => c?.data[kCellHoldsImported] == true;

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
    List<DayAmount> day,
  ) {
    final imported = _imported(share, day);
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
        data:
            <String, Object?>{
              // The quick capture's mark: its readers and the eraser recompute
              // such a cell and keep the share of the story.
              'source': 'quick_capture',
              ...?cell?.data,
              'value': value,
              kStoryShare: share,
              kCellHoldsImported: imported,
            }..removeWhere(
              (k, _) =>
                  (k == kStoryShare && share.isEmpty) ||
                  (k == kCellHoldsImported && !imported),
            ),
      ),
    );
  }
}
