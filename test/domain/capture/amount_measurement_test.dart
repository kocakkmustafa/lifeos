// L2-058 — keeps the measured quality of the amounts, on the story card and in
// the quick entry. The set was written by a helper that saw neither the rules
// nor their tests and was measured once on frozen rules (581738061); the result
// was below the goal (102 of 121 and 111 of 128); since then it is a read set.
// The quick entry offers a clear subscription now, so it asks less than it did
// before. See docs/acceptance/capture-base/README.md.
import 'package:flutter_test/flutter_test.dart';

import '../../support/amount_measurement.dart';

void main() {
  for (final (set, said, name, read, right, wrong, unclear, missed) in [
    (1, 188, 'story card', amountsOnCard, 130, 0, 25, 33),
    (1, 188, 'quick entry', amountsOfQuickEntry, 126, 0, 28, 34),
    // Measured once, on frozen rules (fe5b9d76d).
    (2, 200, 'story card', amountsOnCard, 156, 2, 21, 22),
    (2, 200, 'quick entry', amountsOfQuickEntry, 140, 1, 26, 33),
  ]) {
    test('set $set, $name: not worse than measured', () {
      final r = measureAmounts(
        loadAmountExamples(
          'test/fixtures/capture/amount_measurement_$set.json',
        ),
        read,
      );
      expect(r.sentences, 220);
      expect(r.said, said);
      expect(r.right, greaterThanOrEqualTo(right), reason: '$r');
      expect(r.made - r.right, lessThanOrEqualTo(wrong), reason: '$r');
      expect(r.unclear, lessThanOrEqualTo(unclear), reason: '$r');
      expect(r.missed, lessThanOrEqualTo(missed), reason: '$r');
    });
  }

  // Set 3 was written and saved before the next change of the rules and
  // measured once after it. It is NOT read for a repair: only totals are
  // printed. The goal (98 % right, at most 12 % of the clear ones asked) is
  // not reached on it.
  for (final (name, read, right, wrong, unclear, missed) in [
    ('story card', amountsOnCard, 98, 4, 22, 69),
    ('quick entry', amountsOfQuickEntry, 84, 4, 21, 84),
  ]) {
    test('set 3, $name: not worse than measured', () {
      final r = measureAmounts(
        loadAmountExamples('test/fixtures/capture/amount_measurement_3.json'),
        read,
      );
      expect(r.sentences, 214);
      expect(r.said, 191);
      expect(r.right, greaterThanOrEqualTo(right), reason: '$r');
      expect(r.made - r.right, lessThanOrEqualTo(wrong), reason: '$r');
      expect(r.unclear, lessThanOrEqualTo(unclear), reason: '$r');
      expect(r.missed, lessThanOrEqualTo(missed), reason: '$r');
    });
  }

  // Set 4, all 14 languages: written and saved before the rules were changed,
  // measured once (52 of 70 in the quick entry), then read. The goal is not
  // reached: most languages know few words for anything but money.
  for (final (name, read, right, wrong, unclear, missed) in [
    ('story card', amountsOnCard, 53, 15, 18, 123),
    ('quick entry', amountsOfQuickEntry, 52, 11, 18, 129),
  ]) {
    test('set 4, $name: not worse than measured', () {
      final r = measureAmounts(
        loadAmountExamples('test/fixtures/capture/amount_measurement_4.json'),
        read,
      );
      expect(r.sentences, 232);
      expect(r.said, 206);
      expect(r.right, greaterThanOrEqualTo(right), reason: '$r');
      expect(r.made - r.right, lessThanOrEqualTo(wrong), reason: '$r');
      expect(r.unclear, lessThanOrEqualTo(unclear), reason: '$r');
      expect(r.missed, lessThanOrEqualTo(missed), reason: '$r');
    });
  }
}
