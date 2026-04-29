class StudyDailyLog {
  final String id;
  final String date;
  final String courseId;
  final int minutesStudied;
  final bool completed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const StudyDailyLog({
    required this.id,
    required this.date,
    required this.courseId,
    required this.minutesStudied,
    required this.completed,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
