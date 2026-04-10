import 'package:flutter_test/flutter_test.dart';

/// Valid frequency values for a routine.
const kValidFrequencies = <String>['daily', 'weekly', 'monthly'];

/// Parses a comma-separated string of weekday numbers into a list of ints.
/// Example: '1,3,5' -> [1, 3, 5]  (Monday, Wednesday, Friday)
List<int> parseDaysOfWeek(String raw) {
  if (raw.trim().isEmpty) return [];
  return raw.split(',').map((s) => int.parse(s.trim())).toList();
}

/// Returns true if a routine with the given [activeDays] is due on [weekday].
/// [weekday] follows Dart's DateTime convention: 1 = Monday .. 7 = Sunday.
bool isRoutineDueOn(List<int> activeDays, int weekday) {
  return activeDays.contains(weekday);
}

void main() {
  group('Routine frequency validation', () {
    test('daily is a valid frequency', () {
      expect(kValidFrequencies.contains('daily'), isTrue);
    });

    test('weekly is a valid frequency', () {
      expect(kValidFrequencies.contains('weekly'), isTrue);
    });

    test('monthly is a valid frequency', () {
      expect(kValidFrequencies.contains('monthly'), isTrue);
    });

    test('invalid frequency is rejected', () {
      expect(kValidFrequencies.contains('yearly'), isFalse);
    });
  });

  group('Days-of-week string parsing', () {
    test('parses "1,3,5" into [1, 3, 5]', () {
      final result = parseDaysOfWeek('1,3,5');
      expect(result, equals([1, 3, 5]));
    });

    test('parses single day "7" into [7]', () {
      final result = parseDaysOfWeek('7');
      expect(result, equals([7]));
    });

    test('handles whitespace around numbers', () {
      final result = parseDaysOfWeek(' 2 , 4 , 6 ');
      expect(result, equals([2, 4, 6]));
    });

    test('returns empty list for empty string', () {
      final result = parseDaysOfWeek('');
      expect(result, isEmpty);
    });
  });

  group('Routine due-on-weekday check', () {
    test('routine active on Mon/Wed/Fri is due on Wednesday (3)', () {
      expect(isRoutineDueOn([1, 3, 5], 3), isTrue);
    });

    test('routine active on Mon/Wed/Fri is NOT due on Tuesday (2)', () {
      expect(isRoutineDueOn([1, 3, 5], 2), isFalse);
    });

    test('routine with no active days is never due', () {
      expect(isRoutineDueOn([], 1), isFalse);
    });
  });
}
