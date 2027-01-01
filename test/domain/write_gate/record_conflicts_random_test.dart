// L2-230: random changes on 2 to 4 phones with broken connections, lost
// answers and clocks two days off. All phones end equal and no version is gone
// that nobody had seen or kept; the same check reports losses for a plain
// "the later one counts" rule.
//
// RECORD_RUNS=20000 flutter test <this file>   runs it longer.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';

import 'record_phones.dart';

final int _runs = int.parse(Platform.environment['RECORD_RUNS'] ?? '400');

/// What one run left behind.
class Outcome {
  Outcome(this.phones, this.server);
  final List<Phone> phones;
  final Server server;

  /// Everything a person wrote → whether somebody who saw it wrote over it.
  final Map<String, bool> written = {};
  int opened = 0;
  int waiting = 0;

  List<String> get lost {
    final there = {
      for (final p in phones) ...[
        for (final v in p.allLiving) ..._told(v),
        for (final k in p.kept) ..._toldBy(k),
      ],
    };
    return [
      for (final e in written.entries)
        if (!e.value && !there.contains(e.key)) e.key,
    ];
  }

  bool get equal => phones.every(
    (p) =>
        server.rows.entries.every(
          (row) => _text(p.slots[row.key]?.local) == _text(row.value.$2),
        ) &&
        p.slots.values.every((s) => !s.unsent),
  );
}

String _text(RecordState? s) => switch (s) {
  final RecordVersion v => contentTextOf(v),
  final DeletedRecord d => 'deleted into ${d.mergedInto}',
  final other => '$other',
};

/// Each thing a version says, one text for each part of a day sheet.
Set<String> _told(RecordVersion v) {
  final form = recordSyncFormOf(v.form)!;
  if (form.rule == RecordRule.parts) {
    return {
      for (final part in form.fields)
        for (final value
            in v.open[part]?.sides.map((s) => s['value']) ?? [v.payload[part]])
          if (value != null) '$part=$value',
    };
  }
  return {
    for (final c in v.candidates)
      canonicalText({...c.payload, 'completedDaysJson': null}),
  };
}

Set<String> _toldBy(KeptVersion k) => k.part == kWholeRecord
    ? _told(RecordVersion.fromMap(k.version))
    : {'${k.part}=${k.version['value']}'};

/// One run on one record of [form]. [change] gives the fields a person
/// writes; every value it gives is new.
Outcome play(
  int seed,
  String form,
  Map<String, Object?> first,
  Map<String, Object?> Function(Random r, int n, RecordVersion was) change, {
  Decide decide = decideRecord,
  bool deletes = false,
  bool breaks = true,
}) {
  final r = Random(seed);
  final server = Server();
  final phones = [
    for (var i = 0; i < 2 + r.nextInt(3); i++)
      Phone('phone-$i', server, decide: decide)
        ..clockOffset = (r.nextInt(5) - 2) * kDayMs,
  ];
  final out = Outcome(phones, server);
  phones.first.write(version(form, first));
  phones.first.sync('r-1');
  for (final p in phones) {
    p.sync('r-1');
  }
  var n = 0;

  /// The person sees what [p] shows; [act] writes over some of it.
  void writes(Phone p, void Function() act, {String? part}) {
    final before = _told(p.living('r-1')!);
    final base = switch (p.slots['r-1']!.base ?? p.living('r-1')) {
      final RecordVersion b => _told(b),
      _ => const <String>{},
    };
    act();
    final v = p.living('r-1');
    final after = v == null ? const <String>{} : _told(v);
    for (final text in before.difference(after)) {
      if (out.written.containsKey(text)) out.written[text] = true;
    }
    for (final text in after.difference(before)) {
      out.written[text] = false;
    }
    // A side picked as the server already has it is no new writing: who
    // changes it there has seen it.
    for (final text in after.intersection(before).difference(base)) {
      if (part != null &&
          (part == kWholeRecord || text.startsWith('$part=')) &&
          out.written.containsKey(text)) {
        out.written[text] = false;
      }
    }
  }

  for (var step = 0; step < 14; step++) {
    final p = r.of(phones);
    for (final q in phones) {
      q.now += r.nextInt(600000);
    }
    if (r.nextInt(12) == 0) p.clockOffset = (r.nextInt(5) - 2) * kDayMs;
    final v = p.living('r-1');
    switch (r.nextInt(10)) {
      case < 4 when v != null:
        writes(p, () => p.edit('r-1', change(r, ++n, v)));
      case 4 when v != null && v.open.isNotEmpty:
        final part = r.of([...v.open.keys]);
        final side = r.nextInt(v.open[part]!.sides.length);
        writes(p, () => p.choose('r-1', part, side), part: part);
      case 5 when v != null && deletes && r.nextInt(3) == 0:
        writes(p, () => p.delete('r-1'));
      default:
        p.sync(
          'r-1',
          between: r.nextInt(3) == 0 ? () => r.of(phones).sync('r-1') : null,
          lostRequest: breaks && r.nextInt(4) == 0,
          lostAnswer: breaks && r.nextInt(4) == 0,
        );
    }
    for (final q in phones) {
      if (q.living('r-1') case final x? when x.open.isNotEmpty) out.opened++;
    }
  }
  settle(phones);
  out.waiting = phones.first.living('r-1')?.open.length ?? 0;
  return out;
}

/// Amounts of which no two or more add up, and no average is, another one.
double _amount(int n) => 1000 + 3.0 * pow(7, 1 + n % 9) + n / 1000;

Map<String, Object?> _money(Random r, int n, RecordVersion was) =>
    switch (r.nextInt(3)) {
      0 => {'amount': _amount(n)},
      1 => {'note': 'note $n'},
      _ => {'amount': _amount(n), 'note': 'note $n'},
    };

const _firstMoney = {'amount': 100.0, 'currency': 'TRY', 'note': 'note 0'};

void _all(
  String form,
  Map<String, Object?> first,
  Map<String, Object?> Function(Random, int, RecordVersion) change, {
  bool deletes = false,
  bool mayOpen = true,
}) {
  var opened = 0;
  for (var seed = 0; seed < _runs; seed++) {
    final out = play(seed, form, first, change, deletes: deletes);
    expect(out.equal, isTrue, reason: '$form run $seed: phones differ');
    expect(out.lost, isEmpty, reason: '$form run $seed');
    opened += out.opened;
  }
  expect(opened > 0, mayOpen, reason: '$form: open choices seen');
}

void main() {
  test('money: phones end equal, nothing is lost', () {
    _all('finance_entry', _firstMoney, _money);
  });

  test('money with deletions', () {
    _all('finance_entry', _firstMoney, _money, deletes: true);
  });

  test('a day sheet, each value for itself', () {
    _all('health_day', {'waterMl': 100000, 'protein': 200000}, (r, n, _) {
      final part = r.of(['waterMl', 'protein', 'carbs']);
      return {part: 300000 + n};
    });
  });

  test('texts', () {
    _all(
      'journal_entry',
      {'content': 'text 0'},
      (r, n, _) => {'content': 'text $n'},
      deletes: true,
      mayOpen: false,
    );
  });

  test('completed days: what one phone added and nobody took away is there, '
      'what was taken away does not come back', () {
    for (var seed = 0; seed < _runs; seed++) {
      final added = <int>{};
      final out = play(seed, 'programme_run', {'completedDaysJson': '[0]'}, (
        r,
        n,
        was,
      ) {
        added.add(n);
        final days = '${was.payload['completedDaysJson']}'.replaceAll(']', '');
        return {'completedDaysJson': '$days,$n]'};
      });
      expect(out.equal, isTrue, reason: 'run $seed');
      expect(
        out.phones.first.living('r-1')!.payload['completedDaysJson'],
        '[${[0, ...added.toList()..sort()].join(',')}]',
        reason: 'run $seed',
      );
    }
  });

  test('no two amounts are ever added, averaged or made up', () {
    for (var seed = 0; seed < _runs; seed++) {
      final typed = {100.0};
      final r = Random(seed);
      final server = Server();
      final phones = [for (var i = 0; i < 4; i++) Phone('phone-$i', server)];
      phones.first.write(version('finance_entry', _firstMoney));
      phones.first.sync('r-1');
      for (var n = 1; n < 16; n++) {
        final p = r.of(phones);
        p.now += n * 1000;
        final v = p.living('r-1');
        if (v != null && r.nextInt(3) > 0) {
          typed.add(_amount(n));
          p.edit('r-1', {'amount': _amount(n)});
        } else {
          p.sync('r-1', lostAnswer: r.nextInt(5) == 0);
        }
        for (final q in phones) {
          final x = q.living('r-1');
          if (x == null) continue;
          for (final c in x.candidates) {
            expect(typed, contains(c.payload['amount']), reason: 'run $seed');
          }
          final counted = versionForTotals(x)!.payload['amount'];
          expect(typed, contains(counted), reason: 'run $seed');
          if (x.open.isNotEmpty) {
            // Each value is asked about once.
            expect(
              {for (final c in x.candidates) c.payload['amount']},
              hasLength(x.candidates.length),
              reason: 'run $seed',
            );
            expect(
              x.open[kWholeRecord]!.sides.length,
              inInclusiveRange(2, kOpenSidesLimit),
            );
          }
        }
      }
    }
  });

  test('an amount only one phone changed is never asked about', () {
    for (var seed = 0; seed < _runs; seed++) {
      var phone0 = 0;
      final r = Random(seed);
      final server = Server();
      final phones = [for (var i = 0; i < 3; i++) Phone('phone-$i', server)];
      phones.first.write(version('finance_entry', _firstMoney));
      phones.first.sync('r-1');
      for (var n = 1; n < 16; n++) {
        final p = r.of(phones);
        p.now += r.nextInt(5000);
        if (p.living('r-1') != null && r.nextBool()) {
          p.edit('r-1', {
            if (p == phones.first) 'amount': _amount(phone0 = n),
            if (p != phones.first) 'note': 'note $n',
          });
        } else {
          p.sync('r-1');
        }
      }
      settle(phones);
      for (final p in phones) {
        final v = p.living('r-1')!;
        expect(v.open, isEmpty, reason: 'run $seed');
        expect(
          v.payload['amount'],
          phone0 == 0 ? 100.0 : _amount(phone0),
          reason: 'run $seed',
        );
      }
    }
  });

  test('the same check reports losses when one version simply counts', () {
    var runsWithLoss = 0;
    for (var seed = 0; seed < _runs; seed++) {
      final out = play(
        seed,
        'finance_entry',
        _firstMoney,
        _money,
        decide: oneWins,
      );
      if (out.lost.isNotEmpty) runsWithLoss++;
    }
    expect(runsWithLoss, greaterThan(_runs ~/ 2));
  });

  test('one day made on 2 to 4 phones becomes one record on every phone, also '
      'when it was changed or deleted meanwhile', () {
    for (var seed = 0; seed < _runs; seed++) {
      final r = Random(seed);
      final server = Server();
      final phones = [
        for (var i = 0; i < 2 + r.nextInt(3); i++)
          Phone('phone-$i', server)..clockOffset = (r.nextInt(5) - 2) * kDayMs,
      ];
      final said = <String>{};
      for (final (i, p) in phones.indexed) {
        final n = 300000 + i;
        said.add('waterMl=$n');
        p.write(
          version(
            'health_day',
            {'waterMl': n, 'protein': 0},
            id: 'r-${9 - i}',
            by: p.name,
          ),
        );
      }
      for (var step = 0; step < 8; step++) {
        final p = r.of(phones);
        p.now += r.nextInt(600000);
        final mine = [...p.allLiving];
        if (mine.isNotEmpty && r.nextInt(3) == 0) {
          p.edit(r.of(mine).id, {'carbs': 400000 + step});
          said.add('carbs=${400000 + step}');
        } else if (r.nextBool()) {
          p.syncAll();
        } else {
          for (final id in {...server.rows.keys, ...p.slots.keys}) {
            p.sync(id, lostAnswer: r.nextInt(3) == 0);
          }
        }
      }
      settle(phones);
      final out = Outcome(phones, server);
      expect(out.equal, isTrue, reason: 'run $seed');
      for (final p in phones) {
        expect(p.allLiving, hasLength(1), reason: 'run $seed');
      }
      final there = {
        for (final p in phones) ...[
          for (final v in p.allLiving) ..._told(v),
          for (final k in p.kept) ..._toldBy(k),
        ],
      };
      for (final text in said.where((t) => t.startsWith('water'))) {
        expect(there, contains(text), reason: 'run $seed');
      }
    }
  });

  test('one payment confirmed on 2 to 4 phones and typed again meanwhile: the '
      'ids join in a chain, no amount is gone, each phone keeps its file', () {
    for (var seed = 0; seed < _runs; seed++) {
      final r = Random(seed);
      final server = Server();
      final phones = [
        for (var i = 0; i < 2 + r.nextInt(3); i++)
          Phone('phone-$i', server)..clockOffset = (r.nextInt(5) - 2) * kDayMs,
      ];
      // Amount → whether nobody wrote over it.
      final standing = <double, bool>{};
      double typed() {
        final amount = 1000 + standing.length * 7.25;
        standing[amount] = true;
        return amount;
      }

      for (final (i, p) in phones.indexed) {
        p.write(
          version(
            'finance_entry',
            {
              'amount': typed(),
              'currency': 'TRY',
              'subscriptionId': 's',
              'dueDay': '2026-09-15',
              'encryptedFilePath': 'files/$i',
            },
            id: 'x-${9 - i}',
            by: p.name,
          ),
        );
      }
      for (var step = 0; step < 10; step++) {
        final p = r.of(phones);
        p.now += r.nextInt(600000);
        final mine = [...p.allLiving];
        if (mine.isNotEmpty && r.nextInt(3) == 0) {
          final v = r.of(mine);
          for (final c in v.candidates) {
            standing[c.payload['amount']! as double] = false;
          }
          p.edit(v.id, {'amount': typed()});
        } else if (r.nextBool()) {
          p.syncAll();
        } else {
          for (final id in {...server.rows.keys, ...p.slots.keys}) {
            p.sync(
              id,
              lostAnswer: r.nextInt(3) == 0,
              lostRequest: r.nextInt(4) == 0,
            );
          }
        }
      }
      settle(phones);
      expect(Outcome(phones, server).equal, isTrue, reason: 'run $seed');
      final there = <Object?>{};
      for (final (i, p) in phones.indexed) {
        final v = p.allLiving.single;
        expect(
          v.payload['encryptedFilePath'],
          'files/$i',
          reason: 'run $seed, ${p.name}',
        );
        there.addAll([
          for (final c in v.candidates) c.payload['amount'],
          for (final k in p.kept) (k.version['payload'] as Map?)?['amount'],
        ]);
      }
      expect(
        there,
        containsAll([
          for (final e in standing.entries)
            if (e.value) e.key,
        ]),
        reason: 'run $seed',
      );
    }
  });
}
