// LIFE-UI-09a: para biçimi dile duyarlı; TR çıktısı değişmez.
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/shared/design/life_format.dart';

void main() {
  tearDown(() => Intl.defaultLocale = null);

  test('TR çıktısı aynı (varsayılan ve açık locale)', () {
    expect(lifeMoney(12430), '12.430 ₺');
    expect(lifeMoney(12430, locale: 'tr'), '12.430 ₺');
    expect(lifeMoney(-640, signed: true, locale: 'tr_TR'), '−640 ₺');
    expect(lifeMoney(640, signed: true), '+640 ₺');
    expect(formatFinanceMoney(8.99, symbol: '₺'), '8,99 ₺');
    expect(formatFinanceMoney(-640, symbol: '₺'), '−640 ₺');
  });

  test('EN: \$1,234 biçimi', () {
    expect(lifeMoney(1234, symbol: r'$', locale: 'en'), r'$1,234');
    expect(lifeMoney(-1234, symbol: r'$', locale: 'en_US'), r'−$1,234');
    expect(
      lifeMoney(1234, symbol: r'$', signed: true, locale: 'en'),
      r'+$1,234',
    );
    expect(formatFinanceMoney(8.99, symbol: r'$', locale: 'en'), r'$8.99');
  });

  test('Intl.defaultLocale kullanılır', () {
    Intl.defaultLocale = 'en';
    expect(lifeMoney(1234, symbol: r'$'), r'$1,234');
    Intl.defaultLocale = 'tr';
    expect(lifeMoney(1234, symbol: '₺'), '1.234 ₺');
  });

  test('bilinmeyen dil ve simge güvenli', () {
    expect(lifeMoney(1234, symbol: 'XYZ', locale: 'zz'), isNotEmpty);
    expect(lifeMoney(1234, symbol: 'XYZ', locale: 'en'), 'XYZ1,234');
  });
}
