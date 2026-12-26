/// L2-070 — a finance rule from chat ("Migros'u hep market kategorisine koy",
/// "always put Starbucks under coffee"): from now on a NEW movement whose note
/// holds the words gets the category. Kind of the story slice
/// (requests/L2-062.md sections 5 and 6), release off.
///
/// Promises:
/// - No rule without a preview: an item can be chosen only with a preview of
///   exactly its current words ([FinanceRulePreview]); a fix drops the
///   preview, the writer refuses a proposal without one.
/// - An unclear row goes to review: a sentence whose words or category are
///   not clear asks that field; an existing movement the rule meets but that
///   the person or another rule put elsewhere is listed for review and never
///   changed; the same words already ruled to another category is a conflict
///   the person settles first.
/// - A rule never changes a saved movement and never writes money.
library;

import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// Journal kind of a finance rule.
const financeRuleKind = 'finance_rule';

/// Owner stamp of a rule row (same key as the finance rules box).
const financeRuleOwnerKey = FinanceOwnerEnvelope.key;

// ── Words ────────────────────────────────────────────────────────────────

const _w = r"[\p{L}\d&.\-]+";
const _cw = r'[\p{L}\d&\-]+';

/// A second category word only before "category" or at the end.
const _cat =
    '(?<c>$_cw(?:\\s(?!category|kategorie)$_cw(?=\\s+(?:category|kategorie)|\\s*[.!]?\\s*\$))?)';

/// Group words that follow a shop's name and are not part of it.
const _groupWords =
    'purchases|payments|transactions|expenses|charges|rides|orders|bills';

/// The shop: one or two whole words (never begun inside a word or after an
/// apostrophe), the second never a group word.
const _shop =
    "(?<![\\p{L}\\d'’&.\\-])(?<p>$_w(?:\\s(?!(?:$_groupWords)(?!\\p{L}))$_w)?)";

RegExp _re(String s) => RegExp(s, caseSensitive: false, unicode: true);

final _triggers = <String, RegExp>{
  'tr': _re(
    r'(?<!\p{L})(?:hep|her zaman|bundan sonra|artık|daima|otomatik)(?!\p{L})',
  ),
  'en': _re(
    r'(?<!\p{L})(?:always|from now on|every time|automatically|going forward|in future)(?!\p{L})',
  ),
  'es': _re(
    r'(?<!\p{L})(?:siempre|a partir de ahora|de ahora en adelante|automáticamente)(?!\p{L})',
  ),
  'de': _re(r'(?<!\p{L})(?:immer|ab jetzt|künftig|automatisch)(?!\p{L})'),
};

/// Words naming all movements of a shop: "Migros harcamalarını".
final _trGroup = _re(
  r'(?<!\p{L})(?:harcamaları|ödemeleri|alışverişleri|işlemleri)(?:nı|ni)?(?!\p{L})',
);

/// "gitsin", "girsin": a wish for every movement, not one change.
final _trWish = _re(r'(?<!\p{L})(?:git|gir|düş|yazıl|kaydedil)s[ıi]n(?!\p{L})');

/// Verb stems a rule is asked with (with their soft forms).
const _trStem =
    '(?:koy|yaz|kaydet|kayded|ekle|işaretle|say|at|geçir|gir|git|gid|düş)';

/// The asking forms only, a closed list: bare, "-sın", "-(y)ın(ız)",
/// "-(y)alım", "-sana", "-ar mısın", "-(y)abilir misin". Any other form
/// (negative, past, a statement) proposes nothing.
const _trVerb =
    '\\s+$_trStem'
    '(?:s[ıiuü]n(?:l[ae]r)?|s[ae]n[ae]|y?[ıiuü]n(?:[ıiuü]z)?|y?[ae]l[ıi]m|'
    '[aeıiuü]?r\\s+m[ıiuü]s[ıiuü]n(?:[ıiuü]z)?|'
    'y?[ae]bilir\\s+misin(?:iz)?)?(?!\\p{L})';
const _trTrig =
    r'(?:(?:hep|her zaman|bundan sonra|artık|daima|otomatik(?: olarak)?)\s+)?';
final _rules = <String, List<RegExp>>{
  'tr': [
    _re(
      '(?:^|\\s)$_trTrig'
      "(?:(?<p>$_w)['’](?:y?[ıiuü]|n[ıiuü])|(?<p2>$_w(?:\\s$_w)?)\\s+(?:harcamaları|ödemeleri|alışverişleri|işlemleri)(?:nı|ni)?)"
      '\\s+$_trTrig(?<c>$_cw(?:\\s(?!kategori)$_cw)?)'
      "(?:\\s+kategorisine|\\s+olarak|['’]y?[ea])"
      '$_trVerb',
    ),
    // "harcamalarımı market kategorisine koy" names no shop: asked.
    _re(
      '(?:^|\\s)$_trTrig(?<p>harcamalarımı|hepsini|her şeyi|tümünü)'
      '\\s+$_trTrig(?<c>$_cw)'
      "(?:\\s+kategorisine|\\s+olarak|['’]y?[ea])"
      '$_trVerb',
    ),
  ],
  'en': [
    _re(
      r'(?:put|file|categori[sz]e|mark|tag|count|book|classify|log)\s+'
      r'(?:all\s+)?(?:of\s+)?(?:my\s+|the\s+)?'
      '$_shop(?:\\s+(?:$_groupWords))?'
      r'\s+(?:always\s+)?(?:as|under|in|into|to)\s+(?:the\s+|my\s+)?'
      '$_cat',
    ),
    _re(
      '$_shop(?:\\s+(?:$_groupWords))?'
      r'\s+(?:should\s+)?(?:always\s+)?go(?:es)?\s+(?:under|in|into|to)\s+'
      r'(?:the\s+|my\s+)?'
      '$_cat',
    ),
  ],
  'es': [
    _re(
      r'(?:pon|poner|clasifica|clasificar|marca|marcar|categoriza|categorizar|mete|meter)\s+'
      r'(?:siempre\s+)?(?:los\s+gastos\s+de\s+|las\s+compras\s+de\s+|los\s+pagos\s+de\s+)?'
      '$_shop'
      r'\s+(?:siempre\s+)?(?:como|en)\s+(?:la\s+categoría\s+)?'
      '$_cat',
    ),
  ],
  'de': [
    _re(
      r'(?:buche|verbuche|ordne|kategorisiere|markiere|trage)\s+'
      '$_shop'
      r'\s+(?:immer|ab jetzt|künftig|automatisch)\s+(?:als|unter|in)\s+'
      '$_cat',
    ),
    _re(
      '$_shop'
      r'\s+(?:immer|ab jetzt|künftig|automatisch)\s+(?:als|unter)\s+'
      '(?<c>$_cw)'
      r'\s+(?:buchen|einordnen|kategorisieren|eintragen|markieren)',
    ),
  ],
};

/// "never", "don't", a Turkish verb in the negative: no rule.
final _negation = _re(
  r"(?<!\p{L})(?:\p{L}+n['’]t|dont|do not|not|never|asla|hiçbir zaman|nunca|no|nie|niemals|kein)(?!\p{L})|"
  // Every negative form of a rule verb: "koyma", "koymayın", "koymuyorum",
  // "koymamalısın", "koyamazsın".
  '(?<!\\p{L})$_trStem(?:m[ae]|m[ıiuü]yor|y?[ae]m[ae]z?)\\p{L}*',
);

/// Words that name no shop: a rule on them would take everything.
const _general = {
  'harcama',
  'harcamalar',
  'harcamalarımı',
  'hepsi',
  'tümünü',
  'her',
  'şey',
  'bunu',
  'onu',
  'şunu',
  'everything',
  'all',
  'expenses',
  'purchases',
  'it',
  'them',
  'this',
  'that',
  'stuff',
  'todo',
  'gastos',
  'esto',
  'alles',
  'das',
  'es',
  'payments',
  'my',
  'the',
};

/// Leading words that are not part of the shop's name.
const _leading = {
  'my', 'the', 'all', 'tüm', 'bütün', 'los', 'las', 'die', 'der', 'lütfen', //
  'please', 'ok', 'okay', 'bitte', 'pls',
  // The tail of a trigger before the shop: "from now on Uber rides ...".
  'on', 'forward', 'now', 'future', 'time',
};

String? _group(RegExpMatch m, String name) =>
    m.groupNames.contains(name) ? m.namedGroup(name) : null;

/// Exactly the rules engine's comparison (plain lower case), so the preview
/// counts what the engine will match.
String _fold(String s) => s.toLowerCase();

// ── Proposal ─────────────────────────────────────────────────────────────

/// What a preview showed for exactly [pattern] and [category].
class FinanceRulePreview {
  const FinanceRulePreview({
    required this.pattern,
    required this.category,
    required this.matching,
    required this.alreadyThere,
    required this.reviewIds,
    this.conflictRuleId,
    this.sameRuleId,
  });

  final String pattern;
  final String category;

  /// The owner's saved movements whose note holds the words.
  final int matching;

  /// Of those, already in the category.
  final int alreadyThere;

  /// Of those, put elsewhere by the person or by another rule: listed for
  /// review, never changed by this rule.
  final List<String> reviewIds;

  /// An enabled rule of the owner on the same words to another category.
  final String? conflictRuleId;

  /// An enabled rule of the owner with the same words and category.
  final String? sameRuleId;

  Map<String, Object?> toJson() => {
    'matching': matching,
    'alreadyThere': alreadyThere,
    'review': reviewIds.length,
    'conflict': conflictRuleId != null,
    'exists': sameRuleId != null,
  };
}

class FinanceRuleProposal extends Proposal {
  const FinanceRuleProposal({
    required this.partIndex,
    required this.span,
    required this.fields,
    this.preview,
  });

  @override
  String get kindId => financeRuleKind;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  @override
  final List<SourcedField> fields;

  /// Null until [previewFinanceRule] ran for the current words.
  final FinanceRulePreview? preview;

  String? get pattern => _text(field('pattern')?.value);
  String? get category => _text(field('category')?.value);

  static String? _text(Object? v) => v is String ? v : null;

  /// The preview belongs to exactly the words shown now.
  bool get previewCurrent =>
      preview != null &&
      preview!.pattern == pattern &&
      preview!.category == category;

  FinanceRuleProposal withPreview(FinanceRulePreview p) => FinanceRuleProposal(
    partIndex: partIndex,
    span: span,
    fields: fields,
    preview: p,
  );

  /// A fix drops the preview: a changed rule is previewed again.
  @override
  FinanceRuleProposal withField(String key, Object? value) =>
      FinanceRuleProposal(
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
    'pattern': pattern,
    'category': category,
    'preview': preview?.toJson(),
  };
}

/// One saved movement as the preview sees it.
class RulePreviewRow {
  const RulePreviewRow(this.id, this.note, this.category);
  final String id;
  final String note;
  final String category;
}

/// The preview of [p] over the owner's saved movements [rows] and enabled
/// [rules]. Pure; the caller reads both for the owner of the story.
FinanceRuleProposal previewFinanceRule(
  FinanceRuleProposal p,
  List<RulePreviewRow> rows,
  List<FinanceRule> rules,
) {
  final pattern = p.pattern, category = p.category;
  if (pattern == null || category == null) return p;
  final pat = _fold(pattern), cat = _fold(category.trim());
  String? conflict, same;
  for (final r in rules) {
    // The engine feeds the note to merchant and description alike.
    if (!r.enabled ||
        r.field == FinanceRuleField.amount ||
        r.field == FinanceRuleField.account ||
        _fold(r.value.trim()) != pat) {
      continue;
    }
    if (_fold((r.targetCategory ?? '').trim()) == cat) {
      same ??= r.id;
    } else {
      conflict ??= r.id;
    }
  }
  var matching = 0, there = 0;
  final review = <String>[];
  for (final row in rows) {
    if (!_fold(row.note).contains(pat)) continue;
    matching++;
    final c = _fold(row.category.trim());
    if (c == cat) {
      there++;
    } else if (c.isNotEmpty && c != 'general') {
      review.add(row.id);
    }
  }
  return p.withPreview(
    FinanceRulePreview(
      pattern: pattern,
      category: category,
      matching: matching,
      alreadyThere: there,
      reviewIds: List.unmodifiable(review),
      conflictRuleId: conflict,
      sameRuleId: same,
    ),
  );
}

/// The owner's saved movements as the preview reads them. Bound at start
/// like the expense movement port; unbound, no preview is made, so the item
/// stays unchosable (asked is better than a preview that misses rows).
abstract interface class FinanceRulePreviewRows {
  Future<List<RulePreviewRow>> of(String ownerRef);
}

abstract final class FinanceRulePreviewSources {
  static FinanceRulePreviewRows? current;
}

/// The owner's own rules in [store], as the preview compares them.
Future<List<FinanceRule>> ownerRulesOf(
  FinanceRuleStore store,
  String ownerRef,
) async => [
  for (final r in await store.all())
    if (FinanceOwnerEnvelope.owns(r, ownerRef)) FinanceRule.fromMap(r),
];

// ── Store and writer ─────────────────────────────────────────────────────

/// Where rule rows live, by record id. The app's store is the finance rules
/// box, bound at start with its gate family (`bindFinanceRules`).
abstract interface class FinanceRuleStore {
  Future<Map<String, Object?>?> get(String id);
  Future<void> put(String id, Map<String, Object?> row);
  Future<void> remove(String id);
  Future<List<Map<String, Object?>>> all();
}

/// The store the app binds at start (the finance rules box); null = none
/// yet (the writer answers noGate).
abstract final class FinanceRuleStores {
  static FinanceRuleStore? current;
}

/// The store of [FinanceRuleStores] at the moment of each call: the kind
/// list is built before the start binds the box. Unbound, it reads nothing
/// and refuses to write.
class BoundFinanceRuleStore implements FinanceRuleStore {
  const BoundFinanceRuleStore();

  bool get bound => FinanceRuleStores.current != null;

  FinanceRuleStore get _store =>
      FinanceRuleStores.current ?? (throw StateError('no rule store'));

  /// Throws when unbound: an undo must never take "no store" for "no row".
  @override
  Future<Map<String, Object?>?> get(String id) async => _store.get(id);
  @override
  Future<void> put(String id, Map<String, Object?> row) async =>
      _store.put(id, row);
  @override
  Future<void> remove(String id) async => _store.remove(id);
  @override
  Future<List<Map<String, Object?>>> all() async =>
      await FinanceRuleStores.current?.all() ?? const [];
}

/// The gate family of [financeRuleKind] over [store].
class FinanceRuleFamily implements TxFamily {
  const FinanceRuleFamily(this.store);
  final FinanceRuleStore store;

  @override
  String get kind => financeRuleKind;

  /// The row with its owner under [kTxOwnerField], so the gate refuses a
  /// write or an undo over another owner's rule.
  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final row = await store.get(recordId);
    if (row == null) return null;
    final owner = row[financeRuleOwnerKey];
    return {...row, kTxOwnerField: owner is String ? owner : ''};
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) =>
      state == null
      ? store.remove(recordId)
      : store.put(recordId, {...state}..remove(kTxOwnerField));
}

/// The rule to change is not the owner's saved rule (any more).
class FinanceRuleGone implements Exception {
  const FinanceRuleGone();
}

class FinanceRuleWriter implements KindWriter {
  FinanceRuleWriter(this.store, {this.activeOwner = activeFinanceOwner});

  final FinanceRuleStore store;
  final String Function() activeOwner;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final store = this.store;
    if (store is BoundFinanceRuleStore && !store.bound) {
      return const KindWriteResult(StoryWriteStatus.noGate);
    }
    if (c.correction || c.op == WriteOp.delete) return _change(p, c);
    if (p is! FinanceRuleProposal || financeRuleProblems(p).isNotEmpty) {
      return KindWriteResult(StoryWriteStatus.rejected, recordId: c.recordId);
    }
    final rule = FinanceRule(
      id: c.recordId,
      name: '${p.pattern} → ${p.category}',
      field: FinanceRuleField.merchant,
      op: FinanceRuleOp.contains,
      value: p.pattern!,
      targetCategory: p.category,
      createdAt: c.occurredAt.toUtc().toIso8601String(),
    );
    return _keep(c, (writing) async {
      final row = {...rule.toMap(), financeRuleOwnerKey: c.ownerRef};
      writing(await store.get(c.recordId), row);
      return store.put(c.recordId, row);
    });
  }

  /// L2-080 — a correction or a deletion of the owner's saved rule, by its
  /// id. What the rules screen set (field, order, on or off, a name of its
  /// own) and the time it was made stay.
  Future<KindWriteResult> _change(Proposal p, KindWriteContext c) async {
    KindWriteResult refused(String why) => KindWriteResult(
      StoryWriteStatus.rejected,
      recordId: c.recordId,
      error: why,
    );
    final delete = c.op == WriteOp.delete;
    if (c.replaces == null || c.replaces != c.recordId) {
      return refused('replaces');
    }
    if (p is! FinanceRuleProposal ||
        (!delete &&
            (c.op != WriteOp.update || financeRuleProblems(p).isNotEmpty))) {
      return refused('invalid');
    }
    Future<void> apply(_Writing writing) async {
      final row = await store.get(c.recordId);
      if (row == null || row[financeRuleOwnerKey] != c.ownerRef) {
        throw const FinanceRuleGone();
      }
      // From here on the box changes: a write not kept is taken back to this
      // row. A rule deleted before is never put back.
      if (delete) {
        writing(row, null);
        return store.remove(c.recordId);
      }
      final old = FinanceRule.fromMap(row);
      final told = '${old.value} → ${old.targetCategory}';
      final next = {
        ...row,
        'value': p.pattern,
        'targetCategory': p.category,
        if (old.name == told) 'name': '${p.pattern} → ${p.category}',
      };
      writing(row, next);
      await store.put(c.recordId, next);
    }

    return _keep(c, apply);
  }

  /// ONE gated write of the box row [c] names.
  Future<KindWriteResult> _keep(
    KindWriteContext c,
    Future<void> Function(_Writing writing) change,
  ) async {
    // The box is no part of the database transaction: a write that is not
    // applied (the journal row failed after the put) takes its row back, so
    // no rule stands without the person's saved choice and its undo. The row
    // put back is the one read right before the box changed, and only over
    // what this write left there: the rules screen may have saved since.
    Map<String, Object?>? prior;
    Map<String, Object?>? written;
    var put = false;
    final r = await gatedStoryWrite(
      c,
      kind: financeRuleKind,
      activeOwner: activeOwner,
      apply: () async {
        await change((before, after) {
          prior = before;
          written = after;
          put = true;
        });
      },
    );
    if (put &&
        r.status != StoryWriteStatus.applied &&
        r.status != StoryWriteStatus.duplicate) {
      try {
        if (!_sameRow(await store.get(c.recordId), written)) return r;
        final was = prior;
        was == null
            ? await store.remove(c.recordId)
            : await store.put(c.recordId, was);
      } on Object {
        // Left as it is; the next start's recovery cannot see a box row.
      }
    }
    return r;
  }

  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// Said right before the box changes: the row as it stands and the row about
/// to be written (null: none).
typedef _Writing =
    void Function(Map<String, Object?>? before, Map<String, Object?>? after);

/// Rule rows hold plain values only.
bool _sameRow(Map<String, Object?>? a, Map<String, Object?>? b) {
  if (a == null || b == null) return a == null && b == null;
  return a.length == b.length &&
      a.entries.every((e) => b.containsKey(e.key) && b[e.key] == e.value);
}

/// Enabled rules of an owner, as the rules screen counts them.
class FinanceRuleCountTotal implements KindTotal {
  const FinanceRuleCountTotal(this.store);
  final FinanceRuleStore store;

  @override
  String get key => 'finance_rule.count';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    var n = 0;
    for (final r in await store.all()) {
      if (r[financeRuleOwnerKey] == q.ownerRef && r['enabled'] != false) n++;
    }
    return {'rules': n};
  }
}

/// Problems of a rule proposal; the validator and the writer both use it.
List<FieldProblem> financeRuleProblems(FinanceRuleProposal p) {
  final out = askedProblems(p, const ['pattern', 'category']);
  final pat = p.pattern;
  if (pat != null) {
    final f = _fold(pat);
    if (f.length < 2 ||
        RegExp(r'^[\d\s.,]+$').hasMatch(f) ||
        f.split(RegExp(r'\s+')).every(_general.contains)) {
      out.add(const FieldProblem('pattern', 'too_general'));
    }
  }
  final cat = p.category;
  if (cat != null && (cat.trim().isEmpty || cat.length > 60)) {
    out.add(const FieldProblem('category', 'invalid'));
  }
  if (!p.previewCurrent) {
    out.add(const FieldProblem('preview', 'missing'));
  } else if (p.preview!.conflictRuleId != null) {
    out.add(const FieldProblem('pattern', 'conflict'));
  } else if (p.preview!.sameRuleId != null) {
    out.add(const FieldProblem('pattern', 'exists'));
  }
  return out;
}

// ── Kind ─────────────────────────────────────────────────────────────────

class FinanceRuleKind implements StoryKind, KindPrepare, KindLeads {
  FinanceRuleKind({
    required this.store,
    FinanceRuleWriter? writer,
    this.boundRows,
  }) : writer = writer ?? FinanceRuleWriter(store),
       totals = [FinanceRuleCountTotal(store)];

  final FinanceRuleStore store;

  /// Given in tests; the app binds [FinanceRulePreviewSources] at start.
  final FinanceRulePreviewRows? boundRows;
  FinanceRulePreviewRows? get rows =>
      boundRows ?? FinanceRulePreviewSources.current;

  /// Previews exactly the shown words over [ownerRef]'s own movements and
  /// rules ([StoryCommit.prepare] calls it after propose and every fix).
  @override
  Future<Proposal> prepare(Proposal p, String ownerRef) async {
    final rows = this.rows;
    if (p is! FinanceRuleProposal || rows == null) return p;
    try {
      return previewFinanceRule(
        p,
        await rows.of(ownerRef),
        await ownerRulesOf(store, ownerRef),
      );
    } on Object {
      // A row that cannot be read leaves the item without a preview: asked,
      // never chosen on a partial look.
      return p;
    }
  }

  @override
  String get id => financeRuleKind;
  @override
  int get version => 1;
  @override
  KindRelease get release => KindRelease.off;
  @override
  Set<MessageRoute> get routes => const {MessageRoute.record};
  @override
  /// Replaces nothing: an expense read from the same part ("spent 40 at
  /// Tesco and always put Tesco under groceries") is never dropped; when the
  /// words overlap, both stand as alternatives of one item.
  Set<String> get replaces => const {};

  /// "always put coffee expenses in the food category" names no coffee drunk
  /// and no money paid.
  @override
  bool leads(Proposal own, Proposal other, StoryInput input) =>
      const {'expense', 'measure'}.contains(other.kindId);

  @override
  final KindWriter writer;
  @override
  final List<KindTotal> totals;

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    if (_negation.hasMatch(text)) return const [];
    // The router's language of a short part can be wrong: its own language
    // first, then the others; trigger and form are of one language.
    RegExpMatch? m;
    for (final lang in [part.language, ..._rules.keys]) {
      final forms = _rules[lang];
      if (forms == null) continue;
      final trigger =
          _triggers[lang]!.hasMatch(text) ||
          (lang == 'tr' && _trGroup.hasMatch(text) && _trWish.hasMatch(text));
      if (!trigger) continue;
      for (final re in forms) {
        m = re.firstMatch(text);
        if (m != null) break;
      }
      if (m != null) break;
    }
    if (m == null) return const [];
    final base = part.start;
    SourceSpan? spanOf(String? words, int from) {
      if (base < 0 || words == null) return null;
      final at = text.indexOf(words, from);
      return at < 0 ? null : SourceSpan(base + at, base + at + words.length);
    }

    var p = _group(m, 'p') ?? _group(m, 'p2')!;
    // At most two words: a polite or filler first word is cut off by its
    // own length, so the rest keeps its exact place in the words.
    final first = RegExp(r'^(\S+)\s+').firstMatch(p);
    if (first != null && _leading.contains(_fold(first.group(1)!))) {
      p = p.substring(first.end);
    }
    var c = m.namedGroup('c')!;
    final pSpan = spanOf(p, m.start);
    final cSpan = spanOf(c, pSpan?.end != null ? pSpan!.end - base : m.start);
    final words = _fold(p).split(RegExp(r'\s+'));
    final general = words.every(_general.contains) || _fold(p).length < 2;
    c = c.trim();
    return [
      FinanceRuleProposal(
        partIndex: part.index,
        span: base < 0
            ? const SourceSpan(0, 0)
            : SourceSpan(base + m.start, base + m.end),
        fields: [
          wordsField('pattern', ctx.input, general ? null : pSpan),
          wordsField('category', ctx.input, cSpan),
        ],
      ),
    ];
  }

  @override
  ModelRow toModelRow(Proposal p) => ModelRow(
    names: namesOf(p, const ['pattern', 'category']),
    checkDay: false,
  );

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) =>
      p is FinanceRuleProposal
      ? [
          ...financeRuleProblems(p),
          // No movements to look at: the preview cannot come, so the card
          // says why (the strip shows this one instead of 'missing').
          if (rows == null && !p.previewCurrent)
            const FieldProblem('preview', 'no_source'),
        ]
      : const [FieldProblem('kind', 'other')];

  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    if (row['kind'] != financeRuleKind) return null;
    final text = ctx.input.text;
    SourcedField f(String key) {
      final v = row[key];
      if (v is! String || v.trim().isEmpty) {
        return SourcedField(key: key, spec: const TextSpec());
      }
      final at =
          RegExp(
            RegExp.escape(v.trim()),
            caseSensitive: false,
            unicode: true,
          ).firstMatch(text)?.start ??
          -1;
      return SourcedField(
        key: key,
        spec: const TextSpec(),
        value: v.trim(),
        span: at < 0 ? null : SourceSpan(at, at + v.trim().length),
        checkFields: const {SourceField.type},
      );
    }

    final part = partIndex >= 0 && partIndex < ctx.parts.length
        ? ctx.parts[partIndex]
        : null;
    return FinanceRuleProposal(
      partIndex: partIndex,
      span: part?.span ?? const SourceSpan(0, 0),
      fields: [f('pattern'), f('category')],
    );
  }
}
