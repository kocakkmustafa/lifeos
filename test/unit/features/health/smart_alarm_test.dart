import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/usecases/smart_alarm_calculator.dart';

void main() {
  group('calculateOptimalAlarms', () {
    final targetWakeUp = DateTime(2026, 4, 10, 7, 0); // 07:00

    test('default 6 cycles returns 4 entries (6, 5, 4, 3 cycles)', () {
      final results = calculateOptimalAlarms(targetWakeUp);
      expect(results.length, 4);
    });

    test('3-cycle bedtime is targetWakeUp minus (3*90 + 15) minutes', () {
      final results = calculateOptimalAlarms(targetWakeUp);
      // 3 cycles = 270 min + 15 min fall-asleep = 285 min = 4h45m
      // 07:00 - 4:45 = 02:15
      final threeCycleBedtime = results.last; // last entry is fewest cycles
      final expected = targetWakeUp.subtract(const Duration(minutes: 285));
      expect(threeCycleBedtime, expected);
    });

    test('results are sorted ascending (earliest bedtime first)', () {
      final results = calculateOptimalAlarms(targetWakeUp);
      for (var i = 0; i < results.length - 1; i++) {
        expect(
          results[i].isBefore(results[i + 1]),
          isTrue,
          reason: 'Entry $i should be before entry ${i + 1}',
        );
      }
    });
  });
}
