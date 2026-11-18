/// Gümüş Erik sayı biçimleri (LIFE-UI-03): yüzde Türkçe (`%62`), para binlik
/// noktalı (`12.430 ₺`), eksi işaretli gider (`−640 ₺`), artı gelir (`+640 ₺`).
library;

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

/// `12430` → `12.430 ₺`; [signed] ile `+`/`−` işareti eklenir.
String lifeMoney(num value, {String symbol = '₺', bool signed = false}) {
  final rounded = value.round();
  final body = lifeGrouped(rounded.abs());
  final sign = rounded < 0 ? '−' : (signed && rounded > 0 ? '+' : '');
  return '$sign$body $symbol';
}
