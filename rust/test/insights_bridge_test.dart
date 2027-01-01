// L2-224: random scans through the bridge, compared with the Dart code of the
// app itself. Runs with `dart test` inside `rust/`.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:lifeos_rust/lifeos_rust.dart';
import 'package:test/test.dart';

import '../../lib/domain/insights/insight_confidence.dart';

void main() {
  setUpAll(
    () async => RustLib.init(
      externalLibrary: ExternalLibrary.open(
        '.dart_tool/lib/liblifeos_rust.${Platform.isMacOS ? 'dylib' : 'so'}',
      ),
    ),
  );

  test('400 random scans: the same answer as the Dart code', () {
    final random = Random(224);
    for (var scan = 0; scan < 400; scan++) {
      final series = [
        for (var s = 2 + random.nextInt(3); s > 0; s--) _series(random),
      ];
      final want = confidenceFamilyOf(series, kInsightLags);
      final got = insightFamily(
        lengths: Int32List.fromList([for (final s in series) s.days.length]),
        days: Int32List.fromList([for (final s in series) ...s.days]),
        values: Float64List.fromList([for (final s in series) ...s.values]),
        lags: Uint8List.fromList(kInsightLags),
      );
      expect(got.n, [for (final t in want) t.n]);
      expect(got.status, [for (final t in want) t.status.index]);
      expect(got.level, [for (final t in want) t.level.index]);
      expect(got.signConflict, [for (final t in want) t.signConflict ? 1 : 0]);
      for (final (i, t) in want.indexed) {
        for (final (g, w) in [
          (got.rho[i], t.rho),
          (got.p[i], t.p),
          (got.q[i], t.q),
        ]) {
          if (w == null) {
            expect(g, isNaN);
          } else {
            expect((g - w).abs(), lessThanOrEqualTo(1e-9 * w.abs() + 1e-300));
          }
        }
      }
    }
  });
}

DaySeries _series(Random random) {
  final shape = random.nextInt(5);
  final span = 10 + random.nextInt(110);
  return DaySeries.of({
    for (var i = 0; i < span; i++)
      if (random.nextInt(6) != 0)
        DateTime.utc(
          2024,
          2,
          1 + i,
        ).toIso8601String().substring(0, 10): switch (shape) {
          0 => random.nextInt(8).toDouble(),
          1 => random.nextDouble() * 1000 - 500,
          2 => i + random.nextInt(20).toDouble(),
          3 => random.nextInt(30) == 0 ? 1.0 : 2.0,
          _ => random.nextInt(25) == 0 ? double.nan : exp(random.nextInt(40)),
        },
  });
}
