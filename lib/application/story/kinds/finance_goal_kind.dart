/// L2-072 — a finance goal from chat ("araba için 200.000 TL biriktirmek
/// istiyorum", "I want to save $5000 for a trip"): a savings target with its
/// name. Kind of the story slice (requests/L2-062.md sections 5 and 6),
/// release off.
///
/// Promises:
/// - A finance goal is not a life goal: only a saving word with an amount
///   makes one ("hedefim maraton koşmak" gives nothing), and it is written
///   only into the finance goals of the finance family, never into the life
///   goals.
/// - Currencies are never summed together: totals are per currency, two
///   currencies in the words leave the target asked, and a change of a saved
///   goal never changes its currency.
/// - Money is never guessed: the target is the one amount written; a monthly
///   amount ("ayda 1000 TL"), a multiplier word ("200 bin", "$5 thousand")
///   or a past saving ("biriktirdim") is no target.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of a finance goal (the finance family's `finance_goal`).
const financeGoalKind = 'finance_goal';

// ── Words ────────────────────────────────────────────────────────────────

RegExp _re(String s) => RegExp(s, caseSensitive: false, unicode: true);

/// A saving of the future, by language. Past forms ("biriktirdim", "saved",
/// "ahorré", "gespart") are a contribution, never a goal.
final _saving = <String, RegExp>{
  'tr': _re(
    r'(?<!\p{L})(?:biriktir(?:mek|meliyim|meliyiz|mem|memiz|eceğim|eceğiz|'
    r'eyim|elim|iyorum|iyoruz|mek istiyorum)?|(?:birikim|tasarruf)\s+hedef\p{L}*)(?!\p{L})',
  ),
  'en': _re(
    r'(?<!\p{L})(?:save|saving)(?:\s+up)?(?!\p{L})|(?<!\p{L})savings?\s+(?:goal|target)(?!\p{L})',
  ),
  'es': _re(
    r'(?<!\p{L})(?:ahorrar|ahorraré|ahorraremos|ahorrando|meta de ahorro|objetivo de ahorro)(?!\p{L})',
  ),
  'de': _re(
    r'(?<!\p{L})(?:(?:an)?sparen|spare\s+(?:auf|für)|sparziel\p{L}*)(?!\p{L})',
  ),
};

final _negation = _re(
  r"(?<!\p{L})(?:\p{L}+n['’]t|dont|do not|not|never|no|nunca|kein\p{L}*|"
  r'nicht|asla|biriktirm(?:e[yd]|i[yş]|ez)\p{L}*|biriktireme\p{L}*|'
  r'vazgeç\p{L}*|iptal\p{L}*|sil|silin|sildim|delete|remove|cancel\p{L}*|'
  r'borra\p{L}*|lösch\p{L}*|olmasın|istemiyorum|istemiyoruz|istemem|'
  r'değil\p{L}*|stop|stopped|quit|dejé|dejar|aufgehört|aufhören)(?!\p{L})',
);

/// A saving already made: its amount is no target ("I already saved $200
/// so I want to save for a trip").
final _pastSaving = _re(
  r'(?<!\p{L})(?:biriktirdi\p{L}*|biriktirmişti\p{L}*|biriktirmiş\p{L}*|'
  r'saved|ahorré|ahorramos|ahorrado|gespart|angespart)(?!\p{L})',
);

/// Words of a payment made: the money is gone, it is no target.
final _paid = _re(
  r'(?<!\p{L})(?:paid|spent|bought|öde(?:di|miş)\p{L}*|harca(?:dı|mış)\p{L}*|'
  r'aldı(?:m|k)?|verdi(?:m|k)?|pagué|pagamos|gasté|gastamos|compré|bezahlt\p{L}*|'
  r'ausgegeben|gekauft)(?!\p{L})',
);

/// A number glued to a multiplier ("200bin", "10k"): the reader skips it, so
/// another amount must not stand in for it.
final _gluedMultiplier = _re(
  r'\d(?:bin|milyon|k|m|mio|thousand|million|tausend|mil)(?!\p{L})',
);

/// An amount per period is a contribution, not the target.
final _period = _re(
  r'(?<!\p{L})(?:aylık|ayda|her ay|haftalık|haftada|yıllık|yılda|günlük|'
  r'günde|monthly|weekly|yearly|daily|a month|per month|each month|'
  r'every month|a week|per week|a year|per year|a day|per day|mensual\p{L}*|'
  r'al mes|por mes|semanal\p{L}*|a la semana|monatlich\p{L}*|pro monat|'
  r'im monat|wöchentlich\p{L}*|pro woche)(?!\p{L})',
);

/// A word that multiplies the number before it: the written number alone is
/// not the amount.
final _multiplier = _re(
  r'^\s*(?:bin|milyon|milyar|k|thousand|million|billion|grand|mil|millones|'
  r'tausend|mio|millionen|mrd)(?!\p{L})',
);

/// Words after a plain amount that keep it money in a goal sentence.
final _goalFrame = _re(
  r'^\s*(?:biriktir\p{L}*|birikim\p{L}*|save|saving|ahorrar\p{L}*|'
  r'sparen|para|auf|für|toward|towards)(?!\p{L})',
);

/// Words that end a goal's name, or are none.
const _stop = {
  'a', 'an', 'the', 'my', 'our', 'his', 'her', 'their', 'this', 'that', //
  'next', 'by', 'until', 'till', 'before', 'in', 'within', 'and', 'or',
  'to', 'up', 'of', 'on', 'at', 'is', 'it', 'me', 'i', 'we', 'want', 'need',
  'save', 'saving', 'savings', 'goal', 'target', 'money', 'dollars', 'euros',
  'pounds', 'usd', 'eur', 'try', 'tl', 'lira', 'please', 'year', 'month',
  'week', 'ben', 'biz', 'de', 'da', 've', 'bu', 'şu', 'o', 'bir', 'için',
  'para', 'parası', 'hedef', 'hedefim', 'hedefi', 'birikim', 'tasarruf',
  'yıl', 'ay', 'hafta', 'sonra', 'kadar', 'önce', 'lütfen', 'istiyorum',
  'artık', 'şimdi', 'hemen', 'önümüzdeki', 'gelecek', 'bundan', 'yakında',
  'un', 'una', 'el', 'la', 'los', 'las', 'mi', 'mis', 'nuestro', 'nuestra',
  'antes', 'hasta', 'en', 'y', 'quiero', 'ahorrar', 'meta',
  'ein', 'eine', 'einen', 'der', 'die', 'das', 'den', 'mein', 'meine',
  'meinen', 'unser', 'unsere', 'für', 'auf', 'bis', 'und', 'ich', 'will',
  'möchte', 'sparen', 'euro', 'dolar', 'avro', 'bütçe', 'budget',
};

final _stopFolded = {for (final w in _stop) _fold(w)};

/// A stop word, or a saving word ("para biriktirmek": no name after "para").
bool _ends(String w) =>
    _stopFolded.contains(_fold(w)) ||
    _saving.values.any((re) => re.matchAsPrefix(w) != null);

/// The preposition before an English, Spanish or German name, and the
/// Turkish postposition after one.
final _nameAfter = _re(
  r'(?<!\p{L})(?:for|toward|towards|para|für|auf)(?!\p{L})',
);
final _nameBefore = _re(r'(?<!\p{L})için(?!\p{L})');

final _bareSave = _re(r'^sav(?:e|ing)$');
final _saveFollow = _re(
  r'^\s+(?:up|money|for|toward|towards|[$€£₺¥]|\d|(?:a|an|the|my|our)\s+'
  r'(?:little|bit|few)|some)',
);

/// Case and dotted/dotless i and the circumflex aside.
String _fold(String s) => withoutCircumflex(
  s,
).trim().toLowerCase().replaceAll('ı', 'i').replaceAll('i̇', 'i');

final _word = RegExp(r"[^\s.,;:!?()]+", unicode: true);
final _plainWord = RegExp(r'^[\p{L}\-]+$', unicode: true);

/// At most this many words make a name; a longer one is asked.
const _maxNameWords = 3;

/// A clause ends at a punctuation mark before a space or the end.
final _clauseEnd = RegExp(r'[.,;:!?](?=\s|$)|\n');

/// Joining words: a name beside another ("araba ve ev", "a car and a
/// house") is two things, asked.
const _joins = {
  'and',
  'or',
  've',
  'veya',
  'ya',
  'ile',
  'y',
  'o',
  'und',
  'oder',
};

bool _isJoin(String w) => _joins.contains(_fold(w));

/// The name span (in [text]) of the words after [from] in its clause, up to
/// a stop word, a number or the end; null when there is none, it runs too
/// long, or another name is joined to it.
(int, int)? _nameForward(String text, int from) {
  final rest = text.substring(from);
  final cut = _clauseEnd.firstMatch(rest)?.start ?? rest.length;
  final words = _word.allMatches(rest.substring(0, cut)).toList();
  var i = 0;
  // One article or possessive may stand first.
  if (words.isNotEmpty && _stopFolded.contains(_fold(words.first.group(0)!))) {
    i = 1;
  }
  final name = <RegExpMatch>[];
  for (; i < words.length; i++) {
    final w = words[i].group(0)!;
    if (!_plainWord.hasMatch(w) || _ends(w) || _isJoin(w)) break;
    name.add(words[i]);
  }
  if (name.isEmpty || name.length > _maxNameWords) return null;
  if (i < words.length - 1 &&
      _isJoin(words[i].group(0)!) &&
      _plainWord.hasMatch(words[i + 1].group(0)!)) {
    return null;
  }
  // A word glued by an apostrophe or a number ("daughter's", "trip2") ends
  // nothing: the name is asked.
  final end = from + name.last.end;
  if (end < text.length && RegExp(r"^['’\d]").hasMatch(text.substring(end))) {
    return null;
  }
  return (from + name.first.start, end);
}

/// The Turkish name: the words right before "için" in its clause, back to a
/// stop word, a number, an apostrophe form or the start; null when another
/// name or anything told before is joined to it ("araba ve ev için").
(int, int)? _nameBackward(String text, int to) {
  final head = text.substring(0, to);
  final ends = _clauseEnd.allMatches(head).toList();
  final from = ends.isEmpty ? 0 : ends.last.end;
  final words = _word.allMatches(head.substring(from)).toList();
  final name = <RegExpMatch>[];
  var i = words.length - 1;
  for (; i >= 0; i--) {
    final w = words[i].group(0)!;
    if (!_plainWord.hasMatch(w) || _ends(w) || _isJoin(w)) break;
    name.insert(0, words[i]);
  }
  if (name.isEmpty || name.length > _maxNameWords) return null;
  // An owner form before it ("Ali'nin düğünü"): the name is longer, asked.
  if (i >= 0 && RegExp("['’]").hasMatch(words[i].group(0)!)) return null;
  if (i >= 1 &&
      _isJoin(words[i].group(0)!) &&
      _plainWord.hasMatch(words[i - 1].group(0)!)) {
    return null;
  }
  return (from + name.first.start, from + name.last.end);
}

/// The whole sentence a part stands in: a refusal split off at a comma
/// ("ich habe aufgehört, 200 Euro für ein Auto zu sparen") still counts.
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

// ── Proposal ─────────────────────────────────────────────────────────────

class FinanceGoalProposal extends Proposal {
  const FinanceGoalProposal({
    required this.partIndex,
    required this.span,
    required this.fields,
  });

  @override
  String get kindId => financeGoalKind;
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

  Money? get target {
    final v = field('amount')?.value;
    return v is Money ? v : null;
  }

  @override
  FinanceGoalProposal withField(String key, Object? value) =>
      FinanceGoalProposal(
        partIndex: partIndex,
        span: span,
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
    'amount': target == null
        ? null
        : {'minor': target!.minor, 'currency': target!.currency},
  };
}

/// A saved finance goal as the goals screen reads it.
class FinanceGoalRecord {
  const FinanceGoalRecord({
    required this.id,
    required this.name,
    required this.target,
  });
  final String id;
  final String name;
  final Money target;
}

// ── Port, writer, total ──────────────────────────────────────────────────

/// The finance goals store of the finance family (L2-043, kind
/// `finance_goal`); never the life goals. The app binds it at start; null =
/// no family yet (the writer answers noGate).
abstract interface class FinanceGoalPort {
  /// The owner's active finance goals, read by the goals screen's function.
  Future<List<FinanceGoalRecord>> goals(String ownerRef);

  /// Writes [row] for [ownerRef] under [recordId]; called inside the gate's
  /// transaction only. [create]: a new row with nothing saved yet (current
  /// amount 0, monthly contribution 0, no target date: none is guessed);
  /// else only the target of that row, its saved amount, contribution, date
  /// and currency untouched.
  Future<void> put(
    String ownerRef,
    String recordId,
    FinanceGoalRecord row, {
    required bool create,
  });
}

abstract final class FinanceGoalPorts {
  static FinanceGoalPort? current;
}

/// A goal of the same name was saved between the check and the write.
class FinanceGoalExists implements Exception {
  const FinanceGoalExists();
}

/// Problems of a goal proposal; the validator and the writer both use it.
List<FieldProblem> financeGoalProblems(FinanceGoalProposal p) {
  final out = askedProblems(p, const ['name', 'amount']);
  final name = p.name;
  if (name != null &&
      (name.trim().length < 2 ||
          name.length > 60 ||
          _stopFolded.contains(_fold(name)))) {
    out.add(const FieldProblem('name', 'invalid'));
  }
  final t = p.target;
  if (t != null && t.minor <= 0) {
    out.add(const FieldProblem('amount', 'invalid'));
  }
  return out;
}

class FinanceGoalWriter implements KindWriter {
  FinanceGoalWriter([this._port, this._activeOwner = activeFinanceOwner]);
  final FinanceGoalPort? _port;
  final String Function() _activeOwner;
  FinanceGoalPort? get port => _port ?? FinanceGoalPorts.current;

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
      return storyRowChange<FinanceGoalRecord>(
        c,
        kind: financeGoalKind,
        editor: port is StoryRowEditor<FinanceGoalRecord>
            ? port as StoryRowEditor<FinanceGoalRecord>
            : null,
        activeOwner: _activeOwner,
      );
    }
    if (p is! FinanceGoalProposal || financeGoalProblems(p).isNotEmpty) {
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
      return storyRowChange<FinanceGoalRecord>(
        c,
        kind: financeGoalKind,
        editor: port is StoryRowEditor<FinanceGoalRecord>
            ? port as StoryRowEditor<FinanceGoalRecord>
            : null,
        activeOwner: _activeOwner,
        row: FinanceGoalRecord(
          id: c.recordId,
          name: p.name!,
          target: p.target!,
        ),
        taken: () async =>
            nameTakenBy(
              await port.goals(c.ownerRef),
              c.recordId,
              idOf: (r) => r.id,
              keyOf: (r) => _fold(r.name),
              key: name,
            ) ||
            nameTakenBy(
              await port.goals(c.ownerRef),
              c.recordId,
              idOf: (r) => r.id,
              keyOf: (r) => spelledKey(r.name),
              key: spelledKey(p.name!),
            ),
      );
    }
    final List<FinanceGoalRecord> saved;
    try {
      saved = await port.goals(c.ownerRef);
    } on Object catch (e) {
      return KindWriteResult(
        StoryWriteStatus.failed,
        recordId: c.recordId,
        error: e.runtimeType.toString(),
      );
    }
    final same = [
      for (final g in saved)
        if (_fold(g.name) == name) g,
    ];
    final update = c.op == WriteOp.update;
    final ownRetry = same.length == 1 && same.single.id == c.recordId;
    if (!update && same.isNotEmpty && !ownRetry) return _refused(c, 'exists');
    FinanceGoalRecord? old;
    if (update) {
      for (final g in same) {
        if (g.id == c.replaces && c.replaces == c.recordId) old = g;
      }
      if (old == null) return _refused(c, 'replaces');
      // The saved amount of a goal is in its currency: another currency
      // would sum two currencies in one goal.
      if (old.target.currency != p.target!.currency) {
        return _refused(c, 'currency');
      }
    }
    return gatedStoryWrite(
      c,
      kind: financeGoalKind,
      activeOwner: _activeOwner,
      apply: () async {
        // Again inside the transaction: a goal of the name saved since the
        // first read (two quick choices) stops this write whole.
        final now = await port.goals(c.ownerRef);
        if (!update &&
            now.any((g) => _fold(g.name) == name && g.id != c.recordId)) {
          throw const FinanceGoalExists();
        }
        // An update meets the goal as it is now, in its own currency.
        if (update &&
            !now.any(
              (g) =>
                  g.id == c.recordId && g.target.currency == p.target!.currency,
            )) {
          throw const FinanceGoalExists();
        }
        await port.put(
          c.ownerRef,
          c.recordId,
          FinanceGoalRecord(
            id: c.recordId,
            // An update keeps the saved spelling.
            name: old?.name ?? p.name!,
            target: p.target!,
          ),
          create: !update,
        );
      },
    );
  }

  /// A goal has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// The owner's goal targets by currency in minor units (never summed across
/// currencies) and their count.
class FinanceGoalTargetTotal implements KindTotal {
  FinanceGoalTargetTotal([this._port]);
  final FinanceGoalPort? _port;

  @override
  String get key => 'finance_goal.target';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? FinanceGoalPorts.current;
    if (port == null) return const {};
    final out = <String, num>{'goals': 0};
    for (final g in await port.goals(q.ownerRef)) {
      out['goals'] = out['goals']! + 1;
      out[g.target.currency] = (out[g.target.currency] ?? 0) + g.target.minor;
    }
    return out;
  }
}

/// "araba · 200000.00 TRY": the name stands first, before " · ".
String financeGoalSummary(FinanceGoalRecord g) {
  final digits = minorDigitsOf(g.target.currency);
  final whole = digits == 0
      ? '${g.target.minor}'
      : (g.target.minor / 100).toStringAsFixed(2);
  return '${g.name} · $whole ${g.target.currency}';
}

// ── Kind ─────────────────────────────────────────────────────────────────

class FinanceGoalKind
    implements StoryKind, KindSpelledTwins, KindDaylessTwins, KindLeads {
  FinanceGoalKind({
    FinanceGoalPort? port,
    String Function() activeOwner = activeFinanceOwner,
  }) : _port = port,
       writer = FinanceGoalWriter(port, activeOwner),
       totals = [FinanceGoalTargetTotal(port)];

  final FinanceGoalPort? _port;

  @override
  String get id => financeGoalKind;
  @override
  int get version => 1;
  @override
  KindRelease get release => KindRelease.off;

  /// A goal sentence is a plan; a short one the router may call a record.
  /// The saving word is required either way.
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.plan,
    MessageRoute.record,
  };
  @override
  Set<String> get replaces => const {};

  /// "save up 2000 EUR for a trip" names money no one paid, "save up for a
  /// coffee machine" no caffeine; a sentence of a payment stays an expense
  /// first.
  @override
  bool leads(Proposal own, Proposal other, StoryInput input) {
    if (!const {'expense', 'measure'}.contains(other.kindId)) return false;
    final text = input.text, end = RegExp(r'[.!?](?=\s|$)|\n');
    final from = own.span.start.clamp(0, text.length);
    final before = end.allMatches(text.substring(0, from));
    final after = end.firstMatch(text.substring(from));
    final sentence = text.substring(
      before.isEmpty ? 0 : before.last.end,
      after == null ? text.length : from + after.start,
    );
    // Capitals of Turkish: "ALDIM" is "aldım".
    return !_paid.hasMatch(sentence) &&
        !_paid.hasMatch(sentence.replaceAll('I', 'ı').replaceAll('İ', 'i'));
  }

  @override
  final KindWriter writer;
  @override
  final List<KindTotal> totals;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    RegExpMatch? word;
    var lang = part.language;
    for (final l in [part.language, ..._saving.keys]) {
      word = _saving[l]?.firstMatch(text);
      if (word != null) {
        lang = l;
        break;
      }
    }
    if (word == null || _negation.hasMatch(_sentenceOf(part, ctx))) {
      return const [];
    }
    // A bare "save" saves money: an amount, "up", "money" or the thing
    // follows ("save this note" is no goal).
    if (_bareSave.hasMatch(word.group(0)!) &&
        !_saveFollow.hasMatch(text.substring(word.end))) {
      return const [];
    }
    final base = part.start;
    SourceSpan? at(int s, int e) =>
        base < 0 ? null : SourceSpan(base + s, base + e);

    // Name: after for/para/für/auf, or before Turkish "için"; exactly one
    // name in the words, else asked. Placed parts walk the whole story, so
    // a split at "ve" / "and" does not hide a joined second name.
    final src = base < 0 ? text : ctx.input.text;
    final off = base < 0 ? 0 : base;
    final places = <(int, int)?>[
      for (final m in _nameAfter.allMatches(text))
        _nameForward(src, off + m.end),
      for (final m in _nameBefore.allMatches(text))
        _nameBackward(src, off + m.start),
    ];
    final named = places.whereType<(int, int)>().toSet();
    final nameAt = named.length == 1 && base >= 0
        ? SourceSpan(named.single.$1, named.single.$2)
        : null;
    // A bare English "save" needs a "for": "save $50 on groceries" is a cut
    // of spending, not a goal.
    if (places.isEmpty && _bareSave.hasMatch(word.group(0)!)) {
      return const [];
    }

    // Target: exactly one amount, no multiplier, no period.
    final money = findMoney(
      text,
      offset: base < 0 ? 0 : base,
      // The language of the saving word: a short Turkish sentence the router
      // calls English still reads "200.000" the Turkish way.
      language: lang,
      profileCurrency: ctx.input.profileCurrency,
      currencyChosen: ctx.input.currencyChosen,
      frame: _goalFrame,
    );
    MoneyWords? one;
    if (money.length == 1 &&
        base >= 0 &&
        !_period.hasMatch(text) &&
        !_pastSaving.hasMatch(text) &&
        !_gluedMultiplier.hasMatch(text)) {
      final m = money.single;
      final after = text.substring(m.span.end - base);
      if (!_multiplier.hasMatch(after)) one = m;
    }

    final spans = [
      at(word.start, word.end),
      nameAt,
      one?.span,
    ].whereType<SourceSpan>();
    final start = spans.isEmpty
        ? 0
        : spans.map((s) => s.start).reduce((a, b) => a < b ? a : b);
    final end = spans.isEmpty
        ? 0
        : spans.map((s) => s.end).reduce((a, b) => a > b ? a : b);
    return [
      FinanceGoalProposal(
        partIndex: part.index,
        span: base < 0 ? const SourceSpan(0, 0) : SourceSpan(start, end),
        fields: [
          wordsField('name', ctx.input, nameAt),
          moneyField('amount', one),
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
      ownCurrency: true,
      names: namesOf(p, const ['name']),
      missing: {if (c.values.isEmpty) 'amount': SourceField.amount},
      checkDay: false,
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) =>
      p is FinanceGoalProposal
      ? financeGoalProblems(p)
      : const [FieldProblem('kind', 'other')];

  /// The model path gives no goal: a target is read from the words only.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;

  // ── One goal per name ──────────────────────────────────────────────────

  /// Every active goal of the owner; the day does not matter.
  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? FinanceGoalPorts.current;
    if (port == null) return const [];
    return [
      for (final g in await port.goals(ownerRef))
        ExistingRecord(
          recordId: g.id,
          kindId: financeGoalKind,
          summary: financeGoalSummary(g),
          currency: g.target.currency,
        ),
    ];
  }

  @override
  bool spelled(Proposal p, ExistingRecord e) {
    final n = p is FinanceGoalProposal ? p.name : null;
    final i = e.summary.lastIndexOf(' · ');
    return n != null &&
        i > 0 &&
        spelledKey(e.summary.substring(0, i)) == spelledKey(n);
  }

  /// Same name (case aside) = the same goal.
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! FinanceGoalProposal || e.kindId != financeGoalKind) return false;
    final n = p.name;
    if (n == null) return false;
    final i = e.summary.lastIndexOf(' · ');
    return i > 0 && _fold(e.summary.substring(0, i)) == _fold(n);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) =>
      a is FinanceGoalProposal &&
      b is FinanceGoalProposal &&
      a.name != null &&
      b.name != null &&
      _fold(a.name!) == _fold(b.name!);
}
