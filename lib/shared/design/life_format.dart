/// Gümüş Erik sayı biçimleri (LIFE-UI-03): gösterim anındaki uygulama dilini
/// izler (`Intl.defaultLocale`, uygulama her karede kurar). Türkçe ve dil
/// yoksa eski biçim: yüzde önde (`%62`), binlik nokta (`12.430 ₺`); diğer
/// dillerde CLDR kuralı (`62%`, `62 %`, `12,430`, `12.430`). Eksi işareti `−`.
library;

import 'package:intl/intl.dart';

/// `62` → `%62` (tr), `62%` (en), `62 %` (de, fr). Yüzde işaretinin yeri ve
/// boşluğu dilin kuralıdır. [fractionDigits] > 0: `13.1` → `%13,1` (tr),
/// `13.1%` (en), `13,1 %` (de). TEK yer: ekranda görünen ya da sesli okunan
/// her yüzde buradan geçer (`test/l10n/percent_sign_guard_test.dart`); bilinmeyen
/// dil kodunun Türkçe biçimi yalnız aşağıdaki son satırdır.
String lifePercent(num value, {String? locale, int fractionDigits = 0}) {
  final lang = _moneyLang(locale);
  if (fractionDigits > 0 && !value.isFinite) return '—';
  final n = value.isFinite ? value : 0;
  final shown = fractionDigits == 0 ? n.round() : n;
  if (lang != 'tr' && lang != 'az') {
    try {
      final out = fractionDigits == 0
          ? NumberFormat.percentPattern(
              locale ?? Intl.defaultLocale,
            ).format(shown.abs() / 100)
          : NumberFormat.decimalPercentPattern(
              locale: locale ?? Intl.defaultLocale,
              decimalDigits: fractionDigits,
            ).format(shown.abs() / 100);
      return shown < 0 ? '−$out' : out;
    } catch (_) {
      // Bilinmeyen dil kodu: Türkçe biçim.
    }
  }
  final text = fractionDigits == 0
      ? '$shown'
      : shown.toStringAsFixed(fractionDigits).replaceAll('.', ',');
  return '%$text';
}

/// Binlik ayırıcı dilin kuralıyla: `12430` → `12.430` (tr, de), `12,430` (en).
String lifeGrouped(int value, {String? locale}) {
  final negative = value < 0;
  final lang = _moneyLang(locale);
  if (lang != 'tr' && lang != 'az') {
    try {
      final out = NumberFormat.decimalPattern(
        locale ?? Intl.defaultLocale,
      ).format(value.abs());
      return negative ? '−$out' : out;
    } catch (_) {
      // Bilinmeyen dil kodu: Türkçe biçim.
    }
  }
  final digits = value.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return negative ? '−$out' : '$out';
}

/// Kesirli sayı (en çok 2 hane) dilin kuralıyla: `1.5` → `1,5` (tr, de),
/// `1.5` (en); `2500` → `2.500` / `2,500`. [twoDigits] ile kesir her zaman
/// iki hane (`1,50`). Sonlu olmayan değer `—`.
String lifeDecimal(num value, {String? locale, bool twoDigits = false}) {
  if (!value.isFinite) return '—';
  final lang = _moneyLang(locale);
  final cents = (value * 100).round();
  if (cents % 100 == 0) return lifeGrouped(cents ~/ 100, locale: locale);
  final negative = cents < 0;
  if (lang != 'tr' && lang != 'az') {
    try {
      final f = NumberFormat.decimalPattern(locale ?? Intl.defaultLocale)
        ..maximumFractionDigits = 2
        ..minimumFractionDigits = twoDigits ? 2 : 0;
      final out = f.format(cents.abs() / 100);
      return negative ? '−$out' : out;
    } catch (_) {
      // Bilinmeyen dil kodu: Türkçe biçim.
    }
  }
  var frac = (cents.abs() % 100).toString().padLeft(2, '0');
  if (!twoDigits) frac = frac.replaceFirst(RegExp(r'0$'), '');
  final out = '${lifeGrouped(cents.abs() ~/ 100, locale: 'tr')},$frac';
  return negative ? '−$out' : out;
}

/// A number a person told or measured, in the language's own signs and with
/// ALL its digits: a lab value of 0.005 is never shown as 0.01.
String lifeExact(num value, {String? locale}) {
  if (!value.isFinite) return '—';
  if ((value * 100).round() / 100 == value) {
    return lifeDecimal(value, locale: locale);
  }
  final text = value.abs().toString();
  final dot = text.indexOf('.');
  if (dot < 0 || text.contains('e')) return value.toString();
  final whole = lifeGrouped(int.parse(text.substring(0, dot)), locale: locale);
  // The language's own decimal sign and digits, taken from its 0.5.
  final half = lifeDecimal(0.5, locale: locale);
  final sign = half.substring(1, half.length - 1);
  final zero = half.codeUnitAt(0);
  final fraction = String.fromCharCodes([
    for (final d in text.substring(dot + 1).codeUnits) zero + d - 0x30,
  ]);
  return '${value < 0 ? '−' : ''}$whole$sign$fraction';
}

/// Dil kodu: [locale] ya da `Intl.defaultLocale` (uygulama kurar); ikisi de
/// yoksa Türkçe biçim (eski davranış).
String _moneyLang(String? locale) {
  final raw = locale ?? Intl.defaultLocale;
  if (raw == null || raw.isEmpty) return 'tr';
  return raw.split(RegExp('[_-]')).first.toLowerCase();
}

/// `12430` → `12.430 ₺` (tr/az: sayı + boşluk + simge); diğer dillerde
/// `NumberFormat.currency` kuralı (`$12,430`, `12.430 €`). [signed] ile `+`/`−`
/// eklenir. [fractionDigits] 0 ya da 2. Bilinmeyen dilde Türkçe biçime döner.
String lifeMoney(
  num value, {
  String symbol = '₺',
  bool signed = false,
  String? locale,
  int fractionDigits = 0,
}) {
  final lang = _moneyLang(locale);
  final negative = fractionDigits == 0 ? value.round() < 0 : value < 0;
  final positive = fractionDigits == 0 ? value.round() > 0 : value > 0;
  final sign = negative ? '−' : (signed && positive ? '+' : '');
  final abs = value.abs();
  if (lang != 'tr' && lang != 'az') {
    try {
      final f = NumberFormat.currency(
        locale: locale ?? Intl.defaultLocale,
        symbol: symbol,
        decimalDigits: fractionDigits,
      );
      return '$sign${f.format(abs)}';
    } catch (_) {
      // Bilinmeyen dil kodu: aşağıdaki Türkçe biçim.
    }
  }
  if (fractionDigits == 0) {
    return '$sign${lifeGrouped(abs.round(), locale: 'tr')} $symbol';
  }
  final cents = (abs * 100).round();
  final frac = (cents % 100).toString().padLeft(2, '0');
  return '$sign${lifeGrouped(cents ~/ 100, locale: 'tr')},$frac $symbol';
}
