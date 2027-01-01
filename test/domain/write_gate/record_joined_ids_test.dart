// Ids that became one, on two and three phones, for every form (L2-230): made
// twice, edited, deleted, brought back and joined, the rows read in any order.
// It always comes to rest, all phones end equal, there is one record or none,
// nothing a person wrote is gone that nobody had seen, and what a person who
// saw it deleted does not come back: a join is nobody's decision.
//
// RECORD_RUNS=2000 flutter test <this file>   runs it longer; RECORD_FROM=250
// starts behind the runs of every day.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';

import 'record_phones.dart';

final int _runs = int.parse(Platform.environment['RECORD_RUNS'] ?? '120');
final int _from = int.parse(Platform.environment['RECORD_FROM'] ?? '0');

/// Runs that were wrong once, far behind the first ones.
const Map<String, List<int>> _once = {
  'body_size': [14001565],
  'blood_test': [13002269],
  'meal': [162002286, 209001625, 247003127],
  'health_day': [112001253, 120000083, 120000401, 120001187],
  'okr_result': [200000137, 225000188],
  'pause': [234001146],
  'reminder': [238000445],
  'study_session': [779000419],
};

Iterable<int> _seedsOf(RecordSyncForm form) => [
  for (var seed = _from; seed < _from + _runs; seed++) seed,
  ...?_once[form.form],
];

/// Phones that share one thing, and what was written on them.
class Household {
  Household(this.form, int count, {this.oldSource = true}) {
    for (var i = 0; i < count; i++) {
      phones.add(Phone('phone-$i', server));
    }
  }

  final RecordSyncForm form;

  /// Made twice from one old record, or two new ones with one natural key.
  final bool oldSource;
  final Server server = Server();
  final List<Phone> phones = [];
  int _written = 0;

  /// Each text a person wrote → where somebody who saw it wrote over it or
  /// deleted it, phone and id, and did not bring it back there.
  final Map<String, Set<(Phone, String)>> _writtenOver = {};

  /// The numbers of the texts whose last decision was a deletion by somebody
  /// who saw them.
  final Set<int> _deleted = {};

  /// Those brought back since all phones last knew the same. A deletion made
  /// then may be older than the bringing back, so either may count.
  final Set<int> _backSinceRest = {};

  /// What a phone showed of each id before it was last written over or deleted.
  final Map<Phone, Map<String, RecordVersion>> _seen = {};

  /// And the steps that version had behind it.
  final Map<Phone, Map<String, Set<int>>> _seenSteps = {};

  /// What it showed before that.
  final Map<Phone, Map<String, RecordVersion>> _before = {};

  /// Every step of a person that made or brought something back → its text.
  final Map<int, Object?> _lives = {};

  /// Of each deletion the steps the person who made it had behind them.
  final List<Set<int>> _deletions = [];
  int _steps = 0;

  /// Every lost answer is heard after all: the same history without one.
  bool allHeard = false;

  /// All clocks show one time. Else they may be days off, each on its own.
  bool rightClocks = false;

  /// What was lost may arrive late, and what arrived may arrive again.
  bool late = false;

  /// Three contents for all that is written, so that phones write the same.
  Random? few;

  /// The next content: a text of its own, and a value of its own.
  Map<String, Object?> _next() {
    final n = few == null ? ++_written : 1 + few!.nextInt(3);
    _writtenOver['text $n'] = {};
    final spec = lookupKind(
      anyRecordFormNamed(form.form)!.kind,
      form.formats.keys.last,
    );
    return {
      'said': 'text $n',
      for (final f in form.fields)
        if (f != 'localDay')
          f: switch (spec?.field(f)?.type) {
            PayloadFieldType.integer || PayloadFieldType.number => 100 + n,
            PayloadFieldType.boolean => n.isEven,
            _ => form.rule == RecordRule.set ? '[$n]' : 'value $n',
          },
      if (form.form == 'choice') 'key': 'finance_rules',
    };
  }

  void make(Phone p, String id) {
    p.write(
      version(
        form.form,
        _next(),
        id: id,
        by: p.name,
        at: p.stamp.nowMs,
        source: oldSource ? 'old/1' : null,
      ),
    );
    final step = _step(p, id);
    // The same from the same old record is one, whoever deletes it.
    if (few == null) _lives[step] = p.living(id)!.payload['said'];
  }

  /// One more step of a person on what [p] holds of [id].
  int _step(Phone p, String id) {
    final s = p.slot(id);
    s.behind = {...s.behind, ++_steps};
    return _steps;
  }

  void _over(Phone p, String id) {
    final v = p.living(id)!;
    if (_seen[p]?[id] case final before?) (_before[p] ??= {})[id] = before;
    (_seen[p] ??= {})[id] = v;
    (_seenSteps[p] ??= {})[id] = p.slot(id).behind;
    for (final c in v.candidates) {
      _writtenOver[c.payload['said']]!.add((p, id));
    }
  }

  void edit(Phone p, String id) {
    _over(p, id);
    p.edit(id, _next());
    _step(p, id);
  }

  /// Writes what the record said before, on this phone.
  void editBack(Phone p, String id) {
    final old = _before[p]![id]!;
    _over(p, id);
    p.edit(id, {
      for (final key in p.living(id)!.payload.keys) key: null,
      ...old.payload,
    });
    _backAgain(p, id, p.living(id)!);
    _step(p, id);
  }

  void delete(Phone p, String id) {
    _over(p, id);
    _deleted.addAll(_numbersIn(p.living(id)!).difference(_backSinceRest));
    p.delete(id);
    _step(p, id);
    _deletions.add(p.slot(id).behind);
  }

  void choose(Phone p, String id, String part, int side) {
    _over(p, id);
    p.choose(id, part, side);
    _backAgain(p, id, p.living(id)!);
    _step(p, id);
  }

  /// [v] is said again in [id] by somebody.
  void _backAgain(Phone p, String id, RecordVersion v) {
    for (final c in v.candidates) {
      _writtenOver[c.payload['said']]!.remove((p, id));
    }
    _deleted.removeAll(_numbersIn(v));
    _backSinceRest.addAll(_numbersIn(v));
  }

  bool canRestore(Phone p, String id) =>
      p.slots[id]?.local is DeletedRecord && _seen[p]?[id] != null;

  void restore(Phone p, String id) {
    final v = _seen[p]![id]!;
    // It takes the place of what the phone showed there before. Of a record
    // that lives under another id by now nothing is deleted: whatever stood
    // under the old one is then written over, and what became of it here.
    final end = p.living(finalIdOf(id, p.mergedInto));
    final lives = end != null;
    final before = [
      end,
      for (final q in lives ? phones : [p])
        if (q.slots[id] case final s?) ...[s.base, s.sent, if (lives) s.local],
      if (lives) server.rows[id]?.$2,
    ];
    for (final b in before.whereType<RecordVersion>()) {
      for (final c in b.candidates) {
        _writtenOver[c.payload['said']]!.add((p, id));
      }
    }
    _backAgain(p, id, v);
    p.restore(id, v);
    final at = p.living(id) == null ? finalIdOf(id, p.mergedInto) : id;
    // Whoever brings a version back has in view what it was made of.
    p.slot(at).behind = {...p.slot(at).behind, ...?_seenSteps[p]?[id]};
    for (final c in v.candidates) {
      _lives[_step(p, at)] = c.payload['said'];
    }
  }

  /// The numbers of all texts and values [v] says, whatever its rule made of
  /// them.
  Set<int> _numbersIn(RecordVersion v) => {
    for (final c in v.candidates)
      for (final value in [
        c.payload['said'],
        for (final f in form.fields)
          if (f != 'localDay' && c.payload[f] is! bool) ...[
            c.payload[f],
            for (final side in c.open[f]?.sides ?? const []) side['value'],
          ],
      ])
        if (value != null)
          if (value is num)
            value.toInt() - 100
          else
            for (final n in RegExp(r'\d+').allMatches('$value'))
              int.parse(n[0]!),
  };

  void check(String reason) {
    settle(phones);
    if (late) {
      // All that was ever sent arrives late or once more: it says nothing new.
      final rest = atRest;
      deliver(server.onTheWay.length);
      settle(phones);
      expect(atRest, rest, reason: '$reason: sent late');
      final rows = {...server.rows};
      deliver(server.onTheWay.length);
      expect(server.rows, rows, reason: '$reason: sent again');
      server.onTheWay.clear();
    }
    for (final p in phones) {
      for (final v in p.allLiving) {
        expect(
          few == null ? _numbersIn(v).difference(_deleted) : [v],
          isNotEmpty,
          reason: '$reason: a person deleted all of ${v.payload} ${v.open}',
        );
      }
    }
    _backSinceRest.clear();
    final first = phones.first;
    // What was made or brought back is deleted by nobody but a person who saw
    // it.
    for (final MapEntry(:key, :value) in _lives.entries) {
      if (_deletions.any((d) => d.contains(key))) continue;
      expect(
        first.allLiving,
        isNotEmpty,
        reason: '$reason: nobody who saw $value (step $key) deleted it',
      );
    }
    for (final p in phones) {
      expect(p.slots.values.any((s) => s.unsent), isFalse, reason: reason);
      expect(p.allLiving.length, lessThan(2), reason: reason);
      expect(p.slots.keys.toSet(), first.slots.keys.toSet(), reason: reason);
      for (final id in p.slots.keys) {
        expect(_text(p, id), _text(first, id), reason: '$reason, $id');
      }
      // Every id leads to a smaller one, and none to nowhere: at the end
      // stands the record, or the deletion a person asked for.
      for (final id in p.slots.keys) {
        expect((p.mergedInto[id] ?? '').compareTo(id), isNegative);
        final end = p.slots[finalIdOf(id, p.mergedInto)]?.local;
        expect(
          end is RecordVersion ||
              end is DeletedRecord && end.mergedInto == null,
          isTrue,
          reason: '$reason, $id',
        );
      }
    }
    // No one typed what this rule decides about, so it keeps nothing.
    if (form.rule == RecordRule.later || few != null) return;
    final there = {
      for (final p in phones) ...[
        for (final v in p.allLiving)
          for (final c in v.candidates) c.payload['said'],
        // A kept version can hold an open choice too.
        for (final k in p.kept)
          if (k.part == kWholeRecord)
            for (final c in RecordVersion.fromMap(k.version).candidates)
              c.payload['said'],
      ],
    };
    expect(
      there,
      containsAll([
        for (final e in _writtenOver.entries)
          if (e.value.isEmpty) e.key,
      ]),
      reason: reason,
    );
  }

  /// [p] sends what it has of [ids] [times] times and hears no answer, and all
  /// it ever sent arrives once more.
  void again(Phone p, List<String> ids, int times) {
    for (var i = 0; i < times; i++) {
      p.now += 9000;
      for (final id in ids) {
        p.sync(id, lostAnswer: true);
      }
      deliver(server.onTheWay.length);
    }
  }

  /// The oldest [count] requests on the way arrive.
  void deliver(int count) {
    for (final (state, version, steps) in server.onTheWay.take(count)) {
      server.put(state, version, steps);
    }
  }

  /// What all phones hold at rest.
  String get atRest => [
    for (final id in phones.first.slots.keys.toList()..sort())
      '$id is ${_text(phones.first, finalIdOf(id, phones.first.mergedInto))}',
  ].join('\n');

  /// Something a person or a phone may do.
  void anyStep(Random r) {
    final p = r.of(phones);
    final passed = 1000 + r.nextInt(600000);
    for (final q in rightClocks ? phones : [p]) {
      q.now += passed;
    }
    final living = [for (final v in p.allLiving) v.id];
    final gone = [
      for (final id in p.slots.keys)
        if (canRestore(p, id)) id,
    ];
    final all = [
      ...{...server.rows.keys, ...p.slots.keys},
    ]..shuffle(r);
    final open = [
      for (final v in p.allLiving)
        for (final e in v.open.entries) (v.id, e.key, e.value.sides.length),
    ];
    final earlier = [
      for (final id in living)
        if (_before[p]?[id] != null) id,
    ];
    if (late && server.onTheWay.isNotEmpty && r.nextInt(4) == 0) {
      server.onTheWay.shuffle(r);
      deliver(1);
    }
    switch (r.nextInt(10)) {
      case 9 when earlier.isNotEmpty:
        editBack(p, r.of(earlier));
      case 8 when open.isNotEmpty:
        final (id, part, sides) = r.of(open);
        choose(p, id, part, r.nextInt(sides));
      case 0 || 1 when living.isNotEmpty:
        edit(p, r.of(living));
      case 2 when living.isNotEmpty:
        delete(p, r.of(living));
      case 3 || 4 when gone.isNotEmpty:
        restore(p, r.of(gone));
      case 5:
        p.syncAll();
      case 6:
        p.joinTwins();
        p.sync(r.of(all));
      default:
        for (final id in all) {
          final answer = r.nextInt(4) == 0, request = r.nextInt(4) == 0;
          p.sync(
            id,
            lostAnswer: answer && !allHeard,
            lostRequest: request && !answer,
          );
        }
    }
  }

  static String _text(Phone p, String id) => switch (p.slots[id]?.local) {
    final RecordVersion v => contentTextOf(v),
    final DeletedRecord d => 'deleted into ${d.mergedInto}',
    final other => '$other',
  };
}

/// Every order of [items].
Iterable<List<T>> _orders<T>(List<T> items) sync* {
  if (items.isEmpty) yield [];
  for (final (i, first) in items.indexed) {
    for (final rest in _orders([...items]..removeAt(i))) {
      yield [first, ...rest];
    }
  }
}

/// Three phones, each reading and sending each of [ids] once: some of the 720
/// orders for each form, all of them for one form of each rule.
Iterable<(int, List<(int, String)>)> _ordersFor(
  RecordSyncForm form,
  List<String> ids,
) {
  final all = kRecordSyncForms.firstWhere((f) => f.rule == form.rule) == form;
  return _orders([
    for (var p = 0; p < 3; p++)
      for (final id in ids) (p, id),
  ]).indexed.where((x) => all || x.$1 % 7 == 0);
}

/// Whether two records of [form] with other values have one natural key.
bool hasNaturalKey(RecordSyncForm form) {
  final h = Household(form, 1, oldSource: false);
  h.make(h.phones.single, 'x-1');
  h.make(h.phones.single, 'x-2');
  final [a, b] = [...h.phones.single.allLiving];
  return sameThing(a, b);
}

/// Anything two or three phones may do, to a rest and on from there; what they
/// hold in the end.
List<String> _anyHistory(
  RecordSyncForm s,
  int seed, {
  bool late = false,
  bool allHeard = false,
  bool rightClocks = false,
  bool few = false,
}) {
  final r = Random(seed);
  final h =
      Household(s, 2 + seed % 2, oldSource: seed % 5 > 1 || !hasNaturalKey(s))
        ..late = late
        ..few = few ? r : null
        ..allHeard = allHeard
        ..rightClocks = rightClocks;
  for (final (i, p) in h.phones.indexed) {
    final days = r.nextInt(5) - 2;
    if (!rightClocks) p.clockOffset = days * kDayMs;
    h.make(p, 'x-${9 - i}');
  }
  for (var step = 0; step < 14; step++) {
    h.anyStep(r);
  }
  h.check('run $seed');
  final rest = h.atRest;
  // The same phones go on from a rest they all share.
  for (final p in h.phones) {
    p.now += kDayMs;
  }
  for (var step = 0; step < 6; step++) {
    h.anyStep(r);
  }
  h.check('run $seed, second part');
  return [rest, h.atRest];
}

void main() {
  for (final s in kRecordSyncForms) {
    test('${s.form}: any history on two and three phones', () {
      for (final seed in _seedsOf(s)) {
        _anyHistory(s, seed, late: seed.isOdd);
      }
    });

    test('${s.form}: any history in which phones write the same', () {
      for (final seed in _seedsOf(s)) {
        _anyHistory(s, seed, late: seed.isOdd, few: true);
      }
    });

    test('${s.form}: a lost answer changes nothing', () {
      for (final seed in _seedsOf(s)) {
        // Which of two texts is the later one is a matter of the clocks; with
        // wrong ones only living and deleted have to be the same.
        final right = seed.isOdd;
        List<String> history({bool allHeard = false}) => [
          for (final rest in _anyHistory(
            s,
            seed,
            allHeard: allHeard,
            rightClocks: right,
          ))
            right ? rest : rest.replaceAll(RegExp(r'\{.*'), 'living'),
        ];
        expect(history(), history(allHeard: true), reason: 'run $seed');
      }
    });
  }

  // Brought back by somebody, while another phone has not heard whether what it
  // sent before was stored and sends it again, up to three times.
  for (final s in kRecordSyncForms) {
    test('${s.form}: brought back and as it was before; the edit that was '
        'deleted is sent again', () {
      for (var times = 1; times < 4; times++) {
        final h = Household(s, 2);
        final [a, b] = h.phones;
        h.make(a, 'r-1');
        a.sync('r-1');
        b.sync('r-1');
        final first = b.living('r-1')!;
        h.edit(a, 'r-1');
        a.sync('r-1', lostAnswer: true);
        b.now += 2000;
        b.sync('r-1');
        h.delete(b, 'r-1');
        b.sync('r-1');
        h.restore(b, 'r-1');
        h._before[b] = {'r-1': first};
        h.editBack(b, 'r-1');
        b.sync('r-1');
        h.again(a, ['r-1'], times);
        h.check('$times times');
        expect(a.allLiving, hasLength(1), reason: '$times times');
      }
    });

    test('${s.form}: brought back; the deletion is sent again', () {
      for (var times = 1; times < 4; times++) {
        for (final edited in [true, false]) {
          final h = Household(s, 2);
          final [a, b] = h.phones;
          h.make(a, 'r-1');
          a.sync('r-1');
          b.sync('r-1');
          h._seen[b] = {'r-1': b.living('r-1')!};
          if (edited) h.edit(a, 'r-1');
          h.delete(a, 'r-1');
          a.sync('r-1', lostAnswer: true);
          b.now += 5000;
          b.sync('r-1');
          h.restore(b, 'r-1');
          b.sync('r-1');
          h.again(a, ['r-1'], times);
          h.check('$times times, edited: $edited');
          expect(a.allLiving, hasLength(1), reason: '$times, $edited');
        }
      }
    });

    for (final (one, other) in [('r-1', 'r-2'), ('r-2', 'r-1')]) {
      test('${s.form}: $other never deleted; the deletion of $one is sent '
          'again', () {
        for (var times = 1; times < 4; times++) {
          final h = Household(s, 2);
          final [a, b] = h.phones;
          h.make(a, one);
          h.make(b, other);
          a.now += 1000;
          h.delete(a, one);
          a.sync(one, lostAnswer: true);
          b.now += 5000;
          b.syncAll();
          h.again(a, [one, other], times);
          h.check('$times times');
          expect(a.allLiving, hasLength(1), reason: '$times times');
        }
      });

      test('${s.form}: both deleted, $one brought back, joined elsewhere '
          'meanwhile', () {
        for (final edited in [true, false]) {
          for (final order in [
            [one, other],
            [other, one],
          ]) {
            final h = Household(s, 2);
            final [a, b] = h.phones;
            for (final id in [one, other]) {
              h.make(a, id);
              a.sync(id);
              b.sync(id);
            }
            h.edit(a, other);
            b.now += 2000;
            h.delete(b, one);
            b.sync(one);
            h.delete(b, other);
            h.restore(b, one);
            if (edited) h.edit(b, one);
            a.now += 9000;
            a.syncAll();
            b.now += 9000;
            order.forEach(b.sync);
            h.check('$order, edited: $edited');
            expect(a.allLiving, hasLength(1), reason: '$order, $edited');
          }
        }
      });
    }
  }

  // One of two is deleted. At the same time one phone changes the living one,
  // one joins the two, and one brings the deleted one back and joins them too.
  for (final (first, second) in [('r-1', 'r-2'), ('r-2', 'r-1')]) {
    for (final s in kRecordSyncForms) {
      test('${s.form}: $second deleted too, every order in which the rows are '
          'sent and read', () {
        for (final (i, order) in _ordersFor(s, [first, second])) {
          final h = Household(s, 3);
          final [a, b, c] = h.phones;
          h.make(a, first);
          a.syncAll();
          h.delete(a, first);
          a.syncAll();
          h.make(b, second);
          for (final p in h.phones) {
            p.sync(first);
            p.sync(second);
          }
          a.joinTwins();
          b.joinTwins();
          c.now += 1000;
          h.delete(c, second);
          for (final (p, id) in order) {
            h.phones[p].sync(id);
          }
          h.check('order $i');
          expect(a.allLiving, isEmpty, reason: 'order $i');
          // Brought back it stays, whatever was deleted before.
          h.restore(c, second);
          h.check('order $i, brought back');
          expect(a.allLiving, hasLength(1), reason: 'order $i, brought back');
          h.delete(b, a.allLiving.single.id);
          h.check('order $i, deleted again');
        }
      });

      test('${s.form}: $first brought back, every order in which the rows are '
          'sent and read', () {
        for (final (i, order) in _ordersFor(s, [first, second])) {
          final h = Household(s, 3);
          final [a, b, c] = h.phones;
          h.make(a, first);
          a.syncAll();
          h.delete(a, first);
          a.syncAll();
          h.make(b, second);
          // All three know the deleted one and the living one.
          for (final p in h.phones) {
            p.sync(first);
            p.sync(second);
          }
          h.edit(c, second);
          b.joinTwins();
          h.restore(a, first);
          a.joinTwins();
          for (final (p, id) in order) {
            h.phones[p].sync(id);
          }
          h.check('order $i');
        }
      });
    }
  }
}
