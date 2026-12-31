/// Decides what happens to a record that two phones changed, and to two
/// records that are the same thing (L2-230). Pure: no storage, clock or
/// network; the time of a new version comes in as [RecordStamp].
///
/// A rival is recognised by the version both sides started from (the base),
/// never by a clock: a side that did not change counts for nothing. Only the
/// order of two changed texts looks at the times, as `decideConflict` does.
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

/// More sides than this are not asked at once; the next one is kept instead.
const int kOpenSidesLimit = 5;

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
/// have. [base]: the state that change was made from. [sent]: the last state
/// this phone sent since then without hearing whether it was stored; null =
/// none. Without it a change that is taken back after a lost answer looks like
/// no change. [remote]: what the server holds now; unreadable = a newer format
/// or damaged. [remoteMoved]: its version is another one than the base's.
///
/// The [kLocalFields] of the result are those of [local], whatever side counts.
RecordDecision decideRecord({
  required Lookup<RecordState> local,
  required bool unsent,
  required RecordState? base,
  required RecordState? sent,
  required Lookup<RecordState> remote,
  required bool remoteMoved,
  required RecordStamp stamp,
}) {
  final here = local.found;
  final there = switch (remote.found) {
    null => null,
    final r => withLocalFields(r, const {}),
  };
  final from = here == null || there == null
      ? base
      : _startedFrom(base, sent, here, there);
  final decided = _decide(
    local: local,
    unsent: unsent,
    base: from,
    remote: there == null ? remote : Lookup.found(there),
    remoteMoved: remoteMoved,
    stamp: stamp,
  );
  final d = RecordDecision(
    decided.action,
    result: decided.result,
    kept: decided.kept,
    carry: decided.carry,
    carryBase: decided.carry != null && from is RecordVersion ? from : null,
  );
  // Nobody knows whether they wrote over [base] or over [sent], so what looks
  // unchanged may be typed; it stays readable.
  final unsure =
      unsent &&
      remoteMoved &&
      sent != null &&
      there is RecordVersion &&
      !_sameWriting(there, sent) &&
      (base == null || !_sameWriting(there, base)) &&
      _ruleOf(there) != RecordRule.later &&
      !_stands(there, d);
  return _withLocal(
    unsure
        ? RecordDecision(
            d.action,
            result: d.result,
            kept: [...d.kept, KeptVersion(kWholeRecord, there.toMap())],
            carry: d.carry,
            carryBase: d.carryBase,
          )
        : d,
    localFieldsOf(here),
  );
}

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

/// The very same writing, not only the same content.
bool _sameWriting(RecordState a, RecordState b) =>
    a.at == b.at && _writerOf(a) == _writerOf(b) && _same(a, b);

String? _writerOf(RecordState s) => switch (s) {
  RecordVersion(:final deviceId) => deviceId,
  DeletedRecord(:final deviceId) => deviceId,
  ErasedRecord() => null,
};

/// The state [mine] is measured from. [sent] may have been stored or not:
/// it was when the server shows it. Else whatever [mine] says again as [base]
/// did, and [sent] did not, was taken back by the person: a change like any
/// other, measured from [sent].
RecordState? _startedFrom(
  RecordState? base,
  RecordState? sent,
  RecordState mine,
  RecordState theirs,
) {
  if (sent == null || sent.id != mine.id) return base;
  if (_sameWriting(theirs, sent)) return sent;
  // Brought back since: all of it was said after that deletion.
  if (sent is DeletedRecord && mine is RecordVersion) return sent;
  return switch ((base, sent, mine)) {
    (null, _, _) => null,
    // A join takes nothing back.
    (_, _, DeletedRecord(mergedInto: _?)) => base,
    (final RecordVersion b, final RecordVersion s, final RecordVersion m)
        when b.form == m.form && s.form == m.form =>
      _mixedBase(b, s, m),
    (final RecordState b, _, _) =>
      _same(mine, b) && !_same(mine, sent) ? sent : b,
  };
}

RecordVersion _mixedBase(
  RecordVersion base,
  RecordVersion sent,
  RecordVersion mine,
) {
  RecordVersion of(String Function(RecordVersion v) said) =>
      said(mine) == said(base) && said(mine) != said(sent) ? sent : base;
  final rule = _ruleOf(mine);
  final fields = recordSyncFormOf(mine.form)?.fields ?? const [];
  switch (rule) {
    case RecordRule.text || RecordRule.later:
      return of(contentTextOf);
    case RecordRule.value:
      final byValue = of(
        (v) => canonicalText([
          for (final c in v.candidates) [for (final f in fields) _field(c, f)],
        ]),
      );
      return identical(byValue, sent) ? sent : of(contentTextOf);
    case RecordRule.parts || RecordRule.set:
      RecordVersion rest(RecordVersion v) => v.copyWith(
        payload: {
          for (final e in v.payload.entries)
            if (!fields.contains(e.key)) e.key: e.value,
        },
        open: const {},
      );
      final frame = rest(of((v) => contentTextOf(rest(v))));
      final parts = {
        for (final f in fields)
          f: of(
            (v) => canonicalText([
              v.payload[f],
              for (final side in v.open[f]?.sides ?? const []) side['value'],
            ]),
          ),
      };
      return frame.copyWith(
        payload: {
          ...frame.payload,
          for (final e in parts.entries) e.key: ?e.value.payload[e.key],
        },
        open: {for (final e in parts.entries) e.key: ?e.value.open[e.key]},
      );
  }
}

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
  // The person said the same again: it may have been deleted here, and it may
  // not have been here at all. Nothing but its name tells.
  final unlessAgain = before != null && _same(before, change) ? null : before;
  if (here == null) {
    return CarriedChange(
      id,
      RecordDecision(RecordAction.send, result: change),
      base: unlessAgain,
    );
  }
  final circle = here is DeletedRecord && here.mergedInto != null;
  final d = _withLocal(
    circle
        ? _send(change, here)
        : decideRecord(
            local: Lookup.found(change),
            unsent: true,
            base: switch (here) {
              final RecordVersion v
                  when before != null &&
                      writingsOf(v).any(writingsOf(before).contains) =>
                before,
              _ => unlessAgain,
            },
            sent: null,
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
        : RecordDecision(RecordAction.take, result: there);
  }
  if (!remoteMoved) return _send(here, there);
  switch ((here, there)) {
    case (final DeletedRecord d, DeletedRecord(mergedInto: null))
        when d.mergedInto != null:
      return _send(here, there);
    case (DeletedRecord(), DeletedRecord()):
      return _take(there, here, stamp);
    case (final RecordVersion mine, final DeletedRecord d):
      if (d.mergedInto case final target?) {
        return _take(
          there,
          here,
          stamp,
          carry: _carried(base, mine, d, target),
        );
      }
      // The deletion was there before: bringing the record back is the change,
      // unless this very writing was deleted meanwhile.
      if (_isBack(mine, base) && !_isGone(mine, d.gone)) {
        return _send(here, there);
      }
      return _take(there, here, stamp, kept: _changedSince(base, mine));
    case (final DeletedRecord d, final RecordVersion theirs):
      if (d.mergedInto case final target?) {
        return RecordDecision(
          RecordAction.send,
          result: _send(here, there).result,
          carry: _carried(base, theirs, d, target),
        );
      }
      if (_isBack(theirs, base) && !_isGone(theirs, d.gone)) {
        return _take(there, here, stamp);
      }
      return _send(here, there, kept: _changedSince(base, theirs));
    case (final RecordVersion mine, final RecordVersion theirs):
      final from = base is RecordVersion ? base : null;
      final (said, lost) = _merge(from, mine, theirs, twins: false);
      final merged = _named(said, from, mine, theirs);
      final kept = [
        ...lost,
        if (from != null && _ruleOf(said) != RecordRule.later)
          for (final v in [mine, theirs])
            // Said again as it was: no change, but somebody meant it.
            if (_same(v, from) &&
                !_sameNames(writingsOf(v), writingsOf(from)) &&
                !_stands(v, RecordDecision(RecordAction.keep, result: said)))
              KeptVersion(kWholeRecord, v.toMap()),
      ];
      if (_isGone(merged, const {})) {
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
        return RecordDecision(RecordAction.take, result: theirs, kept: kept);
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

/// Whether somebody who saw it deleted all [v] was made of. A join is nobody's
/// decision, so it brings nothing back.
bool _isGone(RecordVersion v, Set<String> gone) =>
    writingsOf(v).every((w) => gone.contains(w) || v.gone.contains(w));

/// Whether [v] was brought back after [base]: that was a deletion, or [v] knows
/// that all of it was deleted.
bool _isBack(RecordVersion v, RecordState? base) => switch (base) {
  DeletedRecord() => true,
  final RecordVersion b => writingsOf(b).every(v.gone.contains),
  _ => false,
};

bool _sameNamed(RecordVersion a, RecordVersion b) =>
    _same(a, b) &&
    _sameNames(writingsOf(a), writingsOf(b)) &&
    _sameNames(a.gone, b.gone);

bool _sameNames(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

/// [merged], what two living versions became, with the names it goes by: of each
/// side that something in it comes from.
RecordVersion _named(
  RecordVersion merged,
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs, {
  bool twins = false,
}) {
  final form = recordSyncFormOf(merged.form);
  Set<String> said(RecordVersion v) => _piecesOf(form, v, times: !twins);
  final (m, t) = (writingsOf(mine), writingsOf(theirs));
  final b = base == null ? const <String>{} : writingsOf(base);
  final (all, inMine, inTheirs) = (said(merged), said(mine), said(theirs));
  final before = base == null ? const <String>{} : said(base);
  // What both say counts for each side that said it since [base], also when it
  // said the same again: under the name of the other it may be deleted.
  bool counts(
    Set<String> own,
    Set<String> other,
    Set<String> a,
    Set<String> o,
  ) => own.any(
    (p) =>
        all.contains(p) &&
        (!other.contains(p) ||
            !before.contains(p) ||
            o.any((w) => b.contains(w) && !a.contains(w))),
  );
  // Without the names the other side wrote over since [base].
  Set<String> left(Set<String> own, Set<String> other) => {
    for (final w in own)
      if (!b.contains(w) || other.contains(w)) w,
  };
  final names = switch ((
    counts(inMine, inTheirs, m, t),
    counts(inTheirs, inMine, t, m),
  )) {
    (true, false) => left(m, t),
    (false, true) => left(t, m),
    _ => {...left(m, t), ...left(t, m)},
  };
  return merged.copyWith(
    // Each wrote over all the other still holds.
    writings: names.isEmpty ? {...m, ...t} : names,
    gone: {...mine.gone, ...theirs.gone},
  );
}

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

/// The server's state counts. What this phone alone knows to be deleted is
/// added to it, and that goes out.
RecordDecision _take(
  RecordState theirs,
  RecordState mine,
  RecordStamp stamp, {
  List<KeptVersion> kept = const [],
  RecordVersion? carry,
}) {
  final known = theirs.gone.containsAll(mine.gone);
  final gone = {...theirs.gone, ...mine.gone};
  final at = stamp.after(mine.at, theirs.at);
  return RecordDecision(
    known ? RecordAction.take : RecordAction.merge,
    result: known
        ? theirs
        : switch (theirs) {
            final RecordVersion v => v.copyWith(
              gone: gone,
              updatedAt: at,
              deviceId: stamp.deviceId,
            ),
            final DeletedRecord d => d.copyWith(
              gone: gone,
              deletedAt: at,
              deviceId: stamp.deviceId,
            ),
            ErasedRecord() => theirs,
          },
    kept: kept,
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
  final gone = {...mine.gone, ...theirs.gone};
  return RecordDecision(
    RecordAction.send,
    kept: kept,
    result: switch (mine) {
      final RecordVersion v => v.copyWith(updatedAt: at, gone: gone),
      final DeletedRecord d => d.copyWith(deletedAt: at, gone: gone),
      ErasedRecord() => mine,
    },
  );
}

/// [v] is kept when it says something [base] did not.
List<KeptVersion> _changedSince(RecordState? base, RecordVersion v) =>
    base is RecordVersion && _same(base, v)
    ? const []
    : [KeptVersion(kWholeRecord, v.toMap())];

/// Goes with the record when somebody wrote it since [base], also when it says
/// the same again: it may have been deleted in between.
RecordVersion? _carried(
  RecordState? base,
  RecordVersion v,
  DeletedRecord into,
  String target,
) =>
    base is RecordVersion &&
            _same(base, v) &&
            _sameNames(writingsOf(base), writingsOf(v)) ||
        _isGone(v, into.gone)
    ? null
    : v.copyWith(id: target);

// ---------------------------------------------------------------------------
// Two living versions.

/// One candidate of a value: [key] is what is weighed, [text] all it says.
final class _Side {
  _Side(this.key, this.text, this.at, this.device, this.map);
  final String key;
  final String text;
  final int at;
  final String device;
  final Map<String, Object?> map;

  /// The very same writing. A value chosen again is a new one.
  late final String identity = '$at|$device|$text';

  int compareTo(_Side o) {
    for (final c in [
      at.compareTo(o.at),
      device.compareTo(o.device),
      text.compareTo(o.text),
    ]) {
      if (c != 0) return c;
    }
    return 0;
  }
}

/// The server's candidates without those this phone took away, and those this
/// phone added, both measured from [base].
(List<_Side> result, List<_Side> kept) _weigh(
  List<_Side> base,
  List<_Side> mine,
  List<_Side> theirs,
) {
  bool has(List<_Side> list, _Side s) => list.any((x) => x.key == s.key);
  bool known(_Side s) => base.any((x) => x.key == s.key && x.text == s.text);
  var result = [
    for (final t in theirs)
      if (!has(base, t) || has(mine, t))
        switch (mine.where((m) => m.key == t.key).firstOrNull) {
          null => t,
          final m when m.text != t.text && known(t) => m,
          final m when m.text != t.text && known(m) => t,
          final m => m.compareTo(t) > 0 ? m : t,
        },
    for (final m in mine)
      if (!has(base, m) && !has(theirs, m)) m,
  ];
  // Both settled the same choice differently: the one stored first counts.
  if (result.isEmpty) result = theirs;
  if (result.length > kOpenSidesLimit) {
    result = result.sublist(0, kOpenSidesLimit);
  }
  final standing = {for (final r in result) r.text};
  final seen = {for (final b in base) b.identity};
  final kept = [
    for (final s in [...mine, ...theirs])
      if (!seen.contains(s.identity) && standing.add(s.text)) s,
  ];
  // Every phone writes the sides in one order.
  result.sort((a, b) {
    final byKey = a.key.compareTo(b.key);
    return byKey != 0 ? byKey : a.compareTo(b);
  });
  return (result, kept);
}

/// [twins]: two ids of one thing, so the moments they were made at are no
/// difference.
(RecordVersion, List<KeptVersion>) _merge(
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs, {
  required bool twins,
}) {
  final form =
      recordSyncFormOf(mine.form) ?? RecordSyncForm(mine.form, RecordRule.text);
  return switch (recordRuleOf(form, mine.payload)) {
    RecordRule.value => _mergeValues(form, base, mine, theirs, twins),
    RecordRule.parts => _mergeParts(form, base, mine, theirs, twins),
    RecordRule.set => _mergeSet(form, base, mine, theirs, twins),
    RecordRule.text => _later(form, base, mine, theirs, twins),
    RecordRule.later => (
      _later(form, base, mine, theirs, twins).$1,
      const <KeptVersion>[],
    ),
  };
}

/// The changed one; of two changed ones the later. The other is kept.
(RecordVersion, List<KeptVersion>) _later(
  RecordSyncForm form,
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs,
  bool twins, {
  RecordVersion Function(RecordVersion v)? of,
}) {
  String said(RecordVersion v) =>
      contentTextOf(of == null ? v : of(v), times: !twins);
  final (m, t) = (said(mine), said(theirs));
  if (base != null) {
    final b = said(base);
    if (t == b && m != b) return (mine, const []);
    if (m == b) return (theirs, const []);
  }
  final beats = form.beats;
  final bool takesMine;
  if (beats != null &&
      (mine.payload[beats] == true) != (theirs.payload[beats] == true)) {
    takesMine = mine.payload[beats] == true;
  } else {
    takesMine = compareVersions(_fact(mine), _fact(theirs)) > 0;
  }
  return (
    takesMine ? mine : theirs,
    m == t
        ? const []
        : [KeptVersion(kWholeRecord, (takesMine ? theirs : mine).toMap())],
  );
}

VersionFact _fact(RecordVersion v) => VersionFact(
  owner: '',
  recordId: v.id,
  state: VersionState.live,
  updatedAtMs: v.updatedAt,
  deviceId: v.deviceId,
  contentKey: contentKeyOf(v),
  changed: true,
);

Object? _field(RecordVersion v, String name) =>
    name == 'localDay' ? v.localDay : v.payload[name];

(RecordVersion, List<KeptVersion>) _mergeValues(
  RecordSyncForm form,
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs,
  bool twins,
) {
  List<_Side> sides(RecordVersion v) => [
    for (final c in v.candidates)
      _Side(
        canonicalText([for (final f in form.fields) _field(c, f)]),
        contentTextOf(c, times: !twins),
        c.updatedAt,
        c.deviceId,
        c.asSide(),
      ),
  ];
  // A value picked again counts as written again: it is kept when it loses.
  final (result, lost) = _weigh(
    base == null ? const [] : sides(base),
    sides(mine),
    sides(theirs),
  );
  // The record around the sides is the same on both, but for its start.
  final frame = theirs.copyWith(open: const {});
  final kept = [
    for (final s in lost)
      KeptVersion(kWholeRecord, frame.ofSide(s.map).toMap()),
  ];
  if (result.length == 1) return (frame.ofSide(result.single.map), kept);
  final common = twins ? null : _commonOf(base, theirs);
  return (
    (common ?? frame.ofSide(result.first.map)).copyWith(
      open: {
        kWholeRecord: OpenChoice(
          base: common == null
              ? null
              : {for (final f in form.fields) f: ?_field(common, f)},
          sides: [for (final s in result) s.map],
        ),
      },
    ),
    kept,
  );
}

/// The last version both sides knew, settled; null = there was none.
RecordVersion? _commonOf(RecordVersion? base, RecordVersion theirs) {
  for (final v in [theirs, ?base]) {
    final open = v.open[kWholeRecord];
    if (open != null) {
      return open.base == null ? null : v.copyWith(open: const {});
    }
  }
  return base;
}

(RecordVersion, List<KeptVersion>) _mergeParts(
  RecordSyncForm form,
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs,
  bool twins,
) {
  RecordVersion rest(RecordVersion v) => _rest(form, v);
  final (frame, lost) = _later(form, base, mine, theirs, twins, of: rest);
  final kept = [...lost];
  final payload = rest(frame).payload;
  final open = <String, OpenChoice>{};

  List<_Side> sides(RecordVersion v, String part) => [
    for (final side
        in v.open[part]?.sides ??
            [
              {
                'value': v.payload[part],
                'updatedAt': v.updatedAt,
                'deviceId': v.deviceId,
              },
            ])
      _Side(
        canonicalText(side['value']),
        canonicalText(side['value']),
        side['updatedAt']! as int,
        side['deviceId']! as String,
        side,
      ),
  ];
  bool unsaid(List<_Side> s) =>
      s.length == 1 &&
      switch (s.single.map['value']) {
        null => true,
        final num n => form.zeroIsUnsaid && n == 0,
        final bool b => form.zeroIsUnsaid && !b,
        _ => false,
      };

  for (final part in form.fields) {
    final known = base == null ? const <_Side>[] : sides(base, part);
    // The time is that of the whole record: a part that still says the same
    // was not written by it.
    List<_Side> of(RecordVersion v) {
      final list = sides(v, part);
      return known.length == 1 &&
              list.length == 1 &&
              known.single.key == list.single.key
          ? known
          : list;
    }

    var (m, t) = (of(mine), of(theirs));
    if (base == null && unsaid(m) != unsaid(t)) {
      // Nobody said it there: the number counts, the other is noted.
      final silent = unsaid(m) ? m : t;
      if (silent.single.map['value'] != null) {
        kept.add(KeptVersion(part, silent.single.map));
      }
      if (identical(silent, m)) {
        m = t;
      } else {
        t = m;
      }
    } else if (base == null && unsaid(m) && m.single.map['value'] == null) {
      m = t;
    } else if (base == null && unsaid(t) && t.single.map['value'] == null) {
      t = m;
    }
    final (result, lostHere) = _weigh(known, m, t);
    kept.addAll([for (final s in lostHere) KeptVersion(part, s.map)]);
    final Object? value;
    if (result.length == 1) {
      value = result.single.map['value'];
    } else {
      final before = theirs.open[part] ?? base?.open[part];
      value = twins
          ? null
          : before == null
          ? base?.payload[part]
          : before.base;
      open[part] = OpenChoice(
        base: value,
        sides: [for (final s in result) s.map],
      );
    }
    if (value != null) payload[part] = value;
  }
  return (
    frame.copyWith(
      kindVersion: mine.kindVersion > theirs.kindVersion
          ? mine.kindVersion
          : theirs.kindVersion,
      payload: payload,
      open: open,
    ),
    kept,
  );
}

(RecordVersion, List<KeptVersion>) _mergeSet(
  RecordSyncForm form,
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs,
  bool twins,
) {
  final joined = <String, Object?>{};
  for (final field in form.fields) {
    final b = _listOf(base?.payload[field]);
    final m = _listOf(mine.payload[field]);
    final t = _listOf(theirs.payload[field]);
    if (b == null || m == null || t == null) {
      return _later(form, base, mine, theirs, twins);
    }
    Set<String> texts(List<Object?> l) => {for (final x in l) canonicalText(x)};
    final (known, here, there) = (texts(b), texts(m), texts(t));
    final result = <String, Object?>{
      for (final x in t)
        if (!known.contains(canonicalText(x)) ||
            here.contains(canonicalText(x)))
          canonicalText(x): x,
      for (final x in m)
        if (!known.contains(canonicalText(x)) &&
            !there.contains(canonicalText(x)))
          canonicalText(x): x,
    };
    final sorted = [...result.values]..sort(_bySize);
    joined[field] = sorted.isEmpty && theirs.payload[field] == null
        ? null
        : jsonEncode(sorted);
  }
  RecordVersion rest(RecordVersion v) => _rest(form, v);
  final (frame, kept) = _later(form, base, mine, theirs, twins, of: rest);
  return (
    frame.copyWith(
      payload: {
        ...rest(frame).payload,
        for (final e in joined.entries) e.key: ?e.value,
      },
    ),
    kept,
  );
}

/// The list of numbers or words a set field holds as JSON text; null = not
/// readable as one.
List<Object?>? _listOf(Object? stored) {
  if (stored == null) return const [];
  if (stored is! String) return null;
  try {
    final v = jsonDecode(stored);
    return v is List && v.every((x) => x is int || x is String) ? v : null;
  } on FormatException {
    return null;
  }
}

/// Numbers by size, then words.
int _bySize(Object? a, Object? b) => switch ((a, b)) {
  (final int x, final int y) => x.compareTo(y),
  (int(), _) => -1,
  (_, int()) => 1,
  _ => '$a'.compareTo('$b'),
};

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
  return withLocalFields(writtenNow(chosen), localFieldsOf(v)) as RecordVersion;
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
);

/// The person brought the deleted record back, with the content of [v].
///
/// [was] is the deletion at the end of the way ([finalIdOf]), also when [v] is
/// a version of an id that became part of it. It is a writing of its own, so
/// no deletion made before counts for it.
RecordVersion restoredVersion(
  DeletedRecord was,
  RecordVersion v,
  RecordStamp stamp,
) => writtenNow(
  v.copyWith(
    id: was.id,
    updatedAt: stamp.after(was.deletedAt, v.updatedAt),
    deviceId: stamp.deviceId,
    gone: {...was.gone, ...v.gone},
    payload: {...was.localFields, ...v.payload},
  ),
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

TwinDecision _join(RecordVersion x, RecordVersion y, RecordStamp stamp) {
  final xStays = _compareIds(x.id, y.id) < 0;
  final (stays, goes) = xStays ? (x, y) : (y, x);
  final at = stamp.after(x.updatedAt, y.updatedAt);
  DeletedRecord deleted(RecordVersion v) =>
      deletionOf(v, nowMs: at, deviceId: stamp.deviceId);
  switch ((_isGone(stays, goes.gone), _isGone(goes, stays.gone))) {
    case (true, true):
      return TwinDecision(deletions: [deleted(stays), deleted(goes)]);
    case (true, false):
      return _settle(deleted(stays), goes, stamp);
    case (false, true):
      return _settle(deleted(goes), stays, stamp);
    case (false, false):
  }
  final (said, kept) = _merge(null, goes, stays, twins: true);
  final merged = _named(said, null, goes, stays, twins: true);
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
  if (_isGone(v, d.gone)) {
    return TwinDecision(
      deletions: [deletionOf(v, nowMs: at, deviceId: stamp.deviceId)],
    );
  }
  final news = writingsOf(v).intersection(d.gone).difference(v.gone);
  final knowing = v.copyWith(
    gone: {...v.gone, ...news},
    updatedAt: at,
    deviceId: stamp.deviceId,
  );
  final record = news.isEmpty ? null : knowing;
  // Joined before, two things, or nobody knows what was deleted.
  if (!twins || d.gone.isEmpty) {
    return TwinDecision(record: record);
  }
  if (_compareIds(v.id, d.id) < 0) {
    return TwinDecision(
      record: record,
      deletions: [
        d.copyWith(mergedInto: v.id, deletedAt: at, deviceId: stamp.deviceId),
      ],
    );
  }
  final moved = handOver(
    d,
    knowing.copyWith(id: d.id, gone: {...knowing.gone, ...d.gone}),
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
        mergedInto: d.id,
      ),
    ],
    kept: moved.kept,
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
  if (!references.any(
    (r) => v.candidates
        .followedBy([v])
        .any(
          (c) =>
              c.payload[r] is String &&
              finalIdOf(c.payload[r]! as String, ids) != c.payload[r],
        ),
  )) {
    return v;
  }
  final form = anyRecordFormNamed(v.form);
  String? keyOf(String day, Map<String, Object?> payload) =>
      form == null ? null : naturalKeyOf(form, localDay: day, payload: payload);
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
                sides: [
                  for (final c in v.candidates)
                    () {
                      final p = moved(c.payload);
                      final k = keyOf(c.localDay, p);
                      return c
                          .copyWith(
                            payload: p,
                            naturalKey: k,
                            clearNaturalKey: k == null,
                          )
                          .asSide();
                    }(),
                ],
              ),
    },
  );
}
