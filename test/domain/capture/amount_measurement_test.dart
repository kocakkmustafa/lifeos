// L2-058 — keeps the measured quality of the amounts, on the story card and in
// the quick entry. The set was written by a helper that saw neither the rules
// nor their tests and was measured once on frozen rules (581738061); the result
// was below the goal (102 of 121 and 111 of 128); since then it is a read set.
// More is asked in the quick entry than then, less is offered wrong. See docs/acceptance/capture-base/README.md.
import 'package:flutter_test/flutter_test.dart';

import '../../support/amount_measurement.dart';

void main() {
  final all = loadAmountExamples(
    'test/fixtures/capture/amount_measurement_1.json',
  );
  for (final (name, read, right, wrong, unclear, missed) in [
    ('story card', amountsOnCard, 118, 6, 29, 35),
    ('quick entry', amountsOfQuickEntry, 115, 8, 29, 36),
  ]) {
    test('$name: not worse than measured', () {
      final r = measureAmounts(all, read);
      expect(r.sentences, 220);
      expect(r.said, 188);
      expect(r.right, greaterThanOrEqualTo(right), reason: '$r');
      expect(r.made - r.right, lessThanOrEqualTo(wrong), reason: '$r');
      expect(r.unclear, lessThanOrEqualTo(unclear), reason: '$r');
      expect(r.missed, lessThanOrEqualTo(missed), reason: '$r');
    });
  }
}
