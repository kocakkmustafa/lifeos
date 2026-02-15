import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'character_trait_model.g.dart';

@HiveType(typeId: 204)
class CharacterTrait {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int level; // 1 to 10

  @HiveField(3)
  final bool isCompleted; // Mastered

  @HiveField(4)
  final String status; // 'active', 'mastered', 'archived'

  const CharacterTrait({
    required this.id,
    required this.name,
    this.level = 1,
    this.isCompleted = false,
    this.status = 'active',
  });

  factory CharacterTrait.create({
    required String name,
    int level = 1,
  }) {
    return CharacterTrait(
      id: const Uuid().v4(),
      name: name,
      level: level,
    );
  }
}
