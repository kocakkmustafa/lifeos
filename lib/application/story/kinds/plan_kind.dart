/// L2-069 — the plan kind: "weekly plan for reading: finish one book" /
/// "okuma için haftalık plan: bir kitap bitir" becomes ONE proposal of a plan
/// of an EXISTING category or tracker: which one, how often and the plan's
/// words, each from the person's sentence. The category is found only in the
/// owner's own names (the dictionary); a name that is not there is asked,
/// never created. The same plan twice is refused.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// A plan the owner already has.
class KnownPlan {
  const KnownPlan({
    required this.id,
    required this.trackerId,
    required this.cadence,
    required this.title,
  });
  final String id;
  final String trackerId;

  /// 'daily' | 'weekly' | 'monthly' | 'yearly'.
  final String cadence;
  final String title;
}

/// The store side of the kind (tracker plans, L2-041).
abstract interface class PlanStoryPort {
  /// Categories and trackers of [ownerRef] (the dictionary); null when
  /// unreadable now.
  List<KnownTracker>? categories(String ownerRef);

  /// Plans of [ownerRef]; null when unreadable now.
  List<KnownPlan>? plans(String ownerRef);

  /// ONE journaled write of the new plan with [c.key] as idempotency key
  /// into the scope of [c.ownerRef]. Never creates a category.
  Future<WriteResult> writePlan(
    KindWriteContext c, {
    required String trackerId,
    required String cadence,
    required String title,
  });
}

/// L2-080 — what the store offers the history beside its port: the change and
/// the deletion of ONE saved plan, found by its own id
/// ([KindWriteContext.recordId]). A port without it takes neither.
abstract interface class PlanRowStory {
  /// How often and the words; its category and every other value stay.
  Future<WriteResult> amendPlan(
    KindWriteContext c, {
    required String cadence,
    required String title,
  });

  /// Removes the plan with its deletion mark, as the plans screen does.
  Future<WriteResult> removePlan(KindWriteContext c);
}

abstract final class PlanStoryPorts {
  static PlanStoryPort? current;
}

/// The plan's id: a UUID derived from the story's record id.
String planIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:tracker_plan:$storyRecordId');

const planCadences = ['daily', 'weekly', 'monthly', 'yearly'];

/// Words of a cadence, per language; each group names one cadence.
final _cadence = RegExp(
  r'(?<![\p{L}])(?:(?<daily>daily|every\s+day|each\s+day|günlük|her\s+gün)'
  r'|(?<weekly>weekly|every\s+week|each\s+week|haftal[ıI]k|her\s+hafta)'
  r'|(?<monthly>monthly|every\s+month|each\s+month|ayl[ıI]k|her\s+ay)'
  r'|(?<yearly>yearly|annual|every\s+year|each\s+year|y[ıI]ll[ıI]k|her\s+y[ıI]l))'
  r'(?![\p{L}])',
  caseSensitive: false,
  unicode: true,
);

/// The plan word itself (a noun, not "I plan to ...": the kind also needs a
/// colon with the plan's words or a name of the owner's dictionary).
final _planWord = RegExp(
  r'(?<![\p{L}])(?:plan|plans|planı|planını|planına|planım)(?![\p{L}])',
  caseSensitive: false,
  unicode: true,
);

/// Turkish case endings a category name may carry ("okumaya", "okuma
/// için", "meditasyonun"); other languages take the name as written.
const _trEndings =
    r"(?:'?(?:y?[aeıiuü]|n?[ıiuü]n|[dt][ae]n?|y?l[ae]|n[ae]|s[ıiuü]|"
    r's[ıiuü]n[ae]|s[ıiuü]n[ıiuü]n|l[ae]r[ıi]?))?';

/// One letter of a name as a pattern: the four Turkish I's are one; a
/// letter or digit stands as itself; any other sign by its code point (valid
/// in a unicode pattern, unlike some escapes).
String _letterClass(String ch) {
  if ('İIıi'.contains(ch)) return '[İIıi]\u0307?';
  if (RegExp(r'^[\p{L}\p{N}]$', unicode: true).hasMatch(ch)) return ch;
  return '\\u{${ch.runes.single.toRadixString(16)}}';
}

/// The name of [t] where it stands in a sentence, case and Turkish I free,
/// inner spaces as any run of spaces.
RegExp _nameIn(String title, {required bool turkish}) {
  final words = title.trim().split(RegExp(r'\s+'));
  final body = words
      .map((w) => w.runes.map(String.fromCharCode).map(_letterClass).join())
      .join(r'\s+');
  return RegExp(
    '(?<![\\p{L}])$body${turkish && title.trim().runes.length >= 3 ? _trEndings : "(?:'s)?"}(?![\\p{L}])',
    caseSensitive: false,
    unicode: true,
  );
}

/// The category of the owner named in [head]: a name inside a longer one
/// found there counts as the longer one; two separate names are not chosen
/// between ([twoWays]).
({KnownTracker? hit, int start, int end, bool twoWays}) _categoryIn(
  String head,
  List<KnownTracker> known, {
  required bool turkish,
}) {
  // Every place each name of the owner stands in [head].
  final found = <(KnownTracker, List<RegExpMatch>)>[];
  for (final k in known) {
    if (k.archived || k.title.trim().isEmpty) continue;
    final ms = _nameIn(k.title, turkish: turkish).allMatches(head).toList();
    if (ms.isNotEmpty) found.add((k, ms));
  }
  bool covered(RegExpMatch m, int self) => found.indexed.any(
    (e) =>
        e.$1 != self &&
        e.$2.$2.any(
          (g) =>
              g.start <= m.start &&
              g.end >= m.end &&
              (g.end - g.start) > (m.end - m.start),
        ),
  );
  // A name counts as a longer one only where EVERY place of it is inside
  // that one ("reading" in "reading list"); two separate names are not
  // chosen between.
  final all = [
    for (final (i, f) in found.indexed)
      if (!f.$2.every((m) => covered(m, i)))
        (f.$1, f.$2.first.start, f.$2.first.end),
  ];
  // Of two names at one place, the one spelled as the words are.
  int rank((KnownTracker, int, int) f, int start) {
    final title = f.$1.title.trim(), end = start + title.length;
    return end > head.length
        ? 2
        : spellingRank(head.substring(start, end), title);
  }

  final outer = [
    for (final f in all)
      if (!all.any((o) => o.$2 == f.$2 && rank(o, o.$2) < rank(f, f.$2))) f,
  ];
  final names = {for (final f in outer) spelledKey(f.$1.title)};
  if (outer.isEmpty) return (hit: null, start: -1, end: -1, twoWays: false);
  final best = outer.first;
  final twoWays = names.length > 1;
  return (hit: best.$1, start: best.$2, end: best.$3, twoWays: twoWays);
}

class PlanProposal extends Proposal {
  const PlanProposal({
    required this.partIndex,
    required this.span,
    required this.category,
    required this.cadence,
    required this.title,
    this.savedId,
  });

  /// The saved plan the values were read from (the history); null for a new
  /// one.
  final String? savedId;

  @override
  String get kindId => PlanKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// The name of an existing category as the owner has it.
  final SourcedField category;

  /// One of [planCadences].
  final SourcedField cadence;
  final SourcedField title;

  String? get categoryValue => category.value as String?;
  String? get cadenceValue => cadence.value as String?;
  String? get titleValue => title.value as String?;

  @override
  List<SourcedField> get fields => [category, cadence, title];

  @override
  Proposal withField(String key, Object? value) {
    SourcedField fix(SourcedField f) => SourcedField(
      key: f.key,
      spec: f.spec,
      value: value,
      conversion: SourceConversion.confirmed,
    );
    return switch (key) {
      'category' => _copy(category: fix(category)),
      'cadence' => _copy(cadence: fix(cadence)),
      'title' => _copy(title: fix(title)),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  PlanProposal _copy({
    SourcedField? category,
    SourcedField? cadence,
    SourcedField? title,
  }) => PlanProposal(
    partIndex: partIndex,
    span: span,
    category: category ?? this.category,
    cadence: cadence ?? this.cadence,
    title: title ?? this.title,
    savedId: savedId,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'category': categoryValue,
    'cadence': cadenceValue,
    'title': titleValue,
  };
}

List<KnownTracker>? _categories(PlanStoryPort? port, String ownerRef) {
  try {
    return port?.categories(ownerRef);
  } on Object {
    return null;
  }
}

List<KnownPlan>? _plans(PlanStoryPort? port, String ownerRef) {
  try {
    return port?.plans(ownerRef);
  } on Object {
    return null;
  }
}

/// The one active record of [known] with the name [name]; null when none
/// or more than one.
KnownTracker? categoryNamed(List<KnownTracker> known, String name) {
  final hits = namedBy(
    known.where((k) => !k.archived),
    name,
    nameOf: (k) => k.title,
    key: trackerNameKey,
  );
  return hits.length == 1 ? hits.single : null;
}

/// Same plan: same category, same cadence, same words.
bool samePlan(KnownPlan p, String trackerId, String cadence, String title) =>
    p.trackerId == trackerId &&
    p.cadence == cadence &&
    trackerNameKey(p.title) == trackerNameKey(title);

class PlanWriter implements KindWriter {
  PlanWriter([this._port]);
  final PlanStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? PlanStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! PlanProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final name = p.categoryValue?.trim();
    final cadence = p.cadenceValue;
    final title = p.titleValue?.trim();
    if (changesStoryRow(c)) return _change(port, cadence, title, c);
    if (name == null ||
        name.isEmpty ||
        cadence == null ||
        !planCadences.contains(cadence) ||
        title == null ||
        title.isEmpty) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final known = _categories(port, c.ownerRef);
    final plans = _plans(port, c.ownerRef);
    if (known == null || plans == null) {
      return const KindWriteResult(
        StoryWriteStatus.failed,
        error: 'unread',
        keySpent: false,
      );
    }
    // Never creates a category: the one named must exist now.
    final cat = categoryNamed(known, name);
    if (cat == null) {
      return const KindWriteResult(
        StoryWriteStatus.rejected,
        error: 'noCategory',
      );
    }
    final own = planIdOf(c.recordId);
    if (plans.any((q) => q.id != own && samePlan(q, cat.id, cadence, title))) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'exists');
    }
    final r = await port.writePlan(
      c,
      trackerId: cat.id,
      cadence: cadence,
      title: title,
    );
    if (r.status == WriteStatus.rejected && r.error == 'noGate') {
      return const KindWriteResult(StoryWriteStatus.noGate);
    }
    if (r.status == WriteStatus.failed && r.journalId == null) {
      return KindWriteResult(
        StoryWriteStatus.failed,
        error: r.error,
        keySpent: false,
      );
    }
    return storyResultOf(r, own);
  }

  /// A correction or a deletion of the saved plan.
  Future<KindWriteResult> _change(
    PlanStoryPort port,
    String? cadence,
    String? title,
    KindWriteContext c,
  ) async {
    final rows = port is PlanRowStory ? port as PlanRowStory : null;
    final why = rows == null ? 'op' : storyRowRefusal(c);
    if (why != null) {
      return KindWriteResult(StoryWriteStatus.rejected, error: why);
    }
    if (c.op == WriteOp.delete) {
      return storyRowResultOf(await rows!.removePlan(c), c.recordId);
    }
    if (!planCadences.contains(cadence) || title == null || title.isEmpty) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    return storyRowResultOf(
      await rows!.amendPlan(c, cadence: cadence!, title: title),
      c.recordId,
    );
  }

  /// A plan has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// Plans of the owner.
class PlanCountTotal implements KindTotal {
  PlanCountTotal([this._port]);
  final PlanStoryPort? _port;

  @override
  String get key => 'plans.all';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final plans = _plans(_port ?? PlanStoryPorts.current, q.ownerRef);
    if (plans == null) return const {};
    return {'count': plans.length};
  }
}

class PlanKind implements StoryKind {
  PlanKind({PlanStoryPort? port, this.release = KindRelease.off})
    : _port = port;

  static const kindId = 'tracker_plan';
  final PlanStoryPort? _port;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;

  /// "add a daily plan to ..." routes as plan, "weekly plan for ..." as
  /// record: the kind reads both.
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.record,
    MessageRoute.plan,
  };
  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = PlanWriter(_port);

  @override
  late final List<KindTotal> totals = [PlanCountTotal(_port)];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    // The colon before the plan's words; one between digits is a time.
    final colon = RegExp(r'(?<!\d):|:(?!\d)').firstMatch(text)?.start ?? -1;
    final head = colon < 0 ? text : text.substring(0, colon);
    final word = _planWord.firstMatch(head);
    if (word == null) return const [];
    final known = _categories(
      _port ?? PlanStoryPorts.current,
      ctx.input.ownerRef,
    );
    final found = known == null
        ? null
        : _categoryIn(
            head,
            known,
            turkish: part.language == 'tr' || ctx.input.appLanguage == 'tr',
          );
    final hit = found?.twoWays == true ? null : found?.hit;
    // "I plan to run" is no plan record: a plan needs its words after a
    // colon or a category of the owner's.
    if (colon < 0 && hit == null) return const [];

    final placed = part.start >= 0;
    final base = placed ? part.start : 0;
    SourceSpan? span(int s, int e) =>
        placed ? SourceSpan(base + s, base + e) : null;

    // A cadence word inside the category's own name ("Günlük", "daily
    // walk") is the name, not a cadence.
    final cads = [
      for (final m in _cadence.allMatches(head))
        if (hit == null || m.end <= found!.start || m.start >= found.end) m,
    ];
    final names = {
      for (final m in cads)
        for (final c in planCadences)
          if (m.namedGroup(c) != null) c,
    };
    final cad = names.length == 1 ? cads.first : null;

    var words = colon < 0 ? '' : text.substring(colon + 1);
    final lead = words.length - words.trimLeft().length;
    words = words.trim().replaceAll(RegExp(r'[\s.;!]+$'), '');
    final wordsAt = colon + 1 + lead;

    var end = colon < 0 ? word.end : wordsAt + words.length;
    if (colon < 0 && found != null && found.end > end) end = found.end;
    var start = word.start;
    if (hit != null && found!.start < start) start = found.start;
    if (cad != null && cad.start < start) start = cad.start;

    return [
      PlanProposal(
        partIndex: part.index,
        span: placed
            ? SourceSpan(base + start, base + end)
            : const SourceSpan(0, 0),
        category: SourcedField(
          key: 'category',
          spec: const TextSpec(maxLength: 60),
          value: placed && hit != null ? hit.title.trim() : null,
          span: hit == null ? null : span(found!.start, found.end),
        ),
        cadence: SourcedField(
          key: 'cadence',
          spec: const ChoiceSpec(planCadences),
          value: placed && cad != null ? names.single : null,
          span: cad == null ? null : span(cad.start, cad.end),
        ),
        title: SourcedField(
          key: 'title',
          spec: const TextSpec(maxLength: 120),
          value: placed && words.isNotEmpty ? words : null,
          span: words.isEmpty ? null : span(wordsAt, wordsAt + words.length),
        ),
      ),
    ];
  }

  /// A plan carries no number of its own: nothing for the model check.
  @override
  ModelRow toModelRow(Proposal p) => const ModelRow(values: [], missing: {});

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final q = p as PlanProposal;
    final port = _port ?? PlanStoryPorts.current;
    final known = _categories(port, ctx.input.ownerRef);
    final plans = _plans(port, ctx.input.ownerRef);
    final name = q.categoryValue?.trim();
    final cadence = q.cadenceValue;
    final title = q.titleValue?.trim();
    final cat = name == null || known == null
        ? null
        : categoryNamed(known, name);
    // A saved plan keeps its category, whatever became of it, and is no
    // other plan than itself; a twin is refused by the writer.
    final saved = q.savedId != null;
    return [
      if (!saved && (name == null || name.isEmpty))
        const FieldProblem('category', 'asked'),
      if (known == null || plans == null)
        const FieldProblem('category', 'unchecked'),
      if (!saved &&
          name != null &&
          name.isNotEmpty &&
          known != null &&
          cat == null)
        const FieldProblem('category', 'notFound'),
      if (cadence == null) const FieldProblem('cadence', 'asked'),
      if (cadence != null && !planCadences.contains(cadence))
        const FieldProblem('cadence', 'unknown'),
      if (title == null || title.isEmpty) const FieldProblem('title', 'asked'),
      if (title != null && title.length > 120)
        const FieldProblem('title', 'tooLong'),
      if (!saved &&
          cat != null &&
          cadence != null &&
          title != null &&
          plans != null &&
          plans.any((x) => samePlan(x, cat.id, cadence, title)))
        const FieldProblem('title', 'exists'),
    ];
  }

  /// The AI path has no plan rows yet: nothing is taken from a model.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;
}
