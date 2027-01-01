// L2-230: how two versions of one record, and two records of one thing, meet.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

import 'record_phones.dart';

const _stamp = RecordStamp(nowMs: kStartMs + 9000, deviceId: 'phone-1');

RecordDecision _decide(
  RecordState? base,
  RecordState local,
  RecordState remote, {
  bool unsent = true,
  bool moved = true,
}) => decideRecord(
  local: Lookup.found(over([base], local)),
  unsent: unsent,
  base: base,
  sent: const [],
  remote: Lookup.found(over([base], remote)),
  remoteMoved: moved,
  stamp: _stamp,
);

RecordVersion _entry(
  double amount, {
  String note = 'coffee',
  int at = 0,
  String by = 'phone-0',
}) => version(
  'finance_entry',
  {'amount': amount, 'currency': 'TRY', 'note': note},
  at: kStartMs + at,
  by: by,
);

RecordVersion _living(RecordDecision d) => d.result! as RecordVersion;

List<Object?> _amounts(RecordVersion v) => [
  for (final c in v.candidates) c.payload['amount'],
];

/// A version or a side without what it says it has behind it.
Map<String, Object?> _shown(Map<String, Object?> version) => {
  for (final e in version.entries)
    if (!const {'writings', 'gone', 'over'}.contains(e.key)) e.key: e.value,
};

/// Two phones on one server, both ends settled.
(Phone, Phone, Server) _two({int offset0 = 0, int offset1 = 0}) {
  final server = Server();
  return (
    Phone('phone-0', server)..clockOffset = offset0,
    Phone('phone-1', server)..clockOffset = offset1,
    server,
  );
}

void main() {
  group('the six points beside the rules', () {
    test('(1) only living records are matched by natural key: a tick taken '
        'back and set again stays', () {
      final (a, b, server) = _two();
      RecordVersion tick(String id, String by) => version(
        'routine_day',
        {'routineId': 'r', 'value': 1},
        id: id,
        by: by,
      );
      a.write(tick('t-1', 'phone-0'));
      settle([a, b]);
      b.delete('t-1');
      // The new tick has a higher and then a lower id than the deleted one.
      b.write(tick('t-2', 'phone-1'));
      settle([a, b]);
      for (final p in [a, b]) {
        expect(p.allLiving.map((v) => v.id), ['t-2']);
      }
      b.delete('t-2');
      b.write(tick('t-0', 'phone-1'));
      settle([a, b]);
      for (final p in [a, b]) {
        expect(p.allLiving.map((v) => v.id), ['t-0']);
      }
      expect(server.rows['t-0']!.$2, isA<RecordVersion>());
      final gone = server.rows['t-1']!.$2 as DeletedRecord;
      expect(sameThing(gone, tick('t-0', 'phone-1')), isFalse);
      expect(decideTwins(gone, tick('t-0', 'phone-1'), _stamp).nothing, isTrue);
    });

    test('(2) equal values are one candidate: the new amount stands without a '
        'question and the version with the other note is kept', () {
      final base = _entry(100);
      final amount = _entry(120, at: 1000);
      final note = _entry(100, note: 'tea', at: 2000, by: 'phone-1');
      for (final (mine, theirs) in [(amount, note), (note, amount)]) {
        final d = _decide(base, mine, theirs);
        final v = _living(d);
        expect(v.open, isEmpty);
        expect(v.payload, amount.payload);
        expect(d.kept.single.part, kWholeRecord);
        expect(_shown(d.kept.single.version), note.toMap());
      }
    });

    test('(3) an open choice names its part: two values of a day sheet are '
        'open at once and are settled one by one', () {
      RecordVersion day(Map<String, Object?> p, int at, String by) =>
          version('health_day', p, at: kStartMs + at, by: by);
      final base = day({'waterMl': 1000, 'protein': 50, 'carbs': 7}, 0, 'p');
      final v = _living(
        _decide(
          base,
          day({'waterMl': 1200, 'protein': 60, 'carbs': 7}, 1, 'phone-1'),
          day({'waterMl': 1500, 'protein': 80, 'carbs': 7}, 2, 'phone-0'),
        ),
      );
      expect(v.open.keys, unorderedEquals(['waterMl', 'protein']));
      expect(v.open['waterMl']!.base, 1000);
      expect(v.open['waterMl']!.sides.map(_shown), [
        {'value': 1200, 'updatedAt': kStartMs + 1, 'deviceId': 'phone-1'},
        {'value': 1500, 'updatedAt': kStartMs + 2, 'deviceId': 'phone-0'},
      ]);
      expect(v.open['protein']!.sides.map((s) => s['value']), [60, 80]);
      // Totals read the last common values.
      expect(versionForTotals(v)!.payload, base.payload);

      final one = chooseSide(v, 'protein', v.open['protein']!.sides[1], _stamp);
      expect(one.open.keys, ['waterMl']);
      expect(one.payload, {'waterMl': 1000, 'protein': 80, 'carbs': 7});
      // The other value was picked on another phone meanwhile: both count.
      final other = chooseSide(
        v,
        'waterMl',
        v.open['waterMl']!.sides[0],
        const RecordStamp(nowMs: kStartMs + 9500, deviceId: 'phone-0'),
      );
      final both = _living(_decide(v, one, other));
      expect(both.open, isEmpty);
      expect(both.payload, {'waterMl': 1200, 'protein': 80, 'carbs': 7});
    });

    // (4) stands in test/core/sync/record_seal_test.dart.

    test('(5) one deleted and one living record of one source: the same '
        'content follows the deletion, any other stays for good', () {
      RecordVersion line(String id, String text, {int at = 0, String? by}) =>
          version(
            'gratitude_line',
            {'text': text, 'line': 1},
            id: id,
            at: kStartMs + at,
            by: by ?? 'phone-0',
            source: 'hive/gratitude/1',
          );
      final gone = deletionOf(
        line('g-1', 'sun'),
        nowMs: kStartMs + 10,
        deviceId: 'phone-0',
      );
      // Times, device and version are no content.
      final same = line('g-2', 'sun', at: 5000, by: 'phone-1');
      final d = decideTwins(gone, same, _stamp);
      expect(d.record, isNull);
      expect(d.deletions.single.id, 'g-2');
      expect(d.deletions.single.mergedInto, isNull);
      expect(d.deletions.single.deletedAt, greaterThan(same.updatedAt));

      // The living one stays, under the lower id of the two.
      for (final (id, goes, stays) in [
        ('g-0', 'g-1', 'g-0'),
        ('g-2', 'g-2', 'g-1'),
      ]) {
        final other = line(id, 'rain');
        for (final kept in [
          decideTwins(other, gone, _stamp),
          decideTwins(gone, other, _stamp),
        ]) {
          expect(kept.deletions.single.id, goes);
          expect(kept.deletions.single.mergedInto, stays);
          expect(kept.kept, isEmpty);
          if (stays == id) {
            expect(kept.record, isNull);
            expect(kept.deletions.single.gone, gone.gone);
          } else {
            expect(kept.record!.id, stays);
            expect(contentTagOf(kept.record!), contentTagOf(other));
          }
          // Settled once: an edit to the very deleted text changes nothing.
          final next = kept.record ?? other;
          expect(
            decideTwins(
              kept.deletions.single,
              editedVersion(
                next,
                next.copyWith(payload: {...next.payload, 'text': 'sun'}),
                _stamp,
              ),
              _stamp,
            ).nothing,
            isTrue,
          );
        }
      }
      // Without a tag nobody knows what was deleted.
      final untagged = const DeletedRecord(
        id: 'g-1',
        deletedAt: kStartMs,
        deviceId: 'phone-0',
        sourceRef: 'hive/gratitude/1',
      );
      expect(decideTwins(untagged, same, _stamp).nothing, isTrue);
    });

    test('(5) on two phones: both end with the living line, or with none', () {
      for (final (text, left) in [('sun', 0), ('rain', 1)]) {
        final (a, b, _) = _two();
        RecordVersion line(String id, String text, String by) => version(
          'gratitude_line',
          {'text': text, 'line': 1},
          id: id,
          by: by,
          source: 'hive/gratitude/1',
        );
        a
          ..write(line('g-1', 'sun', 'phone-0'))
          ..syncAll()
          ..delete('g-1')
          ..syncAll();
        b.write(line('g-2', text, 'phone-1'));
        settle([a, b]);
        for (final p in [a, b]) {
          expect(p.allLiving, hasLength(left), reason: text);
        }
      }
    });

    test('(6) a choice or a typed value that loses is always kept', () {
      final base = _entry(100);
      final open = _living(
        _decide(base, _entry(120, at: 1), _entry(150, at: 2, by: 'phone-1')),
      );
      final sides = open.open[kWholeRecord]!.sides;
      RecordStamp at(int ms, String by) =>
          RecordStamp(nowMs: kStartMs + 9000 + ms, deviceId: by);

      // Both phones chose, differently: the one stored first counts.
      final mine = chooseSide(open, kWholeRecord, sides[0], at(1, 'phone-0'));
      final theirs = chooseSide(open, kWholeRecord, sides[1], at(2, 'phone-1'));
      final d = _decide(open, mine, theirs);
      expect(d.action, RecordAction.take);
      expect(_living(d).payload['amount'], 150);
      expect(
        [for (final k in d.kept) k.version['updatedAt']],
        [mine.updatedAt],
      );

      // The same amount on both, one says more: not the empty case.
      final longer = editedVersion(
        open,
        mine.copyWith(payload: {...mine.payload, 'note': 'coffee, two'}),
        at(5, 'phone-1'),
      );
      final same = _decide(open, mine, longer);
      expect(_living(same).payload, longer.payload);
      expect(same.kept.single.version['payload'], mine.payload);

      // A value typed again that is the common one, against another.
      final again = _entry(100, note: 'again', at: 3);
      final lost = _decide(base, again, _entry(170, at: 4, by: 'phone-1'));
      expect(_living(lost).payload['amount'], 170);
      expect(lost.kept.single.version['payload'], again.payload);
    });
  });

  group('no sum over an open choice', () {
    test('the total takes the last common value, for every order of three', () {
      final base = _entry(100);
      final all = [
        _entry(120, at: 1),
        _entry(150, at: 2, by: 'phone-1'),
        _entry(130, at: 3, by: 'phone-2'),
      ];
      for (final order in [
        [0, 1, 2],
        [0, 2, 1],
        [1, 0, 2],
        [1, 2, 0],
        [2, 0, 1],
        [2, 1, 0],
      ]) {
        var v = all[order.first];
        for (final i in order.skip(1)) {
          v = _living(_decide(base, all[i], v));
        }
        expect(_amounts(v), [120, 130, 150]);
        expect(v.open[kWholeRecord]!.base, {
          'amount': 100.0,
          'currency': 'TRY',
          'localDay': '2026-09-13',
        });
        expect(versionForTotals(v)!.payload['amount'], 100);
      }
    });

    test('without a common value the record is no part of a total', () {
      final day = version('finance_budget', {
        'category': 'food',
        'currency': 'TRY',
        'monthlyLimit': 500.0,
      });
      final twin = day.copyWith(
        id: 'r-2',
        payload: {...day.payload, 'monthlyLimit': 700.0},
      );
      final v = decideTwins(day, twin, _stamp).record!;
      expect(v.open[kWholeRecord]!.base, isNull);
      expect(versionForTotals(v), isNull);
    });

    test('a sixth amount is kept, not asked and not lost', () {
      final base = _entry(100);
      var v = _entry(101, at: 1);
      for (var i = 2; i <= 5; i++) {
        final d = _decide(base, _entry(100.0 + i, at: i, by: 'p$i'), v);
        expect(d.kept, isEmpty);
        v = _living(d);
      }
      final d = _decide(base, _entry(106, at: 6), v);
      expect(_amounts(_living(d)), [101, 102, 103, 104, 105]);
      expect((d.kept.single.version['payload']! as Map)['amount'], 106);
    });

    test('writing over an open choice settles it', () {
      final base = _entry(100);
      final open = _living(
        _decide(base, _entry(120, at: 1), _entry(150, at: 2, by: 'phone-1')),
      );
      final typed = editedVersion(
        open,
        open.copyWith(payload: {...open.payload, 'amount': 140.0}),
        _stamp,
      );
      expect(typed.open, isEmpty);
      final d = _decide(open, typed, open, moved: false);
      expect(d.action, RecordAction.send);
      expect(_amounts(_living(d)), [140]);
    });
  });

  group('who changed is told by the base, never by a clock', () {
    test('no unsent change: the server counts, whatever its time says', () {
      final d = _decide(null, _entry(120, at: 5000), _entry(90), unsent: false);
      expect(d.action, RecordAction.take);
      expect(_living(d).payload['amount'], 90);
      expect(d.kept, isEmpty);
    });

    test('the server did not move: the change goes out, stamped later', () {
      final server = _entry(100, at: 2 * kDayMs);
      final d = _decide(server, _entry(120), server, moved: false);
      expect(d.action, RecordAction.send);
      expect(_living(d).updatedAt, server.updatedAt + 1);
    });

    test('the same content on both sides asks nothing', () {
      final d = _decide(
        _entry(100),
        _entry(120, at: 1),
        _entry(120, at: 2, by: 'phone-1'),
      );
      // It is made of both from now on, and that goes out.
      expect(d.action, RecordAction.merge);
      expect(writingsOf(_living(d)), hasLength(2));
      expect(_living(d).open, isEmpty);
      expect(d.kept, isEmpty);
    });

    test('clocks two days ahead and behind change no answer', () {
      List<Object?> run(int offset0, int offset1) {
        final (a, b, _) = _two(offset0: offset0, offset1: offset1);
        a.write(_entry(100));
        settle([a, b]);
        a.edit('r-1', {'amount': 120.0});
        b.edit('r-1', {'note': 'tea'});
        settle([a, b]);
        final one = a.living('r-1')!.payload['amount'];
        a.edit('r-1', {'amount': 130.0});
        b.edit('r-1', {'amount': 150.0});
        settle([a, b]);
        final v = b.living('r-1')!;
        final open = _amounts(v);
        final common = versionForTotals(v)!.payload['amount'];
        b.choose('r-1', kWholeRecord, 0);
        settle([a, b]);
        expect(
          contentTextOf(a.living('r-1')!),
          contentTextOf(b.living('r-1')!),
        );
        return [one, ...open, common, ..._amounts(a.living('r-1')!)];
      }

      for (final x in [-2 * kDayMs, 0, 2 * kDayMs]) {
        for (final y in [-2 * kDayMs, 0, 2 * kDayMs]) {
          expect(run(x, y), [120, 130, 150, 120, 130], reason: '$x $y');
        }
      }
    });
  });

  group('deletion and erase', () {
    test('a deletion counts against an edit made at the same time, the edit '
        'is kept where it is noticed', () {
      final base = _entry(100);
      final edit = _entry(120, at: 5000, by: 'phone-1');
      final gone = deletionOf(base, nowMs: kStartMs + 1, deviceId: 'phone-0');
      final there = _decide(base, edit, gone);
      expect(there.action, RecordAction.take);
      final stays = there.result! as DeletedRecord;
      expect(stays.deletedAt, gone.deletedAt);
      expect(stays.gone, gone.gone);
      // It heard of the edit: that one sent again changes nothing.
      expect(stays.over, writingsOf(over([base], edit) as RecordVersion));
      expect(_shown(there.kept.single.version), edit.toMap());
      final here = _decide(base, gone, edit);
      expect(here.action, RecordAction.send);
      expect(here.result, isA<DeletedRecord>());
      expect(here.result!.at, greaterThan(edit.updatedAt));
      expect(_shown(here.kept.single.version), edit.toMap());
    });

    test('a deletion taken back is a change like any other', () {
      final gone = deletionOf(_entry(100), nowMs: kStartMs, deviceId: 'p');
      final back = restoredVersion(gone, _entry(100, at: 7), _stamp);
      final d = _decide(gone, back, gone);
      expect(d.action, RecordAction.send);
      expect(d.result, isA<RecordVersion>());
      expect(_decide(gone, gone, back).action, RecordAction.take);
    });

    test('erased for good counts against everything, also an open choice and '
        'a row this app cannot read', () {
      final open = _living(
        _decide(_entry(100), _entry(120), _entry(150, by: 'phone-1')),
      );
      const erased = ErasedRecord('r-1');
      for (final other in <RecordState>[
        open,
        _entry(120),
        deletionOf(open, nowMs: kStartMs, deviceId: 'p'),
      ]) {
        for (final (a, b) in [(erased, other), (other, erased)]) {
          final d = _decide(null, a, b);
          expect(d.action, RecordAction.erase);
          expect(d.result, isA<ErasedRecord>());
          expect(d.kept, isEmpty);
          expect(d.carry, isNull);
        }
      }
      final unreadable = decideRecord(
        local: const Lookup.found(erased),
        unsent: false,
        base: null,
        sent: const [],
        remote: const Lookup.unreadable(),
        remoteMoved: true,
        stamp: _stamp,
      );
      expect(unreadable.action, RecordAction.erase);
    });

    test('an erase takes every id that became part of the record', () {
      const merged = {'a': 'b', 'b': 'c', 'x': 'y'};
      expect(idsErasedWith('c', merged), {'a', 'b', 'c'});
      expect(idsErasedWith('a', merged), {'a'});
      expect(idsErasedWith('y', merged), {'x', 'y'});
      // A ring made by a damaged row ends.
      // What leads to itself is not written again and again.
      final ring = version('routine_day', {'routineId': 'a', 'value': 1});
      expect(followReferences(ring, {'a': 'b', 'b': 'a'}), same(ring));
      // In a circle the smallest, from wherever it is asked.
      for (final id in ['a', 'b', 'c']) {
        expect(finalIdOf(id, {'a': 'b', 'b': 'a', 'c': 'b'}), 'a');
      }
    });

    test(
      'records of two forms or two ids are never written over each other',
      () {
        expect(
          _decide(null, _entry(1), version('journal_entry', {})).action,
          RecordAction.refuse,
        );
        expect(
          _decide(null, _entry(1), _entry(1).copyWith(id: 'r-2')).action,
          RecordAction.refuse,
        );
      },
    );
  });

  group('texts, parts, sets and values nobody typed', () {
    RecordVersion text(String content, int at, String by, [String? form]) =>
        version(
          form ?? 'journal_entry',
          {'content': content},
          at: kStartMs + at,
          by: by,
        );

    test('a text: the later version counts whole, the other is kept', () {
      final base = text('a', 0, 'p');
      final early = text('b', 1, 'phone-1'), late = text('c', 2, 'phone-0');
      for (final (mine, theirs) in [(early, late), (late, early)]) {
        final d = _decide(base, mine, theirs);
        expect(_living(d).payload, late.payload);
        expect(_shown(d.kept.single.version), early.toMap());
        expect(_living(d).open, isEmpty);
      }
    });

    test(
      'a text that was not touched never counts, also with a later time',
      () {
        final base = text('a', 0, 'p');
        final d = _decide(base, text('b', 1, 'q'), text('a', 9999, 'z'));
        expect(_living(d).payload['content'], 'b');
        expect(d.kept, isEmpty);
      },
    );

    test('a value nobody typed: the later one, and nothing is kept', () {
      RecordVersion day(double v, int at) =>
          version('portfolio_day', {'totalValue': v}, at: kStartMs + at);
      final d = _decide(null, day(1, 1), day(2, 2));
      expect(_living(d).payload['totalValue'], 2);
      expect(_living(d).open, isEmpty);
      expect(d.kept, isEmpty);
    });

    test('a fact marked as not true counts against a later edit', () {
      RecordVersion fact(Map<String, Object?> p, int at) =>
          version('memory_fact', p, at: kStartMs + at);
      final base = fact({'text': 'likes tea'}, 0);
      final no = fact({'text': 'likes tea', 'rejectionMarker': true}, 1);
      final later = fact({'text': 'likes green tea'}, 2);
      for (final (mine, theirs) in [(no, later), (later, no)]) {
        final d = _decide(base, mine, theirs);
        expect(_living(d).payload, no.payload);
        expect(_shown(d.kept.single.version), later.toMap());
      }
    });

    test('completed days: both additions and both removals count', () {
      RecordVersion run(String days, int at) => version('programme_run', {
        'completedDaysJson': days,
        'note': 'n',
      }, at: kStartMs + at);
      final d = _decide(
        run('[1,2,3]', 0),
        run('[1,2,3,10]', 1),
        run('[2,3,4]', 2),
      );
      expect(_living(d).payload['completedDaysJson'], '[2,3,4,10]');
      expect(d.kept, isEmpty);
      // A list that cannot be read is not guessed: the later version counts.
      final broken = _decide(run('[1]', 0), run('oops', 1), run('[1,4]', 2));
      expect(_living(broken).payload['completedDaysJson'], '[1,4]');
      expect(broken.kept.single.version['payload'], {
        'completedDaysJson': 'oops',
        'note': 'n',
      });
    });

    test('fields are mixed only for the forms made of parts or sets', () {
      expect(
        {
          for (final f in kRecordSyncForms)
            if (f.rule == RecordRule.parts || f.rule == RecordRule.set) f.form,
        },
        {'health_day', 'body_size', 'programme_run'},
      );
    });

    test('a choice that holds amounts asks, any other takes the later', () {
      RecordVersion choice(String key, Object value, int at) {
        final v = version('memory_fact', {}, at: kStartMs + at);
        return RecordVersion.fromMap({
          ...v.toMap(),
          'form': 'choice',
          'kind': 'setting',
          'kindVersion': 1,
          'payload': {'key': key, 'value': value},
        });
      }

      for (final (key, open) in [('finance_rules', true), ('units', false)]) {
        final d = _decide(
          choice(key, 1, 0),
          choice(key, 2, 1),
          choice(key, 3, 2),
        );
        expect(_living(d).open.isNotEmpty, open, reason: key);
        expect(d.kept.isNotEmpty, !open, reason: key);
      }
    });
  });

  group('the same thing made on two phones', () {
    test(
      'one day sheet: a number counts over "not said", two numbers wait',
      () {
        final (a, b, _) = _two();
        RecordVersion day(String id, String by, Map<String, Object?> p) =>
            version('health_day', p, id: id, by: by);
        a.write(
          day('d-2', 'phone-0', {
            'waterMl': 1500,
            'protein': 0,
            'carbs': 90,
            'workoutCompleted': false,
          }),
        );
        b.write(
          day('d-1', 'phone-1', {
            'waterMl': 2000,
            'protein': 40,
            'carbs': 90,
            'workoutCompleted': true,
          }),
        );
        settle([a, b]);
        for (final p in [a, b]) {
          final v = p.allLiving.single;
          expect(v.id, 'd-1');
          expect(v.payload, {
            'protein': 40,
            'carbs': 90,
            'workoutCompleted': true,
          });
          expect(v.open.keys, ['waterMl']);
          expect(v.open['waterMl']!.base, isNull);
          expect(v.open['waterMl']!.sides.map((s) => s['value']), [1500, 2000]);
          expect(p.mergedInto, {'d-2': 'd-1'});
        }
        expect(
          {
            for (final k in [...a.kept, ...b.kept]) k.part: k.version['value'],
          },
          {'protein': 0, 'workoutCompleted': false},
        );
      },
    );

    test('one routine tick, one payment and one bank row become one', () {
      for (final (form, payload) in [
        ('routine_day', {'routineId': 'r', 'value': 1}),
        (
          'finance_entry',
          {
            'amount': 99.5,
            'currency': 'TRY',
            'subscriptionId': 's',
            'dueDay': '2026-09-15',
          },
        ),
        (
          'finance_entry',
          {
            'amount': 45.0,
            'currency': 'TRY',
            'source': 'bank',
            'sourceRowKey': 'row|1',
          },
        ),
      ]) {
        final (a, b, server) = _two();
        a.write(version(form, payload, id: 'x-1', by: 'phone-0'));
        b.write(version(form, payload, id: 'x-2', by: 'phone-1'));
        settle([a, b]);
        for (final p in [a, b]) {
          final v = p.allLiving.single;
          expect(v.id, 'x-1');
          expect(v.open, isEmpty);
          expect(v.payload, payload);
        }
        expect((server.rows['x-2']!.$2 as DeletedRecord).mergedInto, 'x-1');
      }
    });

    test('two equal purchases on one day stay two', () {
      final (a, b, _) = _two();
      const coffee = {'amount': 45.0, 'currency': 'TRY', 'note': 'coffee'};
      // Typed by hand on two phones.
      a.write(version('finance_entry', coffee, id: 'c-1'));
      b.write(version('finance_entry', coffee, id: 'c-2', by: 'phone-1'));
      // Two equal rows of one bank file, numbered, read on both phones.
      for (final (p, ids) in [
        (a, ['b-1', 'b-2']),
        (b, ['b-3', 'b-4']),
      ]) {
        for (final (i, id) in ids.indexed) {
          p.write(
            version(
              'finance_entry',
              {...coffee, 'source': 'bank', 'sourceRowKey': 'coffee|45|$i'},
              id: id,
              by: p.name,
            ),
          );
        }
      }
      settle([a, b]);
      for (final p in [a, b]) {
        expect(
          p.allLiving.map((v) => v.id),
          unorderedEquals(['c-1', 'c-2', 'b-1', 'b-2']),
        );
      }
    });

    test('two amounts of one thing wait, the answer does not depend on who '
        'asks, and nothing is added', () {
      RecordVersion pay(String id, double amount, int at) => version(
        'finance_entry',
        {
          'amount': amount,
          'currency': 'TRY',
          'subscriptionId': 's',
          'dueDay': '2026-09-15',
        },
        id: id,
        at: kStartMs + at,
      );
      final a = pay('x-1', 100, 5), b = pay('x-2', 110, 1);
      final one = decideTwins(a, b, _stamp), two = decideTwins(b, a, _stamp);
      expect(one.record!.toMap(), two.record!.toMap());
      expect(one.record!.id, 'x-1');
      expect(_amounts(one.record!), [100, 110]);
      expect(versionForTotals(one.record!), isNull);
      expect(one.deletions.single.id, 'x-2');
      expect(one.deletions.single.mergedInto, 'x-1');
    });

    test('what points at the id that went follows, its key too', () {
      final tick = version('routine_day', {'routineId': 'old', 'value': 1});
      final moved = followReferences(tick, {'old': 'mid', 'mid': 'new'});
      expect(moved.payload['routineId'], 'new');
      expect(
        moved.naturalKey,
        version('routine_day', {'routineId': 'new', 'value': 1}).naturalKey,
      );
      expect(followReferences(tick, {'other': 'new'}), same(tick));
    });

    test('a later edit of the id that went reaches the one that stayed', () {
      final (a, b, _) = _two();
      RecordVersion budget(String id, String by) => version(
        'finance_budget',
        {'category': 'food', 'currency': 'TRY', 'monthlyLimit': 500.0},
        id: id,
        by: by,
      );
      a.write(budget('x-2', 'phone-0'));
      b.write(budget('x-1', 'phone-1'));
      a.syncAll();
      b.syncAll();
      // Phone 0 has not heard of the merge yet.
      a.edit('x-2', {'monthlyLimit': 650.0});
      settle([a, b]);
      for (final p in [a, b]) {
        expect(p.allLiving.single.id, 'x-1');
        expect(p.allLiving.single.payload['monthlyLimit'], 650);
      }
    });
  });

  group('sent, the answer lost, and then taken back', () {
    test('an amount typed back to what it was counts, also when somebody '
        'wrote meanwhile', () {
      for (final between in [false, true]) {
        final (a, b, server) = _two();
        a
          ..write(_entry(100))
          ..syncAll();
        b.syncAll();
        a
          ..edit('r-1', {'amount': 120})
          ..sync('r-1', lostAnswer: true);
        expect(
          (server.rows['r-1']!.$2 as RecordVersion).payload['amount'],
          120,
        );
        a.edit('r-1', {'amount': 100});
        if (between) {
          b
            ..syncAll()
            ..edit('r-1', {'amount': 150})
            ..syncAll();
        }
        settle([a, b]);
        for (final p in [a, b]) {
          expect([
            for (final c in p.living('r-1')!.candidates) c.payload['amount'],
          ], between ? unorderedEquals([100, 150]) : [100]);
        }
      }
    });

    test('a deletion that was undone does not come back', () {
      final (a, b, _) = _two();
      a
        ..write(_entry(100))
        ..syncAll();
      b.syncAll();
      final was = a.living('r-1')!;
      a
        ..delete('r-1')
        ..sync('r-1', lostAnswer: true)
        ..restore('r-1', was);
      settle([a, b]);
      expect(a.living('r-1')?.payload['amount'], 100);
      expect(b.living('r-1')?.payload['amount'], 100);
    });

    test('a record brought back and deleted again stays deleted', () {
      final (a, b, _) = _two();
      a
        ..write(_entry(100))
        ..syncAll();
      final was = a.living('r-1')!;
      a
        ..delete('r-1')
        ..syncAll()
        ..restore('r-1', was)
        ..sync('r-1', lostAnswer: true)
        ..delete('r-1');
      settle([a, b]);
      expect(a.allLiving, isEmpty);
      expect(b.allLiving, isEmpty);
    });

    test('sent and lost on the way: what another wrote counts, and nothing is '
        'asked', () {
      final (a, b, _) = _two();
      a
        ..write(_entry(100))
        ..syncAll();
      b.syncAll();
      a
        ..edit('r-1', {'amount': 120})
        ..sync('r-1', lostRequest: true);
      b
        ..edit('r-1', {'note': 'tea'})
        ..syncAll();
      settle([a, b]);
      expect(a.living('r-1')!.open, isEmpty);
      expect(a.living('r-1')!.payload['amount'], 120);
    });
  });

  group('two beginnings in one record', () {
    RecordVersion text(String content, int at, String by) => version(
      'journal_entry',
      {'content': content},
      at: kStartMs + at,
      by: by,
    );
    final a = text('a', 1, 'phone-0'), b = text('b', 2, 'phone-1');

    test('a text stands again when the later one is deleted by somebody who '
        'never saw the two together', () {
      final both = _living(_decide(null, a, b));
      expect(both.payload, b.payload);
      expect(both.asides.single.payload, a.payload);
      final gone = deletionOf(b, nowMs: kStartMs + 9, deviceId: 'phone-2');
      for (final d in [_decide(b, both, gone), _decide(b, gone, both)]) {
        expect(_living(d).payload, a.payload);
        expect(_living(d).asides, isEmpty);
        expect(_living(d).gone, gone.gone);
      }
    });

    test('with both in view a deletion is one of both, and the next change '
        'settles it', () {
      final both = _living(_decide(null, a, b));
      final gone = deletionOf(both, nowMs: kStartMs, deviceId: 'phone-2');
      expect(gone.gone, {...writingsOf(a), ...writingsOf(b)});
      final next = editedVersion(
        both,
        both.copyWith(payload: {'content': 'c'}),
        _stamp,
      );
      expect(next.aside, isEmpty);
      expect(next.over, {...writingsOf(a), ...writingsOf(b)});
      final late = _decide(a, next, a);
      expect(late.action, RecordAction.send);
      expect(_living(late).payload, {'content': 'c'});
      expect(late.kept, isEmpty);
    });

    test('of two amounts only the one nobody deleted stays', () {
      final one = _entry(120, at: 1), other = _entry(150, at: 2, by: 'q');
      final both = _living(_decide(null, one, other));
      expect(_amounts(both), [120, 150]);
      final gone = deletionOf(other, nowMs: kStartMs + 9, deviceId: 'z');
      final d = _decide(other, both, gone);
      expect(_living(d).open, isEmpty);
      expect(_living(d).payload['amount'], 120);
    });

    test('an amount picked there and a third one nobody had seen both stay '
        'open', () {
      final base = _entry(100);
      final two = _living(
        _decide(base, _entry(120, at: 1), _entry(150, at: 2, by: 'phone-1')),
      );
      final three = _living(_decide(base, _entry(130, at: 3, by: 'q'), two));
      final chosen = chooseSide(
        two,
        kWholeRecord,
        two.open[kWholeRecord]!.sides[1],
        _stamp,
      );
      for (final d in [
        _decide(two, chosen, three),
        _decide(two, three, chosen),
      ]) {
        expect(_amounts(_living(d)), [130, 150]);
      }
    });

    test(
      'what went into another record is not seen by who brings one back',
      () {
        final both = _living(_decide(null, a, b));
        final moved = deletionOf(
          a,
          nowMs: kStartMs + 9,
          deviceId: 'phone-1',
        ).copyWith(mergedInto: 'r-0', gone: const {}, over: both.writings);
        final back = restoredVersion(moved, a, _stamp);
        expect(knownOf(back).keys, isNot(contains(writingsOf(b).keys.single)));
        // So the other one is there to be read, whichever of the two stands.
        final d = _decide(null, back, b);
        expect(
          {
            _living(d).payload,
            ...d.kept.map((k) => k.version['payload']),
          }.map((p) => (p! as Map)['content']),
          containsAll(['a', 'b']),
        );
      },
    );

    test('a device that writes again is later than itself, also when its clock '
        'was set back', () {
      RecordVersion written(RecordVersion was, String content, int nowMs) =>
          editedVersion(
            was,
            was.copyWith(payload: {'content': content}),
            RecordStamp(nowMs: nowMs, deviceId: 'phone-0'),
          );
      final first = written(a, 'c', kStartMs + kDayMs);
      final next = written(first.copyWith(updatedAt: kStartMs), 'd', kStartMs);
      for (final d in [_decide(a, next, first), _decide(a, first, next)]) {
        expect(_living(d).payload, {'content': 'd'});
        expect(d.kept, isEmpty);
      }
    });
  });

  group('the table of forms', () {
    test('every synced form has a shape, known kind versions and fields that '
        'exist; what has no entry is named', () {
      for (final s in kRecordSyncForms) {
        final form = anyRecordFormNamed(s.form)!;
        expect(s.formats.keys, contains(form.kindVersion), reason: s.form);
        for (final MapEntry(key: v, value: format) in s.formats.entries) {
          expect(format, 2, reason: s.form);
          // The task is no kind of the registry; the record store has it.
          if (s.form != 'task') {
            expect(lookupKind(form.kind, v), isNotNull, reason: '${s.form} $v');
          }
        }
        final spec = lookupKind(form.kind, s.formats.keys.last);
        for (final f in [
          ...s.fields,
          ...s.references,
          ?s.beats,
          ...form.naturalKey,
          for (final k in form.otherKeys) ...[...k.fields, ?k.onlyWith],
        ]) {
          if (f == 'localDay') continue;
          expect(spec!.field(f), isNotNull, reason: '${s.form}.$f');
        }
        expect(
          s.fields.isEmpty,
          s.rule == RecordRule.text || s.rule == RecordRule.later,
          reason: s.form,
        );
      }
      final synced = {for (final s in kRecordSyncForms) s.form};
      expect(synced, hasLength(kRecordSyncForms.length));
      expect({
        for (final f in [...kRecordForms, ...kPlannedRecordForms])
          if (!synced.contains(f.form)) f.form,
      }, isEmpty);
      expect(recordSyncFormOf('health_plan'), isNull);
    });
  });

  group('content', () {
    test('5 and 5.0, an empty and a missing field, and the time inside the '
        'payload are no difference', () {
      String text(Map<String, Object?> p) =>
          contentTextOf(version('health_day', p));
      expect(
        text({'waterMl': 5.0, 'updatedAt': 1, 'protein': null}),
        text({'waterMl': 5}),
      );
      expect(text({'waterMl': 5.5}), isNot(text({'waterMl': 5})));
      expect(
        canonicalText({'b': 1e21, 'a': 0.1, 'z': -0.0, 'ü': 'x\n"'}),
        r'{"a":0.1,"b":1e+21,"z":0,"ü":"x\n\""}',
      );
    });
  });
}
