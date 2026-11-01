import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';

String formatTrackerEntryValue(
  AppLocalizations l10n,
  Tracker tracker,
  TrackerEntry entry,
) {
  switch (tracker.valueType) {
    case TrackerValueType.boolean:
      // Older quick-add records stored booleans as numeric 1/0.
      return (entry.valueBool ?? (entry.value > 0))
          ? l10n.trackerDetailValueDone
          : l10n.trackerDetailValueNotDone;
    case TrackerValueType.text:
      return entry.valueText?.isNotEmpty == true
          ? entry.valueText!
          : l10n.trackerDetailValueText;
    case TrackerValueType.scale:
    case TrackerValueType.numeric:
      final value = entry.valueNum ?? entry.value;
      return '${value.toStringAsFixed(2)}${tracker.unit.isEmpty ? '' : ' ${tracker.unit}'}';
  }
}

String formatTrackerEntryDateTime(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  final h = dt.hour.toString().padLeft(2, '0');
  final min = dt.minute.toString().padLeft(2, '0');
  return '$y-$m-$d $h:$min';
}
