/// L2-061 — The model rows of a journal answer, checked against the text the
/// person gave ([checkModelRows]). [AiEntryApplyService.apply] runs this check
/// itself before every write; the cards run it to show what is asked.
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureType;
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

export 'package:lifeos/domain/model_check/model_answer_sources.dart'
    show SourceField, SourceGap, SourceKind, SourceVerdict;

/// Model keys that name a person.
const aiPersonKeys = {
  'person',
  'people',
  'payee',
  'payer',
  'counterparty',
  'with',
  'from',
  'to',
  'who',
  'contact',
};

/// Model keys that carry a clock time.
const aiTimeKeys = {'time', 'start_time', 'end_time'};

/// The text one model answer came from, with what the person confirmed or
/// corrected on the card since. Indices are those of the answer's actions.
class AiAnswerSource {
  AiAnswerSource({
    required this.text,
    required this.reference,
    this.kind = SourceKind.typed,
    this.profileCurrency,
    this.languageCode,
    this.dayFirst = true,
    this.countryCode,
    this.monthNames = const [],
    DateTime? now,
  }) : now = now ?? DateTime.now();

  /// From the input the model read; `audio_transcript` is the person's words
  /// as transcribed, `photo_caption` is a picture's printed text.
  factory AiAnswerSource.of(
    AiInput input, {
    String? profileCurrency,
    String? languageCode,
    bool? dayFirst = true,
    String? countryCode,
    List<String> monthNames = const [],
    DateTime? now,
  }) => AiAnswerSource(
    text: input.rawText,
    reference: input.createdAt,
    kind: switch (input.sourceType) {
      'audio_transcript' => SourceKind.voice,
      'photo_caption' => SourceKind.picture,
      'pasted' => SourceKind.pasted,
      _ => SourceKind.typed,
    },
    profileCurrency: profileCurrency,
    languageCode: languageCode,
    dayFirst: dayFirst,
    countryCode: countryCode,
    monthNames: monthNames,
    now: now,
  );

  final String text;

  /// The clock the card showed the answer with: an empty model date is this
  /// day. The card and the write check use the same one.
  final DateTime now;
  final DateTime reference;
  final SourceKind kind;
  final String? profileCurrency;
  final String? languageCode;

  /// null: the order of the place ([countryCode]) decides.
  final bool? dayFirst;
  final String? countryCode;
  final List<String> monthNames;

  /// (action index, field, data key) the person confirmed or corrected.
  final confirmed = <(int, SourceField, String)>{};

  /// The person confirmed or corrected exactly the field of [gap].
  void confirm(SourceGap gap) => confirmed.add((gap.row, gap.field, gap.key));

  SourceVerdict check(AiParseResult result, {DateTime? now}) => checkModelRows(
    text,
    aiModelRows(result),
    reference: reference,
    now: now ?? this.now,
    kind: kind,
    profileCurrency: profileCurrency,
    languageCode: languageCode,
    dayFirst: dayFirst,
    countryCode: countryCode,
    monthNames: monthNames,
    confirmed: confirmed,
  );
}

double? _num(Object? v) => v is num && v.isFinite ? v.toDouble() : null;

/// One neutral row per action, same order; `unknown` is never saved and
/// carries nothing to check.
List<ModelRow> aiModelRows(AiParseResult result) => [
  for (final a in result.actions) _checked(a, _row(a)),
];

/// A model date that is no real day ("2026-02-30", "dün") is not saved: the
/// store would keep the string or a moved day. A finance amount of zero or
/// less is not saved either: the store refuses it, and a confirmed row it
/// refuses would undo the whole answer.
ModelRow _checked(AiAction a, ModelRow r) {
  final amount = a.type == 'finance_tx' ? _num(a.data['amount']) : null;
  final missing = {
    ...r.missing,
    if (a.date.isNotEmpty && !_realDay(a.date)) r.dayKey: SourceField.day,
    if (amount != null && amount <= 0) 'amount': SourceField.amount,
  };
  if (missing.length == r.missing.length) return r;
  return ModelRow(
    values: r.values,
    type: r.type,
    typeKey: r.typeKey,
    money: r.money,
    currency: r.currency,
    people: r.people,
    names: r.names,
    times: r.times,
    claims: r.claims,
    missing: missing,
    day: r.day,
    dayKey: r.dayKey,
    checkDay: r.checkDay,
  );
}

final _ymd = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// [s] is a YYYY-MM-DD day that exists.
bool _realDay(String s) {
  final m = _ymd.firstMatch(s);
  if (m == null) return false;
  final (y, mo, d) = (
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
  );
  final t = DateTime(y, mo, d);
  return t.year == y && t.month == mo && t.day == d;
}

ModelRow _row(AiAction a) {
  final d = a.data;
  final day = a.date.isEmpty ? null : DateTime.tryParse(a.date);
  final people = <String, String>{
    for (final k in aiPersonKeys)
      if (d[k] is String && (d[k] as String).trim().isNotEmpty)
        k: d[k] as String,
  };
  final times = <String, String>{
    for (final k in aiTimeKeys)
      if (d[k] is String && (d[k] as String).trim().isNotEmpty)
        k: d[k] as String,
  };
  ModelValue? value(String key, ValueUnit unit, [CaptureType? kind]) {
    final v = _num(d[key]);
    return v == null ? null : ModelValue(key, v, unit, kind: kind);
  }

  switch (a.type) {
    case 'finance_tx':
      final tx = d['tx_type'];
      return ModelRow(
        values: [?value('amount', ValueUnit.money)],
        // The store saves a missing type as an expense: that is the claim.
        type: switch (tx ?? 'expense') {
          'expense' => CaptureType.expense,
          'income' => CaptureType.income,
          _ => CaptureType.unknown,
        },
        typeKey: 'tx_type',
        money: true,
        currency: d['currency'] is String ? d['currency'] as String : null,
        people: people,
        times: times,
        day: day,
      );
    case 'health_log':
      final values = [
        ?value('calories', ValueUnit.kcal),
        ?value('protein_g', ValueUnit.grams),
        ?value('carbs_g', ValueUnit.grams),
        ?value('fats_g', ValueUnit.grams),
        ?value('water_ml', ValueUnit.ml, CaptureType.water),
        ?value('sleep_hours', ValueUnit.hours, CaptureType.sleep),
        ?value('cardio_minutes', ValueUnit.minutes, CaptureType.workout),
      ];
      final claims = {
        for (final k in ['workout_completed', 'stretch_completed'])
          if (d[k] is bool) k: CaptureType.workout,
      };
      return ModelRow(
        values: values,
        claims: claims,
        // A row with no value at all would save an empty day: not a record.
        missing: {
          if (values.isEmpty && claims.isEmpty) 'values': SourceField.amount,
        },
        people: people,
        times: times,
        day: day,
      );
    case 'education_log':
      final course = d['course_name'];
      return ModelRow(
        values: [?value('minutes_studied', ValueUnit.minutes)],
        names: {
          if (course is String && course.trim().isNotEmpty)
            'course_name': course,
        },
        missing: {
          if (course is! String || course.trim().isEmpty)
            'course_name': SourceField.type,
          if (_num(d['minutes_studied']) == null)
            'minutes_studied': SourceField.amount,
        },
        people: people,
        times: times,
        day: day,
      );
    case 'life_alignment':
      return ModelRow(
        values: [?value('alignment_score', ValueUnit.score)],
        missing: {
          if (_num(d['alignment_score']) == null)
            'alignment_score': SourceField.amount,
        },
        people: people,
        times: times,
        day: day,
      );
    case 'unknown':
      return const ModelRow(checkDay: false);
    default:
      // A type this app does not save: nothing of it is a record.
      return const ModelRow(
        type: CaptureType.unknown,
        typeKey: 'type',
        checkDay: false,
      );
  }
}
