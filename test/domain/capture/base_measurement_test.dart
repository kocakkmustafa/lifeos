// L2-058 — keeps the measured quality of the rule path (Turkish and English).
//
// Red when a wrong record appears more often than allowed, and red when the
// app starts to ask or to overlook more than it did: precision must not be
// bought by asking. The method and the numbers before the repair are in
// docs/acceptance/capture-base/README.md.
import 'package:flutter_test/flutter_test.dart';

import '../../support/capture_base_measurement.dart';

/// Of the records made, the share that has to be right.
const _goal = 0.98;

/// Of the records said, the share the app may ask about, in every part and in
/// all of them together. Precision must not be bought by asking.
const _unclearLimit = 0.20;

/// `fresh6` was written and labelled apart (`fresh5` before it was seen
/// three times and keeps its floor), measured once on frozen rules and
/// NOT used for a repair: the honest number for sentences the rules were not
/// made with at that time (95.1 %, below the goal; today's rules read more of
/// it). `fresh9` had 98.6 %, 204 of 207, with the rules of 142de8d5b; its
/// sentences have been read since, so it is a known set now. Raise a floor of
/// precision, never lower it. A red test prints the totals of `fresh6` only, so
/// that nobody repairs with it by accident.
const _unseen = 'fresh6';

/// Measured counts: records right (at least), asked about, overlooked and
/// needless questions (at most). Better is welcome: then write it here.
///
/// Since a number read only in part is asked and never shown, `fresh5` and
/// `fresh6` have one right record less and `fresh9` two questions more; no set
/// has a wrong record more.
const _measured = {
  'first': (right: 68, unclear: 2, missed: 3, needless: 3),
  'later': (right: 27, unclear: 0, missed: 0, needless: 0),
  'fresh1': (right: 105, unclear: 5, missed: 0, needless: 1),
  'fresh2': (right: 126, unclear: 2, missed: 1, needless: 2),
  'fresh3': (right: 178, unclear: 13, missed: 2, needless: 12),
  'fresh4': (right: 178, unclear: 9, missed: 5, needless: 6),
  'fresh5': (right: 283, unclear: 56, missed: 31, needless: 5),
  'fresh6': (right: 271, unclear: 30, missed: 14, needless: 1),
  'fresh7': (right: 267, unclear: 15, missed: 7, needless: 5),
  'fresh8': (right: 226, unclear: 20, missed: 10, needless: 1),
  'fresh9': (right: 204, unclear: 21, missed: 11, needless: 2),
};

void main() {
  final all = loadBaseExamples('test/fixtures/capture/base_measurement.json');
  final known = all
      .where((e) => !const {_unseen, 'fresh5', 'fresh9'}.contains(e.part))
      .toList();

  test('the 217 examples and their later additions are all in the set', () {
    expect(all.where((e) => e.part == 'first'), hasLength(214));
    expect(all.where((e) => e.part == 'later'), hasLength(59));
    expect({for (final e in all) e.part}, _measured.keys.toSet());
  });

  for (final lang in ['tr', 'en']) {
    test('[$lang] known sentences: precision at or above the goal', () {
      final r = measureBase(known.where((e) => e.lang == lang));
      expect(
        r.total.precision,
        greaterThanOrEqualTo(_goal),
        reason: '${r.total}\n${r.wrong.join('\n')}',
      );
    });
  }

  test('known sentences: every kind of record at or above the goal', () {
    final r = measureBase(known);
    for (final MapEntry(:key, :value) in r.groups.entries) {
      if (!key.startsWith('kind ')) continue;
      expect(
        value.precision,
        greaterThanOrEqualTo(_goal),
        reason: '$key $value\n${r.wrong.join('\n')}',
      );
    }
  });

  for (final (part, floor) in [
    (_unseen, 271 / 280),
    ('fresh5', 283 / 285),
    ('fresh9', 1.0),
  ]) {
    test('[$part] not below its measured precision', () {
      final r = measureBase(all.where((e) => e.part == part));
      expect(
        r.total.precision,
        greaterThanOrEqualTo(floor),
        reason: '${r.total}',
      );
    });
  }

  test('the app asks about at most the limit, in every part', () {
    for (final part in [..._measured.keys, null]) {
      final r = measureBase(all.where((e) => part == null || e.part == part));
      expect(
        r.total.unclearShare,
        lessThanOrEqualTo(_unclearLimit),
        reason: '${part ?? 'all'} ${r.total}',
      );
    }
  });

  for (final MapEntry(key: part, value: m) in _measured.entries) {
    test('[$part] does not ask or overlook more than measured', () {
      final r = measureBase(all.where((e) => e.part == part));
      final shown = part == _unseen ? '' : '\n${r.open.join('\n')}';
      final reason = '${r.total} needless ${r.needless}$shown';
      expect(r.total.right, greaterThanOrEqualTo(m.right), reason: reason);
      expect(r.total.unclear, lessThanOrEqualTo(m.unclear), reason: reason);
      expect(r.total.missed, lessThanOrEqualTo(m.missed), reason: reason);
      expect(r.needless, lessThanOrEqualTo(m.needless), reason: reason);
    });
  }
}
