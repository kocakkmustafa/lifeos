class StudyProgram {
  final String id;
  final String courseId;
  final String scheduledDay;
  final int plannedMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const StudyProgram({
    required this.id,
    required this.courseId,
    required this.scheduledDay,
    required this.plannedMinutes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
