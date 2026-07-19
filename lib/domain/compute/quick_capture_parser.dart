/// v2 L3 — doğal-dil hızlı kayıt: DETERMİNİSTİK çekirdek parser (saf Dart).
///
/// Mimari karar (FABLE_PLAN_V2 S12): küçük cihaz-içi model serbest üretimde
/// halüsinasyonludur ama YAPILANDIRILMIŞ çıkarım güvenlidir; ve özellik
/// MODELSİZ de herkes için çalışmalıdır. Bu yüzden çekirdek, tamamen
/// deterministik bir kural parser'ıdır (regex + anahtar sözcük, TR+EN):
/// hızlı, offline, %100 test edilebilir. Gemma katmanı (varsa) yalnız
/// serbest-formu bu ŞEMAYA çevirmek için sonradan eklenir ve aynı
/// doğrulamadan geçer.
///
/// Dürüstlük kuralları:
/// - Anlaşılmayan parça UYDURULMAZ → [CaptureType.unknown] olarak işaretlenir
///   ve önizlemede "anlaşılmadı" görünür; asla otomatik yazılmaz.
/// - Belirsiz yorum (ör. "kahve 15") düşük güvenle işaretlenir; önizleme
///   vurgular, kullanıcı düzeltir (zorunlu onay adımı zaten var).
library;

enum CaptureType {
  expense,
  income,
  water,
  sleep,
  caffeine,
  workout,
  steps,
  mood,
  unknown,
}

class CapturedEntry {
  final CaptureType type;

  /// Birincil sayı: TL tutarı / ml / saat / dk / adet / adım / 1-5 mood.
  final double? amount;

  /// Normalize birim etiketi ('tl', 'ml', 'saat', 'dk', 'adet', 'adım').
  final String? unit;

  /// Kaynak metin parçası (önizleme + düzeltme için).
  final String raw;

  /// Kural belirsizse false — önizlemede vurgulanır, otomatik güven verilmez.
  final bool confident;

  const CapturedEntry({
    required this.type,
    required this.raw,
    this.amount,
    this.unit,
    this.confident = true,
  });
}

/// Tek satırlık serbest girdiyi parçalara ayırır ve her parçayı sınıflar.
/// Parça ayırıcıları: virgül (ondalık "7,5" HARİÇ — rakamlar arasındaki
/// virgül bölmez), orta nokta, noktalı virgül, satır sonu, " ve ".
List<CapturedEntry> parseQuickCapture(String input) {
  final segments = input
      .split(RegExp(r'[;·\n]|,(?!\d)| ve '))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  return [for (final s in segments) _parseSegment(s)];
}

// ── Sözlükler (TR+EN) ────────────────────────────────────────────────────
// NOT: Dart RegExp'te `\b`/`\w` ASCII'dir — Türkçe harflerde (ç,ğ,ş…) kelime
// sınırı YANLIŞ çalışır ("çay", "maaş" kaçar). Bu yüzden sınırlar, Türkçe
// harf sınıfıyla elle kurulur (T13 korpusunun yakaladığı gerçek hata).
const String _ltr = r'a-zA-ZçğıiİöşüÇĞIÖŞÜ';
RegExp _kw(String alts) => RegExp('(?<![$_ltr])(?:$alts)(?![$_ltr])', caseSensitive: false);

final _currency = RegExp('(?<![$_ltr])(tl|lira|try|usd|eur)(?![$_ltr])|[₺\$€]',
    caseSensitive: false);
final _incomeWords = _kw(r'gelir|maaş|maas|income|salary|kazandım|kazandim');
final _sleepWords = RegExp('(?<![$_ltr])(uyu[$_ltr]*|uyku|sleep|slept)',
    caseSensitive: false);
final _waterWords = _kw(r'su|water');
final _caffeineWords = _kw(r'kahve|coffee|kafein|caffeine|espresso|çay|cay|tea');
final _workoutWords = RegExp(
    '(?<![$_ltr])(koş[$_ltr]*|kos[$_ltr]*|run|ran|yürü[$_ltr]*|yuru[$_ltr]*|walk[$_ltr]*|antrenman|workout|spor|egzersiz|exercise|gym)(?![$_ltr])',
    caseSensitive: false);
final _stepsWords = _kw(r'adım|adim|steps?');
final _moodWords = _kw(r'mood|ruh hali|moral');
final _hourUnits = _kw(r'saat|sa|hours?|hrs?|h');
final _minuteUnits = _kw(r'dakika|dk|minutes?|mins?|m');
// Bitişik birimler ("1.5l", "500ml"): rakamdan sonra da eşleşir.
final _mlUnits = RegExp('(?<![$_ltr])(ml|mililitre)(?![$_ltr])|(?<=\\d)\\s*ml(?![$_ltr])',
    caseSensitive: false);
final _literUnits = RegExp(
    '(?<![$_ltr])(litre|liters?|lt)(?![$_ltr])|(?<=\\d)\\s*(l|lt)(?![$_ltr])',
    caseSensitive: false);
final _glassUnits = _kw(r'bardak|glass(es)?');

/// İlk sayıyı yakalar (TR ondalık virgülü desteklenir: "1,5" → 1.5).
double? _firstNumber(String s) {
  final m = RegExp(r'(\d+(?:[.,]\d+)?)').firstMatch(s);
  if (m == null) return null;
  return double.tryParse(m.group(1)!.replaceAll(',', '.'));
}

CapturedEntry _parseSegment(String raw) {
  final n = _firstNumber(raw);
  final hasCurrency = _currency.hasMatch(raw);

  // 1) Uyku — "8 saat uyudum" / "slept 7.5h" / "uyku 8".
  if (_sleepWords.hasMatch(raw)) {
    final hours = n;
    if (hours != null && hours > 0 && hours <= 24) {
      return CapturedEntry(
          type: CaptureType.sleep, amount: hours, unit: 'saat', raw: raw);
    }
    return CapturedEntry(type: CaptureType.unknown, raw: raw);
  }

  // 2) Adım — "8000 adım" / "steps 12000".
  if (_stepsWords.hasMatch(raw) && n != null && n >= 1) {
    return CapturedEntry(
        type: CaptureType.steps, amount: n, unit: 'adım', raw: raw);
  }

  // 3) Mood — "mood 4" / "ruh hali 3" (yalnız 1-5).
  if (_moodWords.hasMatch(raw) && n != null && n >= 1 && n <= 5) {
    return CapturedEntry(type: CaptureType.mood, amount: n, raw: raw);
  }

  // 4) Su — "su 500" (ml varsayılır) / "2 litre su" / "3 bardak su".
  if (_waterWords.hasMatch(raw) && !hasCurrency) {
    if (n == null) {
      // "su" tek başına → 1 bardak varsayımı YOK; belirsiz bırak.
      return CapturedEntry(type: CaptureType.unknown, raw: raw);
    }
    double ml;
    if (_literUnits.hasMatch(raw) && !_mlUnits.hasMatch(raw)) {
      ml = n * 1000;
    } else if (_glassUnits.hasMatch(raw)) {
      ml = n * 250; // 1 bardak ≈ 250 ml (belgeli varsayım)
    } else if (_mlUnits.hasMatch(raw)) {
      ml = n;
    } else {
      // Çıplak sayı: ≤10 → bardak sayısıdır ("2 su"), >10 → ml ("su 500").
      ml = n <= 10 ? n * 250 : n;
    }
    return CapturedEntry(
        type: CaptureType.water, amount: ml, unit: 'ml', raw: raw);
  }

  // 5) Egzersiz — "30dk koşu" / "run 45 min" (süre dakika).
  if (_workoutWords.hasMatch(raw) && !hasCurrency) {
    double? minutes;
    if (n != null) {
      if (_hourUnits.hasMatch(raw) && !_minuteUnits.hasMatch(raw)) {
        minutes = n * 60;
      } else {
        minutes = n; // birim yoksa dk varsay (yaygın kullanım)
      }
    }
    if (minutes != null && minutes > 0 && minutes <= 24 * 60) {
      return CapturedEntry(
          type: CaptureType.workout, amount: minutes, unit: 'dk', raw: raw);
    }
    return CapturedEntry(type: CaptureType.unknown, raw: raw);
  }

  // 6) Kafein / harcama ayrımı — "kahve 45" Türkçede çoğunlukla 45 TL demek.
  if (_caffeineWords.hasMatch(raw)) {
    if (hasCurrency) {
      return CapturedEntry(
          type: CaptureType.expense, amount: n, unit: 'tl', raw: raw);
    }
    if (n == null || n <= 0) {
      // "kahve" tek başına → 1 fincan.
      return CapturedEntry(
          type: CaptureType.caffeine, amount: 1, unit: 'adet', raw: raw);
    }
    if (n <= 10) {
      return CapturedEntry(
          type: CaptureType.caffeine, amount: n, unit: 'adet', raw: raw);
    }
    if (n >= 20) {
      // Birimsiz büyük sayı: fiyat okuması (düşük güven — önizleme vurgular).
      return CapturedEntry(
          type: CaptureType.expense,
          amount: n,
          unit: 'tl',
          raw: raw,
          confident: false);
    }
    // 10-20 arası gerçekten belirsiz.
    return CapturedEntry(
        type: CaptureType.unknown, amount: n, raw: raw, confident: false);
  }

  // 7) Gelir — "maaş 85000" / "income 500".
  if (_incomeWords.hasMatch(raw) && n != null && n > 0) {
    return CapturedEntry(
        type: CaptureType.income, amount: n, unit: 'tl', raw: raw);
  }

  // 8) Harcama — para birimi işaretli her şey ("market 850 tl").
  if (hasCurrency && n != null && n > 0) {
    return CapturedEntry(
        type: CaptureType.expense, amount: n, unit: 'tl', raw: raw);
  }

  return CapturedEntry(type: CaptureType.unknown, raw: raw);
}
