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
/// made with. It is below the goal. Raise the floor, never lower it. A red test
/// prints its totals only, so that nobody repairs with it by accident.
const _unseen = 'fresh6';

/// Measured counts: records right (at least), asked about, overlooked and
/// needless questions (at most). Better is welcome: then write it here.
const _measured = {
  'first': (right: 68, unclear: 2, missed: 3, needless: 3),
  'later': (right: 27, unclear: 0, missed: 0, needless: 0),
  'fresh1': (right: 100, unclear: 6, missed: 4, needless: 1),
  'fresh2': (right: 118, unclear: 6, missed: 5, needless: 4),
  'fresh3': (right: 171, unclear: 18, missed: 4, needless: 13),
  'fresh4': (right: 161, unclear: 18, missed: 13, needless: 9),
  // One wrong record of this part became a question (a price right after a
  // plan to buy is asked): needless 4 -> 5, right and unclear are better.
  'fresh5': (right: 249, unclear: 72, missed: 44, needless: 5),
  'fresh6': (right: 250, unclear: 44, missed: 20, needless: 2),
};

void main() {
  final all = loadBaseExamples('test/fixtures/capture/base_measurement.json');
  final known = all
      .where((e) => e.part != _unseen && e.part != 'fresh5')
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

  for (final (part, floor) in [(_unseen, 250 / 263), ('fresh5', 230 / 239)]) {
    test('[$part] unseen once: not below its measured precision', () {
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
