import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';

/// L2-103 — health sums of the record search: arithmetic over the person's
/// own health records and nothing else. No score, no judgement, no advice:
/// a count, an average, the lowest and the highest, and a total where adding
/// up means something (water, steps, minutes, calories). Every number goes
/// through [proveAnswer]: one kind, one metric, one unit on every record, or
/// nothing is said.
///
/// A number is said only with its unit: a field whose name carries the unit,
/// or `value` with a `unit` on every record. A reading without a unit (a
/// score of a questionnaire, for example) is never summed.
const Map<String, String> kHealthFieldUnits = {
  'sleepHours': 'h',
  'waterMl': 'ml',
  'steps': '',
  'durationMinutes': 'min',
  'caloriesConsumed': 'kcal',
};

/// Fields where a total is a meaningful sum of the day's records.
const Set<String> kHealthAdditiveFields = {
  'waterMl',
  'steps',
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

String? _fieldOf(List<OpenedRecord> opened) {
  bool everyNum(String f) => opened.every((o) => o.payload![f] is num);
  for (final f in kHealthFieldUnits.keys) {
    if (everyNum(f)) return f;
  }
  final unitOnAll = opened.every((o) {
    final u = o.payload!['unit'];
    return u is String && u.trim().isNotEmpty;
  });
  if (unitOnAll && everyNum('value')) return 'value';
  return null;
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
