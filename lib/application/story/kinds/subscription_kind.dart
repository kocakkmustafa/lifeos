/// L2-073 — a subscription and its due date from chat ("Netflix aboneliğim
/// aylık 229 TL, ayın 5'inde yenileniyor", "my Spotify subscription is
/// $10.99 a month", "Netflix renews tomorrow for $15.49"): a recurring cost
/// with its name, amount, period and, when the words give it, the next
/// charge day. Kind of the story slice (requests/L2-062.md sections 5 and 6),
/// release off.
///
/// Promises:
/// - An expected renewal is not a payment: a renewal told for the future is
///   a proposal of a subscription (keep the saved one, or replace its amount
///   and day), never a money movement; this kind replaces the expense
///   proposal on the same words. A charge already made ("ödendi", "was
///   charged") is a payment and gives no subscription here, unless the words
///   say that it comes back ("ayda", "a month", "renewed"): then the
///   subscription is shown first and the payment stays one tap away behind
///   "Other reading"; the next charge day of such a charge is left empty.
/// - One subscription per name: a saved subscription of the owner with the
///   same name is shown as that one (keep or replace), never a second row.
/// - Money is never guessed: the amount is the one written, the period the
///   one named; the next charge day only from day words ("yarın", "on the
///   5th"), else left empty; a change never changes the saved currency.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/compute/quick_capture_claim.dart'
    show captureIsNoSubscription, captureRepeats, captureRepeatsUnsubscribed;
import 'package:lifeos/domain/compute/quick_capture_clear.dart'
    show captureSumInWords;
import 'package:lifeos/domain/compute/quick_capture_in_words.dart'
    show CaptureSumInWords, captureNamesSumInWords;
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/currency_digits.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart' show storyContextOf;
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of a subscription (the finance family's
/// `finance_subscription`).
const subscriptionKind = 'finance_subscription';

/// The periods of the subscriptions table.
const subscriptionPeriods = [
  'daily',
  'weekly',
  'biweekly',
  'monthly',
  'quarterly',
  'yearly',
];

// ── Words ────────────────────────────────────────────────────────────────

RegExp _re(String s) => RegExp(s, caseSensitive: false, unicode: true);

/// A subscription or membership, by language.
final _subWord = _re(
  r'(?<!\p{L})(?:abonelik\p{L}*|aboneliğ\p{L}*|abone|aboneyim|üyelik\p{L}*|'
  r'üyeliğ\p{L}*|subscri\p{L}*|membership\p{L}*|suscri\p{L}*|'
  r'membres[ií]a\p{L}*|abo|abos|abonnement\p{L}*|abonniert\p{L}*|'
  r'mitgliedschaft\p{L}*)(?!\p{L})|(?<=\p{L})-abo(?!\p{L})',
);

/// A charge expected in the future.
final _renewal = _re(
  r'(?<!\p{L})(?:yenilenecek\p{L}*|yenileniyor\p{L}*|yenilenir|'
  r'yenileme\s+(?:günü|tarihi)\p{L}*|çekilecek\p{L}*|kesilecek\p{L}*|'
  r'renews|will\s+renew|renewal|renewing|due|will\s+be\s+charged|'
  r'se\s+renueva|se\s+renovará|renovación|vence|verlängert\s+sich|'
  r'verlängerung|fällig|wird\s+abgebucht)(?!\p{L})',
);

/// A charge already made: a payment, no subscription proposal here.
final _paid = _re(
  r'(?<!\p{L})(?:ödedim|ödedik|ödendi|ödemiştim|çekildi|kesildi|yenilendi|'
  r'paid|charged\s+me|was\s+charged|got\s+charged|renewed|pagué|pagado|'
  r'pagamos|cobraron|cobró|se\s+renovó|renovado|bezahlt|gezahlt|'
  r'abgebucht\s+wurde|wurde\s+abgebucht|hat\s+sich\s+verlängert|'
  r'wurde\s+verlängert|harcadım|harcadık|verdim|ödeme\s+yaptım|spent|'
  r'cost\s+me|gasté|gastado|ausgegeben|bezahlte|yeniledim|yeniledik|çekti|'
  r'kesti|yansıdı|billed|renové|renovamos|renovaron)(?!\p{L})|'
  r'(?<!\p{L})(?:habe|hat|haben)\s[^.!?]*?verlängert(?!\p{L})|'
  // "charged" or "abgebucht" without a future before it.
  r'(?<!(?:be|get)\s)(?<!\p{L})charged(?!\p{L})|'
  r'(?<!wird\s)(?<!\p{L})abgebucht(?!\p{L})',
);

/// A count before a period word ("6 aylık", "2 ayda bir", "12 monthly"):
/// another period than the word alone, asked.
final _countBefore = _re(
  r'(?:\d+|iki|üç|dört|beş|altı|on\s+iki|two|three|four|six|twelve|dos|tres|'
  r'cuatro|seis|doce|zwei|drei|vier|sechs|zwölf)\s*$',
);

/// A period word that tells no period: a time ago or a length ("a week
/// ago", "for a year"), or a count of times ("twice a month", "ayda iki
/// kez"): the period is asked.
final _periodNoise = _re(
  r'(?<!\p{L})(?:ago|önce|hace|vor|for\s+(?:a|one|the\s+last)\s+(?:day|week|month|year)|'
  r'since|twice|times|kez|defa|kere|zweimal|mal|veces|dos\s+veces)(?!\p{L})',
);

/// A month named in the words: a day with it ("the 5th of March") is not
/// a day of every month; the next charge day is left empty.
final _monthName = _re(
  r'(?<!\p{L})(?:ocak|şubat|mart|nisan|mayıs|haziran|temmuz|ağustos|eylül|'
  r'ekim|kasım|aralık|january|february|march|april|may|june|july|august|'
  r'september|october|november|december|jan|feb|mar|apr|jun|jul|aug|sep|'
  r'sept|oct|nov|dec|enero|febrero|marzo|abril|mayo|junio|julio|agosto|'
  r'septiembre|octubre|noviembre|diciembre|januar|februar|märz|juni|juli|'
  r'oktober|dezember)\p{L}*(?!\p{L})',
);

/// A refusal, an ending, a wish or a question: no subscription.
final _negation = _re(
  r"(?<!\p{L})(?:\p{L}+n['’]t|dont|do not|not|never|no|nunca|kein\p{L}*|"
  r'nicht|asla|değil\p{L}*|yok|istemiyorum|olmasın|iptal\p{L}*|'
  r'cancel\p{L}*|unsubscrib\p{L}*|bitir\p{L}*|bitti|sonlandır\p{L}*|'
  r'çık\p{L}*|kündig\p{L}*|gekündigt|baja|stop|stopped|quit|dejé|'
  r'belki|maybe|should|thinking|considering|düşünüyorum|vielleicht|'
  r'quizás|quizá|tal\s+vez|sil|delete|remove|borra\p{L}*|lösch\p{L}*)(?!\p{L})',
);

/// What ends the name when no subscription word follows it.
final _beforeThis = _re(
  r'(?<!\p{L})(?:(?:auto-?)?renewed|yenilen\p{L}+|yenile\p{L}+|charged|billed|'
  r'aylık|yıllık|haftalık|ayda|yılda|her\s+(?:ay|yıl|hafta)|monthly|yearly|'
  r'annual(?:ly)?)(?!\p{L})|[\d\$€£₺]',
);

/// A part that begins with its amount ("\$15.49 this month").
final _amountFirst = RegExp(r'^\s*[^\s\d]{0,3}\d');

/// Period words, by table period.
final _periods = <String, RegExp>{
  'daily': _re(
    r'(?<!\p{L})(?:günlük|her gün|daily|a day|per day|diario|al día|'
    r'täglich|pro tag)(?!\p{L})',
  ),
  'weekly': _re(
    r'(?<!\p{L})(?:haftalık|haftada|her hafta|weekly|a week|per week|'
    r'every week|semanal|a la semana|por semana|wöchentlich|pro woche)(?!\p{L})',
  ),
  'biweekly': _re(
    r'(?<!\p{L})(?:iki haftada bir|biweekly|every two weeks|every other week|'
    r'quincenal|alle zwei wochen)(?!\p{L})',
  ),
  'monthly': _re(
    r'(?<!\p{L})(?:aylık|ayda|her ay|her ayın|monthly|a month|per month|'
    r'each month|every month|for the month|mensual\p{L}*|al mes|por mes|monatlich\p{L}*|'
    r'pro monat|im monat)(?!\p{L})|/\s*(?:ay|mo|month|mes|monat)(?!\p{L})',
  ),
  'quarterly': _re(
    r'(?<!\p{L})(?:üç ayda bir|3 ayda bir|quarterly|every three months|'
    r'trimestral|vierteljährlich)(?!\p{L})',
  ),
  'yearly': _re(
    r'(?<!\p{L})(?:yıllık|yılda|her yıl|yearly|annual\p{L}*|a year|per year|'
    r'every year|anual\p{L}*|al año|por año|jährlich\p{L}*|pro jahr)(?!\p{L})|'
    r'/\s*(?:yıl|yr|year|año|jahr)(?!\p{L})',
  ),
};

/// Words after a plain amount that keep it money in a subscription sentence.
final _periodFrame = _re(
  r'^\s*(?:a month|per month|a week|per week|a year|per year|monthly|'
  r'weekly|yearly|aylık|haftalık|yıllık|al mes|por mes|al año|pro monat|'
  r'im monat|pro jahr|/)(?!\p{L})',
);

/// Words that are no part of a name, or end it.
const _stop = {
  'a', 'an', 'the', 'my', 'our', 'his', 'her', 'their', 'this', 'that', //
  'new', 'i', 'we', 'me', 'is', 'are', 'will', 'gets', 'has', 'have', 'it',
  'to', 'for', 'at', 'of', 'on', 'in', 'and', 'or', 'with', 'from', 'per',
  'tomorrow', 'today', 'monthly', 'yearly', 'weekly', 'annual', 'month',
  'year', 'week', 'dollars', 'euros', 'usd', 'eur', 'try', 'tl', 'lira',
  'please', 'pay', 'paying', 'costs', 'cost',
  'ben', 'biz', 'benim', 'bizim', 'yeni', 'bir', 'bu', 'şu', 've', 'de', 'da',
  'için', 'yarın', 'bugün', 'aylık', 'yıllık', 'haftalık', 'ay', 'yıl',
  'oldum', 'olduk', 'lütfen', 'ayın', 'ödüyorum',
  'un', 'una', 'el', 'la', 'los', 'las', 'mi', 'mis', 'nuestro', 'nueva',
  'nuevo', 'se', 'por', 'y', 'del', 'en', 'al', 'mañana', 'hoy',
  'suscribí', 'tengo', 'pago',
  'ein', 'eine', 'einen', 'der', 'die', 'das', 'den', 'dem', 'mein', 'meine',
  'meinen', 'unser', 'neue', 'neues', 'ich', 'wir', 'habe', 'hab', 'haben',
  'hat', 'ist', 'für', 'bei', 'von', 'im', 'beim', 'und', 'morgen', 'heute',
  'zahle', 'kostet', 'am', 'cuesta', 'cuestan', 'es', 'son',
};

final _stopFolded = {for (final w in _stop) _fold(w)};

/// Prepositions after the subscription word that put the name after it.
const _namePreps = {
  'to', 'for', 'at', 'with', 'a', 'de', 'del', 'en', 'für', 'bei', 'von', //
  'im', 'beim',
};

/// Joining words: two names beside each other are two things, asked.
const _joins = {'and', 'or', 've', 'veya', 'ile', 'y', 'o', 'und', 'oder'};

/// Case and dotted/dotless i and the circumflex aside.
String _fold(String s) => withoutCircumflex(
  s,
).trim().toLowerCase().replaceAll('ı', 'i').replaceAll('i̇', 'i');

final _word = RegExp(r"[^\s.,;:!?()]+", unicode: true);

/// A word of a name: letters, digits, '+', '&' or '-', with a letter in it.
final _nameWord = RegExp(r'^(?=.*\p{L})[\p{L}\d+&\-\u0302]+$', unicode: true);

/// A Turkish case ending after an apostrophe ("Netflix'e", "Spotify'ın").
final _apostropheTail = RegExp(r"^([^'’]+)['’]\p{L}+$", unicode: true);

const _maxNameWords = 3;

/// A clause ends at a punctuation mark before a space or the end.
final _clauseEnd = RegExp(r'[.,;:!?](?=\s|$)|\n');

const _dayWords = {
  'yarın', 'bugün', 'tomorrow', 'today', 'mañana', 'hoy', 'morgen', 'heute', //
};

final _dayWordsFolded = {for (final w in _dayWords) _fold(w)};

bool _isStop(String w) =>
    _stopFolded.contains(_fold(w)) ||
    _subWord.hasMatch(w) ||
    _renewal.matchAsPrefix(w) != null;

/// The name before [to] in its clause: back over name words to a stop word,
/// a number or the start; a Turkish case ending is cut off the last word.
/// Null when it runs too long, an owner form or another name is joined.
(int, int)? _nameBackward(String text, int to) {
  final head = text.substring(0, to);
  final ends = _clauseEnd.allMatches(head).toList();
  final from = ends.isEmpty ? 0 : ends.last.end;
  final words = _word.allMatches(head.substring(from)).toList();
  final name = <(int, int)>[];
  var i = words.length - 1;
  // A day word right before the renewal word ("Netflix yarın yenilenecek").
  while (i >= 0 && _dayWordsFolded.contains(_fold(words[i].group(0)!))) {
    i--;
  }
  for (; i >= 0; i--) {
    var w = words[i].group(0)!;
    var end = from + words[i].end;
    final tail = _apostropheTail.firstMatch(w);
    if (tail != null) {
      // Only the word right before the subscription word may carry the
      // ending ("Netflix'e abone"); an earlier one is an owner form.
      if (name.isNotEmpty) return null;
      w = tail.group(1)!;
      end = from + words[i].start + w.length;
    }
    if (!_nameWord.hasMatch(w) || _isStop(w) || _joins.contains(_fold(w))) {
      break;
    }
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

/// The name after [from] in its clause (after "to", "a", "für"...): name
/// words up to a stop word, a number or the end.
(int, int)? _nameForward(String text, int from) {
  final rest = text.substring(from);
  final cut = _clauseEnd.firstMatch(rest)?.start ?? rest.length;
  final words = _word.allMatches(rest.substring(0, cut)).toList();
  var i = 0;
  if (words.isNotEmpty && _stopFolded.contains(_fold(words.first.group(0)!))) {
    i = 1;
  }
  final name = <RegExpMatch>[];
  for (; i < words.length; i++) {
    final w = words[i].group(0)!;
    if (!_nameWord.hasMatch(w) || _isStop(w) || _joins.contains(_fold(w))) {
      break;
    }
    name.add(words[i]);
  }
  if (name.isEmpty || name.length > _maxNameWords) return null;
  if (i < words.length - 1 &&
      _joins.contains(_fold(words[i].group(0)!)) &&
      _nameWord.hasMatch(words[i + 1].group(0)!)) {
    return null;
  }
  final end = from + name.last.end;
  if (end < text.length && RegExp(r"^['’]").hasMatch(text.substring(end))) {
    return null;
  }
  return (from + name.first.start, end);
}

/// The whole sentence a part stands in: a refusal split off at a comma
/// still counts.
String _sentenceOf(StoryPart part, StoryContext ctx) {
  if (part.start < 0) return part.text;
  final all = ctx.input.text;
  final end = part.start + part.text.length;
  final before = RegExp(r'[.!?\n]').allMatches(all.substring(0, part.start));
  final from = before.isEmpty ? 0 : before.last.end;
  final after = RegExp(r'[.!?\n]').firstMatch(all.substring(end));
  final to = after == null ? all.length : end + after.start;
  return all.substring(from, to);
}

// ── The next charge day ──────────────────────────────────────────────────

/// Tomorrow; "la mañana", "esta mañana", "Guten Morgen", "heute Morgen" or
/// "am Morgen" is a morning, no day.
final _tomorrow = _re(
  r'(?<!\p{L})(?<!la\s)(?<!esta\s)(?<!cada\s)(?<!guten\s)(?<!heute\s)'
  r'(?<!gestern\s)(?<!am\s)(?<!jeden\s)(?<!diesen\s)(?<!pasado\s)'
  r'(?<!after\s)'
  r'(?:yarın|tomorrow|mañana|morgen)(?!\p{L})',
);
final _today = _re(r'(?<!\p{L})(?:bugün|today|hoy|heute)(?!\p{L})');

/// A charge day told in the past ("the renewal was today"): no next day.
final _wasDay = _re(
  r'(?<!\p{L})(?:was|were|fue|era|war|waren|idi|oldu|happened|passed|'
  r'geçti|ocurrió|yapıldı|yaptım|ödendi|erfolgt)(?!\p{L})|'
  // "first payment (today) made".
  r'(?<!\p{L})(?:payment|charge|pago|cobro|zahlung|abbuchung)'
  r'(?:\s+\p{L}+){0,2}?\s+'
  r'(?:made|done|hecho|gemacht|geleistet|getätigt)(?!\p{L})|'
  // "I made the first payment (today)": the person did it already.
  r'(?<!\p{L})(?:made|did|hice|hicimos|hizo|hecho|realicé|realizamos|'
  r'realizado|efectué)\s+(?:\p{L}+\s+){0,2}?'
  r'(?:payment|charge|pago|cobro)(?!\p{L})|'
  r'(?<!\p{L})(?:yaptık|gerçekleşti)(?!\p{L})',
);

/// A day of the month: "ayın 5'inde", "on the 5th", "el día 5", "am 5.".
final _monthDay = _re(
  r"(?<!\p{L})(?:ayın\s+(?<a>\d{1,2})(?:['’]\p{L}*|\.)?|"
  r'on\s+the\s+(?<b>\d{1,2})(?:st|nd|rd|th)?|'
  r'the\s+(?<c>\d{1,2})(?:st|nd|rd|th)\s+of|'
  r'el\s+(?:día\s+)?(?<d>\d{1,2})(?!\s*(?:de|del)\s+\p{L})|'
  r'am\s+(?<e>\d{1,2})\.(?!\s*\p{L}))(?!\d)',
);

/// The next charge named as such: a day word beside it is that day.
final _nextCharge = _re(
  r'(?<!\p{L})(?:(?:next|first)\s+(?:payment|charge|billing|bill|renewal)|'
  r'(?:sonraki|ilk|sıradaki|gelecek)\s+(?:ödeme\p{L}*|çekim\p{L}*|tahsilat\p{L}*)|'
  r'(?:próximo|primer)\s+(?:pago|cobro|cargo)|'
  r'(?:nächste|erste)\s+(?:zahlung|abbuchung))(?!\p{L})',
);

/// A start said right before a whole date ("from December 26 2026").
final _startBefore = _re(
  r'(?<!\p{L})(?:from|starting|since|due|as\s+of|desde|a\s+partir\s+de\p{L}*|'
  r'ab|seit)\s+(?:(?:on|the|el|día|dem|den)\s+){0,2}$',
);

final _joinWord = _re(r'(?<!\p{L})(?:and|but|ve|ama|y|pero|und|aber)(?!\p{L})');

/// A joining word right before: what follows may be about something else.
final _joinBefore = _re(r'(?<!\p{L})(?:and|but|ve|ama|y|pero|und|aber)\s+$');

/// The same said right after it ("26 Aralık 2026'dan itibaren").
final _startAfter = _re(
  r"^(?:['’]\p{L}+)?\s*(?:tarihin\p{L}*\s+)?itibar\p{L}*(?!\p{L})",
);

/// The only words that may stand between a named charge and its day; any
/// other word ("next payment for my car loan today") is about something else.
const _toDay =
    r'(?::?\s+(?:is|will|be|due|on|the|date|day|tarihi|günü|es|será|el|día|'
    r'ist|wird|am|den|dem|fällig)(?!\p{L})){0,4}:?\s+';

/// "Next payment (is on) ...": the named charge right before the day.
final _chargeBefore = _re('${_nextCharge.pattern}$_toDay\$');

/// What may stand between a renewal or a start and its day, or after the day,
/// and still be about the subscription: its amount and its period.
final _ownWords = _re(
  r'(?<!\p{L})(?:for|at|für|zu|por|a|it|is|es|ist|costs?|cuesta|kostet|'
  r'olarak|only|usd|eur|gbp|try|tl|lira|liraya?|dollars?|dolar\p{L}*|euros?|'
  r'avro\p{L}*|pounds?|on|am|el|the|den|dem|día)(?!\p{L})|[\d.,]+',
);

/// Nothing is left of [words] but the amount and the period.
bool _ownOnly(String words) {
  var rest = words;
  for (final p in _periods.values) {
    rest = rest.replaceAll(p, ' ');
  }
  return !RegExp(
    r'[\p{L}\d]',
    unicode: true,
  ).hasMatch(rest.replaceAll(_ownWords, ' '));
}

final _nameBehind = _re(
  r'^\s*(?:to|for|at|with|a|de|del|en|für|bei|von|zu)\s+',
);

/// "and (it) renews": the renewal goes on about the same subscription.
final _goesOn = _re(
  r'(?<!\p{L})(?:(?:and|ve|y|und)\s+)?(?:it\s+|se\s+|sich\s+)?$',
);

/// Between the subscription word in [before] and its end stand only the name
/// behind it, the amount and the period: what follows is still about it, not
/// about work or rent told in the same sentence. True without the word.
bool _stillAbout(String before) {
  final all = _subWord.allMatches(before);
  if (all.isEmpty) return true;
  final between = before
      .substring(all.last.end)
      .replaceFirst(_goesOn, '')
      .replaceFirst(RegExp(r"^['’]\p{L}+", unicode: true), '');
  if (_ownOnly(between)) return true;
  final prep = _nameBehind.firstMatch(between);
  if (prep == null) return false;
  final words = _word.allMatches(between, prep.end).take(_maxNameWords);
  return words.any((w) => _ownOnly(between.substring(w.end)));
}

/// The subscription word after the day is told right behind it, not behind
/// another matter.
bool _tellsBehind(String after) {
  final sub = _subWord.firstMatch(after);
  return sub != null &&
      _word.allMatches(after.substring(0, sub.start)).length <= 3 &&
      !_joinWord.hasMatch(after.substring(0, sub.start));
}

final _toDayWhole = _re('^$_toDay\$');

/// The renewal is said before the day, with nothing else between them but its
/// amount and period ("renews on ...", "renews for 10.99 USD a month on ...").
bool _renewsHere(String before, String rest) {
  // The subscription is told before the day, or right behind it.
  if (!_subWord.hasMatch(before) && _subWord.hasMatch(rest)) {
    if (!_tellsBehind(rest)) return false;
  }
  if (_renewalAfter.hasMatch(rest)) return _stillAbout(before);
  final all = _renewal.allMatches(before);
  if (all.isEmpty || !_stillAbout(before.substring(0, all.last.start))) {
    return false;
  }
  final between = before.substring(all.last.end);
  return _toDayWhole.hasMatch(between) || _ownOnly(between);
}

/// The renewal right after it ("26 Aralık 2026'da yenilenecek").
final _renewalAfter = _re(
  r"^(?:['’]\p{L}+)?\s*(?:tarihin\p{L}*\s+)?"
  '(?:${_renewal.pattern})',
);

const _monthsByNumber = <String, int>{
  'ocak': 1, 'şubat': 2, 'mart': 3, 'nisan': 4, 'mayıs': 5, 'haziran': 6, //
  'temmuz': 7, 'ağustos': 8, 'eylül': 9, 'ekim': 10, 'kasım': 11,
  'aralık': 12, 'january': 1, 'february': 2, 'march': 3, 'april': 4,
  'may': 5, 'june': 6, 'july': 7, 'august': 8, 'september': 9,
  'october': 10, 'november': 11, 'december': 12, 'jan': 1, 'feb': 2,
  'mar': 3, 'apr': 4, 'jun': 6, 'jul': 7, 'aug': 8, 'sep': 9, 'sept': 9,
  'oct': 10, 'nov': 11, 'dec': 12, 'enero': 1, 'febrero': 2, 'marzo': 3,
  'abril': 4, 'mayo': 5, 'junio': 6, 'julio': 7, 'agosto': 8,
  'septiembre': 9, 'octubre': 10, 'noviembre': 11, 'diciembre': 12,
  'januar': 1, 'februar': 2, 'märz': 3, 'mai': 5, 'juni': 6, 'juli': 7,
  'oktober': 10, 'dezember': 12,
};

final _months = {
  for (final e in _monthsByNumber.entries) _fold(e.key): e.value,
};

final _monthAlt =
    (_monthsByNumber.keys.toList()
          ..sort((a, b) => b.length.compareTo(a.length)))
        .join('|');

/// "December 26 2026", "Dec 26th, 2026", "26 December 2026", "26 Aralık
/// 2026", "26 de diciembre de 2026", "26. Dezember 2026", "2026-12-26".
final _wholeDate = _re(
  '(?<![\\p{L}\\d])(?:'
  '(?<m1>$_monthAlt)\\.?\\s+(?<d1>\\d{1,2})(?:st|nd|rd|th)?,?\\s+(?<y1>20\\d{2})|'
  '(?<d2>\\d{1,2})(?:st|nd|rd|th|\\.)?\\s+(?:of\\s+|de\\s+)?(?<m2>$_monthAlt)'
  '\\.?,?\\s+(?:de\\s+|del\\s+)?(?<y2>20\\d{2})|'
  '(?<y3>20\\d{2})-(?<m3>\\d{2})-(?<d3>\\d{2})'
  ')(?!\\d)',
);

DateTime? _dayOfWhole(RegExpMatch m) {
  final y = m.namedGroup('y1') ?? m.namedGroup('y2') ?? m.namedGroup('y3')!;
  final d = m.namedGroup('d1') ?? m.namedGroup('d2') ?? m.namedGroup('d3')!;
  final name = m.namedGroup('m1') ?? m.namedGroup('m2');
  final mo = name == null
      ? int.parse(m.namedGroup('m3')!)
      : _months[_fold(name)]!;
  return parseStoryDay(
    '$y-${mo.toString().padLeft(2, '0')}-${d.padLeft(2, '0')}',
  );
}

/// The next charge day the words give, with their span in [text]; null when
/// none or more than one is told (then it is left empty, never guessed).
(String, int, int)? _nextDay(
  String text,
  DateTime writtenAt, {
  required bool renewal,
  required bool monthly,
}) {
  final today = DateTime(writtenAt.year, writtenAt.month, writtenAt.day);
  bool named(RegExpMatch m) =>
      _chargeBefore.hasMatch(text.substring(0, m.start));
  // A whole date with its year is certain: the first charge when a charge or
  // a start is told right beside it, and only when it is not over.
  final whole = _wholeDate.allMatches(text).toList();
  if (whole.length == 1) {
    final m = whole.single, day = _dayOfWhole(m);
    if (day != null && day.isBefore(today)) {
      // Since when it runs, long ago: another day told is still the next one.
      return _nextDay(
        text.replaceRange(m.start, m.end, ' ' * (m.end - m.start)),
        writtenAt,
        renewal: renewal,
        monthly: monthly,
      );
    }
  }
  if (whole.isNotEmpty) {
    if (whole.length > 1 || _wasDay.hasMatch(text)) return null;
    final m = whole.single;
    // Another day beside it: two days are told, none is taken.
    bool beside(RegExp r) =>
        r.allMatches(text).any((d) => d.end <= m.start || d.start >= m.end);
    if (beside(_monthDay) || beside(_today) || beside(_tomorrow)) return null;
    final before = text.substring(0, m.start), rest = text.substring(m.end);
    if (!(named(m) && _ownOnly(rest)) &&
        !_renewsHere(before, rest) &&
        !_startsHere(before, rest)) {
      return null;
    }
    final day = _dayOfWhole(m);
    return day == null || day.isBefore(today)
        ? null
        : (storyDay(day), m.start, m.end);
  }
  if (_monthName.hasMatch(text)) return null;
  final found = <(String, int, int)>[];
  // "yarın" or "today" is the charge day only beside a renewal word; else
  // it may be the day of subscribing ("bugün abone oldum").
  // A day told in the past is the day of a charge made, never the next one.
  if (!_wasDay.hasMatch(text)) {
    for (final m in _tomorrow.allMatches(text)) {
      if (!renewal && !(named(m) && _ownOnly(text.substring(m.end)))) {
        continue;
      }
      found.add((storyDay(today.add(const Duration(days: 1))), m.start, m.end));
    }
    for (final m in _today.allMatches(text)) {
      if (!renewal && !(named(m) && _ownOnly(text.substring(m.end)))) {
        continue;
      }
      found.add((storyDay(today), m.start, m.end));
    }
  }
  // A day of the month is the next charge only of a monthly subscription;
  // of a yearly one the month is not told.
  for (final m
      in monthly ? _monthDay.allMatches(text) : const <RegExpMatch>[]) {
    final raw = [
      'a',
      'b',
      'c',
      'd',
      'e',
    ].map(m.namedGroup).firstWhere((g) => g != null)!;
    final d = int.parse(raw);
    if (d < 1 || d > 31) return null;
    // The next such day on or after the day it was written; a day the month
    // has not ("the 31st" in a short month) is left empty.
    var y = today.year, mo = today.month;
    if (d < today.day) {
      mo += 1;
      if (mo > 12) {
        mo = 1;
        y += 1;
      }
    }
    final day = parseStoryDay(
      '$y-${mo.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}',
    );
    if (day == null) return null;
    found.add((storyDay(day), m.start, m.end));
  }
  return found.length == 1 ? found.single : null;
}

final _cutMonth = _re('^\\.?\\s*(?:$_monthAlt)(?!\\p{L})');

/// The clause after [at] in [all] when it only tells the charge day of the
/// words before it ("..., next payment today", "..., starting January 5,
/// 2027") or ends a date cut in two at its full stop; empty otherwise.
String _chargeClause(String all, int from, int at) {
  final m = RegExp(
    r'^\s*[,;.]?\s*(?:[^,;.!?\n]|,(?=\s*20\d{2})|(?<=\d)\.(?=\s*\p{L}))+',
    unicode: true,
  ).firstMatch(all.substring(at));
  if (m == null) return '';
  final clause = m.group(0)!;
  // Another subscription, a payment made or a refusal is its own sentence.
  if ([_subWord, _paid, _negation].any((r) => r.hasMatch(clause))) return '';
  final cut = _wholeDate
      .allMatches(all.substring(from, at + clause.length))
      .any((d) => from + d.start < at && from + d.end > at);
  return cut || _chargeStart.hasMatch(clause) ? clause : '';
}

/// The subscription starts on the day between [before] and [rest]: a start is
/// said right beside it, no joining word opens another matter there, and after
/// it stand only its period or, when none was told before, its amount.
bool _startsHere(String before, String rest) {
  final start = _startBefore.firstMatch(before);
  if (start == null && !_startAfter.hasMatch(rest)) return false;
  if (_joinBefore.hasMatch(before.substring(0, start?.start))) return false;
  if (!_stillAbout(before.substring(0, start?.start))) return false;
  final after = rest.replaceFirst(_startAfter, '');
  // "From January 5 2027 my Netflix subscription is ..."
  return _ownOnly(after) || _tellsBehind(after);
}

/// Nothing is said after the day but the end of its own phrase.
bool _dayEnds(String rest) => !RegExp(
  r'[\p{L}\d]',
  unicode: true,
).hasMatch(rest.replaceFirst(_startAfter, ''));

/// A day in any of the forms read here.
final _anyDay = [
  _wholeDate,
  _monthDay,
  _today,
  _tomorrow,
].map((r) => r.pattern.replaceAll(RegExp(r'\(\?<[a-z]\d?>'), '(?:')).join('|');

/// The clause opens with the charge or the start and its day at once: every
/// word up to the day is understood.
final _chargeStart = _re(
  r'^\s*[,;.]?\s*(?:(?:and|with|the|my|ve|y|con|el|mi|und|mit|die|der)\s+){0,2}'
  '(?:${_nextCharge.pattern}$_toDay(?:$_anyDay)|'
  // Also right at the day: "next payment on the 5th".
  '${_nextCharge.pattern}:?\\s+(?:$_anyDay)|'
  r'(?:from|starting|as\s+of|desde|a\s+partir\s+de\p{L}*|ab)\s+'
  r'(?:(?:on|the|el|día|dem|den)\s+){0,2}'
  '(?:$_anyDay)|'
  '(?:$_anyDay)'
  r"(?:['’]\p{L}+)?\s+(?:tarihin\p{L}*\s+)?itibar)",
);

// ── Proposal ─────────────────────────────────────────────────────────────

class SubscriptionProposal extends Proposal {
  const SubscriptionProposal({
    required this.partIndex,
    required this.span,
    required this.fields,
    this.renewal = false,
    this.paid = false,
    this.moreParts = const {},
  });

  @override
  String get kindId => subscriptionKind;
  @override
  final Set<int> moreParts;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  @override
  final List<SourcedField> fields;

  /// Told as an expected charge ("renews tomorrow"): shown as a renewal of
  /// the subscription, never as a payment.
  final bool renewal;

  /// Told as a charge already made that comes back.
  final bool paid;

  String? get name {
    final v = field('name')?.value;
    return v is String ? v : null;
  }

  Money? get amount {
    final v = field('amount')?.value;
    return v is Money ? v : null;
  }

  String? get period {
    final v = field('period')?.value;
    return v is String ? v : null;
  }

  /// 'yyyy-MM-dd' or null (not told).
  String? get nextDate {
    final v = field('next')?.value;
    return v is String ? v : null;
  }

  @override
  SubscriptionProposal withField(String key, Object? value) =>
      SubscriptionProposal(
        partIndex: partIndex,
        span: span,
        renewal: renewal,
        paid: paid,
        moreParts: moreParts,
        fields: fixedFields(
          fields,
          key,
          value is String ? value.trim() : value,
        ),
      );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'name': name,
    'amount': amount == null
        ? null
        : {'minor': amount!.minor, 'currency': amount!.currency},
    'period': period,
    'next': nextDate,
    'renewal': renewal,
  };
}

/// A saved subscription as the subscriptions screen reads it.
class SubscriptionRecord {
  const SubscriptionRecord({
    required this.id,
    required this.name,
    required this.amount,
    required this.period,
    this.nextDate,
  });
  final String id;
  final String name;
  final Money amount;
  final String period;

  /// 'yyyy-MM-dd'; null = none saved (create) or keep the saved one (update).
  final String? nextDate;
}

// ── Port, writer, total ──────────────────────────────────────────────────

/// The subscriptions store of the finance family (L2-043, kind
/// `finance_subscription`). The app binds it at start; null = no family yet
/// (the writer answers noGate).
abstract interface class FinanceSubscriptionPort {
  /// The owner's active subscriptions (kind subscription, bill or rent; not
  /// deleted), read by the subscriptions screen's function.
  Future<List<SubscriptionRecord>> subscriptions(String ownerRef);

  /// Writes [row] for [ownerRef] under [recordId]; called inside the gate's
  /// transaction only. [create]: a new row of kind 'subscription', an
  /// expense, with the default category (none is guessed); else only the
  /// amount, the period and, when [SubscriptionRecord.nextDate] is not null,
  /// the next charge day of that row: its name, category, kind and currency
  /// untouched. Never a money movement.
  Future<void> put(
    String ownerRef,
    String recordId,
    SubscriptionRecord row, {
    required bool create,
  });
}

abstract final class FinanceSubscriptionPorts {
  static FinanceSubscriptionPort? current;
}

/// A subscription of the same name was saved between the check and the
/// write, or the replaced one changed its currency.
class SubscriptionExists implements Exception {
  const SubscriptionExists();
}

/// Problems of a subscription proposal; the validator and the writer use it.
List<FieldProblem> subscriptionProblems(SubscriptionProposal p) {
  final out = askedProblems(p, const ['name', 'amount', 'period']);
  final name = p.name;
  if (name != null &&
      (name.trim().length < 2 ||
          name.length > 60 ||
          _stopFolded.contains(_fold(name)))) {
    out.add(const FieldProblem('name', 'invalid'));
  }
  final a = p.amount;
  if (a != null && a.minor <= 0) {
    out.add(const FieldProblem('amount', 'invalid'));
  }
  final period = p.period;
  if (period != null && !subscriptionPeriods.contains(period)) {
    out.add(const FieldProblem('period', 'invalid'));
  }
  final next = p.nextDate;
  if (next != null && parseStoryDay(next) == null) {
    out.add(const FieldProblem('next', 'invalid'));
  }
  return out;
}

class SubscriptionWriter implements KindWriter {
  SubscriptionWriter([this._port, this._activeOwner = activeFinanceOwner]);
  final FinanceSubscriptionPort? _port;
  final String Function() _activeOwner;
  FinanceSubscriptionPort? get port =>
      _port ?? FinanceSubscriptionPorts.current;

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
      return storyRowChange<SubscriptionRecord>(
        c,
        kind: subscriptionKind,
        editor: port is StoryRowEditor<SubscriptionRecord>
            ? port as StoryRowEditor<SubscriptionRecord>
            : null,
        activeOwner: _activeOwner,
      );
    }
    if (p is! SubscriptionProposal || subscriptionProblems(p).isNotEmpty) {
      return KindWriteResult(StoryWriteStatus.rejected, recordId: c.recordId);
    }
    if (_activeOwner() != c.ownerRef) {
      return KindWriteResult(
        StoryWriteStatus.foreignOwner,
        recordId: c.recordId,
      );
    }
    final name = _fold(p.name!);
    if (c.correction) {
      return storyRowChange<SubscriptionRecord>(
        c,
        kind: subscriptionKind,
        editor: port is StoryRowEditor<SubscriptionRecord>
            ? port as StoryRowEditor<SubscriptionRecord>
            : null,
        activeOwner: _activeOwner,
        row: SubscriptionRecord(
          id: c.recordId,
          name: p.name!,
          amount: p.amount!,
          period: p.period!,
          nextDate: p.nextDate,
        ),
        taken: () async => renameTakenBy(
          await port.subscriptions(c.ownerRef),
          c.recordId,
          idOf: (r) => r.id,
          nameOf: (r) => r.name,
          name: p.name!,
          key: _fold,
        ),
      );
    }
    final List<SubscriptionRecord> saved;
    try {
      saved = await port.subscriptions(c.ownerRef);
    } on Object catch (e) {
      return KindWriteResult(
        StoryWriteStatus.failed,
        recordId: c.recordId,
        error: e.runtimeType.toString(),
      );
    }
    final same = [
      for (final s in saved)
        if (_fold(s.name) == name) s,
    ];
    final update = c.op == WriteOp.update;
    final ownRetry = same.length == 1 && same.single.id == c.recordId;
    if (!update && same.isNotEmpty && !ownRetry) return _refused(c, 'exists');
    SubscriptionRecord? old;
    if (update) {
      for (final s in same) {
        if (s.id == c.replaces && c.replaces == c.recordId) old = s;
      }
      if (old == null) return _refused(c, 'replaces');
      // The saved amount is in its currency; another one is a new thing,
      // never a silent change.
      if (old.amount.currency != p.amount!.currency) {
        return _refused(c, 'currency');
      }
    }
    return gatedStoryWrite(
      c,
      kind: subscriptionKind,
      activeOwner: _activeOwner,
      apply: () async {
        // Again inside the transaction: a subscription of the name saved
        // since the first read (two quick choices) stops this write whole.
        final now = await port.subscriptions(c.ownerRef);
        if (!update &&
            now.any((s) => _fold(s.name) == name && s.id != c.recordId)) {
          throw const SubscriptionExists();
        }
        if (update &&
            !now.any(
              (s) =>
                  s.id == c.recordId && s.amount.currency == p.amount!.currency,
            )) {
          throw const SubscriptionExists();
        }
        await port.put(
          c.ownerRef,
          c.recordId,
          SubscriptionRecord(
            id: c.recordId,
            // An update keeps the saved spelling.
            name: old?.name ?? p.name!,
            amount: p.amount!,
            period: p.period!,
            nextDate: p.nextDate,
          ),
          create: !update,
        );
      },
    );
  }

  /// A subscription has no derived rows: a renewal is no movement.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// The owner's subscription amounts by currency AND period in minor units
/// ('TRY/monthly'): never summed across currencies or periods, never
/// counted as spending. Plus their count.
class SubscriptionAmountTotal implements KindTotal {
  SubscriptionAmountTotal([this._port]);
  final FinanceSubscriptionPort? _port;

  @override
  String get key => 'subscription.amount';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? FinanceSubscriptionPorts.current;
    if (port == null) return const {};
    final out = <String, num>{'subscriptions': 0};
    for (final s in await port.subscriptions(q.ownerRef)) {
      out['subscriptions'] = out['subscriptions']! + 1;
      final k = '${s.amount.currency}/${s.period}';
      out[k] = (out[k] ?? 0) + s.amount.minor;
    }
    return out;
  }
}

/// "Netflix · 229.00 TRY / monthly": the name stands first, before " · ".
String subscriptionSummary(SubscriptionRecord s) {
  final whole = plainMoney(s.amount.minor, s.amount.currency);
  final next = s.nextDate == null ? '' : ' · ${s.nextDate}';
  return '${s.name} · $whole ${s.amount.currency} / ${s.period}$next';
}

// ── Kind ─────────────────────────────────────────────────────────────────

class SubscriptionKind
    implements StoryKind, KindSpelledTwins, KindDaylessTwins, KindKeepsOther {
  SubscriptionKind({
    FinanceSubscriptionPort? port,
    String Function() activeOwner = activeFinanceOwner,
  }) : _port = port,
       writer = SubscriptionWriter(port, activeOwner),
       totals = [SubscriptionAmountTotal(port)];

  final FinanceSubscriptionPort? _port;

  @override
  String get id => subscriptionKind;
  @override
  int get version => 1;
  @override
  KindRelease get release => KindRelease.off;

  /// The router calls "Netflix aboneliğim aylık 229 TL" a record and an
  /// expected renewal a plan; the subscription or renewal word is required
  /// either way.
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.plan,
    MessageRoute.record,
  };

  /// An expected renewal is not a payment: the expense proposal of the same
  /// words goes.
  @override
  Set<String> get replaces => const {'expense'};
  @override
  bool keepsOther(Proposal own, Proposal other) =>
      own is SubscriptionProposal && own.paid && other.kindId == 'expense';
  @override
  final KindWriter writer;
  @override
  final List<KindTotal> totals;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final words = captureSumInWords;
    if (words != null && words.text == ctx.input.text) {
      return _proposeInDigits(words, part, ctx);
    }
    final found = _propose(part, ctx);
    if (captureNamesSumInWords(part.text) == null) return found;
    // "thirty two pounds due Dec 18": a number beside is another one.
    return [
      for (final p in found)
        p.field('amount')?.value == null ? p : p.withField('amount', null),
    ];
  }

  /// Whether the story, its sums in words written in digits, gives a
  /// subscription of [amount].
  static bool inDigits(Money amount, StoryContext ctx) {
    final digits = captureNamesSumInWords(ctx.input.text);
    if (digits == null) return false;
    final kind = SubscriptionKind();
    final read = storyContextOf(ctx.input.withText(digits), ctx.now);
    return read.parts
        .where((p) => kind.routes.contains(p.route))
        .expand((p) => kind._propose(p, read))
        .any((p) => p.amount == amount);
  }

  /// A closed sentence with its sum in words: what the same sentence gives in
  /// digits, with its places in the words of the person.
  List<Proposal> _proposeInDigits(
    CaptureSumInWords words,
    StoryPart part,
    StoryContext ctx,
  ) {
    final digits = storyContextOf(ctx.input.withText(words.digits), ctx.now);
    if (digits.parts.length != ctx.parts.length) return _propose(part, ctx);
    SourceSpan place(SourceSpan s) =>
        SourceSpan(words.placeOf(s.start), words.placeOf(s.end));
    return [
      for (final p in _propose(digits.parts[part.index], digits))
        SubscriptionProposal(
          partIndex: p.partIndex,
          span: place(p.span),
          renewal: p.renewal,
          paid: p.paid,
          moreParts: p.moreParts,
          fields: [
            for (final f in p.fields)
              f.span == null
                  ? f
                  : f.copyWith(
                      span: place(f.span!),
                      conversion: f.key == 'amount'
                          ? SourceConversion.wordsToNumber
                          : null,
                    ),
          ],
        ),
    ];
  }

  List<SubscriptionProposal> _propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    final sub = _subWord.firstMatch(text);
    final renew = _renewal.firstMatch(text);
    final sentence = _sentenceOf(part, ctx);
    final repeats = captureRepeats(text);
    if (sub == null &&
        renew == null &&
        (!repeats || captureRepeatsUnsubscribed(text))) {
      return const [];
    }
    if (_negation.hasMatch(sentence) || sentence.contains('?')) {
      return const [];
    }
    // "my Netflix renewal was today, $15 a month": the price of the
    // subscription told before the comma, not a second one.
    if (sub == null &&
        renew == null &&
        (_subWord.hasMatch(sentence) ||
            _renewal.hasMatch(sentence) ||
            // "salary came in, \$3000 a month".
            (_amountFirst.hasMatch(text) && !captureRepeats(sentence)))) {
      return const [];
    }
    final paid = _paid.hasMatch(sentence) || (sub == null && renew == null);
    if (paid && !repeats) return const [];
    final base = part.start;
    SourceSpan? at(int s, int e) =>
        base < 0 ? null : SourceSpan(base + s, base + e);

    // Amount: exactly one amount in the words, else asked.
    var money = findMoney(
      text,
      offset: base < 0 ? 0 : base,
      language: part.language,
      profileCurrency: ctx.input.profileCurrency,
      currencyChosen: ctx.input.currencyChosen,
      frame: _periodFrame,
    );
    // "Adobe yıllık üyelik yenilendi, 5.499 TL": the amount behind the comma.
    final after = part.index + 1 < ctx.parts.length
        ? ctx.parts[part.index + 1]
        : null;
    if (paid && money.isEmpty && base >= 0 && after != null) {
      // Only behind a comma: "Netflix renewed. 15 dollars for lunch" is two.
      final end = base + text.length;
      if (after.start >= end &&
          RegExp(
            r'^\s*[,:]?\s*$',
          ).hasMatch(ctx.input.text.substring(end, after.start)) &&
          _amountFirst.hasMatch(after.text)) {
        money = findMoney(
          after.text,
          offset: after.start,
          language: part.language,
          profileCurrency: ctx.input.profileCurrency,
          currencyChosen: ctx.input.currencyChosen,
          frame: _periodFrame,
        );
      }
    }
    final one = money.length == 1 && base >= 0 ? money.single : null;
    // An income that comes back is no subscription; where it is open who
    // paid whom, the payment itself is asked.
    final said = one == null ? text : '$text ${one.span.of(ctx.input.text)}';
    if (paid &&
        (captureIsNoSubscription(said, languageCode: part.language) ||
            parseCaptureSegment(
                  said,
                  languageCode: part.language,
                  now: ctx.input.writtenAt,
                ).type !=
                CaptureType.expense)) {
      return const [];
    }
    // A renewal word alone ("pasaport yenilenecek") is a subscription only
    // with an amount of money in its words.
    if (sub == null && !paid && (one == null || one.money == null)) {
      return const [];
    }

    // Name: after a preposition that follows the word, else before it.
    // Without either word the name stands before the charge or the amount.
    final key =
        sub ??
        renew ??
        _beforeThis.firstMatch(text) ??
        RegExp(r'$').firstMatch(text)!;
    final full = base < 0 ? text : ctx.input.text;
    final o = base < 0 ? 0 : base;
    (int, int)? back(int at) {
      final n = _nameBackward(text, at);
      return n == null ? null : (o + n.$1, o + n.$2);
    }

    (int, int)? name;
    final next = RegExp(
      r'^\s+(\S+)',
      unicode: true,
    ).firstMatch(text.substring(key.end));
    // A name before the word wins ("Netflix subscription for the family").
    name = back(key.start);
    if (name == null &&
        next != null &&
        _namePreps.contains(_fold(next.group(1)!))) {
      name = _nameForward(full, o + key.end + next.end);
    }
    // "Netflix aboneliğim ... yenileniyor": the renewal word may stand after.
    if (name == null &&
        sub != null &&
        renew != null &&
        renew.start < sub.start) {
      name = back(renew.start);
    }

    // Period: one named period, else asked.
    final found = <(String, RegExpMatch)>[
      for (final e in _periods.entries)
        for (final m in e.value.allMatches(text)) (e.key, m),
    ];
    // "3 ayda bir" is quarterly, not also monthly: a match inside a longer
    // one of another period does not count.
    found.removeWhere(
      (a) => found.any(
        (b) =>
            b.$1 != a.$1 &&
            b.$2.start <= a.$2.start &&
            b.$2.end >= a.$2.end &&
            b.$2.end - b.$2.start > a.$2.end - a.$2.start,
      ),
    );
    final kinds = {for (final (k, _) in found) k};
    var period = kinds.length == 1 && !_periodNoise.hasMatch(text)
        ? found.first
        : null;
    // A count right before the period word ("6 aylık") makes another
    // period; the amount itself ("\$15 a month") is no count.
    final count = period == null
        ? null
        : _countBefore.firstMatch(text.substring(0, period.$2.start));
    if (count != null &&
        !money.any(
          (m) =>
              m.money != null &&
              m.span.start <= o + count.start &&
              m.span.end >= o + count.start,
        )) {
      period = null;
    }

    (String, int, int)? dayIn(String words) => _nextDay(
      words,
      ctx.input.writtenAt,
      renewal: renew != null,
      monthly: period?.$1 == 'monthly',
    );
    var moreParts = const <int>{};
    // "am 5." cut off from "März 2027" is no day of the month.
    final cut =
        base >= 0 &&
        _monthDay
            .allMatches(text)
            .any((d) => text.substring(d.end).trim().isEmpty) &&
        _cutMonth.hasMatch(full.substring(base + text.length));
    var day = base < 0 || cut || paid ? null : dayIn(text);
    if (day == null && base >= 0 && !paid) {
      // The day may stand behind the comma that ended this part.
      final clause = _chargeClause(full, base, base + text.length);
      if (clause.isNotEmpty) day = dayIn('$text$clause');
      // Only a clause read to its last word tells the day of this proposal,
      // and is answered with it; else both are left as they are.
      if (day != null && !_dayEnds('$text$clause'.substring(day.$3))) {
        day = null;
      }
      if (day != null) {
        final end = base + text.length + clause.length;
        moreParts = {
          for (final p in ctx.parts)
            if (p.start >= base + text.length &&
                p.start + p.text.trimRight().length <= end)
              p.index,
        };
      }
    }

    // A name at the start of its part may have been split off at a joining
    // word ("Netflix ve Spotify aboneliği"): asked.
    if (name != null &&
        base > 0 &&
        name.$1 - o <= text.length &&
        text.substring(0, name.$1 - o).trim().isEmpty) {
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
    final nameSpan = name == null || base < 0
        ? null
        : SourceSpan(name.$1, name.$2);
    final spans = [
      at(key.start, key.end),
      if (renew != null) at(renew.start, renew.end),
      nameSpan,
      one?.span,
      if (period != null) at(period.$2.start, period.$2.end),
      if (day != null) at(day.$2, day.$3),
    ].whereType<SourceSpan>();
    final start = spans.isEmpty
        ? 0
        : spans.map((s) => s.start).reduce((a, b) => a < b ? a : b);
    final end = spans.isEmpty
        ? 0
        : spans.map((s) => s.end).reduce((a, b) => a > b ? a : b);
    return [
      SubscriptionProposal(
        partIndex: part.index,
        span: base < 0 ? const SourceSpan(0, 0) : SourceSpan(start, end),
        renewal: renew != null,
        paid: paid,
        moreParts: moreParts,
        fields: [
          wordsField('name', ctx.input, nameSpan),
          moneyField('amount', one),
          SourcedField(
            key: 'period',
            spec: const ChoiceSpec(subscriptionPeriods),
            value: period?.$1,
            span: period == null ? null : at(period.$2.start, period.$2.end),
          ),
          SourcedField(
            key: 'next',
            spec: const DaySpec(),
            value: day?.$1,
            span: day == null ? null : at(day.$2, day.$3),
            conversion: day == null
                ? SourceConversion.asWritten
                : SourceConversion.dayWords,
          ),
        ],
      ),
    ];
  }

  @override
  ModelRow toModelRow(Proposal p) {
    final c = moneyCheck(p.field('amount'));
    return ModelRow(
      values: c.values,
      money: c.values.isNotEmpty,
      currency: c.currency,
      names: namesOf(p, const ['name']),
      missing: {if (c.values.isEmpty) 'amount': SourceField.amount},
      checkDay: false,
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) =>
      p is SubscriptionProposal
      ? subscriptionProblems(p)
      : const [FieldProblem('kind', 'other')];

  /// The model path gives no subscription: it is read from the words only.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;

  // ── One subscription per name ──────────────────────────────────────────

  /// Every active subscription of the owner: the day does not matter.
  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? FinanceSubscriptionPorts.current;
    if (port == null) return const [];
    return [
      for (final s in await port.subscriptions(ownerRef))
        ExistingRecord(
          recordId: s.id,
          kindId: subscriptionKind,
          summary: subscriptionSummary(s),
          currency: s.amount.currency,
        ),
    ];
  }

  @override
  int spelling(Proposal p, ExistingRecord e) {
    final n = p is SubscriptionProposal ? p.name : null;
    final i = e.summary.indexOf(' · ');
    return n != null && i > 0 ? spellingRank(n, e.summary.substring(0, i)) : 1;
  }

  /// Same name (case and the circumflex aside) = the same subscription.
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! SubscriptionProposal || e.kindId != subscriptionKind) {
      return false;
    }
    final n = p.name;
    if (n == null) return false;
    final i = e.summary.indexOf(' · ');
    return i > 0 && _fold(e.summary.substring(0, i)) == _fold(n);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) =>
      a is SubscriptionProposal &&
      b is SubscriptionProposal &&
      a.name != null &&
      b.name != null &&
      _fold(a.name!) == _fold(b.name!);
}
