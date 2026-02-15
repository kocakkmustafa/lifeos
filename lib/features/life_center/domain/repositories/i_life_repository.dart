import '../models/life_pillar_model.dart';
import '../models/vision_model.dart';
import '../models/strategic_goal_model.dart';
import '../models/character_trait_model.dart';
import '../models/achievement_model.dart';
import '../models/media_item_model.dart';

abstract class ILifeRepository {
  // Pillars
  Future<List<LifePillarModel>> getLifePillars();
  Future<void> updateLifePillar(LifePillarModel pillar);

  // Vision
  Future<List<VisionModel>> getVisions();
  Future<void> saveVision(VisionModel vision);

  // Strategic Goals
  Future<List<StrategicGoal>> getStrategicGoals();
  Future<void> saveStrategicGoal(StrategicGoal goal);
  Future<void> deleteStrategicGoal(String id);

  // Character Traits
  Future<List<CharacterTrait>> getCharacterTraits();
  Future<void> saveCharacterTrait(CharacterTrait trait);

  // Achievements
  Future<List<AchievementModel>> getAchievements();
  Future<void> addAchievement(AchievementModel achievement);

  // Media
  Future<List<MediaItem>> getMediaItems();
  Future<void> saveMediaItem(MediaItem item);
  Future<void> deleteMediaItem(String id);
}
