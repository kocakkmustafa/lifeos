/// Gümüş Erik sayı biçimleri (LIFE-UI-03): yüzde Türkçe (`%62`), para binlik
/// noktalı (`12.430 ₺`), eksi işaretli gider (`−640 ₺`), artı gelir (`+640 ₺`).
library;

import 'package:intl/intl.dart';

/// `62` → `%62`. Yüzde işareti önde (Türkçe yazım).
String lifePercent(num value) => '%${value.round()}';

/// Binlik ayırıcı nokta: `12430` → `12.430`.
String lifeGrouped(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return negative ? '−$out' : '$out';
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
    return '$sign${lifeGrouped(abs.round())} $symbol';
  }
  final cents = (abs * 100).round();
  final frac = (cents % 100).toString().padLeft(2, '0');
  return '$sign${lifeGrouped(cents ~/ 100)},$frac $symbol';
}
