import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';

/// Valid dashboard widget type strings used throughout LifeOS V4.
const kValidWidgetTypes = <String>[
  'metric',
  'streak',
  'progress',
  'checklist',
  'chart',
  'countdown',
  'habit_grid',
  'timer',
  'custom_text',
];

void main() {
  group('Dashboard widget types', () {
    test('all expected widget types are present', () {
      expect(kValidWidgetTypes, containsAll([
        'metric',
        'streak',
        'progress',
        'checklist',
        'chart',
        'countdown',
        'habit_grid',
        'timer',
        'custom_text',
      ]));
    });

    test('widget type string is recognized as valid', () {
      const typeToCheck = 'streak';
      expect(kValidWidgetTypes.contains(typeToCheck), isTrue);
    });

    test('unknown widget type is rejected', () {
      const unknownType = 'sparkline';
      expect(kValidWidgetTypes.contains(unknownType), isFalse);
    });
  });

  group('Dashboard widget config JSON parsing', () {
    test('parses a metric widget config from JSON string', () {
      const jsonString = '{"type":"metric","title":"Steps","value":8452}';
      final config = jsonDecode(jsonString) as Map<String, dynamic>;

      expect(config['type'], equals('metric'));
      expect(config['title'], equals('Steps'));
      expect(config['value'], equals(8452));
    });

    test('parses a checklist widget config with items list', () {
      const jsonString =
          '{"type":"checklist","items":["Water","Stretch","Read"]}';
      final config = jsonDecode(jsonString) as Map<String, dynamic>;

      expect(config['type'], equals('checklist'));
      expect(config['items'], isA<List>());
      expect((config['items'] as List).length, equals(3));
    });

    test('handles empty config gracefully', () {
      const jsonString = '{}';
      final config = jsonDecode(jsonString) as Map<String, dynamic>;

      expect(config['type'], isNull);
      expect(config.isEmpty, isTrue);
    });
  });
}
