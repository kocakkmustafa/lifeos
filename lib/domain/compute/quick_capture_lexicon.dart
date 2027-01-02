// YENİ-70 (b): hızlı kayıt ayrıştırıcısı için TR/EN dışındaki 12 ürün dilinin
// (es, pt, de, fr, it, id, pl, ja, ko, zh, hi, ar) gelir / uyku / su sözcükleri.
//
// Kurallar (uydurma yok; emin olunmayan "unknown" kalır):
// - Sınırlar `_lt` harf sınıfıyla kurulur: ASCII + Latin genişletilmiş (ä ö ü ß
//   é è à ç ą ę ł ś ż ź ń ó …) + Yunan/Kiril + Arapça + Devanagari + Hangul.
//   Dart RegExp'te `\b`/`\w` ASCII'dir; o yüzden elle.
// - Japonca/Çince boşluksuz yazılır: tek karakterli sözcükler ("水") yalnız
//   Han harfiyle bitişik DEĞİLKEN eşleşir ("水曜日", "香水", "水费/水道代"
//   eşleşmez). Kore ekleri ("물을") açıkça listelenir.
// - Her dil kendi birim ve bağlam sözcüğünü taşır; sözcük + birim + bağlam
//   dışında kalan bir sözcük varsa sonuç "unknown" olur (TR/EN ile aynı kural).
// - Yalnız ASCII rakamlar okunur (٣ ya da ३ gibi yerel rakamlar unknown kalır).
// Saf Dart; data/Drift importu yok.

// Arapça ve Devanagari bloklarındaki noktalama (، ؛ ؟ ٪ ٫ ٬ ٭ ۔ । ॥) harf
// sayılmaz; yoksa "نمت 7 ساعات." gibi cümle sonu sözcük sınırını bozar.
const String _lt =
    r'a-zA-ZÀ-ɏͰ-ϿЀ-ӿ'
    r'؀-؋؍-ؚ؜-؞ؠ-٩ٮ-ۓ'
    r'ە-ۿ'
    r'ऀ-ॣ०-ॿ'
    r'가-힯ᄀ-ᇿ';
const String _han = r'一-鿿';
const String _num = r'[+−-]?(?:\d+(?:[.,]\d+)?|[.,]\d+)';

final _numbers = RegExp(_num);

/// The marks that end a clause, beside the point: for a character class.
const captureClauseMarks = ',;:!?，、；،؛؟';

// Cümle sonu/ara noktalaması: . ! ? 。 、 ， ！ ？ । ॥ ، ؛ ؟ ۔
final _filler = RegExp('[\\s.!?。、，！？।॥،؛؟۔]');

/// Boşlukla ayrılan yazılar için sözcük sınırı.
String _w(String alts) => '(?<![$_lt])(?:$alts)(?![$_lt])';

/// Han harfine bitişik olmayan Han sözcüğü ("収入印紙", "工资条" eşleşmez).
String _h(String alts) => '(?<![$_han])(?:$alts)(?![$_han])';

/// Su: "水" yalnız Han harfine bitişik değilken ya da birim/fiil sonrasında
/// ("喝了500毫升水") ve ardından en çok "了" gelirken.
const String _cjkWater =
    '(?:(?<![$_han])|(?<=毫升|公升|升|杯|瓶|ml|喝了|喝|饮|飲))水'
    '(?:(?![$_han])|(?=了(?![$_han])))';

class _Spec {
  _Spec({
    required this.sleepP,
    required this.waterP,
    required this.incomeP,
    required String hour,
    required String minute,
    required String ml,
    required String liter,
    required String glass,
    required String context,
    this.spaced = true,
  }) {
    final edge = spaced ? _lt : 'a-zA-Z';
    sleep = RegExp(sleepP, caseSensitive: false);
    water = RegExp(waterP, caseSensitive: false);
    parts = RegExp(
      '($_num)\\s*($hour|$minute)(?![$edge])',
      caseSensitive: false,
    );
    hourOnly = RegExp('^(?:$hour)\$', caseSensitive: false);
    this.ml = RegExp('(?<![$edge])(?:$ml)(?![$edge])', caseSensitive: false);
    this.liter = RegExp(
      '(?<![$edge])(?:$liter)(?![$edge])|(?<=\\d)\\s*(?:l|lt|lts)(?![$edge])',
      caseSensitive: false,
    );
    this.glass = spaced
        ? RegExp('(?<![$edge])(?:$glass)(?![$edge])', caseSensitive: false)
        : RegExp('(?<=\\d)\\s*(?:$glass)', caseSensitive: false);
    this.context = spaced
        ? RegExp('(?<![$edge])(?:$context)(?![$edge])', caseSensitive: false)
        : RegExp('(?:$context)', caseSensitive: false);
  }

  final String sleepP;
  final String waterP;
  final String incomeP;
  final bool spaced;
  late final RegExp sleep;
  late final RegExp water;
  late final RegExp parts;
  late final RegExp hourOnly;
  late final RegExp ml;
  late final RegExp liter;
  late final RegExp glass;
  late final RegExp context;

  bool _leftover(String s) => s.replaceAll(_filler, '').isNotEmpty;

  /// null: birimsiz tek sayı (çağıran sayıyı saat sayar); NaN: tanınmayan.
  double? sleepMinutes(String raw) {
    final found = parts.allMatches(raw).toList();
    var remainder = raw.replaceAll(sleep, ' ');
    if (found.isEmpty) {
      if (_numbers.allMatches(raw).length != 1) return double.nan;
      remainder = remainder.replaceAll(_numbers, ' ');
    } else {
      remainder = remainder.replaceAll(parts, ' ');
      if (_numbers.hasMatch(remainder)) return double.nan;
    }
    if (_leftover(remainder.replaceAll(context, ' '))) return double.nan;
    if (found.isEmpty) return null;
    var minutes = 0.0;
    for (final p in found) {
      final v = double.parse(p.group(1)!.replaceAll(',', '.'));
      minutes += v * (hourOnly.hasMatch(p.group(2)!) ? 60 : 1);
    }
    return minutes;
  }

  double? waterMilliliters(String raw, double number) {
    final isMl = ml.hasMatch(raw);
    final isLiter = liter.hasMatch(raw);
    final isGlass = glass.hasMatch(raw);
    if ([isMl, isLiter, isGlass].where((u) => u).length > 1) return null;
    final remainder = raw
        .replaceAll(water, ' ')
        .replaceAll(ml, ' ')
        .replaceAll(liter, ' ')
        .replaceAll(glass, ' ')
        .replaceAll(_numbers, ' ')
        .replaceAll(context, ' ');
    if (_leftover(remainder)) return null;
    final value = isLiter
        ? number * 1000
        : isGlass
        ? number * 250
        : isMl
        ? number
        : number <= 10
        ? number * 250
        : number;
    return value.isFinite && value > 0 ? value : null;
  }
}

final List<_Spec> _specs = [
  _Spec(
    sleepP: _w('geschlafen|schlafe|schlief|schlafen|schlaf'),
    waterP: _w('wasser'),
    incomeP: _w(r'gehalt|lohn|einkommen|einnahmen|verdient'),
    hour: r'stunden?|std|h',
    minute: r'minuten?|min',
    ml: r'ml|milliliter',
    liter: 'liter',
    glass: r'gläser|glas',
    context:
        r'ich|habe|hab|heute|gestern|letzte|nacht|getrunken|trank|ca|etwa|'
        r'circa|ungefähr|insgesamt|von|für',
  ),
  _Spec(
    sleepP: _w(r'dormí|dormi|dormido|dormida|dormimos|dormir|duermo|dormiste'),
    waterP: _w('agua'),
    incomeP: _w(r'salario|sueldo|ingresos?|nómina|nomina|gané'),
    hour: r'horas?|hrs?|h',
    minute: r'minutos?|mins?',
    ml: r'ml|mililitros?',
    liter: r'litros?|lts',
    glass: r'vasos?|copas?',
    context:
        r'yo|hoy|ayer|anoche|esta|noche|aproximadamente|aprox|unas|unos|casi|'
        r'de|por|durante|bebí|bebi|tomé|tome|he|bebido|tomado|alrededor|la|el',
  ),
  _Spec(
    sleepP: _w(r'dormi|dormiu|dormido|dormida|dormimos|dormir|dormindo'),
    waterP: _w('água|agua'),
    // Tekil "vencimento" çoğunlukla vade tarihi demek; gelir sayılmaz.
    // Çoğul "vencimentos" (maaş, pt-PT) gelir kalır.
    incomeP: _w(r'salário|salario|renda|rendimentos?|vencimentos|ganhei'),
    hour: r'horas?|hrs?|h',
    minute: r'minutos?|mins?',
    ml: r'ml|mililitros?',
    liter: r'litros?|lts',
    glass: r'copos?|taças?',
    context:
        r'eu|hoje|ontem|à|a|noite|esta|cerca|aproximadamente|uns|umas|de|por|'
        r'durante|bebi|tomei|bebido|tomado|da|do|na|no',
  ),
  _Spec(
    sleepP: _w('dormi|dors|dormir|sommeil'),
    waterP: _w('eau'),
    incomeP: _w(r'salaire|revenus?|gagné'),
    hour: r'heures?|hrs?|h',
    minute: r'minutes?|mins?',
    ml: r'ml|millilitres?',
    liter: r'litres?',
    glass: r'verres?',
    context:
        r'j[’'
        "'"
        r']ai|j[’'
        "'"
        r']|je|aujourd[’'
        "'"
        r']hui|'
        r'hier|cette|nuit|environ|d[’'
        "'"
        r']|de|du|des|bu|pendant|'
        r'pour|la|le|l[’'
        "'"
        r']|ce|soir|matin|à|en',
  ),
  _Spec(
    sleepP: _w('dormito|dormo|dormire|dormi|sonno'),
    waterP: _w('acqua'),
    incomeP: _w(r'stipendio|salario|reddito|guadagnato'),
    hour: r'ore|ora|h',
    minute: r'minuti|minuto|min',
    ml: r'ml|millilitri',
    liter: r'litri|litro',
    glass: r'bicchieri|bicchiere',
    context:
        r'ho|io|oggi|ieri|stanotte|notte|stasera|circa|di|per|bevuto|bevo|'
        r'la|in',
  ),
  _Spec(
    sleepP: '(?<![$_lt])(?<!kamar\\s)(?<!tempat\\s)(?:tidurku|tidur)(?![$_lt])',
    // Tek başına "air" İngilizce sözcüktür ("fresh air"); yalnız bağlamlı biçim.
    waterP:
        '(?<![$_lt])(?:air putih|air mineral|'
        '(?<=(?:minum|ml|mililiter|liter|gelas)\\s)air)(?![$_lt])',
    incomeP: _w('gaji|pendapatan|penghasilan|upah'),
    hour: 'jam',
    minute: 'menit',
    ml: r'ml|mililiter',
    liter: 'liter',
    glass: 'gelas',
    context:
        r'saya|aku|hari|ini|tadi|malam|semalam|kemarin|sekitar|kira-kira|kira|'
        r'selama|minum|sudah|telah|sebanyak|dan|kurang|lebih',
  ),
  _Spec(
    sleepP: _w(r'spałem|spałam|przespałem|przespałam|spać|spanie|sypiam'),
    waterP: _w(r'woda|wody|wodę|wodą|wodzie'),
    incomeP: _w(
      r'pensja|pensję|pensji|wynagrodzenie|dochód|dochody|zarobiłem|'
      r'zarobiłam|zarobek',
    ),
    hour: r'godzin[aęy]?|godz|h',
    minute: r'minut[aęy]?|min',
    ml: r'ml|mililitr(?:y|ów)?',
    liter: r'litr(?:y|ów)?',
    glass: r'szklank(?:a|i|ę|e)|szklanek',
    context:
        r'dzisiaj|dziś|dzis|wczoraj|nocy|noc|w|około|ok|wypiłem|wypiłam|'
        r'piłem|piłam|ja|z|przez|prawie',
  ),
  _Spec(
    spaced: false,
    sleepP: '(?:${_h('睡眠時間|睡眠')}|寝ました|寝た|寝てました|眠りました|眠った)',
    waterP: _cjkWater,
    incomeP: _h('給料|給与|月給|年収|収入|稼いだ'),
    hour: '時間',
    minute: '分間|分',
    ml: r'ml|ミリリットル|ｍｌ',
    liter: '(?<!ミリ)リットル|ℓ',
    glass: '杯|コップ',
    context:
        '昨夜|昨日|今日|今夜|今朝|私|約|ほど|くらい|ぐらい|飲みました|飲んだ|'
        '飲む|です|ました|は|を|が|に|で|の|だ|た',
  ),
  _Spec(
    spaced: false,
    sleepP:
        '(?:수면시간|(?<![$_lt])(?:수면|잤(?:어요|습니다|어|다)|'
        '잠(?:을|은|이|도)?)(?![$_lt]))',
    waterP: '(?<![$_lt])(?:생수|물(?:을|은|이|도)?)(?![$_lt])',
    // "수입" ithalat da demek; gelir sayılmaz.
    incomeP: '(?<![$_lt])(?:월급|급여|봉급|소득|연봉)(?:이|을|은|가)?(?![$_lt])',
    hour: '시간',
    minute: '분',
    ml: 'ml|밀리리터|㎖',
    liter: '(?<!밀리)리터|ℓ',
    glass: '잔|컵',
    context:
        '어젯밤|지난밤|어제|오늘|나는|저는|약|대략|마셨어요|마셨습니다|마셨어|'
        '마셨다|마심|했어요|밤|난',
  ),
  _Spec(
    spaced: false,
    sleepP: '(?:${_h('睡眠时间|睡眠|睡觉|睡着|睡著')}|睡了)',
    waterP: _cjkWater,
    incomeP: _h('工资|工資|薪水|薪资|薪資|薪金|收入'),
    hour: '个?小时|個?小時|钟头|鐘頭|h|hrs?|hours?',
    minute: '分钟|分鐘',
    ml: 'ml|毫升',
    liter: '(?<!毫)升|公升',
    glass: '杯',
    context:
        '昨天晚上|昨晚|昨夜|昨天|今天|今晚|今日|大约|大概|一共|总共|左右|喝了|'
        '我|约|共|了|个|的|喝|晚上|夜里',
  ),
  _Spec(
    sleepP: _w('सोया|सोयी|सोई|सोए|नींद|सोता|सोती'),
    waterP: _w('पानी'),
    incomeP: _w('वेतन|तनख्वाह|तनख़्वाह|सैलरी|कमाई|आमदनी|आय'),
    hour: 'घंटे|घंटा|घण्टे|घण्टा|घंटों|h|hrs?',
    minute: 'मिनट',
    ml: 'ml|एमएल|मिलीलीटर',
    liter: 'लीटर|liters?|litres?',
    glass: 'गिलास',
    context: 'मैंने|मैं|आज|कल|रात|लगभग|करीब|पिया|पीया|पी|ली|लिया|के|लिए|कुल',
  ),
  _Spec(
    sleepP: _w('نمت|نام|نمنا|نوم|النوم'),
    waterP: _w('الماء|ماء|المياه|مياه'),
    incomeP: _w('راتبي|الراتب|راتب|الدخل|دخلي|إيرادات|إيراد|معاش'),
    hour: 'ساعات|ساعة|ساعه|h',
    minute: 'دقيقة|دقائق|دقيقه',
    ml: 'ml|مل|مليلتر',
    liter: 'لترات|لتر',
    glass: 'أكواب|اكواب|كوب|كأس',
    context:
        'أنا|اليوم|أمس|البارحة|حوالي|تقريبا|تقريباً|شربت|الليلة|ليلة|لمدة|'
        'مساء|الليل',
  ),
];

String _join(Iterable<String> patterns) =>
    patterns.map((p) => '(?:$p)').join('|');

/// Gelir / uyku / su sözcük kalıpları (TR/EN dışı 12 dil, birleşik).
final String quickCaptureSleepPattern = _join(_specs.map((s) => s.sleepP));
final RegExp quickCaptureIncomeWords = RegExp(
  _join(_specs.map((s) => s.incomeP)),
  caseSensitive: false,
);
final RegExp quickCaptureWaterWords = RegExp(
  _join(_specs.map((s) => s.waterP)),
  caseSensitive: false,
);

/// Gelir de olabilen, başka anlamı da olan sözcükler: pt tekil "vencimento"
/// (vade tarihi ya da maaş), ko "수입" (gelir ya da ithalat). Ne gelir ne gider
/// sayılır → unknown ("Vencimento 1200 €" gider olarak kaydedilmez).
final RegExp quickCaptureAmbiguousIncomeWords = RegExp(
  '(?<![$_lt])(?:vencimento|수입(?:이|을|은)?)(?![$_lt])',
  caseSensitive: false,
);

/// Metinde bu dillerden birinin uyku sözcüğü varsa `matched`; süre dakika
/// (`minutes`), birimsiz tek sayıda null, tanınmayan bağlamda NaN.
({bool matched, double? minutes}) quickCaptureSleepMinutes(String raw) {
  var matched = false;
  for (final s in _specs) {
    if (!s.sleep.hasMatch(raw)) continue;
    matched = true;
    final m = s.sleepMinutes(raw);
    if (m == null || !m.isNaN) return (matched: true, minutes: m);
  }
  return (matched: matched, minutes: matched ? double.nan : null);
}

// Vergi / ödeme sözcükleri: gelir değil, harcama ya da belirsiz.
final _taxPay = RegExp(
  '(?<![$_lt])(?:impôt|impot|impôts|impots|imposto|impostos|impuestos?|'
  'steuer|steuern|pajak|tasse|imposta|imposte|podatek|podatki|podatku|'
  'bezahlt|bezahle|gezahlt|zahlte|pagué|pague|pagado|paguei|pago|pagou|payé|'
  'paye|payer|pagato|pagati|zapłaciłem|zapłaciłam|zapłacone|bayar|dibayar|'
  'membayar|dibayarkan|tax|税金|税|纳税|納税|세금|कर|ضريبة|ضرائب)(?![$_lt])|'
  '支払|払った|付了|支付|지불|भुगतान|دفعت',
  caseSensitive: false,
);
// Para birimi işaretleri/kodları: gelir adımında kalan sözcük sayılmaz.
// 円, 원 ve rmb burada YOK: ayrıştırıcı bunları para birimi saymıyor, profil
// denetimi çalışmaz; kalan sözcük olur → unknown.
final _incomeCurrency = RegExp(
  '(?<![$_lt])(?:tl|try|eur|usd|gbp|chf|pln|brl|jpy|cny|krw|idr|inr|rp|'
  'zł|euros?|dollars?|dolar|dollar)(?![$_lt])|[₺\$€£¥₹₩元]',
  caseSensitive: false,
);
// Ayraçtan sonra 3+ hane: "3.000", "300,000", "1,500", "03.2025". Binlik mi
// ondalık mı belli değil → unknown. Sayıya bitişik çarpan: "3k", "30万".
final _thousands = RegExp(r'\d[.,]\d{3,}');
final _multiplier = RegExp(
  '\\d\\s*(?:[kKmM](?![a-zA-Z])|万|萬|億|亿|千|만|천|억|'
  '(?:juta|jt|ribu|rb|mil|mio|milh|mln|tys|million|milli)[a-z]*)',
  caseSensitive: false,
);
final _incomeContext = RegExp(
  '(?<![$_lt])(?:su|mi|mein|mon|mio)(?![$_lt])',
  caseSensitive: false,
);

// "paguei a renda de maio", "recebi a renda": the rent, and which way it went.
final _rentMoved = RegExp(
  '(?<![$_lt])(?:paguei|pagamos|pagámos|pagou|pagaram|transferi|transferiu|'
  'depositou|recebi|recebemos|caiu|entrou)(?![$_lt])(?=.*(?<![$_lt])renda'
  '(?![$_lt]))|(?<![$_lt])renda(?![$_lt])(?=.*(?<![$_lt])(?:paguei|paga|pagou)'
  '(?![$_lt]))',
  caseSensitive: false,
);

/// [raw] tells of a rent that was paid or received ("renda" in Portugal): no
/// income word then, and a question instead of nothing.
bool quickCaptureRentMoved(String raw) => _rentMoved.hasMatch(raw);

/// 3b gelir adımı: bir gelir sözcüğü, TEK düz sayı ve (isteğe bağlı) para
/// birimi dışında hiçbir şey yoksa tutar; aksi hâlde null (unknown).
double? quickCaptureIncomeAmount(String raw) {
  final numbers = _numbers.allMatches(raw).toList();
  if (numbers.length != 1) return null;
  if (_taxPay.hasMatch(raw) ||
      _thousands.hasMatch(raw) ||
      _multiplier.hasMatch(raw)) {
    return null;
  }
  final remainder = raw
      .replaceAll(quickCaptureIncomeWords, ' ')
      .replaceAll(_numbers, ' ')
      .replaceAll(_incomeCurrency, ' ')
      .replaceAll(_incomeContext, ' ');
  if (remainder.replaceAll(_filler, '').isNotEmpty) return null;
  final v = double.tryParse(numbers.single.group(0)!.replaceAll(',', '.'));
  return v != null && v.isFinite && v > 0 ? v : null;
}

/// Bu dillerden birinin su sözcüğü varsa `matched`; `ml` yalnız sözcük, birim
/// ve bağlam tam tanındığında dolu (aksi hâlde null → unknown).
({bool matched, double? ml}) quickCaptureWaterMilliliters(
  String raw,
  double number,
) {
  var matched = false;
  for (final s in _specs) {
    if (!s.water.hasMatch(raw)) continue;
    matched = true;
    final ml = s.waterMilliliters(raw, number);
    if (ml != null) return (matched: true, ml: ml);
  }
  return (matched: matched, ml: null);
}
