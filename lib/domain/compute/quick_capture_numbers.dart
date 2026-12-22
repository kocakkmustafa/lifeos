/// Hızlı kayıtta binlik ayraçlı sayılar ("1.500 TL", "2.000 adım").
///
/// Ayraçtan sonra tam üç hane binlik de olabilir, üç haneli ondalık da. Para
/// birimi, birim ya da dil birini açıkça gösteriyorsa o okunur; göstermiyorsa
/// sayı UYDURULMAZ, sorulur.
library;

final _grouped = RegExp(
  r'(?<![\d.,])(\d{1,3})([.,])\d{3}(?:\2\d{3})*(?:(?!\2)[.,]\d{1,2})?(?!\d|[.,]\d)',
);
final _single = RegExp(r'^\d{1,3}[.,]\d{3}$');
// Tam sayı sayılan birimler: 1.500 ml binliktir, bir buçuk mililitre değil.
const _countUnit = r'(?:ad[ıi]m|steps?|ml|mililitre|kcal|kalori)';
final _countAfter = RegExp(
  '^\\s*$_countUnit(?!\\p{L})',
  unicode: true,
  caseSensitive: false,
);
final _steps = RegExp(
  r'(?<!\p{L})(?:ad[ıi]m|steps?)(?!\p{L})',
  unicode: true,
  caseSensitive: false,
);
// Üç haneli ondalığın olağan olduğu birimler: sayı olduğu gibi kalır.
final _measureAfter = RegExp(
  r'^\s*(?:kg|kilo\p{L}*|km|lt?|lit(?:re|er)s?|gr?|gram|m|saat|sa|hours?|hrs?|'
  r'h|dakika|dk|minutes?|mins?|%)(?!\p{L})',
  unicode: true,
  caseSensitive: false,
);

/// Binliği nokta / virgülle yazan diller.
const _dotLanguages = {'tr', 'de', 'es', 'it', 'id', 'pt'};
const _commaLanguages = {'en', 'ja', 'ko', 'zh', 'hi'};

/// [raw] içindeki binlik ayraçlı sayıları düz yazar ("1.250,50" → "1250.50").
/// [currencies]: metindeki açık para birimi kodları. İki okuma da olasıysa
/// metin değişmez ve `unclear` true döner: miktar kullanıcıya sorulur.
({String text, bool unclear}) readGroupedNumbers(
  String raw, {
  Set<String> currencies = const {},
  String? languageCode,
}) {
  final code = currencies.length == 1 ? currencies.single : null;
  if (currencies.length > 1 ||
      (code != null && !const {'TRY', 'EUR', 'USD'}.contains(code))) {
    return (text: raw, unclear: false);
  }
  var unclear = false;
  final text = raw.replaceAllMapped(_grouped, (m) {
    final number = m[0]!;
    final sep = m[2]!;
    final plain = number
        .replaceAll(sep, '')
        .replaceAll(sep == '.' ? ',' : '.', '.');
    if (m[1]!.startsWith('0')) return number; // 0.750
    if (!_single.hasMatch(number)) return plain;
    final after = raw.substring((m as RegExpMatch).end);
    if (_countAfter.hasMatch(after) || (code == null && _steps.hasMatch(raw))) {
      return plain;
    }
    if (_measureAfter.hasMatch(after)) return number;
    final dot = _dotLanguages.contains(languageCode);
    final comma = _commaLanguages.contains(languageCode);
    final thousands = sep == '.'
        ? code == 'TRY' || (dot && !(code == 'USD' && languageCode == 'es'))
        : comma || (code == 'USD' && languageCode == null);
    if (thousands) return plain;
    unclear = true;
    return number;
  });
  return (text: text, unclear: unclear);
}
