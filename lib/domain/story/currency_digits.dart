/// The one place that says how many small units a story's money has. Every
/// part that reads, writes, shows or corrects a story amount asks here, so a
/// plain number means the same amount everywhere.
///
/// The records under protection keep their own table
/// ([currencyMinorUnitExponent], ISO 4217): what is stored with it is read
/// with it. This list starts from that table and differs only where people
/// write no small units although the standard names them.
library;

import 'package:lifeos/domain/migration/legacy_value_converters.dart'
    show currencyMinorUnitExponent;

/// Written in whole units only, though ISO 4217 names two digits.
const _wholeInDailyUse = {'HUF', 'IDR'};

/// Digits after the point of [code]; an unknown or asked currency has two.
int currencyDigits(String code) {
  final c = code.toUpperCase();
  return _wholeInDailyUse.contains(c) ? 0 : currencyMinorUnitExponent(c) ?? 2;
}

/// Minor units in one unit of [code].
int currencyScale(String code) {
  var f = 1;
  for (var i = 0; i < currencyDigits(code); i++) {
    f *= 10;
  }
  return f;
}

/// Above this a minor amount is no longer exact in a double: asked.
const _maxMinor = 1e15;

/// minor = round(amount x 10^digits); null when [amount] has more decimals
/// than the currency has (then the amount is asked).
int? toMinor(double amount, String currency) {
  final m = amount * currencyScale(currency);
  if (!m.isFinite || m <= 0 || m > _maxMinor) return null;
  final r = m.roundToDouble();
  return (m - r).abs() < 1e-6 ? r.toInt() : null;
}

double fromMinor(int minor, String currency) => minor / currencyScale(currency);

/// A saved [amount] in minor units, for sums and comparisons only (a read,
/// never a write, never offered as a correction). An entry screen may have
/// kept a fraction of a currency without small units: it is read to the whole
/// unit, so the total does not vanish. Null as [toMinor] otherwise.
int? savedMinor(double amount, String currency) =>
    currencyDigits(currency) == 0 && amount.isFinite
    ? toMinor(amount.roundToDouble(), currency)
    : toMinor(amount, currency);

/// [minor] units with the digits of [currency] and a point ("1800.00",
/// "1500"), for the summaries a saved record is told apart by.
String plainMoney(num minor, String currency) =>
    (minor / currencyScale(currency)).toStringAsFixed(currencyDigits(currency));
