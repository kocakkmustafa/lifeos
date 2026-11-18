import 'package:lifeos/domain/day/daily_snapshot.dart';
import 'package:lifeos/domain/day/day_event.dart';
import 'package:lifeos/domain/day/metric_block.dart';

class SnapshotReducer {
  static DailySnapshot apply(DailySnapshot snapshot, DayEvent event) {
    if (event.module == LifeosModule.health) {
      if (event.entity == LifeosEntity.sleep) {
        final newSleep = _applyToMetricBlock(snapshot.health.sleep, event);
        final newHealth = HealthSnapshot(
          sleep: newSleep,
          water: snapshot.health.water,
          stress: snapshot.health.stress,
          diet: snapshot.health.diet,
        );
        return DailySnapshot(
          id: snapshot.id,
          userId: snapshot.userId,
          date: snapshot.date,
          health: newHealth,
        );
      } else if (event.entity == LifeosEntity.water) {
        final newWater = _applyToMetricBlock(snapshot.health.water, event);
        final newHealth = HealthSnapshot(
          sleep: snapshot.health.sleep,
          water: newWater,
          stress: snapshot.health.stress,
          diet: snapshot.health.diet,
        );
        return DailySnapshot(
          id: snapshot.id,
          userId: snapshot.userId,
          date: snapshot.date,
          health: newHealth,
        );
      } else if (event.entity == LifeosEntity.stress) {
        final newStress = _applyToMetricBlock(snapshot.health.stress, event);
        final newHealth = HealthSnapshot(
          sleep: snapshot.health.sleep,
          water: snapshot.health.water,
          stress: newStress,
          diet: snapshot.health.diet,
        );
        return DailySnapshot(
          id: snapshot.id,
          userId: snapshot.userId,
          date: snapshot.date,
          health: newHealth,
        );
      } else if (event.entity == LifeosEntity.meal) {
        final newDiet = _applyToDiet(snapshot.health.diet, event);
        final newHealth = HealthSnapshot(
          sleep: snapshot.health.sleep,
          water: snapshot.health.water,
          stress: snapshot.health.stress,
          diet: newDiet,
        );
        return DailySnapshot(
          id: snapshot.id,
          userId: snapshot.userId,
          date: snapshot.date,
          health: newHealth,
        );
      }
    }
    return snapshot;
  }

  static MetricBlock _applyToMetricBlock(MetricBlock block, DayEvent event) {
    Map<String, dynamic> newAuto = Map.from(block.auto);
    Map<String, dynamic> newManual = Map.from(block.manual);

    if (event.action == LifeosAction.set) {
      if (event.source == ValueSource.auto) {
        newAuto.addAll(event.payload);
      } else if (event.source == ValueSource.manual) {
        newManual.addAll(event.payload);
      }
    } else if (event.action == LifeosAction.add) {
      final toAdd = event.payload.keys.where((k) => k != 'mode').toList();
      if (event.source == ValueSource.auto) {
        for (var k in toAdd) {
          newAuto[k] = (newAuto[k] ?? 0) + event.payload[k];
        }
      } else if (event.source == ValueSource.manual) {
        for (var k in toAdd) {
          newManual[k] = (newManual[k] ?? 0) + event.payload[k];
        }
      }
    } else if (event.action == LifeosAction.delete) {
      final sourceToClear = event.payload['sourceToClear'];
      if (sourceToClear == 'manual') {
        newManual.clear();
      } else if (sourceToClear == 'auto') {
        newAuto.clear();
      } else {
        newManual.clear();
        newAuto.clear();
      }
    }

    Map<String, dynamic> newEffective = {};
    String effectiveSource = 'none';

    if (newManual.isNotEmpty) {
      newEffective = Map.from(newManual);
      effectiveSource = 'manual';
    } else if (newAuto.isNotEmpty) {
      newEffective = Map.from(newAuto);
      effectiveSource = 'auto';
    }
    newEffective['source'] = effectiveSource;

    return MetricBlock(
      auto: newAuto,
      manual: newManual,
      effective: newEffective,
    );
  }

  static DietSnapshot _applyToDiet(DietSnapshot diet, DayEvent event) {
    Map<String, dynamic> newManual = Map.from(diet.manual);
    Map<String, dynamic> newEffective = Map.from(diet.effective);

    if (event.action == LifeosAction.update) {
      final String? meal = event.payload['meal'];
      if (meal != null) {
        if (!newManual.containsKey('meals'))
          newManual['meals'] = <String, dynamic>{};
        final mealsMap = Map<String, dynamic>.from(
          newManual['meals'] as Map? ?? {},
        );
        final specificMealMap = Map<String, dynamic>.from(
          mealsMap[meal] as Map? ?? {},
        );

        for (final entry in event.payload.entries) {
          if (entry.key != 'meal') {
            specificMealMap[entry.key] = entry.value;
          }
        }
        mealsMap[meal] = specificMealMap;
        newManual['meals'] = mealsMap;
      }
    }

    newEffective = Map.from(newManual);

    return DietSnapshot(manual: newManual, effective: newEffective);
  }
}
