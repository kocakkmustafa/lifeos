/// LifeOS v2 "beyin" — birim normalleştirici (Z-rapor extraction sonrası).
///
/// SAF Dart: yalnız `dart:core` (gerekirse `dart:math`) kullanır, hiçbir
/// Flutter/data/Drift importu YOK. Amaç: Türkçe serbest-metin miktar
/// ifadelerini ("2 bardak su", "yarım saat", "10 bin adım") kanonik bir
/// birime ([NormalizedQuantity]) deterministik biçimde çevirmek.
///
/// Çözüm tamamen tablo-tabanlıdır (büyük/küçük harf + boşluk normalize edilir);
/// belirsiz/çözülemeyen girdilerde `null` döner ki çağıran taraf AI çıkarımına
/// veya kullanıcı teyidine düşebilsin.
library;

/// Kanonik miktar: sayısal değer + kanonik birim anahtarı.
///
/// Kanonik birimler: `"L"` (sıvı), `"min"` (süre), `"steps"` (adım),
/// `"set"`, `"rep"`, `"kcal"`, `"kg"`.
class NormalizedQuantity {
  /// Kanonik birimdeki sayısal değer (ör. 0.5 L, 30 min, 10000 steps).
  final double value;

  /// Kanonik birim anahtarı (ör. "L", "min", "steps").
  final String unit;

  const NormalizedQuantity(this.value, this.unit);

  @override
  bool operator ==(Object other) =>
      other is NormalizedQuantity && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);

  @override
  String toString() => 'NormalizedQuantity($value, $unit)';
}

/// Serbest-metin Türkçe miktarı kanonik birime çevirir.
///
/// Çözülemezse (tanınmayan birim, sayı bulunamadı, boş girdi) `null` döner.
///
/// Strateji:
/// 1. Küçük harfe çevir + boşluk normalize et.
/// 2. Önce bütünsel özel kalıpları dene ("yarım litre", "yarım saat",
///    "çeyrek saat", "10 bin adım", "on bin", "bin").
/// 3. Sonra birim anahtar kelimesini bul, ardından önündeki sayıyı çöz
///    (rakam VEYA sayı-kelimesi). Sayı yoksa adım/varsayım kuralları uygula.
NormalizedQuantity? normalizeQuantity(String raw) {
  // 1) Normalizasyon: küçük harf (Türkçe), tek boşluk, trim.
  final text = _normalizeText(raw);
  if (text.isEmpty) return null;

  // 2) Bütünsel özel kalıplar (sayı + birim birlikte gömülü).
  final special = _matchSpecialPhrases(text);
  if (special != null) return special;

  // 3) Birim ailesini bul, sayıyı çöz, kanonik değere çarp.
  for (final family in _unitFamilies) {
    for (final kw in family.keywords) {
      if (!_containsWord(text, kw)) continue;

      // Birim kelimesini metinden çıkar; kalan kısımda sayıyı ara.
      final remainder = _removeWord(text, kw);
      final number = _parseNumber(remainder);

      if (number != null) {
        return NormalizedQuantity(number * family.factor, family.unit);
      }
      // Sayı yoksa ama birim varsa: birim-bazlı varsayılan miktar.
      if (family.defaultCount != null) {
        return NormalizedQuantity(
          family.defaultCount! * family.factor,
          family.unit,
        );
      }
    }
  }

  return null;
}

// ---------------------------------------------------------------------------
// Metin normalizasyonu
// ---------------------------------------------------------------------------

/// Türkçe-duyarlı küçük harf + boşluk sadeleştirme + trim.
///
/// Dart'ın varsayılan `toLowerCase()` 'I' harfini Türkçe kurallarına göre
/// dönüştürmez; bu yüzden 'İ'→'i', 'I'→'ı' eşlemesini elle yaparız.
String _normalizeText(String raw) {
  final lowered = raw
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase();
  // Tüm boşluk dizilerini tek boşluğa indir, baş/son boşlukları at.
  return lowered.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Verilen kelimenin metinde *tam sözcük* olarak geçip geçmediği.
///
/// Türkçe harfleri de sözcük karakteri sayan, basit sınır kontrolü.
bool _containsWord(String text, String word) {
  return _wordRegExp(word).hasMatch(text);
}

/// Metindeki kelimenin *ilk* tam-sözcük eşleşmesini boşlukla değiştirir.
String _removeWord(String text, String word) {
  return text
      .replaceFirst(_wordRegExp(word), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// Türkçe harf sınıfı (sözcük karakterleri).
const String _wordChars = r'a-zçğıöşü0-9';

/// Verilen kelime için tam-sözcük (kelime sınırlı) regex'i üretir.
RegExp _wordRegExp(String word) {
  final escaped = RegExp.escape(word);
  return RegExp('(?<![$_wordChars])$escaped(?![$_wordChars])');
}

// ---------------------------------------------------------------------------
// Sayı çözümleme
// ---------------------------------------------------------------------------

/// Türkçe sayı-kelimesi → değer eşlemesi (0..10 + ölçek kelimeleri hariç).
const Map<String, double> _numberWords = {
  'yarım': 0.5,
  'çeyrek': 0.25,
  'sıfır': 0,
  'bir': 1,
  'iki': 2,
  'üç': 3,
  'dört': 4,
  'beş': 5,
  'altı': 6,
  'yedi': 7,
  'sekiz': 8,
  'dokuz': 9,
  'on': 10,
};

/// Metinden ilk sayısal değeri çözer: rakam (virgül/nokta ondalık) VEYA
/// sayı-kelimesi. Bulamazsa `null`.
double? _parseNumber(String text) {
  if (text.isEmpty) return null;

  // 3a) "X bin" / "X bın" ölçek kalıbı (ör. "10 bin", "on bin", "bin").
  final scaled = _parseThousands(text);
  if (scaled != null) return scaled;

  // 3b) Düz rakam (virgül VEYA nokta ondalık ayırıcı).
  final digit = _parseDigits(text);
  if (digit != null) return digit;

  // 3c) Tek sayı-kelimesi.
  for (final entry in _numberWords.entries) {
    if (_containsWord(text, entry.key)) return entry.value;
  }

  return null;
}

/// Metindeki ilk rakam dizisini double'a çevirir (virgül→nokta).
double? _parseDigits(String text) {
  final m = RegExp(r'\d+(?:[.,]\d+)?').firstMatch(text);
  if (m == null) return null;
  final normalized = m.group(0)!.replaceAll(',', '.');
  return double.tryParse(normalized);
}

/// "bin" ölçek kalıplarını çözer: "bin"=1000, "10 bin"=10000,
/// "on bin"=10000, "2 bin"=2000. Kalıp yoksa `null`.
double? _parseThousands(String text) {
  if (!_containsWord(text, 'bin')) return null;

  // "bin"den önceki kısmı çarpan olarak yorumla.
  final beforeBin = _removeWord(text, 'bin');

  if (beforeBin.isEmpty) return 1000; // sadece "bin".

  final multiplierDigit = _parseDigits(beforeBin);
  if (multiplierDigit != null) return multiplierDigit * 1000;

  for (final entry in _numberWords.entries) {
    if (_containsWord(beforeBin, entry.key)) return entry.value * 1000;
  }

  // "bin" var ama çarpan çözülemedi → yalın bin kabul et.
  return 1000;
}

// ---------------------------------------------------------------------------
// Bütünsel özel kalıplar
// ---------------------------------------------------------------------------

/// Sayı + birimi tek parça gömen sabit ifadeleri eşler.
///
/// Bunlar genel "sayı × birim" mantığından ÖNCE denenir; çünkü "yarım litre"
/// gibi ifadelerde "yarım" çarpanı ham litre değerine değil, doğrudan kanonik
/// değere karşılık gelir.
NormalizedQuantity? _matchSpecialPhrases(String text) {
  // --- Sıvı ---
  if (_containsWord(text, 'litre') || _containsWord(text, 'lt')) {
    if (_containsWord(text, 'yarım')) return const NormalizedQuantity(0.5, 'L');
    if (_containsWord(text, 'çeyrek')) {
      return const NormalizedQuantity(0.25, 'L');
    }
  }

  // --- Süre ---
  if (_containsWord(text, 'saat') || _containsWord(text, 'sa')) {
    if (_containsWord(text, 'yarım')) {
      return const NormalizedQuantity(30, 'min'); // yarım saat = 30 dk.
    }
    if (_containsWord(text, 'çeyrek')) {
      return const NormalizedQuantity(15, 'min'); // çeyrek saat = 15 dk.
    }
  }

  return null;
}

// ---------------------------------------------------------------------------
// Birim aileleri (tablo-tabanlı)
// ---------------------------------------------------------------------------

/// Bir kanonik birim ailesinin tanımı: anahtar kelimeler + ham→kanonik çarpan.
class _UnitFamily {
  /// Bu aileyi tetikleyen tam-sözcük anahtar kelimeler.
  final List<String> keywords;

  /// Kanonik birim anahtarı.
  final String unit;

  /// Ham birim başına kanonik değer (ör. ml→L için 0.001).
  final double factor;

  /// Sayı belirtilmezse varsayılacak adet (ör. "bardak"=1 → 0.25 L).
  /// `null` ise sayısız girdi çözülmez.
  final double? defaultCount;

  const _UnitFamily(
    this.keywords,
    this.unit,
    this.factor, {
    this.defaultCount,
  });
}

/// Anahtar kelime → kanonik birim tablosu.
///
/// SIRA ÖNEMLİ: daha spesifik / öncelikli birimler önce gelmeli ki "ml" ve
/// "litre" gibi ifadeler doğru aileyle eşleşsin. Liste tek geçişte taranır;
/// ilk eşleşen aile kazanır.
const List<_UnitFamily> _unitFamilies = [
  // --- Sıvı → "L" ---
  // ml önce: "mililitre" / "ml" → litrenin binde biri.
  _UnitFamily(['mililitre', 'ml'], 'L', 0.001),
  _UnitFamily(['litre', 'lt', 'l'], 'L', 1.0),
  // bardak: varsayılan 1 bardak = 0.25 L.
  _UnitFamily(['bardak'], 'L', 0.25, defaultCount: 1),
  // şişe: varsayılan 1 şişe = 0.5 L.
  _UnitFamily(['şişe'], 'L', 0.5, defaultCount: 1),

  // --- Süre → "min" ---
  _UnitFamily(['dakika', 'dk', 'dak'], 'min', 1.0),
  _UnitFamily(['saat', 'sa'], 'min', 60.0),

  // --- Adım → "steps" ---
  _UnitFamily(['adım'], 'steps', 1.0),

  // --- Egzersiz / diğer ölçümler ---
  _UnitFamily(['set'], 'set', 1.0),
  _UnitFamily(['tekrar', 'rep'], 'rep', 1.0),
  _UnitFamily(['kalori', 'kcal'], 'kcal', 1.0),
  _UnitFamily(['kilo', 'kg'], 'kg', 1.0),
];
