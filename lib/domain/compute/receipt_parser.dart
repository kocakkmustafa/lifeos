/// FK6 — fiş metni → tutar, tarih, satıcı (saf Dart, cihazda).
///
/// Girdi, cihazdaki OCR'ın (iOS Vision, Android Tesseract) satırlarıdır.
/// Çıktı yalnız onay kartına önerilir; bu dosya hiçbir şey yazmaz.
///
/// Dürüstlük kuralları:
/// - Toplam satırı ("TOPLAM", "TOTAL"...) bulunursa tutar oradan alınır ve
///   güvenli sayılır. Bulunamazsa en büyük tutar önerilir ama düşük güvenli
///   işaretlenir (onay kartında varsayılan seçili gelmez).
/// - Ödeme satırı (kart, nakit, para üstü) toplamla çelişirse toplam yine
///   önerilir ama güvenli sayılmaz; tutar başka bir sayıyla değiştirilmez.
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

  /// Tutar bir toplam satırından geldi ve ödeme satırı onunla çelişmiyor.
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

/// Kart ya da nakit sözcüğü geçen ama ödenen tutarı taşımayan satırlar:
/// puan, bakiye, indirim, taksit tutarı, iade.
final RegExp _notPayment = RegExp(
  r'puan|point|bakiye|balance|indirim|discount|rabat|tasarruf|saving|reward|'
  r'loyalty|limit|taksit|instal+ment|refund|iade',
  caseSensitive: false,
);

/// Para üstü; karttan verilen nakit de ("cash back") müşteriye geri döner.
final RegExp _changeWord = RegExp(
  r'para\s*[üu]st[üu]|change|cash\s*-?\s*back|r[üu]ckgeld|wechselgeld|'
  '(?<![$_letters])(rendue?|cambio|resto|troco|reszta)(?![$_letters])',
  caseSensitive: false,
);
final RegExp _cashWord = RegExp(
  'nakit|cash(?!ier)|esp[eè]ces|efectivo|contanti|dinheiro|got[óo]wka|'
  '(?<![$_letters])bar(?![$_letters])',
  caseSensitive: false,
);
final RegExp _cardWord = RegExp(
  'kart|card|visa|maestro|amex|debit|credit|kredi|tarjeta|cart[aã]o|'
  '(?<![$_letters])cart[ae](?![$_letters])',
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
      if (v != null && v > 0) return (v, !_paymentDiffers(lines, i, v), i);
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

/// Ödeme satırları [total] ile çelişiyor mu? Ödemeler ilk toplam satırından
/// sonra aranır: ürün adında "kart" geçebilir ve ürünler toplamın üstündedir.
/// Okunan bir ödeme tutarı yoksa çelişki de yoktur.
bool _paymentDiffers(List<String> lines, int totalLine, double total) {
  int cents(double v) => (v * 100).round();
  var start = lines.indexWhere(
    (l) => _totalWord.hasMatch(_norm(l)) && _amounts(l).isNotEmpty,
  );
  if (start < 0 || start > totalLine) start = totalLine;

  final cards = <int>[];
  final cash = <int>[];
  int? change;
  for (var i = start; i < lines.length; i++) {
    final line = _norm(lines[i]);
    if (i == totalLine || _notPayment.hasMatch(line)) continue;
    final isChange = _changeWord.hasMatch(line);
    final isCash = !isChange && _cashWord.hasMatch(line);
    if (!isChange && !isCash && !_cardWord.hasMatch(line)) continue;
    final amount = _paymentAmount(lines, i);
    if (amount == null) continue;
    if (isChange) {
      change = cents(amount);
    } else {
      (isCash ? cash : cards).add(cents(amount));
    }
  }
  if (cards.isEmpty && cash.isEmpty) return false;

  // Aynı ödeme iki kez yazılabilir (kart türü ve slip): her satır tek başına
  // da, hepsinin toplamı da ödenen tutar olabilir.
  Set<int> sums(List<int> v) => {0, ...v, v.fold(0, (a, b) => a + b)};
  final due = cents(total);
  for (final card in sums(cards)) {
    if (card == due) return false;
    for (final paid in sums(cash)) {
      if (change != null) {
        // Nakit ödeme beş kuruşa yuvarlanabilir.
        final slack = paid > 0 ? 2 : 0;
        if ((card + paid - change - due).abs() <= slack) return false;
      } else if (paid > 0 && card < due && card + paid >= due - 2) {
        return false; // Para üstü okunmadı: fazla nakit çelişki değildir.
      }
    }
  }
  return true;
}

/// Ödeme satırının tutarı; satırda yoksa altında tek başına duran tutar.
/// OCR'ın ayraçtan sonra koyduğu boşluk ("2, 896.92") burada kapatılır.
double? _paymentAmount(List<String> lines, int i) {
  String joined(String l) =>
      l.replaceAllMapped(RegExp(r'(\d[.,])\s+(?=\d)'), (m) => m.group(1)!);
  final own = _amounts(joined(lines[i]));
  if (own.isNotEmpty) return own.last;
  if (i + 1 >= lines.length) return null;
  final next = joined(lines[i + 1]);
  final alone = !RegExp(
    '[$_letters]',
  ).hasMatch(next.replaceAll(_currencyMarker, ''));
  final below = _amounts(next);
  return alone && below.length == 1 ? below.single : null;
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
