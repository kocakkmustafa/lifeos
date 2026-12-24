// L2-069 — every own problem of the category and plan kinds that the strip
// cannot word on its own has its sentence in each language of the app; the
// sentences differ.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/kinds/category_plan_problem_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  const category = [
    FieldProblem('title', 'exists'),
    FieldProblem('title', 'unchecked'),
    FieldProblem('title', 'limit'),
  ];
  const plan = [
    FieldProblem('category', 'notFound'),
    FieldProblem('category', 'unchecked'),
    FieldProblem('title', 'exists'),
  ];

  test('each own problem has words in every language, six different', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      final texts = [
        for (final p in category) categoryProblemText(l, p),
        for (final p in plan) planProblemText(l, p),
      ];
      expect(texts, everyElement(isNotNull), reason: '$locale');
      expect(
        texts.every((t) => t!.trim().isNotEmpty),
        isTrue,
        reason: '$locale',
      );
      expect(texts.toSet(), hasLength(6), reason: '$locale');
    }
  });

  test('shared problems keep the words of the strip', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(
      categoryProblemText(l, const FieldProblem('title', 'asked')),
      isNull,
    );
    expect(planProblemText(l, const FieldProblem('category', 'asked')), isNull);
    expect(planProblemText(l, const FieldProblem('cadence', 'asked')), isNull);
  });
}
