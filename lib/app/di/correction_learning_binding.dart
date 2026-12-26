/// L2-085 — learning from a correction meets its store (the personal meta of
/// the owner) and the permissions it obeys: the learning switch and, for a
/// sensitive area, the memory permission of that area (an unanswered one
/// counts as off). Bound at start; nothing in the app offers "always" until
/// the release step.
library;

import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/data/story/correction_rule_memory.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/features/story/strip_words.dart';
import 'package:lifeos/shared/widgets/story_history_values.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Learning switch on, and the area's memory permission answered yes.
Future<bool> correctionLearningAllowed(CorrectionArea area) async {
  final prefs = await SharedPreferences.getInstance();
  if (!MemoryLearningPreference.isOn(prefs)) return false;
  final category = sensitiveCategoryOf(area);
  return category == null ||
      MemoryCategoryPreferences.enabledIn(prefs).contains(category);
}

void bindCorrectionLearning() {
  CorrectionLearningPorts.store = const PersonalMetaCorrectionRuleStore();
  CorrectionLearningPorts.allowed = correctionLearningAllowed;
  // The words of options and units are the strip's own (one place).
  StoryValueWordPorts.option = (l, locale, kind, field, spec, option) =>
      StripWords(l, locale).option(kind, field, spec, option);
  StoryValueWordPorts.quantity = (l, locale, q) =>
      StripWords(l, locale).quantity(q);
  StoryValueWordPorts.field = (l, locale, kind, field) =>
      StripWords(l, locale).fieldOrOther(kind, field);
}

void unbindCorrectionLearning() {
  CorrectionLearningPorts.store = null;
  CorrectionLearningPorts.allowed = null;
  StoryValueWordPorts.option = null;
  StoryValueWordPorts.quantity = null;
  StoryValueWordPorts.field = null;
}
