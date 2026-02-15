import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'achievement_model.g.dart';

@HiveType(typeId: 205)
class AchievementModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String category; // 'character', 'life', 'skill', 'habit'

  @HiveField(3)
  final DateTime completionDate;

  @HiveField(4)
  final String sourceType; // 'trait', 'goal', 'habit'

  const AchievementModel({
    required this.id,
    required this.title,
    required this.category,
    required this.completionDate,
    required this.sourceType,
  });

  factory AchievementModel.create({
    required String title,
    required String category,
    String sourceType = 'goal',
  }) {
    return AchievementModel(
      id: const Uuid().v4(),
      title: title,
      category: category,
      completionDate: DateTime.now(),
      sourceType: sourceType,
    );
  }
}
