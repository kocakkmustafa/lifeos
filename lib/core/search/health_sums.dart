import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/domain/registry/kind_registry.dart'
    show kKindMeasurement;

/// L2-103 — health sums of the record search: arithmetic over the person's
/// own health records and nothing else. No score, no judgement, no advice:
/// a count, an average, the lowest and the highest, and a total where adding
/// up means something (water, minutes, calories). Every number goes
/// through [proveAnswer]: one kind, one metric, one unit on every record, or
/// nothing is said.
///
/// A number is said only with its unit: a field whose name carries the unit,
/// or `value` with a `unit` on every record. A reading without a unit (a
/// score of a questionnaire, for example) is never summed.
const Map<String, String> kHealthFieldUnits = {
  'sleepHours': 'h',
  'waterMl': 'ml',
  'durationMinutes': 'min',
  'caloriesConsumed': 'kcal',
};

/// Units a reading in `value` is summed and said with: units of a measure
/// that the app writes the same in every language, or has a word for. A
/// score ('score5'), a count without a word ('count'), a scale or a unit the
/// app does not know is never summed.
const Set<String> kHealthSaidUnits = {
  'kg',
  'cm',
  'km',
  'ml',
  'kcal',
  'h',
  'min',
  'bpm',
  'mmHg',
};

/// Fields where a total is a meaningful sum of the day's records.
const Set<String> kHealthAdditiveFields = {
  'waterMl',
  'durationMinutes',
  'caloriesConsumed',
};

/// The draft of the health sums over [opened], or null when they are not
/// all health records of one kind with one number field and a unit. The
/// draft only names records and calculations; [proveAnswer] computes.
AnswerDraft? healthDraftFrom(List<OpenedRecord> opened) {
  if (opened.length < 2) return null;
  for (final o in opened) {
    if (o.payload == null) return null;
    // Health alone: a record that also touches money or people is not
    // summed here.
    if (o.hit.areas != SearchSensitive.health) return null;
    // Readings only: a plan's target minutes are not something done.
    if (o.hit.kind != kKindMeasurement) return null;
  }
  final field = _fieldOf(opened);
  if (field == null) return null;
  final refs = [for (final o in opened) o.hit.ref];
  return AnswerDraft(
    refs: refs,
    figures: [
      AnswerFigure(op: AnswerOp.count, refs: refs),
      AnswerFigure(op: AnswerOp.average, field: field, refs: refs),
      AnswerFigure(op: AnswerOp.min, field: field, refs: refs),
      AnswerFigure(op: AnswerOp.max, field: field, refs: refs),
      if (kHealthAdditiveFields.contains(field))
        AnswerFigure(op: AnswerOp.sum, field: field, refs: refs),
    ],
  );
}

/// The one number field every record carries, or null. A record that
/// carries several (an old day log with water, sleep and calories in one,
/// zeros where nothing was entered) is ambiguous: nothing is said. A zero is
/// a placeholder, not a reading. A unit outside [kHealthSaidUnits] (a scale,
/// a score, a count) is never summed.
String? _fieldOf(List<OpenedRecord> opened) {
  bool real(Object? v) => v is num && v != 0;
  final candidates = <String>{
    for (final f in kHealthFieldUnits.keys)
      if (opened.any((o) => o.payload![f] is num)) f,
    if (opened.any((o) => o.payload!['value'] is num)) 'value',
  };
  if (candidates.length != 1) return null;
  final field = candidates.single;
  if (!opened.every((o) => real(o.payload![field]))) return null;
  if (field == 'value') {
    final unitOk = opened.every((o) {
      final u = o.payload!['unit'];
      return u is String && kHealthSaidUnits.contains(u.trim());
    });
    if (!unitOk) return null;
  }
  return field;
}

/// The proved health sums of [opened], or null: silent.
ProvedAnswer? proveHealthSums(List<OpenedRecord> opened) {
  final draft = healthDraftFrom(opened);
  if (draft == null) return null;
  final proved = proveAnswer(draft, opened);
  if (proved == null) return null;
  // `value` is said only with the unit every record agreed on.
  final avg = proved.figures[1];
  if (avg.field == 'value' && (avg.unit == null || avg.unit!.trim().isEmpty)) {
    return null;
  }
  return proved;
}

/// The unit a proved health figure is said with.
String healthUnitOf(ProvedFigure f) =>
    f.field == 'value' ? (f.unit ?? '') : (kHealthFieldUnits[f.field] ?? '');
