import 'package:lifeos/l10n/app_localizations.dart';

/// Maps a stable [AlignmentResult.suggestion] key (produced by the
/// context-free domain service) to a localized, user-facing coaching line.
/// Returns an empty string for unknown/empty keys so callers can guard with
/// `.isNotEmpty` exactly as before.
String alignmentSuggestionText(AppLocalizations l10n, String key) {
  switch (key) {
    case 'pushTask':
      return l10n.alignSuggestPushTask;
    case 'fixPhysical':
      return l10n.alignSuggestFixPhysical;
    case 'controlSpending':
      return l10n.alignSuggestControlSpending;
    case 'logGoals':
      return l10n.alignSuggestLogGoals;
    case 'improveSleep':
      return l10n.alignSuggestImproveSleep;
    case 'solidDiscipline':
      return l10n.alignSuggestSolidDiscipline;
    case 'startLogging':
      return l10n.alignSuggestStartLogging;
    default:
      return '';
  }
}
