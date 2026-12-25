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

/// One decimal, in the percent form of the app language: `13.1` → `%13,1`
/// (tr), `13.1%` (en), `13,1 %` (de, fr), with the digits and signs of the
/// language. An unknown language code falls back to the Turkish form.
String formatFinancePercent1(double value, {String? locale}) {
  if (!value.isFinite) return '—';
  final lang = (locale ?? Intl.defaultLocale ?? 'tr')
      .split(RegExp('[_-]'))
      .first
      .toLowerCase();
  if (lang != 'tr' && lang != 'az') {
    try {
      return NumberFormat.decimalPercentPattern(
        locale: locale ?? Intl.defaultLocale,
        decimalDigits: 1,
      ).format(value / 100);
    } catch (_) {
      // Unknown language code: the Turkish form below.
    }
  }
  return '%${value.toStringAsFixed(1).replaceAll('.', ',')}';
}

/// The keypad keeps its canonical parser; only its visible separator changes.
String financeDecimalSeparator(String locale) =>
    NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
