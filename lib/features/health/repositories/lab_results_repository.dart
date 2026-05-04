import 'package:lifeos/core/libraries/lab_reference_ranges_library.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/models/health/lab_panel.dart';
import 'package:lifeos/domain/models/health/lab_result.dart';

/// Linear trend summary for a single marker over its recorded history.
class LabTrend {
  /// Linear regression slope in [LabResult.value] units per day.
  final double slopePerDay;

  /// Percentage change between earliest and latest recorded values.
  final double percentChange;

  /// One of 'up', 'down', 'flat' based on slope sign and magnitude.
  final String direction;

  /// Number of data points used (>=2 for a trend to exist).
  final int sampleSize;

  const LabTrend({
    required this.slopePerDay,
    required this.percentChange,
    required this.direction,
    required this.sampleSize,
  });

  static const LabTrend insufficient = LabTrend(
    slopePerDay: 0,
    percentChange: 0,
    direction: 'flat',
    sampleSize: 0,
  );
}

/// Repository for lab biomarker results and panels.
/// Pure read/write façade over [HiveService] with status + trend computation.
class LabResultsRepository {
  /// Persist a single result. If [result.status] is null, it is computed
  /// from the reference library using the user demographics.
  Future<void> addResult(
    LabResult result, {
    String? userSex,
    int? userAge,
  }) async {
    final withStatus = result.status == null
        ? result.copyWith(status: _computeStatus(result, userSex, userAge))
        : result;
    await HiveService.writeLabResult(withStatus.id, withStatus.toMap());
  }

  Future<void> updateResult(
    LabResult result, {
    String? userSex,
    int? userAge,
  }) async {
    final updated = result.copyWith(
      updatedAt: DateTime.now(),
      status: _computeStatus(result, userSex, userAge),
    );
    await HiveService.writeLabResult(updated.id, updated.toMap());
  }

  Future<void> deleteResult(String id) => HiveService.deleteLabResult(id);

  Future<void> addPanel(LabPanel panel) async {
    await HiveService.writeLabPanel(panel.id, panel.toMap());
  }

  Future<void> updatePanel(LabPanel panel) async {
    final updated = panel.copyWith(updatedAt: DateTime.now());
    await HiveService.writeLabPanel(updated.id, updated.toMap());
  }

  Future<void> deletePanel(String id) => HiveService.deleteLabPanel(id);

  /// Most recent reading for [markerId] across all panels, or null if none.
  LabResult? latestForMarker(String markerId) {
    final raw = HiveService.readLatestLabResult(markerId);
    return raw == null ? null : LabResult.fromMap(raw);
  }

  /// Chronological history (newest → oldest) for [markerId], optionally
  /// limited to the most recent [limit] entries.
  List<LabResult> historyForMarker(String markerId, {int? limit}) {
    final raw = HiveService.readLabResults(markerId: markerId);
    final results = raw.map(LabResult.fromMap).toList();
    if (limit != null && results.length > limit) {
      return results.take(limit).toList();
    }
    return results;
  }

  /// All panels (newest → oldest), optionally filtered by [from] date.
  List<LabPanel> allPanels({DateTime? from, String? panelType}) {
    final raw = HiveService.readLabPanels(from: from, panelType: panelType);
    return raw.map(LabPanel.fromMap).toList();
  }

  /// Most recent panel of [panelType] or null.
  LabPanel? latestPanel(String panelType) {
    final list = allPanels(panelType: panelType);
    return list.isEmpty ? null : list.first;
  }

  /// All results that belong to [panelId], in their stored order.
  List<LabResult> resultsForPanel(String panelId) {
    final raw = HiveService.readLabResults(panelId: panelId);
    return raw.map(LabResult.fromMap).toList();
  }

  /// Linear regression over the marker's history. Returns
  /// [LabTrend.insufficient] when fewer than two data points exist.
  LabTrend computeTrend(String markerId) {
    final history = historyForMarker(markerId);
    if (history.length < 2) return LabTrend.insufficient;

    // Sort oldest → newest for regression.
    final sorted = [...history]
      ..sort((a, b) => a.sampleDate.compareTo(b.sampleDate));

    final firstDay = sorted.first.sampleDate.millisecondsSinceEpoch / 86400000.0;
    final xs = <double>[];
    final ys = <double>[];
    for (final r in sorted) {
      xs.add(r.sampleDate.millisecondsSinceEpoch / 86400000.0 - firstDay);
      ys.add(r.value);
    }

    final n = xs.length;
    final sumX = xs.reduce((a, b) => a + b);
    final sumY = ys.reduce((a, b) => a + b);
    final meanX = sumX / n;
    final meanY = sumY / n;

    double num = 0;
    double den = 0;
    for (var i = 0; i < n; i++) {
      num += (xs[i] - meanX) * (ys[i] - meanY);
      den += (xs[i] - meanX) * (xs[i] - meanX);
    }

    final slope = den == 0 ? 0.0 : num / den;
    final first = sorted.first.value;
    final last = sorted.last.value;
    final pct = first == 0 ? 0.0 : ((last - first) / first) * 100;

    final dir = slope.abs() < 1e-6
        ? 'flat'
        : slope > 0
            ? 'up'
            : 'down';

    return LabTrend(
      slopePerDay: slope,
      percentChange: pct,
      direction: dir,
      sampleSize: n,
    );
  }

  /// Map of `markerId → latest value` for one or more markers. Markers with
  /// no recorded reading are omitted (not present as null).
  ///
  /// Pass [markerIds] to limit the lookup; null returns every marker that has
  /// any reading.
  Map<String, double> latestLabValuesAsMap({Set<String>? markerIds}) {
    final out = <String, double>{};
    final ids = markerIds ?? _allRecordedMarkerIds();
    for (final id in ids) {
      final latest = latestForMarker(id);
      if (latest != null) out[id] = latest.value;
    }
    return out;
  }

  /// Plain-record history for a marker — useful when feeding services that
  /// expect their own typed reading objects (e.g. InflammationWatchService).
  List<({DateTime date, double value})> markerHistoryRecords(String markerId) {
    final history = historyForMarker(markerId);
    return history
        .map((r) => (date: r.sampleDate, value: r.value))
        .toList();
  }

  Set<String> _allRecordedMarkerIds() {
    final raw = HiveService.readLabResults();
    return raw
        .map((r) => r['markerId'] as String?)
        .whereType<String>()
        .toSet();
  }

  /// Convenience accessor for the marker definition from the static library.
  /// Returns null when [markerId] is custom (not in the library).
  LabReferenceRange? referenceFor(String markerId) {
    for (final r in kLabReferenceRanges) {
      if (r.id == markerId) return r;
    }
    return null;
  }

  /// Compute and return the status string for a result, using the static
  /// library and the provided demographics. Returns null when no band matches.
  String? _computeStatus(LabResult result, String? userSex, int? userAge) {
    final ref = referenceFor(result.markerId);
    if (ref == null) return null;
    final status = ref.statusFor(
      value: result.value,
      userSex: userSex,
      userAge: userAge,
    );
    return status?.name;
  }
}
