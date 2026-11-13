/// SEC-LIFE-03: model cevabında tutar-benzeri metin var mı? Saf Dart.
///
/// Amaç filtre değil, işaret: kayda dayanmayan (grounded:false) cevapta tutar
/// görünürse UI "kayıtlarından gelmiyor" uyarısı gösterir. Para birimi, sembol
/// ya da yüzde yoksa yalnız gruplu sayı (4.250) tutar sayılır; düz sayılar
/// (120 dakika, 4250 adım), tarih, saat ve yıl sayılmaz.
///
/// Bilinen sınır: para olmayan gruplu sayı ('1.250 km') tutar sayılır;
/// sözcükle yazılan tutar ('bin lira') kaçar. Para KODLARI yalnız BÜYÜK harf
/// ('Try 5 minutes' tutar değil).
bool containsAmountLikeText(String text) {
  if (text.trim().isEmpty) return false;
  return _currencyNearDigit.hasMatch(text) ||
      _percent.hasMatch(text) ||
      _grouped.hasMatch(_stripDatesAndTimes(text));
}

const _d = r'\p{Nd}';
const _noLetterBefore = r'(?<!\p{L})';
const _noLetterAfter = r'(?!\p{L})';

// Semboller ve dile özgü ekler (harf sınırı gerekmez / ek olarak rakamla biter).
const _symbols = r'[$€£₺¥₹₩]';
const _suffixUnits = r'(?:원|円|元|zł)';
// Büyük harfli kodlar: 'TRY' yalnız büyükse; 'try' tutar değil.
const _codes =
    r'(?:TL|TRY|USD|EUR|GBP|PLN|CHF|CAD|AUD|INR|KRW|JPY|CNY|RUB|SEK)';
// Kök + yaygın Türkçe/İngilizce ekler; 'Europe', 'dolap' eşleşmez.
const _words =
    r'(?:lira(?:ya|dan|da|yı|nın|lık|sı)?|dolar(?:ı|a|dan|da|ın|lık)?|'
    r'euro(?:s|ya|dan|da|yu|nun|luk)?|dollars?)';

final _currencyNearDigit = _union([
  RegExp('$_symbols\\s*$_d', unicode: true),
  RegExp('$_d\\s*$_symbols', unicode: true),
  RegExp('$_d\\s*$_suffixUnits$_noLetterAfter', unicode: true),
  RegExp('$_noLetterBefore$_codes$_noLetterAfter\\s*$_d', unicode: true),
  RegExp('$_d\\s*$_noLetterBefore$_codes$_noLetterAfter', unicode: true),
  RegExp(
    '$_noLetterBefore$_words$_noLetterAfter\\s*$_d',
    unicode: true,
    caseSensitive: false,
  ),
  RegExp(
    '$_d\\s*$_noLetterBefore$_words$_noLetterAfter',
    unicode: true,
    caseSensitive: false,
  ),
]);

// "yüzde 12", "percent 12", "12%", "% 12", "٪١٢", "12 percent".
final _percent = RegExp(
  '$_d\\s*[%٪]|[%٪]\\s*$_d|(?:yüzde|percent)\\s*$_d|$_d\\s*(?:percent|per cent)\\b',
  unicode: true,
  caseSensitive: false,
);

// Gruplu sayı: 4.250, 1,200.00, 3.999,90, 12.500. IP/sürüm (10.0.0.100:
// öncesinde ayraç) ve 0.500 biçimi hariç.
final _grouped = RegExp(
  '(?<![$_d.,])(?!0[.,])$_d{1,3}(?:[.,]$_d{3})+(?:[.,]$_d{1,2})?(?![$_d]|[.,]$_d)',
  unicode: true,
);

String _stripDatesAndTimes(String text) => text
    .replaceAll(RegExp('\\b$_d{1,2}:$_d{2}(?::$_d{2})?\\b', unicode: true), ' ')
    .replaceAll(RegExp('\\b$_d{4}-$_d{1,2}-$_d{1,2}\\b', unicode: true), ' ')
    .replaceAll(
      RegExp('\\b$_d{1,2}[./]$_d{1,2}[./]$_d{2,4}\\b', unicode: true),
      ' ',
    );

/// Tek eşleştirici: herhangi biri eşleşirse true.
_Any _union(List<RegExp> r) => _Any(r);

class _Any {
  _Any(this._r);
  final List<RegExp> _r;
  bool hasMatch(String s) => _r.any((e) => e.hasMatch(s));
}
