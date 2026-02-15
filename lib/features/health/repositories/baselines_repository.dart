import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/storage/hive_service.dart';
import '../models/health_score_models.dart';

class BaselinesRepository {
  static const String _boxName = 'health_baselines_rolling';
  
  // Initialize box if not already handled by HiveService using generic approach
  // We assume HiveService handles box opening generally, but for specific logic:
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
    final List<dynamic> history = box.get(key, defaultValue: <dynamic>[]) as List<dynamic>;
    
    // Add new value
    history.add(value);

    // Keep only last 30 entries
    if (history.length > 30) {
      history.removeRange(0, history.length - 30);
    }

    await box.put(key, history);
  }

  double? _getMedianDouble(Box box, String key) {
    final List<dynamic> history = box.get(key, defaultValue: <dynamic>[]) as List<dynamic>;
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
    final List<dynamic> history = box.get(key, defaultValue: <dynamic>[]) as List<dynamic>;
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
