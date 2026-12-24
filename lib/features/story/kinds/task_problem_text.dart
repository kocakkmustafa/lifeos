/// L2-081 — words of the strip for the task kind's own problems. Problems
/// every kind shares (a field asked, a value not in the text) keep the strip's
/// own words: null here.
library;

import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';

String? taskProblemText(AppLocalizations l, FieldProblem p) =>
    switch ((p.key, p.code)) {
      ('day', 'past') => l.storyTaskDayPast,
      ('day', 'week') => l.storyTaskDayWeek,
      ('state', 'closeOnly') => l.storyTaskCloseOnly,
      _ => null,
    };
