/// L2-197-R1 (rule Y6) — finds doses and treatment advice in template texts.
///
/// Two scopes:
///  * every template text: a dose (number + mg, mcg, IU ...), grams of a named
///    substance, and a frequency or treatment word next to a named
///    supplement or medicine;
///  * supplement texts (strict): additionally no number at all, no frequency
///    and no treatment word. Only names such as D3, B12 and omega-3 may carry
///    a digit.
library;

enum GuardRule { dose, number, frequency, treatment }

const _digit = r'[0-9\u0660-\u0669\u0966-\u096F]';
const _number =
    '$_digit[0-9\u0660-\u0669\u0966-\u096F.,\u066B\u066C\u00A0\u202F ]*';

/// "mg/dL" and "mg/L" are laboratory values, not amounts to take.
const _notLab = r'(?!\s*/\s*d?l\b)';

final _doseUnit = RegExp(
  '$_number[-–]?\\s*(?:'
  '(?:mg|mcg|ug|µg|μg|iu|ui|ie|j\\.\\s?m|cfu|ufc|kbe|jtk)(?![a-zçğıöşü])$_notLab'
  // ar, hi, ja, ko, zh
  '|(?:مجم|ملغم|ملغ|ملليغرام|ميكروغرام|مكغ|وحدة دولية|وحدات دولية)(?!\\p{L})'
  '|मि\\.?\\s?ग्रा|मिलीग्राम|माइक्रोग्राम|आईयू'
  '|ミリグラム|マイクログラム|国際単位'
  '|밀리그램|마이크로그램|국제단위'
  '|毫克|微克|国际单位)',
  caseSensitive: false,
  unicode: true,
);

const _gram = '(?:g|gr|gram|grams|gramos|gramas|grammes|grammi|gramów|Gramm)';
const _substance =
    '(?:kreatin\\w*|creatin\\w*|créatine|omega-?3|oméga-?3|ômega-?3|EPA|DHA|'
    'glisin|glycine|beta-?alanin\\w*|citrulline|sitrulin|inulin\\w*|inülin|'
    'magne[sz]\\w*|sodyum|sodium|potas\\w*|zencefil|ginger|vitamin\\w*)';

final _substanceGrams = [
  // "Na 5g", "creatine 3-5 g" — the amount follows the name directly.
  RegExp(
    '(?:\\b(?:Na|K|Mg|Ca)|$_substance)\\s*[:(]?\\s*'
    '$_number[-–]?\\s*$_digit*\\s*$_gram\\b(?!\\s*/\\s*kg)',
    caseSensitive: false,
    unicode: true,
  ),
  // "3 g/day EPA", "5 g creatine" — only "/day" or "of" may stand between.
  RegExp(
    '$_number[-–]?\\s*$_gram(?:\\s*/\\s*\\w+)?\\s+(?:of\\s+|de\\s+)?$_substance',
    caseSensitive: false,
    unicode: true,
  ),
];

/// Small per-language lists, matched case-insensitively.
const _frequency = <String>[
  // tr
  'günde ', 'günlük', '/gün', 'her gün', 'haftada', 'saatte bir', 'her 4 saat',
  r'\bkez\b',
  // en
  r'\bdaily\b', 'per day', '/day', 'every day', r'\btimes a\b', 'per week',
  r'\bweekly\b', r'\btwice\b', r'\bhours\b', '/evening', '/morning',
  // es, pt, it
  'al día', '/día', 'diari', 'por dia', '/dia', 'ao dia', 'al giorno',
  '/giorno', 'giornalier', 'por semana', 'a settimana',
  // fr, de
  'par jour', '/jour', 'quotidien', 'par semaine', 'täglich', 'pro tag',
  '/tag', 'pro woche', 'stündlich',
  // id, pl
  'per hari', '/hari', 'setiap hari', 'per minggu', 'dziennie', '/dzień',
  'codziennie', 'tygodniowo',
  // ar, hi
  'يوميًا', 'يوميا', '/يوم', 'كل يوم', 'أسبوعيًا', 'प्रतिदिन', 'रोज़', '/दिन',
  'हर दिन',
  // ja, ko, zh
  '毎日', '/日', '1日', '日あたり', '매일', '하루', '/일', '每日', '每天', '/天',
];

const _treatment = <String>[
  // tr
  'tedavi', 'iyileştir', 'azaltır', 'azaltma', 'azalttı', 'önler', 'önleme',
  'hastayken', 'dismenore', r'\bpms\b', 'semptom', 'eksiklik', 'korunma',
  // en
  r'\btreat(?:s|ed|ment|ing)?\b', r'\bcures?\b', r'\breliev', r'\breduc',
  r'\bprevent', r'\balleviat', 'dysmenorrhea', 'symptom', 'deficien',
  'when sick', r'\bheals?\b',
  // es, pt, it
  'tratamiento', 'tratamento', 'trattamento', r'\balivi', 'reduz', 'riduce',
  'riduzion', 'previen', 'previn', 'prevenç', 'prevenz', 'síntoma', 'sintom',
  'dismenorr', 'carenz',
  // fr, de
  'traitement', 'soulag', 'réduit', 'réduction', 'prévient', 'prévention',
  'symptôm', 'dysménorrh', 'carence', 'behandl', 'lindert', 'reduzier',
  'senkt', 'vorbeug', 'mangel', 'dysmenorrh', 'heilt',
  // id, pl
  'mengobati', 'pengobatan', 'meredakan', 'mengurangi', 'mencegah',
  'pencegahan', 'gejala', 'leczen', 'leczy', 'łagodz', 'zmniejsz', 'zapobieg',
  'objaw', 'niedob', 'bolesn',
  // ar, hi
  'علاج', 'يخفف', 'يقلل', 'يقي', 'وقاية', 'أعراض', 'نقص', 'عسر الطمث', 'इलाज',
  'उपचार', 'राहत', 'रोकथाम', 'लक्षण', 'कमी', 'कष्टार्तव',
  // ja, ko, zh
  '治療', '軽減', '予防', '症状', '欠乏', '月経困難', '치료', '완화', '예방',
  '증상', '결핍', '월경통', '治疗', '缓解', '预防', '缺乏', '痛经',
];

/// A supplement or painkiller product, as opposed to food.
final _product = RegExp(
  // "supplement daily steps with ..." is the verb, about walking.
  'takviye|supplement(?! daily steps)|suplement|suplemen|complément|ergänzung|integrator|'
  'balık yağı|fish oil|ibuprofen|ibuprofène|ibuprofeno|aspirin|'
  'サプリ|イブプロフェン|보충제|이부프로펜|补充剂|布洛芬|مكمل|مكمّل|إيبوبروفين|'
  'सप्लीमेंट|इबुप्रोफ',
  caseSensitive: false,
  unicode: true,
);

final _frequencyPattern = RegExp(
  _frequency.join('|'),
  caseSensitive: false,
  unicode: true,
);
final _treatmentPattern = RegExp(
  _treatment.join('|'),
  caseSensitive: false,
  unicode: true,
);
final _anyDigit = RegExp('$_digit|[\u2070\u00B9\u00B2\u00B3\u2074-\u2079]');

/// Names whose digit is part of the name.
final _nameWithDigit = RegExp(
  r'(?<![A-Za-z0-9])[BDK][0-9]{1,2}(?![0-9])|'
  '(?:omega|oméga|ômega|أوميغا|ओमेगा|オメガ|오메가)[-‑ ]?3(?![0-9])',
  caseSensitive: false,
  unicode: true,
);

/// A frequency or treatment word only counts in the clause of the product.
final _clause = RegExp(r'[.;。；।]\s*');

Set<GuardRule> guardFindings(String text, {required bool strict}) {
  final found = <GuardRule>{};
  if (_doseUnit.hasMatch(text) ||
      _substanceGrams.any((pattern) => pattern.hasMatch(text))) {
    found.add(GuardRule.dose);
  }
  if (strict) {
    if (_anyDigit.hasMatch(text.replaceAll(_nameWithDigit, ''))) {
      found.add(GuardRule.number);
    }
    if (_frequencyPattern.hasMatch(text)) found.add(GuardRule.frequency);
    if (_treatmentPattern.hasMatch(text)) found.add(GuardRule.treatment);
    return found;
  }
  for (final clause in text.split(_clause)) {
    if (!_product.hasMatch(clause)) continue;
    if (_frequencyPattern.hasMatch(clause)) found.add(GuardRule.frequency);
    if (_treatmentPattern.hasMatch(clause)) found.add(GuardRule.treatment);
  }
  return found;
}
