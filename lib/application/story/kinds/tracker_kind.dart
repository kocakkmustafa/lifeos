/// L2-068 — the tracker kind: "track my weight in kg, target 70" / "kilo
/// takibi başlat, kg, hedef 70" becomes ONE proposal of a new tracker with its
/// name, unit and target, each from the person's words. A tracker of the same
/// name that the owner already has is never made twice, and its unit is never
/// changed silently (its history stays in one unit). The chat path adds no
/// limit of its own; the product's tracker limit is checked by the writer.
library;

import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// A tracker the owner already has, as the trackers screen lists it.
class KnownTracker {
  const KnownTracker({
    required this.id,
    required this.title,
    required this.unit,
    this.archived = false,
  });
  final String id;
  final String title;
  final String unit;
  final bool archived;
}

/// The store side of the kind (tracker family, L2-041).
abstract interface class TrackerStoryPort {
  /// Trackers of [ownerRef], read from the store the trackers screen reads.
  /// Null when the store cannot be read for that owner now.
  List<KnownTracker>? existing(String ownerRef);

  /// The product's rule: one more active tracker is allowed when [activeNow]
  /// are active (the trackers screen's free limit).
  bool allowsAnother(int activeNow);

  /// ONE journaled write of the new tracker with [c.key] as idempotency key
  /// into the scope of [c.ownerRef]; the result carries the journal id.
  Future<WriteResult> writeTracker(
    KindWriteContext c, {
    required String title,
    required String unit,
    double? target,
  });
}

abstract final class TrackerStoryPorts {
  static TrackerStoryPort? current;
}

/// Same name for the person: case, outer spaces and inner runs of spaces do
/// not count.
String trackerNameKey(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

class TrackerProposal extends Proposal {
  const TrackerProposal({
    required this.partIndex,
    required this.span,
    required this.title,
    required this.unit,
    this.target,
  });

  @override
  String get kindId => TrackerKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  final SourcedField title;
  final SourcedField unit;

  /// Only when the person said a target; never invented.
  final SourcedField? target;

  String? get titleValue => title.value as String?;
  String? get unitValue => unit.value as String?;
  double? get targetValue => (target?.value as Quantity?)?.value;

  @override
  List<SourcedField> get fields => [title, unit, ?target];

  @override
  Proposal withField(String key, Object? value) {
    SourcedField fix(SourcedField f) => SourcedField(
      key: f.key,
      spec: f.spec,
      value: value,
      conversion: SourceConversion.confirmed,
      checkFields: f.checkFields,
    );
    return switch (key) {
      'title' => _copy(title: fix(title)),
      'unit' => _copy(unit: fix(unit)),
      'target' => _copy(
        target: fix(
          target ??
              SourcedField(
                key: 'target',
                spec: QuantitySpec([unitValue ?? '']),
              ),
        ),
      ),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  TrackerProposal _copy({
    SourcedField? title,
    SourcedField? unit,
    SourcedField? target,
  }) => TrackerProposal(
    partIndex: partIndex,
    span: span,
    title: title ?? this.title,
    unit: unit ?? this.unit,
    target: target ?? this.target,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'title': titleValue,
    'unit': unitValue,
    'target': targetValue,
  };
}

/// Words that start a tracker, per language. Group 'name' is the tracker.
final _starts = <RegExp>[
  // en: "track my weight", "start tracking reading", "new tracker: reading"
  RegExp(
    r'\b(?:start\s+tracking|track)\s+(?:my\s+)?(?<name>[\p{L}][\p{L}\s]{0,40}?)'
    r'(?=\s*(?:,|$|\bin\b|\btarget\b|\bgoal\b))',
    caseSensitive: false,
    unicode: true,
  ),
  RegExp(
    r'\bnew\s+tracker\s*:\s*(?<name>[\p{L}][\p{L}\s]{0,40}?)(?=\s*(?:,|$|\bin\b|\btarget\b))',
    caseSensitive: false,
    unicode: true,
  ),
  // tr: "kilo takibi başlat", "kitap okuma takip et", "takipçi kur: kilo"
  RegExp(
    r'(?<name>[\p{L}][\p{L}\s]{0,40}?)\s+(?:takibi\s+(?:başlat|kur|aç)|takip\s+et)',
    caseSensitive: false,
    unicode: true,
  ),
  RegExp(
    r'takip[çc]i\s+(?:kur|ekle|oluştur)\s*:\s*(?<name>[\p{L}][\p{L}\s]{0,40}?)(?=\s*(?:,|$|\bhedef\b))',
    caseSensitive: false,
    unicode: true,
  ),
];

/// "in kg", "kg cinsinden", "birim: sayfa", "unit: pages".
final _unit = RegExp(
  r'(?:\bin\s+(?<a>[\p{L}%]{1,12})\b|(?<b>[\p{L}%]{1,12})\s+cinsinden|\b(?:birim|unit)\s*:\s*(?<c>[\p{L}%]{1,12}))',
  caseSensitive: false,
  unicode: true,
);

/// "target 70", "goal 30 pages", "hedef 70 kg", "hedefim 2".
final _target = RegExp(
  r'\b(?:target|goal|hedef(?:im)?)\s*:?\s*(?<n>\d+(?:[.,]\d+)?)(?:\s*(?<u>[\p{L}%]{1,12}))?',
  caseSensitive: false,
  unicode: true,
);

class TrackerWriter implements KindWriter {
  TrackerWriter([this._port]);
  final TrackerStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? TrackerStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! TrackerProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final title = p.titleValue?.trim(), unit = p.unitValue?.trim();
    if (title == null || title.isEmpty || unit == null) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    // Checked again at write time: a tracker of the same name made in
    // between (another screen, another item) is never doubled.
    final known = port.existing(c.ownerRef);
    if (known == null) {
      return const KindWriteResult(StoryWriteStatus.failed, error: 'unread');
    }
    if (known.any((t) => trackerNameKey(t.title) == trackerNameKey(title))) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'exists');
    }
    final r = await port.writeTracker(
      c,
      title: title,
      unit: unit,
      target: p.targetValue,
    );
    // A key whose earlier write was cut and rolled back (or failed) is not a
    // saved tracker: never answered as a duplicate of a save.
    if (r.duplicate && r.status != WriteStatus.applied) {
      return KindWriteResult(
        StoryWriteStatus.failed,
        error: r.error ?? 'spent',
      );
    }
    return storyResultOf(r, c.recordId);
  }

  /// A tracker has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// Active trackers of the owner, as the trackers screen counts them.
class TrackerCountTotal implements KindTotal {
  TrackerCountTotal([this._port]);
  final TrackerStoryPort? _port;

  @override
  String get key => 'trackers.active';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final known = (_port ?? TrackerStoryPorts.current)?.existing(q.ownerRef);
    if (known == null) return const {};
    return {'count': known.where((t) => !t.archived).length};
  }
}

class TrackerKind implements StoryKind {
  TrackerKind({TrackerStoryPort? port, this.release = KindRelease.off})
    : _port = port;

  static const kindId = 'tracker';
  final TrackerStoryPort? _port;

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
  late final KindWriter writer = TrackerWriter(_port);

  @override
  late final List<KindTotal> totals = [TrackerCountTotal(_port)];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    for (final re in _starts) {
      final m = re.firstMatch(text);
      if (m == null) continue;
      final name = m.namedGroup('name')!.trim();
      if (name.isEmpty) continue;
      final at = text.indexOf(name, m.start);
      final placed = part.start >= 0 && at >= 0;
      final base = placed ? part.start : 0;
      SourceSpan? span(int s, int e) =>
          placed ? SourceSpan(base + s, base + e) : null;

      final title = SourcedField(
        key: 'title',
        spec: const TextSpec(maxLength: 60),
        value: placed ? name : null,
        span: span(at, at + name.length),
        // Words, not a number: its source is the span; the model check of
        // L2-061 reads numbers, units and days only.
      );

      // The router cuts "track my weight, in kg, target 70" at the commas:
      // the following parts that only carry a unit or a target belong to
      // this tracker (up to the next part that starts one).
      var wideEnd = text.length;
      if (placed) {
        for (final q in ctx.parts.skip(part.index + 1)) {
          if (q.start < 0 ||
              _starts.any((re) => re.hasMatch(q.text)) ||
              !(_unit.hasMatch(q.text) || _target.hasMatch(q.text))) {
            break;
          }
          wideEnd = q.start + q.text.length - part.start;
        }
      }
      final wide = placed
          ? ctx.input.text.substring(part.start, part.start + wideEnd)
          : text;
      final t = _target.firstMatch(wide);
      final u = _unit.firstMatch(wide);
      String? unitWord;
      int? unitAt;
      if (u != null) {
        for (final g in const ['a', 'b', 'c']) {
          final w = u.namedGroup(g);
          if (w != null) {
            unitWord = w;
            unitAt = wide.indexOf(w, u.start);
            break;
          }
        }
      } else if (t?.namedGroup('u') != null) {
        unitWord = t!.namedGroup('u');
        unitAt = wide.indexOf(
          unitWord!,
          t.start + t.group(0)!.indexOf(unitWord),
        );
      }
      final unit = SourcedField(
        key: 'unit',
        spec: const TextSpec(maxLength: 12),
        value: placed ? unitWord : null,
        span: unitWord == null || unitAt == null
            ? null
            : span(unitAt, unitAt + unitWord.length),
      );

      SourcedField? target;
      if (t != null) {
        final raw = t.namedGroup('n')!;
        final n = double.tryParse(raw.replaceAll(',', '.'));
        final nAt = t.start + t.group(0)!.indexOf(raw);
        target = SourcedField(
          key: 'target',
          spec: QuantitySpec([unitWord ?? '']),
          value: placed && n != null && n.isFinite
              ? Quantity(n, unitWord ?? '')
              : null,
          span: span(nAt, nAt + raw.length),
          checkFields: const {SourceField.amount},
        );
      }
      final end = [
        m.end,
        if (u != null) u.end,
        if (t != null) t.end,
      ].reduce((a, b) => a > b ? a : b);
      final start = [
        m.start,
        if (u != null) u.start,
        if (t != null) t.start,
      ].reduce((a, b) => a < b ? a : b);
      return [
        TrackerProposal(
          partIndex: part.index,
          span: placed
              ? SourceSpan(base + start, base + end)
              : const SourceSpan(0, 0),
          title: title,
          unit: unit,
          target: target,
        ),
      ];
    }
    return const [];
  }

  @override
  ModelRow toModelRow(Proposal p) {
    final t = p as TrackerProposal;
    final target = t.targetValue;
    return ModelRow(
      values: [
        if (target != null) ModelValue('target', target, ValueUnit.count),
      ],
      missing: const {},
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final t = p as TrackerProposal;
    final title = t.titleValue?.trim();
    final unit = t.unitValue?.trim();
    final known = (_port ?? TrackerStoryPorts.current)?.existing(
      ctx.input.ownerRef,
    );
    KnownTracker? same;
    if (title != null && known != null) {
      for (final k in known) {
        if (trackerNameKey(k.title) == trackerNameKey(title)) same = k;
      }
    }
    final target = t.target;
    return [
      if (title == null || title.isEmpty) const FieldProblem('title', 'asked'),
      if (title != null && title.length > 60)
        const FieldProblem('title', 'tooLong'),
      if (unit == null) const FieldProblem('unit', 'asked'),
      if (known == null) const FieldProblem('title', 'unchecked'),
      if (same != null) const FieldProblem('title', 'exists'),
      if (known != null &&
          same == null &&
          !(_port ?? TrackerStoryPorts.current)!.allowsAnother(
            known.where((k) => !k.archived).length,
          ))
        const FieldProblem('title', 'limit'),
      if (same != null &&
          unit != null &&
          trackerNameKey(same.unit) != trackerNameKey(unit))
        const FieldProblem('unit', 'differsFromHistory'),
      if (target != null && target.value == null)
        const FieldProblem('target', 'asked'),
      if (t.targetValue != null && !(t.targetValue! > 0))
        const FieldProblem('target', 'notPositive'),
      if (target?.value is Quantity &&
          unit != null &&
          (target!.value! as Quantity).unit.isNotEmpty &&
          trackerNameKey((target.value! as Quantity).unit) !=
              trackerNameKey(unit))
        const FieldProblem('target', 'unit'),
    ];
  }

  /// The AI path has no tracker rows yet: nothing is taken from a model.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;
}
