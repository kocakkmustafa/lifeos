import 'package:intl/intl.dart';

/// Presentation only: the caller supplies the existing profile symbol.
/// This neither assigns a currency to legacy records nor converts amounts.
String formatFinanceAmount(
  num amount, {
  required String locale,
  required String symbol,
}) {
  final format = NumberFormat.decimalPattern(locale)
    ..minimumFractionDigits = 2
    ..maximumFractionDigits = 2;
  return '$symbol${format.format(amount)}';
}

/// The keypad keeps its canonical parser; only its visible separator changes.
String financeDecimalSeparator(String locale) =>
    NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
