// LIFE-UI-08c — AI kapalıyken sohbetten İLAÇ/TAKVİYE PLANI ve ALIŞKANLIK,
// cihazda kural tabanlı. Saf Dart; ağ yok, AI yok, yazma yok.
//
// Kurallar: doz/sıklık/ad UYDURULMAZ (eksikse sorulur, varsayılan yok);
// ilaç kaydı sağlık verisidir: onay kartı şart, tıbbi yorum yok; "aldım"
// (tek seferlik alım) plan DEĞİLDİR ve burada tanınmaz (alım yazıcısı yok).
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;

enum LifeAskReason {
  medNoDose,
  medNoName,
  medNoFrequency,
  habitNoName,
  habitNoWeeklyCount,
  habitNotFound,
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

class LocalLifeParse {
  const LocalLifeParse({
    this.meds = const [],
    this.habitAdds = const [],
    this.habitDones = const [],
    this.asks = const [],
  });
  final List<MedPlanCandidate> meds;
  final List<HabitAddCandidate> habitAdds;
  final List<HabitDoneCandidate> habitDones;
  final List<LifeAsk> asks;
  bool get recognized =>
      meds.isNotEmpty ||
      habitAdds.isNotEmpty ||
      habitDones.isNotEmpty ||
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

LocalLifeParse parseLocalLife(
  String text, {
  List<HabitInfo> habits = const [],
}) {
  final f = foldTr(text);
  if (_other.hasMatch(f)) return const LocalLifeParse();
  final hedged = _hedge.hasMatch(f);

  final habit = _parseHabit(text, f, habits, hedged);
  if (habit.recognized) return habit;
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
  bool hedged,
) {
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
  if (RegExp(r'\bdun\b|gecen|yesterday|\blast\b').hasMatch(f)) {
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
