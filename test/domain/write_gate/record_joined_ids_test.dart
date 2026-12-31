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

final int _runs = int.parse(Platform.environment['RECORD_RUNS'] ?? '250');
final int _from = int.parse(Platform.environment['RECORD_FROM'] ?? '0');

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

  /// The next content: a text of its own, and a value of its own.
  Map<String, Object?> _next() {
    final n = ++_written;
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

  void make(Phone p, String id) => p.write(
    version(
      form.form,
      _next(),
      id: id,
      by: p.name,
      at: p.stamp.nowMs,
      source: oldSource ? 'old/1' : null,
    ),
  );

  void _over(Phone p, String id) {
    final v = p.living(id)!;
    (_seen[p] ??= {})[id] = v;
    for (final c in v.candidates) {
      _writtenOver[c.payload['said']]!.add((p, id));
    }
  }

  void edit(Phone p, String id) {
    _over(p, id);
    p.edit(id, _next());
  }

  void delete(Phone p, String id) {
    _over(p, id);
    _deleted.addAll(_numbersIn(p.living(id)!).difference(_backSinceRest));
    p.delete(id);
  }

  void choose(Phone p, String id, String part, int side) {
    _over(p, id);
    p.choose(id, part, side);
    _backAgain(p, id, p.living(id)!);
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
    // under the old one is then written over.
    final lives = p.living(finalIdOf(id, p.mergedInto)) != null;
    final before = [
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
    for (final p in phones) {
      for (final v in p.allLiving) {
        expect(
          _numbersIn(v).difference(_deleted),
          isNotEmpty,
          reason: '$reason: a person deleted all of ${v.payload} ${v.open}',
        );
      }
    }
    _backSinceRest.clear();
    final first = phones.first;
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
    if (form.rule == RecordRule.later) return;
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

  /// Something a person or a phone may do.
  void anyStep(Random r) {
    final p = r.of(phones);
    p.now += 1 + r.nextInt(600000);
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
    switch (r.nextInt(9)) {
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
          p.sync(
            id,
            lostAnswer: r.nextInt(4) == 0,
            lostRequest: r.nextInt(4) == 0,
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

void main() {
  for (final s in kRecordSyncForms) {
    test('${s.form}: any history on two and three phones', () {
      for (var seed = _from; seed < _from + _runs; seed++) {
        final r = Random(seed);
        final h = Household(
          s,
          2 + seed % 2,
          oldSource: seed % 5 > 1 || !hasNaturalKey(s),
        );
        for (final (i, p) in h.phones.indexed) {
          p.clockOffset = (r.nextInt(5) - 2) * kDayMs;
          h.make(p, 'x-${9 - i}');
        }
        for (var step = 0; step < 14; step++) {
          h.anyStep(r);
        }
        h.check('run $seed');
        // The same phones go on from a rest they all share.
        for (final p in h.phones) {
          p.now += kDayMs;
        }
        for (var step = 0; step < 6; step++) {
          h.anyStep(r);
        }
        h.check('run $seed, second part');
      }
    });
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
