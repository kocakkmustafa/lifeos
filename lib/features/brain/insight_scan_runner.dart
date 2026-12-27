import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

/// Everything the connection scan needs, already read from the records: plain
/// values only, so it can be handed to a background isolate.
typedef InsightScanRequest = ({
  List<String> kinds,
  Map<String, Map<String, double>> byKindDay,
  Map<String, LifeDomain> domains,
});

typedef InsightScanRunner = Future<InsightScan> Function(InsightScanRequest);

/// L2-222: where the connection scan is calculated. With two years of many
/// metrics it takes long enough to stop the picture, so it runs beside the
/// screen. Widget tests, whose clock never waits for an isolate, take
/// [scanInsightsHere].
final insightScanRunnerProvider = Provider<InsightScanRunner>(
  (ref) => scanInsightsInBackground,
);

/// The scan in a background isolate (on the web, where there is none, here).
/// An error in it reaches the caller as the same error.
///
/// Without two metrics of [kMinConfidenceDays] days each no pair can become a
/// card; the little that is left to count is not worth an isolate.
Future<InsightScan> scanInsightsInBackground(InsightScanRequest request) {
  final long = request.kinds
      .where((k) => (request.byKindDay[k]?.length ?? 0) >= kMinConfidenceDays)
      .length;
  if (long < 2) return scanInsightsHere(request);
  return compute(_scan, request, debugLabel: 'insight scan');
}

/// The same scan on the calling isolate.
Future<InsightScan> scanInsightsHere(InsightScanRequest request) async =>
    _scan(request);

InsightScan _scan(InsightScanRequest request) => BrainInsightService.scanSeries(
  request.kinds,
  {for (final k in request.kinds) k: request.byKindDay[k] ?? const {}},
  domains: request.domains,
);
