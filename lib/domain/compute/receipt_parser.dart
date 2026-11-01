/// FK6 — fiş metni → tutar, tarih, satıcı (saf Dart, cihazda).
///
/// Girdi, cihazdaki OCR'ın (iOS Vision, Android paketli ML Kit) satırlarıdır.
/// Çıktı yalnız onay kartına önerilir; bu dosya hiçbir şey yazmaz.
///
/// Dürüstlük kuralları:
/// - Toplam satırı ("TOPLAM", "TOTAL"...) bulunursa tutar oradan alınır ve
///   güvenli sayılır. Bulunamazsa en büyük tutar önerilir ama düşük güvenli
///   işaretlenir (onay kartında varsayılan seçili gelmez).
/// - Ara toplam, KDV, para üstü, nakit satırları toplam sayılmaz.
/// - Tarih belirsizse (03/04 hem 3 Nisan hem 4 Mart olabilir) tahmin
///   edilmez; tarih boş kalır ve çağıran gösterilen günü kullanır.
/// - Gelecek tarih ya da bir yıldan eski tarih kabul edilmez.
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart';

class ReceiptReading {
  const ReceiptReading({
    this.total,
    this.totalConfident = false,
    this.date,
    this.merchant,
    this.currencyMarker,
  });

  final double? total;

  /// Tutar bir toplam satırından geldiyse true.
  final bool totalConfident;

  /// Yerel gün; belirsiz ya da yoksa null.
  final DateTime? date;
  final String? merchant;

  /// Fişte görülen para işareti (ör. "₺", "TL", "\$", "EUR"); yoksa null.
  final String? currencyMarker;

  bool get hasTotal => total != null;
}

const int kReceiptMerchantMax = 40;

/// En az bir harf bloğu: Latin + Türkçe + Latin-1 ekleri.
const String _letters = 'A-Za-zÇĞİÖŞÜçğıöşüÀ-ÿ';

final RegExp _grandTotal = RegExp(
  r'genel\s*toplam|grand\s*total|amount\s*due|total\s*due|balance\s*due|'
  r'gesamtbetrag|total\s*ttc|totale\s*complessivo',
  caseSensitive: false,
);
final RegExp _totalWord = RegExp(
  r'toplam|total|tutar|summe|totale|importe|montant|suma|razem|'
  r'合計|合计|총액|итого',
  caseSensitive: false,
);
final RegExp _notTotal = RegExp(
  r'ara\s*toplam|sub\s*-?\s*total|zwischensumme|kdv|vat|tax|mwst|tva|iva|'
  r'para\s*[üu]st[üu]|change|r[üu]ckgeld|nakit|cash|kart|card|indirim|'
  r'discount|tasarruf|savings|puan|points',
  caseSensitive: false,
);

/// Tutar: binlik ayraçlı ya da ayraçsız, tam iki ondalık. Tarih ve adet
/// sayıları (iki ondalığı olmayan) tutar sayılmaz.
final RegExp _amount = RegExp(
  r'(?<![\d.,])(\d{1,3}(?:[.,]\d{3})+|\d+)[.,](\d{2})(?![\d.,]*\d)',
);

final RegExp _currencyMarker = RegExp(
  '(?<![$_letters])(tl|try|usd|eur)(?![$_letters])|[₺\$€]',
  caseSensitive: false,
);

final RegExp _numericDate = RegExp(
  r'(?<!\d)(\d{1,4})[./-](\d{1,2})[./-](\d{2,4})(?!\d)',
);

final RegExp _merchantNoise = RegExp(
  '(?<![$_letters])(fi[sş]|receipt|tarih|date|saat|time|vkn|vergi|tax|tel|'
  'phone|adres|kasa|cashier|no|ekü|eku|mersis)(?![$_letters])|www[.]|http|[.]com',
  caseSensitive: false,
);

/// Anahtar sözcük eşleşmesi için: Türkçe büyük İ/I küçük harfe güvenle iner
/// ("NAKİT" ~ "nakit"). Tutar ve tarih okumaları özgün satırda yapılır.
String _norm(String line) => line.replaceAll('İ', 'i').toLowerCase();

ReceiptReading parseReceiptText(List<String> lines, {required DateTime today}) {
  final clean = [
    for (final l in lines)
      if (l.trim().isNotEmpty) l.trim(),
  ];
  final (total, confident, totalLine) = _findTotal(clean);
  return ReceiptReading(
    total: total,
    totalConfident: confident,
    date: _findDate(clean, today),
    merchant: _findMerchant(clean),
    currencyMarker: _findCurrency(clean, totalLine),
  );
}

/// Onay kartına giden öğe. `raw` (gider notu) satıcıyı ve fişte görülen
/// para işaretini taşır; işaret, profil para birimiyle uyuşmazsa mevcut
/// onay kuralı satırı seçilemez yapar.
CapturedEntry? receiptCaptureEntry(
  ReceiptReading reading, {
  required String fallbackLabel,
}) {
  final total = reading.total;
  if (total == null || total <= 0) return null;
  final label = reading.merchant ?? fallbackLabel;
  final marker = reading.currencyMarker;
  return CapturedEntry(
    type: CaptureType.expense,
    amount: total,
    unit: 'tl',
    raw: marker == null ? label : '$label $marker',
    confident: reading.totalConfident,
  );
}

(double?, bool, int?) _findTotal(List<String> lines) {
  double? pick(int i) {
    final own = _amounts(lines[i]);
    if (own.isNotEmpty) return own.last;
    // Bazı fişlerde tutar, etiketin altındaki satırdadır.
    if (i + 1 < lines.length && !_totalWord.hasMatch(_norm(lines[i + 1]))) {
      final next = _amounts(lines[i + 1]);
      if (next.isNotEmpty) return next.last;
    }
    return null;
  }

  // Önce "genel toplam" türü; sonra düz "toplam". Fişin altından yukarı
  // bakılır: son toplam satırı ödenen tutardır.
  for (final strong in [true, false]) {
    for (var i = lines.length - 1; i >= 0; i--) {
      final line = _norm(lines[i]);
      final isTotal = strong
          ? _grandTotal.hasMatch(line)
          : _totalWord.hasMatch(line) && !_notTotal.hasMatch(line);
      if (!isTotal) continue;
      final v = pick(i);
      if (v != null && v > 0) return (v, true, i);
    }
  }

  // Toplam satırı yok: en büyük tutar öneri olur, güvenli sayılmaz.
  double? best;
  int? bestLine;
  for (var i = 0; i < lines.length; i++) {
    if (_notTotal.hasMatch(_norm(lines[i])) ||
        _numericDate.hasMatch(lines[i])) {
      continue;
    }
    for (final v in _amounts(lines[i])) {
      if (v > 0 && (best == null || v > best)) {
        best = v;
        bestLine = i;
      }
    }
  }
  return (best, false, bestLine);
}

List<double> _amounts(String line) => [
  for (final m in _amount.allMatches(line))
    ?double.tryParse(
      '${m.group(1)!.replaceAll(RegExp(r'[.,]'), '')}.${m.group(2)}',
    ),
];

DateTime? _findDate(List<String> lines, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  final oldest = DateTime(day.year - 1, day.month, day.day);
  bool ok(DateTime d) => !d.isAfter(day) && !d.isBefore(oldest);

  // Takvim geçerliliği ile aralık ayrı denetlenir: 02.11 bugün için gelecek
  // diye 11 Şubat'a çevrilmez; iki okuma da takvimde geçerliyse belirsizdir.
  DateTime? calendar(int y, int m, int d) {
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    final dt = DateTime(y, m, d);
    if (dt.year != y || dt.month != m || dt.day != d) return null;
    return dt;
  }

  for (final line in lines) {
    for (final m in _numericDate.allMatches(line)) {
      final a = m.group(1)!;
      final b = int.parse(m.group(2)!);
      final c = m.group(3)!;
      DateTime? dt;
      if (a.length == 4) {
        dt = calendar(int.parse(a), b, int.parse(c)); // YYYY-MM-DD
      } else if (a.length <= 2 && c.length != 3) {
        final first = int.parse(a);
        final year = int.parse(c) + (c.length == 2 ? 2000 : 0);
        final dayFirst = calendar(year, b, first);
        final monthFirst = calendar(year, first, b);
        if (dayFirst != null && monthFirst != null && dayFirst != monthFirst) {
          return null; // Belirsiz: tahmin edilmez.
        }
        dt = dayFirst ?? monthFirst;
      }
      if (dt != null) return ok(dt) ? dt : null;
    }
  }
  return null;
}

String? _findMerchant(List<String> lines) {
  final letters = RegExp('[$_letters]');
  for (final line in lines.take(5)) {
    final n = _norm(line);
    if (_merchantNoise.hasMatch(n) || _totalWord.hasMatch(n)) continue;
    if (_numericDate.hasMatch(line) || _amount.hasMatch(line)) continue;
    final letterCount = letters.allMatches(line).length;
    if (letterCount < 3 || letterCount < line.length / 2) continue;
    final name = line
        .replaceAll(_currencyMarker, '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (name.isEmpty) continue;
    return name.length > kReceiptMerchantMax
        ? name.substring(0, kReceiptMerchantMax).trim()
        : name;
  }
  return null;
}

String? _findCurrency(List<String> lines, int? totalLine) {
  String? on(String line) => _currencyMarker.firstMatch(line)?.group(0);
  if (totalLine != null) {
    final own = on(lines[totalLine]);
    if (own != null) return own;
  }
  // Fişte tek tür işaret varsa o; birden fazla tür varsa işaret verilmez
  // ve onay kartı karışık para birimini zaten seçilemez gösterir.
  final seen = <String>{};
  String? first;
  for (final line in lines) {
    for (final m in _currencyMarker.allMatches(line)) {
      final raw = m.group(0)!;
      final code = switch (raw.toLowerCase()) {
        'tl' || 'try' || '₺' => 'TRY',
        'usd' || r'$' => 'USD',
        _ => 'EUR',
      };
      seen.add(code);
      first ??= raw;
    }
  }
  return seen.length == 1 ? first : null;
}
