/// Premium tier for feature gating.
enum EducationPaywallTier {
  free,
  pro,
  elite,
}

/// User preferences and premium state for Education module.
class EducationSettings {
  final int minimumDailyMinutesForStreak;
  final List<int> preferredStudyDays; // 1=Mon..7=Sun, empty = all
  final int? typicalSessionMinutes;
  final EducationPaywallTier paywallTier;
  final bool cloudSyncEnabled;
  final DateTime? lastSyncAt;

  const EducationSettings({
    this.minimumDailyMinutesForStreak = 30,
    this.preferredStudyDays = const [],
    this.typicalSessionMinutes,
    this.paywallTier = EducationPaywallTier.free,
    this.cloudSyncEnabled = false,
    this.lastSyncAt,
  });

  bool get isPro =>
      paywallTier == EducationPaywallTier.pro ||
      paywallTier == EducationPaywallTier.elite;
  bool get isElite => paywallTier == EducationPaywallTier.elite;

  EducationSettings copyWith({
    int? minimumDailyMinutesForStreak,
    List<int>? preferredStudyDays,
    int? typicalSessionMinutes,
    EducationPaywallTier? paywallTier,
    bool? cloudSyncEnabled,
    DateTime? lastSyncAt,
  }) {
    return EducationSettings(
      minimumDailyMinutesForStreak:
          minimumDailyMinutesForStreak ?? this.minimumDailyMinutesForStreak,
      preferredStudyDays: preferredStudyDays ?? this.preferredStudyDays,
      typicalSessionMinutes:
          typicalSessionMinutes ?? this.typicalSessionMinutes,
      paywallTier: paywallTier ?? this.paywallTier,
      cloudSyncEnabled: cloudSyncEnabled ?? this.cloudSyncEnabled,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    );
  }
}
