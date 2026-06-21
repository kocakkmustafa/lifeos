import 'package:lifeos/features/education/domain/entities/growth_profile.dart';
import 'package:lifeos/features/education/domain/entities/growth_recommendation.dart';
import 'package:lifeos/features/education/domain/entities/skill_metric.dart';

class GrowthFeedService {
  /// Generate weekly growth recommendations based on profile and skills.
  ///
  /// Returns an empty list until a real recommendation source is wired
  /// (e.g. a curated content catalog or an on-device suggestion engine).
  /// The previous implementation fabricated recommendations with invented
  /// titles, sources ("Medium / TechLead", "O'Reilly", "ArXiv") and URLs and
  /// presented them as the user's real growth feed — that is removed.
  /// Consumers (growthFeedProvider) already handle an empty feed by showing
  /// an empty state, so empty stays honestly empty.
  ///
  /// TODO: Implement real recommendations sourced from actual content
  /// (curated catalog keyed off [profile] and weakest [skills]).
  static List<GrowthRecommendation> generateFeed({
    required GrowthProfile profile,
    required List<SkillMetric> skills,
  }) {
    return const <GrowthRecommendation>[];
  }
}
