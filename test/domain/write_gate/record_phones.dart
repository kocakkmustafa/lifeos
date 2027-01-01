// Invented phones that change records, lose connections and answers and have
// clocks that go wrong. They use only the pure rules (L2-230), so a run is a
// test of the rules and of what the rules ask from their caller.
import 'dart:math';

import 'package:lifeos/core/sync/record_seal.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/conflict_rules.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

const kDayMs = 86400000;
const kStartMs = 1789288200000;

/// Kind and kind version of the forms the tests use.
const Map<String, (String, int)> kTestKinds = {
  'finance_entry': ('movement', 3),
  'finance_budget': ('intent', 2),
  'health_day': ('measurement', 2),
  'routine_day': ('event', 2),
  'journal_entry': ('memory', 2),
  'gratitude_line': ('memory', 2),
  'programme_run': ('intent', 2),
  'portfolio_day': ('asset', 2),
  'memory_fact': ('memory', 2),
  'health_document': ('memory', 2),
};

RecordVersion version(
  String form,
  Map<String, Object?> payload, {
  String id = 'r-1',
  int at = kStartMs,
  String by = 'phone-0',
  String? source,
  String localDay = '2026-09-13',
  Map<String, OpenChoice> open = const {},
  Map<String, Object?> unknown = const {},
}) {
  final shape = anyRecordFormNamed(form)!;
  final (kind, kindVersion) =
      kTestKinds[form] ?? (shape.kind, shape.kindVersion);
  return RecordVersion(
    id: id,
    form: form,
    kind: kind,
    kindVersion: kindVersion,
    sourceRef: source ?? 'new/$id',
    naturalKey: naturalKeyOf(shape, localDay: localDay, payload: payload),
    occurredAt: kStartMs,
    recordedAt: kStartMs,
    localDay: localDay,
    utcOffsetMinutes: 180,
    source: 'userStated',
    updatedAt: at,
    deviceId: by,
    payload: payload,
    open: open,
    unknown: unknown,
  );
}

/// [state] as it is in the app, where no change is made without saying what it
/// has behind it (`editedVersion`, `restoredVersion`, `decideTwins`): made by
/// somebody who had all of [before] in view, the last of it changed. What says
/// so itself stays as it is, and so does the last of [before], stamped again.
///
/// Two of them did not know each other, also with one device name on both.
RecordState over(List<RecordState?> before, RecordState state) {
  final earlier = [...before.nonNulls];
  if (earlier.isEmpty) return state;
  final known = earlier.fold(
    const <String, int>{},
    (all, s) => together(all, knownOf(s)),
  );
  switch (state) {
    case final RecordVersion v
        when v.writings.isEmpty && v.gone.isEmpty && v.over.isEmpty:
      for (final b in earlier.whereType<RecordVersion>()) {
        if (contentTextOf(b) == contentTextOf(v) &&
            (b == earlier.last ||
                b.updatedAt == v.updatedAt && b.deviceId == v.deviceId)) {
          return v.copyWith(
            writings: writingsOf(b),
            gone: b.gone,
            over: b.over,
          );
        }
      }
      final by = v.copyWith(
        deviceId: '${v.deviceId} ${v.updatedAt} ${contentTagOf(v)}',
      );
      final was = earlier.last;
      final made = was is DeletedRecord
          ? begunNow(by.copyWith(gone: was.gone), was, known)
          : writtenNow(by, known);
      return made.copyWith(deviceId: v.deviceId);
    case final DeletedRecord d
        when d.mergedInto != null && d.gone.isEmpty && d.over.isEmpty:
      return d.copyWith(over: known);
    default:
      return state;
  }
}

/// How a phone answers when both sides may have changed.
typedef Decide =
    RecordDecision Function({
      required Lookup<RecordState> local,
      required bool unsent,
      required RecordState? base,
      required List<RecordState> sent,
      required Lookup<RecordState> remote,
      required bool remoteMoved,
      required RecordStamp stamp,
    });

/// The rule this is measured against: the later version counts, nothing is
/// said about the other one.
RecordDecision oneWins({
  required Lookup<RecordState> local,
  required bool unsent,
  required RecordState? base,
  required List<RecordState> sent,
  required Lookup<RecordState> remote,
  required bool remoteMoved,
  required RecordStamp stamp,
}) {
  final here = local.found, there = remote.found;
  if (here is! RecordVersion || there is! RecordVersion || !unsent) {
    return decideRecord(
      local: local,
      unsent: unsent,
      base: base,
      sent: sent,
      remote: remote,
      remoteMoved: remoteMoved,
      stamp: stamp,
    );
  }
  VersionFact fact(RecordVersion v) => VersionFact(
    owner: 'u',
    recordId: v.id,
    state: VersionState.live,
    updatedAtMs: v.updatedAt,
    deviceId: v.deviceId,
    contentKey: contentKeyOf(v),
    changed: true,
  );
  return compareVersions(fact(here), fact(there)) > 0
      ? RecordDecision(RecordAction.send, result: here)
      : RecordDecision(RecordAction.take, result: there);
}

/// Something that went out: [state] over the row that had [version].
typedef Request = (RecordState state, int? version, Set<int> behind);

class Server {
  final Map<String, (int, RecordState)> rows = {};
  int _next = 0;

  /// The steps of persons behind each row. The rules know nothing of it; it is
  /// what they are measured with.
  final Map<String, Set<int>> behind = {};

  /// What was sent and may still arrive, or arrive once more.
  final List<Request> onTheWay = [];

  /// Stores [state] as it comes out of its seal, when the row still has
  /// [version] (null: no row).
  bool put(RecordState state, int? version, Set<int> steps) {
    if (rows[state.id]?.$1 != version) return false;
    final deleted = state is DeletedRecord;
    final sealed = RecordSeal.write(state);
    final read = RecordSeal.read(
      recordType: deleted ? 'tombstone' : 'record',
      id: state.id,
      updatedAtMs: state.at,
      deletedAtMs: deleted ? state.at : null,
      deviceId: sealed['deviceId']! as String,
      sealed: sealed,
    );
    rows[state.id] = (++_next, read.state!);
    behind[state.id] = {...steps};
    return true;
  }
}

class Slot {
  RecordState? local;
  RecordState? base;
  int? baseVersion;
  bool unsent = false;

  /// What went out over the row [baseVersion] and was not answered, in the
  /// order it went. Any of it may be stored, now or later, as long as the row
  /// has that version, and nothing of it afterwards.
  List<RecordState> sent = [];

  /// The steps of persons behind [local].
  Set<int> behind = {};
}

class Phone {
  Phone(this.name, this.server, {this.decide = decideRecord});

  final String name;
  final Server server;
  final Decide decide;

  /// This phone's clock against the real one.
  int clockOffset = 0;
  int now = kStartMs;
  final Map<String, Slot> slots = {};
  final List<KeptVersion> kept = [];

  RecordStamp get stamp =>
      RecordStamp(nowMs: now + clockOffset, deviceId: name);

  Slot slot(String id) => slots[id] ??= Slot();

  RecordVersion? living(String id) => switch (slots[id]?.local) {
    final RecordVersion v => v,
    _ => null,
  };

  Iterable<RecordVersion> get allLiving =>
      slots.values.map((s) => s.local).whereType<RecordVersion>();

  Map<String, String> get mergedInto => {
    for (final s in slots.values)
      if (s.local case DeletedRecord(:final id, mergedInto: final to?)) id: to,
  };

  /// A change of the person, or one the rules ask for.
  void write(RecordState next) {
    final s = slot(next.id);
    if (!s.unsent) {
      s.base = s.local;
      s.unsent = true;
    }
    s.local = next;
  }

  void edit(String id, Map<String, Object?> change) {
    final was = living(id)!;
    write(
      editedVersion(
        was,
        was.copyWith(payload: {...was.payload, ...change}),
        stamp,
      ),
    );
  }

  void choose(String id, String part, int side) {
    final v = living(id)!;
    write(chooseSide(v, part, v.open[part]!.sides[side], stamp));
  }

  void delete(String id) {
    write(deletionOf(living(id)!, nowMs: stamp.nowMs, deviceId: name));
  }

  /// Brings the deleted record [id] back with the content of [v]; if it became
  /// part of one that is deleted too, that one.
  void restore(String id, RecordVersion v) {
    final end = slots[finalIdOf(id, mergedInto)]?.local;
    final was = end is DeletedRecord ? end : slots[id]!.local! as DeletedRecord;
    write(restoredVersion(was, v, stamp));
  }

  /// Reads the row [id] and answers it. [between] runs before the write.
  /// [lostRequest], [lostAnswer]: the connection breaks before or after the
  /// server stored the row.
  void sync(
    String id, {
    void Function()? between,
    bool lostRequest = false,
    bool lostAnswer = false,
  }) {
    final row = server.rows[id];
    final s = slot(id);
    final d = decide(
      local: s.local == null ? const Lookup.absent() : Lookup.found(s.local!),
      unsent: s.unsent,
      base: s.base,
      sent: s.sent,
      remote: row == null ? const Lookup.absent() : Lookup.found(row.$2),
      remoteMoved: row?.$1 != s.baseVersion,
      stamp: stamp,
    );
    kept.addAll(d.kept);
    s.behind = {...s.behind, ...?server.behind[id]};
    final moved = row?.$1 != s.baseVersion;
    switch (d.action) {
      case RecordAction.keep || RecordAction.hold || RecordAction.refuse:
        return;
      case RecordAction.take || RecordAction.erase:
        s
          ..local = d.result
          ..base = null
          ..unsent = false
          ..baseVersion = row?.$1;
      case RecordAction.send || RecordAction.merge:
        // What goes out was weighed against the row that was read.
        s
          ..local = d.result
          ..base = row?.$2
          ..baseVersion = row?.$1
          ..unsent = true;
    }
    if (moved || !s.unsent) s.sent = [];
    if (d.carry case final v?) {
      _carry(v, d.result! as DeletedRecord, d.carryBase);
    }
    if (!s.unsent) return;
    between?.call();
    final sent = s.local!;
    if (lostRequest || lostAnswer) {
      server.onTheWay.add((sent, s.baseVersion, {...s.behind}));
      if (!lostRequest) server.put(sent, s.baseVersion, s.behind);
      s.sent = [...s.sent, sent];
      return;
    }
    if (!server.put(sent, s.baseVersion, s.behind)) return;
    s
      ..sent = []
      ..base = null
      ..unsent = false
      ..baseVersion = server.rows[id]!.$1;
  }

  /// The change belongs to the record this one became.
  void _carry(RecordVersion v, DeletedRecord from, RecordVersion? base) {
    final c = decideCarried(
      carry: v,
      from: from,
      base: base,
      held: (id) => slots[id]?.local,
      stamp: stamp,
    );
    kept.addAll(c.decision.kept);
    if (c.decision.action == RecordAction.refuse) return;
    final target = slot(c.id);
    target.behind = {...target.behind, ...slot(from.id).behind};
    if (target.local == null) {
      // Not read yet: the change waits for it with the base it has.
      target
        ..local = c.decision.result
        ..base = c.base
        ..unsent = true;
    } else if (c.decision.action case RecordAction.take || RecordAction.erase) {
      target.local = c.decision.result;
    } else {
      write(c.decision.result!);
    }
  }

  /// Every row, then the same things under two ids, then every row again.
  void syncAll() {
    for (final id in {...server.rows.keys, ...slots.keys}) {
      sync(id);
    }
    joinTwins();
    for (final id in {...slots.keys}) {
      if (slots[id]!.unsent) sync(id);
    }
  }

  void joinTwins() {
    final ids = [...slots.keys];
    for (var i = 0; i < ids.length; i++) {
      for (var j = i + 1; j < ids.length; j++) {
        final a = slots[ids[i]]!.local, b = slots[ids[j]]!.local;
        if (a == null || b == null) continue;
        final d = decideTwins(a, b, stamp);
        if (d.nothing) continue;
        final behind = {...slot(a.id).behind, ...slot(b.id).behind};
        for (final s in [a, b]) {
          slot(s.id).behind = {...behind};
        }
        if (d.record case final r?) write(r);
        d.deletions.forEach(write);
        kept.addAll(d.kept);
      }
    }
    for (final s in slots.values) {
      final from = s.local;
      if (from is! DeletedRecord || from.localFields.isEmpty) continue;
      final to = living(finalIdOf(from.id, mergedInto));
      if (to == null) continue;
      // Stored, not sent.
      final d = handOver(from, to);
      slot(to.id).local = d.record;
      s.local = d.deletions.single;
      kept.addAll(d.kept);
    }
  }
}

/// Lets every phone read and write undisturbed until nothing changes: a whole
/// round in which no row and no phone is another one than before. Rules that
/// answer each other for ever do not get there.
void settle(List<Phone> phones, {void Function(Phone p, String)? each}) {
  String all() => [
    phones.first.server._next,
    for (final p in phones) ...[
      p.kept.length,
      for (final s in p.slots.values) ...[
        s.unsent,
        switch (s.local) {
          final RecordVersion v => '${v.toMap()}',
          final DeletedRecord d =>
            '${d.id} ${d.deletedAt} ${d.mergedInto} ${d.localFields}',
          final other => '$other',
        },
      ],
    ],
  ].join('\n');
  for (var round = 0; round < 40; round++) {
    final before = all();
    for (final p in phones) {
      p.syncAll();
      each?.call(p, 'rest');
    }
    if (all() == before) return;
  }
  throw StateError('the phones never come to rest');
}

extension Pick on Random {
  T of<T>(List<T> list) => list[nextInt(list.length)];
}
