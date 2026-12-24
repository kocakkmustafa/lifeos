// L2-074 — the study kind's own problem has its sentence in each language of
// the app; shared problems keep the strip's words; both study types have a
// word in each language.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/kinds/study_problem_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  const own = FieldProblem('course', 'tooLong');

  test('the name too long has words in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      final t = studyProblemText(l, own);
      expect(t?.trim(), isNotEmpty, reason: '$locale');
      expect(t, contains('80'), reason: '$locale');
      expect(l.storyStudyTypeCourse.trim(), isNotEmpty, reason: '$locale');
      expect(l.storyStudyTypeBook.trim(), isNotEmpty, reason: '$locale');
      expect(
        l.storyStudyTypeCourse,
        isNot(l.storyStudyTypeBook),
        reason: '$locale',
      );
    }
  });

  test('shared problems keep the words of the strip', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(studyProblemText(l, const FieldProblem('course', 'asked')), isNull);
    expect(studyProblemText(l, const FieldProblem('minutes', 'asked')), isNull);
    expect(studyProblemText(l, const FieldProblem('title', 'tooLong')), isNull);
  });

  test('the Turkish and English sentences are not the same words', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final tr = lookupAppLocalizations(const Locale('tr'));
    expect(studyProblemText(tr, own), isNot(studyProblemText(en, own)));
  });
}
