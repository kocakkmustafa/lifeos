// LIFE-UI-08b — AI kapalıyken sohbetten TAHLİL DEĞERİ, cihazda kural tabanlı.
// Saf Dart; ağ yok, AI yok, yazma yok.
//
// Kurallar: değer/birim UYDURULMAZ (belirsizse sorulur); birim yoksa yalnız
// biyobelirtecin TEK kanonik birimi kartta açıkça gösterilir; sayıdan hemen
// sonra gelen birim kanonik olandan farklıysa dönüştürülmez, sorulur;
// biyobelirteç tanınmıyorsa, ilaç/takviye fiili varsa ya da tahlil başkasına
// aitse aday üretilmez. Tıbbi yorum/aralık değerlendirmesi yoktur.

import 'package:lifeos/domain/text/circumflex_mark.dart';

/// A letter with the separate circumflex mark is folded as the joined letter;
/// [typedSlice] cuts the words of a place found in the result.
String foldTr(String s) {
  final b = StringBuffer();
  for (final r in joinedCircumflex(s).runes) {
    final c = String.fromCharCode(r);
    b.write(switch (c) {
      'İ' || 'I' || 'ı' => 'i',
      'Ş' || 'ş' => 's',
      'Ğ' || 'ğ' => 'g',
      'Ü' || 'ü' => 'u',
      'Ö' || 'ö' => 'o',
      'Ç' || 'ç' => 'c',
      'Â' || 'â' => 'a',
      'Î' || 'î' => 'i',
      'Û' || 'û' => 'u',
      'µ' || 'μ' => 'u',
      '’' || '‘' => "'",
      _ => c.toLowerCase(),
    });
  }
  return b.toString();
}

/// The words of [text] at the places [a] to [b] of [f], its [foldTr], as they
/// were typed; the folded ones when the places do not fit.
String typedSlice(String text, String f, int a, int b) {
  final joined = joinedCircumflex(text);
  return joined.length == f.length
      ? circumflexAsTyped(joined.substring(a, b), text)
      : f.substring(a, b);
}

/// Belirsiz ifade ipuçları: olumsuzlama, geçmiş/gelecek. Aday yine de çıkar
/// ama kart "ifade belirsiz" uyarısı taşır; onay şart.
final _hedge = RegExp(
  r"degil|yok\b|olmadi|almadim|alacagim|icmedim|\bnot\b|n't|\bno\b|\bnever\b|"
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
    required this.slot,
    required this.part,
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

  /// [LocalHealthParse.dayText] içindeki kaçıncı '¤' bu değerin yeridir.
  final int slot;

  /// Yalnız bu değerin metni ("hemoglobin 13,5").
  final String part;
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
    this.dayText = '',
  });
  final List<LabCandidate> labs;
  final List<LabAsk> labAsks;

  /// Tahlil parçaları çıkarıldıktan sonra kalan metin ("hemoglobin 13,5 ve
  /// market 200 TL" → "market 200 TL"). Sayfa bunu 08a yerel ayrıştırıcısına
  /// verir; hiçbir parça sessizce kaybolmaz.
  final String rest;

  /// Mesaj, tahlil adları ve değerleri '¤' ile örtülü: kalanda gün aranır
  /// ("HbA1c 5.7"deki 5.7 tarih değildir).
  final String dayText;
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
final _unitTail = RegExp(
  r'^[\s,]*\(?\s*(/[a-z]+|%|[a-z]+(?:\s?/\s?[a-z0-9]+)?)\s*\)?',
);
final _unitWord = RegExp(
  r'^(?:%|[mnpkdu]?(?:g|l|mol|eq|iu)|iu|ui|u|mcg|fl|mm|dl|ml|ug|/[a-z]+|'
  r'[a-z0-9]+/[a-z0-9]+)$',
);

/// Doz/adet sözcükleri: tahlil değeri DEĞİL ("D vitamini 3 damla"). Aday da
/// soru da yok; metin bekleyen nota gider.
final _doseTail = RegExp(
  r'^\s?(?:damla|kapsul|ampul|adet|tane|birim|doz|tablet|drops?|capsules?|'
  r'units?|pills?|ampoules?|shots?|sasel|sachets?)',
);

/// Sayı değil sayaç: "3 ayda bir", "2 kez", "5 dakika".
final _counterTail = RegExp(
  r'^\s?(?:ayda|gunde|haftada|yilda|kez|defa|kere|times|per\b|daily|weekly|'
  r'monthly|months?|days?|weeks?|years?|hours?|minutes?|saat|dakika|dk\b|'
  r'gun\b|hafta|ay\b|yil\b)\w*(?:\s+(?:bir|once))?',
);

/// "40-50", "12.11.2025", "2025-11-18", "120/80": tek değer değil.
final _dateLikeTail = RegExp(r'^(?:[.\-/]\d+)+(?:\s+\d+(?:[.,]\d+)?)?');
final _seqRun = RegExp(r'^(?:[.\-/]\d+)+');

/// Aralık: "40 - 50", "40 ila 50", "40 ile 50 arası", "40 to 50".
final _rangeTail = RegExp(
  r'^\s*(?:[-–—]|ila|ile|to|veya|or)\s*\d+(?:[.,]\d+)?(?:\s+arasi)?',
);

/// Başkasının tahlili: aday ÜRETİLMEZ (kullanıcının kaydı değil).
final _other = RegExp(
  r'\b(?:anne\w*|baba\w*|esim\w*|es\b|kardes\w*|cocuk\w*|cocug\w*|'
  r'arkadas\w*|abla\w*|abim\w*|abi\b|agabey\w*|kizim\w*|kizi\b|oglum\w*|'
  r'ogul\w*|dede\w*|nine\w*|teyze\w*|hala[mns]\w*|amca\w*|dayi\b|dayim\w*|'
  r'sevgilim\w*)|'
  r'\bmy (?:mother|father|mom|dad|wife|husband|son|daughter|friend|sister|'
  r'brother|kid|child|partner|grandma|grandpa|grandmother|grandfather|'
  r'patient|boyfriend|girlfriend|uncle|aunt)\b|\b(?:his|their) |'
  r'\bher (?!gun|sabah|aksam|hafta|zaman|ay\b|yil|gece|saat|sey|biri|bir\b)',
);

/// İlaç/takviye fiili ya da nesnesi: tahlil DEĞİL ("D vitamini aldım").
final _medVerb = RegExp(
  r'\b(?:aldim|almadim|alacagim|alirim|aliyor\w*|ictim|icmedim|iciyor\w*|'
  r'kullan\w*|baslad\w*|basliyor\w*)\b|'
  r'\b(?:took|taken|take|taking|takes|started|start|starting)\b|'
  r'\bhap\w*|\bilac\w*|\bpills?\b|\btablets?\b|medicat|medicine|supplement|'
  r'takviye',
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
  // Words are read without the separate circumflex mark and cut out of [text]
  // by their places.
  final places = [
    for (var i = 0; i < text.length; i++)
      if (text[i] != circumflexMark) i,
    text.length,
  ];
  final plain = withoutCircumflexMark(text);
  final f = foldTr(plain);
  String typed(int a, int b) => plain.length == f.length
      ? text.substring(places[a], places[b])
      : f.substring(a, b);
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
      if (RegExp(r'^\s*(?:between|arasinda)\s+\d').hasMatch(seg)) {
        asks.add(LabAsk(info.name, LabAskReason.ambiguousNumber));
        spans.add((h.start, limit));
        continue;
      }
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

    if (_doseTail.hasMatch(after)) continue; // doz/adet: tahlil değil
    final thousand = RegExp(r'^\d{1,3}[.,]\d{3}$').hasMatch(numText);
    final tail =
        ((numText.contains(RegExp(r'[.,]')) ||
                RegExp(r'^(?:[.\-/]\d+){2,}').hasMatch(after)
            ? _dateLikeTail.firstMatch(after)
            : null) ??
        _seqRun.firstMatch(after) ??
        _rangeTail.firstMatch(after) ??
        _counterTail.firstMatch(after));
    if (thousand || tail != null) {
      end += tail?.end ?? 0;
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
    final slot = spans.length;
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
        slot: slot,
        part: typed(h.start, end).trim(),
      ),
    );
  }

  var rest = '';
  var dayText = '';
  if (spans.isNotEmpty) {
    final b = StringBuffer();
    final d = StringBuffer();
    var pos = 0;
    spans.sort((x, y) => x.$1.compareTo(y.$1));
    for (final (a, e) in spans) {
      if (a > pos) {
        b.write(typed(pos, a));
        d.write(typed(pos, a));
      }
      b.write(' ');
      d.write(' ¤ ');
      if (e > pos) pos = e;
    }
    if (pos < f.length) {
      b.write(typed(pos, f.length));
      d.write(typed(pos, f.length));
    }
    dayText = d.toString();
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
  return LocalHealthParse(
    labs: labs,
    labAsks: asks,
    rest: rest,
    dayText: dayText,
  );
}
