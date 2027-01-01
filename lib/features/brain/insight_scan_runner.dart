import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/rust/rust_core.dart';
import 'package:lifeos/core/rust/rust_insights.dart';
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
///
/// L2-224: where the Rust core runs, it calculates the statistical part; its
/// reason for a fallback goes to the log of the app's own core.
Future<InsightScan> scanInsightsInBackground(InsightScanRequest request) async {
  final long = request.kinds
      .where((k) => (request.byKindDay[k]?.length ?? 0) >= kMinConfidenceDays)
      .length;
  if (long < 2) return scanInsightsHere(request);
  final core = RustCore.running;
  final library = core?.library;
  if (core == null || library == null) {
    return compute(_scan, request, debugLabel: 'insight scan');
  }
  final (scan, reasons) = await compute(_scanWithRust, (
    request,
    library,
  ), debugLabel: 'insight scan');
  for (final reason in reasons) {
    core.report('insight scan: $reason');
  }
  return scan;
}

/// The same scan on the calling isolate.
Future<InsightScan> scanInsightsHere(InsightScanRequest request) async =>
    _scan(request);

/// The scan with the statistical part in Rust, or wholly in Dart when that
/// fails, and the reasons for a fallback.
Future<(InsightScan, List<String>)> _scanWithRust(
  (InsightScanRequest, String) ask,
) async {
  final (request, library) = ask;
  final reasons = <String>[];
  final core = RustCore.inHelper(library, log: reasons.add);
  await core.start();
  final scan = _scan(
    request,
    family: (series, lags) => core.use(
      rust: () => rustConfidenceFamily(series, lags),
      dart: () => confidenceFamilyOf(series, lags),
    ),
  );
  return (scan, reasons);
}

InsightScan _scan(
  InsightScanRequest request, {
  ConfidenceFamily family = confidenceFamilyOf,
}) => BrainInsightService.scanSeries(
  request.kinds,
  {for (final k in request.kinds) k: request.byKindDay[k] ?? const {}},
  domains: request.domains,
  family: family,
);
