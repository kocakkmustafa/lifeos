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

/// `fresh5` was written and labelled apart, measured once on frozen rules and
/// NOT used for a repair: the honest number for sentences the rules were not
/// made with. It is below the goal. Raise the floor, never lower it. A red test
/// prints its totals only, so that nobody repairs with it by accident.
const _unseen = 'fresh5';

/// Measured counts: records right (at least), asked about, overlooked and
/// needless questions (at most). Better is welcome: then write it here.
const _measured = {
  'first': (right: 66, unclear: 4, missed: 3, needless: 3),
  'later': (right: 27, unclear: 0, missed: 0, needless: 0),
  'fresh1': (right: 99, unclear: 7, missed: 4, needless: 1),
  'fresh2': (right: 111, unclear: 13, missed: 5, needless: 4),
  'fresh3': (right: 167, unclear: 22, missed: 4, needless: 13),
  'fresh4': (right: 144, unclear: 35, missed: 13, needless: 9),
  'fresh5': (right: 230, unclear: 91, missed: 44, needless: 4),
};

void main() {
  final all = loadBaseExamples('test/fixtures/capture/base_measurement.json');
  final known = all.where((e) => e.part != _unseen).toList();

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

  test('unseen sentences: not below the measured precision', () {
    final r = measureBase(all.where((e) => e.part == _unseen));
    expect(
      r.total.precision,
      greaterThanOrEqualTo(230 / 239),
      reason: '${r.total}',
    );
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
