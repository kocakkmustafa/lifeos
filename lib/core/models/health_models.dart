export '../../domain/models/health/routine_type.dart';
export '../../domain/models/health/workout_session.dart';
export '../../domain/models/health/nutrition_log.dart';
export '../../domain/models/health/recovery_log.dart';
export '../../domain/models/health/bio_metric_log.dart';

enum HeartRateZone { zone1, zone2, zone3, zone4, zone5 }
enum SupplementType { routine, performance }

class SupplementItem {
  final String name;
  final SupplementType type;
  final int currentServings;
  final int warningLevel;

  SupplementItem({
    required this.name,
    required this.type,
    required this.currentServings,
    required this.warningLevel,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type.name,
        'currentServings': currentServings,
        'warningLevel': warningLevel,
      };
}
