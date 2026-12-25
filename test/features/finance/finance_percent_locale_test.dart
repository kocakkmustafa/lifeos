import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/finance_display.dart';

void main() {
  test('percent with one decimal follows the app language', () {
    expect(formatFinancePercent1(13.1, locale: 'tr'), '%13,1');
    expect(formatFinancePercent1(13.1, locale: 'en'), '13.1%');
    expect(formatFinancePercent1(13.1, locale: 'de'), '13,1 %');
    expect(formatFinancePercent1(13.1, locale: 'fr'), contains('13,1'));
    expect(formatFinancePercent1(13.1, locale: 'ar'), contains('13.1'));
    expect(formatFinancePercent1(13.1, locale: 'xx_NOPE'), '%13,1');
    expect(formatFinancePercent1(double.nan, locale: 'en'), '—');
  });
}
