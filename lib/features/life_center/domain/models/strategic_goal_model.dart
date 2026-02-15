import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'strategic_goal_model.g.dart';

@HiveType(typeId: 203)
class StrategicGoal {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String domain; // e.g., 'Finance', 'Body', 'Career'

  @HiveField(3)
  final String description;

  @HiveField(4)
  final List<String> subGoalIds; // Can link to other goals or tasks

  @HiveField(5)
  final String progressType; // 'quantitative', 'checklist'

  @HiveField(6)
  final double progress; // 0.0 to 1.0

  @HiveField(7)
  final DateTime? deadline;

  const StrategicGoal({
    required this.id,
    required this.title,
    required this.domain,
    this.description = '',
    this.subGoalIds = const [],
    this.progressType = 'checklist',
    this.progress = 0.0,
    this.deadline,
  });

  factory StrategicGoal.create({
    required String title,
    required String domain,
    String description = '',
    String progressType = 'checklist',
    DateTime? deadline,
  }) {
    return StrategicGoal(
      id: const Uuid().v4(),
      title: title,
      domain: domain,
      description: description,
      progressType: progressType,
      deadline: deadline,
    );
  }
}
