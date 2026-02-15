import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'vision_model.g.dart';

@HiveType(typeId: 201)
class VisionModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int horizonYears; // 1, 3, 5, 10

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final List<VisionCheckpoint> checkpoints;

  const VisionModel({
    required this.id,
    required this.horizonYears,
    required this.title,
    required this.description,
    this.checkpoints = const [],
  });

  factory VisionModel.create({
    required int horizonYears,
    required String title,
    String description = '',
  }) {
    return VisionModel(
      id: const Uuid().v4(),
      horizonYears: horizonYears,
      title: title,
      description: description,
    );
  }
}

@HiveType(typeId: 202)
class VisionCheckpoint {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final bool isCompleted;

  @HiveField(3)
  final DateTime? dueDate;

  const VisionCheckpoint({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.dueDate,
  });

  factory VisionCheckpoint.create({
    required String title,
    DateTime? dueDate,
  }) {
    return VisionCheckpoint(
      id: const Uuid().v4(),
      title: title,
      dueDate: dueDate,
    );
  }
}
