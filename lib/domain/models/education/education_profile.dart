class EducationProfile {
  final String userId;
  final String primaryFocus;
  final String? interestTags;
  final double weeklyTargetHours;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const EducationProfile({
    required this.userId,
    required this.primaryFocus,
    this.interestTags,
    required this.weeklyTargetHours,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
