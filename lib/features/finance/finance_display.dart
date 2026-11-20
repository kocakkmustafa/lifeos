import 'package:intl/intl.dart';
import 'package:lifeos/shared/design/life_format.dart';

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

/// Gümüş Erik para biçimi (`12.430 ₺`, `−640 ₺`, `+38.500 ₺`). Tam sayılarda
/// [lifeMoney]; kuruşlu tutarda iki ondalık (`8,99 ₺`) korunur: görünen sayı
/// kayıtlı tutarı sessizce yuvarlamaz.
String formatFinanceMoney(
  num amount, {
  required String symbol,
  bool signed = false,
  String? locale,
}) {
  if (!amount.isFinite) return '—';
  final cents = (amount.abs() * 100).round();
  return lifeMoney(
    amount,
    symbol: symbol,
    signed: signed,
    locale: locale,
    fractionDigits: cents % 100 == 0 ? 0 : 2,
  );
}

/// `13.1` → `%13,1` (tek ondalık, virgül).
String formatFinancePercent1(double value) =>
    '%${value.toStringAsFixed(1).replaceAll('.', ',')}';

/// The keypad keeps its canonical parser; only its visible separator changes.
String financeDecimalSeparator(String locale) =>
    NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
