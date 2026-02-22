/// Block type in a routine (class / study / review).
enum RoutineBlockType {
  class_,
  study,
  review,
}

/// Single block in a day: start/end time + tracker + label.
class RoutineBlock {
  final String trackerId;
  final String title;
  final String startTime; // "HH:mm"
  final String endTime;   // "HH:mm"
  final RoutineBlockType blockType;

  const RoutineBlock({
    required this.trackerId,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.blockType = RoutineBlockType.study,
  });

  RoutineBlock copyWith({
    String? trackerId,
    String? title,
    String? startTime,
    String? endTime,
    RoutineBlockType? blockType,
  }) {
    return RoutineBlock(
      trackerId: trackerId ?? this.trackerId,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      blockType: blockType ?? this.blockType,
    );
  }
}

/// Weekly routine template: map weekday (1=Mon .. 7=Sun) to list of blocks.
class WeeklyRoutineTemplate {
  final String id;
  final String name;
  final Map<int, List<RoutineBlock>> days; // 1..7

  const WeeklyRoutineTemplate({
    required this.id,
    required this.name,
    this.days = const {},
  });

  List<RoutineBlock> blocksForDay(int weekday) =>
      days[weekday] ?? const [];

  WeeklyRoutineTemplate copyWith({
    String? name,
    Map<int, List<RoutineBlock>>? days,
  }) {
    return WeeklyRoutineTemplate(
      id: id,
      name: name ?? this.name,
      days: days ?? this.days,
    );
  }
}
