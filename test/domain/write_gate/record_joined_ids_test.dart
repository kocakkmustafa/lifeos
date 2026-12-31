// Ids that became one, on two and three phones, for every form (L2-230): made
// twice, edited, deleted, brought back and joined, the rows read in any order.
// It always comes to rest, all phones end equal, there is one record or none,
// and nothing a person wrote is gone that nobody had seen.
//
// RECORD_RUNS=2000 flutter test <this file>   runs it longer.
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

/// Phones that share one thing, and what was written on them.
class Household {
  Household(this.form, int count) {
    for (var i = 0; i < count; i++) {
      phones.add(Phone('phone-$i', server));
    }
  }

  final RecordSyncForm form;
  final Server server = Server();
  final List<Phone> phones = [];
  int _written = 0;

  /// Each text a person wrote → where somebody who saw it wrote over it or
  /// deleted it, phone and id, and did not bring it back there.
  final Map<String, Set<(Phone, String)>> _writtenOver = {};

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
      source: 'old/1',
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
    p.delete(id);
  }

  bool canRestore(Phone p, String id) =>
      p.slots[id]?.local is DeletedRecord && _seen[p]?[id] != null;

  void restore(Phone p, String id) {
    final v = _seen[p]![id]!;
    for (final c in v.candidates) {
      _writtenOver[c.payload['said']]!.remove((p, id));
    }
    p.restore(id, v);
  }

  void check(String reason) {
    settle(phones);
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

void main() {
  for (final s in kRecordSyncForms) {
    test('${s.form}: any history on two and three phones', () {
      for (var seed = 0; seed < _runs; seed++) {
        final r = Random(seed);
        final h = Household(s, 2 + seed % 2);
        for (final (i, p) in h.phones.indexed) {
          p.clockOffset = (r.nextInt(5) - 2) * kDayMs;
          h.make(p, 'x-${9 - i}');
        }
        for (var step = 0; step < 14; step++) {
          final p = r.of(h.phones);
          p.now += 1 + r.nextInt(600000);
          final living = [for (final v in p.allLiving) v.id];
          final gone = [
            for (final id in p.slots.keys)
              if (h.canRestore(p, id)) id,
          ];
          final all = [
            ...{...h.server.rows.keys, ...p.slots.keys},
          ]..shuffle(r);
          switch (r.nextInt(8)) {
            case 0 || 1 when living.isNotEmpty:
              h.edit(p, r.of(living));
            case 2 when living.isNotEmpty:
              h.delete(p, r.of(living));
            case 3 || 4 when gone.isNotEmpty:
              h.restore(p, r.of(gone));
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
        h.check('run $seed');
      }
    });
  }

  // One of two is deleted. At the same time one phone changes the living one,
  // one joins the two, and one brings the deleted one back and joins them too.
  for (final (first, second) in [('r-1', 'r-2'), ('r-2', 'r-1')]) {
    for (final s in kRecordSyncForms) {
      test('${s.form}: $first brought back, every order in which the rows are '
          'sent and read', () {
        final steps = [
          for (var p = 0; p < 3; p++)
            for (final id in [first, second]) (p, id),
        ];
        // Each form in some of the 720 orders, one form of each rule in all.
        final all = kRecordSyncForms.firstWhere((f) => f.rule == s.rule) == s;
        for (final (i, order) in _orders(steps).indexed) {
          if (!all && i % 7 != 0) continue;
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
