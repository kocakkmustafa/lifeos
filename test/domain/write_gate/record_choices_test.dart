import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

import 'record_phones.dart';

const _stamp = RecordStamp(nowMs: kStartMs + 9000, deviceId: 'phone-1');

Map<String, Object?> _side(num amount, int at) => {
  'kindVersion': 3,
  'occurredAt': kStartMs,
  'localDay': '2026-09-13',
  'utcOffsetMinutes': 180,
  'source': 'userStated',
  'updatedAt': kStartMs + at,
  'deviceId': 'phone-$at',
  'payload': {'amount': amount, 'currency': 'TRY'},
};

RecordVersion _open(List<num> amounts, {num? common, String id = 'r-1'}) =>
    version(
      'finance_entry',
      {'amount': common ?? amounts.first, 'currency': 'TRY'},
      id: id,
      open: {
        kWholeRecord: OpenChoice(
          base: common == null ? null : {'amount': common, 'currency': 'TRY'},
          sides: [for (final (i, a) in amounts.indexed) _side(a, i + 1)],
        ),
      },
    );

num _sum(ChoiceTotals t) =>
    t.counted.fold(0, (all, v) => all + (v.payload['amount']! as num));

void main() {
  test('two values with a common one: the values that differ, the unit', () {
    final c = choicesOf(_open([120, 150], common: 100)).single;
    expect(c.values, [
      {'amount': 120, 'currency': 'TRY'},
      {'amount': 150, 'currency': 'TRY'},
    ]);
    expect(c.common, {'amount': 100, 'currency': 'TRY'});
  });

  test('five values without a common one; never more than five', () {
    final c = choicesOf(_open([1, 2, 3, 4, 5, 6])).single;
    expect(c.values.map((v) => v['amount']), [1, 2, 3, 4, 5]);
    expect(c.common, isNull);
  });

  test('a part is offered by itself, and no choice means an empty list', () {
    final day = version(
      'health_day',
      {'waterMl': 1000},
      open: {
        'waterMl': const OpenChoice(
          base: 1000,
          sides: [
            {'value': 1200, 'updatedAt': 1, 'deviceId': 'a'},
            {'value': 1500, 'updatedAt': 2, 'deviceId': 'b'},
          ],
        ),
      },
    );
    final c = choicesOf(day).single;
    expect(c.part, 'waterMl');
    expect(c.values, [
      {'waterMl': 1200},
      {'waterMl': 1500},
    ]);
    expect(choicesOf(version('health_day', {'waterMl': 1})), isEmpty);
  });

  test('a total takes the common value, or leaves the record out and says '
      'so', () {
    final plain = version('finance_entry', {'amount': 7}, id: 'p');
    final t = choiceTotals([
      plain,
      _open([120, 150], common: 100, id: 'a'),
      _open([300, 500], id: 'b'),
    ]);
    expect(_sum(t), 107);
    expect((t.waiting, t.leftOut), (2, 1));
    final none = choiceTotals([plain]);
    expect((_sum(none), none.waiting, none.leftOut), (7, 0, 0));
  });

  test('a total of the other areas reads the common part', () {
    for (final (form, field) in [
      ('health_day', 'waterMl'),
      ('health_day', 'sleepHours'),
    ]) {
      final v = version(
        form,
        const {},
        open: {
          field: const OpenChoice(
            base: null,
            sides: [
              {'value': 6, 'updatedAt': 1, 'deviceId': 'a'},
              {'value': 8, 'updatedAt': 2, 'deviceId': 'b'},
            ],
          ),
        },
      );
      final t = choiceTotals([v]);
      expect(t.counted.single.payload[field], isNull);
      expect((t.waiting, t.leftOut), (1, 1));
    }
  });

  test('one tap settles it, and so does writing over the record', () {
    final v = _open([120, 150], common: 100);
    final shown = choicesOf(v).single;
    final picked = pickValue(v, shown, 1, _stamp)!;
    expect(picked.open, isEmpty);
    expect(picked.payload['amount'], 150);
    final written = editedVersion(
      v,
      v.copyWith(payload: {'amount': 130, 'currency': 'TRY'}),
      _stamp,
    );
    expect(written.open, isEmpty);
  });

  test('a tap writes nothing after a deletion or on a changed choice', () {
    final v = _open([120, 150], common: 100);
    final shown = choicesOf(v).single;
    final deleted = deletionOf(v, nowMs: _stamp.nowMs, deviceId: 'phone-2');
    expect(pickValue(deleted, shown, 0, _stamp), isNull);
    expect(pickValue(null, shown, 0, _stamp), isNull);
    expect(
      pickValue(_open([120, 150, 170], common: 100), shown, 0, _stamp),
      isNull,
    );
    expect(pickValue(v, shown, 2, _stamp), isNull);
  });

  test('two phones settle differently: one of the two counts whole, the '
      'other is kept', () {
    final v = _open([120, 150], common: 100);
    final shown = choicesOf(v).single;
    final mine = pickValue(
      v,
      shown,
      0,
      const RecordStamp(nowMs: kStartMs + 9001, deviceId: 'phone-0'),
    )!;
    final theirs = pickValue(v, shown, 1, _stamp)!;
    final d = decideRecord(
      local: Lookup.found(mine),
      unsent: true,
      base: v,
      sent: const [],
      remote: Lookup.found(theirs),
      remoteMoved: true,
      stamp: _stamp,
    );
    final result = d.result! as RecordVersion;
    expect(result.payload['amount'], 150);
    expect(d.kept, isNotEmpty);
  });

  test('keep both makes a second journal entry, only of a journal entry', () {
    final kept = version('journal_entry', {'body': 'other text'}, id: 'j');
    final second = asSecondEntry(kept, newId: 'j2', stamp: _stamp);
    expect(second.id, 'j2');
    expect(second.sourceRef, 'new/j2');
    expect(second.payload, kept.payload);
    expect(second.naturalKey, isNull);
    // Made like every new record: only a beginning, and one of its own.
    expect(second.writings, isEmpty);
    expect(writingsOf(second).values, [0]);
    expect(writingsOf(second), isNot(writingsOf(kept)));
    expect(
      () => asSecondEntry(
        version('finance_entry', {'amount': 1}),
        newId: 'x',
        stamp: _stamp,
      ),
      throwsArgumentError,
    );
  });
}
