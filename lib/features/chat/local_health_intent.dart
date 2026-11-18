// LIFE-UI-08b — AI kapalıyken sohbetten TAHLİL DEĞERİ, cihazda kural tabanlı.
// Saf Dart; ağ yok, AI yok, yazma yok.
//
// Kurallar: değer/birim UYDURULMAZ (belirsizse sorulur); birim yoksa yalnız
// biyobelirtecin TEK kanonik birimi kartta açıkça gösterilir; sayıdan hemen
// sonra gelen birim kanonik olandan farklıysa dönüştürülmez, sorulur;
// biyobelirteç tanınmıyorsa, ilaç/takviye fiili varsa ya da tahlil başkasına
// aitse aday üretilmez. Tıbbi yorum/aralık değerlendirmesi yoktur.

String foldTr(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    b.write(switch (c) {
      'İ' || 'I' || 'ı' => 'i',
      'Ş' || 'ş' => 's',
      'Ğ' || 'ğ' => 'g',
      'Ü' || 'ü' => 'u',
      'Ö' || 'ö' => 'o',
      'Ç' || 'ç' => 'c',
      'µ' || 'μ' => 'u',
      _ => c.toLowerCase(),
    });
  }
  return b.toString();
}

/// Belirsiz ifade ipuçları: olumsuzlama, geçmiş/gelecek. Aday yine de çıkar
/// ama kart "ifade belirsiz" uyarısı taşır; onay şart.
final _hedge = RegExp(
  r"degil|yok\b|olmadi|\bnot\b|n't|\bno\b|\bnever\b|"
  r'yarin|gelecek|yapacagim|olacak|\bwill\b|\bgoing to\b|'
  r'tomorrow|dun\b|gecen|yesterday|\blast\b|\bwas\b|\bwere\b|\bhad\b|'
  r'\bif\b|\bmaybe\b|belki|\?',
);

bool looksHedged(String raw) => _hedge.hasMatch(foldTr(raw));

class LabCandidate {
  const LabCandidate({
    required this.markerId,
    required this.markerName,
    required this.value,
    required this.unit,
    required this.unitFromText,
    required this.raw,
    required this.hedged,
  });
  final String markerId;
  final String markerName;
  final double value;

  /// Kanonik birim (ekranın okuduğu birim). Metinde yazılan birim buna eşitti
  /// ya da hiç yazılmadı ([unitFromText] false → kartta açıkça "varsayılan
  /// birim" diye gösterilir).
  final String unit;
  final bool unitFromText;
  final String raw;
  final bool hedged;
}

enum LabAskReason { noValue, ambiguousNumber, unitMismatch }

class LabAsk {
  const LabAsk(this.markerName, this.reason, {this.canonicalUnit = ''});
  final String markerName;
  final LabAskReason reason;
  final String canonicalUnit;
}

class LocalHealthParse {
  const LocalHealthParse({
    this.labs = const [],
    this.labAsks = const [],
    this.rest = '',
  });
  final List<LabCandidate> labs;
  final List<LabAsk> labAsks;

  /// Tahlil parçaları çıkarıldıktan sonra kalan metin ("hemoglobin 13,5 ve
  /// market 200 TL" → "market 200 TL"). Sayfa bunu 08a yerel ayrıştırıcısına
  /// verir; hiçbir parça sessizce kaybolmaz.
  final String rest;
  bool get recognized => labs.isNotEmpty || labAsks.isNotEmpty;
}

/// Biyobelirteç kataloğunun parser için gereken dar görünümü (saf Dart;
/// kataloğun Flutter bağımlılığını parser'a sokmaz).
class LabMarkerInfo {
  const LabMarkerInfo(this.id, this.name, this.unit);
  final String id;
  final String name;
  final String unit;
}

// Takma adlar (foldTr biçiminde). Uzun olan önce eşleşir.
const _aliases = <String, List<String>>{
  'hgb': ['hemoglobin', 'hgb', 'hb'],
  'hct': ['hematokrit', 'hematocrit', 'hct'],
  'wbc': ['lokosit', 'wbc'],
  'plt': ['trombosit', 'platelets', 'platelet', 'plt'],
  'mcv': ['mcv'],
  'glucose': ['aclik glikozu', 'aclik sekeri', 'glukoz', 'glucose'],
  'hba1c': ['hba1c', 'a1c'],
  'insulin': ['insulin'],
  'total_chol': [
    'toplam kolesterol',
    'total cholesterol',
    'kolesterol',
    'cholesterol',
  ],
  'ldl': ['ldl kolesterol', 'ldl cholesterol', 'ldl'],
  'hdl': ['hdl kolesterol', 'hdl cholesterol', 'hdl'],
  'trig': ['trigliserid', 'triglycerides', 'triglyceride'],
  'alt': ['alt'],
  'ast': ['ast'],
  'ggt': ['ggt'],
  'creatinine': ['kreatinin', 'creatinine'],
  'uric': ['urik asit', 'uric acid'],
  'tsh': ['tsh'],
  'ft4': ['serbest t4', 'free t4', 'ft4'],
  'ft3': ['serbest t3', 'free t3', 'ft3'],
  'vitamin_d': ['d vitamini', 'vitamin d', 'vit d'],
  'vitamin_b12': ['b12 vitamini', 'vitamin b12', 'b12'],
  'folate': ['folat', 'folate'],
  'ferritin': ['ferritin'],
  'iron': ['demir', 'serum iron'],
  'crp': ['crp'],
};

const _num = r'(\d+(?:[.,]\d+)?)';

// Sayıdan HEMEN sonra gelen birim adayı (foldTr sonrası metinde). Eğik çizgili
// ya da bilinen birim kökü ise "birim" sayılır ("ve", "oldu" gibi sözcükler
// sayılmaz). Kanonik birimden farklıysa SORULUR, çevrilmez.
final _unitTail = RegExp(r'^\s?(%|[a-z]+(?:\s?/\s?[a-z0-9]+)?)');
final _unitWord = RegExp(
  r'^(?:%|[mnpkdu]?(?:g|l|mol|eq|iu)|iu|ui|u|mcg|fl|mm|dl|ml|ug|'
  r'[a-z0-9]+/[a-z0-9]+)$',
);

/// Sayı değil sayaç: "3 ayda bir", "2 kez", "5 dakika".
final _counterTail = RegExp(
  r'^\s?(?:ayda|gunde|haftada|yilda|kez|defa|kere|times|per\b|daily|weekly|'
  r'monthly|months?|days?|weeks?|years?|hours?|minutes?|saat|dakika|dk\b|'
  r'gun\b|hafta|ay\b|yil\b)',
);

/// "40-50", "12.11.2025", "2025-11-18", "120/80": tek değer değil.
final _seqTail = RegExp(r'^[.\-/]\d');

/// Başkasının tahlili: aday ÜRETİLMEZ (kullanıcının kaydı değil).
final _other = RegExp(
  r'\b(?:anne\w*|baba\w*|esim\w*|es\b|kardes\w*|cocuk\w*|cocug\w*|'
  r'arkadas\w*)|'
  r'\bmy (?:mother|father|mom|dad|wife|husband|son|daughter|friend|sister|'
  r'brother|kid|child)\b|\b(?:his|her|their) ',
);

/// İlaç/takviye fiili ya da nesnesi: tahlil DEĞİL ("D vitamini aldım").
final _medVerb = RegExp(
  r'aldim|ictim|kullandim|kullaniyorum|\btook\b|\btaken\b|\btake\b|'
  r'\btaking\b|\btakes\b|\bhap\w*|\bilac\w*|\bpills?\b|\btablets?\b|'
  r'medicat|medicine|supplement|takviye',
);

String _unitKey(String u) => foldTr(u).replaceAll(' ', '');

class _Hit {
  _Hit(this.start, this.end, this.markerId);
  final int start;
  final int end;
  final String markerId;
}

List<_Hit> _findMarkers(String f) {
  final all = <(String, String)>[
    for (final e in _aliases.entries)
      for (final a in e.value) (a, e.key),
  ]..sort((a, b) => b.$1.length.compareTo(a.$1.length));
  final hits = <_Hit>[];
  for (final (alias, id) in all) {
    final re = RegExp('(?<![a-z0-9])${RegExp.escape(alias)}(?![a-z0-9])');
    for (final m in re.allMatches(f)) {
      if (hits.any((h) => m.start < h.end && m.end > h.start)) continue;
      hits.add(_Hit(m.start, m.end, id));
    }
  }
  hits.sort((a, b) => a.start.compareTo(b.start));
  return hits;
}

LocalHealthParse parseLocalHealth(
  String text, {
  required Map<String, LabMarkerInfo> markers,
}) {
  final f = foldTr(text);
  // İlaç fiili ya da başkasının tahlili: aday/soru üretilmez; metin eskisi
  // gibi (08a yolu → bekleyen not) ilerler.
  if (_medVerb.hasMatch(f) || _other.hasMatch(f)) {
    return const LocalHealthParse();
  }
  final hedged = looksHedged(text);
  final labs = <LabCandidate>[];
  final asks = <LabAsk>[];
  final spans = <(int, int)>[];

  final hits = _findMarkers(f);
  for (var i = 0; i < hits.length; i++) {
    final h = hits[i];
    final info = markers[h.markerId];
    if (info == null) continue; // katalogda yok → aday yok
    final limit = i + 1 < hits.length ? hits[i + 1].start : f.length;
    final seg = f.substring(h.end, limit);
    final matched = f.substring(h.start, h.end);
    final short = _aliases[h.markerId]!.any(
      (a) => a.length <= 3 && matched == a,
    );
    final noisy = const {'alt', 'ast', 'hb'}.contains(matched);
    // Biyobelirteçten sonra yalnız ayraç/boşluk/"="/":" gelebilir, sonra sayı.
    final m = RegExp('^[\\s:=\\-]*$_num').firstMatch(seg);
    if (m == null) {
      if (!short) {
        asks.add(LabAsk(info.name, LabAskReason.noValue));
        spans.add((h.start, h.end));
      }
      continue;
    }
    final numText = m.group(1)!;
    final after = seg.substring(m.end);
    var end = h.end + m.end;
    // Gündelik sözcükle çakışan takma ad (alt, ast, hb) yanlış pozitif olabilir: sessizce geç.
    void ask(LabAsk a) {
      if (noisy) return;
      asks.add(a);
      spans.add((h.start, end));
    }

    if (_seqTail.hasMatch(after) ||
        RegExp(r'^\d{1,3}[.,]\d{3}$').hasMatch(numText) ||
        _counterTail.hasMatch(after)) {
      ask(LabAsk(info.name, LabAskReason.ambiguousNumber));
      continue;
    }
    final value = double.tryParse(numText.replaceAll(',', '.'));
    if (value == null) continue;
    final um = _unitTail.firstMatch(after);
    String? given;
    if (um != null && _unitWord.hasMatch(um.group(1)!.replaceAll(' ', ''))) {
      given = um.group(1)!;
      end += um.end;
    }
    if (given != null && _unitKey(given) != _unitKey(info.unit)) {
      ask(
        LabAsk(info.name, LabAskReason.unitMismatch, canonicalUnit: info.unit),
      );
      continue;
    }
    spans.add((h.start, end));
    labs.add(
      LabCandidate(
        markerId: info.id,
        markerName: info.name,
        value: value,
        unit: info.unit,
        unitFromText: given != null,
        raw: text.trim(),
        hedged: hedged,
      ),
    );
  }

  var rest = '';
  if (spans.isNotEmpty) {
    final src = text.length == f.length ? text : f;
    final b = StringBuffer();
    var pos = 0;
    spans.sort((x, y) => x.$1.compareTo(y.$1));
    for (final (a, e) in spans) {
      if (a > pos) b.write(src.substring(pos, a));
      b.write(' ');
      if (e > pos) pos = e;
    }
    if (pos < src.length) b.write(src.substring(pos));
    rest = b
        .toString()
        .replaceAll(
          RegExp(
            r'(^|[\s,;])(ve|and|ile|ama|but)(?=[\s,;]|$)',
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(RegExp(r'[\s,;:=\-]+'), ' ')
        .trim();
    if (!RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(rest)) rest = '';
  }
  return LocalHealthParse(labs: labs, labAsks: asks, rest: rest);
}
