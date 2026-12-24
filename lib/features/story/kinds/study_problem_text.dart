/// L2-074 — words of the strip for the study kind's own problem. Problems
/// every kind shares (a field asked, a value not in the text) keep the
/// strip's own words: null here.
library;

import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';

String? studyProblemText(AppLocalizations l, FieldProblem p) =>
    switch ((p.key, p.code)) {
      ('course', 'tooLong') => l.storyStudyNameTooLong,
      _ => null,
    };
