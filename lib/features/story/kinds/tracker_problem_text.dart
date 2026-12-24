/// L2-068 — words of the strip for the tracker kind's own problems. Problems
/// every kind shares (a field asked, a value not in the text) keep the strip's
/// own words: null here.
library;

import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';

String? trackerProblemText(AppLocalizations l, FieldProblem p) =>
    switch ((p.key, p.code)) {
      ('title', 'exists') => l.storyTrackerExists,
      ('unit', 'differsFromHistory') => l.storyTrackerUnitDiffers,
      ('title', 'unchecked') => l.storyTrackerUnchecked,
      ('title', 'limit') => l.storyTrackerLimit,
      _ => null,
    };
