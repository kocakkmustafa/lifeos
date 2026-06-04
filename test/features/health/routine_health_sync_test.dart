import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/integrations/routine_health_sync.dart';

void main() {
  group('routinesToAutoComplete', () {
    test('steps routine completes when target met', () {
      final ids = routinesToAutoComplete(
        const [HealthRoutineHint(id: 'a', source: 'steps', stepTarget: 7000)],
        steps: 8000,
        sleepMinutes: 0,
        didWorkout: false,
      );
      expect(ids, ['a']);
    });

    test('steps routine does not complete below target', () {
      final ids = routinesToAutoComplete(
        const [HealthRoutineHint(id: 'a', source: 'steps', stepTarget: 7000)],
        steps: 5000,
        sleepMinutes: 0,
        didWorkout: false,
      );
      expect(ids, isEmpty);
    });

    test('default step target is 7000', () {
      final met = routinesToAutoComplete(
        const [HealthRoutineHint(id: 'a', source: 'steps')],
        steps: 7000,
        sleepMinutes: 0,
        didWorkout: false,
      );
      final notMet = routinesToAutoComplete(
        const [HealthRoutineHint(id: 'a', source: 'steps')],
        steps: 6999,
        sleepMinutes: 0,
        didWorkout: false,
      );
      expect(met, ['a']);
      expect(notMet, isEmpty);
    });

    test('sleep + workout sources resolve independently', () {
      final ids = routinesToAutoComplete(
        const [
          HealthRoutineHint(id: 's', source: 'sleep', sleepMinTarget: 360),
          HealthRoutineHint(id: 'w', source: 'workout'),
        ],
        steps: 0,
        sleepMinutes: 400,
        didWorkout: true,
      );
      expect(ids, containsAll(<String>['s', 'w']));
    });

    test('sleep below target and no workout complete nothing', () {
      final ids = routinesToAutoComplete(
        const [
          HealthRoutineHint(id: 's', source: 'sleep', sleepMinTarget: 360),
          HealthRoutineHint(id: 'w', source: 'workout'),
        ],
        steps: 0,
        sleepMinutes: 300,
        didWorkout: false,
      );
      expect(ids, isEmpty);
    });

    test('unknown source never completes', () {
      final ids = routinesToAutoComplete(
        const [HealthRoutineHint(id: 'x', source: 'bogus')],
        steps: 99999,
        sleepMinutes: 999,
        didWorkout: true,
      );
      expect(ids, isEmpty);
    });
  });

  group('healthHintForMetadata', () {
    test('reads top-level healthSource + target', () {
      final h = healthHintForMetadata(
        'r1',
        '{"healthSource":"steps","stepTarget":8000}',
      );
      expect(h, isNotNull);
      expect(h!.source, 'steps');
      expect(h.stepTarget, 8000);
    });

    test('reads healthSource from templateSource namespace', () {
      final h = healthHintForMetadata(
        'r2',
        '{"templateSource":{"healthSource":"sleep","sleepMinTarget":420}}',
      );
      expect(h?.source, 'sleep');
      expect(h?.sleepMinTarget, 420);
    });

    test('top-level wins over templateSource', () {
      final h = healthHintForMetadata(
        'r3',
        '{"healthSource":"workout","templateSource":{"healthSource":"steps"}}',
      );
      expect(h?.source, 'workout');
    });

    test('null when no healthSource present', () {
      expect(healthHintForMetadata('r4', '{"reminderTime":"07:00"}'), isNull);
    });

    test('null on malformed json', () {
      expect(healthHintForMetadata('r5', 'not json at all'), isNull);
    });
  });
}
