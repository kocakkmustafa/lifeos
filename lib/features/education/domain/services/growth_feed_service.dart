import 'package:uuid/uuid.dart';
import 'package:lifeos/features/education/domain/entities/growth_profile.dart';
import 'package:lifeos/features/education/domain/entities/growth_recommendation.dart';
import 'package:lifeos/features/education/domain/entities/skill_metric.dart';

class GrowthFeedService {
  /// Generate weekly recommendations based on profile and skills.
  /// (Mock Algorithm for now)
  static List<GrowthRecommendation> generateFeed({
    required GrowthProfile profile,
    required List<SkillMetric> skills,
  }) {
    final feed = <GrowthRecommendation>[];
    const uuid = Uuid();

    // 1. Career Goal Recommendation
    feed.add(GrowthRecommendation(
      id: uuid.v4(),
      type: RecommendationType.article,
      title: "Roadmap to ${profile.careerGoal}",
      description:
          "A comprehensive guide on what it takes to become a top-tier ${profile.careerGoal} in 2026.",
      sourceName: "Medium / TechLead",
      url: "https://medium.com",
      reasonTag: "Career Goal",
      relatedSkill: "Career Strategy",
      estimatedMinutes: 8,
      difficulty: RecommendationDifficulty.beginner,
      createdAt: DateTime.now(),
    ));

    // 2. Weakest Skill Recommendation
    if (skills.isNotEmpty) {
      // Find weakest skill
      skills.sort((a, b) => a.score.compareTo(b.score));
      final weakSkill = skills.first;

      feed.add(GrowthRecommendation(
        id: uuid.v4(),
        type: RecommendationType.book,
        title: "Mastering ${weakSkill.skillName}",
        description:
            "Deep dive into ${weakSkill.skillName} to boost your competency score.",
        sourceName: "O'Reilly",
        url: "https://oreilly.com",
        reasonTag: "Improve Weakness",
        relatedSkill: weakSkill.skillName,
        estimatedMinutes: 120, // book chapter?
        difficulty: RecommendationDifficulty.intermediate,
        createdAt: DateTime.now(),
      ));
    } else {
      // Default if no skills yet
      feed.add(GrowthRecommendation(
        id: uuid.v4(),
        type: RecommendationType.video,
        title: "Deep Work: Rules for Focused Success",
        description: "Learn how to master hard things quickly.",
        sourceName: "YouTube / Cal Newport",
        url: "https://youtube.com",
        reasonTag: "General Productivity",
        relatedSkill: "Focus Discipline",
        estimatedMinutes: 15,
        difficulty: RecommendationDifficulty.beginner,
        createdAt: DateTime.now(),
      ));
    }

    // 3. Challenge / Advanced
    feed.add(GrowthRecommendation(
      id: uuid.v4(),
      type: RecommendationType.research,
      title:
          "Latest Trends in ${profile.interests.isNotEmpty ? profile.interests.first : 'Technology'}",
      description:
          "Read the latest research paper on cutting-edge developments.",
      sourceName: "ArXiv",
      url: "https://arxiv.org",
      reasonTag: "Expand Horizons",
      relatedSkill: "Technical Depth",
      estimatedMinutes: 25,
      difficulty: RecommendationDifficulty.advanced,
      createdAt: DateTime.now(),
    ));

    return feed;
  }
}
