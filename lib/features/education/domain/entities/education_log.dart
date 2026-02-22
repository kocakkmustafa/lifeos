/// Single study log entry (produced by Today screen).
/// Dashboard reads and aggregates these.
class EducationLog {
  final String id;
  final DateTime date; // local date (yyyy-mm-dd bucket)
  final String trackerId;
  final int minutesStudied;
  final int tasksCompletedCount;
  final String focusLevel;
  final String? notes;

  const EducationLog({
    required this.id,
    required this.date,
    required this.trackerId,
    this.minutesStudied = 0,
    this.tasksCompletedCount = 0,
    this.focusLevel = 'medium', // low, medium, high
    this.notes,
  });
}
