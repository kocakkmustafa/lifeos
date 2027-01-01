import 'dart:typed_data';

import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos_rust/lifeos_rust.dart';

/// [confidenceFamilyOf] calculated by Rust (L2-224). Throws when the core is
/// not running or its answer does not fit; call it through `RustCore.use`.
List<LagTestResult> rustConfidenceFamily(
  List<DaySeries> series,
  List<int> lags,
) {
  final got = insightFamily(
    lengths: Int32List.fromList([for (final s in series) s.days.length]),
    days: Int32List.fromList([for (final s in series) ...s.days]),
    values: Float64List.fromList([for (final s in series) ...s.values]),
    lags: Uint8List.fromList(lags),
  );
  final lagOf = [
    for (var i = 0; i < series.length; i++)
      for (var j = 0; j < series.length; j++)
        if (i != j)
          for (final lag in lags)
            if (lag != 0 || i < j) lag,
  ];
  if (got.n.length != lagOf.length) {
    throw StateError('Rust answered another number of tests');
  }
  return [for (var k = 0; k < lagOf.length; k++) _result(got, k, lagOf[k])];
}

const _statuses = [
  LagTestStatus.ok,
  LagTestStatus.insufficientDays,
  LagTestStatus.constantSeries,
];
const _levels = [
  InsightConfidence.insufficient,
  InsightConfidence.uncertain,
  InsightConfidence.low,
  InsightConfidence.medium,
  InsightConfidence.high,
];

LagTestResult _result(InsightFamily got, int k, int lag) {
  final status = _statuses[got.status[k]];
  final ok = status == LagTestStatus.ok;
  return LagTestResult(
    n: got.n[k],
    lag: lag,
    status: status,
    rho: ok ? got.rho[k] : null,
    p: ok ? got.p[k] : null,
    q: ok ? got.q[k] : null,
    level: _levels[got.level[k]],
    signConflict: got.signConflict[k] == 1,
  );
}
