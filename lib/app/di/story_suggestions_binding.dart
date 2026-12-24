/// L2-066 — gives the story surfaces their suggestion bubbles at start.
/// Bound whatever the release switch says; a surface reads it only while the
/// story slice is on.
library;

import 'package:lifeos/features/story/suggestions/story_suggestions_view.dart';

void bindStorySuggestions() => installStorySuggestions();
