import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/finance/finance_category.dart';

void main() {
  test('the words the app stored itself, in any letter case', () {
    for (final w in ['general', 'other', 'diğer', 'Diğer', ' OTHER ']) {
      expect(isUntoldFinanceCategory(w), isTrue, reason: w);
    }
    for (final w in ['Food', 'other things', 'Yakıt', '']) {
      expect(isUntoldFinanceCategory(w), isFalse, reason: w);
    }
  });

  test('their sums are one line; the words of a person stay apart', () {
    expect(
      foldUntoldCategories({'diğer': 3, 'general': 4, 'Rent': 5, 'rent': 1}),
      {'other': 7, 'Rent': 5, 'rent': 1},
    );
  });
}
