/// L2-067 — a vehicle or a household thing from chat, its warranty date and
/// one maintenance reminder on the right thing ("yeni bir buzdolabı aldım,
/// 2 yıl garantili", "the car's warranty runs until 2027-03-01", "arabanın
/// yağ değişimi 15 Ocak 2027'de"). Kind of the story slice
/// (requests/L2-062.md sections 5 and 8), release off.
///
/// Promises:
/// - One cost: this kind keeps no money at all. What a thing cost, or what
///   its service cost, is the ONE expense proposal of the same words (it is
///   not replaced here); its link to the thing is the entity link of L2-063
///   ([AssetEntityDirectory]).
/// - The right thing: a warranty date or a reminder goes only to a thing of
///   the owner the words name (its saved name, else its class word with one
///   thing of that class). Two or none: asked, never guessed.
/// - One warranty date per thing (a column of the thing); one open reminder
///   per thing and kind (a second is the same one: keep or replace).
/// - Dates are never guessed: a date with its year, an ISO date, a day and
///   month (the next one) or day words for a reminder; a month without a day
///   is asked. A warranty told in years counts from the purchase day only
///   when the thing is bought in the same words.
/// - Done work, a wish, someone else's thing, a question: no proposal.
library;

import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Kind id of the story slice.
const assetKindId = 'asset';

/// Journal kinds of the asset family of L2-042 (`Kinds042.asset`,
/// `Kinds042.assetReminder`).
const assetJournalKind = 'physical_asset';
const assetReminderJournalKind = 'asset_reminder';

/// What a proposal does.
enum AssetAct { thing, warranty, reminder }

/// Classes of a thing (the `kind` column of the asset table).
const assetClasses = ['vehicle', 'appliance', 'electronics'];

/// Reminder kinds (the `kind` column of the reminder table).
const assetReminderKinds = [
  'oil_change',
  'inspection',
  'tire_seasonal',
  'battery_12v',
  'brake_fluid',
  'service',
];

/// Option of a thing in the 'thing' field.
String assetOptionOf(String id) => 'asset:$id';

// ── Words ────────────────────────────────────────────────────────────────

RegExp _re(String s) => RegExp(s, caseSensitive: false, unicode: true);

/// Class words. Turkish stems take their endings ("arabanın", "aracımın").
const _trTail = r"(?:['’]?\p{L}{0,7})?";
final _classWords = <(RegExp, String)>[
  (
    _re(
      '(?<!\\p{L})(?:araba|ara[çc]|otomobil|motosiklet)$_trTail(?!\\p{L})|'
      r'(?<!\p{L})(?:cars?|vehicles?|motorbikes?|motorcycles?|autos?|wagen|'
      r'fahrzeug(?:e)?|motorrad|coches?|carros?|veh[ií]culos?|motos?)'
      r'(?!\p{L})',
    ),
    'vehicle',
  ),
  (
    _re(
      '(?<!\\p{L})(?:buzdolab|[çc]ama[şs][ıi]r makines|bula[şs][ıi]k '
      'makines|kombi|klima|f[ıi]r[ıi]n)$_trTail(?!\\p{L})|'
      r'(?<!\p{L})(?:fridges?|refrigerators?|washing machines?|'
      r'dishwashers?|ovens?|boilers?|air conditioners?|k[üu]hlschrank|'
      r'waschmaschine|sp[üu]lmaschine|neveras?|lavadoras?|lavavajillas)'
      r'(?!\p{L})',
    ),
    'appliance',
  ),
  (
    _re(
      '(?<!\\p{L})(?:telefon|bilgisayar|televizyon|tablet|laptop|iphone|'
      'ipad|macbook)$_trTail(?!\\p{L})|'
      r'(?<!\p{L})(?:phones?|computers?|tvs?|laptops?|tablets?|handy|'
      r'fernseher|ordenador|port[áa]til|tel[ée]fono|m[óo]vil|televisor)'
      r'(?!\p{L})',
    ),
    'electronics',
  ),
];

/// The words a thing is named by when bought, as written (no ending).
final _bareName = _re(
  r'^(?:araba|araç|otomobil|motosiklet|buzdolabı|çamaşır makinesi|'
  r'bulaşık makinesi|kombi|klima|fırın|telefon|bilgisayar|televizyon|'
  r'tablet|laptop|iphone|ipad|macbook|cars?|vehicles?|motorbikes?|'
  r'motorcycles?|autos?|wagen|fahrzeug|motorrad|coches?|carros?|'
  r'veh[ií]culos?|motos?|fridges?|refrigerators?|washing machines?|'
  r'dishwashers?|ovens?|boilers?|air conditioners?|k[üu]hlschrank|'
  r'waschmaschine|sp[üu]lmaschine|neveras?|lavadoras?|lavavajillas|'
  r'phones?|computers?|tvs?|laptops?|tablets?|handy|fernseher|ordenador|'
  r'port[áa]til|tel[ée]fono|m[óo]vil|televisor)$',
);

/// A purchase already made by the person.
final _bought = _re(
  r'(?<!\p{L})(?:(?:satın )?aldım|aldık|bought|purchased|got (?:a|an|my) new|'
  r'gekauft|compré|compramos)(?!\p{L})',
);

/// A wish, a plan, a sale, a negation, something bought FOR a thing or
/// taken back from a service: no new thing.
final _notBought = _re(
  r'(?<!\p{L})(?:almak|alaca[ğk]|alsam|almadım|almadık|istiyorum|'
  r'd[üu]ş[üu]n[üu]yorum|sattım|için|servisten|tamirden|randevu\p{L}*|'
  r'kiralık|kiraladım|otoparktan|havalimanından|rental|rented|hired|'
  r'picked up|gemietet|alquil\p{L}*|'
  r'want|wanna|will|going to|plan|planning|sold|selling|not|never|no|'
  r"haven't|didn't|for (?:my|the|our)|from (?:the )?(?:service|repair|shop)|"
  r'm[öo]chte|werde|verkauft|nicht|kein\p{L}*|f[üu]r (?:mein|das|den|die)\p{L}*|'
  r'quiero|voy a|vend[íi]|nunca|para (?:mi|el|la))(?!\p{L})',
);

/// A time ago ("3 yıl önce", "two years ago", "vor 3 Jahren"): the day of
/// a purchase is asked, and these years are no warranty.
final _ago = _re(
  r'(?<!\p{L})(?:(?:\d{1,2}|bir|iki|üç|one|two|three|a)\s*'
  r'(?:yıl|sene|ay|hafta|gün|years?|months?|weeks?|days?)\s*'
  r'(?:önce|evvel|ago)|vor\s+\S+\s+(?:jahren?|monaten?|wochen?|tagen?)|'
  r'hace\s+\S+\s+(?:años?|meses?|semanas?|días?))(?!\p{L})',
);

/// Someone else's thing.
final _otherPerson = _re(
  r'(?<!\p{L})(?:(?:annem|babam|eşim|kardeşim|arkadaşım|oğlum|kızım|'
  r'komşum|patronum)\p{L}*|'
  r'(?:my|our) (?:mom|mum|mother|dad|father|wife|husband|brother|sister|'
  r'friend|son|daughter|neighbou?r|boss)|for (?:him|her|them)|'
  r'mein(?:e|er|es|em|en)? (?:mutter|vater|frau|mann|bruder|schwester|'
  r'freund(?:in)?|sohn|tochter|nachbar\p{L}*)|'
  r'mis? (?:madre|padre|esposa|esposo|marido|mujer|hermano|hermana|'
  r'amig[oa]|hij[oa]|vecin[oa]))(?!\p{L})',
);

final _warrantyWord = _re(
  r'(?<!\p{L})(?:garanti\p{L}*|warrant(?:y|ies)|guarantee|garantie|'
  r'garant[ií]a)(?!\p{L})',
);

/// Work already done or sent somewhere: a cost or a repair, not a date of
/// the thing.
final _done = _re(
  r'(?<!\p{L})(?:(?:yap|yaptır|yaptırt|değiştir|değiştirt|gönder|ver|'
  r'götür|tak|taktır|geçir|bırak|ödet|öde)(?:d|t)[ıiuü](?:m|k|n|nız|niz|'
  r'lar|ler)?|yapıldı|yaptırıldı|değiştirildi|değişti|geçti|bitti|'
  r'did|done|had|has been|have been|was|were|changed|replaced|sent|took|'
  r'serviced|paid|gemacht|machen lassen|gewechselt|geschickt|erledigt|'
  r'bezahlt|hice|hicimos|cambié|cambiamos|envié|llevé|pagué)(?!\p{L})',
);

/// The end of a warranty ("…'e kadar", "until", "bis", "hasta").
final _warrantyEnd = _re(
  r'(?<!\p{L})(?:kadar|bitiyor|biter|bitecek|sona|geçerli|until|till|'
  r'expires?|ends?|valid|through|bis|l[äa]uft|endet|g[üu]ltig|hasta|vence|'
  r"termina)(?!\p{L})|^['’]?\p{L}{0,3}\s+kadar",
);

/// The start of a warranty: its date is no end date.
final _warrantyStart = _re(
  r'(?<!\p{L})(?:başla\p{L}*|itibaren|from|since|started|starts|ab|seit|'
  r'desde|empez\p{L}*|on)(?!\p{L})',
);

/// "Garanti" the bank, not a warranty.
final _bank = _re(
  r'(?<!\p{L})garanti(?:\s*(?:bbva|bankas\p{L}*|kart\p{L}*|bonus)|'
  r"['’](?:den|ten|yle|ye|nin))(?!\p{L})",
);

/// Done before ("son muayenesi", "last service", "15 Aralık'taydı").
final _before = _re(
  r'(?<!\p{L})(?:son|last|previous|letzte\p{L}*|vorige\p{L}*|[úu]ltim[oa])'
  r"(?!\p{L})|['’]?(?:t|d)[ae]yd[ıi](?!\p{L})|(?:fixed|repaired|repariert|"
  r'arregl[ée]|tamir ettirdim|tamir ettim)(?!\p{L})',
);

/// A part or an accessory bought for a thing ("telefon kılıfı", "phone
/// case"): no new thing.
final _accessory = _re(
  r'^\s*(?:kılıf\p{L}*|çanta\p{L}*|lastiğ\p{L}*|lastik\p{L}*|şarj\p{L}*|'
  r'ekran\p{L}*|kablo\p{L}*|aksesuar\p{L}*|parça\p{L}*|case|cover|bag|'
  r'charger|cable|screen|tyres?|tires?|parts?|stand|h[üu]lle|tasche|'
  r'ladeger[äa]t|kabel|reifen|funda|cargador|bolsa|neum[áa]ticos)(?!\p{L})',
);

final _remindWord = _re(
  r'(?<!\p{L})(?:hatırlat\p{L}*|remind\p{L}*|erinner\p{L}*|'
  r'recu[ée]rda\p{L}*|recordar\p{L}*)(?!\p{L})',
);

/// Reminder words. Those of the first list name a vehicle by themselves;
/// the others need a class word.
final _vehicleWork = <(RegExp, String)>[
  (
    _re(
      r'(?<!\p{L})(?:yağ değişim\p{L}*|oil change|[öo]lwechsel|'
      r'cambio de aceite)(?!\p{L})',
    ),
    'oil_change',
  ),
  (
    _re(
      r'(?<!\p{L})(?:araç muayene\p{L}*|tüv|mot|itv|hauptuntersuchung)'
      r'(?!\p{L})',
    ),
    'inspection',
  ),
  (
    _re(
      r'(?<!\p{L})(?:lastik değişim\p{L}*|kış lastiğ\p{L}*|yaz lastiğ\p{L}*|'
      r'tire change|tyre change|winter tires|reifenwechsel|'
      r'cambio de neum[áa]ticos)(?!\p{L})',
    ),
    'tire_seasonal',
  ),
  (
    _re(
      r'(?<!\p{L})(?:fren hidroli\p{L}*|brake fluid|bremsfl[üu]ssigkeit|'
      r'l[íi]quido de frenos)(?!\p{L})',
    ),
    'brake_fluid',
  ),
];
final _classWork = <(RegExp, String)>[
  (
    _re(r'(?<!\p{L})(?:muayene\p{L}*|inspection|inspektion)(?!\p{L})'),
    'inspection',
  ),
  (
    _re(r'(?<!\p{L})(?:akü\p{L}*|battery|batterie|bater[íi]a)(?!\p{L})'),
    'battery_12v',
  ),
  (
    _re(
      r'(?<!\p{L})(?:bakım\p{L}*|servis\p{L}*|service|servicing|'
      r'maintenance|wartung|mantenimiento|revisi[óo]n)(?!\p{L})',
    ),
    'service',
  ),
];

/// A warranty told in years ("2 yıl garantili", "two-year warranty").
final _years = _re(
  r'(?<!\p{L}|\d)(\d{1,2}|bir|iki|üç|beş|one|two|three|five|ein|zwei|drei|'
  r'fünf|un|dos|tres|cinco)[\s-]*(?:yıl\p{L}*|sene\p{L}*|years?|jahre?n?|'
  r'años?)(?!\p{L})',
);
const _yearWords = {
  'bir': 1, 'iki': 2, 'üç': 3, 'beş': 5, 'one': 1, 'two': 2, 'three': 3, //
  'five': 5, 'ein': 1, 'zwei': 2, 'drei': 3, 'fünf': 5, 'un': 1, 'dos': 2,
  'tres': 3, 'cinco': 5,
};

/// Tomorrow, not a greeting or a part of the day.
final _tomorrow = _re(
  r'(?<!guten\s|gute\s|am\s|la\s|esta\s|\p{L})(?:yarın|tomorrow|morgen|mañana)'
  r'(?!\p{L})',
);

/// Kilometres a reminder is due at ("15.000 km'de", "at 60,000 km").
final _km = _re(
  r'(?<![\d.,])(\d{1,3}(?:[.,]\d{3})+|\d{1,7})\s*(?:bin\s*)?'
  r'(?:km|kilometre|kilometer|kil[óo]metros?)(?!\p{L})',
);

const _months = <String, int>{
  'ocak': 1, 'şubat': 2, 'mart': 3, 'nisan': 4, 'mayıs': 5, 'haziran': 6, //
  'temmuz': 7, 'ağustos': 8, 'eylül': 9, 'ekim': 10, 'kasım': 11,
  'aralık': 12, 'january': 1, 'february': 2, 'march': 3, 'april': 4,
  'may': 5, 'june': 6, 'july': 7, 'august': 8, 'september': 9,
  'october': 10, 'november': 11, 'december': 12, 'januar': 1, 'februar': 2,
  'märz': 3, 'mai': 5, 'juni': 6, 'juli': 7, 'oktober': 10, 'dezember': 12,
  'enero': 1, 'febrero': 2, 'marzo': 3, 'abril': 4, 'mayo': 5, 'junio': 6,
  'julio': 7, 'agosto': 8, 'septiembre': 9, 'setiembre': 9, 'octubre': 10,
  'noviembre': 11, 'diciembre': 12,
};
final _monthOf = {for (final e in _months.entries) _fold(e.key): e.value};
final _monthAlt =
    (_months.keys.toList()..sort((a, b) => b.length.compareTo(a.length))).join(
      '|',
    );

final _iso = RegExp(r'(?<!\d)(\d{4})-(\d{1,2})-(\d{1,2})(?!\d)');
final _numeric = RegExp(
  r'(?<![\d.,/])(\d{1,2})([./-])(\d{1,2})\2(\d{4})(?![\d])',
);
final _dayMonthYear = _re(
  '(?<!\\d)(\\d{1,2})\\.?\\s+(?:de\\s+)?($_monthAlt)(?!\\p{L})'
  '(?:\\s*,?\\s*(?:de\\s+)?(\\d{4})(?!\\d))?',
);
final _monthDayYear = _re(
  '(?<!\\p{L})($_monthAlt)\\s+(\\d{1,2})(?:st|nd|rd|th)?(?!\\d)'
  '(?:\\s*,?\\s*(\\d{4})(?!\\d))?',
);
final _monthYear = _re('(?<!\\p{L})($_monthAlt)\\s+(\\d{4})(?!\\d)');
final _yearOnly = RegExp(r'(?<![\d.,/-])(20\d{2})(?![\d./-])');

/// A date in [text]: (day or null when asked, start, end, from words only).
/// [needYear]: a day and month without a year is asked (a warranty).
(DateTime?, int, int)? _dateIn(
  String text,
  DateTime today, {
  required bool needYear,
  required bool? dayFirst,
}) {
  DateTime? real(int y, int m, int d) {
    final t = DateTime(y, m, d);
    return t.year == y && t.month == m && t.day == d ? t : null;
  }

  final iso = _iso.firstMatch(text);
  if (iso != null) {
    return (
      real(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      ),
      iso.start,
      iso.end,
    );
  }
  final n = _numeric.firstMatch(text);
  if (n != null) {
    final a = int.parse(n.group(1)!), b = int.parse(n.group(3)!);
    final y = int.parse(n.group(4)!);
    // Which number is the day is told by the region; two readings: asked.
    final first =
        dayFirst ?? (a == b || a > 12 ? true : (b > 12 ? false : null));
    if (first == null) return (null, n.start, n.end);
    return (first ? real(y, b, a) : real(y, a, b), n.start, n.end);
  }
  final dmy = _dayMonthYear.firstMatch(text);
  final mdy = _monthDayYear.firstMatch(text);
  final m = dmy ?? mdy;
  if (m != null) {
    final dayPart = dmy != null ? dmy.group(1)! : mdy!.group(2)!;
    final month = _monthOf[_fold(dmy != null ? dmy.group(2)! : mdy!.group(1)!)];
    final yearPart = m.group(3);
    final day = int.parse(dayPart);
    if (month == null) return (null, m.start, m.end);
    if (yearPart != null) {
      return (real(int.parse(yearPart), month, day), m.start, m.end);
    }
    if (needYear) return (null, m.start, m.end);
    // The next such day after today.
    var t = real(today.year, month, day);
    if (t != null && t == today) return (null, m.start, m.end);
    if (t != null && !t.isAfter(today)) t = real(today.year + 1, month, day);
    return (t, m.start, m.end);
  }
  final my = _monthYear.firstMatch(text) ?? _yearOnly.firstMatch(text);
  if (my != null) return (null, my.start, my.end);
  return null;
}

String _fold(String s) {
  final b = StringBuffer();
  for (final r in s.split('')) {
    b.write(switch (r) {
      'I' || 'İ' || 'ı' => 'i',
      _ => r.toLowerCase().length == 1 ? r.toLowerCase() : r,
    });
  }
  return b.toString();
}

/// The key two names of one thing share (case, the letter i, spaces).
String assetNameKey(String name) =>
    _fold(name.trim()).replaceAll(RegExp(r'\s+'), ' ');

/// Where [name] stands in [words] as a whole word, or with an ending after
/// an apostrophe, or (four letters and more) with a Turkish ending.
(int, int)? _nameIn(String words, String name) {
  final low = _fold(words), n = _fold(name.trim());
  if (n.length < 2) return null;
  var from = 0;
  while (true) {
    final at = low.indexOf(n, from);
    if (at < 0) return null;
    final end = at + n.length;
    final before = at == 0 || !_letter(low[at - 1]);
    final after =
        end >= low.length ||
        !_letter(low[end]) ||
        (n.length >= 4 &&
            RegExp(
              r"^\p{L}{1,7}(?!\p{L})",
              unicode: true,
            ).hasMatch(low.substring(end)));
    if (before && after) return (at, end);
    from = at + 1;
  }
}

bool _letter(String c) => RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(c);

/// Bounds of the sentence of [part] in the story.
(int, int) _sentenceSpan(StoryPart part, StoryContext ctx) {
  final text = ctx.input.text;
  final digit = RegExp(r'\d');
  // A dot between two digits ("01.03.2027", "15.000") ends no sentence.
  bool ends(int i) =>
      '.!?\n'.contains(text[i]) &&
      !(text[i] == '.' &&
          i > 0 &&
          i + 1 < text.length &&
          digit.hasMatch(text[i - 1]) &&
          digit.hasMatch(text[i + 1]));
  var s = part.start, e = part.start + part.text.length;
  while (s > 0 && !ends(s - 1)) {
    s--;
  }
  while (e < text.length && !ends(e)) {
    e++;
  }
  return (s, e);
}

// ── Proposal ─────────────────────────────────────────────────────────────

class AssetProposal extends Proposal {
  const AssetProposal({
    required this.act,
    required this.partIndex,
    required this.span,
    required this.fields,
    required this.words,
    required this.wordsAt,
    this.thingClass,
    this.classSpan,
    this.prepared = false,
  });

  final AssetAct act;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  @override
  final List<SourcedField> fields;

  /// The sentence the proposal read and where it starts in the story: the
  /// saved names of things are looked for in it.
  final String words;
  final int wordsAt;

  /// The class its words name ('vehicle', ...) and where; null = none.
  final String? thingClass;
  final SourceSpan? classSpan;

  /// The owner's things were read for the 'thing' field.
  final bool prepared;

  @override
  String get kindId => assetKindId;

  String? _s(String key) {
    final v = field(key)?.value;
    return v is String && v.isNotEmpty ? v : null;
  }

  /// Thing: its name and class; warranty and reminder: the saved thing's id.
  String? get name => _s('name');
  String? get thingKind => _s('kind');
  String? get thingId => _s('thing');
  String? get warrantyUntil => _s('warranty');
  String? get purchaseDay => _s('day');
  String? get reminderKind => _s('reminder');
  String? get dueDay => _s('due');
  double? get dueKm {
    final v = field('km')?.value;
    return v is Quantity ? v.value : null;
  }

  AssetProposal _copy({List<SourcedField>? fields, bool? prepared}) =>
      AssetProposal(
        act: act,
        partIndex: partIndex,
        span: span,
        fields: fields ?? this.fields,
        words: words,
        wordsAt: wordsAt,
        thingClass: thingClass,
        classSpan: classSpan,
        prepared: prepared ?? this.prepared,
      );

  @override
  AssetProposal withField(String key, Object? value) {
    var v = value is String ? value.trim() : value;
    if (key == 'thing' && v is String && v.startsWith('asset:')) {
      v = v.substring('asset:'.length);
    }
    if (key == 'km' && v is num) v = Quantity(v.toDouble(), 'km');
    return _copy(fields: fixedFields(fields, key, v));
  }

  /// A copy with the 'thing' field [f] (the prepare step sets it).
  AssetProposal withThing(SourcedField f) => _copy(
    fields: [
      for (final x in fields)
        if (x.key == 'thing') f else x,
    ],
    prepared: true,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'act': act.name,
    for (final f in fields)
      f.key: switch (f.value) {
        final Quantity q => q.value,
        final v => v,
      },
  };
}

// ── Port ─────────────────────────────────────────────────────────────────

/// A thing of the owner as the asset screens read it (not deleted).
class AssetThing {
  const AssetThing({
    required this.id,
    required this.name,
    required this.kind,
    this.warrantyUntil,
  });
  final String id;
  final String name;
  final String kind;
  final String? warrantyUntil;
}

/// An open reminder of a thing of the owner (not deleted).
class AssetDue {
  const AssetDue({
    required this.id,
    required this.assetId,
    required this.kind,
    this.dueDate,
    this.dueKm,
  });
  final String id;
  final String assetId;
  final String kind;
  final String? dueDate;
  final double? dueKm;
}

/// The asset family of L2-042 seen by this kind. The app binds it at start;
/// null = not bound (the writer answers noGate). Every method serves
/// [ownerRef] only and throws for another active owner; the three writes run
/// inside the gate's transaction only.
abstract interface class AssetStoryPort {
  Future<List<AssetThing>> things(String ownerRef);
  Future<List<AssetDue>> reminders(String ownerRef);

  /// A new thing [id]; no cost (the cost is the expense's).
  Future<void> createThing(
    String ownerRef,
    String id, {
    required String name,
    required String kind,
    String? purchaseDate,
    String? warrantyUntil,
  });

  /// The warranty date of the owner's thing [assetId].
  Future<void> setWarranty(String ownerRef, String assetId, String day);

  /// Reminder [row]: a new row, or ([create] false) the due of that row.
  Future<void> putReminder(
    String ownerRef,
    AssetDue row, {
    required bool create,
  });
}

abstract final class AssetStoryPorts {
  static AssetStoryPort? current;
}

/// The thing or reminder changed between the check and the write.
class AssetChanged implements Exception {
  const AssetChanged();
}

// ── Check ────────────────────────────────────────────────────────────────

/// Problems of an asset proposal; the validator and the writer use it.
/// [today]: the day the story was written.
List<FieldProblem> assetProblems(AssetProposal p, DateTime today) {
  final day0 = DateTime(today.year, today.month, today.day);
  final out = <FieldProblem>[];
  for (final f in p.fields) {
    if (!f.hasSource) out.add(FieldProblem(f.key, 'no_source'));
  }
  bool badDay(String key) {
    final f = p.field(key);
    return f != null && !f.asked && parseStoryDay(f.value as String?) == null;
  }

  switch (p.act) {
    case AssetAct.thing:
      out.addAll(
        askedProblems(p, const [
          'name',
          'kind',
          'day',
        ]).where((f) => f.code == 'asked'),
      );
      final n = p.name;
      if (n != null && (n.length < 2 || n.length > 60)) {
        out.add(const FieldProblem('name', 'invalid'));
      }
      if (p.thingKind != null && !assetClasses.contains(p.thingKind)) {
        out.add(const FieldProblem('kind', 'invalid'));
      }
      if (badDay('day')) out.add(const FieldProblem('day', 'invalid'));
      // A warranty field the words opened but no date was found: asked.
      if (p.field('warranty') case final w? when w.asked) {
        out.add(const FieldProblem('warranty', 'asked'));
      }
      if (badDay('warranty')) {
        out.add(const FieldProblem('warranty', 'invalid'));
      }
    case AssetAct.warranty:
      out.addAll(
        askedProblems(p, const [
          'thing',
          'warranty',
        ]).where((f) => f.code == 'asked'),
      );
      if (badDay('warranty')) {
        out.add(const FieldProblem('warranty', 'invalid'));
      }
    case AssetAct.reminder:
      out.addAll(
        askedProblems(p, const [
          'thing',
          'reminder',
        ]).where((f) => f.code == 'asked'),
      );
      if (p.reminderKind != null &&
          !assetReminderKinds.contains(p.reminderKind)) {
        out.add(const FieldProblem('reminder', 'invalid'));
      }
      final due = parseStoryDay(p.dueDay);
      if (badDay('due')) out.add(const FieldProblem('due', 'invalid'));
      if (due != null && !due.isAfter(day0)) {
        out.add(const FieldProblem('due', 'past'));
      }
      final km = p.dueKm;
      if (km != null && (!km.isFinite || km <= 0 || km > 2000000)) {
        out.add(const FieldProblem('km', 'invalid'));
      }
      if (p.dueDay == null && km == null) {
        out.add(const FieldProblem('due', 'asked'));
      }
  }
  // The thing a date or a reminder goes to: none of the owner's.
  if (p.act != AssetAct.thing && p.prepared && p.thingId == null) {
    final f = p.field('thing');
    if (f != null && (f.spec as ChoiceSpec).options.isEmpty) {
      out.add(const FieldProblem('thing', 'none'));
    }
  }
  return out;
}

/// The thing [p]'s words name among [things]: (the field, the candidates).
SourcedField thingFieldOf(AssetProposal p, List<AssetThing> things) {
  // The strip shows the person's own names of the things, never their ids
  // (an option and the saved value both find the name).
  Map<String, String> names(List<AssetThing> c) => {
    for (final t in c) ...{assetOptionOf(t.id): t.name, t.id: t.name},
  };
  SourcedField asked(List<AssetThing> c) => SourcedField(
    key: 'thing',
    spec: ChoiceSpec([for (final t in c) assetOptionOf(t.id)], names: names(c)),
  );
  SourcedField one(AssetThing t, SourceSpan s) => SourcedField(
    key: 'thing',
    spec: ChoiceSpec([assetOptionOf(t.id)], names: names([t])),
    value: t.id,
    span: s,
  );
  // Its saved name first; a name inside a longer found name counts with it.
  final hits = <(AssetThing, int, int)>[];
  final cls0 = p.thingClass;
  for (final t in things) {
    // A name of a thing of another class than the words name is not it.
    if (cls0 != null && t.kind != cls0) continue;
    final at = _nameIn(p.words, t.name);
    if (at != null) hits.add((t, at.$1, at.$2));
  }
  final named = [
    for (final h in hits)
      if (!hits.any(
        (o) => o.$3 - o.$2 > h.$3 - h.$2 && o.$2 <= h.$2 && h.$3 <= o.$3,
      ))
        h,
  ];
  final byKey = <String, List<(AssetThing, int, int)>>{};
  for (final h in named) {
    (byKey[assetNameKey(h.$1.name)] ??= []).add(h);
  }
  if (named.isNotEmpty) {
    if (named.length == 1) {
      final h = named.single;
      return one(h.$1, SourceSpan(p.wordsAt + h.$2, p.wordsAt + h.$3));
    }
    return asked([for (final h in named) h.$1]);
  }
  // Else its class word, with exactly one thing of that class.
  final cls = p.thingClass;
  final ofClass = [
    for (final t in things)
      if (cls != null && t.kind == cls) t,
  ];
  if (ofClass.length == 1 && p.classSpan != null) {
    return one(ofClass.single, p.classSpan!);
  }
  return asked(ofClass.isNotEmpty ? ofClass : things);
}

// ── Writer ───────────────────────────────────────────────────────────────

class AssetWriter implements KindWriter {
  AssetWriter([this._port, this._activeOwner = activeFinanceOwner]);
  final AssetStoryPort? _port;
  final String Function() _activeOwner;
  AssetStoryPort? get port => _port ?? AssetStoryPorts.current;

  KindWriteResult _refused(KindWriteContext c, String why) => KindWriteResult(
    StoryWriteStatus.rejected,
    recordId: c.recordId,
    error: why,
  );

  /// [c] for the record [recordId]; [op] for a change of a saved thing.
  static KindWriteContext _at(
    KindWriteContext c,
    String recordId, [
    WriteOp? op,
  ]) => KindWriteContext(
    ownerRef: c.ownerRef,
    key: c.key,
    recordId: recordId,
    source: c.source,
    occurredAt: c.occurredAt,
    gate: c.gate,
    op: op ?? c.op,
    replaces: c.replaces,
    origin: c.origin,
  );

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = this.port;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! AssetProposal) return _refused(c, 'kind');
    if (_activeOwner() != c.ownerRef) {
      return KindWriteResult(
        StoryWriteStatus.foreignOwner,
        recordId: c.recordId,
      );
    }
    if (assetProblems(p, c.occurredAt.toLocal()).isNotEmpty) {
      return _refused(c, 'invalid');
    }
    final List<AssetThing> things;
    final List<AssetDue> dues;
    try {
      things = await port.things(c.ownerRef);
      dues = await port.reminders(c.ownerRef);
    } on Object catch (e) {
      return KindWriteResult(
        StoryWriteStatus.failed,
        recordId: c.recordId,
        error: e.runtimeType.toString(),
      );
    }
    final update = c.op == WriteOp.update;
    switch (p.act) {
      case AssetAct.thing:
        return _thing(p, c, port, things, update);
      case AssetAct.warranty:
        if (update) return _refused(c, 'replaces');
        final id = p.thingId!;
        if (!things.any((t) => t.id == id)) return _refused(c, 'thing');
        // A change of the saved thing, journaled as one (its undo puts the
        // thing back whole).
        return gatedStoryWrite(
          _at(c, id, WriteOp.update),
          kind: assetJournalKind,
          activeOwner: _activeOwner,
          apply: () async {
            final now = await port.things(c.ownerRef);
            if (!now.any((t) => t.id == id)) throw const AssetChanged();
            await port.setWarranty(c.ownerRef, id, p.warrantyUntil!);
          },
        );
      case AssetAct.reminder:
        return _reminder(p, c, port, things, dues, update);
    }
  }

  Future<KindWriteResult> _thing(
    AssetProposal p,
    KindWriteContext c,
    AssetStoryPort port,
    List<AssetThing> things,
    bool update,
  ) async {
    final key = assetNameKey(p.name!);
    if (update) {
      // Replace of a thing of the same name: only its warranty date.
      final old = things.where((t) => t.id == c.replaces).firstOrNull;
      if (old == null || assetNameKey(old.name) != key) {
        return _refused(c, 'replaces');
      }
      final w = p.warrantyUntil;
      if (w == null) return _refused(c, 'replaces');
      return gatedStoryWrite(
        _at(c, old.id),
        kind: assetJournalKind,
        activeOwner: _activeOwner,
        apply: () async {
          final now = await port.things(c.ownerRef);
          if (!now.any((t) => t.id == old.id)) throw const AssetChanged();
          await port.setWarranty(c.ownerRef, old.id, w);
        },
      );
    }
    bool clash(List<AssetThing> all) =>
        all.any((t) => assetNameKey(t.name) == key && t.id != c.recordId);
    if (clash(things)) return _refused(c, 'exists');
    return gatedStoryWrite(
      c,
      kind: assetJournalKind,
      activeOwner: _activeOwner,
      apply: () async {
        // Again inside the transaction: one thing per name.
        if (clash(await port.things(c.ownerRef))) throw const AssetChanged();
        await port.createThing(
          c.ownerRef,
          c.recordId,
          name: p.name!,
          kind: p.thingKind!,
          purchaseDate: p.purchaseDay,
          warrantyUntil: p.warrantyUntil,
        );
      },
    );
  }

  Future<KindWriteResult> _reminder(
    AssetProposal p,
    KindWriteContext c,
    AssetStoryPort port,
    List<AssetThing> things,
    List<AssetDue> dues,
    bool update,
  ) async {
    final asset = p.thingId!;
    final kind = p.reminderKind!;
    if (!things.any((t) => t.id == asset)) return _refused(c, 'thing');
    bool same(AssetDue d) => d.assetId == asset && d.kind == kind;
    final row = AssetDue(
      id: update ? (c.replaces ?? '') : c.recordId,
      assetId: asset,
      kind: kind,
      dueDate: p.dueDay,
      dueKm: p.dueKm,
    );
    if (update) {
      final old = dues.where((d) => d.id == c.replaces).firstOrNull;
      if (old == null || !same(old)) return _refused(c, 'replaces');
    } else if (dues.any((d) => same(d) && d.id != c.recordId)) {
      return _refused(c, 'exists');
    }
    return gatedStoryWrite(
      _at(c, row.id),
      kind: assetReminderJournalKind,
      activeOwner: _activeOwner,
      apply: () async {
        final nowThings = await port.things(c.ownerRef);
        final nowDues = await port.reminders(c.ownerRef);
        if (!nowThings.any((t) => t.id == asset)) throw const AssetChanged();
        if (update
            ? !nowDues.any((d) => d.id == row.id && same(d))
            : nowDues.any((d) => same(d) && d.id != row.id)) {
          throw const AssetChanged();
        }
        await port.putReminder(c.ownerRef, row, create: !update);
      },
    );
  }

  /// A thing, a date or a reminder makes no movement: nothing derived.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// How many things and open reminders the owner has.
class AssetCountTotal implements KindTotal {
  AssetCountTotal([this._port]);
  final AssetStoryPort? _port;

  @override
  String get key => 'assets.count';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? AssetStoryPorts.current;
    if (port == null) return const {};
    return {
      'things': (await port.things(q.ownerRef)).length,
      'reminders': (await port.reminders(q.ownerRef)).length,
    };
  }
}

// ── Entity link of the cost (L2-063) ─────────────────────────────────────

/// The owner's people and accounts ([inner]) and their things, so the ONE
/// expense of a thing's cost carries the thing as its entity
/// ([EntityKind.thing]). Bound at start by `bindAssetStory` around the
/// directory bound before it. [kind] is for tests only; the app passes none.
class AssetEntityDirectory implements EntityDirectory {
  AssetEntityDirectory(this._inner, {this._port, EntityKind? kind})
    : _kind = kind ?? EntityKind.thing;
  final EntityDirectory? _inner;
  final AssetStoryPort? _port;
  final EntityKind _kind;

  /// True when it wraps another asset directory (a start that wrapped
  /// twice); tests only.
  bool get wrapsAsset => _inner is AssetEntityDirectory;

  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async {
    final inner = await _inner?.entitiesOf(ownerRef) ?? const <EntityRef>[];
    final port = _port ?? AssetStoryPorts.current;
    if (port == null) return inner;
    return [
      ...inner,
      for (final t in await port.things(ownerRef))
        EntityRef(kind: _kind, id: t.id, label: t.name),
    ];
  }
}

// ── Kind ─────────────────────────────────────────────────────────────────

class AssetKind
    implements StoryKind, KindDuplicates, KindDaylessTwins, KindPrepare {
  AssetKind({
    AssetStoryPort? port,
    String Function() activeOwner = activeFinanceOwner,
  }) : _port = port,
       writer = AssetWriter(port, activeOwner),
       totals = [AssetCountTotal(port)];

  final AssetStoryPort? _port;
  AssetStoryPort? get _bound => _port ?? AssetStoryPorts.current;

  @override
  String get id => assetKindId;
  @override
  int get version => 1;
  @override
  KindRelease get release => KindRelease.off;

  /// "arabanın bakımını hatırlat" is routed as a plan, "buzdolabı aldım" as
  /// a record; a wish is no purchase ([_notBought]) whatever its route.
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.record,
    MessageRoute.plan,
  };

  /// The cost stays the expense's: nothing is replaced.
  @override
  Set<String> get replaces => const {};
  @override
  final KindWriter writer;
  @override
  final List<KindTotal> totals;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    if (part.start < 0) return const [];
    final story = ctx.input.text;
    final (sFrom, sTo) = _sentenceSpan(part, ctx);
    final sentence = story.substring(sFrom, sTo);
    // Only the part's own sentence is read once: the first part in it.
    if (sentence.contains('?') || _otherPerson.hasMatch(sentence)) {
      return const [];
    }
    final first = ctx.parts.where((x) => x.start >= sFrom && x.start < sTo);
    if (first.isNotEmpty && first.first.index != part.index) return const [];
    SourceSpan at(int s, int e) => SourceSpan(sFrom + s, sFrom + e);

    // Its class word; two classes in one sentence: whose date is not told.
    String? cls;
    RegExpMatch? clsAt;
    var classes = 0;
    for (final (re, k) in _classWords) {
      final m = re.firstMatch(sentence);
      if (m != null) {
        classes++;
        if (clsAt == null || m.start < clsAt.start) {
          cls = k;
          clsAt = m;
        }
      }
    }
    if (classes > 1) return const [];
    final classSpan = clsAt == null ? null : at(clsAt.start, clsAt.end);
    final today = DateTime(
      ctx.input.writtenAt.year,
      ctx.input.writtenAt.month,
      ctx.input.writtenAt.day,
    );

    AssetProposal make(
      AssetAct act,
      List<SourcedField> fields, {
      String? impliedClass,
      SourceSpan? impliedSpan,
    }) {
      final spans = [?classSpan, for (final f in fields) ?f.span];
      final s = spans.isEmpty
          ? SourceSpan(sFrom, sTo)
          : SourceSpan(
              spans.map((x) => x.start).reduce((a, b) => a < b ? a : b),
              spans.map((x) => x.end).reduce((a, b) => a > b ? a : b),
            );
      return AssetProposal(
        act: act,
        partIndex: part.index,
        span: s,
        fields: fields,
        words: sentence,
        wordsAt: sFrom,
        thingClass: cls ?? impliedClass,
        classSpan: classSpan ?? impliedSpan,
      );
    }

    const thingAsked = SourcedField(key: 'thing', spec: ChoiceSpec([]));
    final warranty = _bank.hasMatch(sentence)
        ? null
        : _warrantyWord.firstMatch(sentence);
    final done = _done.hasMatch(sentence) || _before.hasMatch(sentence);

    // 1. A thing bought now ("yeni bir buzdolabı aldım").
    if (clsAt != null &&
        !_accessory.hasMatch(sentence.substring(clsAt.end)) &&
        _bought.hasMatch(sentence) &&
        !_notBought.hasMatch(sentence)) {
      final token = clsAt.group(0)!;
      final bare = _bareName.hasMatch(token);
      final fields = <SourcedField>[
        SourcedField(
          key: 'name',
          spec: const TextSpec(maxLength: 60),
          value: bare ? token : null,
          span: bare ? classSpan : null,
          checkFields: bare ? const {SourceField.type} : const {},
        ),
        SourcedField(
          key: 'kind',
          spec: const ChoiceSpec(assetClasses),
          value: cls,
          span: classSpan,
        ),
      ];
      // Purchase day: a day the words name, else the day of the story. The
      // warranty words and their date are no purchase day.
      final said = ctx.dayOf(
        warranty != null && warranty.start > clsAt.start
            ? sentence.substring(0, warranty.start)
            : sentence,
      );
      // A day it cannot read, or one after today: asked.
      final DateTime? buy =
          said.open ||
              said.elsewhere && said.date == null ||
              _ago.hasMatch(sentence) && said.date == null
          ? null
          : said.date == null
          ? today
          : (!said.date!.isAfter(today) ? said.date : null);
      fields.add(
        SourcedField(
          key: 'day',
          spec: const DaySpec(),
          value: buy == null ? null : storyDay(buy),
          span: null,
          conversion: SourceConversion.dayWords,
          checkFields: const {SourceField.day},
        ),
      );
      if (warranty != null) {
        fields.add(_warrantyField(sentence, sFrom, warranty, today, ctx, buy));
      }
      return [make(AssetAct.thing, fields)];
    }
    if (_bought.hasMatch(sentence) || _notBought.hasMatch(sentence)) {
      return const [];
    }

    // 2. A warranty date of a thing ("buzdolabının garantisi 2027-03-01'e
    //    kadar"); done work ("garantiye gönderdim") is a repair.
    if (warranty != null) {
      if (clsAt == null || done) return const [];
      return [
        make(AssetAct.warranty, [
          thingAsked,
          _warrantyField(sentence, sFrom, warranty, today, ctx, null),
        ]),
      ];
    }

    // 3. A maintenance reminder; done work is the expense's cost.
    if (done) return const [];
    (RegExpMatch, String)? work;
    var ofVehicle = false;
    for (final (re, k) in _vehicleWork) {
      final m = re.firstMatch(sentence);
      if (m != null && (work == null || m.start < work.$1.start)) {
        work = (m, k);
        ofVehicle = true;
      }
    }
    if (work != null && cls != null && cls != 'vehicle') return const [];
    if (work == null && clsAt != null) {
      for (final (re, k) in _classWork) {
        final m = re.firstMatch(sentence);
        if (m != null) {
          // A battery of a phone or a laptop is no car battery.
          if (k == 'battery_12v' && cls != 'vehicle') continue;
          work = (m, k);
          break;
        }
      }
    }
    if (work == null) return const [];
    final dueText = sentence;
    final d = _dateIn(
      dueText,
      today,
      needYear: false,
      dayFirst: ctx.input.dayFirst,
    );
    SourcedField due;
    var dayTold = d != null;
    if (d != null) {
      due = SourcedField(
        key: 'due',
        spec: const DaySpec(),
        value: d.$1 == null ? null : storyDay(d.$1!),
        span: d.$1 == null ? null : at(d.$2, d.$3),
        checkFields: const {SourceField.day},
      );
    } else {
      // "Tomorrow" is read here ("Guten Morgen", "por la mañana" are no
      // day); other day words ("cuma", "next Friday") leave the day asked.
      final tm = _tomorrow.firstMatch(sentence);
      final said = ctx.dayOf(sentence);
      dayTold = tm != null || said.mentioned;
      due = SourcedField(
        key: 'due',
        spec: const DaySpec(),
        value: tm == null
            ? null
            : storyDay(DateTime(today.year, today.month, today.day + 1)),
        span: tm == null ? null : at(tm.start, tm.end),
        conversion: tm == null
            ? SourceConversion.asWritten
            : SourceConversion.dayWords,
        checkFields: const {SourceField.day},
      );
    }
    final km = _km.firstMatch(sentence);
    double? kmValue;
    // A distance from now ("10.000 km sonra", "in 5,000 km", "every
    // 10,000 km") is no reading of the odometer: the due is asked.
    // A reading only when told as the point it is due at ("15.000 km'de",
    // "at 60,000 km", "bei 60.000 km", "a los 60.000 km"); anything else
    // ("km'de bir", "kaldı", "daha", "after", "noch", "en") is asked.
    final at0 =
        km != null &&
        (RegExp(
              r"^['’]?\s*(?:de|da|te|ta)(?!\s*bir)(?!\p{L})",
              caseSensitive: false,
              unicode: true,
            ).hasMatch(sentence.substring(km.end)) ||
            RegExp(
              r'(?:\bat|bei|a los|al llegar a)\s+$',
              caseSensitive: false,
              unicode: true,
            ).hasMatch(sentence.substring(0, km.start)));
    final relative =
        km != null &&
        (!at0 ||
            (RegExp(
                  r"^\S*\s*(?:sonra|later|from now|more|mehr|später|después|más)",
                  caseSensitive: false,
                  unicode: true,
                ).hasMatch(sentence.substring(km.end)) ||
                RegExp(
                  r'(?:\bin|every|each|her|alle|in|cada|dentro de)\s+$',
                  caseSensitive: false,
                  unicode: true,
                ).hasMatch(sentence.substring(0, km.start)) ||
                RegExp(
                  r'(?<!\p{L})(?:kaldı|daha|after|noch|en|is at)',
                  caseSensitive: false,
                  unicode: true,
                ).hasMatch(sentence)));
    if (relative) dayTold = true;
    if (km != null && !relative) {
      final digits = km.group(1)!.replaceAll(RegExp(r'[.,]'), '');
      final thousand = RegExp(
        r'bin',
        caseSensitive: false,
      ).hasMatch(km.group(0)!);
      kmValue = (int.tryParse(digits) ?? 0) * (thousand ? 1000.0 : 1.0);
    }
    // Neither a day nor a distance and no word to remind: not a reminder.
    if (!dayTold && kmValue == null && !_remindWord.hasMatch(sentence)) {
      return const [];
    }
    return [
      make(
        AssetAct.reminder,
        [
          thingAsked,
          SourcedField(
            key: 'reminder',
            spec: const ChoiceSpec(assetReminderKinds),
            value: work.$2,
            span: at(work.$1.start, work.$1.end),
          ),
          due,
          if (kmValue != null && kmValue > 0)
            SourcedField(
              key: 'km',
              spec: const QuantitySpec(['km']),
              value: Quantity(kmValue, 'km'),
              span: at(km!.start, km.start + km.group(1)!.length),
              conversion: km.group(0)!.toLowerCase().contains('bin')
                  ? SourceConversion.wordsToNumber
                  : SourceConversion.asWritten,
            ),
        ],
        // An oil change names a vehicle by itself: with one vehicle, that one.
        impliedClass: ofVehicle ? 'vehicle' : null,
        impliedSpan: ofVehicle ? at(work.$1.start, work.$1.end) : null,
      ),
    ];
  }

  /// The warranty date the sentence names; a number of years only beside a
  /// purchase on [bought] (then counted from it).
  SourcedField _warrantyField(
    String sentence,
    int sFrom,
    RegExpMatch word,
    DateTime today,
    StoryContext ctx,
    DateTime? bought,
  ) {
    // Only the words after the warranty word: a purchase date before it is
    // no warranty date.
    final after = sentence.substring(word.end);
    final d0 = _dateIn(
      after,
      today,
      needYear: true,
      dayFirst: ctx.input.dayFirst,
    );
    var d = d0 == null ? null : (d0.$1, word.end + d0.$2, word.end + d0.$3);
    if (d != null) {
      // Only an END date: an end word beside it, or the date right after
      // the warranty word. A start ("başladı", "from") or another date
      // after it (the purchase "on December 15") is asked.
      final gap = sentence.substring(word.end, d.$2);
      final tail = sentence.substring(d.$3);
      final end =
          _warrantyEnd.hasMatch(
            tail.length > 30 ? tail.substring(0, 30) : tail,
          ) ||
          _warrantyEnd.hasMatch(gap);
      final start =
          _warrantyStart.hasMatch(gap) ||
          _warrantyStart.hasMatch(
            tail.length > 30 ? tail.substring(0, 30) : tail,
          );
      final right = RegExp(r'^\s*$').hasMatch(gap);
      if (start || !(end || right)) d = (null, d.$2, d.$3);
    }
    if (d != null) {
      return SourcedField(
        key: 'warranty',
        spec: const DaySpec(),
        value: d.$1 == null ? null : storyDay(d.$1!),
        span: d.$1 == null ? null : SourceSpan(sFrom + d.$2, sFrom + d.$3),
        checkFields: const {SourceField.day},
      );
    }
    // Years right beside the warranty word ("2 yıl garantili", "garantisi
    // 2 yıl", "two-year warranty"), never a time ago.
    final y = _years.allMatches(sentence).where((m) {
      final gap = m.end <= word.start
          ? sentence.substring(m.end, word.start)
          : m.start >= word.end
          ? sentence.substring(word.end, m.start)
          : 'x';
      return RegExp(r'^[\s-]*$').hasMatch(gap) &&
          !RegExp(
            r'^\s*(?:önce|evvel|ago)',
            caseSensitive: false,
          ).hasMatch(sentence.substring(m.end));
    }).firstOrNull;
    if (y != null && bought != null) {
      final w = _fold(y.group(1)!);
      final n = int.tryParse(w) ?? _yearWords[w];
      if (n != null && n > 0 && n <= 30) {
        var end = DateTime(bought.year + n, bought.month, bought.day);
        // 29 February plus years: the last day of February.
        if (end.month != bought.month) end = DateTime(end.year, end.month, 0);
        return SourcedField(
          key: 'warranty',
          spec: const DaySpec(),
          value: storyDay(end),
          span: SourceSpan(sFrom + y.start, sFrom + y.end),
          conversion: SourceConversion.dayWords,
          checkFields: const {SourceField.day},
        );
      }
    }
    return const SourcedField(
      key: 'warranty',
      spec: DaySpec(),
      checkFields: {SourceField.day},
    );
  }

  /// Reads the owner's things for the 'thing' field of a date or a
  /// reminder; a thing the person already chose stays.
  @override
  Future<Proposal> prepare(Proposal p, String ownerRef) async {
    if (p is! AssetProposal || p.act == AssetAct.thing) return p;
    final f = p.field('thing');
    if (f != null && f.conversion == SourceConversion.confirmed) return p;
    final port = _bound;
    if (port == null) return p;
    final List<AssetThing> things;
    try {
      things = await port.things(ownerRef);
    } on Object {
      return p;
    }
    return p.withThing(thingFieldOf(p, things));
  }

  @override
  ModelRow toModelRow(Proposal p) =>
      ModelRow(names: namesOf(p, const ['name']), checkDay: false);

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) =>
      p is AssetProposal
      ? assetProblems(p, ctx.input.writtenAt)
      : const [FieldProblem('kind', 'other')];

  /// The model path gives no thing: it is read from the words only.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;

  // ── One thing per name, one reminder per thing and kind ───────────────

  /// recordId -> what [same] compares (read by [existingOn]).
  final _known = <String, (AssetAct, String, String)>{};

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _bound;
    if (port == null) return const [];
    final things = await port.things(ownerRef);
    // Only what this owner has now; nothing of an earlier read stays.
    _known.clear();
    final names = {for (final t in things) t.id: t.name};
    final out = <ExistingRecord>[];
    for (final t in things) {
      _known[t.id] = (AssetAct.thing, t.id, assetNameKey(t.name));
      out.add(
        ExistingRecord(
          recordId: t.id,
          kindId: assetKindId,
          summary: [t.name, t.kind, ?t.warrantyUntil].join(' · '),
        ),
      );
    }
    for (final d in await port.reminders(ownerRef)) {
      final n = names[d.assetId];
      if (n == null) continue;
      _known[d.id] = (AssetAct.reminder, d.assetId, d.kind);
      out.add(
        ExistingRecord(
          recordId: d.id,
          kindId: assetKindId,
          summary: [
            n,
            d.kind,
            ?d.dueDate,
            if (d.dueKm != null) '${d.dueKm!.round()} km',
          ].join(' · '),
        ),
      );
    }
    return out;
  }

  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! AssetProposal || e.kindId != assetKindId) return false;
    final k = _known[e.recordId];
    if (k == null) return false;
    return switch (p.act) {
      AssetAct.thing =>
        k.$1 == AssetAct.thing &&
            p.name != null &&
            k.$3 == assetNameKey(p.name!),
      AssetAct.reminder =>
        k.$1 == AssetAct.reminder &&
            p.thingId == k.$2 &&
            p.reminderKind == k.$3,
      AssetAct.warranty => false,
    };
  }

  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is! AssetProposal || b is! AssetProposal || a.act != b.act) {
      return false;
    }
    return switch (a.act) {
      AssetAct.thing =>
        a.name != null &&
            b.name != null &&
            assetNameKey(a.name!) == assetNameKey(b.name!),
      AssetAct.warranty => a.thingId != null && a.thingId == b.thingId,
      AssetAct.reminder =>
        a.thingId != null &&
            a.thingId == b.thingId &&
            a.reminderKind == b.reminderKind,
    };
  }
}
