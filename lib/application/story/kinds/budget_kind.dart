/// L2-071 — a budget from chat ("market için aylık 5000 TL bütçe", "set a
/// grocery budget of $400 a month"): the monthly LIMIT of one category. Kind
/// of the story slice (requests/L2-062.md sections 5 and 6), release off.
///
/// Promises:
/// - One budget per period and category: a category that already has a
///   budget of the owner is shown as that budget (replace or keep), never a
///   second row; the writer refuses a second one.
/// - Real spending stays apart: a budget writes only its limit, never a
///   movement, and never takes the amount of a spend told beside it; two
///   amounts in its words leave the limit asked.
/// - Money is never guessed: amount, currency and period come from the words
///   (or the profile currency by name); the app keeps monthly budgets only,
///   so another period is shown but cannot be chosen.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/domain/finance/finance_category.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of a budget (the finance family's `finance_budget`).
const budgetKind = 'finance_budget';

/// The periods a budget sentence can name; the app keeps [budgetMonth] only.
const budgetMonth = 'month';
const budgetPeriods = ['day', 'week', budgetMonth, 'year'];

// ── Words ────────────────────────────────────────────────────────────────

RegExp _re(String s) => RegExp(s, caseSensitive: false, unicode: true);

final _budgetWord = _re(
  r'(?<!\p{L})(?:bütçe\p{L}*|budget\p{L}*|presupuesto\p{L}*)(?!\p{L})|'
  r'\p{L}+-budget(?!\p{L})',
);

final _negation = _re(
  r"(?<!\p{L})(?:\p{L}+n['’]t|dont|do not|not|never|no|nunca|kein\p{L}*|"
  r'nicht|asla|yok|istemiyorum|koyma\p{L}*|yapma\p{L}*|ayarlama\p{L}*|'
  r'belirleme\p{L}*|olmasın|sil\p{L}*|delete|remove|borra\p{L}*|lösch\p{L}*)(?!\p{L})',
);

/// Period words, by period.
final _periods = <String, RegExp>{
  'day': _re(
    r'(?<!\p{L})(?:günlük|günde|daily|a day|per day|each day|diario|al día|'
    r'por día|täglich|pro tag)(?!\p{L})',
  ),
  'week': _re(
    r'(?<!\p{L})(?:haftalık|haftada|weekly|a week|per week|each week|'
    r'semanal|a la semana|por semana|wöchentlich|pro woche)(?!\p{L})',
  ),
  budgetMonth: _re(
    r'(?<!\p{L})(?:aylık|ayda|her ay|monthly|a month|per month|each month|'
    r'every month|mensual|al mes|por mes|monatlich\p{L}*|pro monat|im monat)(?!\p{L})',
  ),
  'year': _re(
    r'(?<!\p{L})(?:yıllık|yılda|yearly|annual|a year|per year|anual|al año|'
    r'jährlich|pro jahr)(?!\p{L})',
  ),
};

/// A period word right after a plain amount keeps it money (a budget's
/// "400 a month").
final _periodFrame = _re(
  r'^\s*(?:TL\s+)?(?:a month|per month|a week|per week|a year|per year|'
  r'a day|per day|monthly|weekly|yearly|aylık|haftalık|yıllık|al mes|'
  r'por mes|al año|pro monat|im monat|pro woche|pro jahr|bütçe\p{L}*|'
  r'budget\p{L}*)(?!\p{L})',
);

const _c = r'(?<c>\p{L}[\p{L}&\-]*)';

/// Category forms, by language; the first that matches wins.
final _categoryForms = <String, List<RegExp>>{
  'tr': [
    _re('(?<!\\p{L})$_c\\s+bütçe(?:si|sini|m|mi|miz|mizi)(?!\\p{L})'),
    // "market için aylık 5000 TL bütçe": için right before the budget words.
    _re(
      '(?<!\\p{L})$_c\\s+(?:harcamaları\\s+)?için'
      '(?:\\s+(?:aylık|haftalık|yıllık|günlük|her ay))?'
      '(?:\\s+[\\d.,]+(?:\\s*(?:tl|try|₺|usd|eur|\\\$|€))?)?'
      '\\s+bütçe',
    ),
  ],
  'en': [
    _re(
      r'(?<!\p{L})budget(?:\s+(?:of\s+)?\S+(?:\s+(?:dollars?|euros?|pounds?))?)?'
      r'(?:\s+(?:a|per)\s+month)?'
      '\\s+for\\s+(?:the\\s+|my\\s+|our\\s+)?$_c',
    ),
    _re('(?<!\\p{L})$_c\\s+budget(?!\\p{L})'),
  ],
  'es': [
    _re(
      r'(?<!\p{L})presupuesto\p{L}*[^.!?]*?\s+para\s+(?:la\s+|el\s+|los\s+|las\s+)?'
      '$_c',
    ),
    _re(
      r'(?<!\p{L})presupuesto(?:\s+mensual)?\s+de\s+(?:la\s+|el\s+)?'
      '$_c',
    ),
  ],
  'de': [
    _re(
      r'(?<!\p{L})budget\p{L}*[^.!?]*?\s+für\s+(?:die\s+|den\s+|das\s+)?'
      '$_c',
    ),
    _re('(?<!\\p{L})$_c-budget(?!\\p{L})'),
  ],
};

/// Words that name no category.
const _notCategory = {
  'a', 'an', 'my', 'the', 'our', 'this', 'that', 'new', 'set', 'total', //
  'monthly', 'weekly', 'yearly', 'daily', 'annual', 'month', 'week', 'year',
  'aylık', 'haftalık', 'yıllık', 'günlük', 'bu', 'her', 'bir', 'benim',
  'genel', 'toplam', 'mensual', 'semanal', 'anual', 'gastos', 'mi', 'el',
  'la', 'de', 'monatlich', 'mein', 'meine', 'das', 'ein', 'eine', 'general',
  'monatliches', 'monatliche', 'monatlichen', 'monatlicher', 'mensuales',
  'everything', 'all', 'hepsi', 'her şey', 'tüm', 'is', 'of', 'for', 'per',
  'next', 'last', 'ay', 'hafta', 'yıl', 'gelecek', 'geçen', 'için', 'para',
  'für', 'make', 'create', 'put', 'add', 'koy', 'yap', 'ekle', 'oluştur',
};

/// [_notCategory] as compared ([_fold]).
final _notCategoryFolded = {for (final w in _notCategory) _fold(w)};

/// A spend, a remainder or a change of the limit: its amount is no limit ("I spent $300
/// of my grocery budget", "market bütçesini 500 TL artır").
final _spendOrChange = _re(
  r'(?<!\p{L})(?:spent|spend|spending|paid|exceeded|over|left|remaining|'
  r'remain\p{L}*|used|use|kaldı|kalan|kullan\p{L}*|gitti|qued\p{L}*|'
  r'rest\p{L}*|übrig|verbraucht|increase\p{L}*|'
  r'reduce\p{L}*|raise\p{L}*|lower\p{L}*|cut|add|by|harca\p{L}*|öde\p{L}*|'
  r'aş\p{L}*|artır\p{L}*|arttır\p{L}*|azalt\p{L}*|düşür\p{L}*|yükselt\p{L}*|'
  r'gasté|gastado|gastamos|gastaste|pagado|pagué|aument\p{L}*|reduc\p{L}*|'
  r'ausgegeben|bezahlt|erhöh\p{L}*|senk\p{L}*|überschritten|um)(?!\p{L})',
);

/// A word that may stand right before a one-word category: an article, a
/// period, a verb of setting. Any other word may be the first part of a
/// longer name ("eating out"): the category is then asked.
/// After a category at the end of its form ("budget for X"): only the end
/// of the words, a period, an amount or a joining word; another word may be
/// the rest of a longer name ("eating out").
bool _cleanAfter(String after) {
  final w = RegExp(r'^\s*(\p{L}+)', unicode: true).firstMatch(after);
  if (w == null) return true;
  final word = _fold(w.group(1)!);
  return _notCategoryFolded.contains(word) ||
      _afterCategory.contains(word) ||
      _periods.values.any((re) => re.matchAsPrefix(after.trimLeft()) != null);
}

/// Never a joining word: "food and drinks" is two categories, asked.
const _afterCategory = {
  'is',
  'of',
  'at',
  'to',
  'be',
  'olsun',
  'koy',
  'yap',
  'es',
  'sea',
  'ist',
  'sein',
  'tl',
  'try',
  'usd',
  'eur',
  'dollars',
  'euros',
  'lira',
  'please',
  'lütfen',
  'bitte',
  'por',
  'pro',
  'im',
  'al',
};

bool _cleanBefore(String before) {
  final w = RegExp(r'(\p{L}+)\s*$', unicode: true).firstMatch(before);
  return w == null || _notCategoryFolded.contains(_fold(w.group(1)!));
}

/// What tells two budget categories apart: the app's own words for "Other"
/// are one category, so no second budget counts the same spending.
String _same(String category) => _fold(financeCategoryKey(category));

/// Case and dotted/dotless i and the circumflex aside ("İÇKİ" = "içki", "ISPARTA" = "ısparta").
String _fold(String s) => withoutCircumflex(
  s,
).trim().toLowerCase().replaceAll('ı', 'i').replaceAll('i̇', 'i');

// ── Proposal ─────────────────────────────────────────────────────────────

class BudgetProposal extends Proposal {
  const BudgetProposal({
    required this.partIndex,
    required this.span,
    required this.fields,
  });

  @override
  String get kindId => budgetKind;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  @override
  final List<SourcedField> fields;

  String? get category {
    final v = field('category')?.value;
    return v is String ? v : null;
  }

  Money? get limit {
    final v = field('amount')?.value;
    return v is Money ? v : null;
  }

  String? get period {
    final v = field('period')?.value;
    return v is String ? v : null;
  }

  @override
  BudgetProposal withField(String key, Object? value) => BudgetProposal(
    partIndex: partIndex,
    span: span,
    fields: fixedFields(fields, key, value is String ? value.trim() : value),
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'category': category,
    'amount': limit == null
        ? null
        : {'minor': limit!.minor, 'currency': limit!.currency},
    'period': period,
  };
}

/// A saved budget as the budget screen reads it.
class BudgetRecord {
  const BudgetRecord({
    required this.id,
    required this.category,
    required this.limit,
  });
  final String id;
  final String category;
  final Money limit;
}

// ── Port, writer, total ──────────────────────────────────────────────────

/// The budget store of the finance family (L2-043, kind `finance_budget`).
/// The app binds it at start; null = no family yet (the writer answers
/// noGate).
abstract interface class FinanceBudgetPort {
  /// The owner's active budgets, read by the budget screen's own function.
  Future<List<BudgetRecord>> budgets(String ownerRef);

  /// Writes [row] for [ownerRef] under [recordId]; called inside the gate's
  /// transaction only. [create]: a new row; else the limit of that row.
  Future<void> put(
    String ownerRef,
    String recordId,
    BudgetRecord row, {
    required bool create,
  });
}

/// A budget of the category was saved between the check and the write.
class BudgetExists implements Exception {
  const BudgetExists();
}

abstract final class FinanceBudgetPorts {
  static FinanceBudgetPort? current;
}

/// Problems of a budget proposal; the validator and the writer both use it.
List<FieldProblem> budgetProblems(BudgetProposal p) {
  final out = askedProblems(p, const ['category', 'amount', 'period']);
  final cat = p.category;
  if (cat != null &&
      (cat.trim().length < 2 ||
          cat.length > 60 ||
          _notCategoryFolded.contains(_fold(cat)))) {
    out.add(const FieldProblem('category', 'invalid'));
  }
  final limit = p.limit;
  if (limit != null && limit.minor <= 0) {
    out.add(const FieldProblem('amount', 'invalid'));
  }
  final period = p.period;
  if (period != null && period != budgetMonth) {
    out.add(const FieldProblem('period', 'unsupported'));
  }
  return out;
}

class BudgetWriter implements KindWriter {
  BudgetWriter([this._port, this._activeOwner = activeFinanceOwner]);
  final FinanceBudgetPort? _port;
  final String Function() _activeOwner;
  FinanceBudgetPort? get port => _port ?? FinanceBudgetPorts.current;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = this.port;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (c.op == WriteOp.delete) {
      return storyRowChange<BudgetRecord>(
        c,
        kind: budgetKind,
        editor: port is StoryRowEditor<BudgetRecord>
            ? port as StoryRowEditor<BudgetRecord>
            : null,
        activeOwner: _activeOwner,
      );
    }
    if (p is! BudgetProposal || budgetProblems(p).isNotEmpty) {
      return KindWriteResult(StoryWriteStatus.rejected, recordId: c.recordId);
    }
    if (_activeOwner() != c.ownerRef) {
      return KindWriteResult(
        StoryWriteStatus.foreignOwner,
        recordId: c.recordId,
      );
    }
    final cat = _same(p.category!);
    if (c.correction) {
      return storyRowChange<BudgetRecord>(
        c,
        kind: budgetKind,
        editor: port is StoryRowEditor<BudgetRecord>
            ? port as StoryRowEditor<BudgetRecord>
            : null,
        activeOwner: _activeOwner,
        row: BudgetRecord(
          id: c.recordId,
          category: p.category!,
          limit: p.limit!,
        ),
        taken: () async =>
            nameTakenBy(
              await port.budgets(c.ownerRef),
              c.recordId,
              idOf: (r) => r.id,
              keyOf: (r) => _same(r.category),
              key: cat,
            ) ||
            nameTakenBy(
              await port.budgets(c.ownerRef),
              c.recordId,
              idOf: (r) => r.id,
              keyOf: (r) => spelledKey(financeCategoryKey(r.category)),
              key: spelledKey(financeCategoryKey(p.category!)),
            ),
      );
    }
    final List<BudgetRecord> saved;
    try {
      saved = await port.budgets(c.ownerRef);
    } on Object catch (e) {
      return KindWriteResult(
        StoryWriteStatus.failed,
        recordId: c.recordId,
        error: e.runtimeType.toString(),
      );
    }
    final same = [
      for (final b in saved)
        if (_same(b.category) == cat) b,
    ];
    final update = c.op == WriteOp.update;
    // One budget per period and category: a create meets none of the
    // category (a retry of this very write finds its own row); an update
    // changes exactly the budget of the category it replaces.
    final ownRetry = same.length == 1 && same.single.id == c.recordId;
    if (!update && same.isNotEmpty && !ownRetry) {
      return KindWriteResult(
        StoryWriteStatus.rejected,
        recordId: c.recordId,
        error: 'exists',
      );
    }
    if (update &&
        (c.replaces == null ||
            c.replaces != c.recordId ||
            !same.any((b) => b.id == c.replaces))) {
      return KindWriteResult(
        StoryWriteStatus.rejected,
        recordId: c.recordId,
        error: 'replaces',
      );
    }
    return gatedStoryWrite(
      c,
      kind: budgetKind,
      activeOwner: _activeOwner,
      apply: () async {
        // Again inside the transaction: a budget of the category saved since
        // the first read (two quick choices) stops this write whole.
        final now = await port.budgets(c.ownerRef);
        if (!update &&
            now.any((b) => _same(b.category) == cat && b.id != c.recordId)) {
          throw const BudgetExists();
        }
        await port.put(
          c.ownerRef,
          c.recordId,
          BudgetRecord(
            id: c.recordId,
            // An update keeps the saved spelling: the screen matches the
            // spending of a budget by its exact category.
            category: update
                ? same.firstWhere((b) => b.id == c.replaces).category
                : p.category!,
            limit: p.limit!,
          ),
          create: !update,
        );
      },
    );
  }

  /// A budget has no derived rows: spending is summed from the movements.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// The owner's monthly limits by currency in minor units (never summed
/// across currencies) and their count, from the budget screen's function.
class BudgetLimitTotal implements KindTotal {
  BudgetLimitTotal([this._port]);
  final FinanceBudgetPort? _port;

  @override
  String get key => 'budget.month';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? FinanceBudgetPorts.current;
    if (port == null) return const {};
    final out = <String, num>{'budgets': 0};
    for (final b in await port.budgets(q.ownerRef)) {
      out['budgets'] = out['budgets']! + 1;
      out[b.limit.currency] = (out[b.limit.currency] ?? 0) + b.limit.minor;
    }
    return out;
  }
}

// ── Kind ─────────────────────────────────────────────────────────────────

/// "market · 5000,00 TRY / month": the category stands first, before " · ".
String budgetSummary(BudgetRecord b) {
  final digits = minorDigitsOf(b.limit.currency);
  final whole = digits == 0
      ? '${b.limit.minor}'
      : (b.limit.minor / 100).toStringAsFixed(2);
  return '${b.category} · $whole ${b.limit.currency} / $budgetMonth';
}

class BudgetKind implements StoryKind, KindSpelledTwins, KindDaylessTwins {
  BudgetKind({
    FinanceBudgetPort? port,
    String Function() activeOwner = activeFinanceOwner,
  }) : _port = port,
       writer = BudgetWriter(port, activeOwner),
       totals = [BudgetLimitTotal(port)];

  final FinanceBudgetPort? _port;

  @override
  String get id => budgetKind;
  @override
  int get version => 1;
  @override
  KindRelease get release => KindRelease.off;

  /// The router calls a budget sentence a plan, and a short one whose
  /// language it misreads a record; the budget word is required either way.
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.plan,
    MessageRoute.record,
  };
  @override
  Set<String> get replaces => const {};
  @override
  final KindWriter writer;
  @override
  final List<KindTotal> totals;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    final word = _budgetWord.firstMatch(text);
    if (word == null || _negation.hasMatch(text)) return const [];
    final base = part.start;
    SourceSpan? at(int s, int e) =>
        base < 0 ? null : SourceSpan(base + s, base + e);

    // Category: the router's language first, then the others.
    RegExpMatch? cm;
    var unclear = false;
    for (final lang in [part.language, ..._categoryForms.keys]) {
      for (final re in _categoryForms[lang] ?? const <RegExp>[]) {
        for (final m in re.allMatches(text)) {
          final c = m.namedGroup('c')!;
          if (_notCategoryFolded.contains(_fold(c)) ||
              _budgetWord.hasMatch(c)) {
            continue;
          }
          cm = m;
          break;
        }
        // A word before a one-word category that may be part of its name
        // ("eating out budget"): the category is asked, never cut.
        if (cm != null) {
          final c = cm.namedGroup('c')!;
          final atStart = cm.group(0)!.startsWith(c);
          final at0 = atStart ? cm.start : cm.end - c.length;
          if (!_cleanBefore(text.substring(0, at0)) ||
              !atStart &&
                  !_cleanAfter(_restAfter(ctx, text, base, at0 + c.length))) {
            cm = null;
            unclear = true;
          }
        }
        if (cm != null || unclear) break;
      }
      if (cm != null || unclear) break;
    }
    SourceSpan? catSpan;
    if (cm != null) {
      // Every form has the category at its very start or its very end.
      final c = cm.namedGroup('c')!;
      final s = cm.group(0)!.startsWith(c) ? cm.start : cm.end - c.length;
      catSpan = at(s, s + c.length);
    }

    // Period: one named period, else asked.
    final found = <(String, RegExpMatch)>[
      for (final e in _periods.entries)
        for (final m in e.value.allMatches(text)) (e.key, m),
    ];
    final kinds = {for (final (k, _) in found) k};
    final period = kinds.length == 1 ? found.first : null;

    // Amount: exactly one amount in the words, else asked.
    final money = findMoney(
      text,
      offset: base < 0 ? 0 : base,
      language: part.language,
      profileCurrency: ctx.input.profileCurrency,
      currencyChosen: ctx.input.currencyChosen,
      frame: _periodFrame,
    );
    // A spend or a change told with the budget is no limit: asked.
    final one = money.length == 1 && base >= 0 && !_spendOrChange.hasMatch(text)
        ? money.single
        : null;

    final spans = [
      at(word.start, word.end),
      catSpan,
      one?.span,
      if (period != null) at(period.$2.start, period.$2.end),
    ].whereType<SourceSpan>();
    final start = spans.isEmpty
        ? 0
        : spans.map((s) => s.start).reduce((a, b) => a < b ? a : b);
    final end = spans.isEmpty
        ? 0
        : spans.map((s) => s.end).reduce((a, b) => a > b ? a : b);
    return [
      BudgetProposal(
        partIndex: part.index,
        span: base < 0 ? const SourceSpan(0, 0) : SourceSpan(start, end),
        fields: [
          wordsField('category', ctx.input, catSpan),
          moneyField('amount', one),
          SourcedField(
            key: 'period',
            spec: const ChoiceSpec(budgetPeriods),
            value: period?.$1,
            span: period == null ? null : at(period.$2.start, period.$2.end),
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
      names: namesOf(p, const ['category']),
      missing: {if (c.values.isEmpty) 'amount': SourceField.amount},
      checkDay: false,
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) =>
      p is BudgetProposal
      ? budgetProblems(p)
      : const [FieldProblem('kind', 'other')];

  /// The model path gives no budget: a limit is read from the words only.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;

  // ── One budget per category ────────────────────────────────────────────

  /// Every active budget of the owner: a budget is monthly, the day does not
  /// matter.
  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? FinanceBudgetPorts.current;
    if (port == null) return const [];
    return [
      for (final b in await port.budgets(ownerRef))
        ExistingRecord(
          recordId: b.id,
          kindId: budgetKind,
          summary: budgetSummary(b),
        ),
    ];
  }

  @override
  int spelling(Proposal p, ExistingRecord e) {
    final c = p is BudgetProposal ? p.category : null;
    final i = e.summary.indexOf(' · ');
    return c != null && i > 0
        ? spellingRank(
            financeCategoryKey(c),
            financeCategoryKey(e.summary.substring(0, i)),
          )
        : 1;
  }

  /// Same category (as written, case aside) = the same budget.
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! BudgetProposal || e.kindId != budgetKind) return false;
    final cat = p.category;
    if (cat == null) return false;
    final i = e.summary.indexOf(' · ');
    return i > 0 && _same(e.summary.substring(0, i)) == _same(cat);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) =>
      a is BudgetProposal &&
      b is BudgetProposal &&
      a.category != null &&
      b.category != null &&
      _same(a.category!) == _same(b.category!);
}

/// The words after [end] of the part: in the whole story when the part is
/// placed, so a router split at "and" / "y" does not hide the rest of a name.
String _restAfter(StoryContext ctx, String part, int base, int end) =>
    base < 0 ? part.substring(end) : ctx.input.text.substring(base + end);
