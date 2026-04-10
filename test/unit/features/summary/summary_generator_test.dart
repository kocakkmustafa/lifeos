import 'package:flutter_test/flutter_test.dart';

/// Calculates the average of a list of numeric values.
/// Returns 0.0 for an empty list.
double calculateAverage(List<num> values) {
  if (values.isEmpty) return 0.0;
  final sum = values.fold<num>(0, (acc, v) => acc + v);
  return sum / values.length;
}

/// Builds a simple daily summary text from mood and energy averages.
String buildSummaryText({
  required double moodAvg,
  required double energyAvg,
  String? note,
}) {
  final buffer = StringBuffer();
  buffer.writeln('Daily Summary');
  buffer.writeln('-------------');
  buffer.writeln('Mood avg: ${moodAvg.toStringAsFixed(1)}');
  buffer.writeln('Energy avg: ${energyAvg.toStringAsFixed(1)}');
  if (note != null && note.isNotEmpty) {
    buffer.writeln('Note: $note');
  }
  return buffer.toString();
}

void main() {
  group('Mood average calculation', () {
    test('calculates average of [3, 4, 5] as 4.0', () {
      final avg = calculateAverage([3, 4, 5]);
      expect(avg, equals(4.0));
    });

    test('calculates average of single value', () {
      final avg = calculateAverage([7]);
      expect(avg, equals(7.0));
    });

    test('returns 0.0 for empty list', () {
      final avg = calculateAverage([]);
      expect(avg, equals(0.0));
    });
  });

  group('Energy average calculation', () {
    test('calculates energy average of [2, 3, 4, 5] as 3.5', () {
      final avg = calculateAverage([2, 3, 4, 5]);
      expect(avg, equals(3.5));
    });

    test('handles decimal precision correctly', () {
      final avg = calculateAverage([1, 2]);
      expect(avg, equals(1.5));
    });
  });

  group('Summary text builder (StringBuffer output)', () {
    test('contains header and averages', () {
      final text = buildSummaryText(moodAvg: 4.0, energyAvg: 3.5);
      expect(text, contains('Daily Summary'));
      expect(text, contains('Mood avg: 4.0'));
      expect(text, contains('Energy avg: 3.5'));
    });

    test('includes optional note when provided', () {
      final text = buildSummaryText(
        moodAvg: 3.0,
        energyAvg: 2.5,
        note: 'Felt tired today',
      );
      expect(text, contains('Note: Felt tired today'));
    });

    test('omits note line when note is null', () {
      final text = buildSummaryText(moodAvg: 4.0, energyAvg: 4.0);
      expect(text, isNot(contains('Note:')));
    });

    test('omits note line when note is empty string', () {
      final text = buildSummaryText(moodAvg: 4.0, energyAvg: 4.0, note: '');
      expect(text, isNot(contains('Note:')));
    });
  });
}
