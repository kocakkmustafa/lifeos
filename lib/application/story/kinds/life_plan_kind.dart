/// L2-084 — a project, a vision or an education plan from one chat sentence
/// ("new project: kitchen renovation", "vizyonum: deniz kenarında yaşamak 10
/// yıl içinde", "eğitim planı: İspanyolca öğren") and progress under one of
/// the owner's plans ("kitchen renovation 40% done", "İspanyolca %25
/// tamamlandı"). Kinds of the story slice (requests/L2-062.md section 5),
/// release off.
///
/// Promises:
/// - A plan is a life goal, never a finance goal: a sentence with an amount
///   of money or a saving word gives nothing here (it stays with the finance
///   goal of L2-072), and the writes touch only the long-term goals and their
///   progress rows.
/// - Progress goes only under a plan the owner has now, found by its name in
///   the sentence; none or two names leave the plan asked, never guessed.
/// - The same plan twice is refused; a vision needs its horizon, asked when
///   the sentence has none.
library;

import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart'
    show changesStoryRow, storyRowRefusal, trackerNameKey;
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart'
    show lifePlanIdOf, lifePlanProgressIdOf, lifePlanTypes;
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

export 'package:lifeos/data/repositories/write/life_plan_story_writes.dart'
    show lifePlanTypes;

/// Horizons a plan may carry (the goal row's `horizon`).
const lifePlanHorizons = ['1Y', '3Y', '5Y', '10Y'];

/// A plan the owner has.
class KnownLifePlan {
  const KnownLifePlan({
    required this.id,
    required this.type,
    required this.title,
    this.horizon = '',
  });
  final String id;
  final String type;
  final String title;

  /// One of [lifePlanHorizons]; empty = none said.
  final String horizon;
}

/// A progress step under a standing plan of the owner.
class KnownLifePlanStep {
  const KnownLifePlanStep({
    required this.id,
    required this.plan,
    required this.percent,
    required this.day,
  });
  final String id;

  /// The name of its plan.
  final String plan;
  final double percent;
  final String day;
}

/// L2-080 — what the store offers the history beside its port: the change and
/// the deletion of ONE standing plan or progress step, found by its own id
/// ([KindWriteContext.recordId]). A port without it takes neither.
abstract interface class LifePlanRowStory {
  /// The owner's step [id]; null when it or its plan is gone.
  Future<KnownLifePlanStep?> progressStep(String ownerRef, String id);

  Future<WriteResult> amendPlan(
    KindWriteContext c, {
    required String type,
    required String title,
    required String horizon,
  });

  /// Marks the plan deleted; its progress steps stay as they are.
  Future<WriteResult> removePlan(KindWriteContext c);

  /// The step stays under its plan.
  Future<WriteResult> amendProgress(
    KindWriteContext c, {
    required double percent,
    required String day,
  });

  /// Marks the step deleted; its plan stays.
  Future<WriteResult> removeProgress(KindWriteContext c);
}

/// A correction ([amend]) or a deletion ([remove]) of the row [c] names.
Future<KindWriteResult> _changeRow(
  LifePlanStoryPort port,
  KindWriteContext c, {
  required bool valid,
  required Future<WriteResult> Function(LifePlanRowStory rows) amend,
  required Future<WriteResult> Function(LifePlanRowStory rows) remove,
}) async {
  final rows = port is LifePlanRowStory ? port as LifePlanRowStory : null;
  final delete = c.op == WriteOp.delete;
  final why = rows == null
      ? 'op'
      : storyRowRefusal(c) ?? (delete || valid ? null : 'asked');
  if (why != null) {
    return KindWriteResult(StoryWriteStatus.rejected, error: why);
  }
  return _answer(await (delete ? remove : amend)(rows!), c.recordId);
}

/// The store side of both kinds (long-term goals of the main database).
abstract interface class LifePlanStoryPort {
  /// The plans of [ownerRef] (not deleted); empty for an owner who is not
  /// the active one.
  Future<List<KnownLifePlan>> plans(String ownerRef);

  /// ONE journaled write of a new plan into the scope of [c.ownerRef].
  /// Rejected with 'owner' when the active scope differs.
  Future<WriteResult> writePlan(
    KindWriteContext c, {
    required String type,
    required String title,
    required String horizon,
  });

  /// ONE journaled write of a progress step under the owner's active plan
  /// named [plan] on [day]. Rejected with 'noPlan' or 'twoPlans' when the
  /// name gives not exactly one plan of the owner now.
  Future<WriteResult> writeProgress(
    KindWriteContext c, {
    required String plan,
    required double percent,
    required String day,
  });

  /// Progress rows of [ownerRef]'s plans ({'count': n}); empty for another
  /// owner.
  Future<Map<String, num>> progressCount(String ownerRef);
}

/// The port the app binds at start (`life_plan_binding.dart`).
abstract final class LifePlanStoryPorts {
  static LifePlanStoryPort? current;
}

/// Name key of a plan: case, spaces and the Turkish I free.
String lifePlanNameKey(String s) => trackerNameKey(s);

RegExp _re(String s) => RegExp(s, caseSensitive: false, unicode: true);

/// Money talk belongs to the finance goal (L2-072): a saving word, or an
/// amount with its currency (written, or the profile's in a money frame).
final _saving = _re(
  r'(?<!\p{L})(?:save|saving|savings|budget|biriktir\p{L}*|birikim\p{L}*|'
  r'tasarruf\p{L}*|bütçe\p{L}*)(?!\p{L})',
);

bool _aboutMoney(StoryPart part, StoryContext ctx) {
  final text = _sentenceOf(part, ctx.input.text);
  return _saving.hasMatch(text) ||
      findMoney(
        text,
        offset: 0,
        language: part.language,
        profileCurrency: ctx.input.profileCurrency,
        currencyChosen: ctx.input.currencyChosen,
      ).any((m) => m.marked || m.currency != null);
}

/// The whole sentence of [part] in the story ("car fund 40% done, saved
/// 2000 TL" is one sentence even when the router splits it).
String _sentenceOf(StoryPart part, String all) {
  if (part.start < 0) return part.text;
  final end = part.start + part.text.length;
  final before = RegExp(
    r'[.!?\n](?=\s|$)',
  ).allMatches(all.substring(0, part.start));
  final from = before.isEmpty ? 0 : before.last.end;
  final after = RegExp(r'[.!?\n](?=\s|$)').firstMatch(all.substring(end));
  return all.substring(from, after == null ? all.length : end + after.start);
}

/// The head of a plan sentence: an optional lead word, the type and an
/// optional possessive; nothing else.
final _head = _re(
  r'^\s*(?:(?:new|my|a\s+new|start\s+a\s+new|yeni)\s+)?'
  r'(?:(?<project>project|projem|proje)'
  r'|(?<vision>vision|vizyonum|vizyon)'
  r'|(?<education>(?:education|learning)\s+plan|'
  r'(?:eğitim|öğrenme)\s+plan[ıi]m?))\s*$',
);

/// "in 10 years", "10-year", "10 yıl içinde", "10 yıllık".
final _horizon = _re(
  r'(?<![\p{L}\d])(?:in\s+)?(?<n>10|5|3|1)[\s-]*(?:years?|y[ıi]l'
  r'(?:\s+içinde|da|lık|l[ıi]k)?)(?![\p{L}])',
);

/// "40%", "%40", "40 %"; a decimal with one place.
final _percent = _re(
  r'(?:%\s?(?<a>\d{1,3}(?:[.,]\d)?)(?![\d]|[.,]\d)|(?<![\d.,])(?<b>\d{1,3}(?:[.,]\d)?)\s?%)',
);

/// A word that says the number is progress.
final _progressWord = _re(
  r'(?<!\p{L})(?:progress|done|complete|completed|finished|ilerleme\p{L}*|'
  r'tamamland[ıi]|tamam|bitti)(?!\p{L})',
);

/// The name of [title] where it stands in [text] (case and Turkish I free,
/// a Turkish ending allowed): its span or null.
(int, int)? _nameAt(String title, String text, {required bool turkish}) {
  final words = title.trim().split(RegExp(r'\s+'));
  if (words.isEmpty || words.first.isEmpty) return null;
  final body = words
      .map(
        (w) => w.runes
            .map(String.fromCharCode)
            .map(
              (ch) => 'İIıi'.contains(ch)
                  ? '[İIıi]̇?'
                  : RegExp(r'^[\p{L}\p{N}]$', unicode: true).hasMatch(ch)
                  ? ch
                  : '\\u{${ch.runes.single.toRadixString(16)}}',
            )
            .join(),
      )
      .join(r'\s+');
  final m = _re(
    "(?<![\\p{L}\\p{N}])$body"
    "${turkish && title.trim().runes.length >= 3 ? _trEndings : ''}"
    "(?![\\p{L}\\p{N}])",
  ).firstMatch(text);
  return m == null ? null : (m.start, m.end);
}

/// Turkish case endings a plan name may carry ("İspanyolcanın", "tezde");
/// other languages take the name as written.
const _trEndings =
    r"(?:['’]?(?:y?[aeıiuü]|n?[ıiuü]n|[dt][ae]n?|y?l[ae]|n[ae]|s[ıiuü]|"
    r's[ıiuü]n[ae]|s[ıiuü]n[ıiuü]n|l[ae]r[ıi]?|n[ıi]n))?';

// ── Plan ─────────────────────────────────────────────────────────────────

class LifePlanProposal extends Proposal {
  const LifePlanProposal({
    required this.partIndex,
    required this.span,
    required this.type,
    required this.title,
    required this.horizon,
  });

  @override
  String get kindId => LifePlanKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// One of [lifePlanTypes].
  final SourcedField type;
  final SourcedField title;

  /// One of [lifePlanHorizons]; null = none said.
  final SourcedField horizon;

  String? get typeValue => type.value as String?;
  String? get titleValue => (title.value as String?)?.trim();
  String? get horizonValue => horizon.value as String?;

  @override
  List<SourcedField> get fields => [type, title, horizon];

  @override
  Proposal withField(String key, Object? value) {
    SourcedField fix(SourcedField f) => SourcedField(
      key: f.key,
      spec: f.spec,
      value: value,
      conversion: SourceConversion.confirmed,
    );
    if (!const ['type', 'title', 'horizon'].contains(key)) {
      throw ArgumentError.value(key, 'key');
    }
    return LifePlanProposal(
      partIndex: partIndex,
      span: span,
      type: key == 'type' ? fix(type) : type,
      title: key == 'title' ? fix(title) : title,
      horizon: key == 'horizon' ? fix(horizon) : horizon,
    );
  }

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'type': typeValue,
    'title': titleValue,
    'horizon': horizonValue,
  };
}

class LifePlanWriter implements KindWriter {
  LifePlanWriter([this._port]);
  final LifePlanStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? LifePlanStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! LifePlanProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    if (changesStoryRow(c)) {
      return _changeRow(
        port,
        c,
        valid: _planProblems(p).isEmpty,
        amend: (rows) => rows.amendPlan(
          c,
          type: p.typeValue!,
          title: p.titleValue!,
          horizon: p.horizonValue ?? '',
        ),
        remove: (rows) => rows.removePlan(c),
      );
    }
    if (_planProblems(p).isNotEmpty) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final r = await port.writePlan(
      c,
      type: p.typeValue!,
      title: p.titleValue!,
      horizon: p.horizonValue ?? '',
    );
    return _answer(r, lifePlanIdOf(c.recordId));
  }

  /// A plan has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

KindWriteResult _answer(WriteResult r, String recordId) {
  if (r.status == WriteStatus.rejected && r.error == kLifePlanForeignOwner) {
    return const KindWriteResult(StoryWriteStatus.foreignOwner);
  }
  return storyResultOf(r, recordId, failedLeavesNoRow: true);
}

/// Error of a write for an owner who is not the active one.
const kLifePlanForeignOwner = 'owner';

List<FieldProblem> _planProblems(LifePlanProposal q) {
  final type = q.typeValue, title = q.titleValue, h = q.horizonValue;
  return [
    if (type == null) const FieldProblem('type', 'asked'),
    if (type != null && !lifePlanTypes.contains(type))
      const FieldProblem('type', 'unknown'),
    if (title == null || title.isEmpty) const FieldProblem('title', 'asked'),
    if (title != null && title.length > 120)
      const FieldProblem('title', 'tooLong'),
    if (h == null && type == 'vision') const FieldProblem('horizon', 'asked'),
    if (h != null && !lifePlanHorizons.contains(h))
      const FieldProblem('horizon', 'unknown'),
  ];
}

class LifePlanCountTotal implements KindTotal {
  LifePlanCountTotal([this._port]);
  final LifePlanStoryPort? _port;

  @override
  String get key => 'life_plans.all';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? LifePlanStoryPorts.current;
    if (port == null) return const {};
    final plans = await port.plans(q.ownerRef);
    return plans.isEmpty ? const {} : {'count': plans.length};
  }
}

class LifePlanKind implements StoryKind {
  LifePlanKind({this._port, this.release = KindRelease.off});

  static const kindId = 'life_plan';
  final LifePlanStoryPort? _port;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;

  /// "vision: ..." may route as plan (a wish), "new project: ..." as record.
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.record,
    MessageRoute.plan,
  };

  /// "education plan: ..." is no plan of a tracker category.
  @override
  Set<String> get replaces => const {'tracker_plan'};

  @override
  late final KindWriter writer = LifePlanWriter(_port);

  @override
  late final List<KindTotal> totals = [LifePlanCountTotal(_port)];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    if (_aboutMoney(part, ctx)) return const [];
    // The colon before the plan's words; one between digits is a time.
    final colon = RegExp(r'(?<!\d):|:(?!\d)').firstMatch(text)?.start ?? -1;
    final head = _head.firstMatch(colon < 0 ? text : text.substring(0, colon));
    if (head == null) return const [];
    final type = head.namedGroup('project') != null
        ? 'project'
        : head.namedGroup('vision') != null
        ? 'vision'
        : 'education';

    final placed = part.start >= 0;
    final base = placed ? part.start : 0;
    SourceSpan? span(int s, int e) =>
        placed ? SourceSpan(base + s, base + e) : null;

    final rest = colon < 0 ? '' : text.substring(colon + 1);
    final restAt = colon + 1;
    final h = _horizon.firstMatch(rest);
    // The words without the horizon, trimmed of signs at both ends.
    var words = h == null
        ? rest
        : rest.substring(0, h.start) +
              ' ' * (h.end - h.start) +
              rest.substring(h.end);
    final lead = words.length - words.trimLeft().length;
    words = words.trim().replaceAll(RegExp(r'[\s.,;!]+$'), '');
    final collapsed = words.replaceAll(RegExp(r'\s+'), ' ');
    final wordsAt = restAt + lead;
    final typeAt = head.start + head.group(0)!.indexOf(head.group(0)!.trim());

    return [
      LifePlanProposal(
        partIndex: part.index,
        span: placed
            ? SourceSpan(base + typeAt, base + text.trimRight().length)
            : const SourceSpan(0, 0),
        type: SourcedField(
          key: 'type',
          spec: const ChoiceSpec(lifePlanTypes),
          value: placed ? type : null,
          span: span(typeAt, typeAt + head.group(0)!.trim().length),
        ),
        title: SourcedField(
          key: 'title',
          spec: const TextSpec(maxLength: 120),
          value: placed && collapsed.isNotEmpty ? collapsed : null,
          span: collapsed.isEmpty
              ? null
              : span(wordsAt, wordsAt + words.length),
        ),
        horizon: SourcedField(
          key: 'horizon',
          spec: const ChoiceSpec(lifePlanHorizons),
          value: placed && h != null ? '${h.namedGroup('n')}Y' : null,
          span: h == null ? null : span(restAt + h.start, restAt + h.end),
        ),
      ),
    ];
  }

  /// A plan carries no number for the model check.
  @override
  ModelRow toModelRow(Proposal p) => const ModelRow(values: [], missing: {});

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) =>
      _planProblems(p as LifePlanProposal);

  /// The AI path has no plan rows: nothing is taken from a model.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;
}

// ── Progress ─────────────────────────────────────────────────────────────

class LifePlanProgressProposal extends Proposal {
  const LifePlanProgressProposal({
    required this.partIndex,
    required this.span,
    required this.plan,
    required this.percent,
    required this.day,
    required this.said,
    required this.saidAt,
    this.turkish = false,
  });

  @override
  String get kindId => LifePlanProgressKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// The name of one of the owner's plans, as the owner has it; filled by
  /// [LifePlanProgressKind.prepare], else asked.
  final SourcedField plan;

  /// [Quantity] in 'percent', 0 to 100.
  final SourcedField percent;
  final SourcedField day;

  /// The part's words (where a plan name is looked for) and their place in
  /// the story (-1 = not placed).
  final String said;
  final int saidAt;

  /// Turkish words: a plan name may carry a case ending.
  final bool turkish;

  String? get planValue => (plan.value as String?)?.trim();
  double? get percentValue => switch (percent.value) {
    final Quantity q => q.value,
    final num n => n.toDouble(),
    _ => null,
  };
  String? get dayValue => day.value as String?;

  @override
  List<SourcedField> get fields => [plan, percent, day];

  LifePlanProgressProposal copyWith({SourcedField? plan, SourcedField? p}) =>
      LifePlanProgressProposal(
        partIndex: partIndex,
        span: span,
        plan: plan ?? this.plan,
        percent: p ?? percent,
        day: day,
        said: said,
        saidAt: saidAt,
        turkish: turkish,
      );

  @override
  Proposal withField(String key, Object? value) {
    SourcedField fix(SourcedField f) => SourcedField(
      key: f.key,
      spec: f.spec,
      value: value,
      conversion: SourceConversion.confirmed,
    );
    return switch (key) {
      'plan' => copyWith(plan: fix(plan)),
      'percent' => copyWith(p: fix(percent)),
      'day' => LifePlanProgressProposal(
        partIndex: partIndex,
        span: span,
        plan: plan,
        percent: percent,
        day: fix(day),
        said: said,
        saidAt: saidAt,
        turkish: turkish,
      ),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'plan': planValue,
    'percent': percentValue,
    'day': dayValue,
  };
}

class LifePlanProgressWriter implements KindWriter {
  LifePlanProgressWriter([this._port]);
  final LifePlanStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? LifePlanStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! LifePlanProgressProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    if (changesStoryRow(c)) {
      return _changeRow(
        port,
        c,
        valid: _progressProblems(p).isEmpty,
        amend: (rows) =>
            rows.amendProgress(c, percent: p.percentValue!, day: p.dayValue!),
        remove: (rows) => rows.removeProgress(c),
      );
    }
    if (_progressProblems(p).isNotEmpty) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final r = await port.writeProgress(
      c,
      plan: p.planValue!,
      percent: p.percentValue!,
      day: p.dayValue!,
    );
    return _answer(r, lifePlanProgressIdOf(c.recordId));
  }

  /// A progress step has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

List<FieldProblem> _progressProblems(LifePlanProgressProposal q) {
  final plan = q.planValue, v = q.percentValue;
  return [
    if (plan == null || plan.isEmpty) const FieldProblem('plan', 'asked'),
    if (v == null) const FieldProblem('percent', 'asked'),
    if (v != null && (v < 0 || v > 100 || v.isNaN))
      const FieldProblem('percent', 'range'),
    if (parseStoryDay(q.dayValue) == null) const FieldProblem('day', 'asked'),
  ];
}

class LifePlanProgressTotal implements KindTotal {
  LifePlanProgressTotal([this._port]);
  final LifePlanStoryPort? _port;

  @override
  String get key => 'life_plans.progress';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? LifePlanStoryPorts.current;
    if (port == null) return const {};
    return port.progressCount(q.ownerRef);
  }
}

class LifePlanProgressKind implements StoryKind, KindPrepare {
  LifePlanProgressKind({this._port, this.release = KindRelease.off});

  static const kindId = 'life_plan_progress';
  final LifePlanStoryPort? _port;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;
  @override
  Set<MessageRoute> get routes => const {MessageRoute.record};
  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = LifePlanProgressWriter(_port);

  @override
  late final List<KindTotal> totals = [LifePlanProgressTotal(_port)];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    if (_aboutMoney(part, ctx)) return const [];
    if (!_progressWord.hasMatch(text)) return const [];
    final ps = _percent.allMatches(text).toList();
    // Two numbers are two steps or a range: asked by not proposing.
    if (ps.length != 1) return const [];
    final m = ps.single;
    final raw = (m.namedGroup('a') ?? m.namedGroup('b'))!.replaceAll(',', '.');
    final value = double.parse(raw);

    final placed = part.start >= 0;
    final base = placed ? part.start : 0;
    return [
      LifePlanProgressProposal(
        partIndex: part.index,
        span: placed
            ? SourceSpan(base, base + text.trimRight().length)
            : const SourceSpan(0, 0),
        plan: const SourcedField(key: 'plan', spec: TextSpec(maxLength: 120)),
        percent: SourcedField(
          key: 'percent',
          spec: const QuantitySpec(['percent']),
          value: placed ? Quantity(value, 'percent') : null,
          span: placed ? SourceSpan(base + m.start, base + m.end) : null,
        ),
        day: SourcedField(
          key: 'day',
          spec: const DaySpec(),
          value: storyDay(ctx.input.writtenAt),
          conversion: SourceConversion.dayWords,
          checkFields: const {SourceField.day},
        ),
        said: text,
        saidAt: part.start,
        turkish: part.language == 'tr' || ctx.input.appLanguage == 'tr',
      ),
    ];
  }

  /// The owner's plan named in the words: exactly one name found fills the
  /// plan (with its place in the story); none or two leave it asked. A plan
  /// the person chose by hand stays.
  @override
  Future<Proposal> prepare(Proposal p, String ownerRef) async {
    if (p is! LifePlanProgressProposal || p.planValue != null) return p;
    final port = _port ?? LifePlanStoryPorts.current;
    if (port == null || p.saidAt < 0) return p;
    final List<KnownLifePlan> plans;
    try {
      plans = await port.plans(ownerRef);
    } on Object {
      return p;
    }
    final hits = <String, (KnownLifePlan, int, int)>{};
    for (final k in plans) {
      final at = _nameAt(k.title, p.said, turkish: p.turkish);
      // By plan: two plans of one name are two, asked.
      if (at != null) hits[k.id] = (k, at.$1, at.$2);
    }
    // A name inside a longer found one counts as the longer one.
    final outer = hits.values.where(
      (h) => !hits.values.any(
        (o) =>
            !identical(o, h) &&
            o.$2 <= h.$2 &&
            o.$3 >= h.$3 &&
            (o.$3 - o.$2) > (h.$3 - h.$2),
      ),
    );
    final names = {for (final h in outer) lifePlanNameKey(h.$1.title)};
    if (outer.length != 1 || names.length != 1) return p;
    final (k, s, e) = outer.single;
    return p.copyWith(
      plan: SourcedField(
        key: 'plan',
        spec: const TextSpec(maxLength: 120),
        value: k.title.trim(),
        span: SourceSpan(p.saidAt + s, p.saidAt + e),
      ),
    );
  }

  @override
  ModelRow toModelRow(Proposal p) => const ModelRow(values: [], missing: {});

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) =>
      _progressProblems(p as LifePlanProgressProposal);

  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;
}
