import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'life_pillar_model.g.dart';

@HiveType(typeId: 200) // Ensure unique Hive Type ID
class LifePillarModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double score; // 0.0 to 10.0

  @HiveField(3)
  final List<String> relatedGoalIds;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final int colorValue; // Store color as int for Hive

  const LifePillarModel({
    required this.id,
    required this.name,
    this.score = 0.0,
    this.relatedGoalIds = const [],
    this.description = '',
    this.colorValue = 0xFFFFFFFF,
  });

  factory LifePillarModel.create({
    required String name,
    String description = '',
    int colorValue = 0xFFFFFFFF,
  }) {
    return LifePillarModel(
      id: const Uuid().v4(),
      name: name,
      description: description,
      colorValue: colorValue,
    );
  }

  LifePillarModel copyWith({
    String? name,
    double? score,
    List<String>? relatedGoalIds,
    String? description,
    int? colorValue,
  }) {
    return LifePillarModel(
      id: id,
      name: name ?? this.name,
      score: score ?? this.score,
      relatedGoalIds: relatedGoalIds ?? this.relatedGoalIds,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}
