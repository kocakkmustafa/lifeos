// The texts of the LifeStrings sentences are translated in every language.
// A language may keep the English wording only where the word or sign really is
// the same in that language (a loan word, a unit, a brand): those pairs are
// listed here, one by one. Any other value equal to English is a missing
// translation and turns the test red. Written by us, not checked by a native
// speaker.
import 'package:flutter_test/flutter_test.dart';

/// Language tag -> keys whose English wording is also the wording of that
/// language (es_419, pt_BR and zh_Hans follow es, pt and zh).
const kSameAsEnglishByDesign = <String, Set<String>>{
  'ar': {'healthStringsHealthOutOf100'},
  'de': {
    'benStringsExportSection',
    'benStringsSupportSection',
    'healthStringsAreaTraining',
    'healthStringsHealthOutOf100',
    'rutinStringsRoutineDetailsTitle',
    'rutinStringsRoutineKvTracking',
    'rutinStringsRoutineScreenTitle',
    'saglikDetayStringsProgramRoutineTab',
    'saglikDetayStringsProgramTrainingTab',
    'saglikDetayStringsSeverityInfo',
    'saglikStringsMinUnit',
    'yasamStringsMeditationScreenTitle',
    'yasamStringsMinutesShort',
    'yasamStringsVisionScreenTitle',
  },
  'es': {
    'healthStringsHealthOutOf100',
    'rutinStringsInsightsStatTotal',
    'rutinStringsRoutineDaysShort',
    'saglikDetayStringsSeverityInfo',
    'saglikStringsHourUnit',
    'saglikStringsMinUnit',
    'yasamStringsMinutesShort',
    'yasamStringsStreakDays',
  },
  'fr': {
    'benStringsExportSection',
    'benStringsLogsActionsSection',
    'healthStringsAreaNutrition',
    'healthStringsCalories',
    'healthStringsHealthOutOf100',
    'rutinStringsInsightsStatTotal',
    'rutinStringsRoutineNotesTitle',
    'rutinStringsRoutineScreenTitle',
    'rutinStringsRoutinesCountSuffix',
    'saglikDetayStringsProgramNutritionTab',
    'saglikDetayStringsProgramRoutineTab',
    'saglikDetayStringsSeverityInfo',
    'saglikDetayStringsSeverityNudge',
    'saglikDetayStringsSeverityWarning',
    'saglikStringsHourUnit',
    'saglikStringsMinUnit',
    'yasamStringsAreaContribution',
    'yasamStringsGratitudeNoteCount',
    'yasamStringsJournalNotes',
    'yasamStringsMinutesShort',
    'yasamStringsVisionScreenTitle',
  },
  'hi': {'healthStringsHealthOutOf100'},
  'id': {
    'benStringsLogsLevelSection',
    'healthStringsCaloriesOfTarget',
    'healthStringsHealthOutOf100',
    'healthStringsProtein',
    'rutinStringsInsightsStatTotal',
    'saglikDetayStringsSeverityInfo',
  },
  'it': {
    'healthStringsHealthOutOf100',
    'rutinStringsRoutineKvArea',
    'rutinStringsRoutineScreenTitle',
    'saglikDetayStringsProgramRoutineTab',
    'saglikDetayStringsSeverityInfo',
    'saglikStringsHourUnit',
    'saglikStringsMinUnit',
    'yasamStringsMinutesShort',
  },
  'ja': {'healthStringsHealthOutOf100'},
  'ko': {'healthStringsHealthOutOf100'},
  'pl': {
    'healthStringsHealthOutOf100',
    'saglikDetayStringsSeverityInfo',
    'saglikStringsMinUnit',
    'yasamStringsMinutesShort',
  },
  'pt': {
    'healthStringsHealthOutOf100',
    'rutinStringsInsightsStatTotal',
    'rutinStringsRoutineDaysShort',
    'saglikDetayStringsAnalysisCountWord',
    'saglikStringsHourUnit',
    'saglikStringsMinUnit',
    'yasamStringsMinutesShort',
    'yasamStringsStreakDays',
  },
  'tr': {'healthStringsHealthOutOf100', 'healthStringsProtein'},
  'zh': {'healthStringsHealthOutOf100'},
};

String _base(String tag) => switch (tag) {
  'es_419' => 'es',
  'pt_BR' => 'pt',
  'zh_Hans' => 'zh',
  _ => tag,
};

final _placeholder = RegExp(r'\{([A-Za-z_][A-Za-z0-9_]*)\s*[,}]');

Set<String> _placeholders(String s) =>
    _placeholder.allMatches(s).map((m) => m.group(1)!).toSet();

/// Every language but English carries its own text for [keys]: not the English
/// one (unless listed by design), never empty, with the same placeholders.
void expectOtherLanguagesTranslated(
  Map<String, Map<String, dynamic>> arbs,
  Iterable<String> keys,
) {
  final en = arbs['en']!;
  for (final tag in arbs.keys) {
    if (tag == 'en') continue;
    final same = kSameAsEnglishByDesign[_base(tag)] ?? const <String>{};
    for (final k in keys) {
      final v = arbs[tag]![k] as String;
      final e = en[k] as String;
      expect(v.trim(), isNotEmpty, reason: '$tag/$k');
      expect(
        _placeholders(v),
        _placeholders(e),
        reason: '$tag/$k placeholders',
      );
      if (same.contains(k)) {
        expect(v, e, reason: '$tag/$k is listed as the same as English');
      } else {
        expect(v, isNot(e), reason: '$tag/$k is still English');
      }
    }
  }
}
