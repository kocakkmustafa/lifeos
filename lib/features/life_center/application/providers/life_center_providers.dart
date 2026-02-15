import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/i_life_repository.dart';
import '../../data/repositories/mock_life_repository.dart';
import '../../domain/models/life_pillar_model.dart';
import '../../domain/models/vision_model.dart';
import '../../domain/models/strategic_goal_model.dart';
import '../../domain/models/character_trait_model.dart';
import '../../domain/models/achievement_model.dart';
import '../../domain/models/media_item_model.dart';

// Repository Provider
final lifeRepositoryProvider = Provider<ILifeRepository>((ref) {
  return MockLifeRepository();
});

// Pillars Provider
final lifePillarsProvider = FutureProvider<List<LifePillarModel>>((ref) async {
  final repo = ref.watch(lifeRepositoryProvider);
  return repo.getLifePillars();
});

// Vision Provider
final visionTimelineProvider = FutureProvider<List<VisionModel>>((ref) async {
  final repo = ref.watch(lifeRepositoryProvider);
  return repo.getVisions();
});

// Strategic Goals Provider
final strategicGoalsProvider = FutureProvider<List<StrategicGoal>>((ref) async {
  final repo = ref.watch(lifeRepositoryProvider);
  return repo.getStrategicGoals();
});

// Character Traits Provider
final characterTraitsProvider = FutureProvider<List<CharacterTrait>>((ref) async {
  final repo = ref.watch(lifeRepositoryProvider);
  return repo.getCharacterTraits();
});

// Achievements Provider
final achievementsProvider = FutureProvider<List<AchievementModel>>((ref) async {
  final repo = ref.watch(lifeRepositoryProvider);
  return repo.getAchievements();
});

// Media Tracker Provider
final mediaTrackerProvider = FutureProvider<List<MediaItem>>((ref) async {
  final repo = ref.watch(lifeRepositoryProvider);
  return repo.getMediaItems();
});

// Goals grouped by Domain
final goalsByDomainProvider = Provider<Map<String, List<StrategicGoal>>>((ref) {
  final goalsAsync = ref.watch(strategicGoalsProvider);
  return goalsAsync.maybeWhen(
    data: (goals) {
      final grouped = <String, List<StrategicGoal>>{};
      for (var goal in goals) {
        if (!grouped.containsKey(goal.domain)) {
          grouped[goal.domain] = [];
        }
        grouped[goal.domain]!.add(goal);
      }
      return grouped;
    },
    orElse: () => {},
  );
});
