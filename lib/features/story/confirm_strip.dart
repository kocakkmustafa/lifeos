/// L2-054 — the one confirm strip: its state. Every item of a story or a
/// source is chosen, dropped, fixed or, once saved, undone here, and only
/// here; each act goes through [StoryCommit] (requests/L2-062.md 3.4), so a
/// choose is exactly one journaled write and its undo the gate's undo.
///
/// Always true in this file: nothing is written without a tap on choose; the
/// same item is never chosen twice at once (a double tap, a retry after an
/// error and the same input sent again give one write: the item id holds the
/// input id, the write key the item id); an item of another owner is never
/// shown, chosen or undone.
///
/// L2-055: with [ConfirmStrip.askFirst] answering false (the confirm switch
/// is off) a new item that passes [autoSaveStops] is saved right after it
/// came, with the same key a tap would use, marked as saved without asking
/// and with its visible undo; every other item waits for a tap.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show currencyDigits;
import 'package:lifeos/application/story/no_confirm.dart';
import 'package:lifeos/application/story/story_kind_support.dart' show storyDay;
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart' as merge_lib;
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart' show KindPrepare;
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip_log.dart';

/// [merge_lib.mergeIncoming]'s shape, given for tests.
typedef StripMerge =
    Future<List<StripItem>> Function(
      List<StripItem> open,
      List<StripItem> incoming, {
      required StoryKinds kinds,
      required String ownerRef,
      required DateTime now,
    });

/// L2-085: items with their owner's learned values, only in the fields
/// [made] names (item id to field keys).
typedef StripLearn =
    Future<List<StripItem>> Function(
      List<StripItem> items,
      Map<String, Set<String>> made,
    );

class ConfirmStrip extends ChangeNotifier {
  ConfirmStrip({
    required this.commit,
    required this.kinds,
    StripMerge? merge,
    DateTime Function()? clock,
    this.askFirst,
    @visibleForTesting this._autoSaveKinds,
  }) : _merge = merge ?? merge_lib.mergeIncoming,
       _clock = clock ?? DateTime.now;

  final StoryCommit commit;

  /// The confirm switch of [ownerRef]: true = ask before every write. Null,
  /// an error or anything but an answer of false: ask.
  final Future<bool> Function(String ownerRef)? askFirst;

  final Set<String> _withoutAsking = {};
  final Map<String, AutoSaveKind>? _autoSaveKinds;
  int _held = 0;

  /// Counts every start and end of a choose or undo: an add that saw it
  /// move did its twin check against an old set of saved records.
  int _writeEvents = 0;

  /// Runs [f] with no save without asking: an input processed again later
  /// (a pending note, a retry) has no right written day of its own.
  Future<T> withoutAutoSave<T>(Future<T> Function() f) async {
    _held++;
    try {
      return await f();
    } finally {
      _held--;
    }
  }

  /// L2-056: every input and answer of the strip, in order, so a cut of the
  /// app loses no item ([revive]). Kept by the surface through [onKept].
  final List<Map<String, Object?>> _log = [];

  /// Set in the zone of [revive]'s own replay: what it does is not logged
  /// again. A live tap meanwhile runs in its own zone and is logged.
  static const _replay = #confirmStripReplay;
  final Set<String> _revivingInputs = {};
  bool get _replaying => Zone.current[_replay] == true;

  /// Called after each change of the log of an owner: the surface stores
  /// [logOf] that owner in that owner's own place.
  void Function(String ownerRef)? onKept;

  /// Above this many entries whole settled inputs go, oldest first. An
  /// input with an item left on the strip is never cut.
  static const maxLog = 400;

  /// [stored] (the log kept for [ownerRef] before this session revived it)
  /// with this session's log: groups the strip does not hold are kept, so a
  /// keep before the revive never erases them.
  List<Map<String, Object?>> logWith(
    String ownerRef,
    List<Map<String, Object?>> stored,
  ) {
    final here = _joined(_log);
    final known = {
      for (final e in _log)
        if (_groupOf(e) case final g?) here(g),
    };
    final find = _joined(stored);
    final skip = {
      for (final e in stored)
        if (_groupOf(e) case final g? when known.contains(here(g))) find(g),
    };
    return [
      for (final e in stored)
        if (e['w'] == ownerRef)
          if (_groupOf(e) case final g? when !skip.contains(find(g))) e,
      ...logOf(ownerRef),
    ];
  }

  /// The log of [ownerRef] only (another account never reads it).
  List<Map<String, Object?>> logOf(String ownerRef) => [
    for (final e in _log)
      if (e['w'] == ownerRef) Map<String, Object?>.unmodifiable(e),
  ];

  void _keep(String event, String ownerRef, Map<String, Object?> data) {
    // Also after the page closed: a save that ends then is still kept.
    if (_replaying) return;
    _log.add({'e': event, 'w': ownerRef, ...data});
    final owners = _log.length > maxLog ? _trimLog() : const <String>{};
    if (owners.isNotEmpty) notifyListeners();
    for (final o in {ownerRef, ...owners}) {
      onKept?.call(o);
    }
  }

  /// The input an entry belongs to (an item id starts with its input id).
  static String? _groupOf(Map<String, Object?> e) {
    final i = e['i'];
    if (i is Map) return i['id'] is String ? i['id'] as String : null;
    final id = e['id'];
    return id is String ? _inputOfItem(id) : null;
  }

  static String _inputOfItem(String itemId) {
    final c = itemId.indexOf(':');
    return c < 0 ? itemId : itemId.substring(0, c);
  }

  /// Inputs joined by a merge (`k` of an input entry) form one group: they
  /// are kept, replayed and let go together.
  static String Function(String) _joined(List<Map<String, Object?>> log) {
    final up = <String, String>{};
    String find(String x) {
      var r = x;
      while (up[r] != null && up[r] != r) {
        r = up[r]!;
      }
      up[x] = r;
      return r;
    }

    for (final e in log) {
      final g = _groupOf(e);
      final k = e['k'];
      if (g == null || k is! List) continue;
      for (final o in k) {
        if (o is String) up[find(o)] = find(g);
      }
    }
    return find;
  }

  /// Inputs an open or running item of the strip still comes from (a
  /// settled item needs no replay: it is never offered for a write again).
  Set<String> _liveInputs() => {
    for (final i in _items)
      if (i.state == StripItemState.open || _busy.contains(i.itemId)) ...[
        _inputOfItem(i.itemId),
        for (final a in i.alternatives) a.input.inputId,
      ],
  };

  /// Lets go of whole settled groups: oldest first until the log fits, or
  /// every one with [all]. Returns the owners whose log changed.
  Set<String> _trimLog({bool all = false}) {
    final find = _joined(_log);
    final live = {for (final g in _liveInputs()) find(g)};
    final size = <String, int>{};
    for (final e in _log) {
      final g = _groupOf(e);
      if (g != null) size.update(find(g), (n) => n + 1, ifAbsent: () => 1);
    }
    var left = _log.length;
    final drop = <String>{};
    for (final g in size.keys) {
      if (!all && left <= maxLog) break;
      if (live.contains(g)) continue;
      drop.add(g);
      left -= size[g]!;
    }
    if (drop.isEmpty) return const {};
    // Their settled items leave the strip with them: no undo or reopen can
    // then act on an item the log no longer holds.
    _items = List.unmodifiable([
      for (final i in _items)
        if (!drop.contains(find(_inputOfItem(i.itemId)))) i,
    ]);
    final owners = <String>{};
    _log.removeWhere((e) {
      final g = _groupOf(e);
      final out = g != null && drop.contains(find(g));
      if (out) owners.add('${e['w']}');
      return out;
    });
    return owners;
  }

  /// L2-057: nothing of a temporary chat's input enters the log.
  void _keepItem(String event, StripItem it, [Map<String, Object?>? data]) {
    _answered.add(it.itemId);
    if (it.input.temporary) return;
    _keep(event, _ownerOf(it), {'id': it.itemId, ...?data});
  }

  /// Builds the strip again from a kept [log] after a restart: each input is
  /// read again by the same kinds (same item ids, nothing saved without
  /// asking), then every answer is applied in order. A saved item comes back
  /// saved with its journal id, never open: it is not offered for a second
  /// write. The journal readers of [restore] may then correct the states.
  ///
  /// A group the strip already holds (this session logged it) is not
  /// replayed; the kept log is put before what this session logged, also
  /// what a live tap logs while the replay runs.
  Future<void> revive(List<Map<String, Object?>> log) async {
    if (log.isEmpty) return;
    final here = _joined(_log);
    final known = {
      for (final e in _log)
        if (_groupOf(e) case final g?) here(g),
    };
    final find = _joined(log);
    final skip = {
      for (final e in log)
        if (_groupOf(e) case final g? when known.contains(here(g))) find(g),
    };
    final replay = [
      for (final e in log)
        if (_groupOf(e) case final g? when !skip.contains(find(g)))
          Map<String, Object?>.from(e),
    ];
    if (replay.isEmpty) return;
    final inputs = {for (final e in replay) ?_groupOf(e)};
    final before = {for (final i in _items) i.itemId: i};
    _revivingInputs.addAll(inputs);
    try {
      await runZoned(() => _replayLog(replay), zoneValues: {_replay: true});
    } finally {
      // Kept also when a step failed: what was replayed is never lost from
      // the log by the next keep.
      _revivingInputs.removeAll(inputs);
      _log.insertAll(0, replay);
      notifyListeners();
    }
    // Revived open items read what their kind reads from the owner's own
    // data, as after [add]: a rule's preview, the names of their things, a
    // saved twin.
    await _prepare([
      for (final i in _items)
        if (!identical(before[i.itemId], i)) i.itemId,
    ]);
  }

  /// A replayed change is prepared before the next step is replayed, as it
  /// was then: a later choice meets what prepare gave (a twin, a name).
  Future<void> _prepareReplayed(String id) => _prepare([
    for (final i in _items)
      if (i.itemId == id || i.itemId.startsWith('$id~')) i.itemId,
  ]);

  Future<void> _replayLog(List<Map<String, Object?>> log) async {
    for (final e in log) {
      final owner = e['w'];
      if (owner is! String) continue;
      final id = e['id'];
      switch (e['e']) {
        case 'in':
          final input = decodeStoryInput(e['i']);
          if (input == null || input.ownerRef != owner) continue;
          final items = proposeStory(input, kinds.all, now: input.writtenAt);
          final b = e['b'];
          final k = e['k'];
          final had = {for (final i in _items) i.itemId: i};
          // The merge decided as it did then: the same items left out,
          // only the inputs it joined, or kept apart.
          await _addOpen(
            items,
            ownerRef: owner,
            replay: (
              busy: {
                if (b is List)
                  for (final x in b)
                    if (x is String) x,
              },
              within: {
                input.inputId,
                if (k is List)
                  for (final x in k)
                    if (x is String) x,
              },
              apart: e['ap'] == true,
            ),
          );
          // Prepared before the person's fixes of it are replayed: a fix
          // chooses among what prepare offered (their things, the names of
          // a clash), as it did then.
          await _prepare([
            for (final i in _items)
              if (!identical(had[i.itemId], i)) i.itemId,
          ]);
        case 'saved':
          final it = id is String ? item(id) : null;
          final j = e['j'];
          final a = e['a'];
          if (it == null || j is! String || a is! int) continue;
          _replace(
            it.copyWith(
              state: StripItemState.saved,
              journalId: j,
              attempt: a,
              linkLost: e['ll'] == true,
            ),
          );
          if (e['x'] == true) _withoutAsking.add(it.itemId);
        case 'undone':
          final it = id is String ? item(id) : null;
          final a = e['a'];
          if (it == null || a is! int) continue;
          _replace(it.copyWith(state: StripItemState.undone, attempt: a));
        case 'fix':
          final k = e['k'];
          if (id is! String || k is! String) continue;
          final v = decodeFieldValue(e['v']);
          // A value that cannot be read back is asked, never the old one.
          fix(id, k, (e['lost'] == true || !v.ok) ? null : v.value);
          await _prepareReplayed(id);
        case 'alt':
          final n = e['n'];
          if (id is String && n is int) {
            switchAlternative(id, n);
            await _prepareReplayed(id);
          }
        case 'split':
          final n = e['n'];
          if (id is String && n is int) {
            split(id, n);
            await _prepareReplayed(id);
          }
        case 'conflict':
          final c = ConflictChoice.values
              .where((x) => x.name == e['c'])
              .firstOrNull;
          if (id is String && c != null) setConflict(id, c);
        case 'drop':
          if (id is String) drop(id);
        case 'reopen':
          if (id is String) reopen(id);
      }
    }
  }

  /// [itemId] was saved by the strip without a tap and is still saved.
  bool savedWithoutAsking(String itemId) =>
      _withoutAsking.contains(itemId) &&
      item(itemId)?.state == StripItemState.saved;
  final StoryKinds kinds;
  final StripMerge _merge;
  final DateTime Function() _clock;

  List<StripItem> _items = const [];
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// A choose, undo or add that ends after the surface closed changes
  /// nothing on screen.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  final Set<String> _busy = {};

  /// Items the person answered (fixed, switched, split, chose for).
  final Set<String> _answered = {};
  List<SourceStatus> _header = const [];

  /// Every item in the order it came, of every owner (the view shows only
  /// [itemsOf] the owner of now).
  List<StripItem> get items => _items;

  /// The items of [ownerRef], in order.
  List<StripItem> itemsOf(String ownerRef) => [
    for (final i in _items)
      if (_ownerOf(i) == ownerRef) i,
  ];

  /// Source status rows shown above the items (requests/L2-151.md 3.5).
  List<SourceStatus> get header => _header;
  set header(List<SourceStatus> rows) {
    _header = List.unmodifiable(rows);
    notifyListeners();
  }

  /// A choose or undo of [itemId] is running; its buttons are off.
  /// Also while [revive] builds the item again: a tap then would act on a
  /// state the replay has not finished.
  bool isBusy(String itemId) =>
      _busy.contains(itemId) ||
      (!_replaying && _revivingInputs.contains(_inputOfItem(itemId)));

  StripItem? item(String itemId) {
    for (final i in _items) {
      if (i.itemId == itemId) return i;
    }
    return null;
  }

  /// Items of a new input. An item whose id the strip already holds (the same
  /// input processed again after a restart or a retry) is not added again;
  /// the rest are merged with the open items of [ownerRef] (same thing from
  /// two inputs: one item; same as a saved record: a conflict item).
  /// [reading]: how the items were read; only [StoryReading.words] may be
  /// saved without asking.
  Future<void> add(
    List<StripItem> incoming, {
    required String ownerRef,
    StoryReading reading = StoryReading.unknown,
    StripLearn? afterPrepare,
  }) async {
    final known = {for (final i in _items) i.itemId};
    final before = {for (final i in _items) i.itemId: i};
    final held = _held > 0;
    final writes = _writeEvents;
    final r = await _addOpen(incoming, ownerRef: ownerRef);
    _keepInputs(incoming, ownerRef, r);
    // New and merged items read what their kind reads from the owner's own
    // data before anything is chosen or saved.
    await _prepare([
      for (final i in _items)
        if (!identical(before[i.itemId], i)) i.itemId,
    ]);
    // Only this add's own new items of this owner (an add running at the
    // same time keeps its items to itself), with the fields they came with.
    await _learnOnce(afterPrepare, {
      for (final i in incoming)
        if (_ownerOf(i) == ownerRef && !known.contains(i.itemId))
          i.itemId: {for (final f in i.proposal.fields) f.key},
    });
    final unmerged = r.apart;
    if (held) return;
    await _saveWithoutAsking(
      [
        for (final i in incoming)
          if (!known.contains(i.itemId) &&
              !unmerged.contains(i.itemId) &&
              _ownerOf(i) == ownerRef)
            i,
      ],
      // Counted over every item of the input, also those kept apart.
      all: incoming,
      ownerRef: ownerRef,
      reading: reading,
      writes: writes,
    );
  }

  /// The new items of one add that the rule lets through are saved, one
  /// after the other, each exactly as a tap would save it.
  Future<void> _saveWithoutAsking(
    List<StripItem> fresh, {
    required List<StripItem> all,
    required String ownerRef,
    required StoryReading reading,
    required int writes,
  }) async {
    final ask = askFirst;
    if (fresh.isEmpty || ask == null || reading != StoryReading.words) return;
    // L2-057: out of a temporary chat only the person's tap saves.
    if (fresh.any((f) => f.input.temporary)) return;
    bool asking;
    try {
      asking = await ask(ownerRef) != false;
    } on Object {
      asking = true;
    }
    if (asking || _disposed) return;
    final perInput = <String, int>{};
    for (final i in all) {
      perInput.update(i.input.inputId, (n) => n + 1, ifAbsent: () => 1);
    }
    var own = 0;
    final saved = <String>{};
    for (final f in fresh) {
      if (_disposed) return;
      // A choose or undo began or ended since this add began (a tap that
      // finished while the switch was read): the twin check of the new
      // items may have missed its record, so every item left asks.
      if (_writeEvents - writes != own) return;
      // A day without words is the day the person wrote; processed on
      // another day than written, it asks.
      if (storyDay(f.input.writtenAt) != storyDay(_clock())) continue;
      // Read again: a merge may have joined it with another item, or the
      // person may have acted on it meanwhile.
      final it = item(f.itemId);
      // Another write still running (a tap, or the same words of another
      // input): its record is not there yet for the twin check, so ask.
      if (it == null || _busy.isNotEmpty) continue;
      final stops = autoSaveStops(
        it,
        kind: kinds.byId(it.proposal.kindId),
        reading: reading,
        itemsOfInput: perInput[f.input.inputId] ?? 0,
        list: _autoSaveKinds,
      );
      if (stops.isNotEmpty) continue;
      // The same values twice in one add: the second could be a twin of the
      // first, written after its check ran.
      if (!saved.add(_valuesOf(it))) continue;
      final before = _writeEvents;
      await _choose(it.itemId, ownerRefNow: ownerRef, withoutAsking: true);
      own += _writeEvents - before;
    }
  }

  /// Logs each new input with the merge's result: the items it left out
  /// (`b`), kept apart (`ap`), the inputs it joined with (`k`).
  void _keepInputs(
    List<StripItem> incoming,
    String ownerRef,
    ({Set<String> apart, Set<String> busy}) r,
  ) {
    final kept = {
      for (final e in _log)
        if (e['e'] == 'in' && e['i'] is Map) (e['i'] as Map)['id'],
    };
    for (final i in incoming) {
      final id = i.input.inputId;
      if (_ownerOf(i) != ownerRef ||
          i.source != null ||
          i.input.temporary ||
          !kept.add(id)) {
        continue;
      }
      final links = <String>{
        for (final it in _items)
          if (it.alternatives.any((a) => a.input.inputId == id)) ...[
            _inputOfItem(it.itemId),
            for (final a in it.alternatives) a.input.inputId,
          ],
      }..remove(id);
      _keep('in', ownerRef, {
        'i': encodeStoryInput(i.input),
        if (r.busy.isNotEmpty) 'b': [...r.busy],
        if (r.apart.isNotEmpty) 'ap': true,
        if (links.isNotEmpty) 'k': [...links],
      });
    }
  }

  static String _valuesOf(StripItem i) => [
    i.proposal.kindId,
    for (final f in i.proposal.fields) '${f.key}=${f.value}',
  ].join('|');

  /// Returns the ids kept apart without a merge (never saved without
  /// asking: no twin or conflict check ran on them).
  /// [replay]: the merge's decision as logged (see [revive]).
  Future<({Set<String> apart, Set<String> busy})> _addOpen(
    List<StripItem> incoming, {
    required String ownerRef,
    ({Set<String> busy, Set<String> within, bool apart})? replay,
  }) async {
    for (var attempt = 0; ; attempt++) {
      final known = {for (final i in _items) i.itemId};
      final fresh = [
        for (final i in incoming)
          if (!known.contains(i.itemId) && _ownerOf(i) == ownerRef) i,
      ];
      if (fresh.isEmpty) return (apart: <String>{}, busy: <String>{});
      final before = _items;
      final busyBefore = {..._busy};
      final out = {
        ..._busy,
        ...?replay?.busy,
        for (final i in _items)
          if (replay == null && isBusy(i.itemId)) i.itemId,
      };
      // L2-057: a temporary chat's input is never merged with another kind.
      final temporary = fresh.first.input.temporary;
      bool mergeable(StripItem i) =>
          i.input.temporary == temporary &&
          i.state == StripItemState.open &&
          !out.contains(i.itemId) &&
          (replay == null ||
              replay.within.contains(_inputOfItem(i.itemId)) ||
              i.alternatives.any(
                (a) => replay.within.contains(a.input.inputId),
              ));
      if (replay != null && replay.apart) {
        _items = List.unmodifiable([..._items, ...fresh]);
        notifyListeners();
        return (apart: {for (final f in fresh) f.itemId}, busy: out);
      }
      final open = [
        for (final i in _items)
          // An item being saved is not merged into: its answer would replace
          // the merged reading.
          if (_ownerOf(i) == ownerRef && mergeable(i)) i,
      ];
      final merged = await _merge(
        open,
        fresh,
        kinds: kinds,
        ownerRef: ownerRef,
        now: _clock(),
      );
      // The strip changed while the merge ran (an item chosen, fixed,
      // dropped or cleared, another input added): the merge read an old
      // strip and would bring back an old value or lose the new input. It
      // is read again; after three tries the new items stay apart.
      if (!identical(_items, before) ||
          _busy.length != busyBefore.length ||
          !_busy.containsAll(busyBefore)) {
        if (attempt < 2) continue;
        final ids = {for (final i in _items) i.itemId};
        _items = List.unmodifiable([
          ..._items,
          for (final f in fresh)
            if (ids.add(f.itemId)) f,
        ]);
        notifyListeners();
        return (apart: {for (final f in fresh) f.itemId}, busy: out);
      }
      final byId = {for (final m in merged) m.itemId: m};
      final next = [
        for (final i in _items)
          _ownerOf(i) == ownerRef && mergeable(i)
              ? (byId.remove(i.itemId) ?? i)
              : i,
      ];
      for (final m in merged) {
        if (byId.containsKey(m.itemId) &&
            !next.any((x) => x.itemId == m.itemId)) {
          next.add(m);
        }
      }
      _items = List.unmodifiable(next);
      notifyListeners();
      return (apart: <String>{}, busy: out);
    }
  }

  /// Saved and undone items found again by their keys after a restart;
  /// [isApplied] and [isUndone] read the gate's journal.
  Future<void> restore({
    required Future<bool> Function(String journalId) isApplied,
    required Future<bool> Function(String journalId) isUndone,
  }) async {
    if (_items.isEmpty) return;
    final found = await commit.restore(
      _items,
      isApplied: isApplied,
      isUndone: isUndone,
    );
    final byId = {for (final f in found) f.itemId: f};
    _items = List.unmodifiable([for (final i in _items) byId[i.itemId] ?? i]);
    notifyListeners();
  }

  /// Saves [itemId]: exactly one write. Ignored while it runs, when the item
  /// cannot be chosen, or when it belongs to another owner than
  /// [ownerRefNow] (then nothing is written and the item says so).
  Future<void> choose(String itemId, {required String ownerRefNow}) =>
      _choose(itemId, ownerRefNow: ownerRefNow, withoutAsking: false);

  Future<void> _choose(
    String itemId, {
    required String ownerRefNow,
    required bool withoutAsking,
  }) async {
    final it = item(itemId);
    if (it == null || isBusy(itemId) || !it.canChoose) return;
    _busy.add(itemId);
    _writeEvents++;
    notifyListeners();
    StripItem out;
    try {
      out = it.source != null
          ? await commit.chooseSource(
              it,
              ownerRef: it.input.ownerRef,
              ownerRefNow: ownerRefNow,
              now: _clock(),
            )
          : await commit.choose(
              it,
              ownerRefNow: ownerRefNow,
              now: _clock(),
              withoutAsking: withoutAsking,
            );
    } on Object {
      // Not known whether it was written: the item stays open with the SAME
      // key, so a second tap finds the first write (duplicate), never a
      // second record.
      out = it.copyWith(note: StripNote.failed);
    } finally {
      _busy.remove(itemId);
      _writeEvents++;
    }
    // Only a write of this call is marked; a tap's write never is, and a
    // duplicate answer keeps what the first write was.
    if (withoutAsking &&
        out.state == StripItemState.saved &&
        out.note == StripNote.none) {
      _withoutAsking.add(itemId);
    } else if (!withoutAsking &&
        out.state == StripItemState.saved &&
        out.note == StripNote.none) {
      _withoutAsking.remove(itemId);
    }
    if (out.state == StripItemState.saved &&
        it.state != StripItemState.saved &&
        out.journalId != null) {
      _keepItem('saved', out, {
        'j': out.journalId,
        'a': out.attempt,
        if (_withoutAsking.contains(itemId)) 'x': true,
        if (out.linkLost) 'll': true,
      });
    }
    _replace(out);
  }

  /// Undoes a saved item through the gate with the owner of now.
  Future<void> undo(String itemId, {required String ownerRefNow}) async {
    final it = item(itemId);
    if (it == null || isBusy(itemId) || !canUndo(it)) {
      return;
    }
    _busy.add(itemId);
    _writeEvents++;
    notifyListeners();
    StripItem out;
    try {
      out = await commit.undo(it, ownerRefNow: ownerRefNow);
    } on Object {
      out = it.copyWith(note: StripNote.failed);
    } finally {
      _busy.remove(itemId);
      _writeEvents++;
    }
    if (out.state == StripItemState.undone) {
      _keepItem('undone', out, {'a': out.attempt});
    }
    _replace(out);
  }

  /// Saves nothing for [itemId] and does not offer it again.
  void drop(String itemId) {
    final it = item(itemId);
    if (it == null || isBusy(itemId)) return;
    if (it.state != StripItemState.open) return;
    _keepItem('drop', it);
    _replace(commit.drop(it));
  }

  /// Changes one field of the shown proposal; checked again. A saved item is
  /// not fixed here (a later change is its own act).
  void fix(String itemId, String key, Object? value) {
    final it = item(itemId);
    if (it == null || isBusy(itemId)) return;
    if (it.state != StripItemState.open) return;
    final v = encodeFieldValue(value);
    _keepItem('fix', it, {'k': key, 'v': v.value, if (!v.ok) 'lost': true});
    _replace(commit.fix(it, key, value, _clock()));
    unawaited(_prepare([itemId]));
  }

  /// The async step of a [KindPrepare] kind ([StoryCommit.prepare]) on open
  /// items, after they are added and after every fix or switch: the card
  /// shows what the kind reads from the owner's own data (a rule's preview of
  /// exactly the shown words, the names of their things, a name clash)
  /// before the person chooses. Nothing is written. A change of the item
  /// meanwhile wins: the prepared copy is dropped; a failed read leaves the
  /// item as it was (its kind asks).
  Future<void> _prepare(List<String> itemIds) async {
    for (final id in itemIds) {
      final it = item(id);
      if (it == null || it.state != StripItemState.open) continue;
      if (it.source != null || isBusy(id)) continue;
      final kind = kinds.byId(it.proposal.kindId);
      if (kind is! KindPrepare && kind is! KindDuplicates) continue;
      final StripItem out;
      try {
        out = await commit.prepare(it, _clock(), twins: true);
      } on Object {
        continue;
      }
      if (_disposed || !identical(item(id), it) || isBusy(id)) continue;
      if (out.note == StripNote.foreignOwner) continue;
      _replace(out);
    }
  }

  /// L2-085: the learned values of the fields the first prepare made (the
  /// person's card), once. [cameWith]: this add's new items with the fields
  /// they had before; those took their rules before the merge. An item the
  /// person answered since it is shown, or one being saved, stays as it is;
  /// a failure leaves every item as it was.
  Future<void> _learnOnce(
    StripLearn? learn,
    Map<String, Set<String>> cameWith,
  ) async {
    if (learn == null) return;
    final now = <StripItem>[];
    final made = <String, Set<String>>{};
    for (final MapEntry(key: id, value: had) in cameWith.entries) {
      final it = item(id);
      if (it == null || it.state != StripItemState.open) continue;
      if (isBusy(id) || _answered.contains(id)) continue;
      final fresh = {
        for (final f in it.proposal.fields)
          if (!had.contains(f.key)) f.key,
      };
      if (fresh.isEmpty) continue;
      now.add(it);
      made[id] = fresh;
    }
    if (now.isEmpty) return;
    final List<StripItem> out;
    try {
      out = await learn(now, made);
    } on Object {
      return;
    }
    if (_disposed || out.length != now.length) return;
    final changed = <String>[];
    for (var k = 0; k < now.length; k++) {
      final id = now[k].itemId;
      if (identical(out[k], now[k]) || out[k].itemId != id) continue;
      if (!identical(item(id), now[k]) || isBusy(id)) continue;
      _replace(out[k]);
      changed.add(id);
    }
    // A learned value can change what the kind reads (the saved twin): read
    // again with it, so the card shows what a choose would write. Learned
    // values are confirmed; the prepare keeps them.
    await _prepare(changed);
  }

  /// Shows another reading of the same words (the item id stays).
  void switchAlternative(String itemId, int shown) {
    final it = item(itemId);
    if (it == null || isBusy(itemId)) return;
    if (it.state != StripItemState.open) return;
    if (shown < 0 || shown >= it.alternatives.length || shown == it.shown) {
      return;
    }
    _keepItem('alt', it, {'n': shown});
    _replace(commit.switchAlternative(it, shown, _clock()));
    unawaited(_prepare([itemId]));
  }

  /// A merged alternative of another input taken out as its own item, so
  /// the person can keep both; the rest stays in place, the new item right
  /// after it. Nothing is written.
  void split(String itemId, int index) {
    final it = item(itemId);
    if (it == null || isBusy(itemId)) return;
    final parts = commit.split(it, index, _clock());
    if (parts == null) return;
    _keepItem('split', it, {'n': index});
    _items = List.unmodifiable([
      for (final i in _items)
        if (i.itemId == itemId) ...[parts.$1, parts.$2] else i,
    ]);
    notifyListeners();
    unawaited(_prepare([parts.$1.itemId, parts.$2.itemId]));
  }

  /// An undone item may be saved again (a new attempt, a new key).
  void reopen(String itemId) {
    final it = item(itemId);
    if (it == null || isBusy(itemId)) return;
    if (it.state != StripItemState.undone) return;
    _keepItem('reopen', it);
    _replace(commit.reopen(it));
  }

  /// What the person chose for an item that meets a saved record.
  void setConflict(String itemId, ConflictChoice c) {
    final it = item(itemId);
    if (it == null || isBusy(itemId)) return;
    if (it.state != StripItemState.open) return;
    _keepItem('conflict', it, {'c': c.name});
    _replace(it.copyWith(conflict: c));
  }

  /// L2-057: the temporary chat is left: its items leave the strip (open
  /// ones unsaved, saved ones keep their record). The log never held them.
  void dropTemporary() {
    final before = _items.length;
    _items = List.unmodifiable([
      for (final i in _items)
        if (!i.input.temporary || _busy.contains(i.itemId)) i,
    ]);
    if (_items.length != before) notifyListeners();
  }

  /// Items no longer needed on screen (all settled) are let go; a saved item
  /// keeps its undo until then.
  void clearSettled() {
    _items = List.unmodifiable([
      for (final i in _items)
        if (i.state == StripItemState.open || _busy.contains(i.itemId)) i,
    ]);
    // The log lets go of whole groups no item is left of; an input with an
    // item still on the strip keeps every entry (also a saved sibling's).
    for (final o in _trimLog(all: true)) {
      onKept?.call(o);
    }
    notifyListeners();
  }

  void _replace(StripItem out) {
    _items = List.unmodifiable([
      for (final i in _items) i.itemId == out.itemId ? out : i,
    ]);
    notifyListeners();
  }

  static String _ownerOf(StripItem i) => i.input.ownerRef;
}

/// A saved item with a journal row can be undone; nothing else can.
bool canUndo(StripItem i) =>
    i.state == StripItemState.saved && i.journalId != null;

/// Whether an item meets a saved record and asks what to do.
bool hasConflict(StripItem i) =>
    i.duplicate == DuplicateVerdict.likely && i.existing != null;

/// The open fields of the shown proposal: asked by the kind, a gap of the
/// check, or a problem of the validator.
Set<String> openFieldsOf(StripItem i) => {
  for (final f in i.proposal.fields)
    if (f.asked) f.key,
  for (final g in i.verdict.gapsOf(0)) g.key,
  for (final p in i.problems) p.key,
};

/// The currency of a money field cannot be known from the words and may not
/// be confirmed (L2-061): the item is not saved.
bool currencyBlocked(StripItem i) =>
    i.verdict.gapsOf(0).any((g) => g.blocked && g.key == 'currency');

/// [text] typed in the fix sheet as minor units of [currency]: '250',
/// '250,50', '1.250,50', '1,250.50'. Null when it is not a plain positive
/// amount or has more decimals than the currency (asked, never rounded).
int? minorOf(String text, String currency) {
  final t = text.trim().replaceAll(RegExp(r'[\s  ]'), '');
  if (!RegExp(r'^\d[\d.,]*$').hasMatch(t)) return null;
  final digits = currencyDigits(currency);
  final lastDot = t.lastIndexOf('.');
  final lastComma = t.lastIndexOf(',');
  String whole;
  var frac = '';
  if (lastDot >= 0 && lastComma >= 0) {
    final dec = lastDot > lastComma ? '.' : ',';
    final thou = dec == '.' ? ',' : '.';
    final at = t.lastIndexOf(dec);
    whole = t.substring(0, at);
    frac = t.substring(at + 1);
    if (frac.contains(thou) || whole.contains(dec)) return null;
    if (!_groupsOk(whole, thou)) return null;
    whole = whole.replaceAll(thou, '');
  } else if (lastDot >= 0 || lastComma >= 0) {
    final mark = lastDot >= 0 ? '.' : ',';
    final pieces = t.split(mark);
    final tail = pieces.last;
    // One mark followed by 1..digits figures is the decimal mark; groups of
    // three after a first group are thousands ("1.250", "12,500,000"). With
    // three decimals (KWD, BHD, ...) "12.500" could be either: asked.
    if (pieces.length == 2 && tail.length == 3 && digits == 3) return null;
    if (pieces.length == 2 && tail.isNotEmpty && tail.length != 3) {
      whole = pieces.first;
      frac = tail;
    } else if (_groupsOk(t, mark)) {
      whole = t.replaceAll(mark, '');
    } else {
      return null;
    }
  } else {
    whole = t;
  }
  if (whole.isEmpty || frac.length > digits) return null;
  // Larger than any real amount (and than int): asked, never thrown.
  if (whole.replaceFirst(RegExp('^0+'), '').length > 12) return null;
  final minor =
      int.parse(whole) * _pow10(digits) +
      (frac.isEmpty ? 0 : int.parse(frac.padRight(digits, '0')));
  return minor > 0 ? minor : null;
}

bool _groupsOk(String t, String mark) {
  final g = t.split(mark);
  if (g.first.isEmpty || g.first.length > 3) return g.length == 1;
  // A first group of thousands never starts with 0 ('0.500' is half a unit
  // or a typo, never five hundred): asked.
  if (g.length > 1 && g.first.startsWith('0')) return false;
  return g.skip(1).every((x) => x.length == 3);
}

int _pow10(int n) {
  var r = 1;
  for (var i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}

/// A plain positive number typed in the fix sheet ('2', '2,5', '0.75').
double? numberOf(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(t)) return null;
  final v = double.parse(t);
  return v > 0 ? v : null;
}

/// The local day of [d] as the strip stores it.
String dayKeyOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// '14:05' of a time.
String timeKeyOf(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

/// [m] in the words of [locale] ('₺250,00', '$40.00'); exact minor units.
String formatMoney(Money m, String locale) {
  final digits = currencyDigits(m.currency);
  if (m.currency == currencyAsked) {
    // The amount as told; its currency is asked (no symbol is made up).
    return NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: digits,
    ).format(m.minor / _pow10(digits));
  }
  final f = NumberFormat.currency(
    locale: locale,
    name: m.currency,
    symbol: _symbolOf(m.currency, locale),
    decimalDigits: digits,
  );
  final whole = m.minor ~/ _pow10(digits);
  final rest = m.minor % _pow10(digits);
  // Built from integers: no rounding of a double changes a cent.
  return f.format(whole + rest / _pow10(digits));
}

String _symbolOf(String currency, String locale) {
  try {
    return NumberFormat.simpleCurrency(
      locale: locale,
      name: currency,
    ).currencySymbol;
  } on Object {
    return currency;
  }
}

/// The value of [f] as words for the strip; null when it is asked.
String? showValue(SourcedField f, String locale) {
  final v = f.value;
  if (v == null) return null;
  return switch (v) {
    Money m => formatMoney(m, locale),
    Quantity q =>
      '${NumberFormat.decimalPattern(locale).format(q.value)} '
          '${q.unit}',
    String s when f.spec is DaySpec => _showDay(s, locale),
    _ => '$v',
  };
}

String _showDay(String key, String locale) {
  final d = DateTime.tryParse(key);
  if (d == null) return key;
  try {
    return DateFormat.yMMMd(locale).format(d);
  } on Object {
    return key;
  }
}

/// The record an item met, in its short words.
String? existingSummary(StripItem i) => i.existing?.summary;

/// Re-exported for the view and the surfaces.
typedef StripConflict = ConflictChoice;
typedef StripSource = SourceRecordRef;
typedef StripExisting = ExistingRecord;
