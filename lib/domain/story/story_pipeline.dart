/// L2-062 — from a story to strip items. No I/O, no write.
library;

import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart'
    show captureCupsApart;
import 'package:lifeos/domain/compute/quick_capture_clear.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show
        captureOnlyTakenBack,
        CaptureType,
        captureChangedBeside,
        captureDayOf,
        captureOldPrice,
        captureValueWhole,
        parseCaptureSegment,
        splitCaptureSegments;
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// One alternative of an item, with the input it came from (an item can
/// hold proposals of two inputs: photo and text of one meal).
class StripAlternative {
  const StripAlternative(this.proposal, this.input);
  final Proposal proposal;
  final StoryInput input;
}

enum StripItemState { open, saved, dropped, undone, refused, failed }

/// Why an item was not written, in words the strip shows.
enum StripNote {
  none,
  duplicate,
  foreignOwner,
  noGate,
  interfered,
  expired,
  rejected,
  failed,
  notUnderstood,
}

class StripItem {
  const StripItem({
    required this.itemId,
    required this.alternatives,
    this.shown = 0,
    required this.verdict,
    this.problems = const [],
    this.state = StripItemState.open,
    this.journalId,
    this.attempt = 1,
    this.origin = StoryOrigin.typed,
    this.source,
    this.duplicate = DuplicateVerdict.none,
    this.existing,
    this.conflict = ConflictChoice.keepExisting,
    this.note = StripNote.none,
    this.refusal,
    this.linkLost = false,
  }) : assert(alternatives.length > 0);

  /// '<inputId>:<partIndex>:<span.start>' of the group's first proposal;
  /// '<inputId>:-1:<row index>' for a model row no readable part holds;
  /// 'src:<sourceId>:<externalId>' for a source item. Fixed when made; a
  /// switch of alternative keeps it.
  final String itemId;
  final List<StripAlternative> alternatives;
  final int shown;

  /// checkModelRows over the shown proposal (row 0).
  final SourceVerdict verdict;

  /// validate of the shown proposal.
  final List<FieldProblem> problems;
  final StripItemState state;

  /// Set when saved.
  final String? journalId;

  /// 1, +1 after each undo; part of the write key.
  final int attempt;
  final StoryOrigin origin;

  /// requests/L2-151.md; null for a story item.
  final SourceRecordRef? source;

  /// none for a story item without a saved twin.
  final DuplicateVerdict duplicate;

  /// The saved record this item meets ([duplicate] likely).
  final ExistingRecord? existing;
  final ConflictChoice conflict;

  /// The last answer of a write or undo, shown in words.
  final StripNote note;

  /// Why the kind's writer refused the last write ('exists', 'currency',
  /// 'type', ...), with [StripNote.rejected]; the strip says it in its own
  /// sentence. Goes with the note: a new note without one clears it.
  final String? refusal;

  /// L2-067: the record is saved, but the link it was shown with ("Linked
  /// to: fridge") could not be kept: the thing or person does not list it.
  /// Only of a saved item: an undo takes it away.
  final bool linkLost;

  StripAlternative get current => alternatives[shown];
  Proposal get proposal => current.proposal;
  StoryInput get input => current.input;

  bool get canChoose =>
      state == StripItemState.open &&
      verdict.canSave(0) &&
      problems.isEmpty &&
      origin != StoryOrigin.example &&
      input.origin != StoryOrigin.example &&
      !(duplicate == DuplicateVerdict.likely &&
          conflict == ConflictChoice.keepExisting);

  StripItem copyWith({
    String? itemId,
    List<StripAlternative>? alternatives,
    int? shown,
    SourceVerdict? verdict,
    List<FieldProblem>? problems,
    StripItemState? state,
    String? journalId,
    bool clearJournalId = false,
    int? attempt,
    DuplicateVerdict? duplicate,
    ExistingRecord? existing,
    ConflictChoice? conflict,
    StripNote? note,
    String? refusal,
    bool? linkLost,
    bool clearExisting = false,
  }) => StripItem(
    itemId: itemId ?? this.itemId,
    alternatives: alternatives ?? this.alternatives,
    shown: shown ?? this.shown,
    verdict: verdict ?? this.verdict,
    problems: problems ?? this.problems,
    state: state ?? this.state,
    journalId: clearJournalId ? null : (journalId ?? this.journalId),
    attempt: attempt ?? this.attempt,
    origin: origin,
    source: source,
    duplicate: duplicate ?? this.duplicate,
    existing: clearExisting ? null : (existing ?? this.existing),
    conflict: conflict ?? this.conflict,
    note: note ?? this.note,
    refusal: note != null ? refusal : (refusal ?? this.refusal),
    linkLost:
        (state ?? this.state) == StripItemState.saved &&
        (linkLost ?? this.linkLost),
  );
}

/// The day reader of [input]: its language, date order and month names.
CaptureDayReader storyDayReader(
  StoryInput input,
  DateTime now, {
  String? languageCode,
}) =>
    (raw, {sleep = false}) => captureDayOf(
      raw,
      now: now,
      dayFirst: input.dayFirst,
      sleep: sleep,
      languageCode: languageCode ?? input.appLanguage,
      monthNames: input.monthNames,
    );

/// The context every kind reads for [input] (routes once).
StoryContext storyContextOf(StoryInput input, DateTime now) {
  final routed = routeMessage(
    input.text,
    appLanguage: input.appLanguage,
    now: now,
  );
  final parts = storyPartsOf(input.text, routed);
  final dayOf = storyDayReader(input, now, languageCode: routed.language);
  final days = resolveCaptureDays([
    for (final p in parts)
      (
        raw: p.text,
        record: p.route == MessageRoute.record,
        document: false,
        ahead: false,
        sleep: false,
      ),
  ], dayOf: dayOf);
  return StoryContext(
    input: input,
    routed: routed,
    parts: parts,
    days: days,
    now: now,
    dayOf: dayOf,
  );
}

/// Routes a kind may read: never question or negation, plan only when the
/// kind names it.
bool kindReads(StoryKind kind, MessageRoute route) =>
    route != MessageRoute.question &&
    route != MessageRoute.negation &&
    kind.routes.contains(route);

/// From a story to strip items, in the order of the words. [modelRows]: the
/// model answer when AI is on.
List<StripItem> proposeStory(
  StoryInput input,
  List<StoryKind> kinds, {
  required DateTime now,
  List<Map<String, Object?>>? modelRows,
}) => captureReadWhole(
  input.text,
  () => _proposeStory(input, kinds, now: now, modelRows: modelRows),
);

List<StripItem> _proposeStory(
  StoryInput input,
  List<StoryKind> kinds, {
  required DateTime now,
  List<Map<String, Object?>>? modelRows,
}) {
  final ctx = storyContextOf(input, now);
  final found = <_Found>[];
  if (modelRows == null) {
    for (final part in ctx.parts) {
      for (final (ki, kind) in kinds.indexed) {
        if (!kindReads(kind, part.route)) continue;
        for (final p in kind.propose(part, ctx)) {
          found.add(_Found(_onlyWhole(p, part, ctx), kind, ki));
        }
      }
    }
  } else {
    for (final (ri, row) in modelRows.indexed) {
      for (final (ki, kind) in kinds.indexed) {
        final pi = _partOfRow(row, kind, ctx);
        // A number the model took only from a question, negation or unread
        // plan part: the row is not a record of this kind.
        if (pi == _notReadable) continue;
        final p = kind.fromModel(row, pi, ctx);
        if (p == null) continue;
        found.add(
          _Found(
            pi < 0 ? p : _onlyWhole(p, ctx.parts[pi], ctx),
            kind,
            ki,
            row: ri,
          ),
        );
        break;
      }
    }
  }
  final dated = _withDays(found, ctx);
  final kept = _withoutReplaced(dated);
  final groups = _groups(kept);
  final unplaced = <int, int>{};
  final used = <String>{};
  final items = <StripItem>[];
  for (final g in groups) {
    final first = g.first;
    final p = first.proposal;
    String itemId;
    if (first.row != null && p.partIndex < 0) {
      itemId = '${input.inputId}:-1:${first.row}';
    } else if (p.partIndex >= 0 &&
        (ctx.parts[p.partIndex].start < 0 || p.span.start == p.span.end)) {
      final k = unplaced.update(p.partIndex, (v) => v + 1, ifAbsent: () => 0);
      itemId = '${input.inputId}:${p.partIndex}:u$k';
    } else {
      itemId = '${input.inputId}:${p.partIndex}:${p.span.start}';
    }
    // Two items never share an id (two model rows on the same words).
    if (!used.add(itemId)) {
      final base = itemId;
      for (var n = 1; !used.add(itemId); n++) {
        itemId = '$base:$n';
      }
    }
    // The id stays the place of the first words, whatever is shown first.
    final shown = _led(g, input);
    items.add(
      _itemOf(
        itemId,
        [for (final f in shown) StripAlternative(f.proposal, input)],
        shown.first.kind,
        ctx,
      ),
    );
  }
  return items;
}

double _major(Money m) => switch (m.currency) {
  'JPY' || 'KRW' || 'IDR' => m.minor.toDouble(),
  'BHD' || 'IQD' || 'JOD' || 'KWD' || 'LYD' || 'OMR' || 'TND' => m.minor / 1000,
  _ => m.minor / 100,
};

// To the next sign that ends a clause; not at one inside or before a number.
final _clauseRest = RegExp(r'^(?:[^.,;!?\n]|[.,](?=\d)|,(?=\s*\d))*');
final _sameClause = RegExp(r'^(?:[^.,;!?\n]|[.,](?=\d))*');
final _clauseStart = RegExp(r'(?:[^.,;!?\n]|[.,](?=\d)|(?<=\d)[.,]$)*$');

/// A number read only in part is no value: when something beside it in the
/// words is left over ("3 euros 50" as 3), the field is asked. For every kind.
Proposal _onlyWhole(Proposal p, StoryPart part, StoryContext ctx) {
  final text = ctx.input.text;
  final placed = part.start >= 0 && p.span.start < p.span.end;
  // A kind may stop its words in the middle of a number ("1h" of "1h30"):
  // the clause is read, not only what the kind took.
  final end = placed
      ? p.span.end + _clauseRest.firstMatch(text.substring(p.span.end))!.end
      : 0;
  final from = placed
      ? _clauseStart.firstMatch(text.substring(0, p.span.start))!.start
      : 0;
  final words = placed ? text.substring(from, end) : part.text;
  final ahead = placed ? text.substring(0, from) : '';
  final own = {
    for (final f in p.fields)
      if (f.value case final Quantity q) q.value,
  };
  // A record that keeps what its price means ("each", "worth") says it itself.
  final each =
      p.field('role') != null ||
      p.kindId == 'finance_budget' ||
      p.kindId == 'finance_subscription';
  // The clauses beside, and whether each is a record of its own.
  (String, {bool own})? clause(Iterable<String> all) {
    final c = all.where((s) => RegExp(r'[\p{L}\d]', unicode: true).hasMatch(s));
    if (c.isEmpty) return null;
    final back = c.length > 1 && captureOnlyTakenBack(c.first);
    final near = back ? c.elementAt(1) : c.first;
    return (
      // "spent \$30, no wait, \$36": the correction is read with its number.
      back ? '${c.first}, $near' : near,
      own:
          parseCaptureSegment(
            near,
            languageCode: ctx.input.appLanguage,
            now: ctx.input.writtenAt,
          ).type !=
          CaptureType.unknown,
    );
  }

  final rest = placed ? text.substring(p.span.end) : '';
  // Without the clause behind it: "my lesson, 40 minutes" says one number.
  final alone = placed
      ? text.substring(from, p.span.end + _sameClause.firstMatch(rest)!.end)
      : words;
  final next = clause(
    splitCaptureSegments(
      rest.substring(_sameClause.firstMatch(rest)!.end),
      englishAnd: true,
    ),
  );
  final last = clause(splitCaptureSegments(ahead, englishAnd: true).reversed);
  var out = p;
  for (final f in p.fields) {
    final (double value, bool money)? said = switch (f.value) {
      final Money m => (_major(m), true),
      final Quantity q => (q.value, false),
      _ => null,
    };
    if (said == null) continue;
    if (!captureValueWhole(
          words,
          said.$1,
          money: said.$2,
          each: each,
          own: own,
        ) ||
        captureChangedBeside(
          alone,
          money: said.$2,
          before: last,
          after: next,
        ) ||
        (said.$2 && captureOldPrice(ahead, words)) ||
        (f.value == const Quantity(1, 'count') &&
            placed &&
            captureCupsApart(p.span.of(text), [
              ...splitCaptureSegments(text.substring(0, p.span.start)),
              ...splitCaptureSegments(text.substring(p.span.end)),
            ]))) {
      out = out.withField(f.key, null);
    }
  }
  return out;
}

/// The readings of one item in the order they are shown ([KindLeads]).
List<_Found> _led(List<_Found> g, StoryInput input) {
  final first = g.first.proposal;
  final before = g.indexWhere((f) => _keepsOther(f, g.first));
  if (before > 0) {
    return [g[before], ...g.take(before), ...g.skip(before + 1)];
  }
  final lead = g.indexWhere(
    (f) =>
        f.row == null &&
        f.kind is KindLeads &&
        (f.kind as KindLeads).leads(f.proposal, first, input),
  );
  if (lead <= 0 || !first.fields.any((f) => f.asked)) return g;
  return [g[lead], ...g.take(lead), ...g.skip(lead + 1)];
}

/// Builds an item with the shown alternative checked and validated.
StripItem _itemOf(
  String itemId,
  List<StripAlternative> alternatives,
  StoryKind kind,
  StoryContext ctx,
) {
  final shown = alternatives.first.proposal;
  final verdict = checkProposal(shown, kind, ctx.input, now: ctx.now);
  return StripItem(
    itemId: itemId,
    alternatives: alternatives,
    verdict: verdict,
    problems: kind.validate(shown, ctx),
    state: verdict.refused.contains(0)
        ? StripItemState.refused
        : StripItemState.open,
    origin: ctx.input.origin,
  );
}

/// The model check of one proposal, rule path and model path alike. Fields
/// the person fixed (conversion confirmed) close the gaps named by their own
/// keys or by their check fields; a blocked gap stays.
SourceVerdict checkProposal(
  Proposal p,
  StoryKind kind,
  StoryInput input, {
  required DateTime now,
  String? languageCode,
}) {
  final row = kind.toModelRow(p);
  final lang =
      languageCode ??
      routeMessage(
        input.text,
        appLanguage: input.appLanguage,
        now: now,
      ).language;
  SourceVerdict run(Set<(int, SourceField, String)> confirmed) =>
      checkModelRows(
        input.text,
        [row],
        reference: input.writtenAt,
        now: now,
        kind: sourceKindOf(input.origin),
        profileCurrency: input.profileCurrency,
        languageCode: lang,
        dayFirst: input.dayFirst ?? true,
        monthNames: input.monthNames,
        confirmed: confirmed,
      );
  final first = run(const {});
  final fixed = [
    for (final f in p.fields)
      if (f.conversion == SourceConversion.confirmed && f.value != null) f,
  ];
  if (fixed.isEmpty || first.gaps.isEmpty) return first;
  final confirmed = <(int, SourceField, String)>{
    for (final g in first.gaps)
      if (!g.blocked &&
          fixed.any((f) => f.key == g.key || f.checkFields.contains(g.field)))
        (g.row, g.field, g.key),
  };
  return confirmed.isEmpty ? first : run(confirmed);
}

/// The record parts no kind took, as one text for today's path (like
/// [RoutedMessage.recordText]); a day-only part next to one stays with it.
/// Null when nothing is left.
String? untakenText(
  RoutedMessage routed,
  Set<int> taken, {
  CaptureDayReader? dayOf,
}) {
  if (taken.isEmpty) return routed.recordText;
  final keep = <int>{};
  for (final (i, p) in routed.parts.indexed) {
    if (p.route != MessageRoute.record || taken.contains(i)) continue;
    keep.add(i);
  }
  if (keep.isEmpty) return null;
  if (dayOf != null) {
    for (final i in [...keep]) {
      for (final j in [i - 1, i + 1]) {
        if (j < 0 || j >= routed.parts.length || keep.contains(j)) continue;
        if (dayOf(routed.parts[j].text).dateOnly) keep.add(j);
      }
    }
  }
  final idx = keep.toList()..sort();
  return idx.map((i) => routed.parts[i].text).join('; ');
}

class _Found {
  _Found(this.proposal, this.kind, this.order, {this.row});
  final Proposal proposal;
  final StoryKind kind;
  final int order;
  final int? row;

  _Found withProposal(Proposal p) => _Found(p, kind, order, row: row);
}

/// A model row belongs to the first part the kind may read whose words hold
/// one of its numbers; else -1 (its fields then have no span).
/// [_partOfRow]: a number of the row stands only in parts the kind may not
/// read.
const _notReadable = -2;

/// The numbers of a model row: top-level values and the values of its
/// nested `data` map (health rows keep them there), each also in the units
/// a kind converts from (2000 ml written as 2 litres, hours as minutes).
/// Only the part is found here; the kind checks the exact value.
Set<String> _rowNumbers(Map<String, Object?> row) {
  String text(num v) => v == v.roundToDouble() ? '${v.round()}' : '$v';
  final data = row['data'];
  return {
    for (final v in [...row.values, if (data is Map) ...data.values])
      if (v is num && v.isFinite && v > 0)
        for (final w in [v, v / 1000, v * 60, v / 60]) text(w),
  };
}

int _partOfRow(Map<String, Object?> row, StoryKind kind, StoryContext ctx) {
  final numbers = _rowNumbers(row);
  bool has(String text) => numbers.any(
    (n) => RegExp('(?<![0-9])${RegExp.escape(n)}(?![0-9])').hasMatch(text),
  );
  var elsewhere = false;
  for (final part in ctx.parts) {
    if (!has(part.text)) continue;
    if (kindReads(kind, part.route)) return part.index;
    elsewhere = true;
  }
  return elsewhere ? _notReadable : -1;
}

/// Days per proposal: one `resolveCaptureDays` over the segments of the
/// whole story in text order (proposals and the day-only words between them).
List<_Found> _withDays(List<_Found> found, StoryContext ctx) {
  final dated = [
    for (final (i, f) in found.indexed)
      if (f.proposal.dayPart != null) i,
  ];
  if (dated.isEmpty) return found;
  final entries = <(int, int?, CaptureDayPart)>[];
  for (final i in dated) {
    final p = found[i].proposal;
    entries.add((p.span.start, i, p.dayPart!));
  }
  for (final part in ctx.parts) {
    if (part.start < 0) continue;
    var from = 0;
    for (final seg in splitCaptureSegments(part.text, englishAnd: true)) {
      final at = part.text.indexOf(seg, from);
      if (at < 0) continue;
      from = at + seg.length;
      final pos = part.start + at;
      final covered = dated.any((i) {
        final s = found[i].proposal.span;
        return s.start <= pos && pos < s.end ||
            (s.start >= pos && s.start < pos + seg.length);
      });
      if (covered || !ctx.dayOf(seg).dateOnly) continue;
      entries.add((
        pos,
        null,
        (raw: seg, record: false, document: false, ahead: false, sleep: false),
      ));
    }
  }
  entries.sort((a, b) => a.$1.compareTo(b.$1));
  final days = resolveCaptureDays([
    for (final e in entries) e.$3,
  ], dayOf: ctx.dayOf);
  final out = [...found];
  for (final (k, e) in entries.indexed) {
    final i = e.$2;
    if (i == null) continue;
    out[i] = out[i].withProposal(out[i].proposal.withDay(days[k]));
  }
  return out;
}

/// A proposal whose words overlap one of a kind that replaces its kind is
/// removed. Rule path only: each model row is a record of its own.
List<_Found> _withoutReplaced(List<_Found> found) => [
  for (final f in found)
    if (!found.any(
      (o) =>
          !identical(o, f) &&
          o.row == null &&
          f.row == null &&
          o.kind.replaces.contains(f.proposal.kindId) &&
          !_keepsOther(o, f) &&
          _overlap(o.proposal, f.proposal),
    ))
      f,
];

bool _keepsOther(_Found own, _Found other) =>
    own.row == null &&
    other.row == null &&
    own.kind is KindKeepsOther &&
    (own.kind as KindKeepsOther).keepsOther(own.proposal, other.proposal);

bool _overlap(Proposal a, Proposal b) {
  if (a.partIndex < 0 || b.partIndex < 0) return false;
  final sa = a.span, sb = b.span;
  // A proposal without words (an unplaced part) meets nothing.
  if (sa.start == sa.end || sb.start == sb.end) return false;
  return sa.overlaps(sb);
}

/// Overlapping proposals form one item; the order is the order of the words
/// (proposals without a place stand after the placed ones).
List<List<_Found>> _groups(List<_Found> found) {
  int pos(_Found f) =>
      f.proposal.partIndex < 0 || f.proposal.span.start == f.proposal.span.end
      ? 1 << 30
      : f.proposal.span.start;
  final sorted = [...found]
    ..sort((a, b) {
      final c = pos(a).compareTo(pos(b));
      if (c != 0) return c;
      final r = (a.row ?? 0).compareTo(b.row ?? 0);
      return r != 0 ? r : a.order.compareTo(b.order);
    });
  final groups = <List<_Found>>[];
  for (final f in sorted) {
    final g = groups.isEmpty ? null : groups.last;
    // Two model rows are two records, never alternatives of one item.
    if (g != null &&
        g.any(
          (o) =>
              (o.row == null || f.row == null || o.row == f.row) &&
              _overlap(o.proposal, f.proposal),
        )) {
      g.add(f);
    } else {
      groups.add([f]);
    }
  }
  return groups;
}
