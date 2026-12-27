/// L2-080 — how a correction of ONE value is said, per language, from the
/// first word to the last. A sentence that is not one of these shapes gives no
/// value: a word nobody foresaw refuses, it is never skipped.
///
/// The reader puts marks for what it knows: the record's name, the day that
/// tells which record, the period it holds, and each amount.
library;

const kSaidName = '';
const kSaidDay = '';
const kSaidPeriod = '';

/// Behind an amount in the Turkish "from" case ("5 liradan").
const kSaidFrom = '';

/// The first amount's mark; the next ones follow.
const kSaidValue = 0xE100;

const _v = '[-]';
const _n = kSaidName;
const _d = kSaidDay;

/// [before] and [after] the record's name, [end] behind the new value. The old
/// value may stand at `was` (before the name), `old` and `not`.
RegExp _shape({
  required String words,
  required String between,
  String end = '',
  String gap = r'\s+',
}) => RegExp(
  '^(?:(?:$words|$_d(?:[\'’]s)?|(?<was>$_v))$gap)*$_n'
  '(?:$between)(?:(?<to>$_v)(?:\\s*$kSaidPeriod)?|(?<date>$_d))'
  '(?:$end)[\\s.!。！]*\$',
  unicode: true,
  caseSensitive: false,
);

/// What an English sentence calls a record or its value.
const _enNoun =
    'price|amount|cost|value|entry|record|expense|session|workout|'
    'subscription|budget|goal|target|warranty|plan|bill';

/// By language: the whole sentence.
final correctionShapes = <String, RegExp>{
  'en': _shape(
    words:
        'please|pls|(?:can|could)\\s+you|change|correct|fix|update|edit|make|'
        'set|the|my|this|that|(?:$_enNoun)(?:\\s+(?:of|for))?',
    between:
        "(?:['’]s)?(?:\\s+$_d)?(?:\\s+(?:$_enNoun))?(?:\\s+$_d)?"
        '(?:\\s+from\\s+(?<old>$_v))?'
        // "make the coffee 3" needs no "to", "change the coffee 3" is open.
        '(?:\\s+(?:to|into)\\s+|\\s*[:=]\\s*|'
        '(?<=^(?:[^.,;]*\\s)?(?:make|set)\\s[^.,;]*)\\s+)',
    end:
        '(?:\\s*[,;]?\\s*(?:and\\s+)?(?:not|instead\\s+of)\\s+(?<not>$_v))?'
        '(?:\\s*,?\\s*(?:please|pls|thanks|thank\\s+you|thx|ok|okay))?',
  ),
  'tr': _shape(
    words: 'lütfen|lutfen|şu|su|bu|benim|bugünkü|bugunku',
    between:
        "(?:['’]?(?:y?[ıiuü]|[ıiuü]?m[ıiuü]?|n?[ıiuü]n[ıiuü]?))?(?:\\s+$_d)?"
        '(?:\\s+(?:kayd|fiyat|tutar|ücret|ucret|miktar|harcama|masraf|'
        'aboneli[ğg]|süre|sure|seans|hedef|bütçe|butce|oran|yeme[ğg]|'
        'antrenman)(?:s?[ıiuü]n?|[ıiuü]m)[ıiuü])?(?:\\s+$_d)?'
        '\\s+(?:(?<old>$_v)(?:$kSaidFrom|\\s+de[ğg]il,?)\\s+)?',
    end:
        '(?:\\s+olarak)?\\s+(?:yap(?:ar\\s+m[ıi]s[ıi]n)?|de[ğg]i[şs]tir|'
        'düzelt|duzelt|güncelle|guncelle|ayarla|olsun)'
        '(?:\\s*[,;]?\\s+(?<not>$_v)\\s+de[ğg]il)?'
        '(?:\\s*,?\\s*(?:lütfen|lutfen))?\\??',
  ),
  'de': _shape(
    words:
        'bitte|ändere|ändre|setze|korrigiere|stelle|den|die|das|meine?n?|'
        '(?:preis|betrag|wert)\\s+(?:von|vom|für)',
    between: '(?:\\s+von\\s+(?<old>$_v))?\\s+auf\\s+',
    end: '(?:\\s*,?\\s*(?:nicht|statt)\\s+(?<not>$_v))?(?:\\s*,?\\s*bitte)?',
  ),
  'es': _shape(
    words:
        'por\\s+favor|cambia|corrige|modifica|actualiza|el|la|los|las|mi|'
        '(?:precio|importe|valor)\\s+(?:del?|de\\s+la)',
    between: '(?:\\s+de\\s+(?<old>$_v))?\\s+a\\s+',
    end: '(?:\\s*,?\\s*por\\s+favor)?',
  ),
  'fr': _shape(
    words:
        'change|corrige|modifie|le|la|les|mon|ma|'
        '(?:prix|montant)\\s+(?:du|de\\s+la|de)',
    between: '(?:\\s+de\\s+(?<old>$_v))?\\s+à\\s+',
    end: "(?:\\s*,?\\s*s['’]il\\s+(?:te|vous)\\s+pla[iî]t)?",
  ),
  'it': _shape(
    words:
        'per\\s+favore|cambia|correggi|modifica|il|lo|la|mio|mia|'
        '(?:prezzo|importo)\\s+(?:del|della|di)',
    between: '(?:\\s+da\\s+(?<old>$_v))?\\s+a\\s+',
    end: '(?:\\s*,?\\s*per\\s+favore)?',
  ),
  'pt': _shape(
    words:
        'por\\s+favor|muda|mude|altera|altere|corrige|corrija|o|a|os|as|meu|'
        'minha|(?:preço|valor)\\s+(?:do|da|de)',
    between: '(?:\\s+de\\s+(?<old>$_v))?\\s+para\\s+',
    end: '(?:\\s*,?\\s*por\\s+favor)?',
  ),
  'pl': _shape(
    words: 'proszę|zmień|zmien|popraw|ustaw|mój|moją|moje|cenę|kwotę',
    between: '(?:\\s+z\\s+(?<old>$_v))?\\s+na\\s+',
    end: '(?:\\s*,?\\s*proszę)?',
  ),
  'id': _shape(
    words: 'tolong|ubah|ganti|harga|jumlah',
    between: '(?:\\s+dari\\s+(?<old>$_v))?\\s+(?:menjadi|jadi|ke)\\s+',
  ),
  'ar': _shape(
    words: 'عدل|عدّل|غير|غيّر|صحح|سعر|مبلغ|من\\s+فضلك',
    between: '(?:\\s+من\\s+(?<old>$_v))?\\s+(?:إلى|الى)\\s+',
  ),
  'hi': _shape(
    words: 'कृपया|मेरी|मेरे|मेरा',
    between: '\\s+को\\s+(?:(?<old>$_v)\\s+से\\s+)?',
    end: '\\s+(?:में\\s+)?(?:बदलो|बदलें|बदल\\s+दो|कर\\s+दो|करो|करें)',
  ),
  'ja': _shape(
    words: '私の|の',
    gap: r'\s*',
    between: '\\s*を\\s*(?:(?<old>$_v)\\s*から\\s*)?',
    end:
        '\\s*に\\s*(?:変更|修正)(?:\\s*して(?:ください)?)?|'
        '\\s*に\\s*(?:変えて|直して)(?:ください)?',
  ),
  'ko': _shape(
    words: '내',
    between: '(?:을|를)\\s*(?:(?<old>$_v)\\s*에서\\s*)?',
    end: '\\s*(?:으로|로)\\s*(?:바꿔|변경해|수정해|고쳐)(?:\\s*(?:줘|주세요))?',
  ),
  'zh': _shape(
    words: '请|請|把|将|將|的',
    gap: r'\s*',
    between: '\\s*(?:从\\s*(?<old>$_v)\\s*)?(?:改成|改为|改為|换成|換成)\\s*',
  ),
};

/// Before the old name of a record that gets a new one: the order alone.
bool correctionLead(String lead, String old) {
  final at = lead.toLowerCase().lastIndexOf(old.toLowerCase());
  final words = (at < 0 ? lead : lead.substring(0, at)).trim();
  return _nameLead.hasMatch(words);
}

final _nameLead = RegExp(
  r"^(?:(?:please|pls|(?:can|could)\s+you|change|rename|correct|fix|update|"
  r"edit|the|my|(?:name|title)\s+of|"
  r'lütfen|bitte|ändere|korrigiere|den|die|das|(?:namen|titel)\s+von|'
  r'cambia|corrige|modifica|el|la|(?:nombre|título)\s+del?|'
  r'modifie|renomme|le|(?:nom|titre)\s+(?:du|de)|'
  r'correggi|rinomina|il|(?:nome|titolo)\s+(?:di|del|della)|'
  r'muda|altera|renomeia|o|a|(?:nome|título)\s+(?:do|da|de)|'
  r'zmień|popraw|nazwę|ubah|ganti|nama|بدل|غير|عدل|اسم|把|将|將)(?:\s+|$|(?<=[把将將])))*$',
  unicode: true,
  caseSensitive: false,
);

/// The words call what follows a name: before the old name, or right behind
/// it ("Netflix'in adını ...").
bool correctionNames(String lead, String rest) =>
    RegExp(
      r'(?<!\p{L})(?:rename|name|title|namen|titel|nombre|título|renomme|nom|'
      r'titre|rinomina|nome|titolo|renomeia|nazwę|nama|اسم)(?!\p{L})',
      unicode: true,
      caseSensitive: false,
    ).hasMatch(lead) ||
    RegExp(
      r"^(?:['’]?\p{L}{1,3})?\s+(?:ad[ıi]n[ıi]|ismini|başlığını)\s|"
      r'^\s*(?:का नाम|の名前|の名称|의?\s*이름|的?名字|的?名称)',
      unicode: true,
      caseSensitive: false,
    ).hasMatch(rest);

/// How a language writes thousands; the others leave "1.250" open.
const _dots = {'tr', 'de', 'es', 'it', 'id', 'pt'};
const _commas = {'en', 'ja', 'ko', 'zh', 'hi'};

/// [raw] as [lang] writes numbers; null when it can be read in two ways or is
/// no plain number.
double? correctionNumber(
  String raw,
  String lang,
  String? currency, {
  required bool money,
}) {
  if (RegExp(r'^(?:0|[1-9]\d{0,8})$').hasMatch(raw)) return double.parse(raw);
  if (RegExp(r'^(?:0|[1-9]\d{0,8})[.,]\d{1,2}$').hasMatch(raw)) {
    return double.parse(raw.replaceAll(',', '.'));
  }
  if (!money) return null;
  final both = RegExp(
    r'^[1-9]\d{0,2}(?:([.,])\d{3})(?:\1\d{3})*(?!\1)[.,]\d{1,2}$',
  ).firstMatch(raw);
  if (both != null) {
    final whole = raw.replaceAll(both[1]!, '');
    return double.parse(whole.replaceAll(',', '.'));
  }
  final group = RegExp(
    r'^[1-9]\d{0,2}([.,])\d{3}(?:\1\d{3})*$',
  ).firstMatch(raw);
  if (group == null) return null;
  final dot = group[1] == '.';
  if (!(dot ? _dots : _commas).contains(lang)) return null;
  // Spanish of America writes "1,250.50" with a dollar.
  if (lang == 'es' && currency == 'USD') return null;
  return double.parse(raw.replaceAll(group[1]!, ''));
}
