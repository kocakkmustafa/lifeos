import 'package:lifeos/features/education/domain/entities/education_settings.dart';

String _tierStr(EducationPaywallTier t) => t.name;
EducationPaywallTier _tierFrom(String? v) {
  switch (v) {
    case 'pro':
      return EducationPaywallTier.pro;
    case 'elite':
      return EducationPaywallTier.elite;
    default:
      return EducationPaywallTier.free;
  }
}

EducationSettings settingsFromJson(Map<String, dynamic> json) {
  final days = json['preferredStudyDays'] as List<dynamic>?;
  return EducationSettings(
    minimumDailyMinutesForStreak:
        json['minimumDailyMinutesForStreak'] as int? ?? 30,
    preferredStudyDays: days?.map((e) => e as int).toList() ?? [],
    typicalSessionMinutes: json['typicalSessionMinutes'] as int?,
    paywallTier: _tierFrom(json['paywallTier'] as String?),
    cloudSyncEnabled: json['cloudSyncEnabled'] as bool? ?? false,
    lastSyncAt: json['lastSyncAt'] != null
        ? DateTime.tryParse(json['lastSyncAt'] as String)
        : null,
  );
}

Map<String, dynamic> settingsToJson(EducationSettings s) => {
      'minimumDailyMinutesForStreak': s.minimumDailyMinutesForStreak,
      'preferredStudyDays': s.preferredStudyDays,
      'typicalSessionMinutes': s.typicalSessionMinutes,
      'paywallTier': _tierStr(s.paywallTier),
      'cloudSyncEnabled': s.cloudSyncEnabled,
      'lastSyncAt': s.lastSyncAt?.toIso8601String(),
    };
