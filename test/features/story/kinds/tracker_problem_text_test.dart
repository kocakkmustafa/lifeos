// L2-068 — every problem of the tracker kind that the strip cannot word on
// its own has its sentence in each language of the app; the sentences differ.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/kinds/tracker_problem_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  const own = [
    FieldProblem('title', 'exists'),
    FieldProblem('unit', 'differsFromHistory'),
    FieldProblem('title', 'unchecked'),
    FieldProblem('title', 'limit'),
  ];

  test('each own problem has words in every language, four different', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      final texts = [for (final p in own) trackerProblemText(l, p)];
      expect(texts, everyElement(isNotNull), reason: '$locale');
      expect(
        texts.every((t) => t!.trim().isNotEmpty),
        isTrue,
        reason: '$locale',
      );
      expect(texts.toSet(), hasLength(4), reason: '$locale');
    }
  });

  test('shared problems keep the words of the strip', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(trackerProblemText(l, const FieldProblem('title', 'asked')), isNull);
    expect(trackerProblemText(l, const FieldProblem('unit', 'exists')), isNull);
    expect(
      trackerProblemText(l, const FieldProblem('target', 'notPositive')),
      isNull,
    );
  });

  test('the Turkish and English sentences are not the same words', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final tr = lookupAppLocalizations(const Locale('tr'));
    for (final p in own) {
      expect(trackerProblemText(tr, p), isNot(trackerProblemText(en, p)));
    }
  });
}
