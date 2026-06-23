import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:lifeos/features/health/models/health_score_models.dart';

class BaselinesRepository {
  static const String _boxName = 'health_baselines_rolling';

  // This box holds raw biometrics (HRV/RMSSD, resting HR, sleep, steps history)
  // and is registered as a sensitive ENCRYPTED box in HiveService — it is
  // pre-opened (with the AES cipher) in HiveService._openAllBoxes() as an
  // untyped Box<dynamic>. In normal app flow the guard below sees it already
  // open and returns that cached encrypted instance. The fallback openBox is a
  // safety net for isolated/test contexts where HiveService did not run; keep
  // it untyped (Box<dynamic>) to match the registered type.
  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  /// Get current 30-day baselines (medians).
  Future<Baselines30d> getBaselines() async {
    final box = await _getBox();

    return Baselines30d(
      rmssdBaseline: _getMedianDouble(box, 'rmssd_history'),
      rhrBaseline: _getMedianInt(box, 'rhr_history'),
      sleepMinutesBaseline: _getMedianInt(box, 'sleep_history'),
      stepsBaseline: _getMedianInt(box, 'steps_history'),
    );
  }

  /// Update rolling history with new daily inputs.
  Future<void> updateWithDailyInputs(HealthInputsDaily inputs) async {
    final box = await _getBox();

    if (inputs.rmssdProvided != null && inputs.rmssdProvided! > 0) {
      await _addToHistory(box, 'rmssd_history', inputs.rmssdProvided!);
    }

    if (inputs.restingHeartRate != null && inputs.restingHeartRate! > 0) {
      await _addToHistory(box, 'rhr_history', inputs.restingHeartRate!);
    }

    if (inputs.totalSleepMinutes > 0) {
      await _addToHistory(box, 'sleep_history', inputs.totalSleepMinutes);
    }

    if (inputs.steps > 0) {
      await _addToHistory(box, 'steps_history', inputs.steps);
    }
  }

  Future<void> _addToHistory(Box box, String key, dynamic value) async {
    final List<dynamic> history =
        box.get(key, defaultValue: <dynamic>[]) as List<dynamic>;

    // Add new value
    history.add(value);

    // Keep only last 30 entries
    if (history.length > 30) {
      history.removeRange(0, history.length - 30);
    }

    await box.put(key, history);
  }

  double? _getMedianDouble(Box box, String key) {
    final List<dynamic> history =
        box.get(key, defaultValue: <dynamic>[]) as List<dynamic>;
    if (history.isEmpty) return null;

    final values = history.map((e) => (e as num).toDouble()).toList()..sort();
    final mid = values.length ~/ 2;
    if (values.length % 2 == 1) {
      return values[mid];
    } else {
      return (values[mid - 1] + values[mid]) / 2.0;
    }
  }

  int? _getMedianInt(Box box, String key) {
    final List<dynamic> history =
        box.get(key, defaultValue: <dynamic>[]) as List<dynamic>;
    if (history.isEmpty) return null;

    final values = history.map((e) => (e as num).toInt()).toList()..sort();
    final mid = values.length ~/ 2;
    if (values.length % 2 == 1) {
      return values[mid];
    } else {
      return ((values[mid - 1] + values[mid]) / 2).round();
    }
  }
}
