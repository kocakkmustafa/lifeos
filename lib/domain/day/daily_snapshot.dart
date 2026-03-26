import 'package:lifeos/domain/day/metric_block.dart';

class DailySnapshot {
  final String id;
  final String userId;
  final DateTime date;
  final HealthSnapshot health;

  const DailySnapshot({
    required this.id,
    required this.userId,
    required this.date,
    required this.health,
  });

  factory DailySnapshot.empty(String id, String userId, DateTime date) {
    return DailySnapshot(
      id: id,
      userId: userId,
      date: date,
      health: HealthSnapshot.empty(),
    );
  }
}

class HealthSnapshot {
  final MetricBlock sleep;
  final MetricBlock water;
  final MetricBlock stress;
  final DietSnapshot diet;

  const HealthSnapshot({
    required this.sleep,
    required this.water,
    required this.stress,
    required this.diet,
  });

  factory HealthSnapshot.empty() {
    return HealthSnapshot(
      sleep: MetricBlock.empty(),
      water: MetricBlock.empty(),
      stress: MetricBlock.empty(),
      diet: DietSnapshot.empty(),
    );
  }
}

class DietSnapshot {
  final Map<String, dynamic> manual;
  final Map<String, dynamic> effective;

  const DietSnapshot({
    required this.manual,
    required this.effective,
  });

  factory DietSnapshot.empty() {
    return const DietSnapshot(
      manual: {},
      effective: {},
    );
  }
}
