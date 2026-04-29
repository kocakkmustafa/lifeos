import 'package:lifeos/domain/models/health/routine_type.dart';

class StrengthSet {
  final double weight;
  final int reps;
  final int rpe;
  final int restTimeSeconds;

  StrengthSet({
    required this.weight,
    required this.reps,
    required this.rpe,
    required this.restTimeSeconds,
  });

  Map<String, dynamic> toMap() => {
        'weight': weight,
        'reps': reps,
        'rpe': rpe,
        'restTimeSeconds': restTimeSeconds,
      };

  factory StrengthSet.fromMap(Map<String, dynamic> map) => StrengthSet(
        weight: (map['weight'] as num).toDouble(),
        reps: map['reps'] as int,
        rpe: map['rpe'] as int,
        restTimeSeconds: map['restTimeSeconds'] as int,
      );
}

class WorkoutSession {
  final String id;
  final DateTime timestamp;
  final RoutineType type;
  final String programName;
  final List<Map<String, List<StrengthSet>>>
      exercises; // Exercise Name -> List of Sets
  final Map<String, dynamic>? cardioData; // distance, duration, pace, hrZone
  final String? focusArea; // for mobility
  final String performanceNote;

  WorkoutSession({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.programName,
    this.exercises = const [],
    this.cardioData,
    this.focusArea,
    this.performanceNote = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'type': type.name,
        'programName': programName,
        'exercises': exercises
            .map((e) =>
                e.map((k, v) => MapEntry(k, v.map((s) => s.toMap()).toList())))
            .toList(),
        'cardioData': cardioData,
        'focusArea': focusArea,
        'performanceNote': performanceNote,
        'category': 'workout',
      };
}
