import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/offline_parse_service.dart';

void main() {
  const service = OfflineParseService();

  group('OfflineParseService', () {
    test('extracts water intake in ml', () {
      final items = service.parse('500ml su ictim');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Water');
      expect(items.first['value'], 500);
      expect(items.first['unit'], 'ml');
    });

    test('extracts water intake in glasses', () {
      final items = service.parse('3 bardak su');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Water');
      expect(items.first['value'], 750); // 3 * 250ml
    });

    test('extracts coffee count', () {
      final items = service.parse('2 kahve ictim');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Coffee');
      expect(items.first['value'], 2);
    });

    test('extracts running distance', () {
      final items = service.parse('5km kostum');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Running');
      expect(items.first['value'], 5.0);
      expect(items.first['calories'], isNegative);
    });

    test('extracts sleep hours', () {
      final items = service.parse('7 saat uyudum');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Sleep');
      expect(items.first['value'], 7.0);
    });

    test('extracts study minutes', () {
      final items = service.parse('45 dakika calistim');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Study');
      expect(items.first['value'], 45);
    });

    test('extracts weight in kg', () {
      final items = service.parse('tartildim 78.5kg');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Weight');
      expect(items.first['value'], 78.5);
    });

    test('extracts calories', () {
      final items = service.parse('bugün 2200 kcal aldim');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Calories');
      expect(items.first['value'], 2200);
    });

    test('extracts protein', () {
      final items = service.parse('150g protein aldim');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Protein');
      expect(items.first['value'], 150);
    });

    test('extracts steps', () {
      final items = service.parse('bugun 10000 adim attim');
      expect(items, isNotEmpty);
      expect(items.first['label'], 'Steps');
      expect(items.first['value'], 10000);
    });

    test('returns empty for unrecognized input', () {
      final items = service.parse('bugun guzel bir gun');
      expect(items, isEmpty);
    });

    test('extracts multiple items from complex input', () {
      final items = service.parse('500ml su, 2 kahve, 5km kostum');
      expect(items.length, 3);
    });

    group('detectSentiment', () {
      test('detects positive sentiment', () {
        expect(service.detectSentiment('harika bir gun gecirdim'), 'positive');
      });

      test('detects negative sentiment', () {
        expect(
          service.detectSentiment('cok yorgun ve stresli hissediyorum'),
          'negative',
        );
      });

      test('detects neutral sentiment', () {
        expect(service.detectSentiment('bugun normal bir gundi'), 'neutral');
      });
    });
  });
}
