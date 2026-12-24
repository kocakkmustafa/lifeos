/// L2-069 — words of the strip for the category and plan kinds' own
/// problems. Problems every kind shares (a field asked, a value not in the
/// text) keep the strip's own words: null here.
library;

import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';

String? categoryProblemText(AppLocalizations l, FieldProblem p) =>
    switch ((p.key, p.code)) {
      ('title', 'exists') => l.storyCategoryExists,
      ('title', 'unchecked') => l.storyCategoryUnchecked,
      ('title', 'limit') => l.storyCategoryLimit,
      _ => null,
    };

String? planProblemText(AppLocalizations l, FieldProblem p) =>
    switch ((p.key, p.code)) {
      ('category', 'notFound') => l.storyPlanCategoryNotFound,
      ('category', 'unchecked') => l.storyPlanUnchecked,
      ('title', 'exists') => l.storyPlanExists,
      _ => null,
    };
