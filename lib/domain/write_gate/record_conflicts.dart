/// Decides what happens to a record that two phones changed, and to two
/// records that are the same thing (L2-230). Pure: no storage, clock or
/// network; the time of a new version comes in as [RecordStamp].
///
/// Every version says what it has behind it ([knownOf]), so a phone sees
/// whether the other side knew its change, and never asks a clock: what the
/// other had in view is settled, however late or often it is sent. Only the
/// order of two texts that did not know each other looks at the times, as
/// `decideConflict` does.
///
/// Living or deleted follows from the same: a deletion counts for what the
/// person saw and for the changes of it nobody had shown them, never for
/// another beginning ([Writings]), and it takes a person to begin anew.
///
/// Two different values are never added, averaged or picked by time: both stay
/// as an open choice until the person picks one. What loses otherwise is
/// handed back as [RecordDecision.kept], to be looked at on this phone.
///
/// Rust twin: `rust/crate/src/record_conflicts.rs`. Both pass
/// `test/fixtures/record_sync/decisions.json`.
library;

import 'dart:convert';

import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/conflict_rules.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

part 'record_merge.dart';

/// More sides than this are not asked at once; the next one is kept instead.
const int kOpenSidesLimit = 5;

/// More versions than this are not put aside in one record. Nobody sees them;
/// it only keeps a record from growing without end.
const int kAsideLimit = 20;

/// Who writes a new version, and when.
final class RecordStamp {
  const RecordStamp({required this.nowMs, required this.deviceId});
  final int nowMs;
  final String deviceId;

  /// Always later than the versions it replaces, also when this clock is
  /// behind.
  int after(int a, [int b = 0]) {
    final last = a > b ? a : b;
    return nowMs > last ? nowMs : last + 1;
  }
}

/// A version that lost and stays readable on this phone.
final class KeptVersion {
  const KeptVersion(this.part, this.version);

  /// [kWholeRecord] or the part.
  final String part;

  /// The whole version, or `value`, `updatedAt` and `deviceId` of the part.
  final Map<String, Object?> version;
}

enum RecordAction {
  /// Nothing to write and nothing to send.
  keep,

  /// Store `result`: the server's state, with what only this phone knows.
  take,

  /// `result` stays here and goes to the server.
  send,

  /// `result` is new: store it and send it.
  merge,

  /// Erase the record, its base, its open choice and every kept version.
  erase,

  /// Write nothing and send nothing; the server's row stays as it is.
  hold,

  /// Never write this.
  refuse,
}

final class RecordDecision {
  const RecordDecision(
    this.action, {
    this.result,
    this.kept = const [],
    this.carry,
    this.carryBase,
  });

  final RecordAction action;

  /// What this phone holds afterwards.
  final RecordState? result;
  final List<KeptVersion> kept;

  /// The record is deleted because it became part of another one, and this
  /// version was changed since. [decideCarried] says where it goes; without
  /// that the change is lost.
  final RecordVersion? carry;

  /// The version [carry] was changed from; null = there was none.
  final RecordVersion? carryBase;
}

/// [local]: what this phone holds; [unsent]: with a change the server does not
/// have. [base]: the state that change was made from, as the server had it.
/// [sent]: all that went out over that row and was not answered, in the order
/// it went; a part of it may be stored. [remote]: what the server holds now;
/// unreadable = a newer format or damaged. [remoteMoved]: its version is
/// another one than the base's.
///
/// The [kLocalFields] of the result are those of [local], whatever side counts.
RecordDecision decideRecord({
  required Lookup<RecordState> local,
  required bool unsent,
  required RecordState? base,
  required List<RecordState> sent,
  required Lookup<RecordState> remote,
  required bool remoteMoved,
  required RecordStamp stamp,
}) {
  final here = local.found;
  final there = switch (remote.found) {
    null => null,
    final r => withLocalFields(r, const {}),
  };
  // What both sides started from: the last the server was given.
  var started = base;
  // With more to send, and a row that is what this phone wrote, it is as if the
  // phone had heard: nobody wrote since.
  var moved = remoteMoved;
  if (there != null) {
    for (final s in sent) {
      if (s.id != there.id || !_has(there, s)) continue;
      started = s;
      moved =
          remoteMoved &&
          (here == null || !_isRow(s, there) || _isRow(here, there));
    }
  }
  final d = _decide(
    local: local,
    unsent: unsent,
    base: started,
    remote: there == null ? remote : Lookup.found(there),
    remoteMoved: moved,
    stamp: stamp,
  );
  return _withLocal(
    RecordDecision(
      d.action,
      result: d.result,
      kept: d.kept,
      carry: d.carry,
      carryBase: d.carry != null && started is RecordVersion ? started : null,
    ),
    localFieldsOf(here),
  );
}

/// Whether [state] has [earlier] behind it.
bool _has(RecordState state, RecordState earlier) => switch (earlier) {
  final RecordVersion v => hasAll(knownOf(state), writingsOf(v)),
  _ => hasAll(state.gone, earlier.gone),
};

/// Whether the row [there] is [sent], stored.
bool _isRow(RecordState sent, RecordState there) =>
    _same(sent, there) &&
    sent.at == there.at &&
    _sameNames(sent.gone, there.gone) &&
    _sameNames(knownOf(sent), knownOf(there));

/// Whether all [v] offers is in the result of [d] or was kept.
bool _stands(RecordVersion v, RecordDecision d) {
  final there = {
    if (d.result case final RecordVersion r)
      for (final c in r.candidates) contentTextOf(c),
    if (d.carry case final c?) contentTextOf(c),
    for (final k in d.kept)
      if (k.part == kWholeRecord)
        for (final c in RecordVersion.fromMap(k.version).candidates)
          contentTextOf(c),
  };
  return v.candidates.every((c) => there.contains(contentTextOf(c)));
}

RecordRule _ruleOf(RecordVersion v) => switch (recordSyncFormOf(v.form)) {
  null => RecordRule.text,
  final form => recordRuleOf(form, v.payload),
};

/// What this phone holds of the id a carried change belongs to.
final class CarriedChange {
  const CarriedChange(this.id, this.decision, {this.base});

  /// The one place the ids lead to.
  final String id;

  /// What becomes of that id. `take`: store the result, nothing to send. `send`
  /// and `merge`: the result is a change of this phone. Never a `carry`.
  final RecordDecision decision;

  /// The base of the change, when nothing was held of [id] yet.
  final RecordState? base;
}

/// Puts a [RecordDecision.carry] where it belongs, in one step. [from] is the
/// deletion that led to it, [base] the [RecordDecision.carryBase], and [held]
/// says what this phone holds of an id.
///
/// The ids lead to one place, whatever was read first ([finalIdOf]). These
/// rules lead every id to a smaller one; rows that lead in a circle all the
/// same end at its smallest id. Nobody deleted the thing then, so the change
/// brings it back there.
CarriedChange decideCarried({
  required RecordVersion carry,
  required DeletedRecord from,
  required RecordVersion? base,
  required RecordState? Function(String id) held,
  required RecordStamp stamp,
}) {
  RecordState? at(String id) => id == from.id ? from : held(id);
  final id = _endOf(
    from.id,
    (id) => switch (at(id)) {
      DeletedRecord(:final mergedInto) => mergedInto,
      _ => null,
    },
  );
  final change = carry.copyWith(id: id);
  final before = base?.copyWith(id: id);
  final here = at(id);
  if (here == null) {
    return CarriedChange(
      id,
      RecordDecision(RecordAction.send, result: change),
      base: before,
    );
  }
  final circle = here is DeletedRecord && here.mergedInto != null;
  final d = _withLocal(
    circle
        ? _send(change, here)
        : decideRecord(
            local: Lookup.found(change),
            unsent: true,
            base: before,
            sent: const [],
            remote: Lookup.found(here),
            remoteMoved: true,
            stamp: stamp,
          ),
    // Both are held here.
    {...localFieldsOf(carry), ...localFieldsOf(here)},
  );
  // Ids of two forms never became one; the change is kept all the same.
  return CarriedChange(
    id,
    d.action == RecordAction.refuse
        ? RecordDecision(
            d.action,
            kept: [KeptVersion(kWholeRecord, carry.toMap())],
          )
        : d,
  );
}

RecordDecision _withLocal(RecordDecision d, Map<String, Object?> fields) =>
    RecordDecision(
      d.action,
      result: switch (d.result) {
        null => null,
        final r => withLocalFields(r, fields),
      },
      kept: d.kept,
      carry: d.carry,
      carryBase: d.carryBase,
    );

RecordDecision _decide({
  required Lookup<RecordState> local,
  required bool unsent,
  required RecordState? base,
  required Lookup<RecordState> remote,
  required bool remoteMoved,
  required RecordStamp stamp,
}) {
  final here = local.found;
  final there = remote.found;
  if (here is ErasedRecord || there is ErasedRecord) {
    return RecordDecision(
      RecordAction.erase,
      result: ErasedRecord((here ?? there)!.id),
    );
  }
  if (!remote.readable || !local.readable) {
    return const RecordDecision(RecordAction.hold);
  }
  if (here == null) {
    return there == null
        ? const RecordDecision(RecordAction.keep)
        : RecordDecision(RecordAction.take, result: there);
  }
  if (there == null) {
    return RecordDecision(
      unsent ? RecordAction.send : RecordAction.keep,
      result: here,
    );
  }
  if (here.id != there.id ||
      (base != null && base.id != here.id) ||
      (here is RecordVersion &&
          there is RecordVersion &&
          here.form != there.form)) {
    return const RecordDecision(RecordAction.refuse);
  }
  if (!unsent) {
    return _same(here, there) && here.at == there.at
        ? RecordDecision(RecordAction.keep, result: here)
        : RecordDecision(RecordAction.take, result: _knowing(there, here));
  }
  // What became part of another record is changed there, never here.
  final joined =
      here is RecordVersion &&
      there is DeletedRecord &&
      there.mergedInto != null;
  if (!remoteMoved && !joined && _has(here, there)) return _send(here, there);
  switch ((here, there)) {
    case (final DeletedRecord d, DeletedRecord(mergedInto: null))
        when d.mergedInto != null:
      return _send(here, there);
    case (DeletedRecord(), DeletedRecord()):
      return _take(there, here, stamp);
    case (final RecordVersion mine, final DeletedRecord d):
      if (d.mergedInto case final target?) {
        return _take(there, here, stamp, carry: _carried(mine, d, target));
      }
      return _endedBy(d, mine)
          ? _take(there, here, stamp, kept: _unseen(mine, d))
          : _send(here, there);
    case (final DeletedRecord d, final RecordVersion theirs):
      if (d.mergedInto case final target?) {
        return RecordDecision(
          RecordAction.send,
          result: _send(here, there).result,
          carry: _carried(theirs, d, target),
        );
      }
      return _endedBy(d, theirs)
          ? _send(here, there, kept: _unseen(theirs, d))
          : _take(there, here, stamp);
    case (final RecordVersion mine, final RecordVersion theirs):
      // One knew the other, or began after the other was deleted.
      switch ((_endedBy(theirs, mine), _endedBy(mine, theirs))) {
        case (true, false):
          return _take(there, here, stamp, kept: _unseen(mine, theirs));
        case (false, true):
          return _send(here, there, kept: _unseen(theirs, mine));
        default:
      }
      // With the same behind both, what is stored counts.
      switch ((_isOver(mine, theirs), _isOver(theirs, mine))) {
        case _ when _isBehind(mine, theirs) && _isBehind(theirs, mine):
        case (true, false):
          return _take(there, here, stamp);
        case (false, true):
          return _send(here, there);
        default:
      }
      // A common start is what both have behind them, and not what one of them
      // deleted since.
      final from = switch (base) {
        final RecordVersion b
            when _has(mine, b) &&
                _has(theirs, b) &&
                !hasAll(together(mine.gone, theirs.gone), writingsOf(b)) =>
          b,
        _ => null,
      };
      final (merged, lost) = _together(from, mine, theirs);
      final said = merged;
      final kept = [
        ...lost,
        if (from != null && _ruleOf(said) != RecordRule.later)
          for (final v in [mine, theirs])
            // Said again as it was: no change, but somebody meant it.
            if (_same(v, from) &&
                !_sameNames(writingsOf(v), writingsOf(from)) &&
                !_stands(
                  v,
                  RecordDecision(RecordAction.keep, result: said, kept: lost),
                ))
              KeptVersion(kWholeRecord, v.toMap()),
      ];
      if (hasAll(merged.gone, writingsOf(merged))) {
        return RecordDecision(
          RecordAction.merge,
          result: deletionOf(
            merged,
            nowMs: stamp.after(mine.updatedAt, theirs.updatedAt),
            deviceId: stamp.deviceId,
          ),
          kept: kept,
        );
      }
      if (_sameNamed(merged, theirs)) {
        return RecordDecision(
          RecordAction.take,
          result: _knowing(theirs, mine),
          kept: kept,
        );
      }
      if (_sameNamed(merged, mine)) return _send(mine, theirs, kept: kept);
      return RecordDecision(
        RecordAction.merge,
        result: merged.copyWith(
          updatedAt: stamp.after(mine.updatedAt, theirs.updatedAt),
          deviceId: stamp.deviceId,
        ),
        kept: kept,
      );
    // Erased records were answered above.
    default:
      return const RecordDecision(RecordAction.refuse);
  }
}

bool _same(RecordState a, RecordState b) => switch ((a, b)) {
  (final RecordVersion x, final RecordVersion y) =>
    contentTextOf(x) == contentTextOf(y),
  (final DeletedRecord x, final DeletedRecord y) =>
    x.mergedInto == y.mergedInto,
  _ => false,
};

/// Whether [other] came after [v]: something else took the place of all [v] is
/// made of, or it has all behind it that [v] has, and more.
bool _isOver(RecordVersion v, RecordVersion other) =>
    _stillIn(v, other).isEmpty || _isBehind(v, other) && !_isBehind(other, v);

bool _isBehind(RecordVersion v, RecordVersion other) =>
    hasAll(knownOf(other), knownOf(v)) && hasAll(other.gone, v.gone);

/// The writings of [v] that [other] is made of too or has not behind it.
Writings _stillIn(RecordVersion v, RecordVersion other) {
  final (here, there) = (writingsOf(v), writingsOf(other));
  final known = knownOf(other);
  return {
    for (final e in here.entries)
      if (there[e.key] == e.value || (known[e.key] ?? -1) < e.value)
        e.key: e.value,
  };
}

/// Whether a deletion that [other] is, or has behind it, ends [v] under the
/// same id: whoever made it saw [v], or saw every beginning of [v] and [v] did
/// not hear of it. It ends no beginning it has not seen.
bool _endedBy(RecordState other, RecordVersion v) {
  final gone = other.gone;
  if (gone.isEmpty) return other is DeletedRecord;
  if (hasAll(together(gone, v.gone), writingsOf(v))) return true;
  return !hasAll(v.gone, gone) && hasAll(gone, _beginningsOf(v));
}

/// [v] is kept when [other] has not got it behind it.
List<KeptVersion> _unseen(RecordVersion v, RecordState other) =>
    hasAll(knownOf(other), writingsOf(v))
    ? const []
    : [KeptVersion(kWholeRecord, v.toMap())];

/// [v] made of no more than [left]: when nothing of what stands is among it,
/// what was put aside stands again. With nothing left it stays as it is.
RecordVersion _madeOf(RecordVersion v, Writings left) {
  if (left.isEmpty || _sameNames(left, writingsOf(v))) return v;
  final cut = _cut(v, left);
  RecordVersion mine(RecordVersion made) =>
      withLocalFields(made, localFieldsOf(v)) as RecordVersion;
  if (cut.writings.isNotEmpty) {
    return mine(
      cut.copyWith(writings: together(cut.writings, _namesOf(cut.asides))),
    );
  }
  final asides = _latestFirst(cut.asides);
  final next = asides.removeAt(0);
  return mine(
    next.copyWith(
      updatedAt: v.updatedAt,
      deviceId: v.deviceId,
      writings: left,
      gone: v.gone,
      over: v.over,
      aside: [for (final a in asides) _put(a)],
    ),
  );
}

/// [v] without the sides and what was put aside of which nothing is in [left].
/// Its writings are those of what stands, and may be none.
RecordVersion _cut(RecordVersion v, Writings left) {
  final own = _among(_standing(v), left);
  var payload = v.payload;
  final open = <String, OpenChoice>{};
  var settled = v;
  for (final MapEntry(key: part, value: choice) in v.open.entries) {
    final sides = [
      for (final side in choice.sides)
        if (_namesIn(side) case final names
            when names.isEmpty || _among(names, left).isNotEmpty)
          {
            ...side,
            if (names.isNotEmpty)
              'writings': RecordVersion.inOrder(_among(names, left)),
          },
    ];
    if (sides.length > 1 || sides.isEmpty) {
      open[part] = sides.isEmpty
          ? choice
          : OpenChoice(base: choice.base, sides: sides);
    } else if (part == kWholeRecord) {
      settled = v.ofSide(sides.single);
      payload = settled.payload;
    } else {
      payload = {
        for (final e in payload.entries)
          if (e.key != part) e.key: e.value,
        part: ?sides.single['value'],
      };
    }
  }
  return settled.copyWith(
    payload: payload,
    open: open,
    updatedAt: v.updatedAt,
    deviceId: v.deviceId,
    writings: own,
    gone: v.gone,
    over: v.over,
    aside: [
      for (final a in v.asides)
        if (_among(a.writings, left) case final names when names.isNotEmpty)
          _put(a.copyWith(writings: names)),
    ],
  );
}

Writings _namesIn(Map<String, Object?> side) =>
    RecordVersion.writingsFrom(side['writings']);

Writings _namesOf(Iterable<RecordVersion> all) =>
    all.fold(const {}, (names, v) => together(names, v.writings));

/// In one order on every phone.
List<RecordVersion> _latestFirst(List<RecordVersion> all) {
  String names(RecordVersion v) => canonicalText(v.writings);
  return [...all]..sort((a, b) {
    final c = compareVersions(_fact(b), _fact(a));
    return c != 0 ? c : names(a).compareTo(names(b));
  });
}

/// [v] as it stands in [RecordVersion.aside].
Map<String, Object?> _put(RecordVersion v) {
  const shared = {
    'id',
    'form',
    'kind',
    'sourceRef',
    'recordedAt',
    'aside',
    'gone',
    'over',
  };
  return {
    for (final e
        in (withLocalFields(v, const {}) as RecordVersion).toMap().entries)
      if (!shared.contains(e.key)) e.key: e.value,
  };
}

bool _isMoved(RecordState s) => s is DeletedRecord && s.mergedInto != null;

/// [state] with all behind it that [other] has. Of an id that became part of
/// another record it learns only what was deleted: the rest lives there.
RecordState _knowing(RecordState state, RecordState other) {
  final gone = together(state.gone, other.gone);
  final known = together(
    knownOf(state),
    _isMoved(other) && !_isMoved(state) ? other.gone : knownOf(other),
  );
  switch (state) {
    case final RecordVersion v:
      final made = _madeOf(v, without(writingsOf(v), gone));
      return made.copyWith(
        gone: gone,
        over: without(without(known, gone), writingsOf(made)),
      );
    case final DeletedRecord d:
      return d.copyWith(gone: gone, over: without(known, gone));
    case ErasedRecord():
      return state;
  }
}

bool _sameNamed(RecordVersion a, RecordVersion b) =>
    _same(a, b) &&
    _sameNames(writingsOf(a), writingsOf(b)) &&
    _sameNames(a.gone, b.gone);

bool _sameNames(Writings a, Writings b) => hasAll(a, b) && hasAll(b, a);

/// What two living versions of one record become, and what is kept of them. It
/// is made of the writings of each side that something in it comes from.
/// [twins]: of two ids.
(RecordVersion, List<KeptVersion>) _together(
  RecordVersion? base,
  RecordVersion one,
  RecordVersion other, {
  bool twins = false,
}) {
  final gone = together(one.gone, other.gone);
  // More than one beginning is left: one may be deleted without the other.
  final several =
      without(together(_beginningsOf(one), _beginningsOf(other)), gone).length >
      1;
  // Without what the other side has behind it.
  var mine = _cut(one, without(_stillIn(one, other), gone));
  var theirs = _cut(other, without(_stillIn(other, one), gone));
  // Whether a beginning of [v] is news to the other side: one may be deleted by
  // somebody who has not seen it, and it must stand again then.
  bool news(RecordVersion v, RecordVersion rest) =>
      !hasAll(knownOf(rest), _beginningsOf(v));
  final aside = _latestFirst([...mine.asides, ...theirs.asides]);
  var names = const <String, int>{};
  final RecordVersion merged;
  var kept = const <KeptVersion>[];
  switch ((mine.writings.isNotEmpty, theirs.writings.isNotEmpty)) {
    case (true, false):
      (merged, names) = (mine, mine.writings);
      kept = _fallenWith(theirs);
    case (false, true):
      (merged, names) = (theirs, theirs.writings);
      kept = _fallenWith(mine);
    case (false, false) when aside.isNotEmpty:
      merged = aside.removeAt(0);
      names = merged.writings;
      kept = [for (final a in aside) KeptVersion(kWholeRecord, a.toMap())];
    case (final standing, _):
      if (!standing) {
        // Each has the other behind it: the rule of the form settled it twice.
        mine = mine.copyWith(writings: _standing(one));
        theirs = theirs.copyWith(writings: _standing(other));
      }
      (merged, kept) = _merge(
        base,
        mine,
        theirs,
        twins: twins,
        all: (one, other),
      );
      if (_ruleOf(merged) == RecordRule.value) {
        names = _namesOf([for (final c in merged.candidates) c]);
        for (final (v, rest) in [(mine, theirs), (theirs, mine)]) {
          if (!several && !news(v, rest)) continue;
          for (final c in v.candidates) {
            aside.add(
              c.writings.isEmpty ? c.copyWith(writings: v.writings) : c,
            );
          }
        }
      } else {
        final says = _SaysOf(merged, base, mine, theirs, twins: twins);
        for (final (v, rest) in [(mine, theirs), (theirs, mine)]) {
          // Of two beginnings the one that lost something is put aside whole:
          // without the other it has to stand as it was.
          final stands =
              says.something(v, rest) &&
              (!several ||
                  says.all(v) ||
                  !says.all(rest) && identical(v, theirs));
          if (stands || !says.something(rest, v)) {
            names = together(names, v.writings);
          } else if (several || news(v, rest)) {
            aside.add(v);
          }
        }
      }
  }
  final stays = <Map<String, Object?>>[];
  for (final a in aside) {
    final own = without(a.writings, names);
    if (own.isEmpty) continue;
    names = together(names, own);
    // One more than that counts as a part of what stands.
    if (stays.length == kAsideLimit) continue;
    stays.add(_put(a.copyWith(writings: own)));
  }
  return (
    merged.copyWith(
      writings: names,
      gone: gone,
      over: without(
        without(together(knownOf(one), knownOf(other)), gone),
        names,
      ),
      aside: stays,
    ),
    kept,
  );
}

/// What was put aside in [v], of which nothing stands any more: it does not
/// stand again, something else does.
List<KeptVersion> _fallenWith(RecordVersion v) => [
  for (final a in v.asides) KeptVersion(kWholeRecord, a.toMap()),
];

/// What else was put aside in [v], when what stood in it does no more in
/// [next]: something of it may have been seen there.
List<KeptVersion> _risenBeside(RecordState v, RecordState next) =>
    v is RecordVersion &&
        next is RecordVersion &&
        v.aside.isNotEmpty &&
        _among(_standing(v), writingsOf(next)).isEmpty
    ? _fallenWith(next)
    : const [];

/// The writings of what stands in [v], without those put aside.
Writings _standing(RecordVersion v) =>
    without(writingsOf(v), _namesOf(v.asides));

/// Those of [all] that are in [some].
Writings _among(Writings all, Writings some) =>
    without(all, without(all, some));

/// What [merged] has of the two it came from.
final class _SaysOf {
  _SaysOf(
    RecordVersion merged,
    this.base,
    RecordVersion mine,
    RecordVersion theirs, {
    required this.twins,
  }) : form = recordSyncFormOf(merged.form) {
    result = said(merged);
    before = base == null ? const {} : said(base!);
  }

  final RecordSyncForm? form;
  final RecordVersion? base;
  final bool twins;
  late final Set<String> result;
  late final Set<String> before;

  Set<String> said(RecordVersion v) => _piecesOf(form, v, times: !twins);

  /// Something in it comes from [v]. What both say counts for each that said
  /// it since [base], also when it said the same again: under the name of the
  /// other it may be deleted.
  bool something(RecordVersion v, RecordVersion rest) {
    final others = said(rest);
    return said(v).any(
      (p) =>
          result.contains(p) &&
          (!others.contains(p) ||
              !before.contains(p) ||
              base != null && !hasAll(writingsOf(base!), writingsOf(v))),
    );
  }

  bool all(RecordVersion v) => result.containsAll(said(v));
}

Writings _beginningsOf(RecordVersion v) => beginningsIn(knownOf(v));

/// All [v] says, as the rule of its form takes it apart.
Set<String> _piecesOf(
  RecordSyncForm? form,
  RecordVersion v, {
  required bool times,
}) {
  final rule = _ruleOf(v);
  if (form == null || rule != RecordRule.parts && rule != RecordRule.set) {
    return {for (final c in v.candidates) contentTextOf(c, times: times)};
  }
  Iterable<Object?> values(String field) => switch (rule) {
    RecordRule.set => _listOf(v.payload[field]) ?? [v.payload[field]],
    _ =>
      v.open[field]?.sides.map((side) => side['value']) ?? [v.payload[field]],
  };
  return {
    contentTextOf(_rest(form, v), times: times),
    for (final f in form.fields)
      for (final value in values(f))
        if (value != null) '$f:${canonicalText(value)}',
  };
}

/// [v] without the fields the rule of [form] weighs for themselves.
RecordVersion _rest(RecordSyncForm form, RecordVersion v) => v.copyWith(
  payload: {
    for (final e in v.payload.entries)
      if (!form.fields.contains(e.key)) e.key: e.value,
  },
  open: const {},
);

/// The server's state counts, with what this phone knows besides. A deletion
/// that only this phone knew of goes out with it.
RecordDecision _take(
  RecordState theirs,
  RecordState mine,
  RecordStamp stamp, {
  List<KeptVersion> kept = const [],
  RecordVersion? carry,
}) {
  final result = _knowing(theirs, mine);
  final all = [...kept, ..._risenBeside(theirs, result)];
  if (hasAll(theirs.gone, mine.gone)) {
    return RecordDecision(
      RecordAction.take,
      result: result,
      kept: all,
      carry: carry,
    );
  }
  final at = stamp.after(mine.at, theirs.at);
  return RecordDecision(
    RecordAction.merge,
    result: switch (result) {
      final RecordVersion v => v.copyWith(
        updatedAt: at,
        deviceId: stamp.deviceId,
      ),
      final DeletedRecord d => d.copyWith(
        deletedAt: at,
        deviceId: stamp.deviceId,
      ),
      ErasedRecord() => result,
    },
    kept: all,
    carry: carry,
  );
}

/// This phone's state goes out, stamped later than the row it replaces.
RecordDecision _send(
  RecordState mine,
  RecordState theirs, {
  List<KeptVersion> kept = const [],
}) {
  final at = mine.at > theirs.at ? mine.at : theirs.at + 1;
  final result = _knowing(mine, theirs);
  return RecordDecision(
    RecordAction.send,
    kept: [...kept, ..._risenBeside(mine, result)],
    result: switch (result) {
      final RecordVersion v => v.copyWith(updatedAt: at),
      final DeletedRecord d => d.copyWith(deletedAt: at),
      final ErasedRecord e => e,
    },
  );
}

/// Goes with the record unless that had it behind it already.
RecordVersion? _carried(RecordVersion v, DeletedRecord into, String target) =>
    hasAll(knownOf(into), writingsOf(v)) ? null : v.copyWith(id: target);

// ---------------------------------------------------------------------------
// What the person does.

/// The person picked [side] of [part]. A new version, so another choice made
/// at the same time is noticed.
RecordVersion chooseSide(
  RecordVersion v,
  String part,
  Map<String, Object?> side,
  RecordStamp stamp,
) {
  final settled = part == kWholeRecord
      ? v.ofSide(side)
      : v.copyWith(
          payload: {
            for (final e in v.payload.entries)
              if (e.key != part) e.key: e.value,
            part: ?side['value'],
          },
          open: {
            for (final e in v.open.entries)
              if (e.key != part) e.key: e.value,
          },
        );
  final chosen = settled.copyWith(
    updatedAt: stamp.after(v.updatedAt),
    deviceId: stamp.deviceId,
    gone: v.gone,
  );
  return withLocalFields(writtenNow(chosen, knownOf(v)), localFieldsOf(v))
      as RecordVersion;
}

/// The person wrote [next] over [was]: that settles an open choice of the
/// whole record, and of each part whose value is another now or that
/// [settles] names. The other parts stay open.
///
/// One of the [kLocalFields] that [next] does not name stays; with null in it,
/// it is taken away.
RecordVersion editedVersion(
  RecordVersion was,
  RecordVersion next,
  RecordStamp stamp, {
  Set<String> settles = const {},
}) => writtenNow(
  next.copyWith(
    updatedAt: stamp.after(was.updatedAt),
    deviceId: stamp.deviceId,
    gone: was.gone,
    payload: {...localFieldsOf(was), ...next.payload},
    open: {
      for (final e in was.open.entries)
        if (e.key != kWholeRecord &&
            !settles.contains(e.key) &&
            canonicalText(was.payload[e.key]) ==
                canonicalText(next.payload[e.key]))
          e.key: e.value,
    },
  ),
  knownOf(was),
);

/// The person brought the deleted record back, with the content of [v].
///
/// [was] is the deletion at the end of the way ([finalIdOf]), also when [v] is
/// a version of an id that became part of it. It is a new beginning, so no
/// deletion made by somebody who has not seen it counts for it.
RecordVersion restoredVersion(
  DeletedRecord was,
  RecordVersion v,
  RecordStamp stamp,
) => begunNow(
  v.copyWith(
    id: was.id,
    updatedAt: stamp.after(was.deletedAt, v.updatedAt),
    deviceId: stamp.deviceId,
    gone: together(was.gone, v.gone),
    payload: {...was.localFields, ...v.payload},
  ),
  was,
  // What went from [was] into another record lives there, seen or not.
  together(_isMoved(was) ? was.gone : knownOf(was), knownOf(v)),
);

// ---------------------------------------------------------------------------
// Two ids of one thing.

/// What becomes of two records that are the same thing.
final class TwinDecision {
  const TwinDecision({
    this.record,
    this.deletions = const [],
    this.kept = const [],
  });

  /// The record both became; null: neither changed its content. It can take
  /// the id of the deleted one.
  final RecordVersion? record;

  /// Deletions to write, each over the row of its own id.
  final List<DeletedRecord> deletions;
  final List<KeptVersion> kept;

  bool get nothing => record == null && deletions.isEmpty;
}

/// Whether [a] and [b], of two ids, are the same thing: made from the same old
/// record, or two living ones with one natural key.
bool sameThing(RecordState a, RecordState b) {
  if (a.id == b.id || a is ErasedRecord || b is ErasedRecord) return false;
  final source = _sourceOf(a);
  if (source != null && source == _sourceOf(b)) {
    return a is! RecordVersion || b is! RecordVersion || a.form == b.form;
  }
  return a is RecordVersion &&
      b is RecordVersion &&
      a.form == b.form &&
      a.naturalKey != null &&
      a.naturalKey == b.naturalKey;
}

String? _sourceOf(RecordState s) => switch (s) {
  RecordVersion(:final sourceRef) =>
    sourceRef.startsWith(kNewSourcePrefix) ? null : sourceRef,
  DeletedRecord(:final sourceRef) => sourceRef,
  ErasedRecord() => null,
};

/// The answer does not depend on the order of [a] and [b], so every phone that
/// holds both gives the same one.
///
/// Ask it whenever one of the two is new here, for every two states that are
/// the [sameThing], and for a deletion whose [RecordState.gone] names a writing
/// of a living record. So a deletion finds what it was made for under whatever
/// id it lives by then.
TwinDecision decideTwins(RecordState a, RecordState b, RecordStamp stamp) {
  if (a.id == b.id) return const TwinDecision();
  final same = sameThing(a, b);
  switch ((a, b)) {
    case (final RecordVersion x, final RecordVersion y) when same:
      return _join(x, y, stamp);
    case (final DeletedRecord d, final RecordVersion v):
    case (final RecordVersion v, final DeletedRecord d):
      return _settle(d, v, stamp, twins: same && d.mergedInto == null);
    default:
      return const TwinDecision();
  }
}

const List<KeptVersion> _nothing = [];

TwinDecision _join(RecordVersion x, RecordVersion y, RecordStamp stamp) {
  final xStays = _compareIds(x.id, y.id) < 0;
  final (stays, goes) = xStays ? (x, y) : (y, x);
  final at = stamp.after(x.updatedAt, y.updatedAt);
  DeletedRecord deleted(RecordVersion v) =>
      deletionOf(v, nowMs: at, deviceId: stamp.deviceId);
  final gone = together(stays.gone, goes.gone);
  switch ((hasAll(gone, writingsOf(stays)), hasAll(gone, writingsOf(goes)))) {
    case (true, true):
      return TwinDecision(deletions: [deleted(stays), deleted(goes)]);
    case (true, false):
      return _settle(deleted(stays), goes, stamp);
    case (false, true):
      return _settle(deleted(goes), stays, stamp);
    case (false, false):
  }
  final (merged, kept) = switch ((_isOver(stays, goes), _isOver(goes, stays))) {
    (true, false) => (_knowing(goes, stays) as RecordVersion, _nothing),
    (false, true) => (_knowing(stays, goes) as RecordVersion, _nothing),
    _ => _together(null, goes, stays, twins: true),
  };
  // A source that names an old record is worth more than one that does not: a
  // third phone may still bring it.
  final source = _sourceOf(stays) ?? _sourceOf(goes) ?? stays.sourceRef;
  final record = merged.copyWith(
    id: stays.id,
    sourceRef: source,
    recordedAt: stays.recordedAt < goes.recordedAt
        ? stays.recordedAt
        : goes.recordedAt,
    updatedAt: at,
    deviceId: stamp.deviceId,
  );
  final d = handOver(
    DeletedRecord(
      id: goes.id,
      deletedAt: at,
      deviceId: stamp.deviceId,
      sourceRef: _sourceOf(goes),
      gone: goes.gone,
      over: without(knownOf(goes), goes.gone),
      mergedInto: stays.id,
      localFields: localFieldsOf(goes),
    ),
    withLocalFields(record, localFieldsOf(stays)) as RecordVersion,
  );
  return TwinDecision(
    record: d.record,
    deletions: d.deletions,
    kept: [...kept, ...d.kept],
  );
}

/// Gives what only this phone knows of a deleted record to [to], the record it
/// became part of ([finalIdOf]). Another phone may have joined the two, so ask
/// this for every deletion whose [DeletedRecord.localFields] are not empty,
/// once [to] is there.
///
/// Both states are to be stored and neither to be sent: their content and
/// their times stay. What [to] has already counts, the other is kept.
TwinDecision handOver(DeletedRecord from, RecordVersion to) {
  final has = localFieldsOf(to);
  return TwinDecision(
    record: withLocalFields(to, {...from.localFields, ...has}) as RecordVersion,
    deletions: [withLocalFields(from, const {}) as DeletedRecord],
    kept: [
      for (final e in from.localFields.entries)
        if (has[e.key] case final Object other when other != e.value)
          KeptVersion(e.key, {
            'value': e.value,
            'updatedAt': from.deletedAt,
            'deviceId': from.deviceId,
          }),
    ],
  );
}

/// The person deleted one and the other lives. If all it was made of was
/// deleted, it goes too, whoever joined the two in between and in whatever
/// order that is read. Else it lives on, and knows what was deleted of it.
///
/// It lives on under the smaller id, as in [_join]: every id then leads to a
/// smaller one, so no two phones can lead ids in a circle, whatever they did
/// at the same time.
TwinDecision _settle(
  DeletedRecord d,
  RecordVersion v,
  RecordStamp stamp, {
  bool twins = true,
}) {
  final at = stamp.after(d.deletedAt, v.updatedAt);
  final left = without(writingsOf(v), together(d.gone, v.gone));
  if (left.isEmpty) {
    return TwinDecision(
      deletions: [deletionOf(v, nowMs: at, deviceId: stamp.deviceId)],
    );
  }
  final news = without(writingsOf(v), left);
  final record = news.isEmpty
      ? null
      : _madeOf(v, left).copyWith(
          gone: together(v.gone, news),
          updatedAt: at,
          deviceId: stamp.deviceId,
        );
  // Joined before, two things, or nobody knows what was deleted.
  if (!twins || d.gone.isEmpty) {
    return TwinDecision(
      record: record,
      kept: record == null ? const [] : _risenBeside(v, record),
    );
  }
  if (_compareIds(v.id, d.id) < 0) {
    return TwinDecision(
      record: record,
      deletions: [
        d.copyWith(mergedInto: v.id, deletedAt: at, deviceId: stamp.deviceId),
      ],
      kept: record == null ? const [] : _risenBeside(v, record),
    );
  }
  final moved = handOver(
    d,
    (_knowing(v, d) as RecordVersion).copyWith(
      id: d.id,
      updatedAt: at,
      deviceId: stamp.deviceId,
    ),
  );
  return TwinDecision(
    record: moved.record,
    deletions: [
      DeletedRecord(
        id: v.id,
        deletedAt: at,
        deviceId: stamp.deviceId,
        sourceRef: _sourceOf(v),
        gone: v.gone,
        over: without(knownOf(v), v.gone),
        mergedInto: d.id,
      ),
    ],
    kept: [...moved.kept, ..._risenBeside(v, moved.record!)],
  );
}

/// The ids [next] leads to from [id], [id] first, none twice; and from where on
/// they are a circle, if they are.
(List<String>, int?) _wayOf(String id, String? Function(String id) next) {
  final way = <String, int>{};
  String? at = id;
  while (at != null && !way.containsKey(at)) {
    way[at] = way.length;
    at = next(at);
  }
  return ([...way.keys], at == null ? null : way[at]);
}

/// The one place [next] leads to from [id]: the last id, or the smallest one of
/// a circle. The same from every id on the way.
String _endOf(String id, String? Function(String id) next) {
  final (way, circle) = _wayOf(id, next);
  if (circle == null) return way.last;
  return way.skip(circle).reduce((a, b) => _compareIds(a, b) < 0 ? a : b);
}

/// The order that says which of two ids stays.
int _compareIds(String a, String b) {
  final c = a.toLowerCase().compareTo(b.toLowerCase());
  return c != 0 ? c : a.compareTo(b);
}

/// The id [id] lives on under. [mergedInto]: deleted id → the id it became part
/// of.
String finalIdOf(String id, Map<String, String> mergedInto) =>
    _endOf(id, (id) => mergedInto[id]);

/// Every id an erasure of [id] removes: also those that became part of it.
Set<String> idsErasedWith(String id, Map<String, String> mergedInto) => {
  id,
  for (final other in mergedInto.keys)
    if (_wayOf(other, (id) => mergedInto[id]).$1.contains(id)) other,
};

/// [v] with every reference to another record replaced as [ids] says, chains
/// included, and its natural key made again. The same record when nothing
/// changed.
RecordVersion followReferences(RecordVersion v, Map<String, String> ids) {
  final references = recordSyncFormOf(v.form)?.references ?? const [];
  Map<String, Object?> moved(Map<String, Object?> payload) => {
    for (final e in payload.entries)
      e.key: switch (e.value) {
        final String id when references.contains(e.key) => finalIdOf(id, ids),
        final other => other,
      },
  };
  if (![v, ...v.candidates, ...v.asides].any(
    (c) => references.any(
      (r) => switch (c.payload[r]) {
        final String id => finalIdOf(id, ids) != id,
        _ => false,
      },
    ),
  )) {
    return v;
  }
  final form = anyRecordFormNamed(v.form);
  String? keyOf(String day, Map<String, Object?> payload) =>
      form == null ? null : naturalKeyOf(form, localDay: day, payload: payload);
  Map<String, Object?> movedSide(Map<String, Object?> side) {
    final payload = moved(side['payload']! as Map<String, Object?>);
    final key = keyOf(side['localDay']! as String, payload);
    return {
      for (final e in side.entries)
        if (e.key != 'naturalKey') e.key: e.value,
      'payload': payload,
      'naturalKey': ?key,
    };
  }

  final payload = moved(v.payload);
  final key = keyOf(v.localDay, payload);
  return v.copyWith(
    // Nobody wrote anything new.
    writings: writingsOf(v),
    payload: payload,
    naturalKey: key,
    clearNaturalKey: key == null,
    open: {
      for (final e in v.open.entries)
        e.key: e.key != kWholeRecord
            ? e.value
            : OpenChoice(
                base: e.value.base,
                sides: [for (final side in e.value.sides) movedSide(side)],
              ),
    },
    aside: [for (final a in v.aside) movedSide(a)],
  );
}
