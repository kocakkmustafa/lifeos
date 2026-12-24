/// L2-082 — words of the strip for the routine kind's own problems. Problems
/// every kind shares (asked, notADay, future, tooLong) keep the strip's own
/// words: null here.
library;

import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';

String? routineProblemText(AppLocalizations l, FieldProblem p) =>
    switch ((p.key, p.code)) {
      ('minutes', 'range') => l.storyRoutineMinutesRange,
      ('time', 'notATime') => l.storyRoutineTimeNotATime,
      ('days', 'asked') => l.storyRoutineDaysAsked,
      ('routine', 'asked') => l.storyRoutineWhich,
      _ => null,
    };
