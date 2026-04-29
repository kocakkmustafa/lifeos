/// Card types that can appear on the Today screen.
///
/// Each type maps to a card widget via the card registry.
/// Unknown/removed types are handled gracefully (fallback or soft-disable).
enum TodayCardType {
  healthWorkout,
  healthDiet,
  healthHydration,
  healthSleep,
  healthStress,
  healthMeds,
  educationStudy,
  financeQuickEntry,
  lifeAlignment,
  routine, // generic DB-driven routine, routineId in payload
  aiJournal,
}

/// Safe parse — returns null for unknown types instead of throwing.
TodayCardType? tryParseTodayCardType(String raw) {
  for (final t in TodayCardType.values) {
    if (t.name == raw) return t;
  }
  return null;
}

/// Module that a card type belongs to.
String moduleForCardType(TodayCardType type) {
  switch (type) {
    case TodayCardType.healthWorkout:
    case TodayCardType.healthDiet:
    case TodayCardType.healthHydration:
    case TodayCardType.healthSleep:
    case TodayCardType.healthStress:
    case TodayCardType.healthMeds:
      return 'health';
    case TodayCardType.educationStudy:
      return 'education';
    case TodayCardType.financeQuickEntry:
      return 'finance';
    case TodayCardType.lifeAlignment:
      return 'life';
    case TodayCardType.routine:
      return 'cross'; // derived from config row module field
    case TodayCardType.aiJournal:
      return 'life';
  }
}
