import 'package:uuid/uuid.dart';
import '../../data/db/app_database.dart';
import '../../domain/today/today_models.dart';
import '../../domain/units/unit_conversion.dart';
import 'package:drift/drift.dart' as drift;

class EntryWriter {
  static TrackerEntriesCompanion makeNumericEntry({
    required String module,
    required String trackerKey,
    required double displayValue,
    required UserPreferencesModel prefs,
    DateTime? entryAt,
  }) {
    double canonicalValue = displayValue;

    if (trackerKey == 'water_ml' && prefs.waterUnit == 'oz') {
      canonicalValue = UnitConversion.ozToMl(displayValue);
    } else if (trackerKey == 'weight_kg' && prefs.weightUnit == 'lb') {
      canonicalValue = UnitConversion.lbToKg(displayValue);
    }

    return TrackerEntriesCompanion.insert(
      id: drift.Value(const Uuid().v4()),
      module: module,
      trackerKey: trackerKey,
      valueNum: drift.Value(canonicalValue),
      source: const drift.Value('manual'),
      entryAt: entryAt ?? DateTime.now(),
    );
  }
}
