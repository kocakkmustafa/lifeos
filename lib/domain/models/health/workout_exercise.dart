class WorkoutExercise {
  final String id;
  final String programId;
  final String dayName;
  final String muscleGroup;
  final String exerciseName;
  final int sets;
  final String reps;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const WorkoutExercise({
    required this.id,
    required this.programId,
    required this.dayName,
    required this.muscleGroup,
    required this.exerciseName,
    required this.sets,
    required this.reps,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}
