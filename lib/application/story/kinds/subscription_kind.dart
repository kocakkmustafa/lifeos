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
///   charged", "renewed") gives no subscription here: it is a payment.
/// - One subscription per name: a saved subscription of the owner with the
///   same name is shown as that one (keep or replace), never a second row.
/// - Money is never guessed: the amount is the one written, the period the
///   one named; the next charge day only from day words ("yarın", "on the
///   5th"), else left empty; a change never changes the saved currency.
library;

import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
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
    r'each month|every month|mensual\p{L}*|al mes|por mes|monatlich\p{L}*|'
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

/// Case and dotted/dotless i aside.
String _fold(String s) =>
    s.trim().toLowerCase().replaceAll('ı', 'i').replaceAll('i̇', 'i');

final _word = RegExp(r"[^\s.,;:!?()]+", unicode: true);

/// A word of a name: letters, digits, '+', '&' or '-', with a letter in it.
final _nameWord = RegExp(r'^(?=.*\p{L})[\p{L}\d+&\-]+$', unicode: true);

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
  r'geçti|ocurrió)(?!\p{L})',
);

/// A day of the month: "ayın 5'inde", "on the 5th", "el día 5", "am 5.".
final _monthDay = _re(
  r"(?<!\p{L})(?:ayın\s+(?<a>\d{1,2})(?:['’]\p{L}*|\.)?|"
  r'on\s+the\s+(?<b>\d{1,2})(?:st|nd|rd|th)?|'
  r'the\s+(?<c>\d{1,2})(?:st|nd|rd|th)\s+of|'
  r'el\s+(?:día\s+)?(?<d>\d{1,2})(?!\s*(?:de|del)\s+\p{L})|'
  r'am\s+(?<e>\d{1,2})\.(?!\s*\p{L}))(?!\d)',
);

/// The next charge day the words give, with their span in [text]; null when
/// none or more than one is told (then it is left empty, never guessed).
(String, int, int)? _nextDay(
  String text,
  DateTime writtenAt, {
  required bool renewal,
  required bool monthly,
}) {
  if (_monthName.hasMatch(text)) return null;
  final found = <(String, int, int)>[];
  final today = DateTime(writtenAt.year, writtenAt.month, writtenAt.day);
  // "yarın" or "today" is the charge day only beside a renewal word; else
  // it may be the day of subscribing ("bugün abone oldum").
  // A day told in the past is the day of a charge made, never the next one.
  if (renewal && !_wasDay.hasMatch(text)) {
    for (final m in _tomorrow.allMatches(text)) {
      found.add((storyDay(today.add(const Duration(days: 1))), m.start, m.end));
    }
    for (final m in _today.allMatches(text)) {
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

// ── Proposal ─────────────────────────────────────────────────────────────

class SubscriptionProposal extends Proposal {
  const SubscriptionProposal({
    required this.partIndex,
    required this.span,
    required this.fields,
    this.renewal = false,
  });

  @override
  String get kindId => subscriptionKind;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  @override
  final List<SourcedField> fields;

  /// Told as an expected charge ("renews tomorrow"): shown as a renewal of
  /// the subscription, never as a payment.
  final bool renewal;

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
        taken: () async => nameTakenBy(
          await port.subscriptions(c.ownerRef),
          c.recordId,
          idOf: (r) => r.id,
          keyOf: (r) => _fold(r.name),
          key: name,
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
  final digits = minorDigitsOf(s.amount.currency);
  final whole = digits == 0
      ? '${s.amount.minor}'
      : (s.amount.minor / 100).toStringAsFixed(2);
  final next = s.nextDate == null ? '' : ' · ${s.nextDate}';
  return '${s.name} · $whole ${s.amount.currency} / ${s.period}$next';
}

// ── Kind ─────────────────────────────────────────────────────────────────

class SubscriptionKind implements StoryKind, KindDuplicates, KindDaylessTwins {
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
  final KindWriter writer;
  @override
  final List<KindTotal> totals;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    final sub = _subWord.firstMatch(text);
    final renew = _renewal.firstMatch(text);
    if (sub == null && renew == null) return const [];
    final sentence = _sentenceOf(part, ctx);
    if (_negation.hasMatch(sentence) ||
        _paid.hasMatch(sentence) ||
        sentence.contains('?')) {
      return const [];
    }
    final base = part.start;
    SourceSpan? at(int s, int e) =>
        base < 0 ? null : SourceSpan(base + s, base + e);

    // Amount: exactly one amount in the words, else asked.
    final money = findMoney(
      text,
      offset: base < 0 ? 0 : base,
      language: part.language,
      profileCurrency: ctx.input.profileCurrency,
      currencyChosen: ctx.input.currencyChosen,
      frame: _periodFrame,
    );
    final one = money.length == 1 && base >= 0 ? money.single : null;
    // A renewal word alone ("pasaport yenilenecek") is a subscription only
    // with an amount of money in its words.
    if (sub == null && (one == null || one.money == null)) return const [];

    // Name: after a preposition that follows the word, else before it.
    final key = sub ?? renew!;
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

    final day = base < 0
        ? null
        : _nextDay(
            text,
            ctx.input.writtenAt,
            renewal: renew != null,
            monthly: period?.$1 == 'monthly',
          );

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

  /// Same name (as written, case aside) = the same subscription.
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
