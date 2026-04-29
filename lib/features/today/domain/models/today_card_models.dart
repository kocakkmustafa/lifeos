/// Card types that can appear on the Today screen.
/// Each maps to an existing card widget or a generic routine card.
enum TodayCardType {
  healthWorkout,
  healthDiet,
  healthHydration,
  healthSleep,
  educationStudy,
  financeQuickEntry,
  lifeAlignment,
  routine, // DB-driven routine card
}

/// A card to render on the Today screen.
class TodayCardModel {
  final TodayCardType type;
  final String title;
  final String? subtitle;

  // Routine-specific fields
  final String? routineId;
  final int streak;
  final bool completedToday;
  final bool missedYesterday;
  final bool critical;

  const TodayCardModel({
    required this.type,
    required this.title,
    this.subtitle,
    this.routineId,
    this.streak = 0,
    this.completedToday = false,
    this.missedYesterday = false,
    this.critical = false,
  });
}
