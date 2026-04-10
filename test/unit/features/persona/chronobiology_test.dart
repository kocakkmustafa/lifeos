import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/persona/domain/usecases/chronobiology_analyzer.dart';

void main() {
  late ChronobiologyAnalyzer analyzer;

  setUp(() {
    analyzer = ChronobiologyAnalyzer();
  });

  group('ChronobiologyAnalyzer', () {
    test('findPeakHours returns top 3', () {
      final data = [
        (8, 0.9),
        (9, 0.95),
        (10, 0.7),
        (14, 0.6),
        (16, 0.85),
      ];
      final peaks = analyzer.findPeakHours(data);
      expect(peaks, hasLength(3));
      expect(peaks.first, 9); // highest performance hour
    });

    test('findPeakHours handles fewer than 3', () {
      final data = [(8, 0.9)];
      final peaks = analyzer.findPeakHours(data);
      expect(peaks, hasLength(1));
    });

    test('findStressPatterns sorts by frequency', () {
      final data = [
        ('iş', 5),
        ('trafik', 8),
        ('finans', 3),
      ];
      final patterns = analyzer.findStressPatterns(data);
      expect(patterns.first, 'trafik');
    });
  });
}
