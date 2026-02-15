import 'package:uuid/uuid.dart';
import '../../domain/repositories/i_life_repository.dart';
import '../../domain/models/life_pillar_model.dart';
import '../../domain/models/vision_model.dart';
import '../../domain/models/strategic_goal_model.dart';
import '../../domain/models/character_trait_model.dart';
import '../../domain/models/achievement_model.dart';
import '../../domain/models/media_item_model.dart';

class MockLifeRepository implements ILifeRepository {
  // In-memory storage
  final List<LifePillarModel> _pillars = [
    LifePillarModel(id: '1', name: 'Freedom', score: 7.5, colorValue: 0xFF4CAF50),
    LifePillarModel(id: '2', name: 'Discipline', score: 6.0, colorValue: 0xFF2196F3),
    LifePillarModel(id: '3', name: 'Growth', score: 8.2, colorValue: 0xFF9C27B0),
    LifePillarModel(id: '4', name: 'Energy', score: 5.5, colorValue: 0xFFFFC107),
    LifePillarModel(id: '5', name: 'Alignment', score: 9.0, colorValue: 0xFF00BCD4),
    LifePillarModel(id: '6', name: 'Satisfaction', score: 7.0, colorValue: 0xFFE91E63),
  ];

  final List<VisionModel> _visions = [
    VisionModel(
      id: '1',
      horizonYears: 1,
      title: 'Foundation Year',
      description: 'Establish the core systems for financial and physical health.',
      checkpoints: [
        VisionCheckpoint(id: 'c1', title: 'Launch LifeOS', isCompleted: true),
        VisionCheckpoint(id: 'c2', title: 'Running 10k under 50m', isCompleted: false, dueDate: DateTime.now().add(const Duration(days: 90))),
      ],
    ),
    VisionModel(
      id: '3',
      horizonYears: 3,
      title: 'Expansion Phase',
      description: 'Scale products and travel the world.',
      checkpoints: [],
    ),
  ];

  final List<StrategicGoal> _goals = [
    StrategicGoal(
      id: 'g1',
      title: 'Financial Independence',
      domain: 'Finance',
      description: 'Reach \$1M net worth.',
      progress: 0.4,
      progressType: 'quantitative',
    ),
    StrategicGoal(
      id: 'g2',
      title: 'Marathon Training',
      domain: 'Body',
      description: 'Complete a full marathon.',
      progress: 0.6,
      progressType: 'checklist',
    ),
  ];

  final List<CharacterTrait> _traits = [
    CharacterTrait(id: 't1', name: 'Stoicism', level: 4),
    CharacterTrait(id: 't2', name: 'Focus', level: 7),
    CharacterTrait(id: 't3', name: 'Empathy', level: 5),
  ];

  final List<AchievementModel> _achievements = [
    AchievementModel(id: 'a1', title: 'Launched MVP', category: 'Life Goals', completionDate: DateTime.now().subtract(const Duration(days: 30)), sourceType: 'goal'),
  ];

  final List<MediaItem> _media = [
    MediaItem(id: 'm1', title: 'Atomic Habits', type: 'book', status: 'completed', rating: 5.0),
    MediaItem(id: 'm2', title: 'Deep Work', type: 'book', status: 'in_progress', progressPercent: 0.4),
  ];

  @override
  Future<List<LifePillarModel>> getLifePillars() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _pillars;
  }

  @override
  Future<void> updateLifePillar(LifePillarModel pillar) async {
    final index = _pillars.indexWhere((p) => p.id == pillar.id);
    if (index != -1) {
      _pillars[index] = pillar;
    }
  }

  @override
  Future<List<VisionModel>> getVisions() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _visions;
  }

  @override
  Future<void> saveVision(VisionModel vision) async {
    final index = _visions.indexWhere((v) => v.id == vision.id);
    if (index != -1) {
      _visions[index] = vision;
    } else {
      _visions.add(vision);
    }
  }

  @override
  Future<List<StrategicGoal>> getStrategicGoals() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _goals;
  }

  @override
  Future<void> saveStrategicGoal(StrategicGoal goal) async {
    final index = _goals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      _goals[index] = goal;
    } else {
      _goals.add(goal);
    }
  }

  @override
  Future<void> deleteStrategicGoal(String id) async {
    _goals.removeWhere((g) => g.id == id);
  }

  @override
  Future<List<CharacterTrait>> getCharacterTraits() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _traits;
  }

  @override
  Future<void> saveCharacterTrait(CharacterTrait trait) async {
    final index = _traits.indexWhere((t) => t.id == trait.id);
    if (index != -1) {
      _traits[index] = trait;
    } else {
      _traits.add(trait);
    }
  }

  @override
  Future<List<AchievementModel>> getAchievements() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _achievements;
  }

  @override
  Future<void> addAchievement(AchievementModel achievement) async {
    _achievements.add(achievement);
  }

  @override
  Future<List<MediaItem>> getMediaItems() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _media;
  }

  @override
  Future<void> saveMediaItem(MediaItem item) async {
    final index = _media.indexWhere((m) => m.id == item.id);
    if (index != -1) {
      _media[index] = item;
    } else {
      _media.add(item);
    }
  }

  @override
  Future<void> deleteMediaItem(String id) async {
    _media.removeWhere((m) => m.id == id);
  }
}
