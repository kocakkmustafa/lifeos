/// L2-097: one rule for every look back at past records (On This Day, related
/// record suggestions).
///
/// - A record of a sensitive area (health, finance) is shown only when the
///   person turned that memory category on ([MemorySensitive], the switch of
///   L2-096; unanswered = off). There is no second switch for the same thing.
/// - A record whose area is not known counts as sensitive: it is never shown.
/// - A record that belongs to several areas is shown only when every one of
///   them may be shown.
/// - Feelings (mood, energy, anxiety) are shown in a second step only, after
///   the person asks for them ([kTwoStepKinds]).
library;

import 'package:lifeos/domain/memory/related_record.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart'
    show MemorySensitive;
import 'package:lifeos/features/brain/domain/period_summary.dart'
    show periodSummaryAreaVisible;

/// Kinds that say how the person felt; shown only after one more tap.
const Set<String> kTwoStepKinds = {'mood', 'energy', 'anxiety'};

/// Kinds that are health whatever area their cells carry: a habit of the
/// life module named "go to bed early" or "weigh myself" becomes `sleep` or
/// `weight` (routine_metric_mapper.dart) with the area of its module.
const Set<String> kHealthKinds = {
  ...kTwoStepKinds,
  'sleep',
  'sleep_target',
  'water',
  'steps',
  'workout',
  'workout_minutes',
  'caffeine',
  'weight',
  'height',
  'body_fat',
  'waist',
  'calories',
  'meditation',
  'activity_level',
  'cycle_phase',
  'pulse',
  'resting_pulse',
  'heart_rate',
  'blood_pressure',
  'systolic',
  'diastolic',
};

/// The areas of a past value of [kind]: those of its cells ([cellAreas]),
/// and health for a kind in [kHealthKinds] or one that comes from a habit
/// ([fromRoutine]; "take medicine" in the life module is still health, the
/// same rule as smart_question_feed.dart). Empty = not known.
Set<LifeDomain> pastKindAreas(
  String kind,
  Set<LifeDomain>? cellAreas, {
  required bool fromRoutine,
}) => {
  ...?cellAreas,
  if (fromRoutine || kHealthKinds.contains(kind)) LifeDomain.health,
};

/// May a past record of [areas] be shown? Empty [areas] = not known = no.
bool pastRecordVisible(Set<LifeDomain> areas, Set<String> enabledSensitive) =>
    areas.isNotEmpty &&
    areas.every((a) => periodSummaryAreaVisible(a, enabledSensitive));

/// The sensitivity of a related record candidate whose areas are [areas].
/// Empty [areas] = not known, which the suggestion counts as sensitive.
RelatedRecordSensitivity relatedRecordSensitivityOf(Set<LifeDomain> areas) {
  if (areas.isEmpty) return const RelatedRecordSensitivity.unknown();
  return RelatedRecordSensitivity.of({
    for (final a in areas)
      ?switch (a) {
        LifeDomain.health => MemorySensitive.health,
        LifeDomain.finance => MemorySensitive.finance,
        LifeDomain.life || LifeDomain.education || LifeDomain.vehicle => null,
      },
  });
}
