/// Today check-in entry entity.
class TodayEntry {
  const TodayEntry({
    this.id,
    required this.userId,
    required this.date,
    this.mood,
    this.energy,
    this.intention,
    this.dayRating,
    this.notes,
    this.achievements,
    this.tomorrowIntention,
    this.aiResponse,
    this.streakDays = 0,
  });

  final int? id;
  final int userId;
  final DateTime date;
  final int? mood;
  final int? energy;
  final String? intention;
  final int? dayRating;
  final String? notes;
  final String? achievements;
  final String? tomorrowIntention;
  final String? aiResponse;
  final int streakDays;
}
