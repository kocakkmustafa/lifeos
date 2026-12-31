// The lean_fire plan: its target portfolio is 25 times its yearly spending,
// in every language of the app.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/templates/data/template_l10n.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';

import 'template_texts.dart';

void main() {
  final plan = TemplateRegistry.all.singleWhere((t) => t.id == 'lean_fire');

  // Yearly spending of 50 to 100 thousand, times 25.
  const bounds = [50000 * 25 / 1e6, 100000 * 25 / 1e6];

  test('the rule the plan names gives 1.25 and 2.5 million', () {
    expect(bounds, [1.25, 2.5]);
    expect(plan.description, contains('25×'));
  });

  for (final MapEntry(key: tag, value: locale) in templateLocales.entries) {
    test('the target portfolio is said right: $tag', () {
      final said = TemplateL10n.resolveForLocale(
        locale,
        plan.id,
        'item.1.detail',
        plan.items[1].detail!,
      );
      final numbers = [
        for (final m in RegExp(r'\d+(?:[.,]\d+)?').allMatches(said))
          double.parse(m[0]!.replaceAll(',', '.')),
      ];
      expect(numbers, bounds, reason: said);
    });
  }
}
