// L2-081 — the task kind's own problems have their sentence in each language
// of the app; shared problems keep the strip's words; both task states have a
// word in each language.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/kinds/task_problem_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  const own = [
    FieldProblem('day', 'past'),
    FieldProblem('day', 'week'),
    FieldProblem('state', 'closeOnly'),
  ];

  test('every own problem and both states have words in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      final texts = [for (final p in own) taskProblemText(l, p)];
      for (final t in texts) {
        expect(t?.trim(), isNotEmpty, reason: '$locale');
      }
      expect(texts.toSet(), hasLength(own.length), reason: '$locale');
      expect(l.storyTaskStateOpen.trim(), isNotEmpty, reason: '$locale');
      expect(l.storyTaskStateDone.trim(), isNotEmpty, reason: '$locale');
      expect(
        l.storyTaskStateOpen,
        isNot(l.storyTaskStateDone),
        reason: '$locale',
      );
    }
  });

  test('shared problems keep the words of the strip', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(taskProblemText(l, const FieldProblem('title', 'asked')), isNull);
    expect(taskProblemText(l, const FieldProblem('title', 'tooLong')), isNull);
    expect(taskProblemText(l, const FieldProblem('day', 'future')), isNull);
  });

  test('the Turkish and English sentences are not the same words', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final tr = lookupAppLocalizations(const Locale('tr'));
    for (final p in own) {
      expect(taskProblemText(tr, p), isNot(taskProblemText(en, p)));
    }
  });
}
