import 'package:lifeos/features/health/models/health_types.dart';

enum PhotoPhase {
  bulk,
  cut,
  maintenance,
  custom,
}

enum PhotoAngle {
  front,
  side,
  back,
}

class VisualAnalysis {
  final String id;
  final double bodyFatEstimate;
  final double muscleDefinitionScore; // 0-10
  final double symmetryScore; // 0-10
  final Map<BodyRegion, double> regionScores; // 0-10 per region
  final List<String> detectedChanges; // e.g. "Chest fullness +5%"

  VisualAnalysis({
    required this.id,
    required this.bodyFatEstimate,
    required this.muscleDefinitionScore,
    required this.symmetryScore,
    required this.regionScores,
    this.detectedChanges = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'bodyFatEstimate': bodyFatEstimate,
        'muscleDefinitionScore': muscleDefinitionScore,
        'symmetryScore': symmetryScore,
        'regionScores': regionScores.map((k, v) => MapEntry(k.name, v)),
        'detectedChanges': detectedChanges,
      };

  factory VisualAnalysis.fromMap(Map<String, dynamic> map) => VisualAnalysis(
        id: map['id'],
        bodyFatEstimate: (map['bodyFatEstimate'] as num).toDouble(),
        muscleDefinitionScore: (map['muscleDefinitionScore'] as num).toDouble(),
        symmetryScore: (map['symmetryScore'] as num).toDouble(),
        regionScores: (map['regionScores'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(
            BodyRegion.values.firstWhere((e) => e.name == k),
            (v as num).toDouble(),
          ),
        ),
        detectedChanges: List<String>.from(map['detectedChanges'] ?? []),
      );
}

class BodyPhotoLog {
  final String id;
  final DateTime date;
  final String photoPath; // Local path
  final PhotoAngle angle;
  final PhotoPhase phase;
  final String? notes;
  final VisualAnalysis? analysis; // Null if not analyzed yet

  BodyPhotoLog({
    required this.id,
    required this.date,
    required this.photoPath,
    required this.angle,
    required this.phase,
    this.notes,
    this.analysis,
  });

  BodyPhotoLog copyWith({
    String? id,
    DateTime? date,
    String? photoPath,
    PhotoAngle? angle,
    PhotoPhase? phase,
    String? notes,
    VisualAnalysis? analysis,
  }) {
    return BodyPhotoLog(
      id: id ?? this.id,
      date: date ?? this.date,
      photoPath: photoPath ?? this.photoPath,
      angle: angle ?? this.angle,
      phase: phase ?? this.phase,
      notes: notes ?? this.notes,
      analysis: analysis ?? this.analysis,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'photoPath': photoPath,
        'angle': angle.name,
        'phase': phase.name,
        'notes': notes,
        'analysis': analysis?.toMap(),
      };

  factory BodyPhotoLog.fromMap(Map<String, dynamic> map) => BodyPhotoLog(
        id: map['id'],
        date: DateTime.parse(map['date']),
        photoPath: map['photoPath'],
        angle: PhotoAngle.values.firstWhere((e) => e.name == map['angle']),
        phase: PhotoPhase.values.firstWhere((e) => e.name == map['phase']),
        notes: map['notes'],
        analysis: map['analysis'] != null
            ? VisualAnalysis.fromMap(map['analysis'])
            : null,
      );
}
