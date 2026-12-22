// LIFE-UI-08c — AI kapalıyken sohbetten İLAÇ/TAKVİYE PLANI ve ALIŞKANLIK,
// cihazda kural tabanlı. Saf Dart; ağ yok, AI yok, yazma yok.
//
// Kurallar: doz/sıklık/ad UYDURULMAZ (eksikse sorulur, varsayılan yok);
// ilaç kaydı sağlık verisidir: onay kartı şart, tıbbi yorum yok; "aldım"
// (tek seferlik alım) plan DEĞİLDİR ve burada tanınmaz (alım yazıcısı yok).
import 'package:lifeos/domain/capture/capture_candidate.dart'
    show CandidateKind, CaptureSource;
import 'package:lifeos/domain/capture/capture_candidate_days.dart'
    show CaptureDayReader;
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;

enum LifeAskReason {
  medNoDose,
  medNoName,
  medNoFrequency,
  habitNoName,
  habitNoWeeklyCount,
  habitNotFound,
  goalNoName,
  goalNoTarget,
  planNoQuarter,
  gratitudeNoText,
}

class LifeAsk {
  const LifeAsk(this.reason, {this.name = ''});
  final LifeAskReason reason;
  final String name;
}

class MedPlanCandidate {
  const MedPlanCandidate({
    required this.name,
    required this.dose,
    required this.type,
    required this.frequency,
    required this.timing,
    required this.raw,
    required this.hedged,
  });
  final String name;

  /// Metinde yazıldığı gibi ("500 mg"); uydurulmaz.
  final String dose;

  /// `med` | `supplement`
  final String type;

  /// `daily` | `weekly`
  final String frequency;
  final List<String> timing;
  final String raw;
  final bool hedged;
}

class HabitAddCandidate {
  const HabitAddCandidate({
    required this.name,
    required this.weeklyTarget,
    required this.raw,
    required this.hedged,
  });
  final String name;

  /// null: günlük; sayı: "haftada N gün" (esnek).
  final int? weeklyTarget;
  final String raw;
  final bool hedged;
}

class HabitDoneCandidate {
  const HabitDoneCandidate({
    required this.habitId,
    required this.habitName,
    required this.raw,
    required this.hedged,
  });
  final String habitId;
  final String habitName;
  final String raw;
  final bool hedged;
}

/// LIFE-UI-08c2: çeyrek hedefi (aktif plana eklenir). Ad/değer metinden;
/// modül sabit `life` (kartta görünür), uydurma değer yok.
class GoalCandidate {
  const GoalCandidate({
    required this.title,
    required this.target,
    required this.unit,
    required this.raw,
  });
  final String title;
  final double target;
  final String unit;
  final String raw;
}

/// Çeyrek planı: çeyrek metinde AÇIKÇA yazılmış olmalı; yıl yoksa bu yıl.
class QuarterPlanCandidate {
  const QuarterPlanCandidate({
    required this.year,
    required this.quarter,
    required this.raw,
  });
  final int year;
  final int quarter;
  final String raw;
  String get title => '$year Q$quarter';
}

class GratitudeCandidate {
  const GratitudeCandidate({required this.text, required this.raw});
  final String text;
  final String raw;
}

class LocalLifeParse {
  const LocalLifeParse({
    this.meds = const [],
    this.habitAdds = const [],
    this.habitDones = const [],
    this.goals = const [],
    this.plans = const [],
    this.gratitudes = const [],
    this.mixed = const [],
    this.asks = const [],
  });

  /// Tek mesajda birden çok kayıt: hiçbiri yazılmaz; parçalar ayrı yazılmalı.
  final List<String> mixed;
  final List<GoalCandidate> goals;
  final List<QuarterPlanCandidate> plans;
  final List<GratitudeCandidate> gratitudes;
  final List<MedPlanCandidate> meds;
  final List<HabitAddCandidate> habitAdds;
  final List<HabitDoneCandidate> habitDones;
  final List<LifeAsk> asks;
  bool get recognized =>
      meds.isNotEmpty ||
      habitAdds.isNotEmpty ||
      habitDones.isNotEmpty ||
      goals.isNotEmpty ||
      plans.isNotEmpty ||
      gratitudes.isNotEmpty ||
      mixed.isNotEmpty ||
      asks.isNotEmpty;
}

/// Mevcut alışkanlığın parser için dar görünümü.
class HabitInfo {
  const HabitInfo(this.id, this.name);
  final String id;
  final String name;
}

final _hedge = RegExp(
  r"degil|olmadi|almadim|yapmadim|icmedim|\bnot\b|n't|\bnever\b|"
  r'yarin|gelecek|yapacagim|olacak|\bwill\b|\bgoing to\b|'
  r'tomorrow|dun\b|gecen|yesterday|\blast\b|\bwas\b|\bwere\b|'
  r'\bif\b|\bmaybe\b|belki|\?',
);

/// Başkasına ait ilaç/alışkanlık: aday üretilmez.
final _other = RegExp(
  r'\b(?:anne\w*|baba\w*|esim\w*|kardes\w*|cocuk\w*|cocug\w*|arkadas\w*|'
  r'abla\w*|abim\w*|kizim\w*|oglum\w*|dede\w*|nine\w*|sevgilim\w*|hasta\w*)|'
  r'\bmy (?:mother|father|mom|dad|wife|husband|son|daughter|friend|sister|'
  r'brother|kid|child|partner|grandma|grandpa|grandmother|grandfather|'
  r'patient|boyfriend|girlfriend|cat|dog|aunt|uncle)\b|'
  r'\bfor (?:mom|dad|mother|father)\b|'
  r'\b(?:kedi\w*|koca\w*|karim\w*|teyze\w*|amca\w*|dayi\w*|yegen\w*|kopegim\w*)|'
  r'\b(?:his|their) ',
);

// ── İLAÇ ───────────────────────────────────────────────────────────
final _medWord = RegExp(
  r'\b(?:ilac\w*|takviye\w*|vitamin\w*|hap\w*|medication\w*|medicine\w*|'
  r'supplement\w*|pills?|meds?)\b',
);
final _planVerb = RegExp(
  r'\b(?:ekle\w*|kaydet\w*|kullan(?:iyorum|maya|mak)\w*|alıyorum|aliyorum|'
  r'iciyorum|basladim|basliyorum|add|taking|take|started|start)\b',
);
// İlaca özgü birimler: "ml/g/adet/tane" tek başına ilaç göstermez.
final _medUnit = RegExp(
  r'^(?:mg|mcg|ug|iu|ui|tablet\w*|kapsul\w*|damla\w*|capsules?|pills?|'
  r'drops?|sasel\w*|ampul\w*)$',
);
final _money = RegExp(r'\btl\b|₺|lira|\busd\b|\beur\b|dolar|euro|\$|€');
final _negateMed = RegExp(
  r"\b(?:don'?t|do not|doesn'?t|stopped|stop|quit|never|biraktim|birakti\w*|"
  r'birak\w*|icmiyorum|almiyorum|kullanmiyorum|kullanmadim|kullanmiyor)\b',
);
// Günde/haftada birden çok kez: model yalnız daily|weekly tutar → sor.
final _multiFreq = RegExp(
  r'haftada\s*(?:[2-9]|1\d)\s*(?:kez|defa|kere)|gunde\s*(?:[2-9]|1\d)\s*(?:kez|defa|kere)|\b(?:[2-9]|1\d)\s*'
  r'(?:kez|defa|kere|times?)|\btwice\b|\bthrice\b|iki kez|uc kez|'
  r'iki defa|uc defa',
);
final _pastTake = RegExp(r'\b(?:aldim|ictim|took|taken)\b');
final _dailyWord = RegExp(
  r'her gun|gunde|gunluk|sabah|ogle|aksam|gece|yatmadan|'
  r'every day|daily|once a day|twice a day|morning|noon|evening|night|'
  r'bedtime|per day|a day',
);
final _weeklyWord = RegExp(r'haftada|haftalik|every week|weekly|per week');
final _doseRe = RegExp(
  r'(\d+(?:[.,]\d+)?)\s?'
  r'(mg|mcg|ug|g|ml|iu|ui|tablet\w*|kapsul\w*|damla\w*|adet|tane|capsules?|'
  r'pills?|drops?|units?|sasel\w*|ampul\w*)\b',
);

const _timingMap = <String, String>{
  'sabah': 'morning',
  'morning': 'morning',
  'ogle': 'noon',
  'noon': 'noon',
  'aksam': 'evening',
  'evening': 'evening',
  'gece': 'evening',
  'night': 'evening',
  'yatmadan': 'evening',
  'bedtime': 'evening',
};

bool _isSupplement(String f) => RegExp(
  r'vitamin|takviye|supplement|omega|magnezyum|magnesium|d3|b12|'
  r'zinc|cinko|probiyotik|probiotic|kolajen|collagen|melatonin',
).hasMatch(f);

// Ad temizliği: çıkarılacak sözcükler.
final _nameNoise = RegExp(
  r'\b(?:kez|defa|kere|times?|ilac\w*|takviye\w*|plan\w*|ekle\w*|kaydet\w*|kullan\w*|aliyorum|'
  r'alıyorum|aliyor\w*|iciyorum|basladim|basliyorum|her|gun\w*|haftada|'
  r'haftalik|sabah|ogle|aksam|gece|yatmadan|ve|ile|ama|ben|bir|lutfen|'
  r'to|my|medications?|medicines?|supplements?|add|taking|take|started|'
  r'start|every|day|daily|week|weekly|once|twice|a|per|in|the|i|morning|noon|'
  r'evening|night|bedtime|and|please|meds?|pills?)\b',
);

/// Alışkanlık deposu yalnız metin alışkanlıkla ilgili görünüyorsa okunur
/// (ilgisiz sohbet depoya dokunmaz).
bool mayNeedHabitList(String text) {
  final f = foldTr(text);
  return _habitAddRe.hasMatch(f) || _doneVerb.hasMatch(f);
}

/// [dayOf]: metnin günü; başka günün alışkanlığı bugünü işaretlemez.
LocalLifeParse parseLocalLife(
  String text, {
  List<HabitInfo> habits = const [],
  CaptureDayReader? dayOf,
}) {
  final f = foldTr(text);
  // Şükran: başkasına-ait/geçmiş denetimi yalnız cümlenin ÖNEK kısmında
  // ("annem şükran: ..." kart değil; "annem için şükrediyorum" kullanıcının).
  final grat = _parseGratitude(text, f);
  if (grat != null) return grat;
  if (_other.hasMatch(f)) return const LocalLifeParse();
  final hedged = _hedge.hasMatch(f);

  var habitText = text;
  var habitF = f;
  if (_habitAddRe.hasMatch(f)) {
    final clauses = text
        .split(_clauseSplit)
        .where((c) => c.trim().isNotEmpty)
        .toList();
    if (clauses.length > 1) {
      final own = clauses.firstWhere(
        (c) => _habitAddRe.hasMatch(foldTr(c)),
        orElse: () => '',
      );
      if (own.isNotEmpty) {
        if (clauses.where((c) => c != own).any(_carriesPattern)) {
          return _mixed(clauses);
        }
        habitText = own;
        habitF = foldTr(own);
      }
    }
  }
  final habit = _parseHabit(
    habitText,
    habitF,
    habits,
    hedged,
    elsewhere: dayOf?.call(text).elsewhere ?? false,
  );
  if (habit.recognized) return habit;
  if (!hedged && !_negLife.hasMatch(f)) {
    final gp = _parseGoalOrPlan(text);
    if (gp != null) return gp;
  }
  return _parseMed(text, f, hedged);
}

LocalLifeParse _parseMed(String text, String f, bool hedged) {
  // Tek seferlik alım ("aldım") plan değildir; ve plan fiili/ilaç sözcüğü
  // yoksa tanınmaz.
  if (_pastTake.hasMatch(f) && !RegExp(r'\bekle\w*|\badd\b').hasMatch(f)) {
    return const LocalLifeParse();
  }
  if (RegExp(r'aliskanl|habit').hasMatch(f)) {
    return const LocalLifeParse();
  }
  if (_negateMed.hasMatch(f)) return const LocalLifeParse();
  final hasPlanVerb =
      _planVerb.hasMatch(f) || RegExp('alıyorum').hasMatch(text);
  final addVerb = RegExp(r'\bekle\w*|\badd\b').hasMatch(f);
  final hasDose = _doseRe.firstMatch(f);
  final hasMedWord = _medWord.hasMatch(f);
  // Açık plan ifadesi şart: ekleme fiili + ilaç sözcüğü, ya da doz + sıklık +
  // kullanım fiili.
  final recurring = _dailyWord.hasMatch(f) || _weeklyWord.hasMatch(f);
  final medDose = hasDose != null && _medUnit.hasMatch(hasDose.group(2)!);
  final explicit =
      (addVerb && (hasMedWord || medDose)) ||
      (hasPlanVerb &&
          (recurring || hasMedWord) &&
          (hasMedWord || medDose) &&
          hasDose != null);
  if (!explicit) return const LocalLifeParse();
  // Para tutarı + ilaç sözcüğü ("ilaç için 150 TL harcama ekle"): harcama yolu.
  if (hasDose == null && _money.hasMatch(f)) return const LocalLifeParse();

  var name = f;
  if (hasDose != null) name = name.replaceAll(_doseRe, ' ');
  name = name
      .replaceAll(_nameNoise, ' ')
      .replaceAll(RegExp(r'\b\d+\b'), ' ')
      .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  // Özgün yazımı koru: katlanmış addan özgün sözcükleri geri bul.
  final origName = _restoreCase(text, name);

  final asks = <LifeAsk>[];
  if (origName.isEmpty) {
    asks.add(const LifeAsk(LifeAskReason.medNoName));
  }
  if (hasDose == null) {
    asks.add(LifeAsk(LifeAskReason.medNoDose, name: origName));
  }
  final weekly = _weeklyWord.hasMatch(f);
  final daily = _dailyWord.hasMatch(f);
  if ((!weekly && !daily) || _multiFreq.hasMatch(f)) {
    asks.add(LifeAsk(LifeAskReason.medNoFrequency, name: origName));
  }
  if (asks.isNotEmpty) return LocalLifeParse(asks: asks);

  final timing = <String>[];
  for (final e in _timingMap.entries) {
    if (RegExp('(?<![a-z])${e.key}(?![a-z])').hasMatch(f) &&
        !timing.contains(e.value)) {
      timing.add(e.value);
    }
  }
  // Birim yazıldığı gibi korunur ("1000 IU").
  // Doz ve birim AYNI eşleşmeden gelir (katlanmış metin ↔ özgün aynı uzunlukta).
  final unit = text.length == f.length
      ? text.substring(
          hasDose!.start + hasDose.group(0)!.indexOf(hasDose.group(2)!),
          hasDose.end,
        )
      : hasDose!.group(2)!;
  final dose = '${hasDose.group(1)!.replaceAll(',', '.')} $unit';
  return LocalLifeParse(
    meds: [
      MedPlanCandidate(
        name: origName,
        dose: dose,
        type: _isSupplement(f) ? 'supplement' : 'med',
        frequency: weekly ? 'weekly' : 'daily',
        timing: timing,
        raw: text.trim(),
        hedged: hedged,
      ),
    ],
  );
}

/// Katlanmış (ASCII) addaki sözcükleri özgün metindeki yazımıyla döndürür.
String _restoreCase(String original, String folded) {
  if (folded.isEmpty) return '';
  final words = <String, String>{};
  for (final w in original.split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))) {
    if (w.isEmpty) continue;
    words.putIfAbsent(foldTr(w), () => w);
  }
  return folded.split(' ').map((w) => words[w] ?? w).join(' ');
}

// ── ALIŞKANLIK ─────────────────────────────────────────────────────
final _habitAddRe = RegExp(
  r'(?:yeni aliskanlik|aliskanlik(?:lar\w*)?\s*(?:ekle|ekleyelim|olustur)|'
  r'aliskanlik(?:lar\w*)?\s*[:\-]|add (?:a )?(?:new )?habit|new habit|'
  r'create (?:a )?habit)',
);
final _doneVerb = RegExp(
  r'\b(?:yaptim|tamamladim|bitirdim|isaretle|tamamla|done|did|completed|'
  r'finished|check off|mark)\b',
);

LocalLifeParse _parseHabit(
  String text,
  String f,
  List<HabitInfo> habits,
  bool hedged, {
  required bool elsewhere,
}) {
  final add = _habitAddRe.firstMatch(f);
  if (add != null) {
    var rest = f.substring(add.end);
    // "alışkanlık ekle" önünde de ad olabilir ("su içmek alışkanlık ekle").
    if (add.start > 0) rest = '${f.substring(0, add.start)} $rest';
    int? weekly;
    var askWeekly = false;
    final wm = RegExp(
      r'haftada\s*(\d+)\s*(?:gun|kez|defa|kere)?|(\d+)\s*(?:gun|x)?\s*(?:haftada|a week|per week)|'
      r'(\d+)\s*days? (?:a|per) week|(\d+)\s*times? (?:a|per) week',
    ).firstMatch(rest);
    if (wm != null) {
      final v = int.tryParse(wm.groups([1, 2, 3, 4]).whereType<String>().first);
      if (v == null || v < 1 || v > 7) {
        askWeekly = true;
      } else {
        weekly = v;
      }
      rest = rest.replaceFirst(wm.group(0)!, ' ');
    } else if (RegExp(r'haftada|a week|per week|weekly').hasMatch(rest)) {
      askWeekly = true;
    }
    rest = rest
        .replaceAll(
          RegExp(
            r'\b(?:her gun|gunluk|daily|every day|haftada|a week|per week|'
            r'weekly|ekle\w*|olustur\w*|lutfen|please|bir|yeni|new|a|my|'
            r'i want to|istiyorum)\b',
          ),
          ' ',
        )
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final name = _restoreCase(text, rest);
    if (name.isEmpty) {
      return const LocalLifeParse(asks: [LifeAsk(LifeAskReason.habitNoName)]);
    }
    if (askWeekly) {
      return LocalLifeParse(
        asks: [LifeAsk(LifeAskReason.habitNoWeeklyCount, name: name)],
      );
    }
    return LocalLifeParse(
      habitAdds: [
        HabitAddCandidate(
          name: name,
          weeklyTarget: weekly,
          raw: text.trim(),
          hedged: hedged,
        ),
      ],
    );
  }

  if (!_doneVerb.hasMatch(f)) return const LocalLifeParse();
  // Geçmiş gün ("dün spor yaptım") bugünü işaretlemez.
  if (RegExp(r'\bdun\b|gecen|yesterday|\blast\b').hasMatch(f) || elsewhere) {
    return const LocalLifeParse();
  }
  // Yalnız MEVCUT bir alışkanlığın adı geçerse; en uzun ad önce.
  final sorted = [...habits]
    ..sort((a, b) => b.name.length.compareTo(a.name.length));
  for (final h in sorted) {
    final n = foldTr(h.name).trim();
    if (n.length < 3) continue;
    if (RegExp(
      '(?<![a-z0-9])${RegExp.escape(n)}'
      r'(?:y?[iu]|ni|nu|lari|leri)?(?![a-z0-9])',
    ).hasMatch(f)) {
      return LocalLifeParse(
        habitDones: [
          HabitDoneCandidate(
            habitId: h.id,
            habitName: h.name,
            raw: text.trim(),
            hedged: hedged,
          ),
        ],
      );
    }
  }
  // Açıkça "alışkanlık/habit" geçiyor ama eşleşme yok → sor.
  if (RegExp(r'aliskanlik|\bhabit').hasMatch(f)) {
    return const LocalLifeParse(asks: [LifeAsk(LifeAskReason.habitNotFound)]);
  }
  return const LocalLifeParse();
}

// ── ORTAK (LIFE-UI-08c2) ───────────────────────────────────────────
/// TR -ma/-me olumsuzu ve istememe/yapmayacağım: hedef, plan ve şükran
/// yollarında sert çıkış (kart yok).
final _negLife = RegExp(
  r'\w*(?:madim|medim|miyorum|muyorum|mayacagim|meyecegim|mayacak|meyecek|'
  r'madik|medik|mamistim|memistim)\b|istemiyor\w*|istemedi\w*|\bistemem\b|'
  r"\b(?:not|never|won'?t|wont|don'?t|dont|didn'?t|didnt)\b|n't",
);

/// Yıl yalnız 2020–2100 ve "yıl/year/Q#" bağlamında; "2000 TL" yıl değildir.
final _yearCtx = RegExp(
  r"\b(20[2-9]\d|2100)(?:\s*['’]?\s*(?:yil\w*|year\w*)|\s*q\s?[1-4]\b)|"
  r"(?:\b(?:yil|year)\s*|\bq\s?[1-4]\s*)(20[2-9]\d|2100)\b|"
  r'\b(20[2-9]\d|2100)\s+(?:icin|for|in)\b',
);

/// Binlik ayırıcı: "10.000" / "10 000" → 10000 (3 haneli grup); "1.5" kalır.
String _joinThousands(String s) => s.replaceAllMapped(
  RegExp(r'(?<![\d.,])\d{1,3}(?:[. ,]\d{3})+(?!\d|[.,]\d)'),
  // Baştaki sıfır ondalıktır: "0.750 litre" → 0.75.
  (m) => m.group(0)!.startsWith('0')
      ? m.group(0)!.replaceAll(',', '.')
      : m.group(0)!.replaceAll(RegExp(r'[. ,]'), ''),
);

/// Parça BAŞKA bir türün açık kalıbını taşıyor mu (su/uyku/harcama/ilaç/
/// alışkanlık/hedef/plan/şükran)? Düz artık metin kalıp sayılmaz.
bool _carriesPattern(String clause) {
  final cf = foldTr(clause);
  if (cf.trim().isEmpty) return false;
  if (_goalRe.hasMatch(cf) ||
      _habitAddRe.hasMatch(cf) ||
      _gratPrefix.hasMatch(cf) ||
      _gratSuffix.hasMatch(cf)) {
    return true;
  }
  if (_parsePlanClause(clause, cf) != null) return true;
  if (_parseMed(clause, cf, false).recognized) return true;
  try {
    return parseCaptureCandidates(
      clause,
      now: DateTime.now(),
      source: CaptureSource.userManual,
    ).any((c) => c.kind != CandidateKind.unknown);
  } catch (_) {
    return false;
  }
}

LocalLifeParse _mixed(List<String> parts) => LocalLifeParse(
  mixed: [
    for (final p in parts)
      if (p.trim().isNotEmpty) p.trim(),
  ],
);

// ── HEDEF (LIFE-UI-08c2) ───────────────────────────────────────────
final _goalRe = RegExp(
  r'(?:hedef\w*\s*(?:ekle\w*|olustur\w*|belirle\w*|[:\-])|'
  r'(?:add|set|create) (?:a )?(?:new )?goal|goal\s*[:\-])',
);
final _numRe = RegExp(r'(\d+(?:[.,]\d+)?)\s*(%|[\p{L}]+)?', unicode: true);

LocalLifeParse? _parseGoalClause(String text, String f) {
  final m = _goalRe.firstMatch(f);
  if (m == null) return null;
  var rest = '${f.substring(0, m.start)} ${f.substring(m.end)}';
  rest = _joinThousands(rest.replaceAll(_yearCtx, ' '))
      .replaceAll(
        RegExp(
          r'\b(?:ceyrek\w*|plan\w*|quarterly|quarter|to|my|the|a|bu|icin|'
          r'lutfen|please|i want to|istiyorum|bir)\b',
        ),
        ' ',
      )
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final nums = _numRe.allMatches(rest).toList();
  final title = _restoreCase(
    text,
    rest
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s%.,]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim(),
  );
  final hasWords = RegExp(
    r'\p{L}',
    unicode: true,
  ).hasMatch(rest.replaceAll(RegExp(r'\d+(?:[.,]\d+)?'), ' '));
  if (!hasWords) {
    return const LocalLifeParse(asks: [LifeAsk(LifeAskReason.goalNoName)]);
  }
  if (nums.length != 1) {
    return LocalLifeParse(
      asks: [LifeAsk(LifeAskReason.goalNoTarget, name: title)],
    );
  }
  final n = nums.single;
  final target = double.tryParse(n.group(1)!.replaceAll(',', '.'));
  if (target == null || target <= 0) {
    return LocalLifeParse(
      asks: [LifeAsk(LifeAskReason.goalNoTarget, name: title)],
    );
  }
  final unit = _restoreCase(text, n.group(2) ?? '');
  return LocalLifeParse(
    goals: [
      GoalCandidate(title: title, target: target, unit: unit, raw: text.trim()),
    ],
  );
}

// ── ÇEYREK PLANI ───────────────────────────────────────────────────
final _planCreate = RegExp(
  r'\b(?:olustur\w*|ekle\w*|yap\b|yapalim|baslat\w*|kur\b|belirle\w*|'
  r'create|add|new|start|make|set up)\b',
);

LocalLifeParse? _parsePlanClause(String text, String f) {
  if (!RegExp(r'\bplan\w*').hasMatch(f)) return null;
  if (!RegExp(r'ceyrek|quarter|\bq[1-4]\b').hasMatch(f)) return null;
  if (!_planCreate.hasMatch(f)) return null;
  int? q;
  const ord = {
    'birinci': 1,
    'ikinci': 2,
    'ucuncu': 3,
    'dorduncu': 4,
    'first': 1,
    'second': 2,
    'third': 3,
    'fourth': 4,
  };
  // "bu çeyrek" önce: "çeyrek\s*[1-4]" planın yılındaki rakamı yakalamasın.
  if (RegExp(r'\bbu ceyrek|this quarter|current quarter').hasMatch(f)) {
    q = (DateTime.now().month - 1) ~/ 3 + 1;
  } else {
    final byNum = RegExp(
      r'\bq\s?([1-4])\b|\b([1-4])\s*\.?\s*ceyrek|ceyrek\s*([1-4])\b|'
      r'quarter\s*([1-4])\b|\b([1-4])(?:st|nd|rd|th)\s*quarter',
    ).firstMatch(f);
    if (byNum != null) {
      q = int.parse(byNum.groups([1, 2, 3, 4, 5]).whereType<String>().first);
    } else {
      final w = RegExp(
        r'\b(birinci|ikinci|ucuncu|dorduncu|first|second|third|fourth)\s+'
        r'(?:ceyrek|quarter)',
      ).firstMatch(f);
      if (w != null) q = ord[w.group(1)!];
    }
  }
  if (q == null) {
    return const LocalLifeParse(asks: [LifeAsk(LifeAskReason.planNoQuarter)]);
  }
  final ym = _yearCtx.firstMatch(f);
  final yv = ym?.group(1) ?? ym?.group(2) ?? ym?.group(3);
  return LocalLifeParse(
    plans: [
      QuarterPlanCandidate(
        year: yv == null ? DateTime.now().year : int.parse(yv),
        quarter: q,
        raw: text.trim(),
      ),
    ],
  );
}

/// Virgülle BÖLÜNMEZ ("Hedef: kilo ver, 5 kg" tek cümle).
final _clauseSplit = RegExp(
  r'(?:[;!\n]+|(?<!\d)\.(?=\s|$))\s*|\s+ayr[iıİI]ca\s+',
  caseSensitive: false,
);

/// Hedef/plan: tetikleyen cümle tek başına ayrıştırılır; başka cümle de varsa
/// HİÇBİRİ yazılmaz (sessiz veri kaybı yok), parçalar ayrı yazılmalı.
LocalLifeParse? _parseGoalOrPlan(String text) {
  final clauses = text
      .split(_clauseSplit)
      .where((c) => c.trim().isNotEmpty)
      .toList();
  for (final c in clauses) {
    final cf = foldTr(c);
    final r = _parseGoalClause(c, cf) ?? _parsePlanClause(c, cf);
    if (r == null) continue;
    // Tetikleyen cümlenin virgül parçalarından, tetik taşımayan ama başka
    // kalıp taşıyanlar da ayrı kayıttır ("500 ml su içtim, 2026 Q4 planı ...").
    final inner = c
        .split(RegExp(r',\s'))
        .where(
          (p) =>
              !_goalRe.hasMatch(foldTr(p)) &&
              !RegExp(r'plan|ceyrek|quarter|\bq[1-4]\b').hasMatch(foldTr(p)) &&
              _carriesPattern(p),
        )
        .toList();
    if (inner.isNotEmpty || clauses.where((o) => o != c).any(_carriesPattern)) {
      return _mixed(clauses);
    }
    return r;
  }
  return null;
}

// ── ŞÜKRAN ─────────────────────────────────────────────────────────
// Yalnız "şükran:" (iki nokta) ya da şükrediyorum/grateful/thankful fiili;
// "Şükran - hediye al" (ad/emir) kart değildir.
final _gratPrefix = RegExp(
  r'(?:sukran(?:\s+gunlug\w*(?:\s+(?:ekle\w*|yaz\w*))?)?\s*:|'
  r'sukrettigim\s+sey\w*\s*:|minnettarim\s*:|'
  r'gratitude(?:\s+journal)?(?:\s+(?:add|entry))?\s*:|'
  r"(?:i am|i'?m|im|today i am|today i'?m)\s+(?:so |very )?"
  r'(?:grateful|thankful) for|'
  r'add to (?:my )?gratitude(?: journal)?\s*:)',
);
final _gratSuffix = RegExp(
  r'^(.+?)\s+icin\s+(?:cok\s+)?(?:sukrediyorum|minnettarim)\b',
);
final _gratBare = RegExp(
  r'^(?:sukran\s+gunlug\w*\s*(?:ekle\w*|yaz\w*)?|sukran\s*(?:ekle\w*|yaz\w*)|'
  r'sukrediyorum|add (?:to )?(?:my )?gratitude(?: journal)?)\s*[.!]?$',
);
String _slice(String text, String f, int a, int b) => text.length == f.length
    ? text.substring(a, b).trim()
    : f.substring(a, b).trim();

LocalLifeParse? _parseGratitude(String text, String f) {
  if (f.contains('?')) return null;
  const noText = LocalLifeParse(asks: [LifeAsk(LifeAskReason.gratitudeNoText)]);
  String? body;
  var prefix = '';
  var prefixRaw = '';
  final m = _gratPrefix.firstMatch(f);
  if (m != null) {
    prefix = f.substring(0, m.start);
    prefixRaw = _slice(text, f, 0, m.start);
    body = _slice(text, f, m.end, f.length);
  } else {
    final sm = _gratSuffix.firstMatch(f);
    if (sm != null) {
      final end = sm.start + sm.group(1)!.length;
      body = _slice(text, f, sm.start, end);
      prefix = f.substring(end); // "için şükrediyorum" sonrası
    } else if (_gratBare.hasMatch(f.trim())) {
      return noText;
    } else {
      return null;
    }
  }
  if (_other.hasMatch(prefix) ||
      _hedge.hasMatch(prefix) ||
      _negLife.hasMatch(f)) {
    return const LocalLifeParse();
  }
  // Gövde yalnız kalıp cümlesi: sonraki cümle/öbek ve önek kaybolmaz.
  var bd = body;
  final parts = <String>[];
  if (prefixRaw.isNotEmpty && _carriesPattern(prefixRaw)) {
    parts.add(prefixRaw);
  }
  final cut = RegExp(r'(?:[;!\n]+|\.(?=\s|$))\s*').firstMatch(bd);
  var restBody = '';
  if (cut != null) {
    restBody = bd.substring(cut.end).trim();
    bd = bd.substring(0, cut.start);
  }
  // "şükran: ailem, 500 ml su içtim": virgülden sonraki parça başka bir kalıp
  // taşıyorsa ayrı kayıttır; düz virgül gövdede kalır.
  for (var k = bd.indexOf(','); k >= 0; k = bd.indexOf(',', k + 1)) {
    final tail = bd.substring(k + 1).trim();
    if (_carriesPattern(tail)) {
      restBody = '$tail $restBody'.trim();
      bd = bd.substring(0, k);
      break;
    }
  }
  bd = bd.replaceAll(RegExp(r'^[\s:\-,.]+|[\s,.]+$'), '');
  if (restBody.isNotEmpty && _carriesPattern(restBody)) parts.add(restBody);
  if (parts.isNotEmpty) {
    return _mixed([
      ...parts,
      if (RegExp(r'\p{L}', unicode: true).hasMatch(bd)) bd,
    ]);
  }
  if (!RegExp(r'\p{L}', unicode: true).hasMatch(bd)) return noText;
  return LocalLifeParse(
    gratitudes: [GratitudeCandidate(text: bd, raw: text.trim())],
  );
}

/// LIFE-UI-08e: düzelt/sil niyeti aynı olumsuz/başkasına-ait süzgeçlerini
/// paylaşır (katlanmış metin [f] beklenir).
bool lifeTextNegated(String f) => _negLife.hasMatch(f);
bool lifeTextOther(String f) => _other.hasMatch(f);
