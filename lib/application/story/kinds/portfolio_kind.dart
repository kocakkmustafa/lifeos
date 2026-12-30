/// L2-079 — a holding of the portfolio from chat ("10 Apple hissem var,
/// tanesi 180 dolardan aldım", "I bought 0.5 BTC for $20,000", "50 gram
/// altınım var 150.000 TL değerinde"): a stock, a coin or gold with its name,
/// quantity and the money the person told for it. Kind of the story slice
/// (requests/L2-062.md sections 5 and 6), release off.
///
/// Promises:
/// - No claim of a live price: the kind looks up no price, anywhere. The only
///   money it keeps is the amount the person wrote, named as told by them
///   (what they paid per unit, in all, or what they say it is worth). A price
///   told without a holding ("Bitcoin is at $90,000") gives no proposal.
/// - Finance and physical things stay apart: a car, a house or a gold
///   bracelet is not a holding here (L2-067 keeps physical things).
/// - Currencies are never summed together: the portfolio table keeps no
///   currency column, its values are in the profile currency; an amount in
///   another currency is refused, never converted or added.
/// - Money and quantity are never guessed: the quantity is the number told
///   with its unit (gold only in grams), the amount the one written; what
///   the amount stands for (per unit, in all, worth) only from its words.
/// - One holding per name: a saved holding of the owner with the same name
///   is shown as that one (keep or replace), never a second row; a sale, a
///   wish or "10 more" gives no proposal.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart' show toMinor;
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of a holding (the finance family's `finance_asset`).
const portfolioKind = 'finance_asset';

/// Asset types of the portfolio table this kind writes.
const portfolioTypes = ['stock', 'crypto', 'gold'];

/// What the told amount stands for.
const portfolioRoles = ['unit', 'total', 'value'];

// ── Words ────────────────────────────────────────────────────────────────

RegExp _re(String s) => RegExp(s, caseSensitive: false, unicode: true);

/// A share of a company, by language ("Apple-Aktien" glued).
final _shareWord = _re(
  r'(?<!\p{L})(?:hisse\p{L}*|lot|shares?|stocks?|acci[oó]n(?:es)?|'
  r'aktie\p{L}*)(?!\p{L})|(?<=\p{L})-aktie\p{L}*(?!\p{L})',
);

/// A coin, by name; the word as written is its name.
final _coinWord = _re(
  r"(?<!\p{L})(bitcoin|btc|ethereum|eth|ether|xrp|ripple|dogecoin|doge|"
  r"litecoin|ltc|cardano|solana|usdt|tether|bnb)(?:s|['’]\p{L}*|\p{Ll}{1,4})?(?!\p{L})",
);

/// Gold, by language ("altınım": the stem is its name).
final _goldWord = _re(
  r"(?<!\p{L})(altın|gold|oro)(?:['’]?\p{Ll}{0,5})(?!\p{L})",
);

/// Grams before gold ("50 gram altın", "50 g gold", "50 grams of gold").
final _gramBefore = _re(
  r'(?<![\d.,])(?<![\$€£₺¥₹₩]\s?)(?<!(?:usd|eur|gbp|try|tl|chf)\s?)'
  r'(\d+(?:[.,]\d+)*)\s*(?:gram\p{L}*|gr|g|gramm|gramos?)\s*'
  r'(?:of\s+|de\s+)?$',
);

/// A number right before a coin ("0,5 BTC", "2 adet bitcoin").
final _countBefore = _re(
  r'(?<![\d.,])(?<![\$€£₺¥₹₩]\s?)(?<!(?:usd|eur|gbp|try|tl|chf)\s?)'
  r'(\d+(?:[.,]\d+)*)\s*(?:(?:adet|tane|units?|unidades?|stück)\s+)?$',
);

/// The person holds it or got it: without such a word a price is no holding.
final _holding = _re(
  r'(?<!\p{L})(?:var|vardır|aldım|aldık|almıştım|almıştık|sahibim|'
  r'bende|elimde|portföy\p{L}*|bought|have|own|hold|holding|purchased|'
  r'portfolio|compré|compramos|tengo|tenemos|poseo|habe|haben|besitze|'
  r'gekauft|kaufte|depot)(?!\p{L})',
);

/// A sale, a wish, a plan, a holding of the past, "if" or "10 more": no
/// holding to save.
final _notAHolding = _re(
  r"(?<!\p{L})(?:\p{L}+n['’]t|dont|do not|not|no|never|nunca|kein\p{L}*|"
  r'nicht|değil\p{L}*|yok|sattım|sattık|satıyorum|satacağım|sat|sold|sell|'
  r'selling|vendí|vendo|vender|verkauft|verkaufe|alacağım|alalım|almak|'
  r'istiyorum|düşünüyorum|belki|will|want|wanna|going|planning|should|'
  r'maybe|thinking|quiero|voy|möchte|werde|vielleicht|quizás|tal\s+vez|'
  r'daha|more|another|weitere|noch|más|otro|otra|extra|additional|ilave|ek|'
  r'zusätzlich\p{L}*|adicional\p{L}*|new|yeni|neue\p{L}*|nuevas?|nuevos?|'
  r'vardı|sahiptim|used\s+to|had|hatte|hatten|tenía|teníamos|tuve|would|'
  r'could|wish|if|like|eğer|keşke|olsaydı|alsaydım|hätte|würde|könnte|wenn|'
  r'falls|si|ojalá)(?!\p{L})',
);

/// Someone else's holding: never written into the person's portfolio.
final _otherPerson = _re(
  r'(?<!\p{L})(?:he|she|they|his|her|their|him|them|dad|mom|mum|father|'
  r'mother|wife|husband|brother|sister|friend|son|daughter|boss|babam\p{L}*|'
  r'annem\p{L}*|eşim\p{L}*|kardeşim\p{L}*|arkadaşım\p{L}*|oğlum\p{L}*|'
  r'kızım\p{L}*|abim\p{L}*|ablam\p{L}*|o|onun|padre|madre|hermano|hermana|'
  r'amigo|amiga|esposo|esposa|él|ella|su|sus|er|sie|vater|mutter|bruder|'
  r'schwester|freund\p{L}*|frau|mann|sein\p{L}*|ihr\p{L}*)(?!\p{L})|'
  // "Ahmet'in 10 Apple hissesi": an owner form of another.
  r"\p{L}['’](?:in|ın|un|ün|nin|nın|nun|nün)(?!\p{L})",
);

/// A price of the market, not the person's own: no amount is taken.
final _priceNow = _re(
  r"(?<!\p{L})(?:now|right\s+now|currently|today['’]?s\s+price|şu\s+an\p{L}*|"
  r'şimdi|güncel|bugünkü|ahora|actualmente|jetzt|aktuell|derzeit|is\s+at|'
  r"it['’]?s\s+at|trading\s+at|steht\s+bei|cotiza\p{L}*)(?!\p{L})",
);

/// Words that tie an amount in the rest of the sentence to the holding
/// ("10 Apple hissem var, tanesi 180 dolardan aldım").
final _restMarker = _re(
  r'^\s*(?:tanesi\p{L}*|adedi\p{L}*|gramı\p{L}*|hepsi\p{L}*|toplam\p{L}*|'
  r'each|all\s+for|in\s+total|worth|paid|cada\s+una|en\s+total|je|'
  r'insgesamt|im\s+wert)(?!\p{L})',
);

/// A joining word between the holding and an amount: the amount may be
/// another thing's ("0.5 BTC and a coffee for \$5").
final _joinWord = _re(
  r'(?<!\p{L})(?:and|ve|y|und|ile|with|plus|ayrıca|also|con|mit|sowie)(?!\p{L})',
);

/// A physical thing: L2-067 keeps it, never a holding here.
final _physical = _re(
  r'(?<!\p{L})(?:araba\p{L}*|otomobil\p{L}*|ev|evim|daire\p{L}*|arsa\p{L}*|'
  r'tarla\p{L}*|telefon\p{L}*|bilgisayar\p{L}*|saat\p{L}*|bilezi\p{L}*|'
  r'kolye\p{L}*|yüzü\p{L}*|küpe\p{L}*|car|cars|house|home|flat|apartment|'
  r'land|phone|laptop|computer|watch|ring|necklace|bracelet|jewel\p{L}*|'
  r'coche|casa|piso|reloj|anillo|auto|haus|wohnung|handy|uhr|schmuck|'
  r'zincir\p{L}*|takı\p{L}*|bileklik\p{L}*|chain\p{L}*|earring\p{L}*|'
  r'pendant\p{L}*|kette\p{L}*|armband\p{L}*|cadena\p{L}*|pulsera\p{L}*|'
  r'collar\p{L}*)(?!\p{L})',
);

/// The amount is per unit: words before it.
final _unitBefore = _re(
  r'(?<!\p{L})(?:tanesi\p{L}*|adedi\p{L}*|hisse\s+başı|adet\s+başı|'
  r'gramı\p{L}*|at|@|à|a\s+razón\s+de|zu\s+je|zu|je)\s*$|@\s*$',
);

/// "'den fazla", "'dan az": more or less than, no price per unit.
const _moreThan = r'(?:fazla|az|çok|aşkın|yukarı|aşağı|düşük|yüksek|üstü|altı)';

/// The amount is per unit: words after it.
final _unitAfter = _re(
  "^(?:['’]?(?:dan|den|tan|ten))(?!\\p{L})(?!\\s+$_moreThan)|"
  r'^\s*(?:each|apiece|a\s+(?:share|coin|gram)|per\s+(?:share|coin|gram|unit)|'
  r'/\s*(?:share|gram|adet|gr|g|hisse)|cada\s+una|por\s+(?:acción|gramo|'
  r'unidad)|je\s+(?:aktie|stück|gramm)|pro\s+(?:aktie|stück|gramm))(?!\p{L})',
);

/// The amount is the whole price paid: words before it.
final _totalBefore = _re(
  r'(?<!\p{L})(?:for|por|für|toplam|total|insgesamt|en\s+total)\s*$',
);

/// The amount is the whole price paid: words after it.
final _totalAfter = _re(
  r"^(?:['’]?(?:ya|ye|a|e))(?!\p{L})|"
  r'^\s*(?:in\s+total|total|toplam|insgesamt|en\s+total)(?!\p{L})',
);

/// The amount is what the person says it is worth.
final _valueBefore = _re(
  r'(?<!\p{L})(?:worth|valued\s+at|vale|valen|im\s+wert\s+von|wert)\s*$',
);
final _valueAfter = _re(
  r'^\s*(?:değerinde|tutarında|değeri|wert|worth)(?!\p{L})',
);

/// Words that are no part of a stock's name, or end it.
const _stop = {
  'a', 'an', 'the', 'my', 'our', 'his', 'her', 'their', 'this', 'that', //
  'some', 'of', 'in', 'at', 'for', 'and', 'or', 'with', 'from', 'i', 'we',
  'bought', 'buy', 'own', 'have', 'has', 'hold', 'purchased', 'got', 'is',
  'are', 'just', 'today', 'yesterday', 'also',
  'ben', 'biz', 'benim', 'bizim', 'bir', 'bu', 'şu', 've', 'de', 'da', 'ile',
  'adet', 'tane', 'aldım', 'aldık', 'dün', 'bugün', 'portföyümde', 'elimde',
  'bende', 'hesabımda',
  'un', 'una', 'unos', 'el', 'la', 'los', 'las', 'mi', 'mis', 'y', 'tengo',
  'compré', 'hoy', 'ayer', 'del', 'en',
  'ein', 'eine', 'einige', 'der', 'die', 'das', 'mein', 'meine', 'ich', 'wir',
  'habe', 'hab', 'haben', 'und', 'von', 'gekauft', 'heute', 'gestern', 'stück',
  'units', 'unit', 'por', 'para', 'für', 'zu', 'je', 'worth', 'each',
};

/// Prepositions after the share word that put the name after it.
const _namePreps = {'of', 'in', 'de', 'von', 'en'};

/// Joining words: two names beside each other are two things, asked.
const _joins = {'and', 'or', 've', 'veya', 'ile', 'y', 'o', 'und', 'oder'};

/// The same coin or metal under its other names.
const _aliases = {
  'btc': 'bitcoin', 'eth': 'ethereum', 'ether': 'ethereum', //
  'ripple': 'xrp', 'doge': 'dogecoin', 'ltc': 'litecoin', 'tether': 'usdt',
  'altin': 'gold', 'oro': 'gold',
};

/// Case and dotted/dotless i and the circumflex aside.
String _fold(String s) => withoutCircumflex(
  s,
).trim().toLowerCase().replaceAll('ı', 'i').replaceAll('i̇', 'i');

/// The key two names of one holding share ("BTC" and "Bitcoin").
String _nameKey(String name) {
  final f = _fold(name);
  return _aliases[f] ?? f;
}

final _stopFolded = {for (final w in _stop) _fold(w)};

final _word = RegExp(r"[^\s.,;:!?()]+", unicode: true);

/// A word of a name: letters, digits, '&', '.' or '-', with a letter in it.
final _nameWord = RegExp(r'^(?=.*\p{L})[\p{L}\d&.\-]+$', unicode: true);

/// A Turkish case ending after an apostrophe ("Apple'ın").
final _apostropheTail = RegExp(r"^([^'’]+)['’]\p{L}+$", unicode: true);

const _maxNameWords = 3;

final _clauseEnd = RegExp(r'[.,;:!?](?=\s|$)|\n');

bool _isStop(String w) =>
    _stopFolded.contains(_fold(w)) ||
    _shareWord.hasMatch(w) ||
    _holding.hasMatch(w) ||
    _joins.contains(_fold(w));

/// The stock's name before [to] in its clause, back to a stop word, a number
/// or the start; null when none, too long or joined to another name.
(int, int)? _nameBefore(String text, int to) {
  final head = text.substring(0, to);
  final ends = _clauseEnd.allMatches(head).toList();
  final from = ends.isEmpty ? 0 : ends.last.end;
  final words = _word.allMatches(head.substring(from)).toList();
  final name = <(int, int)>[];
  var i = words.length - 1;
  for (; i >= 0; i--) {
    var w = words[i].group(0)!;
    var end = from + words[i].end;
    final tail = _apostropheTail.firstMatch(w);
    if (tail != null) {
      if (name.isNotEmpty) return null;
      w = tail.group(1)!;
      end = from + words[i].start + w.length;
    }
    if (!_nameWord.hasMatch(w) || _isStop(w)) break;
    name.insert(0, (from + words[i].start, end));
  }
  if (name.isEmpty || name.length > _maxNameWords) return null;
  if (i >= 1 &&
      _joins.contains(_fold(words[i].group(0)!)) &&
      _nameWord.hasMatch(words[i - 1].group(0)!)) {
    return null;
  }
  return (name.first.$1, name.last.$2);
}

/// The stock's name after [from] (after "of", "de", "von").
(int, int)? _nameAfter(String text, int from) {
  final rest = text.substring(from);
  final cut = _clauseEnd.firstMatch(rest)?.start ?? rest.length;
  final words = _word.allMatches(rest.substring(0, cut)).toList();
  final name = <RegExpMatch>[];
  var i = 0;
  for (; i < words.length; i++) {
    final w = words[i].group(0)!;
    if (!_nameWord.hasMatch(w) || _isStop(w)) break;
    name.add(words[i]);
  }
  if (name.isEmpty || name.length > _maxNameWords) return null;
  if (i < words.length - 1 &&
      _joins.contains(_fold(words[i].group(0)!)) &&
      _nameWord.hasMatch(words[i + 1].group(0)!)) {
    return null;
  }
  return (from + name.first.start, from + name.last.end);
}

/// Where the whole sentence of a part stands in the story (start >= 0).
/// A dot inside a number ("4.500") ends no sentence.
(int, int) _sentenceSpan(StoryPart part, StoryContext ctx) {
  final all = ctx.input.text;
  final end = part.start + part.text.length;
  final stop = RegExp(r'[!?\n]|\.(?!\d)');
  final before = stop.allMatches(all.substring(0, part.start));
  final from = before.isEmpty ? 0 : before.last.end;
  final after = stop.firstMatch(all.substring(end));
  final to = after == null ? all.length : end + after.start;
  return (from, to);
}

/// The whole sentence a part stands in: a refusal split off at a comma
/// still counts.
String _sentenceOf(StoryPart part, StoryContext ctx) {
  final (from, to) = _sentenceSpan(part, ctx);
  return ctx.input.text.substring(from, to);
}

/// A told quantity; null (asked) when one separator stands before exactly
/// three digits ("0.250 BTC", "1.000 hisse"): a decimal or a thousand,
/// never guessed.
double? _quantityOf(String token, String language) {
  if (RegExp(r'^\d+[.,]\d{3}$').hasMatch(token)) return null;
  return readWrittenNumber(token, language);
}

/// What the amount at [s, e] of [text] stands for, with the span of its
/// words; null when no word or more than one kind of word tells it.
(String, int, int)? _roleOf(String text, int s, int e) {
  final before = text.substring(0, s);
  final after = text.substring(e);
  final words = text.substring(s, e);
  final found = <(String, int, int)>[];
  void add(String role, RegExpMatch? m, {required bool isBefore}) {
    if (m == null) return;
    found.add(isBefore ? (role, m.start, s) : (role, e, e + m.end));
  }

  add('unit', _unitBefore.firstMatch(before), isBefore: true);
  add('unit', _unitAfter.firstMatch(after), isBefore: false);
  add('total', _totalBefore.firstMatch(before), isBefore: true);
  add('total', _totalAfter.firstMatch(after), isBefore: false);
  add('value', _valueBefore.firstMatch(before), isBefore: true);
  add('value', _valueAfter.firstMatch(after), isBefore: false);
  // A Turkish case ending glued to the currency word: "180 dolardan" per
  // unit, "1800 dolara" in all.
  if (RegExp(r'\p{L}(?:dan|den|tan|ten)$', unicode: true).hasMatch(words) &&
      !RegExp('^\\s+$_moreThan(?!\\p{L})', unicode: true).hasMatch(after) &&
      RegExp(
        r'(?:dolar|lira|avro|euro|sterlin)\p{L}+$',
        unicode: true,
        caseSensitive: false,
      ).hasMatch(words)) {
    found.add(('unit', s, e));
  } else if (RegExp(
    r'(?:dolara|liraya|avroya|euroya|sterline)$',
    unicode: true,
    caseSensitive: false,
  ).hasMatch(words)) {
    found.add(('total', s, e));
  }
  final roles = {for (final f in found) f.$1};
  if (roles.length != 1) return null;
  final start = found.map((f) => f.$2).reduce((a, b) => a < b ? a : b);
  final end = found.map((f) => f.$3).reduce((a, b) => a > b ? a : b);
  return (found.first.$1, start < s ? start : s, end > e ? end : e);
}

// ── Proposal ─────────────────────────────────────────────────────────────

class PortfolioProposal extends Proposal {
  const PortfolioProposal({
    required this.partIndex,
    required this.span,
    required this.fields,
  });

  @override
  String get kindId => portfolioKind;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  @override
  final List<SourcedField> fields;

  String? get name {
    final v = field('name')?.value;
    return v is String ? v : null;
  }

  String? get type {
    final v = field('type')?.value;
    return v is String ? v : null;
  }

  Quantity? get quantity {
    final v = field('quantity')?.value;
    return v is Quantity ? v : null;
  }

  Money? get amount {
    final v = field('amount')?.value;
    return v is Money ? v : null;
  }

  /// 'unit', 'total' or 'value' (what the person says it is worth).
  String? get role {
    final v = field('role')?.value;
    return v is String ? v : null;
  }

  @override
  PortfolioProposal withField(String key, Object? value) => PortfolioProposal(
    partIndex: partIndex,
    span: span,
    fields: fixedFields(fields, key, value is String ? value.trim() : value),
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'name': name,
    'type': type,
    'quantity': quantity?.value,
    'unit': quantity?.unit,
    'amount': amount == null
        ? null
        : {'minor': amount!.minor, 'currency': amount!.currency},
    'role': role,
  };
}

/// A saved holding as the portfolio screen reads it, in the profile
/// currency of its owner (the table keeps no currency of its own).
class PortfolioRecord {
  const PortfolioRecord({
    required this.id,
    required this.name,
    required this.type,
    required this.quantity,
    this.unitPrice = 0,
    this.value,
  });
  final String id;
  final String name;
  final String type;
  final double quantity;

  /// What the person paid per unit, in major units (0 = not told).
  final double unitPrice;

  /// What the person says it is worth in all, in major units; null = not
  /// told (then quantity times [unitPrice] is shown).
  final double? value;

  /// The value the portfolio shows: the person's own numbers, never a
  /// market price.
  double get shown => value ?? quantity * unitPrice;
}

// ── Port, writer, total ──────────────────────────────────────────────────

/// The portfolio store of the finance family (L2-043, kind `finance_asset`).
/// The app binds it at start; null = no family yet (the writer answers
/// noGate).
abstract interface class FinancePortfolioPort {
  /// The currency the owner's portfolio values are kept in (the finance
  /// profile currency); null = none set.
  Future<String?> currency(String ownerRef);

  /// The owner's holdings, not deleted.
  Future<List<PortfolioRecord>> holdings(String ownerRef);

  /// Writes [row] for [ownerRef] under [recordId]; called inside the gate's
  /// transaction only. [create]: a new row. Else quantity, unit price and
  /// value of that row as [row] has them; its name and type untouched.
  Future<void> put(
    String ownerRef,
    String recordId,
    PortfolioRecord row, {
    required bool create,
  });
}

abstract final class FinancePortfolioPorts {
  static FinancePortfolioPort? current;
}

/// A holding of the same name was saved between the check and the write, or
/// the portfolio currency changed.
class PortfolioChanged implements Exception {
  const PortfolioChanged();
}

/// Problems of a holding proposal; the validator and the writer use it.
/// [currency]: the currency the portfolio is kept in (null = unknown).
List<FieldProblem> portfolioProblems(PortfolioProposal p, String? currency) {
  final out = askedProblems(p, const [
    'name',
    'type',
    'quantity',
    'amount',
    'role',
  ]);
  final name = p.name;
  if (name != null &&
      (name.trim().length < 2 ||
          name.length > 60 ||
          _stopFolded.contains(_fold(name)))) {
    out.add(const FieldProblem('name', 'invalid'));
  }
  final type = p.type;
  if (type != null && !portfolioTypes.contains(type)) {
    out.add(const FieldProblem('type', 'invalid'));
  }
  final q = p.quantity;
  if (q != null &&
      (!q.value.isFinite ||
          q.value <= 0 ||
          (type == 'gold' && q.unit != 'gram') ||
          (type != 'gold' && q.unit != 'unit'))) {
    out.add(const FieldProblem('quantity', 'invalid'));
  }
  final a = p.amount;
  if (a != null && a.minor <= 0) {
    out.add(const FieldProblem('amount', 'invalid'));
  }
  // The table keeps no currency: another one than the portfolio's would be
  // summed with it. Refused, never converted.
  if (a != null && (currency == null || currency.toUpperCase() != a.currency)) {
    out.add(const FieldProblem('amount', 'currency'));
  }
  final role = p.role;
  if (role != null && !portfolioRoles.contains(role)) {
    out.add(const FieldProblem('role', 'invalid'));
  }
  return out;
}

/// The row [p] writes in major units of its currency: per unit, in all
/// (divided by the quantity) or worth. [old] = the replaced row: its unit
/// price stays when only a value is told.
PortfolioRecord _rowOf(PortfolioProposal p, String id, PortfolioRecord? old) {
  var scale = 1;
  for (var i = 0; i < minorDigitsOf(p.amount!.currency); i++) {
    scale *= 10;
  }
  final major = p.amount!.minor / scale;
  final qty = p.quantity!.value;
  return PortfolioRecord(
    id: id,
    name: old?.name ?? p.name!,
    type: old?.type ?? p.type!,
    quantity: qty,
    unitPrice: switch (p.role) {
      'unit' => major,
      'total' => major / qty,
      _ => old?.unitPrice ?? 0,
    },
    // A new paid price makes an earlier "worth" stale: it goes.
    value: p.role == 'value' ? major : null,
  );
}

/// L2-080 — the numbers of [r] as the holding kind tells them: what it is
/// worth when the person said so, else what a unit cost; a price per unit the
/// currency cannot carry exactly is told as the price of all.
({double quantity, Money? amount, String? role}) holdingNumbers(
  PortfolioRecord r,
  String currency,
) {
  final value = r.value;
  if (value != null) {
    return (
      quantity: r.quantity,
      amount: _roundMoney(value, currency),
      role: 'value',
    );
  }
  if (r.unitPrice <= 0) {
    return (quantity: r.quantity, amount: null, role: null);
  }
  final unit = toMinor(r.unitPrice, currency);
  return unit != null
      ? (quantity: r.quantity, amount: Money(unit, currency), role: 'unit')
      : (
          quantity: r.quantity,
          amount: _roundMoney(r.unitPrice * r.quantity, currency),
          role: 'total',
        );
}

Money _roundMoney(double major, String currency) {
  var scale = 1;
  for (var i = 0; i < minorDigitsOf(currency); i++) {
    scale *= 10;
  }
  return Money((major * scale).round(), currency);
}

/// The row a correction [p] leaves of [old]: its new name, and new numbers
/// only when a number was corrected (a price is never rounded by a name).
PortfolioRecord correctedHolding(PortfolioProposal p, PortfolioRecord old) {
  final was = holdingNumbers(old, p.amount!.currency);
  final same =
      was.quantity == p.quantity!.value &&
      was.amount == p.amount &&
      was.role == p.role;
  final n = same ? old : _rowOf(p, old.id, old);
  return PortfolioRecord(
    id: old.id,
    name: p.name!,
    type: old.type,
    quantity: n.quantity,
    unitPrice: n.unitPrice,
    value: n.value,
  );
}

class PortfolioWriter implements KindWriter {
  PortfolioWriter([this._port, this._activeOwner = activeFinanceOwner]);
  final FinancePortfolioPort? _port;
  final String Function() _activeOwner;
  FinancePortfolioPort? get port => _port ?? FinancePortfolioPorts.current;

  KindWriteResult _refused(KindWriteContext c, String why) => KindWriteResult(
    StoryWriteStatus.rejected,
    recordId: c.recordId,
    error: why,
  );

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = this.port;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (c.op == WriteOp.delete) {
      return storyRowChange<PortfolioRecord>(
        c,
        kind: portfolioKind,
        editor: port is StoryRowEditor<PortfolioRecord>
            ? port as StoryRowEditor<PortfolioRecord>
            : null,
        activeOwner: _activeOwner,
      );
    }
    if (p is! PortfolioProposal) {
      return KindWriteResult(StoryWriteStatus.rejected, recordId: c.recordId);
    }
    if (_activeOwner() != c.ownerRef) {
      return KindWriteResult(
        StoryWriteStatus.foreignOwner,
        recordId: c.recordId,
      );
    }
    final String? currency;
    final List<PortfolioRecord> saved;
    try {
      currency = await port.currency(c.ownerRef);
      saved = await port.holdings(c.ownerRef);
    } on Object catch (e) {
      return KindWriteResult(
        StoryWriteStatus.failed,
        recordId: c.recordId,
        error: e.runtimeType.toString(),
      );
    }
    final problems = portfolioProblems(p, currency);
    if (problems.isNotEmpty) {
      return _refused(
        c,
        problems.any((f) => f.code == 'currency') ? 'currency' : 'invalid',
      );
    }
    final key = _nameKey(p.name!);
    if (c.correction) {
      final old = saved.where((s) => s.id == c.recordId).firstOrNull;
      if (old == null) return _refused(c, 'replaces');
      if (old.type != p.type) return _refused(c, 'type');
      final row = correctedHolding(p, old);
      return storyRowChange<PortfolioRecord>(
        c,
        kind: portfolioKind,
        editor: port is StoryRowEditor<PortfolioRecord>
            ? port as StoryRowEditor<PortfolioRecord>
            : null,
        activeOwner: _activeOwner,
        row: row,
        taken: () async {
          final rows = await port.holdings(c.ownerRef);
          // Numbers changed on a screen since they were read are not
          // written over.
          final now = rows.where((s) => s.id == c.recordId).firstOrNull;
          if (now == null ||
              now.quantity != old.quantity ||
              now.unitPrice != old.unitPrice ||
              now.value != old.value) {
            throw const PortfolioChanged();
          }
          return nameTakenBy(
                rows,
                c.recordId,
                idOf: (r) => r.id,
                keyOf: (r) => _nameKey(r.name),
                key: key,
              ) ||
              nameTakenBy(
                rows,
                c.recordId,
                idOf: (r) => r.id,
                keyOf: (r) => spelledKey(r.name),
                key: spelledKey(p.name!),
              );
        },
      );
    }
    final same = [
      for (final s in saved)
        if (_nameKey(s.name) == key) s,
    ];
    final update = c.op == WriteOp.update;
    final ownRetry = same.length == 1 && same.single.id == c.recordId;
    if (!update && same.isNotEmpty && !ownRetry) return _refused(c, 'exists');
    PortfolioRecord? old;
    if (update) {
      for (final s in same) {
        if (s.id == c.replaces && c.replaces == c.recordId) old = s;
      }
      if (old == null) return _refused(c, 'replaces');
      // Grams of gold are no shares: another type is another thing.
      if (old.type != p.type) return _refused(c, 'type');
    }
    final row = _rowOf(p, c.recordId, old);
    return gatedStoryWrite(
      c,
      kind: portfolioKind,
      activeOwner: _activeOwner,
      apply: () async {
        // Again inside the transaction: a holding of the name saved since the
        // first read, or another portfolio currency, stops this write whole.
        final cur = await port.currency(c.ownerRef);
        if (cur == null || cur.toUpperCase() != p.amount!.currency) {
          throw const PortfolioChanged();
        }
        final now = await port.holdings(c.ownerRef);
        if (!update &&
            now.any((s) => _nameKey(s.name) == key && s.id != c.recordId)) {
          throw const PortfolioChanged();
        }
        if (update && !now.any((s) => s.id == c.recordId)) {
          throw const PortfolioChanged();
        }
        await port.put(c.ownerRef, c.recordId, row, create: !update);
      },
    );
  }

  /// A holding has no derived rows: buying one is no movement here.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// The owner's portfolio value in minor units of the one currency it is
/// kept in, from the person's own numbers (never a market price), and the
/// count of holdings. Nothing when no currency is set.
class PortfolioValueTotal implements KindTotal {
  PortfolioValueTotal([this._port]);
  final FinancePortfolioPort? _port;

  @override
  String get key => 'portfolio.value';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? FinancePortfolioPorts.current;
    if (port == null) return const {};
    final cur = await port.currency(q.ownerRef);
    final all = await port.holdings(q.ownerRef);
    final out = <String, num>{'holdings': all.length};
    if (cur == null || all.isEmpty) return out;
    var scale = 1;
    for (var i = 0; i < minorDigitsOf(cur); i++) {
      scale *= 10;
    }
    out[cur.toUpperCase()] = all.fold<int>(
      0,
      (sum, h) => sum + (h.shown * scale).round(),
    );
    return out;
  }
}

/// "Apple · 10 · 1800.00 TRY": the name first, before " · "; the value is
/// the person's own, no price of the market.
String portfolioSummary(PortfolioRecord h, String? currency) {
  final q = h.quantity == h.quantity.roundToDouble()
      ? h.quantity.toStringAsFixed(0)
      : '${h.quantity}';
  final unit = h.type == 'gold' ? ' g' : '';
  final cur = currency == null ? '' : ' $currency';
  return '${h.name} · $q$unit · ${h.shown.toStringAsFixed(2)}$cur';
}

// ── Kind ─────────────────────────────────────────────────────────────────

class PortfolioKind implements StoryKind, KindSpelledTwins, KindDaylessTwins {
  PortfolioKind({
    FinancePortfolioPort? port,
    String Function() activeOwner = activeFinanceOwner,
  }) : _port = port,
       writer = PortfolioWriter(port, activeOwner),
       totals = [PortfolioValueTotal(port)];

  final FinancePortfolioPort? _port;

  @override
  String get id => portfolioKind;
  @override
  int get version => 1;
  @override
  KindRelease get release => KindRelease.off;

  /// "10 Apple hissem var" is a record; the asset word and a word of holding
  /// are required.
  @override
  Set<MessageRoute> get routes => const {MessageRoute.record};

  /// Buying a holding is no expense: the expense proposal of the same words
  /// goes.
  @override
  Set<String> get replaces => const {'expense'};
  @override
  final KindWriter writer;
  @override
  final List<KindTotal> totals;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    final base = part.start;
    if (base < 0) return const [];
    final share = _shareWord.firstMatch(text);
    final coin = _coinWord.firstMatch(text);
    final gold = _goldWord.firstMatch(text);
    final kinds = [share, coin, gold].whereType<RegExpMatch>().length;
    // One kind of asset per part; two ("BTC and gold") are asked by hand.
    if (kinds != 1) return const [];
    if (_coinWord.allMatches(text).length > 1 ||
        _goldWord.allMatches(text).length > 1) {
      return const [];
    }
    final sentence = _sentenceOf(part, ctx);
    // Two assets in one sentence ("BTC ve altınım var 100.000 TL"): which
    // money and which quantity is whose is not told.
    final assetsInSentence = [
      ..._shareWord.allMatches(sentence),
      ..._coinWord.allMatches(sentence),
      ..._goldWord.allMatches(sentence),
    ].length;
    if (assetsInSentence > 1 ||
        !_holding.hasMatch(sentence) ||
        _notAHolding.hasMatch(sentence) ||
        _otherPerson.hasMatch(sentence) ||
        _physical.hasMatch(sentence) ||
        sentence.contains('?')) {
      return const [];
    }
    SourceSpan at(int s, int e) => SourceSpan(base + s, base + e);

    final type = share != null
        ? 'stock'
        : coin != null
        ? 'crypto'
        : 'gold';
    final key = (share ?? coin ?? gold)!;

    // Name: a coin or gold is named by its own word; a stock by the words
    // before its share word, else after "of", "de", "von".
    (int, int)? name;
    if (type == 'stock') {
      name = _nameBefore(text, key.start);
      if (name == null) {
        final next = RegExp(
          r'^\s+(\S+)\s',
          unicode: true,
        ).firstMatch(text.substring(key.end));
        if (next != null && _namePreps.contains(_fold(next.group(1)!))) {
          name = _nameAfter(text, key.end + next.end);
        }
      }
    } else {
      name = (key.start, key.start + key.group(1)!.length);
    }

    // A name at the start of its part may have been split off at a joining
    // word ("Apple ve Tesla hisselerim"): asked.
    if (name != null && base > 0 && text.substring(0, name.$1).trim().isEmpty) {
      final before = RegExp(
        r'(\S+)\s+(\S+)\s*$',
        unicode: true,
      ).firstMatch(ctx.input.text.substring(0, base));
      if (before != null &&
          _joins.contains(_fold(before.group(2)!)) &&
          _nameWord.hasMatch(before.group(1)!)) {
        name = null;
      }
    }

    // Quantity: the number told right before the asset with its unit.
    (Quantity, int, int)? qty;
    RegExpMatch? q;
    var unit = 'unit';
    if (type == 'gold') {
      q = _gramBefore.firstMatch(text.substring(0, key.start));
      unit = 'gram';
    } else {
      final anchor = type == 'stock' && name != null && name.$2 <= key.start
          ? name.$1
          : key.start;
      q = _countBefore.firstMatch(text.substring(0, anchor));
    }
    if (q != null) {
      final v = _quantityOf(q.group(1)!, part.language);
      if (v != null && v > 0) {
        qty = (Quantity(v, unit), q.start, q.start + q.group(1)!.length);
      }
    }

    // Amount: exactly one amount of money besides the quantity, else asked.
    // It may stand in the rest of the sentence only behind a word that ties
    // it to the holding ("10 Apple hissem var, tanesi 180 TL'den aldım").
    final (_, sTo) = _sentenceSpan(part, ctx);
    final mFrom = base;
    final rest = ctx.input.text.substring(base + text.length, sTo);
    final mText =
        _restMarker.hasMatch(rest.replaceFirst(RegExp(r'^\s*[,;:]'), ''))
        ? ctx.input.text.substring(base, sTo)
        : text;
    final money = [
      for (final m in findMoney(
        mText,
        offset: mFrom,
        language: part.language,
        profileCurrency: ctx.input.profileCurrency,
        currencyChosen: ctx.input.currencyChosen,
      ))
        if (qty == null ||
            m.span.end <= base + qty.$2 ||
            m.span.start >= base + qty.$3)
          m,
    ];
    var one = money.length == 1 ? money.single : null;
    if (one != null) {
      // A joining word between the holding and the amount, or a price of
      // the market in the sentence: the amount is asked.
      final ms = one.span.start - mFrom, me = one.span.end - mFrom;
      final between = me <= key.start
          ? mText.substring(me, key.start)
          : mText.substring(key.end < ms ? key.end : ms, ms);
      if (_joinWord.hasMatch(between) || _priceNow.hasMatch(sentence)) {
        one = null;
      }
    }
    final role = one == null || one.money == null
        ? null
        : _roleOf(mText, one.span.start - mFrom, one.span.end - mFrom);

    final nameSpan = name == null ? null : at(name.$1, name.$2);
    final spans = [
      at(key.start, key.end),
      ?nameSpan,
      if (qty != null) at(qty.$2, qty.$3),
      ?one?.span,
      if (role != null) SourceSpan(mFrom + role.$2, mFrom + role.$3),
    ];
    final start = spans.map((s) => s.start).reduce((a, b) => a < b ? a : b);
    final end = spans.map((s) => s.end).reduce((a, b) => a > b ? a : b);
    return [
      PortfolioProposal(
        partIndex: part.index,
        span: SourceSpan(start, end),
        fields: [
          wordsField('name', ctx.input, nameSpan),
          SourcedField(
            key: 'type',
            spec: const ChoiceSpec(portfolioTypes),
            value: type,
            span: at(key.start, key.end),
          ),
          SourcedField(
            key: 'quantity',
            spec: QuantitySpec([unit]),
            value: qty?.$1,
            span: qty == null ? null : at(qty.$2, qty.$3),
            checkFields: qty == null ? const {} : const {SourceField.amount},
          ),
          moneyField('amount', one),
          SourcedField(
            key: 'role',
            spec: const ChoiceSpec(portfolioRoles),
            value: role?.$1,
            span: role == null
                ? null
                : SourceSpan(mFrom + role.$2, mFrom + role.$3),
          ),
        ],
      ),
    ];
  }

  @override
  ModelRow toModelRow(Proposal p) {
    final c = moneyCheck(p.field('amount'));
    final q = p is PortfolioProposal ? p.quantity : null;
    return ModelRow(
      values: [
        ...c.values,
        if (q != null)
          ModelValue(
            'quantity',
            q.value,
            q.unit == 'gram' ? ValueUnit.grams : ValueUnit.count,
          ),
      ],
      money: c.values.isNotEmpty,
      currency: c.currency,
      names: namesOf(p, const ['name']),
      missing: {if (c.values.isEmpty) 'amount': SourceField.amount},
      checkDay: false,
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) =>
      p is PortfolioProposal
      ? portfolioProblems(p, ctx.input.profileCurrency)
      : const [FieldProblem('kind', 'other')];

  /// The model path gives no holding: it is read from the words only.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;

  // ── One holding per name ───────────────────────────────────────────────

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? FinancePortfolioPorts.current;
    if (port == null) return const [];
    final cur = await port.currency(ownerRef);
    return [
      for (final h in await port.holdings(ownerRef))
        ExistingRecord(
          recordId: h.id,
          kindId: portfolioKind,
          summary: portfolioSummary(h, cur),
        ),
    ];
  }

  /// Same name (case and other names of one coin aside) = the same holding.
  @override
  bool spelled(Proposal p, ExistingRecord e) {
    final n = p is PortfolioProposal ? p.name : null;
    final i = e.summary.indexOf(' · ');
    return n != null &&
        i > 0 &&
        spelledKey(e.summary.substring(0, i)) == spelledKey(n);
  }

  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! PortfolioProposal || e.kindId != portfolioKind) return false;
    final n = p.name;
    if (n == null) return false;
    final i = e.summary.indexOf(' · ');
    return i > 0 && _nameKey(e.summary.substring(0, i)) == _nameKey(n);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) =>
      a is PortfolioProposal &&
      b is PortfolioProposal &&
      a.name != null &&
      b.name != null &&
      _nameKey(a.name!) == _nameKey(b.name!);
}
