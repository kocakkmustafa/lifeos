import 'package:lifeos/core/search/search_index.dart';

/// L2-095 — an answer about the person's own records is shown only with its
/// proof: every source is a record this owner may see now, every number is
/// computed here again from the records it names, and the sources are given
/// one by one. A text may carry no number of its own: a model (or anyone)
/// only says which records and which calculation, never the result. Without
/// proof the answer is silent: [proveAnswer] gives null, never a partial
/// answer.
enum AnswerOp { count, sum, average, min, max }

/// One number of an answer: the calculation and the records it runs over.
class AnswerFigure {
  const AnswerFigure({required this.op, required this.refs, this.field});

  final AnswerOp op;

  /// The payload field the calculation reads; none for [AnswerOp.count].
  final String? field;
  final List<String> refs;
}

/// What an answer claims, before it is proved.
class AnswerDraft {
  const AnswerDraft({
    required this.refs,
    this.figures = const [],
    this.template,
  });

  /// The sources, in the order they are shown.
  final List<String> refs;
  final List<AnswerFigure> figures;

  /// Words around the numbers, with `{0}`, `{1}`, ... where the figures go;
  /// null when the caller words the answer itself.
  final String? template;
}

/// One number, computed from the records. A money figure is in minor units
/// of [currency].
class ProvedFigure {
  const ProvedFigure({
    required this.op,
    required this.value,
    required this.refs,
    this.values = const [],
    this.field,
    this.currency,
    this.unit,
  });

  final AnswerOp op;
  final num value;
  final List<String> refs;

  /// The number each record of [refs] gave, in the same order; empty for a
  /// count.
  final List<num> values;
  final String? field;
  final String? currency;
  final String? unit;
}

/// An answer with its proof: the numbers as computed here and the sources
/// as they may be shown now.
class ProvedAnswer {
  const ProvedAnswer({
    required this.figures,
    required this.sources,
    this.template,
  });

  final List<ProvedFigure> figures;
  final List<SearchHit> sources;
  final String? template;
}

/// Fields a figure may read; a money amount is [kMoneyField].
const String kMoneyField = 'amountMinor';
const Set<String> kAnswerNumberFields = {
  kMoneyField,
  'value',
  'amount',
  'quantity',
  'sleepHours',
  'waterMl',
  'caloriesConsumed',
  'durationMinutes',
  'steps',
};

/// Fields every record of a sum, an average, a minimum or a maximum must
/// agree on where one of them has it: amounts of two currencies, money in and
/// out, or two units are never put together.
const List<String> _sameFields = [
  'currency',
  'direction',
  'txType',
  'metric',
  'unit',
  'metricKind',
];

/// Any sign of a number (digits of every script, fractions, numerals).
final RegExp _digit = RegExp(r'\p{N}', unicode: true);
final RegExp _slot = RegExp(r'\{(\d{1,3})\}');

/// Larger numbers are not added: a sum of fifty stays exact.
const num _largest = 1e15;

/// The proof of [draft] over [opened] (each ref of the draft, opened for its
/// owner and the areas on now, with its payload; a memory fact has none), or
/// null: silent.
ProvedAnswer? proveAnswer(AnswerDraft draft, List<OpenedRecord>? opened) {
  if (opened == null || draft.refs.isEmpty) return null;
  if (draft.refs.toSet().length != draft.refs.length) return null;
  final byRef = {for (final o in opened) o.hit.ref: o};
  if (!draft.refs.every(byRef.containsKey)) return null;

  final template = draft.template;
  if (template != null) {
    // A number in the words is a number nobody computed.
    if (_digit.hasMatch(template.replaceAll(_slot, ''))) return null;
    final slots = {
      for (final m in _slot.allMatches(template)) int.parse(m.group(1)!),
    };
    if (slots.length != draft.figures.length ||
        !slots.every((i) => i < draft.figures.length)) {
      return null;
    }
    if (template.trim().isEmpty) return null;
  }

  final figures = <ProvedFigure>[];
  for (final figure in draft.figures) {
    final proved = _prove(figure, draft.refs, byRef);
    if (proved == null) return null;
    figures.add(proved);
  }
  return ProvedAnswer(
    figures: figures,
    sources: [for (final ref in draft.refs) byRef[ref]!.hit],
    template: template,
  );
}

ProvedFigure? _prove(
  AnswerFigure figure,
  List<String> sources,
  Map<String, OpenedRecord> byRef,
) {
  final refs = figure.refs;
  if (refs.isEmpty || refs.toSet().length != refs.length) return null;
  // Every record a number runs over is one of the sources shown.
  if (!refs.every(sources.contains)) return null;
  final records = [for (final ref in refs) byRef[ref]!];
  if (figure.op == AnswerOp.count) {
    if (figure.field != null) return null;
    return ProvedFigure(op: AnswerOp.count, value: refs.length, refs: refs);
  }
  final field = figure.field;
  if (field == null || !kAnswerNumberFields.contains(field)) return null;
  final values = <num>[];
  for (final record in records) {
    final payload = record.payload;
    if (payload == null) return null;
    final v = payload[field];
    if (v is! num || !v.isFinite || v.abs() > _largest) return null;
    if (field == kMoneyField && v is! int) return null;
    values.add(v);
  }
  final same = <String, String>{};
  for (final name in _sameFields) {
    final seen = {for (final r in records) r.payload![name]};
    if (seen.length > 1) return null;
    if (seen.single case final String s) same[name] = s;
  }
  if (records.map((r) => r.hit.kind).toSet().length != 1) return null;
  // Money is added only with its currency and its direction on every record:
  // in and out are never put together.
  if (field == kMoneyField &&
      (same['currency'] == null ||
          !records.every((r) => r.payload!['direction'] is String))) {
    return null;
  }
  final num value = switch (figure.op) {
    AnswerOp.sum => values.fold<num>(0, (a, b) => a + b),
    AnswerOp.average => values.fold<num>(0, (a, b) => a + b) / values.length,
    AnswerOp.min => values.reduce((a, b) => b < a ? b : a),
    AnswerOp.max => values.reduce((a, b) => b > a ? b : a),
    AnswerOp.count => throw StateError('unreachable'),
  };
  return ProvedFigure(
    op: figure.op,
    value: value,
    refs: refs,
    values: values,
    field: field,
    currency: same['currency'],
    unit: same['unit'],
  );
}

/// The answer the search can give itself for its hits, with no model: how
/// many records were found and, when they are all money of one kind, one
/// currency and one direction, their sum. Memory facts are sources only when
/// nothing else is counted. Null when the list may be cut ([limit] reached),
/// holds no record, or holds a hit found only by meaning
/// ([SearchHit.byMeaning]).
AnswerDraft? draftFromHits(List<SearchHit> hits, {required int limit}) {
  if (hits.isEmpty || hits.length >= limit) return null;
  // A record found only by closeness of meaning, or by most of the words of
  // a question, may not be what was asked for.
  if (hits.any((h) => h.byMeaning || h.near)) return null;
  final records = [
    for (final hit in hits)
      if (!hit.ref.startsWith('memory:')) hit.ref,
  ];
  if (records.isEmpty) return null;
  return AnswerDraft(
    refs: records,
    figures: [
      AnswerFigure(op: AnswerOp.count, refs: records),
      AnswerFigure(op: AnswerOp.sum, field: kMoneyField, refs: records),
    ],
  );
}

/// Whether every opened record shows the same words as the hit the person
/// sees for it: an answer is never computed over a record that changed
/// after the list was drawn.
bool sameAsShown(List<OpenedRecord> opened, List<SearchHit> shown) {
  final words = {for (final hit in shown) hit.ref: hit.body};
  return opened.every((o) => words[o.hit.ref] == o.hit.body);
}

/// Like [proveAnswer] for a draft of [draftFromHits]: the sum goes when the
/// records do not carry one amount of one kind; the count stays.
ProvedAnswer? proveSearchAnswer(AnswerDraft draft, List<OpenedRecord>? opened) {
  final whole = proveAnswer(draft, opened);
  if (whole != null) return whole;
  return proveAnswer(
    AnswerDraft(
      refs: draft.refs,
      figures: [
        for (final f in draft.figures)
          if (f.op == AnswerOp.count) f,
      ],
    ),
    opened,
  );
}
