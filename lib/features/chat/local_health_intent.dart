// LIFE-UI-08b — AI kapalıyken sohbetten SAĞLIK niyetleri (tahlil değeri,
// ilaç alındı), cihazda kural tabanlı. Saf Dart; ağ yok, AI yok, yazma yok.
//
// Kurallar: değer/birim UYDURULMAZ (belirsizse sorulur); birim yoksa yalnız
// biyobelirtecin TEK kanonik birimi kartta açıkça gösterilir; birim farklıysa
// dönüştürülmez, sorulur; biyobelirteç tanınmıyorsa aday üretilmez. Tıbbi
// yorum/aralık değerlendirmesi yoktur.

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
  r"degil|yok\b|olmadi|almadim|\bnot\b|n't|\bno\b|\bnever\b|"
  r'yarin|gelecek|yapacagim|olacak|alacagim|\bwill\b|\bgoing to\b|'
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

/// İlaç alındı niyeti; ilaç eşleştirmesi (kayıtlı listeye karşı) sayfada.
class MedTakenIntent {
  const MedTakenIntent({
    required this.raw,
    required this.names,
    required this.hedged,
    required this.hasMedCue,
  });
  final String raw;

  /// Metinde geçen kayıtlı ilaç adları (boş = eşleşme yok).
  final List<String> names;
  final bool hedged;

  /// "ilaç/hap/tablet/pill/medication/supplement/mg" gibi ilaç ipucu var mı.
  final bool hasMedCue;
}

class LocalHealthParse {
  const LocalHealthParse({
    this.labs = const [],
    this.labAsks = const [],
    this.med,
  });
  final List<LabCandidate> labs;
  final List<LabAsk> labAsks;
  final MedTakenIntent? med;
  bool get recognized => labs.isNotEmpty || labAsks.isNotEmpty || med != null;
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
// "<sayı> [birim]" — birim yalnız "x/y" kalıbı, "%" ya da "fl" olabilir; düz
// sözcük ("oldu", "çıktı") birim sayılmaz.
final _unitTail = RegExp(
  r'^\s*(?:'
  r'(%)|([a-zµμ]+\s?/\s?[a-zµμ]+)|(fl)\b'
  r')',
  caseSensitive: false,
  unicode: true,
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
  List<String> medicationNames = const [],
}) {
  final f = foldTr(text);
  final hedged = looksHedged(text);
  final labs = <LabCandidate>[];
  final asks = <LabAsk>[];

  final hits = _findMarkers(f);
  for (var i = 0; i < hits.length; i++) {
    final h = hits[i];
    final info = markers[h.markerId];
    if (info == null) continue; // katalogda yok → aday yok
    final limit = i + 1 < hits.length ? hits[i + 1].start : f.length;
    final seg = f.substring(h.end, limit);
    // Biyobelirteçten sonra yalnız ayraç/boşluk/"="/":" gelebilir, sonra sayı.
    final m = RegExp(r'^[\s:=\-]*' + _num).firstMatch(seg);
    final short = (_aliases[h.markerId]!.any(
      (a) => a.length <= 3 && f.substring(h.start, h.end) == a,
    ));
    if (m == null) {
      if (!short) asks.add(LabAsk(info.name, LabAskReason.noValue));
      continue;
    }
    final numText = m.group(1)!;
    if (RegExp(r'^\d{1,3}[.,]\d{3}$').hasMatch(numText)) {
      asks.add(LabAsk(info.name, LabAskReason.ambiguousNumber));
      continue;
    }
    final value = double.tryParse(numText.replaceAll(',', '.'));
    if (value == null) continue;
    final tail = seg.substring(m.end);
    final um = _unitTail.firstMatch(tail);
    final given = um == null
        ? null
        : (um.group(1) ?? um.group(2) ?? um.group(3));
    if (given != null && _unitKey(given) != _unitKey(info.unit)) {
      asks.add(
        LabAsk(info.name, LabAskReason.unitMismatch, canonicalUnit: info.unit),
      );
      continue;
    }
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

  MedTakenIntent? med;
  if (labs.isEmpty && asks.isEmpty) {
    final verb = RegExp(
      r'aldim|ictim|kullandim|\btook\b|\btaken\b|\btake\b|\btaking\b',
    ).hasMatch(f);
    if (verb) {
      final names = [
        for (final n in medicationNames)
          if (n.trim().isNotEmpty &&
              RegExp(
                '(?<![a-z0-9])${RegExp.escape(foldTr(n.trim()))}(?![a-z0-9])',
              ).hasMatch(f))
            n,
      ];
      final cue = RegExp(
        r'ilac|hap\b|tablet|\bpill|medicat|medicine|supplement|\bmg\b',
      ).hasMatch(f);
      if (names.isNotEmpty || cue) {
        med = MedTakenIntent(
          raw: text.trim(),
          names: names,
          hedged: hedged,
          hasMedCue: cue,
        );
      }
    }
  }
  return LocalHealthParse(labs: labs, labAsks: asks, med: med);
}
