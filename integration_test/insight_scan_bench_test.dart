// L2-222: the connection scan measured on a simulator, an emulator or a phone.
// It runs the measuring program of tool/bench (the same deterministic data as
// on the Mac) and hands every number to the driver, which writes them to a
// file. Nothing is judged here; the app itself is not started.
//
// Phone, profile mode (AOT, closest to the store app):
//   flutter drive --profile --no-pub \
//     --driver=test_driver/insight_scan_bench_driver.dart \
//     --target=integration_test/insight_scan_bench_test.dart -d <device>
// Simulator or emulator: Flutter refuses profile mode there; the same command
// with --debug instead of --profile gives JIT numbers, named as such in the
// file. Output: build/insight-scan-bench/ (LIFEOS_BENCH_OUT_DIR changes it).
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../tool/bench/insight_scan_bench.dart';

/// The sizes of the device round (ready.md): the same as on the Mac.
const deviceSizes = [
  BenchSize(6, 90),
  BenchSize(12, 90),
  BenchSize(12, 365),
  BenchSize(24, 365),
];

const deviceRuns = 7;

/// What the program finds on these sizes on every machine (fixed data):
/// a different count means another program or another engine was measured.
const expectedCards = [2, 4, 4, 8];
const expectedTests = [225, 990, 990, 4140];

String get flutterMode => kReleaseMode
    ? 'release (AOT)'
    : kProfileMode
    ? 'profile (AOT)'
    : 'debug (JIT, not a speed number)';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // testWidgets, not test: only a widgets test reports a failed check to the
  // driver. The numbers are handed over only after the counts matched, so a
  // run of another program or engine leaves no file and the driver fails.
  testWidgets('connection scan on this device', (tester) async {
    final results = <BenchResult>[];
    for (final size in deviceSizes) {
      results.add(await measure(size, runs: deviceRuns));
    }
    expect([for (final r in results) r.cards], expectedCards);
    expect([for (final r in results) r.tests], expectedTests);
    final report = benchReport(results, flutterMode, deviceRuns);
    for (final line in [report['title'], ...report['table']! as List]) {
      debugPrint('$line');
    }
    binding.reportData = {'insight_scan_bench': report};
  }, timeout: const Timeout(Duration(minutes: 20)));
}
