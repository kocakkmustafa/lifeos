import 'dart:math';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/health/models/health_types.dart';
import 'package:lifeos/features/health/models/visual_progress_models.dart';

class VisualProgressService {
  static const _uuid = Uuid();
  static final _random = Random();

  static Future<VisualAnalysis> analyzePhoto(String photoPath) async {
    // Simulate AI delay
    await Future.delayed(const Duration(seconds: 2));

    return VisualAnalysis(
      id: _uuid.v4(),
      bodyFatEstimate: 14.0 + _random.nextDouble() * 6.0, // 14-20%
      muscleDefinitionScore: 5.0 + _random.nextDouble() * 4.0, // 5-9
      symmetryScore: 6.0 + _random.nextDouble() * 3.0, // 6-9
      regionScores: {
        BodyRegion.chest: _randomScore(),
        BodyRegion.abs: _randomScore(),
        BodyRegion.arms: _randomScore(),
        BodyRegion.legs: _randomScore(),
        BodyRegion.shoulders: _randomScore(),
        BodyRegion.back: _randomScore(),
      },
      detectedChanges: [
        'Chest volume increased slightly',
        'Abdominal definition sharper',
        'Good shoulder symmetry',
      ],
    );
  }

  static double _randomScore() => 5.0 + _random.nextDouble() * 5.0; // 5-10
}
