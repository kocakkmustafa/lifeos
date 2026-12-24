import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/day/snapshot_reducer.dart';
import 'package:lifeos/domain/day/day_event.dart';
import 'package:lifeos/domain/day/daily_snapshot.dart';

void main() {
  group('SnapshotReducer', () {
    const dayId = '2023-10-27';
    const userId = 'user1';
    final date = DateTime(2023, 10, 27);
    final initialSnapshot = DailySnapshot.empty(dayId, userId, date);

    test('Manual source overrides Auto source (Priority)', () {
      // 1. Apply AUTO sleep event
      final autoEvent = DayEvent(
        id: '1',
        dayId: dayId,
        module: LifeosModule.health,
        entity: LifeosEntity.sleep,
        action: LifeosAction.set,
        payload: {'duration': 6.5}, // 6.5 hours
        source: ValueSource.auto,
        clientTs: DateTime.now(),
      );

      var snapshot = SnapshotReducer.apply(initialSnapshot, autoEvent);

      expect(snapshot.health.sleep.auto['duration'], 6.5);
      expect(snapshot.health.sleep.effective['duration'], 6.5);
      expect(snapshot.health.sleep.effective['source'], 'auto');

      // 2. Apply MANUAL sleep event (override)
      final manualEvent = DayEvent(
        id: '2',
        dayId: dayId,
        module: LifeosModule.health,
        entity: LifeosEntity.sleep,
        action: LifeosAction.set,
        payload: {'duration': 8.0}, // User says 8 hours
        source: ValueSource.manual,
        clientTs: DateTime.now(),
      );

      snapshot = SnapshotReducer.apply(snapshot, manualEvent);

      expect(snapshot.health.sleep.manual['duration'], 8.0);
      expect(snapshot.health.sleep.auto['duration'], 6.5); // Auto still exists
      expect(snapshot.health.sleep.effective['duration'],
          8.0); // Effective is manual
      expect(snapshot.health.sleep.effective['source'], 'manual');
    });

    test('Deep merge keeps nested items (Checklist toggle)', () {
      // 1. Toggle "Egg" breakfast
      final event1 = DayEvent(
        id: '1',
        dayId: dayId,
        module: LifeosModule.health,
        entity: LifeosEntity.meal,
        action: LifeosAction.update,
        payload: {'meal': 'breakfast', 'egg': true},
        source: ValueSource.manual,
        clientTs: DateTime.now(),
      );

      var snapshot = SnapshotReducer.apply(initialSnapshot, event1);

      // diet.manual.meals.breakfast.egg == true
      expect(snapshot.health.diet.manual['meals']['breakfast']['egg'], true);

      // 2. Toggle "Bacon" breakfast (should merge, not replace egg)
      final event2 = DayEvent(
        id: '2',
        dayId: dayId,
        module: LifeosModule.health,
        entity: LifeosEntity.meal,
        action: LifeosAction.update,
        payload: {'meal': 'breakfast', 'bacon': true},
        source: ValueSource.manual,
        clientTs: DateTime.now(),
      );

      snapshot = SnapshotReducer.apply(snapshot, event2);

      expect(snapshot.health.diet.manual['meals']['breakfast']['egg'], true);
      expect(snapshot.health.diet.manual['meals']['breakfast']['bacon'], true);
    });

    test('Water increment logic adds to source bucket', () {
      // 1. Set initial water manually
      var snapshot = SnapshotReducer.apply(
          initialSnapshot,
          DayEvent(
            id: '1',
            dayId: dayId,
            module: LifeosModule.health,
            entity: LifeosEntity.water,
            action: LifeosAction.set,
            payload: {'ml': 500},
            source: ValueSource.manual,
            clientTs: DateTime.now(),
          ));

      expect(snapshot.health.water.effective['ml'], 500);

      // 2. Add 250ml manually
      snapshot = SnapshotReducer.apply(
          snapshot,
          DayEvent(
            id: '2',
            dayId: dayId,
            module: LifeosModule.health,
            entity: LifeosEntity.water,
            action: LifeosAction.add,
            payload: {'mode': 'add', 'ml': 250},
            source: ValueSource.manual,
            clientTs: DateTime.now(),
          ));

      expect(snapshot.health.water.manual['ml'], 750); // 500 + 250
      expect(snapshot.health.water.effective['ml'], 750);
    });

    test('Delete clears source bucket', () {
      // 1. Set manual data
      var snapshot = SnapshotReducer.apply(
          initialSnapshot,
          DayEvent(
            id: '1',
            dayId: dayId,
            module: LifeosModule.health,
            entity: LifeosEntity.stress,
            action: LifeosAction.set,
            payload: {'score': 5},
            source: ValueSource.manual,
            clientTs: DateTime.now(),
          ));

      expect(snapshot.health.stress.effective['score'], 5);

      // 2. Delete manual source
      snapshot = SnapshotReducer.apply(
          snapshot,
          DayEvent(
            id: '2',
            dayId: dayId,
            module: LifeosModule.health,
            entity: LifeosEntity.stress,
            action: LifeosAction.delete,
            payload: {'sourceToClear': 'manual'},
            source: ValueSource.manual,
            clientTs: DateTime.now(),
          ));

      expect(snapshot.health.stress.manual, isEmpty);
      expect(snapshot.health.stress.effective['source'], 'none');
    });
  });
}
