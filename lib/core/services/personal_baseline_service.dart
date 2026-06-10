import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Status of a metric compared to the user's personal 30-day baseline.
enum BaselineStatus { aboveNormal, normal, belowNormal, noData }

/// Comparison of a single metric against its 30-day rolling average.
class PersonalBaseline {
  final String metricId;
  final String label;

  /// 30-day rolling average for this metric.
  final double baselineValue;

  /// Today's measured value.
  final double todayValue;

  /// Deviation from baseline as a percentage.
  /// Negative means below normal (e.g., -15 means 15 % below).
  final double deviationPercent;

  final BaselineStatus status;

  const PersonalBaseline({
    required this.metricId,
    required this.label,
    required this.baselineValue,
    required this.todayValue,
    required this.deviationPercent,
    required this.status,
  });

  @override
  String toString() =>
      'PersonalBaseline($metricId: today=$todayValue, '
      'baseline=$baselineValue, dev=${deviationPercent.toStringAsFixed(1)}%, '
      'status=$status)';
}

/// Computes 30-day rolling averages for arbitrary health metrics and compares
/// today's value against the personal baseline.
///
/// Inspired by Oura Ring's "personal normal" approach: every user's baseline
/// is derived from their own history rather than population norms.
class PersonalBaselineService {
  /// Hive box that stores rolling metric histories.
  static const String _boxName = 'personal_baselines';

  /// Deviation threshold (%) within which a value is considered "normal".
  static const double _normalThresholdPercent = 10.0;

  /// Maximum number of data points kept per metric (30 days).
  static const int _windowSize = 30;

  // ─── Hive access ──────────────────────────────────────────────────────────

  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  // ─── Public API ───────────────────────────────────────────────────────────

  /// Record today's value for [metricId] and return the baseline comparison.
  ///
  /// The value is appended to a rolling 30-day window stored in Hive.
  /// If fewer than 3 data points exist the result will have [BaselineStatus.noData].
  Future<PersonalBaseline> recordAndCompare({
    required String metricId,
    required String label,
    required double todayValue,
  }) async {
    final box = await _getBox();

    // Append to history
    await _appendToHistory(box, metricId, todayValue);

    // Compute baseline from stored history
    final history = _getHistory(box, metricId);

    if (history.length < 3) {
      return PersonalBaseline(
        metricId: metricId,
        label: label,
        baselineValue: todayValue,
        todayValue: todayValue,
        deviationPercent: 0,
        status: BaselineStatus.noData,
      );
    }

    final baselineValue = _rollingAverage(history);
    final deviation = baselineValue != 0
        ? ((todayValue - baselineValue) / baselineValue) * 100
        : 0.0;

    final status = _classify(deviation);

    return PersonalBaseline(
      metricId: metricId,
      label: label,
      baselineValue: baselineValue,
      todayValue: todayValue,
      deviationPercent: deviation,
      status: status,
    );
  }

  /// Compare [todayValue] against the stored history without recording it.
  Future<PersonalBaseline> compare({
    required String metricId,
    required String label,
    required double todayValue,
  }) async {
    final box = await _getBox();
    final history = _getHistory(box, metricId);

    if (history.length < 3) {
      return PersonalBaseline(
        metricId: metricId,
        label: label,
        baselineValue: todayValue,
        todayValue: todayValue,
        deviationPercent: 0,
        status: BaselineStatus.noData,
      );
    }

    final baselineValue = _rollingAverage(history);
    final deviation = baselineValue != 0
        ? ((todayValue - baselineValue) / baselineValue) * 100
        : 0.0;

    return PersonalBaseline(
      metricId: metricId,
      label: label,
      baselineValue: baselineValue,
      todayValue: todayValue,
      deviationPercent: deviation,
      status: _classify(deviation),
    );
  }

  /// Batch-compare multiple metrics at once.
  Future<List<PersonalBaseline>> compareAll(
    Map<String, ({String label, double todayValue})> metrics,
  ) async {
    final results = <PersonalBaseline>[];
    for (final entry in metrics.entries) {
      results.add(await compare(
        metricId: entry.key,
        label: entry.value.label,
        todayValue: entry.value.todayValue,
      ));
    }
    return results;
  }

  /// Return the current 30-day average for a given metric, or null if
  /// insufficient data.
  Future<double?> getBaseline(String metricId) async {
    final box = await _getBox();
    final history = _getHistory(box, metricId);
    if (history.length < 3) return null;
    return _rollingAverage(history);
  }

  // ─── Internals ────────────────────────────────────────────────────────────

  Future<void> _appendToHistory(
      Box box, String metricId, double value) async {
    final key = 'baseline_$metricId';
    final List<dynamic> raw =
        box.get(key, defaultValue: <dynamic>[]) as List<dynamic>;
    raw.add(value);
    if (raw.length > _windowSize) {
      raw.removeRange(0, raw.length - _windowSize);
    }
    await box.put(key, raw);
  }

  List<double> _getHistory(Box box, String metricId) {
    final key = 'baseline_$metricId';
    final List<dynamic> raw =
        box.get(key, defaultValue: <dynamic>[]) as List<dynamic>;
    return raw.map((e) => (e as num).toDouble()).toList();
  }

  static double _rollingAverage(List<double> values) {
    if (values.isEmpty) return 0;
    return values.fold(0.0, (a, b) => a + b) / values.length;
  }

  static BaselineStatus _classify(double deviationPercent) {
    if (deviationPercent > _normalThresholdPercent) {
      return BaselineStatus.aboveNormal;
    }
    if (deviationPercent < -_normalThresholdPercent) {
      return BaselineStatus.belowNormal;
    }
    return BaselineStatus.normal;
  }
}
