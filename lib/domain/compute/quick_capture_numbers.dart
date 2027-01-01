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
  r'h|dakika\p{L}*|dk|minutes?|mins?|miles?|mi|%)(?!\p{L})',
  unicode: true,
  caseSensitive: false,
);

final _number = RegExp(r'\d+(?:[.,]\d+)*');
final _stepsBefore = RegExp(
  r'(?<!\p{L})(?:ad[ıi]m\p{L}*|steps?)\s*[:=]?\s*$',
  unicode: true,
  caseSensitive: false,
);
final _stepsAfter = RegExp(
  r'^\s*(?:ad[ıi]m|steps?(?!\p{L}))',
  unicode: true,
  caseSensitive: false,
);

/// Adım sayısı: "adım"ın yanındaki sayı ("5,2 km 7000 adım" → 7000); yanında
/// yoksa başka birimin olmayan ilk sayı. O da yoksa null: uydurulmaz.
/// [text]: [readGroupedNumbers] çıktısı.
double? readStepCount(String text) {
  final free = [
    for (final m in _number.allMatches(text))
      if (!_measureAfter.hasMatch(text.substring(m.end))) m,
  ];
  if (free.isEmpty) return null;
  final m =
      free
          .where((m) => _stepsAfter.hasMatch(text.substring(m.end)))
          .firstOrNull ??
      free
          .where((m) => _stepsBefore.hasMatch(text.substring(0, m.start)))
          .firstOrNull ??
      free.first;
  return double.tryParse(m[0]!.replaceAll(',', '.'));
}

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
      (code != null &&
          !const {'TRY', 'EUR', 'USD', 'GBP', 'BRL'}.contains(code))) {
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
    if (_countAfter.hasMatch(after)) return plain;
    if (_measureAfter.hasMatch(after)) return number;
    if (code == null && _steps.hasMatch(raw)) return plain;
    final dot = _dotLanguages.contains(languageCode);
    final comma = _commaLanguages.contains(languageCode);
    final thousands = sep == '.'
        ? code == 'TRY' || (dot && !(code == 'USD' && languageCode == 'es'))
        : comma || ((code == 'USD' || code == 'GBP') && languageCode == null);
    if (thousands) return plain;
    // "R$ 1.250" without a language is no sum at all, as in the other units
    // with a sign of their own.
    if (code == 'BRL' && languageCode == null) return number;
    unclear = true;
    return number;
  });
  return (text: text, unclear: unclear);
}
