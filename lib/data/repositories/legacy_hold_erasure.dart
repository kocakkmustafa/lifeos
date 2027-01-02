// A record erased for good leaves the protected copy of the old store too
// (L2-031, L2-045). Writes only `legacy_holds`; the old store is only read.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/legacy_copy_brain.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/legacy_entry_lists.dart';
import 'package:lifeos/data/repositories/legacy_erasure_log.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:lifeos/data/repositories/streak_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart'
    show kBodyRecordKind;
import 'package:lifeos/data/repositories/write/brain_rows.dart' show BrainKinds;
import 'package:lifeos/data/repositories/write/health_entry_writes.dart'
    show kHealthEntryKind;
import 'package:lifeos/data/repositories/write/person_card_writes.dart'
    show kPersonCardKind;
import 'package:lifeos/data/repositories/write/vitals_record_writes.dart'
    show kVitalsRecordKind;
import 'package:lifeos/domain/capture/surface_key.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';

/// What the old store holds now under one source ref: [value], or nothing
/// (null). When the store cannot be read there is no answer at all.
typedef LegacyLive = ({LegacyCopyValue? value});

/// Reads one source ref of the old store; null = cannot be read now.
typedef LegacyLiveReader = Future<LegacyLive?> Function(String sourceRef);

/// Whether the guest record under a source ref can have become one of an
/// account: null = no; `until` = when the move of its store had ended (null:
/// not noted), so that a copy made later is of a record that stayed.
typedef LegacyWentTo =
    ({int? until})? Function(String ownerRef, String sourceRef);

/// Takes one erased record out of `legacy_holds`. The old store decides: a
/// hold whose old value is gone goes, a hold whose old value still stands (a
/// list without the erased entry, a day with its earlier mood) takes the
/// value of now, as the next copy would do. A hold the old store cannot
/// answer for stays. Holds of other owners are never read or changed, with
/// one exception: a guest's record that became the first account's keeps its
/// earlier copy under the guest, and that copy goes with it ([wentTo]).
class LegacyHoldEraser {
  LegacyHoldEraser(
    this.db, {
    required this.live,
    required this.ownsUnclaimed,
    required this.wentTo,
  });

  final AppDatabase db;
  final LegacyLiveReader live;

  /// Are the old records without a named owner those of [ownerRef]?
  /// [brain]: those of the brain, which has a decision of its own.
  final bool Function(String ownerRef, {bool brain}) ownsUnclaimed;

  /// Which guest records became those of an account.
  final LegacyWentTo wentTo;

  static const _guest = 'guest';

  /// Added to the reason of a held brain cell that moved ([markMoved]).
  static const _movedMark = '; went to the first account';

  /// A page read before the end of a move is written this much later at most.
  static const pageMs = 60000;

  static const _trackers = 'lifeos_categories';
  static const _trackerChildren = [
    'lifeos_category_entries',
    'lifeos_category_plans',
  ];

  /// Boxes with one record per key and many of them: a record is found by its
  /// key there, and their values are not searched for its id.
  static const _byKeyOnly = [
    ..._trackerChildren,
    'health_daily_entries',
    'finance_daily_entries',
  ];

  static final List<String> _boxes = [
    for (final e in kLegacyKindMap)
      if (e.store == LegacyStore.box &&
          e.outcome != LegacyOutcome.exempt &&
          !e.name.contains('#'))
        e.name,
  ];
  static final List<String> _tables = [
    for (final e in kLegacyKindMap)
      if (e.store == LegacyStore.drift && e.outcome != LegacyOutcome.exempt)
        legacyColumnOf(e.name),
  ];

  static String _scopeOf(String ownerRef) =>
      ownerRef.startsWith('acct:') ? ownerRef.substring(5) : ownerRef;

  /// Every ref under which the record [id] of [ownerRef] can be held itself.
  static List<String> _refsOf(String id, String ownerRef) {
    final scope = _scopeOf(ownerRef);
    const list = TrackerHiveExecutor.journalListId;
    return [
      for (final box in _boxes) ...[
        for (final key in [
          id,
          '$scope::$id',
          '$scope::$id::aside',
          'o:$ownerRef|$id',
        ])
          'hive/$box/${legacyHiveKeyRef(key)}',
      ],
      // The journal is one list per owner; its writers name it `<list>@<owner>`.
      if (id == '$list@$ownerRef')
        for (final key in [list, '$scope::$list'])
          'hive/lifeos/${legacyHiveKeyRef(key)}',
      for (final table in _tables) 'drift/$table/${legacyEncode([id])}',
      for (final table in const ['cells', 'edges'])
        for (final stored in [
          id,
          '$kLegacyBrainScopeMarker${ownerRef.length}:$ownerRef:$id',
        ])
          'brain/$table/$stored',
    ];
  }

  /// Takes the record [id] of [ownerRef] out of the copy. Repeatable. False:
  /// a store that decides could not be read, so a copy may be left.
  ///
  /// Without [proof] the person erases the record for good now. With it the
  /// copy lets go only of what it held when that happened: a copy written
  /// later shows that the record was there again.
  ///
  /// [gone]: told when the copy of the record itself was taken out.
  Future<bool> erase(
    String id,
    String ownerRef, {
    LegacyProof? proof,
    void Function()? gone,
  }) async {
    if (id.isEmpty || !isClaimedOwnerRef(ownerRef)) return true;
    LegacyErasureLog.add(() => _erase(id, ownerRef, proof));
    return _erase(id, ownerRef, proof, gone);
  }

  /// An erasure of [id] had begun, and the record was written again since.
  /// Where it stands the copy takes what stands, as the next copy would do:
  /// what it held before may still have the erased part. A missing record
  /// keeps its copy. False: a store could not be read.
  Future<bool> renew(String id, String ownerRef) async {
    if (id.isEmpty || !isClaimedOwnerRef(ownerRef)) return true;
    LegacyErasureLog.add(() => _renew(id, ownerRef));
    return _renew(id, ownerRef);
  }

  Future<bool> _renew(String id, String ownerRef) => db.transaction(() async {
    var all = true;
    final refs = _refsOf(id, ownerRef);
    for (final h in await _holds(
      ownerRef,
      'source_ref IN (${List.filled(refs.length, '?').join(',')})',
      refs,
    )) {
      if (h.payload == kLegacySealedPayload || _isJournalList(h.sourceRef)) {
        continue;
      }
      final now = await live(h.sourceRef);
      if (now == null) all = false;
      final v = now?.value;
      if (v == null ||
          v.ownerRef != h.ownerRef ||
          LegacyEntryLists.marked(h.sourceRef, v.value)) {
        continue;
      }
      await _refresh(h, v);
    }
    return all;
  });

  /// The record [id] of [ownerRef] left the store [place] (`hive/<box>`,
  /// `drift/<table>`) by the person's own deletion at [ts], and the undo time
  /// is over. Where it stands again, or was copied since, nothing goes.
  /// False: the store could not be read.
  Future<bool> leave(String place, String id, String ownerRef, int ts) =>
      db.transaction(() async {
        var all = true;
        for (final owner in {ownerRef, _guest}) {
          final refs = [
            for (final ref in _refsOf(id, owner))
              if (ref.startsWith('$place/')) ref,
          ];
          for (final h in await _holds(
            owner,
            'source_ref IN (${List.filled(refs.length, '?').join(',')})',
            refs,
          )) {
            if (h.heldAt > ts || h.payload == kLegacySealedPayload) continue;
            if (owner != ownerRef && !(_ofGuest(h) && _went(h, ownerRef)) ||
                h.ownerRef.isEmpty &&
                    !_mayTouch(h, legacyDecode(h.payload), ownerRef)) {
              continue;
            }
            final now = await live(h.sourceRef);
            if (now == null) all = false;
            if (now != null && now.value == null) await _delete(h);
          }
        }
        return all;
      });

  /// The guest's copies of records that went to the account [ownerRef] and
  /// stand there: from then on the account's own copy follows the record,
  /// the guest's would keep what it was. [at]: the ref in the account of a
  /// ref of the guest. A record in [undoable] waits.
  Future<void> follow(
    String ownerRef,
    String Function(String sourceRef) at, {
    required Set<String> undoable,
  }) async {
    for (final h in await _holds(_guest, '1 = 1', const [])) {
      if (h.payload == kLegacySealedPayload || !_ofGuest(h)) continue;
      if (!_went(h, ownerRef)) continue;
      if (h.sourceRef.startsWith('brain/') && !h.moved) continue;
      if (undoable.contains(legacyRecordIdOf(h.sourceRef))) continue;
      final to = at(h.sourceRef);
      if (to == h.sourceRef) continue;
      await db.transaction(() async {
        final here = await live(h.sourceRef);
        final there = (await live(to))?.value;
        if (here == null || there == null) return;
        final list = LegacyEntryLists.has(h.sourceRef);
        if (here.value?.ownerRef == _guest || list && here.value != null) {
          return;
        }
        final LegacyHoldDraft d;
        try {
          d = LegacyCopyPlan.holdOf(there);
        } on LegacyCodecRefused {
          return;
        }
        await db.customStatement(
          'INSERT OR IGNORE INTO legacy_holds (id, owner_ref, source_ref, '
          'legacy_store, legacy_name, reason, payload, held_at) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
          [
            LegacyCopier.holdId(d.ownerRef, d.sourceRef),
            d.ownerRef,
            d.sourceRef,
            d.legacyStore,
            d.legacyName,
            d.reason,
            d.payload,
            DateTime.now().toUtc().millisecondsSinceEpoch,
          ],
        );
        if (!list) return _delete(h);
        // An entry the account no longer has keeps its own story.
        var rest = legacyDecode(h.payload);
        for (final id in LegacyEntryLists.ids(there.value)) {
          rest = _without(rest, id);
        }
        LegacyEntryLists.ids(rest).isEmpty
            ? await _delete(h)
            : await _write(h, legacyEncode(rest));
      });
    }
  }

  /// The copies that name no owner, before an erase of everything a person
  /// has. `missing`: whose record is gone already or cannot be read, `stood`:
  /// what the others are of. Null: there is no copy at all.
  Future<({Set<String> missing, Map<String, String> stood})?> unnamed() async {
    final any = await db
        .customSelect('SELECT 1 FROM legacy_holds LIMIT 1')
        .get();
    final running = await db
        .customSelect(
          'SELECT 1 FROM legacy_copy_runs WHERE finished_at IS NULL LIMIT 1',
        )
        .get();
    if (any.isEmpty && running.isEmpty) return null;
    final missing = <String>{};
    final stood = <String, String>{};
    for (final h in await _holds('', '1 = 1', const [])) {
      final v = (await _liveOrNull(h.sourceRef))?.value;
      v == null
          ? missing.add(h.sourceRef)
          : stood[h.sourceRef] = _payloadOf(v) ?? '';
    }
    return (missing: missing, stood: stood);
  }

  /// Like [live], and no answer where the store fails.
  Future<LegacyLive?> _liveOrNull(String sourceRef) async {
    try {
      return await live(sourceRef);
    } catch (_) {
      return null;
    }
  }

  static String? _payloadOf(LegacyCopyValue v) {
    try {
      return LegacyCopyPlan.holdOf(v).payload;
    } on LegacyCodecRefused {
      return null;
    }
  }

  /// After an erase of everything [ownerRef] had: a copy of theirs (one that
  /// was written meanwhile) or without an owner goes when its record went,
  /// and takes what is left of a record the erase cut something out of
  /// ([stood]: what it was before). What was [missing] before and names
  /// nobody, or somebody else, stays, unless the [whole] phone was this
  /// person's. [only]: the refs still to be asked, null for all. Answers
  /// those whose store could not be read.
  Future<Set<String>> sweep(
    String ownerRef, {
    required Set<String> missing,
    required bool whole,
    Set<String>? only,
    Map<String, String> stood = const {},
  }) async {
    Future<Set<String>> take() => db.transaction(() async {
      final unread = <String>{};
      for (final h in await _holds(ownerRef, '1 = 1', const [])) {
        if (only != null && !only.contains(h.sourceRef)) continue;
        if (!whole &&
            h.ownerRef.isEmpty &&
            missing.contains(h.sourceRef) &&
            !_namesOwner(h, ownerRef)) {
          continue;
        }
        final now = await _liveOrNull(h.sourceRef);
        if (now == null) {
          unread.add(h.sourceRef);
        } else if (now.value case final v?
            when h.ownerRef.isEmpty || v.ownerRef == h.ownerRef) {
          final was = stood[h.sourceRef];
          if (was != null && was != _payloadOf(v)) await _refresh(h, v);
        } else {
          await _delete(h);
        }
      }
      return unread;
    });
    LegacyErasureLog.add(take);
    return take();
  }

  /// Whether a hold without an owner names [ownerRef] in its key (some boxes
  /// have the scope itself as key) or in its value.
  static bool _namesOwner(_Hold h, String ownerRef) {
    final scope = _scopeOf(ownerRef);
    final value = h.payload == kLegacySealedPayload
        ? null
        : legacyDecode(h.payload);
    return _keyOf(
          h.sourceRef,
        ).replaceFirst('s:', '').split('::').contains(scope) ||
        value is Map && value['scope'] == scope ||
        ownerRef ==
            (h.sourceRef.startsWith('brain/')
                ? legacyBrainNamedOwner(h.sourceRef, value)
                : legacyNamedOwner(h.sourceRef, value));
  }

  /// Takes the one hold of a row that is only marked as deleted, when nothing
  /// brings the row back.
  Future<void> eraseMarked(String sourceRef, String ownerRef) =>
      db.transaction(() async {
        for (final h in await _holds(ownerRef, 'source_ref = ?', [sourceRef])) {
          final now = await live(sourceRef);
          if (h.ownerRef == ownerRef && now != null && now.value == null) {
            await _delete(h);
          }
        }
      });

  /// Whether [proof] speaks of what [h] holds. A row that carries its own
  /// mark is the deleted one, whenever the copy took it.
  static bool _allowed(_Hold h, LegacyProof? proof) {
    if (proof == null) return true;
    if (!proof._reaches(h.sourceRef)) return false;
    if (h.heldAt <= proof.ts) return true;
    // A list is held anew with every entry: the proof has looked whether this
    // one was met since (`LegacyDebtSort.seen`).
    if (LegacyEntryLists.has(h.sourceRef)) return true;
    if (!h.sourceRef.startsWith('drift/')) return false;
    final row = h.payload == kLegacySealedPayload
        ? null
        : legacyDecode(h.payload);
    return row is Map && row['deleted_at'] != null;
  }

  Future<bool> _erase(
    String id,
    String ownerRef,
    LegacyProof? proof, [
    void Function()? gone,
  ]) async {
    final ended = proof?.kinds != null;
    final any = await db
        .customSelect('SELECT 1 FROM legacy_holds LIMIT 1')
        .get();
    if (any.isEmpty) return true;
    return db.transaction(() async {
      var all = true;
      final refs = _refsOf(id, ownerRef);
      final own = await _holds(
        ownerRef,
        'source_ref IN (${List.filled(refs.length, '?').join(',')})',
        refs,
      );
      for (final h in own) {
        if (!_allowed(h, proof)) continue;
        all = await _settle(h, id, ownerRef, _Found.itself, ended, gone) && all;
      }
      // A deletion speaks of its own record; its children have their own.
      if (!ended &&
          own.any((h) => h.sourceRef.startsWith('hive/$_trackers/'))) {
        for (final box in _trackerChildren) {
          for (final h in await _naming(id, ownerRef, 'hive/$box/')) {
            if (!_allowed(h, proof)) continue;
            all = await _settle(h, id, ownerRef, _Found.child, ended) && all;
          }
        }
      }
      final skip = List.filled(_byKeyOnly.length, '?').join(',');
      for (final h in await _naming(
        id,
        ownerRef,
        'hive/',
        and: 'AND legacy_name NOT IN ($skip)',
        args: _byKeyOnly,
      )) {
        if (!_allowed(h, proof)) continue;
        all = await _settle(h, id, ownerRef, _Found.inside, ended) && all;
      }
      if (ownerRef != _guest) {
        all = await _eraseMoved(id, ownerRef, proof) && all;
      }
      await _eraseWords(id, ownerRef, proof);
      return all;
    });
  }

  /// The sentence the captured record [id] was made from, when it went with
  /// the record: its row is gone, and the record's id carries its key.
  Future<void> _eraseWords(
    String id,
    String ownerRef,
    LegacyProof? proof,
  ) async {
    final key = surfaceKeyIn(id);
    if (key == null) return;
    const prefix = 'drift/capture_candidates/';
    for (final h in [
      for (final owner in {ownerRef, _guest})
        ...await _holds(owner, 'substr(source_ref, 1, ${prefix.length}) = ?', [
          prefix,
        ]),
    ]) {
      if (h.ownerRef.isEmpty || h.payload == kLegacySealedPayload) continue;
      if (proof != null && h.heldAt > proof.ts) continue;
      final row = legacyDecode(h.payload);
      if (row is! Map) continue;
      final ref = '${row['source_ref'] ?? ''}'.trim();
      if (ref.isEmpty || surfaceKey('${row['owner_ref']}', ref) != key) {
        continue;
      }
      final now = await live(h.sourceRef);
      if (now != null && now.value == null) await _delete(h);
    }
  }

  /// The copies of [id] made while it was the guest's, when it went to
  /// [ownerRef] since. A record the guest still has, had deleted before the
  /// move or wrote after it is not that record: its copy stays.
  Future<bool> _eraseMoved(
    String id,
    String ownerRef,
    LegacyProof? proof,
  ) async {
    var all = true;
    bool went(_Hold h) => _went(h, ownerRef) && _allowed(h, proof);
    final refs = _refsOf(id, _guest);
    for (final h in await _holds(
      _guest,
      'source_ref IN (${List.filled(refs.length, '?').join(',')})',
      refs,
    )) {
      if (!_ofGuest(h) || !went(h)) continue;
      final cell = h.sourceRef.startsWith('brain/cells/');
      if (h.sourceRef.startsWith('brain/') && !(cell && h.moved)) continue;
      final now = await live(h.sourceRef);
      if (now == null) {
        all = false;
        continue;
      }
      final v = now.value;
      if (v != null && (v.ownerRef == _guest || v.ownerRef.isEmpty)) {
        // The guest wrote that day anew: the copy holds what stands.
        if (cell) await _refresh(h, v, unmark: true);
        continue;
      }
      await _delete(h);
      if (cell) await _eraseEdgesOf(_keyOf(h.sourceRef), _guest, {_guest});
    }
    final skip = List.filled(_byKeyOnly.length, '?').join(',');
    for (final h in await _naming(
      id,
      _guest,
      'hive/',
      and: 'AND legacy_name NOT IN ($skip)',
      args: _byKeyOnly,
    )) {
      if (h.payload == kLegacySealedPayload || !_ofGuest(h) || !went(h)) {
        continue;
      }
      final now = await live(h.sourceRef);
      if (now == null) {
        if (_names(legacyDecode(h.payload), id)) all = false;
        continue;
      }
      if (now.value case final v? when _names(v.value, id)) continue;
      final rest = _without(legacyDecode(h.payload), id);
      identical(rest, _gone)
          ? await _delete(h)
          : await _write(h, legacyEncode(rest));
    }
    return all;
  }

  /// People lists are held without an owner: their key names one.
  static bool _ofGuest(_Hold h) =>
      h.ownerRef == _guest || _peopleScopeOf(h.sourceRef) == _guest;

  /// The scope a people list (`<scope>::people_cards_v1`) belongs to.
  static String? _peopleScopeOf(String sourceRef) {
    const start = 'hive/lifeos/s:', end = '::people_cards_v1';
    return sourceRef.startsWith(start) && sourceRef.endsWith(end)
        ? sourceRef.substring(start.length, sourceRef.length - end.length)
        : null;
  }

  /// The relations of [held] with the held cell [stored], which is gone.
  /// [goes]: the owner whose own relations go with their records now.
  Future<void> _eraseEdgesOf(
    String stored,
    String owner,
    Set<String> held, {
    String? goes,
  }) async {
    for (final h in await _naming(stored, owner, 'brain/edges/')) {
      if (!held.contains(h.ownerRef)) continue;
      final row = legacyDecode(h.payload);
      if (row is! Map ||
          row['from_cell_id'] != stored && row['to_cell_id'] != stored) {
        continue;
      }
      final now = await live(h.sourceRef);
      if (now == null) continue;
      final has = now.value?.ownerRef;
      if (has == null || goes != null && has == goes) await _delete(h);
    }
  }

  bool _went(_Hold h, String ownerRef) =>
      switch (wentTo(ownerRef, h.sourceRef)) {
        null => false,
        (:final until) => until == null || h.heldAt <= until + pageMs,
      };

  /// The key part of a source ref (`<store>/<name>/<key>`).
  static String _keyOf(String sourceRef) =>
      sourceRef.split('/').skip(2).join('/');

  /// Before the records of the account [ownerRef] go as a whole: takes the
  /// copies of them that name somebody else, made while they were the guest's
  /// or nobody's. What the guest still has, deleted themselves before the
  /// move or wrote since stays, and so does every copy without a proof.
  ///
  /// [boxes]: those with keys by scope. [guestRows]: the journal rows of the
  /// guest, oldest first. [movedRows]: which of such rows name a record that
  /// went with the account (`MovedRecords.rowsOf`). Answers the brain cells
  /// marked as moved while the brain cannot be read: they are still to be
  /// settled. A box that cannot be read proves nothing, its copies stay.
  Future<Set<String>> eraseMovedOf(
    String ownerRef, {
    required Set<String> boxes,
    required List<JournalTrace> guestRows,
    required Future<Set<String>> Function(List<JournalTrace> rows) movedRows,
  }) async {
    if (ownerRef == _guest || !isClaimedOwnerRef(ownerRef)) return const {};
    return db.transaction(() async {
      final holds = [
        for (final h in await _holds(_guest, '1 = 1', const []))
          if (h.payload != kLegacySealedPayload) h,
      ];
      if (holds.isEmpty) return const <String>{};
      final scope = _scopeOf(ownerRef);
      final owed = <String>{};
      final gone = <_Hold>[];
      final asked = <_Hold>[];
      final lastOfGuest = <String, bool>{
        for (final r in guestRows)
          if (r.ownerRef == _guest && r.applied)
            for (final id in r.records) id: r.deletes,
      };
      for (final h in holds) {
        if (!_ofGuest(h)) {
          if (await _wasOf(h, ownerRef, boxes)) gone.add(h);
          continue;
        }
        if (!_went(h, ownerRef)) continue;
        if (_peopleScopeOf(h.sourceRef) != null) {
          asked.add(h);
          continue;
        }
        if (h.sourceRef.startsWith('brain/')) {
          if (!h.moved) continue; // relations go with their cells
          final now = await live(h.sourceRef);
          final v = now?.value;
          if (now == null) {
            owed.add(_keyOf(h.sourceRef));
          } else if (v != null &&
              (v.ownerRef == _guest || v.ownerRef.isEmpty)) {
            await _refresh(h, v, unmark: true);
          } else {
            gone.add(h);
          }
          continue;
        }
        final now = await live(h.sourceRef);
        if (now == null) continue;
        if (now.value case final v?) {
          await _refresh(h, v); // what the guest has now
          continue;
        }
        final at = h.sourceRef.replaceFirst(_guestKey, '$scope::');
        final there = at != h.sourceRef && (await live(at))?.value != null;
        if (there && lastOfGuest[_recordOf(h)] != true) {
          gone.add(h);
        } else if (!there) {
          asked.add(h);
        }
      }
      // What the account no longer has itself: the journal tells.
      final cards = {for (final h in asked) h: _cardsOf(h)};
      final told = asked.isEmpty
          ? const <String>{}
          : await movedRows([
              for (final MapEntry(key: h, value: ids) in cards.entries)
                for (final id in ids.isEmpty ? [_recordOf(h)] : ids)
                  JournalTrace(
                    journalId: '${h.id}|$id',
                    records: {id},
                    ownerRef: _guest,
                    kind: switch (h.sourceRef.split('/')[1]) {
                      'health_daily_entries' => kHealthEntryKind,
                      'streak_day_statuses' => StreakGateWriter.kind,
                      'lifeos' when ids.isNotEmpty => kPersonCardKind,
                      _ => '',
                    },
                    ts: 0,
                    applied: true,
                    open: false,
                    deletes: false,
                  ),
              ...guestRows,
            ]);
      for (final MapEntry(key: h, value: ids) in cards.entries) {
        if (ids.isEmpty) {
          if (told.contains('${h.id}|${_recordOf(h)}')) gone.add(h);
          continue;
        }
        final now = (await live(h.sourceRef))?.value?.value;
        Object? rest = legacyDecode(h.payload);
        for (final id in ids) {
          if (told.contains('${h.id}|$id') && !_names(now, id)) {
            rest = _without(rest, id);
          }
        }
        rest is List && rest.isEmpty
            ? gone.add(h)
            : await _write(h, legacyEncode(rest));
      }
      Future<void> take() async {
        for (final h in gone) {
          await _delete(h);
        }
      }

      LegacyErasureLog.add(take);
      await take();
      for (final h in gone) {
        if (h.sourceRef.startsWith('brain/cells/')) {
          await _eraseEdgesOf(_keyOf(h.sourceRef), _guest, {
            h.ownerRef,
          }, goes: ownerRef);
        }
      }
      return owed;
    });
  }

  static const _guestKey = '$_guest::';

  /// The record a hold of a box stands for: its key without the owner.
  static String _recordOf(_Hold h) {
    final at = h.sourceRef.indexOf(_guestKey);
    return at < 0
        ? _keyOf(h.sourceRef)
        : h.sourceRef.substring(at + _guestKey.length);
  }

  /// The ids of a people list; none for every other hold.
  static Set<String> _cardsOf(_Hold h) => {
    if (_peopleScopeOf(h.sourceRef) != null)
      if (legacyDecode(h.payload) case final List<Object?> cards)
        for (final c in cards)
          if (c is Map)
            if (c['id'] case final String id) id,
  };

  /// Whether a hold that names nobody is of a record the account [ownerRef]
  /// has now, or of one that goes with it as its own.
  Future<bool> _wasOf(_Hold h, String ownerRef, Set<String> boxes) async {
    final [store, name, ...] = h.sourceRef.split('/');
    // The unclaimed money of this device is nobody's.
    if (store == 'drift' && financeRollbackTables.contains(name)) return false;
    // Its key names the account (a people list is held without an owner).
    if (_peopleScopeOf(h.sourceRef) case final scope?) {
      return scope == _scopeOf(ownerRef);
    }
    final now = await live(h.sourceRef);
    if (now == null) return false;
    final v = now.value;
    if (v != null && v.ownerRef.isNotEmpty) return v.ownerRef == ownerRef;
    if (!_mayTouch(h, legacyDecode(h.payload), ownerRef)) return false;
    switch (store) {
      case 'drift':
        final id = legacyDecode(_keyOf(h.sourceRef));
        return v != null
            ? _ownedTables.contains(name)
            : id is List && id.length == 1 && await _deleted(id, ownerRef);
      case 'brain':
        return v != null || h.moved;
      case 'hive':
        final key = _keyOf(h.sourceRef);
        if (!key.startsWith('s:') || key.contains('::')) return false;
        final list = h.sourceRef == _bareList;
        if (v != null) return boxes.contains(name);
        final to = 'hive/$name/s:${_scopeOf(ownerRef)}::${key.substring(2)}';
        return (list || boxes.contains(name)) &&
            (await live(to))?.value != null;
    }
    return false;
  }

  static final _ownedTables = {
    ...OwnedRows.roots.keys,
    ...OwnedRows.children.keys,
    ...OwnedRows.archive,
  };

  /// The journal of [ownerRef] says it deleted the record.
  Future<bool> _deleted(List<Object?> id, String ownerRef) async =>
      (await db
              .customSelect(
                'SELECT 1 FROM write_journals WHERE owner_ref = ? AND record_id = ? '
                "AND op = 'delete' AND status = 'applied' LIMIT 1",
                variables: [
                  Variable.withString(ownerRef),
                  Variable.withString('${id.single}'),
                ],
              )
              .get())
          .isNotEmpty;

  /// The guest's brain cells [stored] (their stored ids) became those of the
  /// first account. A cell is named by its day, so the id alone does not tell
  /// later which copies are of the moved one: they are marked now. Only those
  /// [there] confirms and the guest no longer has. Repeatable.
  Future<void> markMoved(
    Iterable<String> stored,
    Future<bool> Function(String stored) there,
  ) async {
    final ids = stored.toList();
    if (ids.isEmpty) return;
    LegacyErasureLog.add(() => _mark(ids, there));
    await _mark(ids, there);
  }

  Future<void> _mark(
    List<String> ids,
    Future<bool> Function(String stored) there,
  ) async {
    for (final id in ids) {
      final holds = await _holds(_guest, 'source_ref = ?', ['brain/cells/$id']);
      for (final h in holds) {
        if (h.moved) continue;
        final now = await live(h.sourceRef);
        if (now == null) throw StateError('The brain cannot be read');
        final owner = now.value?.ownerRef;
        if (owner == _guest || owner == '' || !await there(id)) continue;
        await db.customStatement(
          'UPDATE legacy_holds SET reason = reason || ? WHERE id = ?',
          [_movedMark, h.id],
        );
      }
    }
  }

  /// Those of [ids] (trackers, entries or plans) that [ownerRef] still has in
  /// the copy: a clean-up that was cut finds what is left.
  Future<Set<String>> held(Iterable<String> ids, String ownerRef) async {
    final idOf = {
      for (final id in ids)
        for (final box in const [_trackers, ..._trackerChildren])
          'hive/$box/${legacyHiveKeyRef('${_scopeOf(ownerRef)}::$id')}': id,
    };
    final refs = idOf.keys.toList();
    final out = <String>{};
    for (var i = 0; i < refs.length; i += 500) {
      final part = refs.sublist(
        i,
        i + 500 > refs.length ? refs.length : i + 500,
      );
      for (final r
          in await db
              .customSelect(
                'SELECT source_ref FROM legacy_holds WHERE owner_ref = ? AND '
                'source_ref IN (${List.filled(part.length, '?').join(',')})',
                variables: [
                  Variable.withString(ownerRef),
                  for (final ref in part) Variable.withString(ref),
                ],
              )
              .get()) {
        out.add(idOf[r.read<String>('source_ref')]!);
      }
    }
    return out;
  }

  Future<List<_Hold>> _naming(
    String id,
    String ownerRef,
    String prefix, {
    String and = '',
    List<String> args = const [],
  }) {
    final text = jsonEncode(id);
    return _holds(
      ownerRef,
      'source_ref >= ? AND source_ref < ? $and AND instr(payload, ?) > 0',
      // '0' follows '/'.
      [
        prefix,
        '${prefix.substring(0, prefix.length - 1)}0',
        ...args,
        text.substring(1, text.length - 1),
      ],
    );
  }

  Future<List<_Hold>> _holds(
    String ownerRef,
    String where,
    List<String> args,
  ) async => [
    for (final r
        in await db
            .customSelect(
              'SELECT id, owner_ref, source_ref, payload, reason, held_at '
              'FROM legacy_holds '
              "WHERE owner_ref IN (?, '') AND $where",
              variables: [
                Variable.withString(ownerRef),
                for (final a in args) Variable.withString(a),
              ],
            )
            .get())
      _Hold(
        r.read<String>('id'),
        r.read<String>('owner_ref'),
        r.read<String>('source_ref'),
        r.read<String>('payload'),
        r.read<int>('held_at'),
        moved: r.read<String>('reason').endsWith(_movedMark),
      ),
  ];

  /// A journal list of the form before owners: the key names nobody, and the
  /// list went on under its owner's key at a later start.
  static final _bareList =
      'hive/lifeos/${legacyHiveKeyRef(TrackerHiveExecutor.journalListId)}';

  static bool _isJournalList(String sourceRef) =>
      sourceRef == _bareList ||
      sourceRef.startsWith('hive/lifeos/') &&
          sourceRef.endsWith('::${TrackerHiveExecutor.journalListId}');

  /// False: the old store could not be asked. [ended]: a deletion that was
  /// not for good; what stands then is left as it is held.
  Future<bool> _settle(
    _Hold h,
    String id,
    String ownerRef,
    _Found how,
    bool ended, [
    void Function()? gone,
  ]) async {
    if (h.payload == kLegacySealedPayload) return true;
    final value = legacyDecode(h.payload);
    if (h.ownerRef.isEmpty && !_mayTouch(h, value, ownerRef)) return true;
    // A diary's entries go one by one, each by its own id.
    if (how == _Found.itself && _isJournalList(h.sourceRef)) return true;
    final now = await live(h.sourceRef);
    if (now == null) return how == _Found.inside && !_names(value, id);
    // For good, a row that is only marked is gone.
    final v = !ended && LegacyEntryLists.marked(h.sourceRef, now.value?.value)
        ? null
        : now.value;
    // The place of a deleted cell can be taken by another owner's since.
    final stands =
        v != null &&
        (v.ownerRef == h.ownerRef || v.ownerRef.isEmpty || h.ownerRef.isEmpty);
    if (stands && ended && (how != _Found.inside || _names(v.value, id))) {
      return true;
    }
    // Of a list only the erased part goes: another part that is missing there
    // has its own story.
    if (v != null &&
        (v.ownerRef == h.ownerRef || v.ownerRef.isEmpty) &&
        !(how == _Found.inside && !_names(v.value, id))) {
      await _refresh(h, v, keep: value);
      return true;
    }
    switch (how) {
      case _Found.itself:
        await _delete(h);
        gone?.call();
        if (h.sourceRef.startsWith('brain/cells/')) {
          await _eraseEdgesOf(_keyOf(h.sourceRef), ownerRef, {h.ownerRef});
        }
      case _Found.child:
        if (value is Map && _parentOf(value) == id) await _delete(h);
      case _Found.inside:
        final rest = _without(value, id);
        await (identical(rest, _gone)
            ? _delete(h)
            : _write(h, legacyEncode(rest)));
    }
    return true;
  }

  /// An unclaimed hold: whoever its value or key names, else the owner of the
  /// old records that name nobody.
  bool _mayTouch(_Hold h, Object? value, String ownerRef) {
    final sourceRef = h.sourceRef;
    if (_peopleScopeOf(sourceRef) case final scope?) {
      return scope == _scopeOf(ownerRef);
    }
    final scope = value is Map ? value['scope'] : null;
    if (scope is String) return scope == _scopeOf(ownerRef);
    final named = sourceRef.startsWith('brain/')
        ? legacyBrainNamedOwner(sourceRef, value)
        : legacyNamedOwner(sourceRef, value);
    if (named == kLegacyBrainLegacyClaim) {
      return h.moved && wentTo(ownerRef, sourceRef) != null ||
          ownsUnclaimed(ownerRef, brain: true);
    }
    return named.isEmpty ? ownsUnclaimed(ownerRef) : named == ownerRef;
  }

  /// The hold takes the value of now, as the next copy would do. [keep]: what
  /// it had, of which a list keeps the entries it no longer has.
  Future<void> _refresh(
    _Hold h,
    LegacyCopyValue v, {
    bool unmark = false,
    Object? keep,
  }) async {
    final String payload;
    try {
      payload = LegacyEntryLists.has(h.sourceRef)
          ? legacyEncode(LegacyEntryLists.joined(v.value, keep))
          : LegacyCopyPlan.holdOf(v).payload;
    } on LegacyCodecRefused {
      return; // no answer the copy could hold
    }
    await _write(h, payload, held: true);
    if (!unmark) return;
    await db.customStatement(
      'UPDATE legacy_holds SET reason = substr(reason, 1, length(reason) - ?) '
      'WHERE id = ?',
      [_movedMark.length, h.id],
    );
  }

  /// [held]: [payload] is what the old store has at this moment.
  Future<void> _write(_Hold h, String payload, {bool held = false}) async {
    if (payload == h.payload) return;
    await db.customStatement(
      'UPDATE legacy_holds SET payload = ?, held_at = ? WHERE id = ?',
      [
        payload,
        held ? DateTime.now().toUtc().millisecondsSinceEpoch : h.heldAt,
        h.id,
      ],
    );
  }

  Future<void> _delete(_Hold h) =>
      db.customStatement('DELETE FROM legacy_holds WHERE id = ?', [h.id]);

  static Object? _parentOf(Map<dynamic, dynamic> v) =>
      v['trackerId'] ?? v['categoryId'];

  static const Object _gone = Object();

  static bool _names(Object? v, String id) {
    final rest = _without(v, id);
    return identical(rest, _gone) || !legacyDeepEquals(rest, v);
  }

  /// [v] without every part that is the record [id] or a copy of it; [_gone]
  /// when [v] itself is one. A mere mention of the id stays. An origin entry
  /// (`record`, L2-063) counts, and the story no other entry names goes too.
  static Object? _without(Object? v, String id) {
    if (v is Map) {
      if (v['id'] == id || v['entityId'] == id || _parentOf(v) == id) {
        return _gone;
      }
      if (v.keys.any((k) => k is String && k.startsWith('r:')) &&
          v.values.any((e) => e is Map && e['record'] == id)) {
        final left = {
          for (final e in v.entries)
            if (e.value case final x when x is! Map || x['record'] != id)
              e.key: x,
        };
        final told = {
          for (final x in left.values)
            if (x is Map) 's:${x['input']}',
        };
        return left..removeWhere(
          (k, _) => k is String && k.startsWith('s:') && !told.contains(k),
        );
      }
      return {
        for (final e in v.entries)
          if (e.key != id)
            if (_without(e.value, id) case final rest
                when !identical(rest, _gone))
              e.key: rest,
      };
    }
    if (v is List && v is! Uint8List) {
      return [
        for (final e in v)
          if (_without(e, id) case final rest when !identical(rest, _gone))
            rest,
      ];
    }
    return v;
  }
}

/// What allows a copy to go beside an erasure that is asked for right now.
final class LegacyProof {
  /// An erasure for good, noted at [ts] (epoch ms) and cut.
  const LegacyProof.forGood(this.ts) : kinds = null;

  /// A deletion of the journal [kinds] at [ts]; nothing undoes it any more.
  const LegacyProof.ended(this.ts, Set<String> this.kinds);

  final int ts;
  final Set<String>? kinds;

  /// Where the records of these journal kinds are; they touch nothing else,
  /// and nothing else touches what is here.
  static const _places = {
    TrackerGateWriter.kind: ('hive/lifeos_categories/', ''),
    TrackerEntryGateWriter.kind: ('hive/lifeos_category_entries/', ''),
    TrackerPlanGateWriter.kind: ('hive/lifeos_category_plans/', ''),
    LifestyleGateWriter.kind: ('hive/lifeos_lifestyle/', ''),
    kHealthEntryKind: ('hive/health_daily_entries/', ''),
    StreakGateWriter.kind: ('hive/streak_', ''),
    kPersonCardKind: ('hive/lifeos/', 'people_cards_v1'),
    JournalGateWriter.kind: ('hive/lifeos/', 'journal_entries'),
    kBodyRecordKind: ('hive/health_v2_cache/', ''),
    kVitalsRecordKind: ('hive/health_v2_cache/', ''),
    BrainKinds.cell: ('brain/', ''),
    BrainKinds.edge: ('brain/', ''),
  };

  bool _reaches(String sourceRef) {
    final of = kinds;
    if (of == null) return true;
    if (of.any(_places.containsKey)) {
      return of.any(
        (k) => switch (_places[k]) {
          null => false,
          final place =>
            sourceRef.startsWith(place.$1) && sourceRef.endsWith(place.$2),
        },
      );
    }
    return !_places.values.any((p) => sourceRef.startsWith(p.$1));
  }
}

/// How a hold was found: it is the record, it belongs to the erased tracker,
/// or the record's id stands somewhere in its value.
enum _Found { itself, child, inside }

final class _Hold {
  const _Hold(
    this.id,
    this.ownerRef,
    this.sourceRef,
    this.payload,
    this.heldAt, {
    required this.moved,
  });
  final String id;
  final String ownerRef;
  final String sourceRef;
  final String payload;
  final int heldAt;

  /// Marked by [LegacyHoldEraser.markMoved].
  final bool moved;
}
