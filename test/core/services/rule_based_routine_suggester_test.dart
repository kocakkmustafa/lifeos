import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/ai_routine_suggester.dart';

void main() {
  const service = RuleBasedRoutineSuggester();
  const cases = [
    ('journal', 'life', '07:00', 'Saat 07:00 — günün başında dene'),
    ('sleep', 'life', '22:00', 'Saat 22:00 — yatış öncesi 1 saat'),
    ('workout', 'life', '17:30', 'Saat 17:30 — geç öğleden sonra'),
    ('water', 'life', '08:00', 'Saat 08:00 — kahvaltıya bağla'),
    ('study', 'life', '09:30', 'Saat 09:30 — sabahın derin iş bloğu'),
    ('budget', 'life', null, 'Pazar 20:00 — haftalık review'),
    ('xyz', 'health', '07:30', 'Saat 07:30 önerisi'),
    ('xyz', 'finance', null, 'Haftalık review düşün'),
    ('xyz', 'education', '09:00', 'Saat 09:00 — sabah odak penceresi'),
  ];
  for (final c in cases) {
    test('rule output is unchanged for ${c.$1}/${c.$2}', () {
      final result = service.suggest(name: c.$1, moduleType: c.$2)!;
      expect(result.headline, c.$4);
      expect(result.suggestedTime, c.$3);
      expect(result.rationale, isNotEmpty);
    });
  }
  test('normalization, precedence, short and unknown input stay unchanged', () {
    expect(
      service
          .suggest(name: '  JOURNAL SLEEP  ', moduleType: 'finance')!
          .suggestedTime,
      '07:00',
    );
    for (final module in ['life', 'health', 'finance', 'education']) {
      for (final name in ['', 'ab', '  a  ']) {
        expect(service.suggest(name: name, moduleType: module), isNull);
      }
    }
    expect(service.suggest(name: 'xyz', moduleType: 'life'), isNull);
    expect(service.suggest(name: 'xyz', moduleType: 'unknown'), isNull);
  });
}
