import 'package:intl/intl.dart';

import 'package:lifeos/domain/migration/legacy_value_converters.dart'
    show currencyMinorUnitExponent;

/// L2-224 — [minor] units of [currency] as the person reads them, or null
/// when the app does not know the currency (then nothing is shown).
String? moneyText(num minor, String currency, String locale) {
  final digits = currencyMinorUnitExponent(currency);
  if (digits == null) return null;
  var scale = 1;
  for (var i = 0; i < digits; i++) {
    scale *= 10;
  }
  return NumberFormat.currency(
    locale: locale,
    name: currency,
    symbol: NumberFormat.simpleCurrency(
      locale: locale,
      name: currency,
    ).currencySymbol,
    decimalDigits: digits,
  ).format(minor / scale);
}

/// A plain number as the person reads it, at most two decimals.
String numberText(num value, String locale) {
  final f = NumberFormat.decimalPattern(locale)..maximumFractionDigits = 2;
  return f.format(value);
}
